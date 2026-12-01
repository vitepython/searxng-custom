# SearXNG with the JSON API enabled, packaged for Azure Container Apps.

Upstream `docker.io/searxng/searxng:latest` ships `search.formats: [html]` in its
default `settings.yml`. The JSON API is therefore disabled and every request to
`/search?...&format=json` answers **403 Forbidden**.

Hermes Agent's web backend (`web.backend: searxng`) consumes exactly that JSON
endpoint, so it cannot use a stock SearXNG image. This image bakes in a
`settings.yml` that enables `json` alongside `html`.

Contents:

| File | Purpose |
|---|---|
| `Dockerfile` | Extends the upstream image; copies config into `/etc/searxng`. |
| `settings.yml` | Enables `json` output, sets `contact_url`, disables the limiter. |
| `limiter.toml` | Bot-detection defaults; silences a startup warning. |

## Required runtime environment

| Variable | Required | Notes |
|---|---|---|
| `SEARXNG_SECRET` | **Yes** | SearXNG **refuses to boot** while `secret_key` is still the `ultrasecretkey` placeholder. No value is baked into the image on purpose — inject it from your secret store. |

The container listens on **8080**. Set the Container App ingress target port to
8080.

## Verify

```bash
curl -s -o /dev/null -w '%{http_code}\n' \
  "https://<your-host>/search?q=test&format=json"
# expect: 200
```

A `403` means the request reached a stock image, or `formats` lost `json`.

## Build locally

```bash
podman build -t searxng-custom:test .
podman run -d --name sx -p 18080:8080 -e SEARXNG_SECRET=devsecret ./  # or the image tag
curl -s -o /dev/null -w '%{http_code}\n' 'http://127.0.0.1:18080/search?q=test&format=json'
```

## Deploy to Azure Container Apps

```bash
az containerapp update -n searxng -g <resource-group> \
  --image ghcr.io/vitepython/searxng-custom:latest \
  --set-env-vars SEARXNG_SECRET=secretref:searxng-secret
```

Updating the image creates a new revision. Custom domain bindings and the
managed certificate live on the ingress configuration and survive an image
change, but the app will cold-start once.
