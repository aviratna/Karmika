-- Kaam Mitra: a job nobody started, long after its start time, is
-- "expired" (set by public.expire_old_jobs, see the next migrations).
-- In a file of its own: a new enum value can be used only after this
-- change is committed.
alter type public.job_status add value if not exists 'expired';
