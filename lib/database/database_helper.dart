import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// Singleton that manages the app's SQLite database.
///
/// Usage:
/// ```dart
/// final db = await DatabaseHelper.instance.database;
/// ```
class DatabaseHelper {
  // ── Singleton ──────────────────────────────────────────────────────────────

  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static const _dbName = 'findo.db';
  static const _dbVersion = 3;

  Database? _db;

  /// Returns the open [Database], initialising it on first access.
  Future<Database> get database async {
    _db ??= await _initDatabase();
    return _db!;
  }

  // ── Initialisation ─────────────────────────────────────────────────────────

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  // ── Schema ─────────────────────────────────────────────────────────────────

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id       TEXT PRIMARY KEY,
        name     TEXT NOT NULL,
        email    TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id        TEXT    PRIMARY KEY,
        user_id   TEXT    NOT NULL DEFAULT '',
        title     TEXT    NOT NULL,
        type      TEXT    NOT NULL,
        category  TEXT    NOT NULL,
        amount    REAL    NOT NULL,
        date      INTEGER NOT NULL,
        notes     TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE goals (
        id           TEXT    PRIMARY KEY,
        user_id      TEXT    NOT NULL DEFAULT '',
        title        TEXT    NOT NULL,
        target_amount REAL   NOT NULL,
        saved_amount  REAL   NOT NULL DEFAULT 0,
        icon_code    INTEGER NOT NULL,
        color_value  INTEGER NOT NULL,
        deadline     INTEGER
      )
    ''');

    // Indexes for common query patterns
    await db.execute(
      'CREATE INDEX idx_transactions_date ON transactions (date DESC)',
    );
    await db.execute(
      'CREATE INDEX idx_transactions_type ON transactions (type)',
    );
  }

  /// Called when [_dbVersion] increases.
  ///
  /// Use a series of `if (oldVersion < N)` blocks to apply migrations
  /// incrementally — never drop and recreate unless strictly necessary.
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE users (
          id       TEXT PRIMARY KEY,
          name     TEXT NOT NULL,
          email    TEXT NOT NULL UNIQUE,
          password TEXT NOT NULL
        )
      ''');
    }
    if (oldVersion < 3) {
      // Add user_id column to existing tables (empty string = legacy data)
      await db.execute("ALTER TABLE transactions ADD COLUMN user_id TEXT NOT NULL DEFAULT ''");
      await db.execute("ALTER TABLE goals ADD COLUMN user_id TEXT NOT NULL DEFAULT ''");
    }
  }

  // ── Lifecycle ──────────────────────────────────────────────────────────────

  /// Closes the database connection.
  /// Primarily used in widget/integration tests for clean teardown.
  Future<void> close() async {
    final db = _db;
    if (db != null && db.isOpen) {
      await db.close();
      _db = null;
    }
  }
}
