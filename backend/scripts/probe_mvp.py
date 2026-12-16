"""Ejecuta el recorrido HTTP/SQLite del MVP con datos sintéticos y servicios reales."""

import argparse
import json
from pathlib import Path
import sqlite3
import tempfile
from time import perf_counter

from fastapi.testclient import TestClient
import httpx

from scaa_backend.main import create_app
from scaa_backend.settings import Settings
from synthetic_admin import login, prepare

API = "/api/v1"
MODEL = "qwen3:4b-instruct"
PROFILE = "linguistic"

CONTEXTS = {
    "higiene": {
        "interests": ["jugar con burbujas", "cantar"],
        "activities": ["lavarse las manos", "cepillarse los dientes"],
        "frequent_routines": ["prepararse para dormir", "bañarse"],
    },
    "escuela": {
        "interests": ["dibujar", "leer"],
        "activities": ["pintar con acuarelas", "jugar al fútbol"],
        "frequent_routines": ["preparar la mochila", "tomar desayuno"],
    },
    "juego": {
        "interests": ["rompecabezas", "animales"],
        "activities": ["jugar con bloques", "ordenar juguetes"],
        "frequent_routines": ["merendar", "pasear al perro"],
    },
}


class OllamaTrace(httpx.BaseTransport):
    """Observa respuestas reales de Ollama sin modificar solicitudes."""

    def __init__(self):
        self.calls = []

    def handle_request(self, request):
        inputs = json.loads(json.loads(request.content)["messages"][1]["content"])
        entry = {"input": inputs}
        self.calls.append(entry)
        with httpx.HTTPTransport() as network:
            response = network.handle_request(request)
            response.read()
            body = response.json()
        entry["http_status"] = response.status_code
        entry["done"] = body.get("done")
        entry["output"] = body.get("message", {}).get("content")
        if not response.is_success:
            entry["error"] = body.get("error")
        for field in ("total_duration", "load_duration", "eval_duration"):
            if type(body.get(field)) is int:
                entry[field + "_seconds"] = round(body[field] / 1_000_000_000, 3)
        return response


def measured(response):
    return {
        "http_status": response.status_code,
        "seconds": round(response.elapsed.total_seconds(), 3),
        "result": response.json(),
    }


def save_profile(client, context):
    inputs = {"alias": "Perfil sintético", **context}
    return client.put(API + "/profile", json=inputs).raise_for_status().json()


def exercise_recommendations(client, trace):
    result = {"profiles": {}}
    before = len(trace.calls)
    save_profile(client, {})
    result["profile_without_context"] = measured(client.post(API + "/recommendations"))
    result["empty_context_skips_inference"] = len(trace.calls) == before
    for name, context in CONTEXTS.items():
        save_profile(client, context)
        response = client.post(API + "/recommendations")
        result["profiles"][name] = measured(response)

    options = next((
        (name, case["result"]["suggestions"])
        for name, case in result["profiles"].items()
        if case["result"].get("suggestions")
    ), None)
    if options is None:
        return result

    name, suggestions = options
    result["catalog_before_approval"] = len(client.get(API + "/pictograms").json())
    chosen = suggestions[0]
    payload = {"label": chosen["label"], "external_id": chosen["external_id"], "confirmed": True}
    result["unconfirmed_status"] = client.post(API + "/pictograms", json={**payload, "confirmed": False}).status_code
    approval = client.post(API + "/pictograms", json=payload)
    result["approval"] = measured(approval)
    result["catalog_after_approval"] = len(client.get(API + "/pictograms").json())
    if approval.is_success:
        result["duplicate_approval_status"] = client.post(API + "/pictograms", json=payload).status_code
        save_profile(client, CONTEXTS[name])
        repeat = client.post(API + "/recommendations")
        result["repeat_with_catalogued_suggestion"] = measured(repeat)
        result["approved_reference_repeated"] = any(
            item["external_id"] == chosen["external_id"]
            for item in repeat.json().get("suggestions", [])
        )
    return result


def exercise_routine(client):
    result = {}
    save_profile(client, CONTEXTS["higiene"])
    category = client.post(API + "/categories", json={"name": "Higiene"}).raise_for_status().json()
    search = client.get(API + "/pictograms/search", params={"q": "jabón"}).raise_for_status().json()
    result["catalog_search"] = {"local": len(search["local"]), "remote_status": search["remote_status"]}
    picture = search["local"][0] if search["local"] else None
    if picture is None:
        remote = next((item for item in search["alternatives"] if item["label"].casefold() == "jabón"), None)
        if remote is not None:
            picture = client.post(API + "/pictograms", json={
                "label": "Jabón", "category_ids": [category["id"]], "external_id": remote["external_id"],
                "confirmed": True,
            }).raise_for_status().json()
    if picture is None:
        result["storage_checks"] = "Sin recurso de referencia disponible"
        return result
    result["stored_image_status"] = client.get(picture["image_url"]).status_code
    result["stored_image_source"] = picture["source"]
    result["category_contains_reference"] = any(
        item["id"] == picture["id"]
        for item in client.get(API + "/pictograms", params={"category_id": category["id"]}).json()
    )
    result["catalog_before_proposal"] = len(client.get(API + "/pictograms").json())
    result["proposal"] = measured(client.post(API + "/routines/proposals", json={
        "description": "Lavarse las manos",
    }))
    result["catalog_after_proposal"] = len(client.get(API + "/pictograms").json())
    result["routines_after_proposal"] = len(client.get(API + "/routines").json())
    steps = result["proposal"]["result"].get("steps", [])
    if steps and all(step.get("selected") for step in steps):
        proposed = result["proposal"]["result"]
        name, description = proposed["name"], proposed["description"]
        approved = [
            {
                "order": step["order"], "label": step["label"], "approved": True,
                **({"pictogram_id": step["selected"]["id"]} if step["selected"].get("id") else {
                    "external_id": step["selected"]["external_id"],
                    "pictogram_label": step["selected"]["label"],
                }),
            }
            for step in steps
        ]
        result["confirmation_source"] = "Propuesta con selección en todos los pasos; aprobación de prueba"
    else:
        name, description = "Higiene", "Elegir jabón"
        approved = [{"order": 1, "label": "Elegir jabón", "approved": True, "pictogram_id": picture["id"]}]
        result["confirmation_source"] = "Alternativa manual"
    payload = {"name": name, "description": description, "steps": approved, "confirmed": True}
    saved = client.post(API + "/routines", json=payload).raise_for_status().json()
    result["stored_routine"] = saved
    reference = saved["steps"][0]["pictogram"]["id"]
    result["referential_conflict"] = measured(client.delete(f"{API}/pictograms/{reference}"))
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ollama-url", default="http://127.0.0.1:11434")
    args = parser.parse_args()
    trace = OllamaTrace()
    with tempfile.TemporaryDirectory(prefix="scaa-mvp-") as directory:
        settings = Settings(
            "test", Path(directory), ollama_base_url=args.ollama_url,
            ollama_model=MODEL, ollama_prompt_profile=PROFILE,
        )
        password = prepare(settings)
        app = create_app(settings)
        app.state.generator.transport = trace
        with TestClient(app, base_url="https://testserver") as client:
            login(client, password)
            report = {"model": MODEL, "routine_prompt_profile": PROFILE, "ollama_url": args.ollama_url}
            report["initial_profile_status"] = client.get(API + "/profile").status_code
            report["cu04"] = exercise_recommendations(client, trace)
            report["cu01_cu02_cu03"] = exercise_routine(client)

        with TestClient(create_app(settings), base_url="https://testserver") as client:
            login(client, password)
            saved = report["cu01_cu02_cu03"].get("stored_routine")
            report["restart"] = {
                "health_status": client.get(API + "/health").status_code,
                "profile_preserved": all(
                    client.get(API + "/profile").json()[key] == values
                    for key, values in CONTEXTS["higiene"].items()
                ),
                "routine_preserved": client.get(f"{API}/routines/{saved['id']}").json() == saved if saved else None,
            }
        with sqlite3.connect(settings.database_path) as connection:
            report["sqlite"] = {
                "schema": connection.execute("PRAGMA user_version").fetchone()[0],
                "integrity": connection.execute("PRAGMA integrity_check").fetchone()[0],
                "foreign_key_violations": len(connection.execute("PRAGMA foreign_key_check").fetchall()),
            }
        report["ollama_calls"] = trace.calls
        print(json.dumps(report, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
