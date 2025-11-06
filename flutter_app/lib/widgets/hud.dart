import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/character_state.dart';
import '../state/game_state.dart';

class HUD extends ConsumerWidget {
  const HUD({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final character = ref.watch(characterProvider);
    final game = ref.watch(gameProvider);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Turn indicator
          Text(
            game.turn.displayName,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),

          // Health bar
          _StatBar(
            label: 'Health',
            value: character.health,
            maxValue: character.maxHealth,
            color: Colors.red,
            icon: Icons.favorite,
          ),
          const SizedBox(height: 8),

          // Armor bar
          _StatBar(
            label: 'Armor',
            value: character.armor,
            maxValue: character.maxArmor,
            color: Colors.blue,
            icon: Icons.shield,
          ),
          const SizedBox(height: 8),

          // Experience bar
          _StatBar(
            label: 'Level ${character.level}',
            value: character.experience,
            maxValue: character.getExperienceForNextLevel(),
            color: Colors.green,
            icon: Icons.star,
          ),
          const SizedBox(height: 16),

          // Resources
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _ResourceDisplay(
                icon: Icons.monetization_on,
                value: character.gold,
                color: Colors.amber,
              ),
              _ResourceDisplay(
                icon: Icons.upgrade,
                value: character.upgradePoints,
                color: Colors.cyan,
              ),
              _ResourceDisplay(
                icon: Icons.whatshot,
                value: character.getEffectiveDamage(),
                color: Colors.orange,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatBar extends StatelessWidget {
  final String label;
  final int value;
  final int maxValue;
  final Color color;
  final IconData icon;

  const _StatBar({
    required this.label,
    required this.value,
    required this.maxValue,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = maxValue > 0 ? (value / maxValue).clamp(0.0, 1.0) : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 4),
            Text(
              '$label: $value/$maxValue',
              style: const TextStyle(
                fontSize: 12,
                color: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: percentage,
            backgroundColor: Colors.grey.shade800,
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 8,
          ),
        ),
      ],
    );
  }
}

class _ResourceDisplay extends StatelessWidget {
  final IconData icon;
  final int value;
  final Color color;

  const _ResourceDisplay({
    required this.icon,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 4),
        Text(
          '$value',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}
