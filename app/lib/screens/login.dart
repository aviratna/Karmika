import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_state.dart';
import '../core/icons.dart';
import '../core/theme.dart';
import '../data/repository.dart';
import '../l10n/app_localizations.dart';
import '../widgets/common.dart';
import '../widgets/problems.dart';
import '../widgets/parts.dart';

/// Login step 1 · Mobile number on a big number pad (no keyboard).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String _phone = '';

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final s = context.watch<AppState>().settings;
    final len = s.integer('phone_length');
    final ready = _phone.length == len && RegExp(r'^[6-9]').hasMatch(_phone);
    final compact = MediaQuery.sizeOf(context).height < 720;

    return KmScreen(
      gap: 14,
      header: KmHeader(
        showBack: false,
        title: t.loginTitle,
        sub: t.loginSub,
        speak: t.speakLogin,
      ),
      children: [
        Container(
          height: compact ? 64 : 76,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: KmColors.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: KmColors.green, width: 3),
          ),
          child: Row(children: [
            Text('+91', style: km(26, weight: w8, color: KmColors.textSecondary)),
            const SizedBox(width: 12),
            Expanded(
              child: FittedBox(
                alignment: Alignment.centerLeft,
                fit: BoxFit.scaleDown,
                child: Text(_grouped(_phone), style: km(32, weight: w8, height: 1)),
              ),
            ),
          ]),
        ),
      ],
      bottom: [
        NumberPad(
          keyHeight: compact ? 50 : 64,
          onDigit: (d) => setState(() {
            if (_phone.length < len) _phone += d;
          }),
          onDelete: () => setState(() {
            if (_phone.isNotEmpty) _phone = _phone.substring(0, _phone.length - 1);
          }),
        ),
        BigButton(
          label: t.sendCode,
          icon: KmIcon.send,
          height: compact ? 64 : 76,
          fontSize: 26,
          onTap: ready
              ? () async {
                  final repo = context.read<AppState>().repo;
                  final sent = await guard(context, () async {
                    await repo.sendOtp('+91$_phone');
                    return true;
                  });
                  if (sent == true && context.mounted) context.push('/otp?phone=$_phone');
                }
              : null,
        ),
      ],
    );
  }

  static String _grouped(String p) =>
      p.length <= 5 ? p : '${p.substring(0, 5)} ${p.substring(5)}';
}

/// Login step 2 · The code from the SMS.
class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key, required this.phone});
  final String phone;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  String _code = '';
  bool _wrong = false;
  int _wait = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startWait();
  }

  void _startWait() {
    _wait = context.read<AppState>().settings.integer('otp_resend_seconds');
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (tm) {
      if (!mounted) return;
      setState(() => _wait--);
      if (_wait <= 0) tm.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final st = context.watch<AppState>();
    final len = st.settings.integer('otp_length');
    final compact = MediaQuery.sizeOf(context).height < 720;

    return KmScreen(
      gap: 12,
      header: KmHeader(title: t.otpTitle, sub: t.otpSub('+91 ${widget.phone}'), speak: t.speakOtp),
      children: [
        CodeBoxes(length: len, value: _code, error: _wrong, height: compact ? 52 : 60),
        if (_wrong)
          Text(t.otpWrong, textAlign: TextAlign.center, style: km(16, weight: w8, color: KmColors.red)),
        if (st.repo is DemoRepository)
          Text(t.demoOtpHint, textAlign: TextAlign.center, style: km(14, color: KmColors.textSecondary)),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          TextLink(t.changeNumber, onTap: () => context.pop(), size: 16),
          _wait > 0
              ? Text(t.resendIn('$_wait'), style: km(15, color: KmColors.textSecondary))
              : TextLink(t.resend, size: 16, onTap: () async {
                  final sent = await guard(context, () async {
                    await st.repo.sendOtp('+91${widget.phone}');
                    return true;
                  });
                  if (sent == true && mounted) setState(_startWait);
                }),
        ]),
      ],
      bottom: [
        NumberPad(
          keyHeight: compact ? 50 : 64,
          onDigit: (d) => _press(d, len),
          onDelete: () => setState(() {
            if (_code.isNotEmpty) _code = _code.substring(0, _code.length - 1);
            _wrong = false;
          }),
        ),
      ],
    );
  }

  Future<void> _press(String d, int len) async {
    if (_code.length >= len) return;
    setState(() {
      _code += d;
      _wrong = false;
    });
    if (_code.length < len) return;
    final st = context.read<AppState>();
    final ok = await guard(context, () => st.verifyOtp('+91${widget.phone}', _code));
    if (!mounted || ok == null) {
      if (mounted) setState(() => _code = '');
      return;
    }
    if (ok) {
      context.go(st.signedUp ? '/home' : '/signup');
    } else {
      setState(() {
        _code = '';
        _wrong = true;
      });
    }
  }
}
