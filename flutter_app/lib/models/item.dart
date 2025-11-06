import 'entity.dart';
import 'attribute.dart';

enum ItemType {
  weapon,
  helmet,
  torso,
  shield,
  accessory;

  String get displayName {
    return name[0].toUpperCase() + name.substring(1);
  }
}

enum ItemRarity {
  common,
  uncommon,
  rare,
  epic,
  legendary;

  String get displayName {
    return name[0].toUpperCase() + name.substring(1);
  }
}

/// Represents an equippable item
class Item extends Entity {
  final ItemType type;
  final ItemRarity rarity;
  final int cost;
  final Map<AttributeType, int> bonuses;
  final String description;

  Item({
    super.id,
    required String name,
    required this.type,
    this.rarity = ItemRarity.common,
    this.cost = 0,
    Map<AttributeType, int>? bonuses,
    this.description = '',
  })  : bonuses = bonuses ?? {},
        super(name: name);

  Item copyWith({
    String? name,
    ItemType? type,
    ItemRarity? rarity,
    int? cost,
    Map<AttributeType, int>? bonuses,
    String? description,
  }) {
    return Item(
      id: id,
      name: name ?? this.name,
      type: type ?? this.type,
      rarity: rarity ?? this.rarity,
      cost: cost ?? this.cost,
      bonuses: bonuses ?? Map.from(this.bonuses),
      description: description ?? this.description,
    );
  }

  int getTotalBonus() {
    return bonuses.values.fold(0, (sum, value) => sum + value);
  }
}
