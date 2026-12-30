import 'package:flutter_test/flutter_test.dart';
import 'package:mis_gastos/data/app_repository.dart';
import 'package:mis_gastos/models/models.dart';
import 'package:mis_gastos/state/finance_controller.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  Future<SqliteAppRepository> openInMemorySqliteRepo() async {
    final db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        singleInstance: false,
        onCreate: (db, version) async {
          await SqliteAppRepository.createSchema(db);
        },
      ),
    );
    addTearDown(db.close);
    final repo = SqliteAppRepository(testDb: db);
    await repo.init();
    return repo;
  }

  test('SQLite seeds default categories, subcategories, and payment methods', () async {
    final repo = await openInMemorySqliteRepo();
    final cats = await repo.getCategories();
    final subs = await repo.getSubcategories();
    final pms = await repo.getPaymentMethods();

    expect(cats.any((c) => c.name == 'Alimentación'), isTrue);
    expect(cats.any((c) => c.name == 'Sueldo / Trabajo'), isTrue);
    expect(subs.any((s) => s.name == 'Supermercado'), isTrue);
    expect(pms.map((p) => p.name), containsAll([
      'Efectivo',
      'Débito',
      'Crédito',
      'Mercado Pago',
      'Transferencia',
    ]));
  });

  test('Controller computes monthly totals, category & payment summaries, and CSV', () async {
    final repo = await openInMemorySqliteRepo();
    final refMonth = DateTime(2026, 12, 1);
    final ctrl = FinanceController(repo, initialMonth: refMonth);
    await ctrl.initialize();

    await ctrl.saveTransaction(
      MoneyTransaction(
        id: 't1',
        type: TransactionType.income,
        amount: 500000,
        categoryId: 'cat_salary',
        subcategoryId: 'sub_main_salary',
        paymentMethodId: 'pm_transfer',
        date: DateTime(2026, 12, 5, 12),
        note: 'Sueldo diciembre',
      ),
    );
    await ctrl.saveTransaction(
      MoneyTransaction(
        id: 't2',
        type: TransactionType.expense,
        amount: 45000,
        categoryId: 'cat_food',
        subcategoryId: 'sub_super',
        paymentMethodId: 'pm_mp',
        date: DateTime(2026, 12, 10, 12),
        note: 'Super',
      ),
    );
    await ctrl.saveTransaction(
      MoneyTransaction(
        id: 't3',
        type: TransactionType.expense,
        amount: 15000,
        categoryId: 'cat_food',
        subcategoryId: 'sub_cafe',
        paymentMethodId: 'pm_cash',
        date: DateTime(2026, 12, 11, 12),
      ),
    );
    // Different month should not affect December totals
    await ctrl.saveTransaction(
      MoneyTransaction(
        id: 't4',
        type: TransactionType.expense,
        amount: 99999,
        categoryId: 'cat_home',
        subcategoryId: 'sub_rent',
        paymentMethodId: 'pm_transfer',
        date: DateTime(2026, 11, 15, 12),
      ),
    );

    expect(ctrl.totalIncome, 500000);
    expect(ctrl.totalExpense, 60000);
    expect(ctrl.balance, 440000);

    final catSums = ctrl.categorySummaries(TransactionType.expense);
    expect(catSums.length, 1);
    expect(catSums.first.category.id, 'cat_food');
    expect(catSums.first.amount, 60000);
    expect(catSums.first.subcategories.length, 2);
    expect(catSums.first.subcategories.first.subcategory?.id, 'sub_super');
    expect(catSums.first.subcategories.first.percentageOfCategory, closeTo(75.0, 0.01));

    final pmSums = ctrl.paymentMethodSummaries();
    final mpSummary = pmSums.firstWhere((p) => p.paymentMethod.id == 'pm_mp');
    expect(mpSummary.expenseAmount, 45000);
    expect(mpSummary.expensePercentage, closeTo(75.0, 0.01));

    final csv = ctrl.exportMonthCsv();
    expect(csv, contains('Mercado Pago'));
    expect(csv, contains('Supermercado'));
    expect(csv, contains('45000.00'));
  });

  test('Deleting used category archives it while preserving historical summary', () async {
    final repo = await openInMemorySqliteRepo();
    final ctrl = FinanceController(repo, initialMonth: DateTime(2026, 12, 1));
    await ctrl.initialize();

    const customCat = Category(
      id: 'cat_custom',
      name: 'Mascotas',
      type: TransactionType.expense,
      iconKey: 'pets',
      colorValue: 0xFF00897B,
    );
    await ctrl.saveCategory(customCat);
    await ctrl.saveTransaction(
      MoneyTransaction(
        id: 't_pet',
        type: TransactionType.expense,
        amount: 12000,
        categoryId: 'cat_custom',
        paymentMethodId: 'pm_cash',
        date: DateTime(2026, 12, 8, 12),
      ),
    );

    await ctrl.deleteCategory('cat_custom');
    expect(ctrl.activeCategories.any((c) => c.id == 'cat_custom'), isFalse);
    final sums = ctrl.categorySummaries(TransactionType.expense);
    expect(sums.first.category.name, 'Mascotas');
    expect(sums.first.amount, 12000);
  });
}
