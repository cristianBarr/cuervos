// Test de humo: la app arranca y muestra la marca y la navegación.
import 'package:cuervos/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Arranca en Inicio con la marca Cuervos', (tester) async {
    await tester.pumpWidget(const CuervosApp());
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('CUERVOS'), findsOneWidget);
    expect(find.text('Inicio'), findsOneWidget);
  });
}
