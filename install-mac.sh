#!/bin/bash
# =============================================================================
#  Digonto Search - your own private search engine (SearXNG) on a Mac (Apple chip or Intel)
#    curl -fsSL https://github.com/digontodev/digonto-search/releases/latest/download/install-mac.sh | bash
#    ... | bash -s remove        remove (keeps your settings)
#  Runs in Docker Desktop (SearXNG needs Linux; Docker Desktop gives it a small Linux inside the Mac).
#  Then search on http://127.0.0.1:8888 - add it to your browser as search engine:
#    http://127.0.0.1:8888/search?q=%s
# =============================================================================
set -euo pipefail
D="$HOME/Library/Application Support/Digonto Search"
say(){ printf '\033[1;35m==>\033[0m %s\n' "$*"; }
die(){ printf '\033[31mERROR: %s\033[0m\n' "$*" >&2; exit 1; }
[ "$(uname -s)" = Darwin ] || die "this is the Mac installer (Linux: install.sh, Windows: install.cmd)"
export PATH="$PATH:/usr/local/bin:/opt/homebrew/bin:/Applications/Docker.app/Contents/Resources/bin"

if [ "${1:-}" = remove ]; then
  docker rm -f searxng >/dev/null 2>&1 || true
  say "Digonto Search removed (settings kept in $D)."; exit 0
fi

if ! command -v docker >/dev/null; then
  if command -v brew >/dev/null; then
    say "Installing Docker Desktop (Homebrew)"
    brew install --cask docker
  else
    open "https://www.docker.com/products/docker-desktop/"
    die "Digonto Search needs Docker Desktop. Install it from the page that just opened, start it once, then run this again."
  fi
fi
if ! docker info >/dev/null 2>&1; then
  say "Starting Docker Desktop …"
  open -a Docker || true
  for _ in $(seq 1 90); do docker info >/dev/null 2>&1 && break; sleep 2; done
  docker info >/dev/null 2>&1 || die "Docker Desktop did not start. Open it once (accept its terms), then run this again."
fi

mkdir -p "$D"
if [ ! -f "$D/settings.yml" ]; then
  say "The Digonto settings"
  curl -fsSL https://github.com/digontodev/digonto-search/releases/latest/download/settings.yml -o "$D/settings.tmp"
  sed "s/__SECRET__/$(openssl rand -hex 32)/" "$D/settings.tmp" > "$D/settings.yml"; rm -f "$D/settings.tmp"
else
  say "Keeping your settings ($D/settings.yml)"
fi
say "Getting SearXNG"
docker pull -q searxng/searxng:latest >/dev/null
docker rm -f searxng >/dev/null 2>&1 || true
docker run -d --name searxng --restart unless-stopped -p 127.0.0.1:8888:8080 \
  -v "$D":/etc/searxng:rw --cap-drop ALL --cap-add CHOWN --cap-add SETGID --cap-add SETUID \
  searxng/searxng:latest >/dev/null
for _ in $(seq 1 40); do curl -fs "http://127.0.0.1:8888/search?q=test&format=json" >/dev/null && break; sleep 2; done
if curl -fs "http://127.0.0.1:8888/" >/dev/null; then
  say "Digonto Search runs on http://127.0.0.1:8888"
  echo "   Browser search engine: http://127.0.0.1:8888/search?q=%s"
  echo "   It starts again with Docker Desktop (Docker Desktop > Settings > General > Start when you sign in)."
else
  die "not answering yet - check: docker logs searxng"
fi
