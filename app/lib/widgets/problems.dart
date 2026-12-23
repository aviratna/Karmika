import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/app_state.dart';
import '../core/format.dart';
import '../core/icons.dart';
import '../core/theme.dart';
import '../data/errors.dart';
import '../l10n/app_localizations.dart';
import 'common.dart';

/// Words for a server refusal or network problem: (Marathi/Hindi, English line).
(String, String) problemWords(BuildContext context, KmError e) {
  final t = L.of(context);
  final hours = (context.read<AppState>().settings.integer('checkin_early_minutes') / 60).round();
  return switch (e.problem) {
    KmProblem.network => (t.errNetwork, t.errNetworkSub),
    KmProblem.blocked => (t.errBlocked, t.errBlockedSub),
    KmProblem.limits => (t.errLimits, t.errLimitsSub),
    KmProblem.notOpen => e.detail.contains('full') ? (t.errJobFull, t.errJobFullSub) : (t.errJobClosed, t.errJobClosedSub),
    KmProblem.notYours => (t.errNotYours, t.errNotYoursSub),
    KmProblem.wrongTime => e.detail.contains('early')
        ? (t.errTooEarlyStart(t.digits(hours)), t.errTooEarlyStartSub('$hours'))
        : (t.errTimePassed, t.errTimePassedSub),
    KmProblem.needLocation => (t.errNeedLocation, t.errNeedLocationSub),
    KmProblem.smsNotReady => (t.errSmsNotReady, t.errSmsNotReadySub),
    KmProblem.tooManyCodes => (t.errTooManyCodes, t.errTooManyCodesSub),
    KmProblem.notSignedIn || KmProblem.other => (t.errGeneric, t.errGenericSub),
  };
}

void showProblem(BuildContext context, KmError e) {
  final (main, sub) = problemWords(context, e);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(topSnack(context,
      backgroundColor: KmColors.red,
      duration: const Duration(seconds: 6),
      content: TwoLine(main, sub,
          style: km(18, weight: w8, color: Colors.white), subStyle: km(14, color: Colors.white70)),
    ));
}

/// Runs a server call; on a refusal or network problem shows it and returns null.
Future<T?> guard<T>(BuildContext context, Future<T> Function() call) async {
  try {
    return await call();
  } on KmError catch (e) {
    if (context.mounted) showProblem(context, e);
    return null;
  }
}

/// Shown when a screen has nothing to show yet (no posted work, no accepted
/// work, no alerts), with an optional button.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.title, required this.sub, this.icon = KmIcon.briefcase, this.action});
  final String title;
  final String sub;
  final KmIcon icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 28),
        child: Column(children: [
          Container(
            width: 96,
            height: 96,
            decoration: const BoxDecoration(color: KmColors.card, shape: BoxShape.circle),
            child: Center(child: Ico(icon, size: 48, color: KmColors.textSecondary)),
          ),
          const SizedBox(height: 16),
          TwoLine(title, sub,
              align: CrossAxisAlignment.center,
              style: km(22, weight: w8, height: 1.25),
              subStyle: km(15, color: KmColors.textSecondary)),
          if (action != null) ...[const SizedBox(height: 20), action!],
        ]),
      );
}

/// Full screen shown when the farmer has posted no work, or the worker has
/// no accepted work, so a screen that needs a job has nothing to show.
class NoWorkScreen extends StatelessWidget {
  const NoWorkScreen({super.key, required this.farmer, required this.title, required this.sub});
  final bool farmer;
  final String title;
  final String sub;

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final main = farmer ? t.noWorkFarmer : t.noWorkWorker;
    final mainSub = farmer ? t.noWorkFarmerSub : t.noWorkWorkerSub;
    return KmScreen(
      header: KmHeader(title: title, sub: sub, speak: '$main. $mainSub'),
      children: [EmptyState(title: main, sub: mainSub)],
      bottom: [
        if (farmer)
          BigButton(label: t.needWorkers, icon: KmIcon.plus, height: 68, fontSize: 22, onTap: () => context.go('/post')),
        BigButton(
          label: t.goBack,
          height: 60,
          fontSize: 20,
          color: KmColors.card,
          textColor: KmColors.green,
          borderColor: KmColors.green,
          onTap: () => context.go('/home'),
        ),
      ],
    );
  }
}

/// Loading spinner used while a screen fetches its job.
class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(
      backgroundColor: KmColors.page, body: Center(child: CircularProgressIndicator(color: KmColors.green)));
}
