import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_state.dart';
import '../core/format.dart';
import '../core/icons.dart';
import '../core/start_code.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../l10n/app_localizations.dart';
import '../widgets/common.dart';
import '../widgets/parts.dart';

/// Screen 21 · The worker types the farmer's code. The phone checks the code
/// and the GPS distance itself, so this works with no internet; the check-in
/// is saved and sent later.
class CheckInScreen extends StatefulWidget {
  const CheckInScreen({super.key});

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen> {
  static const _jobId = 'demo-job-1';
  FarmFix? _fix;
  StartCode? _check;
  String _code = '';
  bool _wrong = false;
  int _wrongTries = 0;
  DateTime? _doneAt;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final st = context.read<AppState>();
    final s = st.settings;
    final fix = await st.repo.farmFix(_jobId);
    final secret = await st.repo.startCodeSecretFor(_jobId);
    if (!mounted) return;
    setState(() {
      _fix = fix;
      _check = StartCode(
        secret: secret,
        length: s.integer('start_code_length'),
        windowMinutes: s.integer('start_code_rotate_minutes'),
        graceWindows: s.integer('start_code_grace_windows'),
        maxNew: s.integer('start_code_max_new'),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final st = context.watch<AppState>();
    final s = st.settings;
    final fix = _fix;
    final check = _check;
    if (fix == null || check == null) return const Scaffold(backgroundColor: KmColors.page);
    final radius = s.integer('checkin_radius_m');
    final blockMock = s.flag('block_mock_location');
    final mockBlocked = fix.mocked && blockMock;
    final near = fix.distanceM <= radius;
    final canEnter = near && !mockBlocked && _doneAt == null && _wrongTries < s.integer('checkin_max_wrong_tries');
    final len = check.length;
    final compact = MediaQuery.sizeOf(context).height < 720;

    return KmScreen(
      gap: compact ? 10 : 14,
      header: KmHeader(title: t.checkInTitle, sub: t.checkInSub, speak: t.speakCheckIn),
      children: [
        _GpsCard(fix: fix, near: near, mockBlocked: mockBlocked, radius: radius),
        if (_doneAt != null)
          _DoneCard(at: _doneAt!)
        else ...[
          TwoLine(t.enterCode, t.enterCodeSub,
              align: CrossAxisAlignment.center,
              style: km(20, weight: w8, height: 1.2),
              subStyle: km(14, weight: w6, color: KmColors.textSecondary)),
          CodeBoxes(length: len, value: _code, error: _wrong, height: compact ? 60 : 72),
          if (_wrong)
            Semantics(
              liveRegion: true,
              child: Text(
                _wrongTries >= s.integer('checkin_max_wrong_tries')
                    ? t.tooManyTries
                    : [t.wrongCode, t.wrongCodeSub].where((x) => x.isNotEmpty).join(' · '),
                textAlign: TextAlign.center,
                style: km(16, weight: w8, color: KmColors.red),
              ),
            ),
        ],
      ],
      bottom: [
        if (_doneAt == null && canEnter)
          NumberPad(
            keyHeight: compact ? 52 : 64,
            onDigit: (d) => _press(d, check, len),
            onDelete: () => setState(() {
              if (_code.isNotEmpty) _code = _code.substring(0, _code.length - 1);
              _wrong = false;
            }),
          ),
      ],
    );
  }

  Future<void> _press(String d, StartCode check, int len) async {
    if (_code.length >= len) return;
    final next = _code + d;
    if (next.length < len) {
      setState(() {
        _code = next;
        _wrong = false;
      });
      return;
    }
    final now = DateTime.now();
    if (check.check(next, now)) {
      setState(() {
        _code = next;
        _doneAt = now;
      });
      await context.read<AppState>().repo.checkIn(_jobId, code: next, fix: _fix!);
    } else {
      setState(() {
        _code = '';
        _wrong = true;
        _wrongTries++;
      });
    }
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
  const _DoneCard({required this.at});
  final DateTime at;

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
          Text(t.checkedIn, style: km(32, weight: w8, color: KmColors.greenText)),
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
