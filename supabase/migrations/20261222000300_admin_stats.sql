-- Kaam Mitra · numbers for the admin stats page.
--
-- admin_dashboard(days) answers, for the last N days compared with the N
-- days before: how much work there was, how much of it filled workers,
-- where (district and taluka), which kinds of work, no-shows, complaints,
-- disputes and new people. Only admins (the admins table) can call it.
-- It returns counts only: no names or phone numbers.
--
-- "Needs attention" and "growing" use thresholds from the settings table
-- (admin_attention_* and admin_growth_pct).

create function public.admin_dashboard(p_days integer default 30)
returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
  d          integer := least(greatest(coalesce(p_days, 30), 1), 365);
  cur_from   timestamptz := now() - make_interval(days => d);
  prev_from  timestamptz := now() - make_interval(days => 2 * d);
  min_w      integer := public.setting_int('admin_attention_min_workers');
  fill_pct   integer := public.setting_int('admin_attention_fill_pct');
  ns_pct     integer := public.setting_int('admin_attention_noshow_pct');
  cmp_n      integer := public.setting_int('admin_attention_complaints');
  grow_pct   integer := public.setting_int('admin_growth_pct');
  result     jsonb;
begin
  if not public.is_admin() then
    raise exception 'admins only' using errcode = '42501';
  end if;

  drop table if exists pg_temp._j, pg_temp._e;

  -- Every job with its area and how many workers accepted it ("filled").
  create temp table _j on commit drop as
  select j.id, j.work_type_id, j.workers_needed, j.rate, j.status, j.created_at, j.finished_at,
         coalesce(nullif(v.district, ''), '?') as district,
         coalesce(nullif(v.taluka, ''), '?') as taluka,
         least(j.workers_needed,
               (select count(*)::integer from public.job_responses r
                 where r.job_id = j.id and r.status = 'accepted')) as filled
    from public.jobs j
    join public.places pl on pl.id = j.place_id
    left join public.villages v on v.id = pl.village_id
   where j.created_at >= prev_from;

  -- Things that happened on those jobs (no-shows, complaints, disputes).
  create temp table _e on commit drop as
  select 'no_show' as kind, s.created_at as at, s.job_id from public.strikes s
   where s.reason = 'no_show' and s.created_at >= prev_from
  union all
  select 'late_cancel', c.created_at, c.job_id from public.cancellations c
   where c.created_at >= prev_from and c.hours_before_start < public.setting_int('free_cancel_hours')
  union all
  select 'complaint', c.created_at, c.job_id from public.complaints c where c.created_at >= prev_from
  union all
  select 'dispute', r.responded_at, r.job_id from public.receipts r
   where r.worker_response = 'wrong' and r.responded_at >= prev_from;

  with
  totals as (
    select p.name,
      (select count(*) from _j where created_at >= p.f and created_at < p.t) as jobs_posted,
      (select coalesce(sum(workers_needed), 0) from _j
        where created_at >= p.f and created_at < p.t and status <> 'cancelled') as workers_asked,
      (select coalesce(sum(filled), 0) from _j
        where created_at >= p.f and created_at < p.t and status <> 'cancelled') as workers_found,
      (select count(*) from _j where created_at >= p.f and created_at < p.t and status = 'cancelled') as jobs_cancelled,
      (select count(*) from public.jobs where finished_at >= p.f and finished_at < p.t) as jobs_finished,
      (select coalesce(sum(amount), 0) from public.receipts where created_at >= p.f and created_at < p.t) as wages,
      (select count(*) from public.profiles where created_at >= p.f and created_at < p.t
         and 'worker' = any (roles)) as new_workers,
      (select count(*) from public.profiles where created_at >= p.f and created_at < p.t
         and 'farmer' = any (roles)) as new_farmers,
      (select count(*) from _e where kind = 'no_show' and at >= p.f and at < p.t) as no_shows,
      (select count(*) from _e where kind = 'late_cancel' and at >= p.f and at < p.t) as late_cancels,
      (select count(*) from _e where kind = 'complaint' and at >= p.f and at < p.t) as complaints,
      (select count(*) from _e where kind = 'dispute' and at >= p.f and at < p.t) as disputes
    from (values ('current', cur_from, now() + interval '1 second'),
                 ('previous', prev_from, cur_from)) as p(name, f, t)
  ),
  area_jobs as (
    select district, taluka,
           count(*) filter (where created_at >= cur_from) as jobs,
           count(*) filter (where created_at < cur_from) as jobs_before,
           coalesce(sum(workers_needed) filter (where created_at >= cur_from and status <> 'cancelled'), 0) as asked,
           coalesce(sum(filled) filter (where created_at >= cur_from and status <> 'cancelled'), 0) as filled,
           coalesce(avg(rate) filter (where created_at >= cur_from), 0)::integer as avg_rate
      from _j group by district, taluka
  ),
  area_events as (
    select j.district, j.taluka,
           count(*) filter (where e.kind = 'no_show') as no_shows,
           count(*) filter (where e.kind = 'complaint') as complaints,
           count(*) filter (where e.kind = 'dispute') as disputes
      from _e e join _j j on j.id = e.job_id
     where e.at >= cur_from
     group by j.district, j.taluka
  ),
  area_people as (
    select coalesce(nullif(v.district, ''), '?') as district,
           coalesce(nullif(v.taluka, ''), '?') as taluka,
           count(*) filter (where 'worker' = any (p.roles)) as workers,
           count(*) filter (where 'farmer' = any (p.roles)) as farmers
      from public.profiles p left join public.villages v on v.id = p.village_id
     group by 1, 2
  ),
  areas as (
    select coalesce(a.district, pp.district) as district, coalesce(a.taluka, pp.taluka) as taluka,
           coalesce(a.jobs, 0) as jobs, coalesce(a.jobs_before, 0) as jobs_before,
           coalesce(a.asked, 0) as asked, coalesce(a.filled, 0) as filled,
           coalesce(a.avg_rate, 0) as avg_rate,
           coalesce(ev.no_shows, 0) as no_shows, coalesce(ev.complaints, 0) as complaints,
           coalesce(ev.disputes, 0) as disputes,
           coalesce(pp.workers, 0) as workers, coalesce(pp.farmers, 0) as farmers
      from area_jobs a
      full join area_people pp on pp.district = a.district and pp.taluka = a.taluka
      left join area_events ev on ev.district = coalesce(a.district, pp.district)
                              and ev.taluka = coalesce(a.taluka, pp.taluka)
  ),
  areas_flagged as (
    select a.*,
      array_remove(array[
        case when a.asked >= min_w and a.filled * 100 < a.asked * fill_pct then 'few_workers' end,
        case when a.filled > 0 and a.no_shows * 100 > a.filled * ns_pct then 'no_shows' end,
        case when a.complaints + a.disputes >= cmp_n then 'complaints' end,
        case when a.jobs >= 5 and a.jobs * 100 >= a.jobs_before * (100 + grow_pct) then 'growing' end
      ], null) as flags
    from areas a
  ),
  weeks as (
    select w.week,
      (select count(*) from public.jobs j where date_trunc('week', j.created_at) = w.week) as jobs_posted,
      (select coalesce(sum(j.workers_needed), 0) from public.jobs j
        where date_trunc('week', j.created_at) = w.week and j.status <> 'cancelled') as workers_asked,
      (select count(*) from public.job_responses r join public.jobs j on j.id = r.job_id
        where r.status = 'accepted' and j.status <> 'cancelled'
          and date_trunc('week', j.created_at) = w.week) as workers_found,
      (select count(*) from public.profiles p where date_trunc('week', p.created_at) = w.week) as new_people,
      (select count(*) from public.complaints c where date_trunc('week', c.created_at) = w.week) as complaints,
      (select count(*) from public.strikes s
        where s.reason = 'no_show' and date_trunc('week', s.created_at) = w.week) as no_shows
    from generate_series(date_trunc('week', now()) - interval '11 weeks', date_trunc('week', now()),
                         interval '1 week') as w(week)
  ),
  work as (
    select j.work_type_id, wt.name_en, wt.name_mr, wt.grp,
           count(*) filter (where j.created_at >= cur_from) as jobs,
           count(*) filter (where j.created_at < cur_from) as jobs_before,
           coalesce(sum(j.workers_needed) filter (where j.created_at >= cur_from and j.status <> 'cancelled'), 0) as asked,
           coalesce(sum(j.filled) filter (where j.created_at >= cur_from and j.status <> 'cancelled'), 0) as filled,
           coalesce(avg(j.rate) filter (where j.created_at >= cur_from), 0)::integer as avg_rate
      from _j j join public.work_types wt on wt.id = j.work_type_id
     group by j.work_type_id, wt.name_en, wt.name_mr, wt.grp
  ),
  other_titles as (
    select lower(btrim(j.work_title)) as title, count(*) as jobs
      from public.jobs j
     where j.work_type_id = 'other' and j.created_at >= cur_from
     group by 1 order by 2 desc limit 10
  ),
  complaint_kinds as (
    select c.category::text as category,
           count(*) filter (where c.created_at >= cur_from) as new,
           count(*) filter (where c.status <> 'solved') as open,
           coalesce(max(extract(epoch from now() - c.created_at) / 86400)
                      filter (where c.status <> 'solved'), 0)::integer as oldest_open_days
      from public.complaints c
     group by 1
  ),
  open_complaints as (
    select c.number, c.category::text as category, c.status::text as status, c.created_at,
           coalesce(nullif(v.district, ''), '?') as district, coalesce(nullif(v.taluka, ''), '?') as taluka
      from public.complaints c
      left join public.jobs j on j.id = c.job_id
      left join public.places pl on pl.id = j.place_id
      left join public.villages v on v.id = pl.village_id
     where c.status <> 'solved'
     order by c.created_at
     limit 15
  ),
  missing_villages as (
    select lower(btrim(p.village_other)) as name, count(*) as people
      from public.profiles p
     where p.village_id is null and coalesce(btrim(p.village_other), '') <> ''
     group by 1 order by 2 desc limit 10
  )
  select jsonb_build_object(
    'days', d,
    'generated_at', now(),
    'totals', (select jsonb_object_agg(name, to_jsonb(totals) - 'name') from totals),
    'people', jsonb_build_object(
       'workers', (select count(*) from public.profiles where 'worker' = any (roles)),
       'farmers', (select count(*) from public.profiles where 'farmer' = any (roles)),
       'blocked', (select count(*) from public.profiles where blocked_until > now()),
       'with_eshram', (select count(*) from public.profiles where e_shram_uan is not null)),
    'areas', coalesce((select jsonb_agg(to_jsonb(a) order by cardinality(a.flags) desc, a.jobs desc,
                                        a.workers desc) from areas_flagged a), '[]'),
    'weeks', (select jsonb_agg(to_jsonb(w) order by w.week) from weeks w),
    'work_types', coalesce((select jsonb_agg(to_jsonb(w) order by w.jobs desc, w.name_en)
                              from work w where w.jobs + w.jobs_before > 0), '[]'),
    'other_titles', coalesce((select jsonb_agg(to_jsonb(o)) from other_titles o), '[]'),
    'complaint_kinds', coalesce((select jsonb_agg(to_jsonb(c)) from complaint_kinds c), '[]'),
    'open_complaints', coalesce((select jsonb_agg(to_jsonb(o)) from open_complaints o), '[]'),
    'missing_villages', coalesce((select jsonb_agg(to_jsonb(m)) from missing_villages m), '[]'),
    'thresholds', jsonb_build_object('min_workers', min_w, 'fill_pct', fill_pct,
                                     'noshow_pct', ns_pct, 'complaints', cmp_n, 'growth_pct', grow_pct)
  ) into result;

  return result;
end $$;

-- True when the signed-in person is an admin (the admin website asks this
-- right after login).
create function public.am_i_admin() returns boolean
language sql stable security definer set search_path = '' as $$
  select public.is_admin()
$$;

revoke execute on function public.admin_dashboard(integer), public.am_i_admin() from public, anon;
grant execute on function public.admin_dashboard(integer), public.am_i_admin() to authenticated;
