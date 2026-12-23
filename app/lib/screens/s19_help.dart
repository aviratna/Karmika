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

/// Screen 19 · Help, complaints and ideas, with the 112 emergency button.
class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  ComplaintCategory? _cat;
  bool _voice = false;
  bool _sent = false;
  List<Complaint> _mine = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = context.read<AppState>().repo;
    final list = await guard(context, () => repo.myComplaints());
    if (mounted && list != null) setState(() => _mine = list);
  }

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final s = context.watch<AppState>().settings;
    final emergency = s.text('emergency_phone');
    final cats = [
      (ComplaintCategory.pay, t.cPay, t.cPaySub, KmColors.red),
      (ComplaintCategory.behave, t.cBehave, t.cBehaveSub, KmColors.red),
      (ComplaintCategory.app, t.cApp, t.cAppSub, KmColors.black),
      (ComplaintCategory.idea, t.cIdea, t.cIdeaSub, KmColors.green),
    ];

    return KmScreen(
      gap: 12,
      header: KmHeader(title: t.helpTitle, sub: t.helpSub, speak: t.speakHelp(emergency)),
      children: [
        KmBox(
          color: KmColors.red,
          radius: 16,
          onTap: () => callPhone(emergency),
          semanticLabel: t.danger(emergency),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(children: [
            const Ico(KmIcon.warning, size: 30, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: TwoLine(t.danger(emergency), t.dangerSub(emergency),
                  style: km(18, weight: w8, color: Colors.white, height: 1.2),
                  subStyle: km(13, color: Colors.white)),
            ),
          ]),
        ),
        StepLabel(t.whatHappened, t.whatHappenedSub),
        TwoColumns(children: [
          for (final (id, main, sub, color) in cats)
            OptionTile(
              main: main,
              sub: sub,
              color: color,
              height: 72,
              selected: _cat == id,
              onTap: () => setState(() {
                _cat = id;
                _sent = false;
              }),
            ),
        ]),
        VoiceButton(
          height: 76,
          recorded: _voice,
          onTap: () => setState(() {
            _voice = !_voice;
            _sent = false;
          }),
          label: t.speakWords,
          sub: t.speakWordsSub,
          recordedLabel: t.recordedTick,
          recordedSub: t.recordedTickSub,
        ),
        StepLabel(t.myComplaints, t.myComplaintsSub),
        if (_mine.isEmpty)
          Text(t.noComplaints, style: km(16, color: KmColors.textSecondary))
        else
          for (final c in _mine.take(3)) _ComplaintRow(c: c),
      ],
      bottom: [
        if (_sent)
          SuccessBanner(
            title: t.complaintReceived(t.digits(s.integer('complaint_callback_hours'))),
            sub: t.complaintReceivedSub(s.text('complaint_callback_hours')),
          )
        else
          BigButton(label: t.send, height: 68, fontSize: 24, onTap: _cat == null ? null : _send),
        BigButton(
          label: t.callHelpCentre,
          icon: KmIcon.phone,
          height: 56,
          fontSize: 19,
          color: KmColors.black,
          onTap: () => callPhone(s.text('helpline_phone')),
        ),
      ],
    );
  }

  Future<void> _send() async {
    final repo = context.read<AppState>().repo;
    final ok = await guard(context, () async {
      await repo.sendComplaint(_cat!);
      return true;
    });
    if (ok != true) return;
    await _load();
    if (mounted) {
      setState(() {
        _sent = true;
        _cat = null;
        _voice = false;
      });
    }
  }
}

class _ComplaintRow extends StatelessWidget {
  const _ComplaintRow({required this.c});
  final Complaint c;

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final title = switch (c.category) {
      ComplaintCategory.pay => t.cPay,
      ComplaintCategory.behave => t.cBehave,
      ComplaintCategory.app => t.cApp,
      ComplaintCategory.idea => t.cIdea,
    };
    final (label, fg, bg) = switch (c.status) {
      ComplaintStatus.received => (t.statusNew, KmColors.textSecondary, KmColors.neutral),
      ComplaintStatus.checking => (t.statusOpen, KmColors.orangeText, KmColors.orangeNote),
      ComplaintStatus.solved => (t.statusDone, KmColors.greenText, KmColors.greenLight),
    };
    final days = indiaNow().difference(c.createdAt).inDays;
    final when = t.daysAgo(t.digits(days));
    return KmCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      radius: 16,
      child: Row(children: [
        Expanded(
          child: TwoLine('$title · #${c.id}', [if (c.note.isNotEmpty) c.note, if (days > 0) when].join(' · '),
              style: km(17, weight: w8, height: 1.2), subStyle: km(14, color: KmColors.textSecondary)),
        ),
        TagChip(label, fg: fg, bg: bg),
      ]),
    );
  }
}
