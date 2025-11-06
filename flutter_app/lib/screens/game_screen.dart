import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/game_state.dart';
import '../state/character_state.dart';
import '../state/dungeon_state.dart';
import '../controllers/game_controller.dart';
import '../widgets/game_grid.dart';
import '../widgets/hud.dart';
import '../widgets/shop/level_up_shop.dart';
import '../widgets/shop/upgrade_shop.dart';

class GameScreen extends ConsumerWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameProvider);
    final dungeonState = ref.watch(dungeonProvider);
    final controller = ref.read(gameControllerProvider);

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // Background
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.grey.shade900,
                    Colors.black,
                  ],
                ),
              ),
            ),

            // Main game layout
            Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'RAID LEGACY',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.settings, color: Colors.white),
                        onPressed: () {
                          _showSettingsDialog(context, controller);
                        },
                      ),
                    ],
                  ),
                ),

                // HUD
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: HUD(),
                ),

                const SizedBox(height: 16),

                // Game Grid
                const Expanded(
                  child: GameGrid(),
                ),

                // Action buttons
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton.icon(
                        onPressed: dungeonState.selectedTiles.isEmpty
                            ? null
                            : controller.cancelSelection,
                        icon: const Icon(Icons.cancel),
                        label: const Text('Cancel'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.shade700,
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: dungeonState.selectedTiles.length >= 3 &&
                                gameState.isPlayerTurn
                            ? controller.confirmSelection
                            : null,
                        icon: const Icon(Icons.check),
                        label: Text(
                          'Confirm (${dungeonState.selectedTiles.length})',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // Game Over overlay
            if (gameState.isGameOver) _buildGameOverOverlay(context, controller),

            // Shop overlay
            if (gameState.isShopOpen) _buildShopOverlay(context, ref),
          ],
        ),
      ),
    );
  }

  Widget _buildGameOverOverlay(BuildContext context, GameController controller) {
    final character = controller.characterState;

    return Container(
      color: Colors.black.withOpacity(0.9),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'GAME OVER',
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Final Score: ${character.score}',
              style: const TextStyle(
                fontSize: 24,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Level: ${character.level}',
              style: const TextStyle(
                fontSize: 20,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: controller.resetGame,
              icon: const Icon(Icons.refresh),
              label: const Text('Play Again'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                textStyle: const TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShopOverlay(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameProvider);
    final controller = ref.read(gameControllerProvider);

    Widget shopContent;
    switch (gameState.shopType) {
      case ShopType.levelUp:
        shopContent = const LevelUpShop();
        break;
      case ShopType.upgrade:
        shopContent = const UpgradeShop();
        break;
      default:
        shopContent = const SizedBox.shrink();
    }

    return Container(
      color: Colors.black.withOpacity(0.9),
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(32),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.grey.shade900,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.purple.shade700,
              width: 2,
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  gameState.shopType.displayName,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 24),
                shopContent,
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    controller.game.closeShop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple.shade700,
                  ),
                  child: const Text('Close'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showSettingsDialog(BuildContext context, GameController controller) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Settings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.refresh),
              title: const Text('New Game'),
              onTap: () {
                Navigator.pop(context);
                controller.resetGame();
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
