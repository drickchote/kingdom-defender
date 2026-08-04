# Debug art preview exporter
#
# Development-only EditorScript that dumps runtime/debug pixel generators to PNG
# for inspection outside the game. Does not affect gameplay or shipping assets.
#
# ## How to run (Godot 4.7)
#
# 1. Open the `kingdom-defender` project in the Godot editor.
# 2. In the FileSystem dock, open `debug/export_generated_art_preview.gd`.
# 3. With that script focused in the Script editor, choose **File → Run**
#    (or right-click the script in FileSystem → **Run**).
# 4. Check the Output panel for `Exported: res://debug/generated-art-preview/...`
#    lines and any errors.
# 5. Inspect PNGs under `debug/generated-art-preview/` in any image viewer.
#
# Do **not** press F5 / Play to run this — EditorScripts only run via **Run**.
#
# ## Output
#
# All files write only to:
#
#     res://debug/generated-art-preview/
#
# The exporter refuses paths outside that folder (including `game/assets/`).
# Re-running overwrites regenerable preview PNGs in that folder only.
#
# ## What is exported
#
# - Player: idle / walk / gather × down / up / side / left — frames + sheets
# - Trees: variants 01–03 × full / worn / sparse / near_bare, stump, shadow, highlight
# - Terrain: `terrain_atlas.png` (same pixels as the live GroundTileset atlas)
# - Effects: wood chip
# - UI: wood icon, joystick base/knob, interact button (+ pressed), axe glyph
#
# ## Preview sizes
#
# | Asset | Size |
# |-------|------|
# | Player frame | 32×40 |
# | Tree canopy / stump canvas | 48×48 |
# | Terrain atlas | 128×16 |
# | Wood chip | 8×8 |
# | HUD wood icon | 32×32 |
# | Joystick base / knob | 160×160 / 72×72 |
# | Interact button | 96×96 |
# | Axe glyph | 48×48 |
#
# ## Important
#
# - Generators under `debug/generators/` are quarantine/debug only.
# - They are **not** wired into player, tree, HUD, or touch-control scenes.
# - In-game visuals remain the current placeholders until file-based PNGs land.
# - Preview PNGs are gitignored; regenerate them anytime with this script.
