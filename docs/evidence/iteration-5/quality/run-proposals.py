"""Sonda de OE1/OE2 sobre API, Ollama y ARASAAC con catálogo temporal vacío."""

import argparse
import json
import sys
from pathlib import Path
import tempfile

from fastapi.testclient import TestClient
import httpx

from probe_mvp import API, MODEL, PROFILE, OllamaTrace, measured
from scaa_backend.main import create_app
from scaa_backend.settings import Settings


def compact(item):
    return {key: item[key] for key in ("external_id", "label")}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ollama-url", default="http://127.0.0.1:11445")
    args = parser.parse_args()
    tasks = json.loads(Path(__file__).with_name("tasks.json").read_text())
    trace = OllamaTrace()

    with httpx.Client(base_url=args.ollama_url, timeout=60, trust_env=False) as ollama:
        version = ollama.get("/api/version").raise_for_status().json()["version"]
        ollama.post("/api/generate", json={"model": MODEL, "keep_alive": "10m"}).raise_for_status()
        active = next(model for model in ollama.get("/api/ps").raise_for_status().json()["models"]
                      if model["name"] == MODEL)
    with tempfile.TemporaryDirectory(prefix="scaa-quality-") as storage:
        app = create_app(Settings("test", Path(storage), ollama_base_url=args.ollama_url,
                                  ollama_model=MODEL, ollama_prompt_profile=PROFILE))
        app.state.generator.transport = trace
        result = {
            "model": MODEL, "profile": PROFILE, "ollama_version": version, "model_preloaded": True,
            "model_digest": active["digest"], "vram_bytes": active["size_vram"],
            "pictograms": {}, "routines": {}, "lookup_for_manual_corrections": {},
        }
        with TestClient(app) as client:
            client.put(API + "/profile", json={"alias": "Perfil sintético"}).raise_for_status()
            for case in tasks["pictograms"]:
                if "queries" in case:
                    search = measured(client.get(API + "/pictograms/search", params={"q": case["queries"][0]}))
                    search["result"]["alternatives"] = [compact(item) for item in search["result"]["alternatives"]]
                    result["pictograms"][case["id"]] = search
            for case in tasks["routines"]:
                run = measured(client.post(API + "/routines/proposals", json={"description": case["description"]}))
                run["ollama"] = trace.calls[-1]
                result["routines"][case["id"]] = run
                print(f'{case["id"]} HTTP {run["http_status"]}', file=sys.stderr, flush=True)
            for query in dict.fromkeys(step["query"] for case in tasks["routines"] for step in case["steps"]):
                lookup = measured(client.get(API + "/pictograms/search", params={"q": query}))
                lookup["result"]["alternatives"] = [compact(item) for item in lookup["result"]["alternatives"]]
                result["lookup_for_manual_corrections"][query] = lookup
            result["retained_catalog_count"] = len(client.get(API + "/pictograms").json())
            result["retained_routine_count"] = len(client.get(API + "/routines").json())
        print(json.dumps(result, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
