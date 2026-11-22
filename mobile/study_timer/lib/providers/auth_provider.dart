import 'package:flutter/foundation.dart';
import '../api.dart';

class AuthProvider extends ChangeNotifier {
  Map<String, dynamic>? user;
  bool loading = false;
  String? error;

  bool get isLoggedIn => user != null;

  // Au demarrage: si un token existe, on recupere le profil
  Future<void> init() async {
    await Api.instance.loadToken();
    if (!Api.instance.hasToken) return;
    try {
      final r = await Api.instance.dio.get('/api/users/profile');
      user = Map<String, dynamic>.from(r.data);
    } catch (_) {
      await Api.instance.setToken(null);
    }
  }

  Future<bool> login(String email, String password) =>
      _auth('/api/auth/login', {'email': email, 'password': password});

  Future<bool> register(Map<String, dynamic> data) =>
      _auth('/api/auth/register', data);

  Future<bool> _auth(String path, Map<String, dynamic> body) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final r = await Api.instance.dio.post(path, data: body);
      await Api.instance.setToken(r.data['token']);
      user = Map<String, dynamic>.from(r.data['user']);
      loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      error = errorMessage(e);
      loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> refreshProfile() async {
    try {
      final r = await Api.instance.dio.get('/api/users/profile');
      user = Map<String, dynamic>.from(r.data);
      notifyListeners();
    } catch (_) {}
  }

  Future<String?> updateProfile(Map<String, dynamic> data) async {
    try {
      final r = await Api.instance.dio.put('/api/users/profile', data: data);
      user = Map<String, dynamic>.from(r.data);
      notifyListeners();
      return null;
    } catch (e) {
      return errorMessage(e);
    }
  }

  Future<void> logout() async {
    await Api.instance.setToken(null);
    user = null;
    notifyListeners();
  }
}

