import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaa_inteligente/main.dart';
import 'package:scaa_inteligente/pictograms/catalog_api.dart';
import 'package:scaa_inteligente/profile.dart';
import 'package:scaa_inteligente/pictograms/pictogram_image.dart';
import 'package:scaa_inteligente/routines/routine_api.dart';
import 'package:scaa_inteligente/routines/routine_editor.dart';
import 'package:scaa_inteligente/routines/routine_viewer.dart';

import 'pictogram_test.dart' show FakeCatalog;
import 'profile_test.dart' show FakeAdminAccess, FakeStore, enterAdministration;
import 'routine_test.dart' show FakeRoutines, savedPicture;

RoutineData routine(int count) => RoutineData(
  id: count,
  name: 'Rutina de $count',
  steps: [
    for (var i = 1; i <= count; i++)
      RoutineStep(label: 'Acción $i', pictogram: savedPicture, approved: true),
  ],
);

class SlowRoutines extends FakeRoutines {
  final detail = Completer<RoutineData>();

  @override
  Future<RoutineData> get(int id) => detail.future;
}

Future<void> press(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'Recomendaciones usa una tarjeta del mismo tamaño en administración',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(900, 1180));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        ScaaApp(
          adminAccess: FakeAdminAccess(),
          profileStore: FakeStore(ProfileData(alias: 'Perfil de ensayo')),
          catalogStore: FakeCatalog(),
          routineStore: FakeRoutines(),
        ),
      );
      expect(find.text('Recomendaciones'), findsNothing);
      await enterAdministration(tester);

      Finder card(String label) =>
          find.ancestor(of: find.text(label), matching: find.byType(InkWell));
      final recommendations = card('Recomendaciones');
      expect(
        tester.getSize(recommendations),
        tester.getSize(card('Pictogramas')),
      );
      expect(tester.getSize(recommendations), tester.getSize(card('Rutinas')));
      await tester.ensureVisible(recommendations);
      await tester.tap(recommendations);
      await tester.pumpAndSettle();
      expect(find.text('SCAA · Recomendaciones'), findsOneWidget);
      await tester.tap(find.byTooltip('Volver a visualización'));
      await tester.pumpAndSettle();
      expect(find.text('Recomendaciones'), findsNothing);
    },
  );

  testWidgets(
    'La credencial errónea no carga perfil y perder sesión cierra la edición',
    (tester) async {
      final access = FakeAdminAccess();
      final store = FakeStore(ProfileData(alias: 'Perfil privado'));
      await tester.pumpWidget(
        ScaaApp(adminAccess: access, profileStore: store),
      );
      await tester.pumpAndSettle();
      expect(store.loads, 0);
      await press(tester, 'Acceso de administración');
      await tester.enterText(
        find.byKey(const ValueKey('admin-password')),
        'incorrecta',
      );
      await press(tester, 'Confirmar acceso');
      expect(find.text('Credencial incorrecta.'), findsOneWidget);
      expect(store.loads, 0);
      await tester.enterText(
        find.byKey(const ValueKey('admin-password')),
        'credencial de prueba',
      );
      await press(tester, 'Confirmar acceso');
      expect(find.text('¡Hola, Perfil privado!'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('edit-profile')));
      await tester.pumpAndSettle();
      await access.signOut();
      await tester.pumpAndSettle();
      expect(find.text('¡Hola!'), findsOneWidget);
      expect(find.text('Perfil privado'), findsNothing);
      expect(find.byKey(const ValueKey('save-profile')), findsNothing);
    },
  );

  final speech = <String>[];
  const channel = MethodChannel('scaa/speech_output');
  setUp(() {
    speech.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          expect(call.method, 'speak');
          speech.add(call.arguments as String);
          return null;
        });
  });
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });
  for (final size in [
    const Size(1180, 820),
    const Size(820, 1180),
    const Size(420, 980),
  ]) {
    testWidgets('Bienvenida: saludo, tarjetas táctiles y navegación en $size', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(size);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(() async {
        tester.platformDispatcher.clearTextScaleFactorTestValue();
        await tester.binding.setSurfaceSize(null);
      });
      await tester.pumpWidget(
        ScaaApp(
          adminAccess: FakeAdminAccess(),
          profileStore: FakeStore(ProfileData(alias: 'Sol del Valle')),
          catalogStore: FakeCatalog(),
          routineStore: FakeRoutines(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('¡Hola!'), findsOneWidget);
      expect(find.text('¡Hola, Sol del Valle!'), findsNothing);
      expect(find.text('Tu espacio de comunicación'), findsOneWidget);
      expect(find.text('Perfil y contexto'), findsNothing);

      Finder destination(String label) =>
          find.ancestor(of: find.text(label), matching: find.byType(InkWell));
      final pictures = tester.getRect(destination('Pictogramas'));
      final routines = tester.getRect(destination('Rutinas'));
      expect(pictures.shortestSide, greaterThanOrEqualTo(192));
      expect(routines.shortestSide, greaterThanOrEqualTo(192));
      if (size.width < 680) {
        expect(pictures.bottom, lessThan(routines.top));
        expect(find.byTooltip('Acceso de administración'), findsOneWidget);
      } else {
        expect(pictures.top, routines.top);
        expect(pictures.right, lessThan(routines.left));
      }
      await tester.ensureVisible(destination('Pictogramas'));
      await tester.tapAt(
        tester.getTopLeft(destination('Pictogramas')) + const Offset(35, 35),
      );
      await tester.pumpAndSettle();
      expect(find.text('SCAA · Pictogramas'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.ensureVisible(destination('Rutinas'));
      await tester.tapAt(
        tester.getTopLeft(destination('Rutinas')) + const Offset(35, 35),
      );
      await tester.pumpAndSettle();
      expect(find.text('SCAA · Rutinas'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'Primer inicio: acceso deliberado, salida y nuevo inicio en visualización',
    (tester) async {
      final profile = FakeStore();
      final catalog = FakeCatalog();
      final routines = FakeRoutines();
      Widget app() => ScaaApp(
        adminAccess: FakeAdminAccess(),
        key: UniqueKey(),
        profileStore: profile,
        catalogStore: catalog,
        routineStore: routines,
      );
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(find.text('Modo visualización'), findsOneWidget);
      expect(find.text('¡Hola!'), findsOneWidget);
      expect(find.text('Configurar perfil'), findsNothing);
      await press(tester, 'Acceso de administración');
      await press(tester, 'Cancelar');
      expect(find.text('Modo visualización'), findsOneWidget);
      await enterAdministration(tester);
      expect(find.text('Configurar perfil'), findsOneWidget);
      await press(tester, 'Cancelar');
      expect(find.text('Modo administración'), findsOneWidget);
      await press(tester, 'Volver a visualización');
      expect(find.text('Configurar perfil'), findsNothing);
      await enterAdministration(tester);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(find.text('Modo visualización'), findsOneWidget);
      expect(profile.saves, 0);
    },
  );

  testWidgets(
    'Catálogo reutilizado en ambos modos con filtrado y controles solo administrativos',
    (tester) async {
      final catalog = FakeCatalog()
        ..entries.addAll([
          const Pictogram(
            id: 11,
            label: 'Jabón',
            imagePath: '/soap.png',
            categoryIds: [1],
          ),
          const Pictogram(
            id: 12,
            label: 'Mesa',
            imagePath: '/table.png',
            categoryIds: [2],
          ),
        ]);
      await tester.pumpWidget(
        ScaaApp(
          adminAccess: FakeAdminAccess(),
          profileStore: FakeStore(),
          catalogStore: catalog,
          routineStore: FakeRoutines(),
        ),
      );
      await tester.pumpAndSettle();
      await press(tester, 'Pictogramas');
      expect(find.text('Jabón'), findsOneWidget);
      expect(find.text('Mesa'), findsOneWidget);
      expect(find.text('Abrir'), findsNothing);
      expect(find.text('Importar imagen'), findsNothing);
      expect(find.text('Administrar categorías'), findsNothing);
      await press(tester, 'Higiene');
      expect(catalog.lastFilter, 1);
      expect(find.text('Jabón'), findsOneWidget);
      expect(find.text('Mesa'), findsNothing);
      await tester.tap(find.byTooltip('Escuchar Jabón'));
      await tester.pumpAndSettle();
      expect(speech, ['Jabón']);
      expect(catalog.searchCalls, 0);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await enterAdministration(tester);
      await press(tester, 'Cancelar');
      await press(tester, 'Pictogramas');
      expect(find.text('Abrir'), findsWidgets);
      expect(find.byTooltip('Escuchar Jabón'), findsNothing);
      expect(find.text('Importar imagen'), findsOneWidget);
      expect(find.text('Administrar categorías'), findsOneWidget);
      await tester.tap(find.byTooltip('Volver a visualización'));
      await tester.pumpAndSettle();
      expect(find.text('Modo visualización'), findsOneWidget);
    },
  );

  for (final size in [const Size(820, 1180), const Size(1180, 820)]) {
    for (final count in [1, maxRoutineSteps]) {
      testWidgets(
        'Visor de $count pasos en $size conserva orden y solo lectura',
        (tester) async {
          await tester.binding.setSurfaceSize(size);
          tester.platformDispatcher.textScaleFactorTestValue = 2;
          addTearDown(() async {
            tester.platformDispatcher.clearTextScaleFactorTestValue();
            await tester.binding.setSurfaceSize(null);
          });
          final routines = FakeRoutines()..saved.add(routine(count));
          await tester.pumpWidget(
            ScaaApp(
              adminAccess: FakeAdminAccess(),
              profileStore: FakeStore(),
              catalogStore: FakeCatalog(),
              routineStore: routines,
            ),
          );
          await tester.pumpAndSettle();
          await press(tester, 'Rutinas');
          expect(find.text('Crear rutina'), findsNothing);
          await press(tester, 'Rutina de $count');
          expect(find.byType(RoutineViewer), findsOneWidget);
          expect(find.byType(RoutineEditor), findsNothing);
          expect(find.text('Guardar rutina'), findsNothing);
          final sequence = find.byKey(const ValueKey('routine-sequence'));
          final scroll = tester.widget<SingleChildScrollView>(sequence);
          expect(scroll.scrollDirection, Axis.horizontal);
          expect(find.byType(PictogramImage), findsNWidgets(count));
          final x = [
            for (var i = 1; i <= count; i++)
              tester.getCenter(find.text('Acción $i')).dx,
          ];
          expect(x, orderedEquals([...x]..sort()));
          expect(x.toSet(), hasLength(count));
          if (count == maxRoutineSteps) {
            expect(scroll.controller!.position.maxScrollExtent, greaterThan(0));
            await tester.drag(sequence, const Offset(-5000, 0));
            await tester.pumpAndSettle();
            final last = tester.getCenter(find.text('Acción $count'));
            expect(last.dx, inInclusiveRange(0, size.width));
          } else {
            expect(scroll.controller!.position.maxScrollExtent, 0);
          }
          final play = find.byTooltip('Escuchar Acción $count');
          await tester.ensureVisible(play);
          await tester.tap(play);
          await tester.pumpAndSettle();
          expect(speech, ['Acción $count']);
          expect(tester.takeException(), isNull);
          expect(
            routines.generateCalls + routines.saveCalls + routines.deleted,
            0,
          );
        },
      );
    }
  }

  testWidgets(
    'Una carga administrativa demorada no puede abrir el editor después de salir',
    (tester) async {
      final routines = SlowRoutines()..saved.add(routine(1));
      await tester.pumpWidget(
        ScaaApp(
          adminAccess: FakeAdminAccess(),
          profileStore: FakeStore(),
          catalogStore: FakeCatalog(),
          routineStore: routines,
        ),
      );
      await tester.pumpAndSettle();
      await enterAdministration(tester);
      await press(tester, 'Cancelar');
      await press(tester, 'Rutinas');
      await tester.tap(find.text('Rutina de 1'));
      await tester.pump();
      await tester.tap(find.byTooltip('Volver a visualización'));
      routines.detail.complete(routine(1));
      await tester.pumpAndSettle();
      expect(find.text('Modo visualización'), findsOneWidget);
      expect(find.byType(RoutineEditor), findsNothing);
      expect(find.byType(RoutineViewer), findsNothing);
    },
  );
}
