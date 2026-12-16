"""Comprueba por API las selecciones técnicas de OE1/OE2 con ARASAAC y SQLite temporal."""

import base64
from hashlib import sha256
from io import BytesIO
import json
from pathlib import Path
import tempfile

from fastapi.testclient import TestClient
from PIL import Image, ImageDraw

from probe_mvp import API
from scaa_backend.main import create_app
from scaa_backend.settings import Settings


def synthetic_image():
    image = Image.new("RGB", (160, 160), "white")
    ImageDraw.Draw(image).polygon([(45, 40), (115, 40), (105, 123), (55, 123)],
                                  fill="#2f80b7", outline="#16415c", width=4)
    data = BytesIO()
    image.save(data, format="PNG")
    return data.getvalue()


def run():
    directory = Path(__file__).parent
    tasks = json.loads((directory / "tasks.json").read_text())
    decisions = json.loads((directory / "confirmed-selections.json").read_text())
    report = {"pictograms": {}, "routines": {}, "scope": "Confirmación técnica por API, sin interacción de iPad"}
    with tempfile.TemporaryDirectory(prefix="scaa-oe-confirm-") as storage:
        for case in tasks["pictograms"]:
            case_id = case["id"]
            app = create_app(Settings("test", Path(storage) / case_id))
            with TestClient(app) as api:
                category = api.post(API + "/categories", json={"name": "Categoría de prueba"})
                category_id = category.raise_for_status().json()["id"]
                payload = {"confirmed": True, "label": case["label"], "category_ids": [category_id]}
                if case_id in decisions["pictograms"]:
                    payload["external_id"] = decisions["pictograms"][case_id][0]
                else:
                    payload["image_base64"] = base64.b64encode(synthetic_image()).decode()
                confirmation = api.post(API + "/pictograms", json=payload).raise_for_status()
                stored = confirmation.json()
                image = api.get(stored["image_url"]).raise_for_status()
                filtered = api.get(API + "/pictograms", params={"category_id": category_id}).json()
                report["pictograms"][case_id] = {
                    "approval_status": confirmation.status_code, "source": stored["source"],
                    "external_id": stored["external_id"], "label": stored["label"],
                    "listed_in_category": filtered == [stored], "image_sha256": sha256(image.content).hexdigest(),
                }

        for case in tasks["routines"]:
            case_id = case["id"]
            app = create_app(Settings("test", Path(storage) / case_id))
            with TestClient(app) as api:
                api.put(API + "/profile", json={"alias": "Perfil sintético"}).raise_for_status()
                planned = decisions["routines"][case_id]
                checked = {}
                for label, identifier, _, alternate in planned:
                    result = api.get(API + "/pictograms/search", params={"q": label, "alternatives": True})
                    matches = result.raise_for_status().json()
                    if not any(item["external_id"] == identifier for item in [*matches["local"], *matches["alternatives"]]):
                        fallback = api.get(API + "/pictograms/search",
                                           params={"q": alternate, "alternatives": True})
                        assert any(item["external_id"] == identifier for item in (
                            fallback.raise_for_status().json()["alternatives"]
                        )), (case_id, label, identifier, alternate)
                        checked[label] = {"external_id": identifier, "initial_literal_found": False,
                                          "alternative_query": alternate}
                    else:
                        checked[label] = {"external_id": identifier, "initial_literal_found": True}
                steps = [{"order": index, "label": label, "external_id": identifier,
                          "pictogram_label": pictogram_label, "approved": True}
                         for index, (label, identifier, pictogram_label, _) in enumerate(planned, 1)]
                confirmation = api.post(API + "/routines", json={
                    "name": case["description"], "description": "", "steps": steps, "confirmed": True,
                }).raise_for_status()
                stored = confirmation.json()
                restored = api.get(f'{API}/routines/{stored["id"]}').raise_for_status()
                report["routines"][case_id] = {
                    "confirmation_status": confirmation.status_code,
                    "retrieval_status": restored.status_code,
                    "steps": [{"order": step["order"], "label": step["label"],
                               "external_id": step["pictogram"]["external_id"]}
                              for step in restored.json()["steps"]],
                }
                report["routines"][case_id]["manual_search"] = checked
    print(json.dumps(report, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    run()
