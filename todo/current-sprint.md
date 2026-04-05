# Current Sprint — Phase 2: Kingdom Layer Polish
Last updated: 2026-03-12

## Completed — Phase 1 (all done, committed)
- [x] project.godot (Godot 4.6.1, 5 autoloads incl. UITheme)
- [x] Full folder structure
- [x] EventBus, ResourceManager, TurnManager, GameState, UITheme
- [x] structures.json, units.json
- [x] WorldMap scene: camera pan/zoom, territory nodes, connection lines
- [x] WorldMapNode: colored circles, hover, click routing
- [x] HUD: resource bar, objective panel, end-turn button, notification toasts
- [x] SettlementPanel: 6 structure slots, 8 unit slots, MOVE button
- [x] BuildPanel: structure list + preview + BUILD queue
- [x] EnemyTerritoryPanel: enemy list, rewards, BATTLE + MOVE
- [x] OpenLandPanel: found settlement with cost check
- [x] MovePanel: unit selection, destination cycling, move arrow
- [x] AutoBattle: unit circles, combat animation, VICTORY/DEFEAT
- [x] Per-turn resource production from structures
- [x] Committed: 29 files, 2215 lines

## Phase 2 — Active Tasks

### 2A — Game Feel & Polish
- [ ] Add .gitignore for .godot/ import cache (currently untracked)
- [ ] Background: replace solid green with a hand-painted or tiled map texture
- [ ] WorldMapNode: add glow pulse animation on hover
- [ ] HUD: show Stone and Metal resources (currently hidden)
- [ ] Settlement level-up: implement upgrade cost + TurnManager action

### 2B — Research Tree (basic)
- [ ] Create `data/research.json` with 6-8 researches
- [ ] ResearchPanel scene (center popup, tree layout)
- [ ] Unlock structures/units via research

### 2C — Unit Training
- [ ] Training queue UI inside SettlementPanel (Barracks tab)
- [ ] Unit training costs from units.json
- [ ] Wire unit_trained signal → add unit to settlement.units[]
- [ ] Display trained units in unit slots

### 2D — Save/Load
- [ ] GameState.save() / GameState.load() via JSON to user://
- [ ] Main menu with Continue / New Game

## Next Up After Phase 2
→ Phase 3: Hero Layer (dungeon generation, stamina combat)
→ Phase 4: War Layer (tactical battlefield)
→ Phase 5: Event system + cross-layer connections
