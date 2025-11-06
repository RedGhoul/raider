import 'entity.dart';

enum AttributeType {
  strength,
  dexterity,
  vitality,
  defense,
  charisma,
  health,
  damage,
  luck;

  String get displayName {
    return name[0].toUpperCase() + name.substring(1);
  }

  String get description {
    switch (this) {
      case AttributeType.strength:
        return 'Increases damage dealt';
      case AttributeType.dexterity:
        return 'Increases attack speed and critical chance';
      case AttributeType.vitality:
        return 'Increases maximum health';
      case AttributeType.defense:
        return 'Reduces damage taken';
      case AttributeType.charisma:
        return 'Increases gold gained';
      case AttributeType.health:
        return 'Maximum health points';
      case AttributeType.damage:
        return 'Base damage dealt';
      case AttributeType.luck:
        return 'Increases chance of rare items';
    }
  }
}

/// Character attribute that can be improved
class Attribute extends Entity {
  final AttributeType type;
  final int value;

  Attribute({
    super.id,
    required this.type,
    this.value = 0,
  }) : super(name: type.displayName);

  Attribute copyWith({
    AttributeType? type,
    int? value,
  }) {
    return Attribute(
      id: id,
      type: type ?? this.type,
      value: value ?? this.value,
    );
  }

  Attribute increment([int amount = 1]) {
    return copyWith(value: value + amount);
  }
}
