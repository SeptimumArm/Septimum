# Rebuilds the "Inked Heptagon" element badges from the Claude Design symbol sheet as SVG files.
# Shapes, colours and layering are transcribed from that sheet (Elemental Symbols page).
import math, json, os

OUT_DIR = os.path.join(os.path.dirname(__file__), "svg")
os.makedirs(OUT_DIR, exist_ok=True)

def oklch(L, C, H, a=1.0):
    h = math.radians(H)
    l_, m_, s_ = (L + 0.3963377774 * C * math.cos(h) + 0.2158037573 * C * math.sin(h),
                  L - 0.1055613458 * C * math.cos(h) - 0.0638541728 * C * math.sin(h),
                  L - 0.0894841775 * C * math.cos(h) - 1.2914855480 * C * math.sin(h))
    l, m, s = l_ ** 3, m_ ** 3, s_ ** 3
    r = 4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s
    g = -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s
    b = -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s
    def enc(x):
        x = max(0.0, min(1.0, x))
        return 12.92 * x if x <= 0.0031308 else 1.055 * x ** (1 / 2.4) - 0.055
    rgb = tuple(round(enc(v) * 255) for v in (r, g, b))
    return "#%02x%02x%02x" % rgb if a >= 1 else "rgba(%d,%d,%d,%.2f)" % (rgb + (a,))

def P(a, r, cx=32, cy=32):
    return (cx + r * math.cos(math.radians(a)), cy + r * math.sin(math.radians(a)))
def arc(r, a0, a1, cx=32, cy=32):
    s, e = P(a0, r, cx, cy), P(a1, r, cx, cy)
    return f"M{s[0]:.2f} {s[1]:.2f} A{r} {r} 0 {1 if a1 - a0 > 180 else 0} 1 {e[0]:.2f} {e[1]:.2f}"
def ray(a, r0, r1, cx=32, cy=32):
    s, e = P(a, r0, cx, cy), P(a, r1, cx, cy)
    return f"M{s[0]:.2f} {s[1]:.2f} L{e[0]:.2f} {e[1]:.2f}"
def star(rot):
    pts = []
    for i in range(14):
        r = 10.5 if i % 2 else 25
        a = rot - math.pi / 2 + i * math.pi / 7
        pts.append(f"{32 + r * math.cos(a):.2f} {33 + r * math.sin(a):.2f}")
    return "M" + " L".join(pts) + " Z"
def hept(r, cx=32, cy=33.5):
    return " ".join(f"{cx + r * math.cos(-math.pi / 2 + i * 2 * math.pi / 7):.2f},{cy + r * math.sin(-math.pi / 2 + i * 2 * math.pi / 7):.2f}" for i in range(7))

SPEC = {
    "fire": {"p": ["M14 48 L32 14 L50 48", "M25 55 L39 55"], "d": [(32, 38, 4)]},
    "water": {"p": ["M12 26 A20 20 0 0 0 52 26", "M20 14 L44 14"], "d": [(32, 31, 4)]},
    "air": {"p": ["M50 32 A18 18 0 1 1 32 14", "M32 14 L55 14"], "d": [(32, 32, 4)]},
    "earth": {"p": ["M16 16 H48 V45 H16 Z", "M8 54 H56"], "d": [(32, 30.5, 4)]},
    "plasma": {"p": [arc(10, 0, 359.9, 32, 38), ray(-150, 15, 24, 32, 38), ray(-90, 15, 26, 32, 38), ray(-30, 15, 24, 32, 38)], "d": [(32, 38, 3.5)]},
    "metal": {"p": ["M32 8 L38 18 V38 H26 V18 Z", "M17 38 H47", "M32 38 V49"], "d": [(32, 55, 3.5)]},
    "blood": {"p": ["M32 8 C40 20 48 30 48 40 A16 16 0 0 1 16 40 C16 30 24 20 32 8 Z", "M23 42 A9 9 0 0 0 30 49"], "d": [(33, 36, 3.5)]},
    "poison": {"p": [arc(16, -60, 20), arc(16, 60, 140), arc(16, 180, 260)], "d": [(32, 32, 4), P(40, 21) + (2.6,), P(160, 21) + (2.6,), P(280, 21) + (2.6,)]},
    "storm": {"p": ["M12 24 A20 14 0 0 1 52 24", "M36 22 L25 38 H39 L28 56"], "d": []},
    "bloom": {"p": [arc(7.5, 0, 359.9, 32 + x, 32 + y) for x, y in ((0, -11), (11, 0), (0, 11), (-11, 0))], "d": [(32, 32, 3.5)]},
    "light": {"f": [star(0)], "holes": [(32, 33, 3.6)]},
    "darkness": {"p": [star(math.pi)], "rings": [(32, 33, 4)]},
}
EL = [  # id, group, c, mid, hi, extras
    ("fire", "main", (0.64, 0.22, 30), (0.78, 0.16, 40), (0.94, 0.07, 60), {}),
    ("water", "main", (0.55, 0.16, 258), (0.74, 0.12, 248), (0.93, 0.05, 240), {}),
    ("air", "main", (0.68, 0.17, 160), (0.84, 0.14, 160), (0.95, 0.07, 160), {}),
    ("earth", "main", (0.55, 0.09, 58), (0.74, 0.08, 68), (0.92, 0.04, 75), {}),
    ("plasma", "sub", (0.8, 0.16, 88), (0.88, 0.14, 92), (0.97, 0.06, 95), {}),
    ("metal", "sub", (0.7, 0.17, 55), (0.82, 0.13, 62), (0.95, 0.06, 70), {}),
    ("blood", "sub", (0.5, 0.19, 310), (0.68, 0.16, 310), (0.9, 0.07, 310), {}),
    ("poison", "sub", (0.8, 0.19, 128), (0.88, 0.16, 128), (0.96, 0.08, 128), {}),
    ("storm", "sub", (0.76, 0.13, 210), (0.86, 0.1, 210), (0.96, 0.04, 210), {}),
    ("bloom", "sub", (0.74, 0.14, 352), (0.85, 0.1, 352), (0.95, 0.04, 352), {}),
    ("light", "high", (0.86, 0.012, 250), (0.93, 0.01, 250), (0.99, 0.005, 250), {"gc": (0.9, 0.04, 240), "interior": (0.95, 0.006, 250)}),
    ("darkness", "high", (0.22, 0.01, 300), (0.34, 0.06, 300), (0.8, 0.12, 305), {"gc": (0.55, 0.22, 300), "interior": (0.13, 0.012, 300), "ink": (0.86, 0.01, 300)}),
]
OUT = oklch(0.16, 0.02, 40); STONE = oklch(0.8, 0.025, 75); GOLD = oklch(0.76, 0.12, 85)
DEFS = ('<defs><filter id="w" x="-10%" y="-10%" width="120%" height="120%"><feTurbulence type="fractalNoise" baseFrequency="0.16" numOctaves="2" seed="7"/>'
        '<feDisplacementMap in="SourceGraphic" scale="1.6"/></filter><filter id="b" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="2.2"/></filter></defs>')
WOB = 'filter="url(#w)"'

def glyph(spec, col, w, cut, extra="", pre=""):
    s = f'<g transform="{pre}translate(32 33.5) scale(0.58) translate(-32 -32)" {extra}><g fill="none" stroke="{col}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round">'
    for d in spec.get("p", []):
        s += f'<path d="{d}"/>'
    for x, y, r in spec.get("rings", []):
        s += f'<circle cx="{x}" cy="{y}" r="{r}" stroke-width="{w * 0.6}"/>'
    s += "</g>"
    for d in spec.get("f", []):
        s += f'<path d="{d}" fill="{col}" stroke="{col}" stroke-width="{w * 0.35}" stroke-linejoin="round"/>'
    for x, y, r in spec.get("d", []):
        s += f'<circle cx="{x:.2f}" cy="{y:.2f}" r="{r}" fill="{col}"/>'
    for x, y, r in spec.get("holes", []):
        s += f'<circle cx="{x}" cy="{y}" r="{r}" fill="{cut}"/>'
    return s + "</g>"

def badge(eid, grp, c, mid, hi, ex, v):
    sp, W = SPEC[eid], 7
    C, MID, HI = oklch(*c), oklch(*mid), oklch(*hi)
    if v == "carved":
        lo, dk = oklch(0.62, 0.012, 260), oklch(0.2, 0.012, 260)
        ring = lambda r, w, col, t: f'<polygon points="{hept(r)}" fill="none" stroke="{col}" stroke-width="{w}" {"transform=\"translate(0.8 0.8)\"" if t else ""} {WOB}/>'
        return (DEFS + ring(29.5, 2.6, lo, 1) + ring(29.5, 2.6, dk, 0) + ring(23.5, 1.2, lo, 1) + ring(23.5, 1.2, dk, 0)
                + glyph(sp, lo, W, oklch(0.42, 0.012, 260), WOB, "translate(0.8 0.8) ") + glyph(sp, dk, W, oklch(0.42, 0.012, 260), WOB))
    glow, dark = v == "glow", eid == "darkness"
    if glow:
        inner = oklch(0.1, 0.02, 300) if dark else oklch(0.22, 0.03, 60)
    else:
        inner = oklch(*ex["interior"]) if "interior" in ex else STONE
    s = (DEFS + f'<polygon points="{hept(30.5)}" fill="{MID if glow else C}" stroke="{OUT}" stroke-width="1.6" stroke-linejoin="round" {WOB}/>'
         + f'<polygon points="{hept(23.5)}" fill="{inner}" stroke="{OUT}" stroke-width="1.4" stroke-linejoin="round" {WOB}/>'
         + f'<polygon points="{hept(27)}" fill="none" stroke="{oklch(0.6, 0.02, 300, 0.6) if dark else oklch(0.16, 0.02, 40, 0.55)}" stroke-width="0.6" stroke-dasharray="1.2 1.6" {WOB}/>')
    if grp == "sub":
        s += f'<polygon points="{hept(21.6)}" fill="none" stroke="{GOLD}" stroke-width="1" {WOB}/>'
    if glow:
        gc = oklch(*ex["gc"]) if "gc" in ex else C
        s += glyph(sp, gc, W * 1.5, inner, 'filter="url(#b)"') + glyph(sp, MID, W, inner, WOB) + glyph(sp, HI, W * 0.4, inner)
    else:
        s += glyph(sp, oklch(*ex["ink"]) if "ink" in ex else OUT, W, inner, WOB)
    return s

colors = {}
for eid, grp, c, mid, hi, ex in EL:
    colors[eid] = {"c": oklch(*c), "mid": oklch(*mid), "hi": oklch(*hi), "glow": oklch(*ex["gc"]) if "gc" in ex else oklch(*c)}
    for v in ("color", "glow", "carved"):
        svg = f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64">{badge(eid, grp, c, mid, hi, ex, v)}</svg>'
        open(os.path.join(OUT_DIR, f"{eid}_{v}.svg"), "w").write(svg)
json.dump(colors, open(os.path.join(OUT_DIR, "colors.json"), "w"), indent=1)
print("wrote", len(os.listdir(OUT_DIR)))
