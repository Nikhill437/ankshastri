/// The signed-in user's profile, shown on the Settings screen.
class UserProfile {
  const UserProfile({
    required this.name,
    required this.organization,
    this.role = 'Numerologist',
  });

  final String name;
  final String organization;
  final String role;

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
}
