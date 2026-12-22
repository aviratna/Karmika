// Shape of public.admin_dashboard(days) and where it comes from.
import { createClient, type SupabaseClient } from '@supabase/supabase-js';

export type Totals = {
  jobs_posted: number; workers_asked: number; workers_found: number; jobs_cancelled: number;
  jobs_finished: number; wages: number; new_workers: number; new_farmers: number;
  no_shows: number; late_cancels: number; complaints: number; disputes: number;
};
export type Flag = 'few_workers' | 'no_shows' | 'complaints' | 'growing';
export type Area = {
  district: string; taluka: string; jobs: number; jobs_before: number; asked: number; filled: number;
  avg_rate: number; no_shows: number; complaints: number; disputes: number; workers: number;
  farmers: number; flags: Flag[];
};
export type Week = {
  week: string; jobs_posted: number; workers_asked: number; workers_found: number;
  new_people: number; complaints: number; no_shows: number;
};
export type WorkRow = {
  work_type_id: string; name_en: string; name_mr: string; grp: string; jobs: number;
  jobs_before: number; asked: number; filled: number; avg_rate: number;
};
export type Dashboard = {
  days: number; generated_at: string;
  totals: { current: Totals; previous: Totals };
  people: { workers: number; farmers: number; blocked: number; with_eshram: number };
  areas: Area[]; weeks: Week[]; work_types: WorkRow[];
  other_titles: { title: string; jobs: number }[];
  complaint_kinds: { category: string; new: number; open: number; oldest_open_days: number }[];
  open_complaints: { number: number; category: string; status: string; created_at: string; district: string; taluka: string }[];
  missing_villages: { name: string; people: number }[];
  thresholds: { min_workers: number; fill_pct: number; noshow_pct: number; complaints: number; growth_pct: number };
};

const url = import.meta.env.VITE_SUPABASE_URL as string | undefined;
const key = import.meta.env.VITE_SUPABASE_PUBLISHABLE_KEY as string | undefined;

/** Null in sample mode (no database address given at build time). */
export const db: SupabaseClient | null = url && key ? createClient(url, key) : null;

export async function loadDashboard(days: number): Promise<Dashboard> {
  if (!db) return sampleDashboard(days);
  const { data, error } = await db.rpc('admin_dashboard', { p_days: days });
  if (error) throw new Error(error.message);
  return data as Dashboard;
}

// ---- sample data (preview only; clearly labelled on the page) ----
function sampleDashboard(days: number): Dashboard {
  const f = days / 30;
  const r = (n: number) => Math.round(n * f);
  const weeks: Week[] = [];
  const now = new Date();
  for (let i = 11; i >= 0; i--) {
    const d = new Date(now.getTime() - i * 7 * 86400000);
    const g = 12 - i;
    const asked = 40 + g * 18 + (g % 3) * 9;
    weeks.push({
      week: d.toISOString(), jobs_posted: 6 + g * 3, workers_asked: asked,
      workers_found: Math.round(asked * (0.62 + g * 0.015)), new_people: 10 + g * 4,
      complaints: g % 4, no_shows: 2 + (g % 3),
    });
  }
  const area = (district: string, taluka: string, jobs: number, before: number, asked: number, filled: number,
    no_shows: number, complaints: number, workers: number, farmers: number, flags: Flag[]): Area =>
    ({ district, taluka, jobs: r(jobs), jobs_before: r(before), asked: r(asked), filled: r(filled), avg_rate: 420,
       no_shows: r(no_shows), complaints: r(complaints), disputes: 0, workers, farmers, flags });
  return {
    days, generated_at: now.toISOString(),
    totals: {
      current: { jobs_posted: r(164), workers_asked: r(1210), workers_found: r(905), jobs_cancelled: r(9),
        jobs_finished: r(140), wages: r(372000), new_workers: r(212), new_farmers: r(58), no_shows: r(31),
        late_cancels: r(12), complaints: r(9), disputes: r(4) },
      previous: { jobs_posted: r(121), workers_asked: r(930), workers_found: r(640), jobs_cancelled: r(11),
        jobs_finished: r(101), wages: r(268000), new_workers: r(170), new_farmers: r(41), no_shows: r(36),
        late_cancels: r(10), complaints: r(6), disputes: r(5) },
    },
    people: { workers: 1840, farmers: 420, blocked: 7, with_eshram: 310 },
    areas: [
      area('Wardha', 'Hinganghat', 48, 25, 390, 230, 30, 4, 520, 96, ['few_workers', 'no_shows', 'complaints', 'growing']),
      area('Yavatmal', 'Wani', 22, 21, 170, 95, 3, 1, 140, 44, ['few_workers']),
      area('Nagpur', 'Kalmeshwar', 31, 14, 205, 190, 2, 0, 330, 70, ['growing']),
      area('Wardha', 'Samudrapur', 27, 24, 180, 168, 21, 1, 300, 61, ['no_shows']),
      area('Amravati', 'Morshi', 19, 17, 140, 132, 1, 0, 260, 58, []),
      area('Akola', 'Akot', 17, 20, 125, 90, 2, 3, 150, 41, ['complaints']),
    ],
    weeks,
    work_types: [
      ['cotton', 'Cotton picking', 'कापूस वेचणी', 'farm', 52, 40, 520, 410, 400],
      ['soybean', 'Soybean harvest', 'सोयाबीन कापणी', 'farm', 31, 18, 240, 150, 420],
      ['tractor', 'Tractor driver', 'ट्रॅक्टर चालक', 'driving', 18, 15, 18, 16, 700],
      ['spray', 'Spraying', 'फवारणी', 'farm', 16, 14, 60, 50, 450],
      ['construction', 'Construction', 'बांधकाम', 'building', 14, 9, 90, 60, 500],
      ['truck_driver', 'Truck driver', 'ट्रक चालक', 'driving', 9, 4, 9, 5, 900],
      ['loading', 'Loading / unloading', 'माल लोडिंग', 'building', 8, 8, 40, 32, 450],
      ['other', 'Other work', 'इतर काम', 'other', 7, 3, 25, 12, 480],
    ].map(([id, en, mr, grp, jobs, before, asked, filled, rate]) => ({
      work_type_id: id as string, name_en: en as string, name_mr: mr as string, grp: grp as string,
      jobs: r(jobs as number), jobs_before: r(before as number), asked: r(asked as number),
      filled: r(filled as number), avg_rate: rate as number })),
    other_titles: [{ title: 'fence repair', jobs: 3 }, { title: 'tent work for wedding', jobs: 2 }, { title: 'goat grazing', jobs: 2 }],
    complaint_kinds: [
      { category: 'pay', new: r(5), open: 3, oldest_open_days: 4 },
      { category: 'behave', new: r(2), open: 1, oldest_open_days: 2 },
      { category: 'app', new: r(2), open: 0, oldest_open_days: 0 },
    ],
    open_complaints: [
      { number: 41, category: 'pay', status: 'checking', created_at: new Date(now.getTime() - 4 * 86400000).toISOString(), district: 'Wardha', taluka: 'Hinganghat' },
      { number: 47, category: 'behave', status: 'received', created_at: new Date(now.getTime() - 2 * 86400000).toISOString(), district: 'Akola', taluka: 'Akot' },
      { number: 52, category: 'pay', status: 'received', created_at: new Date(now.getTime() - 86400000).toISOString(), district: 'Wardha', taluka: 'Hinganghat' },
    ],
    missing_villages: [{ name: 'नवा गाव', people: 4 }, { name: 'khapri', people: 2 }],
    thresholds: { min_workers: 10, fill_pct: 70, noshow_pct: 10, complaints: 3, growth_pct: 50 },
  };
}
