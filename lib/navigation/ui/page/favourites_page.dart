import 'package:news_app/feature/news/ui/page/everything_page.dart';
import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';

@RoutePage()
class FavouritesPage extends StatelessWidget {
  const FavouritesPage({super.key});

  static const routePath = 'favourites';

  @override
  Widget build(BuildContext context) => const EveryThingPage();
}
