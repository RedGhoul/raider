import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/character_state.dart';
import '../state/dungeon_state.dart';
import '../state/game_state.dart';
import '../models/tile.dart';
import '../models/tile_type.dart';

/// Main game controller that orchestrates game logic
class GameController {
  final Ref ref;

  GameController(this.ref);

  CharacterNotifier get character => ref.read(characterProvider.notifier);
  DungeonNotifier get dungeon => ref.read(dungeonProvider.notifier);
  GameNotifier get game => ref.read(gameProvider.notifier);

  CharacterState get characterState => ref.read(characterProvider);
  DungeonState get dungeonState => ref.read(dungeonProvider);
  GameState get gameState => ref.read(gameProvider);

  /// Handle tile tap
  void onTileTap(Tile tile) {
    if (!gameState.isPlayerTurn) return;

    if (dungeonState.selectedTiles.contains(tile)) {
      // Deselect if already selected
      dungeon.deselectTile(tile);
    } else if (dungeonState.canSelectTile(tile)) {
      // Select if valid
      dungeon.selectTile(tile);
    }
  }

  /// Confirm tile selection and process effects
  Future<void> confirmSelection() async {
    if (dungeonState.selectedTiles.length < 3) return;

    final selectedTiles = dungeon.collectSelectedTiles();
    if (selectedTiles.isEmpty) return;

    // Process collection phase
    game.setTurn(GameTurn.collection);
    await _processCollectedTiles(selectedTiles);

    // Check for level up
    if (characterState.canLevelUp) {
      game.openShop(ShopType.levelUp);
      return;
    }

    // Enemy turn
    game.setTurn(GameTurn.enemy);
    await _processEnemyTurn(selectedTiles);

    // Check game over
    if (characterState.isDead) {
      game.gameOver();
      return;
    }

    // Back to player turn
    game.nextTurn();
  }

  Future<void> _processCollectedTiles(List<Tile> tiles) async {
    final type = tiles.first.type;
    final count = tiles.length;
    final totalValue = tiles.fold<int>(0, (sum, tile) => sum + tile.value);

    switch (type) {
      case TileType.coin:
        character.addGold(totalValue);
        break;

      case TileType.potion:
        character.heal(totalValue);
        break;

      case TileType.shield:
        character.gainArmor(totalValue);
        character.addUpgradePoints(count);
        break;

      case TileType.sword:
        // Swords are used to attack skulls
        break;

      case TileType.skull:
        // Collecting skulls gives experience
        character.gainExperience(totalValue);
        break;
    }

    // Small delay for visual feedback
    await Future.delayed(const Duration(milliseconds: 300));
  }

  Future<void> _processEnemyTurn(List<Tile> selectedTiles) async {
    // Count remaining skulls on board
    final skullCount = dungeonState.countTilesOfType(TileType.skull);

    if (skullCount == 0) return;

    // Calculate sword damage
    final swordTiles = selectedTiles.where((t) => t.type == TileType.sword).toList();
    final swordDamage = swordTiles.fold<int>(
      0,
      (sum, tile) => sum + tile.value,
    ) + characterState.getEffectiveDamage();

    // If player attacked with swords, reduce enemy count
    int actualEnemies = skullCount;
    if (swordTiles.isNotEmpty && swordDamage > 0) {
      actualEnemies = (skullCount - (swordDamage / 5).floor()).clamp(0, skullCount);
    }

    // Enemies attack player
    if (actualEnemies > 0) {
      final damage = actualEnemies * 3; // Base enemy damage
      character.takeDamage(damage);
    }

    await Future.delayed(const Duration(milliseconds: 500));
  }

  /// Clear current selection
  void cancelSelection() {
    dungeon.clearSelection();
  }

  /// Open upgrade shop
  void openUpgradeShop() {
    if (characterState.upgradePoints > 0) {
      game.openShop(ShopType.upgrade);
    }
  }

  /// Reset entire game
  void resetGame() {
    character.reset();
    dungeon.reset();
    game.reset();
  }
}

final gameControllerProvider = Provider((ref) => GameController(ref));
