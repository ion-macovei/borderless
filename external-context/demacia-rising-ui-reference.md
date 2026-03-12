# Demacia Rising — UI & Visual Reference (from screenshots)

## Art Style
- 2.5D illustrated isometric world map — NOT pixel art, NOT flat 2D
- Warm parchment/medieval palette, gold UI accents
- Hand-painted painted look for world and settlements
- Character portraits in arched gold frames (like tarot/playing cards)
- Settlement buildings shown as isometric 3D illustrations on the map

---

## Screen Layout

### World Map (main view)
- Full-screen illustrated isometric map (rivers, forests, mountains, roads)
- Player territories: blue flag on settlement node
- Enemy territories: cave with fire icon, no flag
- Settlement labels: name tag below + "Lv.X" badge above
- Roads/paths visually connect settlements
- Fog of war on unexplored territory

### Resource Bar (TOP CENTER/RIGHT)
- Order: [Silver Shields] number | [Food icon] current/max | [Lumber icon] number | [Valor icon] number
- Example: 🛡5480 | 🍖1/3 | 🪵150 | ⚡5
- Always visible, horizontal strip

### Objective Panel (TOP RIGHT)
- Parchment-colored floating panel
- Chapter/Prologue title in bold
- Diamond bullet + objective text (e.g., "Move Units to enemy territory east of Zeffira.")
- Right arrow button to navigate

### Bottom Right Cluster
- Large circular sun/compass button = ADVANCE TURN (primary action)
- Turn cost shown near button (e.g., "10" with Silver Shield icon)
- Smaller circular button: scroll/quest icon
- Smaller circular button: chest/inventory icon
- Undo button (curved arrow)

---

## Settlement Panel (LEFT SIDE — opens on click)

### Header
- Settlement name in large caps (e.g., "ZEFFIRA" or "VASKASIA")
- Level badge at TOP CENTER of panel (e.g., "Lv.1")
- Top-right: dark square button with hammer+arrow icon (upgrade/build)

### Type Row
- Icon + type name (e.g., 🏛 CAPITAL, ✕ HEARTLAND) + ? help button
- Golden horizontal divider line below

### STRUCTURES Section
- Label "STRUCTURES"
- 2-column grid of building slots (typically 2–3 visible rows)
- Filled slot: building name + "Lv.X" + small building icon
- Empty slot: shows "EMPTY" in muted gray text
- Locked slot: padlock icon only
- Golden horizontal divider below structures

### UNITS Section (below structures)
- 2 rows × 4 columns of unit slots
- Filled: unit portrait (helm icon for guards, with checkmark when selected)
- Empty: blank slot
- Locked: padlock icon
- Tooltip on locked: "LOCKED UNIT SLOT — Unlock more unit slots in the Research panel."

### Bottom
- "MOVE" button (brown/tan, full width)

---

## Structure Build Menu (CENTER PANEL — opens from slot)

- Header: "STRUCTURES" in large bold
- LEFT column: list of buildable structures (e.g., Lumberyard, Farm)
  - Gold arrow indicator marks selected item
- RIGHT side: isometric illustration preview of selected structure
- Below preview: Structure name (bold) + description (e.g., "Farm — Increases Food by 1.")
- "BUILD" button (brown with hammer+arrow icon)
- Below button: resource costs shown as icons + numbers
  - Hourglass = turns to build
  - Resource icons (food, lumber, stone, etc.) + amounts

**Known costs:**
- Farm: 1 turn, 1 Food, 20 Lumber
- Guard (train): 1 turn, 1 Food, 50 Lumber
- New settlement (Vaskasia): 1 turn, 200 Silver Shields, 100 Lumber — Structure slots: 3, Max Structure Lv: 1

---

## Train Units Menu (same layout as structure menu)

- Same center panel format
- List shows available unit types
- Preview: character portrait in gold arch frame
- Unit name + type (e.g., "Guard — Melee") + description (e.g., "A group of spear-wielding guards, strong against small groups of enemies.")
- "TRAIN" button (with person/silhouette icon)
- Cost shown below

---

## Enemy Territory Panel (LEFT SIDE — red header)

- Header: "ENEMY TERRITORY" (red-tinted background)
- "ENEMIES" section: enemy unit portrait with count badge (e.g., Drakehound ×3)
  - Click portrait → popup card: character art + name + description (e.g., "Drakehound — Drakehounds are quick and hunt in packs.")
- "STATIONED UNITS" section: your units there
- "REWARDS" section: gold background, shows Valor + resource icons + amounts (e.g., ⚡5, 🪵50)
- "BATTLE" button (brown, with hammer+arrow icon)
- "MOVE" button

---

## Move/Deploy Panel (BOTTOM — opens on SEND TO)

- Bottom strip panel across lower screen
- Left: your unit portraits (selected ones shown)
- Center: target territory icon + navigation arrows (◀ ▶ to select destination)
- Center bottom: unit count (e.g., "🪖 1/3")
- Right: "X turns to arrive" text
- Buttons: "Cancel" (red) + "MOVE" (brown with boot/foot icon)
- On map: blue directional arrow drawn from source to destination

---

## Battle Screen

- Full landscape background (fields, rivers, mountains)
- "PREPARE FOR BATTLE!" banner centered at start
- Top: red health bars (enemy and player)
- Left side: your units (blue armor, spear-wielding guards)
- Right side: enemy units (red Drakehounds)
- Units auto-move toward each other and fight
- Top right: speed multiplier "1x" button
- Bottom center: single button (retreat/skip?)
- No player input during battle — watch only

---

## Open Land Panel (after clearing enemy territory)

- Header: "OPEN LAND" + "Lv.0" badge
- Left panel: territory type (HEARTLAND), unit slots, MOVE button
- Center popup: territory name + Lv.0 + settlement preview image
  - "Structure slots: 3" and "Max Structure Lv: 1"
  - BUILD button + costs (1 turn + 200 Silver Shields + 100 Lumber)

---

## Key UX Patterns
1. **Click settlement on map → left panel opens** (settlement management)
2. **Click empty building slot → center panel opens** (build menu)
3. **Click unit slot → center panel opens** (train menu)
4. **Click enemy territory → left panel with BATTLE button**
5. **All actions queue then resolve on turn advance** (press sun button)
6. **Turn costs 10 Silver Shields** (shown near sun button)
7. **Build/train takes 1 turn** (hourglass icon = 1)
8. **Movement takes 1+ turns** depending on distance
9. **Objective panel always visible** top-right with current goal
