# AI Game Dev Stack Research — 2026-03-12

## Our Stack: Claude Code (Opus) + PixelLab MCP + Godot 4.6.1

### Has This Been Done Before?

**No one has shipped a polished game using the full stack.** Each piece is individually proven, but we're among the first to combine all three for a complex game.

### Closest Projects

| Project | Stack | Outcome |
|---|---|---|
| **Tidewater Cove** (visual novel) | Claude Code + Godot headless | Shipped on itch.io. Claude built its own dev tools. Most successful documented case. |
| **RTS Clone** (datadeer) | Claude Code + Godot | Scrapped — developer "lost control over the code" |
| **Velocity** (sprint planning) | Cursor + Godot | Abandoned Godot for HTML/JS due to friction |
| **Christmas FPS** (Vibeforge) | Cursor + Godot | 60-70% prompt success rate, many rollbacks |
| **Spell Cascade** | Claude Code Teams (5 agents) | Browser game shipped, used parallel agent workflow |

### Key Patterns Observed
- Simple games (visual novels, match-3) succeed with AI coding
- Complexity wall hits around 15-20 components
- 60-70% prompt success rate with GDScript (less training data than Python/JS)
- Godot's text-based .tscn format is a major advantage for AI
- Godot's CLI/headless design uniquely suited for AI workflows
- Providing detailed GDD and architecture docs dramatically improves output
- AI-generated code has ~1.7x more major issues than human-written code

### PixelLab Quality Assessment

**Strengths:**
- Best AI pixel art tool available — 4/8 directional rotation is standout feature
- Pixel-perfect output with proper transparency (no "mixels")
- Animation generation works (walk, run, attack cycles)
- Style consistency via reference images
- 3,000+ indie devs, ~28K Discord community
- Jonathan Yu review: "the only tool that consistently generates high quality, style accurate, and usable pixel art game assets"

**Limitations:**
- No shipped game publicly credits PixelLab for art
- Small sprites (<16px) produce worse results — quality improves at 32x32+
- Need Aseprite/Pixelorama for touch-ups — it's a speed multiplier, not replacement
- No built-in editor
- Documentation outdated quickly due to rapid iteration
- Tileset/map quality less documented than character generation

### Demacia Rising Reference
- Turn-based city-builder metagame inside LoL client (Jan 2026)
- 2D illustrated sprites (not pixel art)
- Key patterns we're adopting: dual-currency tension, settlement specialization, scout-before-commit, unit counters, research-gated progression, advance warning on threats
- Full reference notes: external-context/demacia-rising-reference.md

### AI Art in Games — Industry Climate (2026)
- GDC 2026 survey: 52% of game devs say gen AI harms the industry
- 85% of gamers have below-neutral attitude toward gen AI in games
- Major game jams (Godot Wild Jam, GMTK) ban AI content
- High-profile backlash incidents (Clair Obscur, COD:BO7, Larian)
- For a thesis project: AI workflow is a novel research contribution regardless of outcome
- For commercial release: AI art disclosure is a live minefield

### Mitigation Strategy
1. Build incrementally — system by system, test in isolation
2. Plan for manual art touch-ups in Aseprite
3. Commit often — rollback when AI code goes sideways
4. Phased approach: Foundation → Kingdom → Hero → War → Events
5. Detailed GDD + CLAUDE.md provide the context AI needs
6. Use reference images consistently for PixelLab style coherence

### Key Reference
- YouTube: "AI Builds a Godot Game From Scratch | PixelLab MCP + Claude Code Workflow" by NikolaLink
- PixelLab review: jonathanyu.xyz/2025/12/31/pixellab-review
- Tidewater Cove writeup: thebrandonwu.substack.com
- PixelLab MCP GitHub: github.com/pixellab-code/pixellab-mcp
