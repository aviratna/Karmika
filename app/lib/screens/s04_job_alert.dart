import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_state.dart';
import '../core/format.dart';
import '../core/icons.dart';
import '../core/india_time.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../l10n/app_localizations.dart';
import '../widgets/common.dart';
import '../widgets/parts.dart';
import '../widgets/problems.dart';
import '../widgets/ride_card.dart';

/// Screen 4 · Work near you: every job near the worker, one big card at a
/// time with Next. The worker accepts with one tap.
class JobAlertScreen extends StatefulWidget {
  const JobAlertScreen({super.key, this.jobId});

  /// Start on this job (opened from a map pin).
  final String? jobId;

  @override
  State<JobAlertScreen> createState() => _JobAlertScreenState();
}

class _JobAlertScreenState extends State<JobAlertScreen> {
  List<JobOffer> _jobs = const [];
  int _i = 0;
  bool _loaded = false;

  /// Nothing of the worker's work types: other open work exists, and
  /// "See all work" shows it.
  bool _allTypes = false;
  bool _othersExist = false;

  /// Jobs accepted on this screen, with the farmer's number (given by the
  /// server only after accepting).
  final Map<String, String> _acceptedPhone = {};

  JobOffer? get _job => _jobs.isEmpty ? null : _jobs[_i];
  bool get _accepted => _job != null && _acceptedPhone.containsKey(_job!.id);
  String get _farmerPhone => _job == null ? '' : (_acceptedPhone[_job!.id] ?? _job!.farmerPhone);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = context.read<AppState>().repo;
    final got = await guard(context, () async {
      final jobs = await repo.loadJobOffers(allTypes: _allTypes);
      final others = jobs.isEmpty && !_allTypes && (await repo.loadJobOffers(allTypes: true)).isNotEmpty;
      return (jobs, others);
    });
    if (!mounted) return;
    setState(() {
      _loaded = true;
      _jobs = got?.$1 ?? const [];
      _othersExist = got?.$2 ?? false;
      // Opened from a map pin: start on that job.
      _i = widget.jobId == null ? 0 : _jobs.indexWhere((j) => j.id == widget.jobId);
      if (_i < 0) _i = 0;
    });
  }

  Future<void> _accept(AppState state, JobOffer job) async {
    // A contractor takes places for their whole group.
    var count = 1;
    if (state.homeRole == HomeRole.contractor && job.placesLeft > 1) {
      final t = L.of(context);
      final n = await askCount(context,
          title: t.howManyBring, sub: t.howManyBringSub, min: 1, max: job.placesLeft, start: job.placesLeft);
      if (n == null || !mounted) return;
      count = n;
    }
    final ok = await guard(context, () async {
      await state.repo.acceptJob(job.id, count: count);
      state.repo.focusJobId = job.id; // check-in and cancel open this job
      return true;
    });
    if (ok != true || !mounted) return;
    final work = await guard(context, () => state.repo.myWork());
    if (!mounted) return;
    setState(() => _acceptedPhone[job.id] = (work != null && work.jobId == job.id) ? work.farmerPhone : '');
  }

  /// Rates this worker asked in this visit (job id -> rate).
  final _asked = <String, int>{};

  /// "Ask a different rate": − / + in bid_step, within bid_min_pct and
  /// bid_max_pct of the posted rate.
  Future<void> _askRate(AppState state, JobOffer job) async {
    final t = L.of(context);
    final s = state.settings;
    final step = s.integer('bid_step');
    final lo = (job.rate * s.integer('bid_min_pct') / 100).ceil();
    final hi = (job.rate * s.integer('bid_max_pct') / 100).floor();
    final amount = await askCount(context,
        title: t.askRateTitle,
        sub: t.askRateTitleSub,
        min: lo,
        max: hi,
        start: (_asked[job.id] ?? job.myBid ?? job.rate + step).clamp(lo, hi),
        step: step,
        show: t.money);
    if (amount == null || !mounted) return;
    final ok = await guard(context, () async {
      await state.repo.placeBid(job.id, amount);
      return true;
    });
    if (ok != true || !mounted) return;
    setState(() => _asked[job.id] = amount);
    ScaffoldMessenger.of(context).showSnackBar(
        topSnack(context, content: Text(t.bidSaved(t.money(amount)), style: km(18, color: Colors.white))));
  }

  void _next() => setState(() => _i = (_i + 1) % _jobs.length);

  /// "No": the job leaves the list; the next one shows.
  void _drop(JobOffer job) => setState(() {
        _jobs = [..._jobs]..removeWhere((j) => j.id == job.id);
        if (_i >= _jobs.length) _i = 0;
      });

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final state = context.watch<AppState>();
    final job = _job;
    if (job == null) {
      if (!_loaded) {
        return const Scaffold(
            backgroundColor: KmColors.page,
            body: Center(child: CircularProgressIndicator(color: KmColors.green)));
      }
      return KmScreen(
        header: KmHeader(title: t.noNewWork, sub: t.noNewWorkSub, speak: t.noJobsNear),
        children: [
          EmptyState(title: t.noJobsNear, sub: t.noJobsNearSub, icon: KmIcon.bell),
          if (_othersExist)
            NoteBox(icon: KmIcon.info, main: t.onlyYourTypes, sub: t.onlyYourTypesNote,
                bg: KmColors.orangeNote, fg: KmColors.orangeText),
        ],
        bottom: [
          if (_othersExist)
            BigButton(
              label: t.seeAllWork,
              icon: KmIcon.briefcase,
              height: 68,
              fontSize: 22,
              color: KmColors.orange,
              onTap: () {
                setState(() {
                  _allTypes = true;
                  _loaded = false;
                });
                _load();
              },
            ),
          BigButton(
              label: t.tryAgain,
              height: 64,
              fontSize: 22,
              onTap: () {
                setState(() => _loaded = false);
                _load();
              }),
        ],
      );
    }
    final village = state.villageName(job.village);
    final wt = state.workType(job.workTypeId);
    final workName = state.workName(job.workTypeId, job.workTitle);
    final when = t.when(job.date, job.startHour, job.startMinute);
    final speak = t.speakJobAlert(workName, t.digits(job.workersNeeded),
        job.rate.toString(), when, village, t.km(job.distanceKm), job.workersNeeded);

    Widget row(KmIcon icon, Widget text) => Row(children: [
          Ico(icon, size: 26, color: KmColors.green),
          const SizedBox(width: 12),
          Expanded(child: text),
        ]);
    final rowStyle = km(20, weight: w6, height: 1.25);
    final bidsOpen = job.bidClosesAt != null && job.bidClosesAt!.isAfter(indiaNow());
    final myBid = _asked[job.id] ?? job.myBid;

    return KmScreen(
      header: KmHeader(title: t.jobAlertTitle, sub: t.jobAlertSub, speak: speak),
      children: [
        if (_jobs.length > 1)
          Text(t.jobNumberOf(t.digits(_i + 1), t.digits(_jobs.length)),
              textAlign: TextAlign.center, style: km(17, weight: w8, color: KmColors.textSecondary)),
        KmBox(
          radius: 26,
          borderColor: KmColors.border,
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Container(
                width: 68,
                height: 68,
                decoration: const BoxDecoration(color: KmColors.greenLight, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: Ico(iconByName(wt?.icon ?? ''), size: 36, color: KmColors.green),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: TwoLine(
                  workName,
                  t.jobWorkSub(job.workTitle ?? wt?.name('en') ?? '', job.workersNeeded.toString(), job.workersNeeded),
                  style: km(28, weight: w8, height: 1.1),
                  subStyle: km(15, color: KmColors.textSecondary),
                ),
              ),
            ]),
            if ((job.description ?? '').isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(job.description!, style: km(18, weight: w6, color: KmColors.textSecondary, height: 1.3)),
            ],
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                  color: KmColors.orangeNote, borderRadius: BorderRadius.circular(18)),
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.end,
                spacing: 8,
                runSpacing: 6,
                children: [
                  // Pay raised: shown first in the list, with the old rate.
                  if (job.previousRate != null)
                    TagChip(t.payRaised(t.money(job.previousRate!), t.money(job.rate)),
                        fg: Colors.white, bg: KmColors.orange),
                  Text(t.money(job.rate),
                      style: km(44, weight: w8, color: KmColors.orangeText, height: 1)),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text('${t.perDay} ${t.perDaySub}'.trim(),
                        style: km(20, weight: w6, color: KmColors.textSecondary)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            row(KmIcon.users, Text(t.placesLeft(t.digits(job.placesLeft), job.placesLeft), style: rowStyle)),
            const SizedBox(height: 10),
            row(KmIcon.calendar, Text(when, style: rowStyle)),
            const SizedBox(height: 10),
            row(KmIcon.pin, Text(t.placeKm(village, t.km(job.distanceKm)), style: rowStyle)),
            const SizedBox(height: 10),
            row(
              KmIcon.person,
              Text.rich(TextSpan(children: [
                TextSpan(text: '${t.farmerName(job.farmerName)} · ', style: rowStyle),
                const WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Ico(KmIcon.star, size: 18, color: KmColors.orangeText, filled: true)),
                TextSpan(
                    text: ' ${ratingText(t, job.farmerRating)}',
                    style: rowStyle.copyWith(color: KmColors.orangeText)),
              ])),
            ),
          ]),
        ),
        // Bids open: the worker may ask their own rate (one person, not a
        // contractor's group).
        if (!_accepted && bidsOpen && state.homeRole != HomeRole.contractor) ...[
          if (myBid != null && !(job.myBidRejected && !_asked.containsKey(job.id)))
            NoteBox(
                icon: KmIcon.clock,
                main: t.bidWaiting(t.money(myBid)),
                sub: t.bidsOpenTill(t.when(job.bidClosesAt!, job.bidClosesAt!.hour, job.bidClosesAt!.minute)),
                bg: KmColors.orangeNote,
                fg: KmColors.orangeText)
          else if (job.myBidRejected && myBid != null)
            NoteBox(
                icon: KmIcon.info,
                main: t.bidRefused(t.money(myBid), t.money(job.rate)),
                bg: KmColors.orangeNote,
                fg: KmColors.orangeText),
          KmBox(
            minHeight: 60,
            radius: 18,
            borderColor: KmColors.orange,
            borderWidth: 3,
            button: true,
            semanticLabel: t.askRate,
            onTap: () => _askRate(state, job),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Center(
              child: TwoLine(t.askRate, t.askRateSub,
                  align: CrossAxisAlignment.center,
                  style: km(21, weight: w8, color: KmColors.orangeText),
                  subStyle: km(14, color: KmColors.textSecondary)),
            ),
          ),
        ],
        if (_accepted) ...[
          SuccessBanner(title: t.acceptedTitle, sub: t.acceptedSub),
          WorkerRideStrip(jobId: job.id),
          KmBox(
            height: 56,
            radius: 18,
            borderColor: KmColors.green,
            borderWidth: 3,
            onTap: () => context.push('/check-in'),
            child: Center(
              child: Text(t.checkInLink,
                  textAlign: TextAlign.center,
                  style: km(19, weight: w8, color: KmColors.green)),
            ),
          ),
        ],
      ],
      bottom: [
        if (!_accepted)
          BigButton(
            label: t.accept,
            icon: KmIcon.check,
            onTap: () => _accept(state, job),
          ),
        Column(children: [
          Row(children: [
            Expanded(
              child: BigButton(
                label: t.call,
                icon: KmIcon.phone,
                height: 68,
                fontSize: 22,
                color: KmColors.card,
                textColor: KmColors.green,
                borderColor: KmColors.green,
                onTap: _farmerPhone.isEmpty ? null : () => callPhone(_farmerPhone),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _accepted
                  ? BigButton(
                      label: t.cancelWork,
                      height: 68,
                      fontSize: 20,
                      color: KmColors.card,
                      textColor: KmColors.red,
                      borderColor: KmColors.red,
                      onTap: () => context.push('/cancel?side=worker'),
                    )
                  : BigButton(
                      label: t.decline,
                      icon: KmIcon.close,
                      height: 68,
                      fontSize: 22,
                      color: KmColors.neutral,
                      textColor: KmColors.text,
                      onTap: () async {
                        final ok = await guard(context, () async {
                          await state.repo.declineJob(job.id);
                          return true;
                        });
                        if (ok != true || !context.mounted) return;
                        _drop(job);
                      },
                    ),
            ),
          ]),
          if (t.callSub.isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(children: [
              Expanded(
                  child: Text(t.callSub,
                      textAlign: TextAlign.center,
                      style: km(15, color: KmColors.textSecondary))),
              const SizedBox(width: 12),
              Expanded(
                  child: Text(_accepted ? t.cancelWorkSub : t.declineSub,
                      textAlign: TextAlign.center,
                      style: km(15, color: KmColors.textSecondary))),
            ]),
          ],
        ]),
        if (_jobs.length > 1)
          BigButton(
            label: t.nextJob,
            sub: t.nextJobSub,
            icon: KmIcon.chevronRight,
            height: 60,
            fontSize: 22,
            color: KmColors.card,
            textColor: KmColors.text,
            borderColor: KmColors.border,
            onTap: _next,
          ),
      ],
    );
  }
}
