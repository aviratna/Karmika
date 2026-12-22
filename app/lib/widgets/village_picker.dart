import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_state.dart';
import '../core/icons.dart';
import '../core/theme.dart';
import '../core/voice.dart';
import '../data/models.dart';
import '../l10n/app_localizations.dart';
import 'common.dart';
import 'voice_field.dart';

/// The chosen village: one from the list, or a name the person typed.
typedef VillageChoice = ({String? id, String? typed});

/// Search box (type or speak) that finds the person's village among all
/// Vidarbha villages. If it is not in the list, the typed name can be used.
class VillagePicker extends StatefulWidget {
  const VillagePicker({super.key, required this.value, required this.onChanged});
  final VillageChoice value;
  final ValueChanged<VillageChoice> onChanged;

  @override
  State<VillagePicker> createState() => _VillagePickerState();
}

class _VillagePickerState extends State<VillagePicker> {
  final _q = TextEditingController();
  Timer? _wait;
  List<Village> _found = [];
  bool _searched = false;
  int _ask = 0;

  @override
  void dispose() {
    _wait?.cancel();
    _q.dispose();
    super.dispose();
  }

  void _typed(String text) {
    _wait?.cancel();
    // Wait until typing pauses, so a slow network is not asked on every letter.
    _wait = Timer(const Duration(milliseconds: 350), () => _search(text));
    setState(() {});
  }

  Future<void> _search(String text) async {
    final ask = ++_ask;
    final st = context.read<AppState>();
    List<Village> found;
    try {
      found = await st.repo.searchVillages(text);
    } catch (_) {
      found = [];
    }
    if (!mounted || ask != _ask) return;
    st.rememberVillages(found);
    setState(() {
      _found = found;
      _searched = text.trim().isNotEmpty;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final st = context.watch<AppState>();
    final v = widget.value;

    // A village is chosen: show it with a "Change village" link.
    if (v.id != null || (v.typed ?? '').isNotEmpty) {
      Village? village;
      for (final x in st.villages) {
        if (x.id == v.id) village = x;
      }
      return KmBox(
        color: KmColors.greenLight,
        borderColor: KmColors.green,
        borderWidth: 3,
        radius: 18,
        padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
        child: Row(children: [
          const Ico(KmIcon.pin, size: 28, color: KmColors.green),
          const SizedBox(width: 10),
          Expanded(
            child: TwoLine(village?.name(st.lang) ?? v.typed ?? '', village?.area(st.lang) ?? '',
                style: km(22, weight: w8, color: KmColors.greenText, height: 1.2),
                subStyle: km(15, color: KmColors.greenText)),
          ),
          TextButton(
            onPressed: () {
              widget.onChanged((id: null, typed: null));
              setState(() {
                _found = [];
                _searched = false;
                _q.clear();
              });
            },
            child: Text(t.villageChange, style: km(16, weight: w8, color: KmColors.green)),
          ),
        ]),
      );
    }

    final typed = _q.text.trim();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      VoiceTextField(
        controller: _q,
        kind: VoiceKind.village,
        hint: t.villageSearchHint,
        maxLength: 60,
        onChanged: _typed,
        prefix: const Padding(
          padding: EdgeInsets.only(left: 12, right: 4),
          child: Ico(KmIcon.search, size: 24, color: KmColors.textSecondary),
        ),
      ),
      for (final x in _found.take(8))
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: KmBox(
            radius: 16,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            borderColor: KmColors.border,
            onTap: () => widget.onChanged((id: x.id, typed: null)),
            semanticLabel: '${x.name(st.lang)}, ${x.area(st.lang)}',
            child: Row(children: [
              Expanded(
                child: TwoLine(x.name(st.lang), x.area(st.lang),
                    style: km(20, weight: w8, height: 1.2), subStyle: km(14, color: KmColors.textSecondary)),
              ),
              const Ico(KmIcon.chevronRight, size: 24, color: KmColors.textSecondary),
            ]),
          ),
        ),
      if (_searched && _found.isEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(t.villageNoMatch, style: km(16, color: KmColors.textSecondary)),
        ),
      if (_searched && typed.length >= 2) ...[
        const SizedBox(height: 10),
        Text(t.villageNotFound, style: km(16, weight: w6, color: KmColors.textSecondary)),
        TextButton(
          style: TextButton.styleFrom(alignment: Alignment.centerLeft, minimumSize: const Size(48, 48)),
          onPressed: () => widget.onChanged((id: null, typed: typed)),
          child: Text(t.villageUseTyped(typed), style: km(17, weight: w8, color: KmColors.green)),
        ),
      ],
    ]);
  }
}
