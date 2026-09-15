import '../core/base_view_model.dart';
import '../data/models/user_profile.dart';
import '../data/repositories/settings_repository.dart';

/// The account rows shown on the Settings screen. The View supplies each row's
/// icon and label.
enum SettingsAction { editProfile, privacySecurity, notifications }

/// ViewModel for the Settings screen.
class SettingsViewModel extends BaseViewModel {
  SettingsViewModel({required this.repository});

  final SettingsRepository repository;

  UserProfile? _profile;
  bool _isLoggingOut = false;
  bool _loggedOut = false;

  UserProfile? get profile => _profile;
  bool get isLoggingOut => _isLoggingOut;
  bool get loggedOut => _loggedOut;

  static const accountActions = SettingsAction.values;

  Future<void> load() async {
    setBusy();
    try {
      _profile = await repository.getProfile();
      setSuccess();
    } catch (e) {
      setError(e);
    }
  }

  Future<bool> logout() async {
    _isLoggingOut = true;
    notifyListeners();
    try {
      await repository.logout();
      _loggedOut = true;
      return true;
    } catch (_) {
      return false;
    } finally {
      _isLoggingOut = false;
      notifyListeners();
    }
  }
}
