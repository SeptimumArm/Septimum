# Sigil Stones v2: PixelLab blank standing stone + the Inked Heptagon element badges (24 px, pixel-snapped).
# lit = glowing badge, dark = carved badge; _lit_emit = emission texture (glyph full, rim faint).
import json, math
from PIL import Image
S = '/tmp/claude-0/symgen/png/'; O = '/tmp/claude-0/game/art/props/'
stone = Image.open('/tmp/claude-0/pl/sigil_blank_a.png').convert('RGBA')
ids = ['darkness','metal','fire','plasma','air','storm','light','water','bloom','earth','poison','blood']
N = 24; X0, Y0 = 14, 26
cx, cy, rin = N / 2, 33.5 / 64 * N, 23.5 / 64 * N
for e in ids:
    for state, var in (('lit', 'glow'), ('dark', 'carved')):
        b = Image.open(f'{S}{e}_{var}_{N}.png').convert('RGBA')
        im = stone.copy(); im.alpha_composite(b, (X0, Y0)); im.save(f'{O}sigil_stone_{e}_{state}.png')
        if state == 'lit':
            em = Image.new('RGBA', im.size, (0, 0, 0, 255)); bp = b.load()
            sp = im.load()
            for yy in range(im.height):          # a little self-light on the stone so it reads from any side
                for xx in range(im.width):
                    r0, g0, b0, a0 = sp[xx, yy]
                    if a0: em.putpixel((xx, yy), (int(r0 * 0.05), int(g0 * 0.05), int(b0 * 0.06), 255))
            for y in range(N):
                for x in range(N):
                    r, g, bb, a = bp[x, y]
                    if not a: continue
                    lum = (r + g + bb) / 765
                    inside = math.hypot(x + 0.5 - cx, y + 0.5 - cy) < rin - 0.6
                    k = (1.0 if lum > 0.3 else 0.0) if inside else 0.18
                    em.putpixel((X0 + x, Y0 + y), (int(r * k), int(g * k), int(bb * k), 255))
            em.save(f'{O}sigil_stone_{e}_lit_emit.png')
print('ok')
