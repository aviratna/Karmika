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

/// Screen 3 · Pick work by picture. The worker taps every kind of work they
/// want alerts for. The list comes from the admin-editable work_types table.
///
/// Opened two ways: the first time a worker presses "I need work" ([first]:
/// after saving, the job list opens; "Show all work" skips), and from the
/// profile (after saving, back to the profile).
class WorkTypeScreen extends StatefulWidget {
  const WorkTypeScreen({super.key, this.first = false});
  final bool first;

  @override
  State<WorkTypeScreen> createState() => _WorkTypeScreenState();
}

class _WorkTypeScreenState extends State<WorkTypeScreen> {
  late Set<String> _picked;

  @override
  void initState() {
    super.initState();
    _picked = {...context.read<AppState>().alertWorkTypes};
  }

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final state = context.watch<AppState>();
    final types = state.workTypes.where((w) => w.category == 'daily').toList();

    return KmScreen(
      gap: 12,
      header: KmHeader(title: t.workTypeTitle, sub: t.workTypeSub, speak: t.speakWorkType),
      children: [
        if (state.settings.flag('feature_permanent'))
          _VerifyBanner(onTap: () => context.push('/verify')),
        for (final (group, label, sub) in workGroups(t)) ...[
          if (types.any((w) => w.group == group)) ...[
            StepLabel(label, sub),
            _Grid(
                types: types.where((w) => w.group == group).toList(),
                picked: _picked,
                lang: state.lang,
                onToggle: _toggle),
          ],
        ],
      ],
      bottom: [
        if (_picked.isNotEmpty)
          BigButton(
            label: t.workTypeSave,
            sub: '${t.workTypeChosen(t.digits(_picked.length))}${t.workTypeSaveSub.isEmpty ? '' : ' · ${t.workTypeSaveSub}'}',
            icon: KmIcon.bell,
            height: 76,
            fontSize: 26,
            onTap: _save,
          )
        else if (widget.first)
          BigButton(
            label: t.showAllWork,
            sub: t.showAllWorkSub,
            height: 64,
            fontSize: 22,
            color: KmColors.card,
            textColor: KmColors.green,
            borderColor: KmColors.green,
            onTap: () async {
              await context.read<AppState>().markWorkTypesAsked();
              if (context.mounted) context.pushReplacement('/alert');
            },
          ),
      ],
    );
  }

  void _toggle(String id) => setState(() {
        if (!_picked.remove(id)) _picked.add(id);
      });

  Future<void> _save() async {
    final t = L.of(context);
    await context.read<AppState>().setAlertWorkTypes(_picked);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(topSnack(context,
      backgroundColor: KmColors.green,
      content: TwoLine(t.workTypeSaved, t.workTypeSavedSub,
          style: km(18, weight: w8, color: Colors.white),
          subStyle: km(14, color: KmColors.greenLight)),
    ));
    if (widget.first) {
      context.pushReplacement('/alert');
    } else {
      context.pop();
    }
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.types, required this.picked, required this.lang, required this.onToggle});
  final List<WorkType> types;
  final Set<String> picked;
  final String lang;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < types.length; i += 2) {
      if (i > 0) rows.add(const SizedBox(height: 12));
      rows.add(SizedBox(
        height: 150,
        child: Row(children: [
          Expanded(child: _tile(types[i])),
          const SizedBox(width: 12),
          Expanded(child: i + 1 < types.length ? _tile(types[i + 1]) : const SizedBox()),
        ]),
      ));
    }
    return Column(children: rows);
  }

  Widget _tile(WorkType w) {
    final on = picked.contains(w.id);
    final sub = lang == 'en' ? '' : w.name('en');
    return KmBox(
      radius: 22,
      color: on ? KmColors.green : KmColors.card,
      borderColor: on ? KmColors.green : KmColors.border,
      borderWidth: on ? 3 : 2,
      semanticLabel: w.name(lang),
      selected: on,
      onTap: () => onToggle(w.id),
      padding: const EdgeInsets.all(6),
      child: Stack(children: [
        Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: on ? Colors.white.withValues(alpha: 0.18) : KmColors.greenLight,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Ico(iconByName(w.icon), size: 40, color: on ? Colors.white : KmColors.green),
              ),
              const SizedBox(height: 6),
              TwoLine(w.name(lang), sub,
                  align: CrossAxisAlignment.center,
                  gap: 4,
                  style: km(22, weight: w8, height: 1.1, color: on ? Colors.white : KmColors.text),
                  subStyle: km(14, color: on ? KmColors.greenLight : KmColors.textSecondary)),
            ]),
          ),
        ),
        if (on)
          const Positioned(
            top: 6,
            right: 6,
            child: Ico(KmIcon.checkCircle, size: 28, color: Colors.white),
          ),
      ]),
    );
  }
}

class _VerifyBanner extends StatelessWidget {
  const _VerifyBanner({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    return KmBox(
      color: KmColors.teal,
      radius: 18,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(children: [
        const Ico(KmIcon.shieldCheck, size: 28, color: Colors.white),
        const SizedBox(width: 10),
        Expanded(
          child: TwoLine(t.verifyBanner, t.verifyBannerSub,
              style: km(17, weight: w8, color: Colors.white, height: 1.2),
              subStyle: km(13, color: const Color(0xFFD5F2EE), height: 1.2)),
        ),
        const Ico(KmIcon.chevronRight, size: 24, color: Colors.white),
      ]),
    );
  }
}
