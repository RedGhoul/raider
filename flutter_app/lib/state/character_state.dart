import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/attribute.dart';
import '../models/item.dart';
import '../models/buff.dart';

/// Character state including health, stats, inventory
class CharacterState {
  final int health;
  final int maxHealth;
  final int armor;
  final int maxArmor;
  final int damage;
  final int gold;
  final int experience;
  final int level;
  final int upgradePoints;
  final int score;

  final Map<AttributeType, Attribute> attributes;
  final Map<ItemType, Item?> equipment;
  final List<Buff> buffs;

  const CharacterState({
    this.health = 100,
    this.maxHealth = 100,
    this.armor = 0,
    this.maxArmor = 50,
    this.damage = 5,
    this.gold = 0,
    this.experience = 0,
    this.level = 1,
    this.upgradePoints = 0,
    this.score = 0,
    this.attributes = const {},
    this.equipment = const {},
    this.buffs = const [],
  });

  CharacterState copyWith({
    int? health,
    int? maxHealth,
    int? armor,
    int? maxArmor,
    int? damage,
    int? gold,
    int? experience,
    int? level,
    int? upgradePoints,
    int? score,
    Map<AttributeType, Attribute>? attributes,
    Map<ItemType, Item?>? equipment,
    List<Buff>? buffs,
  }) {
    return CharacterState(
      health: health ?? this.health,
      maxHealth: maxHealth ?? this.maxHealth,
      armor: armor ?? this.armor,
      maxArmor: maxArmor ?? this.maxArmor,
      damage: damage ?? this.damage,
      gold: gold ?? this.gold,
      experience: experience ?? this.experience,
      level: level ?? this.level,
      upgradePoints: upgradePoints ?? this.upgradePoints,
      score: score ?? this.score,
      attributes: attributes ?? this.attributes,
      equipment: equipment ?? this.equipment,
      buffs: buffs ?? this.buffs,
    );
  }

  factory CharacterState.initial() {
    final attributes = <AttributeType, Attribute>{};
    for (var type in AttributeType.values) {
      attributes[type] = Attribute(type: type, value: 0);
    }

    final equipment = <ItemType, Item?>{};
    for (var type in ItemType.values) {
      equipment[type] = null;
    }

    return CharacterState(
      attributes: attributes,
      equipment: equipment,
    );
  }

  int getExperienceForNextLevel() {
    return level * 100;
  }

  bool get canLevelUp => experience >= getExperienceForNextLevel();

  int getTotalAttribute(AttributeType type) {
    int total = attributes[type]?.value ?? 0;

    // Add equipment bonuses
    for (var item in equipment.values) {
      if (item != null && item.bonuses.containsKey(type)) {
        total += item.bonuses[type]!;
      }
    }

    return total;
  }

  int getEffectiveDamage() {
    int baseDamage = damage;
    baseDamage += getTotalAttribute(AttributeType.strength);

    // Apply buff multipliers
    for (var buff in buffs) {
      if (buff.type == BuffType.strength) {
        baseDamage += buff.value;
      }
    }

    return baseDamage;
  }

  int getEffectiveArmor() {
    int baseArmor = armor;
    baseArmor += getTotalAttribute(AttributeType.defense);

    for (var buff in buffs) {
      if (buff.type == BuffType.defense) {
        baseArmor += buff.value;
      }
    }

    return baseArmor;
  }

  bool get isDead => health <= 0;
}

class CharacterNotifier extends StateNotifier<CharacterState> {
  CharacterNotifier() : super(CharacterState.initial());

  void takeDamage(int damage) {
    int actualDamage = damage;
    int currentArmor = state.armor;

    if (currentArmor > 0) {
      if (currentArmor >= actualDamage) {
        currentArmor -= actualDamage;
        actualDamage = 0;
      } else {
        actualDamage -= currentArmor;
        currentArmor = 0;
      }
    }

    int newHealth = (state.health - actualDamage).clamp(0, state.maxHealth);

    state = state.copyWith(
      health: newHealth,
      armor: currentArmor,
    );
  }

  void heal(int amount) {
    state = state.copyWith(
      health: (state.health + amount).clamp(0, state.maxHealth),
    );
  }

  void gainArmor(int amount) {
    state = state.copyWith(
      armor: (state.armor + amount).clamp(0, state.maxArmor),
    );
  }

  void addGold(int amount) {
    state = state.copyWith(
      gold: state.gold + amount,
      score: state.score + amount,
    );
  }

  void spendGold(int amount) {
    if (state.gold >= amount) {
      state = state.copyWith(gold: state.gold - amount);
    }
  }

  void gainExperience(int amount) {
    int newExperience = state.experience + amount;
    int newLevel = state.level;

    while (newExperience >= newLevel * 100) {
      newExperience -= newLevel * 100;
      newLevel++;
    }

    state = state.copyWith(
      experience: newExperience,
      level: newLevel,
      score: state.score + amount,
    );
  }

  void addUpgradePoints(int amount) {
    state = state.copyWith(upgradePoints: state.upgradePoints + amount);
  }

  void spendUpgradePoints(int amount) {
    if (state.upgradePoints >= amount) {
      state = state.copyWith(upgradePoints: state.upgradePoints - amount);
    }
  }

  void improveAttribute(AttributeType type, int amount) {
    final attributes = Map<AttributeType, Attribute>.from(state.attributes);
    final current = attributes[type]!;
    attributes[type] = current.increment(amount);

    state = state.copyWith(attributes: attributes);
  }

  void increaseMaxHealth(int amount) {
    state = state.copyWith(maxHealth: state.maxHealth + amount);
  }

  void increaseMaxArmor(int amount) {
    state = state.copyWith(maxArmor: state.maxArmor + amount);
  }

  void increaseDamage(int amount) {
    state = state.copyWith(damage: state.damage + amount);
  }

  void levelUp() {
    // Consume experience for level-up
    final expNeeded = state.getExperienceForNextLevel();
    state = state.copyWith(
      level: state.level + 1,
      experience: (state.experience - expNeeded).clamp(0, 999999),
    );
  }

  void equipItem(Item item) {
    final equipment = Map<ItemType, Item?>.from(state.equipment);
    equipment[item.type] = item;
    state = state.copyWith(equipment: equipment);
  }

  void unequipItem(ItemType type) {
    final equipment = Map<ItemType, Item?>.from(state.equipment);
    equipment[type] = null;
    state = state.copyWith(equipment: equipment);
  }

  void addBuff(Buff buff) {
    final buffs = List<Buff>.from(state.buffs);
    buffs.add(buff);
    state = state.copyWith(buffs: buffs);
  }

  void removeBuff(String buffId) {
    final buffs = state.buffs.where((b) => b.id != buffId).toList();
    state = state.copyWith(buffs: buffs);
  }

  void updateBuffs() {
    final buffs = state.buffs
        .map((b) => b.decrementDuration())
        .where((b) => !b.isExpired)
        .toList();
    state = state.copyWith(buffs: buffs);
  }

  void reset() {
    state = CharacterState.initial();
  }
}

final characterProvider =
    StateNotifierProvider<CharacterNotifier, CharacterState>((ref) {
  return CharacterNotifier();
});
