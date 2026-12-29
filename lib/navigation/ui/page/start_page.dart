import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:news_app/core/di/service_locator.dart';
import 'package:news_app/core/router/app_router.gr.dart';
import 'package:news_app/core/services/session_service.dart';
import 'package:news_app/core/services/shared_preferences_service.dart';

@RoutePage()
class StartPage extends StatefulWidget {
  const StartPage({super.key});

  @override
  State<StartPage> createState() => _StartPageState();
}

class _StartPageState extends State<StartPage> {
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    if (_failed) setState(() => _failed = false);
    try {
      final seen = await getIt<SharedPreferencesService>()
          .isOnboardingCompleted();
      final authorized = await getIt<SessionService>().isAuthorized();
      if (!mounted) return;
      // По условию задания при повторном запуске вошедший снова видит вход.
      final next = switch ((seen, authorized)) {
        (false, _) => const OnboardingRoute(),
        (true, true) => const LoginRoute(),
        (true, false) => const MainTabsRoute(),
      };
      context.router.root.replaceAll([next]);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    body: Center(
      child: _failed
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Не удалось прочитать настройки'),
                TextButton(onPressed: _start, child: const Text('Повторить')),
              ],
            )
          : const CircularProgressIndicator(),
    ),
  );
}
