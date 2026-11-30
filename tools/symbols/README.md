# Element symbols for the Sigil Stones

`make_svgs.py` rebuilds the 12 Inked Heptagon badges from the Elemental Symbols sheet in Claude Design
(color, glow and carved versions) as SVG in `svg/`. `raster.js` (Node + Playwright) turns them into PNGs,
pixel-snapped at 20, 24 and 32 px. `build_sigil_stones.py` puts the 24 px badges on the PixelLab standing
stone to make `art/props/sigil_stone_*_{lit,dark}.png` and the `_lit_emit` emission textures.
Paths inside the scripts point at the working folders used when they were made; adjust before rerunning.
