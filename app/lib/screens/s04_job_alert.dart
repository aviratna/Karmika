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

/// Screen 4 · Job alert: the worker sees the work and accepts with one tap.
class JobAlertScreen extends StatefulWidget {
  const JobAlertScreen({super.key});

  @override
  State<JobAlertScreen> createState() => _JobAlertScreenState();
}

class _JobAlertScreenState extends State<JobAlertScreen> {
  JobOffer? _job;
  bool _accepted = false;

  @override
  void initState() {
    super.initState();
    context.read<AppState>().repo.loadJobOffers().then((jobs) {
      if (mounted && jobs.isNotEmpty) setState(() => _job = jobs.first);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final state = context.watch<AppState>();
    final job = _job;
    if (job == null) {
      return const Scaffold(
          backgroundColor: KmColors.page,
          body: Center(child: CircularProgressIndicator(color: KmColors.green)));
    }
    final lang = state.lang;
    final wt = state.workType(job.workTypeId);
    final workName = wt?.name(lang) ?? job.workTypeId;
    final when = t.when(job.date, job.startHour, job.startMinute);
    final speak = t.speakJobAlert(workName, t.digits(job.workersNeeded),
        job.rate.toString(), when, job.village, t.km(job.distanceKm));

    Widget row(KmIcon icon, Widget text) => Row(children: [
          Ico(icon, size: 26, color: KmColors.green),
          const SizedBox(width: 12),
          Expanded(child: text),
        ]);
    final rowStyle = km(20, weight: w6, height: 1.25);

    return KmScreen(
      header: KmHeader(title: t.jobAlertTitle, sub: t.jobAlertSub, speak: speak),
      children: [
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
                  t.jobWorkSub(wt?.name('en') ?? '', job.workersNeeded.toString()),
                  style: km(28, weight: w8, height: 1.1),
                  subStyle: km(15, color: KmColors.textSecondary),
                ),
              ),
            ]),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                  color: KmColors.orangeNote, borderRadius: BorderRadius.circular(18)),
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.end,
                spacing: 8,
                children: [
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
            row(KmIcon.calendar, Text(when, style: rowStyle)),
            const SizedBox(height: 10),
            row(KmIcon.pin, Text(t.placeKm(job.village, t.km(job.distanceKm)), style: rowStyle)),
            const SizedBox(height: 10),
            row(
              KmIcon.person,
              Text.rich(TextSpan(children: [
                TextSpan(text: '${t.farmerName(job.farmerName)} · ', style: rowStyle),
                const WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Ico(KmIcon.star, size: 18, color: KmColors.orangeText, filled: true)),
                TextSpan(
                    text: ' ${job.farmerRating.toStringAsFixed(1)}',
                    style: rowStyle.copyWith(color: KmColors.orangeText)),
              ])),
            ),
          ]),
        ),
        if (_accepted) ...[
          SuccessBanner(title: t.acceptedTitle, sub: t.acceptedSub),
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
            onTap: () async {
              await state.repo.acceptJob(job.id);
              setState(() => _accepted = true);
            },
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
                onTap: () => callPhone(job.farmerPhone),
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
                        await state.repo.declineJob(job.id);
                        if (context.mounted) context.pop();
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
      ],
    );
  }
}
