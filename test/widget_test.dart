import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mis_gastos/data/app_repository.dart';
import 'package:mis_gastos/main.dart';
import 'package:mis_gastos/screens/categories_screen.dart';
import 'package:mis_gastos/screens/summaries_screen.dart';
import 'package:mis_gastos/widgets/transaction_sheet.dart';

void main() {
  testWidgets('Full user flow: add expense with subcategory & payment method, view summaries & categories', (
    WidgetTester tester,
  ) async {
    final repo = InMemoryAppRepository(preloadSamples: false);
    await tester.pumpWidget(
      MisGastosApp(
        repository: repo,
        initialMonth: DateTime(2026, 12, 1),
      ),
    );
    await tester.pumpAndSettle();

    // Empty state shown
    expect(find.text('Balance del mes'), findsOneWidget);
    expect(find.text('Registrar primer movimiento'), findsOneWidget);

    // Open quick add sheet via FAB
    await tester.tap(find.text('Nuevo'));
    await tester.pumpAndSettle();

    final sheet = find.byType(TransactionSheet);
    expect(sheet, findsOneWidget);
    expect(find.text('Nuevo movimiento'), findsOneWidget);

    // Enter amount
    await tester.enterText(
      find.descendant(
        of: sheet,
        matching: find.widgetWithText(TextField, 'Monto'),
      ),
      '12500',
    );
    await tester.pumpAndSettle();

    // Select subcategory "Supermercado" and payment method "Mercado Pago" inside the sheet
    final supermercadoInSheet = find.descendant(
      of: sheet,
      matching: find.text('Supermercado'),
    );
    await tester.ensureVisible(supermercadoInSheet);
    await tester.tap(supermercadoInSheet);
    await tester.pumpAndSettle();

    final mpInSheet = find.descendant(
      of: sheet,
      matching: find.text('Mercado Pago'),
    );
    await tester.ensureVisible(mpInSheet);
    await tester.tap(mpInSheet);
    await tester.pumpAndSettle();

    // Save
    final saveBtn = find.descendant(
      of: sheet,
      matching: find.text('Guardar gasto'),
    );
    await tester.ensureVisible(saveBtn);
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();

    // Verify movement appears on Movements screen
    expect(find.text('Supermercado'), findsOneWidget);
    expect(find.text('Mercado Pago'), findsWidgets);
    expect(find.textContaining('12.500'), findsWidgets);

    // Navigate to Resúmenes
    await tester.tap(find.text('Resúmenes'));
    await tester.pumpAndSettle();

    final summaries = find.byType(SummariesScreen);
    expect(find.text('Distribución por categoría'), findsOneWidget);

    // Expand Alimentación in category summary table to verify subcategory row
    final alimentacionRow = find.descendant(
      of: summaries,
      matching: find.text('Alimentación'),
    );
    await tester.ensureVisible(alimentacionRow);
    await tester.pumpAndSettle();
    await tester.tap(alimentacionRow);
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: summaries, matching: find.text('Supermercado')),
      findsOneWidget,
    );

    final summariesScrollable = find.descendant(
      of: summaries,
      matching: find.byType(Scrollable),
    ).first;

    await tester.scrollUntilVisible(
      find.text('Resumen por forma de pago'),
      300,
      scrollable: summariesScrollable,
    );
    expect(find.text('Resumen por forma de pago'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Evolución últimos 6 meses'),
      300,
      scrollable: summariesScrollable,
    );
    expect(find.text('Evolución últimos 6 meses'), findsOneWidget);

    // Navigate to Categorías
    await tester.tap(find.text('Categorías'));
    await tester.pumpAndSettle();

    final categories = find.byType(CategoriesScreen);
    expect(find.text('Categorías y Pagos'), findsOneWidget);
    expect(find.text('Nueva categoría de gasto'), findsOneWidget);

    // Switch to Pagos tab inside Categorías
    await tester.tap(
      find.descendant(of: categories, matching: find.text('Pagos')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Agregar forma de pago'), findsOneWidget);
    expect(
      find.descendant(of: categories, matching: find.text('Mercado Pago')),
      findsOneWidget,
    );
  });
}
