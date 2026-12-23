-- BusNow demo seed. Run after the Phase 1 migration.
-- Every row is approximate university prototype data and must remain labelled DEMO/unverified.

INSERT INTO public.routes (code, name_en, name_ur, is_active, is_demo, unverified) VALUES
('R9', 'Gulshan-e-Hadeed – Tower', 'گلشنِ حدید – ٹاور', true, true, true),
('R2', 'Power House – Indus Hospital', 'پاور ہاؤس – انڈس ہسپتال', true, true, true),
('GREEN', 'Surjani – Numaish', 'سرجانی – نمائش', true, true, true)
ON CONFLICT (code) DO UPDATE SET name_en = EXCLUDED.name_en, name_ur = EXCLUDED.name_ur, is_active = EXCLUDED.is_active, is_demo = EXCLUDED.is_demo, unverified = EXCLUDED.unverified;

INSERT INTO public.stops (code, name_en, name_ur, latitude, longitude, is_active, is_demo, unverified) VALUES
('R9-GULSHAN-E-Hadeed', 'Gulshan-e-Hadeed', 'گلشنِ حدید', 24.813, 67.17, true, true, true),
('R9-STEEL-TOWN', 'Steel Town', 'اسٹیل ٹاؤن', 24.82, 67.15, true, true, true),
('R9-MALIR-HALT', 'Malir Halt', 'ملیر ہالٹ', 24.885, 67.187, true, true, true),
('R9-DRIGH-ROAD', 'Drigh Road', 'ڈرگ روڈ', 24.879, 67.101, true, true, true),
('R9-NURSERY', 'Nursery', 'نرسری', 24.862, 67.064, true, true, true),
('R9-SADDAR', 'Saddar', 'صدر', 24.854, 67.025, true, true, true),
('R9-TOWER', 'Tower', 'ٹاور', 24.85, 66.999, true, true, true),
('R2-POWER-HOUSE', 'Power House', 'پاور ہاؤس', 24.982, 67.064, true, true, true),
('R2-NIPA', 'NIPA', 'نیپا', 24.916, 67.114, true, true, true),
('R2-SHAH-FAISAL', 'Shah Faisal Colony', 'شاہ فیصل کالونی', 24.876, 67.167, true, true, true),
('R2-KORANGI', 'Korangi', 'کورنگی', 24.823, 67.129, true, true, true),
('R2-INDUS', 'Indus Hospital', 'انڈس ہسپتال', 24.806, 67.118, true, true, true),
('GREEN-SURJANI', 'Surjani', 'سرجانی', 24.987, 67.066, true, true, true),
('GREEN-NORTH-KARACHI', 'North Karachi', 'نارتھ کراچی', 24.981, 67.091, true, true, true),
('GREEN-NAGAN', 'Nagan Chowrangi', 'ناگن چورنگی', 24.951, 67.069, true, true, true),
('GREEN-NAZIMABAD', 'Nazimabad', 'ناظم آباد', 24.923, 67.041, true, true, true),
('GREEN-LIAQUATABAD', 'Liaquatabad', 'لیاقت آباد', 24.905, 67.056, true, true, true),
('GREEN-NUMAISH', 'Numaish', 'نمائش', 24.873, 67.03, true, true, true)
ON CONFLICT (code) DO UPDATE SET name_en = EXCLUDED.name_en, name_ur = EXCLUDED.name_ur, latitude = EXCLUDED.latitude, longitude = EXCLUDED.longitude, is_active = EXCLUDED.is_active, is_demo = EXCLUDED.is_demo, unverified = EXCLUDED.unverified;

INSERT INTO public.route_stops (route_id, stop_id, stop_order)
SELECT r.id, s.id, x.stop_order
FROM (VALUES
('R9','R9-GULSHAN-E-Hadeed',1), ('R9','R9-STEEL-TOWN',2), ('R9','R9-MALIR-HALT',3), ('R9','R9-DRIGH-ROAD',4), ('R9','R9-NURSERY',5), ('R9','R9-SADDAR',6), ('R9','R9-TOWER',7),
('R2','R2-POWER-HOUSE',1), ('R2','R2-NIPA',2), ('R2','R2-SHAH-FAISAL',3), ('R2','R2-KORANGI',4), ('R2','R2-INDUS',5),
('GREEN','GREEN-SURJANI',1), ('GREEN','GREEN-NORTH-KARACHI',2), ('GREEN','GREEN-NAGAN',3), ('GREEN','GREEN-NAZIMABAD',4), ('GREEN','GREEN-LIAQUATABAD',5), ('GREEN','GREEN-NUMAISH',6)
) AS x(route_code, stop_code, stop_order)
JOIN public.routes r ON r.code = x.route_code
JOIN public.stops s ON s.code = x.stop_code
ON CONFLICT (route_id, stop_id) DO UPDATE SET stop_order = EXCLUDED.stop_order;

INSERT INTO public.buses (code, name, route_id, is_active, is_demo)
SELECT x.code, x.name, r.id, true, true
FROM (VALUES ('DEMO-R9-01','Demo R9 bus 01','R9'), ('DEMO-R2-01','Demo R2 bus 01','R2'), ('DEMO-GREEN-01','Demo Green Line bus 01','GREEN')) AS x(code, name, route_code)
JOIN public.routes r ON r.code = x.route_code
ON CONFLICT (code) DO UPDATE SET name = EXCLUDED.name, route_id = EXCLUDED.route_id, is_active = true, is_demo = true;
