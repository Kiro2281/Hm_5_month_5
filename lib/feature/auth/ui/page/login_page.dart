import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:news_app/core/di/service_locator.dart';
import 'package:news_app/core/router/app_router.gr.dart';
import 'package:news_app/feature/auth/ui/bloc/auth_bloc.dart';
import 'package:news_app/feature/auth/ui/bloc/auth_event.dart';
import 'package:news_app/feature/auth/ui/bloc/auth_state.dart';

@RoutePage()
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  static const routePath = '/login';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AuthBloc>(),
      child: const _LoginForm(),
    );
  }
}

class _LoginForm extends StatefulWidget {
  const _LoginForm();

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final _form = GlobalKey<FormState>();
  final _login = TextEditingController();
  final _password = TextEditingController();
  bool _hidePassword = true;

  @override
  void dispose() {
    _login.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    final bloc = context.read<AuthBloc>();
    if (bloc.state is AuthLoading || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    bloc.add(LoginEvent(login: _login.text.trim(), password: _password.text));
  }

  InputDecoration _decoration(String label, {Widget? suffixIcon}) {
    return InputDecoration(
      labelText: label,
      fillColor: const Color(0xFFEDEDED),
      filled: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      border: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(28)),
        borderSide: BorderSide.none,
      ),
      suffixIcon: suffixIcon,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        textTheme: theme.textTheme.apply(
          fontFamily: 'Montserrat',
          bodyColor: const Color(0xFF232323),
          displayColor: const Color(0xFF232323),
          letterSpacingFactor: 0,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 30,
                    vertical: 24,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: BlocConsumer<AuthBloc, AuthState>(
                        listenWhen: (_, state) =>
                            state is AuthSuccess && state.isAuth,
                        listener: (context, state) {
                          context.router.root.replaceAll([
                            const MainTabsRoute(),
                          ]);
                        },
                        builder: (context, state) {
                          final loading = state is AuthLoading;
                          return AutofillGroup(
                            onDisposeAction: AutofillContextAction.cancel,
                            child: Form(
                              key: _form,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const Text(
                                    'Авторизация',
                                    style: TextStyle(
                                      fontSize: 28,
                                      height: 1.1,
                                      letterSpacing: -0.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Введите логин и пароль, чтобы продолжить',
                                    style: TextStyle(
                                      color: Color(0xFF777777),
                                      fontSize: 14,
                                      height: 1.35,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  const Text(
                                    bool.fromEnvironment('DEMO_AUTH')
                                        ? 'Деморежим. Введите любые вымышленные данные.'
                                        : 'Учебный сервер Beeceptor. Используйте только вымышленные данные.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF616161),
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  TextFormField(
                                    controller: _login,
                                    enabled: !loading,
                                    autofillHints: null,
                                    autocorrect: false,
                                    textInputAction: TextInputAction.next,
                                    decoration: _decoration('Логин'),
                                    validator: (value) =>
                                        value == null || value.trim().isEmpty
                                        ? 'Введите логин'
                                        : null,
                                  ),
                                  const SizedBox(height: 16),
                                  TextFormField(
                                    controller: _password,
                                    enabled: !loading,
                                    autofillHints: null,
                                    obscureText: _hidePassword,
                                    autocorrect: false,
                                    enableSuggestions: false,
                                    textInputAction: TextInputAction.done,
                                    onFieldSubmitted: (_) => _submit(),
                                    decoration: _decoration(
                                      'Пароль',
                                      suffixIcon: IconButton(
                                        tooltip: _hidePassword
                                            ? 'Показать пароль'
                                            : 'Скрыть пароль',
                                        onPressed: loading
                                            ? null
                                            : () => setState(
                                                () => _hidePassword =
                                                    !_hidePassword,
                                              ),
                                        icon: Icon(
                                          _hidePassword
                                              ? Icons.visibility_outlined
                                              : Icons.visibility_off_outlined,
                                        ),
                                      ),
                                    ),
                                    validator: (value) =>
                                        value == null || value.isEmpty
                                        ? 'Введите пароль'
                                        : null,
                                  ),
                                  if (state case AuthFailure(
                                    :final message,
                                  )) ...[
                                    const SizedBox(height: 16),
                                    Semantics(
                                      liveRegion: true,
                                      child: Text(
                                        message,
                                        style: TextStyle(
                                          color: theme.colorScheme.error,
                                        ),
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 24),
                                  FilledButton(
                                    onPressed: loading ? null : _submit,
                                    style: FilledButton.styleFrom(
                                      backgroundColor: const Color(0xFF232323),
                                      foregroundColor: Colors.white,
                                      minimumSize: const Size(0, 54),
                                    ),
                                    child: loading
                                        ? const SizedBox.square(
                                            dimension: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : const Text(
                                            'Авторизоваться',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
