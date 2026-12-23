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
import '../widgets/problems.dart';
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

/// One person to rate.
typedef _Target = ({String jobId, String userId, String name, String workTypeId, String? workTitle, int rate});

class _ReviewScreenState extends State<ReviewScreen> {
  Face? _face;
  final _tags = <String>{};
  bool _voice = false;
  bool _sent = false;
  bool _loaded = false;

  /// Who is still to be rated: the farmer rates each worker who came, one
  /// after another; the worker rates the farmer.
  List<_Target> _queue = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = context.read<AppState>().repo;
    final farmer = widget.from == Side.farmer;
    final queue = await guard(context, () async {
      if (farmer) {
        // Workers with a receipt came and worked (receipts are made at "Work finished").
        final job = await repo.myCurrentJob();
        if (job == null) return <_Target>[];
        return [
          for (final r in await repo.responses(job.id))
            if (r.hasReceipt && !r.rated)
              (jobId: job.id, userId: r.workerId, name: r.name, workTypeId: job.workTypeId, workTitle: job.workTitle, rate: job.rate),
        ];
      }
      final w = await repo.myWork();
      if (w == null || w.receiptId == null || w.ratedFarmer) return <_Target>[];
      return [(jobId: w.jobId, userId: w.farmerId, name: w.farmerName, workTypeId: w.workTypeId, workTitle: w.workTitle, rate: w.rate)];
    });
    if (!mounted) return;
    setState(() {
      _loaded = true;
      _queue = queue ?? [];
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final st = context.watch<AppState>();
    final farmer = widget.from == Side.farmer;
    if (!_loaded) return const LoadingScreen();
    if (_queue.isEmpty && !_sent) {
      return KmScreen(
        header: KmHeader(title: t.reviewTitle, sub: t.reviewSub, speak: t.allRated),
        children: [EmptyState(title: t.allRated, sub: '', icon: KmIcon.checkCircle)],
        bottom: [
          BigButton(label: t.goBack, height: 60, fontSize: 20, onTap: () => context.go('/home')),
        ],
      );
    }
    final target = _queue.isEmpty ? null : _queue.first;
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
    final who = target == null ? '' : (farmer ? personName(t, target.name) : t.farmerName(target.name));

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
            button: true,
            selected: on,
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
            InitialCircle(target == null
                ? ''
                : int.tryParse(target.name) != null
                    ? t.digits(target.name) // sample data: worker "1" → "१"
                    : (farmer ? target.name : who).characters.first),
            const SizedBox(width: 12),
            Expanded(
              child: TwoLine(
                t.rateWho(who),
                '${st.workName(target?.workTypeId ?? '', target?.workTitle)} · ${t.money(target?.rate ?? 0)}',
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
          SuccessBanner(title: farmer ? t.allRated : t.thanks, sub: t.thanksSub)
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
    final target = _queue.first;
    final repo = context.read<AppState>().repo;
    final ok = await guard(context, () async {
      await repo.rate(target.jobId, target.userId, _face!, _tags);
      return true;
    });
    if (ok != true || !mounted) return;
    setState(() {
      _queue = _queue.sublist(1);
      _face = null;
      _tags.clear();
      _voice = false;
      _sent = _queue.isEmpty; // else the next worker is shown
    });
  }
}
