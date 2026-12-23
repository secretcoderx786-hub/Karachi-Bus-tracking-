/*
# Tighten BusNow Phase 1 grants and trip assignment validation

1. Changes
- Remove anonymous write access from all private tables.
- Remove direct profile writes so a user cannot edit their own role.
- Keep public read access only for routes, stops, route order, active trips, and active locations.
- Keep guest report creation limited to the report input columns.
- Correct the driver trip policy so the selected route must match the assigned bus route.

2. Security
- RLS policies remain the source of row-level authorization.
- Grants now expose only the operations used by each Phase 1 screen.
*/

REVOKE ALL ON public.profiles FROM anon;
REVOKE INSERT, UPDATE, DELETE ON public.profiles FROM authenticated;
GRANT SELECT ON public.profiles TO authenticated;

REVOKE INSERT, UPDATE, DELETE ON public.routes, public.stops, public.route_stops FROM anon;
GRANT SELECT ON public.routes, public.stops, public.route_stops TO anon, authenticated;

REVOKE ALL ON public.buses FROM anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.buses TO authenticated;

REVOKE ALL ON public.trips FROM anon;
GRANT SELECT ON public.trips TO anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.trips TO authenticated;

REVOKE ALL ON public.locations FROM anon;
GRANT SELECT ON public.locations TO anon;
GRANT SELECT, INSERT ON public.locations TO authenticated;

REVOKE ALL ON public.favourites FROM anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.favourites TO authenticated;

REVOKE ALL ON public.reports FROM anon;
GRANT INSERT (route_id, stop_id, category, details, rate_limit_key) ON public.reports TO anon;
REVOKE INSERT, UPDATE, DELETE ON public.reports FROM authenticated;
GRANT INSERT (route_id, stop_id, category, details, rate_limit_key), SELECT, UPDATE (status, admin_notes), DELETE ON public.reports TO authenticated;

DROP POLICY IF EXISTS "trips_insert_assigned_driver" ON public.trips;
CREATE POLICY "trips_insert_assigned_driver" ON public.trips FOR INSERT TO authenticated
WITH CHECK (
  driver_id = auth.uid()
  AND EXISTS (
    SELECT 1 FROM public.profiles p
    WHERE p.id = auth.uid() AND p.role IN ('driver', 'admin')
  )
  AND EXISTS (
    SELECT 1 FROM public.buses b
    WHERE b.id = public.trips.bus_id
      AND b.assigned_driver_id = auth.uid()
      AND b.route_id = public.trips.route_id
  )
);
