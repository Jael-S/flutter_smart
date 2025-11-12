import 'package:flutter/foundation.dart';
import 'package:flutter_smart/services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final _auth = AuthService();

  Map<String, dynamic>? _user;
  bool _loading = false;
  String? _error;

  Map<String, dynamic>? get user => _user;
  bool get isLoading => _loading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;
  String get role => (_user?['rol'] ?? '').toString();

  Future<void> tryRestoreSession() async {
    try {
      _loading = true;
      notifyListeners();
      final u = await _auth.checkSession();
      _user = u;
    } catch (e) {
      _user = null;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String contrasena) async {
    try {
      _loading = true;
      _error = null;
      notifyListeners();
      final u = await _auth.login(email: email, contrasena: contrasena);
      _user = u;
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _auth.logout();
    _user = null;
    notifyListeners();
  }
}
