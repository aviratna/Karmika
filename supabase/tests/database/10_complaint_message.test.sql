-- Help: a complaint carries the person's words and, optionally, their job.
begin;
select plan(4);

insert into auth.users (id, phone) values
  ('00000000-0000-0000-0000-000000000af0', '919800001000'),
  ('00000000-0000-0000-0000-000000000aa1', '919800001001');

create function pg_temp.act_as(who text) returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claim.sub', who, true);
  set local role authenticated;
end $$;

select pg_temp.act_as('00000000-0000-0000-0000-000000000aa1');
select lives_ok($$ insert into public.complaints (user_id, category, message)
  values ('00000000-0000-0000-0000-000000000aa1', 'pay', 'पैसे कमी दिले') $$,
  'a person can send their own words with a complaint');
select is((select message from public.complaints where user_id = '00000000-0000-0000-0000-000000000aa1'),
  'पैसे कमी दिले', 'and read them back');
select throws_ok($$ insert into public.complaints (user_id, category, message)
  values ('00000000-0000-0000-0000-000000000aa1', 'pay', repeat('x', 501)) $$,
  '23514', null, 'words are kept short (500 letters)');
select throws_ok($$ insert into public.complaints (user_id, category, notes)
  values ('00000000-0000-0000-0000-000000000aa1', 'pay', 'admin note') $$,
  '42501', null, 'people cannot write the admin notes');
reset role;

select * from finish();
rollback;
