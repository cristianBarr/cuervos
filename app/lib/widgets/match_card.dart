import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/models.dart';

/// Tarjeta de partido: equipos, marcador (o "vs"), fecha y estadio.
class MatchCard extends StatelessWidget {
  const MatchCard({super.key, required this.match});

  final MatchItem match;

  String get _home => match.homeTeam?.display ?? 'Local';
  String get _away => match.awayTeam?.display ?? 'Visitante';

  String get _score => match.isFinished || match.isLive
      ? '${match.homeScore} - ${match.awayScore}'
      : 'vs';

  String get _dateLabel {
    final d = match.matchDate;
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    final hour = d.hour.toString().padLeft(2, '0');
    final minute = d.minute.toString().padLeft(2, '0');
    return '$day/$month · $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Color(0x11000000), blurRadius: 12, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.azul.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  match.competition ?? 'Amistoso',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.azul,
                  ),
                ),
              ),
              const Spacer(),
              Text(_dateLabel, style: theme.textTheme.bodySmall),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  _home,
                  textAlign: TextAlign.end,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  _score,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: match.isLive ? AppColors.grana : AppColors.azul,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  _away,
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.stadium_outlined, size: 14, color: AppColors.textoSuave),
              const SizedBox(width: 4),
              Expanded(
                child: Text(match.stadium, style: theme.textTheme.bodySmall),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
