import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/account.dart';
import '../providers/auth_provider.dart';
import '../providers/language_provider.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/language_selector.dart';

// Экран входа: логин и пароль, а ниже — демо-аккаунты для быстрого выбора.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _login = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();
  bool _hidePassword = true;
  bool _wrong = false; // true — показываем ошибку под полями

  @override
  void dispose() {
    _login.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _submit() {
    // read в обработчике: только вызываем действие.
    final ok = context.read<AuthProvider>().login(_login.text, _password.text);
    // При успехе AuthProvider сообщит об изменении, и app.dart
    // сам заменит этот экран на главный.
    if (!ok) {
      setState(() => _wrong = true);
    }
  }

  // Нажатие на демо-аккаунт подставляет логин, остаётся ввести пароль.
  void _pick(Account account) {
    setState(() {
      _login.text = account.login;
      _password.clear();
      _wrong = false;
    });
    _passwordFocus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final s = context.watch<LanguageProvider>().strings;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            _buildHeader(context, s.appTagline),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(s.loginTitle, style: textTheme.headlineSmall),
                      const SizedBox(height: 16),
                      TextField(
                        key: const Key('login_field'),
                        controller: _login,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        onSubmitted: (_) => _passwordFocus.requestFocus(),
                        decoration: InputDecoration(
                          labelText: s.email,
                          prefixIcon: const Icon(Icons.person_outline),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        key: const Key('password_field'),
                        controller: _password,
                        focusNode: _passwordFocus,
                        obscureText: _hidePassword,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _submit(),
                        decoration: InputDecoration(
                          labelText: s.password,
                          prefixIcon: const Icon(Icons.lock_outline),
                          // Глазик показывает или скрывает пароль.
                          suffixIcon: IconButton(
                            tooltip: _hidePassword
                                ? s.showPassword
                                : s.hidePassword,
                            onPressed: () =>
                                setState(() => _hidePassword = !_hidePassword),
                            icon: Icon(
                              _hidePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                      ),
                      if (_wrong) ...[
                        const SizedBox(height: 12),
                        Text(
                          s.wrongLogin,
                          style: AppTheme.manrope(600, color: AppColors.red),
                        ),
                      ],
                      const SizedBox(height: 20),
                      FilledButton(
                        key: const Key('login_button'),
                        onPressed: _submit,
                        child: Text(s.signIn),
                      ),
                      const SizedBox(height: 28),
                      Text(
                        s.demoAccounts,
                        style: AppTheme.manrope(800, size: 17),
                      ),
                      const SizedBox(height: 8),
                      for (final account in AuthService.accounts)
                        _AccountTile(
                          account: account,
                          onTap: () => _pick(account),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Красная шапка с логотипом.
  Widget _buildHeader(BuildContext context, String tagline) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        16,
        MediaQuery.paddingOf(context).top + 32,
        16,
        32,
      ),
      decoration: AppTheme.headerDecoration,
      child: Column(
        children: [
          Image.asset('assets/icon/logo_white.png', height: 80),
          const SizedBox(height: 16),
          Text(
            tagline,
            textAlign: TextAlign.center,
            style: AppTheme.manrope(600, color: Colors.white),
          ),
          const SizedBox(height: 16),
          // Язык можно выбрать ещё до входа.
          const LanguageSelector(onRed: true),
        ],
      ),
    );
  }
}

// Карточка демо-аккаунта: аватар со своей иконкой и цветом, имя и логин.
class _AccountTile extends StatelessWidget {
  final Account account;
  final VoidCallback onTap;

  const _AccountTile({required this.account, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(top: 8),
      child: ListTile(
        key: Key('account_${account.id}'),
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: CircleAvatar(
          backgroundColor: account.color,
          child: Icon(account.icon, color: Colors.white),
        ),
        title: Text(account.name, style: AppTheme.manrope(700)),
        subtitle: Text(account.login),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
