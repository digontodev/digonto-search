# To do - Digonto Search

Updated 22 Dec 2026.

- [ ] Test install-mac.sh on a Mac and install.cmd on Windows (Docker Desktop)
- [x] (22 Dec, Claude) Desktop package digonto-search_<v>_amd64.deb: no Docker (SearXNG in /opt/digonto-search/venv),
  127.0.0.1:8888 only, systemd socket = starts at the first search (0.7 s), stops 10 min after the last
  (78 MB while running, 0 while sleeping), Digonto look, digonto-search-switch on|off|status. In apps.list, so
  every DigontoOS ISO has it.
- [ ] Digonto Browser uses http://127.0.0.1:8888/search?q=%s as default search (digonto-browser TODO)
