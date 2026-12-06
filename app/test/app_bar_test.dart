// Tests de la barra superior con la marca del cuervo.
import 'package:cuervos/widgets/cuervos_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  /// Busca la imagen de la marca por su ruta de asset.
  final marca = find.byWidgetPredicate((w) =>
      w is Image &&
      w.image is AssetImage &&
      (w.image as AssetImage).assetName ==
          'assets/branding/cuervo-blanco-256.png');

  testWidgets('la barra muestra el título y la marca', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(appBar: CuervosAppBar('PARTIDOS')),
    ));

    expect(find.text('PARTIDOS'), findsOneWidget);
    expect(marca, findsOneWidget);
  });

  testWidgets('las acciones propias van antes de la marca', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        appBar: CuervosAppBar(
          'LA TRIBUNA',
          actions: [
            IconButton(
              tooltip: 'Salas',
              icon: const Icon(Icons.forum_outlined),
              onPressed: () {},
            ),
          ],
        ),
      ),
    ));

    expect(find.byIcon(Icons.forum_outlined), findsOneWidget);
    expect(marca, findsOneWidget);

    // La marca tiene que quedar a la derecha de la acción, no antes.
    final xAccion = tester.getCenter(find.byIcon(Icons.forum_outlined)).dx;
    final xMarca = tester.getCenter(marca).dx;
    expect(xMarca, greaterThan(xAccion));
  });

  testWidgets('el título largo no desborda', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        appBar: CuervosAppBar(
            'SALA DE DEBATE CON UN NOMBRE LARGUISIMO QUE NO ENTRA'),
      ),
    ));

    expect(tester.takeException(), isNull);
  });
}
