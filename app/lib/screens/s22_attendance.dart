import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_state.dart';
import '../core/format.dart';
import '../core/icons.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../l10n/app_localizations.dart';
import '../widgets/common.dart';
import '../widgets/problems.dart';
import '../widgets/parts.dart';
import '../widgets/pending_note.dart';

/// Screen 22 · Group attendance. Shows how each worker checked in; the
/// farmer can mark workers without a smartphone by tapping their row
/// (still GPS-stamped from the farmer's phone).
class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  PostedJob? _job;
  List<AttendanceRow> _rows = [];
  bool _locked = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  bool _loaded = false;

  Future<void> _load() async {
    final repo = context.read<AppState>().repo;
    final got = await guard(context, () async {
      final job = await repo.myCurrentJob();
      return (job, job == null ? <AttendanceRow>[] : await repo.attendance(job.id));
    });
    if (!mounted) return;
    setState(() {
      _loaded = true;
      if (got == null) return;
      _job = got.$1;
      _rows = got.$2;
      if (_job?.status == 'finished') _locked = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final st = context.watch<AppState>();
    final s = st.settings;
    final job = _job;
    if (job == null) {
      return _loaded ? NoWorkScreen(farmer: true, title: t.attendTitle, sub: '') : const LoadingScreen();
    }
    final present = _rows.where((r) => r.present).length;
    final absent = _rows.where((r) => !r.present).map((r) => personName(t, r.name)).toList();

    return KmScreen(
      gap: 12,
      header: KmHeader(
        title: t.attendTitle,
        sub: t.attendSub(st.workName(job.workTypeId, job.workTitle)),
        speak: t.speakAttend(t.digits(present), t.digits(job.workersNeeded)),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: const BoxDecoration(color: KmColors.green, shape: BoxShape.circle),
            child: Text('$present/${job.workersNeeded}', style: km(18, weight: w8, color: Colors.white)),
          ),
          const SizedBox(width: 8),
          SpeakerButton(text: t.speakAttend(t.digits(present), t.digits(job.workersNeeded))),
        ]),
      ),
      children: [
        const PendingNote(),
        KmCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Column(children: [
            for (var i = 0; i < _rows.length; i++)
              _Row(
                row: _rows[i],
                last: i == _rows.length - 1,
                onTap: _locked ? null : () => _toggle(_rows[i]),
              ),
          ]),
        ),
        Text.rich(
          TextSpan(style: km(14, color: KmColors.textSecondary, height: 1.4), children: [
            TextSpan(text: '${t.legendCode}\n'),
            if (s.flag('feature_vehicles')) TextSpan(text: '${t.legendVehicle}\n'),
            TextSpan(text: t.legendYou),
          ]),
        ),
      ],
      bottom: [
        if (_locked) ...[
          SuccessBanner(
            title: t.attendLocked(t.digits(present)),
            sub: absent.isEmpty
                ? t.allHere
                : t.absentLine(t.digits(s.integer('noshow_after_minutes')), absent.join(', ')),
          ),
          BigButton(
            label: t.workFinished,
            icon: KmIcon.stop,
            height: 72,
            fontSize: 26,
            color: KmColors.orange,
            onTap: () async {
              if (job.status != 'finished') {
                final ok = await guard(context, () async {
                  await st.repo.finishWork(job.id);
                  return true;
                });
                if (ok != true) return;
              }
              if (!context.mounted) return;
              if (st.repo.waitingToSend(job.id)) {
                // No internet: rating needs the server, so go home; the
                // finish is sent by itself and receipts follow.
                ScaffoldMessenger.of(context).showSnackBar(topSnack(context,
                    content: Text([t.finishSaved, t.finishSavedSub].where((x) => x.isNotEmpty).join('\n'),
                        style: km(16, weight: w6, color: Colors.white))));
                context.go('/home');
                return;
              }
              // Receipts go to each worker; the farmer now rates them.
              context.push('/review?from=farmer');
            },
          ),
        ] else
          BigButton(
            label: t.confirmAttend,
            height: 72,
            fontSize: 26,
            onTap: () async {
              final ok = await guard(context, () async {
                await st.repo.confirmAttendance(job.id);
                return true;
              });
              if (ok == true && mounted) setState(() => _locked = true);
            },
          ),
      ],
    );
  }

  Future<void> _toggle(AttendanceRow r) async {
    // Only manual marks can be changed; code / vehicle check-ins stay.
    if (r.method != AttendMethod.absent && r.method != AttendMethod.manual) return;
    final repo = context.read<AppState>().repo;
    await guard(context, () => repo.markManual(_job!.id, r.workerId, r.method == AttendMethod.absent));
    await _load();
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.row, required this.last, required this.onTap});
  final AttendanceRow row;
  final bool last;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final time = row.time == null ? '' : clock(t, row.time!);
    final (tag, fg, bg, how) = switch (row.method) {
      AttendMethod.code || AttendMethod.qr => (t.tagCode, KmColors.greenText, KmColors.greenLight, t.howCode(time)),
      AttendMethod.vehicle => (t.tagVehicle, KmColors.purpleDark, KmColors.purpleLight, t.howVehicle(time)),
      AttendMethod.manual => (t.tagYou, KmColors.orangeText, KmColors.orangeNote, t.howManual(time)),
      AttendMethod.absent => (t.tagNo, KmColors.red, KmColors.redLight, t.howAbsent),
    };
    final on = row.present;
    return Semantics(
      checked: on,
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 62),
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            border: last ? null : const Border(bottom: BorderSide(color: KmColors.neutral)),
          ),
          child: Row(children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: on ? KmColors.green : KmColors.card,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: on ? KmColors.green : const Color(0xFFA8A29A), width: on ? 2 : 3),
              ),
              child: on ? const Center(child: Ico(KmIcon.check, size: 22, color: Colors.white)) : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TwoLine(
                  row.groupSize > 1 ? '${personName(t, row.name)} · ${t.groupOf(t.digits(row.groupSize))}' : personName(t, row.name),
                  row.groupSize > 1 && row.people > 0
                      ? '${t.peopleCame(t.digits(row.people), t.digits(row.groupSize))} · $how'
                      : how,
                  style: km(19, weight: w8, height: 1.2), subStyle: km(14, color: KmColors.textSecondary)),
            ),
            TagChip(tag, fg: fg, bg: bg),
          ]),
        ),
      ),
    );
  }
}
