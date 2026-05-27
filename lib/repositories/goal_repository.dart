import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../models/goal.dart';

class GoalRepository {
  final DatabaseHelper _helper;

  GoalRepository({DatabaseHelper? helper})
      : _helper = helper ?? DatabaseHelper.instance;

  Future<Database> get _db async => _helper.database;

  // ── Read ───────────────────────────────────────────────────────────────────

  /// Returns all goals for [userId] ordered by title.
  Future<List<Goal>> getAll({required String userId}) async {
    final db = await _db;
    final rows = await db.query(
      'goals',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'title ASC',
    );
    return rows.map(Goal.fromMap).toList();
  }

  // ── Write ──────────────────────────────────────────────────────────────────

  Future<void> insert(Goal g) async {
    final db = await _db;
    await db.insert(
      'goals',
      g.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> update(Goal g) async {
    final db = await _db;
    await db.update(
      'goals',
      g.toMap(),
      where: 'id = ?',
      whereArgs: [g.id],
    );
  }

  Future<void> delete(String id) async {
    final db = await _db;
    await db.delete('goals', where: 'id = ?', whereArgs: [id]);
  }

  /// Increments `saved_amount` for [goalId] by [amount].
  ///
  /// Uses a single atomic SQL update to avoid race conditions.
  /// Clamps the result to [target_amount] — it cannot exceed the goal total.
  Future<void> addContribution(String goalId, double amount) async {
    final db = await _db;
    await db.rawUpdate(
      '''
      UPDATE goals
      SET saved_amount = MIN(saved_amount + ?, target_amount)
      WHERE id = ?
      ''',
      [amount, goalId],
    );
  }
}
