import 'package:flutter_riverpod/flutter_riverpod.dart';

enum GameTurn {
  player,
  enemy,
  collection,
  shop,
  gameOver;

  String get displayName {
    switch (this) {
      case GameTurn.player:
        return 'Your Turn';
      case GameTurn.enemy:
        return 'Enemy Turn';
      case GameTurn.collection:
        return 'Collection';
      case GameTurn.shop:
        return 'Shop';
      case GameTurn.gameOver:
        return 'Game Over';
    }
  }
}

enum ShopType {
  none,
  levelUp,
  item,
  upgrade;

  String get displayName {
    switch (this) {
      case ShopType.none:
        return '';
      case ShopType.levelUp:
        return 'Level Up!';
      case ShopType.item:
        return 'Item Shop';
      case ShopType.upgrade:
        return 'Upgrade Shop';
    }
  }
}

/// Overall game instance state
class GameState {
  final GameTurn turn;
  final ShopType shopType;
  final int stage;
  final int turnCount;
  final bool isPaused;

  const GameState({
    this.turn = GameTurn.player,
    this.shopType = ShopType.none,
    this.stage = 1,
    this.turnCount = 0,
    this.isPaused = false,
  });

  GameState copyWith({
    GameTurn? turn,
    ShopType? shopType,
    int? stage,
    int? turnCount,
    bool? isPaused,
  }) {
    return GameState(
      turn: turn ?? this.turn,
      shopType: shopType ?? this.shopType,
      stage: stage ?? this.stage,
      turnCount: turnCount ?? this.turnCount,
      isPaused: isPaused ?? this.isPaused,
    );
  }

  bool get isShopOpen => shopType != ShopType.none;
  bool get isGameOver => turn == GameTurn.gameOver;
  bool get isPlayerTurn => turn == GameTurn.player;
}

class GameNotifier extends StateNotifier<GameState> {
  GameNotifier() : super(const GameState());

  void setTurn(GameTurn turn) {
    state = state.copyWith(turn: turn);
  }

  void nextTurn() {
    switch (state.turn) {
      case GameTurn.player:
        state = state.copyWith(turn: GameTurn.collection);
        break;
      case GameTurn.collection:
        state = state.copyWith(turn: GameTurn.enemy);
        break;
      case GameTurn.enemy:
        state = state.copyWith(
          turn: GameTurn.player,
          turnCount: state.turnCount + 1,
        );
        break;
      case GameTurn.shop:
        state = state.copyWith(turn: GameTurn.player);
        break;
      case GameTurn.gameOver:
        break;
    }
  }

  void openShop(ShopType shopType) {
    state = state.copyWith(
      turn: GameTurn.shop,
      shopType: shopType,
    );
  }

  void closeShop() {
    state = state.copyWith(
      turn: GameTurn.player,
      shopType: ShopType.none,
    );
  }

  void gameOver() {
    state = state.copyWith(turn: GameTurn.gameOver);
  }

  void nextStage() {
    state = state.copyWith(stage: state.stage + 1);
  }

  void pause() {
    state = state.copyWith(isPaused: true);
  }

  void resume() {
    state = state.copyWith(isPaused: false);
  }

  void reset() {
    state = const GameState();
  }
}

final gameProvider = StateNotifierProvider<GameNotifier, GameState>((ref) {
  return GameNotifier();
});
