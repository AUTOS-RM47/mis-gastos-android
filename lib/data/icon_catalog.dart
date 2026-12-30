import 'package:material_ui/material_ui.dart';

class AppIconEntry {
  const AppIconEntry(this.key, this.label, this.icon, this.group);

  final String key;
  final String label;
  final IconData icon;
  final String group;
}

class IconCatalog {
  IconCatalog._();

  static const List<AppIconEntry> entries = [
    // Alimentación
    AppIconEntry('restaurant', 'Comida', Icons.restaurant, 'Alimentación'),
    AppIconEntry(
      'shopping_cart',
      'Supermercado',
      Icons.shopping_cart,
      'Alimentación',
    ),
    AppIconEntry(
      'storefront',
      'Almacén / Feria',
      Icons.storefront,
      'Alimentación',
    ),
    AppIconEntry('fastfood', 'Comida rápida', Icons.fastfood, 'Alimentación'),
    AppIconEntry('local_cafe', 'Café', Icons.local_cafe, 'Alimentación'),
    AppIconEntry(
      'delivery_dining',
      'Delivery',
      Icons.delivery_dining,
      'Alimentación',
    ),
    AppIconEntry('local_bar', 'Bebidas', Icons.local_bar, 'Alimentación'),
    AppIconEntry('bakery_dining', 'Panadería', Icons.bakery_dining, 'Alimentación'),

    // Transporte
    AppIconEntry(
      'directions_car',
      'Auto',
      Icons.directions_car,
      'Transporte',
    ),
    AppIconEntry(
      'directions_bus',
      'Colectivo',
      Icons.directions_bus,
      'Transporte',
    ),
    AppIconEntry(
      'local_gas_station',
      'Nafta',
      Icons.local_gas_station,
      'Transporte',
    ),
    AppIconEntry('local_taxi', 'Taxi / App', Icons.local_taxi, 'Transporte'),
    AppIconEntry(
      'local_parking',
      'Estacionamiento',
      Icons.local_parking,
      'Transporte',
    ),
    AppIconEntry('two_wheeler', 'Moto / Bici', Icons.two_wheeler, 'Transporte'),
    AppIconEntry('train', 'Tren / Subte', Icons.train, 'Transporte'),

    // Hogar y Servicios
    AppIconEntry('home', 'Hogar', Icons.home, 'Hogar'),
    AppIconEntry('apartment', 'Alquiler / Expensas', Icons.apartment, 'Hogar'),
    AppIconEntry('bolt', 'Luz', Icons.bolt, 'Hogar'),
    AppIconEntry('local_fire_department', 'Gas', Icons.local_fire_department, 'Hogar'),
    AppIconEntry('water_drop', 'Agua', Icons.water_drop, 'Hogar'),
    AppIconEntry('wifi', 'Internet / WiFi', Icons.wifi, 'Hogar'),
    AppIconEntry('smartphone', 'Celular', Icons.smartphone, 'Hogar'),
    AppIconEntry('build', 'Arreglos', Icons.build, 'Hogar'),
    AppIconEntry('cleaning_services', 'Limpieza', Icons.cleaning_services, 'Hogar'),

    // Salud y Educación
    AppIconEntry('medical_services', 'Salud', Icons.medical_services, 'Salud'),
    AppIconEntry('medication', 'Farmacia', Icons.medication, 'Salud'),
    AppIconEntry('local_hospital', 'Médico', Icons.local_hospital, 'Salud'),
    AppIconEntry('fitness_center', 'Gimnasio', Icons.fitness_center, 'Salud'),
    AppIconEntry('spa', 'Cuidado personal', Icons.spa, 'Salud'),
    AppIconEntry('school', 'Educación', Icons.school, 'Salud'),
    AppIconEntry('pets', 'Mascotas', Icons.pets, 'Salud'),

    // Compras y Ocio
    AppIconEntry('shopping_bag', 'Compras', Icons.shopping_bag, 'Compras'),
    AppIconEntry('checkroom', 'Ropa', Icons.checkroom, 'Compras'),
    AppIconEntry('devices', 'Tecnología', Icons.devices, 'Compras'),
    AppIconEntry('chair', 'Muebles / Bazar', Icons.chair, 'Compras'),
    AppIconEntry('card_giftcard', 'Regalos', Icons.card_giftcard, 'Compras'),
    AppIconEntry('sports_esports', 'Ocio / Juegos', Icons.sports_esports, 'Ocio'),
    AppIconEntry('subscriptions', 'Suscripciones', Icons.subscriptions, 'Ocio'),
    AppIconEntry('movie', 'Cine / Salidas', Icons.movie, 'Ocio'),
    AppIconEntry('flight', 'Viajes', Icons.flight, 'Ocio'),
    AppIconEntry('sports_soccer', 'Deportes', Icons.sports_soccer, 'Ocio'),
    AppIconEntry('music_note', 'Música', Icons.music_note, 'Ocio'),

    // Finanzas, Ingresos y Pagos
    AppIconEntry('payments', 'Efectivo / Sueldo', Icons.payments, 'Finanzas'),
    AppIconEntry('credit_card', 'Tarjeta Débito', Icons.credit_card, 'Finanzas'),
    AppIconEntry('credit_score', 'Tarjeta Crédito', Icons.credit_score, 'Finanzas'),
    AppIconEntry(
      'account_balance_wallet',
      'Billetera Virtual',
      Icons.account_balance_wallet,
      'Finanzas',
    ),
    AppIconEntry('qr_code_2', 'QR / Mercado Pago', Icons.qr_code_2, 'Finanzas'),
    AppIconEntry('account_balance', 'Banco / Impuestos', Icons.account_balance, 'Finanzas'),
    AppIconEntry('work', 'Trabajo', Icons.work, 'Finanzas'),
    AppIconEntry('laptop_mac', 'Freelance', Icons.laptop_mac, 'Finanzas'),
    AppIconEntry('point_of_sale', 'Ventas', Icons.point_of_sale, 'Finanzas'),
    AppIconEntry('trending_up', 'Inversiones', Icons.trending_up, 'Finanzas'),
    AppIconEntry('savings', 'Ahorros', Icons.savings, 'Finanzas'),
    AppIconEntry('star', 'Bono / Aguinaldo', Icons.star, 'Finanzas'),
    AppIconEntry('replay', 'Reintegro', Icons.replay, 'Finanzas'),
    AppIconEntry('redeem', 'Premio / Regalo', Icons.redeem, 'Finanzas'),
    AppIconEntry('receipt_long', 'Varios', Icons.receipt_long, 'Finanzas'),
    AppIconEntry('more_horiz', 'Otros', Icons.more_horiz, 'Finanzas'),
  ];

  static final Map<String, IconData> _byKey = {
    for (final entry in entries) entry.key: entry.icon,
  };

  static IconData iconFor(String key) {
    return _byKey[key] ?? Icons.category;
  }

  static const List<int> palette = [
    0xFFE65100, // Naranja
    0xFF1565C0, // Azul
    0xFF00897B, // Verde azulado
    0xFFC62828, // Rojo
    0xFF6A1B9A, // Violeta
    0xFF3949AB, // Índigo
    0xFF2E7D32, // Verde
    0xFF00838F, // Cian
    0xFFD81B60, // Rosa
    0xFFF9A825, // Ámbar
    0xFF5D4037, // Marrón
    0xFF546E7A, // Gris pizarra
    0xFF009EE3, // Celeste Mercado Pago
    0xFF1E88E5, // Azul claro
  ];
}
