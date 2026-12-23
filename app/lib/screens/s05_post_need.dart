import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_state.dart';
import '../core/location.dart';
import '../core/format.dart';
import '../core/icons.dart';
import '../core/theme.dart';
import '../core/voice.dart';
import '../data/models.dart';
import '../l10n/app_localizations.dart';
import '../widgets/common.dart';
import '../widgets/problems.dart';
import '../widgets/voice_field.dart';
import '../widgets/work_picker.dart';

/// Screen 5 · Ask for workers in 4 taps. Steps, limits and defaults come from
/// the settings table (workers 1–50, ₹50 steps, etc.).
class PostNeedScreen extends StatefulWidget {
  const PostNeedScreen({super.key});

  @override
  State<PostNeedScreen> createState() => _PostNeedScreenState();
}

class _PostNeedScreenState extends State<PostNeedScreen> {
  late String _work;
  late int _count;
  int _day = 1;
  late int _rate;
  bool _sent = false;
  bool _sending = false;
  final _title = TextEditingController();
  final _details = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _details.dispose();
    super.dispose();
  }

  Future<void> _pickMore() async {
    final id = await showWorkPicker(context, selected: _work);
    if (id != null && mounted) _set(() => _work = id);
  }

  @override
  void initState() {
    super.initState();
    final st = context.read<AppState>();
    _work = st.defaultPostWorkType();
    _count = st.settings.integer('workers_default');
    _rate = st.settings.integer('post_rate_default');
  }

  void _set(VoidCallback f) => setState(() {
        f();
        _sent = false;
      });

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final state = context.watch<AppState>();
    final s = state.settings;
    final lang = state.lang;
    // The first few kinds of work as tiles (setting), then "More work".
    // A kind chosen from the full list takes the last tile's place.
    final types = state.workTypes
        .where((w) => w.category == 'daily')
        .take(s.integer('post_need_work_types'))
        .toList();
    if (types.isNotEmpty && !types.any((w) => w.id == _work)) {
      final chosen = state.workType(_work);
      if (chosen != null) types[types.length - 1] = chosen;
    }
    final isOther = _work == WorkType.otherId;
    final ready = !isOther || _title.text.trim().isNotEmpty;
    final minW = s.integer('workers_min'), maxW = s.integer('workers_max');
    final step = s.integer('post_rate_step'), minRate = s.integer('post_rate_min');
    // Short phones (e.g. 360×640): make tiles a little smaller so all four
    // steps and the send button fit without scrolling.
    final compact = MediaQuery.sizeOf(context).height < 720;

    Widget chip(String label, bool on, VoidCallback onTap,
        {KmIcon? icon, double? height, double font = 18}) {
      return Expanded(
        child: KmBox(
          height: height ?? (compact ? 68 : 84),
          radius: 18,
          color: on ? KmColors.orange : KmColors.card,
          borderColor: on ? KmColors.orange : KmColors.border,
          borderWidth: on ? 3 : 2,
          onTap: onTap,
          semanticLabel: label,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            if (icon != null) Ico(icon, size: 30, color: on ? Colors.white : KmColors.text),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label,
                  style: km(font, weight: w8, color: on ? Colors.white : KmColors.text, height: 1.2)),
            ),
          ]),
        ),
      );
    }

    List<Widget> spaced(List<Widget> items) => [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            items[i],
          ]
        ];

    Widget squareBtn(String label, Widget child, Color bg, VoidCallback? onTap, double size) =>
        SizedBox(
          width: size,
          child: KmBox(
            height: size,
            radius: 18,
            color: bg,
            onTap: onTap,
            semanticLabel: label,
            child: Center(child: child),
          ),
        );

    return KmScreen(
      gap: compact ? 8 : 14,
      header: KmHeader(title: t.postNeedTitle, sub: t.postNeedSub, speak: t.speakPostNeed),
      children: [
        _step(t.stepWork, t.stepWorkSub, Row(children: spaced([
          for (final w in types)
            chip(w.shortName(lang), _work == w.id, () => _set(() => _work = w.id),
                icon: iconByName(w.icon)),
          chip(t.moreWork, false, _pickMore, icon: KmIcon.grid),
        ]))),
        if (isOther) ...[
          StepLabel(t.otherWhat, t.otherWhatSub),
          VoiceTextField(
            controller: _title,
            kind: VoiceKind.work,
            hint: t.otherWhatHint,
            maxLength: 60,
            onChanged: (_) => _set(() {}),
          ),
          StepLabel(t.otherDetails, t.otherDetailsSub),
          VoiceTextField(
            controller: _details,
            hint: t.otherDetailsHint,
            maxLength: 300,
            maxLines: 3,
            fontSize: 18,
            onChanged: (_) => _set(() {}),
          ),
        ],
        _step(t.stepHowMany, t.stepHowManySub, KmBox(
          borderColor: KmColors.border,
          radius: 22,
          padding: EdgeInsets.all(compact ? 6 : 10),
          child: Row(children: [
            squareBtn(t.fewer, const Ico(KmIcon.minus, size: 32, color: KmColors.text),
                KmColors.neutral, _count > minW ? () => _set(() => _count--) : null, compact ? 60 : 72),
            Expanded(
              child: Text('$_count',
                  textAlign: TextAlign.center, style: km(compact ? 50 : 60, weight: w8, height: 1)),
            ),
            squareBtn(t.more, const Ico(KmIcon.plus, size: 32, color: Colors.white),
                KmColors.orange, _count < maxW ? () => _set(() => _count++) : null, compact ? 60 : 72),
          ]),
        )),
        _step(t.stepWhen, t.stepWhenSub, Row(children: spaced([
          for (var d = 0; d < 3; d++)
            chip(t.dayWord(d), _day == d, () => _set(() => _day = d), height: compact ? 52 : 60, font: 22),
        ]))),
        _step(t.stepPay, t.stepPaySub, Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
              color: KmColors.orangeNote, borderRadius: BorderRadius.circular(22)),
          child: Row(children: [
            squareBtn('-₹$step', Text('−', style: km(28, weight: w8)), KmColors.card,
                _rate - step >= minRate ? () => _set(() => _rate -= step) : null, 56),
            Expanded(
              child: Text(t.money(_rate),
                  textAlign: TextAlign.center,
                  style: km(38, weight: w8, color: KmColors.orangeText)),
            ),
            squareBtn('+₹$step', Text('+', style: km(28, weight: w8)), KmColors.card,
                () => _set(() => _rate += step), 56),
          ]),
        )),
      ],
      bottom: [
        if (_sent)
          SuccessBanner(
            height: compact ? 72 : 84,
            title: t.sentTitle,
            sub: t.sentSub,
            onTap: () => context.push('/responses'),
          )
        else
          ...[
            if (!ready)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(t.otherNeedTitle,
                    textAlign: TextAlign.center, style: km(16, weight: w8, color: KmColors.orangeText)),
              ),
            BigButton(
              label: _sending ? t.sending : t.send,
              icon: KmIcon.send,
              busy: _sending,
              height: compact ? 72 : 84,
              onTap: _sending || !ready ? null : _send,
            ),
          ],
      ],
    );
  }

  Widget _step(String main, String sub, Widget body) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [StepLabel(main, sub), const SizedBox(height: 6), body],
      );

  Future<void> _send() async {
    setState(() => _sending = true);
    final st = context.read<AppState>();
    // The first job also marks the farm (from GPS, else the village); the
    // pin moves to the real spot when the farmer presses Start work.
    final reading = await readWithin(st.locator.read);
    if (!mounted) return;
    final id = await guard(
        context,
        () => st.repo.postJob(
            JobRequest(
              workTypeId: _work,
              workersNeeded: _count,
              dayOffset: _day,
              rate: _rate,
              workTitle: _work == WorkType.otherId ? _title.text.trim() : null,
              description: _details.text.trim().isEmpty ? null : _details.text.trim(),
            ),
            reading: reading));
    if (!mounted) return;
    if (id != null) {
      st.repo.focusJobId = id; // "who is coming" opens this job
      await st.rememberLastWorkType(_work);
    }
    if (!mounted) return;
    setState(() {
      _sending = false;
      _sent = id != null;
    });
  }
}
