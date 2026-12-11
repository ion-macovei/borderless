# DR Artwork — Playable Structures

35 structure sprites total: 24 leveled tier sprites (L1-L5 progressions of resource producers) + 11 single/2-state special structures.

## ⭐ KEY DESIGN INSIGHT — 3-Tier Visual Storytelling

DR's structures don't just upgrade — they tell a **founding-to-glory** story:

- **L1 = Camp / Pile** — barely a building. Looks like a temporary work site. (Lumberyard L1 is literally tree stumps + axe + log pile, no structure yet.)
- **L3 = Workshop** — a proper functional building, blue-roofed Demacian style starts appearing.
- **L5 = Landmark** — twin-towered, dome-roofed, monumental. Looks like iconic kingdom architecture.

**This is the single most powerful steal from DR's art.** Players don't just see numbers go up — they watch their kingdom transform from refugee camp to grand civilization. Build this into Borderless.

## Universal Style Patterns

- **Perspective:** ~30° isometric "diorama" angle (3/4 view from above)
- **Rendering:** cel-shaded, bold outlines, flat fills + 1-2 shadow tones (same DNA as units)
- **Base tile:** every structure sits on a visible ground footprint (gray stone tile or dirt patch) — useful for tilemap math
- **Decorative props:** props around the building tell you what it does at a glance (logs, hay, crystals, dummies, swords)
- **Background:** transparent — composites over any biome tile
- **Demacian color signature:** **steel-blue rooftops + white stone walls + warm wood/gold accents**. This 3-color combo unifies the kingdom visually across all 35 structures.

## Resource Producers — Level Progression

### Lumberyard L1→L3→L5
- **[L1 (images/Lumberyard_DR_Sprite_01.png)]** — Two felled tree stumps, axe stuck in one, pile of fresh-cut logs bound with rope, two pine trees behind. **No actual building yet.** "Refugees figuring out where wood comes from."
- **[L3 (images/Lumberyard_DR_Sprite_03.png)]** — Proper sawhorse with blue-painted slat roof, organized log piles, a saw blade visible. Now a *workshop*.
- **[L5 (images/Lumberyard_DR_Sprite_05.png)]** — Two iconic Demacian silos with blue-dome roofs + cross emblems, organized log bundles all around, a wagon. *Industrial landmark.*

### Farm L1→L3→L5
- **[L1 (images/Farm_DR_Sprite_01.png)]** — Open dirt rows with green sprouts and a tiny watering can, simple wooden fence
- **[L3 (images/Farm_DR_Sprite_03.png)]** — Small wooden hut surrounded by golden wheat fields and white picket fence
- **[L5 (images/Farm_DR_Sprite_05.png)]** — Full barn complex with blue-domed silo, multiple grain storage sheds, surrounded by wheat — full agricultural estate

### Quarry L1→L5
- **[L1 (images/Quarry_DR_Sprite_01.png)]** — Pile of rough gray boulders with purple petricite crystals poking out, a basic mining cart, single pickaxe
- **[L5 (images/Quarry_DR_Sprite_05.png)]** — Full mining operation: tower with rope-lift crane, crates of cut white stone blocks, scaffolding, wooden steps into a mine entrance, even petricite crystals showing in the crates

### Forge L1→L5
- **[L1 (images/Forge_DR_Sprite_01.png)]** — Pile of black coal with orange ember glow in the center — minimal even by L1 standards
- **[L5 (images/Forge_DR_Sprite_05.png)]** — White-stone hexagonal smelter with TWO tall minaret-style chimneys, central dome with cross. The most *fortress-like* of the resource buildings.

### Barracks L1→L2 (max level is 2)
- **[L1 (images/Barracks_DR_Sprite_01.png)]** — A single blue army tent with a wooden training dummy beside it
- **[L2 (images/Barracks_DR_Sprite_02.png)]** — A proper round watchtower (wood + stone), plus the original tent + training dummy + campfire + scattered weapons. Becomes a real military post.

### Petricite Mill L1→L3
- **[L1 (images/Petricite_Mill_DR_Sprite_01.png)]** — A gray stone monolith with a Demacian sigil carved into it; small petricite slab at base. Looks "ancient/sacred."
- **[L3 (images/Petricite_Mill_DR_Sprite_03.png)]** — Wooden scaffolding with a rope-and-pulley winch, large carved petricite stones piled, ladder, mining tools — a working petricite processing facility

## Special / Single-Level Structures

### Quartermaster — [Quartermaster_DR_Sprite.png](images/Quartermaster_DR_Sprite.png)
A massive carved stone monolith / statue depicting an armored Demacian figure in profile — like a war memorial. Damage-boost effect = the monument inspires soldiers. *Reads "lawgiver / commander."*

### Watchtower — [Watchtower_DR_Sprite.png](images/Watchtower_DR_Sprite.png)
Tall narrow octagonal tower, wood construction with blue accents at the top crown, a single blue tent at base + campfire. *Reads "lonely outpost."*

### Militia Headquarters — [Militia_Headquarters_DR_Sprite.png](images/Militia_Headquarters_DR_Sprite.png)
A small camp: round wooden tent (officer's pavilion) + a tall white spear-shaped monument (heraldic central pole) + several scattered blue army tents around it. *Reads "rally point."*

### Shrine of the Veiled Lady — [Shrine_of_the_Veiled_Lady_DR_Sprite.png](images/Shrine_of_the_Veiled_Lady_DR_Sprite.png)
A solemn gray statue of Morgana with feathered wings extended, on a tiered stone plinth, with small gold flame torches placed around the wooden cross-base. *Reads "sacred altar."*

### Durand's Workshop — [Durands_Workshop_DR_Sprite.png](images/Durands_Workshop_DR_Sprite.png)
A massive **eagle sculpture in progress** — gold + green-gray scaffolded statue, wings extending, beak open, on a wooden support structure. Literally a workshop where they're carving the kingdom's symbol. *Reads "artisan's masterwork."*

### Marketplace — [Marketplace_DR_Sprite.png](images/Marketplace_DR_Sprite.png)
A small market plaza: tan-roofed circular pavilion (the merchant's hall) + a central white-stone heraldic statue on a star-shaped base + several blue-canopied market stalls in a row. *Reads "trade hub."*

### Academy — [Academy_DR_Sprite.png](images/Academy_DR_Sprite.png)
A scholar's library: a long white-stone wing with three blue arched windows + an attached octagonal tower with copper-brown roof. Quiet, dignified architecture. *Reads "place of learning."*

### Royal Armory — [Royal_Armory_DR_Sprite.png](images/Royal_Armory_DR_Sprite.png)
**A literal giant ceremonial sword stuck point-down into the ground**, with a knight's helm on a pedestal at the base + a heraldic shield + smaller blades arranged in formation. *Reads "ritual cache of arms."* The most icon-like of all the structures.

### Raptor Aviary — [Raptor_Aviary_DR_Sprite.png](images/Raptor_Aviary_DR_Sprite.png)
A tall white-stone perch tower with a massive blue/gray eagle (Valor-style) just landing on top, wings spread, with a water bowl at its base. *Reads "falconry / scout post."*

### Graykeep — [Graykeep_DR_Sprite.png](images/Graykeep_DR_Sprite.png)
A **twisted gray stone tower** entwined with what look like roots/vines (or dark tentacles), ominous compared to clean Demacian architecture. The blue-roofed dome at base looks corrupted. *Reads "cursed ruin."* Quite obviously different from the rest of the kingdom's clean style — a great visual marker for "this place is unusual."

## What to Steal for Borderless

### Big-picture stays:
1. **3-tier visual storytelling per resource producer** — L1 pile → L3 workshop → L5 landmark. Players see civilization rise.
2. **Kingdom architectural language** — pick a unifying 3-color combo for ALL kingdom structures (DR's blue-roof + white-stone + gold-wood). For Borderless I'd propose **teal roofs + cream stone + bronze accents** for distinctiveness.
3. **Decorative props as gameplay-readable iconography** — logs near Lumberyard, hay near Farm, crystals near Petricite Mill. Players see what a building does at a glance.
4. **Monumental special structures** as VISUAL events — a giant sword (Armory), a carved statue (Quartermaster), an in-progress eagle (Durand's). These should feel different from production buildings.
5. **Twisted/corrupted architecture variant** for endgame / cursed places (Graykeep) — same architectural DNA but warped.
6. **Eagle/raptor as the kingdom's totem creature** — appears as Valor (champion), Raptor Aviary, Durand's Workshop sculpture. We should pick our own kingdom totem and weave it through structures the same way.

### Pixel art translation:
- **Footprint size:** target 96×96 px tile for L1, growing to 128×128 or 160×160 for L5
- **Camera angle:** 30° isometric (standard 2:1 axonometric for pixel art tilemaps)
- **Palette:** 16-24 colors per sprite, with our kingdom 3-color base used in every structure
- **Animated extras** (flickering forge fire, smoke from chimney, weathervane spin, banner flutter, eagle wing twitch at Aviary) bring everything to life — must be planned from the start, not bolted on

## Asset Coverage Note
Wiki shows L1, L2, L3, L4, L5 sprites for Lumberyard/Farm/Quarry/Forge (5 each = 20 sprites for resource producers), plus the 2-level Barracks, 3-level Petricite Mill, and 10 single-level specials. We have 35 structure sprites total locally. Some structures (Marketplace, Academy, Watchtower) might also have level variants on the wiki that we missed — flag for re-check during synthesis pass.
