-- Contractors bring a group: places, check-in with how many came, pay for
-- all; admin phone numbers.
begin;
select plan(12);

insert into auth.users (id, phone) values
  ('00000000-0000-0000-0000-000000000bf0', '919800001100'),
  ('00000000-0000-0000-0000-000000000bc1', '919800001101'),
  ('00000000-0000-0000-0000-000000000ba2', '919800001102');
update public.villages set location = extensions.st_geogfromtext('POINT(78.130 20.390)') where id = 'v1';
update public.profiles set village_id = 'v1', name = 'P' || right(id::text, 2)
 where id::text like '00000000-0000-0000-0000-000000000b%';
insert into public.places (id, owner_id, village_id, location) values
  ('00000000-0000-0000-0000-000000000be0', '00000000-0000-0000-0000-000000000bf0', 'v1',
   extensions.st_geogfromtext('POINT(78.1310 20.3910)'));

create function pg_temp.act_as(who text) returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claim.sub', who, true);
  set local role authenticated;
end $$;
create function pg_temp.code_at(p_job uuid, p_at timestamptz) returns text language sql security definer as $$
  select public.start_code_for(j.start_code_secret, public.start_code_window(p_at), 0,
                               public.setting_int('start_code_length'))
    from public.jobs j where j.id = p_job
$$;
create temp table t (k text primary key, v text);
grant all on t to authenticated;

-- A job for 9 workers starting in 30 minutes.
select pg_temp.act_as('00000000-0000-0000-0000-000000000bf0');
insert into t values ('job', public.post_job('cotton', 9, now() + interval '30 minutes', 400,
  '00000000-0000-0000-0000-000000000be0'));
reset role;

-- The contractor (c1) brings 8.
select pg_temp.act_as('00000000-0000-0000-0000-000000000bc1');
select throws_ok(format('select public.accept_job(%L, 10)', (select v from t where k = 'job')),
  'KM004', null, 'a group bigger than the places left is refused');
select lives_ok(format('select public.accept_job(%L, 8)', (select v from t where k = 'job')),
  'a contractor takes 8 places at once');
select is((select group_size from public.worker_current_job()), 8, 'the contractor sees their group size');
reset role;

select pg_temp.act_as('00000000-0000-0000-0000-000000000ba2');
select is((select workers_needed - workers_taken from public.jobs_near_me()
            where job_id = (select v::uuid from t where k = 'job')), 1,
  'another worker sees 1 place left, not 8');
select public.accept_job((select v::uuid from t where k = 'job'));
reset role;

select pg_temp.act_as('00000000-0000-0000-0000-000000000bf0');
select is((select accepted from public.farmer_my_jobs() where job_id = (select v::uuid from t where k = 'job')), 9,
  'the farmer sees 9 of 9 coming');
select is((select status::text from public.jobs where id = (select v::uuid from t where k = 'job')), 'filled',
  'the job is full');
select public.start_work((select v::uuid from t where k = 'job'), null, null, null);
reset role;

-- 7 of the 8 came.
select pg_temp.act_as('00000000-0000-0000-0000-000000000bc1');
select is(public.check_in((select v::uuid from t where k = 'job'),
  pg_temp.code_at((select v::uuid from t where k = 'job'), now()), 20.391, 78.131, 10, false, null, 7) ->> 'result',
  'checked_in', 'the contractor checks the group in with the code');
reset role;

select pg_temp.act_as('00000000-0000-0000-0000-000000000bf0');
select is((select people from public.job_workers((select v::uuid from t where k = 'job'))
            where worker_id = '00000000-0000-0000-0000-000000000bc1'), 7,
  'the farmer sees 7 people came with the contractor');
select public.mark_attendance((select v::uuid from t where k = 'job'), '00000000-0000-0000-0000-000000000ba2', true);
select public.finish_work((select v::uuid from t where k = 'job'));
reset role;
select is((select amount from public.receipts where worker_id = '00000000-0000-0000-0000-000000000bc1'), 2800,
  'the contractor''s receipt is for 7 people (7 x 400)');
select is((select amount from public.receipts where worker_id = '00000000-0000-0000-0000-000000000ba2'), 400,
  'a single worker is paid for one');

-- Admin phone numbers.
select pg_temp.act_as('00000000-0000-0000-0000-000000000bf0');
select ok(not public.is_admin(), 'a number not on the list is not an admin');
reset role;
insert into public.admin_phones (phone) values ('9800001100');
select pg_temp.act_as('00000000-0000-0000-0000-000000000bf0');
select ok(public.is_admin(), 'logging in with a number on the admin list makes you an admin');
reset role;

select * from finish();
rollback;
