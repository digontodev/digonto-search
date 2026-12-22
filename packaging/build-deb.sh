#!/bin/bash
# Builds dist/digonto-search_<version>_<amd64|arm64>.deb (the architecture of the machine it runs on) - run as root on Debian 13 (GitHub Actions uses a
# debian:trixie container). SearXNG and its Python libraries go into /opt/digonto-search/venv: no Docker.
#   SEARXNG_REF=<commit or branch>   which SearXNG to package (default: master, the commit is recorded)
set -euo pipefail
cd "$(dirname "$0")/.."
SRC=$PWD
V=$(cat VERSION)
REF=${SEARXNG_REF:-master}
OPT=/opt/digonto-search
export DEBIAN_FRONTEND=noninteractive
if command -v apt-get >/dev/null && [ "${SKIP_APT:-}" != 1 ]; then
  apt-get update -q
  apt-get install -y -q --no-install-recommends python3 python3-venv python3-dev git ca-certificates \
      build-essential libxml2-dev libxslt1-dev zlib1g-dev libffi-dev libssl-dev dpkg-dev
fi
rm -rf "$OPT" /tmp/searxng-src
git clone -q https://github.com/searxng/searxng /tmp/searxng-src
git -C /tmp/searxng-src checkout -q "$REF"
SX=$(git -C /tmp/searxng-src rev-parse --short HEAD)
mkdir -p "$OPT/bin" "$OPT/share"
python3 -m venv "$OPT/venv"
"$OPT/venv/bin/pip" install -q -U pip setuptools wheel pyyaml msgspec typing_extensions
"$OPT/venv/bin/pip" install -q -r /tmp/searxng-src/requirements.txt
"$OPT/venv/bin/pip" install -q --use-pep517 --no-build-isolation /tmp/searxng-src
# smaller: no pip caches, no test files
find "$OPT/venv" -type d -name tests -prune -exec rm -rf {} + 2>/dev/null || true
rm -rf "$OPT/venv/share"
# check: SearXNG's web app loads with our settings (engine warnings are normal)
SEARXNG_SETTINGS_PATH=$SRC/packaging/settings-local.yml SEARXNG_SECRET=build-check \
  "$OPT/venv/bin/python3" -c "import searx.webapp; print('SearXNG loads')" 2>/dev/null
install -m 755 local/digonto-search-front packaging/digonto-search-setup "$OPT/bin/"
install -m 644 local/digonto-search.svg packaging/settings-local.yml "$OPT/share/"
echo "Digonto Search $V - SearXNG $SX ($(date -u +%F))" > "$OPT/share/VERSION"

P=$(mktemp -d)/pkg
mkdir -p "$P/opt" "$P/usr/lib/systemd/system" "$P/usr/bin" "$P/usr/share/applications" \
         "$P/usr/share/icons/hicolor/scalable/apps" "$P/DEBIAN"
cp -a "$OPT" "$P/opt/"
install -m 644 packaging/digonto-search.socket packaging/digonto-search.service "$P/usr/lib/systemd/system/"
install -m 755 packaging/digonto-search-switch "$P/usr/bin/"
install -m 644 packaging/digonto-search.desktop "$P/usr/share/applications/"
install -m 644 local/digonto-search.svg "$P/usr/share/icons/hicolor/scalable/apps/digonto-search.svg"
install -m 755 packaging/debian/postinst packaging/debian/prerm packaging/debian/postrm "$P/DEBIAN/"
ARCH=$(dpkg --print-architecture)
PYV=$(python3 -c 'import sys;print(f"{sys.version_info[0]}.{sys.version_info[1]}")')
PYN=$(python3 -c 'import sys;print(f"{sys.version_info[0]}.{sys.version_info[1]+1}")')
cat > "$P/DEBIAN/control" <<CTRL
Package: digonto-search
Version: $V
Architecture: $ARCH
Maintainer: Digonto <hello@digonto.dev>
Depends: python3 (>= $PYV), python3 (<< $PYN), systemd, xdg-utils
Section: web
Priority: optional
Homepage: https://github.com/digontodev/digonto-search
Installed-Size: $(du -sk "$P" | cut -f1)
Description: Digonto Search - private web search that runs on this PC
 SearXNG with the Digonto look on http://127.0.0.1:8888, only reachable from this PC. It asks
 Google, Bing, DuckDuckGo, Wikipedia and more for you, without ads and without tracking.
 It starts at the first search and stops itself 10 minutes after the last one.
 Includes SearXNG $SX (AGPL-3.0-or-later).
CTRL
mkdir -p "$SRC/dist"
dpkg-deb --root-owner-group -Zxz -b "$P" "$SRC/dist/digonto-search_${V}_${ARCH}.deb" >/dev/null
ls -la "$SRC/dist/digonto-search_${V}_${ARCH}.deb"
