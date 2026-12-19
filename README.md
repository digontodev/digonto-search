# Digonto Search

Your own **private search engine** – [SearXNG](https://github.com/searxng/searxng) with the Digonto settings.
It asks Google, Bing, DuckDuckGo, Wikipedia and many more for you and shows the results without ads and without
tracking: the search sites only see your server, never you.

Used by:
- **Digonto Browser** and DigontoOS as the default search,
- **Digonto AI** (its `web_search` tool reads the JSON results),
- any browser: add `https://SERVER:8443/search?q=%s` as a search engine.

## Install
On the Digonto home server it is already part of `digonto-server-setup.sh` (step `searx`, HTTPS on port **8443**).
On any other Debian 13 / Ubuntu server:

```
sudo bash install.sh          # SearXNG in Docker on 127.0.0.1:8888, these settings, a new secret key
sudo bash install.sh remove
```

Put an HTTPS front door before it (the Digonto home server's portal does this on :8443). Keep it private: home
network or VPN only.

## Files
- `settings.yml` – the Digonto settings (private instance, no rate limit, image proxy, JSON output, light/dark).
- `install.sh` – install / update / remove.

Free and open source: AGPL-3.0-or-later, like SearXNG itself. Part of the [Digonto](https://digonto.dev) programs.
