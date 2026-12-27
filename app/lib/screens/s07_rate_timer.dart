import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_state.dart';
import '../core/format.dart';
import '../core/india_time.dart';
import 's05_post_need.dart' show startTimes, timesStillOpen, timeLabel;
import '../core/icons.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../l10n/app_localizations.dart';
import '../widgets/common.dart';
import '../widgets/parts.dart';
import '../widgets/problems.dart';

/// Screen 7 · Price and time limit: change the daily pay, allow bids, and
/// how long bids stay open. Opened from "Who is coming" (screen 6).
class RateTimerScreen extends StatefulWidget {
  const RateTimerScreen({super.key});

  @override
  State<RateTimerScreen> createState() => _RateTimerScreenState();
}

class _RateTimerScreenState extends State<RateTimerScreen> {
  PostedJob? _job;
  late int _rate;
  bool _allow = false;
  String? _limit;
  bool _sending = false;

  /// Start time "HH:MM" (India time), as chosen on this screen.
  late String _time;
  String _hm(PostedJob j) => '${j.startHour.toString().padLeft(2, '0')}:${j.startMinute.toString().padLeft(2, '0')}';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final job = await guard(
      context,
      () => context.read<AppState>().repo.myCurrentJob(),
    );
    if (!mounted || job == null) return;
    setState(() {
      _job = job;
      _rate = job.rate;
      _allow = job.bidsOpen;
      _time = _hm(job);
    });
  }

  /// Something to send: a new rate, bids switched on with a time limit,
  /// or bids switched off.
  bool get _changed {
    final job = _job!;
    if (_rate != job.rate || _time != _hm(job)) return true;
    if (_allow && _limit != null) return true;
    return !_allow && job.bidsOpen;
  }

  Future<void> _send() async {
    final job = _job!;
    final repo = context.read<AppState>().repo;
    setState(() => _sending = true);
    final ok = await guard(context, () async {
      if (_time != _hm(job)) await repo.changeJobTime(job.id, job.date, _time);
      if (_rate != job.rate) await repo.changeJobRate(job.id, _rate);
      if (_allow && _limit != null) {
        await repo.setBidding(job.id, allow: true, limit: _limit);
      } else if (!_allow && job.bidsOpen) {
        await repo.setBidding(job.id, allow: false);
      }
      return true;
    });
    if (!mounted) return;
    setState(() => _sending = false);
    if (ok != true) return;
    final t = L.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      topSnack(
        context,
        content: Text(t.changesSaved, style: km(18, color: Colors.white)),
      ),
    );
    context.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final s = context.watch<AppState>().settings;
    final job = _job;
    if (job == null) {
      return const Scaffold(
        backgroundColor: KmColors.page,
        body: Center(child: CircularProgressIndicator(color: KmColors.orange)),
      );
    }
    // The same price step as the post screen.
    final step = s.integer('post_rate_step');
    final times = {...startTimes(s.list('post_start_times'), s.text('default_start_time')), _hm(job)}.toList()
      ..sort();
    // Today: only times not passed yet (and the current one).
    final isToday = job.date == indiaToday();
    final shown = isToday ? times.where((x) => x == _hm(job) || timesStillOpen([x], indiaNow()).isNotEmpty).toList() : times;
    final minRate = s.integer('post_rate_min');
    final limits = (s.values['bid_limits'] as List).cast<String>();

    Widget square(
      String label,
      String sign,
      Color bg,
      Color fg,
      VoidCallback? onTap,
    ) => SizedBox(
      width: 72,
      child: KmBox(
        height: 72,
        radius: 18,
        color: onTap == null ? KmColors.neutral : bg,
        button: true,
        onTap: onTap,
        semanticLabel: label,
        child: Center(
          child: Text(
            sign,
            style: km(
              36,
              weight: w8,
              color: onTap == null ? KmColors.textSecondary : fg,
              height: 1,
            ),
          ),
        ),
      ),
    );

    String limitLabel(String l) => switch (l) {
      'next_morning' => t.limitMorning,
      '1h' => t.limitOneHour,
      _ => t.limitHours(t.digits(int.tryParse(l.replaceAll('h', '')) ?? 0)),
    };

    return KmScreen(
      header: KmHeader(
        title: t.rateTimerTitle,
        sub: t.rateTimerTitleSub,
        speak: t.speakRateTimer,
      ),
      gap: 14,
      children: [
        StepLabel(t.rateStepPay, t.rateStepPaySub),
        KmBox(
          borderColor: KmColors.border,
          radius: 22,
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              square(
                '-₹$step',
                '−',
                KmColors.neutral,
                KmColors.text,
                _rate - step >= minRate
                    ? () => setState(() => _rate -= step)
                    : null,
              ),
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Column(
                    children: [
                      Text(
                        t.money(_rate),
                        style: km(
                          44,
                          weight: w8,
                          color: KmColors.orangeText,
                          height: 1.1,
                        ),
                      ),
                      if (_rate != job.rate)
                        Text(
                          t.rateWas(t.money(job.rate)),
                          style: km(15, color: KmColors.textSecondary),
                        ),
                    ],
                  ),
                ),
              ),
              square(
                '+₹$step',
                '+',
                KmColors.orange,
                Colors.white,
                () => setState(() => _rate += step),
              ),
            ],
          ),
        ),
        if (_rate < job.rate)
          NoteBox(
            icon: KmIcon.info,
            main: t.rateLowerWarn,
            sub: t.rateLowerWarnSub,
            bg: KmColors.orangeNote,
            fg: KmColors.orangeText,
          ),
        if (_rate > job.rate)
          NoteBox(
            icon: KmIcon.checkCircle,
            main: t.rateRaiseNote,
            sub: t.rateRaiseNoteSub,
          ),
        StepLabel(t.rateStepTime, t.rateStepTimeSub),
        for (var i = 0; i < shown.length; i += 2)
          Row(
            children: [
              for (final tm in shown.skip(i).take(2)) ...[
                if (tm != shown[i]) const SizedBox(width: 12),
                Expanded(
                  child: OptionTile(
                    main: timeLabel(t, tm),
                    selected: _time == tm,
                    color: KmColors.orange,
                    height: 60,
                    fontSize: 19,
                    onTap: () => setState(() => _time = tm),
                  ),
                ),
              ],
              if (shown.skip(i).length == 1) ...[const SizedBox(width: 12), const Expanded(child: SizedBox())],
            ],
          ),
        if (_time != _hm(job))
          NoteBox(
            icon: KmIcon.info,
            main: t.timeChangeNote,
            sub: '',
            bg: KmColors.orangeNote,
            fg: KmColors.orangeText,
          ),
        if (s.flag('feature_bidding')) ...[
          StepLabel(t.rateStepBids, t.rateStepBidsSub),
          Row(
            children: [
              Expanded(
                child: OptionTile(
                  main: t.yesWord,
                  sub: t.yesWordSub,
                  selected: _allow,
                  color: KmColors.orange,
                  onTap: () => setState(() => _allow = true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OptionTile(
                  main: t.noWord,
                  sub: t.noWordSub,
                  selected: !_allow,
                  color: KmColors.orange,
                  onTap: () => setState(() {
                    _allow = false;
                    _limit = null;
                  }),
                ),
              ),
            ],
          ),
          Text(t.allowBidsNote, style: km(15, color: KmColors.textSecondary)),
          if (_allow) ...[
            StepLabel(t.rateStepLimit, t.rateStepLimitSub),
            for (var i = 0; i < limits.length; i += 2)
              Row(
                children: [
                  for (final l in limits.skip(i).take(2)) ...[
                    if (l != limits[i]) const SizedBox(width: 12),
                    Expanded(
                      child: OptionTile(
                        main: limitLabel(l),
                        selected: _limit == l,
                        color: KmColors.orange,
                        height: 64,
                        fontSize: 19,
                        onTap: () => setState(() => _limit = l),
                      ),
                    ),
                  ],
                ],
              ),
            if (job.bidsOpen && _limit == null)
              Text(
                t.bidsOpenTill(
                  t.when(
                    job.bidClosesAt!,
                    job.bidClosesAt!.hour,
                    job.bidClosesAt!.minute,
                  ),
                ),
                style: km(15, weight: w6, color: KmColors.orangeText),
              ),
            Text(t.limitNote, style: km(15, color: KmColors.textSecondary)),
          ],
        ],
      ],
      bottom: [
        BigButton(
          label: t.sendChanges,
          sub: t.sendChangesSub,
          subInline: true,
          icon: KmIcon.check,
          height: 68,
          fontSize: 26,
          busy: _sending,
          onTap: _changed && !_sending ? _send : null,
        ),
      ],
    );
  }
}
