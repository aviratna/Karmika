-- Kaam Mitra: a job the worker cancelled stays in My work for a day,
-- as "Cancelled by you" (cancelled_by_me), so they see what happened.
drop function public.worker_my_jobs();
create function public.worker_my_jobs() returns table (
  job_id uuid, work_type_id text, work_title text, starts_at timestamptz, rate integer,
  status public.job_status, village_id text, farmer_name text, checked_in boolean,
  receipt_answer public.receipt_answer, group_size integer, cancelled_by_me boolean)
language sql stable security definer set search_path = '' as $$
  select j.id, j.work_type_id, j.work_title, j.starts_at, coalesce(r.agreed_rate, j.rate),
         public._job_shown_status(j.status, j.starts_at),
         pl.village_id, e.name, a.check_in_at is not null, rc.worker_response, r.group_size,
         r.status = 'cancelled'
    from public.job_responses r
    join public.jobs j on j.id = r.job_id
    join public.places pl on pl.id = j.place_id
    join public.profiles e on e.id = j.employer_id
    left join public.attendance a on a.job_id = j.id and a.worker_id = r.worker_id
    left join public.receipts rc on rc.job_id = j.id and rc.worker_id = r.worker_id
    cross join lateral (select r.status = 'accepted' and j.status in ('open', 'filled', 'started')
                               and not public._job_stale(j.status, j.starts_at) as active) x
   where r.worker_id = auth.uid()
     and ((r.status = 'accepted'
           and (j.status in ('open', 'filled', 'started') or j.starts_at > now() - interval '30 days'))
          or (r.status = 'cancelled' and r.responded_at > now() - interval '1 day'
              and exists (select 1 from public.cancellations c
                           where c.job_id = j.id and c.user_id = r.worker_id and c.side = 'worker')))
   order by x.active desc, case when x.active then j.starts_at end, j.starts_at desc
   limit 50
$$;
revoke execute on function public.worker_my_jobs() from public, anon;
grant execute on function public.worker_my_jobs() to authenticated;
