enum TransactionType {
  expense,
  income;

  String get dbValue => name;

  String get label => this == TransactionType.expense ? 'Gasto' : 'Ingreso';

  String get pluralLabel =>
      this == TransactionType.expense ? 'Gastos' : 'Ingresos';

  static TransactionType fromDb(String value) {
    return value == 'income' ? TransactionType.income : TransactionType.expense;
  }
}

class Category {
  const Category({
    required this.id,
    required this.name,
    required this.type,
    required this.iconKey,
    required this.colorValue,
    this.sortOrder = 0,
    this.isArchived = false,
  });

  final String id;
  final String name;
  final TransactionType type;
  final String iconKey;
  final int colorValue;
  final int sortOrder;
  final bool isArchived;

  Category copyWith({
    String? id,
    String? name,
    TransactionType? type,
    String? iconKey,
    int? colorValue,
    int? sortOrder,
    bool? isArchived,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      iconKey: iconKey ?? this.iconKey,
      colorValue: colorValue ?? this.colorValue,
      sortOrder: sortOrder ?? this.sortOrder,
      isArchived: isArchived ?? this.isArchived,
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'name': name,
    'type': type.dbValue,
    'icon_key': iconKey,
    'color_value': colorValue,
    'sort_order': sortOrder,
    'is_archived': isArchived ? 1 : 0,
  };

  factory Category.fromMap(Map<String, Object?> map) => Category(
    id: map['id']! as String,
    name: map['name']! as String,
    type: TransactionType.fromDb(map['type']! as String),
    iconKey: map['icon_key']! as String,
    colorValue: map['color_value']! as int,
    sortOrder: (map['sort_order'] as int?) ?? 0,
    isArchived: ((map['is_archived'] as int?) ?? 0) == 1,
  );
}

class Subcategory {
  const Subcategory({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.iconKey,
    this.sortOrder = 0,
    this.isArchived = false,
  });

  final String id;
  final String categoryId;
  final String name;
  final String iconKey;
  final int sortOrder;
  final bool isArchived;

  Subcategory copyWith({
    String? id,
    String? categoryId,
    String? name,
    String? iconKey,
    int? sortOrder,
    bool? isArchived,
  }) {
    return Subcategory(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      iconKey: iconKey ?? this.iconKey,
      sortOrder: sortOrder ?? this.sortOrder,
      isArchived: isArchived ?? this.isArchived,
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'category_id': categoryId,
    'name': name,
    'icon_key': iconKey,
    'sort_order': sortOrder,
    'is_archived': isArchived ? 1 : 0,
  };

  factory Subcategory.fromMap(Map<String, Object?> map) => Subcategory(
    id: map['id']! as String,
    categoryId: map['category_id']! as String,
    name: map['name']! as String,
    iconKey: map['icon_key']! as String,
    sortOrder: (map['sort_order'] as int?) ?? 0,
    isArchived: ((map['is_archived'] as int?) ?? 0) == 1,
  );
}

class PaymentMethod {
  const PaymentMethod({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.colorValue,
    this.sortOrder = 0,
    this.isArchived = false,
  });

  final String id;
  final String name;
  final String iconKey;
  final int colorValue;
  final int sortOrder;
  final bool isArchived;

  PaymentMethod copyWith({
    String? id,
    String? name,
    String? iconKey,
    int? colorValue,
    int? sortOrder,
    bool? isArchived,
  }) {
    return PaymentMethod(
      id: id ?? this.id,
      name: name ?? this.name,
      iconKey: iconKey ?? this.iconKey,
      colorValue: colorValue ?? this.colorValue,
      sortOrder: sortOrder ?? this.sortOrder,
      isArchived: isArchived ?? this.isArchived,
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'name': name,
    'icon_key': iconKey,
    'color_value': colorValue,
    'sort_order': sortOrder,
    'is_archived': isArchived ? 1 : 0,
  };

  factory PaymentMethod.fromMap(Map<String, Object?> map) => PaymentMethod(
    id: map['id']! as String,
    name: map['name']! as String,
    iconKey: map['icon_key']! as String,
    colorValue: map['color_value']! as int,
    sortOrder: (map['sort_order'] as int?) ?? 0,
    isArchived: ((map['is_archived'] as int?) ?? 0) == 1,
  );
}

class MoneyTransaction {
  const MoneyTransaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.categoryId,
    this.subcategoryId,
    required this.paymentMethodId,
    required this.date,
    this.note = '',
  });

  final String id;
  final TransactionType type;
  final double amount;
  final String categoryId;
  final String? subcategoryId;
  final String paymentMethodId;
  final DateTime date;
  final String note;

  MoneyTransaction copyWith({
    String? id,
    TransactionType? type,
    double? amount,
    String? categoryId,
    String? subcategoryId,
    bool clearSubcategory = false,
    String? paymentMethodId,
    DateTime? date,
    String? note,
  }) {
    return MoneyTransaction(
      id: id ?? this.id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      subcategoryId: clearSubcategory
          ? null
          : (subcategoryId ?? this.subcategoryId),
      paymentMethodId: paymentMethodId ?? this.paymentMethodId,
      date: date ?? this.date,
      note: note ?? this.note,
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'type': type.dbValue,
    'amount': amount,
    'category_id': categoryId,
    'subcategory_id': subcategoryId,
    'payment_method_id': paymentMethodId,
    'date_ms': date.millisecondsSinceEpoch,
    'note': note,
  };

  factory MoneyTransaction.fromMap(Map<String, Object?> map) =>
      MoneyTransaction(
        id: map['id']! as String,
        type: TransactionType.fromDb(map['type']! as String),
        amount: (map['amount']! as num).toDouble(),
        categoryId: map['category_id']! as String,
        subcategoryId: map['subcategory_id'] as String?,
        paymentMethodId: map['payment_method_id']! as String,
        date: DateTime.fromMillisecondsSinceEpoch(map['date_ms']! as int),
        note: (map['note'] as String?) ?? '',
      );
}

class AppSettings {
  const AppSettings({
    this.currencySymbol = r'$',
    this.defaultPaymentMethodId,
    this.themePreference = 'system',
  });

  final String currencySymbol;
  final String? defaultPaymentMethodId;
  final String themePreference; // 'system', 'light', 'dark'

  AppSettings copyWith({
    String? currencySymbol,
    String? defaultPaymentMethodId,
    String? themePreference,
  }) {
    return AppSettings(
      currencySymbol: currencySymbol ?? this.currencySymbol,
      defaultPaymentMethodId:
          defaultPaymentMethodId ?? this.defaultPaymentMethodId,
      themePreference: themePreference ?? this.themePreference,
    );
  }
}

class SubcategorySummary {
  const SubcategorySummary({
    required this.subcategory,
    required this.amount,
    required this.count,
    required this.percentageOfCategory,
    required this.percentageOfTotal,
  });

  final Subcategory? subcategory; // null = "Sin subcategoría"
  final double amount;
  final int count;
  final double percentageOfCategory;
  final double percentageOfTotal;
}

class CategorySummary {
  const CategorySummary({
    required this.category,
    required this.amount,
    required this.count,
    required this.percentage,
    required this.subcategories,
  });

  final Category category;
  final double amount;
  final int count;
  final double percentage;
  final List<SubcategorySummary> subcategories;
}

class PaymentMethodSummary {
  const PaymentMethodSummary({
    required this.paymentMethod,
    required this.expenseAmount,
    required this.incomeAmount,
    required this.count,
    required this.expensePercentage,
  });

  final PaymentMethod paymentMethod;
  final double expenseAmount;
  final double incomeAmount;
  final int count;
  final double expensePercentage;
}

class MonthlyTrend {
  const MonthlyTrend({
    required this.month,
    required this.income,
    required this.expense,
  });

  final DateTime month;
  final double income;
  final double expense;

  double get balance => income - expense;
}
