import 'package:material_ui/material_ui.dart';

// Локальные обложки для учебной ленты без ключа NewsAPI.
class SportCover extends StatelessWidget {
  final String imageUrl;
  const SportCover({super.key, required this.imageUrl});

  static const _sports = [
    (Color(0xFFA13014), Color(0xFFF39253), Icons.sports_tennis),
    (Color(0xFF322461), Color(0xFF8460BD), Icons.sports_basketball),
    (Color(0xFF00456E), Color(0xFF23BED5), Icons.pool),
    (Color(0xFF00513B), Color(0xFF6EB76F), Icons.sports_soccer),
    (Color(0xFF8A2433), Color(0xFFEA7060), Icons.directions_run),
  ];

  @override
  Widget build(BuildContext context) {
    final index = int.tryParse(imageUrl.split('/').last) ?? 0;
    final (dark, light, icon) = _sports[index % _sports.length];
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [dark, light],
        ),
      ),
      child: ClipRect(
        child: Stack(
          fit: StackFit.expand,
          alignment: Alignment.center,
          children: [
            for (final offset in [-48.0, 0.0, 48.0])
              Transform.translate(
                offset: Offset(0, offset),
                child: Transform.rotate(
                  angle: -0.48,
                  child: Center(
                    child: FractionallySizedBox(
                      widthFactor: 1.6,
                      child: Container(
                        height: 2,
                        color: const Color(0x55FFFFFF),
                      ),
                    ),
                  ),
                ),
              ),
            Center(
              child: CircleAvatar(
                radius: 43,
                backgroundColor: dark,
                child: Icon(icon, size: 56, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
