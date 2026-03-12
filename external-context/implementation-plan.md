# Borderless — Implementation Plan

Last updated: 2026-03-12

## Guiding Principle
Grey-box first, art later. Get the loop playable before making it pretty.
Replicate Demacia Rising's core loop exactly, then layer on Borderless-unique features.

---

## Phase 1 — Playable Core Loop (Demacia Rising parity)
> Everything else waits until this is complete and testable end-to-end.

### 1A. World Map Scene [ ]
- [ ] `scenes/kingdom/world_map.tscn` — 2D scene with pannable/zoomable camera
- [ ] `WorldMapNode` reusable scene — territory node (circle + name label + click)
- [ ] Instantiate: capital (Ashwall) + 1 enemy territory + 1 neutral territory
- [ ] Territory connections (visual path lines between nodes)
- [ ] Set world_map.tscn as main scene in project.godot
- [ ] Click node → prints name (input confirmation)

### 1B. HUD Shell [ ]
- [ ] Resource bar (top) — Iron Coins | Food/max | Lumber | Valor — always visible
- [ ] Turn advance button (bottom-right) — shows cost 10, click to advance
- [ ] Objective panel (top-right) — static text initially
- [ ] Notification toast system — "Not enough Iron Coins", "Farm built!", etc.
- [ ] Wire resource bar to ResourceManager signals

### 1C. Settlement Left Panel [ ]
- [ ] Panel slides in from left on settlement click
- [ ] Settlement name + level badge header
- [ ] Type label (CAPITAL / HEARTLAND / MOUNTAIN / etc.)
- [ ] 2×3 building slots grid (filled / empty / locked states)
- [ ] 2×4 unit slots grid (filled / empty / locked states)
- [ ] MOVE button (disabled until 1G)
- [ ] Close on clicking outside / X button

### 1D. Build & Train Center Panels [ ]
- [ ] Click empty building slot → center panel opens
  - [ ] List of available structures (left column)
  - [ ] Structure preview + description (right side)
  - [ ] Resource costs shown with icons
  - [ ] BUILD button — validates cost, queues into TurnManager
  - [ ] Red/disabled state if insufficient resources
- [ ] Click unit slot → train panel opens
  - [ ] List of trainable units (filtered by barracks level)
  - [ ] Unit portrait + type + description
  - [ ] TRAIN button — validates, queues
- [ ] Both panels: close on X / outside click

### 1E. Turn Resolution [ ]
- [ ] Advance turn spends 10 Iron Coins (blocked if insufficient)
- [ ] Queued builds/trains decrement turns_remaining, complete at 0
- [ ] Resource production runs per turn (each structure produces)
- [ ] Settlement structures update visually on completion
- [ ] Notification shown for each completed action

### 1F. Enemy Territory & Combat [ ]
- [ ] Click enemy node → Enemy Territory left panel
  - [ ] ENEMIES section — enemy portraits + count badges
  - [ ] Click enemy portrait → popup info card (name + description)
  - [ ] STATIONED UNITS section (player units present)
  - [ ] REWARDS section (Valor + Lumber amounts)
  - [ ] BATTLE button — queues battle into TurnManager
- [ ] Auto-battle scene (`scenes/war/auto_battle.tscn`)
  - [ ] Side-scrolling battlefield background
  - [ ] Player units enter from left, enemies from right
  - [ ] Health bars top of screen
  - [ ] Units auto-move and fight (simple animation)
  - [ ] Speed multiplier button (1x / 2x)
  - [ ] Win condition: all enemies defeated
- [ ] Win → territory converts to Open Land
- [ ] Rewards applied to ResourceManager

### 1G. Unit Movement [ ]
- [ ] MOVE button in settlement panel → activates unit selection
- [ ] Select units from unit slots (toggle checkmarks)
- [ ] SEND TO button → map enters target-select mode
- [ ] Click destination territory → bottom Move Panel appears
  - [ ] Shows selected units, target, turns to arrive
  - [ ] MOVE confirm / Cancel
- [ ] Blue arrow drawn on map from source to destination
- [ ] TurnManager resolves movement over N turns
- [ ] Units appear at destination on arrival

### 1H. Settlement Founding [ ]
- [ ] Open Land node is clickable after territory cleared
- [ ] Open Land left panel shows: territory type, unit slots, MOVE button
- [ ] Center panel shows: settlement preview, structure slots: 3, BUILD SETTLEMENT button
- [ ] Cost: 200 Iron Coins + 100 Lumber + 1 turn
- [ ] New settlement placed on map at Lv.1
- [ ] Settlement data added to GameState

---

## Phase 2 — Art Pass
- [ ] Replace placeholder circles with pixel art settlement sprites
- [ ] World map background tileset (5 biome regions)
- [ ] Building sprites for each structure type
- [ ] Unit sprites (Guard, Archer, Ranger) with 4 directions
- [ ] Enemy sprites (Drakehound, Wall Creature)
- [ ] UI panel textures (parchment pixel art style)
- [ ] Resource icons pixel art
- [ ] Battle scene background sprites

## Phase 3 — Hero Layer (Roguelike)
- [ ] Hero character creation and stats
- [ ] Dungeon room templates (hand-designed)
- [ ] Procedural floor assembler (pacing rules)
- [ ] Hero movement + stamina-based combat
- [ ] Basic enemy AI
- [ ] Loot system feeding back to Kingdom Layer

## Phase 4 — War Layer
- [ ] Army composition screen
- [ ] 4-phase war campaign (Intel → Prep → Battle → Aftermath)
- [ ] Battlefield map types (5 types)
- [ ] Tactical mode (optional)
- [ ] Diplomacy basics

## Phase 5 — Events & Polish
- [ ] Dynamic event system with Threat Level escalation
- [ ] Cross-layer event connections
- [ ] Research tree (4 branches)
- [ ] Save/load system
- [ ] Audio integration
- [ ] Main menu + settings

---

## Current Status
- [x] project.godot created (Godot 4.6.1)
- [x] Folder structure created
- [x] EventBus, ResourceManager, TurnManager, GameState (autoloads)
- [x] structures.json, units.json data files
- [ ] **ACTIVE: Phase 1A — World Map Scene**
