import 'entity.dart';

enum EffectType {
  vulnerable,
  fresh,
  frozen,
  burning;

  String get displayName {
    return name[0].toUpperCase() + name.substring(1);
  }
}

/// Represents a temporary effect on a tile
class GameEffect extends Entity {
  final EffectType type;
  final int duration;
  final double multiplier;

  GameEffect({
    super.id,
    required this.type,
    this.duration = 1,
    this.multiplier = 1.0,
  }) : super(name: type.displayName);

  GameEffect copyWith({
    EffectType? type,
    int? duration,
    double? multiplier,
  }) {
    return GameEffect(
      id: id,
      type: type ?? this.type,
      duration: duration ?? this.duration,
      multiplier: multiplier ?? this.multiplier,
    );
  }

  GameEffect decrementDuration() {
    return copyWith(duration: duration - 1);
  }

  bool get isExpired => duration <= 0;
}
