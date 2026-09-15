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

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.isActive,
    required this.joinedOn,
    this.username,
    this.dateOfBirth,
    this.bloodGroup,
    this.approvalPrivileges = false,
    this.company,
    this.awards,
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

  // --- Registration details ------------------------------------------------
  final String? username;
  final DateTime? dateOfBirth;
  final String? bloodGroup;
  final bool approvalPrivileges;
  final String? company;
  final String? awards;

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
    String? username,
    DateTime? dateOfBirth,
    String? bloodGroup,
    bool? approvalPrivileges,
    String? company,
    String? awards,
    String? mobileExt,
    String? mobileNumber,
    String? whatsappExt,
    String? whatsappNumber,
    String? googleLocation,
    String? timeZone,
    String? address,
  }) =>
      AppUser(
        id: id ?? this.id,
        name: name ?? this.name,
        email: email ?? this.email,
        role: role ?? this.role,
        isActive: isActive ?? this.isActive,
        joinedOn: joinedOn ?? this.joinedOn,
        username: username ?? this.username,
        dateOfBirth: dateOfBirth ?? this.dateOfBirth,
        bloodGroup: bloodGroup ?? this.bloodGroup,
        approvalPrivileges: approvalPrivileges ?? this.approvalPrivileges,
        company: company ?? this.company,
        awards: awards ?? this.awards,
        mobileExt: mobileExt ?? this.mobileExt,
        mobileNumber: mobileNumber ?? this.mobileNumber,
        whatsappExt: whatsappExt ?? this.whatsappExt,
        whatsappNumber: whatsappNumber ?? this.whatsappNumber,
        googleLocation: googleLocation ?? this.googleLocation,
        timeZone: timeZone ?? this.timeZone,
        address: address ?? this.address,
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
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role.name,
        'isActive': isActive,
        'joinedOn': joinedOn.toIso8601String(),
        'username': username,
        'dateOfBirth': dateOfBirth?.toIso8601String(),
        'bloodGroup': bloodGroup,
        'approvalPrivileges': approvalPrivileges,
        'company': company,
        'awards': awards,
        'mobileExt': mobileExt,
        'mobileNumber': mobileNumber,
        'whatsappExt': whatsappExt,
        'whatsappNumber': whatsappNumber,
        'googleLocation': googleLocation,
        'timeZone': timeZone,
        'address': address,
      };
}
