import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_state.dart';
import '../core/icons.dart';
import '../core/id_checks.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../l10n/app_localizations.dart';
import '../widgets/common.dart';
import '../widgets/problems.dart';
import '../widgets/village_picker.dart';
import '../widgets/parts.dart';

/// Sign-up after the first login: name, village and plain-language consent.
/// With [edit]: change name and village later (from the profile, or when
/// the saved village is no longer in the list); no consent asked again.
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key, this.edit = false});
  final bool edit;

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _name = TextEditingController();
  VillageChoice _village = (id: null, typed: null);
  bool _consent = false;

  @override
  void initState() {
    super.initState();
    final p = context.read<AppState>().profile;
    _name.text = p?.name ?? '';
    _village = (id: p?.villageId, typed: p?.villageOther);
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final hasVillage = _village.id != null || (_village.typed ?? '').trim().isNotEmpty;
    final edit = widget.edit;
    final ready = _name.text.trim().isNotEmpty && hasVillage && (_consent || edit);
    final gone = context.watch<AppState>().profile?.villageGone ?? false;

    return KmScreen(
      gap: 12,
      header: KmHeader(
        showBack: edit && !gone,
        title: edit ? t.editProfileTitle : t.signupTitle,
        sub: edit ? t.editProfileTitleSub : t.signupSub,
        speak: edit ? t.editProfileTitle : t.speakSignup,
      ),
      children: [
        if (gone)
          NoteBox(icon: KmIcon.warning, main: t.villageGoneNote, sub: '',
              bg: KmColors.orangeNote, fg: KmColors.orangeText),
        StepLabel(t.yourName, t.yourNameSub),
        TextField(
          controller: _name,
          textCapitalization: TextCapitalization.words,
          style: km(24, weight: w8),
          decoration: InputDecoration(
            hintText: t.nameHint,
            hintStyle: km(16, color: KmColors.textSecondary),
            filled: true,
            fillColor: KmColors.card,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(color: KmColors.border, width: 2),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(color: KmColors.green, width: 3),
            ),
          ),
        ),
        StepLabel(t.yourVillage, t.yourVillageSub),
        VillagePicker(value: _village, onChanged: (v) => setState(() => _village = v)),
        if (!edit)
        Semantics(
          checked: _consent,
          child: KmBox(
            color: KmColors.tealLight,
            radius: 16,
            onTap: () => setState(() => _consent = !_consent),
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CheckSquare(on: _consent),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.consentMain,
                        style: km(
                          17,
                          weight: w8,
                          color: KmColors.teal,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      TwoLine(
                        t.consentMore,
                        t.consentMoreSub,
                        style: km(15, color: KmColors.text, height: 1.3),
                        subStyle: km(
                          14,
                          color: KmColors.textSecondary,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
      bottom: [
        BigButton(
          label: edit ? t.saveBtn : t.continueBtn,
          icon: edit ? KmIcon.check : KmIcon.chevronRight,
          height: 72,
          fontSize: 26,
          onTap: ready ? _save : null,
        ),
      ],
    );
  }

  /// Wording version of the consent text, kept with the person's "yes".
  static const consentVersion = 'signup-2026-12';

  Future<void> _save() async {
    final st = context.read<AppState>();
    final old = st.profile ?? UserProfile(phone: '');
    final p = UserProfile(
        phone: old.phone,
        name: _name.text.trim(),
        villageId: _village.id,
        villageOther: _village.id == null ? _village.typed?.trim() : null,
        eShramUan: old.eShramUan);
    final ok = await guard(context, () async {
      await st.saveProfile(p);
      if (widget.edit) return true;
      await st.repo.recordConsent('core', consentVersion);
      await st.repo.recordConsent('location', consentVersion);
      return true;
    });
    if (ok != true || !mounted) return;
    if (widget.edit && context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }
}

class _CheckSquare extends StatelessWidget {
  const _CheckSquare({required this.on});
  final bool on;

  @override
  Widget build(BuildContext context) => Container(
    width: 36,
    height: 36,
    decoration: BoxDecoration(
      color: on ? KmColors.teal : KmColors.card,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: KmColors.teal, width: 3),
    ),
    child: on
        ? const Center(child: Ico(KmIcon.check, size: 22, color: Colors.white))
        : null,
  );
}

/// Profile and settings: language, work types, e-Shram UAN, help, log out,
/// delete account.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final st = context.watch<AppState>();
    final p = st.profile;
    final uan = p?.eShramUan;

    Widget row(
      KmIcon icon,
      String main,
      String value,
      VoidCallback onTap, {
      Color color = KmColors.text,
    }) => KmBox(
      // Grows for long values (many work types, Help's sentence) on
      // narrow phones instead of cutting them.
      minHeight: 68,
      borderColor: KmColors.border,
      onTap: onTap,
      semanticLabel: value.isEmpty ? main : '$main, $value',
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        children: [
          Ico(
            icon,
            size: 26,
            color: color == KmColors.text ? KmColors.green : color,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TwoLine(
              main,
              value,
              style: km(19, weight: w8, color: color, height: 1.2),
              subStyle: km(15, color: KmColors.textSecondary),
            ),
          ),
          Ico(KmIcon.chevronRight, size: 24, color: color),
        ],
      ),
    );

    return KmScreen(
      gap: 12,
      header: KmHeader(
        title: t.profileTitle,
        sub: t.profileSub,
        speak: t.speakProfile,
      ),
      children: [
        if (p != null)
          KmCard(
            child: Row(
              children: [
                InitialCircle(
                  p.name.isNotEmpty ? p.name.characters.first : '?',
                  size: 60,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: TwoLine(
                    p.name,
                    [
                      p.villageId != null ? st.villageName(p.villageId) : (p.villageOther ?? ''),
                      p.phone,
                    ].where((x) => x.isNotEmpty).join(' · '),
                    style: km(22, weight: w8),
                    subStyle: km(15, color: KmColors.textSecondary),
                  ),
                ),
              ],
            ),
          ),
        row(KmIcon.person, t.editProfileRow, '', () => context.push('/signup?edit=1')),
        StepLabel(t.languageLabel, ''),
        Row(
          children: [
            for (final (code, label) in [
              ('mr', t.langMarathi),
              ('hi', t.langHindi),
              ('en', t.langEnglish),
            ]) ...[
              if (code != 'mr') const SizedBox(width: 10),
              Expanded(
                child: OptionTile(
                  main: label,
                  selected: st.lang == code,
                  color: KmColors.green,
                  height: 56,
                  onTap: () => st.setLanguage(code),
                ),
              ),
            ],
          ],
        ),
        row(
          KmIcon.briefcase,
          t.myWorkTypes,
          st.alertWorkTypes
              .map((id) => st.workType(id)?.name(st.lang) ?? '')
              .where((x) => x.isNotEmpty)
              .join(', '),
          () => context.push('/work-types'),
        ),
        row(
          KmIcon.shieldCheck,
          t.eshramTitle,
          uan == null ? t.notAdded : _groupUan(uan),
          () => context.push('/eshram'),
        ),
        row(KmIcon.phone, t.helpTitle, t.helpSub, () => context.push('/help')),
        row(KmIcon.logout, t.logout, '', () async {
          if (!await _confirmLogout(context) || !context.mounted) return;
          try {
            await st.logout();
          } catch (_) {
            // No signal: this phone is cleared anyway; go to login.
          }
          if (context.mounted) context.go('/login');
        }),
        row(
          KmIcon.xCircle,
          t.deleteAccount,
          t.deleteAccountSub,
          () => _confirmDelete(context),
          color: KmColors.red,
        ),
      ],
    );
  }

  Future<bool> _confirmLogout(BuildContext context) async {
    final t = L.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: KmColors.page,
        title: TwoLine(t.logoutConfirm, t.logoutConfirmSub,
            style: km(22, weight: w8), subStyle: km(14, color: KmColors.textSecondary)),
        content: Text(t.logoutConfirmBody, style: km(18)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(t.goBack, style: km(18, weight: w8)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: KmColors.green, minimumSize: const Size(120, 52)),
            onPressed: () => Navigator.pop(c, true),
            child: Text(t.logoutYes, style: km(18, weight: w8, color: Colors.white)),
          ),
        ],
      ),
    );
    return yes == true;
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final t = L.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: KmColors.page,
        title: Text(t.deleteAccount, style: km(22, weight: w8)),
        content: Text(t.deleteConfirm, style: km(18)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(t.goBack, style: km(18, weight: w8)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: KmColors.red,
              minimumSize: const Size(120, 52),
            ),
            onPressed: () => Navigator.pop(c, true),
            child: Text(
              t.deleteYes,
              style: km(18, weight: w8, color: Colors.white),
            ),
          ),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;
    final st = context.read<AppState>();
    final ok = await guard(context, () async {
      await st.deleteAccount();
      return true;
    });
    if (ok != true || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      topSnack(context, content: Text(t.accountDeleted, style: km(17, color: Colors.white))),
    );
    context.go('/login');
  }
}

String _groupUan(String u) => u.length == 12
    ? '${u.substring(0, 4)} ${u.substring(4, 8)} ${u.substring(8)}'
    : u;

/// Optional e-Shram UAN (12 digits). Warns if the number looks like Aadhaar,
/// because Aadhaar numbers must never be stored.
class EShramScreen extends StatefulWidget {
  const EShramScreen({super.key});

  @override
  State<EShramScreen> createState() => _EShramScreenState();
}

class _EShramScreenState extends State<EShramScreen> {
  String _uan = '';
  bool _aadhaarWarning = false;

  @override
  void initState() {
    super.initState();
    _uan = context.read<AppState>().profile?.eShramUan ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final st = context.watch<AppState>();
    final has = st.profile?.eShramUan != null;
    final full = isTwelveDigits(_uan);
    final compact = MediaQuery.sizeOf(context).height < 720;

    return KmScreen(
      gap: 12,
      header: KmHeader(
        title: t.eshramScreenTitle,
        sub: t.eshramSub,
        speak: t.speakEshram,
      ),
      children: [
        NoteBox(
          icon: KmIcon.warning,
          main: t.eshramNotAadhaar,
          sub: t.eshramNotAadhaarSub,
          bg: KmColors.redLight,
          fg: KmColors.red,
        ),
        Container(
          height: compact ? 60 : 72,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: KmColors.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: _aadhaarWarning ? KmColors.red : KmColors.teal,
              width: 3,
            ),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              _uan.isEmpty
                  ? '____ ____ ____'
                  : _groupUan(_uan.padRight(12, '_')),
              style: km(
                32,
                weight: w8,
                color: _uan.isEmpty ? KmColors.border : KmColors.text,
              ),
            ),
          ),
        ),
        if (_aadhaarWarning)
          NoteBox(
            icon: KmIcon.alertCircle,
            main: t.eshramLooksAadhaar,
            sub: t.eshramLooksAadhaarSub,
            bg: KmColors.orangeNote,
            fg: KmColors.orangeText,
          )
        else
          Text(
            _uan.isNotEmpty && !full ? t.eshram12 : t.eshramWhy,
            textAlign: TextAlign.center,
            style: km(15, color: KmColors.textSecondary),
          ),
      ],
      bottom: [
        if (!_aadhaarWarning)
          NumberPad(
            keyHeight: compact ? 46 : 60,
            onDigit: (d) => setState(() {
              if (_uan.length < 12) _uan += d;
            }),
            onDelete: () => setState(() {
              if (_uan.isNotEmpty) _uan = _uan.substring(0, _uan.length - 1);
            }),
          ),
        if (_aadhaarWarning) ...[
          BigButton(
            label: t.changeBtn,
            height: 64,
            fontSize: 22,
            onTap: () => setState(() {
              _aadhaarWarning = false;
              _uan = '';
            }),
          ),
          BigButton(
            label: t.eshramConfirm,
            height: 60,
            fontSize: 18,
            color: KmColors.card,
            textColor: KmColors.teal,
            borderColor: KmColors.teal,
            onTap: () => _store(),
          ),
        ] else
          Row(
            children: [
              if (has) ...[
                Expanded(
                  child: BigButton(
                    label: t.removeBtn,
                    height: 64,
                    fontSize: 22,
                    color: KmColors.card,
                    textColor: KmColors.red,
                    borderColor: KmColors.red,
                    onTap: () => _store(remove: true),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                flex: 2,
                child: BigButton(
                  label: t.saveBtn,
                  height: 64,
                  fontSize: 24,
                  color: KmColors.teal,
                  onTap: full ? _save : null,
                ),
              ),
            ],
          ),
      ],
    );
  }

  void _save() {
    if (looksLikeAadhaar(_uan)) {
      setState(() => _aadhaarWarning = true);
      return;
    }
    _store();
  }

  Future<void> _store({bool remove = false}) async {
    final st = context.read<AppState>();
    final t = L.of(context);
    final old = st.profile;
    if (old == null) return;
    final p = UserProfile(
        phone: old.phone,
        name: old.name,
        villageId: old.villageId,
        villageOther: old.villageOther,
        eShramUan: remove ? null : _uan);
    final ok = await guard(context, () async {
      await st.saveProfile(p);
      return true;
    });
    if (ok != true || !mounted) return;
    if (!remove) {
      ScaffoldMessenger.of(context).showSnackBar(
        topSnack(context,
          backgroundColor: KmColors.teal,
          content: Text(
            t.eshramSaved,
            style: km(17, weight: w8, color: Colors.white),
          ),
        ),
      );
    }
    context.pop();
  }
}
