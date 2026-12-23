# BusNow — Karachi bus tracking (DEMO)

BusNow is a mobile-friendly web app for finding Karachi bus routes and following
buses on a live map. This version is the passenger experience: From/To search,
route list, route details with stops, a Leaflet + OpenStreetMap map with
coloured route lines, favourites and problem reports.

**All data is DEMO.** The three routes (R9 Gulshan-e-Hadeed – Tower, R2 Power
House – Indus Hospital via NIPA and Shah Faisal Colony, and Green Line Surjani –
Numaish) use approximate stop locations, and the buses on the map are
simulated. Karachi has no official tracking API, so BusNow does not pretend to
have one: arrival times are shown as "unavailable".

## Tech
- TanStack Start (React 19, TanStack Router), Vite, Tailwind CSS 4, shadcn/ui
- Leaflet with OpenStreetMap tiles
- Deployed on Netlify

## Run locally
```bash
pnpm install
netlify dev   # or: pnpm dev
```

## Roadmap
Next up: Netlify Database for routes/stops/buses/reports, a live positions
feed, Netlify Identity login, the driver app (Start/End Trip with GPS shared
only during a trip) and the admin console. See [PLAN.md](PLAN.md).
