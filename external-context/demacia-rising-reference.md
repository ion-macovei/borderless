# Demacia Rising — Full Reference

Primary inspiration for Borderless. Turn-based city-builder metagame by Riot Games (Jan 2026), embedded in LoL client.

## Core Loop
- Turn = 1 day, costs 10 Silver Shields (earned by playing LoL matches)
- Per turn: build/upgrade structures, train units, move armies, research, respond to events
- Press "Sun button" to advance day

## Settlement System
- **Capital (Zeffira):** Main hub, level gates research tree (up to Level 4+)
- **Heartland Towns:** +1 food bonus on first farm
- **Mountain Towns:** +100% stone on first quarry
- **Border Towns:** Frontier/military positioning
- Expansion: conquer enemy territory → found new town (costs Silver Shields + Lumber)
- Each new settlement grants Valor (research currency)

## Resources
| Resource | Source | Purpose |
|---|---|---|
| Silver Shields | External (LoL matches) | Turn advancement (10/turn), construction, research |
| Food | Farms | Unit capacity cap |
| Lumber | Lumberyards | Construction, training |
| Stone | Quarries | Construction, upgrades |
| Metal | Mines | Construction, training |
| Petricite | Petricite Mills | High-tier upgrades |
| Valor | Settlements, battles, events | Research currency |

## Structures
- Farms, Lumberyards, Quarries, Mines, Petricite Mills
- Barracks (Level 1: Guards, Level 2: Archers)
- Unique Landmarks (e.g., Durand's Workshop)
- Build via clicking open land → build menu → spend resources → wait turns

## Research Tree (4 branches, color-coded)
- **Combat (Red):** Military upgrades, advanced units (e.g., "Demacian Steel — Guard" = +50% attack)
- **Kingdom (Blue):** Resource efficiency, settlement upgrades
- **Champion (Gold):** Unlock champion units (Poppy, Morgana, Kayle, Galio, Garen, Sona, Jarvan IV, Quinn)
- **System (Green):** Misc/Battle Pass bonuses
- Gated by Capital level — each upgrade unlocks new research tier

## Combat (Auto-Battle)
- Fully automated — strategy is in preparation, not execution
- Scout enemies before attacking (click territory to preview composition)
- Unit counter system: Rangers > Basilisks, Drakehounds evade ranged, Battlemages need frontline broken
- Recommended comp: 2x Upgraded Guards + 2x Archers + 1 Champion

### Player Units
- Guards (basic melee, Barracks L1)
- Archers (ranged, Barracks L2)
- Rangers (crossbow, anti-armor)
- Champion Units (powerful named units from research)

### Enemy Types
- Drakehounds (fast, early), Noxian Infantry, Noxian Drakehounds (evade ranged)
- Basilisks (target ranged, weak to Rangers), Battlemages (AoE), Maulers (enrage at 50% HP)

## Progression Structure
- Act 1: "The Founding of Demacia" — Chapters 1-6, unlocks champions progressively
- Act 2: "Threats from Beyond" — Noxian enemies, 4 new settlements, Level 4 upgrades
- Content gated behind episodic patches (V26.01–V26.07)

## Art Style
- 2D illustrated sprite-based (NOT pixel art)
- Demacian aesthetic: Renaissance Florence/Constantinople/Rome influence
- Clean, functional UI with illustrated character portraits

## Key Design Patterns We're Adopting
1. **Dual-currency tension** — turns cost currency, research costs separate currency
2. **Settlement specialization** — terrain type determines resource bonuses
3. **Scout before commit** — preview enemy composition before attacking
4. **Unit counter system** — rock-paper-scissors unit relationships
5. **Research-gated progression** — capital level → research tier → unit/ability unlocks
6. **Advance warning on threats** — player knows attacks coming, must prepare
7. **Auto-battle rewards preparation** — composition and upgrades matter, not micro

## What We're Changing/Adding
- Iron Coins earned in-game (not externally) — removes pay/play-to-advance gate
- 5 biome types (vs 3): Borderland, Heartland, Forest, Mountain, Coastal
- Full roguelike Hero Layer (Cult of the Lamb-inspired dungeon runs)
- 4-phase War Layer (Intel → Prep → Battle → Aftermath)
- Optional Tactical Mode for direct battle control
- Dynamic escalating event system with cross-layer connections
- Pixel art style (32-64px range) instead of illustrated 2D
- Diplomacy system with Beyond-Wall tribes
- Procedural dungeon generation from hand-designed room templates
