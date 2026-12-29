import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:news_app/core/di/service_locator.dart';
import 'package:news_app/core/router/app_router.gr.dart';
import 'package:news_app/core/services/shared_preferences_service.dart';

const _ink = Color(0xFF232323);
const _slides = [
  (
    title: 'Новости в одной ленте',
    text: 'Листайте подборки по горизонтали, чтобы увидеть больше статей.',
    icon: Icons.newspaper_rounded,
    color: Color(0xFFB9D6FC),
  ),
  (
    title: 'Поиск по теме',
    text: 'Введите тему и нажмите на лупу. Например, найдите новости о космосе или музыке.',
    icon: Icons.search_rounded,
    color: Color(0xFFFFCFAD),
  ),
  (
    title: 'Подробности статьи',
    text: 'Нажмите на обложку, чтобы прочитать описание и перейти к источнику.',
    icon: Icons.open_in_new_rounded,
    color: Color(0xFFB5E5C8),
  ),
];

@RoutePage()
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});
  static const routePath = '/onboarding';

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _controller = PageController();
  int _page = 0;
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      if (_page < _slides.length - 1) {
        await _controller.nextPage(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        );
      } else {
        await getIt<SharedPreferencesService>().completeOnboarding();
        if (mounted) context.router.root.replaceAll([const LoginRoute()]);
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Не удалось сохранить настройки. Попробуйте ещё раз.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _slides.length,
                  physics: _busy ? const NeverScrollableScrollPhysics() : null,
                  onPageChanged: (page) => setState(() => _page = page),
                  itemBuilder: (_, index) => _Slide(index),
                ),
              ),
              Semantics(
                label: 'Страница ${_page + 1} из ${_slides.length}',
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (int i = 0; i < _slides.length; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: i == _page ? 26 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i == _page ? _ink : const Color(0xFFDCDCDC),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(30, 28, 30, 24),
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    backgroundColor: _ink,
                    foregroundColor: Colors.white,
                    textStyle: const TextStyle(
                      fontFamily: 'Montserrat',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onPressed: _busy ? null : _next,
                  child: Text(
                    _page == _slides.length - 1 ? 'Перейти ко входу' : 'Далее',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Slide extends StatelessWidget {
  const _Slide(this.index);
  final int index;

  @override
  Widget build(BuildContext context) {
    final slide = _slides[index];
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1.08,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: slide.color,
                borderRadius: BorderRadius.circular(28),
              ),
              child: ExcludeSemantics(
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: SizedBox.square(
                    dimension: 290,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Transform.rotate(
                          angle: -0.15,
                          child: Container(
                            width: 148,
                            height: 184,
                            padding: const EdgeInsets.all(17),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x22000000),
                                  blurRadius: 24,
                                  offset: Offset(0, 12),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'NEWS',
                                  style: TextStyle(
                                    fontFamily: 'Montserrat',
                                    letterSpacing: 2,
                                    fontSize: 19,
                                    fontWeight: FontWeight.w900,
                                    color: _ink,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Container(
                                  height: 55,
                                  color: slide.color,
                                  child: const Center(
                                    child: Icon(
                                      Icons.landscape_rounded,
                                      size: 48,
                                      color: _ink,
                                    ),
                                  ),
                                ),
                                for (final width in [110.0, 96.0, 64.0])
                                  Container(
                                    margin: const EdgeInsets.only(top: 10),
                                    height: 5,
                                    width: width,
                                    color: _ink,
                                  ),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          right: 28,
                          bottom: 38,
                          child: CircleAvatar(
                            radius: 44,
                            backgroundColor: _ink,
                            child: Icon(
                              slide.icon,
                              color: Colors.white,
                              size: 48,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            slide.title,
            style: const TextStyle(
              fontFamily: 'Montserrat',
              fontWeight: FontWeight.w700,
              color: _ink,
              height: 1.15,
              fontSize: 28,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            slide.text,
            style: const TextStyle(
              fontFamily: 'Montserrat',
              height: 1.5,
              color: Color(0xFF535353),
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}
