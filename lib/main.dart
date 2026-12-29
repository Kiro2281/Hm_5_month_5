import 'package:material_ui/material_ui.dart';
import 'package:news_app/core/di/service_locator.dart';
import 'package:news_app/core/router/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupServiceLocator();

  runApp(MyApp(router: getIt<AppRouter>()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.router});

  final AppRouter router;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'News App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: const Color(0xFF232323)),
      ),
      routerConfig: router.routerConfig,
    );
  }
}
