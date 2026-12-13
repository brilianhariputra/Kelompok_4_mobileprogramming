import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';

/// Halaman privat: tanpa token, dialihkan ke Login.
class AuthMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    return Get.find<AuthController>().isLoggedIn
        ? null
        : const RouteSettings(name: '/login');
  }
}

/// Halaman tamu: kalau sudah login, dialihkan ke Home.
class GuestMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    return Get.find<AuthController>().isLoggedIn
        ? const RouteSettings(name: '/home')
        : null;
  }
}
