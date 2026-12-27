import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/app_state.dart';
import 'core/config.dart';
import 'core/location.dart';
import 'core/push.dart';
import 'core/voice.dart';
import 'core/speech.dart';
import 'core/theme.dart';
import 'data/repository.dart';
import 'data/offline_store.dart';
import 'data/supabase_repository.dart';
import 'l10n/app_localizations.dart';
import 'data/models.dart';
import 'screens/login.dart';
import 'screens/preview_index.dart';
import 'screens/profile.dart';
import 'screens/s01_language.dart';
import 'screens/s02_home.dart';
import 'screens/s03_work_type.dart';
import 'screens/s04_job_alert.dart';
import 'screens/s05_post_need.dart';
import 'screens/s06_responses.dart';
import 'screens/s07_rate_timer.dart';
import 'screens/s08_map.dart';
import 'screens/s11_book_ride.dart';
import 'screens/s12_ride_track.dart';
import 'screens/s13_driver.dart';
import 'screens/s09_cancel.dart';
import 'screens/s10_no_show.dart';
import 'screens/s18_review.dart';
import 'screens/s19_help.dart';
import 'screens/my_jobs.dart';
import 'screens/s20_start_code.dart';
import 'screens/s21_check_in.dart';
import 'screens/s22_attendance.dart';
import 'screens/s23_receipt.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // On the web the address follows each screen opened (also with push), so
  // Back and refresh keep the place.
  GoRouter.optionURLReflectsImperativeAPIs = true;
  late final AppState state;
  if (AppConfig.useSupabase) {
    await Supabase.initialize(url: AppConfig.supabaseUrl, publishableKey: AppConfig.supabaseKey);
    state = AppState(SupabaseRepository(Supabase.instance.client, await OfflineStore.open()),
        locator: DeviceLocator(),
        // Sarvam AI through our server; the limit on recording length is a setting.
        voice: SarvamVoice(Supabase.instance.client,
            maxSeconds: () => state.settings.integer('speech_max_seconds')),
        push: FirebasePush.configured ? FirebasePush() : null);
  } else {
    state = AppState(DemoRepository(), voice: DeviceVoice());
  }
  await state.load();
  runApp(ChangeNotifierProvider.value(value: state, child: KaamMitraApp(state: state)));
}

class KaamMitraApp extends StatefulWidget {
  const KaamMitraApp({super.key, required this.state});
  final AppState state;

  @override
  State<KaamMitraApp> createState() => _KaamMitraAppState();
}

class _KaamMitraAppState extends State<KaamMitraApp> {
  late final GoRouter _router = GoRouter(
    initialLocation: widget.state.startRoute,
    observers: [_StopSpeechObserver()],
    // A refreshed or typed address opens that screen, but only once the
    // person has a language, is logged in and signed up.
    redirect: (_, s) => startRedirect(widget.state.startRoute, s.uri.path),
    routes: [
      GoRoute(path: '/', redirect: (_, _) => '/home'),
      GoRoute(path: '/preview', builder: (_, _) => const PreviewIndexScreen()),
      GoRoute(path: '/language', builder: (_, _) => const LanguageScreen()),
      GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
      GoRoute(
          path: '/work-types',
          builder: (_, s) => WorkTypeScreen(first: s.uri.queryParameters['first'] == '1')),
      GoRoute(
          path: '/ride-track',
          builder: (_, s) => RideTrackScreen(
              jobId: s.uri.queryParameters['job'] ?? '', worker: s.uri.queryParameters['farmer'] != '1')),
      GoRoute(path: '/book-ride', builder: (_, _) => const BookRideScreen()),
      GoRoute(path: '/driver', builder: (_, _) => const DriverScreen()),
      GoRoute(path: '/map', builder: (_, _) => const MapScreen()),
      GoRoute(path: '/alert', builder: (_, s) => JobAlertScreen(jobId: s.uri.queryParameters['job'])),
      GoRoute(path: '/post', builder: (_, _) => const PostNeedScreen()),
      GoRoute(path: '/my-work', builder: (_, _) => const MyWorkScreen()),
      GoRoute(path: '/my-posts', builder: (_, _) => const MyPostsScreen()),
      GoRoute(path: '/responses', builder: (_, _) => const ResponsesScreen()),
      GoRoute(path: '/rate', builder: (_, _) => const RateTimerScreen()),
      GoRoute(
          path: '/cancel',
          builder: (_, s) => CancelScreen(
              side: s.uri.queryParameters['side'] == 'farmer' ? Side.farmer : Side.worker)),
      GoRoute(
          path: '/no-show',
          builder: (_, s) => NoShowScreen(previewBlocked: s.uri.queryParameters['preview'] == 'blocked')),
      GoRoute(
          path: '/review',
          builder: (_, s) {
            final from = s.uri.queryParameters['from'] == 'worker' ? Side.worker : Side.farmer;
            return ReviewScreen(key: ValueKey(from), from: from);
          }),
      GoRoute(path: '/help', builder: (_, _) => const HelpScreen()),
      GoRoute(path: '/start-code', builder: (_, _) => const StartCodeScreen()),
      GoRoute(path: '/check-in', builder: (_, _) => const CheckInScreen()),
      GoRoute(path: '/attendance', builder: (_, _) => const AttendanceScreen()),
      GoRoute(path: '/receipt', builder: (_, _) => const ReceiptScreen()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(
          path: '/otp',
          builder: (_, s) => OtpScreen(phone: s.uri.queryParameters['phone'] ?? '')),
      GoRoute(path: '/signup', builder: (_, s) => SignupScreen(edit: s.uri.queryParameters['edit'] == '1')),
      GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()),
      GoRoute(path: '/eshram', builder: (_, _) => const EShramScreen()),
    ],
  );

  // Phone alerts: a tap opens its screen; one that arrives while the app
  // is open shows at the top with "Open".
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  final _subs = <StreamSubscription<Object>>[];

  @override
  void initState() {
    super.initState();
    final push = widget.state.push;
    _subs.add(push.opened.listen(_open));
    _subs.add(push.foreground.listen(_show));
    push.initialRoute().then((r) {
      if (r != null) WidgetsBinding.instance.addPostFrameCallback((_) => _open(r));
    }).catchError((_) {});
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }

  void _open(String route) {
    if (widget.state.profile == null) return; // logged out: never someone else's screen
    _router.push(route);
  }

  void _show(PushMessage m) {
    final m8r = _messenger.currentState;
    final ctx = _messenger.currentContext;
    if (m8r == null || ctx == null || widget.state.profile == null) return;
    final t = L.of(ctx);
    m8r.showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 8),
      margin: EdgeInsets.only(bottom: MediaQuery.of(ctx).size.height - 200, left: 12, right: 12),
      content: Semantics(
        liveRegion: true,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(m.title, style: km(18, weight: w8, color: Colors.white)),
          if (m.body.isNotEmpty) Text(m.body, style: km(15, color: Colors.white)),
        ]),
      ),
      action: SnackBarAction(label: t.pushView, textColor: KmColors.orangeNote, onPressed: () => _open(m.route)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return MaterialApp.router(
      scaffoldMessengerKey: _messenger,
      title: 'Kaam Mitra',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      locale: state.locale,
      supportedLocales: L.supportedLocales,
      localizationsDelegates: const [
        L.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      routerConfig: _router,
      builder: (context, child) {
        // Respect the phone's large-text setting, but not so much that big
        // buttons overflow on small screens.
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(textScaler: mq.textScaler.clamp(maxScaleFactor: 1.2)),
          child: child!,
        );
      },
    );
  }
}

/// Stop reading aloud when the person leaves a screen.
class _StopSpeechObserver extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => Speech.instance.stop();
  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => Speech.instance.stop();
}

/// Where an address must go instead: the open start step (language, login,
/// sign-up) until it is done; null to open the address as it is.
String? startRedirect(String start, String path) {
  if (path == '/preview') return null;
  final startPath = Uri.parse(start).path;
  if (startPath == '/home') return null;
  const steps = {'/language', '/login', '/otp', '/signup'};
  if (steps.contains(path)) return null;
  return start;
}
