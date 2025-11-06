import 'package:flutter/material.dart';
import '../models/tile.dart';
import '../models/tile_type.dart';

class TileWidget extends StatelessWidget {
  final Tile tile;
  final VoidCallback onTap;

  const TileWidget({
    super.key,
    required this.tile,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: _getTileColor(tile),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: tile.isSelected ? Colors.white : Colors.black26,
            width: tile.isSelected ? 3 : 1,
          ),
          boxShadow: tile.isSelected
              ? [
                  BoxShadow(
                    color: Colors.white.withOpacity(0.5),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _getTileIcon(tile.type),
                color: Colors.white,
                size: 32,
              ),
              if (tile.value > 0)
                Text(
                  '${tile.value}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getTileColor(Tile tile) {
    if (tile.value == 0) {
      return Colors.grey.shade800;
    }

    switch (tile.type) {
      case TileType.coin:
        return Colors.amber.shade700;
      case TileType.potion:
        return Colors.red.shade700;
      case TileType.shield:
        return Colors.blue.shade700;
      case TileType.sword:
        return Colors.grey.shade600;
      case TileType.skull:
        return Colors.purple.shade700;
    }
  }

  IconData _getTileIcon(TileType type) {
    switch (type) {
      case TileType.coin:
        return Icons.monetization_on;
      case TileType.potion:
        return Icons.favorite;
      case TileType.shield:
        return Icons.shield;
      case TileType.sword:
        return Icons.whatshot;
      case TileType.skull:
        return Icons.dangerous;
    }
  }
}
