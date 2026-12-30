import 'package:flutter/foundation.dart' hide Category;

import '../data/app_repository.dart';
import '../models/models.dart';
import '../utils/formatters.dart';

class FinanceController extends ChangeNotifier {
  FinanceController(this._repo, {DateTime? initialMonth})
    : _selectedMonth = DateTime(
        (initialMonth ?? DateTime.now()).year,
        (initialMonth ?? DateTime.now()).month,
        1,
      );

  final AppRepository _repo;

  bool isLoading = true;
  DateTime _selectedMonth;
  DateTime get selectedMonth => _selectedMonth;

  TransactionType? typeFilter;
  String? categoryFilterId;
  String? paymentMethodFilterId;
  String searchQuery = '';

  List<Category> _allCategories = [];
  List<Subcategory> _allSubcategories = [];
  List<PaymentMethod> _allPaymentMethods = [];
  List<MoneyTransaction> _monthTransactions = [];
  List<MoneyTransaction> _sixMonthTransactions = [];
  AppSettings settings = const AppSettings();

  int _idCounter = 0;
  String nextId(String prefix) {
    _idCounter++;
    return '${prefix}_${DateTime.now().microsecondsSinceEpoch}_$_idCounter';
  }

  List<Category> get activeCategories =>
      _allCategories.where((c) => !c.isArchived).toList();

  List<Category> categoriesByType(TransactionType type) =>
      activeCategories.where((c) => c.type == type).toList();

  List<Subcategory> subcategoriesFor(String categoryId) => _allSubcategories
      .where((s) => !s.isArchived && s.categoryId == categoryId)
      .toList();

  List<PaymentMethod> get activePaymentMethods =>
      _allPaymentMethods.where((p) => !p.isArchived).toList();

  Category? findCategory(String id) {
    for (final c in _allCategories) {
      if (c.id == id) return c;
    }
    return null;
  }

  Subcategory? findSubcategory(String? id) {
    if (id == null) return null;
    for (final s in _allSubcategories) {
      if (s.id == id) return s;
    }
    return null;
  }

  PaymentMethod? findPaymentMethod(String id) {
    for (final p in _allPaymentMethods) {
      if (p.id == id) return p;
    }
    return null;
  }

  List<MoneyTransaction> get monthTransactions => _monthTransactions;

  List<MoneyTransaction> get filteredTransactions {
    final q = searchQuery.trim().toLowerCase();
    return _monthTransactions.where((tx) {
      if (typeFilter != null && tx.type != typeFilter) return false;
      if (categoryFilterId != null && tx.categoryId != categoryFilterId) {
        return false;
      }
      if (paymentMethodFilterId != null &&
          tx.paymentMethodId != paymentMethodFilterId) {
        return false;
      }
      if (q.isNotEmpty) {
        final cat = findCategory(tx.categoryId)?.name.toLowerCase() ?? '';
        final sub = findSubcategory(tx.subcategoryId)?.name.toLowerCase() ?? '';
        final pm =
            findPaymentMethod(tx.paymentMethodId)?.name.toLowerCase() ?? '';
        final note = tx.note.toLowerCase();
        if (!cat.contains(q) &&
            !sub.contains(q) &&
            !pm.contains(q) &&
            !note.contains(q)) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  double get totalIncome => _monthTransactions
      .where((t) => t.type == TransactionType.income)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get totalExpense => _monthTransactions
      .where((t) => t.type == TransactionType.expense)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get balance => totalIncome - totalExpense;

  Future<void> initialize() async {
    isLoading = true;
    notifyListeners();
    await _repo.init();
    await reload();
  }

  Future<void> reload() async {
    _allCategories = await _repo.getCategories(includeArchived: true);
    _allSubcategories = await _repo.getSubcategories(includeArchived: true);
    _allPaymentMethods = await _repo.getPaymentMethods(includeArchived: true);
    settings = await _repo.getSettings();

    final monthStart = DateTime(_selectedMonth.year, _selectedMonth.month, 1);
    final nextMonthStart = DateTime(
      _selectedMonth.year,
      _selectedMonth.month + 1,
      1,
    );
    final sixMonthsAgo = DateTime(
      _selectedMonth.year,
      _selectedMonth.month - 5,
      1,
    );

    _sixMonthTransactions = await _repo.getTransactions(
      from: sixMonthsAgo,
      to: nextMonthStart,
    );
    _monthTransactions = _sixMonthTransactions
        .where((t) => !t.date.isBefore(monthStart) && t.date.isBefore(nextMonthStart))
        .toList();

    isLoading = false;
    notifyListeners();
  }

  Future<void> selectMonth(DateTime month) async {
    _selectedMonth = DateTime(month.year, month.month, 1);
    await reload();
  }

  Future<void> previousMonth() =>
      selectMonth(DateTime(_selectedMonth.year, _selectedMonth.month - 1, 1));

  Future<void> nextMonth() =>
      selectMonth(DateTime(_selectedMonth.year, _selectedMonth.month + 1, 1));

  void setFilters({
    TransactionType? type,
    bool clearType = false,
    String? categoryId,
    bool clearCategory = false,
    String? paymentMethodId,
    bool clearPaymentMethod = false,
    String? query,
  }) {
    if (clearType) {
      typeFilter = null;
    } else if (type != null) {
      typeFilter = type;
    }
    if (clearCategory) {
      categoryFilterId = null;
    } else if (categoryId != null) {
      categoryFilterId = categoryId;
    }
    if (clearPaymentMethod) {
      paymentMethodFilterId = null;
    } else if (paymentMethodId != null) {
      paymentMethodFilterId = paymentMethodId;
    }
    if (query != null) {
      searchQuery = query;
    }
    notifyListeners();
  }

  void clearFilters() {
    typeFilter = null;
    categoryFilterId = null;
    paymentMethodFilterId = null;
    searchQuery = '';
    notifyListeners();
  }

  Future<void> saveTransaction(MoneyTransaction tx) async {
    await _repo.upsertTransaction(tx);
    // Remember last used payment method for speed on next entry
    if (settings.defaultPaymentMethodId != tx.paymentMethodId) {
      settings = settings.copyWith(defaultPaymentMethodId: tx.paymentMethodId);
      await _repo.saveSettings(settings);
    }
    await reload();
  }

  Future<void> deleteTransaction(String id) async {
    await _repo.deleteTransaction(id);
    await reload();
  }

  Future<void> saveCategory(Category category) async {
    await _repo.upsertCategory(category);
    await reload();
  }

  Future<void> deleteCategory(String id) async {
    await _repo.deleteOrArchiveCategory(id);
    await reload();
  }

  Future<void> saveSubcategory(Subcategory subcategory) async {
    await _repo.upsertSubcategory(subcategory);
    await reload();
  }

  Future<void> deleteSubcategory(String id) async {
    await _repo.deleteOrArchiveSubcategory(id);
    await reload();
  }

  Future<void> savePaymentMethod(PaymentMethod method) async {
    await _repo.upsertPaymentMethod(method);
    await reload();
  }

  Future<void> deletePaymentMethod(String id) async {
    await _repo.deleteOrArchivePaymentMethod(id);
    await reload();
  }

  Future<void> updateSettings(AppSettings newSettings) async {
    settings = newSettings;
    await _repo.saveSettings(newSettings);
    notifyListeners();
  }

  Future<void> loadSampleData() async {
    await _repo.insertSampleTransactions(_selectedMonth);
    await reload();
  }

  Future<void> clearAllData() async {
    await _repo.clearAllTransactions();
    await reload();
  }

  List<CategorySummary> categorySummaries(TransactionType type) {
    final txs = _monthTransactions.where((t) => t.type == type).toList();
    final total = txs.fold(0.0, (sum, t) => sum + t.amount);
    if (txs.isEmpty) return const [];

    final Map<String, List<MoneyTransaction>> byCat = {};
    for (final tx in txs) {
      byCat.putIfAbsent(tx.categoryId, () => []).add(tx);
    }

    final summaries = <CategorySummary>[];
    for (final entry in byCat.entries) {
      final cat =
          findCategory(entry.key) ??
          Category(
            id: entry.key,
            name: 'Categoría eliminada',
            type: type,
            iconKey: 'more_horiz',
            colorValue: 0xFF78909C,
          );
      final catAmount = entry.value.fold(0.0, (s, t) => s + t.amount);

      final Map<String?, List<MoneyTransaction>> bySub = {};
      for (final tx in entry.value) {
        bySub.putIfAbsent(tx.subcategoryId, () => []).add(tx);
      }

      final subs = <SubcategorySummary>[];
      for (final subEntry in bySub.entries) {
        final subAmount = subEntry.value.fold(0.0, (s, t) => s + t.amount);
        subs.add(
          SubcategorySummary(
            subcategory: findSubcategory(subEntry.key),
            amount: subAmount,
            count: subEntry.value.length,
            percentageOfCategory:
                catAmount > 0 ? (subAmount / catAmount) * 100 : 0,
            percentageOfTotal: total > 0 ? (subAmount / total) * 100 : 0,
          ),
        );
      }
      subs.sort((a, b) => b.amount.compareTo(a.amount));

      summaries.add(
        CategorySummary(
          category: cat,
          amount: catAmount,
          count: entry.value.length,
          percentage: total > 0 ? (catAmount / total) * 100 : 0,
          subcategories: subs,
        ),
      );
    }

    summaries.sort((a, b) => b.amount.compareTo(a.amount));
    return summaries;
  }

  List<PaymentMethodSummary> paymentMethodSummaries() {
    if (_monthTransactions.isEmpty) return const [];
    final totalExp = totalExpense;

    final Map<String, List<MoneyTransaction>> byPm = {};
    for (final tx in _monthTransactions) {
      byPm.putIfAbsent(tx.paymentMethodId, () => []).add(tx);
    }

    final list = <PaymentMethodSummary>[];
    for (final entry in byPm.entries) {
      final pm =
          findPaymentMethod(entry.key) ??
          PaymentMethod(
            id: entry.key,
            name: 'Otro medio',
            iconKey: 'payments',
            colorValue: 0xFF78909C,
          );
      double exp = 0;
      double inc = 0;
      for (final tx in entry.value) {
        if (tx.type == TransactionType.expense) {
          exp += tx.amount;
        } else {
          inc += tx.amount;
        }
      }
      list.add(
        PaymentMethodSummary(
          paymentMethod: pm,
          expenseAmount: exp,
          incomeAmount: inc,
          count: entry.value.length,
          expensePercentage: totalExp > 0 ? (exp / totalExp) * 100 : 0,
        ),
      );
    }
    list.sort((a, b) => b.expenseAmount.compareTo(a.expenseAmount));
    return list;
  }

  List<MonthlyTrend> monthlyTrends({int months = 6}) {
    final result = <MonthlyTrend>[];
    for (int i = months - 1; i >= 0; i--) {
      final m = DateTime(_selectedMonth.year, _selectedMonth.month - i, 1);
      final nextM = DateTime(m.year, m.month + 1, 1);
      double inc = 0;
      double exp = 0;
      for (final tx in _sixMonthTransactions) {
        if (!tx.date.isBefore(m) && tx.date.isBefore(nextM)) {
          if (tx.type == TransactionType.income) {
            inc += tx.amount;
          } else {
            exp += tx.amount;
          }
        }
      }
      result.add(MonthlyTrend(month: m, income: inc, expense: exp));
    }
    return result;
  }

  String exportMonthCsv() {
    final buf = StringBuffer();
    buf.writeln('Fecha,Tipo,Categoria,Subcategoria,Forma de pago,Monto,Nota');
    final sorted = [..._monthTransactions]
      ..sort((a, b) => a.date.compareTo(b.date));
    for (final tx in sorted) {
      final cat = findCategory(tx.categoryId)?.name ?? '';
      final sub = findSubcategory(tx.subcategoryId)?.name ?? '';
      final pm = findPaymentMethod(tx.paymentMethodId)?.name ?? '';
      final safeNote = tx.note.replaceAll('"', '""');
      buf.writeln(
        '${AppFormatters.shortDate(tx.date)},'
        '${tx.type.label},'
        '"${cat.replaceAll('"', '""')}",'
        '"${sub.replaceAll('"', '""')}",'
        '"${pm.replaceAll('"', '""')}",'
        '${tx.amount.toStringAsFixed(2)},'
        '"$safeNote"',
      );
    }
    return buf.toString();
  }
}
