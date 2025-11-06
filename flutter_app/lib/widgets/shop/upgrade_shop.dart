import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/attribute.dart';
import '../../state/character_state.dart';
import '../../controllers/game_controller.dart';

class UpgradeShop extends ConsumerWidget {
  const UpgradeShop({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final character = ref.watch(characterProvider);
    final controller = ref.read(gameControllerProvider);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Upgrade Points: ${character.upgradePoints}',
          style: const TextStyle(
            fontSize: 18,
            color: Colors.cyanAccent,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Spend upgrade points to improve your stats',
          style: TextStyle(
            fontSize: 14,
            color: Colors.white70,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        _UpgradeOption(
          title: 'Max Health +10',
          cost: 1,
          canAfford: character.upgradePoints >= 1,
          onPurchase: () {
            controller.character.spendUpgradePoints(1);
            controller.character.copyWith(
              maxHealth: character.maxHealth + 10,
            );
          },
        ),
        const SizedBox(height: 12),
        _UpgradeOption(
          title: 'Damage +2',
          cost: 1,
          canAfford: character.upgradePoints >= 1,
          onPurchase: () {
            controller.character.spendUpgradePoints(1);
            controller.character.improveAttribute(AttributeType.damage, 2);
          },
        ),
        const SizedBox(height: 12),
        _UpgradeOption(
          title: 'Max Armor +5',
          cost: 1,
          canAfford: character.upgradePoints >= 1,
          onPurchase: () {
            controller.character.spendUpgradePoints(1);
            controller.character.copyWith(
              maxArmor: character.maxArmor + 5,
            );
          },
        ),
      ],
    );
  }
}

class _UpgradeOption extends StatelessWidget {
  final String title;
  final int cost;
  final bool canAfford;
  final VoidCallback onPurchase;

  const _UpgradeOption({
    required this.title,
    required this.cost,
    required this.canAfford,
    required this.onPurchase,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: canAfford ? Colors.grey.shade800 : Colors.grey.shade900,
      child: InkWell(
        onTap: canAfford ? onPurchase : null,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: canAfford ? Colors.white : Colors.grey,
                ),
              ),
              Row(
                children: [
                  Icon(
                    Icons.upgrade,
                    size: 20,
                    color: canAfford ? Colors.cyanAccent : Colors.grey,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '$cost',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: canAfford ? Colors.cyanAccent : Colors.grey,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
