# PixelLab Asset Tracking

## API Info
- Subscription: Pro Tier 1
- API Key: configured in Claude Code MCP settings
- MCP Endpoint: `https://api.pixellab.ai/mcp`

## Existing Characters (pre-project experiments)
- 16 characters exist on account (from testing)
- Notable: `2488061a` — "A medieval knight" (56x56, 8 directions, 9 animations, low top-down view)

## Art Style Guidelines (to maintain consistency)
- Size: TBD (likely 32x32 or 48x48 for characters, 16x16 or 32x32 for tiles)
- View: low top-down (kingdom/war layers), TBD for hero/dungeon layer
- Palette: warm earth tones for settlements, cool blues/purples near Wall breaches
- Reference: modern pixel art games (Cult of the Lamb, Dead Cells, Kingdom Two Crowns)

## Generated Assets Log
<!-- Track all generated assets here with IDs for reuse -->

### Characters
| Date | ID | Description | Size | Directions | Animations |
|---|---|---|---|---|---|
| (pre-project) | 2488061a | Medieval knight | 56x56 | 8 | 9 |

### Tilesets
| Date | ID | Description | Tile Size | Type |
|---|---|---|---|---|

### Map Objects
| Date | ID | Description | Size |
|---|---|---|---|

## Tileset Chaining Plan
- Use `lower_base_tile_id` to chain terrain transitions
- Planned chains: ocean→coastal, coastal→heartland, heartland→forest, forest→mountain, mountain→borderland
