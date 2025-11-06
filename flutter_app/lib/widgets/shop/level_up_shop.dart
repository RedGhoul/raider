import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/attribute.dart';
import '../../state/character_state.dart';
import '../../controllers/game_controller.dart';

class LevelUpShop extends ConsumerWidget {
  const LevelUpShop({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final character = ref.watch(characterProvider);
    final controller = ref.read(gameControllerProvider);

    // Randomly select 3 attributes to improve
    final availableAttributes = [
      AttributeType.strength,
      AttributeType.dexterity,
      AttributeType.vitality,
      AttributeType.defense,
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Choose 2 attributes to improve',
          style: TextStyle(
            fontSize: 18,
            color: Colors.white70,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        ...availableAttributes.take(3).map((type) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _AttributeCard(
                type: type,
                currentValue: character.getTotalAttribute(type),
                onSelect: () {
                  controller.character.improveAttribute(type, 1);
                  controller.character.gainExperience(
                    -(character.getExperienceForNextLevel()),
                  );
                  controller.game.closeShop();
                },
              ),
            )),
      ],
    );
  }
}

class _AttributeCard extends StatelessWidget {
  final AttributeType type;
  final int currentValue;
  final VoidCallback onSelect;

  const _AttributeCard({
    required this.type,
    required this.currentValue,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.grey.shade800,
      child: InkWell(
        onTap: onSelect,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                _getAttributeIcon(type),
                size: 32,
                color: _getAttributeColor(type),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      type.displayName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      type.description,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Current: $currentValue → ${currentValue + 1}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.greenAccent,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward,
                color: Colors.white,
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getAttributeIcon(AttributeType type) {
    switch (type) {
      case AttributeType.strength:
        return Icons.fitness_center;
      case AttributeType.dexterity:
        return Icons.speed;
      case AttributeType.vitality:
        return Icons.favorite;
      case AttributeType.defense:
        return Icons.shield;
      case AttributeType.charisma:
        return Icons.star;
      case AttributeType.health:
        return Icons.health_and_safety;
      case AttributeType.damage:
        return Icons.whatshot;
      case AttributeType.luck:
        return Icons.casino;
    }
  }

  Color _getAttributeColor(AttributeType type) {
    switch (type) {
      case AttributeType.strength:
        return Colors.red;
      case AttributeType.dexterity:
        return Colors.yellow;
      case AttributeType.vitality:
        return Colors.pink;
      case AttributeType.defense:
        return Colors.blue;
      case AttributeType.charisma:
        return Colors.purple;
      case AttributeType.health:
        return Colors.green;
      case AttributeType.damage:
        return Colors.orange;
      case AttributeType.luck:
        return Colors.cyan;
    }
  }
}
