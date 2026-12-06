import 'package:flutter/material.dart';
import '../models/transaction_item.dart';

class CategoryMeta {
  final String name;
  final IconData icon;
  final Color color;

  const CategoryMeta({
    required this.name,
    required this.icon,
    required this.color,
  });
}

class AppCategories {
  // Quiet Luxury Light & Dark adaptive accents
  static const Color emerald = Color(0xFF4A7C6F);
  static const Color emeraldDark = Color(0xFF6BA392);
  static const Color teal = Color(0xFF5A8A88);
  static const Color amber = Color(0xFFC49A45);
  static const Color amberDark = Color(0xFFD4AF6A);
  static const Color coral = Color(0xFFC96A50);
  static const Color coralDark = Color(0xFFE08268);

  // Quiet Luxury surfaces & borders
  static const Color lightBg = Color(0xFFFAF9F6);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE6E4DD);
  static const Color lightTextPrimary = Color(0xFF1F2421);
  static const Color lightTextSecondary = Color(0xFF6E716A);
  static const Color lightNavPill = Color(0xFFE3ECE8);

  static const Color darkBg = Color(0xFF161614);
  static const Color darkSurface = Color(0xFF1F1E1B);
  static const Color darkBorder = Color(0xFF32302B);
  static const Color darkTextPrimary = Color(0xFFF3F1EC);
  static const Color darkTextSecondary = Color(0xFF9C988E);
  static const Color darkNavPill = Color(0xFF2B332F);

  static Color incomeColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? emeraldDark : emerald;

  static Color expenseColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? coralDark : coral;

  static Color savingColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? amberDark : amber;

  static Color borderColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkBorder : lightBorder;

  static const List<CategoryMeta> salaryCategories = [
    CategoryMeta(name: 'Gaji Pokok', icon: Icons.payments_rounded, color: emerald),
    CategoryMeta(name: 'Tunjangan', icon: Icons.workspace_premium_rounded, color: Color(0xFF059669)),
    CategoryMeta(name: 'Bonus Gaji', icon: Icons.card_giftcard_rounded, color: Color(0xFF34D399)),
    CategoryMeta(name: 'Lainnya', icon: Icons.account_balance_wallet_rounded, color: teal),
  ];

  static const List<CategoryMeta> otherIncomeCategories = [
    CategoryMeta(name: 'Hasil Jualan', icon: Icons.storefront_rounded, color: teal),
    CategoryMeta(name: 'Freelance', icon: Icons.laptop_mac_rounded, color: Color(0xFF14B8A6)),
    CategoryMeta(name: 'Bonus / Hadiah', icon: Icons.redeem_rounded, color: Color(0xFF2DD4BF)),
    CategoryMeta(name: 'Lainnya', icon: Icons.attach_money_rounded, color: emerald),
  ];

  static const List<CategoryMeta> expenseCategories = [
    CategoryMeta(name: 'Tagihan & Kewajiban', icon: Icons.receipt_long_rounded, color: Color(0xFFEC4899)),
    CategoryMeta(name: 'Makan & Minum', icon: Icons.restaurant_rounded, color: coral),
    CategoryMeta(name: 'Transportasi', icon: Icons.directions_car_rounded, color: Color(0xFFF97316)),
    CategoryMeta(name: 'Belanja', icon: Icons.shopping_bag_rounded, color: Color(0xFF8B5CF6)),
    CategoryMeta(name: 'Hiburan', icon: Icons.movie_rounded, color: Color(0xFF3B82F6)),
    CategoryMeta(name: 'Kesehatan', icon: Icons.medical_services_rounded, color: Color(0xFF06B6D4)),
    CategoryMeta(name: 'Lainnya', icon: Icons.more_horiz_rounded, color: Color(0xFF64748B)),
  ];

  static const List<CategoryMeta> savingCategories = [
    CategoryMeta(name: 'Dana Darurat', icon: Icons.shield_rounded, color: amber),
    CategoryMeta(name: 'Investasi', icon: Icons.trending_up_rounded, color: Color(0xFFD97706)),
    CategoryMeta(name: 'Tabungan Tujuan', icon: Icons.savings_rounded, color: Color(0xFFFBBF24)),
  ];

  static List<CategoryMeta> forType(TransactionType type) {
    switch (type) {
      case TransactionType.salary:
        return salaryCategories;
      case TransactionType.otherIncome:
        return otherIncomeCategories;
      case TransactionType.expense:
        return expenseCategories;
      case TransactionType.saving:
        return savingCategories;
    }
  }

  static CategoryMeta find(String categoryName, TransactionType type) {
    final list = forType(type);
    return list.firstWhere(
      (c) => c.name == categoryName,
      orElse: () => list.last,
    );
  }
}
