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

/// Screen 18 · Rate after work. Both sides rate; ratings stay hidden until
/// both have rated (or the `rating_reveal_hours` setting passes).
class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key, required this.from});

  /// Who is giving the rating.
  final Side from;

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  Face? _face;
  final _tags = <String>{};
  bool _voice = false;
  bool _sent = false;

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final st = context.watch<AppState>();
    final farmer = widget.from == Side.farmer;
    final good = _face == Face.good;
    // Tag ids are stored; the words come from the translation files.
    final tags = farmer
        ? good
            ? [('on_time', t.tagFwGood1), ('good_work', t.tagFwGood2), ('hardworking', t.tagFwGood3), ('hire_again', t.tagFwGood4)]
            : [('late', t.tagFwBad1), ('half_done', t.tagFwBad2), ('left_early', t.tagFwBad3), ('bad_behaviour', t.tagFwBad4)]
        : good
            ? [('paid_on_time', t.tagWfGood1), ('good_behaviour', t.tagWfGood2), ('water_shade', t.tagWfGood3), ('as_promised', t.tagWfGood4)]
            : [('paid_late', t.tagWfBad1), ('paid_less', t.tagWfBad2), ('extra_work', t.tagWfBad3), ('bad_behaviour', t.tagWfBad4)];
    final tagColor = good ? KmColors.green : KmColors.red;
    final who = farmer ? personName(t, '1') : t.farmerName('[नाव]');
    final wt = st.workType('cotton');

    Widget face(Face f, KmIcon icon, String label, Color c) {
      final on = _face == f;
      return Expanded(
        child: Semantics(
          selected: on,
          child: KmBox(
            height: 104,
            color: on ? c : KmColors.card,
            borderColor: on ? c : KmColors.border,
            borderWidth: on ? 3 : 2,
            onTap: _sent ? null : () => setState(() {
              _face = f;
              _tags.clear();
            }),
            semanticLabel: label,
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Ico(icon, size: 48, color: on ? Colors.white : c),
              const SizedBox(height: 4),
              Text(label, style: km(20, weight: w8, color: on ? Colors.white : c)),
            ]),
          ),
        ),
      );
    }

    return KmScreen(
      gap: 12,
      header: KmHeader(showBack: false, titleSize: 28, title: t.reviewTitle, sub: t.reviewSub, speak: t.speakReview),
      children: [
        KmCard(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            InitialCircle(farmer ? t.digits(1) : (t.farmerName('').characters.first)),
            const SizedBox(width: 12),
            Expanded(
              child: TwoLine(
                t.rateWho(who),
                '${wt?.name(st.lang) ?? ''} · ${t.money(400)}',
                style: km(20, weight: w8, height: 1.2),
                subStyle: km(15, color: KmColors.textSecondary),
              ),
            ),
          ]),
        ),
        Row(children: [
          face(Face.good, KmIcon.faceGood, t.faceGood, KmColors.green),
          const SizedBox(width: 10),
          face(Face.ok, KmIcon.faceOk, t.faceOk, KmColors.orangeText),
          const SizedBox(width: 10),
          face(Face.bad, KmIcon.faceBad, t.faceBad, KmColors.red),
        ]),
        if (_face == null)
          Text(t.pickFace, textAlign: TextAlign.center, style: km(17, color: KmColors.textSecondary))
        else ...[
          StepLabel(good ? t.whatGood : t.whatBad, t.tapAllSub),
          TwoColumns(gap: 10, children: [
            for (final (id, label) in tags)
              OptionTile(
                main: label,
                selected: _tags.contains(id),
                color: tagColor,
                height: 52,
                fontSize: 17,
                onTap: () => setState(() => _tags.contains(id) ? _tags.remove(id) : _tags.add(id)),
              ),
          ]),
        ],
        VoiceButton(
          recorded: _voice,
          onTap: () => setState(() => _voice = !_voice),
          label: t.recordOptional,
          recordedLabel: t.recordedAgain,
        ),
        if (_face == Face.bad)
          TextLink(t.bigProblem, color: KmColors.red, onTap: () => context.push('/help')),
      ],
      bottom: [
        if (_sent)
          SuccessBanner(title: t.thanks, sub: t.thanksSub)
        else
          BigButton(
            label: t.send,
            height: 72,
            fontSize: 26,
            onTap: _face == null ? null : _send,
          ),
        TwoLine(t.ratingHiddenNote, t.ratingHiddenNoteSub,
            align: CrossAxisAlignment.center,
            style: km(14, color: KmColors.textSecondary, height: 1.3),
            subStyle: km(13, color: KmColors.textSecondary, height: 1.3)),
      ],
    );
  }

  Future<void> _send() async {
    await context.read<AppState>().repo.rate('demo-posted-job', widget.from, _face!, _tags);
    if (mounted) setState(() => _sent = true);
  }
}
