// Tests del parseo de los modelos que devuelve la API.
//
// Lo importante que se cubre acá: que un JSON incompleto no rompa la app. La
// API puede agregar o dejar de mandar campos, y una pantalla no debería
// explotar por eso.
import 'package:cuervos/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MatchItem', () {
    test('parsea un partido completo', () {
      final partido = MatchItem.fromJson({
        'id': 1,
        'match_date': '2026-12-12T22:00:00Z',
        'stadium': 'Nuevo Gasómetro',
        'home_score': 2,
        'away_score': 1,
        'status': 'finished',
        'competition': 'Liga Profesional',
        'home_team': {'id': 1, 'name': 'San Lorenzo', 'short_name': 'CASLA'},
        'away_team': {'id': 2, 'name': 'Huracán', 'short_name': 'HUR'},
      });

      expect(partido.homeTeam?.display, 'CASLA');
      expect(partido.awayTeam?.name, 'Huracán');
      expect(partido.homeScore, 2);
      expect(partido.isFinished, isTrue);
      expect(partido.isLive, isFalse);
    });

    test('tolera campos faltantes', () {
      final partido = MatchItem.fromJson({
        'id': 2,
        'match_date': '2026-01-01T00:00:00Z',
      });

      expect(partido.stadium, '');
      expect(partido.homeScore, 0);
      expect(partido.status, 'scheduled');
      expect(partido.homeTeam, isNull);
      expect(partido.competition, isNull);
    });

    test('la fecha viene en UTC y se pasa a hora local', () {
      final partido = MatchItem.fromJson({
        'id': 3,
        'match_date': '2026-12-12T22:00:00Z',
      });

      expect(partido.matchDate.isUtc, isFalse);
    });
  });

  group('TeamMini', () {
    test('usa el nombre corto y cae al largo', () {
      const conCorto = TeamMini(id: 1, name: 'San Lorenzo', shortName: 'CASLA');
      const sinCorto = TeamMini(id: 2, name: 'Boca Juniors');

      expect(conCorto.display, 'CASLA');
      expect(sinCorto.display, 'Boca Juniors');
    });
  });

  group('Post', () {
    test('parsea y aplica defaults', () {
      final noticia = Post.fromJson({
        'id': 10,
        'title': 'Nuevo refuerzo',
        'slug': 'nuevo-refuerzo',
        'published_at': '2026-12-01T12:00:00Z',
      });

      expect(noticia.title, 'Nuevo refuerzo');
      expect(noticia.body, '');
      expect(noticia.category, 'club');
      expect(noticia.imageUrl, isNull);
    });
  });

  group('Standing', () {
    test('parsea la tabla de posiciones', () {
      final fila = Standing.fromJson({
        'team_id': 1,
        'position': 3,
        'played': 15,
        'won': 8,
        'drawn': 4,
        'lost': 3,
        'goals_for': 22,
        'goals_against': 14,
        'points': 28,
        'goal_difference': 8,
        'team': {'id': 1, 'name': 'San Lorenzo'},
      });

      expect(fila.position, 3);
      expect(fila.points, 28);
      expect(fila.team?.name, 'San Lorenzo');
    });

    test('los números faltantes quedan en cero', () {
      final fila = Standing.fromJson({'team_id': 9});

      expect(fila.played, 0);
      expect(fila.points, 0);
      expect(fila.team, isNull);
    });
  });

  group('Player', () {
    test('parsea un jugador del plantel', () {
      final jugador = Player.fromJson({
        'id': 5,
        'team_id': 1,
        'name': 'Adam Bareiro',
        'position': 'FW',
        'shirt_number': 9,
      });

      expect(jugador.name, 'Adam Bareiro');
      expect(jugador.shirtNumber, 9);
      expect(jugador.photoUrl, isNull);
    });
  });
}
