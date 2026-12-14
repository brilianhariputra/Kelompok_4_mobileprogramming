import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

import '../services/auth_service.dart';

class AuthController extends GetxController {
  static const _tokenKey = 'auth_token';
  static const _emailKey = 'auth_email';

  final _storage = const FlutterSecureStorage();
  final _service = AuthService();

  final isLoading = false.obs;
  final email = ''.obs;
  String? _token;

  bool get isLoggedIn => _token != null;

  Future<void> loadSession() async {
    try {
      _token = await _storage.read(key: _tokenKey);
      email.value = await _storage.read(key: _emailKey) ?? '';
    } catch (_) {
      _token = null;
    }
  }

  Future<void> login(String inputEmail, String password) {
    return _authenticate(
      inputEmail,
      () => _service.login(inputEmail, password),
      'Login gagal',
      'Login berhasil',
    );
  }

  Future<void> register(String inputEmail, String password) {
    return _authenticate(
      inputEmail,
      () => _service.register(inputEmail, password),
      'Pendaftaran gagal',
      'Pendaftaran berhasil',
    );
  }

  Future<void> _authenticate(
    String inputEmail,
    Future<String> Function() request,
    String errorTitle,
    String successTitle,
  ) async {
    if (isLoading.value) return;
    isLoading.value = true;

    try {
      final token = await request();
      await _storage.write(key: _tokenKey, value: token);
      await _storage.write(key: _emailKey, value: inputEmail);
      _token = token;
      email.value = inputEmail;
      Get.offAllNamed('/home');
      _showSuccess(successTitle);
    } on AuthException catch (e) {
      _showError(errorTitle, e.message);
    } catch (_) {
      _showError(errorTitle, 'Token tidak bisa disimpan di perangkat ini.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _emailKey);
    _token = null;
    email.value = '';
    Get.offAllNamed('/login');
  }

  void _showSuccess(String title) {
    Get.snackbar(
      title,
      'Selamat datang di SIMKAS',
      backgroundColor: const Color(0xFFDCFCE7),
      colorText: const Color(0xFF14532D),
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 5),
    );
  }

  void _showError(String title, String message) {
    Get.snackbar(
      title,
      message,
      backgroundColor: const Color(0xFFFFDAD6),
      colorText: const Color(0xFF93000A),
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 4),
    );
  }
}
