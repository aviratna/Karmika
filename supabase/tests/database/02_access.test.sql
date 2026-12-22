-- Who can see and change what. Four people:
--   farmer  (posts a job)          worker  (accepted the job)
--   other   (a stranger)           admin   (support team)
begin;
select plan(30);

insert into auth.users (id, phone) values
  ('00000000-0000-0000-0000-00000000000f', '919800000010'),  -- farmer
  ('00000000-0000-0000-0000-00000000000b', '919800000011'),  -- worker
  ('00000000-0000-0000-0000-00000000000c', '919800000012'),  -- other
  ('00000000-0000-0000-0000-00000000000d', '919800000013');  -- admin
insert into public.admins (user_id) values ('00000000-0000-0000-0000-00000000000d');
update public.profiles set name = 'Farmer' where id = '00000000-0000-0000-0000-00000000000f';

insert into public.places (id, owner_id, location) values
  ('00000000-0000-0000-0000-0000000000e1', '00000000-0000-0000-0000-00000000000f',
   extensions.st_geogfromtext('POINT(78.13 20.39)'));
insert into public.jobs (id, employer_id, work_type_id, workers_needed, starts_at, rate, place_id)
values ('00000000-0000-0000-0000-0000000000f1', '00000000-0000-0000-0000-00000000000f',
        'cotton', 5, now() + interval '1 day', 400, '00000000-0000-0000-0000-0000000000e1');
insert into public.job_responses (job_id, worker_id, status, agreed_rate) values
  ('00000000-0000-0000-0000-0000000000f1', '00000000-0000-0000-0000-00000000000b', 'accepted', 400);
insert into public.ratings (job_id, from_user, to_user, face) values
  ('00000000-0000-0000-0000-0000000000f1', '00000000-0000-0000-0000-00000000000f',
   '00000000-0000-0000-0000-00000000000b', 'good');

-- Act as someone: the same way Supabase does it for a signed-in phone.
create function pg_temp.act_as(who text) returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claim.sub', who, true);
  if who = '' then
    set local role anon;
  else
    set local role authenticated;
  end if;
end $$;

-- ---------------- not signed in ----------------
select pg_temp.act_as('');
select ok((select count(*) from public.settings) > 30, 'before login: settings can be read');
select ok((select count(*) from public.work_types) = 29, 'before login: work types can be read');
select throws_ok($$ select * from public.profiles $$, '42501', null,
  'before login: no access to profiles');
reset role;

-- ---------------- the worker ----------------
select pg_temp.act_as('00000000-0000-0000-0000-00000000000b');
select is((select count(*)::int from public.profiles), 1, 'worker sees only their own profile row');
select is((select name from public.people where id = '00000000-0000-0000-0000-00000000000f'),
  'Farmer', 'worker sees the farmer''s public card');
select throws_ok($$ select phone from public.people $$, '42703', null,
  'public card has no phone number');
select is(public.contact_phone('00000000-0000-0000-0000-00000000000f'), '+919800000010',
  'worker on an accepted job can get the farmer''s number to call');
select ok(length(public.job_start_code_secret('00000000-0000-0000-0000-0000000000f1')) = 32,
  'accepted worker can make the start code offline');
select is((select count(*)::int from public.places), 1, 'accepted worker can see the farm pin');
select throws_ok($$ update public.profiles set strikes = 0 $$, '42501', null,
  'worker cannot clear their own strikes');
select throws_ok($$ update public.profiles set phone = '+919999999999' $$, '42501', null,
  'worker cannot change their phone number directly');
update public.profiles set name = 'Worker B', e_shram_uan = '123456789012';
select is((select name from public.profiles), 'Worker B', 'worker can edit their own name and UAN');
select throws_ok($$ update public.people set name = 'x' $$, '42501', null,
  'nobody can write through the public cards');
select is((select count(*)::int from public.ratings), 0,
  'a rating received stays hidden until it is revealed');
select throws_ok($$ insert into public.jobs (employer_id, work_type_id, workers_needed, starts_at, rate, place_id)
                   values (auth.uid(), 'cotton', 500, now(), 1, '00000000-0000-0000-0000-0000000000e1') $$,
  '42501', null, 'jobs cannot be written directly (server rules check the limits)');
insert into public.complaints (user_id, job_id, category)
values (auth.uid(), '00000000-0000-0000-0000-0000000000f1', 'pay');
select is((select count(*)::int from public.complaints), 1, 'worker can send a complaint about their job');
select throws_ok($$ insert into public.complaints (user_id, category)
                   values ('00000000-0000-0000-0000-00000000000c', 'pay') $$,
  '42501', null, 'cannot send a complaint in someone else''s name');
update public.settings set value = '1000' where key = 'checkin_radius_m';
reset role;
select is(public.setting_int('checkin_radius_m'), 200, 'a worker cannot change settings');

-- ---------------- the stranger ----------------
select pg_temp.act_as('00000000-0000-0000-0000-00000000000c');
select is((select count(*)::int from public.jobs), 1, 'stranger sees the open job (for alerts)');
select throws_ok($$ select start_code_secret from public.jobs $$, '42501', null,
  'stranger cannot read the start-code secret column');
select throws_ok($$ select public.job_start_code_secret('00000000-0000-0000-0000-0000000000f1') $$,
  '42501', null, 'stranger cannot get the start code');
select is((select count(*)::int from public.places), 0, 'stranger cannot see the farm pin');
select is(public.contact_phone('00000000-0000-0000-0000-00000000000f'), null,
  'stranger cannot get anyone''s phone number');
select is((select count(*)::int from public.complaints), 0, 'stranger cannot see others'' complaints');
select is((select count(*)::int from public.job_responses), 0, 'stranger cannot see who accepted');
select throws_ok($$ insert into public.admins (user_id) values (auth.uid()) $$, '42501', null,
  'nobody can make themselves an admin');
reset role;

-- ---------------- rating reveal ----------------
update public.ratings set revealed_at = now() - interval '1 minute';
select pg_temp.act_as('00000000-0000-0000-0000-00000000000b');
select is((select count(*)::int from public.ratings), 1, 'after reveal the worker sees the rating');
reset role;

-- ---------------- the admin ----------------
select pg_temp.act_as('00000000-0000-0000-0000-00000000000d');
update public.settings set value = '300' where key = 'checkin_radius_m';
select is((select count(*)::int from public.complaints), 1, 'admin sees all complaints');
select is((select count(*)::int from public.profiles), 4, 'admin sees all profiles');
reset role;
select is(public.setting_int('checkin_radius_m'), 300, 'admin can change settings');

select * from finish();
rollback;
