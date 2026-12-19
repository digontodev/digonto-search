# CONTEXT – Digonto Search

> Read this first. Status and open work are in [PROJECT_NOTES.md](PROJECT_NOTES.md).

## What it is
**Digonto Search** – the Digonto private search engine: SearXNG (Docker image `searxng/searxng`) with our settings.
Public repo of the Digonto programs (GitHub org **digontodev**). Not a desktop app: it runs on the home server.

## Where it runs
- Home server (`digonto-server-setup.sh`, step `searx`): container `searxng` on 127.0.0.1:8888, settings in
  /opt/searxng/settings.yml; HTTPS front door in the home portal on **:8443** (Digonto CA). Firewall opens 8443.
- Digonto AI: `SEARX_URL=http://127.0.0.1:8888`, tool `web_search` (format=json).
- Digonto Browser / DigontoOS: default search `https://<server>:8443/search?q=%s`.

## Rules
- `settings.yml` here is the source of truth; the server script carries the same text. Change both together.
- Private instance: listen on 127.0.0.1 only; never open 8888 to the internet.
- Keep `formats: [html, json]` (Digonto AI needs json).

## Release
Raise `VERSION`, push, Actions → Release → Run workflow.
