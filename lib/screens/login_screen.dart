import 'package:flutter/material.dart';
import '../core/locator.dart';
import '../core/view_model_builder.dart';
import '../theme/app_theme.dart';
import '../theme/cosmic_theme.dart';
import '../viewmodels/login_view_model.dart';
import '../widgets/cosmic_background.dart';
import '../widgets/entrance.dart';
import '../widgets/form_kit.dart';
import '../widgets/glass_card.dart';
import '../widgets/gradient_button.dart';
import 'home_shell.dart';

/// Login screen. On success it stores the full response + JWT (in the
/// repository) and replaces itself with the dashboard.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<LoginViewModel>(
      viewModelBuilder: () =>
          LoginViewModel(repository: Locator.authRepository),
      builder: (context, vm, _) {
        return Scaffold(
          body: CosmicBackground(
            brightness: Brightness.light,
            child: SafeArea(
              child: Center(
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(22, 32, 22, 32),
                  children: [
                    const Entrance(child: _LogoPlate()),
                    const SizedBox(height: 26),
                    Entrance(
                      delay: const Duration(milliseconds: 60),
                      child: Text(
                        'Welcome back',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: CosmicTheme.of(context).textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Entrance(
                      delay: const Duration(milliseconds: 90),
                      child: Text(
                        'Sign in to continue',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: CosmicTheme.of(context).textMuted,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Entrance(
                      delay: const Duration(milliseconds: 130),
                      child: _LoginCard(vm: vm),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LoginCard extends StatelessWidget {
  const _LoginCard({required this.vm});
  final LoginViewModel vm;

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const FieldLabel('Email or username', required: true),
          TextField(
            onChanged: vm.setEmail,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            enabled: !vm.isBusy,
            cursorColor: AppColors.primary,
            style: TextStyle(color: cosmic.textPrimary, fontSize: 14),
            decoration: appFieldDecoration(context, hint: 'Enter your email or username'),
          ),
          const SizedBox(height: 16),
          const FieldLabel('Password', required: true),
          TextField(
            onChanged: vm.setPassword,
            obscureText: vm.obscurePassword,
            enabled: !vm.isBusy,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(context),
            cursorColor: AppColors.primary,
            style: TextStyle(color: cosmic.textPrimary, fontSize: 14),
            decoration: appFieldDecoration(context, hint: 'Enter your password').copyWith(
              suffixIcon: IconButton(
                onPressed: vm.toggleObscurePassword,
                icon: Icon(
                  vm.obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 19,
                  color: cosmic.textMuted,
                ),
              ),
            ),
          ),
          if (vm.hasError) ...[
            const SizedBox(height: 14),
            FormErrorText(vm.errorMessage ?? 'Login failed.'),
          ],
          const SizedBox(height: 22),
          GradientButton(
            label: vm.isBusy ? 'Signing in…' : 'Sign in',
            icon: Icons.login,
            onPressed: vm.isBusy ? null : () => _submit(context),
          ),
        ],
      ),
    );
  }

  Future<void> _submit(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final ok = await vm.login();
    if (ok && context.mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeShell()),
      );
    }
  }
}

class _LogoPlate extends StatelessWidget {
  const _LogoPlate();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 22, 24, 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.18)),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.35),
              blurRadius: 40,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Image.asset(
          'assets/logo/Ankur_Logo.png',
          width: 170,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
