# DR Artwork — Enemy Units

12 enemy sprites total. Split into two factions visually:

## Two Enemy Taxonomies

### Wild / Environmental Threats (7)
Natural earth-tone palettes (browns, grays, dirty greens, slate blues). Feral postures, monstrous silhouettes. These feel like *environmental hazards* you encounter exploring uncontrolled territory.

### Noxian Threats (4)
Red + black + dark steel palette. Organized humanoid silhouettes. These feel like *the rival faction* — civilized but evil.

This **wild-vs-civilized enemy taxonomy** is a great structural pattern to steal — it gives the world two flavors of antagonism with one color shift.

## Wild Enemies

### Drakehound — Melee — [Drakehound_DR_Sprite.png](images/Drakehound_DR_Sprite.png)
- Maroon-red quadruped reptilian beast, low-slung pouncing stance
- Spiny ridge along back, glowing red eyes
- Fast/lean silhouette = "ambush predator"

### Krug — Melee, takes reduced melee dmg — [Krug_DR_Sprite.png](images/Krug_DR_Sprite.png)
- Stone-armored creature, blue glow lines on the rocky shell (cracks of energy showing through)
- Hunched compact form, almost looks like a stone tortoise without legs
- Reads "armored elemental" — explains the melee-resistance gameplay

### Tribal Warrior — Melee, prioritizes ranged — [Tribal_Warrior_DR_Sprite.png](images/Tribal_Warrior_DR_Sprite.png)
- Humanoid, gray skin, horned tribal helm, war paint (cyan stripes)
- Dual axes, dynamic combat stance
- Reads "wild raider" — primitive tech, ferocious

### Troll — Ranged, axe-thrower — [Troll_DR_Sprite.png](images/Troll_DR_Sprite.png)
- Massive humanoid with curving white horns, blue skin, red mohawk-mane
- Holds enormous spiked club ready to throw
- Reads "the brute" — biggest wild humanoid

### Yeti — Ranged, boulder-thrower (AoE) — [Yeti_DR_Sprite.png](images/Yeti_DR_Sprite.png)
- Bipedal ape-like beast, white fur, dirty-brown boulder hoisted overhead
- Curved tusks, red eyes, wide aggressive stance
- Reads "mountain giant"

### Cloud Drake — Melee with instakill AoE wind breath — [Cloud_Drake_DR_Sprite.png](images/Cloud_Drake_DR_Sprite.png)
- Wide dragon-like creature, white/blue feathered/scaled body, gold-tipped wings
- Wing tatters and stone-armored shoulders, drooping pose mid-flight
- Reads "elite encounter / mini-boss"

### Basilisk — Melee, anti-Archer — [Basilisk_DR_Sprite.png](images/Basilisk_DR_Sprite.png)
- Green-and-gray spike-shelled lizard, frilled scaled head, crimson stripes
- Long club-tailed body, multiple sharp protrusions
- Reads "armored predator"

### Abyssal Remnant Yeti — Ranged AoE — [Abyssal_Remnant_Yeti_DR_Sprite.png](images/Abyssal_Remnant_Yeti_DR_Sprite.png)
- **Palette swap of regular Yeti.** Same silhouette but: blue-tinted fur, glowing TEAL crystal boulder, glowing red eyes, gold tusks
- Reads "corrupted endgame variant"

**Steal:** the palette-swap pattern is a cheap-but-effective endgame asset reuse strategy. Build it into our pipeline.

## Noxian Enemies

### Noxian Infantry — Melee, bonus vs Guards — [Noxian_Infantry_DR_Sprite.png](images/Noxian_Infantry_DR_Sprite.png)
- Helmeted soldier, dark steel armor + black robes + crimson tabard
- Holds a spear vertically, military "ready" pose
- Reads "the rank-and-file enemy soldier"

### Noxian Drakehound — Melee, dodges arrows — [Noxian_Drakehound_DR_Sprite.png](images/Noxian_Drakehound_DR_Sprite.png)
- **Palette swap of wild Drakehound.** Same body, but: dark gray-purple fur, glowing red eye visor/mask, snarling muzzle
- Reads "tamed enemy attack dog"

### Noxian Battlemage — Ranged AoE — [Noxian_Battlemage_DR_Sprite.png](images/Noxian_Battlemage_DR_Sprite.png)
- Female mage, red hair tied back, red sash + red cape billowing
- Mask/scarf covering lower face, casting gesture
- Dark brown leather under cape; dynamic mid-cast pose
- Reads "the spellcaster antagonist"

### Noxian Mauler — Melee tank — [Noxian_Mauler_DR_Sprite.png](images/Noxian_Mauler_DR_Sprite.png)
- Massive brute in faceless slab-armor, gray-blue plate with red undersuit visible
- Holds spiked mace one-handed, blocky shoulder pauldrons
- Reads "heavy infantry / boss-tier soldier"

## What to Steal for Borderless

1. **Wild + Civilized enemy taxonomies** — gives the kingdom layer two flavors of antagonism without doubling the art budget if we share base silhouettes
2. **Palette-swap variants for higher-tier enemies** — same sprite, different palette = endgame content tier
3. **Aggressive low-saturation silhouettes for wild creatures** — feel them as part of the environment
4. **Single-faction signature color for the civilized enemy** — DR uses crimson red, we should pick our own (maybe **rust-orange + bone-white** for a more unique signature)
5. **Silhouette diversity within enemies** — quadruped pouncer + armored brute + spellcaster + heavy tank + flyer = a complete rock-paper-scissors set

## Pixel Art Translation Notes

- **Same canvas conventions as playable units** (64×96 small / 96×128 large / 128×96 wide for quadrupeds)
- **Wild enemy palette:** muted earth tones + 1-2 saturated accent colors (red eyes, glowing cracks)
- **Civilized enemy palette:** 1 strong faction color (red for Noxus, ours TBD) + black/steel
- **Palette-swap variants:** keep the same sprite asset, just swap base colors via a shader or duplicate file
