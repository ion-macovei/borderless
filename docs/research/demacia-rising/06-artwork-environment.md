# DR Artwork — Environment

16 environment files total: world map (1) + 3 generic biomes × 4 progression stages (12) + 3 unique landmark stages (Zeffira, Great City, High Silvermere).

## ⭐ KEY DESIGN INSIGHT — Biomes Are Battle Backdrops, AND They Evolve

These aren't just "decoration." They are the **battle backdrop you fight on** when combat happens at a settlement. And each biome has **4 progression stages** matching the settlement's growth — so when you fight a battle at a developed settlement, the backdrop reflects that.

This is *massive*. The same combat plays out very differently visually depending on where it happens and how far you've developed that location.

## World Map — [Demacia_Rising_Map.jpg](images/Demacia_Rising_Map.jpg)

The base map (no labels) is a painted top-down landscape:
- **Northern wall:** snow-capped mountains receding into atmospheric haze
- **Central:** green river-vein lowlands with two main rivers carving through grasslands and forests
- **Western edge:** seacoast with cloud cover (mist), cliffs, peninsula where Zeffira sits
- **Eastern edge:** more forested + rockier than west
- **Southern:** rolling green hills + scattered woodlands
- Hand-painted concept-art style; soft brush strokes; gold-rim sunlight from upper-left
- Clouds are decorative + functional — they hide "uncontrolled" areas of the map (fog of war)

## Three Biomes × 4 Stages

### Heartland (grassland / temperate)
- **Stage 1 ([Heartland_Town_DR_Stage_01.jpg](images/Heartland_Town_DR_Stage_01.jpg))** — Open meadow with a stone-and-dirt clearing, surrounded by pine trees on either side. Distant river + valley + mountain wall in background. A bright optimistic day, blue sky with painted clouds. Ruins of a stone wall visible at midground. This is your "default" battle stage when fighting at an undeveloped Heartland town.
- **Stage 4 ([Heartland_Town_DR_Stage_04.jpg](images/Heartland_Town_DR_Stage_04.jpg))** — Same background, but the LEFT side now has a fully built Demacian city wall + blue-domed buildings + cobblestone plaza extending into the battle area. The trees remain but a row of cypress flank the new architecture. Visible *progression* — the settlement matured.

### Border (foggy frontier / dark woods)
- **Stage 1 ([Border_Town_DR_Stage_01.jpg](images/Border_Town_DR_Stage_01.jpg))** — Mist-covered evergreen forest at dusk, distant misty peaks, dim teal/yellow palette. Loose stones, fallen logs, sparse light blue wildflowers. Ominous mood. Border towns feel like *the frontier*.
- **Stage 4 ([Border_Town_DR_Stage_04.jpg](images/Border_Town_DR_Stage_04.jpg))** — Same misty woods, but now a massive arched white-stone fortress wall + gates dominate the left side. The Demacian architecture cuts through the wilderness. Single defender silhouette visible at the gate.

### Mountain (rocky highlands)
- **Stage 1 ([Mountain_Town_DR_Stage_01.jpg](images/Mountain_Town_DR_Stage_01.jpg))** — Vast bowl of weathered stones and pebbles in a high-altitude valley. Snow-capped mountains tower in background, dark conifers flank. Small gold-yellow flowers dot the stones. Sky is bright but cool gray. Imposing scale.
- **Stage 4 ([Mountain_Town_DR_Stage_04.jpg](images/Mountain_Town_DR_Stage_04.jpg))** — Same valley but the left now has a tall multi-tier Demacian fortress with blue-domed towers carved into the mountainside.

## Unique Stages (Story / Capital Battles)

### Zeffira — [Zeffira_DR_Stage.jpg](images/Zeffira_DR_Stage.jpg)
- **Sunset coastal capital.** Golden hour: warm orange + cream + gold + sea blue
- Open stone-tile terrace overlooking the ocean with a peninsular city and aqueduct in mid-distance
- Iconic blue-domed Demacian towers cluster around a sea bay
- A tall robed-and-crowned statue stands on a plinth right side — heraldic ancestor figure
- This is **the founding capital** — every visual element says "this is home"

### The Great City of Demacia — [Great_City_DR_Stage.jpg](images/Great_City_DR_Stage.jpg)
- **Stormy gray-blue panorama.** Dramatic vs Zeffira's warmth — overcast sky, mist, rain mood
- Massive Demacian wall on left with carved figure statue, mountainous outcropping on right
- A central archway-bridge in the middle distance with another robed-statue silhouette
- Distant blue-domed towers in fog
- Reads "the new grand capital — colder, more imperial than Zeffira"
- This appears after Chapter 4 when Zeffira is replaced by The Great City

### High Silvermere — [High_Silvermere_DR_Stage.jpg](images/High_Silvermere_DR_Stage.jpg)
- **Petricite forest interior.** Massive pale-gray tree trunks (or stone columns? hard to tell — looks like the carved interior of an enormous root system)
- Forest floor with golden leaves and bones / petrified branches
- Cool palette, gray + dark green + warm yellow accents
- Reads "ancient, sacred, magic-suppressing place" — perfectly matches the lore hook about petricite
- This is the **starting point for the Graykeep's Quest** and the Abyssal Remnant Yeti event

## Universal Style — Painted Battle Backdrops

- **Aspect ratio:** widescreen ~16:9 (~960×540 base proportions)
- **Foreground:** large clear "stage" area where the units fight (rocks, stone tiles, dirt patch)
- **Mid-ground:** terrain features (walls, ruins, fences, trees)
- **Background:** atmospheric horizon (mountains, sea, mist)
- **Lighting:** carefully art-directed per stage to set mood (warm Zeffira, cool Border, gray Mountain, stormy Great City)
- **Style:** painterly digital illustration, fine line work + watercolor-feel shading. Looks hand-painted rather than rendered.
- **Atmosphere:** weather + light tell you what this PLACE feels like — not just what biome it is

## What to Steal for Borderless

### Steal hard:
1. **3 biomes × 4 stages = 12 battle backdrops** as the foundation. The progression-mirroring (built-up architecture appears at higher stages) is brilliant. Players see their kingdom literally appear in the battle backgrounds as they develop.
2. **Atmosphere-by-biome:** warm Heartland, ominous Border, imposing Mountain. Lock in our mood per biome before drawing.
3. **Unique stages for plot-important locations** (Zeffira, Great City, High Silvermere). Our capital + each major story location gets a one-off backdrop.
4. **Fog-of-war via decorative clouds** on the world map. This is a beautiful soft solution vs a hard cutoff.
5. **Robed-statue motif** appears across multiple backdrops — recurring iconography roots the kingdom's heritage. We should pick a similar recurring motif (a totemic statue, a banner, a tree?).

### Pixel art translation:
- **Backdrop canvas:** 480×270 or 640×360 base resolution, scaled up 3-4× in-engine. Wide cinematic format.
- **Painterly → painted-pixel-art:** look at Eastward, Wargroove, Stoneshard for examples of painted pixel-art battle stages
- **Each backdrop should still feel hand-made** — no copy-paste tiles in the stages; bespoke composition per biome stage
- **Layered parallax:** consider 3-layer parallax (foreground, mid, background) when scrolling the battle camera

### Quantity scope for thesis MVP:
- **3 biomes × 2 stages** (L1 and L4 only) for first pass = 6 backdrops + 1 unique (capital) = 7 paintings minimum
- Adding mid-tier (L2 + L3) is polish work for later passes
