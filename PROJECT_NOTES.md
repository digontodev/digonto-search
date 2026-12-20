# PROJECT NOTES – Digonto Search

## Status
- **1.0.0 (19 Dec 2026)** – settings + installer, first release. Same settings as the home server script.

- **20 Dec 2026** – Digonto look: the home server's HTTPS front door (:8443, `portal.py` in the server script) swaps
  SearXNG's logo and favicon for ours, adds our colours (light + dark) and our footer. SearXNG itself stays untouched,
  so updates keep working. The footer keeps the Source and SearXNG (AGPL) links – the licence asks for them.

## Next
- Digonto Browser: default search engine = `https://<server>:8443/search?q=%s` (apps chat).
- Optional: Digonto look for the result page (theme), only if it stays simple to update.
