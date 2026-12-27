-- Kaam Mitra: Who is coming lists the workers who dropped out of a job
-- (name, when, reason), for the farmer who posted it.
create function public.job_dropouts(p_job uuid) returns table (
  worker_id uuid, name text, cancelled_at timestamptz, reason text, group_size integer)
language plpgsql stable security definer set search_path = '' as $$
begin
  if not exists (select 1 from public.jobs j where j.id = p_job and j.employer_id = auth.uid()) then
    raise exception 'not your job' using errcode = 'KM009';
  end if;
  return query
  select r.worker_id, p.name, c.created_at, c.reason, r.group_size
    from public.job_responses r
    join public.profiles p on p.id = r.worker_id
    join lateral (select c.created_at, c.reason from public.cancellations c
                   where c.job_id = r.job_id and c.user_id = r.worker_id and c.side = 'worker'
                   order by c.created_at desc limit 1) c on true
   where r.job_id = p_job and r.status = 'cancelled'
   order by c.created_at desc;
end $$;
revoke execute on function public.job_dropouts(uuid) from public, anon;
grant execute on function public.job_dropouts(uuid) to authenticated;
