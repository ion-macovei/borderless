# Borderless — Project Context

**Master jump-in file.** Read this first in any new session. Links out to the rest.

## Mission
Steam-launchable pixel-art kingdom-building strategy game in the spirit of **Demacia Rising** (Riot's 2026 LoL metagame). Thesis project for UTM Game Design (Ion Macovei).

Quality bar: at minimum DR's level of polish, but rendered in pixel art with our own IP and three interlocking layers (Kingdom → Hero → War).

## Current Phase
**Phase 2 — Kingdom layer parity with Demacia Rising.** Hero and War layers come after Kingdom feels great.

Live sprint: [todo/current-sprint.md](todo/current-sprint.md)

## How We Work (read carefully — this is the working agreement)

- **Short bursts in phases.** Each step must produce something tangibly good — code + art + animation + game feel together. Not "code now, art later."
- **Iterate during the step.** Generate art, drop it in, look at it, refine. Don't move on until it actually looks/feels right.
- **Brainstorm before each step.** Lay out the thinking, weigh options, critique honestly. Then execute.
- **The whole team is two people:** Ion (direction, taste, vision) + Claude (execution across code/art/animation/audio).
- **Steam launch is the goal.** Treat every commit as if it ships.
- **MCP toolchain is always live:**
  - **Godot MCP** — Ion keeps the editor open; we drive it directly
  - **PixelLab MCP** — all pixel art + animations (Ion has subscription)
  - **Claude in Chrome MCP** — visual research, reference analysis, browsing the DR wiki, screenshotting
- **Sound/music** layer comes once Kingdom layer is visually solid.

## Tech Stack
| Layer | Tool |
|---|---|
| Engine | Godot 4.6.1 (headless capable) |
| Language | GDScript |
| Art | PixelLab MCP → `assets/sprites/`, `assets/tilesets/` |
| Research/Refs | Claude in Chrome MCP |
| Project mgmt | This file + `todo/` + `insights/` |

## The Three Layers
1. **Kingdom Layer** *(active)* — turn-based, multi-settlement, resources, research, build/train
2. **Hero Layer** *(later)* — roguelike dungeons, stamina combat
3. **War Layer** *(later)* — tactical battles with positioning

## Key Inspirations
- **Demacia Rising** (Riot, 2026) — direct reference for kingdom layer mechanics
- See [external-context/demacia-rising-reference.md](external-context/demacia-rising-reference.md)

## Where Things Live
- **Game project:** `game/` (Godot project root)
- **Design docs:** `docs/` *(create as we write them)*
- **Cross-session context:** `external-context/`
- **Learnings/patterns:** `insights/`
- **Active tasks:** `todo/current-sprint.md`
- **Backlog:** `todo/backlog.md`
- **GDD:** `Borderless_GDD_v2.docx` (source of truth for design intent)

## World Bible (LOCKED — read [docs/world-bible.md](docs/world-bible.md))

- **Kingdom:** Segetuza (seh-geh-TOO-zah) — from the real Dacian sacred capital Sarmizegetusa
- **Totem:** Wolf-Draco (wolf-head + serpent-windsock banner that howls)
- **Enemy:** Aetorian Imperium with aquila (eagle) banner — Roman-coded
- **Palette:** cream + Carpathian green + crimson + Coțofenești gold + wolf-iron
- **Biomes (3):** Sunfields, Cragspine, Wolfwood
- **Resources:** Grain, Timber, Stone, Iron, Gold, Valor, Coins
- **Art style:** pixel art via PixelLab MCP
- **Story:** drop Lux/Tianna frame, keep war-room/figurines-on-map device

## Demacia Rising Reference (FULL ANALYSIS DONE)

Complete visual + mechanical analysis in [docs/research/demacia-rising/](docs/research/demacia-rising/). 133 reference images saved locally + 12 analysis markdown files. Read [00-MASTER-BRIEF.md](docs/research/demacia-rising/00-MASTER-BRIEF.md) first.

## Open Questions / Decisions Needed
*(updated each session — kill items as they're resolved)*

- Capital settlement final name (currently "Ashwall" placeholder)
- Founder character name + role frame
- Final settlement list for thesis MVP (5-7 to start)
- Wolf-Draco logo design
- Flat-table vs node-graph for research panel

## Session Hand-offs
Each session should leave a short note in `external-context/session-log-YYYY-MM-DD.md` summarizing decisions made and next pickup point.
