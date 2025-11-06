import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// Base class for all game entities
abstract class Entity {
  final String id;
  final String name;

  Entity({String? id, required this.name}) : id = id ?? _uuid.v4();

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Entity && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
