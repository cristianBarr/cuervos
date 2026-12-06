// Modelos de La Tribuna (comunidad) y auspiciantes.

class CommunityPost {
  const CommunityPost({
    required this.id,
    required this.authorName,
    required this.body,
    required this.kind,
    required this.likesCount,
    required this.likedByMe,
    required this.createdAt,
    this.place,
    this.plan,
    this.scheduledAt,
    this.requirements,
    this.contribution,
    this.attendeesCount = 0,
    this.attending = false,
  });

  final int id;
  final String authorName;
  final String body;
  final String kind;
  final int likesCount;
  final bool likedByMe;
  final DateTime createdAt;

  final String? place;
  final String? plan;
  final DateTime? scheduledAt;
  final String? requirements;
  final String? contribution;

  final int attendeesCount;
  final bool attending;

  bool get isJuntada => kind == 'juntada';

  CommunityPost copyWith({
    int? likesCount,
    bool? likedByMe,
    int? attendeesCount,
    bool? attending,
  }) =>
      CommunityPost(
        id: id,
        authorName: authorName,
        body: body,
        kind: kind,
        likesCount: likesCount ?? this.likesCount,
        likedByMe: likedByMe ?? this.likedByMe,
        createdAt: createdAt,
        place: place,
        plan: plan,
        scheduledAt: scheduledAt,
        requirements: requirements,
        contribution: contribution,
        attendeesCount: attendeesCount ?? this.attendeesCount,
        attending: attending ?? this.attending,
      );

  factory CommunityPost.fromJson(Map<String, dynamic> json) => CommunityPost(
        id: json['id'] as int,
        authorName: json['author_name'] as String? ?? 'Hincha',
        // Tolerante a propósito: si el día de mañana el endpoint devuelve un
        // body nulo (o un payload de otra forma), la pantalla muestra el post
        // vacío en vez de reventar con "null is not a subtype of String".
        body: json['body'] as String? ?? '',
        kind: json['kind'] as String? ?? 'general',
        likesCount: json['likes_count'] as int? ?? 0,
        likedByMe: json['liked_by_me'] as bool? ?? false,
        createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
        place: json['place'] as String?,
        plan: json['plan'] as String?,
        scheduledAt: json['scheduled_at'] == null
            ? null
            : DateTime.parse(json['scheduled_at'] as String).toLocal(),
        requirements: json['requirements'] as String?,
        contribution: json['contribution'] as String?,
        attendeesCount: json['attendees_count'] as int? ?? 0,
        attending: json['attending'] as bool? ?? false,
      );
}

class CommunityRoom {
  const CommunityRoom({
    required this.id,
    required this.name,
    required this.category,
    required this.postsCount,
    this.description,
  });

  final int id;
  final String name;
  final String category;
  final int postsCount;
  final String? description;

  factory CommunityRoom.fromJson(Map<String, dynamic> json) => CommunityRoom(
        id: json['id'] as int,
        name: json['name'] as String? ?? '',
        category: json['category'] as String? ?? 'general',
        postsCount: json['posts_count'] as int? ?? 0,
        description: json['description'] as String?,
      );
}

class Sponsor {
  const Sponsor({
    required this.id,
    required this.name,
    required this.ctaLabel,
    this.tagline,
    this.ctaUrl,
    this.imageUrl,
  });

  final int id;
  final String name;
  final String ctaLabel;
  final String? tagline;
  final String? ctaUrl;
  final String? imageUrl;

  factory Sponsor.fromJson(Map<String, dynamic> json) => Sponsor(
        id: json['id'] as int,
        name: json['name'] as String? ?? '',
        ctaLabel: json['cta_label'] as String? ?? 'Ver más',
        tagline: json['tagline'] as String?,
        ctaUrl: json['cta_url'] as String?,
        imageUrl: json['image_url'] as String?,
      );
}
