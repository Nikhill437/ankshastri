import '../models/app_user.dart';

/// Data-source contract for users. Swap [InMemoryUserRepository] for a REST or
/// Firestore implementation later without touching the ViewModel or View.
abstract class UserRepository {
  Future<List<AppUser>> getUsers();

  /// Persists a brand-new user (assigning its id) and returns the stored copy.
  Future<AppUser> addUser(AppUser user);

  /// Persists an edited user and returns the stored copy.
  Future<AppUser> updateUser(AppUser user);
}

/// Fake repository backed by a mutable seed list and an artificial delay, so the
/// UI's loading / empty / error states are all reachable during development.
class InMemoryUserRepository implements UserRepository {
  final List<AppUser> _users = List<AppUser>.of(_seed);

  @override
  Future<List<AppUser>> getUsers() async {
    await Future<void>.delayed(const Duration(milliseconds: 650));
    return List<AppUser>.unmodifiable(_users);
  }

  @override
  Future<AppUser> addUser(AppUser user) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final created = user.copyWith(
      id: 'u${DateTime.now().millisecondsSinceEpoch}',
    );
    _users.insert(0, created);
    return created;
  }

  @override
  Future<AppUser> updateUser(AppUser user) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final index = _users.indexWhere((u) => u.id == user.id);
    if (index == -1) {
      throw Exception('User "${user.id}" no longer exists.');
    }
    _users[index] = user;
    return user;
  }

  static final List<AppUser> _seed = [
    AppUser(
      id: 'u1',
      name: 'Kiran Malve',
      email: 'kiran@ankshastry.com',
      role: UserRole.admin,
      isActive: true,
      joinedOn: DateTime(2023, 2, 11),
    ),
    AppUser(
      id: 'u2',
      name: 'Ananya Deshpande',
      email: 'ananya.d@ankshastry.com',
      role: UserRole.astrologer,
      isActive: true,
      joinedOn: DateTime(2023, 6, 4),
    ),
    AppUser(
      id: 'u3',
      name: 'Rohan Iyer',
      email: 'rohan.iyer@ankshastry.com',
      role: UserRole.astrologer,
      isActive: true,
      joinedOn: DateTime(2024, 1, 19),
    ),
    AppUser(
      id: 'u4',
      name: 'Meera Nair',
      email: 'meera.nair@ankshastry.com',
      role: UserRole.staff,
      isActive: false,
      joinedOn: DateTime(2024, 3, 28),
    ),
    AppUser(
      id: 'u5',
      name: 'Sahil Kapoor',
      email: 'sahil.k@gmail.com',
      role: UserRole.member,
      isActive: true,
      joinedOn: DateTime(2024, 8, 2),
    ),
    AppUser(
      id: 'u6',
      name: 'Priya Sharma',
      email: 'priya.sharma@gmail.com',
      role: UserRole.member,
      isActive: true,
      joinedOn: DateTime(2025, 1, 15),
    ),
    AppUser(
      id: 'u7',
      name: 'Vikram Rao',
      email: 'vikram.rao@outlook.com',
      role: UserRole.member,
      isActive: false,
      joinedOn: DateTime(2025, 4, 9),
    ),
    AppUser(
      id: 'u8',
      name: 'Fatima Sheikh',
      email: 'fatima.sheikh@gmail.com',
      role: UserRole.member,
      isActive: true,
      joinedOn: DateTime(2025, 7, 21),
    ),
  ];
}
