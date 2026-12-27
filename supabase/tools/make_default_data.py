"""Write the default-data migration from the app's demo files.

The app's sample files (app/assets/demo/settings.json and work_types.json)
and the database start with exactly the same values. Run this after
changing either demo file:

    python3 supabase/tools/make_default_data.py

Later changes to live values are made in the admin website, not here.
"""

import json
import pathlib

ROOT = pathlib.Path(__file__).resolve().parents[2]
DEMO = ROOT / "app" / "assets" / "demo"
# The newest default-data migration. Files already sent to Supabase must never
# change, so after a deploy, point OUT at a new file name for the next change.
# (Earlier default-data files are already deployed and frozen.)
OUT = ROOT / "supabase" / "migrations" / "20261227000200_default_data_10.sql"

# key: (what it means, smallest allowed, largest allowed)
INFO = {
    "start_code_length": ("Digits in the start code", 4, 8),
    "start_code_rotate_minutes": ("Start code changes every N minutes", 1, 60),
    "start_code_grace_windows": ("Also accept the previous N codes (slow typing)", 0, 3),
    "checkin_radius_m": ("Check-in allowed within N metres of the farm pin", 50, 2000),
    "block_mock_location": ("Block check-in when fake GPS is detected", None, None),
    "checkin_max_wrong_tries": ("Wrong code tries before check-in locks", 3, 20),
    "noshow_after_minutes": ("No check-in N minutes after start = no-show", 15, 240),
    "free_cancel_hours": ("Cancel at least N hours before start = no strike", 1, 48),
    "late_cancel_strikes": ("Strikes for a late cancel", 0, 3),
    "strikes_to_block": ("Strikes that block the account", 1, 10),
    "block_days": ("Days an account stays blocked", 1, 30),
    "strike_forgive_days": ("Days of showing up that clear one strike", 7, 365),
    "receipt_auto_accept_hours": ("Receipt counts as correct after N hours with no answer", 1, 48),
    "rating_reveal_hours": ("Ratings shown after both rate, or after N hours", 1, 168),
    "post_rate_default": ("Starting daily rate on the post screen (rupees)", 50, 5000),
    "post_rate_min": ("Lowest daily rate allowed (rupees)", 1, 5000),
    "post_rate_step": ("Rate + / - step when posting (rupees)", 5, 500),
    "change_rate_step": ("Rate step when changing a posted job (rupees)", 5, 500),
    "salary_step": ("Monthly salary step for permanent jobs (rupees)", 100, 5000),
    "workers_min": ("Fewest workers per post", 1, 50),
    "workers_max": ("Most workers per post", 1, 500),
    "workers_default": ("Starting number of workers on the post screen", 1, 500),
    "bid_limits": ("Bid time choices", None, None),
    "bid_step": ("A worker's asked rate goes up or down in steps of N rupees", 5, 500),
    "bid_min_pct": ("A bid may be no lower than N% of the posted rate", 10, 100),
    "bid_max_pct": ("A bid may be no higher than N% of the posted rate", 100, 500),
    "bid_next_morning_hour": ("Bid limit 'until next morning' ends at this hour (India time)", 4, 12),
    "pay_raised_top_hours": ("A job whose pay was raised shows first in workers' lists for N hours", 1, 168),
    "rate_lowered_reask": ("Ask accepted workers again if the rate is lowered", None, None),
    "complaint_callback_hours": ("Support calls back within N hours", 1, 168),
    "permanent_requires_verification": ("Permanent jobs only for verified workers", None, None),
    "alert_radius_km": ("Job alerts reach workers within N km", 1, 100),
    "default_start_time": ("Starting work time on the post screen", None, None),
    "post_start_times": ("Start times the farmer can pick on the post screen (HH:MM, India time)", None, None),
    "post_need_work_types": ("Work types shown on the post screen", 1, 12),
    "helpline_phone": ("Help-centre phone number", None, None),
    "emergency_phone": ("Emergency number on the help screen", None, None),
    "feature_vehicles": ("Show vehicle screens (Phase 2)", None, None),
    "feature_permanent": ("Show permanent jobs (Phase 3)", None, None),
    "feature_bidding": ("Allow bids (Phase 2)", None, None),
    "feature_map": ("Show the map (Phase 2)", None, None),
    "map_radius_km": ("Distance choices on the map (km)", None, None),
    "vehicle_seats": ("Seats per vehicle type (auto, pickup, trolley)", None, None),
    "fare_per_km_min": ("Lowest rate per km a driver may set (₹)", None, None),
    "fare_per_km_max": ("Highest rate per km a driver may set (₹)", None, None),
    "fare_per_km_start": ("Rate per km first shown at driver sign-up (₹)", None, None),
    "fare_minimum": ("Minimum fare for any trip (₹)", None, None),
    "ride_search_km": ("Drivers shown when booking: within this many km of the pickup", None, None),
    "ride_speed_kmh": ("Average speed for 'minutes away' (km per hour)", None, None),
    "road_factor_pct": ("Road distance as % of straight-line distance, for fares", None, None),
    "ride_pickup_before_min": ("Pickup this many minutes before work starts", None, None),
    "ride_track_before_min": ("Driver's position is shared from this many minutes before pickup", None, None),
    "ride_position_every_s": ("How often the driver's phone sends its position during a trip (seconds)", None, None),
    "ride_position_fresh_min": ("A position older than this is not shown (minutes)", None, None),
    "push_quiet_from_hour": ("Phone alerts: no job alerts from this hour (India time)", None, None),
    "push_quiet_to_hour": ("Phone alerts: job alerts again from this hour", None, None),
    "push_new_job_max": ("Phone alerts: most workers told about one new job", None, None),
    "job_stale_hours": ("A job not started this many hours after its start time is shown as missed, and expired if open", 1, 72),
    "push_function_url": ("Address of the send-push function (set once, see docs/ALERTS.md)", None, None),
    "feature_qr_scan": ("QR check-in (later phase)", None, None),
    "start_code_max_new": ("Times the farmer may press New code in one window", 0, 9),
    "checkin_early_minutes": ("Check-in opens N minutes before the start time", 0, 360),
    "offline_sync_max_hours": ("An offline check-in may reach the server up to N hours later", 1, 72),
    "farmer_late_cancel_strikes": ("Strikes for a farmer who cancels late (0 = none)", 0, 3),
    "reconfirm_hours": ("Workers have N hours to re-confirm after the rate is lowered", 1, 24),
    "checkin_max_accuracy_m": ("Refuse check-in if the GPS is less accurate than N metres", 20, 1000),
    "otp_length": ("Digits in the SMS login code", 4, 8),
    "otp_resend_seconds": ("Wait before sending the login code again", 10, 300),
    "phone_length": ("Digits in a phone number", 10, 10),
    "admin_attention_min_workers": ("Stats: flag an area only once it asked for N+ workers", 1, 1000),
    "admin_attention_fill_pct": ("Stats: flag an area when under N% of asked workers were found", 1, 100),
    "admin_attention_noshow_pct": ("Stats: flag an area when over N% of found workers did not come", 1, 100),
    "admin_attention_complaints": ("Stats: flag an area with N+ complaints in the period", 1, 1000),
    "admin_growth_pct": ("Stats: an area is growing when jobs rose N%+ over the previous period", 1, 1000),
    "speech_max_seconds": ("Longest recording for speak-to-type (seconds)", 3, 29),
    "speech_max_per_day": ("Speak-to-type uses per person per day (Sarvam AI costs money)", 0, 1000),
}


def q(text: str) -> str:
    return "'" + text.replace("'", "''") + "'"


def num(v):
    return "null" if v is None else str(v)


def main() -> None:
    settings = json.loads((DEMO / "settings.json").read_text(encoding="utf-8"))
    settings.pop("_note", None)
    missing = set(settings) ^ set(INFO)
    if missing:
        raise SystemExit(f"settings without a description (or the reverse): {sorted(missing)}")

    lines = [
        "-- Kaam Mitra · starting values.",
        "-- MADE BY supabase/tools/make_default_data.py FROM app/assets/demo/*.json.",
        "-- Do not edit by hand. Live values are changed in the admin website.",
        "",
        "insert into public.settings (key, value, description, min_value, max_value) values",
    ]
    rows = []
    for key, value in settings.items():
        desc, lo, hi = INFO[key]
        rows.append(
            f"  ({q(key)}, {q(json.dumps(value, ensure_ascii=False))}::jsonb, {q(desc)}, {num(lo)}, {num(hi)})"
        )
    lines.append(",\n".join(rows))
    lines.append("on conflict (key) do nothing;")
    lines.append("")

    types = json.loads((DEMO / "work_types.json").read_text(encoding="utf-8"))
    lines.append(
        "insert into public.work_types (id, name_mr, name_hi, name_en, short_mr, short_hi, short_en, icon, category, sort, grp) values"
    )
    rows = []
    for w in types:
        cols = [w["id"], w["name_mr"], w["name_hi"], w["name_en"], w["short_mr"], w["short_hi"],
                w["short_en"], w["icon"], w["category"]]
        rows.append("  (" + ", ".join(q(c) for c in cols) + f", {w['sort']}, {q(w['grp'])})")
    lines.append(",\n".join(rows))
    # Existing work types keep their names (admins may have changed them);
    # only their order and group follow this file.
    lines.append("on conflict (id) do update set sort = excluded.sort, grp = excluded.grp;")
    lines.append("")
    OUT.write_text("\n".join(lines), encoding="utf-8")
    print(f"wrote {OUT.relative_to(ROOT)} ({len(settings)} settings, {len(types)} work types)")


if __name__ == "__main__":
    main()
