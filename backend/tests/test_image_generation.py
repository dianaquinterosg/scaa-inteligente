import asyncio
import base64
import json

from admin_support import admin_client
import httpx
import pytest

from scaa_backend.image_generation import ImageGenerationError, LocalImageGenerator
from scaa_backend.main import create_app
from scaa_backend.settings import Settings
from test_catalog import picture

CATALOG = "/api/v1/pictograms"


def test_proposal_is_opt_in_and_does_not_write_until_approval(tmp_path):
    app = create_app(Settings("test", tmp_path))
    calls = []

    def provider(request):
        calls.append(request.url.path)
        if request.method == "POST":
            assert "botella" in json.loads(request.content)["prompt"]
            return httpx.Response(202, json={"id": "job_test"})
        return httpx.Response(200, json={
            "status": "completed", "result": {"images": [{"b64_json": base64.b64encode(picture()).decode()}]},
        })

    with admin_client(app) as client:
        assert client.post(CATALOG + "/generate", json={"label": "botella"}).status_code == 503
        app.state.image_generator = LocalImageGenerator("http://127.0.0.1:1234", 5, httpx.MockTransport(provider))
        proposal = client.post(CATALOG + "/generate", json={"label": "botella"}).json()
        assert calls == ["/sdcpp/v1/img_gen", "/sdcpp/v1/jobs/job_test"]
        assert client.get(CATALOG).json() == []
        assert not app.state.catalog.directory.exists() or not list(app.state.catalog.directory.iterdir())
        assert client.post(CATALOG, json={**proposal, "confirmed": False}).status_code == 422
        assert client.post(CATALOG, json={
            **proposal, "confirmed": True, "generation_proof": "a" * 64,
        }).status_code == 422
        approval = client.post(CATALOG, json={**proposal, "label": "Botella de agua", "confirmed": True})
        assert approval.status_code == 201
        item = approval.json()
        assert item["source"] == "AI" and item["generation_provider"] == "stable-diffusion.cpp"
        assert client.get(item["image_url"]).content == picture()
        assert client.get(CATALOG).json() == [item]


@pytest.mark.parametrize("disconnect,status", [(True, 499), (False, 504)])
def test_connector_cancels_jobs_on_disconnect_and_timeout(disconnect, status):
    calls = []

    async def provider(request):
        calls.append(request.url.path)
        if request.url.path.endswith("/img_gen"):
            return httpx.Response(202, json={"id": "job_queued"})
        return httpx.Response(200, json={"status": "queued"})

    async def disconnected():
        return disconnect

    async def generate():
        adapter = LocalImageGenerator("http://127.0.0.1:1234", 0.05, httpx.MockTransport(provider))
        with pytest.raises(ImageGenerationError) as caught:
            await adapter.generate("agua", disconnected)
        assert caught.value.status == status

    asyncio.run(generate())
    assert calls[-1] == "/sdcpp/v1/jobs/job_queued/cancel"


def test_invalid_generated_bytes_are_rejected(tmp_path):
    app = create_app(Settings("test", tmp_path))

    def provider(request):
        if request.method == "POST":
            return httpx.Response(202, json={"id": "job_test"})
        return httpx.Response(200, json={"status": "completed", "result": {"images": [{"b64_json": "YQ=="}]}})

    app.state.image_generator = LocalImageGenerator("http://localhost:1234", 5, httpx.MockTransport(provider))
    with admin_client(app) as client:
        assert client.post(CATALOG + "/generate", json={"label": "agua"}).status_code == 502
        assert client.get(CATALOG).json() == []


def test_image_generator_is_loopback_only():
    with pytest.raises(ValueError):
        LocalImageGenerator("http://example.com:1234", 5)
