// Smoke test de la app de Equipos y Jugadores.
//
// Verifica que la app arranca y muestra la pantalla principal (título "Equipos"
// y el botón para crear un equipo) sin depender de que la API esté disponible.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:equipos_app/main.dart';

void main() {
  testWidgets('La pantalla principal muestra el título y la acción de crear',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    // Un solo frame: no usamos pumpAndSettle para no esperar a la llamada de red.
    await tester.pump();

    // Título de la AppBar.
    expect(find.text('Equipos'), findsOneWidget);

    // Botón flotante para crear un equipo.
    expect(find.widgetWithText(FloatingActionButton, 'Equipo'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
  });
}
