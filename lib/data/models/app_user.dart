/// A user of the Ankshastry platform, shown in the User List screen.
enum UserRole { admin, astrologer, staff, member }

extension UserRoleLabel on UserRole {
  String get label => switch (this) {
        UserRole.admin => 'Admin',
        UserRole.astrologer => 'Astrologer',
        UserRole.staff => 'Staff',
        UserRole.member => 'Member',
      };
}

/// One entry from `/lookups/userRole/list`, used by the "User Role" dropdown
/// on the User Registration form.
class UserRoleOption {
  const UserRoleOption({required this.roleId, required this.roleName});

  final int roleId;
  final String roleName;

  factory UserRoleOption.fromApiJson(Map<String, dynamic> json) =>
      UserRoleOption(
        roleId: json['roleID'] as int,
        roleName: json['roleName'] as String? ?? '',
      );
}

/// An entry for the "Assign Company / Branch" dropdown. There's no companies
/// lookup API yet, so these ids are a placeholder static list (see
/// [UserFormViewModel.companyOptions]) — swap this for a real lookup, the
/// same way [UserRoleOption] replaced the old static role list, once one
/// exists.
class CompanyOption {
  const CompanyOption({required this.id, required this.name});

  final int id;
  final String name;
}

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.isActive,
    required this.joinedOn,
    required this.password,
    this.roleId,
    this.roleName,
    this.username,
    this.dateOfBirth,
    this.bloodGroup,
    this.approvalPrivileges = false,
    this.company,
    this.companyId,
    this.awards,
    this.expertise,
    this.aboutUs,
    this.showOnWebsite = true,
    this.mobileExt = '+91',
    this.mobileNumber,
    this.whatsappExt = '+91',
    this.whatsappNumber,
    this.googleLocation,
    this.timeZone,
    this.address,
  });

  final String id;
  final String name;
  final String email;
  final UserRole role;
  final bool isActive;
  final DateTime joinedOn;
  final String password;
  /// The real role from `/lookups/userRole/list`, set when the user was
  /// created/edited through the form. `null` for rows without that info yet
  /// (e.g. seeded fake data); [role] remains the legacy placeholder used for
  /// the User List's filters/badges.
  final int? roleId;
  final String? roleName;

  // --- Registration details ------------------------------------------------
  final String? username;
  final DateTime? dateOfBirth;
  final String? bloodGroup;
  final bool approvalPrivileges;

  /// Display name of the assigned company/branch, from the static
  /// [UserFormViewModel.companyOptions] list. [companyId] is what's actually
  /// sent to the API.
  final String? company;
  final int? companyId;
  final String? awards;
  final String? expertise;
  final String? aboutUs;
  final bool showOnWebsite;

  // --- Contact details ---------------------------------------------------
  final String mobileExt;
  final String? mobileNumber;
  final String whatsappExt;
  final String? whatsappNumber;

  // --- Location --------------------------------------------------------
  final String? googleLocation;
  final String? timeZone;
  final String? address;

  /// Up to two uppercase letters for the avatar.
  String get initials {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      final p = parts.first;
      return (p.length >= 2 ? p.substring(0, 2) : p).toUpperCase();
    }
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  AppUser copyWith({
    String? id,
    String? name,
    String? email,
    UserRole? role,
    bool? isActive,
    DateTime? joinedOn,
    int? roleId,
    String? roleName,
    String? username,
    DateTime? dateOfBirth,
    String? bloodGroup,
    bool? approvalPrivileges,
    String? company,
    int? companyId,
    String? awards,
    String? expertise,
    String? aboutUs,
    bool? showOnWebsite,
    String? mobileExt,
    String? mobileNumber,
    String? whatsappExt,
    String? whatsappNumber,
    String? googleLocation,
    String? timeZone,
    String? address,
    String? password,
  }) =>
      AppUser(
        id: id ?? this.id,
        name: name ?? this.name,
        email: email ?? this.email,
        role: role ?? this.role,
        isActive: isActive ?? this.isActive,
        joinedOn: joinedOn ?? this.joinedOn,
        roleId: roleId ?? this.roleId,
        roleName: roleName ?? this.roleName,
        username: username ?? this.username,
        dateOfBirth: dateOfBirth ?? this.dateOfBirth,
        bloodGroup: bloodGroup ?? this.bloodGroup,
        approvalPrivileges: approvalPrivileges ?? this.approvalPrivileges,
        company: company ?? this.company,
        companyId: companyId ?? this.companyId,
        awards: awards ?? this.awards,
        expertise: expertise ?? this.expertise,
        aboutUs: aboutUs ?? this.aboutUs,
        showOnWebsite: showOnWebsite ?? this.showOnWebsite,
        mobileExt: mobileExt ?? this.mobileExt,
        mobileNumber: mobileNumber ?? this.mobileNumber,
        whatsappExt: whatsappExt ?? this.whatsappExt,
        whatsappNumber: whatsappNumber ?? this.whatsappNumber,
        googleLocation: googleLocation ?? this.googleLocation,
        timeZone: timeZone ?? this.timeZone,
        address: address ?? this.address,
        password: password ?? this.password
      );

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: json['id'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        role: UserRole.values.byName(json['role'] as String),
        isActive: json['isActive'] as bool? ?? true,
        joinedOn: DateTime.parse(json['joinedOn'] as String),
        username: json['username'] as String?,
        dateOfBirth: json['dateOfBirth'] == null
            ? null
            : DateTime.parse(json['dateOfBirth'] as String),
        bloodGroup: json['bloodGroup'] as String?,
        approvalPrivileges: json['approvalPrivileges'] as bool? ?? false,
        company: json['company'] as String?,
        awards: json['awards'] as String?,
        mobileExt: json['mobileExt'] as String? ?? '+91',
        mobileNumber: json['mobileNumber'] as String?,
        whatsappExt: json['whatsappExt'] as String? ?? '+91',
        whatsappNumber: json['whatsappNumber'] as String?,
        googleLocation: json['googleLocation'] as String?,
        timeZone: json['timeZone'] as String?,
        address: json['address'] as String?,
        password: json['password'] as String,    
      );

  /// Parses one row of the `/users/list` response.
  ///
  /// The API returns numeric role codes (`roleID`, `userRole`, `roleOfUser`)
  /// with no documented mapping to [UserRole] yet, so every API-sourced user
  /// defaults to [UserRole.member] until that mapping is confirmed with the
  /// backend team.
  factory AppUser.fromApiJson(Map<String, dynamic> json) => AppUser(
        id: '${json['adminID']}',
        name: json['name'] as String? ?? '',
        email: (json['email'] as String?) ?? (json['userName'] as String?) ?? '',
        role: UserRole.member,
        isActive: json['status'] == 'active',
        joinedOn: DateTime.tryParse(json['created_date'] as String? ?? '') ??
            DateTime.now(),
        // The list endpoint gives the id but not the role's display name —
        // that comes from `/lookups/userRole/list`, resolved by the form.
        roleId: json['roleID'] as int?,
        username: json['userName'] as String?,
        dateOfBirth: json['dateOfBirth'] == null
            ? null
            : DateTime.tryParse(json['dateOfBirth'] as String),
        bloodGroup: json['blood_group'] as String?,
        approvalPrivileges: json['is_approver'] == 'yes',
        // `company_id` comes back as a string (e.g. "1") on this endpoint.
        companyId: int.tryParse('${json['company_id'] ?? ''}'),
        awards: json['awards'] as String?,
        expertise: json['Expertise'] as String?,
        aboutUs: json['about_us'] as String?,
        showOnWebsite: json['show_on_website'] == null
            ? true
            : json['show_on_website'] == 'yes',
        mobileNumber: json['contactNo'] as String?,
        whatsappNumber: json['whatsappNo'] as String?,
        googleLocation: json['google_location'] as String?,
        timeZone: json['time_zone'] as String?,
        address: json['address'] as String?, 
        password: json['password'] as String,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role.name,
        'isActive': isActive,
        'joinedOn': joinedOn.toIso8601String(),
        'roleId': roleId,
        'roleName': roleName,
        'username': username,
        'dateOfBirth': dateOfBirth?.toIso8601String(),
        'bloodGroup': bloodGroup,
        'approvalPrivileges': approvalPrivileges,
        'company': company,
        'companyId': companyId,
        'awards': awards,
        'expertise': expertise,
        'aboutUs': aboutUs,
        'showOnWebsite': showOnWebsite,
        'mobileExt': mobileExt,
        'mobileNumber': mobileNumber,
        'whatsappExt': whatsappExt,
        'whatsappNumber': whatsappNumber,
        'googleLocation': googleLocation,
        'timeZone': timeZone,
        'address': address,
      };
}
