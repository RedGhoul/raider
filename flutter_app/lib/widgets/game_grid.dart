import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/dungeon_state.dart';
import '../controllers/game_controller.dart';
import '../models/tile.dart';
import 'tile_widget.dart';

class GameGrid extends ConsumerWidget {
  const GameGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dungeonState = ref.watch(dungeonProvider);
    final controller = ref.read(gameControllerProvider);

    return AspectRatio(
      aspectRatio: dungeonState.cols / dungeonState.rows,
      child: Container(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            for (int row = 0; row < dungeonState.rows; row++)
              Expanded(
                child: Row(
                  children: [
                    for (int col = 0; col < dungeonState.cols; col++)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(2),
                          child: TileWidget(
                            tile: dungeonState.grid[row][col],
                            onTap: () {
                              controller.onTileTap(dungeonState.grid[row][col]);
                            },
                          ),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
