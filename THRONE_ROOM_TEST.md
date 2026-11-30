# Throne Room look test (v3, 30 Nov 2026)

A small scene to judge the HD-2D look of the Throne Room: shading, lighting and the set pieces. It is not playable.

**Open:** in Godot 4.3 open `scenes/throne_room_test.tscn` and press **F6** (Run Current Scene). The battle is still the main scene.

| Key | What |
|---|---|
| Q / E, T, wheel | Turn, top-down, zoom (same rig as the battle) |
| D / F | Dream mood / final-fight mood (element veins glow) |
| X | Sever the next element: its stone goes dark, its two arcs drift away, stars dim |
| R | Reset |

**Where the numbers are:** `data/maps/throne_room.json` (layout from the brief's proposed grid, element colors, both moods' light, fog and glow values).

**v2 changes:** no more per-block cubes. The dais is one round slab with worn carved rings and a band of script, the stepping stones are 24 curved arcs (two per element), and every piece hangs on a rough rock that fades into the void. The stone is drawn by `shaders/throne_stone.gdshader` in world space, snapped to 32 px per block, so nothing repeats tile by tile. The battle grid will be an overlay.

**v3 changes:** the Sigil Stone runes glow much more (`rune_glow` and `rune_light_energy` per mood in the JSON), and the Human style anchor (option B, 4 facings) stands on the dais below the second throne, picking the facing from the camera.

**What is real art and what isn't:** PixelLab made the throne front, the standing stone and the shapeless glow. The 12 symbols on the Sigil Stones are the Inked Heptagon badges from the Elemental Symbols sheet in Claude Design (glowing when lit, carved when severed), and the element colors come from that sheet too. The throne back is a placeholder. The starfield is the shader `shaders/throne_starfield.gdshader`. The Primordial is shown as a dark, star-flecked mirror of the glow (a guess; the brief has him take the player's shape).

**Screenshots without a GPU:** `godot --path . --rendering-driver vulkan res://scenes/throne_room_test.tscn -- --shots=<folder>` saves seven views and quits.
