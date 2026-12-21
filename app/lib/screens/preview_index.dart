import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../l10n/app_localizations.dart';
import '../widgets/common.dart';

/// Test-only menu that lists every screen so the owner can jump around the
/// web preview. Not shown in the real app.
class PreviewIndexScreen extends StatelessWidget {
  const PreviewIndexScreen({super.key});

  // number, title, route (null = later step / later phase)
  static const screens = <(int, String, String?)>[
    (1, 'Choose language · भाषा', '/language'),
    (2, 'Home · मुख्य', '/home'),
    (3, 'Pick work · कोणते काम', '/work-types'),
    (4, 'Job alert · नवीन काम', '/alert'),
    (5, 'Ask for workers · मजूर पाहिजेत', '/post'),
    (6, 'Who accepted · कोण येणार', null),
    (9, 'Cancel · रद्द करा', null),
    (10, 'No-show warning · लक्ष द्या', null),
    (18, 'Rate after work · रेटिंग', null),
    (19, 'Help & complaints · मदत', null),
    (20, 'Start code · कोड', null),
    (21, 'Check in · हजेरी लावा', null),
    (22, 'Group attendance · आजची हजेरी', null),
    (23, 'End of work · काम संपले', null),
  ];

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    return KmScreen(
      header: KmHeader(
          showBack: false, title: t.previewTitle, sub: t.previewSub, speak: t.previewTitle),
      gap: 10,
      children: [
        for (final (n, title, route) in screens)
          KmBox(
            height: 60,
            borderColor: KmColors.border,
            color: route == null ? KmColors.neutral : KmColors.card,
            onTap: route == null ? null : () => context.push(route),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(children: [
              SizedBox(
                width: 36,
                child: Text('$n', style: km(20, weight: w8, color: KmColors.green)),
              ),
              Expanded(child: Text(title, style: km(18, weight: w6))),
              Text(route == null ? 'next step' : 'open →',
                  style: km(14, color: KmColors.textSecondary)),
            ]),
          ),
      ],
    );
  }
}
