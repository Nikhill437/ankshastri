import 'package:flutter/material.dart';
import 'package:respix/respix.dart';
import '../core/locator.dart';
import '../core/view_model_builder.dart';
import '../data/models/user_profile.dart';
import '../theme/app_theme.dart';
import '../theme/cosmic_theme.dart';
import '../viewmodels/settings_view_model.dart';
import '../widgets/cosmic_avatar.dart';
import '../widgets/cosmic_background.dart';
import '../widgets/entrance.dart';
import '../widgets/form_kit.dart' show pageSidePadding;
import '../widgets/glass_card.dart';
import '../widgets/gradient_button.dart';
import 'login_screen.dart';

/// Settings screen (View). Profile + session state come from
/// [SettingsViewModel]; this file only renders them.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<SettingsViewModel>(
      viewModelBuilder: () =>
          SettingsViewModel(repository: Locator.settingsRepository),
      onModelReady: (vm) => vm.load(),
      builder: (context, vm, _) {
        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            title: ShaderMask(
              shaderCallback: (r) => AppColors.primaryGradient.createShader(r),
              child: Text(
                'Settings',
                style: TextStyle(
                    fontSize: 16.sp(context),
                    fontWeight: FontWeight.w700,
                    color: Colors.white),
              ),
            ),
          ),
          body: CosmicBackground(
            child: SafeArea(
              child: vm.isBusy && vm.profile == null
                  ? const Center(
                      child:
                          CircularProgressIndicator(color: AppColors.primary),
                    )
                  : _Content(vm: vm),
            ),
          ),
        );
      },
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.vm});
  final SettingsViewModel vm;

  @override
  Widget build(BuildContext context) {
    final profile = vm.profile ??
        const UserProfile(name: '', organization: '');

    return ListView(
      padding: EdgeInsets.fromLTRB(
        pageSidePadding(context),
        12.sp(context),
        pageSidePadding(context),
        32.sp(context),
      ),
      children: [
        Entrance(child: _ProfileHeader(profile: profile)),
        SizedBox(height: 24.sp(context)),
        // Entrance(
        //   delay: const Duration(milliseconds: 80),
        //   child: const _SectionLabel('Account'),
        // ),
        // const SizedBox(height: 12),
        // Entrance(
        //   delay: const Duration(milliseconds: 140),
        //   child: GlassCard(
        //     padding: EdgeInsets.zero,
        //     child: Column(
        //       children: [
        //         for (var i = 0;
        //             i < SettingsViewModel.accountActions.length;
        //             i++) ...[
        //           if (i > 0) const _RowDivider(),
        //           _SettingsRow(action: SettingsViewModel.accountActions[i]),
        //         ],
        //       ],
        //     ),
        //   ),
        // ),
        // const SizedBox(height: 20),
        Entrance(
          delay: const Duration(milliseconds: 200),
          child: const _SectionLabel('Session'),
        ),
        SizedBox(height: 12.sp(context)),
        Entrance(
          delay: const Duration(milliseconds: 260),
          child: GradientButton(
            label: vm.isLoggingOut ? 'Logging out…' : 'Logout',
            icon: Icons.logout,
            gradient: AppColors.goldGradient,
            height: 52,
            onPressed: vm.isLoggingOut ? null : () => _logout(context),
          ),
        ),
      ],
    );
  }

  Future<void> _logout(BuildContext context) async {
    final ok = await vm.logout();
    if (!context.mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('You have been logged out'),
        ),
      );
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.profile});
  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    return GlassCard(
      glowColor: AppColors.primary,
      padding: EdgeInsets.symmetric(vertical: 26.sp(context)),
      child: Column(
        children: [
          CosmicAvatar(
            initials: profile.initials == '?' ? 'KM' : profile.initials,
            size: 88.sp(context),
          ),
          SizedBox(height: 16.sp(context)),
          Text(
            profile.name,
            style: TextStyle(
              fontSize: 19.sp(context),
              fontWeight: FontWeight.w700,
              color: cosmic.textPrimary,
            ),
          ),
          SizedBox(height: 4.sp(context)),
          Text(
            profile.organization,
            style: TextStyle(
              fontSize: 13.sp(context),
              color: AppColors.magenta.withValues(alpha: 0.9),
            ),
          ),
          // const SizedBox(height: 18),
          // GradientButton(
          //   label: 'Edit Profile',
          //   icon: Icons.edit_outlined,
          //   expand: false,
          //   height: 42,
          //   width: 160,
          //   style: GradientButtonStyle.outlined,
          //   onPressed: () {},
          // ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 4.sp(context)),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 11.sp(context),
          letterSpacing: 1.6,
          fontWeight: FontWeight.w600,
          color: Colors.black,
        ),
      ),
    );
  }
}

// class _SettingsRow extends StatelessWidget {
//   const _SettingsRow({required this.action});
//   final SettingsAction action;

//   @override
//   Widget build(BuildContext context) {
//     final cosmic = CosmicTheme.of(context);
//     final (icon, label) = switch (action) {
//       SettingsAction.editProfile => (Icons.person_outline, 'Edit Profile'),
//       SettingsAction.privacySecurity =>
//         (Icons.lock_outline, 'Privacy & Security'),
//       SettingsAction.notifications =>
//         (Icons.notifications_none, 'Notifications'),
//     };

//     return InkWell(
//       onTap: () {},
//       child: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
//         child: Row(
//           children: [
//             Icon(icon, size: 20, color: AppColors.magenta),
//             const SizedBox(width: 14),
//             Expanded(
//               child: Text(
//                 label,
//                 style: TextStyle(
//                   fontSize: 14.5,
//                   color: cosmic.textPrimary,
//                 ),
//               ),
//             ),
//             Icon(Icons.chevron_right, color: cosmic.textMuted),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _RowDivider extends StatelessWidget {
//   const _RowDivider();

//   @override
//   Widget build(BuildContext context) {
//     return Divider(
//       height: 1,
//       indent: 18,
//       endIndent: 18,
//       color: AppColors.magenta.withValues(alpha: 0.12),
//     );
//   }
// }
