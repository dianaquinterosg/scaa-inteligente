"""Sonda de CU04 con SQLite temporal y ARASAAC real."""

import argparse
import json
from pathlib import Path
import tempfile
from time import perf_counter

from fastapi.testclient import TestClient

from scaa_backend.main import create_app
from scaa_backend.settings import Settings
from synthetic_admin import login, prepare


class FixedVocabulary:
    def generate_structured(self, _prompt, _context, response_model, _limit):
        return response_model(labels=["pintar", "leer"])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ollama-url", default="http://127.0.0.1:11434")
    parser.add_argument("--arasaac-only", action="store_true", help="Usar vocabulario fijo para aislar ARASAAC.")
    args = parser.parse_args()
    with tempfile.TemporaryDirectory(prefix="scaa-cu04-") as directory:
        settings = Settings(
            "test", Path(directory), ollama_base_url=args.ollama_url,
            ollama_model="qwen3:4b-instruct", ollama_prompt_profile="linguistic",
        )
        password = prepare(settings)
        app = create_app(settings)
        if args.arasaac_only:
            app.state.recommendation_generator = FixedVocabulary()
        with TestClient(app, base_url="https://testserver") as client:
            login(client, password)
            client.put("/api/v1/profile", json={
                "alias": "Perfil de prueba",
                "interests": ["dibujar", "leer"],
                "activities": ["pintar", "jugar al fútbol"],
                "frequent_routines": ["tomar desayuno"],
            }).raise_for_status()
            start = perf_counter()
            response = client.post("/api/v1/recommendations")
            report = {
                "scenario": "ARASAAC real con vocabulario fijo" if args.arasaac_only else "Ollama y ARASAAC reales",
                "model": None if args.arasaac_only else "qwen3:4b-instruct",
                "http_status": response.status_code,
                "seconds": round(perf_counter() - start, 3),
                "result": response.json(),
                "catalog_count_before_approval": len(client.get("/api/v1/pictograms").json()),
            }
            suggestions = report["result"].get("suggestions", [])
            if suggestions:
                candidate = suggestions[0]
                approval = client.post("/api/v1/pictograms", json={
                    "label": candidate["label"], "external_id": candidate["external_id"], "confirmed": True,
                })
                report["approval_status"] = approval.status_code
                if approval.is_success:
                    image = client.get(approval.json()["image_url"])
                    report["stored_image_status"] = image.status_code
                    report["stored_image_bytes"] = len(image.content)
                report["catalog_count_after_approval"] = len(client.get("/api/v1/pictograms").json())
            print(json.dumps(report, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
