import 'package:flutter/material.dart';

import '../../core/config.dart';
import '../../core/theme.dart';
import '../../data/fanapp_repository.dart';
import '../../models/models.dart';
import '../../widgets/async_view.dart';
import '../../widgets/match_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = FanAppRepository();

    return Scaffold(
      appBar: AppBar(
        title: const Text('CUERVOS'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.sports_soccer, size: 22),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(top: 8, bottom: 24),
        children: [
          const _SectionTitle('Próximo partido'),
          AsyncView<List<MatchItem>>(
            load: () => repo.getMatches(teamId: AppConfig.sanLorenzoTeamId),
            isEmpty: (data) => data.isEmpty,
            emptyMessage: 'No hay partidos cargados.',
            builder: (matches) {
              final now = DateTime.now();
              final upcoming = matches
                  .where((m) => !m.isFinished && m.matchDate.isAfter(now))
                  .toList()
                ..sort((a, b) => a.matchDate.compareTo(b.matchDate));
              final next = upcoming.isNotEmpty ? upcoming.first : matches.first;
              return MatchCard(match: next);
            },
          ),
          const SizedBox(height: 12),
          const _SectionTitle('Tabla de posiciones'),
          AsyncView<List<Standing>>(
            load: repo.getStandings,
            isEmpty: (data) => data.isEmpty,
            emptyMessage: 'La tabla todavía no está cargada.',
            builder: (standings) => _StandingsPreview(standings: standings),
          ),
          const SizedBox(height: 12),
          const _SectionTitle('Últimas noticias'),
          AsyncView<List<Post>>(
            load: () => repo.getPosts(limit: 3),
            isEmpty: (data) => data.isEmpty,
            emptyMessage: 'No hay noticias publicadas.',
            builder: (posts) => Column(
              children: [for (final post in posts) _NewsTile(post: post)],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
          color: AppColors.azul,
        ),
      ),
    );
  }
}

class _StandingsPreview extends StatelessWidget {
  const _StandingsPreview({required this.standings});

  final List<Standing> standings;

  @override
  Widget build(BuildContext context) {
    final top = standings.take(5).toList();
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          for (final row in top)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: AppColors.textoSuave.withValues(alpha: 0.08),
                  ),
                ),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 22,
                    child: Text(
                      '${row.position}',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      row.team?.display ?? 'Equipo ${row.teamId}',
                      style: TextStyle(
                        fontWeight: row.teamId == AppConfig.sanLorenzoTeamId
                            ? FontWeight.w800
                            : FontWeight.w500,
                        color: row.teamId == AppConfig.sanLorenzoTeamId
                            ? AppColors.azul
                            : AppColors.texto,
                      ),
                    ),
                  ),
                  Text(
                    '${row.points} pts',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _NewsTile extends StatelessWidget {
  const _NewsTile({required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    final d = post.publishedAt;
    final date = '${d.day.toString().padLeft(2, '0')}/'
        '${d.month.toString().padLeft(2, '0')}';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                post.category.toUpperCase(),
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: AppColors.grana,
                ),
              ),
              const Spacer(),
              Text(date, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
          const SizedBox(height: 6),
          Text(post.title, style: Theme.of(context).textTheme.titleMedium),
          if (post.summary != null) ...[
            const SizedBox(height: 4),
            Text(
              post.summary!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}
