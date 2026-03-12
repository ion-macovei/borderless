# Current Sprint — Phase 1A: World Map Scene
Last updated: 2026-03-12

## Active Tasks

### 1A — World Map Scene
- [ ] Create `scenes/kingdom/world_map.tscn`
- [ ] Camera with pan (mouse drag) and zoom (scroll wheel)
- [ ] `WorldMapNode` reusable scene for territory/settlement nodes
- [ ] Instantiate: Ashwall (capital) + Vaskasia Ruins (enemy) + 1 neutral node
- [ ] Visual path lines connecting nodes
- [ ] Click node → signal fires with node data
- [ ] Set as main scene in project.godot
- [ ] Test: run game, click node, confirm input works

### Immediately After 1A
→ 1B: HUD Shell (resource bar + turn button)
→ 1C: Settlement Left Panel
→ 1D: Build & Train menus
→ 1E: Turn resolution wiring
→ 1F: Enemy territory + combat
→ 1G: Unit movement
→ 1H: Settlement founding

## Completed
- [x] project.godot (Godot 4.6.1, 4 autoloads)
- [x] Full folder structure
- [x] EventBus, ResourceManager, TurnManager, GameState
- [x] structures.json, units.json
- [x] Demacia Rising reference docs saved
- [x] PixelLab MCP connected and tested
