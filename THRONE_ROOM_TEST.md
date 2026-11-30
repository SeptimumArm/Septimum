# Throne Room look test (v1, 30 Nov 2026)

A small scene to judge the HD-2D look of the Throne Room: shading, lighting and the set pieces. It is not playable.

**Open:** in Godot 4.3 open `scenes/throne_room_test.tscn` and press **F6** (Run Current Scene). The battle is still the main scene.

| Key | What |
|---|---|
| Q / E, T, wheel | Turn, top-down, zoom (same rig as the battle) |
| D / F | Dream mood / final-fight mood (element veins glow) |
| X | Sever the next element: its stone goes dark, its two arcs drift away, stars dim |
| R | Reset |

**Where the numbers are:** `data/maps/throne_room.json` (layout from the brief's proposed grid, element colors, both moods' light, fog and glow values).

**What is real art and what isn't:** PixelLab made the throne front, the Fire Sigil Stone, the Fire stepping-stone tiles, the dais top tile and the shapeless glow. The other element colors, the dark stones, the dais side, the step tiles and the throne back are recolors or derived placeholders. The starfield is the shader `shaders/throne_starfield.gdshader`. The Primordial is shown as a dark, star-flecked mirror of the glow (a guess; the brief has him take the player's shape).

**Screenshots without a GPU:** `godot --path . --rendering-driver vulkan res://scenes/throne_room_test.tscn -- --shots=<folder>` saves seven views and quits.
