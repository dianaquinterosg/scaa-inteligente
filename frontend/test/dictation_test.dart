import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaa_inteligente/pictograms/pictogram_screen.dart';

import 'pictogram_test.dart' show FakeCatalog;

void main() {
  const channel = MethodChannel('scaa/dictation');
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  testWidgets('dictation leaves editable text without starting search', (
    tester,
  ) async {
    final pending = Completer<String?>();
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'listen') return pending.future;
      if (call.method == 'finish') pending.complete('lavar las manos');
      return null;
    });
    final catalog = FakeCatalog();
    await tester.pumpWidget(
      MaterialApp(home: PictogramScreen(store: catalog, administration: true)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Dictar descripción'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Terminar'));
    await tester.pumpAndSettle();
    final field = find.byType(TextFormField);
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller.text,
      'lavar las manos',
    );
    expect(catalog.searchCalls, 0);
    await tester.enterText(field, 'secar las manos');
    await tester.tap(find.text('Buscar'));
    await tester.pumpAndSettle();
    expect(catalog.searchCalls, 1);
  });

  testWidgets('cancellation preserves the typed description', (tester) async {
    final pending = Completer<String?>();
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'listen') return pending.future;
      if (call.method == 'cancel') pending.complete(null);
      return null;
    });
    await tester.pumpWidget(
      MaterialApp(
        home: PictogramScreen(store: FakeCatalog(), administration: true),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'jabón');
    await tester.tap(find.byTooltip('Dictar descripción'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.text('jabón'), findsOneWidget);
  });

  testWidgets('denied permission gives a text fallback', (tester) async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'listen') throw PlatformException(code: 'permission');
      return null;
    });
    await tester.pumpWidget(
      MaterialApp(
        home: PictogramScreen(store: FakeCatalog(), administration: true),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Dictar descripción'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Puedes escribir la descripción'),
      findsOneWidget,
    );
    await tester.tap(find.text('Cerrar'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'jabón');
    expect(find.text('jabón'), findsOneWidget);
  });
}
