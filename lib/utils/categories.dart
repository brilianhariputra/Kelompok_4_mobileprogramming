import 'package:flutter/material.dart';

const expenseCategories = [
  'Kuliner & Minuman',
  'Transportasi',
  'Belanja',
  'Tagihan',
  'Hiburan',
  'Lainnya',
];

const incomeCategories = [
  'Gaji',
  'Bonus',
  'Lainnya',
];

IconData categoryIcon(String category, bool isIncome) {
  switch (category) {
    case 'Kuliner & Minuman':
      return Icons.restaurant;
    case 'Transportasi':
      return Icons.directions_bus;
    case 'Belanja':
      return Icons.shopping_bag;
    case 'Tagihan':
      return Icons.receipt_long;
    case 'Hiburan':
      return Icons.movie_outlined;
    case 'Gaji':
      return Icons.payments;
    case 'Bonus':
      return Icons.card_giftcard;
    default:
      return isIncome ? Icons.add_circle_outline : Icons.remove_circle_outline;
  }
}
