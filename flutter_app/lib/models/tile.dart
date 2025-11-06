import 'entity.dart';
import 'tile_type.dart';
import 'buff.dart';
import 'effect.dart';

/// Base class for all tile types in the game
class Tile extends Entity {
  final TileType type;
  final int row;
  final int col;
  final int value;
  final List<Buff> buffs;
  final List<GameEffect> effects;
  bool isSelected;
  bool isFresh;

  Tile({
    super.id,
    required this.type,
    required this.row,
    required this.col,
    this.value = 1,
    List<Buff>? buffs,
    List<GameEffect>? effects,
    this.isSelected = false,
    this.isFresh = true,
  })  : buffs = buffs ?? [],
        effects = effects ?? [],
        super(name: type.displayName);

  Tile copyWith({
    TileType? type,
    int? row,
    int? col,
    int? value,
    List<Buff>? buffs,
    List<GameEffect>? effects,
    bool? isSelected,
    bool? isFresh,
  }) {
    return Tile(
      id: id,
      type: type ?? this.type,
      row: row ?? this.row,
      col: col ?? this.col,
      value: value ?? this.value,
      buffs: buffs ?? List.from(this.buffs),
      effects: effects ?? List.from(this.effects),
      isSelected: isSelected ?? this.isSelected,
      isFresh: isFresh ?? this.isFresh,
    );
  }

  /// Factory method to create a new tile at specific position
  factory Tile.create(TileType type, int row, int col, {int? value}) {
    final tileValue = value ?? _getDefaultValue(type);
    return Tile(
      type: type,
      row: row,
      col: col,
      value: tileValue,
      isFresh: true,
    );
  }

  static int _getDefaultValue(TileType type) {
    switch (type) {
      case TileType.coin:
        return 10;
      case TileType.potion:
        return 5;
      case TileType.shield:
        return 3;
      case TileType.sword:
        return 2;
      case TileType.skull:
        return 5;
    }
  }
}
