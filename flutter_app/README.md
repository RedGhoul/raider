# Raid Legacy Mobile

A Flutter mobile version of **Raid Legacy** - a turn-based dungeon crawler game inspired by the classic "Dungeon Raid".

## Overview

This is a complete mobile port of the web-based Raid Legacy game, reimagined for iOS and Android using Flutter. Match tiles to fight enemies, collect loot, and progress through increasingly difficult stages!

## Features

### Core Gameplay
- **5x6 Tile Grid**: Match 3+ adjacent tiles of the same type
- **5 Tile Types**:
  - 💰 **Coins**: Earn gold
  - ❤️ **Potions**: Restore health
  - 🛡️ **Shields**: Gain armor and upgrade points
  - 🔥 **Swords**: Attack enemies
  - ☠️ **Skulls**: Enemies that attack you

### Game Mechanics
- **Turn-Based Combat**: Player turn → Collection → Enemy turn
- **Character Progression**: Level up and improve attributes
- **Attribute System**: Strength, Dexterity, Vitality, Defense, and more
- **Buff System**: Apply buffs to enhance gameplay
- **Shop System**:
  - Level-Up Shop: Choose attributes when leveling up
  - Upgrade Shop: Spend upgrade points for permanent stat boosts

### Mobile Features
- Portrait-only orientation optimized for one-handed play
- Touch-based tile selection
- Smooth animations and transitions
- Dark theme with vibrant colors
- Responsive UI that adapts to different screen sizes

## Tech Stack

### Framework
- **Flutter 3.0+** - Google's UI toolkit for cross-platform development
- **Dart** - Programming language

### State Management
- **Riverpod 2.4+** - Type-safe, reactive state management

### Game Architecture
- **Entity-Component Pattern**: Modular game entities (Tiles, Buffs, Effects, Attributes, Items)
- **State Notifiers**: Separate state management for Character, Dungeon, and Game flow
- **Game Controller**: Centralized game logic orchestration

## Project Structure

```
flutter_app/
├── lib/
│   ├── main.dart                    # App entry point
│   ├── models/                      # Game entities
│   │   ├── entity.dart              # Base entity class
│   │   ├── tile.dart                # Tile model
│   │   ├── tile_type.dart           # Tile type enum
│   │   ├── buff.dart                # Buff system
│   │   ├── effect.dart              # Effect system
│   │   ├── attribute.dart           # Character attributes
│   │   └── item.dart                # Equipment items
│   ├── state/                       # State management
│   │   ├── character_state.dart     # Player stats & inventory
│   │   ├── dungeon_state.dart       # Grid & tile selection
│   │   └── game_state.dart          # Game flow & turns
│   ├── controllers/                 # Game logic
│   │   └── game_controller.dart     # Main game controller
│   ├── widgets/                     # UI components
│   │   ├── game_grid.dart           # Main game grid
│   │   ├── tile_widget.dart         # Individual tile display
│   │   ├── hud.dart                 # Heads-up display
│   │   └── shop/                    # Shop screens
│   │       ├── level_up_shop.dart
│   │       └── upgrade_shop.dart
│   └── screens/                     # App screens
│       └── game_screen.dart         # Main game screen
├── pubspec.yaml                     # Dependencies
└── README.md                        # This file
```

## Getting Started

### Prerequisites
- Flutter SDK 3.0 or higher
- Dart SDK 3.0 or higher
- iOS/Android development environment set up

### Installation

1. **Install Flutter dependencies**:
   ```bash
   cd flutter_app
   flutter pub get
   ```

2. **Run the app**:
   ```bash
   # For iOS
   flutter run -d ios

   # For Android
   flutter run -d android

   # For development (hot reload enabled)
   flutter run
   ```

3. **Build release version**:
   ```bash
   # Android APK
   flutter build apk --release

   # iOS
   flutter build ios --release
   ```

## How to Play

1. **Select Tiles**: Tap adjacent tiles of the same type to create a match
2. **Minimum Match**: You need at least 3 tiles to make a valid match
3. **Confirm Selection**: Tap the "Confirm" button to collect tiles
4. **Combat**:
   - Match swords to attack enemies (skulls)
   - Remaining skulls will attack you at end of turn
5. **Survive**: Keep your health above 0 by matching potions and shields
6. **Level Up**: Gain experience from defeating enemies to level up
7. **Upgrade**: Use upgrade points from shields to improve your stats

## Game Systems

### Character Stats
- **Health**: Current/Max HP - Game over at 0
- **Armor**: Absorbs damage before health
- **Damage**: Base damage for attacks
- **Experience**: Progress toward next level

### Attributes
- **Strength**: Increases damage dealt
- **Dexterity**: Increases attack speed and critical chance
- **Vitality**: Increases maximum health
- **Defense**: Reduces damage taken
- **Charisma**: Increases gold gained
- **Luck**: Increases chance of rare items

### Resources
- **Gold**: Currency for shops (earned from coins)
- **Upgrade Points**: Permanent stat upgrades (earned from shields)
- **Experience**: Level progression (earned from defeating enemies)

## Development

### Code Style
- Follows official Flutter/Dart style guidelines
- Uses `flutter_lints` package for code quality
- Immutable state with copyWith pattern
- Riverpod for reactive state management

### Architecture Highlights
1. **Separation of Concerns**: Models, State, Controllers, and UI are separate
2. **Reactive Updates**: UI automatically updates when state changes
3. **Type Safety**: Strong typing throughout the codebase
4. **Testability**: Pure functions and dependency injection make testing easy

## Differences from Web Version

This mobile version includes several enhancements:
- ✅ Touch-optimized controls
- ✅ Portrait orientation for mobile ergonomics
- ✅ Simplified UI for smaller screens
- ✅ Native performance (no web overhead)
- ✅ Offline play (no internet required)
- ⚠️ Asset sprites simplified to icons (can be enhanced with sprite sheets)
- ⚠️ Audio system ready but sounds not yet implemented

## Future Enhancements

Potential improvements:
- [ ] Add sound effects and music
- [ ] Implement sprite sheet graphics
- [ ] Add item shop with equipment
- [ ] Implement all buff types from web version
- [ ] Add save/load game functionality
- [ ] Leaderboard and achievements
- [ ] Multiple difficulty modes
- [ ] Tutorial/help screen
- [ ] Haptic feedback for tile selection

## Migration Notes

### From Web to Mobile

**What was ported:**
- ✅ All core game mechanics
- ✅ Tile system (5 types)
- ✅ Turn-based combat
- ✅ Character progression
- ✅ Level-up system
- ✅ Shop system
- ✅ Attribute system

**Technology mapping:**
- Vue.js → Flutter widgets
- Vuex → Riverpod state management
- Konva.js → Flutter CustomPaint/widgets
- TypeScript → Dart
- Nuxt.js routing → Navigator (not needed for single-screen game)

## License

MIT License - Same as the original web version

## Credits

- Original web game by the Raid Legacy team
- Mobile port created with Flutter
- Inspired by the classic "Dungeon Raid" mobile game

## Contributing

Contributions are welcome! Please feel free to submit pull requests or open issues for bugs and feature requests.

---

**Enjoy playing Raid Legacy on mobile!** 🎮
