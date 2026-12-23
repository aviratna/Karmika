import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_state.dart';
import '../core/icons.dart';
import '../core/theme.dart';
import '../core/voice.dart';
import '../data/models.dart';
import '../l10n/app_localizations.dart';
import 'common.dart';
import 'parts.dart';
import 'voice_field.dart';

/// Full-screen list of every kind of work, under group headings, with a
/// search box (type or speak). Returns the chosen work type id.
Future<String?> showWorkPicker(BuildContext context, {String? selected}) => Navigator.of(context).push<String>(
      MaterialPageRoute(fullscreenDialog: true, builder: (_) => _WorkPicker(selected: selected)),
    );

class _WorkPicker extends StatefulWidget {
  const _WorkPicker({this.selected});
  final String? selected;

  @override
  State<_WorkPicker> createState() => _WorkPickerState();
}

class _WorkPickerState extends State<_WorkPicker> {
  final _q = TextEditingController();

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  bool _matches(WorkType w, String q) =>
      q.isEmpty ||
      w.names.values.any((n) => n.toLowerCase().contains(q)) ||
      w.shortNames.values.any((n) => n.toLowerCase().contains(q));

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final st = context.watch<AppState>();
    final q = _q.text.trim().toLowerCase();
    final all = st.workTypes.where((w) => w.category == 'daily').toList();
    final found = all.where((w) => !w.isOther && _matches(w, q)).toList();
    WorkType? other;
    for (final w in all) {
      if (w.isOther) other = w;
    }

    return Scaffold(
      backgroundColor: KmColors.page,
      body: SafeArea(
        child: KmScreen(
          gap: 10,
          header: KmHeader(title: t.pickWorkTitle, sub: t.pickWorkSub, speak: t.pickWorkTitle),
          children: [
            VoiceTextField(
              controller: _q,
              kind: VoiceKind.work,
              hint: t.searchWorkHint,
              maxLength: 40,
              onChanged: (_) => setState(() {}),
              prefix: const Padding(
                padding: EdgeInsets.only(left: 12, right: 4),
                child: Ico(KmIcon.search, size: 24, color: KmColors.textSecondary),
              ),
            ),
            for (final (group, label, sub) in workGroups(t))
              if (group != 'other' && found.any((w) => w.group == group)) ...[
                const SizedBox(height: 4),
                StepLabel(label, sub),
                for (final w in found.where((w) => w.group == group)) _row(w, st.lang),
              ],
            if (found.isEmpty && q.isNotEmpty)
              Text(t.noWorkFound, style: km(17, weight: w6, color: KmColors.textSecondary)),
            if (other != null) ...[
              const SizedBox(height: 4),
              StepLabel(t.grpOther, t.grpOtherSub),
              _row(other, st.lang),
            ],
          ],
        ),
      ),
    );
  }

  Widget _row(WorkType w, String lang) {
    final on = w.id == widget.selected;
    return KmBox(
      radius: 18,
      color: on ? KmColors.orangeLight : KmColors.card,
      borderColor: on ? KmColors.orange : KmColors.border,
      borderWidth: on ? 3 : 2,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      semanticLabel: w.name(lang),
      selected: on,
      onTap: () => Navigator.of(context).pop(w.id),
      child: Row(children: [
        Container(
          width: 52,
          height: 52,
          decoration: const BoxDecoration(color: KmColors.orangeNote, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: Ico(iconByName(w.icon), size: 30, color: KmColors.orange),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TwoLine(w.name(lang), lang == 'en' ? '' : w.name('en'),
              style: km(20, weight: w8, height: 1.2), subStyle: km(14, color: KmColors.textSecondary)),
        ),
        Ico(on ? KmIcon.checkCircle : KmIcon.chevronRight,
            size: 26, color: on ? KmColors.orange : KmColors.textSecondary),
      ]),
    );
  }
}
