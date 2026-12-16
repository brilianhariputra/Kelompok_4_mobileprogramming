import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'controllers/auth_controller.dart';
import 'controllers/transaction_controller.dart';
import 'middlewares/auth_middleware.dart';
import 'theme/app_theme.dart';
import 'views/add_transaction_view.dart';
import 'views/home_view.dart';
import 'views/login_view.dart';
import 'views/register_view.dart';
import 'views/welcome_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();


  await GetStorage.init();

  final auth = Get.put(AuthController(), permanent: true);
  await auth.loadSession();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'SIMKAS',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: Get.find<AuthController>().isLoggedIn ? '/home' : '/welcome',
      getPages: [
        GetPage(
          name: '/welcome',
          page: () => const WelcomeView(),
          middlewares: [GuestMiddleware()],
        ),
        GetPage(
          name: '/login',
          page: () => const LoginView(),
          middlewares: [GuestMiddleware()],
        ),
        GetPage(
          name: '/register',
          page: () => const RegisterView(),
          middlewares: [GuestMiddleware()],
        ),
        GetPage(
          name: '/home',
          page: () => const HomeView(),
          middlewares: [AuthMiddleware()],
          binding: BindingsBuilder(() {
            Get.lazyPut<TransactionController>(() => TransactionController());
          }),
        ),
        GetPage(
          name: '/transaksi/tambah',
          page: () => const AddTransactionView(),
          middlewares: [AuthMiddleware()],
        ),
      ],
    );
  }
}
