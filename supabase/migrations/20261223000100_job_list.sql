-- Worker's job list ("I need work" shows every job near them, one card at a
-- time with Next):
--  * a job the worker already accepted is left out (it is in "My work");
--  * a worker who cancelled early (no strike) sees the job again while
--    places are left; a late cancel (strike) or "No" keeps it hidden.
-- workers_taken was already returned; the card shows places left.

create or replace function public.jobs_near_me() returns table (
  job_id uuid, work_type_id text, workers_needed integer, workers_taken integer,
  starts_at timestamptz, rate integer, village_id text, distance_m integer,
  employer_id uuid, employer_name text, employer_rating numeric, transport_provided boolean,
  work_title text, description text)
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
         (select count(*)::integer from public.job_responses r where r.job_id = j.id and r.status = 'accepted'),
         j.starts_at, j.rate, pl.village_id,
         case when home is null then null
              else round(extensions.st_distance(home, pl.location))::integer end,
         e.id, e.name, e.rating_avg, j.transport_provided, j.work_title, j.description
    from public.jobs j
    join public.places pl on pl.id = j.place_id
    join public.profiles e on e.id = j.employer_id
   where j.status = 'open' and j.starts_at > now() and j.employer_id <> me
     and (not exists (select 1 from public.worker_work_types w where w.user_id = me)
          or j.work_type_id in (select w.work_type_id from public.worker_work_types w where w.user_id = me))
     -- said "No", or already coming
     and not exists (select 1 from public.job_responses r
                     where r.job_id = j.id and r.worker_id = me and r.status in ('declined', 'accepted'))
     -- cancelled late (with a strike): stays hidden
     and not exists (select 1 from public.job_responses r
                     where r.job_id = j.id and r.worker_id = me and r.status = 'cancelled'
                       and exists (select 1 from public.cancellations c
                                   where c.job_id = j.id and c.user_id = me and c.strike_given))
     and (home is null
          or extensions.st_dwithin(home, pl.location, public.setting_int('alert_radius_km') * 1000))
   order by j.starts_at, 8 nulls last;
end $$;

revoke all on function public.jobs_near_me() from public, anon;
grant execute on function public.jobs_near_me() to authenticated;
