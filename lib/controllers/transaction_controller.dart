import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../models/transaction_item.dart';
import 'auth_controller.dart';

class TransactionController extends GetxController {
  final _box = GetStorage();
  final items = <TransactionItem>[].obs;

  // Data dipisah per akun supaya tidak tercampur saat ganti user.
  String get _key => 'transactions_${Get.find<AuthController>().email.value}';

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  void _load() {
    try {
      final raw = _box.read(_key);
      if (raw is List) {
        final list = raw
            .map((e) => TransactionItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
        items.assignAll(list);
      }
    } catch (_) {
      items.clear();
    }
  }

  int get totalIncome =>
      items.where((t) => t.isIncome).fold(0, (sum, t) => sum + t.amount);

  int get totalExpense =>
      items.where((t) => !t.isIncome).fold(0, (sum, t) => sum + t.amount);

  int get balance => totalIncome - totalExpense;

  void add(TransactionItem item) {
    items.add(item);
    items.sort((a, b) => b.date.compareTo(a.date));
    _box.write(_key, items.map((t) => t.toJson()).toList());
  }
}
