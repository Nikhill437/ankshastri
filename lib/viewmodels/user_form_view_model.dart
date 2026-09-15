import '../core/base_view_model.dart';
import '../data/models/app_user.dart';
import '../data/repositories/user_repository.dart';

enum UserFormMode { create, edit }

/// ViewModel for the User Registration form — used for both adding a new user
/// and editing an existing one. Holds a flat working copy of every field and
/// persists it through [UserRepository].
class UserFormViewModel extends BaseViewModel {
  UserFormViewModel.create({required this.repository})
      : mode = UserFormMode.create,
        _original = null;

  UserFormViewModel.edit({required this.repository, required AppUser user})
      : mode = UserFormMode.edit,
        _original = user {
    name = user.name;
    username = user.username ?? '';
    email = user.email;
    role = user.role;
    status = user.isActive;
    approvalPrivileges = user.approvalPrivileges;
    dateOfBirth = user.dateOfBirth;
    bloodGroup = user.bloodGroup;
    company = user.company;
    awards = user.awards ?? '';
    mobileExt = user.mobileExt;
    mobileNumber = user.mobileNumber ?? '';
    whatsappExt = user.whatsappExt;
    whatsappNumber = user.whatsappNumber ?? '';
    googleLocation = user.googleLocation ?? '';
    timeZone = user.timeZone;
    address = user.address ?? '';
  }

  final UserRepository repository;
  final UserFormMode mode;
  final AppUser? _original;

  bool get isEdit => mode == UserFormMode.edit;
  String get screenTitle => isEdit ? 'Edit User' : 'User Registration';

  // --- Option lists for the dropdowns -----------------------------------
  static const bloodGroups = ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'];
  static const companies = [
    'Ankshastry Gurukul',
    'Ankshastry Research Wing',
    'Ankshastry Digital',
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
  UserRole? role;
  String? company;
  String awards = '';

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

  // --- Field mutations ------------------------------------------------
  // Text fields clear a stale error banner without a rebuild; the pickers and
  // toggles notify so their control repaints.
  void setName(String v) => _touch(() => name = v);
  void setUsername(String v) => _touch(() => username = v);
  void setAwards(String v) => _touch(() => awards = v);
  void setMobileNumber(String v) => _touch(() => mobileNumber = v);
  void setWhatsappNumber(String v) => _touch(() => whatsappNumber = v);
  void setEmail(String v) => _touch(() => email = v);
  void setGoogleLocation(String v) => _touch(() => googleLocation = v);
  void setAddress(String v) => _touch(() => address = v);

  void setDateOfBirth(DateTime? v) => _set(() => dateOfBirth = v);
  void setBloodGroup(String? v) => _set(() => bloodGroup = v);
  void setApprovalPrivileges(bool v) => _set(() => approvalPrivileges = v);
  void setStatus(bool v) => _set(() => status = v);
  void setRole(UserRole? v) => _set(() => role = v);
  void setCompany(String? v) => _set(() => company = v);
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
    if (role == null) return 'Select a user role.';
    if (company == null || company!.isEmpty) {
      return 'Assign a company / branch.';
    }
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
      role: role!,
      isActive: status,
      joinedOn: _original?.joinedOn ?? DateTime.now(),
      username: username.trim(),
      dateOfBirth: dateOfBirth,
      bloodGroup: bloodGroup,
      approvalPrivileges: approvalPrivileges,
      company: company,
      awards: clean(awards),
      mobileExt: mobileExt,
      mobileNumber: mobileNumber.trim(),
      whatsappExt: whatsappExt,
      whatsappNumber: clean(whatsappNumber),
      googleLocation: clean(googleLocation),
      timeZone: timeZone,
      address: clean(address),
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
          ? await repository.updateUser(composed)
          : await repository.addUser(composed);
      setSuccess();
      return true;
    } catch (e) {
      setError(e);
      return false;
    }
  }
}
