-- Kaam Mitra · Phase 1 step 8: phone alerts (push notifications).
--
-- Events in the database (new work, someone coming, bids, pay changes,
-- cancellations, vehicle bookings) put alerts in an outbox. The send-push
-- function (supabase/functions/send-push) takes them and sends them with
-- Firebase Cloud Messaging, in each person's language. The texts come
-- from the app's translation files (keys starting with "push").
--
-- Privacy: an alert holds only what that person may already see in the
-- app. Phone tokens belong to the logged-in person and are removed at
-- log-out. Job alerts are held during quiet hours (push_quiet_*_hour,
-- India time); vehicle and cancellation alerts are not.

create table public.push_tokens (
  token       text primary key check (char_length(token) between 20 and 4096),
  user_id     uuid not null references public.profiles (id) on delete cascade,
  platform    text not null default 'android' check (platform in ('android', 'ios', 'web')),
  updated_at  timestamptz not null default now()
);
create index push_tokens_user_idx on public.push_tokens (user_id);

create table public.notifications (
  id          bigint generated always as identity primary key,
  user_id     uuid not null references public.profiles (id) on delete cascade,
  kind        text not null,
  params      jsonb not null default '{}'::jsonb,
  route       text not null default '/',
  urgent      boolean not null default false,
  created_at  timestamptz not null default now(),
  sent_at     timestamptz,
  tries       integer not null default 0,
  error       text
);
create index notifications_unsent_idx on public.notifications (id) where sent_at is null;

alter table public.push_tokens enable row level security;
alter table public.notifications enable row level security;
revoke all on public.push_tokens, public.notifications from public, anon, authenticated;

-- ---------------------------------------------------------------------
-- The phone registers / forgets its token.
-- ---------------------------------------------------------------------
create function public.save_push_token(p_token text, p_platform text default 'android') returns void
language plpgsql security definer set search_path = '' as $$
begin
  -- A shared phone: the token moves to whoever is logged in now.
  insert into public.push_tokens (token, user_id, platform) values (p_token, public._me(), coalesce(p_platform, 'android'))
  on conflict (token) do update set user_id = excluded.user_id, platform = excluded.platform, updated_at = now();
end $$;

create function public.forget_push_token(p_token text) returns void
language plpgsql security definer set search_path = '' as $$
begin
  delete from public.push_tokens where token = p_token and user_id = public._me();
end $$;

-- ---------------------------------------------------------------------
-- Putting alerts in the outbox.
-- ---------------------------------------------------------------------
-- Wakes the send-push function (pg_net) when its address is set. Without
-- pg_net (a test database) or an address, alerts just wait.
create function public._push_kick() returns void
language plpgsql security definer set search_path = '' as $$
declare url text := public.setting_text('push_function_url');
begin
  if coalesce(url, '') = '' then
    return;
  end if;
  begin
    execute 'select net.http_post(url := $1, body := ''{}''::jsonb, headers := ''{"Content-Type": "application/json"}''::jsonb)'
      using url;
  exception when others then
    raise notice 'push kick failed: %', sqlerrm;
  end;
end $$;

-- One alert for one person; never to the person who caused it, and only
-- if their phone has registered for alerts.
create function public._notify(p_user uuid, p_kind text, p_params jsonb, p_route text, p_urgent boolean default false)
returns void language plpgsql security definer set search_path = '' as $$
begin
  if p_user is null or p_user is not distinct from auth.uid() then
    return;
  end if;
  if not exists (select 1 from public.push_tokens where user_id = p_user) then
    return;
  end if;
  insert into public.notifications (user_id, kind, params, route, urgent)
  values (p_user, p_kind, coalesce(p_params, '{}'::jsonb), p_route, p_urgent);
end $$;

create function public._job_params(j public.jobs) returns jsonb
language sql stable set search_path = '' as $$
  select jsonb_build_object('job_id', j.id, 'work_type_id', j.work_type_id, 'work_title', j.work_title,
                            'rate', j.rate, 'starts_at', j.starts_at,
                            'village_id', (select village_id from public.places where id = j.place_id))
$$;

-- New work (or pay raised): workers near the farm who do this work.
create function public._notify_nearby(j public.jobs, p_kind text) returns void
language plpgsql security definer set search_path = '' as $$
declare farm extensions.geography;
begin
  if j.kind = 'permanent' or j.status <> 'open' or j.starts_at <= now() then
    return;
  end if;
  select location into farm from public.places where id = j.place_id;
  insert into public.notifications (user_id, kind, params, route)
  select p.id, p_kind,
         public._job_params(j) || jsonb_build_object('old_rate', j.previous_rate,
           'km', round((extensions.st_distance(coalesce(p.home_location, v.location), farm) / 1000)::numeric, 1)),
         '/alert?job=' || j.id
    from public.profiles p
    join public.villages v on v.id = p.village_id
   where p.id <> j.employer_id and 'worker' = any (p.roles)
     and (p.blocked_until is null or p.blocked_until < now())
     and exists (select 1 from public.push_tokens t where t.user_id = p.id)
     and coalesce(p.home_location, v.location) is not null
     and extensions.st_dwithin(coalesce(p.home_location, v.location), farm,
                               public.setting_int('alert_radius_km') * 1000)
     and (not exists (select 1 from public.worker_work_types w where w.user_id = p.id)
          or exists (select 1 from public.worker_work_types w
                      where w.user_id = p.id and w.work_type_id = j.work_type_id))
     -- Pay raised: not to those already coming or with a bid.
     and not exists (select 1 from public.job_responses r
                      where r.job_id = j.id and r.worker_id = p.id and r.status in ('accepted', 'bid'))
   order by extensions.st_distance(coalesce(p.home_location, v.location), farm)
   limit public.setting_int('push_new_job_max');
end $$;

create function public._jobs_alerts() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if tg_op = 'INSERT' then
    perform public._notify_nearby(new, 'new_job');
  elsif new.rate_raised_at is not null and new.rate_raised_at is distinct from old.rate_raised_at then
    perform public._notify_nearby(new, 'pay_raised');
  elsif new.status = 'cancelled' and old.status <> 'cancelled' then
    perform public._notify(r.worker_id, 'job_cancelled', public._job_params(new), '/my-work', true)
       from public.job_responses r where r.job_id = new.id and r.status = 'accepted';
  end if;
  return null;
end $$;
create trigger jobs_alerts after insert or update on public.jobs
  for each row execute function public._jobs_alerts();

create function public._responses_alerts() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  j public.jobs;
  who text;
  base jsonb;
begin
  select * into j from public.jobs where id = new.job_id;
  select name into who from public.profiles where id = new.worker_id;
  base := public._job_params(j) || jsonb_build_object('name', who);

  if new.status = 'accepted' and (tg_op = 'INSERT' or old.status <> 'accepted') then
    if auth.uid() is not distinct from j.employer_id then
      -- The farmer took this worker's bid.
      perform public._notify(new.worker_id, 'bid_accepted', base || jsonb_build_object('amount', new.agreed_rate), '/my-work');
    else
      perform public._notify(j.employer_id, 'worker_coming',
        base || jsonb_build_object('people', new.group_size, 'taken', public._taken(j.id), 'needed', j.workers_needed),
        '/responses');
    end if;
  elsif new.status = 'bid' and (tg_op = 'INSERT' or old.status <> 'bid' or old.bid_amount is distinct from new.bid_amount) then
    perform public._notify(j.employer_id, 'new_bid', base || jsonb_build_object('amount', new.bid_amount), '/responses');
  elsif tg_op = 'UPDATE' and new.status = 'rejected' and old.status = 'bid' then
    perform public._notify(new.worker_id, 'bid_refused', base || jsonb_build_object('amount', old.bid_amount),
                           '/alert?job=' || j.id);
  elsif tg_op = 'UPDATE' and new.status = 'cancelled' and old.status = 'accepted' then
    perform public._notify(j.employer_id, 'worker_cancelled', base, '/responses', true);
  end if;

  if tg_op = 'UPDATE' and new.needs_reconfirm and not old.needs_reconfirm then
    perform public._notify(new.worker_id, 'reconfirm', base, '/check-in', true);
  end if;
  return null;
end $$;
create trigger job_responses_alerts after insert or update on public.job_responses
  for each row execute function public._responses_alerts();

create function public._rides_alerts() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  base jsonb;
  driver text;
  s public.ride_stops;
begin
  select * into s from public.ride_stops where ride_id = new.id and seq = 1;
  select name into driver from public.profiles where id = new.driver_id;
  base := jsonb_build_object('fare', new.fare, 'workers', new.seats, 'pickup_at', new.pickup_at,
                             'village_id', s.village_id, 'label', s.label, 'name', driver, 'job_id', new.job_id);
  if tg_op = 'INSERT' then
    -- The stops are written just after the ride: the booking alert is sent
    -- from the stops trigger below instead.
    return null;
  end if;
  if new.status = old.status then
    return null;
  end if;
  if new.status = 'accepted' then
    perform public._notify(new.booked_by, 'ride_accepted', base, '/responses', true);
    perform public._notify(r.worker_id, 'ride_pickup',
                           base || (select public._job_params(j) from public.jobs j where j.id = new.job_id),
                           '/ride-track?job=' || new.job_id, true)
       from public.job_responses r where r.job_id = new.job_id and r.status = 'accepted';
  elsif new.status = 'declined' then
    perform public._notify(new.booked_by, 'ride_declined', base, '/responses', true);
  elsif new.status = 'cancelled' then
    perform public._notify(new.driver_id, 'ride_cancelled', base, '/driver', true);
  end if;
  return null;
end $$;
create trigger rides_alerts after update on public.rides
  for each row execute function public._rides_alerts();

-- A new booking: told to the driver once its pickup stop exists.
create function public._ride_booked_alert() returns trigger
language plpgsql security definer set search_path = '' as $$
declare r public.rides;
begin
  if new.seq <> 1 then
    return null;
  end if;
  select * into r from public.rides where id = new.ride_id;
  if r.status = 'requested' then
    perform public._notify(r.driver_id, 'ride_booked',
      jsonb_build_object('fare', r.fare, 'workers', r.seats, 'pickup_at', r.pickup_at,
                         'village_id', new.village_id, 'label', new.label),
      '/driver', true);
  end if;
  return null;
end $$;
create trigger ride_stops_alert after insert on public.ride_stops
  for each row execute function public._ride_booked_alert();

create function public._notifications_kick() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  perform public._push_kick();
  return null;
end $$;
create trigger notifications_kick after insert on public.notifications
  for each statement execute function public._notifications_kick();

-- ---------------------------------------------------------------------
-- For the send-push function only (service role).
-- ---------------------------------------------------------------------
-- Takes up to p_limit alerts to send now, with the person's language,
-- their phone tokens, and names already in that language.
create function public.push_take(p_limit integer default 100) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
  h integer := extract(hour from now() at time zone 'Asia/Kolkata');
  q_from integer := public.setting_int('push_quiet_from_hour');
  q_to integer := public.setting_int('push_quiet_to_hour');
  quiet boolean;
  out jsonb;
begin
  quiet := case when q_from > q_to then h >= q_from or h < q_to else h >= q_from and h < q_to end;

  -- Job alerts for work that is no longer open are not sent.
  update public.notifications n set sent_at = now(), error = 'stale'
   where n.sent_at is null and n.kind in ('new_job', 'pay_raised')
     and exists (select 1 from public.jobs j where j.id = (n.params ->> 'job_id')::uuid
                  and (j.status <> 'open' or j.starts_at <= now()));

  with picked as (
    select n.id from public.notifications n
     where n.sent_at is null and n.tries < 5 and (n.urgent or not quiet)
     order by n.id
     limit greatest(1, least(coalesce(p_limit, 100), 500))
     for update skip locked
  ), taken as (
    update public.notifications n set sent_at = now(), tries = n.tries + 1
      from picked where n.id = picked.id
    returning n.*
  )
  select coalesce(jsonb_agg(jsonb_build_object(
           'id', t.id, 'kind', t.kind, 'route', t.route, 'lang', p.language,
           'tokens', (select jsonb_agg(k.token) from public.push_tokens k where k.user_id = t.user_id),
           'params', t.params || jsonb_build_object(
             'work', coalesce(nullif(t.params ->> 'work_title', ''),
                              case p.language::text when 'hi' then wt.name_hi when 'en' then wt.name_en else wt.name_mr end),
             'place', coalesce(nullif(t.params ->> 'label', ''),
                               case p.language::text when 'hi' then v.name_hi when 'en' then v.name_en else v.name_mr end))
         ) order by t.id), '[]'::jsonb)
    into out
    from taken t
    join public.profiles p on p.id = t.user_id
    left join public.work_types wt on wt.id = t.params ->> 'work_type_id'
    left join public.villages v on v.id = t.params ->> 'village_id';
  return out;
end $$;

-- Sending failed (not a bad token): try again later, up to 5 times.
create function public.push_failed(p_ids bigint[], p_error text) returns void
language sql security definer set search_path = '' as $$
  update public.notifications set sent_at = case when tries >= 5 then now() end, error = left(p_error, 500)
   where id = any (p_ids)
$$;

-- Tokens Firebase says are no longer valid (app removed, new phone).
create function public.push_drop_tokens(p_tokens text[]) returns void
language sql security definer set search_path = '' as $$
  delete from public.push_tokens where token = any (p_tokens)
$$;

-- Every minute: send what waited (quiet hours over, retries).
do $$
begin
  if exists (select 1 from pg_available_extensions where name = 'pg_net') then
    begin
      create extension if not exists pg_net;
    exception when others then
      raise notice 'pg_net not usable here: %', sqlerrm;
    end;
  end if;
  if exists (select 1 from pg_extension where extname = 'pg_cron') then
    begin
      perform cron.schedule('kaam-mitra-push', '* * * * *',
        'select public._push_kick() where exists (select 1 from public.notifications where sent_at is null)');
    exception when others then
      raise notice 'pg_cron not usable here: %', sqlerrm;
    end;
  end if;
end $$;

revoke execute on function public._push_kick() from public, anon, authenticated;
revoke execute on function public._notify(uuid, text, jsonb, text, boolean) from public, anon, authenticated;
revoke execute on function public._job_params(public.jobs) from public, anon, authenticated;
revoke execute on function public._notify_nearby(public.jobs, text) from public, anon, authenticated;
revoke execute on function public._jobs_alerts() from public, anon, authenticated;
revoke execute on function public._responses_alerts() from public, anon, authenticated;
revoke execute on function public._rides_alerts() from public, anon, authenticated;
revoke execute on function public._ride_booked_alert() from public, anon, authenticated;
revoke execute on function public._notifications_kick() from public, anon, authenticated;
revoke execute on function public.push_take(integer) from public, anon, authenticated;
revoke execute on function public.push_failed(bigint[], text) from public, anon, authenticated;
revoke execute on function public.push_drop_tokens(text[]) from public, anon, authenticated;
revoke execute on function public.save_push_token(text, text) from public, anon;
revoke execute on function public.forget_push_token(text) from public, anon;
grant execute on function public.save_push_token(text, text) to authenticated;
grant execute on function public.forget_push_token(text) to authenticated;
do $$
begin
  if exists (select 1 from pg_roles where rolname = 'service_role') then
    grant execute on function public.push_take(integer) to service_role;
    grant execute on function public.push_failed(bigint[], text) to service_role;
    grant execute on function public.push_drop_tokens(text[]) to service_role;
  end if;
end $$;
