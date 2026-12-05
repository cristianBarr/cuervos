// Modelos de datos que reflejan el JSON de la FanApp API.
//
// Regla: cada clase sabe construirse desde JSON (`fromJson`) y nada más.
// No conoce HTTP ni widgets.

class TeamMini {
  const TeamMini({
    required this.id,
    required this.name,
    this.shortName,
    this.logoUrl,
  });

  final int id;
  final String name;
  final String? shortName;
  final String? logoUrl;

  factory TeamMini.fromJson(Map<String, dynamic> json) => TeamMini(
        id: json['id'] as int,
        name: json['name'] as String,
        shortName: json['short_name'] as String?,
        logoUrl: json['logo_url'] as String?,
      );

  String get display => shortName ?? name;
}

class MatchItem {
  const MatchItem({
    required this.id,
    required this.matchDate,
    required this.stadium,
    required this.homeScore,
    required this.awayScore,
    required this.status,
    this.competition,
    this.homeTeam,
    this.awayTeam,
  });

  final int id;
  final DateTime matchDate;
  final String stadium;
  final int homeScore;
  final int awayScore;
  final String status;
  final String? competition;
  final TeamMini? homeTeam;
  final TeamMini? awayTeam;

  bool get isFinished => status == 'finished';
  bool get isLive => status == 'live';

  factory MatchItem.fromJson(Map<String, dynamic> json) => MatchItem(
        id: json['id'] as int,
        matchDate: DateTime.parse(json['match_date'] as String).toLocal(),
        stadium: json['stadium'] as String? ?? '',
        homeScore: json['home_score'] as int? ?? 0,
        awayScore: json['away_score'] as int? ?? 0,
        status: json['status'] as String? ?? 'scheduled',
        competition: json['competition'] as String?,
        homeTeam: json['home_team'] == null
            ? null
            : TeamMini.fromJson(json['home_team'] as Map<String, dynamic>),
        awayTeam: json['away_team'] == null
            ? null
            : TeamMini.fromJson(json['away_team'] as Map<String, dynamic>),
      );
}

class Standing {
  const Standing({
    required this.teamId,
    required this.position,
    required this.played,
    required this.won,
    required this.drawn,
    required this.lost,
    required this.goalsFor,
    required this.goalsAgainst,
    required this.points,
    required this.goalDifference,
    this.team,
  });

  final int teamId;
  final int position;
  final int played;
  final int won;
  final int drawn;
  final int lost;
  final int goalsFor;
  final int goalsAgainst;
  final int points;
  final int goalDifference;
  final TeamMini? team;

  factory Standing.fromJson(Map<String, dynamic> json) => Standing(
        teamId: json['team_id'] as int,
        position: json['position'] as int? ?? 0,
        played: json['played'] as int? ?? 0,
        won: json['won'] as int? ?? 0,
        drawn: json['drawn'] as int? ?? 0,
        lost: json['lost'] as int? ?? 0,
        goalsFor: json['goals_for'] as int? ?? 0,
        goalsAgainst: json['goals_against'] as int? ?? 0,
        points: json['points'] as int? ?? 0,
        goalDifference: json['goal_difference'] as int? ?? 0,
        team: json['team'] == null
            ? null
            : TeamMini.fromJson(json['team'] as Map<String, dynamic>),
      );
}

class Post {
  const Post({
    required this.id,
    required this.title,
    required this.slug,
    this.body = '',
    this.summary,
    this.imageUrl,
    this.category = 'club',
    required this.publishedAt,
  });

  final int id;
  final String title;
  final String slug;
  final String body;
  final String? summary;
  final String? imageUrl;
  final String category;
  final DateTime publishedAt;

  factory Post.fromJson(Map<String, dynamic> json) => Post(
        id: json['id'] as int,
        title: json['title'] as String,
        slug: json['slug'] as String,
        body: json['body'] as String? ?? '',
        summary: json['summary'] as String?,
        imageUrl: json['image_url'] as String?,
        category: json['category'] as String? ?? 'club',
        publishedAt: DateTime.parse(json['published_at'] as String).toLocal(),
      );
}

class Player {
  const Player({
    required this.id,
    required this.teamId,
    required this.name,
    required this.position,
    this.shirtNumber,
    this.nationality,
    this.photoUrl,
  });

  final int id;
  final int teamId;
  final String name;
  final String position;
  final int? shirtNumber;
  final String? nationality;
  final String? photoUrl;

  factory Player.fromJson(Map<String, dynamic> json) => Player(
        id: json['id'] as int,
        teamId: json['team_id'] as int,
        name: json['name'] as String,
        position: json['position'] as String? ?? 'MF',
        shirtNumber: json['shirt_number'] as int?,
        nationality: json['nationality'] as String?,
        photoUrl: json['photo_url'] as String?,
      );
}
