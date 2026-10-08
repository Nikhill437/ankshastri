import 'package:image_picker/image_picker.dart';

import '../core/base_view_model.dart';
import '../data/models/app_user.dart';
import '../data/models/picked_image.dart';
import '../data/repositories/lookup_repository.dart';
import '../data/repositories/user_repository.dart';

enum UserFormMode { create, edit }

/// ViewModel for the User Registration form — used for both adding a new user
/// and editing an existing one. Holds a flat working copy of every field and
/// persists it through [UserRepository].
class UserFormViewModel extends BaseViewModel {
  UserFormViewModel.create({
    required this.repository,
    required this.lookupRepository,
  })  : mode = UserFormMode.create,
        _original = null;

  UserFormViewModel.edit({
    required this.repository,
    required this.lookupRepository,
    required AppUser user,
  })  : mode = UserFormMode.edit,
        _original = user {
    name = user.name;
    username = user.username ?? '';
    email = user.email;
    status = user.isActive;
    approvalPrivileges = user.approvalPrivileges;
    dateOfBirth = user.dateOfBirth;
    bloodGroup = user.bloodGroup;
    if (user.companyId != null) {
      for (final option in companyOptions) {
        if (option.id == user.companyId) {
          companyOption = option;
          break;
        }
      }
    }
    awards = user.awards ?? '';
    expertise = user.expertise ?? '';
    aboutUs = user.aboutUs ?? '';
    showOnWebsite = user.showOnWebsite;
    mobileExt = user.mobileExt;
    mobileNumber = user.mobileNumber ?? '';
    whatsappExt = user.whatsappExt;
    whatsappNumber = user.whatsappNumber ?? '';
    googleLocation = user.googleLocation ?? '';
    timeZone = user.timeZone;
    address = user.address ?? '';
  }

  final UserRepository repository;
  final LookupRepository lookupRepository;
  final UserFormMode mode;
  final AppUser? _original;

  bool get isEdit => mode == UserFormMode.edit;
  String get screenTitle => isEdit ? 'Edit User' : 'User Registration';

  // --- Option lists for the dropdowns -----------------------------------
  static const bloodGroups = ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'];

  /// Placeholder ids until a real companies lookup API exists (see
  /// [CompanyOption]).
  static const companyOptions = [
    CompanyOption(id: 1, name: 'Ankshastry Gurukul'),
    CompanyOption(id: 2, name: 'Ankshastry Research Wing'),
    CompanyOption(id: 3, name: 'Ankshastry Digital'),
  ];
  static const dialCodes = ['+91', '+1', '+44', '+61', '+971'];
  static const timeZones = [
    'Asia/Kolkata (IST)',
    'Asia/Dubai (GST)',
    'Asia/Singapore (SGT)',
    'Europe/London (GMT)',
    'America/New_York (EST)',
  ];

  // --- User Registration ----------------------------------------------
  String name = '';
  String username = '';
  DateTime? dateOfBirth;
  String? bloodGroup;
  bool approvalPrivileges = false;
  bool status = true;
  UserRoleOption? roleOption;
  CompanyOption? companyOption;
  String awards = '';
  String expertise = '';
  String aboutUs = '';
  bool showOnWebsite = true;

  List<UserRoleOption> _roleOptions = const [];
  bool _isLoadingRoles = false;
  String? _rolesError;

  List<UserRoleOption> get roleOptions => _roleOptions;
  bool get isLoadingRoles => _isLoadingRoles;
  String? get rolesError => _rolesError;

  /// Loads `/lookups/userRole/list` for the "User Role" dropdown. In edit
  /// mode, preselects the option matching the user's existing `roleId`
  /// (there's nothing to match against for users saved before this lookup
  /// existed, so the field is simply left unselected for those).
  Future<void> loadUserRoles() async {
    _isLoadingRoles = true;
    _rolesError = null;
    notifyListeners();
    try {
      _roleOptions = await lookupRepository.getUserRoles();
      final originalRoleId = _original?.roleId;
      if (originalRoleId != null) {
        for (final option in _roleOptions) {
          if (option.roleId == originalRoleId) {
            roleOption = option;
            break;
          }
        }
      }
    } catch (e) {
      _rolesError = e is Exception ? '$e' : e.toString();
    } finally {
      _isLoadingRoles = false;
      notifyListeners();
    }
  }

  // --- Contact Details ----------------------------------------------
  String mobileExt = '+91';
  String mobileNumber = '';
  String whatsappExt = '+91';
  String whatsappNumber = '';
  String email = '';

  // --- Location ----------------------------------------------------
  String googleLocation = '';
  String? timeZone;
  String address = '';

  AppUser? _saved;
  AppUser? get saved => _saved;

  // --- Photo / Logo / Cover image --------------------------------------
  // Held in memory only until save(); `null` means "unchanged" in edit mode
  // so an update only sends whichever image the user actually picked, per
  // the API's "only send updated image fields" note.
  PickedImage? photo;
  PickedImage? logo;
  PickedImage? coverImage;

  final ImagePicker _imagePicker = ImagePicker();

  Future<void> pickPhoto() async {
    final picked = await _pickImage();
    if (picked != null) _set(() => photo = picked);
  }

  Future<void> pickLogo() async {
    final picked = await _pickImage();
    if (picked != null) _set(() => logo = picked);
  }

  Future<void> pickCoverImage() async {
    final picked = await _pickImage();
    if (picked != null) _set(() => coverImage = picked);
  }

  Future<PickedImage?> _pickImage() async {
    final file = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (file == null) return null;
    return PickedImage(bytes: await file.readAsBytes(), filename: file.name);
  }

  // --- Field mutations ------------------------------------------------
  // Text fields clear a stale error banner without a rebuild; the pickers and
  // toggles notify so their control repaints.
  void setName(String v) => _touch(() => name = v);
  void setUsername(String v) => _touch(() => username = v);
  void setAwards(String v) => _touch(() => awards = v);
  void setExpertise(String v) => _touch(() => expertise = v);
  void setAboutUs(String v) => _touch(() => aboutUs = v);
  void setMobileNumber(String v) => _touch(() => mobileNumber = v);
  void setWhatsappNumber(String v) => _touch(() => whatsappNumber = v);
  void setEmail(String v) => _touch(() => email = v);
  void setGoogleLocation(String v) => _touch(() => googleLocation = v);
  void setAddress(String v) => _touch(() => address = v);

  void setDateOfBirth(DateTime? v) => _set(() => dateOfBirth = v);
  void setBloodGroup(String? v) => _set(() => bloodGroup = v);
  void setApprovalPrivileges(bool v) => _set(() => approvalPrivileges = v);
  void setStatus(bool v) => _set(() => status = v);
  void setShowOnWebsite(bool v) => _set(() => showOnWebsite = v);
  void setRoleOption(UserRoleOption? v) => _set(() => roleOption = v);
  void setCompanyOption(CompanyOption? v) => _set(() => companyOption = v);
  void setMobileExt(String v) => _set(() => mobileExt = v);
  void setWhatsappExt(String v) => _set(() => whatsappExt = v);
  void setTimeZone(String? v) => _set(() => timeZone = v);

  void _touch(void Function() mutate) {
    mutate();
    if (hasError) setIdle();
  }

  void _set(void Function() mutate) {
    mutate();
    if (hasError) {
      setIdle();
    } else {
      notifyListeners();
    }
  }

  String? get validationError {
    if (name.trim().isEmpty) return 'Name is required.';
    if (username.trim().isEmpty) return 'User name is required.';
    if (roleOption == null) return 'Select a user role.';
    if (companyOption == null) return 'Assign a company / branch.';
    if (mobileNumber.trim().isEmpty) return 'Mobile number is required.';
    final e = email.trim();
    if (e.isEmpty || !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(e)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  AppUser _compose() {
    String? clean(String v) => v.trim().isEmpty ? null : v.trim();
    return AppUser(
      id: _original?.id ?? '',
      name: name.trim(),
      email: email.trim(),
      // `role` is the legacy placeholder enum used by the User List's
      // filters/badges — unrelated to this form's real role selection, which
      // is carried in [roleId]/[roleName] below.
      role: _original?.role ?? UserRole.member,
      isActive: status,
      joinedOn: _original?.joinedOn ?? DateTime.now(),
      roleId: roleOption?.roleId,
      roleName: roleOption?.roleName,
      username: username.trim(),
      dateOfBirth: dateOfBirth,
      bloodGroup: bloodGroup,
      approvalPrivileges: approvalPrivileges,
      company: companyOption?.name,
      companyId: companyOption?.id,
      awards: clean(awards),
      expertise: clean(expertise),
      aboutUs: clean(aboutUs),
      showOnWebsite: showOnWebsite,
      mobileExt: mobileExt,
      mobileNumber: mobileNumber.trim(),
      whatsappExt: whatsappExt,
      whatsappNumber: clean(whatsappNumber),
      googleLocation: clean(googleLocation),
      timeZone: timeZone,
      address: clean(address),
      password: _original?.password ?? ''
    );
  }

  Future<bool> save() async {
    final error = validationError;
    if (error != null) {
      setError(error);
      return false;
    }
    setBusy();
    try {
      final composed = _compose();
      _saved = isEdit
          ? await repository.updateUser(
              composed,
              photo: photo,
              logo: logo,
              coverImage: coverImage,
            )
          : await repository.addUser(
              composed,
              photo: photo,
              logo: logo,
              coverImage: coverImage,
            );
      setSuccess();
      return true;
    } catch (e) {
      setError(e);
      return false;
    }
  }
}
