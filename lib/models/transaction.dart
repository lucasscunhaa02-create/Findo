import 'package:flutter/material.dart';

// ─── Enums ────────────────────────────────────────────────────────────────────

enum TransactionType { income, expense }

enum TransactionCategory {
  salary,
  freelance,
  investments,
  gift,
  food,
  transport,
  leisure,
  education,
  health,
  housing,
  other,
}

// ─── Helpers ──────────────────────────────────────────────────────────────────

extension TransactionCategoryX on TransactionCategory {
  String get label {
    switch (this) {
      case TransactionCategory.salary:
        return 'Salário';
      case TransactionCategory.freelance:
        return 'Freelance';
      case TransactionCategory.investments:
        return 'Investimentos';
      case TransactionCategory.gift:
        return 'Presente';
      case TransactionCategory.food:
        return 'Alimentação';
      case TransactionCategory.transport:
        return 'Transporte';
      case TransactionCategory.leisure:
        return 'Lazer';
      case TransactionCategory.education:
        return 'Estudos';
      case TransactionCategory.health:
        return 'Saúde';
      case TransactionCategory.housing:
        return 'Moradia';
      case TransactionCategory.other:
        return 'Outros';
    }
  }

  IconData get icon {
    switch (this) {
      case TransactionCategory.salary:
        return Icons.attach_money;
      case TransactionCategory.freelance:
        return Icons.laptop_outlined;
      case TransactionCategory.investments:
        return Icons.trending_up;
      case TransactionCategory.gift:
        return Icons.card_giftcard_outlined;
      case TransactionCategory.food:
        return Icons.shopping_cart_outlined;
      case TransactionCategory.transport:
        return Icons.directions_bus_outlined;
      case TransactionCategory.leisure:
        return Icons.movie_outlined;
      case TransactionCategory.education:
        return Icons.school_outlined;
      case TransactionCategory.health:
        return Icons.favorite_border;
      case TransactionCategory.housing:
        return Icons.home_outlined;
      case TransactionCategory.other:
        return Icons.receipt_outlined;
    }
  }

  Color get color {
    switch (this) {
      case TransactionCategory.salary:
        return const Color(0xFF4CAF50);
      case TransactionCategory.freelance:
        return const Color(0xFF00BCD4);
      case TransactionCategory.investments:
        return const Color(0xFF8BC34A);
      case TransactionCategory.gift:
        return const Color(0xFFE91E63);
      case TransactionCategory.food:
        return const Color(0xFFFF6B35);
      case TransactionCategory.transport:
        return const Color(0xFF2196F3);
      case TransactionCategory.leisure:
        return const Color(0xFFFF9800);
      case TransactionCategory.education:
        return const Color(0xFF9C27B0);
      case TransactionCategory.health:
        return const Color(0xFFFF5252);
      case TransactionCategory.housing:
        return const Color(0xFF607D8B);
      case TransactionCategory.other:
        return const Color(0xFF607D8B);
    }
  }
}

extension TransactionTypeX on TransactionType {
  String get name => this == TransactionType.income ? 'income' : 'expense';
}

// ─── Model ────────────────────────────────────────────────────────────────────

class Transaction {
  final String id;
  final String userId;
  final String title;
  final TransactionType type;
  final TransactionCategory category;

  /// Always positive. Sign is determined by [type].
  final double amount;
  final DateTime date;
  final String? notes;

  const Transaction({
    required this.id,
    required this.userId,
    required this.title,
    required this.type,
    required this.category,
    required this.amount,
    required this.date,
    this.notes,
  });

  // ── sqflite serialization ──────────────────────────────────────────────────

  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'] as String,
      userId: (map['user_id'] as String?) ?? '',
      title: map['title'] as String,
      type: map['type'] == 'income'
          ? TransactionType.income
          : TransactionType.expense,
      category: TransactionCategory.values.firstWhere(
        (c) => c.name == map['category'],
        orElse: () => TransactionCategory.other,
      ),
      amount: (map['amount'] as num).toDouble(),
      date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
      notes: map['notes'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'type': type == TransactionType.income ? 'income' : 'expense',
      'category': category.name,
      'amount': amount,
      'date': date.millisecondsSinceEpoch,
      'notes': notes,
    };
  }

  // ── Immutable copy ─────────────────────────────────────────────────────────

  Transaction copyWith({
    String? id,
    String? userId,
    String? title,
    TransactionType? type,
    TransactionCategory? category,
    double? amount,
    DateTime? date,
    String? notes,
  }) {
    return Transaction(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      type: type ?? this.type,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      notes: notes ?? this.notes,
    );
  }

  @override
  String toString() =>
      'Transaction(id: $id, title: $title, type: $type, amount: $amount, date: $date)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Transaction &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
