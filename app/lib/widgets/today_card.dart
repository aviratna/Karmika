import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_state.dart';
import '../core/format.dart';
import '../core/icons.dart';
import '../core/theme.dart';
import '../data/errors.dart';
import '../data/models.dart';
import '../l10n/app_localizations.dart';
import 'common.dart';
import 'parts.dart';
import 'ride_card.dart';

/// What the home screen's "next work" card shows: the worker's job or the
/// farmer's job, whichever starts sooner.
class TodayWork {
  TodayWork({this.work, this.job, this.coming = 0});
  final MyWork? work;
  final PostedJob? job;
  final int coming;

  bool get isEmpty => work == null && job == null;

  /// Loads the next work for both sides. Problems (no internet) just mean
  /// no card; the rest of home still works.
  static Future<TodayWork> load(AppState st) async {
    st.repo.focusJobId = null; // home shows the next job, not one picked in a list
    MyWork? work;
    PostedJob? job;
    var coming = 0;
    try {
      work = await st.repo.myWork();
      // Done with it: pay confirmed and nothing left to do.
      if (work != null && work.finished && work.receiptAnswer != null) work = null;
    } on KmError {
      work = null;
    }
    try {
      job = await st.repo.myCurrentJob();
      if (job != null && (job.status == 'finished' || job.status == 'cancelled')) job = null;
      if (job != null) {
        coming = (await st.repo.responses(job.id))
            .where((r) => r.status == ResponseStatus.accepted)
            .fold<int>(0, (n, r) => n + r.groupSize);
      }
    } on KmError {
      job = null;
    }
    // One card only (small phones): the one that starts sooner.
    if (work != null && job != null) {
      if (job.startsAt.isBefore(work.startsAt)) {
        work = null;
      } else {
        job = null;
      }
    }
    return TodayWork(work: work, job: job, coming: coming);
  }
}

/// Home screen card: "Your next work" with the one action that matters now.
class TodayCard extends StatelessWidget {
  const TodayCard({super.key, required this.today, required this.onReturn});
  final TodayWork today;

  /// Called after a screen opened from the card closes, to reload.
  final VoidCallback onReturn;

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final st = context.watch<AppState>();
    final work = today.work;
    final job = today.job;

    Future<void> open(String route) async {
      await context.push(route);
      onReturn();
    }

    final String name;
    final DateTime at;
    final String place;
    final String status;
    final Widget action;
    Widget? second;
    // A tap anywhere on the card opens the same screen as its main button.
    final String route;
    if (work != null) {
      name = st.workName(work.workTypeId, work.workTitle);
      at = work.startsAt;
      place = st.villageName(work.villageId);
      if (work.finished) {
        status = t.stFinished;
        route = '/receipt';
        action = BigButton(label: t.confirmPay, icon: KmIcon.check, height: 60, fontSize: 22, onTap: () => open('/receipt'));
      } else {
        status = work.checkedInAt != null ? t.stCheckedIn : t.stComing;
        route = '/check-in';
        action = work.checkedInAt != null
            ? const SizedBox.shrink()
            : BigButton(label: t.checkInTitle, icon: KmIcon.pin, height: 60, fontSize: 22, onTap: () => open('/check-in'));
      }
      if (work.farmerPhone.isNotEmpty) {
        final checkedIn = work.checkedInAt != null && !work.finished;
        second = checkedIn
            // Nothing else to press: a full-width labelled call button.
            ? BigButton(
                label: t.callFarmer,
                icon: KmIcon.phone,
                height: 56,
                fontSize: 20,
                color: KmColors.card,
                textColor: KmColors.green,
                borderColor: KmColors.green,
                onTap: () => callPhone(work.farmerPhone),
              )
            : SizedBox(
                width: 60,
                child: KmBox(
                  height: 60,
                  radius: 18,
                  color: KmColors.card,
                  borderColor: KmColors.green,
                  borderWidth: 3,
                  semanticLabel: t.callFarmer,
                  onTap: () => callPhone(work.farmerPhone),
                  child: const Center(child: Ico(KmIcon.phone, size: 28, color: KmColors.green)),
                ),
              );
      }
    } else {
      final j = job!;
      name = st.workName(j.workTypeId, j.workTitle);
      at = j.startsAt;
      place = st.villageName(j.village);
      status = t.comingOf(t.digits(today.coming), t.digits(j.workersNeeded));
      route = j.status == 'started' ? '/attendance' : '/responses';
      action = BigButton(
        label: t.responsesTitle,
        icon: KmIcon.users,
        height: 60,
        fontSize: 22,
        color: KmColors.orange,
        onTap: () => open(route),
      );
    }

    return Semantics(
      container: true,
      label: '${t.nextWork}: $name, ${t.when(at, at.hour, at.minute)}, $status',
      onTap: () => open(route),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => open(route),
        child: KmCard(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
          ExcludeSemantics(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text([t.nextWork, t.nextWorkSub].where((x) => x.isNotEmpty).join(' · '),
                  style: km(14, weight: w6, color: KmColors.textSecondary)),
              Text(name, style: km(22, weight: w8, height: 1.15)),
              Text([t.when(at, at.hour, at.minute), if (place.isNotEmpty) place].join(' · '),
                  style: km(16, weight: w6)),
              Text(status, style: km(16, weight: w8, color: work != null ? KmColors.greenText : KmColors.orangeText)),
            ]),
          ),
          if (work != null) ...[
            const SizedBox(height: 8),
            WorkerRideStrip(jobId: work.jobId),
          ],
          const SizedBox(height: 8),
          // The call button is a square phone icon beside the main button:
          // two labelled buttons in a row squeeze Marathi on a 360-wide phone,
          // and stacking them pushes "I need work" off small screens.
          Row(children: [
            if (action is! SizedBox) Expanded(child: action),
            if (second != null) ...[
              if (action is! SizedBox) const SizedBox(width: 8),
              action is SizedBox ? Expanded(child: second) : second,
            ],
          ]),
        ]),
      ),
      ),
    );
  }
}
