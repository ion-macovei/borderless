# Borderless — Full UI Specification

Based on full Demacia Rising analysis + Ion's screenshot review (2026-05-22). This is the master UI requirements doc — every element, visual, and logic.

---

## 1. MAP — Settlement markers (always visible on world map)

Per settlement, stacked vertically:

### 1a. Level pill (small hexagon, ABOVE the name pill)
- **Visual:** small hexagon shape, ~32×24 px
- **Color variants:**
  - Green border + cream interior = capital
  - Blue/purple border + cream interior = owned (non-capital)
  - Gold border + cream interior = neutral or special
- **Text:** "Lv. 1" / "Lv. 2" / "Lv. 3" in dark gothic font
- **Logic:** always shows current settlement level

### 1b. Settlement name pill banner (BELOW the level pill)
- **Visual:** wider rounded rectangle banner, ~120×32 px, cream/gold background with darker border
- **Edges:** pointed/notched ends (banner-style)
- **Text:** settlement name in bold dark serif (e.g., "ZEFFIRA")
- **Color variants:**
  - Cream/gold = owned (neutral state)
  - Red/dark = enemy-held
  - Tan/desaturated = unclaimed neutral
- **Logic:** click → opens settlement panel

### 1c. Unit count icon (small pill, BELOW the name pill)
- **Visual:** small pill with helmet/figure icon + number, ~40×20 px
- **Text:** "X" where X = number of units stationed
- **Logic:** only shows when settlement has units stationed

### 1d. Timer/hourglass pill (next to or near settlement when active)
- **Visual:** small pill, ~32×20 px, hourglass icon + number
- **Color variants:**
  - **Blue/purple hourglass** = friendly action timer (units arriving, construction)
  - **Red hourglass** = enemy threat incoming (turns until attack)
- **Text:** "X" (turns remaining)
- **Logic:** appears only when timer is active for that settlement

---

## 2. MAP — Movement & Threat visualization

### 2a. Dotted circle range indicator
- **Visual:** dotted blue circle around a settlement/unit, varying radius
- **Logic:** shows the move/attack range when selecting units

### 2b. Move arrow (curved arrow on map)
- **Visual:** thick painted curved arrow with painterly brush feel
- **Color variants:**
  - **Blue** = friendly movement path
  - **Red** = enemy threat path (raid wagon approaching)
- **Logic:** drawn from origin to destination during move planning or threat preview

---

## 3. HUD — Top resource bar (always visible)

- **Visual:** long horizontal cream/gold pill at top center or top-right, with darker border
- **Contents:** 7 resource entries: Coins, Food (X/Y format), Lumber, Stone, Metal, Gold, Valor
- **Each entry:** small icon + number, separated by thin vertical dividers
- **Hover:** tooltip showing per-turn production for that resource

---

## 4. HUD — Top-right objective panel

- **Visual:** cream/gold banner with diagonal bottom edge, decorative gold tip on bottom-edge
- **Contents:**
  - "Chapter X" or "OBJECTIVE" header (small text)
  - Objective body text (1-3 lines)
  - Optional ◆ bullet point
  - Refresh/cycle arrow icon top-right
- **Logic:** updates per chapter/objective

---

## 5. HUD — Bottom-right radial action menu

Central layout: big sun button in center, smaller satellite buttons around.

### 5a. Sun button (END TURN) — center
- **Visual:** large gold circle, ~80×80 px, embossed sun/star symbol on it, double-ring frame (outer + inner gold)
- **Below sun symbol:** small pill showing "X coins" cost (currently 10)
- **Logic:** click → advances turn

### 5b. Satellite buttons (around the sun, 4-6 positions)
Each is a smaller circle ~48×48 px with gold frame and icon:
- **Scroll icon** = World Events panel
- **Research icon** (book/wolf-draco symbol) = Research tree
- **Rewards icon** (chest) = Rewards panel
- **Undo icon** (curved back arrow) = Undo turn actions
- **Settings icon** (gear) = Settings menu

---

## 6. PANELS — Settlement Panel (slides in from left when clicking settlement)

### Layout (top to bottom):
- **Settlement name banner** (large cream/gold pill) with hexagon level pill notched onto top-left
- **Upgrade button** (small hammer/upward arrow icon) top-right of banner
- **Combat icon button** (crossed swords) top-far-right of banner
- **Biome tab** (small icon + label "CAPITAL" or "MOUNTAIN" or "HEARTLAND" etc.) with ? help icon

### Sections:
- **STRUCTURES** label divider
- **Grid of structure slots:** 6-8 slots in 2-column rows
  - **Filled slot:** small structure icon thumbnail + name "Barracks" + small "Lv.X" pill
  - **Empty slot:** dotted outline + "EMPTY" text
  - **Locked slot:** padlock icon (locked behind settlement level)
- Click slot → opens BUILD panel (if empty) or structure detail popup (if filled)

- **STATIONED UNITS** label divider
- **Grid of unit slots:** 8 slots in 2 rows of 4
  - **Filled:** character portrait
  - **Empty:** gray outline circle
  - **Locked:** padlock icon
- Click unit portrait → unit detail / move

### Bottom button:
- **MOVE button** (cream/gold pill button, full width)
- Opens move selection mode for stationed units

---

## 7. PANELS — Build Panel (opens when clicking empty structure slot)

### Layout:
- **List on left:** scrollable structure types available (Lumberyard, Farm, Quarry, etc.)
  - Filter: only show what's unlocked
  - Locked items shown grayed-out with padlock
- **Preview on right:** selected structure image + name + effect description
  - Example: "Lumberyard — 15 Lumber per turn"
- **BUILD button:** bottom with resource cost icons displayed (Silver Shields + Lumber + others)

---

## 8. PANELS — Structure Detail Popup (clicking filled structure)

- **Visual:** smaller floating tooltip-style card
- **Contents:**
  - Structure name + level pill ("Barracks Lv. 2")
  - Structure illustration
  - "Current Level" text
  - Effect description
  - Optional UPGRADE button at bottom with next-level cost preview

---

## 9. PANELS — Settlement Upgrade Popup

When clicking the upgrade button on settlement panel:
- Current vs Next level stat preview
- "Structure slots: X → Y"
- "Max Structure Lv: X → Y"
- **UPGRADE button** with resource cost icons + amounts
- CLOSE button

---

## 10. PANELS — Enemy Territory Panel

- **Header:** "ENEMY TERRITORY" with red flag/banner ornament
- **ENEMIES section:** card showing enemy type icon + count (e.g., "Drakehound 3")
- **STATIONED UNITS section:** unit slots showing player's units there (8 slots, padlock if locked)
- **MOVE button** (to send more units)
- **REWARDS section:** resource icons + amounts you'd get for winning
- **BATTLE button** (large, cream/gold, prominent)

---

## 11. PANELS — Move Dialog (bottom of screen when moving troops)

- **Visual:** wide horizontal floating panel at bottom center
- **Left:** portraits of selected units in a row (small character portraits)
- **Center:** settlement icon being targeted + name + "X turns to arrive"
- **Cycle arrows** ← → to switch between target settlements
- **Right:** CANCEL button + MOVE button (highlighted gold)
- Unit count "X/Y" shown small

---

## 12. PANELS — Event Screen (modal)

- **Visual:** large parchment/scroll-style overlay
- **Top:** painted illustration with ornate gold Art Nouveau frame (wide cinemascope)
- **Middle:** "Event Name" title + description body text (multiple lines)
- **Gold ornamental separator** (trident-style or similar)
- **Bottom:** 2-3 choice cards
  - Each card: bold choice title + smaller "I've got this!" or descriptor below
  - Clicking commits the choice

---

## 13. PANELS — Research Tree

- **Header tab:** "MILITARY" / "KINGDOM" / "CHAMPION" categories
- **Detail panel on left:** selected research item info
  - Large research icon
  - Name (e.g., "INCREASE PLATOON SIZE")
  - Description text
  - Status: UNLOCKED / LOCKED / AVAILABLE
  - CLOSE button bottom
- **Tree on right:** scrollable graph
  - Nodes = diamond-shaped research cards (icon-on-diamond)
  - Color codes:
    - **Blue/purple bg** = Kingdom upgrades
    - **Red bg** = Combat upgrades
    - **Gold bg** = Champion upgrades
  - Border:
    - **Cyan glow border** = unlocked
    - **Gold outline** = available
    - **Gray** = locked
  - **Lines connecting** = prerequisite chains
- **Columns:** organized by capital level (Zeffira Lv.1, Lv.2, Lv.3, etc.)

---

## 14. BATTLE UI (combat screen)

### Top bar
- **Battle progress bar** (red, indicates battle state)

### Per-unit UI
- **Health bar** above each unit (red fill, frame, current/max)
- **Champion mana bar** (blue fill, only for hero units)

### Top-right
- **Speed-up button** (forward arrow icon)

### Outcome (end of battle)
- **VICTORY banner** (large gold dramatic frame, animated entry)
- **DEFEAT banner** (dark/red frame)
- **Rewards display** (resources gained icons + amounts)
- **CONTINUE button**

### Background
- **Battle backdrop** (painted biome scene — Sunfields/Cragspine/Wolfwood)
- Units placed on a "stage" foreground area

---

## 15. SETTLEMENT GROUND PLOT (on world map)

- **Visual:** soft painted **tan/dirt cleared area** with grass border, on which buildings sit
- **Shape:** roughly rounded irregular blob, ~150-200px wide
- **2-3 variants** for natural variety
- **Logic:** programmatically placed under each settlement on the painted map

---

## 16. CURSOR

- **Visual:** custom **mailed gauntlet** in our colors (cream + bronze + blue accents) pointing forward
- Replaces default OS cursor

---

## 17. NOTIFICATION TOASTS

- **Visual:** small cream/gold pill with text, slides in from top-right
- **Variants by type:** info (cream), warning (yellow border), error (red border)
- **Auto-fades after 3 seconds**

---

## 18. ORNAMENTAL DECORATIONS (optional polish)

- **Wolf-Draco mascot/totem creature** (decorative, used at scene transitions)
- **Borderless logo** (gold + dark variants for title screen)

---

## ASSET PRIORITY for tonight (MVP)

### MUST have (game can't function without):
1. Settlement ground plot (the tan/dirt patch under buildings)
2. Settlement name pill banner (with state variants)
3. Level pill (hexagon)
4. Unit count pill (helmet + number)
5. Hourglass timer pill (blue + red variants)
6. Resource bar pill + 7 resource icons
7. Objective panel banner frame
8. Sun-button + radial menu icons (END TURN center + 4 satellite buttons)
9. Generic panel frame (reusable for Settlement / Build / Enemy / etc.)
10. Slot frames (structure slot + unit slot + padlock for locked)
11. Standard button style
12. Health bar (red fill + frame)
13. VICTORY / DEFEAT banner
14. 1 battle backdrop (Sunfields)

### Code-only (NO sprite needed):
- Move arrows (drawn via Line2D with painted texture optionally)
- Dotted range circles (drawn via Line2D dashed)
- Selection ring/glow (drawn programmatically)
- Floating damage numbers (Label + Tween)
- Camera shake (code)
- Drop shadows (CanvasItem)
- Tooltip background (StyleBoxFlat, no sprite)
- Color tints / fades (modulate + Tween)

### NICE-to-have (skip if time-pressed):
- Custom cursor
- Logo
- Wolf-Draco mascot
- Event screen frame (can use generic panel for MVP)
- Research tree icons (need ~10 minimum if research is in MVP)
