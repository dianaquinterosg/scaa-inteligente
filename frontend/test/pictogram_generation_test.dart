import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaa_inteligente/pictograms/catalog_api.dart';
import 'package:scaa_inteligente/pictograms/pictogram_screen.dart';

import 'pictogram_test.dart' show FakeCatalog, png;

class GeneratingCatalog extends FakeCatalog {
  @override
  Future<CatalogSearch> search(
    String query, {
    int? categoryId,
    bool alternatives = false,
  }) async {
    final result = await super.search(
      query,
      categoryId: categoryId,
      alternatives: alternatives,
    );
    return CatalogSearch(
      result.local,
      result.remote,
      result.remoteStatus,
      generationAvailable: true,
    );
  }
}

Future<void> search(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(820, 1180));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextFormField), 'botella');
  await tester.tap(find.text('Buscar'));
  await tester.pumpAndSettle();
  final generate = find.textContaining('Generar con IA');
  await tester.tap(generate);
  await tester.pump();
}

void main() {
  testWidgets(
    'generation has a cancellable request and keeps the catalog untouched',
    (tester) async {
      final catalog = GeneratingCatalog();
      var cancelled = false;
      await tester.pumpWidget(
        MaterialApp(
          home: PictogramScreen(
            store: catalog,
            administration: true,
            generateImage: (_, cancel) async {
              await cancel;
              cancelled = true;
              return null;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Generar con IA'), findsNothing);
      await search(tester);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(cancelled, isTrue);
      expect(catalog.saves, 0);
    },
  );

  testWidgets(
    'a generated candidate reaches the shared review before any save',
    (tester) async {
      final catalog = GeneratingCatalog();
      await tester.pumpWidget(
        MaterialApp(
          home: PictogramScreen(
            store: catalog,
            administration: true,
            generateImage: (label, _) async => (
              item: Pictogram(
                label: label,
                imagePath: '',
                generationProof: 'fixture',
              ),
              image: png,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await search(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Revisar propuesta'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Revisar pictograma'), findsOneWidget);
      expect(catalog.saves, 0);
    },
  );
}
