// Tests de la sesión: token persistido en el teléfono.
import 'package:cuervos/data/session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    Session.instance.token = null;
    Session.instance.userName = null;
  });

  test('sin token no está logueado', () {
    expect(Session.instance.isLoggedIn, isFalse);
  });

  test('un token vacío tampoco cuenta como sesión', () {
    Session.instance.token = '';
    expect(Session.instance.isLoggedIn, isFalse);
  });

  test('save persiste y load recupera del teléfono', () async {
    await Session.instance.save('jwt-123', 'Cristian');

    expect(Session.instance.isLoggedIn, isTrue);

    // Se simula reiniciar la app: memoria limpia, se relee de prefs.
    Session.instance.token = null;
    Session.instance.userName = null;
    await Session.instance.load();

    expect(Session.instance.token, 'jwt-123');
    expect(Session.instance.userName, 'Cristian');
    expect(Session.instance.isLoggedIn, isTrue);
  });

  test('clear borra la sesión de memoria y del teléfono', () async {
    await Session.instance.save('jwt-123', 'Cristian');
    await Session.instance.clear();

    expect(Session.instance.token, isNull);
    expect(Session.instance.userName, isNull);

    Session.instance.token = 'basura';
    await Session.instance.load();
    expect(Session.instance.token, isNull);
  });
}
