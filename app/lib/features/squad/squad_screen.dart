import 'package:flutter/material.dart';

import '../../core/config.dart';
import '../../core/theme.dart';
import '../../data/fanapp_repository.dart';
import '../../models/models.dart';
import '../../widgets/async_view.dart';
import '../../widgets/cuervos_app_bar.dart';

class SquadScreen extends StatelessWidget {
  const SquadScreen({super.key});

  static const _labels = <String, String>{
    'GK': 'Arqueros',
    'DF': 'Defensores',
    'MF': 'Mediocampistas',
    'FW': 'Delanteros',
  };

  @override
  Widget build(BuildContext context) {
    final repo = FanAppRepository();

    return Scaffold(
      appBar: const CuervosAppBar('PLANTEL'),
      body: AsyncView<List<Player>>(
        load: () => repo.getPlayers(teamId: AppConfig.sanLorenzoTeamId),
        isEmpty: (data) => data.isEmpty,
        emptyMessage: 'El plantel todavía no está cargado.',
        builder: (players) {
          final grouped = <String, List<Player>>{};
          for (final player in players) {
            grouped.putIfAbsent(player.position, () => []).add(player);
          }
          final order = ['GK', 'DF', 'MF', 'FW'];

          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              for (final position in order)
                // El `case` liga la lista no nula en `lista`, así no hace falta
                // el `!` ni buscar dos veces en el mapa.
                if (grouped[position] case final List<Player> lista
                    when lista.isNotEmpty) ...[
                  _Header(_labels[position] ?? position),
                  for (final player in lista) _PlayerTile(player: player),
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

class _PlayerTile extends StatelessWidget {
  const _PlayerTile({required this.player});

  final Player player;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.azul.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '${player.shirtNumber ?? '-'}',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.azul,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  player.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (player.nationality != null)
                  Text(
                    player.nationality!,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
