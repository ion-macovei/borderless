# PixelLab Workflow Insights — 2026-03-12

## Billing (IMPORTANT — corrected)
- Subscription **includes 2,000 API generations/month** — used first
- USD balance ($-0.01) is a **fallback only** — kicks in after 2,000 monthly generations
- All test generations cost $0 — subscription covers everything
- No need to top up unless exceeding 2,000/month

## MCP Config
- Correct config: `.mcp.json` in project root (NOT in settings.json)
- Use `node` with direct path to `C:\Users\User\AppData\Roaming\npm\node_modules\pixellab-mcp\dist\index.js`
- `show_image: true` causes MCP encoding error — always use `show_image: false`, save to file and Read the file instead

## Size Rules
- `rotate` tool: MUST be power-of-2 — 16x16, 32x32, 64x64, or 128x128 only
- `generate_image_pixflux`: can do 48x48, etc. but rotate won't work on those
- **Use 64x64 as standard character size** — works with all tools
- `animate_with_text` saves as `filename_frame0.png`, `filename_frame1.png`, etc.

## Quality Observations
- 4 directional sprites: very consistent style/identity across rotations
- Animation walk cycle: view angle can drift (generated front-facing instead of top-down) — needs stronger view prompt or style reference
- Top-down view needs explicit prompting: "top-down low angle view" in description

## Workflow for Full Character
1. Generate base (south-facing) with pixflux at 64x64
2. Rotate to east, north, west (3 API calls, each ~$0)
3. Animate with text for each direction (walk, idle, attack)
4. Use Bitforge + style reference for subsequent characters to maintain consistency
5. Total cost for full 4-dir character with 3 animations: ~12 generations (~$0 from subscription)

## Style Reference Strategy
- Generate hero/main characters in the web app for quality
- Drop reference PNG in assets/references/
- Use Bitforge with that reference for all subsequent assets
- This maintains visual coherence across all generated art
