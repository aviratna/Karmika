-- Help screen: the person's own words with a complaint (typed, or spoken
-- and turned into words by speak-to-type). The recording itself is not
-- stored. Admin notes stay in "notes"; people write only "message".
alter table public.complaints
  add column message text check (char_length(message) <= 500);

grant insert (message) on public.complaints to authenticated;
