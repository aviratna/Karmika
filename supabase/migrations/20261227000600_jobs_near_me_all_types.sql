-- Kaam Mitra: "See all work". jobs_near_me(true) leaves out the filter on
-- the worker's work types, for when nothing of their types is near.
drop function public.jobs_near_me();
create function public.jobs_near_me(p_all_types boolean default false) returns table (
  job_id uuid, work_type_id text, workers_needed integer, workers_taken integer,
  starts_at timestamptz, rate integer, village_id text, distance_m integer,
  employer_id uuid, employer_name text, employer_rating numeric, transport_provided boolean,
  work_title text, description text,
  previous_rate integer, pay_raised boolean, bid_closes_at timestamptz,
  my_bid integer, my_bid_status public.response_status)
language plpgsql stable security definer set search_path = '' as $$
declare
  me uuid := public._me();
  home extensions.geography;
begin
  select coalesce(p.home_location, v.location) into home
    from public.profiles p left join public.villages v on v.id = p.village_id
   where p.id = me;
  return query
  select j.id, j.work_type_id, j.workers_needed,
         public._taken(j.id),
         j.starts_at, j.rate, pl.village_id,
         case when home is null then null
              else round(extensions.st_distance(home, pl.location))::integer end,
         e.id, e.name, e.rating_avg, j.transport_provided, j.work_title, j.description,
         case when raised then j.previous_rate end, raised,
         case when j.bidding_allowed and j.bid_closes_at > now() then j.bid_closes_at end,
         mine.bid_amount, mine.status
    from public.jobs j
    join public.places pl on pl.id = j.place_id
    join public.profiles e on e.id = j.employer_id
    left join public.job_responses mine on mine.job_id = j.id and mine.worker_id = me
    cross join lateral (select j.rate_raised_at is not null
         and j.rate_raised_at > now() - make_interval(hours => public.setting_int('pay_raised_top_hours'))
         as raised) pr
   where j.status = 'open' and j.starts_at > now() and j.employer_id <> me
     and (p_all_types
          or not exists (select 1 from public.worker_work_types w where w.user_id = me)
          or j.work_type_id in (select w.work_type_id from public.worker_work_types w where w.user_id = me))
     -- already coming; or said "No" (shown again if the pay was raised after)
     and not exists (select 1 from public.job_responses r
                     where r.job_id = j.id and r.worker_id = me
                       and (r.status = 'accepted'
                            or (r.status = 'declined'
                                and (j.rate_raised_at is null or r.responded_at > j.rate_raised_at))))
     -- cancelled late (with a strike): stays hidden
     and not exists (select 1 from public.job_responses r
                     where r.job_id = j.id and r.worker_id = me and r.status = 'cancelled'
                       and exists (select 1 from public.cancellations c
                                   where c.job_id = j.id and c.user_id = me and c.strike_given))
     and (home is null
          or extensions.st_dwithin(home, pl.location, public.setting_int('alert_radius_km') * 1000))
   order by raised desc, j.starts_at, 8 nulls last;
end $$;
revoke execute on function public.jobs_near_me(boolean) from public, anon;
grant execute on function public.jobs_near_me(boolean) to authenticated;
