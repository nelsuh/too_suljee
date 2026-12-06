# Тооны сүлжээ

Math crossword with 300+ levels. `index.html` is the whole game; `server.js` serves it
and settles paid hints (Usion wallet receipts must be settled or they refund in 72h).

- Run locally: `node server.js 8796` → http://localhost:8796 (`#level-20` or `?level=20` opens a level)
- Deploy: push to `main` → GitHub Actions builds `ghcr.io/nelsuh/too_suljee:latest` → the game
  host pulls it within a minute (`usion-autodeploy@too-suljee`). Server-side files are in `deploy/`.
- Hard levels use seeds found offline (`DEEP_SEED` in `index.html`). If the generator code changes,
  those seeds must be searched again.
