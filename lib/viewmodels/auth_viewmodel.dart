import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/exceptions.dart';
import '../services/auth_service.dart';

/// Modo de uso do aplicativo.
enum AppMode { unknown, signedOut, guest, account }

/// Controla login, cadastro, modo visitante e logout.
class AuthViewModel extends ChangeNotifier {
  static const _guestKey = 'guest_mode';

  final AuthService? _authService;
  StreamSubscription<User?>? _sub;

  AppMode _mode = AppMode.unknown;
  User? _user;
  bool _busy = false;
  String? _error;

  /// [authService] é nulo quando o Firebase não foi configurado; nesse caso
  /// apenas o modo visitante fica disponível.
  AuthViewModel(this._authService) {
    _init();
  }

  AppMode get mode => _mode;
  User? get user => _user;
  bool get busy => _busy;
  String? get error => _error;
  bool get firebaseAvailable => _authService != null;
  bool get isGuest => _mode == AppMode.guest;
  String get displayName => _user?.displayName?.isNotEmpty == true
      ? _user!.displayName!
      : 'Visitante';

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    final guest = prefs.getBool(_guestKey) ?? false;

    if (_authService == null) {
      _mode = guest ? AppMode.guest : AppMode.signedOut;
      notifyListeners();
      return;
    }

    _sub = _authService.authStateChanges().listen((user) {
      _user = user;
      if (user != null) {
        _mode = AppMode.account;
      } else {
        _mode = (prefs.getBool(_guestKey) ?? false)
            ? AppMode.guest
            : AppMode.signedOut;
      }
      notifyListeners();
    });
  }

  Future<bool> signIn(String email, String password) =>
      _run(() => _authService!.signIn(email, password));

  Future<bool> register(String name, String email, String password) =>
      _run(() => _authService!.register(name, email, password));

  Future<void> continueAsGuest() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_guestKey, true);
    _mode = AppMode.guest;
    notifyListeners();
  }

  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_guestKey, false);
    if (_user != null) await _authService?.signOut();
    _user = null;
    _mode = AppMode.signedOut;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<bool> _run(Future<User> Function() action) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      final user = await action();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_guestKey, false);
      _user = user;
      _mode = AppMode.account;
      return true;
    } on AppException catch (e) {
      _error = e.message;
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
