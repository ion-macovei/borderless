# Demacia Rising — Build Guide for Borderless Replication

## What to replicate first (core loop)
1. World map with clickable settlement nodes
2. Settlement left panel (structures grid + units grid + MOVE button)
3. Build/Train center panel (list + preview + cost + action button)
4. Resource bar (top)
5. Turn advance button (bottom right)
6. Objective/quest panel (top right)
7. Enemy territory panel + BATTLE button
8. Move deploy panel (bottom)
9. Auto-battle screen
10. Open Land panel

## Exact Costs (confirmed from screenshots)
- Advance turn: 10 Iron Coins (our version)
- Farm: 1 turn, 1 Food, 20 Lumber
- Train Guard: 1 turn, 1 Food, 50 Lumber
- New settlement: 1 turn, 200 Iron Coins, 100 Lumber → 3 structure slots, Max Lv.1
- Battle reward (prologue): 5 Valor, 50 Lumber

## Settlement Levels
- Lv.0 = Open Land (after clearing enemy territory, before building)
- Lv.1 = Basic settlement (3 structure slots, Max Structure Lv.1)
- Capital starts at Lv.1 with Barracks Lv.2 pre-built

## Capital Specifics
- Pre-built: Barracks Lv.2 + Lumberyard Lv.1 + Farm Lv.1 + 1 EMPTY slot
- Barracks Lv.2 unlocks Archers (Lv.1 only has Guards)
- 6 structure slots total (2 rows × 3 cols visible, some locked)
- Unit slots: 2 rows × 4 cols (total 8 unit slots, most locked early)

## UI Priority for Our Pixel Art Adaptation
- Keep same panel layout (left panel for settlement, center for build/train)
- Replace illustrated style with pixel art panels (parchment texture → pixel art border frames)
- Keep same information hierarchy
- Keep resource bar top, turn button bottom-right
- Adapt silver shields → Iron Coins (same mechanics, different lore)
- Replace Demacia blue → our game's color scheme (medieval border town feel)

## Battle Screen
- Side-scrolling battlefield (NOT top-down)
- Player units enter from left, enemies from right
- Auto-resolve, player just watches
- Speed multiplier button (1x/2x/4x)
- Health bars at top for both sides

## Things NOT to replicate
- Silver Shields earned externally from LoL matches (our Iron Coins are earned in-game)
- Champion units (we replace with Hero layer)
- Demacia/LoL lore (we use the Wall/border town setting)
- Illustrated 2D art style (we use pixel art)
