import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_state.dart';
import '../core/icons.dart';
import '../core/theme.dart';
import '../l10n/app_localizations.dart';
import '../widgets/common.dart';
import '../widgets/parts.dart';
import '../widgets/today_card.dart';

/// Screen 2 · Home: "I need work" / "I need workers", then "My work" /
/// "Work I gave". The vehicle and driver buttons come back when vehicles
/// are switched on (setting feature_vehicles, Phase 2).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  /// "Your next work" card; null while loading or when there is none.
  TodayWork? _today;

  @override
  void initState() {
    super.initState();
    _loadToday();
  }

  Future<void> _loadToday() async {
    final today = await TodayWork.load(context.read<AppState>());
    if (mounted) setState(() => _today = today);
  }

  /// Opens a screen; the card reloads when the person comes back.
  Future<void> _open(String route) async {
    await context.push(route);
    _loadToday();
  }

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final s = context.watch<AppState>().settings;

    // One big button per tab: about a third of the screen, so the tabs,
    // the next-work card and help still fit; home scrolls on small phones.
    final hugeHeight = (MediaQuery.sizeOf(context).height * 0.34).clamp(170.0, 300.0);
    Widget huge(String label, String sub, KmIcon icon, Color bg, Color subColor,
        VoidCallback onTap) {
      return SizedBox(
        height: hugeHeight,
        child: KmBox(
          color: bg,
          radius: 28,
          onTap: onTap,
          semanticLabel: label,
          padding: const EdgeInsets.all(16),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: Ico(icon, size: 52, color: Colors.white),
                ),
                const SizedBox(height: 10),
                TwoLine(label, sub,
                    align: CrossAxisAlignment.center,
                    gap: 8,
                    style: km(36, weight: w8, color: Colors.white, height: 1.1),
                    subStyle: km(18, color: subColor)),
              ]),
            ),
          ),
        ),
      );
    }

    Widget small(String label, String sub, KmIcon icon,
        {required Color bg, required Color fg, Color? subColor, Color? border,
        required VoidCallback onTap}) {
      return Expanded(
        child: KmBox(
          height: 72,
          color: bg,
          borderColor: border,
          borderWidth: 3,
          onTap: onTap,
          semanticLabel: label,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Ico(icon, size: 26, color: fg),
            const SizedBox(width: 8),
            Flexible(
              child: TwoLine(label, sub,
                  style: km(20, weight: w8, color: fg, height: 1.1),
                  subStyle: km(13, color: subColor ?? fg, height: 1.1)),
            ),
          ]),
        ),
      );
    }

    final vehiclesOn = s.flag('feature_vehicles');
    final mapOn = s.flag('feature_map');
    // Screen 8: next to "My work" / "My posts", while the map is switched on.
    List<Widget> mapButton(Color fg) => [
          if (mapOn) ...[
            const SizedBox(width: 12),
            small(t.homeMap, t.homeMapSub, KmIcon.pin,
                bg: KmColors.card, fg: fg, subColor: KmColors.textSecondary,
                border: fg, onTap: () => _open('/map')),
          ],
        ];
    final st = context.watch<AppState>();
    // The Driver tab only while vehicles are on (else back to Worker).
    final role = st.homeRole == HomeRole.driver && !vehiclesOn ? HomeRole.worker : st.homeRole;
    final speak = '${t.speakHomeTabs} ${switch (role) {
      HomeRole.worker => t.speakHomeWorker,
      HomeRole.employer => t.speakHomeEmployer,
      HomeRole.contractor => t.speakHomeContractor,
      HomeRole.driver => t.speakHomeDriver,
    }}';
    void findWork() => _open(st.workTypesAsked ? '/alert' : '/work-types?first=1');
    return KmScreen(
      gap: 14,
      header: KmHeader(
        showBack: false,
        titleSize: 30,
        title: t.homeHello,
        sub: t.homeHelloSub,
        speak: speak,
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          ProfileButton(onTap: () => context.push('/profile')),
          const SizedBox(width: 10),
          SpeakerButton(text: speak, size: 56),
        ]),
      ),
      children: [
        // Worker, employer or contractor: home shows only that side.
        SegTabs(
          labels: [t.roleWorker, t.roleEmployer, t.roleContractor, if (vehiclesOn) t.roleDriver],
          index: role.index,
          height: 56,
          onChanged: (i) => st.setHomeRole(HomeRole.values[i]),
        ),
        if (_today != null && !_today!.isEmpty) TodayCard(today: _today!, onReturn: _loadToday),
        ...switch (role) {
          HomeRole.worker => [
              huge(t.needWork, t.needWorkSub, KmIcon.briefcase, KmColors.green, KmColors.greenLight, findWork),
              Row(children: [
                small(t.homeMyWork, t.homeMyWorkSub, KmIcon.briefcase,
                    bg: KmColors.card, fg: KmColors.green, subColor: KmColors.textSecondary,
                    border: KmColors.green, onTap: () => _open('/my-work')),
                ...mapButton(KmColors.green),
              ]),
            ],
          HomeRole.employer => [
              huge(t.needWorkers, t.needWorkersSub, KmIcon.users, KmColors.orange, const Color(0xFFFFF1E0), () {
                st.repo.focusJobId = null;
                _open('/post');
              }),
              Row(children: [
                small(t.homeMyPosts, t.homeMyPostsSub, KmIcon.users,
                    bg: KmColors.card, fg: KmColors.orange, subColor: KmColors.textSecondary,
                    border: KmColors.orange, onTap: () => _open('/my-posts')),
                ...mapButton(KmColors.orange),
              ]),
              // Screen 11: a vehicle for the workers of the current job.
              if (vehiclesOn)
                Row(children: [
                  small(t.bookVehicle, t.bookVehicleSub, KmIcon.pickup,
                      bg: KmColors.purple, fg: Colors.white, subColor: KmColors.purpleLight,
                      onTap: () => _open('/book-ride')),
                ]),
            ],
          HomeRole.driver => [
              huge(t.driverHuge, t.driverHugeSub, KmIcon.steering, KmColors.purple, KmColors.purpleLight,
                  () => _open('/driver')),
              Row(children: [
                small(t.homeMap, t.homeMapSub, KmIcon.pin,
                    bg: KmColors.card, fg: KmColors.purpleDark, subColor: KmColors.textSecondary,
                    border: KmColors.purple, onTap: () => _open('/map')),
              ]),
            ],
          HomeRole.contractor => [
              huge(t.groupWork, t.groupWorkSub, KmIcon.users, KmColors.green, KmColors.greenLight, findWork),
              Row(children: [
                small(t.groupMyWork, t.groupMyWorkSub, KmIcon.briefcase,
                    bg: KmColors.card, fg: KmColors.green, subColor: KmColors.textSecondary,
                    border: KmColors.green, onTap: () => _open('/my-work')),
                ...mapButton(KmColors.green),
              ]),
            ],
        },
        Column(children: [
          Row(children: [
            // Opens Help, where the big Speak button records the complaint.
            small(t.speakInstead, '', KmIcon.mic,
                bg: KmColors.card, fg: KmColors.green, border: KmColors.green,
                onTap: () => _open('/help')),
            const SizedBox(width: 12),
            small(t.callHelp, '', KmIcon.phone,
                bg: KmColors.black, fg: Colors.white,
                onTap: () => callPhone(s.text('helpline_phone'))),
          ]),
          if (t.speakInsteadSub.isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(children: [
              Expanded(
                  child: Text(t.speakInsteadSub,
                      textAlign: TextAlign.center,
                      style: km(15, color: KmColors.textSecondary))),
              const SizedBox(width: 12),
              Expanded(
                  child: Text(t.callHelpSub,
                      textAlign: TextAlign.center,
                      style: km(15, color: KmColors.textSecondary))),
            ]),
          ],
        ]),
      ],
    );
  }
}
