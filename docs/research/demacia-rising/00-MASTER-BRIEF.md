# Demacia Rising — Master Brief

**Read this first.** Single dense reference for everything we extracted from a complete wiki pass on 2026-05-20. Detailed per-section analysis in sibling files 00–10. All referenced images are local at `images/`.

## What Demacia Rising Is

Turn-based kingdom-building minigame inside the League of Legends client (Jan–Apr 2026). Players play as Lux being taught military strategy by her aunt Tianna — narratively framed as figurines on a war-room map table. **The whole game IS the table.**

**Genre cocktail:** city-builder + auto-resolved tactical battles + research tree + event-driven story.

**Scope:** ~21 settlements on one painted world map, 10 narrative chapters, ~50 research items, 15 structure types, 12 unit types, 12 enemy types, 15+ event illustrations, multi-stage biome battle backdrops.

## Universal Art DNA (single most important section)

Every visual asset in DR shares these properties — if we replicate them in pixel art, we replicate the *feel* of DR:

1. **Cel-shaded illustration** — bold black outlines + flat colors + 1-2 shadow tones. NEVER painterly except for landscapes/event illustrations.
2. **Kingdom palette: blue + white + gold + warm wood.** Steel-blue roofs, white stone walls, golden trim. This 3-color combo appears on ~80% of all assets.
3. **3/4 angle for action sprites** (units, structures, NPCs in motion). 30° isometric for tilemap items. Wide cinemascope for event banners.
4. **Gothic + Art Nouveau frames** for portraits and event cards — pointed arches, ornate gold borders, peacock-feather corners.
5. **Halo behind heroic characters** — gold sun-disc or star = "founder of the kingdom" iconography.
6. **Transparent backgrounds** on units + structures so they composite cleanly over biome stages.
7. **Heraldic griffin/raptor totem** is the kingdom's mascot — appears in the logo, on the Raptor Aviary, on banners, on coin sigils.
8. **Color encodes faction:** Kingdom = blue+gold+white. Wild enemies = earth tones + saturated accent. Noxian (civilized enemy) = crimson red + iron-black.

## The 10 Steals (do these for Borderless)

These are the highest-impact patterns to replicate:

1. **L1→L5 visual progression for structures.** Buildings transform from "pile of materials" (L1) to "iconic landmark" (L5). Players watch civilization rise. This is DR's single best visual storytelling trick.
2. **L1/L2 visual swap for units.** When you research an upgrade, the sprite changes — brown leather Guard becomes white-gold elite. Visible reward.
3. **Biome battle backdrops × 4 stages.** Each biome has 4 progression tiers — the backdrop you fight on reflects how built-up the settlement is. Brilliant.
4. **War-room/map-table framing device.** Even without Lux/Tianna, the game-as-figurines-on-a-table presentation is too good to skip. Pick our own framing character (a founder, a chronicler, a council).
5. **Wide-format Art Nouveau event banners** with painted scenes inside. 15+ event illustrations carry the narrative tone.
6. **Diamond-card research icons** with 3-color category sub-icons (blue Kingdom / red Combat / gold Champion).
7. **Wild + Civilized enemy taxonomy** with palette-swap for endgame variants.
8. **Front/Far positioning + Champion ability mana bar** for combat. Auto-battle, but with positional + ability depth.
9. **Wheeled enemy siege engines** that visibly approach on the world map = threats that arrive turn-by-turn.
10. **Ambient NPC sprites** populating world map and settlements — tiny villagers walking around bring the kingdom to life.

## The 5 Skips (don't bother)

1. **Lux/Tianna teacher-student framing** — we have our own story
2. **Demacia/Noxus/champion-specific IP** — full rebrand
3. **LoL/TFT-tied Silver Shield earnings** — we replace with daily quests / objectives
4. **Pengu Garen and April-fool variants** — irrelevant
5. **Wikipedia-style flat research table** — DR uses a table; we should at least consider a visual node-graph for a more impressive thesis feel (but flat table is fine for MVP)

## System Map (the gameplay loop)

```
┌─────────────────────────────────────────────────────────────┐
│                    PER-TURN STRUCTURE                        │
├─────────────────────────────────────────────────────────────┤
│  Player Actions (any order, any number):                     │
│  ├─ Build/upgrade structure at a settlement                  │
│  ├─ Train units at a Barracks-having settlement              │
│  ├─ Move units between settlements                           │
│  ├─ Unlock research at the capital                           │
│  └─ Found new settlement on adjacent territory               │
│                                                              │
│  End Turn (10 Silver Shields):                               │
│  1. Production buildings yield resources                     │
│  2. Construction progresses 1 turn                           │
│  3. Unit travel progresses 1 turn                            │
│  4. Unit training progresses 1 turn                          │
│  5. World Events trigger / Threats spawn                     │
│  6. Scheduled battles auto-resolve                           │
└─────────────────────────────────────────────────────────────┘
```

## Resource Economy

| Resource | Symbol | Purpose | Source | Notes |
|---|---|---|---|---|
| **Food** | 🍞 | Unit capacity cap | Farms +1 each | First Farm at Heartland gets +1 bonus |
| **Lumber** | 🪵 | Building + training | Lumberyards | Heartland +25% with Woodland Nurseries research |
| **Stone** | 🪨 | Building + training | Quarries | Mountain settlement +100% on first Quarry |
| **Metal** | ⚙️ | Building + training (Forge starts L2) | Forges | Border settlement +100% on first Forge |
| **Petricite** | 💎 | Elite upgrades + champions | Petricite Mills (capital + adjacent after research) | Max 9-10/turn at endgame |
| **Valor** | 🏆 | Research currency | New settlements, upgrades, battles, events | The "level-up" XP equivalent |
| **Silver Shields** | 🛡 | Turn cost + foundation + research | LoL/TFT play (external) | We replace this with daily quests |

**Borderless equivalent:** Lock in our 7 resources matching the same categories — but rebrand names. Currently we have 6 (Coins/Food/Lumber/Stone/Metal/Valor) — **add Petricite-equivalent** (rename to something fantasy-original like "Stillstone" or "Bonemarrow") and we match DR's economy.

## Settlement Biome System

3 biomes, each with structure-placement bonuses:
- **Heartland** (grassland) — first Farm +1 Food, Lumberyards +25% with research
- **Mountain** (rocky highlands) — first Quarry +100%, Quarry/Forge -25% cost with research
- **Border** (frontier/foggy woods) — first Forge +100%, Border settlements take -20% combat dmg with research

**Each biome has 4 stages of visual development** (the battle backdrops we captured). When you upgrade a Heartland settlement, the biome backdrop adds Demacian architecture over the painted landscape.

## Unit System

**Garrison units (soldiers):** 4 types — Guard / Archer / Soldier / Ranger. Each unit slot is a *garrison of 2-3 soldiers* who fight together. Each has 4-stat profile (▮▮▯) for HP/DMG/ARM/SPD. Front/Far positioning matters.

**Champions:** 8 unique heroes (Poppy, Morgana, Kayle, Galio, Garen, Sona, Quinn, Jarvan IV). One of each at a time. Have a **mana bar** that fills via attack/take-damage — when full, casts an Ability (like Teamfight Tactics). Veteran versions of each champion are upgraded variants.

**Enemies:** 12 types split into Wild (Drakehound, Krug, Tribal Warrior, Troll, Yeti, Cloud Drake, Basilisk, Abyssal Remnant Yeti) and Noxian (Infantry, Drakehound, Battlemage, Mauler). Each has bonus attack/defense rules vs specific player units = rock-paper-scissors design.

## Structure System (15 types)

Resource producers (level 1-5): Lumberyard, Farm, Quarry, Forge, Petricite Mill.
Unit infrastructure: Barracks (1-2), Quartermaster, Militia HQ (1-3), Watchtower (1-3).
Economy boosters: Marketplace (1-3, adjacent bonus), Academy (1-3, same-biome bonus).
Champion structures: Veiled Lady Shrine, Durand's Workshop, Royal Armory, Raptor Aviary.
Special: Graykeep (endgame events).

## Research Categories

3 categories, color-coded:
- **Kingdom** (blue diamond) — structures + economy buffs
- **Combat** (red diamond) — units + ability upgrades
- **Champion** (gold diamond) — hero unlocks + champion-specific buildings

**Gated by Capital level** (Zeffira lvl 1→5 unlocks 5 tabs of research). ~50-60 total items.

## World Map

- **21 settlements** on a single painted top-down map
- **Graph connections** (not grid) — paths between settlements, some dashed (uncontested)
- **Capital starts at Zeffira** (sunset coastal peninsula) — replaced by The Great City after Chapter 4
- **Fog-of-war** as decorative cloud cover, not hard-cut zones
- **Settlement icon indicates state:** crown = capital, sword-X = enemy-held, plain = neutral, mountain-symbol = mountain biome, etc.

## Story Structure

Lux at war table with figurines, Tianna teaching.
- **Prologue + 8 Chapters + 2 Act Endings = 10 narrative beats**
- Each chapter unlocks new content: structures, units, champions, areas
- Champion drops at specific chapters (Poppy = Prologue, Morgana = Ch2, Kayle/Galio = Ch3-4, Garen/Sona/Quinn/Jarvan = Act 2)
- **Story IS the tutorial.** Every concept introduces with dialogue.

## File Inventory in This Folder

```
docs/research/demacia-rising/
├── 00-MASTER-BRIEF.md                  (this file)
├── 00-main-page.md                     full wiki text capture — mechanics + costs
├── 01-artwork-portraits.md             7 hero portrait analysis + style brief
├── 02-artwork-playable-units.md        20 unit sprites + L1/L2 swap insight
├── 03-artwork-enemy-units.md           12 enemy sprites + faction taxonomy
├── 04-artwork-playable-structures.md   35 structures + L1→L5 progression
├── 05-artwork-enemy-structures.md      4 enemy structures (siege + caves)
├── 06-artwork-environment.md           16 biome battle backdrops + world map
├── 07-artwork-world-events.md          15 event illustrations
├── 08-artwork-intro-outro-extra.md     5 intros + 2 outros + logos + cursor + ambient NPCs
├── 09-conversations-format.md          story structure + dialogue UI conventions
├── 10-research-tree.md                 research system + icon design + L1-3 content
└── images/                             170+ original wiki assets (~250MB total)
```

## Asset Counts (full DR scope)

If we matched DR 1:1 in pixel art, the asset budget would be:
- **Character portraits:** 7+ heroic + cast (target 5-8 for Borderless thesis)
- **Unit sprites:** ~20 (4 soldiers × 2 tiers + 8 champions + 2 Veteran champion variants)
- **Enemy sprites:** ~12
- **Structure sprites:** ~35 (resource producers × 5 tiers + special structures)
- **Enemy structures:** 4
- **Biome backdrops:** 12 (3 biomes × 4 stages) + 3 unique special locations = 15
- **Event illustrations:** 15-20
- **Ambient NPC sprites:** 5-8 character types × 4 walk-cycle frames = 20-32 sprite frames
- **Research icons:** ~50-60 diamond cards
- **UI elements:** main menu radial + HUD + panels + dialog + research

**Total pixel art asset count: ~200-250 unique sprites/images** for full DR-parity thesis MVP.

Plus animation work: each unit needs idle + attack + hurt cycles. Each structure benefits from idle animation (smoke, banners, wildlife). Champions need ability VFX.

## Borderless Adaptation — Our Differences

Where we'll deliberately diverge from DR:

1. **Pure pixel art** (DR is cel-shaded illustration; we're pixel)
2. **Our own kingdom name + story** (not Demacia, not the Lux/Tianna teacher frame)
3. **3-layer game** (Kingdom + Hero + War) where DR is only Kingdom-layer — Hero (dungeon roguelike) and War (tactical battles) come later
4. **No external LoL hooks for currency** — daily/weekly quests replace the LoL-play loop
5. **Steam launch target** rather than embedded client game

## Next-Action Decision Tree

For the first "Phase 2.0" implementation burst — we discussed three options:
- **A) Pure pixel art map** (recommended, locked in)
- B) Painted background + pixel overlays
- C) DR-style painterly with pixel UI

**Locked: Option A.** Now we need:
1. Define our kingdom's biomes (Heartland equivalent, Mountain equivalent, Border equivalent — and any unique ones for our IP)
2. Define our totem creature (DR's griffin/raptor → ours could be a wolf, stag, dragon, etc.)
3. Pick our signature palette (DR's blue+gold+white → ours TBD)
4. Sketch our 5-7 starting settlements on a map
5. Generate world map background + 3 settlement sprites via PixelLab as the first art burst

Once those are decided, we start. The visual research is **DONE**.
