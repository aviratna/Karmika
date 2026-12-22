-- Kaam Mitra · more kinds of work, "Other work" with the farmer's own words,
-- and village search.
--
-- 1. Work types get a group (farm / driving / building / home and shop /
--    other) so the app can show them under headings.
-- 2. A job can carry its own title and a short description. A job of type
--    'other' must have a title ("What work?").
-- 3. Villages get Marathi taluka and district names and the government
--    (LGD) and 2011 Census codes; search_villages() finds a village by any
--    part of its Marathi, Hindi or English name.
-- 4. A person whose village is not in the list can type its name.

-- ---------------------------------------------------------------------
-- 1. Work groups
-- ---------------------------------------------------------------------
alter table public.work_types
  add column grp text not null default 'farm'
    check (grp in ('farm', 'driving', 'building', 'home_shop', 'other'));

update public.work_types set grp = 'driving'  where id = 'tractor';
update public.work_types set grp = 'building' where id in ('construction', 'loading');

-- ---------------------------------------------------------------------
-- 2. Job title and description
-- ---------------------------------------------------------------------
alter table public.jobs
  add column work_title  text check (char_length(work_title) <= 60),
  add column description text check (char_length(description) <= 300),
  add constraint jobs_other_needs_title
    check (work_type_id <> 'other' or coalesce(btrim(work_title), '') <> '');

grant select (work_title, description) on public.jobs to authenticated;

drop function public.post_job(text, integer, timestamptz, integer, uuid, boolean);
create function public.post_job(
  p_work_type_id text, p_workers_needed integer, p_starts_at timestamptz,
  p_rate integer, p_place_id uuid, p_transport boolean default false,
  p_work_title text default null, p_description text default null)
returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := public._me();
  v_id uuid;
  v_title text := nullif(btrim(p_work_title), '');
  v_desc text := nullif(btrim(p_description), '');
begin
  perform public._require_not_blocked(me);
  if not exists (select 1 from public.places where id = p_place_id and owner_id = me) then
    raise exception 'not your farm' using errcode = 'KM009';
  end if;
  if not exists (select 1 from public.work_types where id = p_work_type_id and active) then
    raise exception 'unknown work type' using errcode = 'KM003';
  end if;
  if p_work_type_id = 'other' and v_title is null then
    raise exception 'other work needs a title' using errcode = 'KM003';
  end if;
  if char_length(v_title) > 60 or char_length(v_desc) > 300 then
    raise exception 'title or description too long' using errcode = 'KM003';
  end if;
  if p_workers_needed is null
     or p_workers_needed < public.setting_int('workers_min')
     or p_workers_needed > public.setting_int('workers_max') then
    raise exception 'workers must be % to %', public.setting_int('workers_min'),
      public.setting_int('workers_max') using errcode = 'KM003';
  end if;
  if p_rate is null or p_rate < public.setting_int('post_rate_min') then
    raise exception 'rate below %', public.setting_int('post_rate_min') using errcode = 'KM003';
  end if;
  if p_starts_at is null or p_starts_at <= now() then
    raise exception 'start time must be in the future' using errcode = 'KM010';
  end if;
  insert into public.jobs (employer_id, work_type_id, workers_needed, starts_at, rate, place_id,
                           transport_provided, work_title, description)
  values (me, p_work_type_id, p_workers_needed, p_starts_at, p_rate, p_place_id,
          coalesce(p_transport, false), v_title, v_desc)
  returning id into v_id;
  update public.profiles set roles = array_append(roles, 'farmer')
   where id = me and not ('farmer' = any (roles));
  return v_id;
end $$;

-- The screens' read functions now also return the title and description.
drop function public.jobs_near_me();
create function public.jobs_near_me() returns table (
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
     and not exists (select 1 from public.job_responses r
                     where r.job_id = j.id and r.worker_id = me and r.status in ('declined', 'cancelled'))
     and (home is null
          or extensions.st_dwithin(home, pl.location, public.setting_int('alert_radius_km') * 1000))
   order by j.starts_at, 8 nulls last;
end $$;

drop function public.farmer_current_job();
create function public.farmer_current_job() returns table (
  job_id uuid, work_type_id text, workers_needed integer, starts_at timestamptz, rate integer,
  village_id text, status public.job_status, place_lat double precision, place_lng double precision,
  radius_m integer, work_title text, description text)
language sql stable security definer set search_path = '' as $$
  select j.id, j.work_type_id, j.workers_needed, j.starts_at, j.rate, pl.village_id, j.status,
         extensions.st_y(pl.location::extensions.geometry), extensions.st_x(pl.location::extensions.geometry),
         coalesce(pl.geofence_m, public.setting_int('checkin_radius_m')), j.work_title, j.description
    from public.jobs j join public.places pl on pl.id = j.place_id
   where j.employer_id = auth.uid()
     and (j.status in ('open', 'filled', 'started')
          or (j.status = 'finished' and j.finished_at > now() - interval '2 days'))
   order by (j.status = 'finished'), j.starts_at desc
   limit 1
$$;

drop function public.worker_current_job();
create function public.worker_current_job() returns table (
  job_id uuid, work_type_id text, workers_needed integer, starts_at timestamptz, rate integer,
  village_id text, status public.job_status, farmer_id uuid, farmer_name text,
  farmer_rating numeric, farmer_phone text, place_lat double precision, place_lng double precision,
  radius_m integer, checked_in_at timestamptz, needs_reconfirm boolean,
  receipt_id uuid, receipt_answer public.receipt_answer, rated_farmer boolean,
  work_title text, description text)
language sql stable security definer set search_path = '' as $$
  select j.id, j.work_type_id, j.workers_needed, j.starts_at, r.agreed_rate, pl.village_id, j.status,
         e.id, e.name, e.rating_avg, e.phone,
         extensions.st_y(pl.location::extensions.geometry), extensions.st_x(pl.location::extensions.geometry),
         coalesce(pl.geofence_m, public.setting_int('checkin_radius_m')),
         a.check_in_at, r.needs_reconfirm, rc.id, rc.worker_response,
         exists (select 1 from public.ratings rt
                 where rt.job_id = j.id and rt.from_user = auth.uid() and rt.to_user = e.id),
         j.work_title, j.description
    from public.job_responses r
    join public.jobs j on j.id = r.job_id
    join public.places pl on pl.id = j.place_id
    join public.profiles e on e.id = j.employer_id
    left join public.attendance a on a.job_id = j.id and a.worker_id = r.worker_id
    left join public.receipts rc on rc.job_id = j.id and rc.worker_id = r.worker_id
   where r.worker_id = auth.uid() and r.status = 'accepted' and j.status <> 'cancelled'
     and (j.status <> 'finished'
          or (rc.id is not null and j.finished_at > now() - interval '2 days'
              and (rc.worker_response is null
                   or not exists (select 1 from public.ratings rt
                                  where rt.job_id = j.id and rt.from_user = auth.uid()))))
   order by (j.status = 'finished'), j.starts_at
   limit 1
$$;

-- ---------------------------------------------------------------------
-- 3. Villages: Marathi taluka / district, official codes, forgiving search
-- ---------------------------------------------------------------------
alter table public.villages
  add column taluka_mr   text not null default '',
  add column district_mr text not null default '',
  add column lgd_code    integer unique,
  add column census_code integer;

-- Forgiving search: letters people often mix up count as the same
-- (ण/न, ळ/ल, ी/ि, ू/ु, ँ/ं, ऱ/र), and close spellings still match
-- (trigram similarity), so "हिंगनघाट" or "hinganghaat" finds हिंगणघाट.
create extension if not exists pg_trgm with schema extensions;

create function public._loose(t text) returns text
language sql immutable set search_path = '' as $$
  select lower(translate(coalesce(t, ''), 'णळीूँऱ', 'नलिुंर'))
$$;

-- Indexes so a search over thousands of villages stays fast.
create index villages_name_mr_trgm on public.villages using gin (public._loose(name_mr) extensions.gin_trgm_ops);
create index villages_name_hi_trgm on public.villages using gin (public._loose(name_hi) extensions.gin_trgm_ops);
create index villages_name_en_trgm on public.villages using gin (lower(name_en) extensions.gin_trgm_ops);
create index villages_taluka_trgm on public.villages using gin (lower(taluka) extensions.gin_trgm_ops);
create index villages_taluka_mr_trgm on public.villages using gin (public._loose(taluka_mr) extensions.gin_trgm_ops);

-- Finds villages by any part of their Marathi, Hindi or English name (or
-- the start of the taluka), or by a close spelling. Exact starts first,
-- then the closest spellings.
create function public.search_villages(p_q text, p_limit integer default 30)
returns table (id text, name_mr text, name_hi text, name_en text,
               taluka text, taluka_mr text, district text, district_mr text)
language plpgsql stable security definer
set search_path = ''
set pg_trgm.word_similarity_threshold = 0.5
as $$
declare
  t text := lower(btrim(coalesce(p_q, '')));
  l text := public._loose(btrim(coalesce(p_q, '')));
  n integer := least(greatest(coalesce(p_limit, 30), 1), 100);
begin
  if char_length(t) < 1 then
    return;
  end if;
  return query
  with found as (
    select v.id, v.name_mr, v.name_hi, v.name_en, v.taluka, v.taluka_mr, v.district, v.district_mr,
           (public._loose(v.name_mr) like l || '%' or public._loose(v.name_hi) like l || '%'
            or lower(v.name_en) like t || '%') as starts,
           (public._loose(v.name_mr) like '%' || l || '%' or public._loose(v.name_hi) like '%' || l || '%'
            or lower(v.name_en) like '%' || t || '%') as in_name,
           greatest(extensions.word_similarity(l, public._loose(v.name_mr)),
                    extensions.word_similarity(t, lower(v.name_en))) as close
      from public.villages v
     where v.active
       and (public._loose(v.name_mr) like '%' || l || '%'
            or public._loose(v.name_hi) like '%' || l || '%'
            or lower(v.name_en) like '%' || t || '%'
            or lower(v.taluka) like t || '%'
            or public._loose(v.taluka_mr) like l || '%'
            or (char_length(t) >= 3 and (l operator(extensions.<%) public._loose(v.name_mr)
                                         or l operator(extensions.<%) public._loose(v.name_hi)
                                         or t operator(extensions.<%) lower(v.name_en)))))
  select f.id, f.name_mr, f.name_hi, f.name_en, f.taluka, f.taluka_mr, f.district, f.district_mr
    from found f
   order by f.starts desc, f.in_name desc, f.close desc, char_length(f.name_en), f.name_en
   limit n;
end $$;

-- ---------------------------------------------------------------------
-- 4. Village not in the list
-- ---------------------------------------------------------------------
alter table public.profiles
  add column village_other text check (char_length(village_other) <= 60);
grant update (village_other) on public.profiles to authenticated;

-- ---------------------------------------------------------------------
-- Final lock (Supabase gives new functions to everyone by default)
-- ---------------------------------------------------------------------
revoke execute on function public._loose(text) from public, anon, authenticated;
revoke execute on function
  public.post_job(text, integer, timestamptz, integer, uuid, boolean, text, text),
  public.jobs_near_me(), public.farmer_current_job(), public.worker_current_job(),
  public.search_villages(text, integer)
  from public, anon;
grant execute on function
  public.post_job(text, integer, timestamptz, integer, uuid, boolean, text, text),
  public.jobs_near_me(), public.farmer_current_job(), public.worker_current_job(),
  public.search_villages(text, integer)
  to authenticated;
