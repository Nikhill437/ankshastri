import 'package:flutter/material.dart';
import 'package:respix/respix.dart';
import '../core/locator.dart';
import '../core/view_model_builder.dart';
import '../data/models/app_user.dart';
import '../data/models/picked_image.dart';
import '../theme/app_theme.dart';
import '../theme/cosmic_theme.dart';
import '../viewmodels/user_form_view_model.dart';
import '../widgets/cosmic_background.dart';
import '../widgets/entrance.dart';
import '../widgets/form_kit.dart';
import '../widgets/gradient_button.dart';

/// User Registration form — add a new user or edit an existing one. Pops with
/// the persisted [AppUser], or `null` if the user backs out.
class UserFormScreen extends StatelessWidget {
  const UserFormScreen({super.key, this.user});

  /// `null` → add mode; otherwise edit that user.
  final AppUser? user;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<UserFormViewModel>(
      viewModelBuilder: () => user == null
          ? UserFormViewModel.create(
              repository: Locator.userRepository,
              lookupRepository: Locator.lookupRepository,
            )
          : UserFormViewModel.edit(
              repository: Locator.userRepository,
              lookupRepository: Locator.lookupRepository,
              user: user!,
            ),
      onModelReady: (vm) => vm.loadUserRoles(),
      builder: (context, vm, _) {
        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            leadingWidth: 78,
            leading: TextButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: Text('Close', style: TextStyle(color: Colors.black, fontSize: 14.sp(context))),
            ),
            title: ShaderMask(
              shaderCallback: (r) => AppColors.primaryGradient.createShader(r),
              child: Text(
                vm.screenTitle,
                style: TextStyle(
                  fontSize: 16.sp(context),
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: vm.isBusy ? null : () => _save(context, vm),
                child: Text(
                  vm.isBusy ? 'Saving…' : 'Save',
                  style: TextStyle(
                    fontSize: 14.sp(context),
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          body: CosmicBackground(
            child: SafeArea(
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  pageSidePadding(context),
                  8.sp(context),
                  pageSidePadding(context),
                  40.sp(context),
                ),
                children: [
                  Entrance(child: _PhotoPicker(vm: vm)),
                  SizedBox(height: 18.sp(context)),
                  Entrance(
                    delay: const Duration(milliseconds: 40),
                    child: _MediaSection(vm: vm),
                  ),
                  SizedBox(height: 14.sp(context)),
                  Entrance(
                    delay: const Duration(milliseconds: 50),
                    child: _RegistrationSection(vm: vm),
                  ),
                  SizedBox(height: 14.sp(context)),
                  Entrance(
                    delay: const Duration(milliseconds: 100),
                    child: _ContactSection(vm: vm),
                  ),
                  SizedBox(height: 14.sp(context)),
                  Entrance(
                    delay: const Duration(milliseconds: 150),
                    child: _LocationSection(vm: vm),
                  ),
                  if (vm.hasError) ...[
                    SizedBox(height: 14.sp(context)),
                    FormErrorText(vm.errorMessage ?? 'Could not save.'),
                  ],
                  SizedBox(height: 22.sp(context)),
                  GradientButton(
                    label: vm.isBusy
                        ? 'Saving…'
                        : (vm.isEdit ? 'Save changes' : 'Register user'),
                    icon: Icons.check_rounded,
                    onPressed: vm.isBusy ? null : () => _save(context, vm),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _save(BuildContext context, UserFormViewModel vm) async {
    final ok = await vm.save();
    if (ok && context.mounted) {
      Navigator.of(context).pop(vm.saved);
    }
  }
}

class _RegistrationSection extends StatelessWidget {
  const _RegistrationSection({required this.vm});
  final UserFormViewModel vm;

  @override
  Widget build(BuildContext context) {
    return CollapsibleSection(
      title: 'User Registration',
      children: [
        AppTextField(
          label: 'Name',
          required: true,
          initialValue: vm.name,
          onChanged: vm.setName,
        ),
        AppTextField(
          label: 'User Name',
          required: true,
          initialValue: vm.username,
          onChanged: vm.setUsername,
        ),
        AppDateField(
          label: 'Date Of Birth',
          value: vm.dateOfBirth,
          hint: 'Select Date Of Birth',
          onChanged: vm.setDateOfBirth,
        ),
        AppDropdownField<String>(
          label: 'Blood Group',
          hint: 'Select Blood Group',
          value: vm.bloodGroup,
          items: UserFormViewModel.bloodGroups,
          itemLabel: (v) => v,
          onChanged: vm.setBloodGroup,
        ),
        AppToggleRow(
          label: 'Approval Privileges',
          required: true,
          value: vm.approvalPrivileges,
          onChanged: vm.setApprovalPrivileges,
        ),
        AppToggleRow(
          label: 'Status',
          required: true,
          value: vm.status,
          onChanged: vm.setStatus,
          activeSubtitle: 'Active — can sign in',
          inactiveSubtitle: 'Inactive — suspended',
        ),
        if (vm.isLoadingRoles)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 8.sp(context)),
            child: const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          )
        else
          AppDropdownField<UserRoleOption>(
            label: 'User Role',
            required: true,
            hint: 'Select User Role',
            value: vm.roleOption,
            items: vm.roleOptions,
            itemLabel: (v) => v.roleName,
            onChanged: vm.setRoleOption,
          ),
        if (vm.rolesError != null)
          Padding(
            padding: EdgeInsets.only(bottom: 8.sp(context)),
            child: FormErrorText(vm.rolesError!),
          ),
        AppDropdownField<CompanyOption>(
          label: 'Assign Company / Branch',
          required: true,
          hint: 'Select Company',
          value: vm.companyOption,
          items: UserFormViewModel.companyOptions,
          itemLabel: (v) => v.name,
          onChanged: vm.setCompanyOption,
        ),
        AppTextField(
          label: 'Awards',
          initialValue: vm.awards,
          onChanged: vm.setAwards,
          maxLines: 2,
        ),
        AppTextField(
          label: 'Expertise',
          initialValue: vm.expertise,
          onChanged: vm.setExpertise,
          maxLines: 3,
        ),
        AppTextField(
          label: 'About Us',
          initialValue: vm.aboutUs,
          onChanged: vm.setAboutUs,
          maxLines: 3,
        ),
        AppToggleRow(
          label: 'Show on Website',
          value: vm.showOnWebsite,
          onChanged: vm.setShowOnWebsite,
        ),
      ],
    );
  }
}

class _ContactSection extends StatelessWidget {
  const _ContactSection({required this.vm});
  final UserFormViewModel vm;

  @override
  Widget build(BuildContext context) {
    return CollapsibleSection(
      title: 'Contact Details',
      children: [
        _PhoneField(
          label: 'Mobile Number',
          required: true,
          ext: vm.mobileExt,
          number: vm.mobileNumber,
          onExtChanged: vm.setMobileExt,
          onNumberChanged: vm.setMobileNumber,
        ),
        _PhoneField(
          label: 'WhatsApp Number',
          ext: vm.whatsappExt,
          number: vm.whatsappNumber,
          onExtChanged: vm.setWhatsappExt,
          onNumberChanged: vm.setWhatsappNumber,
        ),
        AppTextField(
          label: 'Email',
          required: true,
          initialValue: vm.email,
          keyboardType: TextInputType.emailAddress,
          onChanged: vm.setEmail,
        ),
      ],
    );
  }
}

class _LocationSection extends StatelessWidget {
  const _LocationSection({required this.vm});
  final UserFormViewModel vm;

  @override
  Widget build(BuildContext context) {
    return CollapsibleSection(
      title: 'Location',
      children: [
        AppTextField(
          label: 'Google Location',
          initialValue: vm.googleLocation,
          onChanged: vm.setGoogleLocation,
        ),
        AppDropdownField<String>(
          label: 'Time Zone',
          hint: 'Select Time Zone',
          value: vm.timeZone,
          items: UserFormViewModel.timeZones,
          itemLabel: (v) => v,
          onChanged: vm.setTimeZone,
        ),
        AppTextField(
          label: 'Address',
          initialValue: vm.address,
          onChanged: vm.setAddress,
          maxLines: 3,
        ),
      ],
    );
  }
}

class _PhoneField extends StatelessWidget {
  const _PhoneField({
    required this.label,
    required this.ext,
    required this.number,
    required this.onExtChanged,
    required this.onNumberChanged,
    this.required = false,
  });

  final String label;
  final String ext;
  final String number;
  final ValueChanged<String> onExtChanged;
  final ValueChanged<String> onNumberChanged;
  final bool required;

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: 16.sp(context)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FieldLabel(label, required: required),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 92.sp(context),
                child: DropdownButtonFormField<String>(
                  initialValue: ext,
                  decoration: appFieldDecoration(context),
                  dropdownColor: cosmic.isLight
                      ? const Color(0xFFF3EAFB)
                      : AppColors.cardTop,
                  icon: Icon(
                    Icons.keyboard_arrow_down,
                    color: cosmic.textMuted,
                    size: 18.sp(context),
                  ),
                  style: TextStyle(color: cosmic.textPrimary, fontSize: 13.5.sp(context)),
                  items: [
                    for (final code in UserFormViewModel.dialCodes)
                      DropdownMenuItem(value: code, child: Text(code)),
                  ],
                  onChanged: (v) => onExtChanged(v ?? ext),
                ),
              ),
              SizedBox(width: 10.sp(context)),
              Expanded(
                child: TextFormField(
                  initialValue: number,
                  onChanged: onNumberChanged,
                  keyboardType: TextInputType.phone,
                  cursorColor: AppColors.primary,
                  style: TextStyle(color: cosmic.textPrimary, fontSize: 14.sp(context)),
                  decoration: appFieldDecoration(context, hint: 'Number'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PhotoPicker extends StatelessWidget {
  const _PhotoPicker({required this.vm});
  final UserFormViewModel vm;

  @override
  Widget build(BuildContext context) {
    final photo = vm.photo;
    return Center(
      child: GestureDetector(
        onTap: vm.pickPhoto,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 108.sp(context),
              height: 108.sp(context),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: photo == null ? AppColors.avatarGradient : null,
                image: photo == null
                    ? null
                    : DecorationImage(
                        image: MemoryImage(photo.bytes),
                        fit: BoxFit.cover,
                      ),
              ),
              child: photo == null
                  ? Icon(
                      Icons.photo_camera_outlined,
                      color: Colors.white,
                      size: 34.sp(context),
                    )
                  : null,
            ),
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                padding: EdgeInsets.all(7.sp(context)),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.3),
                  ),
                ),
                child: Icon(
                  Icons.edit,
                  size: 15.sp(context),
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MediaSection extends StatelessWidget {
  const _MediaSection({required this.vm});
  final UserFormViewModel vm;

  @override
  Widget build(BuildContext context) {
    return CollapsibleSection(
      title: 'Logo & Cover Image',
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _ImageTile(
                label: 'Logo',
                image: vm.logo,
                aspectRatio: 1,
                onTap: vm.pickLogo,
              ),
            ),
            SizedBox(width: 12.sp(context)),
            Expanded(
              flex: 2,
              child: _ImageTile(
                label: 'Profile Cover Image',
                image: vm.coverImage,
                aspectRatio: 2,
                onTap: vm.pickCoverImage,
              ),
            ),
          ],
        ),
        SizedBox(height: 8.sp(context)),
      ],
    );
  }
}

class _ImageTile extends StatelessWidget {
  const _ImageTile({
    required this.label,
    required this.image,
    required this.aspectRatio,
    required this.onTap,
  });

  final String label;
  final PickedImage? image;
  final double aspectRatio;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: 16.sp(context)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FieldLabel(label),
          AspectRatio(
            aspectRatio: aspectRatio,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onTap,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: cosmic.cardStroke),
                  image: image == null
                      ? null
                      : DecorationImage(
                          image: MemoryImage(image!.bytes),
                          fit: BoxFit.cover,
                        ),
                ),
                child: image == null
                    ? Center(
                        child: Icon(
                          Icons.add_photo_alternate_outlined,
                          color: cosmic.textMuted,
                          size: 26.sp(context),
                        ),
                      )
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
