enum TileType {
  coin,
  potion,
  shield,
  sword,
  skull;

  String get displayName {
    switch (this) {
      case TileType.coin:
        return 'Coin';
      case TileType.potion:
        return 'Potion';
      case TileType.shield:
        return 'Shield';
      case TileType.sword:
        return 'Sword';
      case TileType.skull:
        return 'Skull';
    }
  }
}
