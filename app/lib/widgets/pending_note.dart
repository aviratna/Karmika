import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_state.dart';
import '../core/format.dart';
import '../core/icons.dart';
import '../core/theme.dart';
import '../l10n/app_localizations.dart';
import 'parts.dart';

/// Shown on the work-day screens while actions made without internet are
/// waiting to be sent (they go by themselves when the signal comes).
class PendingNote extends StatelessWidget {
  const PendingNote({super.key});

  @override
  Widget build(BuildContext context) {
    final n = context.watch<AppState>().pendingCount;
    if (n == 0) return const SizedBox.shrink();
    final t = L.of(context);
    return Semantics(
      liveRegion: true,
      child: NoteBox(
        icon: KmIcon.cloudOff,
        main: '${t.savedOnPhone} ${t.waitingToSend(t.digits(n))}',
        sub: [t.savedOnPhoneSub, t.waitingToSendSub('$n')].where((x) => x.isNotEmpty).join(' '),
        bg: KmColors.orangeNote,
        fg: KmColors.orangeText,
      ),
    );
  }
}
