-- The admin stats page: only admins, counts by area, "needs attention".
begin;
select plan(12);

insert into auth.users (id, phone) values
  ('00000000-0000-0000-0000-0000000000f6', '919800000600'),  -- farmer
  ('00000000-0000-0000-0000-0000000000a6', '919800000601'),  -- worker
  ('00000000-0000-0000-0000-0000000000d6', '919800000602');  -- admin
update public.villages set district = 'Wardha', taluka = 'Hinganghat' where id = 'v1';
update public.profiles set village_id = 'v1', name = 'P' || right(id::text, 2);
update public.profiles set roles = '{farmer}' where id = '00000000-0000-0000-0000-0000000000f6';
update public.profiles set village_id = null, village_other = 'Nava Gaon'
 where id = '00000000-0000-0000-0000-0000000000d6';
insert into public.admins (user_id) values ('00000000-0000-0000-0000-0000000000d6');
insert into public.places (id, owner_id, village_id, location) values
  ('00000000-0000-0000-0000-0000000000e6', '00000000-0000-0000-0000-0000000000f6', 'v1',
   extensions.st_geogfromtext('POINT(78.1310 20.3910)'));

-- This period: 2 jobs asking 10 and 5 workers; 1 worker found.
insert into public.jobs (id, employer_id, work_type_id, workers_needed, starts_at, rate, place_id) values
  ('00000000-0000-0000-0000-000000000601', '00000000-0000-0000-0000-0000000000f6', 'cotton', 10,
   now() + interval '1 day', 400, '00000000-0000-0000-0000-0000000000e6'),
  ('00000000-0000-0000-0000-000000000602', '00000000-0000-0000-0000-0000000000f6', 'truck_driver', 5,
   now() + interval '1 day', 800, '00000000-0000-0000-0000-0000000000e6');
insert into public.job_responses (job_id, worker_id, status, agreed_rate) values
  ('00000000-0000-0000-0000-000000000601', '00000000-0000-0000-0000-0000000000a6', 'accepted', 400);
-- One complaint and one no-show on the first job.
insert into public.complaints (user_id, job_id, category) values
  ('00000000-0000-0000-0000-0000000000a6', '00000000-0000-0000-0000-000000000601', 'pay');
insert into public.strikes (user_id, reason, job_id) values
  ('00000000-0000-0000-0000-0000000000a6', 'no_show', '00000000-0000-0000-0000-000000000601');

create function pg_temp.act_as(who text) returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claim.sub', who, true);
  set local role authenticated;
end $$;
create temp table t (k text primary key, v jsonb);
grant all on t to authenticated;

select pg_temp.act_as('00000000-0000-0000-0000-0000000000f6');
select is(public.am_i_admin(), false, 'a farmer is not an admin');
select throws_ok($$ select public.admin_dashboard(30) $$, '42501', null, 'a farmer cannot see the stats');

select pg_temp.act_as('00000000-0000-0000-0000-0000000000d6');
select is(public.am_i_admin(), true, 'the admin is an admin');
insert into t values ('d', public.admin_dashboard(30));
select is((select (v #>> '{totals,current,jobs_posted}')::int from t), 2, 'two jobs posted this period');
select is((select (v #>> '{totals,current,workers_asked}')::int from t), 15, '15 workers asked for');
select is((select (v #>> '{totals,current,workers_found}')::int from t), 1, '1 worker found');
select is((select (v #>> '{totals,current,complaints}')::int from t), 1, 'one complaint');
select is((select (v #>> '{totals,current,no_shows}')::int from t), 1, 'one no-show');
select is((select a ->> 'taluka' from t, jsonb_array_elements(v -> 'areas') a
            where a ->> 'district' = 'Wardha'), 'Hinganghat', 'jobs are counted under their taluka');
select ok((select a -> 'flags' ? 'few_workers' from t, jsonb_array_elements(v -> 'areas') a
            where a ->> 'taluka' = 'Hinganghat'), 'an area that found 1 of 15 workers needs attention');
select is((select jsonb_array_length(v -> 'weeks') from t), 12, '12 weeks of trend');
select is((select v #>> '{missing_villages,0,name}' from t), 'nava gaon', 'typed villages are listed to add later');

select * from finish();
rollback;
