"""Contrato y persistencia de recomendaciones con proveedores HTTP controlados."""

import json

from fastapi.testclient import TestClient
import httpx
import pytest

from scaa_backend.arasaac import ArasaacClient
from scaa_backend.main import create_app
from scaa_backend.routine_generation import OllamaGenerator
from scaa_backend.settings import Settings
from test_catalog import custom, picture

BASE = "/api/v1"


@pytest.fixture
def setup(tmp_path):
    app = create_app(Settings("test", tmp_path))
    with TestClient(app) as client:
        yield client, app


def test_no_confirmed_context_skips_providers(setup):
    client, app = setup
    app.state.recommendation_generator = None
    assert client.post(BASE + "/recommendations").json() == {
        "suggestions": [], "status": "no_context",
    }
    client.put(BASE + "/profile", json={"alias": "Ejemplo"})
    assert client.post(BASE + "/recommendations").json()["status"] == "no_context"


def test_confirmed_context_dedup_and_explicit_approval(setup):
    client, app = setup
    client.put(BASE + "/profile", json={"alias": "Alias privado", "interests": ["Arte"],
                                        "activities": ["Pintar"], "frequent_routines": ["Leer"]})
    client.post(BASE + "/pictograms", json=custom("Lápiz"))
    calls = []

    def ollama(request):
        payload = json.loads(request.content)
        assert json.loads(payload["messages"][1]["content"]) == {
            "interests": ["Arte"], "activities": ["Pintar"], "frequent_routines": ["Leer"],
        }
        assert payload["format"]["properties"]["labels"]["maxItems"] == 6
        return httpx.Response(200, json={"done": True, "message": {"content": json.dumps(
            {"labels": ["lapiz", "pintar", "PINTAR", "sin imagen", "fallo"]}
        )}})

    def arasaac(request):
        if request.url.host == "static.arasaac.org":
            return httpx.Response(200, content=picture())
        label = request.url.path.rsplit("/", 1)[-1]
        calls.append(label)
        if label == "fallo":
            return httpx.Response(503)
        return httpx.Response(200, json=[
            {"_id": 10, "keywords": [{"keyword": "otro"}]},
            {"_id": 20, "keywords": [{"keyword": "pintura"}, {"keyword": "pintar"}]},
        ])

    app.state.recommendation_generator = OllamaGenerator(
        "http://localhost:11434", "test", 10, transport=httpx.MockTransport(ollama),
    )
    app.state.arasaac = ArasaacClient(httpx.MockTransport(arasaac))
    result = client.post(BASE + "/recommendations").json()
    assert result["status"] == "partial_unavailable"
    assert [item["external_id"] for item in result["suggestions"]] == [20]
    assert sorted(calls) == ["fallo", "pintar", "sin imagen"]
    assert len(client.get(BASE + "/pictograms").json()) == 1
    approval = {"label": "Pintar", "external_id": 20, "confirmed": True}
    assert client.post(BASE + "/pictograms", json=approval).status_code == 201
    assert client.post(BASE + "/recommendations").json()["suggestions"] == []


@pytest.mark.parametrize("failure,status", [("bad", 502), ("timeout", 504), ("offline", 503)])
def test_ollama_errors_leave_catalog_unchanged(setup, failure, status):
    client, app = setup
    client.put(BASE + "/profile", json={"alias": "Ejemplo", "interests": ["Arte"]})

    def ollama(request):
        if failure == "timeout":
            raise httpx.ReadTimeout("timeout", request=request)
        if failure == "offline":
            return httpx.Response(503)
        return httpx.Response(200, json={"done": True, "message": {"content": '{"labels":[42]}'}})

    app.state.recommendation_generator = OllamaGenerator(
        "http://localhost:11434", "test", 10, transport=httpx.MockTransport(ollama),
    )
    assert client.post(BASE + "/recommendations").status_code == status
    assert client.get(BASE + "/pictograms").json() == []
