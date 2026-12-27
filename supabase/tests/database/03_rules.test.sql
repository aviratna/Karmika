-- The section 5 rules, acted out with a farmer and some workers.
begin;
select plan(58);

-- People: farmer F, workers W1 W2 W3, and W4 who lives far away.
insert into auth.users (id, phone) values
  ('00000000-0000-0000-0000-0000000000f0', '919800000100'),
  ('00000000-0000-0000-0000-0000000000a1', '919800000101'),
  ('00000000-0000-0000-0000-0000000000a2', '919800000102'),
  ('00000000-0000-0000-0000-0000000000a3', '919800000103'),
  ('00000000-0000-0000-0000-0000000000a4', '919800000104');
update public.villages set location = extensions.st_geogfromtext('POINT(78.130 20.390)') where id = 'v1';
update public.profiles set village_id = 'v1', name = 'P' || right(id::text, 2);
update public.profiles set home_location = extensions.st_geogfromtext('POINT(79.00 21.00)')
 where id = '00000000-0000-0000-0000-0000000000a4';   -- about 110 km away
insert into public.places (id, owner_id, village_id, location) values
  ('00000000-0000-0000-0000-0000000000e0', '00000000-0000-0000-0000-0000000000f0', 'v1',
   extensions.st_geogfromtext('POINT(78.1310 20.3910)'));
insert into public.places (id, owner_id, location) values
  ('00000000-0000-0000-0000-0000000000e9', '00000000-0000-0000-0000-0000000000a3',
   extensions.st_geogfromtext('POINT(78.20 20.40)'));

create function pg_temp.act_as(who text) returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claim.sub', who, true);
  set local role authenticated;
end $$;
create function pg_temp.code_now(p_job uuid) returns text language sql security definer as $$
  select public.start_code_for(j.start_code_secret, public.start_code_window(now()), 0,
                               public.setting_int('start_code_length'))
    from public.jobs j where j.id = p_job
$$;
create function pg_temp.code_at(p_job uuid, p_at timestamptz) returns text language sql security definer as $$
  select public.start_code_for(j.start_code_secret, public.start_code_window(p_at), 0,
                               public.setting_int('start_code_length'))
    from public.jobs j where j.id = p_job
$$;
create temp table t (k text primary key, v text);
grant all on t to authenticated;

-- ---------------- start code matches the app ----------------
select is(public.start_code_for('job-secret', 2996400, 0, 4), '8477',
  'server makes the same start code as the app (fixed example)');
select is(length(public.start_code_for('x', 1, 0, 6)), 6, 'start code length follows the setting');

-- ---------------- posting work (screen 5) ----------------
select pg_temp.act_as('00000000-0000-0000-0000-0000000000f0');
select throws_ok($$ select public.post_job('cotton', 51, now() + interval '1 hour', 400,
  '00000000-0000-0000-0000-0000000000e0') $$, 'KM003', null, 'more than 50 workers is refused');
select throws_ok($$ select public.post_job('cotton', 0, now() + interval '1 hour', 400,
  '00000000-0000-0000-0000-0000000000e0') $$, 'KM003', null, 'zero workers is refused');
select throws_ok($$ select public.post_job('cotton', 2, now() + interval '1 hour', 50,
  '00000000-0000-0000-0000-0000000000e0') $$, 'KM003', null, 'rate below the minimum is refused');
select throws_ok($$ select public.post_job('cotton', 2, now() - interval '1 hour', 400,
  '00000000-0000-0000-0000-0000000000e0') $$, 'KM010', null, 'a start time in the past is refused');
select throws_ok($$ select public.post_job('cotton', 2, now() + interval '1 hour', 400,
  '00000000-0000-0000-0000-0000000000e9') $$, 'KM009', null, 'cannot post on someone else''s farm');
insert into t values ('soon', public.post_job('cotton', 2, now() + interval '1 hour', 400,
  '00000000-0000-0000-0000-0000000000e0'));
insert into t values ('later', public.post_job('spray', 3, now() + interval '2 days', 450,
  '00000000-0000-0000-0000-0000000000e0'));
select ok((select 'farmer' = any (roles) from public.profiles where id = auth.uid()),
  'posting work makes you a farmer too');
reset role;

-- ---------------- alerts and accepting (screen 4) ----------------
select pg_temp.act_as('00000000-0000-0000-0000-0000000000a3');
select is((select count(*)::int from public.jobs_near_me()), 2, 'a nearby worker sees both new jobs');
select ok((select distance_m from public.jobs_near_me() limit 1) between 50 and 300,
  'the alert shows the distance to the farm');
insert into public.worker_work_types values (auth.uid(), 'spray');
select is((select count(*)::int from public.jobs_near_me()), 1, 'only the work types the worker chose');
select is((select count(*)::int from public.jobs_near_me(true)), 2, '"See all work" shows the other types too');
reset role;
select pg_temp.act_as('00000000-0000-0000-0000-0000000000a4');
select is((select count(*)::int from public.jobs_near_me()), 0,
  'a worker 110 km away gets no alert (alert_radius_km)');
reset role;

select pg_temp.act_as('00000000-0000-0000-0000-0000000000f0');
select throws_ok($$ select public.accept_job((select v::uuid from t where k = 'soon')) $$,
  'KM009', null, 'a farmer cannot accept their own job');
reset role;
select pg_temp.act_as('00000000-0000-0000-0000-0000000000a1');
select is(length(public.accept_job((select v::uuid from t where k = 'soon'))), 32,
  'accepting gives the phone the start-code secret (for offline check-in)');
select is(length(public.accept_job((select v::uuid from t where k = 'soon'))), 32,
  'pressing accept twice is harmless');
reset role;
select pg_temp.act_as('00000000-0000-0000-0000-0000000000a2');
select lives_ok($$ select public.accept_job((select v::uuid from t where k = 'soon')) $$, 'second worker accepts');
reset role;
select is((select status::text from public.jobs where id = (select v::uuid from t where k = 'soon')),
  'filled', 'job is marked full when enough workers accept');
select pg_temp.act_as('00000000-0000-0000-0000-0000000000a3');
select throws_ok($$ select public.accept_job((select v::uuid from t where k = 'soon')) $$,
  'KM004', null, 'nobody can accept a full job');
reset role;

-- ---------------- check-in (screen 21) ----------------
select pg_temp.act_as('00000000-0000-0000-0000-0000000000a1');
select is(public.check_in((select v::uuid from t where k = 'soon'), pg_temp.code_now((select v::uuid from t where k = 'soon')),
  20.4100, 78.1310, 10, false) ->> 'result', 'too_far', 'check-in 2 km away is refused');
select is(public.check_in((select v::uuid from t where k = 'soon'), pg_temp.code_now((select v::uuid from t where k = 'soon')),
  20.3910, 78.1310, 10, true) ->> 'result', 'fake_gps', 'fake GPS is refused');
select is(public.check_in((select v::uuid from t where k = 'soon'), pg_temp.code_now((select v::uuid from t where k = 'soon')),
  20.3910, 78.1310, 500, false) ->> 'result', 'weak_gps', 'very weak GPS is refused');
select is(public.check_in((select v::uuid from t where k = 'soon'), 'xxxx',
  20.3911, 78.1311, 10, false) ->> 'tries_left', '4', 'a wrong code says how many tries are left');
select is(public.check_in((select v::uuid from t where k = 'soon'), pg_temp.code_now((select v::uuid from t where k = 'soon')),
  20.3911, 78.1311, 10, false) ->> 'result', 'checked_in', 'right code, near the farm: checked in');
select is(public.check_in((select v::uuid from t where k = 'soon'), '0000',
  20.3911, 78.1311, 10, false) ->> 'result', 'already_in', 'checking in twice is harmless');
reset role;
select is((select count(*)::int from public.checkin_attempts
           where worker_id = '00000000-0000-0000-0000-0000000000a1'), 5,
  'every try is kept for disputes (too far, fake GPS, weak GPS, wrong code, success)');
select is((select result from public.checkin_attempts where mock_location), 'fake_gps',
  'the fake GPS try is logged');

-- Offline: the phone checked in 10 minutes ago and sends it now.
select pg_temp.act_as('00000000-0000-0000-0000-0000000000a2');
select is(public.check_in((select v::uuid from t where k = 'soon'),
  pg_temp.code_at((select v::uuid from t where k = 'soon'), now() - interval '10 minutes'),
  20.3909, 78.1309, 15, false, now() - interval '10 minutes') ->> 'result', 'checked_in',
  'an offline check-in sent later is accepted with the code of that time');
reset role;
select is((select device_time from public.attendance where worker_id = '00000000-0000-0000-0000-0000000000a2'),
  now() - interval '10 minutes', 'the offline check-in keeps the phone''s time');

-- Too many wrong codes locks check-in.
update public.settings set value = '3' where key = 'checkin_max_wrong_tries';
select pg_temp.act_as('00000000-0000-0000-0000-0000000000a3');
select public.accept_job((select v::uuid from t where k = 'later'));
reset role;
update public.jobs set starts_at = now() + interval '30 minutes' where id = (select v::uuid from t where k = 'later');
select pg_temp.act_as('00000000-0000-0000-0000-0000000000a3');
select public.check_in((select v::uuid from t where k = 'later'), '1111', 20.391, 78.131, 10, false);
select public.check_in((select v::uuid from t where k = 'later'), '2222', 20.391, 78.131, 10, false);
select public.check_in((select v::uuid from t where k = 'later'), '3333', 20.391, 78.131, 10, false);
select is(public.check_in((select v::uuid from t where k = 'later'), pg_temp.code_now((select v::uuid from t where k = 'later')),
  20.391, 78.131, 10, false) ->> 'result', 'locked', 'after too many wrong codes check-in is locked');
reset role;
update public.settings set value = '5' where key = 'checkin_max_wrong_tries';
update public.jobs set starts_at = now() + interval '2 days' where id = (select v::uuid from t where k = 'later');

-- ---------------- attendance and finishing (screens 20, 22, 23) ----------------
select pg_temp.act_as('00000000-0000-0000-0000-0000000000f0');
select is(length(public.start_work((select v::uuid from t where k = 'soon'))), 32, 'farmer starts work and gets the code');
select throws_ok($$ select public.mark_attendance((select v::uuid from t where k = 'soon'),
  '00000000-0000-0000-0000-0000000000a1', false) $$, 'KM004', null,
  'farmer cannot untick a worker who checked in with the code');
select is(public.finish_work((select v::uuid from t where k = 'soon')), 2, 'finishing makes a receipt for each worker');
reset role;
select is((select amount from public.receipts where worker_id = '00000000-0000-0000-0000-0000000000a1'), 400,
  'receipt amount is the agreed daily rate');
select is((select jobs_done from public.profiles where id = '00000000-0000-0000-0000-0000000000a1'), 1,
  'jobs done goes up');

select pg_temp.act_as('00000000-0000-0000-0000-0000000000a2');
select public.answer_receipt((select id from public.receipts where worker_id = auth.uid()), false, 'paid 300');
select is((select category::text from public.complaints where user_id = auth.uid()), 'pay',
  'a receipt marked wrong opens a pay complaint for the support team');
select throws_ok($$ select public.answer_receipt((select id from public.receipts where worker_id = auth.uid()), true) $$,
  'KM004', null, 'a receipt can be answered only once');
reset role;

-- ---------------- ratings (screen 18) ----------------
select pg_temp.act_as('00000000-0000-0000-0000-0000000000a1');
select public.rate((select v::uuid from t where k = 'soon'), '00000000-0000-0000-0000-0000000000f0', 'good', '{paid_on_time}');
select throws_ok($$ select public.rate((select v::uuid from t where k = 'soon'), '00000000-0000-0000-0000-0000000000a4', 'bad') $$,
  'KM009', null, 'you can only rate people you worked with');
reset role;
select pg_temp.act_as('00000000-0000-0000-0000-0000000000f0');
select is((select count(*)::int from public.ratings where to_user = auth.uid()), 0,
  'the farmer cannot see the worker''s rating yet');
select public.rate((select v::uuid from t where k = 'soon'), '00000000-0000-0000-0000-0000000000a1', 'good', '{on_time}');
select is((select count(*)::int from public.ratings where to_user = auth.uid()), 1,
  'once both have rated, both ratings are shown');
reset role;
select is((select rating_avg from public.profiles where id = '00000000-0000-0000-0000-0000000000a1'), 5.00::numeric,
  'the worker''s rating updates');

-- ---------------- cancelling (screen 9) and strikes ----------------
select pg_temp.act_as('00000000-0000-0000-0000-0000000000f0');
insert into t values ('tomorrow', public.post_job('farm', 2, now() + interval '3 hours', 400,
  '00000000-0000-0000-0000-0000000000e0'));
reset role;
select pg_temp.act_as('00000000-0000-0000-0000-0000000000a4');
select public.accept_job((select v::uuid from t where k = 'tomorrow'));
select is(public.cancel_my_place((select v::uuid from t where k = 'tomorrow'), 'sick') ->> 'strike_given', 'true',
  'cancelling 3 hours before start gives a strike (less than 6)');
select public.accept_job((select v::uuid from t where k = 'later'));
select is(public.cancel_my_place((select v::uuid from t where k = 'later'), 'other_work') ->> 'strike_given', 'false',
  'cancelling 2 days before start is free');
reset role;
select is((select strikes from public.profiles where id = '00000000-0000-0000-0000-0000000000a4'), 1,
  'the strike is counted on the profile');

-- Lowered rate: accepted workers are asked again, and may leave free.
select pg_temp.act_as('00000000-0000-0000-0000-0000000000a1');
select public.accept_job((select v::uuid from t where k = 'tomorrow'));
reset role;
select pg_temp.act_as('00000000-0000-0000-0000-0000000000f0');
select public.change_job_rate((select v::uuid from t where k = 'tomorrow'), 350);
reset role;
select ok((select needs_reconfirm from public.job_responses
           where worker_id = '00000000-0000-0000-0000-0000000000a1' and job_id = (select v::uuid from t where k = 'tomorrow')),
  'lowering the rate asks accepted workers again');
select pg_temp.act_as('00000000-0000-0000-0000-0000000000a1');
select is(public.cancel_my_place((select v::uuid from t where k = 'tomorrow'), 'rate') ->> 'strike_given', 'false',
  'leaving after the rate was lowered is free, even late');
reset role;

-- Farmer cancels: no strike while farmer_late_cancel_strikes = 0.
select pg_temp.act_as('00000000-0000-0000-0000-0000000000f0');
select is(public.cancel_job((select v::uuid from t where k = 'tomorrow'), 'rain') ->> 'strike_given', 'false',
  'farmer cancel gives no strike while the setting is 0');
reset role;

-- Three strikes block the account for three days.
select public._give_strike('00000000-0000-0000-0000-0000000000a4', 'admin', null);
select public._give_strike('00000000-0000-0000-0000-0000000000a4', 'admin', null);
select is((select blocked_until from public.profiles where id = '00000000-0000-0000-0000-0000000000a4'),
  now() + interval '3 days', '3 strikes = blocked for 3 days');
select pg_temp.act_as('00000000-0000-0000-0000-0000000000a4');
select throws_ok($$ select public.accept_job((select v::uuid from t where k = 'later')) $$,
  'KM002', null, 'a blocked worker cannot accept work');
reset role;

-- ---------------- automatic jobs ----------------
-- A job that started 2 hours ago; W3 accepted and never came.
insert into public.jobs (id, employer_id, work_type_id, workers_needed, starts_at, rate, place_id, status)
values ('00000000-0000-0000-0000-0000000000b1', '00000000-0000-0000-0000-0000000000f0', 'farm', 1,
        now() - interval '2 hours', 400, '00000000-0000-0000-0000-0000000000e0', 'filled');
insert into public.job_responses (job_id, worker_id, status, agreed_rate)
values ('00000000-0000-0000-0000-0000000000b1', '00000000-0000-0000-0000-0000000000a3', 'accepted', 400);
-- A receipt nobody answered for 4 hours; a rating waiting 49 hours.
update public.receipts set created_at = now() - interval '4 hours'
 where worker_id = '00000000-0000-0000-0000-0000000000a1';
insert into public.ratings (job_id, from_user, to_user, face, created_at)
values ('00000000-0000-0000-0000-0000000000b1', '00000000-0000-0000-0000-0000000000f0',
        '00000000-0000-0000-0000-0000000000a2', 'ok', now() - interval '49 hours');
-- W2 had a block that ended yesterday; W1 has a strike from 31 days ago and one from 10 days ago.
insert into public.strikes (user_id, reason, created_at) values
  ('00000000-0000-0000-0000-0000000000a2', 'no_show', now() - interval '5 days'),
  ('00000000-0000-0000-0000-0000000000a1', 'no_show', now() - interval '31 days');
update public.profiles set blocked_until = now() - interval '1 day' where id = '00000000-0000-0000-0000-0000000000a2';

select pg_temp.act_as('00000000-0000-0000-0000-0000000000a1');
select throws_ok($$ select public.run_maintenance() $$, '42501', null,
  'the app cannot run the automatic jobs');
reset role;
select is(public.run_maintenance() ->> 'no_shows', '1', 'automatic jobs run');

select ok((select absent from public.attendance where job_id = '00000000-0000-0000-0000-0000000000b1'),
  'no check-in 1 hour after start = marked absent');
select is((select count(*)::int from public.strikes where job_id = '00000000-0000-0000-0000-0000000000b1'
           and reason = 'no_show'), 1, 'and one no-show strike');
select is((select worker_response::text from public.receipts where worker_id = '00000000-0000-0000-0000-0000000000a1'),
  'auto', 'no answer to a receipt in 3 hours = accepted');
select ok((select revealed_at is not null from public.ratings where to_user = '00000000-0000-0000-0000-0000000000a2'),
  'a rating is shown after 48 hours even if the other side did not rate');
select ok((select blocked_until is null and strikes = 0 from public.profiles
           where id = '00000000-0000-0000-0000-0000000000a2'), 'an ended block is lifted and its strikes cleared');
select is((select clear_note from public.strikes where user_id = '00000000-0000-0000-0000-0000000000a1'
           and created_at = now() - interval '31 days'), 'forgiven', '30 days without a new strike clears one');
select is(public.run_maintenance() ->> 'no_shows', '0', 'running again does not punish twice');

select * from finish();
rollback;
