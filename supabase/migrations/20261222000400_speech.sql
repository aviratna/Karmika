-- Kaam Mitra · "speak to type" with Sarvam AI.
--
-- The app sends a short recording to the speech-to-text server function,
-- which asks Sarvam AI for the words and sends them back. The recording is
-- not stored anywhere by Kaam Mitra. Sarvam charges per use, so each person
-- may use it at most speech_max_per_day times a day (India time).

create table public.speech_uses (
  user_id  uuid not null references public.profiles (id) on delete cascade,
  day      date not null,
  uses     integer not null default 0,
  primary key (user_id, day)
);
alter table public.speech_uses enable row level security;  -- no direct access

-- Counts one use for the signed-in person. True if still within today's limit.
create function public.speech_take_turn() returns boolean
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := public._me();
  today date := (now() at time zone 'Asia/Kolkata')::date;
  n integer;
begin
  perform public._require_not_blocked(me);
  insert into public.speech_uses (user_id, day, uses) values (me, today, 1)
  on conflict (user_id, day) do update set uses = public.speech_uses.uses + 1
  returning uses into n;
  -- Only a week of counts is kept.
  delete from public.speech_uses where user_id = me and day < today - 7;
  return n <= public.setting_int('speech_max_per_day');
end $$;

revoke all on public.speech_uses from public, anon, authenticated;
revoke execute on function public.speech_take_turn() from public, anon;
grant execute on function public.speech_take_turn() to authenticated;
