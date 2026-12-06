import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/fanapp_repository.dart';
import '../../models/models.dart';
import '../../widgets/async_view.dart';
import '../../widgets/match_card.dart';
import '../../widgets/cuervos_app_bar.dart';

class MatchesScreen extends StatelessWidget {
  const MatchesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = FanAppRepository();

    return Scaffold(
      appBar: const CuervosAppBar('PARTIDOS'),
      body: AsyncView<List<MatchItem>>(
        load: repo.getMatches,
        isEmpty: (data) => data.isEmpty,
        emptyMessage: 'No hay partidos cargados.',
        builder: (matches) {
          final upcoming = matches
              .where((m) => !m.isFinished && !m.isLive)
              .toList()
            ..sort((a, b) => a.matchDate.compareTo(b.matchDate));
          final played = matches.where((m) => m.isFinished).toList()
            ..sort((a, b) => b.matchDate.compareTo(a.matchDate));

          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              if (upcoming.isNotEmpty) ...[
                const _Header('Próximos'),
                for (final match in upcoming) MatchCard(match: match),
              ],
              if (played.isNotEmpty) ...[
                const _Header('Resultados'),
                for (final match in played) MatchCard(match: match),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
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
