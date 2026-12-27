import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_state.dart';
import '../core/format.dart';
import '../core/icons.dart';
import '../core/location.dart';
import '../core/start_code.dart';
import '../core/theme.dart';
import '../data/errors.dart';
import '../data/models.dart';
import '../data/settings.dart';
import '../l10n/app_localizations.dart';
import '../widgets/common.dart';
import '../widgets/problems.dart';
import '../widgets/parts.dart';
import '../widgets/pending_note.dart';
import '../core/india_time.dart';

/// Screen 21 · The worker types the farmer's code. The phone checks the code
/// and the GPS distance first; the server then checks everything again
/// (code, distance, fake GPS, time) and keeps a record of every try.
/// Without internet the check-in is kept on the phone, with the time it was
/// made, and sent by itself when the signal comes (step 7).
class CheckInScreen extends StatefulWidget {
  const CheckInScreen({super.key});

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen> {
  MyWork? _work;
  bool _loaded = false;
  GpsReading? _reading;
  bool _gpsTried = false;
  FarmFix? _fix;

  /// Null when the secret could not be fetched; the server then checks.
  StartCode? _check;
  String _code = '';
  bool _wrong = false;
  int _wrongTries = 0;
  bool _sending = false;
  DateTime? _doneAt;

  /// The server's answer when it refused the check-in (too far, too early...).
  String? _refused;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final st = context.read<AppState>();
    final work = await guard(context, () => st.repo.myWork());
    if (!mounted) return;
    setState(() {
      _loaded = true;
      _work = work;
      _doneAt = work?.checkedInAt;
      // A check-in kept on the phone that the server refused once sent.
      if (work != null && work.checkedInAt == null) _refused = st.repo.refusedCheckIn(work.jobId);
    });
    if (work == null || work.checkedInAt != null || work.finished) return;
    final s = st.settings;
    try {
      final secret = await st.repo.startCodeSecretFor(work.jobId);
      if (mounted) {
        setState(() => _check = StartCode(
              secret: secret,
              length: s.integer('start_code_length'),
              windowMinutes: s.integer('start_code_rotate_minutes'),
              graceWindows: s.integer('start_code_grace_windows'),
              maxNew: s.integer('start_code_max_new'),
            ));
      }
    } on KmError {
      // No secret: the server checks the code instead.
    }
    await _readGps();
  }

  Future<void> _readGps() async {
    final work = _work;
    if (work == null) return;
    setState(() => _gpsTried = false);
    final reading = await readWithin(context.read<AppState>().locator.read);
    if (!mounted) return;
    setState(() {
      _gpsTried = true;
      _reading = reading;
      _fix = reading?.against(work.pinLat, work.pinLng);
      _refused = null;
    });
  }

  Future<void> _reconfirm(MyWork work) async {
    final repo = context.read<AppState>().repo;
    final ok = await guard(context, () async {
      await repo.reconfirm(work.jobId);
      return true;
    });
    if (ok == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final st = context.watch<AppState>();
    final s = st.settings;
    final work = _work;
    if (work == null) {
      return _loaded ? NoWorkScreen(farmer: false, title: t.checkInTitle, sub: t.checkInSub) : const LoadingScreen();
    }
    final compact = MediaQuery.sizeOf(context).height < 720;
    final header = KmHeader(title: t.checkInTitle, sub: t.checkInSub, speak: t.speakCheckIn);

    if (work.needsReconfirm) {
      return KmScreen(
        header: header,
        children: [
          if (work.reconfirmReason == 'time')
            NoteBox(
                icon: KmIcon.clock,
                main: t.timeChanged(t.when(work.startsAt, work.startsAt.hour, work.startsAt.minute)),
                sub: t.timeChangedNote,
                bg: KmColors.orangeNote,
                fg: KmColors.orangeText)
          else
            NoteBox(
                icon: KmIcon.warning,
                main: t.rateLowered(t.money(work.rate)),
                sub: t.rateLoweredSub(t.money(work.rate)),
                bg: KmColors.orangeNote,
                fg: KmColors.orangeText),
        ],
        bottom: [
          BigButton(label: t.stillComing, icon: KmIcon.check, onTap: () => _reconfirm(work)),
          BigButton(
              label: t.cancelWork,
              height: 64,
              fontSize: 20,
              color: KmColors.card,
              textColor: KmColors.red,
              borderColor: KmColors.red,
              onTap: () async {
                await context.push('/cancel?side=worker');
                if (mounted) _load();
              }),
        ],
      );
    }

    final done = _doneAt;
    if (done != null) {
      final waiting = st.repo.waitingToSend(work.jobId);
      return KmScreen(header: header, children: [_DoneCard(at: done, savedOnPhone: waiting), const PendingNote()]);
    }

    final fix = _fix;
    if (fix == null) {
      if (!_gpsTried) {
        // Reading takes at most locationTimeout; then the code entry or
        // "location is off" shows. Try again restarts it.
        return KmScreen(
          header: header,
          children: [
            Semantics(
              liveRegion: true,
              child: Column(children: [
                const SizedBox(height: 24),
                const SizedBox(
                    width: 56, height: 56, child: CircularProgressIndicator(color: KmColors.green, strokeWidth: 5)),
                const SizedBox(height: 20),
                TwoLine(t.findingLocation, t.findingLocationSub,
                    style: km(24, weight: w8), subStyle: km(15, color: KmColors.textSecondary),
                    align: CrossAxisAlignment.center),
                const SizedBox(height: 8),
                TwoLine(t.findingLocationHelp, t.findingLocationHelpSub,
                    style: km(17, color: KmColors.textSecondary), subStyle: km(14, color: KmColors.textSecondary),
                    align: CrossAxisAlignment.center),
              ]),
            ),
          ],
          bottom: [
            BigButton(
                label: t.tryAgain,
                height: 64,
                fontSize: 22,
                color: KmColors.card,
                textColor: KmColors.green,
                borderColor: KmColors.green,
                onTap: _readGps),
          ],
        );
      }
      return KmScreen(
        header: header,
        children: [
          NoteBox(icon: KmIcon.pin, main: t.gpsOff, sub: t.gpsOffSub, bg: KmColors.redLight, fg: KmColors.red),
        ],
        bottom: [BigButton(label: t.tryAgain, height: 64, fontSize: 22, onTap: _readGps)],
      );
    }

    final radius = work.radiusM;
    final mockBlocked = fix.mocked && s.flag('block_mock_location');
    final weak = (_reading?.accuracyM ?? 0) > s.integer('checkin_max_accuracy_m');
    final near = fix.distanceM <= radius;
    final maxTries = s.integer('checkin_max_wrong_tries');
    final canEnter = near && !mockBlocked && !weak && _wrongTries < maxTries && !_sending;
    final len = _check?.length ?? s.integer('start_code_length');
    final refused = _refused == null ? null : _refusedWords(t, s, _refused!, fix, radius);

    return KmScreen(
      gap: compact ? 10 : 14,
      header: header,
      children: [
        if (weak && !mockBlocked)
          NoteBox(icon: KmIcon.pin, main: t.gpsWeak, sub: t.gpsWeakSub, bg: KmColors.redLight, fg: KmColors.red)
        else
          _GpsCard(fix: fix, near: near, mockBlocked: mockBlocked, radius: radius),
      const PendingNote(),
        if (refused != null)
          NoteBox(icon: KmIcon.warning, main: refused.$1, sub: refused.$2, bg: KmColors.redLight, fg: KmColors.red),
        TwoLine(t.enterCode, t.enterCodeSub,
            align: CrossAxisAlignment.center,
            style: km(20, weight: w8, height: 1.2),
            subStyle: km(14, weight: w6, color: KmColors.textSecondary)),
        CodeBoxes(length: len, value: _code, error: _wrong, height: compact ? 60 : 72),
        if (_wrong)
          Semantics(
            liveRegion: true,
            child: Text(
              _wrongTries >= maxTries
                  ? t.tooManyTries
                  : [t.wrongCode, t.wrongCodeSub].where((x) => x.isNotEmpty).join(' · '),
              textAlign: TextAlign.center,
              style: km(16, weight: w8, color: KmColors.red),
            ),
          ),
      ],
      bottom: [
        if (canEnter)
          NumberPad(
            keyHeight: compact ? 52 : 64,
            onDigit: (d) => _press(d, work, len),
            onDelete: () => setState(() {
              if (_code.isNotEmpty) _code = _code.substring(0, _code.length - 1);
              _wrong = false;
            }),
          )
        else if (!near || weak || mockBlocked)
          BigButton(label: t.tryAgain, height: 64, fontSize: 22, onTap: _readGps),
      ],
    );
  }

  /// Words for a check-in the server refused.
  (String, String) _refusedWords(L t, Settings s, String result, FarmFix fix, int radius) {
    final h = (s.integer('checkin_early_minutes') / 60).round();
    return switch (result) {
      'too_early' => (t.checkinTooEarly(t.digits(h)), t.checkinTooEarlySub('$h')),
      'too_late' || 'sync_too_late' => (t.checkinTooLate, t.checkinTooLateSub),
      'too_far' => (t.farFromFarm, t.farFromFarmSub(t.digits(radius), t.digits(fix.distanceM))),
      'fake_gps' => (t.mockGps, t.mockGpsSub),
      'weak_gps' => (t.gpsWeak, t.gpsWeakSub),
      'job_closed' || 'not_accepted' => (t.errJobClosed, t.errJobClosedSub),
      _ => (t.errGeneric, t.errGenericSub),
    };
  }

  Future<void> _press(String d, MyWork work, int len) async {
    if (_code.length >= len) return;
    final next = _code + d;
    setState(() {
      _code = next;
      _wrong = false;
      _refused = null;
    });
    if (next.length < len) return;
    final st = context.read<AppState>();
    final maxTries = st.settings.integer('checkin_max_wrong_tries');

    // Quick check on the phone first (no waiting for the network on a typo).
    final check = _check;
    if (check != null && !check.check(next, DateTime.now())) {
      setState(() {
        _code = '';
        _wrong = true;
        _wrongTries++;
      });
      return;
    }

    // A contractor says how many of the group came; they are paid for those.
    int? people;
    if (work.groupSize > 1) {
      final t = L.of(context);
      people = await askCount(context,
          title: t.howManyCame, sub: t.howManyCameSub, min: 1, max: work.groupSize, start: work.groupSize);
      if (!mounted) return;
      if (people == null) {
        setState(() => _code = '');
        return;
      }
    }

    setState(() => _sending = true);
    final r = await guard(context, () => st.repo.checkIn(work.jobId, code: next, reading: _reading!, people: people));
    if (!mounted) return;
    setState(() {
      _sending = false;
      if (r == null) {
        _code = ''; // network problem: shown at the bottom; type again
      } else if (r.ok) {
        _doneAt = indiaNow();
      } else if (r.result == 'wrong_code' || r.result == 'locked') {
        _code = '';
        _wrong = true;
        _wrongTries = r.result == 'locked' ? maxTries : maxTries - (r.triesLeft ?? (maxTries - _wrongTries - 1));
      } else {
        _code = '';
        _refused = r.result;
      }
    });
  }
}

class _GpsCard extends StatelessWidget {
  const _GpsCard({required this.fix, required this.near, required this.mockBlocked, required this.radius});
  final FarmFix fix;
  final bool near;
  final bool mockBlocked;
  final int radius;

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final ok = near && !mockBlocked;
    final fg = ok ? KmColors.greenText : KmColors.red;
    final String main;
    final String line2;
    final String sub;
    if (mockBlocked) {
      main = t.mockGps;
      line2 = '';
      sub = t.mockGpsSub;
    } else if (near) {
      main = t.nearFarm;
      line2 = t.nearFarmDist(t.digits(fix.distanceM));
      sub = t.nearFarmSub;
    } else {
      main = t.farFromFarm;
      line2 = t.farFromFarmSub(t.digits(radius), t.digits(fix.distanceM));
      sub = '';
    }
    return KmCard(
      padding: const EdgeInsets.all(12),
      child: Row(children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: ok ? KmColors.greenLight : KmColors.redLight,
            shape: BoxShape.circle,
            border: Border.all(color: fg, width: 2),
          ),
          child: Stack(children: [
            const Positioned(left: 24, top: 18, child: _Dot(color: KmColors.orange)),
            Positioned(
                left: ok ? 38 : 48,
                top: ok ? 36 : 44,
                child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(color: KmColors.blue, borderRadius: BorderRadius.circular(3)))),
          ]),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(main, style: km(19, weight: w8, color: fg, height: 1.2)),
            if (line2.isNotEmpty) Text(line2, style: km(15, weight: w6)),
            if (sub.isNotEmpty) Text(sub, style: km(13, color: KmColors.textSecondary)),
          ]),
        ),
      ]),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});
  final Color color;
  @override
  Widget build(BuildContext context) =>
      Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle));
}

class _DoneCard extends StatelessWidget {
  const _DoneCard({required this.at, this.savedOnPhone = false});
  final DateTime at;

  /// No internet yet: kept on the phone, the server has not seen it.
  final bool savedOnPhone;

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: KmColors.greenLight,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: KmColors.green, width: 3),
        ),
        child: Column(children: [
          const Ico(KmIcon.checkCircle, size: 64, color: KmColors.green),
          const SizedBox(height: 8),
          Text(savedOnPhone ? t.checkInSaved : t.checkedIn,
              textAlign: TextAlign.center, style: km(savedOnPhone ? 26 : 32, weight: w8, color: KmColors.greenText)),
          if (savedOnPhone && t.checkInSavedSub.isNotEmpty)
            Text(t.checkInSavedSub, style: km(14, color: KmColors.greenText)),
          Text(dayTime(t, at), style: km(26, weight: w8, color: KmColors.greenText)),
          const SizedBox(height: 6),
          Text('GPS ✓ ${t.tagCode} ✓ · ${t.checkedInSub}',
              textAlign: TextAlign.center, style: km(15, color: KmColors.greenText)),
          const SizedBox(height: 10),
          Text(t.farmerWillEnd, textAlign: TextAlign.center, style: km(16, weight: w6)),
        ]),
      ),
    );
  }
}
