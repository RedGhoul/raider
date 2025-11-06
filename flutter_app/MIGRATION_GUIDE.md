# Migration Guide: Web to Flutter

This document explains how the Raid Legacy web app was translated to a Flutter mobile app.

## Architecture Comparison

### State Management

**Web (Vuex)**:
```javascript
store/
├── character/  (state, getters, mutations, actions)
├── dungeon/    (state, getters, mutations, actions)
└── instance/   (state, getters, mutations, actions)
```

**Flutter (Riverpod)**:
```dart
state/
├── character_state.dart  (CharacterState + CharacterNotifier)
├── dungeon_state.dart    (DungeonState + DungeonNotifier)
└── game_state.dart       (GameState + GameNotifier)
```

**Key Differences**:
- Vuex uses mutations (sync) and actions (async)
- Riverpod uses StateNotifier with methods that can be sync or async
- Riverpod provides compile-time type safety
- State is immutable in Flutter (copyWith pattern)

### Component Structure

**Web (Vue Components)**:
```
pages/index.vue
└── Gamespace.vue (Konva canvas)
    ├── Layer/Hud.vue
    ├── Layer/Dungeon.vue
    ├── Layer/Shop.vue
    └── Layer/GameOver.vue
```

**Flutter (Widgets)**:
```
screens/game_screen.dart
├── HUD widget
├── GameGrid widget
│   └── TileWidget (repeated)
├── Shop overlays
└── GameOver overlay
```

**Key Differences**:
- No canvas layer system in Flutter
- Direct widget composition instead of Konva layers
- Overlays using Stack widget instead of z-index layers

### Rendering

**Web (Konva.js)**:
```typescript
// Canvas-based rendering
<v-stage :config="stageConfig">
  <v-layer>
    <v-rect />
    <v-text />
  </v-layer>
</v-stage>
```

**Flutter (Widgets)**:
```dart
// Widget-based rendering
Container(
  decoration: BoxDecoration(...),
  child: Text(...),
)
```

**Key Differences**:
- Web uses HTML5 Canvas via Konva.js
- Flutter uses native rendering (Skia)
- Flutter widgets are more performant for UI elements
- Could use Flame engine for sprite-based graphics if needed

## Code Translation Examples

### 1. Entity Classes

**TypeScript**:
```typescript
export class Entity {
  id: string
  name: string

  constructor(name: string, id?: string) {
    this.id = id || generateHash()
    this.name = name
  }
}
```

**Dart**:
```dart
class Entity {
  final String id;
  final String name;

  Entity({String? id, required this.name})
    : id = id ?? const Uuid().v4();
}
```

### 2. State Management

**TypeScript (Vuex)**:
```typescript
// state.ts
export const state = () => ({
  health: 100,
  gold: 0,
})

// mutations.ts
export const mutations = {
  ADD_GOLD(state, amount: number) {
    state.gold += amount
  }
}

// actions.ts
export const actions = {
  addGold({ commit }, amount: number) {
    commit('ADD_GOLD', amount)
  }
}
```

**Dart (Riverpod)**:
```dart
class CharacterState {
  final int health;
  final int gold;

  const CharacterState({this.health = 100, this.gold = 0});

  CharacterState copyWith({int? health, int? gold}) {
    return CharacterState(
      health: health ?? this.health,
      gold: gold ?? this.gold,
    );
  }
}

class CharacterNotifier extends StateNotifier<CharacterState> {
  CharacterNotifier() : super(const CharacterState());

  void addGold(int amount) {
    state = state.copyWith(gold: state.gold + amount);
  }
}

final characterProvider =
    StateNotifierProvider<CharacterNotifier, CharacterState>((ref) {
  return CharacterNotifier();
});
```

### 3. Component/Widget Structure

**Vue**:
```vue
<template>
  <div class="hud">
    <div class="health-bar">
      <span>{{ character.health }} / {{ character.maxHealth }}</span>
      <progress :value="character.health" :max="character.maxHealth" />
    </div>
  </div>
</template>

<script lang="ts">
export default {
  computed: {
    character() {
      return this.$accessor.character
    }
  }
}
</script>
```

**Flutter**:
```dart
class HUD extends ConsumerWidget {
  const HUD({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final character = ref.watch(characterProvider);

    return Container(
      child: Column(
        children: [
          Text('${character.health} / ${character.maxHealth}'),
          LinearProgressIndicator(
            value: character.health / character.maxHealth,
          ),
        ],
      ),
    );
  }
}
```

## Feature Mapping

| Web Feature | Flutter Implementation | Notes |
|-------------|------------------------|-------|
| Konva Canvas | Flutter Widgets | Native rendering, better performance |
| Vue Components | StatelessWidget/StatefulWidget | Similar concept, different API |
| Vuex Store | Riverpod Providers | Type-safe, reactive |
| Vue Router | Navigator | Not needed (single screen) |
| Axios | http package | Not needed (offline game) |
| Nuxt.js SSR | N/A | Mobile apps don't need SSR |
| PWA | Native App | Full native capabilities |
| TypeScript | Dart | Similar type safety |
| SASS/SCSS | Dart code | Styles in code, no separate files |
| Pug templates | Dart widgets | Programmatic UI |

## State Flow Comparison

### Web Flow
```
User Action → Vue Component → Vuex Action → Mutation → State Change → Getter → Component Re-render
```

### Flutter Flow
```
User Action → Widget → Controller → StateNotifier Method → State Change → Provider Notifies → Widget Rebuild
```

## Best Practices Applied

### 1. Immutability
**Web**: Objects can be mutated directly
**Flutter**: All state is immutable, use `copyWith()` for updates

### 2. Type Safety
**Web**: TypeScript provides compile-time checking
**Flutter**: Dart provides null-safety and strong typing

### 3. Reactive Updates
**Web**: Vue's reactivity system
**Flutter**: Riverpod's reactive providers

### 4. Separation of Concerns
Both architectures separate:
- **Models**: Game entities
- **State**: Application state
- **Logic**: Business logic
- **UI**: Presentation layer

## Performance Considerations

### Web Version
- Canvas rendering for all game graphics
- DOM manipulation for UI
- JavaScript engine performance
- Browser overhead

### Flutter Version
- Native Skia rendering
- Compiled to native code (ARM/x86)
- No browser overhead
- Better battery efficiency on mobile

## What's Different

### Added in Flutter
- Portrait-only orientation lock
- Touch-optimized tile selection
- Native mobile performance
- Offline-first architecture
- Material Design components

### Simplified in Flutter
- No asset loading complexity (uses Icons for now)
- Single-screen app (no routing)
- No server communication
- Simpler build process

### Not Yet Implemented
- Sprite sheets (using icons instead)
- Sound effects (system ready, assets needed)
- Some advanced buffs
- Item equipment system (partially implemented)
- Analytics (removed for privacy)

## File Size Comparison

**Web Build**:
- ~2-5 MB (minified JS + assets)
- Requires browser

**Flutter App**:
- ~15-25 MB (Android APK)
- ~30-50 MB (iOS IPA)
- No external dependencies

## Development Workflow

### Web
```bash
npm install        # Install dependencies
npm run dev        # Development server
npm run build      # Production build
npm run generate   # Static generation
```

### Flutter
```bash
flutter pub get    # Install dependencies
flutter run        # Run on device/emulator
flutter build apk  # Android build
flutter build ios  # iOS build
```

## Testing Strategy

### Web
- Jest for unit tests
- Vue Test Utils for component tests

### Flutter
- `flutter_test` for unit tests
- `flutter_test` for widget tests
- Integration tests with `integration_test`

## Conclusion

The Flutter migration maintains all core game mechanics while leveraging Flutter's strengths:
- Native performance
- Type-safe state management
- Reactive UI updates
- Cross-platform support
- Better mobile UX

The architecture is cleaner and more maintainable thanks to:
- Immutable state
- Strong typing
- Clear separation of concerns
- Modern reactive patterns
