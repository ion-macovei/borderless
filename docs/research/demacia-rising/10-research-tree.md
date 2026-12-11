# DR Research — Tree Structure & Visual System

The Research system is the **backbone of progression** in DR. It's tied to Capital Settlement level — each capital level unlocks a new tab of research items.

## ⭐ KEY VISUAL INSIGHT — Diamond-Card Icons

Each research item is a **diamond-shaped illustrated card** with:
1. **Main illustration** (the research subject — a structure, weapon, character, etc.) filling the diamond
2. **Small category sub-icon at bottom-right corner** that color-codes the category:
   - 🟦 **Blue diamond with archway** = **Kingdom upgrades** (unlocks structures + buffs)
   - 🟥 **Red diamond with sword** = **Combat upgrades** (unlocks units + ability enhancements)
   - 🟨 **Gold/cream diamond with crown** = **Champion upgrades** (unlocks champions + champion-related structures)

Sampled icons:
- **[Quarry_DR_rs.png](images/Quarry_DR_rs.png)** — stone blocks illustration + blue Kingdom sub-icon
- **[Archers_DR_rs.png](images/Archers_DR_rs.png)** — crossbow + arrow illustration + red Combat sub-icon
- **[Poppy_DR_rs.png](images/Poppy_DR_rs.png)** — character side-profile portrait + gold Crown sub-icon

This icon system is **gorgeous and clear** — you instantly know what category any research is from. Steal directly.

## UI Layout (from screenshots)

The Research menu is a **flat table**, NOT a graphical node graph:

| Icon | Name | Description | Cost | Prerequisite |
|---|---|---|---|---|
| (diamond icon) | Quarry | Unlocks the Quarry structure. | 🛡 250 + 1 Petricite + 125 Lumber | — |

- Tabs at top: Level 1 Capital / Level 2 / Level 3 / Level 4 / Level 5
- 5 columns per row: Icon | Name | Description | Cost | Prerequisite
- Costs always start with Silver Shields (🛡), then Valor, then resources
- Prerequisites show the icon + name of the required research (one or none)
- Hover/click probably opens a detail popup with the unlock benefit

**This is much simpler than I expected.** Many strategy games render research as a tech-tree graph with connecting lines. DR uses a sortable table with prerequisites as text references. Easier to scan, easier to build, way easier to implement.

**Action for Borderless:** Decide if we want a **flat table** (DR-style) or a **graph layout** (Civilization-style). For thesis MVP, the flat table is much faster to build and arguably better UX.

## Research by Capital Level

### Level 1 Capital (7 items, all no prerequisites)
| Name | Category | Effect | Cost (S/V/R) |
|---|---|---|---|
| Quarry | Kingdom | Unlocks Quarry | 250🛡 / 1V / 125L |
| Barracks | Kingdom | Unlocks Barracks | 250🛡 / 3V / 100L |
| Quartermaster | Kingdom | Unlocks Quartermaster | 250🛡 / 3V / 100L |
| Archers | Combat | Unlocks Archer unit | 50🛡 / 3V / 50L |
| Battlefield Expansion I | Combat | +1 unit slot | 250🛡 / 5V / 50L |
| Increase Platoon Size | Combat | +1 Guard per Guard unit | 250🛡 / 5V / 50L |
| Poppy | Champion | Unlocks Poppy | 250🛡 / 1V / 150L |

### Level 2 Capital (14 items)
| Name | Category | Effect | Cost | Prereq |
|---|---|---|---|---|
| Forge | Kingdom | Unlocks Forge | 500🛡 / 10V / 250L / 150S | — |
| Improved Barracks | Kingdom | -1 turn unit training | 500🛡 / 7V / 250S / 500M | Barracks |
| Militia Headquarters | Kingdom | Unlocks Militia HQ | 500🛡 / 7V / 250S / 100M | — |
| Watchtower | Kingdom | Unlocks Watchtower | 500🛡 / 10V / 500S / 300M | — |
| Heartland Specialization | Kingdom | Second Farm at Heartland +1 Food | 500🛡 / 10V / 250S / 250M | — |
| Mountain Specialization | Kingdom | Quarry/Forge -25% cost at Mountain | 500🛡 / 10V / 500M | — |
| Battlefield Expansion II | Combat | +1 unit slot | 500🛡 / 7V / 300S / 300M | Battlefield Expansion I |
| Role Discipline | Combat | Archers +25% dmg vs targeted melee | 500🛡 / 10V / 500M | Archers |
| Piercing Strikes | Combat | Guards hit +1 enemy for 20% dmg | 500🛡 / 10V / 500S / 200M | Increase Platoon Size |
| Soldiers | Combat | Unlocks Soldier unit | 50🛡 / 5V / 250L / 150M | — |
| Battle Survivor | Combat | Random defeated unit survives | 500🛡 / 10V / 250S / 250M | Battlefield Expansion II |
| Shield Bash | Combat | Soldiers stun 0.25s on attack | 500🛡 / 10V / 500M | Soldiers |
| Veiled Lady Shrine | Champion | Unlocks Veiled Lady Shrine | 500🛡 / 15V / 3000S / 3000M | — |
| Morgana | Champion | Unlocks Morgana | 500🛡 / 10V / 1000S / 300M | — |

### Level 3 Capital (~16 items — visible from screenshots)
- **Reinforced Borders** (Kingdom) — Border settlements take 20% reduced dmg
- **Petricite Mill** (Kingdom, prereq Durand's Workshop) — Unlocks Petricite Mill
- **Marketplace** (Kingdom) — Unlocks Marketplace
- **Academy** (Kingdom) — Unlocks Academy
- **Pave Roads** (Kingdom) — Road travel -1 turn
- **Improved Stamina** (Combat, prereq Soldiers) — Soldiers take -25% dmg
- **Battle High** (Combat, prereq Piercing Strikes) — Guard attack speed +30% after kill
- **Battlefield Expansion III** (Combat, prereq Battlefield Survivor) — +1 unit slot
- **Demacian Steel - Guard** (Combat, prereq Battle High) — Guards +25% AD/HP
- **Rangers** (Combat) — Unlocks Ranger unit
- **Serrated Bolts** (Combat, prereq Rangers) — Rangers +50% AD
- **Multishot** (Combat) — Archers hit +1 target for 50% AD
- **Durand's Workshop** (Champion) — Unlocks Durand's Workshop
- **Kayle** (Champion) — Unlocks Kayle
- **Galio** (Champion) — Unlocks Galio

### Level 4 & 5 Capital
Same flat-table format. Content not exhaustively captured but follows pattern:
- Kingdom: more advanced structures (Royal Armory, Raptor Aviary, Graykeep mentioned earlier)
- Combat: more unit upgrades (Demacian Steel - Soldier, Persistence variations, more Battlefield Expansions)
- Champion: Garen, Sona, Quinn, Jarvan IV unlocks

**Total estimated research items: ~50-60 across all 5 capital levels.**

## What to Steal for Borderless

### Steal hard:
1. **Diamond-card icon design system** with category sub-icon (3 colors, 3 shapes)
2. **Flat table layout** for the research panel — much simpler than a node graph and reads cleaner
3. **3-category system: Kingdom / Combat / Champion** maps perfectly to our needs:
   - Kingdom = structures + economy
   - Combat = units + battle upgrades
   - Champion = unique hero units
4. **Prerequisites as in-line references** (not connected lines) — easier to read, easier to maintain
5. **Cost structure: Soft currency + Valor + 2 resources** for every research item

### Pixel art translation:
- **Research icon canvas:** 64×64 px diamond rotated 45° (so effective square card)
- Main illustration: hand-drawn pixel art, 48×48 px usable area inside diamond
- Category sub-icon: 16×16 px diamond at bottom-right corner with category symbol
- Match DR's painterly-cel-shaded feel with 16-color limit per icon
- Use the **same kingdom 3-color palette** (cream + blue + gold for kingdom items; cream + red + steel for combat; cream + gold for champion)

### Implementation hint for Godot:
- `data/research.json` with all items, costs, prereqs, category
- One `ResearchPanel` scene with a `VBoxContainer` listing items dynamically
- Each item = an `HBoxContainer` row with icon + name + description + cost + prereq
- Tabs at top for capital level filtering
- Highlight available (prereqs met) vs locked (prereqs unmet) items
- Hover state shows tooltip with full unlock benefits

## Action Items Identified
- [ ] Eventually capture all Level 4 + 5 research items (low priority — pattern is clear)
- [ ] Generate diamond-card research icons via PixelLab MCP when we get to Phase 2 research implementation
- [ ] Decide: flat table (DR-style, easier) vs node graph (more "epic-feeling" but harder)
