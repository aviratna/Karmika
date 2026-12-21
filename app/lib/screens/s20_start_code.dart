import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_state.dart';
import '../core/format.dart';
import '../core/icons.dart';
import '../core/start_code.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../l10n/app_localizations.dart';
import '../widgets/common.dart';
import '../widgets/parts.dart';

/// Screen 20 · The farmer shows a start code that workers type in (screen 21).
class StartCodeScreen extends StatefulWidget {
  const StartCodeScreen({super.key});

  @override
  State<StartCodeScreen> createState() => _StartCodeScreenState();
}

class _StartCodeScreenState extends State<StartCodeScreen> {
  PostedJob? _job;
  FarmFix? _fix;
  StartCode? _code;
  int _salt = 0;
  int _present = 0;
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _load();
    // Redraw every 15 s so the code changes on time.
    _tick = Timer.periodic(const Duration(seconds: 15), (_) => _refreshCount());
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final st = context.read<AppState>();
    final job = await st.repo.myCurrentJob();
    final fix = await st.repo.farmFix(job.id);
    if (!mounted) return;
    setState(() {
      _job = job;
      _fix = fix;
      _code = StartCode(
        secret: job.startCodeSecret,
        length: st.settings.integer('start_code_length'),
        windowMinutes: st.settings.integer('start_code_rotate_minutes'),
        graceWindows: st.settings.integer('start_code_grace_windows'),
        maxNew: st.settings.integer('start_code_max_new'),
      );
    });
    await _refreshCount();
  }

  Future<void> _refreshCount() async {
    final job = _job;
    if (job == null) return;
    final rows = await context.read<AppState>().repo.attendance(job.id);
    if (mounted) setState(() => _present = rows.where((r) => r.present).length);
  }

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final st = context.watch<AppState>();
    final s = st.settings;
    final job = _job;
    final fix = _fix;
    final code = _code;
    if (job == null || fix == null || code == null) {
      return const Scaffold(backgroundColor: KmColors.page);
    }
    final radius = s.integer('checkin_radius_m');
    final atFarm = !fix.mocked && fix.distanceM <= radius;
    final digits = code.codeAt(DateTime.now(), salt: _salt);
    final mins = s.integer('start_code_rotate_minutes');
    final wt = st.workType(job.workTypeId);

    return KmScreen(
      gap: 14,
      header: KmHeader(
        title: t.startTitle,
        sub: t.startSub,
        speak: t.speakStartCode(digits.split('').join(' '), t.digits(mins)),
      ),
      children: [
        NoteBox(
          icon: KmIcon.pin,
          main: atFarm ? t.atFarm : t.notAtFarm,
          sub: atFarm ? t.atFarmSub(wt?.name('en') ?? '') : t.notAtFarmSub('${fix.distanceM}'),
          bg: atFarm ? KmColors.greenLight : KmColors.redLight,
          fg: atFarm ? KmColors.greenText : KmColors.red,
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: KmColors.card,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: KmColors.green, width: 3),
          ),
          child: Column(children: [
            TwoLine(t.tellCode, t.tellCodeSub,
                align: CrossAxisAlignment.center,
                style: km(20, weight: w8, height: 1.2),
                subStyle: km(14, weight: w6, color: KmColors.textSecondary)),
            const SizedBox(height: 12),
            Semantics(
              label: digits.split('').join(' '),
              child: Row(children: [
                for (var i = 0; i < digits.length; i++) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      height: 80,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: KmColors.green, borderRadius: BorderRadius.circular(16)),
                      child: Text(digits[i], style: km(48, weight: w8, color: Colors.white)),
                    ),
                  ),
                ]
              ]),
            ),
            const SizedBox(height: 10),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Ico(KmIcon.timer, size: 18, color: KmColors.textSecondary),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                    [t.codeChanges(t.digits(mins)), t.codeChangesSub('$mins')]
                        .where((x) => x.isNotEmpty)
                        .join(' · '),
                    style: km(15, color: KmColors.textSecondary)),
              ),
            ]),
            const SizedBox(height: 10),
            SizedBox(
              width: 160,
              child: KmBox(
                height: 48,
                radius: 14,
                borderColor: KmColors.green,
                onTap: _salt < code.maxNew ? () => setState(() => _salt++) : null,
                child: Center(child: Text(t.newCode, style: km(18, weight: w8, color: KmColors.green))),
              ),
            ),
          ]),
        ),
      ],
      bottom: [
        KmBox(
          height: 76,
          radius: 22,
          color: KmColors.orange,
          onTap: () async {
            await context.push('/attendance');
            _refreshCount();
          },
          semanticLabel: t.seeAttendance,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(children: [
            Text('$_present/${job.workersNeeded}', style: km(30, weight: w8, color: Colors.white)),
            const SizedBox(width: 14),
            Expanded(
              child: TwoLine(t.seeAttendance, t.seeAttendanceSub('$_present'),
                  style: km(20, weight: w8, color: Colors.white, height: 1.1),
                  subStyle: km(13, color: Colors.white)),
            ),
            const Ico(KmIcon.chevronRight, size: 28, color: Colors.white),
          ]),
        ),
      ],
    );
  }
}
