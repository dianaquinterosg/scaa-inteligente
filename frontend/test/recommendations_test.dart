import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaa_inteligente/pictograms/catalog_api.dart';
import 'package:scaa_inteligente/recommendations/recommendations_screen.dart';

import 'pictogram_test.dart' show FakeCatalog;

void main() {
  testWidgets('absence of context is actionable', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RecommendationsScreen(
          catalog: FakeCatalog(),
          load: () async => (suggestions: <Pictogram>[], status: 'no_context'),
          onExitAdministration: () {},
        ),
      ),
    );
    await tester.tap(find.text('Obtener recomendaciones'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Registra intereses'), findsOneWidget);
  });

  testWidgets('individual rejection and cancelled review do not save', (
    tester,
  ) async {
    final catalog = FakeCatalog();
    await tester.pumpWidget(
      MaterialApp(
        home: RecommendationsScreen(
          catalog: catalog,
          load: () async =>
              (suggestions: [FakeCatalog.candidate], status: 'ok'),
          onExitAdministration: () {},
        ),
      ),
    );
    await tester.tap(find.text('Obtener recomendaciones'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Revisar y aceptar'));
    await tester.tap(find.text('Revisar y aceptar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Revisar pictograma'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Rechazar'));
    await tester.tap(find.text('Rechazar'));
    await tester.pumpAndSettle();
    expect(catalog.saves, 0);
    expect(
      find.text('No hay sugerencias nuevas para revisar.'),
      findsOneWidget,
    );
  });
}
