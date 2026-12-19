# SMEDS Console – React pages

React pages that replace the legacy DHTMLX screens, built into `smeds-console.war` and served at `/app/`.

## Develop

1. Run WildFly 39 with smeds-console deployed, and sign in at http://localhost.
2. In this folder: `npm ci` (first time), then `npm run dev`.
3. Open http://localhost:5173/app/ — calls to `/api` and `/restricted` go to WildFly, so the same sign-in applies.

Set `SMEDS_WILDFLY_URL` if WildFly is not at http://localhost.

## Build

`mvn package` in `smeds-console` builds these pages (Node is downloaded into `frontend/node` on first run) and places them in the war under `/app/`.

## Layout

- `src/theme` – Mantine theme: SMEDS colours, type and spacing
- `src/api` – calls to the console API (`/api`)
- `src/lib` – formatting and validation helpers
- `src/pages` – pages, one folder per application as they are ported
