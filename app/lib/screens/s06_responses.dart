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
import '../core/india_time.dart';
import '../widgets/ride_card.dart';
import 's09_cancel.dart' show workerCancelReasons;

/// Screen 6 · Who accepted. Bids, the bid countdown, "change price" and the
/// map button are Phase 2: they show only when their settings switch is on.
class ResponsesScreen extends StatefulWidget {
  const ResponsesScreen({super.key});

  @override
  State<ResponsesScreen> createState() => _ResponsesScreenState();
}

class _ResponsesScreenState extends State<ResponsesScreen> {
  PostedJob? _job;
  List<Responder> _all = [];
  List<Dropout> _dropouts = [];
  int _tab = 0;
  String? _toast;

  @override
  void initState() {
    super.initState();
    _load(first: true);
  }

  bool _loaded = false;

  Future<void> _load({bool first = false}) async {
    final repo = context.read<AppState>().repo;
    final got = await guard(context, () async {
      final job = await repo.myCurrentJob();
      if (job == null) return (job, <Responder>[], <Dropout>[]);
      return (job, await repo.responses(job.id), await repo.dropouts(job.id));
    });
    if (!mounted) return;
    final t = L.of(context);
    _loaded = true;
    if (got == null || got.$1 == null) {
      setState(() => _job = null);
      return;
    }
    final (job, all, dropouts) = got;
    setState(() {
      _job = job;
      _all = all;
      _dropouts = dropouts;
      final acc = all.where((r) => r.status == ResponseStatus.accepted).toList();
      if (first && acc.isNotEmpty) _toast = t.newAccept(personName(t, acc.last.name));
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final en = english();
    final state = context.watch<AppState>();
    final s = state.settings;
    final job = _job;
    if (job == null) {
      return _loaded
          ? NoWorkScreen(farmer: true, title: t.responsesTitle, sub: '')
          : const LoadingScreen();
    }
    final bidding = s.flag('feature_bidding');
    final accepted = _all.where((r) => r.status == ResponseStatus.accepted).toList();
    // Places taken: a contractor's group counts as its size.
    final taken = accepted.fold<int>(0, (n, r) => n + r.groupSize);
    final bids = _all.where((r) => r.status == ResponseStatus.bid).toList();
    final wt = state.workType(job.workTypeId);
    final dayOffset = job.date.difference(indiaToday()).inDays;
    final sub = '${job.workTitle ?? wt?.name('en') ?? ''} · ${en.dayWord(dayOffset.clamp(0, 2)).toLowerCase()} · ${t.money(job.rate)}';
    final showBids = bidding && _tab == 1;

    return KmScreen(
      gap: 12,
      header: Column(children: [
        if (_toast != null) ...[
          _Toast(text: _toast!, sub: t.newAcceptSub),
          const SizedBox(height: 12),
        ],
        KmHeader(
          title: t.responsesTitle,
          sub: sub,
          speak: t.speakResponses(t.digits(taken), t.digits(job.workersNeeded)),
        ),
      ]),
      children: [
        KmCard(
          padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t.confirmedOf(t.digits(taken), t.digits(job.workersNeeded)),
                    style: km(22, weight: w8)),
                const SizedBox(height: 6),
                _Dots(done: taken, total: job.workersNeeded),
              ]),
            ),
            if (bidding && job.bidsOpen) _BidTimer(closes: job.bidClosesAt!),
          ]),
        ),
        // Vehicle for the workers (screen 11), while vehicles are on.
        if (job.status == 'open' || job.status == 'filled') FarmerRideCard(jobId: job.id),
        if (bidding)
          SegTabs(
            labels: [t.tabAccepted(t.digits(accepted.length)), t.tabBids(t.digits(bids.length))],
            index: _tab,
            onChanged: (i) => setState(() => _tab = i),
          ),
        if (!showBids && accepted.isEmpty)
          // "Nearby workers see your work" only while they really can.
          Text(job.status == 'open' && job.startsAt.isAfter(indiaNow()) ? t.noOneYet : t.noOneAccepted,
              textAlign: TextAlign.center, style: km(17, color: KmColors.textSecondary)),
        if (!showBids)
          for (final r in accepted) _PersonRow(r: r),
        // Workers who cancelled: the farmer sees who, when and why.
        if (!showBids && _dropouts.isNotEmpty) ...[
          StepLabel(t.droppedOut, t.droppedOutSub),
          for (final d in _dropouts) _DropoutRow(d: d),
        ],
        if (showBids && bids.isEmpty)
          Text(t.noBids, textAlign: TextAlign.center, style: km(17, color: KmColors.textSecondary)),
        if (showBids)
          for (final r in bids)
            _BidRow(
              r: r,
              onYes: () async {
                final ok = await guard(context, () async {
                  await state.repo.acceptBid(job.id, r.workerId);
                  return true;
                });
                if (ok != true) return;
                await _load();
                setState(() => _toast = t.bidAccepted(personName(t, r.name)));
              },
              onNo: () async {
                await guard(context, () => state.repo.rejectBid(job.id, r.workerId));
                await _load();
              },
            ),
      ],
      bottom: [
        BigButton(
          label: t.startWork,
          sub: t.startWorkSub,
          subInline: true,
          icon: KmIcon.play,
          height: 64,
          fontSize: 26,
          onTap: () async {
            await context.push('/start-code');
            if (mounted) _load();
          },
        ),
        Row(children: [
          // Screen 7: change the pay (always), allow bids (when switched on).
          if (job.status == 'open' || job.status == 'filled') ...[
            Expanded(
              child: BigButton(
                label: t.changeRate,
                sub: t.changeRateSub,
                height: 76,
                fontSize: 20,
                color: KmColors.orange,
                onTap: () async {
                  await context.push('/rate');
                  if (mounted) _load();
                },
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: BigButton(
              label: t.cancelWork,
              sub: t.cancelWorkSub,
              height: 76,
              fontSize: 20,
              color: KmColors.card,
              textColor: KmColors.red,
              borderColor: KmColors.red,
              onTap: () async {
                await context.push('/cancel?side=farmer');
                if (mounted) _load();
              },
            ),
          ),
        ]),
      ],
    );
  }
}

class _Toast extends StatelessWidget {
  const _Toast({required this.text, required this.sub});
  final String text;
  final String sub;

  @override
  Widget build(BuildContext context) => Semantics(
        liveRegion: true,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(color: KmColors.black, borderRadius: BorderRadius.circular(16)),
          child: Row(children: [
            const Ico(KmIcon.bell, size: 24, color: Color(0xFFFBBF24)),
            const SizedBox(width: 10),
            Expanded(
              child: TwoLine(text, sub,
                  style: km(17, weight: w8, color: Colors.white, height: 1.2),
                  subStyle: km(13, color: Colors.white70)),
            ),
          ]),
        ),
      );
}

class _Dots extends StatelessWidget {
  const _Dots({required this.done, required this.total});
  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final n = total.clamp(1, 10);
    return Row(children: [
      // Dots shrink on narrow phones (next to the bid countdown).
      for (var i = 0; i < n; i++)
        Flexible(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 22),
            height: 10,
            margin: const EdgeInsets.only(right: 6),
            decoration: BoxDecoration(
              color: i < (done * n / total).round() ? KmColors.green : KmColors.border,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
        ),
    ]);
  }
}

class _BidTimer extends StatelessWidget {
  const _BidTimer({required this.closes});
  final DateTime closes;

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final left = closes.difference(indiaNow());
    final d = left.isNegative ? Duration.zero : left;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: KmColors.orangeNote, borderRadius: BorderRadius.circular(14)),
      child: Column(children: [
        Row(mainAxisSize: MainAxisSize.min, children: [
          const Ico(KmIcon.timer, size: 16, color: KmColors.orangeText),
          const SizedBox(width: 4),
          Text(t.bidEndsIn, style: km(14, weight: w6, color: KmColors.orangeText)),
        ]),
        Text(hoursMinutes(t, d), style: km(20, weight: w8, color: KmColors.orangeText)),
      ]),
    );
  }
}

class _PersonRow extends StatelessWidget {
  const _PersonRow({required this.r});
  final Responder r;

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final initial = int.tryParse(r.name) != null ? t.digits(r.name) : r.name.characters.first;
    return KmCard(
      padding: const EdgeInsets.all(12),
      child: Row(children: [
        InitialCircle(initial),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(r.groupSize > 1 ? '${personName(t, r.name)} · ${t.groupOf(t.digits(r.groupSize))}' : personName(t, r.name),
                style: km(20, weight: w8, height: 1.2)),
            Text(
              '★ ${ratingText(t, r.rating)} · ${t.kmShort(t.km(r.distanceKm))} · ${t.jobsDone(t.digits(r.jobsDone))}'
              '${r.bidAmount != null ? ' · ${t.money(r.bidAmount!)}' : ''}',
              style: km(15, color: KmColors.textSecondary),
            ),
          ]),
        ),
        if (r.phone.isNotEmpty)
          _SquareIcon(
            icon: KmIcon.phone,
            label: t.callAria,
            color: KmColors.green,
            onTap: () => callPhone(r.phone),
          ),
      ]),
    );
  }
}

class _BidRow extends StatelessWidget {
  const _BidRow({required this.r, required this.onYes, required this.onNo});
  final Responder r;
  final VoidCallback onYes;
  final VoidCallback onNo;

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    return KmCard(
      padding: const EdgeInsets.all(12),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(r.groupSize > 1 ? '${personName(t, r.name)} · ${t.groupOf(t.digits(r.groupSize))}' : personName(t, r.name),
                style: km(20, weight: w8, height: 1.2)),
            Text('★ ${ratingText(t, r.rating)} · ${t.kmShort(t.km(r.distanceKm))}',
                style: km(15, color: KmColors.textSecondary)),
            Text.rich(TextSpan(children: [
              TextSpan(text: t.money(r.bidAmount ?? 0), style: km(22, weight: w8, color: KmColors.orangeText)),
              TextSpan(text: '  ${t.asked}', style: km(15, color: KmColors.textSecondary)),
            ])),
          ]),
        ),
        _SquareIcon(icon: KmIcon.check, label: t.acceptBid, color: KmColors.green, onTap: onYes),
        const SizedBox(width: 8),
        _SquareIcon(icon: KmIcon.close, label: t.rejectBid, color: KmColors.red, onTap: onNo, outlined: true),
      ]),
    );
  }
}

class _SquareIcon extends StatelessWidget {
  const _SquareIcon({required this.icon, required this.label, required this.color, required this.onTap, this.outlined = false});
  final KmIcon icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool outlined;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 52,
        child: KmBox(
          height: 52,
          radius: 14,
          color: outlined ? KmColors.card : color,
          borderColor: outlined ? color : null,
          onTap: onTap,
          semanticLabel: label,
          child: Center(child: Ico(icon, size: 26, color: outlined ? color : Colors.white)),
        ),
      );
}

class _DropoutRow extends StatelessWidget {
  const _DropoutRow({required this.d});
  final Dropout d;

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    String reason = '';
    for (final (id, main, _) in workerCancelReasons(t)) {
      if (id == d.reason) reason = main;
    }
    final line = t.droppedLine(t.when(d.at, d.at.hour, d.at.minute), reason).replaceAll(RegExp(r' · $'), '');
    return Semantics(
      container: true,
      label: '${personName(t, d.name)}, ${t.droppedOut}, $line',
      excludeSemantics: true,
      child: KmCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(children: [
          const Ico(KmIcon.xCircle, size: 26, color: KmColors.red),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(personName(t, d.name), style: km(18, weight: w8)),
              Text(line, style: km(15, color: KmColors.textSecondary)),
            ]),
          ),
        ]),
      ),
    );
  }
}
