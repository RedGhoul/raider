import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/tile.dart';
import '../models/tile_type.dart';

/// Dungeon grid state
class DungeonState {
  final List<List<Tile>> grid;
  final List<Tile> selectedTiles;
  final int rows;
  final int cols;

  const DungeonState({
    required this.grid,
    this.selectedTiles = const [],
    this.rows = 6,
    this.cols = 5,
  });

  DungeonState copyWith({
    List<List<Tile>>? grid,
    List<Tile>? selectedTiles,
    int? rows,
    int? cols,
  }) {
    return DungeonState(
      grid: grid ?? this.grid,
      selectedTiles: selectedTiles ?? this.selectedTiles,
      rows: rows ?? this.rows,
      cols: cols ?? this.cols,
    );
  }

  factory DungeonState.initial({int rows = 6, int cols = 5}) {
    return DungeonState(
      grid: _generateInitialGrid(rows, cols),
      rows: rows,
      cols: cols,
    );
  }

  static List<List<Tile>> _generateInitialGrid(int rows, int cols) {
    final random = Random();
    final grid = <List<Tile>>[];

    for (int row = 0; row < rows; row++) {
      final rowTiles = <Tile>[];
      for (int col = 0; col < cols; col++) {
        final type = _getRandomTileType(random);
        rowTiles.add(Tile.create(type, row, col));
      }
      grid.add(rowTiles);
    }

    return grid;
  }

  static TileType _getRandomTileType(Random random) {
    final types = TileType.values;
    return types[random.nextInt(types.length)];
  }

  Tile? getTileAt(int row, int col) {
    if (row < 0 || row >= rows || col < 0 || col >= cols) {
      return null;
    }
    return grid[row][col];
  }

  bool areAdjacent(Tile tile1, Tile tile2) {
    final rowDiff = (tile1.row - tile2.row).abs();
    final colDiff = (tile1.col - tile2.col).abs();
    return (rowDiff == 1 && colDiff == 0) || (rowDiff == 0 && colDiff == 1);
  }

  bool canSelectTile(Tile tile) {
    if (selectedTiles.isEmpty) return true;

    final lastSelected = selectedTiles.last;

    // Must be adjacent to last selected
    if (!areAdjacent(lastSelected, tile)) return false;

    // Must be same type
    if (tile.type != lastSelected.type) return false;

    // Can't select same tile twice
    if (selectedTiles.contains(tile)) return false;

    return true;
  }

  int countTilesOfType(TileType type) {
    int count = 0;
    for (var row in grid) {
      for (var tile in row) {
        if (tile.type == type) count++;
      }
    }
    return count;
  }
}

class DungeonNotifier extends StateNotifier<DungeonState> {
  DungeonNotifier() : super(DungeonState.initial());

  void selectTile(Tile tile) {
    if (!state.canSelectTile(tile)) return;

    final selectedTiles = List<Tile>.from(state.selectedTiles);
    selectedTiles.add(tile);

    // Update grid to mark tile as selected
    final grid = _updateTileInGrid(tile.copyWith(isSelected: true));

    state = state.copyWith(
      selectedTiles: selectedTiles,
      grid: grid,
    );
  }

  void deselectTile(Tile tile) {
    final selectedTiles = state.selectedTiles.where((t) => t.id != tile.id).toList();
    final grid = _updateTileInGrid(tile.copyWith(isSelected: false));

    state = state.copyWith(
      selectedTiles: selectedTiles,
      grid: grid,
    );
  }

  void clearSelection() {
    // Deselect all tiles
    var grid = state.grid;
    for (var tile in state.selectedTiles) {
      grid = _updateTileInGrid(tile.copyWith(isSelected: false), grid);
    }

    state = state.copyWith(
      selectedTiles: [],
      grid: grid,
    );
  }

  List<Tile> collectSelectedTiles() {
    final collected = state.selectedTiles;

    if (collected.length < 3) {
      clearSelection();
      return [];
    }

    // Remove collected tiles and drop remaining tiles
    _removeAndDropTiles(collected);

    return collected;
  }

  void _removeAndDropTiles(List<Tile> tilesToRemove) {
    final grid = List<List<Tile>>.from(
      state.grid.map((row) => List<Tile>.from(row))
    );

    // Mark positions to remove
    for (var tile in tilesToRemove) {
      grid[tile.row][tile.col] = _createEmptyTile(tile.row, tile.col);
    }

    // Drop tiles down column by column
    for (int col = 0; col < state.cols; col++) {
      _dropColumnTiles(grid, col);
    }

    state = state.copyWith(
      grid: grid,
      selectedTiles: [],
    );
  }

  void _dropColumnTiles(List<List<Tile>> grid, int col) {
    final random = Random();

    // Collect non-empty tiles from bottom to top
    final tiles = <Tile>[];
    for (int row = state.rows - 1; row >= 0; row--) {
      if (grid[row][col].value > 0) {
        tiles.add(grid[row][col]);
      }
    }

    // Fill column from bottom
    int tileIndex = 0;
    for (int row = state.rows - 1; row >= 0; row--) {
      if (tileIndex < tiles.length) {
        grid[row][col] = tiles[tileIndex].copyWith(row: row, col: col);
        tileIndex++;
      } else {
        // Create new tile at top
        final type = DungeonState._getRandomTileType(random);
        grid[row][col] = Tile.create(type, row, col);
      }
    }
  }

  Tile _createEmptyTile(int row, int col) {
    return Tile(
      type: TileType.coin,
      row: row,
      col: col,
      value: 0,
    );
  }

  List<List<Tile>> _updateTileInGrid(Tile tile, [List<List<Tile>>? gridToUpdate]) {
    final grid = gridToUpdate ?? state.grid;
    final newGrid = List<List<Tile>>.from(
      grid.map((row) => List<Tile>.from(row))
    );
    newGrid[tile.row][tile.col] = tile;
    return newGrid;
  }

  void reset() {
    state = DungeonState.initial();
  }
}

final dungeonProvider =
    StateNotifierProvider<DungeonNotifier, DungeonState>((ref) {
  return DungeonNotifier();
});
