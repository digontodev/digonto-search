#!/bin/bash
# =============================================================================
#  Digonto Search - your own private search engine (SearXNG) on a Debian 13 / Ubuntu server
#    curl -fsSL https://github.com/digontodev/digonto-search/releases/latest/download/install.sh | sudo bash
#    sudo bash install.sh            install or update (from the unpacked release)
#    sudo bash install.sh remove     remove (keeps /opt/searxng/settings.yml)
#  Mac: install-mac.sh · Windows: install.cmd
#  Listens only on 127.0.0.1:8888. Reach it from other devices through an HTTPS front door
#  (the Digonto home server serves it on https://SERVER:8443).
#  The Digonto home server script (digonto-server-setup.sh, step "searx") does the same with these settings.
# =============================================================================
set -euo pipefail
[ "$(id -u)" = 0 ] || { echo "Run as root: sudo bash install.sh"; exit 1; }
HERE=$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || pwd)
if [ ! -f "$HERE/settings.yml" ]; then        # run straight from the internet: take the settings from the release
  HERE=$(mktemp -d); trap 'rm -rf "$HERE"' EXIT
  curl -fsSL https://github.com/digontodev/digonto-search/releases/latest/download/settings.yml -o "$HERE/settings.yml"
fi
D=/opt/searxng
if [ "${1:-}" = remove ]; then
  docker rm -f searxng >/dev/null 2>&1 || true
  echo "Digonto Search removed (settings kept in $D)."; exit 0
fi
command -v docker >/dev/null || { apt-get update -q && DEBIAN_FRONTEND=noninteractive apt-get install -y docker.io; }
command -v openssl >/dev/null || apt-get install -y openssl
mkdir -p "$D"
if [ ! -f "$D/settings.yml" ]; then
  sed "s/__SECRET__/$(openssl rand -hex 32)/" "$HERE/settings.yml" > "$D/settings.yml"
  chmod 644 "$D/settings.yml"
else
  echo "Keeping your $D/settings.yml (delete it to start from the Digonto settings again)."
fi
docker pull -q searxng/searxng:latest >/dev/null
docker rm -f searxng >/dev/null 2>&1 || true
docker run -d --name searxng --restart unless-stopped -p 127.0.0.1:8888:8080 \
  -v "$D":/etc/searxng:rw --cap-drop ALL --cap-add CHOWN --cap-add SETGID --cap-add SETUID \
  searxng/searxng:latest >/dev/null
for _ in $(seq 1 30); do curl -fs "http://127.0.0.1:8888/search?q=debian&format=json" >/dev/null && break; sleep 2; done
if curl -fs "http://127.0.0.1:8888/search?q=debian&format=json" >/dev/null; then
  echo "Digonto Search runs on http://127.0.0.1:8888"
else
  echo "Not answering yet - check: docker logs searxng"; exit 1
fi
