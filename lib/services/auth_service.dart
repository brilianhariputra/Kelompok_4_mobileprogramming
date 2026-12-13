import 'dart:convert';

import 'package:http/http.dart' as http;

/// API sementara (reqres.in). Di pertemuan 14 cukup file ini yang diganti.
class AuthService {
  static const _baseUrl = 'https://reqres.in/api';

  Future<String> login(String email, String password) {
    return _requestToken('login', email, password);
  }

  Future<String> register(String email, String password) {
    return _requestToken('register', email, password);
  }

  Future<String> _requestToken(
    String path,
    String email,
    String password,
  ) async {
    final http.Response response;
    try {
      response = await http
          .post(
            Uri.parse('$_baseUrl/$path'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(const Duration(seconds: 15));
    } catch (_) {
      throw AuthException(
        'Tidak bisa terhubung ke server. Periksa koneksi internet.',
      );
    }

    dynamic body;
    try {
      body = jsonDecode(response.body);
    } catch (_) {
      body = null;
    }

    if (response.statusCode == 200 && body is Map && body['token'] != null) {
      return body['token'].toString();
    }

    if (response.statusCode == 400) {
      throw AuthException(
        path == 'login'
            ? 'Email atau kata sandi salah'
            : 'Pendaftaran ditolak. reqres hanya menerima email contohnya.',
      );
    }

    if (response.statusCode == 429) {
      throw AuthException('Terlalu banyak permintaan. Coba lagi nanti.');
    }

    throw AuthException('Server bermasalah (kode ${response.statusCode})');
  }
}

class AuthException implements Exception {
  AuthException(this.message);

  final String message;
}
