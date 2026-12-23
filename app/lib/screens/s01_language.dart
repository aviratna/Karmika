import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_state.dart';
import '../core/icons.dart';
import '../core/theme.dart';
import '../l10n/app_localizations.dart';
import '../widgets/common.dart';

/// Screen 1 · Choose language.
class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final state = context.watch<AppState>();
    final current = state.lang;

    Widget langButton(String code, String label) {
      final on = code == current;
      return KmBox(
        height: 80,
        color: on ? KmColors.green : KmColors.card,
        borderColor: on ? null : KmColors.green,
        borderWidth: 3,
        selected: on,
        semanticLabel: label,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        onTap: () async {
          await state.setLanguage(code);
          if (context.mounted) context.go(state.startRoute);
        },
        child: Row(children: [
          Expanded(
            child: Text(label,
                style: km(32, weight: w8, color: on ? Colors.white : KmColors.green)),
          ),
          Ico(KmIcon.chevronRight, size: 30, color: on ? Colors.white : KmColors.green),
        ]),
      );
    }

    return KmScreen(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
      gap: 24,
      children: [
        Column(children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
                color: KmColors.green, borderRadius: BorderRadius.circular(28)),
            alignment: Alignment.center,
            child: const Ico(KmIcon.sprout, size: 56, color: Colors.white),
          ),
          const SizedBox(height: 16),
          Text(t.appName, style: km(44, weight: w8, color: KmColors.green, height: 1.1)),
          const SizedBox(height: 4),
          Text(t.appNameSub, style: km(18, color: KmColors.textSecondary)),
        ]),
        KmBox(
          padding: const EdgeInsets.fromLTRB(18, 14, 14, 14),
          borderColor: KmColors.border,
          child: Row(children: [
            Expanded(
              child: TwoLine(t.chooseLanguage, t.chooseLanguageSub,
                  style: km(24, weight: w6, height: 1.2),
                  subStyle: km(16, color: KmColors.textSecondary)),
            ),
            SpeakerButton(text: t.speakLanguage, size: 56),
          ]),
        ),
        langButton('mr', t.langMarathi),
        langButton('hi', t.langHindi),
        langButton('en', t.langEnglish),
        const SizedBox(height: 8),
        TwoLine(t.chooseOnce, t.chooseOnceSub,
            align: CrossAxisAlignment.center,
            style: km(17, color: KmColors.textSecondary, height: 1.4),
            subStyle: km(17, color: KmColors.textSecondary, height: 1.4)),
      ],
    );
  }
}
