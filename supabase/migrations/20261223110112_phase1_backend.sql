/*
# Create BusNow Phase 1 backend

1. New tables
- profiles: safe Auth profile with database-owned role.
- routes: bilingual route names and demo/verification flags.
- stops: bilingual stop names, coordinates, and demo/verification flags.
- route_stops: ordered route membership.
- buses: bus records and optional driver assignment.
- trips: driver-owned active or ended journeys.
- locations: GPS points for trips.
- favourites: signed-in passenger favourites.
- reports: guest/passenger reports with admin workflow status.

2. Security
- RLS is enabled on every table.
- Guests/passengers read active routes, stops, and active trip positions.
- Drivers write only their own assigned trips and active-trip locations.
- Admin-only policies protect network editing, profiles, and report management.
- Roles cannot be changed through table writes; an admin-only function changes another user's role.
- Report inserts are validated and limited to five per rate key per hour.

3. Important notes
- Seed records are approximate university prototype data and are marked demo and unverified.
- No passwords or Auth users are created. Create the first account in the app and promote it using the README SQL.
*/

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'busnow_role') THEN
    CREATE TYPE public.busnow_role AS ENUM ('passenger', 'driver', 'admin');
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'trip_status') THEN
    CREATE TYPE public.trip_status AS ENUM ('active', 'ended');
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'report_status') THEN
    CREATE TYPE public.report_status AS ENUM ('new', 'in_review', 'resolved');
  END IF;
END
$$;

CREATE TABLE IF NOT EXISTS public.profiles (
  id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  display_name text NOT NULL DEFAULT 'Passenger' CHECK (char_length(display_name) BETWEEN 1 AND 80),
  role public.busnow_role NOT NULL DEFAULT 'passenger',
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public.routes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(), code text NOT NULL UNIQUE CHECK (char_length(code) BETWEEN 1 AND 30),
  name_en text NOT NULL CHECK (char_length(name_en) BETWEEN 1 AND 120), name_ur text NOT NULL CHECK (char_length(name_ur) BETWEEN 1 AND 160),
  is_active boolean NOT NULL DEFAULT true, is_demo boolean NOT NULL DEFAULT false, unverified boolean NOT NULL DEFAULT false, created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public.stops (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(), code text NOT NULL UNIQUE CHECK (char_length(code) BETWEEN 1 AND 40),
  name_en text NOT NULL CHECK (char_length(name_en) BETWEEN 1 AND 120), name_ur text NOT NULL CHECK (char_length(name_ur) BETWEEN 1 AND 160),
  latitude double precision NOT NULL CHECK (latitude BETWEEN -90 AND 90), longitude double precision NOT NULL CHECK (longitude BETWEEN -180 AND 180),
  is_active boolean NOT NULL DEFAULT true, is_demo boolean NOT NULL DEFAULT false, unverified boolean NOT NULL DEFAULT false, created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public.route_stops (
  route_id uuid NOT NULL REFERENCES public.routes(id) ON DELETE CASCADE, stop_id uuid NOT NULL REFERENCES public.stops(id) ON DELETE RESTRICT,
  stop_order integer NOT NULL CHECK (stop_order > 0), PRIMARY KEY (route_id, stop_id), UNIQUE (route_id, stop_order)
);
CREATE TABLE IF NOT EXISTS public.buses (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(), code text NOT NULL UNIQUE CHECK (char_length(code) BETWEEN 1 AND 40),
  name text NOT NULL CHECK (char_length(name) BETWEEN 1 AND 100), route_id uuid REFERENCES public.routes(id) ON DELETE SET NULL,
  assigned_driver_id uuid REFERENCES public.profiles(id) ON DELETE SET NULL, is_active boolean NOT NULL DEFAULT true,
  is_demo boolean NOT NULL DEFAULT false, created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public.trips (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(), bus_id uuid NOT NULL REFERENCES public.buses(id) ON DELETE RESTRICT,
  route_id uuid NOT NULL REFERENCES public.routes(id) ON DELETE RESTRICT, driver_id uuid NOT NULL DEFAULT auth.uid() REFERENCES public.profiles(id) ON DELETE RESTRICT,
  status public.trip_status NOT NULL DEFAULT 'active', started_at timestamptz NOT NULL DEFAULT now(), ended_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(), CHECK ((status = 'active' AND ended_at IS NULL) OR (status = 'ended' AND ended_at IS NOT NULL))
);
CREATE UNIQUE INDEX IF NOT EXISTS one_active_trip_per_driver ON public.trips (driver_id) WHERE status = 'active';
CREATE TABLE IF NOT EXISTS public.locations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(), trip_id uuid NOT NULL REFERENCES public.trips(id) ON DELETE CASCADE,
  latitude double precision NOT NULL CHECK (latitude BETWEEN -90 AND 90), longitude double precision NOT NULL CHECK (longitude BETWEEN -180 AND 180), recorded_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS locations_trip_recorded_at_idx ON public.locations (trip_id, recorded_at DESC);
CREATE TABLE IF NOT EXISTS public.favourites (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(), user_id uuid NOT NULL DEFAULT auth.uid() REFERENCES public.profiles(id) ON DELETE CASCADE,
  route_id uuid REFERENCES public.routes(id) ON DELETE CASCADE, stop_id uuid REFERENCES public.stops(id) ON DELETE CASCADE, created_at timestamptz NOT NULL DEFAULT now(),
  CHECK ((route_id IS NULL) <> (stop_id IS NULL)), UNIQUE (user_id, route_id), UNIQUE (user_id, stop_id)
);
CREATE TABLE IF NOT EXISTS public.reports (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(), user_id uuid DEFAULT auth.uid() REFERENCES public.profiles(id) ON DELETE SET NULL,
  route_id uuid REFERENCES public.routes(id) ON DELETE SET NULL, stop_id uuid REFERENCES public.stops(id) ON DELETE SET NULL,
  category text NOT NULL CHECK (category IN ('Overcrowding', 'Breakdown', 'Fare mismatch', 'Female/Pink seat issue', 'Safety concern', 'Driver behaviour', 'Bus did not come', 'Location looks wrong', 'Wrong route or stop info', 'Other')),
  details text NOT NULL CHECK (char_length(details) BETWEEN 5 AND 2000), status public.report_status NOT NULL DEFAULT 'new',
  admin_notes text CHECK (admin_notes IS NULL OR char_length(admin_notes) <= 2000), rate_limit_key text NOT NULL CHECK (char_length(rate_limit_key) BETWEEN 16 AND 128), created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS reports_rate_limit_idx ON public.reports (rate_limit_key, created_at DESC);

CREATE OR REPLACE FUNCTION public.handle_new_user() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  INSERT INTO public.profiles (id, display_name) VALUES (NEW.id, COALESCE(NULLIF(left(NEW.raw_user_meta_data ->> 'display_name', 80), ''), 'Passenger')) ON CONFLICT (id) DO NOTHING;
  RETURN NEW;
END;
$$;
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created AFTER INSERT ON auth.users FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

CREATE OR REPLACE FUNCTION public.is_admin() RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT COALESCE((SELECT role = 'admin' FROM public.profiles WHERE id = auth.uid()), false);
$$;
CREATE OR REPLACE FUNCTION public.is_driver() RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT COALESCE((SELECT role IN ('driver', 'admin') FROM public.profiles WHERE id = auth.uid()), false);
$$;
CREATE OR REPLACE FUNCTION public.admin_set_profile_role(target_user_id uuid, target_role public.busnow_role) RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  IF NOT public.is_admin() OR target_user_id = auth.uid() THEN RAISE EXCEPTION 'Only an admin can change another user role'; END IF;
  UPDATE public.profiles SET role = target_role WHERE id = target_user_id;
END;
$$;
CREATE OR REPLACE FUNCTION public.validate_bus_driver() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  IF NEW.assigned_driver_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM public.profiles WHERE id = NEW.assigned_driver_id AND role IN ('driver', 'admin')) THEN RAISE EXCEPTION 'Assigned user must have a driver role'; END IF;
  RETURN NEW;
END;
$$;
DROP TRIGGER IF EXISTS validate_bus_driver_assignment ON public.buses;
CREATE TRIGGER validate_bus_driver_assignment BEFORE INSERT OR UPDATE OF assigned_driver_id ON public.buses FOR EACH ROW EXECUTE FUNCTION public.validate_bus_driver();
CREATE OR REPLACE FUNCTION public.enforce_report_rate_limit() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE recent_count integer;
BEGIN
  PERFORM pg_advisory_xact_lock(hashtextextended(NEW.rate_limit_key, 0));
  SELECT count(*) INTO recent_count FROM public.reports WHERE rate_limit_key = NEW.rate_limit_key AND created_at > now() - interval '1 hour';
  IF recent_count >= 5 THEN RAISE EXCEPTION 'Report submission limit reached'; END IF;
  RETURN NEW;
END;
$$;
DROP TRIGGER IF EXISTS enforce_report_rate_limit_trigger ON public.reports;
CREATE TRIGGER enforce_report_rate_limit_trigger BEFORE INSERT ON public.reports FOR EACH ROW EXECUTE FUNCTION public.enforce_report_rate_limit();
REVOKE EXECUTE ON FUNCTION public.handle_new_user() FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.is_admin() FROM PUBLIC, anon; GRANT EXECUTE ON FUNCTION public.is_admin() TO authenticated;
REVOKE EXECUTE ON FUNCTION public.is_driver() FROM PUBLIC, anon; GRANT EXECUTE ON FUNCTION public.is_driver() TO authenticated;
REVOKE EXECUTE ON FUNCTION public.admin_set_profile_role(uuid, public.busnow_role) FROM PUBLIC, anon; GRANT EXECUTE ON FUNCTION public.admin_set_profile_role(uuid, public.busnow_role) TO authenticated;
REVOKE EXECUTE ON FUNCTION public.validate_bus_driver() FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.enforce_report_rate_limit() FROM PUBLIC, anon, authenticated;

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY; ALTER TABLE public.routes ENABLE ROW LEVEL SECURITY; ALTER TABLE public.stops ENABLE ROW LEVEL SECURITY; ALTER TABLE public.route_stops ENABLE ROW LEVEL SECURITY; ALTER TABLE public.buses ENABLE ROW LEVEL SECURITY; ALTER TABLE public.trips ENABLE ROW LEVEL SECURITY; ALTER TABLE public.locations ENABLE ROW LEVEL SECURITY; ALTER TABLE public.favourites ENABLE ROW LEVEL SECURITY; ALTER TABLE public.reports ENABLE ROW LEVEL SECURITY;
GRANT SELECT ON public.profiles TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.routes, public.stops, public.route_stops TO anon, authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.buses TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.trips TO authenticated;
GRANT SELECT, INSERT ON public.locations TO anon, authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.favourites TO authenticated;
GRANT INSERT (route_id, stop_id, category, details, rate_limit_key) ON public.reports TO anon, authenticated;
GRANT SELECT, UPDATE (status, admin_notes), DELETE ON public.reports TO authenticated;

DROP POLICY IF EXISTS "profiles_select_self_or_admin" ON public.profiles; CREATE POLICY "profiles_select_self_or_admin" ON public.profiles FOR SELECT TO authenticated USING (id = auth.uid() OR public.is_admin());
DROP POLICY IF EXISTS "profiles_insert_denied" ON public.profiles; CREATE POLICY "profiles_insert_denied" ON public.profiles FOR INSERT TO anon, authenticated WITH CHECK (false);
DROP POLICY IF EXISTS "profiles_update_denied" ON public.profiles; CREATE POLICY "profiles_update_denied" ON public.profiles FOR UPDATE TO authenticated USING (false) WITH CHECK (false);
DROP POLICY IF EXISTS "profiles_delete_denied" ON public.profiles; CREATE POLICY "profiles_delete_denied" ON public.profiles FOR DELETE TO authenticated USING (false);

DROP POLICY IF EXISTS "routes_select_active" ON public.routes; CREATE POLICY "routes_select_active" ON public.routes FOR SELECT TO anon, authenticated USING (is_active OR public.is_admin());
DROP POLICY IF EXISTS "routes_insert_admin" ON public.routes; CREATE POLICY "routes_insert_admin" ON public.routes FOR INSERT TO authenticated WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "routes_update_admin" ON public.routes; CREATE POLICY "routes_update_admin" ON public.routes FOR UPDATE TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "routes_delete_admin" ON public.routes; CREATE POLICY "routes_delete_admin" ON public.routes FOR DELETE TO authenticated USING (public.is_admin());
DROP POLICY IF EXISTS "stops_select_active" ON public.stops; CREATE POLICY "stops_select_active" ON public.stops FOR SELECT TO anon, authenticated USING (is_active OR public.is_admin());
DROP POLICY IF EXISTS "stops_insert_admin" ON public.stops; CREATE POLICY "stops_insert_admin" ON public.stops FOR INSERT TO authenticated WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "stops_update_admin" ON public.stops; CREATE POLICY "stops_update_admin" ON public.stops FOR UPDATE TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "stops_delete_admin" ON public.stops; CREATE POLICY "stops_delete_admin" ON public.stops FOR DELETE TO authenticated USING (public.is_admin());
DROP POLICY IF EXISTS "route_stops_select_network" ON public.route_stops; CREATE POLICY "route_stops_select_network" ON public.route_stops FOR SELECT TO anon, authenticated USING (true);
DROP POLICY IF EXISTS "route_stops_insert_admin" ON public.route_stops; CREATE POLICY "route_stops_insert_admin" ON public.route_stops FOR INSERT TO authenticated WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "route_stops_update_admin" ON public.route_stops; CREATE POLICY "route_stops_update_admin" ON public.route_stops FOR UPDATE TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "route_stops_delete_admin" ON public.route_stops; CREATE POLICY "route_stops_delete_admin" ON public.route_stops FOR DELETE TO authenticated USING (public.is_admin());

DROP POLICY IF EXISTS "buses_select_admin_or_assigned_driver" ON public.buses; CREATE POLICY "buses_select_admin_or_assigned_driver" ON public.buses FOR SELECT TO authenticated USING (public.is_admin() OR assigned_driver_id = auth.uid());
DROP POLICY IF EXISTS "buses_insert_admin" ON public.buses; CREATE POLICY "buses_insert_admin" ON public.buses FOR INSERT TO authenticated WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "buses_update_admin" ON public.buses; CREATE POLICY "buses_update_admin" ON public.buses FOR UPDATE TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "buses_delete_admin" ON public.buses; CREATE POLICY "buses_delete_admin" ON public.buses FOR DELETE TO authenticated USING (public.is_admin());
DROP POLICY IF EXISTS "trips_select_active_or_owner" ON public.trips; CREATE POLICY "trips_select_active_or_owner" ON public.trips FOR SELECT TO anon, authenticated USING (status = 'active' OR driver_id = auth.uid() OR public.is_admin());
DROP POLICY IF EXISTS "trips_insert_assigned_driver" ON public.trips; CREATE POLICY "trips_insert_assigned_driver" ON public.trips FOR INSERT TO authenticated WITH CHECK (driver_id = auth.uid() AND EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('driver', 'admin')) AND EXISTS (SELECT 1 FROM public.buses WHERE buses.id = bus_id AND buses.assigned_driver_id = auth.uid() AND buses.route_id = route_id));
DROP POLICY IF EXISTS "trips_update_owner_or_admin" ON public.trips; CREATE POLICY "trips_update_owner_or_admin" ON public.trips FOR UPDATE TO authenticated USING (driver_id = auth.uid() OR public.is_admin()) WITH CHECK (driver_id = auth.uid() OR public.is_admin());
DROP POLICY IF EXISTS "trips_delete_admin" ON public.trips; CREATE POLICY "trips_delete_admin" ON public.trips FOR DELETE TO authenticated USING (public.is_admin());
DROP POLICY IF EXISTS "locations_select_active_or_owner" ON public.locations; CREATE POLICY "locations_select_active_or_owner" ON public.locations FOR SELECT TO anon, authenticated USING (EXISTS (SELECT 1 FROM public.trips WHERE trips.id = trip_id AND trips.status = 'active') OR EXISTS (SELECT 1 FROM public.trips WHERE trips.id = trip_id AND trips.driver_id = auth.uid()) OR public.is_admin());
DROP POLICY IF EXISTS "locations_insert_trip_owner" ON public.locations; CREATE POLICY "locations_insert_trip_owner" ON public.locations FOR INSERT TO authenticated WITH CHECK (EXISTS (SELECT 1 FROM public.trips WHERE trips.id = trip_id AND trips.driver_id = auth.uid() AND trips.status = 'active'));
DROP POLICY IF EXISTS "locations_update_admin" ON public.locations; CREATE POLICY "locations_update_admin" ON public.locations FOR UPDATE TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "locations_delete_admin" ON public.locations; CREATE POLICY "locations_delete_admin" ON public.locations FOR DELETE TO authenticated USING (public.is_admin());

DROP POLICY IF EXISTS "favourites_select_owner" ON public.favourites; CREATE POLICY "favourites_select_owner" ON public.favourites FOR SELECT TO authenticated USING (user_id = auth.uid());
DROP POLICY IF EXISTS "favourites_insert_owner" ON public.favourites; CREATE POLICY "favourites_insert_owner" ON public.favourites FOR INSERT TO authenticated WITH CHECK (user_id = auth.uid());
DROP POLICY IF EXISTS "favourites_update_owner" ON public.favourites; CREATE POLICY "favourites_update_owner" ON public.favourites FOR UPDATE TO authenticated USING (user_id = auth.uid()) WITH CHECK (user_id = auth.uid());
DROP POLICY IF EXISTS "favourites_delete_owner" ON public.favourites; CREATE POLICY "favourites_delete_owner" ON public.favourites FOR DELETE TO authenticated USING (user_id = auth.uid());
DROP POLICY IF EXISTS "reports_select_admin" ON public.reports; CREATE POLICY "reports_select_admin" ON public.reports FOR SELECT TO authenticated USING (public.is_admin());
DROP POLICY IF EXISTS "reports_insert_guest_or_passenger" ON public.reports; CREATE POLICY "reports_insert_guest_or_passenger" ON public.reports FOR INSERT TO anon, authenticated WITH CHECK (user_id IS NOT DISTINCT FROM auth.uid() AND status = 'new');
DROP POLICY IF EXISTS "reports_update_admin" ON public.reports; CREATE POLICY "reports_update_admin" ON public.reports FOR UPDATE TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "reports_delete_admin" ON public.reports; CREATE POLICY "reports_delete_admin" ON public.reports FOR DELETE TO authenticated USING (public.is_admin());

INSERT INTO public.routes (code, name_en, name_ur, is_active, is_demo, unverified) VALUES
('R9', 'Gulshan-e-Hadeed – Tower', 'گلشنِ حدید – ٹاور', true, true, true),
('R2', 'Power House – Indus Hospital', 'پاور ہاؤس – انڈس ہسپتال', true, true, true),
('GREEN', 'Surjani – Numaish', 'سرجانی – نمائش', true, true, true)
ON CONFLICT (code) DO UPDATE SET name_en = EXCLUDED.name_en, name_ur = EXCLUDED.name_ur, is_active = EXCLUDED.is_active, is_demo = EXCLUDED.is_demo, unverified = EXCLUDED.unverified;
INSERT INTO public.stops (code, name_en, name_ur, latitude, longitude, is_active, is_demo, unverified) VALUES
('R9-GULSHAN-E-Hadeed', 'Gulshan-e-Hadeed', 'گلشنِ حدید', 24.813, 67.17, true, true, true), ('R9-STEEL-TOWN', 'Steel Town', 'اسٹیل ٹاؤن', 24.82, 67.15, true, true, true), ('R9-MALIR-HALT', 'Malir Halt', 'ملیر ہالٹ', 24.885, 67.187, true, true, true), ('R9-DRIGH-ROAD', 'Drigh Road', 'ڈرگ روڈ', 24.879, 67.101, true, true, true), ('R9-NURSERY', 'Nursery', 'نرسری', 24.862, 67.064, true, true, true), ('R9-SADDAR', 'Saddar', 'صدر', 24.854, 67.025, true, true, true), ('R9-TOWER', 'Tower', 'ٹاور', 24.85, 66.999, true, true, true),
('R2-POWER-HOUSE', 'Power House', 'پاور ہاؤس', 24.982, 67.064, true, true, true), ('R2-NIPA', 'NIPA', 'نیپا', 24.916, 67.114, true, true, true), ('R2-SHAH-FAISAL', 'Shah Faisal Colony', 'شاہ فیصل کالونی', 24.876, 67.167, true, true, true), ('R2-KORANGI', 'Korangi', 'کورنگی', 24.823, 67.129, true, true, true), ('R2-INDUS', 'Indus Hospital', 'انڈس ہسپتال', 24.806, 67.118, true, true, true),
('GREEN-SURJANI', 'Surjani', 'سرجانی', 24.987, 67.066, true, true, true), ('GREEN-NORTH-KARACHI', 'North Karachi', 'نارتھ کراچی', 24.981, 67.091, true, true, true), ('GREEN-NAGAN', 'Nagan Chowrangi', 'ناگن چورنگی', 24.951, 67.069, true, true, true), ('GREEN-NAZIMABAD', 'Nazimabad', 'ناظم آباد', 24.923, 67.041, true, true, true), ('GREEN-LIAQUATABAD', 'Liaquatabad', 'لیاقت آباد', 24.905, 67.056, true, true, true), ('GREEN-NUMAISH', 'Numaish', 'نمائش', 24.873, 67.03, true, true, true)
ON CONFLICT (code) DO UPDATE SET name_en = EXCLUDED.name_en, name_ur = EXCLUDED.name_ur, latitude = EXCLUDED.latitude, longitude = EXCLUDED.longitude, is_active = EXCLUDED.is_active, is_demo = EXCLUDED.is_demo, unverified = EXCLUDED.unverified;
INSERT INTO public.route_stops (route_id, stop_id, stop_order)
SELECT r.id, s.id, x.stop_order FROM (VALUES
('R9','R9-GULSHAN-E-Hadeed',1),('R9','R9-STEEL-TOWN',2),('R9','R9-MALIR-HALT',3),('R9','R9-DRIGH-ROAD',4),('R9','R9-NURSERY',5),('R9','R9-SADDAR',6),('R9','R9-TOWER',7),
('R2','R2-POWER-HOUSE',1),('R2','R2-NIPA',2),('R2','R2-SHAH-FAISAL',3),('R2','R2-KORANGI',4),('R2','R2-INDUS',5),
('GREEN','GREEN-SURJANI',1),('GREEN','GREEN-NORTH-KARACHI',2),('GREEN','GREEN-NAGAN',3),('GREEN','GREEN-NAZIMABAD',4),('GREEN','GREEN-LIAQUATABAD',5),('GREEN','GREEN-NUMAISH',6)
) AS x(route_code, stop_code, stop_order) JOIN public.routes r ON r.code = x.route_code JOIN public.stops s ON s.code = x.stop_code ON CONFLICT (route_id, stop_id) DO UPDATE SET stop_order = EXCLUDED.stop_order;
INSERT INTO public.buses (code, name, route_id, is_active, is_demo)
SELECT x.code, x.name, r.id, true, true FROM (VALUES ('DEMO-R9-01','Demo R9 bus 01','R9'),('DEMO-R2-01','Demo R2 bus 01','R2'),('DEMO-GREEN-01','Demo Green Line bus 01','GREEN')) AS x(code,name,route_code) JOIN public.routes r ON r.code = x.route_code ON CONFLICT (code) DO UPDATE SET name = EXCLUDED.name, route_id = EXCLUDED.route_id, is_active = true, is_demo = true;
