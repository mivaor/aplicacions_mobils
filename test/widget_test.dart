// ============================================================================
// Pruebas automáticas de la app (widget tests).
// Se ejecutan con:  flutter test
//
// Un widget test "monta" la app en memoria, simula toques y escritura,
// y comprueba con expect() que aparece lo que debería.
// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// IMPORTANTE: "formularis_navegacio" es el nombre del proyecto
// (el "name:" de pubspec.yaml). Si tu proyecto se llama distinto, cámbialo.
import 'package:formularis_navegacio/main.dart';

void main() {
  // Prueba 1: la pantalla inicial muestra todos los controles pedidos.
  testWidgets('La primera pantalla mostra el formulari complet', (tester) async {
    await tester.pumpWidget(const MyApp()); // monta la app

    expect(find.byKey(const Key('campNom')), findsOneWidget);
    expect(find.byKey(const Key('campCorreu')), findsOneWidget);
    expect(find.byKey(const Key('dropdownCiutat')), findsOneWidget);
    expect(find.byKey(const Key('checkTermes')), findsOneWidget);
    expect(find.text('Accepto els termes i condicions'), findsOneWidget);
  });

  // Prueba 2: si se envía vacío, aparecen los errores de validación
  // y NO se navega a la segunda pantalla.
  testWidgets('Enviar buit mostra errors de validació', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.byKey(const Key('botoEnviar')));
    await tester.pump(); // redibuja para que se vean los errores

    expect(find.text('Escriu el teu nom'), findsOneWidget);
    expect(find.text('Escriu el teu correu'), findsOneWidget);
    expect(find.text('Resum de les dades'), findsNothing); // seguimos en la pantalla 1
  });

  // Prueba 3: un correo mal escrito da error.
  testWidgets('Un correu invàlid es rebutja', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.enterText(find.byKey(const Key('campNom')), 'Anna');
    await tester.enterText(find.byKey(const Key('campCorreu')), 'annasensearroba');
    await tester.tap(find.byKey(const Key('botoEnviar')));
    await tester.pump();

    expect(find.text('El correu no és vàlid'), findsOneWidget);
  });

  // Prueba 4: flujo completo -> rellenar, navegar, confirmar y
  // comprobar que el valor devuelto aparece en la primera pantalla.
  testWidgets('Navega a la segona pantalla i retorna un valor', (tester) async {
    await tester.pumpWidget(const MyApp());

    // Rellenamos los campos de texto.
    await tester.enterText(find.byKey(const Key('campNom')), 'Anna');
    await tester.enterText(find.byKey(const Key('campCorreu')), 'anna@exemple.cat');

    // Abrimos el desplegable y elegimos "Girona".
    // (.last porque el texto puede aparecer dos veces mientras el menú está abierto)
    await tester.tap(find.byKey(const Key('dropdownCiutat')));
    await tester.pumpAndSettle(); // espera a que termine la animación del menú
    await tester.tap(find.text('Girona').last);
    await tester.pumpAndSettle();

    // Marcamos el checkbox.
    await tester.tap(find.byKey(const Key('checkTermes')));
    await tester.pump();

    // Enviamos y esperamos a que termine la animación de navegación.
    await tester.tap(find.byKey(const Key('botoEnviar')));
    await tester.pumpAndSettle();

    // Estamos en la pantalla 2 y muestra los datos recibidos.
    expect(find.text('Resum de les dades'), findsOneWidget);
    expect(find.text('Anna'), findsOneWidget);
    expect(find.text('anna@exemple.cat'), findsOneWidget);
    expect(find.text('Girona'), findsOneWidget);

    // Confirmamos: la pantalla 2 se cierra y devuelve un texto.
    await tester.tap(find.byKey(const Key('botoConfirmar')));
    await tester.pumpAndSettle();

    // De vuelta en la pantalla 1, se muestra el valor devuelto.
    expect(find.text('Formulari d\'inscripció'), findsOneWidget);
    expect(find.text('Inscripció confirmada per a Anna (Girona)'), findsOneWidget);
  });

  // Prueba 5: sin aceptar los términos no se navega.
  testWidgets('Sense acceptar els termes no es navega', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.enterText(find.byKey(const Key('campNom')), 'Anna');
    await tester.enterText(find.byKey(const Key('campCorreu')), 'anna@exemple.cat');
    await tester.tap(find.byKey(const Key('dropdownCiutat')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lleida').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('botoEnviar')));
    await tester.pump();

    expect(find.text('Has d\'acceptar els termes i condicions'), findsOneWidget);
    expect(find.text('Resum de les dades'), findsNothing);
  });
}
