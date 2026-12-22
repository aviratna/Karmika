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

/// Screen 23 · End of work. The worker checks the times and amount and taps
/// Correct or Wrong. Correct (or no answer within `receipt_auto_accept_hours`)
/// sends an SMS receipt to both phones; Wrong opens a dispute.
class ReceiptScreen extends StatefulWidget {
  const ReceiptScreen({super.key});

  @override
  State<ReceiptScreen> createState() => _ReceiptScreenState();
}

enum _Step { pending, dispute, disputeSent, ok }

class _ReceiptScreenState extends State<ReceiptScreen> {
  WorkReceipt? _r;
  _Step _step = _Step.pending;
  String? _reason;

  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    final repo = context.read<AppState>().repo;
    guard(context, () => repo.myReceipt()).then((r) {
      if (!mounted) return;
      setState(() {
        _loaded = true;
        _r = r;
        // Already answered (or accepted automatically): go straight to rating.
        if (r != null && r.answer != ReceiptAnswer.pending) {
          _step = r.answer == ReceiptAnswer.wrong ? _Step.disputeSent : _Step.ok;
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final st = context.watch<AppState>();
    final s = st.settings;
    final r = _r;
    if (r == null) {
      if (!_loaded) return const LoadingScreen();
      return KmScreen(
        header: KmHeader(title: t.receiptTitle, sub: '', speak: t.receiptNotYet),
        children: [EmptyState(title: t.receiptNotYet, sub: t.receiptNotYetSub, icon: KmIcon.clock)],
      );
    }
    final wt = st.workType(r.workTypeId);
    final work = wt?.name(st.lang) ?? '';
    final hours = hoursMinutes(t, r.worked);
    final autoH = s.integer('receipt_auto_accept_hours');
    final place = '${st.villageName(r.place)} · ${t.farmWord}';

    Widget timeBox(String label, DateTime at, String proof, Color bg, Color fg) => Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: km(14, weight: w8, color: fg)),
              Text(clock(t, at), style: km(34, weight: w8, color: fg, height: 1.1)),
              Text(proof, style: km(13, weight: w6, color: KmColors.textSecondary)),
            ]),
          ),
        );
    Widget line(String a, Widget b) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(children: [Text(a, style: km(17)), const Spacer(), b]),
        );

    return KmScreen(
      gap: 14,
      header: KmHeader(
        showBack: false,
        titleSize: 28,
        title: t.receiptTitle,
        sub: t.receiptSub,
        speak: t.speakReceipt('${r.amount}', hours),
      ),
      children: [
        KmCard(
          radius: 22,
          child: Column(children: [
            Row(children: [
              Expanded(child: Text('${personName(t, r.workerName)} · $work', style: km(20, weight: w8))),
              Text(t.dayToday, style: km(15, color: KmColors.textSecondary)),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              timeBox(t.startWord, r.startAt, t.startProof, KmColors.greenLight, KmColors.greenText),
              const SizedBox(width: 10),
              timeBox(t.endWord, r.endAt, t.endProof, KmColors.orangeNote, KmColors.orangeText),
            ]),
            const SizedBox(height: 8),
            line(t.totalTime, Text(hours, style: km(17, weight: w8))),
            const Divider(color: KmColors.neutral, height: 1),
            line(t.placeWord, Text(place, style: km(17, weight: w8))),
            const Divider(color: KmColors.border, height: 1),
            line(t.toGet, Text(t.money(r.amount), style: km(34, weight: w8, color: KmColors.orangeText))),
          ]),
        ),
        ...switch (_step) {
          _Step.pending => [
              Center(child: StepLabel(t.isCorrect, t.isCorrectSub)),
            ],
          _Step.dispute => [
              StepLabel(t.whatWrong, t.whatWrongSub),
              Row(children: [
                for (final (id, label) in [('time', t.dTime), ('pay', t.dPay), ('work', t.dWork)]) ...[
                  if (id != 'time') const SizedBox(width: 10),
                  Expanded(
                    child: OptionTile(
                      main: label,
                      selected: _reason == id,
                      color: KmColors.red,
                      height: 56,
                      fontSize: 17,
                      onTap: () => setState(() => _reason = id),
                    ),
                  ),
                ],
              ]),
            ],
          _Step.disputeSent => [
              NoteBox(
                icon: KmIcon.alertCircle,
                main: t.disputeFiled,
                sub: t.disputeFiledSub,
                bg: KmColors.redLight,
                fg: KmColors.red,
              ),
            ],
          _Step.ok => [
              SuccessBanner(title: t.receiptSent, sub: t.receiptSentSub),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: KmColors.neutral, borderRadius: BorderRadius.circular(16)),
                child: Text(
                  t.smsText(work, r.place, clock(t, r.startAt), clock(t, r.endAt), t.money(r.amount), r.id),
                  style: km(15, height: 1.4),
                ),
              ),
            ],
        },
      ],
      bottom: switch (_step) {
        _Step.pending => [
            Row(children: [
              Expanded(
                flex: 3,
                child: BigButton(label: t.correct, icon: KmIcon.check, height: 76, fontSize: 26, onTap: _agree),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: BigButton(
                  label: t.wrong,
                  height: 76,
                  fontSize: 24,
                  color: KmColors.card,
                  textColor: KmColors.red,
                  borderColor: KmColors.red,
                  onTap: () => setState(() => _step = _Step.dispute),
                ),
              ),
            ]),
            TwoLine(t.autoAccept(t.digits(autoH)), t.autoAcceptSub('$autoH'),
                align: CrossAxisAlignment.center,
                style: km(15, color: KmColors.textSecondary),
                subStyle: km(15, color: KmColors.textSecondary)),
          ],
        _Step.dispute => [
            BigButton(
              label: t.sendComplaint,
              height: 68,
              fontSize: 24,
              color: KmColors.red,
              onTap: _reason == null ? null : _disagree,
            ),
            BigButton(
              label: t.goBack,
              height: 56,
              fontSize: 19,
              color: KmColors.neutral,
              textColor: KmColors.text,
              onTap: () => setState(() => _step = _Step.pending),
            ),
          ],
        _Step.disputeSent => [
            BigButton(
              label: t.callHelpCentre,
              icon: KmIcon.phone,
              height: 60,
              fontSize: 19,
              color: KmColors.black,
              onTap: () => callPhone(s.text('helpline_phone')),
            ),
          ],
        _Step.ok => [
            BigButton(
              label: t.giveRating,
              height: 68,
              fontSize: 24,
              onTap: () => context.push('/review?from=worker'),
            ),
          ],
      },
    );
  }

  Future<void> _answer(ReceiptAnswer a, _Step next) async {
    final repo = context.read<AppState>().repo;
    final ok = await guard(context, () async {
      await repo.answerReceipt(_r!.id, a, reason: a == ReceiptAnswer.wrong ? _reason : null);
      return true;
    });
    if (ok == true && mounted) setState(() => _step = next);
  }

  Future<void> _agree() => _answer(ReceiptAnswer.correct, _Step.ok);

  Future<void> _disagree() => _answer(ReceiptAnswer.wrong, _Step.disputeSent);
}
