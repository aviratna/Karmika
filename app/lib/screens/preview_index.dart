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
  static const screens = <(String, String, String?)>[
    ('1', 'Choose language · भाषा', '/language'),
    ('—', 'Login: mobile number · लॉगिन', '/login'),
    ('—', 'Sign-up: name, village, consent', '/signup'),
    ('2', 'Home · मुख्य', '/home'),
    ('—', 'My profile · माझी माहिती', '/profile'),
    ('—', 'e-Shram UAN · ई-श्रम नंबर', '/eshram'),
    ('3', 'Pick work · कोणते काम', '/work-types'),
    ('4', 'Job alert · नवीन काम', '/alert'),
    ('5', 'Ask for workers · मजूर पाहिजेत', '/post'),
    ('6', 'Who accepted · कोण येणार', '/responses'),
    ('9', 'Cancel (worker) · रद्द करा', '/cancel?side=worker'),
    ('9', 'Cancel (farmer) · रद्द करा', '/cancel?side=farmer'),
    ('10', 'No-show warning · लक्ष द्या', '/no-show'),
    ('10', 'Blocked · खाते बंद', '/no-show?preview=blocked'),
    ('18', 'Rate (farmer rates worker)', '/review?from=farmer'),
    ('18', 'Rate (worker rates farmer)', '/review?from=worker'),
    ('19', 'Help & complaints · मदत', '/help'),
    ('20', 'Start code · कोड', '/start-code'),
    ('21', 'Check in · हजेरी लावा', '/check-in'),
    ('22', 'Group attendance · आजची हजेरी', '/attendance'),
    ('23', 'End of work · काम संपले', '/receipt'),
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
                child: Text(n, style: km(20, weight: w8, color: KmColors.green)),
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
