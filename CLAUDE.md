# Borderless — Game Development Project

## Context

You are the lead developer on **Borderless**, a turn-based kingdom-building strategy game with roguelike dungeon exploration and large-scale warfare, built in pixel art. This is a thesis project for the Technical University of Moldova (UTM) Game Design program.

**Before doing anything, read the Game Design Document:**
```
cat ./Borderless_GDD_v2.docx | pandoc -f docx -t plain
```
If pandoc is not available, check for a markdown or text version of the GDD in the project root. The GDD is your single source of truth for all game design decisions, systems, and content.

## Tech Stack

| Component | Tool | Role |
|-----------|------|------|
| **Game Engine** | Godot 4 (headless) | All game logic, scenes, UI, rendering |
| **Language** | GDScript | Primary scripting language |
| **AI Coding** | Claude Code (Opus) | Writing all code, managing project, building tools |
| **Pixel Art** | PixelLab (MCP) | Character sprites, animations, tilesets, maps, items |
| **Version Control** | Git | Standard git workflow |
| **Build/Test** | Godot CLI | Headless import, build, export via terminal |

## How We Work

### Terminal-First Development
Everything runs from the command line. Never assume GUI access. Use Godot's CLI for all engine operations:
```bash
godot --headless --import              # Import all assets
godot --headless --export-release ...  # Build for platforms
godot --path . --scene ...             # Run specific scenes
godot --headless --check-only --script src/player.gd  # Validate scripts
```

### Asset Generation via PixelLab MCP
Use the PixelLab MCP tools to generate pixel art assets directly:
- `create_character(description, n_directions)` — Generate character sprites with 4/8 directional views
- `animate_character(character_id, animation)` — Add walk, run, idle, attack animations
- `create_topdown_tileset(lower, upper)` — Generate Wang tilesets for terrain
- `create_isometric_tile(description, size)` — Individual isometric tiles
- Always save generated assets to `assets/sprites/`, `assets/tilesets/`, `assets/animations/` etc.
- Maintain consistent art style across all generations by using style references

### Project Structure
```
borderless/
├── project.godot
├── CLAUDE.md                    # This file
├── Borderless_GDD_v2.docx      # Game Design Document (source of truth)
├── src/
│   ├── kingdom/                 # Kingdom layer — settlements, buildings, resources
│   ├── hero/                    # Hero layer — combat, dungeons, missions
│   ├── war/                     # War layer — armies, battles, diplomacy
│   ├── events/                  # Event system — cross-layer events, decisions
│   ├── core/                    # Turn system, game state, save/load
│   └── ui/                      # All UI scenes and scripts
├── assets/
│   ├── sprites/                 # Character sprites and animations
│   ├── tilesets/                # Terrain and environment tiles
│   ├── ui/                      # UI elements, icons, frames
│   ├── audio/                   # Music and sound effects
│   └── maps/                    # World map and dungeon templates
├── scenes/
│   ├── kingdom/                 # Kingdom layer scenes
│   ├── hero/                    # Dungeon/combat scenes
│   ├── war/                     # Battle scenes
│   ├── menus/                   # Main menu, settings, etc.
│   └── shared/                  # Shared UI components
└── data/
    ├── structures.json          # Building definitions
    ├── units.json               # Military unit definitions
    ├── events.json              # Event definitions and triggers
    ├── research.json            # Research tree data
    └── dungeons.json            # Room templates and generation rules
```

## Game Architecture

### Three Interlocking Layers
1. **Kingdom Layer** — Turn-based city-building. Settlements on a fixed world map with 5 biome regions. Resources: Food, Lumber, Stone, Metal, Iron Coins, Valor.
2. **Hero Layer** — Roguelike dungeon exploration. Procedurally assembled from hand-designed room templates. Stamina-based combat, permadeath-lite.
3. **War Layer** — Tactical warfare. Four phases: Intel → Preparation → Battle → Aftermath. Terrain-based battlefield maps.

### Core Systems to Implement
- **Turn System** — Each turn = 1 day. Costs Iron Coins. Resolves all queued actions.
- **Event System** — Dynamic, escalating events across all layers. Threat Level: Dawn → Tension → Conflict → Crisis.
- **Resource System** — Six resources generated across all three layers.
- **Procedural Dungeon Generator** — Assembles rooms following pacing rules (no back-to-back combat, rest before boss).

## Development Priorities

### Phase 1: Core Foundation
- [ ] Godot project setup with folder structure
- [ ] Turn system and game state manager
- [ ] Basic UI framework (resource bar, turn counter, event log)
- [ ] World map scene with fixed tilemap and regions

### Phase 2: Kingdom Layer
- [ ] Settlement system (place/upgrade structures)
- [ ] Resource generation per turn
- [ ] Research tree (basic implementation)
- [ ] Building menu UI

### Phase 3: Hero Layer
- [ ] Dungeon room templates (hand-designed layouts)
- [ ] Procedural floor generator
- [ ] Hero movement and stamina-based combat
- [ ] Basic enemy AI

### Phase 4: War Layer
- [ ] Army composition and unit training
- [ ] Battlefield map generation from overworld context
- [ ] Auto-battle resolution
- [ ] Tactical mode (optional, stretch goal)

### Phase 5: Event System & Polish
- [ ] Event trigger system with escalation
- [ ] Cross-layer event connections
- [ ] Diplomacy basics
- [ ] Audio integration
- [ ] Save/load system

## Rules

1. **Always check the GDD before implementing a system.** The document defines resources, structures, unit types, room types, terrain effects, and all game mechanics.
2. **Build incrementally.** Get each system working in isolation before connecting layers.
3. **Use Godot's node-based architecture.** Scenes and signals, not giant scripts.
4. **Keep data external.** Game definitions (buildings, units, events) go in JSON files under `data/`, not hardcoded in scripts.
5. **Generate assets as needed.** Use PixelLab MCP to create sprites/tiles when a system needs them, not all upfront.
6. **Test from terminal.** Use `godot --headless` for validation. Build custom test scenes when needed.
7. **Commit often.** Small, focused commits with clear messages.
