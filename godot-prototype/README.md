# Godot Prototype — MonsterHunt

## Quick Start

1. Install Godot 4.x from https://godotengine.org
2. Open this folder as a project in Godot.
3. Press F5 to run the default scene (`dungeon_exploration.tscn`).

## Included Features

### 1. Procedural Level Generator
- **src/level_generator.gd** — Cellular automata-based dungeon generation.
  - Generates 50x40 tile cave-like layouts.
  - Removes isolated pockets for clean room structures.
  - Seedable for reproducible runs.

### 2. Dungeon Exploration Scene
- **scenes/dungeon_exploration.tscn** — Playable exploration demo.
  - Use Arrow Keys to move around the procedurally-generated dungeon.
  - Red square represents the player; camera follows.
  - Dark gray = walls, light gray = floors.
  - Press **R** to generate a new level (seed-based randomization).

### 3. Player Character
- **src/player.gd** — Simple grid-based movement.
  - Collision-aware (can't walk through walls).
  - Camera follows the player.

### 4. Combat Demo (Alternative)
- Open `scenes/combat_demo.tscn` directly in editor to test turn-based combat.
- Two monsters battle with ability selection.
- HP bars and battle log update in real-time.

## Core Scripts

- `src/level_generator.gd` — Procedural dungeon generation using cellular automata.
- `src/tilemap_renderer.gd` — Visual rendering of generated levels.
- `src/player.gd` — Player character with grid-based movement and collision.
- `src/monster.gd` — Monster stats and damage system.
- `src/ability.gd` — Ability execution and damage calculation.
- `src/combat_manager.gd` — Turn-based combat logic and AI.
- `src/combat_demo.gd` — UI controller for combat scene.

## Next Steps

- **Integrate Monsters into Levels**: Spawn procedural monsters from JSON data on random floor tiles.
- **Loot & Relic System**: Drop relics/items on floor that player can collect.
- **Transition to Combat**: When player collides with monster, transition to combat scene.
- **Meta Progression**: Implement hub system with permanent upgrades and currency.
- **Animations & SFX**: Add tile animations, enemy movement, and sound effects.
