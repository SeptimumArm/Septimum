# Septimum: The Throne Room — Full Art and Scene Brief

**For:** the AI art tool (PixelLab or similar) and Claude Code. Read it together with `Septimum_Art_Brief.md` (style: HD-2D pixel art; file rules in its Part C).
**Written:** 30 November 2026, from the design docs (`Origin.md`, `Mechanics.md`, `Monsters.md`, `Dialogue_Vetus.md`).

> **Spoiler note:** this is the game's most important room and holds its biggest secrets. Keep this brief internal.

---

## 1. What the throne room is

The throne room is **The Primordial's realm**: the one place outside the world. Every living being visits it **once, at fifteen, in a dream**, and sees it again only at the very end. It is the **first thing the player sees** when the game starts and the **last place they fight**. It must be instantly recognizable, unforgettable and simple: a calm, beautiful room that the player slowly learns to fear.

**The story behind it.** The world believes The Primordial created everything. The truth: he is the son of **Eosyne**, the first creator, who gave away her warmth and light to make life. He **devoured his brothers and sisters** and took her throne. He can't truly create, so he lets each world grow fat on the hunger law, then erases it and starts again. The second throne, the one every fifteen-year-old sits in, has always been **a job offer:** he is looking for a successor as hungry as he is. The twelve stones around the room belong to the twelve **Ancients**, the guardians of the elements; their essence is what the player turns against him in the final fight.

**Mood in one line:** *a perfectly calm, beautiful, silent room in the middle of space, with something deeply wrong underneath the calm.*

---

## 2. Where it appears

The same room appears in five moments. Most of the art is shared; what changes is lighting, state and effects (section 6).

| # | Moment | When | What happens |
|---|---|---|---|
| 1 | **The dream (the opening)** | The first minute of every new game | Black screen, then the room fades in. The player is a **shapeless glow** sitting on the second throne. As they create their character, the glow takes shape, and The Primordial, sitting across, takes **the same shape at the same moment**. Then they choose their Anima and wake up |
| 2 | **Eosyne breaks in** | Third life only, at the third vision (day 21) | Mid-sentence, the room **cracks**, pearl-white light **pours in through the cracks**, he is cut off, and Eosyne speaks for the first time |
| 3 | **The day-49 summoning** | When the doom counter runs out | The room is **perfectly calm**. He says one line, then a three-turn "fight": the player can attack, every hit seems to land, but his HP bar never moves (shown as "???"). On turn 3 he channels **Pralaya**, its name shown in the ancient script, and the world ends |
| 4 | **The final fight** | Through the final door, with the Crown of Dawn | The real battle. As the player tears each element away from him, **the room breaks apart** piece by piece |
| 5 | **The return** (Primordial difficulty) | After his defeat, if the player finishes the remaining goals in time | The player walks back into the room: he is gone, the room is quiet, and the ending plays |

---

## 3. Layout

### The description from the design

- **A circular dais of pale stone floating in a starfield.** No walls, no ceiling, no floor beneath: only stars in every direction.
- **Two thrones face each other at the center,** on a raised step **2 blocks high**.
- **Rings of floating stepping stones** around the dais, at different heights (**1 to 4 blocks**). They are the battle grid's terrain.
- **Twelve Sigil Stones stand in a circle at the edge of the room,** one per Ancient, each in that Ancient's color and carved with its **personal symbol**.
- **Falling off the edge** is possible: a being that falls returns to the dais on its next turn, with fall damage.

### The proposed grid (to approve)

Not set in the design yet; this is a starting proposal that follows every rule above.

```
        Room: 21 × 21 blocks. Center (C) = the thrones.          N
                                                                 ↑
  . = void (fall)   o = stepping stone (height 1–4)
  d = dais (height 0)   T = throne step (height 2)   S = Sigil Stone

  . . . . . . . . . . S . . . . . . . . . .
  . . . . . . S . . o o o . . S . . . . . .
  . . . . . . . o o . . . o o . . . . . . .
  . . . S . o o . . . . . . . o o . S . . .
  . . . . o . . . d d d d d . . . o . . . .
  . . . o . . . d d d d d d d . . . o . . .
  . S o . . . d d d d d d d d d . . . o S .
  . . o . . d d d d d T d d d d d . . o . .
  . . o . . d d d d d T d d d d d . . o . .
  . . . . . d d d d d T d d d d d . . . . .
  S o o . . d d d d d C d d d d d . . o o S
  ...                (mirrored below)
```

- **Dais:** a circle about **11 blocks across** at height 0, pale smooth stone.
- **Throne step:** a narrow platform **1 × 5 blocks at height 2** running north to south through the center. **His throne** at the north end, **the second throne** at the south end, facing each other.
- **Stepping stones:** two rings. The **inner ring** (about 2 blocks out from the dais) at heights 1–2; the **outer ring** (about 4 blocks out) at heights 3–4. Gaps of void between them. Each ring is split into **12 arcs, one per element,** each arc lined up with that element's Sigil Stone. In the final fight, when an element is severed, **its two arcs crack and drift away** (section 6).
- **Sigil Stones:** on small floating pedestals at the very edge, at the 12 clock positions. Proposed order, clockwise from north: **Darkness (12, behind his throne), Metal, Fire, Plasma, Air, Storm, Light (6, behind the second throne), Water, Bloom, Earth, Poison, Blood.** Darkness stands behind him and Light behind the player on purpose.
- **Camera:** the normal battle camera (4 rotations and top-down). The thrones must read clearly from every angle.

---

## 4. Every object in the room

| Object | Look |
|---|---|
| **The dais** | Pale, almost white stone, smooth and worn, like marble that has been sat beside for countless ages. Very faint carved rings radiate from the center, in the ancient script, too worn to read. Clean edges that end in nothing |
| **The two thrones** | **Identical**, carved from the same pale stone, tall-backed, severe, simple; no gold, no gems. Over countless cycles, his throne has a very faint darker sheen where his hands rest. The second throne is spotless: no one has ever kept it |
| **The throne step** | The same pale stone, two blocks high, with shallow stairs at both ends |
| **Stepping stones** | Floating chunks of the same pale stone, rough on the bottom like broken-off rock, flat on top. Each arc has **thin veins in its element's color** (red for Fire, deep blue for Water and so on), barely visible until the fight |
| **The twelve Sigil Stones** | Standing stones (about 2 blocks tall) carved with glyphs, each glowing in its Ancient's color, with that Ancient's **personal symbol** at the center. In the final fight, a severed Ancient's stone **goes dark** |
| **The starfield** | Deep blue-black space with dense, soft stars and faint, slow nebula clouds in muted violets and blues. No planets, no suns. Very slow drift. **In the final fight, the stars dim one by one** |
| **The Primordial** | See section 5 |
| **The shapeless glow** | The player before creation: a soft, formless light the size of a person, sitting on the second throne, white with a slow shimmer, slowly taking shape |

**Element colors** for the veins and stones: Fire red, Water deep blue, Air emerald, Earth brown, Plasma yellow-gold, Metal orange, Blood violet, Poison lime, Storm cyan, Bloom pink, Light white-silver, Darkness black with red and purple edges.

**Personal symbols:** each Ancient's personal symbol is still to be drawn by Armando. Until then, use **the 12 element symbols** already made in Claude Design as placeholders.

---

## 5. The Primordial

- **He has no form of his own.** He always takes **the shape of whoever sits across from him**. When the player creates their character, he becomes that exact character: same race, same layers, same colors. In the final fight he is **a darker mirror of the player**.
- **The dark mirror look** (done mostly in the engine, from the player's own layered sprite): the same character, colors pulled toward cold, deep tones; the edges of the sprite carry a faint **starlight shimmer**, as if the room's starfield shows through him; eyes a calm, steady white. Never monstrous: perfectly composed and still.
- **He loses himself as he loses elements:** each element torn away in the final fight makes him **flicker** and **lose detail**: first a little dithering, then missing pixels and posterized colors, until near the end he is barely holding the player's shape.
- **His manner:** calm, bored, amused. He sits when he talks. He rarely moves.
- **His HP at the day-49 summoning shows "???",** and the bar never moves.

---

## 6. The room in each moment

| State | Lighting | What's different |
|---|---|---|
| **The dream** (opening) | Soft and cool. Most light comes from the starfield and the faint glow of the twelve stones. Gentle | Begins in black; the room fades in over a few seconds. The player is the shapeless glow. As choices are made, the glow and The Primordial change shape together, mirroring each other. Peaceful, almost kind |
| **Eosyne breaks in** | Pearl-white light floods in | Bright **cracks** split the dais and the sky; **pearl-white light pours through** them; he freezes mid-word; the starfield behind the cracks shows a warm white instead of black |
| **The day-49 summoning** | Exactly like the dream: calm, cool, perfect | **Nothing breaks.** Every stone keeps glowing. Hits land with sparks and sounds but leave no mark. On turn 3, **Pralaya:** he channels for one turn, its name appears in carved glyphs; on release, the stars go out one by one and the room dissolves into black |
| **The final fight, start** | As the dream, but sharper: more contrast, the element veins in the stepping stones now glowing | Full grid in play. All twelve stones lit |
| **Each Core Summoning** | A flash of the Ancient's color | The Ancient's **projection steps out of its Sigil Stone**, translucent and glowing in its color, casts its final at him, and fades. Then **its stone goes dark**, **its two arcs of stepping stones crack and drift away** into the void (anyone standing on them falls), **some stars dim**, and he flickers and loses detail |
| **The final fight, end** | Darker and emptier with each severed element | Fewer stones lit, fewer stepping stones, fewer stars, a barely-holding mirror. If all twelve are severed: one lit circle of dais, two thrones, a nearly black sky |
| **The return** (after his defeat) | Very soft; a faint warm dawn tone in the sky for the first time | The room is quiet and empty. His throne is empty. Only the dais and the thrones remain |

**One rule for the whole room:** at the start it's the most peaceful image in the game. Every time the room changes, it should feel like **the calm cracking**, never like a generic boss arena.

---

## 7. Asset list

All in the HD-2D pixel style. Sizes and naming follow `Septimum_Art_Brief.md`, Part C.

### Terrain and set pieces

| File | What | Notes |
|---|---|---|
| `throne_dais_top.png`, `throne_dais_side.png` | Dais block textures, 32 × 32, tileable | Pale stone; plus 3 top variants with faint carved rings |
| `throne_step_top.png`, `throne_step_side.png`, `throne_step_stairs.png` | The raised step | Same stone, slightly cleaner |
| `throne_seat_*.png` | The two thrones as sprites, 4 facings | Identical; his with the faint darker sheen. About 2 blocks tall |
| `stepping_stone_[element]_top.png`, `_side.png` | 12 variants | Pale stone with thin veins in each element's color; the underside rough |
| `stepping_stone_crack.png` | Animation, 8 frames | A stone cracking apart before it drifts away |
| `sigil_stone_[ancient]_lit.png`, `_dark.png` | 12 × 2 sprites, 4 facings | Each in its Ancient's color; placeholder element symbol |
| `throne_starfield_*.png` | 3 parallax layers (far stars, near stars, nebula) | Large and seamless; the engine dims stars in the fight |

### Characters and effects

| File | What | Notes |
|---|---|---|
| `shapeless_glow_idle.png` | The player before creation, 8 frames, loops | Soft white light the size of a person |
| `shapeless_glow_form.png` | 12 frames | The glow condensing into a body (the engine fades the chosen character in on top) |
| `primordial_flicker.png` | Overlay, 8 frames | Dithering and pixel-loss effect, used at 12 strengths as he loses elements |
| `ancient_projection_emerge.png` | 10 frames | A shape stepping out of a Sigil Stone in light; the engine tints it per Ancient and uses each Ancient's own sprite inside it |
| `eosyne_cracks.png` | Overlay, 12 frames | Bright pearl-white cracks spreading across the screen and the dais |
| `pralaya_channel.png`, `pralaya_release.png` | 8 and 16 frames | Channel: the room's light drawn toward him. Release: a slow wave that erases stars and stone to black |
| `pralaya_glyphs.png` | The word Pralaya in the ancient script | In the carved-glyph font |
| `hit_noeffect.png` | 6 frames | The day-49 hits: a spark that lands and leaves nothing |

The Primordial himself needs **no new sprite:** the engine uses the player's layered character with the dark-mirror treatment. The Ancients' projections reuse each Ancient's own sprite.

---

## 8. For Claude Code (engine work)

- **Dark mirror:** a shader on the player's character layers (cold color grade, starlight edge shimmer, white eyes) and a degradation shader (dither, pixel loss, posterize) whose strength rises with each severed element (0 to 12).
- **Room states:** stones lit or dark, arcs present or drifting away, star density, overall color grade per moment (section 6), all driven by data.
- **Falling off:** a being that falls into the void returns to the dais on its next turn, with fall damage (5% of max HP per block beyond its step height, up to 50%).
- **Day-49 rules:** HP shows "???", damage numbers appear but HP never changes; Pralaya on turn 3.
- **Core Summoning menu** and its order hint (the fourteen eggs): see `Monsters.md`, The Primordial.

---

## 9. Sound and music (for reference)

The throne room is one of the moments where **real strings and choir** join the chiptune-orchestral score. **Her song**, the seven-note melody, should be hidden somewhere in the room's music, slowed down, and **played in full, sung by a voice,** only in the true ending.

---

## 10. Still open (decide before final art)

- **The grid layout** in section 3 is a proposal: approve or adjust (size, ring heights, Sigil Stone order).
- **The Ancients' personal symbols:** to be drawn by Armando; element symbols stand in until then.
- **Whether The Primordial's seven visions** during the game also happen in this room (likely, as short dreams), or elsewhere.
- **Where his last farewell** (when the third life ends in Mortal or Ancient, before the Remnant) takes place: this room is the natural choice.
