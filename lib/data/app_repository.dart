import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/models.dart';
import 'seed_data.dart';

abstract class AppRepository {
  Future<void> init();

  Future<List<Category>> getCategories({bool includeArchived = false});
  Future<void> upsertCategory(Category category);
  Future<void> deleteOrArchiveCategory(String id);

  Future<List<Subcategory>> getSubcategories({bool includeArchived = false});
  Future<void> upsertSubcategory(Subcategory subcategory);
  Future<void> deleteOrArchiveSubcategory(String id);

  Future<List<PaymentMethod>> getPaymentMethods({bool includeArchived = false});
  Future<void> upsertPaymentMethod(PaymentMethod method);
  Future<void> deleteOrArchivePaymentMethod(String id);

  Future<List<MoneyTransaction>> getTransactions({
    DateTime? from,
    DateTime? to,
  });
  Future<void> upsertTransaction(MoneyTransaction tx);
  Future<void> deleteTransaction(String id);
  Future<void> clearAllTransactions();
  Future<void> insertSampleTransactions(DateTime referenceMonth);

  Future<AppSettings> getSettings();
  Future<void> saveSettings(AppSettings settings);
}

class SqliteAppRepository implements AppRepository {
  SqliteAppRepository({Database? testDb, this.dbName = 'mis_gastos.db'})
    : _db = testDb;

  Database? _db;
  final String dbName;

  @override
  Future<void> init() async {
    if (_db == null) {
      final dbPath = await getDatabasesPath();
      final fullPath = p.join(dbPath, dbName);
      _db = await openDatabase(
        fullPath,
        version: 1,
        onCreate: (db, version) async {
          await createSchema(db);
        },
      );
    }
    await _seedIfEmpty();
  }

  static Future<void> createSchema(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS categories (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        icon_key TEXT NOT NULL,
        color_value INTEGER NOT NULL,
        sort_order INTEGER NOT NULL DEFAULT 0,
        is_archived INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS subcategories (
        id TEXT PRIMARY KEY,
        category_id TEXT NOT NULL,
        name TEXT NOT NULL,
        icon_key TEXT NOT NULL,
        sort_order INTEGER NOT NULL DEFAULT 0,
        is_archived INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS payment_methods (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        icon_key TEXT NOT NULL,
        color_value INTEGER NOT NULL,
        sort_order INTEGER NOT NULL DEFAULT 0,
        is_archived INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS transactions (
        id TEXT PRIMARY KEY,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        category_id TEXT NOT NULL,
        subcategory_id TEXT,
        payment_method_id TEXT NOT NULL,
        date_ms INTEGER NOT NULL,
        note TEXT NOT NULL DEFAULT ''
      )
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_tx_date ON transactions(date_ms DESC)',
    );
    await db.execute('''
      CREATE TABLE IF NOT EXISTS app_settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  Future<void> _seedIfEmpty() async {
    final db = _db!;
    final catCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM categories'),
    );
    if ((catCount ?? 0) == 0) {
      final batch = db.batch();
      for (final c in SeedData.defaultCategories()) {
        batch.insert('categories', c.toMap());
      }
      for (final s in SeedData.defaultSubcategories()) {
        batch.insert('subcategories', s.toMap());
      }
      await batch.commit(noResult: true);
    }

    final pmCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM payment_methods'),
    );
    if ((pmCount ?? 0) == 0) {
      final batch = db.batch();
      for (final pm in SeedData.defaultPaymentMethods()) {
        batch.insert('payment_methods', pm.toMap());
      }
      await batch.commit(noResult: true);
    }
  }

  @override
  Future<List<Category>> getCategories({bool includeArchived = false}) async {
    final rows = await _db!.query(
      'categories',
      where: includeArchived ? null : 'is_archived = 0',
      orderBy: 'sort_order ASC, name ASC',
    );
    return rows.map(Category.fromMap).toList();
  }

  @override
  Future<void> upsertCategory(Category category) async {
    await _db!.insert(
      'categories',
      category.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteOrArchiveCategory(String id) async {
    final used = Sqflite.firstIntValue(
      await _db!.rawQuery(
        'SELECT COUNT(*) FROM transactions WHERE category_id = ?',
        [id],
      ),
    );
    if ((used ?? 0) > 0) {
      await _db!.update(
        'categories',
        {'is_archived': 1},
        where: 'id = ?',
        whereArgs: [id],
      );
    } else {
      await _db!.delete(
        'subcategories',
        where: 'category_id = ?',
        whereArgs: [id],
      );
      await _db!.delete('categories', where: 'id = ?', whereArgs: [id]);
    }
  }

  @override
  Future<List<Subcategory>> getSubcategories({
    bool includeArchived = false,
  }) async {
    final rows = await _db!.query(
      'subcategories',
      where: includeArchived ? null : 'is_archived = 0',
      orderBy: 'sort_order ASC, name ASC',
    );
    return rows.map(Subcategory.fromMap).toList();
  }

  @override
  Future<void> upsertSubcategory(Subcategory subcategory) async {
    await _db!.insert(
      'subcategories',
      subcategory.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteOrArchiveSubcategory(String id) async {
    final used = Sqflite.firstIntValue(
      await _db!.rawQuery(
        'SELECT COUNT(*) FROM transactions WHERE subcategory_id = ?',
        [id],
      ),
    );
    if ((used ?? 0) > 0) {
      await _db!.update(
        'subcategories',
        {'is_archived': 1},
        where: 'id = ?',
        whereArgs: [id],
      );
    } else {
      await _db!.delete('subcategories', where: 'id = ?', whereArgs: [id]);
    }
  }

  @override
  Future<List<PaymentMethod>> getPaymentMethods({
    bool includeArchived = false,
  }) async {
    final rows = await _db!.query(
      'payment_methods',
      where: includeArchived ? null : 'is_archived = 0',
      orderBy: 'sort_order ASC, name ASC',
    );
    return rows.map(PaymentMethod.fromMap).toList();
  }

  @override
  Future<void> upsertPaymentMethod(PaymentMethod method) async {
    await _db!.insert(
      'payment_methods',
      method.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteOrArchivePaymentMethod(String id) async {
    final used = Sqflite.firstIntValue(
      await _db!.rawQuery(
        'SELECT COUNT(*) FROM transactions WHERE payment_method_id = ?',
        [id],
      ),
    );
    if ((used ?? 0) > 0) {
      await _db!.update(
        'payment_methods',
        {'is_archived': 1},
        where: 'id = ?',
        whereArgs: [id],
      );
    } else {
      await _db!.delete('payment_methods', where: 'id = ?', whereArgs: [id]);
    }
  }

  @override
  Future<List<MoneyTransaction>> getTransactions({
    DateTime? from,
    DateTime? to,
  }) async {
    final clauses = <String>[];
    final args = <Object?>[];
    if (from != null) {
      clauses.add('date_ms >= ?');
      args.add(from.millisecondsSinceEpoch);
    }
    if (to != null) {
      clauses.add('date_ms < ?');
      args.add(to.millisecondsSinceEpoch);
    }
    final rows = await _db!.query(
      'transactions',
      where: clauses.isEmpty ? null : clauses.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'date_ms DESC',
    );
    return rows.map(MoneyTransaction.fromMap).toList();
  }

  @override
  Future<void> upsertTransaction(MoneyTransaction tx) async {
    await _db!.insert(
      'transactions',
      tx.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteTransaction(String id) async {
    await _db!.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<void> clearAllTransactions() async {
    await _db!.delete('transactions');
  }

  @override
  Future<void> insertSampleTransactions(DateTime referenceMonth) async {
    final batch = _db!.batch();
    for (final tx in SeedData.sampleTransactions(referenceMonth)) {
      batch.insert(
        'transactions',
        tx.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  @override
  Future<AppSettings> getSettings() async {
    final rows = await _db!.query('app_settings');
    final map = {for (final r in rows) r['key']! as String: r['value']! as String};
    return AppSettings(
      currencySymbol: map['currency_symbol'] ?? r'$',
      defaultPaymentMethodId: map['default_payment_method_id'],
      themePreference: map['theme_preference'] ?? 'system',
    );
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    final batch = _db!.batch();
    batch.insert(
      'app_settings',
      {'key': 'currency_symbol', 'value': settings.currencySymbol},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    if (settings.defaultPaymentMethodId != null) {
      batch.insert(
        'app_settings',
        {
          'key': 'default_payment_method_id',
          'value': settings.defaultPaymentMethodId!,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    batch.insert(
      'app_settings',
      {'key': 'theme_preference', 'value': settings.themePreference},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await batch.commit(noResult: true);
  }
}

class InMemoryAppRepository implements AppRepository {
  InMemoryAppRepository({
    this.preloadSamples = false,
    DateTime? referenceMonth,
  }) : _referenceMonth = referenceMonth ?? DateTime.now();

  final bool preloadSamples;
  final DateTime _referenceMonth;

  final List<Category> _categories = [];
  final List<Subcategory> _subcategories = [];
  final List<PaymentMethod> _paymentMethods = [];
  final List<MoneyTransaction> _transactions = [];
  AppSettings _settings = const AppSettings();
  bool _initialized = false;

  @override
  Future<void> init() async {
    if (_initialized) return;
    _categories.addAll(SeedData.defaultCategories());
    _subcategories.addAll(SeedData.defaultSubcategories());
    _paymentMethods.addAll(SeedData.defaultPaymentMethods());
    if (preloadSamples) {
      _transactions.addAll(SeedData.sampleTransactions(_referenceMonth));
    }
    _initialized = true;
  }

  @override
  Future<List<Category>> getCategories({bool includeArchived = false}) async {
    return _categories
        .where((c) => includeArchived || !c.isArchived)
        .toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  }

  @override
  Future<void> upsertCategory(Category category) async {
    final idx = _categories.indexWhere((c) => c.id == category.id);
    if (idx >= 0) {
      _categories[idx] = category;
    } else {
      _categories.add(category);
    }
  }

  @override
  Future<void> deleteOrArchiveCategory(String id) async {
    final used = _transactions.any((t) => t.categoryId == id);
    if (used) {
      final idx = _categories.indexWhere((c) => c.id == id);
      if (idx >= 0) {
        _categories[idx] = _categories[idx].copyWith(isArchived: true);
      }
    } else {
      _subcategories.removeWhere((s) => s.categoryId == id);
      _categories.removeWhere((c) => c.id == id);
    }
  }

  @override
  Future<List<Subcategory>> getSubcategories({
    bool includeArchived = false,
  }) async {
    return _subcategories
        .where((s) => includeArchived || !s.isArchived)
        .toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  }

  @override
  Future<void> upsertSubcategory(Subcategory subcategory) async {
    final idx = _subcategories.indexWhere((s) => s.id == subcategory.id);
    if (idx >= 0) {
      _subcategories[idx] = subcategory;
    } else {
      _subcategories.add(subcategory);
    }
  }

  @override
  Future<void> deleteOrArchiveSubcategory(String id) async {
    final used = _transactions.any((t) => t.subcategoryId == id);
    if (used) {
      final idx = _subcategories.indexWhere((s) => s.id == id);
      if (idx >= 0) {
        _subcategories[idx] = _subcategories[idx].copyWith(isArchived: true);
      }
    } else {
      _subcategories.removeWhere((s) => s.id == id);
    }
  }

  @override
  Future<List<PaymentMethod>> getPaymentMethods({
    bool includeArchived = false,
  }) async {
    return _paymentMethods
        .where((m) => includeArchived || !m.isArchived)
        .toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  }

  @override
  Future<void> upsertPaymentMethod(PaymentMethod method) async {
    final idx = _paymentMethods.indexWhere((m) => m.id == method.id);
    if (idx >= 0) {
      _paymentMethods[idx] = method;
    } else {
      _paymentMethods.add(method);
    }
  }

  @override
  Future<void> deleteOrArchivePaymentMethod(String id) async {
    final used = _transactions.any((t) => t.paymentMethodId == id);
    if (used) {
      final idx = _paymentMethods.indexWhere((m) => m.id == id);
      if (idx >= 0) {
        _paymentMethods[idx] = _paymentMethods[idx].copyWith(isArchived: true);
      }
    } else {
      _paymentMethods.removeWhere((m) => m.id == id);
    }
  }

  @override
  Future<List<MoneyTransaction>> getTransactions({
    DateTime? from,
    DateTime? to,
  }) async {
    return _transactions.where((t) {
      if (from != null && t.date.isBefore(from)) return false;
      if (to != null && !t.date.isBefore(to)) return false;
      return true;
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  @override
  Future<void> upsertTransaction(MoneyTransaction tx) async {
    final idx = _transactions.indexWhere((t) => t.id == tx.id);
    if (idx >= 0) {
      _transactions[idx] = tx;
    } else {
      _transactions.add(tx);
    }
  }

  @override
  Future<void> deleteTransaction(String id) async {
    _transactions.removeWhere((t) => t.id == id);
  }

  @override
  Future<void> clearAllTransactions() async {
    _transactions.clear();
  }

  @override
  Future<void> insertSampleTransactions(DateTime referenceMonth) async {
    for (final tx in SeedData.sampleTransactions(referenceMonth)) {
      await upsertTransaction(tx);
    }
  }

  @override
  Future<AppSettings> getSettings() async => _settings;

  @override
  Future<void> saveSettings(AppSettings settings) async {
    _settings = settings;
  }
}
