# Monster Hunt — Design Spec

Title: Monster Hunt (working title)

Elevator Pitch
- A creature-collection adventure inspired by classic monster-catching games — explore biomes, hunt creatures and gather resources from them, train and evolve skills, and battle other hunters across a living world.

Platforms
- PC, consoles, mobile (iOS/Android). Implement core on PC/desktop first, adapt controls/UI for touch.

Genre
- Roguelike / Roguelite Action-RPG with creature-collection elements

Target Audience
- Ages 8+, casual to mid-core players who enjoy collection and tactical combat.

High-Level Goals
- Engaging exploration loop that rewards discovery.
- Deep yet approachable monster combat and customization.
- Data-driven content so designers can add monsters/abilities without code.
- Cross-platform performance and concise save/restore.

Core Loop (Roguelike)
- Run start: Prepare loadout at a safe hub (select active monsters, items, and a single persistent perk).
- Procedural dungeon/expedition generation: Randomized levels with biome themes, hazards, and events.
- Run loop: Explore procedurally-generated areas → Tactical encounters and decisions → Acquire loot, monsters, and mutations → Reach a checkpoint or boss → Win or die.
- Run end: On death (permadeath or soft-permadeth variant), lose most run progress but keep meta-currencies, unlocks, and some persistent upgrades.

- Runs are 10–60 minutes on average; design for repeatability and emergent combos.

Gameplay Mechanics (Roguelike-focused)
- Procedural Levels: Tiles/rooms generated from modular templates, with seedable randomness for reproducibility.
- Visibility & Fog: Fog-of-war on each run; exploration reveals temporary maps and secrets.
- Resource Scarcity: Limited consumables per run; decisions matter (use now or save for later).
- Run Modifiers: Random modifiers (blessings/curses) change rules each run for variety.
- Capture / Harvest: Capture remains a tactical choice — capturing a monster consumes resources and may attract other threats; some runs remove permanent capture ability (run-specific rules).
- Mutations & Relics: Temporary, stackable modifiers acquired mid-run that alter abilities/stats, enabling emergent builds.
- Checkpoints & Short-Term Saves: Optional checkpoints (shrines) that let you bank small rewards at cost of increased difficulty.
- Party System: Active roster per run limited (e.g., 3–4) with temporary allies; permanent storage persists between runs.

Battle System (Roguelike)
- Core: Tactical, turn-based grid or tile-based encounters (player decides actions, enemies act when you act) — supports roguelike pacing and permadeath fairness.
- Movement & Positioning: Positioning on a small grid matters (flanking, cover, traps); some abilities manipulate tiles.
- Action Economy: Each actor has AP (action points) per turn to spend on move, attack, or special actions.
- Environmental Interaction: Procedural levels include traps, hazards, and interactable objects that affect battles.
- Permanent Effects vs. Run Effects: Some status effects persist between rooms within a run; most are cleared at run end.
- Emergent Combos: Mutations/relics combine with abilities to create unexpected synergies.

Monster Design (Roguelike)
- Procedural Variants: Base templates with randomized affixes and traits (e.g., "Shielded", "Frenzied", "Vampiric") that change behavior and loot.
- Encounter Groups: Procedural composition of groups with synergies and roles, increasing difficulty as you progress through a run.
- Rarity in Runs: Rarity affects spawn probability and potential drops; rare variants may drop relics or mutation seeds.
- Behavior: Define AI states that suit roguelike pacing (patrol, ambush, cluster attack, flee-for-respawn).
- Evolution: Within-run growth (monsters that level or mutate during a run) for dynamic challenge.

Progression & Economy (Rogue-run + Meta)
- Run Currency: Temporary gold/loot collected during a run used to buy items at in-run shops; lost on permadeath unless banked.
- Meta Currency: Persistent currency (e.g., "Echoes") earned from runs to unlock permanent upgrades, new monster templates, and hub facilities.
- Hub/Outpost: Safe hub where persistent upgrades are purchased (increase inventory size, new relic types, base perks).
- Permanent Unlocks: New starting perks, new monster templates, quality-of-life unlocks to make future runs varied.
- Risk/Reward: High-value loot often guarded or in hazardous rooms — choices drive tension.
- Crafting & Relics: Relics are one-time or run-long modifiers; crafting uses persistent resources.

World & Encounters (Procedural)
- Hub + Runs: A persistent hub connects to procedural runs/dungeons; each run seeds several biome-themed floors.
- Floor Progression: As players descend/advance floors, difficulty scales and new modifiers spawn.
- Random Events: RNG encounters (merchant, ambush, puzzle room, shrine) break monotony and create memorable runs.
- End Conditions: Runs can end at a boss, timed extraction, or reaching a final vault.

Quests & Run Objectives
- Run Objectives: Optional objectives (collect X, defeat miniboss, reach floor Y) provide bonus meta rewards.
- Rotating Challenges: Daily/weekly modifiers and challenge runs with unique rulesets.
- Achievements & Milestones: Track best runs, longest streaks, rare drops found.

UI / UX (Roguelike)
- Run HUD: Show run timer, floor/depth, run currency, and current modifiers.
- Tactical Grid UI: Clear tile highlights, AP costs, and environmental cues.
- Persistent Collection: Separate run inventory from persistent collection UI.
- Death Screen: Clear summary of run results with meta rewards and unlock progress.

Art & Audio Direction
- Stylized, approachable 3D or high-quality 2D art; readable silhouettes for monsters.
- Audio: Distinct creature sound cues; adaptive battle music that shifts with intensity.

Technical Requirements (Roguelike)
- Procedural Generation Tools: Tile/room templates, spawner rules, and seeded RNG to reproduce runs.
- Run Persistence: Lightweight per-run state saves; hub persistence must survive crashes.
- Deterministic Simulation: Optional deterministic mode for replay/sharing runs.
- Simulation & Balancing: Tools to simulate many runs for tuning spawn tables, relic power, and economy.
- Multiplayer Considerations: If co-op runs planned, implement authoritative server run state and sync.

Data & Content Examples
- Recommended content format: JSON. Example monster schema (minimal):

```
{
  "id":"m001",
  "name":"Bramblepup",
  "type":["Earth","Plant"],
  "rarity":"Common",
  "baseStats":{"hp":40,"atk":12,"def":10,"spd":8},
  "abilities":["vine-slap","root-guard"],
  "behavior":"passive",
  "spawn":{"biomes":["forest"],"conditions":{"time":"day"}}
}
```

Ability schema short:

```
{
  "id":"a_vine_slap",
  "name":"Vine Slap",
  "type":"Physical",
  "power":12,
  "cost":5,
  "target":"single",
  "effects":[{"status":"slow","chance":0.25}]
}
```

Balancing Notes
- Use normalized scaling and XP curves.
- Implement simulation tools to run many battles for tuning.
- Caps on per-battle stat multipliers to prevent runaway snowballing.

Multiplayer & Social
- PvP: Asynchronous (battle replays) first, then synchronous with server authority.
- Trading/Gifting: Optional with safeguards (locks on rare items).
- Leaderboards/Events: Seasonal events to highlight new monsters and cosmetics.

Analytics & Live Ops
- Track capture rates, drop-off, daily active users, retention funnels.
- Feature toggles for testing events and spawn rates.

Monetization (optional)
- Cosmetic skins, convenience items (extra storage), season passes (cosmetic + non-pay-to-win progression).
- Avoid pay-to-win mechanics; keep competitive PvP fair.

Recommended Engines (shortlist & why)
- Unity (C#): Cross-platform (PC, consoles, mobile), large ecosystem, strong 2D/3D tooling, good for rapid prototyping and mobile.
- Unreal Engine (C++ / Blueprints): High-fidelity 3D, excellent networking and performance.
- Godot (GDScript/C#): Lightweight, open-source, fast iteration for 2D/3D; good for indie teams.
- Phaser (JavaScript, Web): If aiming for browser-first play, rapid 2D development.
- Defold / GameMaker: Good for 2D-first mobile projects with smaller teams.

Engine choice by scope:
- Full 3D cross-platform + large team: Unreal or Unity.
- 2D/Light 3D indie cross-platform: Unity or Godot.
- Web-first prototypes: Phaser.

- Deliverables & Next Steps (Roguelike focus)
- Prototype: Seeded procedural run with 3 floors, basic enemy templates, and one relic type.
- Tools: Simple run simulator script to run many procedural seeds for balance.
- Content: Create CSV/JSON content sheets with affix/trait tables for procedural variants.
- UX: Death/summary screen and hub shop flow.

---

Created/Updated: 2026-06-30 (converted to roguelike-focused design)

---

Created: 2026-06-30
