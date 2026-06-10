// ============================================================
// FILE: budget_provider.dart
// BERISI: LOGIKA BISNIS, DATABASE HIVE, & HELPER STATISTIK
// ============================================================

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../main.dart';

const _uuid = Uuid();

class BudgetProvider extends ChangeNotifier {
  late Box<Transaction> _txBox;
  late Box<Budget> _bgBox;
  late Box<Category> _catBox;
  late Box _settingsBox;

  int _currentTabIndex = 0;
  int get currentTabIndex => _currentTabIndex;

  void setTab(int index) {
    _currentTabIndex = index;
    notifyListeners();
  }

  // Inisialisasi Database
  void init() {
    _txBox = Hive.box<Transaction>('transactions');
    _bgBox = Hive.box<Budget>('budgets');
    _catBox = Hive.box<Category>('categories');
    _settingsBox = Hive.box('report_settings');

    if (_catBox.isEmpty) {
      _seedCategories();
      seedDemoData();
    }
  }

  // ── USER PROFILE ─────────────────────────────────────────────
  String get userName => _settingsBox.get('user_name', defaultValue: 'Pengguna') as String;
  String get userEmail => _settingsBox.get('user_email', defaultValue: '') as String;
  
  void saveProfile(String name, String email) {
    _settingsBox.put('user_name', name);
    _settingsBox.put('user_email', email);
    notifyListeners();
  }

  String get recipientEmail => _settingsBox.get('user_email', defaultValue: '') as String;
  void setRecipientEmail(String email) {
    _settingsBox.put('user_email', email);
    notifyListeners();
  }

  // ── GETTERS (DATA UTAMA) ─────────────────────────────────────
  List<Category> get categories => _catBox.values.toList();
  List<Category> get expenseCategories => categories.where((c) => c.type == TransactionType.expense).toList();
  List<Category> get incomeCategories => categories.where((c) => c.type == TransactionType.income).toList();

  List<Transaction> get transactions {
    final list = _txBox.values.toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }
  
  // Ambil 5 transaksi terbaru (Penting untuk Dashboard)
  List<Transaction> get recentTransactions => transactions.take(5).toList();
  
  List<Budget> get budgets => _bgBox.values.toList();

  // ── STATISTIK HELPERS (Penting untuk Statistik) ──────────────
  Map<String, double> get thisMonthExpenseByCategory {
    final now = DateTime.now();
    final Map<String, double> result = {};
    for (final t in transactions) {
      if (t.type == TransactionType.expense && t.date.year == now.year && t.date.month == now.month) {
        result[t.categoryId] = (result[t.categoryId] ?? 0.0) + t.amount;
      }
    }
    return result;
  }

  List<Map<String, dynamic>> get last6MonthsSummary {
    final now = DateTime.now();
    final allTx = transactions;
    return List.generate(6, (i) {
      final month = DateTime(now.year, now.month - (5 - i));
      final inc = allTx.where((t) => t.type == TransactionType.income && t.date.year == month.year && t.date.month == month.month).fold<double>(0.0, (s, t) => s + t.amount);
      final exp = allTx.where((t) => t.type == TransactionType.expense && t.date.year == month.year && t.date.month == month.month).fold<double>(0.0, (s, t) => s + t.amount);
      return {'month': month, 'income': inc, 'expense': exp};
    });
  }

  // ── COMPUTED (UANG) ─────────────────────────────────────────
  double get totalBalance => totalIncome - totalExpense;
  double get totalIncome => transactions.where((t) => t.type == TransactionType.income).fold(0.0, (s, t) => s + t.amount);
  double get totalExpense => transactions.where((t) => t.type == TransactionType.expense).fold(0.0, (s, t) => s + t.amount);
  
  double get thisMonthIncome {
    final now = DateTime.now();
    return transactions.where((t) => t.type == TransactionType.income && t.date.year == now.year && t.date.month == now.month).fold(0.0, (s, t) => s + t.amount);
  }

  double get thisMonthExpense {
    final now = DateTime.now();
    return transactions.where((t) => t.type == TransactionType.expense && t.date.year == now.year && t.date.month == now.month).fold(0.0, (s, t) => s + t.amount);
  }

  // ── LOGIKA NOTIFIKASI ─────────────────────────────────────────
  int get alertCount {
    int count = 0;
    for (final cat in expenseCategories) {
      final budget = getBudgetForCategory(cat.id);
      if (budget == null) continue;
      final spent = spentForCategory(cat.id);
      if (spent / budget.limitAmount >= 0.9) count++;
    }
    return count;
  }

  // ── CRUD OPERASI ──────────────────────────────────────────────
  void addTransaction({required String title, required double amount, required TransactionType type, required String categoryId, required DateTime date, String? note}) {
    final tx = Transaction(id: _uuid.v4(), title: title, amount: amount, type: type, categoryId: categoryId, date: date, note: note);
    _txBox.put(tx.id, tx);
    if (type == TransactionType.expense) _checkBudgetAlert(categoryId);
    notifyListeners();
  }

  void updateTransaction(Transaction updated) {
    _txBox.put(updated.id, updated);
    notifyListeners();
  }

  void deleteTransaction(String id) {
    _txBox.delete(id);
    notifyListeners();
  }

  void setBudget({required String categoryId, required double limit}) {
    final now = DateTime.now();
    final monthKey = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    final existingIdx = budgets.indexWhere((b) => b.categoryId == categoryId && b.month == monthKey);
    if (existingIdx != -1) {
      final updated = budgets[existingIdx].copyWith(limitAmount: limit);
      _bgBox.put(updated.id, updated);
    } else {
      final bg = Budget(id: _uuid.v4(), categoryId: categoryId, limitAmount: limit, month: monthKey);
      _bgBox.put(bg.id, bg);
    }
    notifyListeners();
  }

  void deleteBudget(String id) {
    _bgBox.delete(id);
    notifyListeners();
  }

  // ── HELPERS ───────────────────────────────────────────────────
  Category? getCategoryById(String id) => _catBox.get(id);

  List<Transaction> transactionsInRange(DateTime start, DateTime end) {
    final startDate = DateTime(start.year, start.month, start.day, 0, 0, 0);
    final endDate = DateTime(end.year, end.month, end.day, 23, 59, 59);
    return transactions.where((t) => 
      t.date.isAfter(startDate.subtract(const Duration(seconds: 1))) && 
      t.date.isBefore(endDate.add(const Duration(seconds: 1)))
    ).toList();
  }

  Budget? getBudgetForCategory(String categoryId) {
    final now = DateTime.now();
    final monthKey = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    try { return budgets.firstWhere((b) => b.categoryId == categoryId && b.month == monthKey); } catch (_) { return null; }
  }

  double spentForCategory(String categoryId) {
    final now = DateTime.now();
    return transactions.where((t) => t.type == TransactionType.expense && t.categoryId == categoryId && t.date.year == now.year && t.date.month == now.month).fold(0.0, (s, t) => s + t.amount);
  }

  Future<void> _checkBudgetAlert(String categoryId) async {
    final cat = getCategoryById(categoryId);
    final budget = getBudgetForCategory(categoryId);
    if (cat == null || budget == null) return;
    final ratio = spentForCategory(categoryId) / budget.limitAmount;
    if (ratio >= 1.0) {
      _showNotif('Budget Habis!', 'Pengeluaran ${cat.name} sudah melebihi batas!');
    } else if (ratio >= 0.9) {
      _showNotif('Budget Kritis!', 'Pengeluaran ${cat.name} sudah mencapai 90%!');
    }
  }

  Future<void> _showNotif(String title, String body) async {
    const details = NotificationDetails(android: AndroidNotificationDetails('budget_alerts', 'Budget Alerts', importance: Importance.max, priority: Priority.high));
    await flutterLocalNotificationsPlugin.show(0, title, body, details);
  }

  void _seedCategories() {
    final initialCategories = [
      Category(id: 'food', name: 'Makanan', iconCode: Icons.restaurant_rounded.codePoint, colorValue: AppColors.cherry.toARGB32(), type: TransactionType.expense),
      Category(id: 'transport', name: 'Transportasi', iconCode: Icons.directions_car_rounded.codePoint, colorValue: AppColors.olive.toARGB32(), type: TransactionType.expense),
      Category(id: 'shopping', name: 'Belanja', iconCode: Icons.shopping_bag_rounded.codePoint, colorValue: const Color(0xFFB85C00).toARGB32(), type: TransactionType.expense),
      Category(id: 'health', name: 'Kesehatan', iconCode: Icons.favorite_rounded.codePoint, colorValue: const Color(0xFFD63384).toARGB32(), type: TransactionType.expense),
      Category(id: 'edu', name: 'Pendidikan', iconCode: Icons.school_rounded.codePoint, colorValue: const Color(0xFF0066CC).toARGB32(), type: TransactionType.expense),
      Category(id: 'entertainment', name: 'Hiburan', iconCode: Icons.movie_rounded.codePoint, colorValue: const Color(0xFF7B2FBE).toARGB32(), type: TransactionType.expense),
      Category(id: 'bills', name: 'Tagihan', iconCode: Icons.receipt_long_rounded.codePoint, colorValue: const Color(0xFF556B2F).toARGB32(), type: TransactionType.expense),
      Category(id: 'other_exp', name: 'Lainnya', iconCode: Icons.more_horiz_rounded.codePoint, colorValue: AppColors.grey.toARGB32(), type: TransactionType.expense),
      Category(id: 'salary', name: 'Gaji', iconCode: Icons.account_balance_wallet_rounded.codePoint, colorValue: AppColors.olive.toARGB32(), type: TransactionType.income),
      Category(id: 'freelance', name: 'Freelance', iconCode: Icons.laptop_rounded.codePoint, colorValue: AppColors.oliveLight.toARGB32(), type: TransactionType.income),
      Category(id: 'gift', name: 'Hadiah', iconCode: Icons.card_giftcard_rounded.codePoint, colorValue: const Color(0xFFE08000).toARGB32(), type: TransactionType.income),
      Category(id: 'invest', name: 'Investasi', iconCode: Icons.trending_up_rounded.codePoint, colorValue: const Color(0xFF0077B6).toARGB32(), type: TransactionType.income),
      Category(id: 'other_inc', name: 'Lainnya', iconCode: Icons.more_horiz_rounded.codePoint, colorValue: AppColors.grey.toARGB32(), type: TransactionType.income),
    ];
    for (var cat in initialCategories) { _catBox.put(cat.id, cat); }
  }

  void seedDemoData() {
    if (_txBox.isNotEmpty) return;
    final now = DateTime.now();
    addTransaction(title: 'Saldo Awal', amount: 1000000.0, type: TransactionType.income, categoryId: 'salary', date: now);
  }
}
