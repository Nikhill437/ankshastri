import 'package:flutter/foundation.dart';

/// The lifecycle state a screen can be in while its [BaseViewModel] works.
enum ViewState { idle, busy, success, error }

/// Base class for every ViewModel in the MVVM layer.
///
/// A ViewModel owns the screen's state and the logic that mutates it, talks to
/// repositories for data, and exposes plain getters for the View to render. It
/// never imports `dart:ui` / widgets — the View is the only layer that knows
/// about Flutter widgets.
abstract class BaseViewModel extends ChangeNotifier {
  ViewState _state = ViewState.idle;
  ViewState get state => _state;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool get isBusy => _state == ViewState.busy;
  bool get hasError => _state == ViewState.error;
  bool get isSuccess => _state == ViewState.success;

  bool _disposed = false;

  @protected
  void setBusy() => _setState(ViewState.busy);

  @protected
  void setSuccess() => _setState(ViewState.success);

  @protected
  void setIdle() => _setState(ViewState.idle);

  @protected
  void setError(Object error) =>
      _setState(ViewState.error, error is Exception ? '$error' : error.toString());

  void _setState(ViewState state, [String? message]) {
    _state = state;
    _errorMessage = message;
    notifyListeners();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
