-- Kaam Mitra · starting values.
-- MADE BY supabase/tools/make_default_data.py FROM app/assets/demo/*.json.
-- Do not edit by hand. Live values are changed in the admin website.

insert into public.settings (key, value, description, min_value, max_value) values
  ('start_code_length', '4'::jsonb, 'Digits in the start code', 4, 8),
  ('start_code_rotate_minutes', '10'::jsonb, 'Start code changes every N minutes', 1, 60),
  ('checkin_radius_m', '200'::jsonb, 'Check-in allowed within N metres of the farm pin', 50, 2000),
  ('block_mock_location', 'true'::jsonb, 'Block check-in when fake GPS is detected', null, null),
  ('noshow_after_minutes', '60'::jsonb, 'No check-in N minutes after start = no-show', 15, 240),
  ('free_cancel_hours', '6'::jsonb, 'Cancel at least N hours before start = no strike', 1, 48),
  ('late_cancel_strikes', '1'::jsonb, 'Strikes for a late cancel', 0, 3),
  ('strikes_to_block', '3'::jsonb, 'Strikes that block the account', 1, 10),
  ('block_days', '3'::jsonb, 'Days an account stays blocked', 1, 30),
  ('strike_forgive_days', '30'::jsonb, 'Days of showing up that clear one strike', 7, 365),
  ('receipt_auto_accept_hours', '3'::jsonb, 'Receipt counts as correct after N hours with no answer', 1, 48),
  ('rating_reveal_hours', '48'::jsonb, 'Ratings shown after both rate, or after N hours', 1, 168),
  ('post_rate_default', '400'::jsonb, 'Starting daily rate on the post screen (rupees)', 50, 5000),
  ('post_rate_min', '100'::jsonb, 'Lowest daily rate allowed (rupees)', 1, 5000),
  ('post_rate_step', '50'::jsonb, 'Rate + / - step when posting (rupees)', 5, 500),
  ('change_rate_step', '25'::jsonb, 'Rate step when changing a posted job (rupees)', 5, 500),
  ('salary_step', '500'::jsonb, 'Monthly salary step for permanent jobs (rupees)', 100, 5000),
  ('workers_min', '1'::jsonb, 'Fewest workers per post', 1, 50),
  ('workers_max', '50'::jsonb, 'Most workers per post', 1, 500),
  ('workers_default', '5'::jsonb, 'Starting number of workers on the post screen', 1, 500),
  ('bid_limits', '["1h", "3h", "6h", "next_morning"]'::jsonb, 'Bid time choices', null, null),
  ('rate_lowered_reask', 'true'::jsonb, 'Ask accepted workers again if the rate is lowered', null, null),
  ('complaint_callback_hours', '24'::jsonb, 'Support calls back within N hours', 1, 168),
  ('permanent_requires_verification', 'true'::jsonb, 'Permanent jobs only for verified workers', null, null),
  ('alert_radius_km', '10'::jsonb, 'Job alerts reach workers within N km', 1, 100),
  ('default_start_time', '"08:00"'::jsonb, 'Starting work time on the post screen', null, null),
  ('post_need_work_types', '3'::jsonb, 'Work types shown on the post screen', 1, 12),
  ('helpline_phone', '"+910000000000"'::jsonb, 'Help-centre phone number', null, null),
  ('emergency_phone', '"112"'::jsonb, 'Emergency number on the help screen', null, null),
  ('feature_vehicles', 'false'::jsonb, 'Show vehicle screens (Phase 2)', null, null),
  ('feature_permanent', 'false'::jsonb, 'Show permanent jobs (Phase 3)', null, null),
  ('feature_bidding', 'false'::jsonb, 'Allow bids (later phase)', null, null),
  ('feature_map', 'false'::jsonb, 'Show maps (later phase)', null, null),
  ('start_code_grace_windows', '1'::jsonb, 'Also accept the previous N codes (slow typing)', 0, 3),
  ('otp_length', '6'::jsonb, 'Digits in the SMS login code', 4, 8),
  ('otp_resend_seconds', '30'::jsonb, 'Wait before sending the login code again', 10, 300),
  ('phone_length', '10'::jsonb, 'Digits in a phone number', 10, 10),
  ('feature_qr_scan', 'false'::jsonb, 'QR check-in (later phase)', null, null),
  ('checkin_max_wrong_tries', '5'::jsonb, 'Wrong code tries before check-in locks', 3, 20)
on conflict (key) do nothing;

insert into public.work_types (id, name_mr, name_hi, name_en, short_mr, short_hi, short_en, icon, category, sort) values
  ('cotton', 'कापूस वेचणी', 'कपास चुनाई', 'Cotton picking', 'कापूस', 'कपास', 'Cotton', 'cotton', 'daily', 1),
  ('farm', 'शेतमजुरी', 'खेत मज़दूरी', 'Farm work', 'शेतमजुरी', 'खेत काम', 'Farm work', 'sproutSmall', 'daily', 2),
  ('spray', 'फवारणी', 'छिड़काव', 'Spraying', 'फवारणी', 'छिड़काव', 'Spraying', 'spray', 'daily', 3),
  ('tractor', 'ट्रॅक्टर चालक', 'ट्रैक्टर चालक', 'Tractor driver', 'ट्रॅक्टर', 'ट्रैक्टर', 'Tractor', 'tractor', 'daily', 4),
  ('construction', 'बांधकाम', 'निर्माण काम', 'Construction', 'बांधकाम', 'निर्माण', 'Construction', 'bricks', 'daily', 5),
  ('loading', 'माल लोडिंग', 'माल लदाई', 'Loading / unloading', 'लोडिंग', 'लदाई', 'Loading', 'pickup', 'daily', 6)
on conflict (id) do nothing;
