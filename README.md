# Digonto Search

Your own **private search engine** – [SearXNG](https://github.com/searxng/searxng) with the Digonto settings.
It asks Google, Bing, DuckDuckGo, Wikipedia and many more for you and shows the results without ads and without
tracking: the search sites only see your server, never you.

Used by:
- **Digonto Browser** and DigontoOS as the default search,
- **Digonto AI** (its `web_search` tool reads the JSON results),
- any browser: add `https://SERVER:8443/search?q=%s` as a search engine.

## Install
| System | How |
|---|---|
| **DigontoOS** | already installed and on - Settings → Privacy switches it on or off |
| Debian 13 PC (desktop) | download `digonto-search_<version>_amd64.deb` from [Releases](https://github.com/digontodev/digonto-search/releases/latest), then `sudo apt install ./digonto-search_*_amd64.deb` - no Docker, runs on this PC only, starts at the first search and stops 10 minutes after the last |
| Linux server (Debian 12+ / Ubuntu 22.04+, Docker) | `curl -fsSL https://github.com/digontodev/digonto-search/releases/latest/download/install.sh \| sudo bash` |
| macOS (Apple chip or Intel) | `curl -fsSL https://github.com/digontodev/digonto-search/releases/latest/download/install-mac.sh \| bash` |
| Windows 10/11 | download **install.cmd** from the [Releases page](https://github.com/digontodev/digonto-search/releases/latest) and double-click it |

Mac and Windows run it in **Docker Desktop** (SearXNG needs Linux; Docker Desktop brings a small one along). The
installers set it up (Homebrew / winget) or open its download page.

Then search on **http://127.0.0.1:8888** – add `http://127.0.0.1:8888/search?q=%s` to your browser as a search engine.
To remove it (settings stay): add `remove` (`... | sudo bash -s remove`, `... | bash -s remove`, `install.cmd remove`).

On the Digonto home server it is already part of `digonto-server-setup.sh` (step `searx`, HTTPS on port **8443**).
On a server, keep it private: put an HTTPS front door before it, home network or VPN only.

## Files
- `local/digonto-search-front` + `packaging/` – the desktop package: the front door on 127.0.0.1:8888 (systemd
  socket: starts SearXNG at the first search, gives it the Digonto look, stops it after 10 idle minutes),
  `digonto-search-switch on|off|status`, `packaging/build-deb.sh` (built on Debian 13 by the Release workflow).
- `settings.yml` – the Digonto settings (private instance, no rate limit, image proxy, JSON output, light/dark).
- `install.sh` (Linux), `install-mac.sh` (macOS), `install.ps1` + `install.cmd` (Windows) – install / update / remove.

Free and open source: AGPL-3.0-or-later, like SearXNG itself. Part of the [Digonto](https://digonto.dev) programs.
