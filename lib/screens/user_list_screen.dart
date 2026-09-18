import 'package:flutter/material.dart';
import '../core/locator.dart';
import '../core/view_model_builder.dart';
import '../data/models/app_user.dart';
import '../theme/app_theme.dart';
import '../theme/cosmic_theme.dart';
import '../viewmodels/user_list_view_model.dart';
import '../widgets/cosmic_background.dart';
import '../widgets/entrance.dart';
import '../widgets/glass_card.dart';
import '../widgets/paged_list_view.dart';
import 'user_form_screen.dart';

/// Application Settings › User List.
///
/// View layer only: it renders whatever [UserListViewModel] exposes and forwards
/// user intent (search text, filter taps, pull-to-refresh) back to it.
class UserListScreen extends StatelessWidget {
  const UserListScreen({super.key});

  Future<void> _addUser(BuildContext context, UserListViewModel vm) async {
    final created = await Navigator.of(
      context,
    ).push<AppUser>(MaterialPageRoute(builder: (_) => const UserFormScreen()));
    if (created != null) {
      vm.applyNewUser(created);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.primaryDark,
            content: Text('${created.name} registered'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<UserListViewModel>(
      viewModelBuilder: () =>
          UserListViewModel(repository: Locator.userRepository),
      onModelReady: (vm) => vm.load(),
      builder: (context, vm, _) {
        if (vm.loadMoreError != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                behavior: SnackBarBehavior.floating,
                backgroundColor: AppColors.primaryDark,
                content: Text(vm.loadMoreError!),
              ),
            );
            vm.clearLoadMoreError();
          });
        }
        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            title: ShaderMask(
              shaderCallback: (r) => AppColors.primaryGradient.createShader(r),
              child: const Text(
                'User List',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
            iconTheme: const IconThemeData(
              color: Colors.black, // Back button color
            ),
            actionsIconTheme: const IconThemeData(color: Colors.black),
          ),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.person_add_alt_1),
            label: const Text('Add user'),
            onPressed: () => _addUser(context, vm),
          ),
          body: CosmicBackground(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
                child: Column(
                  children: [
                    Entrance(child: _SummaryBar(vm: vm)),
                    const SizedBox(height: 14),
                    Entrance(
                      delay: const Duration(milliseconds: 60),
                      child: _SearchField(onChanged: vm.search),
                    ),
                    const SizedBox(height: 12),
                    Entrance(
                      delay: const Duration(milliseconds: 110),
                      child: _FilterChips(
                        selected: vm.filter,
                        onSelected: vm.setFilter,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Entrance(
                      delay: const Duration(milliseconds: 150),
                      child: _RoleFilterBar(
                        selected: vm.roleFilter,
                        onSelected: vm.setRoleFilter,
                        showClear: vm.hasActiveFilters,
                        onClear: vm.clearFilters,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Expanded(child: _Body(vm: vm)),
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

class _Body extends StatelessWidget {
  const _Body({required this.vm});
  final UserListViewModel vm;

  Future<void> _editUser(BuildContext context, AppUser user) async {
    final updated = await Navigator.of(context).push<AppUser>(
      MaterialPageRoute(builder: (_) => UserFormScreen(user: user)),
    );
    if (updated != null) {
      vm.applyUpdatedUser(updated);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.primaryDark,
            content: Text('${updated.name} updated'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (vm.isBusy && vm.users.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (vm.hasError) {
      return _CenteredMessage(
        icon: Icons.cloud_off_rounded,
        title: 'Could not load users',
        message: vm.errorMessage ?? 'Something went wrong.',
        actionLabel: 'Retry',
        onAction: vm.refresh,
      );
    }

    if (vm.isEmptyResult) {
      return const _CenteredMessage(
        icon: Icons.search_off_rounded,
        title: 'No users found',
        message: 'Try a different name, email or filter.',
      );
    }

    final users = vm.users;
    return PagedListView(
      padding: const EdgeInsets.only(top: 6, bottom: 96),
      itemCount: users.length,
      hasMore: vm.hasMore,
      isLoadingMore: vm.isLoadingMore,
      onLoadMore: vm.loadMore,
      onRefresh: vm.refresh,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final user = users[i];
        return Entrance(
          delay: Duration(milliseconds: 30 * (i.clamp(0, 8))),
          child: _UserTile(user: user, onEdit: () => _editUser(context, user)),
        );
      },
    );
  }
}

class _SummaryBar extends StatelessWidget {
  const _SummaryBar({required this.vm});
  final UserListViewModel vm;

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          _metric(cosmic, '${vm.totalCount}', 'Total users'),
          Container(
            width: 1,
            height: 34,
            margin: const EdgeInsets.symmetric(horizontal: 18),
            color: cosmic.cardStroke,
          ),
          _metric(cosmic, '${vm.activeCount}', 'Active'),
          const Spacer(),
          const Icon(Icons.groups_rounded, color: AppColors.primary, size: 26),
        ],
      ),
    );
  }

  Widget _metric(CosmicTheme cosmic, String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: cosmic.textPrimary,
          ),
        ),
        Text(label, style: TextStyle(fontSize: 11, color: cosmic.textMuted)),
      ],
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.onChanged});
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    return TextField(
      onChanged: onChanged,
      style: TextStyle(color: cosmic.textPrimary, fontSize: 14),
      cursorColor: AppColors.primary,
      decoration: InputDecoration(
        isDense: true,
        hintText: 'Search users',
        hintStyle: TextStyle(color: cosmic.textMuted, fontSize: 14),
        prefixIcon: Icon(Icons.search, color: cosmic.textMuted, size: 20),
        filled: true,
        fillColor: Colors.white.withValues(alpha: cosmic.isLight ? 0.55 : 0.06),
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: cosmic.cardStroke),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: AppColors.primary.withValues(alpha: 0.7),
          ),
        ),
      ),
    );
  }
}

class _FilterChips extends StatelessWidget {
  const _FilterChips({required this.selected, required this.onSelected});
  final UserFilter selected;
  final ValueChanged<UserFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    return Row(
      children: [
        for (final f in UserFilter.values)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onSelected(f),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: f == selected ? AppColors.primaryGradient : null,
                  color: f == selected
                      ? null
                      : Colors.white.withValues(
                          alpha: cosmic.isLight ? 0.5 : 0.05,
                        ),
                  border: Border.all(
                    color: f == selected
                        ? Colors.transparent
                        : cosmic.cardStroke,
                  ),
                ),
                child: Text(
                  f.label,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: f == selected ? Colors.white : cosmic.textMuted,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _UserTile extends StatelessWidget {
  const _UserTile({required this.user, required this.onEdit});
  final AppUser user;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      onTap: onEdit,
      child: Row(
        children: [
          _Avatar(initials: user.initials, active: user.isActive),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: cosmic.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  user.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.5, color: cosmic.textMuted),
                ),
                const SizedBox(height: 6),
                _RoleBadge(role: user.role, active: user.isActive),
              ],
            ),
          ),
          IconButton(
            onPressed: onEdit,
            visualDensity: VisualDensity.compact,
            tooltip: 'Edit ${user.name}',
            icon: const Icon(
              Icons.edit_outlined,
              size: 19,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleFilterBar extends StatelessWidget {
  const _RoleFilterBar({
    required this.selected,
    required this.onSelected,
    required this.showClear,
    required this.onClear,
  });

  final UserRole? selected;
  final ValueChanged<UserRole?> onSelected;
  final bool showClear;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);

    Widget chip(String label, bool active, VoidCallback onTap) {
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: active ? AppColors.primaryGradient : null,
              color: active
                  ? null
                  : Colors.white.withValues(alpha: cosmic.isLight ? 0.5 : 0.05),
              border: Border.all(
                color: active ? Colors.transparent : cosmic.cardStroke,
              ),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: active ? Colors.white : cosmic.textMuted,
              ),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: 34,
      child: ListView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 6, top: 6),
            child: Icon(
              Icons.badge_outlined,
              size: 15,
              color: cosmic.textMuted,
            ),
          ),
          chip('Any role', selected == null, () => onSelected(null)),
          for (final role in UserRole.values)
            chip(role.label, selected == role, () => onSelected(role)),
          if (showClear) chip('✕ Clear', false, onClear),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.initials, required this.active});
  final String initials;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 46,
      height: 46,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.avatarGradient,
            ),
            child: Text(
              initials,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          Positioned(
            right: -1,
            bottom: -1,
            child: Container(
              width: 13,
              height: 13,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: active
                    ? const Color(0xFF3CCB7F)
                    : CosmicTheme.of(context).textMuted,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleBadge extends StatelessWidget {
  const _RoleBadge({required this.role, required this.active});
  final UserRole role;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final color = active
        ? AppColors.primary
        : CosmicTheme.of(context).textMuted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: color.withValues(alpha: 0.12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        role.label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _CenteredMessage extends StatelessWidget {
  const _CenteredMessage({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 44, color: AppColors.primary),
            const SizedBox(height: 14),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: cosmic.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5, color: cosmic.textMuted),
            ),
            if (actionLabel != null) ...[
              const SizedBox(height: 18),
              TextButton(
                onPressed: onAction,
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
