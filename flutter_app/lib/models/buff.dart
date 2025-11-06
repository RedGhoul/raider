import 'entity.dart';

enum BuffType {
  strength,
  dexterity,
  defense,
  vitality,
  poison,
  thorns,
  regeneration,
  quick,
  leech,
  vulnerable,
  charisma,
  luck;

  String get displayName {
    return name[0].toUpperCase() + name.substring(1);
  }
}

/// Represents a buff that can be applied to tiles or the player
class Buff extends Entity {
  final BuffType type;
  final int value;
  final int duration;
  final bool isPermanent;

  Buff({
    super.id,
    required this.type,
    this.value = 1,
    this.duration = -1,
    this.isPermanent = false,
  }) : super(name: type.displayName);

  Buff copyWith({
    BuffType? type,
    int? value,
    int? duration,
    bool? isPermanent,
  }) {
    return Buff(
      id: id,
      type: type ?? this.type,
      value: value ?? this.value,
      duration: duration ?? this.duration,
      isPermanent: isPermanent ?? this.isPermanent,
    );
  }

  /// Decrease duration by 1 turn
  Buff decrementDuration() {
    if (isPermanent) return this;
    return copyWith(duration: duration - 1);
  }

  bool get isExpired => !isPermanent && duration <= 0;
}
