# BusNow — Karachi bus tracking prototype

BusNow is a mobile-first Karachi bus route guide for passengers, volunteer drivers, and administrators. It is a university prototype, not an official government service.

The project keeps the supplied red `#C8102E`, blue `#0B4F9C`, dark `#14213D`, and amber `#FFB703` brand direction. Demo routes and stops are approximate and are always marked **DEMO** and **Unverified route**. BusNow does not scrape or claim an official Karachi tracking API, so ETA stays **unavailable** until reliable GPS data exists.

## What Phase 1 includes

- Supabase Postgres tables for profiles, buses, routes, stops, ordered route stops, trips, locations, favourites, and reports.
- Row Level Security on every table.
- Public passenger reading for active routes and stops.
- Database-owned roles: passenger, driver, and admin.
- Email/password login and signup.
- New accounts start as passengers.
- `/driver` and `/admin` are protected screens.
- Routes and stops load from Supabase and fall back to bundled DEMO data when Supabase is unavailable.
- Guests can create a report row without being able to read other reports.
- First-admin SQL is included below.

## Beginner setup

1. Create or open a Supabase project.
2. In Supabase, open the SQL editor and run the migration inside `supabase/migrations/20261223110112_phase1_backend.sql`. The connected project used by this build already has the Phase 1 migration applied.
3. Run `supabase/seed.sql` if you need to seed the demo rows again.
4. In Supabase Auth settings, use email/password authentication and keep email confirmation off for this prototype.
5. Copy `.env.example` to `.env` for local work and fill in only the public Supabase URL and anon/publishable key. Never put a service-role key in browser code.
6. Open the app. Without Supabase settings it still shows the bundled DEMO routes and clearly says it is in fallback mode.

The project is configured for Netlify with `dist/client` as the publish directory.

## Create the first admin

First create an account through the BusNow login page. Then open the Supabase SQL editor and replace the email in this query with that account's email:

```sql
UPDATE public.profiles
SET role = 'admin'
WHERE id = (SELECT id FROM auth.users WHERE email = 'you@example.com');
```

After that, log out and log in again. Only an admin can grant a different account the driver role:

```sql
SELECT public.admin_set_profile_role(
  (SELECT id FROM auth.users WHERE email = 'driver@example.com'),
  'driver'
);
```

A user cannot change their own role through the app or the Data API.

## Honest data labels

- **DEMO**: simulated or approximate data.
- **LIVE**: reserved for a recent real GPS position.
- **STALE**: reserved for a position that is older than 30 seconds.
- **OFFLINE**: reserved for a position older than 3 minutes or an unavailable feed.
- **ETA unavailable**: shown whenever reliable arrival data is not available.

## Next phases

Phase 2 adds the driver trip controls, GPS sharing only during active trips, Realtime passenger positions, and the admin network console. Phase 3 adds reports and trust badges. Phase 4 adds the bilingual MapLibre map, offline/PWA support, and low-data mode. Phase 5 adds partner enquiries, impact counts, unit economics, and the feasibility page.
