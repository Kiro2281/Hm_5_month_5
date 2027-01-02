import 'package:material_ui/material_ui.dart';

const _ink = Color(0xFF232323);

/// Модалка «Вы уверены?». Возвращает true только при нажатии на «Да».
Future<bool> showLogoutDialog(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => const LogoutDialog(),
  );
  return confirmed ?? false;
}

class LogoutDialog extends StatelessWidget {
  const LogoutDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Text(
        'Вы уверены?',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'Montserrat',
          fontSize: 21,
          fontWeight: FontWeight.w700,
          color: _ink,
        ),
      ),
      actionsAlignment: MainAxisAlignment.center,
      actionsPadding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      actions: [
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor: _ink,
            minimumSize: const Size(104, 48),
            side: const BorderSide(color: Color(0xFFD5D5D5)),
          ),
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Нет'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: _ink,
            minimumSize: const Size(104, 48),
          ),
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Да'),
        ),
      ],
    );
  }
}
