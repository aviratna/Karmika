-- LOCAL TESTING ONLY (Supabase runs this file only on a local database).
-- Placeholder villages until the owner gives the real pilot villages.
insert into public.villages (id, name_mr, name_hi, name_en, sort) values
  ('v1', '[गाव १]', '[गाँव 1]', '[Village 1]', 1),
  ('v2', '[गाव २]', '[गाँव 2]', '[Village 2]', 2),
  ('v3', '[गाव ३]', '[गाँव 3]', '[Village 3]', 3),
  ('v4', '[गाव ४]', '[गाँव 4]', '[Village 4]', 4)
on conflict (id) do nothing;
