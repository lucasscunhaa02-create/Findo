import 'package:sqflite/sqflite.dart' hide Transaction;
import '../database/database_helper.dart';
import '../models/transaction.dart';

class TransactionRepository {
  final DatabaseHelper _helper;

  TransactionRepository({DatabaseHelper? helper})
      : _helper = helper ?? DatabaseHelper.instance;

  Future<Database> get _db async => _helper.database;

  // ── Read ───────────────────────────────────────────────────────────────────

  /// Returns all transactions for [userId] ordered by date descending.
  Future<List<Transaction>> getAll({required String userId}) async {
    final db = await _db;
    final rows = await db.query(
      'transactions',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'date DESC',
    );
    return rows.map(Transaction.fromMap).toList();
  }

  /// Returns transactions for [userId] in the given [year] and [month].
  Future<List<Transaction>> getByMonth(int year, int month, {required String userId}) async {
    final db = await _db;

    final start = DateTime(year, month).millisecondsSinceEpoch;
    final end = DateTime(year, month + 1).millisecondsSinceEpoch;

    final rows = await db.query(
      'transactions',
      where: 'user_id = ? AND date >= ? AND date < ?',
      whereArgs: [userId, start, end],
      orderBy: 'date DESC',
    );
    return rows.map(Transaction.fromMap).toList();
  }

  /// Returns transactions for [userId] that belong to [cat], newest first.
  Future<List<Transaction>> getByCategory(TransactionCategory cat, {required String userId}) async {
    final db = await _db;
    final rows = await db.query(
      'transactions',
      where: 'user_id = ? AND category = ?',
      whereArgs: [userId, cat.name],
      orderBy: 'date DESC',
    );
    return rows.map(Transaction.fromMap).toList();
  }

  // ── Write ──────────────────────────────────────────────────────────────────

  Future<void> insert(Transaction t) async {
    final db = await _db;
    await db.insert(
      'transactions',
      t.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> update(Transaction t) async {
    final db = await _db;
    await db.update(
      'transactions',
      t.toMap(),
      where: 'id = ?',
      whereArgs: [t.id],
    );
  }

  Future<void> delete(String id) async {
    final db = await _db;
    await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  // ── Aggregates ─────────────────────────────────────────────────────────────

  /// Total balance = Σ income − Σ expense for [userId].
  Future<double> getTotalBalance({required String userId}) async {
    final db = await _db;

    final incomeResult = await db.rawQuery(
      "SELECT COALESCE(SUM(amount), 0) AS total FROM transactions WHERE user_id = ? AND type = 'income'",
      [userId],
    );
    final expenseResult = await db.rawQuery(
      "SELECT COALESCE(SUM(amount), 0) AS total FROM transactions WHERE user_id = ? AND type = 'expense'",
      [userId],
    );

    final income = (incomeResult.first['total'] as num).toDouble();
    final expense = (expenseResult.first['total'] as num).toDouble();
    return income - expense;
  }

  /// Expense totals grouped by category for [userId].
  Future<Map<TransactionCategory, double>> getExpensesByCategory({
    int? year,
    int? month,
    required String userId,
  }) async {
    final db = await _db;

    String where = "user_id = ? AND type = 'expense'";
    final List<dynamic> args = [userId];

    if (year != null && month != null) {
      final start = DateTime(year, month).millisecondsSinceEpoch;
      final end = DateTime(year, month + 1).millisecondsSinceEpoch;
      where += ' AND date >= ? AND date < ?';
      args.addAll([start, end]);
    }

    final rows = await db.rawQuery(
      'SELECT category, COALESCE(SUM(amount), 0) AS total '
      'FROM transactions '
      'WHERE $where '
      'GROUP BY category',
      args,
    );

    final result = <TransactionCategory, double>{};
    for (final row in rows) {
      final cat = TransactionCategory.values.firstWhere(
        (c) => c.name == row['category'],
        orElse: () => TransactionCategory.other,
      );
      result[cat] = (row['total'] as num).toDouble();
    }
    return result;
  }

  /// Income and expense totals for [userId] in a given month.
  Future<({double income, double expense})> getMonthSummary(
    int year,
    int month, {
    required String userId,
  }) async {
    final db = await _db;

    final start = DateTime(year, month).millisecondsSinceEpoch;
    final end = DateTime(year, month + 1).millisecondsSinceEpoch;

    final rows = await db.rawQuery(
      "SELECT type, COALESCE(SUM(amount), 0) AS total "
      "FROM transactions "
      "WHERE user_id = ? AND date >= ? AND date < ? "
      "GROUP BY type",
      [userId, start, end],
    );

    double income = 0;
    double expense = 0;

    for (final row in rows) {
      if (row['type'] == 'income') {
        income = (row['total'] as num).toDouble();
      } else {
        expense = (row['total'] as num).toDouble();
      }
    }

    return (income: income, expense: expense);
  }
}
