-- More kinds of work, "Other work" with the farmer's own words, village search.
begin;
select plan(17);

insert into auth.users (id, phone) values
  ('00000000-0000-0000-0000-0000000000f5', '919800000500'),  -- farmer
  ('00000000-0000-0000-0000-0000000000a5', '919800000501');  -- worker
update public.villages set location = extensions.st_geogfromtext('POINT(78.130 20.390)') where id = 'v1';
update public.villages set name_mr = 'हिंगणघाट', name_hi = 'हिंगनघाट', name_en = 'Hinganghat',
  taluka = 'Hinganghat', taluka_mr = 'हिंगणघाट', district = 'Wardha', district_mr = 'वर्धा' where id = 'v2';
update public.villages set name_mr = 'वडनेर', name_hi = 'वडनेर', name_en = 'Wadner',
  taluka = 'Hinganghat', taluka_mr = 'हिंगणघाट', district = 'Wardha', district_mr = 'वर्धा' where id = 'v3';
update public.profiles set village_id = 'v1', name = 'P' || right(id::text, 2);

create function pg_temp.act_as(who text) returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claim.sub', who, true);
  set local role authenticated;
end $$;
create temp table t (k text primary key, v text);
grant all on t to authenticated;

-- Work types come in five groups, with "other" last.
select set_eq($$ select distinct grp from public.work_types $$,
  array['farm', 'driving', 'building', 'home_shop', 'other'], 'work types are in five groups');
select is((select id from public.work_types order by sort desc limit 1), 'other', '"Other work" is last');

-- Other work needs the farmer's own title; title and description are kept.
select pg_temp.act_as('00000000-0000-0000-0000-0000000000f5');
insert into t values ('place', public.my_farm_place(20.3910, 78.1310));
select throws_ok($$ select public.post_job('other', 2, now() + interval '1 day', 400,
  (select v::uuid from t where k = 'place')) $$, 'KM003', null, 'other work without a title is refused');
select throws_ok($$ select public.post_job('other', 2, now() + interval '1 day', 400,
  (select v::uuid from t where k = 'place'), false, '   ') $$, 'KM003', null, 'a blank title is refused');
select throws_ok($$ select public.post_job('other', 2, now() + interval '1 day', 400,
  (select v::uuid from t where k = 'place'), false, repeat('x', 61)) $$, 'KM003', null, 'a very long title is refused');
insert into t values ('job', public.post_job('other', 2, now() + interval '1 day', 500,
  (select v::uuid from t where k = 'place'), false, ' Fence repair ', 'Bring a hammer'));
select is((select work_title || ' / ' || description from public.farmer_current_job()),
  'Fence repair / Bring a hammer', 'the farmer sees the title and description, trimmed');

-- The worker sees it in alerts with the same words.
select pg_temp.act_as('00000000-0000-0000-0000-0000000000a5');
select is((select work_title from public.jobs_near_me() where work_type_id = 'other'), 'Fence repair',
  'the worker''s alert shows the farmer''s own title');
select lives_ok($$ select public.accept_job((select v::uuid from t where k = 'job')) $$, 'the worker accepts');
select is((select description from public.worker_current_job()), 'Bring a hammer',
  'the accepted worker sees the description');

-- Village search: Marathi, English, part of a name, taluka.
select is((select array_agg(id order by id) from public.search_villages('हिंगण')), array['v2', 'v3'],
  'Marathi search finds the village and others in its taluka');
select is((select id from public.search_villages('hing') limit 1), 'v2',
  'English search, names starting with the text first');
select is((select count(*)::int from public.search_villages('   ')), 0, 'empty search finds nothing');
select is((select id from public.search_villages('हिंगनघाट') limit 1), 'v2',
  'a common spelling mix-up (न for ण) still finds the village');
select is((select id from public.search_villages('hinganghaat') limit 1), 'v2',
  'a close English spelling still finds the village');

-- A village not in the list can be typed.
select lives_ok($$ update public.profiles set village_other = 'Nava gaon'
  where id = '00000000-0000-0000-0000-0000000000a5' $$, 'a person can type a village that is not listed');

-- Speak-to-type: a daily limit per person (setting speech_max_per_day).
reset role;
update public.settings set value = '2' where key = 'speech_max_per_day';
select pg_temp.act_as('00000000-0000-0000-0000-0000000000a5');
select is(array[public.speech_take_turn(), public.speech_take_turn()], array[true, true], 'two uses allowed');
select is(public.speech_take_turn(), false, 'the third use today is refused');

select * from finish();
rollback;
