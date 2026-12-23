# BusNow roadmap

BusNow is a mobile-friendly Karachi bus tracking web app for passengers, drivers
and admins. Theme: red `#C8102E` and blue `#0B4F9C` on white. All seeded data and
simulated buses are labelled **DEMO**; stop locations are approximate. There is
no official Karachi tracking API, so none is invented, and ETAs show
"unavailable" until reliable data exists.

## Milestone 1 — Passenger app and map ✅ (built, awaiting review)
- Home: From/To stop search, route list, live map preview, report entry point.
- Search results: direct routes and one-change journeys.
- Route detail: Leaflet/OpenStreetMap map, coloured line, stop timeline, direction toggle, approaching DEMO buses.
- Full-screen live map with route filter and bus details.
- Favourites (routes and stops) and problem reports, both stored on the device for now.
- Data: `src/data/demo-network.ts` (routes/stops) and `src/data/demo-buses.ts` (clock-based simulation).

## Milestone 2 — Database and network API
- Netlify Database (Postgres + Drizzle) tables: routes, stops, route_stops (ordered), buses, drivers, trips, positions, reports.
- Seed the three DEMO routes (R9, R2, Green Line) with `is_demo` flags.
- Server routes to read routes/stops; passenger screens load from them instead of the fixtures file.

## Milestone 3 — Live positions feed
- `GET /api/positions?route=` returning the latest position per active trip (real driver GPS) plus DEMO simulated buses, each clearly flagged.
- Passenger hook (`useLiveBuses`) polls this endpoint every few seconds.
- Stale-position handling (hide/grey buses not updated recently). ETA stays "unavailable".

## Milestone 4 — Login (Netlify Identity) and roles
- Enable Netlify Identity; roles `driver` and `admin`.
- Login page and protected `/driver` and `/admin` areas; server-side role checks on every write.

## Milestone 5 — Driver app
- Driver login, choose assigned bus/route, Start Trip / End Trip.
- Browser geolocation shared **only while a trip is active**, posted every ~10 s; stops immediately on End Trip or when the page closes.
- Clear on-screen indicator while location is being shared.

## Milestone 6 — Admin console
- CRUD for buses, routes, stops (map pin placement) and drivers (invite + assign role).
- Reports inbox with status (new / in review / resolved).
- Passenger problem reports and favourites move from device storage to the database (favourites optional, for signed-in passengers).

## Milestone 7 — Polish
- PWA install + offline route/stop cache, Urdu language option, accessibility pass, rate limiting on report submissions.
