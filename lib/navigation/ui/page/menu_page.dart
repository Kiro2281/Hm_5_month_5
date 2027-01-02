import 'dart:math' as math;

import 'package:auto_route/auto_route.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:news_app/core/di/service_locator.dart';
import 'package:news_app/core/router/app_router.gr.dart';
import 'package:news_app/core/services/session_service.dart';
import 'package:news_app/feature/auth/ui/bloc/auth_bloc.dart';
import 'package:news_app/feature/auth/ui/bloc/auth_event.dart';
import 'package:news_app/feature/auth/ui/bloc/auth_state.dart';
import 'package:news_app/feature/auth/ui/widgets/logout_dialog.dart';

const _ink = Color(0xFF232323);

@RoutePage()
class MenuPage extends StatelessWidget {
  const MenuPage({super.key});

  static const routePath = 'menu';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AuthBloc>(),
      child: const _MenuView(),
    );
  }
}

class _MenuView extends StatefulWidget {
  const _MenuView();

  @override
  State<_MenuView> createState() => _MenuViewState();
}

class _MenuViewState extends State<_MenuView> {
  final _session = getIt<SessionService>();

  Future<void> _logout() async {
    final confirmed = await showLogoutDialog(context);
    if (!confirmed || !mounted) return;
    context.read<AuthBloc>().add(const LogoutEvent());
  }

  void _onAuthState(BuildContext context, AuthState state) {
    if (state is LogoutSuccess) {
      // Хранилище очищено: сбрасываем весь стек и открываем авторизацию.
      context.router.root.replaceAll([const LoginRoute()]);
    } else if (state is AuthFailure) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(state.message)));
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
    if (!mounted) return;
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
    return BlocConsumer<AuthBloc, AuthState>(
      listener: _onAuthState,
      builder: (context, state) =>
          _buildMenu(context, state is AuthLoading || state is LogoutSuccess),
    );
  }

  Widget _buildMenu(BuildContext context, bool busy) {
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
            _MenuRow('ACCOUNT', onTap: busy ? null : _account),
            const _MenuRow('SETTINGS'),
            const _MenuRow('GENRES PREFERENCES'),
            _MenuRow('LOGOUT', chevron: false, onTap: busy ? null : _logout),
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
