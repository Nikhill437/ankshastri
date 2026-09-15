import '../core/base_view_model.dart';
import '../data/models/auth_session.dart';
import '../data/repositories/auth_repository.dart';

/// ViewModel for the Login screen. Owns the form fields and drives the
/// loading / success / error states around [AuthRepository.login].
class LoginViewModel extends BaseViewModel {
  LoginViewModel({required this.repository});

  final AuthRepository repository;

  String email = '';
  String password = '';
  bool _obscurePassword = true;

  bool get obscurePassword => _obscurePassword;

  AuthSession? _session;
  AuthSession? get session => _session;

  void setEmail(String value) => _touch(() => email = value);
  void setPassword(String value) => _touch(() => password = value);

  void toggleObscurePassword() {
    _obscurePassword = !_obscurePassword;
    notifyListeners();
  }

  void _touch(void Function() mutate) {
    mutate();
    if (hasError) setIdle();
  }

  String? get validationError {
    if (email.trim().isEmpty) return 'Enter your email or username.';
    if (password.isEmpty) return 'Enter your password.';
    return null;
  }

  Future<bool> login() async {
    final error = validationError;
    if (error != null) {
      setError(error);
      return false;
    }
    setBusy();
    try {
      _session = await repository.login(
        email: email.trim(),
        password: password,
      );
      setSuccess();
      return true;
    } catch (e) {
      setError(e);
      return false;
    }
  }
}
