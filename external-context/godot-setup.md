# Godot Setup

## Installation
- Version: **Godot 4.6.1-stable** (standard, not Mono/C#)
- Path: `D:/Godot Engine/Godot_v4.6.1-stable_win64.exe/Godot_v4.6.1-stable_win64.exe`
- Console version: `D:/Godot Engine/Godot_v4.6.1-stable_win64.exe/Godot_v4.6.1-stable_win64_console.exe`
- Also installed: Godot 4.3-stable, Godot 4.0.3-stable Mono (older, not used)

## CLI Usage
```bash
GODOT="D:/Godot Engine/Godot_v4.6.1-stable_win64.exe/Godot_v4.6.1-stable_win64_console.exe"
"$GODOT" --headless --import              # Import all assets
"$GODOT" --headless --export-release ...  # Build for platforms
"$GODOT" --path . --scene ...             # Run specific scenes
"$GODOT" --headless --check-only --script src/player.gd  # Validate scripts
```

## Notes
- Use console exe (`_console.exe`) for CLI operations — provides stdout output
- Not on system PATH — use full path or alias
- Project at: `D:/university/game-design/borderless/`
