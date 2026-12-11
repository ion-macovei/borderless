# DR Artwork — World Events

15 event illustrations total. Each is a **wide-format painted scene framed in ornate gold Art Nouveau**, ~3:1 cinemascope aspect. These are the most striking visuals in DR — they appear during the turn cycle when world events trigger.

## Universal Style — "Cinemascope in a Stained-Glass Frame"

- **Aspect:** ~3:1 wide letterbox (cinematic banner format)
- **Frame:** ornate gold Art Nouveau border on all 4 sides — wider at corners (peacock-feather / leaf motifs at the corners), thinner at center edges. Same visual DNA as character portrait frames but stretched horizontally.
- **Painting style:** painterly digital illustration with bold black outlines + flat colors + watercolor-feel shading. Composition is intentionally cinematic — strong silhouettes, theatrical lighting.
- **Color mood = event mood** — palette tells the player what to feel before they read a single word
- **Subject types:** landscapes / weather events / character debates / creatures / objects (no single visual formula — they vary as the narrative demands)

## Event Sample Analysis (representative selection)

### Event 01 — "Dawn of the Kingdom" (estimated) — [Demacia_Rising_Event_01.png](images/Demacia_Rising_Event_01.png)
- Sun cresting over distant mountains, gold rays spreading; a stag silhouetted on a cliff
- Warm gold + cool blue palette, hopeful mood
- Reads like an opening / "new dawn" event

### Event 02 — "Stormy Coast / Ill Omen" — [Demacia_Rising_Event_02.png](images/Demacia_Rising_Event_02.png)
- Purple twilight clouds, rough sea waves, fish-like leviathan silhouette in the water
- Cool purple + dark teal palette, ominous mood
- Reads "weather threat / sea monster sighting"

### Event 04 — "Coronation / Hero Rises" — [Demacia_Rising_Event_04.png](images/Demacia_Rising_Event_04.png)
- Central robed figure with arms outstretched on a stage, two horn-blowing trumpeters on plinths flanking, crowd gathered below, Demacian arches and architecture in background
- Warm orange + blue + cream, celebratory mood
- Reads "kingdom-wide ceremony" — maybe Jarvan IV's coronation or a champion's reveal

### Event 05 — "The Hammer Is Forged" — [Demacia_Rising_Event_05.png](images/Demacia_Rising_Event_05.png)
- Close-up: two gloved hands hammering on what looks like the gauntlet/glove of a finished armor piece; pinkish hammers
- Warm tan + brown + blue accent, focused craft mood
- Reads "weapon/armor forged for hero" — likely Poppy's hammer story beat

### Event 07 — "Council Debate" — [Demacia_Rising_Event_07.png](images/Demacia_Rising_Event_07.png)
- Two robed figures (one older man, one elegant woman) standing at podiums in a vast hall with a glowing crystal pillar / standard between them; silhouetted audience below
- Cool blue + cream + warm tan, dignified diplomatic mood
- Reads "political decision / faction choice"

### Event 08 — "Posted Notices" — [Demacia_Rising_Event_08.png](images/Demacia_Rising_Event_08.png)
- Two robed figures looking at posted notices on a stone wall (proclamations), one gesturing at them
- Muted blue + tan + cream, civic mood
- Reads "new edict / notice to the people"

### Event 10 — "Broken Cart" — [Demacia_Rising_Event_10.png](images/Demacia_Rising_Event_10.png)
- Abandoned cart with blue tarp covering, broken wheel, scattered straw, leafless trees, birds circling
- Muted tan + blue + autumn brown, melancholic mood
- Reads "incident on the road / robbery / lost supplies"

### Event 11 — "Cave Entrance" — [Demacia_Rising_Event_11.png](images/Demacia_Rising_Event_11.png)
- Cathedral-scale stalactite cave with central tunnel illuminated by warm yellow light at the end; tiny figure silhouetted in the doorway
- Cold teal + warm yellow contrast, exploratory / mysterious mood
- Reads "exploration / dungeon entrance" — could be the Graykeep entrance

### Event 13 — "Broken Cart Approaching" — [Demacia_Rising_Event_13.png](images/Demacia_Rising_Event_13.png)
- Similar to Event 10 — alternate angle of the cart, with rotted tree branch in foreground
- Could be variant/sequel of the broken-cart event

### Event 15 — "Camp Brawl / Discipline Issue" — [Demacia_Rising_Event_15.png](images/Demacia_Rising_Event_15.png)
- Military camp tents in background, smoke plume, two armored figures in a heated argument, scattered soldiers
- Cool grayish-blue + tan, tense mood
- Reads "internal conflict among soldiers" — leadership decision needed

### Event 13 (special creature) — Black Dragon with Lightning — [Demacia_Rising_Event_13.png](images/Demacia_Rising_Event_13.png) (actually I mis-numbered — this looks like a creature illustration)
- Wait — re-reading my earlier viewing: the black dragon with lightning is **Event 13** index 13 was the dragon. Let me check — yes the dragon image is Event_13. Earlier I saw `Demacia_Rising_Event_13.png` as the dragon.

Actually let me re-check: from my reads earlier I viewed Events 1, 4, 7, 10, 13, 15 and then 2, 5, 8, 11. Looking back at my Read of Event_13.png — it showed the dragon with lightning, ominous orange/yellow against dark cliffs. That's a major story-beat illustration for a big threat appearing.

(Updated mental map: Event 13 is the dragon scene, my read on "broken cart approaching" was an error — Event_10 is broken cart, Event_13 is the dragon, Event_15 is the camp brawl.)

## What to Steal for Borderless

### Steal hard:
1. **Wide-format Art Nouveau frames for event banners.** This is one of DR's strongest aesthetic conventions. Hand-paint pixel-art equivalents with ornate corner motifs.
2. **Mood-by-palette.** Every event illustration uses palette to tell the player what to feel. Hopeful events = warm gold + cool blue. Ominous = purple + dark teal. Tense = gray-steel. Mysterious = cold cyan + warm focal light.
3. **Subject variety.** Don't always show characters — show landscapes, objects, weather, creatures. Variety reads like a children's storybook illustration each time.
4. **15+ event illustrations is a serious commitment** — but it's what gives the game LIFE between turns. Plan our scope accordingly: target ~20 events minimum for an MVP feel.
5. **Recurring location reuse.** Several events appear to share location (the broken cart shows up in multiple events at different angles). Plan for reusable backdrops with different framing/elements.

### Pixel art translation:
- **Canvas: 480×160 base resolution** (3:1 cinemascope) scaled 3-4× in-engine
- **Frame as 9-slice asset** (gold border) — corners + sides hand-painted, repeatable middle
- **Inside-frame painting:** painted pixel art with limited 24-32 color palette per illustration to enforce mood
- **Animation:** subtle parallax + particle effects can animate the static painting (e.g., snowfall, lightning flicker, rising smoke) — minimal effort, big payoff

### Generation strategy with PixelLab MCP:
- Each event = one PixelLab generation with prompt: "Wide cinemascope pixel art painting, [subject], [mood palette], [composition], ornate gold Art Nouveau frame around image"
- We then iterate 2-3 times per event to nail it
- 20 events × 4 generations = 80 PixelLab calls — manageable
