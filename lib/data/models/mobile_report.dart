/// Input for a Mobile Report (Generate Reports › Mobile Report).
class MobileReport {
  const MobileReport({
    required this.name,
    required this.surname,
    this.middleName,
    this.mobileNumbers = const [],
    this.frontCoverLayout = 0,
    this.borderLayout = 0,
  });

  final String name;
  final String? middleName;
  final String surname;
  final List<String> mobileNumbers;

  /// Index into the Front Cover Layout template gallery.
  final int frontCoverLayout;

  /// Index into the Border Layout template gallery.
  final int borderLayout;

  String get fullName => [name, middleName, surname]
      .where((p) => p != null && p.trim().isNotEmpty)
      .join(' ');
}
