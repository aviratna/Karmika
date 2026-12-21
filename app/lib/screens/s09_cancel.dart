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
import '../widgets/parts.dart';

/// Screen 9 · Cancel or reject work with a reason. Worker and farmer see
/// different reasons. The red button works only after a reason is picked.
class CancelScreen extends StatefulWidget {
  const CancelScreen({super.key, required this.side});
  final Side side;

  @override
  State<CancelScreen> createState() => _CancelScreenState();
}

class _CancelScreenState extends State<CancelScreen> {
  String? _reason;
  bool _done = false;
  bool _strike = false;
  String _jobId = '';
  // Raw job facts; the words are made in build() so language changes apply.
  String? _workTypeId;
  int _rate = 0;
  String _place = '';
  DateTime? _startsAt;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final st = context.read<AppState>();
    String workTypeId;
    int rate;
    String place;
    DateTime starts;
    if (widget.side == Side.farmer) {
      final j = await st.repo.myCurrentJob();
      _jobId = j.id;
      workTypeId = j.workTypeId;
      rate = j.rate;
      place = j.village;
      starts = j.startsAt;
    } else {
      final j = (await st.repo.loadJobOffers()).first;
      _jobId = j.id;
      workTypeId = j.workTypeId;
      rate = j.rate;
      place = j.village;
      starts = DateTime(j.date.year, j.date.month, j.date.day, j.startHour, j.startMinute);
    }
    if (!mounted) return;
    setState(() {
      _startsAt = starts;
      _workTypeId = workTypeId;
      _rate = rate;
      _place = place;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final st = context.watch<AppState>();
    final s = st.settings;
    final isWorker = widget.side == Side.worker;
    final freeH = s.integer('free_cancel_hours');
    final late = _startsAt != null &&
        _startsAt!.difference(DateTime.now()).inMinutes < freeH * 60;
    final starts = _startsAt;
    final work = st.workType(_workTypeId ?? '')?.name(st.lang) ?? '';
    final jobLine = starts == null ? '' : '$work · ${t.when(starts, starts.hour, starts.minute)}';
    final rateLine = starts == null ? '' : t.rateLine(_place, t.money(_rate));
    final reasons = isWorker
        ? [
            ('home', t.rwHome, t.rwHomeSub),
            ('ill', t.rwIll, t.rwIllSub),
            ('other_work', t.rwOther, t.rwOtherSub),
            ('no_transport', t.rwTransport, t.rwTransportSub),
          ]
        : [
            ('plan_changed', t.rfPlan, t.rfPlanSub),
            ('rain', t.rfRain, t.rfRainSub),
            ('have_workers', t.rfHave, t.rfHaveSub),
            ('crop_not_ready', t.rfCrop, t.rfCropSub),
          ];
    final strikeN = t.digits(s.integer('late_cancel_strikes'));
    final note = !isWorker
        ? (t.ruleFarmer, t.ruleFarmerSub, KmColors.greenLight, KmColors.greenText)
        : late
            ? (t.ruleWorkerLate(t.digits(freeH), strikeN), t.ruleWorkerLateSub('$freeH', s.text('late_cancel_strikes')),
                KmColors.redLight, KmColors.red)
            : (t.ruleWorkerFree(t.digits(freeH)), t.ruleWorkerFreeSub('$freeH'), KmColors.greenLight, KmColors.greenText);

    return KmScreen(
      gap: 14,
      header: KmHeader(title: t.cancelTitle, sub: t.cancelSub, speak: t.speakCancel),
      children: [
        KmCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: TwoLine(jobLine, rateLine,
              style: km(20, weight: w8, height: 1.2), subStyle: km(15, color: KmColors.textSecondary)),
        ),
        StepLabel(t.pickReason, t.pickReasonSub),
        TwoColumns(children: [
          for (final (id, main, sub) in reasons)
            OptionTile(
              main: main,
              sub: sub,
              selected: _reason == id,
              onTap: _done ? () {} : () => setState(() => _reason = id),
            ),
        ]),
        NoteBox(icon: KmIcon.clock, main: note.$1, sub: note.$2, bg: note.$3, fg: note.$4),
      ],
      bottom: [
        if (_done)
          SuccessBanner(
            title: isWorker ? t.cancelledToldFarmer : t.cancelledToldWorkers,
            sub: _strike ? t.strikeAdded(strikeN) : t.cancelledSub,
          )
        else
          BigButton(
            label: t.cancelBtn,
            height: 76,
            fontSize: 26,
            color: KmColors.red,
            onTap: _reason == null ? null : _confirm,
          ),
        BigButton(
          label: t.goBack,
          sub: t.goBackSub,
          subInline: true,
          height: 60,
          fontSize: 20,
          color: KmColors.neutral,
          textColor: KmColors.text,
          subColor: KmColors.textSecondary,
          onTap: () => _done && _strike ? context.go('/no-show') : context.pop(),
        ),
      ],
    );
  }

  Future<void> _confirm() async {
    final r = await context.read<AppState>().repo.cancel(_jobId, widget.side, _reason!);
    if (!mounted) return;
    setState(() {
      _done = true;
      _strike = r.strikeGiven;
    });
  }
}
