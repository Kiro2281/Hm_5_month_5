import 'dart:math' as math;

import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:news_app/core/di/service_locator.dart';
import 'package:news_app/core/router/app_router.gr.dart';
import 'package:news_app/core/services/session_service.dart';

const _ink = Color(0xFF232323);

@RoutePage()
class MenuPage extends StatefulWidget {
  const MenuPage({super.key});
  static const routePath = 'menu';

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  final _session = getIt<SessionService>();
  bool _busy = false;

  Future<void> _logout() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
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
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Нет'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _ink,
                minimumSize: const Size(104, 48),
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Да'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      await _session.signOut();
      if (!mounted) return;
      await context.router.root.replaceAll([const LoginRoute()]);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось выйти. Попробуйте ещё раз.')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _account() async {
    final bool authorized;
    try {
      authorized = await _session.isAuthorized();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Не удалось проверить сеанс')),
        );
      }
      return;
    }
    if (!mounted || _busy) return;
    if (!authorized) {
      await context.router.root.replaceAll([const LoginRoute()]);
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => const SafeArea(
        child: ListTile(
          leading: Icon(Icons.account_circle_outlined),
          title: Text('Вы вошли в аккаунт'),
          subtitle: Text('Чтобы сменить аккаунт, выберите LOGOUT.'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.viewPaddingOf(context);
    return Material(
      color: Colors.white,
      child: SafeArea(
        top: false,
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            30,
            math.max(92, insets.top + 32),
            30,
            120 + insets.bottom,
          ),
          children: [
            const Text(
              'Preferences',
              style: TextStyle(
                fontFamily: 'Montserrat',
                fontSize: 30,
                fontWeight: FontWeight.w700,
                height: 37 / 30,
                letterSpacing: 0,
                color: Color(0xFF111111),
              ),
            ),
            const SizedBox(height: 31),
            _MenuRow('ACCOUNT', onTap: _busy ? null : _account),
            const _MenuRow('SETTINGS'),
            const _MenuRow('GENRES PREFERENCES'),
            _MenuRow('LOGOUT', chevron: false, onTap: _busy ? null : _logout),
          ],
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow(this.label, {this.chevron = true, this.onTap});

  final String label;
  final bool chevron;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Divider(height: 1, thickness: 1, color: Color(0xFFDCDCDC)),
        InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 12,
                      height: 1.25,
                      fontWeight: FontWeight.w600,
                      color: _ink,
                      letterSpacing: 0,
                    ),
                  ),
                ),
                if (chevron)
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: _ink,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
