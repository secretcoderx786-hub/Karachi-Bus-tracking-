# BusNow roadmap

BusNow is a mobile-friendly Karachi bus tracking prototype for passengers, drivers, and admins. The product keeps its red `#C8102E`, blue `#0B4F9C`, dark `#14213D`, amber `#FFB703`, and white theme. Seeded routes and stops are approximate, labelled **DEMO** and **Unverified route**, and ETA remains **unavailable** until reliable data exists. Supabase is the only backend: Postgres, Auth, Realtime, and Row Level Security.

## Phase 1 — Database, RLS, seed, and login
- Supabase tables: profiles, buses, routes, stops, route_stops, trips, locations, favourites, and reports.
- RLS on every table with guest passenger reads limited to public network data and active trip positions.
- Driver writes limited to the driver's own assigned trips and positions.
- Admin-only network/report/profile management.
- Demo seed data with `is_demo` and `unverified` flags.
- Email/password login and signup; new users are passengers.
- Protected `/driver` and `/admin` screens.
- Passenger network data reads from Supabase and falls back to bundled demo data when unavailable.

## Phase 2 — Driver, admin, and live positions
- Driver sees the assigned bus and route, starts/ends one active trip, shares browser GPS only during an active trip, and sees a sharing indicator.
- GPS is sent every 5–10 seconds during a trip, with wake-lock support and a screen-lock warning.
- Admin CRUD for buses, routes, stops, and stop order; driver assignment; active-trip controls.
- Passenger positions update through Supabase Realtime.

## Phase 3 — Reports and trust labels
- Report form with all safety/service categories, database validation, offline queue, and “Waiting to send”.
- Admin report workflow: New, In review, Resolved.
- DEMO, LIVE, STALE, and OFFLINE badges with last update times. ETA remains unavailable without reliable data.

## Phase 4 — Map language, offline, and PWA
- English/Urdu map toggle with remembered preference.
- OpenFreeMap vector tiles through MapLibre GL Leaflet, with the current raster map as a WebGL fallback.
- PWA shell, route/stop cache, offline saved-time label, no bulk map tile downloads, and low-data mode.
- Clear location-permission and weak-signal recovery guidance.

## Phase 5 — Partners, impact, and feasibility
- `/partners` with fictional sponsored labels, opt-in pass alerts, and admin-only operator enquiries.
- Impact card with real non-demo counts, editable estimate assumptions, and admin unit economics.
- `/how-it-works` covering the problem, target segment, channels, revenue, risks, mitigations, and simple passenger/driver/admin flows.
