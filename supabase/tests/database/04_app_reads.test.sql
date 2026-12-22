-- What the screens read, and deleting an account.
begin;
select plan(16);

insert into auth.users (id, phone) values
  ('00000000-0000-0000-0000-0000000000f0', '919800000200'),  -- farmer
  ('00000000-0000-0000-0000-0000000000a1', '919800000201'),  -- accepted worker
  ('00000000-0000-0000-0000-0000000000a2', '919800000202'),  -- declined worker
  ('00000000-0000-0000-0000-0000000000c0', '919800000203');  -- another farmer
update public.villages set location = extensions.st_geogfromtext('POINT(78.130 20.390)') where id = 'v1';
update public.profiles set village_id = 'v1', name = 'P' || right(id::text, 2);

create function pg_temp.act_as(who text) returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claim.sub', who, true);
  set local role authenticated;
end $$;
create temp table t (k text primary key, v text);
grant all on t to authenticated;

-- Farmer: first farm made from the phone's GPS; asking again reuses it.
select pg_temp.act_as('00000000-0000-0000-0000-0000000000f0');
insert into t values ('place', public.my_farm_place(20.3910, 78.1310));
select is(public.my_farm_place(null, null)::text, (select v from t where k = 'place'),
  'the farmer''s farm is reused for the next job');
select is((select count(*)::int from public.farmer_current_job()), 0, 'no job yet: nothing to show');
insert into t values ('job', public.post_job('cotton', 3, now() + interval '1 hour', 400,
  (select v::uuid from t where k = 'place')));
select is((select job_id::text from public.farmer_current_job()), (select v from t where k = 'job'),
  'the farmer''s current job is shown');
reset role;

select pg_temp.act_as('00000000-0000-0000-0000-0000000000a1');
select is((select count(*)::int from public.worker_current_job()), 0, 'worker has no job before accepting');
select public.accept_job((select v::uuid from t where k = 'job'));
select is((select farmer_phone from public.worker_current_job()), '+919800000200',
  'after accepting, the worker gets the farmer''s number to call');
select ok((select place_lat between 20.39 and 20.392 from public.worker_current_job()),
  'and the farm pin for check-in');
reset role;
select pg_temp.act_as('00000000-0000-0000-0000-0000000000a2');
select public.decline_job((select v::uuid from t where k = 'job'));
reset role;

select pg_temp.act_as('00000000-0000-0000-0000-0000000000f0');
select is((select count(*)::int from public.job_workers((select v::uuid from t where k = 'job'))), 1,
  'the farmer sees the worker who accepted, not the one who declined');
select is((select phone from public.job_workers((select v::uuid from t where k = 'job'))), '+919800000201',
  'with their phone number');
select ok((select distance_m < 500 from public.job_workers((select v::uuid from t where k = 'job'))),
  'and how far they live');
-- Start work 300 m away: the pin moves to where the farmer stands.
select public.start_work((select v::uuid from t where k = 'job'), 20.3937, 78.1310, 10);
select ok((select place_lat > 20.393 from public.farmer_current_job()),
  'start work moves the farm pin to the farmer''s position');
select public.start_work((select v::uuid from t where k = 'job'), 21.0, 79.0, 900);
select ok((select place_lat < 20.4 from public.farmer_current_job()),
  'a very inaccurate GPS reading does not move the pin');
reset role;

select pg_temp.act_as('00000000-0000-0000-0000-0000000000c0');
select throws_ok($$ select * from public.job_workers((select v::uuid from t where k = 'job')) $$,
  'KM009', null, 'another farmer cannot see the workers or their numbers');
select public.set_alert_work_types('{cotton,spray,not_a_type}');
select is((select count(*)::int from public.worker_work_types where user_id = auth.uid()), 2,
  'alert work types are saved (unknown ones ignored)');
select public.set_alert_work_types('{farm}');
select is((select array_agg(work_type_id)::text from public.worker_work_types where user_id = auth.uid()),
  '{farm}', 'choosing again replaces the old choice');
reset role;

-- Delete my account: the profile and everything about me go.
select pg_temp.act_as('00000000-0000-0000-0000-0000000000a1');
select public.delete_my_account();
reset role;
select is((select count(*)::int from public.profiles where id = '00000000-0000-0000-0000-0000000000a1'), 0,
  'deleting the account removes the profile');
select is((select count(*)::int from public.job_responses where worker_id = '00000000-0000-0000-0000-0000000000a1'), 0,
  'and the worker''s answers to jobs');

select * from finish();
rollback;
