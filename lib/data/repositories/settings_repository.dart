import '../../core/storage/token_storage.dart';
import '../models/user_profile.dart';

/// Data-source contract for the Settings screen.
abstract class SettingsRepository {
  Future<UserProfile> getProfile();

  /// Clears the session (drops the stored login response + JWT).
  Future<void> logout();
}

class InMemorySettingsRepository implements SettingsRepository {
  InMemorySettingsRepository({this.tokenStorage});

  /// When present, the profile is read from the stored login response and
  /// [logout] clears it.
  final TokenStorage? tokenStorage;

  @override
  Future<UserProfile> getProfile() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final user = tokenStorage?.readSession()?['user'];
    if (user is Map && user['name'] is String) {
      return UserProfile(
        name: user['name'] as String,
        organization: 'Ankshastry Gurukul',
      );
    }
    return const UserProfile(
      name: 'Kiran Malve',
      organization: 'Ankshastry Gurukul',
    );
  }

  @override
  Future<void> logout() async {
    await tokenStorage?.clear();
  }
}
