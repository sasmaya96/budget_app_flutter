// ============================================================
// FILE: models.dart
// BERISI: DATA MODELS DENGAN DUKUNGAN HIVE DATABASE
// ============================================================

import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

part 'models.g.dart';

@HiveType(typeId: 0)
enum TransactionType {
  @HiveField(0)
  income,
  @HiveField(1)
  expense
}

@HiveType(typeId: 1)
class Category {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final int iconCode;
  @HiveField(3)
  final int colorValue;
  @HiveField(4)
  final TransactionType type;

  const Category({
    required this.id,
    required this.name,
    required this.iconCode,
    required this.colorValue,
    required this.type,
  });

  IconData get icon => IconData(iconCode, fontFamily: 'MaterialIcons');
  Color get color => Color(colorValue);

  Category copyWith({
    String? name,
    int? iconCode,
    int? colorValue,
  }) {
    return Category(
      id: id,
      name: name ?? this.name,
      iconCode: iconCode ?? this.iconCode,
      colorValue: colorValue ?? this.colorValue,
      type: type,
    );
  }
}

@HiveType(typeId: 2)
class Transaction {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String title;
  @HiveField(2)
  final double amount;
  @HiveField(3)
  final TransactionType type;
  @HiveField(4)
  final String categoryId;
  @HiveField(5)
  final DateTime date;
  @HiveField(6)
  final String? note;

  const Transaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.categoryId,
    required this.date,
    this.note,
  });

  Transaction copyWith({
    String? title,
    double? amount,
    TransactionType? type,
    String? categoryId,
    DateTime? date,
    String? note,
  }) {
    return Transaction(
      id: id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      date: date ?? this.date,
      note: note ?? this.note,
    );
  }
}

@HiveType(typeId: 3)
class Budget {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String categoryId;
  @HiveField(2)
  final double limitAmount;
  @HiveField(3)
  final String month;

  const Budget({
    required this.id,
    required this.categoryId,
    required this.limitAmount,
    required this.month,
  });

  Budget copyWith({double? limitAmount}) {
    return Budget(
      id: id,
      categoryId: categoryId,
      limitAmount: limitAmount ?? this.limitAmount,
      month: month,
    );
  }
}
