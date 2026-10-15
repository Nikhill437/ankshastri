import 'package:flutter/material.dart';
import 'package:respix/respix.dart';
import '../core/locator.dart';
import '../core/view_model_builder.dart';
import '../data/models/module_entry.dart';
import '../theme/app_theme.dart';
import '../viewmodels/modules_view_model.dart';
import '../widgets/cosmic_background.dart';
import '../widgets/entrance.dart';
import '../widgets/form_kit.dart' show pageSidePadding;
import '../widgets/menu_item.dart';
import 'purchase_report_screen.dart';
import 'report_list_screen.dart';
import 'settings_screen.dart';
import 'user_list_screen.dart';

/// Modules menu (View). The entries come from [ModulesViewModel]; this file only
/// maps each [ModuleKey] to its icon, accent colour and navigation target.
class ModulesScreen extends StatelessWidget {
  const ModulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<ModulesViewModel>(
      viewModelBuilder: () =>
          ModulesViewModel(repository: Locator.modulesRepository),
      onModelReady: (vm) => vm.load(),
      builder: (context, vm, _) {
        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            title: ShaderMask(
              shaderCallback: (r) => AppColors.primaryGradient.createShader(r),
              child: Text(
                'Modules',
                style: TextStyle(
                    fontSize: 16.sp(context),
                    fontWeight: FontWeight.w700,
                    color: Colors.white),
              ),
            ),
          ),
          body: CosmicBackground(
            child: SafeArea(
              child: vm.isBusy && vm.modules.isEmpty
                  ? const Center(
                      child:
                          CircularProgressIndicator(color: AppColors.primary),
                    )
                  : ListView.builder(
                      padding: EdgeInsets.fromLTRB(
                        pageSidePadding(context),
                        8.sp(context),
                        pageSidePadding(context),
                        32.sp(context),
                      ),
                      itemCount: vm.modules.length,
                      itemBuilder: (context, i) => Padding(
                        padding: EdgeInsets.only(bottom: 12.sp(context)),
                        child: Entrance(
                          delay: Duration(milliseconds: 40 * i),
                          child: _ModuleTile(entry: vm.modules[i]),
                        ),
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }
}

class _ModuleTile extends StatelessWidget {
  const _ModuleTile({required this.entry});
  final ModuleEntry entry;

  @override
  Widget build(BuildContext context) {
    final (icon, accent) = _style(entry.key);
    return MenuItem(
      title: entry.title,
      icon: icon,
      accent: accent,
      onTap: entry.isExpandable ? null : () => _open(context, entry.key),
      children: [
        for (final sub in entry.children)
          MenuSubItem(
            title: sub.title,
            onTap: () => _openSub(context, sub.key),
          ),
      ],
    );
  }

  static (IconData, Color) _style(ModuleKey key) => switch (key) {
        ModuleKey.dashboard =>
          (Icons.dashboard_outlined, AppColors.magenta),
        ModuleKey.generateReports =>
          (Icons.auto_awesome_outlined, AppColors.magenta),
        ModuleKey.purchase =>
          (Icons.shopping_bag_outlined, AppColors.pink),
        ModuleKey.logout => (Icons.logout, AppColors.gold),
      };

  void _open(BuildContext context, ModuleKey key) {
    switch (key) {
      case ModuleKey.dashboard:
        Navigator.pop(context);
      case ModuleKey.generateReports:
        _push(context, const ReportListScreen());
      case ModuleKey.purchase:
        _push(context, const PurchaseScreen());
      case ModuleKey.logout:
        _push(context, const SettingsScreen());
        break;
    }
  }

  void _openSub(BuildContext context, ModuleSubKey key) {
    switch (key) {
      case ModuleSubKey.userList:
        _push(context, const UserListScreen());
      case ModuleSubKey.preferences:
      case ModuleSubKey.notifications:
        break;
    }
  }

  void _push(BuildContext context, Widget screen) => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => screen),
      );
}
