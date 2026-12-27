-- Checks on the shape of the database and the settings table.
begin;
select plan(24);

-- Privacy: there is no place anywhere to store an Aadhaar number or image.
select is(
  (select count(*)::int from information_schema.columns
   where table_schema = 'public' and column_name ilike '%aadhaar%'),
  0, 'no column for Aadhaar anywhere');

select is(
  (select count(*)::int from pg_class c join pg_namespace n on n.oid = c.relnamespace
   where n.nspname = 'public' and c.relkind = 'r' and not c.relrowsecurity),
  0, 'every table has row-level security switched on');

-- Before login, people may only read settings, villages and work types,
-- and run only the "is admin?" check. (Catches mistakes in future changes.)
select set_eq(
  $$ select distinct table_name::text || ':' || privilege_type::text
     from information_schema.role_table_grants
     where grantee = 'anon' and table_schema = 'public' $$,
  array['settings:SELECT', 'villages:SELECT', 'work_types:SELECT'],
  'before login: only settings, villages and work types are readable');
select set_eq(
  $$ select p.proname::text from pg_proc p join pg_namespace n on n.oid = p.pronamespace
     where n.nspname = 'public' and has_function_privilege('anon', p.oid, 'execute') $$,
  array['is_admin'],
  'before login: no server function can be run except the admin check');

-- Signed-in app users may call only these server functions. Internal
-- helpers (strikes, automatic jobs, code making) stay out of reach.
select set_eq(
  $$ select p.proname::text from pg_proc p join pg_namespace n on n.oid = p.pronamespace
     where n.nspname = 'public' and has_function_privilege('authenticated', p.oid, 'execute') $$,
  array['is_admin', 'is_job_employer', 'is_job_worker', 'has_responded', 'share_job',
        'setting', 'setting_int', 'setting_bool', 'setting_text', 'contact_phone',
        'job_start_code_secret', 'post_job', 'change_job_rate', 'accept_job', 'decline_job',
        'set_job_bidding', 'place_bid', 'accept_bid', 'reject_bid', 'map_center', 'map_jobs', 'map_workers',
        'save_vehicle', 'set_driver_online', 'driver_home', 'answer_ride', 'tick_stop',
        'ride_drivers', 'book_ride', 'cancel_ride', 'job_ride', 'ride_position', 'ride_track', 'at_pickup', 'map_vehicles', 'save_push_token', 'forget_push_token', 'job_dropouts', 'change_job_time',
        'reconfirm_job', 'cancel_my_place', 'cancel_job', 'start_work', 'check_in',
        'mark_attendance', 'confirm_attendance', 'finish_work', 'answer_receipt', 'rate',
        'jobs_near_me', 'my_farm_place', 'farmer_current_job', 'job_workers',
        'worker_current_job', 'set_alert_work_types', 'delete_my_account', 'search_villages', 'admin_dashboard', 'farmer_my_jobs', 'worker_my_jobs', 'am_i_admin', 'speech_take_turn'],
  'signed in: only the intended server functions can be called');

-- Every section 5 rule is in the settings table with its starting value.
select is(public.setting_int('start_code_length'), 4, 'start code 4 digits');
select is(public.setting_int('start_code_rotate_minutes'), 10, 'start code changes every 10 min');
select is(public.setting_int('checkin_radius_m'), 200, 'check-in within 200 m');
select is(public.setting_bool('block_mock_location'), true, 'fake GPS is blocked');
select is(public.setting_int('noshow_after_minutes'), 60, 'no-show after 1 hour');
select is(public.setting_int('free_cancel_hours'), 6, 'free cancel 6 hours before');
select is(public.setting_int('strikes_to_block') || '/' || public.setting_int('block_days'), '3/3',
  '3 strikes = 3-day block');
select is(public.setting_int('strike_forgive_days'), 30, '30 days clears a strike');
select is(public.setting_int('receipt_auto_accept_hours'), 3, 'receipt auto-accepted after 3 h');
select is(public.setting_int('rating_reveal_hours'), 48, 'ratings shown after 48 h');
select is(public.setting_int('workers_min') || '-' || public.setting_int('workers_max'), '1-50',
  '1 to 50 workers per post');
select is(public.setting('bid_limits'), '["1h", "3h", "6h", "next_morning"]'::jsonb, 'bid time choices');
select is((select count(*)::int from public.work_types), 29, '29 work types to start, in 5 groups');

select throws_ok($$ select public.setting_int('no_such_rule') $$, 'P0002', null,
  'a missing setting fails loudly instead of guessing');

-- Settings cannot be set to impossible values or change type.
select throws_ok($$ update public.settings set value = '5' where key = 'checkin_radius_m' $$,
  '22023', null, 'radius below the allowed minimum is refused');
select throws_ok($$ update public.settings set value = '"two"' where key = 'strikes_to_block' $$,
  '22023', null, 'a number setting cannot become text');
update public.settings set value = '250' where key = 'checkin_radius_m';
select is((select new_value from public.settings_history where key = 'checkin_radius_m'
           order by id desc limit 1), '250'::jsonb, 'setting changes are recorded');

-- First login makes a profile; the e-Shram UAN must be 12 digits.
insert into auth.users (id, phone) values ('00000000-0000-0000-0000-0000000000a1', '919800000001');
select is((select phone from public.profiles where id = '00000000-0000-0000-0000-0000000000a1'),
  '+919800000001', 'first login creates a profile with the phone number');
select throws_ok($$ update public.profiles set e_shram_uan = '12345'
                   where id = '00000000-0000-0000-0000-0000000000a1' $$,
  '23514', null, 'e-Shram UAN must be exactly 12 digits');

select * from finish();
rollback;
