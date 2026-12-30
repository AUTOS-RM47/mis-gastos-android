import 'dart:math';

import '../models/models.dart';

class SeedData {
  SeedData._();

  static List<Category> defaultCategories() => const [
    // Gastos
    Category(
      id: 'cat_food',
      name: 'Alimentación',
      type: TransactionType.expense,
      iconKey: 'restaurant',
      colorValue: 0xFFE65100,
      sortOrder: 0,
    ),
    Category(
      id: 'cat_transport',
      name: 'Transporte',
      type: TransactionType.expense,
      iconKey: 'directions_car',
      colorValue: 0xFF1565C0,
      sortOrder: 1,
    ),
    Category(
      id: 'cat_home',
      name: 'Hogar y Servicios',
      type: TransactionType.expense,
      iconKey: 'home',
      colorValue: 0xFF00897B,
      sortOrder: 2,
    ),
    Category(
      id: 'cat_health',
      name: 'Salud y Cuidado',
      type: TransactionType.expense,
      iconKey: 'medical_services',
      colorValue: 0xFFC62828,
      sortOrder: 3,
    ),
    Category(
      id: 'cat_shopping',
      name: 'Compras',
      type: TransactionType.expense,
      iconKey: 'shopping_bag',
      colorValue: 0xFF6A1B9A,
      sortOrder: 4,
    ),
    Category(
      id: 'cat_leisure',
      name: 'Ocio y Salidas',
      type: TransactionType.expense,
      iconKey: 'sports_esports',
      colorValue: 0xFF3949AB,
      sortOrder: 5,
    ),
    Category(
      id: 'cat_other_exp',
      name: 'Otros Gastos',
      type: TransactionType.expense,
      iconKey: 'more_horiz',
      colorValue: 0xFF546E7A,
      sortOrder: 6,
    ),

    // Ingresos
    Category(
      id: 'cat_salary',
      name: 'Sueldo / Trabajo',
      type: TransactionType.income,
      iconKey: 'payments',
      colorValue: 0xFF2E7D32,
      sortOrder: 0,
    ),
    Category(
      id: 'cat_freelance',
      name: 'Independiente',
      type: TransactionType.income,
      iconKey: 'laptop_mac',
      colorValue: 0xFF00838F,
      sortOrder: 1,
    ),
    Category(
      id: 'cat_invest',
      name: 'Inversiones y Otros',
      type: TransactionType.income,
      iconKey: 'trending_up',
      colorValue: 0xFF1E88E5,
      sortOrder: 2,
    ),
  ];

  static List<Subcategory> defaultSubcategories() => const [
    // Alimentación
    Subcategory(
      id: 'sub_super',
      categoryId: 'cat_food',
      name: 'Supermercado',
      iconKey: 'shopping_cart',
      sortOrder: 0,
    ),
    Subcategory(
      id: 'sub_market',
      categoryId: 'cat_food',
      name: 'Verdulería / Almacén',
      iconKey: 'storefront',
      sortOrder: 1,
    ),
    Subcategory(
      id: 'sub_eatout',
      categoryId: 'cat_food',
      name: 'Comida afuera',
      iconKey: 'fastfood',
      sortOrder: 2,
    ),
    Subcategory(
      id: 'sub_cafe',
      categoryId: 'cat_food',
      name: 'Cafetería',
      iconKey: 'local_cafe',
      sortOrder: 3,
    ),
    Subcategory(
      id: 'sub_delivery',
      categoryId: 'cat_food',
      name: 'Delivery',
      iconKey: 'delivery_dining',
      sortOrder: 4,
    ),

    // Transporte
    Subcategory(
      id: 'sub_bus',
      categoryId: 'cat_transport',
      name: 'Colectivo / Subte',
      iconKey: 'directions_bus',
      sortOrder: 0,
    ),
    Subcategory(
      id: 'sub_fuel',
      categoryId: 'cat_transport',
      name: 'Nafta',
      iconKey: 'local_gas_station',
      sortOrder: 1,
    ),
    Subcategory(
      id: 'sub_taxi',
      categoryId: 'cat_transport',
      name: 'Taxi / App',
      iconKey: 'local_taxi',
      sortOrder: 2,
    ),
    Subcategory(
      id: 'sub_parking',
      categoryId: 'cat_transport',
      name: 'Estacionamiento',
      iconKey: 'local_parking',
      sortOrder: 3,
    ),

    // Hogar
    Subcategory(
      id: 'sub_rent',
      categoryId: 'cat_home',
      name: 'Alquiler / Expensas',
      iconKey: 'apartment',
      sortOrder: 0,
    ),
    Subcategory(
      id: 'sub_electric',
      categoryId: 'cat_home',
      name: 'Luz',
      iconKey: 'bolt',
      sortOrder: 1,
    ),
    Subcategory(
      id: 'sub_gas',
      categoryId: 'cat_home',
      name: 'Gas',
      iconKey: 'local_fire_department',
      sortOrder: 2,
    ),
    Subcategory(
      id: 'sub_water',
      categoryId: 'cat_home',
      name: 'Agua',
      iconKey: 'water_drop',
      sortOrder: 3,
    ),
    Subcategory(
      id: 'sub_internet',
      categoryId: 'cat_home',
      name: 'Internet / Celular',
      iconKey: 'wifi',
      sortOrder: 4,
    ),

    // Salud
    Subcategory(
      id: 'sub_pharmacy',
      categoryId: 'cat_health',
      name: 'Farmacia',
      iconKey: 'medication',
      sortOrder: 0,
    ),
    Subcategory(
      id: 'sub_doctor',
      categoryId: 'cat_health',
      name: 'Médico / Prepaga',
      iconKey: 'local_hospital',
      sortOrder: 1,
    ),
    Subcategory(
      id: 'sub_gym',
      categoryId: 'cat_health',
      name: 'Gimnasio',
      iconKey: 'fitness_center',
      sortOrder: 2,
    ),

    // Compras
    Subcategory(
      id: 'sub_clothes',
      categoryId: 'cat_shopping',
      name: 'Ropa y Calzado',
      iconKey: 'checkroom',
      sortOrder: 0,
    ),
    Subcategory(
      id: 'sub_tech',
      categoryId: 'cat_shopping',
      name: 'Tecnología',
      iconKey: 'devices',
      sortOrder: 1,
    ),
    Subcategory(
      id: 'sub_gifts',
      categoryId: 'cat_shopping',
      name: 'Regalos',
      iconKey: 'card_giftcard',
      sortOrder: 2,
    ),

    // Ocio
    Subcategory(
      id: 'sub_streaming',
      categoryId: 'cat_leisure',
      name: 'Suscripciones',
      iconKey: 'subscriptions',
      sortOrder: 0,
    ),
    Subcategory(
      id: 'sub_cinema',
      categoryId: 'cat_leisure',
      name: 'Cine / Eventos',
      iconKey: 'movie',
      sortOrder: 1,
    ),
    Subcategory(
      id: 'sub_travel',
      categoryId: 'cat_leisure',
      name: 'Viajes',
      iconKey: 'flight',
      sortOrder: 2,
    ),

    // Otros gastos
    Subcategory(
      id: 'sub_taxes',
      categoryId: 'cat_other_exp',
      name: 'Impuestos',
      iconKey: 'account_balance',
      sortOrder: 0,
    ),
    Subcategory(
      id: 'sub_misc',
      categoryId: 'cat_other_exp',
      name: 'Varios',
      iconKey: 'receipt_long',
      sortOrder: 1,
    ),

    // Ingresos - Sueldo
    Subcategory(
      id: 'sub_main_salary',
      categoryId: 'cat_salary',
      name: 'Sueldo mensual',
      iconKey: 'work',
      sortOrder: 0,
    ),
    Subcategory(
      id: 'sub_bonus',
      categoryId: 'cat_salary',
      name: 'Aguinaldo / Bono',
      iconKey: 'star',
      sortOrder: 1,
    ),

    // Ingresos - Independiente
    Subcategory(
      id: 'sub_services',
      categoryId: 'cat_freelance',
      name: 'Honorarios',
      iconKey: 'laptop_mac',
      sortOrder: 0,
    ),
    Subcategory(
      id: 'sub_sales',
      categoryId: 'cat_freelance',
      name: 'Ventas',
      iconKey: 'point_of_sale',
      sortOrder: 1,
    ),

    // Ingresos - Inversiones
    Subcategory(
      id: 'sub_yields',
      categoryId: 'cat_invest',
      name: 'Rendimientos',
      iconKey: 'savings',
      sortOrder: 0,
    ),
    Subcategory(
      id: 'sub_refund',
      categoryId: 'cat_invest',
      name: 'Reintegros',
      iconKey: 'replay',
      sortOrder: 1,
    ),
  ];

  static List<PaymentMethod> defaultPaymentMethods() => const [
    PaymentMethod(
      id: 'pm_cash',
      name: 'Efectivo',
      iconKey: 'payments',
      colorValue: 0xFF2E7D32,
      sortOrder: 0,
    ),
    PaymentMethod(
      id: 'pm_debit',
      name: 'Débito',
      iconKey: 'credit_card',
      colorValue: 0xFF1565C0,
      sortOrder: 1,
    ),
    PaymentMethod(
      id: 'pm_credit',
      name: 'Crédito',
      iconKey: 'credit_score',
      colorValue: 0xFF6A1B9A,
      sortOrder: 2,
    ),
    PaymentMethod(
      id: 'pm_mp',
      name: 'Mercado Pago',
      iconKey: 'qr_code_2',
      colorValue: 0xFF009EE3,
      sortOrder: 3,
    ),
    PaymentMethod(
      id: 'pm_transfer',
      name: 'Transferencia',
      iconKey: 'account_balance',
      colorValue: 0xFF00897B,
      sortOrder: 4,
    ),
  ];

  static List<MoneyTransaction> sampleTransactions(DateTime referenceMonth) {
    final List<MoneyTransaction> list = [];
    int seq = 1;

    DateTime dayInMonth(DateTime base, int day) {
      final maxDay = DateTime(base.year, base.month + 1, 0).day;
      return DateTime(base.year, base.month, min(day, maxDay), 12, 0);
    }

    for (int offset = 0; offset < 4; offset++) {
      final m = DateTime(referenceMonth.year, referenceMonth.month - offset, 1);
      final factor = 1.0 - (offset * 0.06);

      void addTx(
        TransactionType type,
        double amount,
        String cat,
        String? sub,
        String pm,
        int day,
        String note,
      ) {
        list.add(
          MoneyTransaction(
            id: 'sample_${seq++}',
            type: type,
            amount: (amount * factor / 100).round() * 100.0,
            categoryId: cat,
            subcategoryId: sub,
            paymentMethodId: pm,
            date: dayInMonth(m, day),
            note: note,
          ),
        );
      }

      addTx(TransactionType.income, 950000, 'cat_salary', 'sub_main_salary', 'pm_transfer', 2, 'Haberes mensuales');
      addTx(TransactionType.income, 165000, 'cat_freelance', 'sub_services', 'pm_mp', 14, 'Proyecto cliente');
      addTx(TransactionType.income, 32000, 'cat_invest', 'sub_yields', 'pm_mp', 20, 'Rendimiento billetera');

      addTx(TransactionType.expense, 320000, 'cat_home', 'sub_rent', 'pm_transfer', 5, 'Alquiler y expensas');
      addTx(TransactionType.expense, 28500, 'cat_home', 'sub_electric', 'pm_mp', 8, 'Factura luz');
      addTx(TransactionType.expense, 24000, 'cat_home', 'sub_internet', 'pm_credit', 10, 'Fibra + celular');

      addTx(TransactionType.expense, 86400, 'cat_food', 'sub_super', 'pm_debit', 4, 'Compra semanal');
      addTx(TransactionType.expense, 62300, 'cat_food', 'sub_super', 'pm_credit', 16, 'Supermercado');
      addTx(TransactionType.expense, 21500, 'cat_food', 'sub_market', 'pm_cash', 11, 'Verdulería');
      addTx(TransactionType.expense, 18900, 'cat_food', 'sub_eatout', 'pm_mp', 13, 'Almuerzo');
      addTx(TransactionType.expense, 9400, 'cat_food', 'sub_cafe', 'pm_mp', 19, 'Café con medialunas');

      addTx(TransactionType.expense, 48000, 'cat_transport', 'sub_fuel', 'pm_credit', 7, 'Tanque lleno');
      addTx(TransactionType.expense, 14500, 'cat_transport', 'sub_bus', 'pm_mp', 12, 'Carga SUBE');
      addTx(TransactionType.expense, 11200, 'cat_transport', 'sub_taxi', 'pm_cash', 21, 'Viaje noche');

      addTx(TransactionType.expense, 34000, 'cat_health', 'sub_pharmacy', 'pm_debit', 9, 'Farmacia');
      addTx(TransactionType.expense, 29000, 'cat_health', 'sub_gym', 'pm_credit', 3, 'Cuota gimnasio');

      addTx(TransactionType.expense, 54000, 'cat_shopping', 'sub_clothes', 'pm_credit', 18, 'Zapatillas / ropa');
      addTx(TransactionType.expense, 19500, 'cat_leisure', 'sub_streaming', 'pm_credit', 6, 'Plataformas');
      addTx(TransactionType.expense, 26000, 'cat_leisure', 'sub_cinema', 'pm_mp', 22, 'Salida fin de semana');
    }

    return list;
  }
}
