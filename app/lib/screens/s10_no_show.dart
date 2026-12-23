import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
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

/// Screen 10 · No-show warning, or the blocked state with the reopening date.
/// All numbers (3 strikes, 3 days, 6 hours, 30 days) come from settings.
class NoShowScreen extends StatefulWidget {
  const NoShowScreen({super.key, this.previewBlocked = false});

  /// Test-only: show the blocked state with sample data.
  final bool previewBlocked;

  @override
  State<NoShowScreen> createState() => _NoShowScreenState();
}

class _NoShowScreenState extends State<NoShowScreen> {
  StrikeStatus? _status;

  @override
  void initState() {
    super.initState();
    final st = context.read<AppState>();
    guard(context, () => st.repo.myStrikes()).then((s) {
      if (!mounted || s == null) return;
      final max = st.settings.integer('strikes_to_block');
      setState(() => _status = widget.previewBlocked
          ? StrikeStatus(
              strikes: max,
              blockedUntil: indiaNow().add(Duration(days: st.settings.integer('block_days'))))
          : s);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final st = context.watch<AppState>();
    final s = st.settings;
    final status = _status;
    if (status == null) return const Scaffold(backgroundColor: KmColors.page);
    final max = s.integer('strikes_to_block');
    final days = s.integer('block_days');
    final freeH = s.integer('free_cancel_hours');
    final blocked = status.blocked;
    final date = blocked
        ? t.digits(DateFormat('d MMMM', st.lang).format(status.blockedUntil!))
        : '';
    final dateEn = blocked ? DateFormat('d MMMM', 'en').format(status.blockedUntil!) : '';
    final n = t.digits(status.strikes);

    Widget rule(KmIcon icon, Color c, String main, String sub) => Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Ico(icon, size: 24, color: c),
            const SizedBox(width: 10),
            Expanded(
              child: TwoLine(main, sub,
                  style: km(17, weight: w6, height: 1.3),
                  subStyle: km(14, color: KmColors.textSecondary, height: 1.3)),
            ),
          ]),
        );

    return KmScreen(
      gap: 14,
      header: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
        SpeakerButton(
            text: blocked ? t.speakNoShowBlocked(date) : t.speakNoShowWarn(t.digits(freeH), n)),
      ]),
      children: [
        Column(children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
                color: blocked ? KmColors.redLight : KmColors.orangeLight, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Ico(blocked ? KmIcon.lock : KmIcon.warning,
                size: 40, color: blocked ? KmColors.red : KmColors.orangeText),
          ),
          const SizedBox(height: 8),
          TwoLine(
            blocked ? t.noShowBlockedTitle(t.digits(days)) : t.noShowWarnTitle,
            blocked ? t.noShowBlockedSub('$days') : t.noShowWarnSub,
            align: CrossAxisAlignment.center,
            gap: 4,
            style: km(30, weight: w8, height: 1.15),
            subStyle: km(16, color: KmColors.textSecondary),
          ),
        ]),
        KmCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            TwoLine(
              blocked ? t.noShowBlockedBody(date, n) : t.noShowWarnBody(t.digits(days), t.digits(max), n),
              blocked
                  ? t.noShowBlockedBodySub(dateEn, '${status.strikes}')
                  : t.noShowWarnBodySub('$days', '$max', '${status.strikes}'),
              gap: 6,
              style: km(19, weight: w8, height: 1.3),
              subStyle: km(15, color: KmColors.textSecondary, height: 1.3),
            ),
            const SizedBox(height: 12),
            Row(children: [
              for (var i = 1; i <= max; i++) ...[
                _StrikeDot(n: i, used: i <= status.strikes),
                const SizedBox(width: 8),
              ],
              const SizedBox(width: 4),
              Text(t.strikesLine(t.digits(max), n), style: km(17, weight: w8)),
            ]),
          ]),
        ),
        StepLabel(t.rules, t.rulesSub),
        rule(KmIcon.check, KmColors.green, t.rule1(t.digits(freeH)), t.rule1Sub('$freeH')),
        rule(KmIcon.alertCircle, KmColors.orangeText, t.rule2(t.digits(days), t.digits(max)),
            t.rule2Sub('$days', '$max')),
        rule(KmIcon.undo, KmColors.blue, t.rule3(t.digits(s.integer('strike_forgive_days'))),
            t.rule3Sub(s.text('strike_forgive_days'))),
      ],
      bottom: [
        if (!blocked)
          BigButton(
            label: t.understand,
            sub: t.understandSub,
            subInline: true,
            height: 72,
            fontSize: 26,
            onTap: () => context.go('/home'),
          ),
        BigButton(
          label: t.mistakeCall,
          icon: KmIcon.phone,
          height: 60,
          fontSize: 19,
          color: KmColors.card,
          textColor: KmColors.text,
          borderColor: KmColors.border,
          onTap: () => callPhone(s.text('helpline_phone')),
        ),
      ],
    );
  }
}

class _StrikeDot extends StatelessWidget {
  const _StrikeDot({required this.n, required this.used});
  final int n;
  final bool used;

  @override
  Widget build(BuildContext context) => Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: used ? KmColors.red : KmColors.card,
          shape: BoxShape.circle,
          border: used ? null : Border.all(color: const Color(0xFFA8A29A), width: 2),
        ),
        child: Text('$n', style: km(18, weight: w8, color: used ? Colors.white : KmColors.textSecondary)),
      );
}
