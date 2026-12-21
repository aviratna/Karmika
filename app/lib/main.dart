import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/app_state.dart';
import 'core/speech.dart';
import 'core/theme.dart';
import 'data/repository.dart';
import 'l10n/app_localizations.dart';
import 'screens/preview_index.dart';
import 'screens/s01_language.dart';
import 'screens/s02_home.dart';
import 'screens/s03_work_type.dart';
import 'screens/s04_job_alert.dart';
import 'screens/s05_post_need.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState(DemoRepository());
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
    initialLocation: widget.state.language == null ? '/language' : '/home',
    observers: [_StopSpeechObserver()],
    routes: [
      GoRoute(path: '/', redirect: (_, _) => '/home'),
      GoRoute(path: '/preview', builder: (_, _) => const PreviewIndexScreen()),
      GoRoute(path: '/language', builder: (_, _) => const LanguageScreen()),
      GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
      GoRoute(path: '/work-types', builder: (_, _) => const WorkTypeScreen()),
      GoRoute(path: '/alert', builder: (_, _) => const JobAlertScreen()),
      GoRoute(path: '/post', builder: (_, _) => const PostNeedScreen()),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return MaterialApp.router(
      title: 'Kaam Mitra',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      locale: state.locale,
      supportedLocales: L.supportedLocales,
      localizationsDelegates: const [
        L.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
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
