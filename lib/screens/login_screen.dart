import 'package:flutter/material.dart';
import 'package:respix/respix.dart';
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
                  padding: EdgeInsets.fromLTRB(
                    22.sp(context),
                    32.sp(context),
                    22.sp(context),
                    32.sp(context),
                  ),
                  children: [
                    const Entrance(child: _LogoPlate()),
                    SizedBox(height: 26.sp(context)),
                    Entrance(
                      delay: const Duration(milliseconds: 60),
                      child: Text(
                        'Welcome back',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 22.sp(context),
                          fontWeight: FontWeight.w700,
                          color: CosmicTheme.of(context).textPrimary,
                        ),
                      ),
                    ),
                    SizedBox(height: 4.sp(context)),
                    Entrance(
                      delay: const Duration(milliseconds: 90),
                      child: Text(
                        'Sign in to continue',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12.5.sp(context),
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    SizedBox(height: 24.sp(context)),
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
          const FieldLabel('Email', required: true),
          TextField(
            onChanged: vm.setEmail,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            enabled: !vm.isBusy,
            cursorColor: AppColors.primary,
            style: TextStyle(
              color: cosmic.textPrimary,
              fontSize: 14.sp(context),
            ),
            decoration: appFieldDecoration(context, hint: 'Enter your email'),
          ),
          SizedBox(height: 16.sp(context)),
          const FieldLabel('Password', required: true),
          TextField(
            onChanged: vm.setPassword,
            obscureText: vm.obscurePassword,
            enabled: !vm.isBusy,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(context),
            cursorColor: AppColors.primary,
            style: TextStyle(
              color: cosmic.textPrimary,
              fontSize: 14.sp(context),
            ),
            decoration: appFieldDecoration(context, hint: 'Enter your password')
                .copyWith(
                  suffixIcon: IconButton(
                    onPressed: vm.toggleObscurePassword,
                    icon: Icon(
                      vm.obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 19.sp(context),
                      color: cosmic.textMuted,
                    ),
                  ),
                ),
          ),
          if (vm.hasError) ...[
            SizedBox(height: 14.sp(context)),
            FormErrorText(vm.errorMessage ?? 'Login failed.'),
          ],
          SizedBox(height: 22.sp(context)),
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
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const HomeShell()));
    }
  }
}

class _LogoPlate extends StatelessWidget {
  const _LogoPlate();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Image.asset(
        'assets/logo/Ankur_Logo.png',
        width: 170.sp(context),
        fit: BoxFit.contain,
      ),
    );
  }
}
