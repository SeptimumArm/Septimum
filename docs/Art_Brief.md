# Septimum: The Primordial Element — Art and Animation Brief

**For:** the AI art and animation tool (PixelLab, Scenario, Ludo or similar), and anyone helping Armando make the game's visuals.
**Written:** 29 November 2026, from the game's design documents.
**What's inside:** Part A is the world: its story, themes, places and people, so every image belongs to the same idea. Part B is the art direction. Part C is the exact list of files Claude Code needs to build the game in Godot 4.

> **Spoiler note:** this brief contains the game's full secret story. That's on purpose: the art has to foreshadow it. Never put any of it in public-facing text.

---

# Part A — The world

## A1. The game in one paragraph

Septimum is a tactical RPG for Steam. Battles take place on grids of 3D blocks with real height, water and walls; every character and creature is a 2D pixel sprite standing in that 3D world. The player is a fifteen-year-old who has just chosen their **Anima**, the object or body part that holds all of a being's power, in a world where the only way to grow stronger is to **take the life-force of others**. Every kill makes the player's Anima **glow** brighter, and the whole world reacts to that light: merchants raise prices, guards keep watch, monsters hunt the brightest. The game asks one question over and over: **will you take, or will you give?**

## A2. The story (the truth behind the world)

**What everyone believes.** A being called **The Primordial** created everything. Every living creature meets him once, at fifteen, in a dream: a calm, circular room floating in a starfield, with **two thrones facing each other**. He sits in one, wearing the visitor's own shape like a mirror. The other throne is for the child, who chooses their Anima there. Then they wake up.

**The hunger law.** Power comes from **Essence**, the vital energy inside every Anima. When one being kills another, it can absorb the victim's Essence. That's how everyone grows: hunters, soldiers, merchants who pay for kills in the Arena. The more Essence a being has absorbed, the brighter its Anima glows, from nothing at all to "like a small sun." In most of the world this is simply business.

**The truth.** The world is not the first. It's one of countless **cycles**. The real first creator was **Eosyne**, the mother of all, whose name the world has forgotten. She made life by giving away her own warmth and light until she was weak. One of her firstborn saw that weakness, **devoured his brothers and sisters**, took her throne, and became The Primordial the world knows. But he could never steal her seventh element, **Creation**, so nothing he makes lasts. He has to keep feeding: he lets each world fatten itself on the hunger law, then **erases it and starts a new one**, over and over. The game's clock is literally counting down to his next meal.

**What she left behind.** Eosyne's essence survives in scattered pieces:
- **Tears of Dawn:** drops of pure, pearl-white liquid with a faint glow, found all over the world. They are her tears, wept as she faded. Drinking 77 of them reawakens her **Crown of Dawn**, the key to the final door.
- **The ancient script:** writing on old stones and walls that most people can only half read. It's made of pieces of her, hidden from her son.
- **The Ancients:** twelve guardians of the elements, each hidden in a Chamber. Some still remember her; when they give themselves to the player willingly, each one recalls a single letter of her forgotten name.
- **Viridan's song:** a seven-note melody from before the world, hummed by a tiny canary.

**Two ways to grow.** Taking (killing and absorbing) is easy, fast and rewarded on screen. Giving is harder: **Nodi** (the Knot) is the one act the hunger law never removed: a being gives its entire self, Essence and memories, to another, and lives on only inside them. The game is built so that taking pulls at the player constantly, and giving is the quieter, harder road to the true ending.

**The secret council.** **The Second Throne:** twelve mortals, one of each race, who reached the truth on their own and now hide among ordinary people, glow covered, hoarding Essence, each hoping to take the throne for themselves.

**The ending.** The player gathers the Ancients' Cores and 77 Tears, crosses a still lake on a path of pure light to a door on a small islet, and enters the throne room to face The Primordial, who fights in the player's own shape: a **darker mirror** that flickers and loses detail as each element is torn away from him.

## A3. Themes and mood

| Theme | How it should look |
|---|---|
| **Hunger against giving** | Light is the visual currency. Power glows; the brightest characters are beautiful and frightening at once. Giving should look warm and soft; taking, cold and sharp |
| **Beauty with decay underneath** | Rich, lovely places with a hint that something is wrong: ruins of older worlds under the ice, a lake too still, birds that sing a little less as the end approaches |
| **The number seven** | Seven Anima glow levels, seven materials, seven-note song, 7 × 7 inventory, 77 Tears. Use sevens in patterns, carvings and motifs where it's natural |
| **Mirrors and thrones** | Two facing thrones, reflections, doubles: the final boss wears the player's face |
| **Monsters are real threats** | Familiar folklore creatures (skeletons, goblins, wraiths) are dangerous here, not comic. Designs should be striking, not cute, except the few gentle ones |

Tone: **wonder first, dread underneath.** Closer to a dark fairy tale than grimdark. Warm towns, eerie wilds, sacred and terrible Ancients.

## A4. The elements and their colors

Twelve elements: four main ones, six born from pairs of them, and two higher ones that are earned, never born. **Every element has a signature color**, used for Anima glows, Artis effects, Cores, Crests and UI.

| Element | Made from | Color | Feel |
|---|---|---|---|
| Fire | — | **Red** | Passion, courage |
| Water | — | **Deep blue** | Depth, honesty |
| Air | — | **Emerald green** | Freedom, memory |
| Earth | — | **Brown** | Endurance, age |
| Plasma | Fire + Air | **Yellow-gold** | Brilliance, display |
| Metal | Fire + Earth | **Orange** (molten) | Honor, oaths |
| Blood | Fire + Water | **Violet** | Life and predation |
| Poison | Air + Earth | **Lime green** | Slow ruin (dangerous but never deadly on its own) |
| Storm | Air + Water | **Cyan** | Chaos, joy |
| Bloom | Earth + Water | **Pink** | Growth, nurture |
| Light | Earned | **White-silver** | Truth, mercy |
| Darkness | Earned | **Black** with red and purple edges | The void, sorrow |

The 12 element symbols are already designed (in Claude Design); match their style.

## A5. Recurring visual motifs

| Motif | Look |
|---|---|
| **Anima glow** | Seven levels: 1 none, 2 a faint shimmer, 3 a soft glow, 4 bright, 5 radiant, 6 blazing, 7 like a small sun. The glow takes the color of the being's element(s) and lights the scene around them. **This is the game's signature image:** a dark field at night lit only by the glow of the people standing in it |
| **Tears of Dawn** | Pearl-white drops, faintly glowing, the purest thing in the world |
| **Hidden Tears** | Ordinary objects (a pebble, a dewdrop, a bead of glass) that flash a tiny colorless star-glint for one second every twenty |
| **Sigil Stones** | Standing stones carved with glyphs; bright silver glow when unused, a faint dimmed silver once used |
| **The ancient script** | Carved glyphs, each the length of a word; unreadable words appear as these glyphs |
| **The throne room** | A circular pale-stone dais floating in a starfield, no walls or ceiling; two thrones facing each other; rings of floating stepping stones; twelve Sigil Stones around the edge, one per Ancient in its color |
| **Ancient Cores** | Shaped like a Tear of Dawn, in the Ancient's color |
| **Silhouettes** | Ancients the player hasn't met appear only as black silhouettes |
| **World decay** | As the clock runs down: slower rivers, fewer birds, duller color. In the last life, trees die and water dries |
| **The Remnant** | The world after the end: the same places with faded color, a faint shimmer at the edges of things, translucent echo-people |

## A6. The regions

Eleven regions around a central mainland. **The first Early Access release uses four: Vetus, Ignifer, Altmontaro and Vadum** (marked ★). Design those first; the others follow.

**★ Vetus — the mainland, the crossroads of the world.** Every race lives here. Pragmatic, ambitious and cosmopolitan: the hunger law is just business. Farmland, old roads, forests, mines and battlefields.
- **Aurelia**, the capital ("the golden"), the biggest city in the world, built in **rings around a central market**, each district shaped by its people: the **Forge Ward** (Dwarves and Agni: foundries and glassworks), the **Stone Gardens** (Omoj and Quercus: masons, slow and old), **the Spires** (Ventus and Kaze: wind towers and couriers), **the Canals** (Undine, Nymphey, Bufos: docks), the **Iron Quarter** (Orcs: mercenaries and fighting pits), the **High Houses** (Human merchant families), the **Envoy's Grove** (Elves). The Mint, the Smiths' Guild, and **the Arena**, where killing for Essence is a paid show.
- **Hearthfield**, a farming village of barley fields with little offering-houses for field spirits at the edges; **Deepdelve**, a mining town; **Gallowcross**, a crossroads town by old battlefields.
- Palette: warm golds and greens in the country, rich and busy color in Aurelia.

**★ Ignifer — the volcanic island.** The highest peak in the world, a volcano in the middle of the sea, green and full of life at its base. Fiery, competitive and loud people who settle disputes by contests that are **never to the death**. **Emberhold**, the loud harbor capital; **Blackglass**, obsidian quarries and glassworks; **Smokecrown**, a lookout high in the smoke. Palette: black glass, red-orange lava light, vivid green at the base.

**★ Altmontaro — the highlands.** Immense mountain chains, icy at the top, forested at the base. Hardy clans where **a guest is sacred**. Valley clans by lakes, slope clans by hot springs and forges, peak clans of Ventus and Kaze in eyries and wind towers. **Hollowcrest**, the capital carved into a cliff, with rope bridges and lifts; **Kelpie's Rest**, a lake village; **Steamvale**, a hot-spring town; **Highroost**, a Ventus eyrie. **The Hushwood**, a dense forest at the mountains' feet where a tiny bird's hum can be heard. Palette: cold blues and whites above, deep greens below, warm lantern light in the clan halls.

**★ Vadum — the bottom of the sea.** A great Undine city on the ocean floor. Formal, proud and unable to stand a lie; oaths are sworn over still water. **Coralis**, the capital of coral spires and kelp gardens in the light-filled shallows, with an air dome for surface visitors; **Breakwater**, the dock town on the surface; **Kelpwood**, kelp farms; **Lastlight**, the outpost at the edge of the dark trench, beside an altar and a ring of water that never moves. Palette: luminous teals and blues fading to black in the deep, pearl and coral accents.

**Aelth — the sacred forest** hidden inside Vetus. A massive forest with its own plants and animals, abundant water, forbidden to outsiders. Its people swear never to take Essence from a thinking being; everyone born there carries **tribal marks** and lighter features. At its heart: **the Heartwood**, the oldest tree in the world, and **the Dawnmere**, a mirror-still lake with an unreachable islet: the final door.

**Nefas — the forbidden continent.** Wasteland, desert and erosion under **never-ending dark clouds**, with barely any water above ground. Water is power: offering a drink is the highest honor. Underground rivers, a blood cult at a fountain, desert ruins.

**Tempestus — the storm archipelago.** Jagged islands under lightning that never stops. The capital, **Galehaven**, is hundreds of ships lashed into one floating city. **Copperspire**, a town under lightning rods.

**Thule — the frozen north.** Ice sheets over the **buried ruins of older worlds** that locals think were lost empires. Grim, quiet people. **Rimehold**, a town inside a ruined fortress, built around **the Last Lamp**, the great lamp that must never go out.

**Decayas — the poisoned marsh.** Fog, rot and toxic swamps. Stilt villages lit by lanterns in the fog; everyone came here to escape something. **Stillwater**, the capital and black market.

**Vernalia — the blooming valley.** Endless flowers and giant plants, everything overgrown. Ancient tree-folk who stopped walking and grew in place, with villages built around them. Festivals for every bloom.

**Etheria — the sky realm.** Floating islands above the clouds, joined by rope bridges and wind-chime paths. Serene, silent pilgrims seeking "the light that never fades": a beam of light falling from nowhere.

## A7. The peoples

Twelve playable races, each born with one main element. Design them as **twelve clearly different silhouettes** first, then detail.

| Race | Element | Look |
|---|---|---|
| **Humans** | Fire | Ordinary people of every shade; the most common race |
| **Elves** | Air | Tall and light; from Aelth, with its tribal marks |
| **Dwarves** | Earth | Short, stocky, built for heavy armor and mines |
| **Orcs** | Fire | Big and strong; honorable raiders and mercenaries |
| **Undine** | Water | An underwater people, rulers of Vadum; formal, proud |
| **Omoj** | Earth | **Living stone giants** (2 × 2 blocks), slow and old; fists as weapons; can't wear armor (their stone body is their armor) |
| **Ventus** | Air | **Bird humanoids:** feathered on top, arms that are wings; they glide but can't truly fly |
| **Agni** | Fire | **Humanoid fire elementals:** bodies of living flame |
| **Kaze** | Air | **Humanoid air elementals:** bodies of moving wind |
| **Quercus** | Earth | **Tree-folk** (2 × 2 blocks), slow and ancient; must be an original design, not like any famous film tree-people |
| **Nymphey** | Water | **Humanoid water elementals:** bodies of living water |
| **Bufos** | Water | **Frog humanoids:** bulky, froggy eyes, bullfrog warts; boatwrights and fishers |

The elemental races (Agni, Kaze, Nymphey) and the giants (Omoj, Quercus) wear no armor: their bodies evolve through **seven levels** (Raw, Hardened, Tempered, Fortified, Awakened, Ancient-born, Primordial), shown by richer material and glow on the same body.

## A8. The Ancients (all twelve)

Sacred, enormous presences: each should feel like meeting a god.

| Ancient | Element | Form |
|---|---|---|
| **Seirei** | Fire | A human-sized red star with a heart-shaped core pulsing inside; the air ripples around her and the ground turns to glass where she rests |
| **Viridan** | Air | A canary no bigger than a hand. His feathers look ordinary at night and shine emerald by day or when he uses his power; the air hums around him |
| **Lympha** | Water | A living sphere of water, from raindrop to house size, with a hard, brilliant, cold blue core at its center; anyone looking in sees themselves distorted |
| **Primolith** | Earth | The first-born Omoj: a gargantuan golem of darkstone veined with minerals, so big he looks like part of the mountain; his brown core glows in his chest only when he speaks |
| **Helion** | Plasma | A small floating sun, white-gold, with plasma arcs lashing around it like solar flares |
| **Adamar** | Metal | A towering faceless knight of living metal; a molten orange heart glows through a crack in his breastplate |
| **Vitalis** | Blood | A tall, slender figure of flowing crimson liquid, always slightly in motion like a heartbeat; a beating violet heart |
| **Miasma** | Poison | A drifting, ever-shifting cloud of green-violet fog where faces and shapes surface and dissolve; a lime core shows when the fog thins |
| **Procella** | Storm | A great serpent of black storm clouds coiling through the sky, lightning crackling along its scales; a cyan eye of lightning in its head |
| **Anthea** | Bloom | A giant flowering tree in the shape of a woman; her hair is a canopy of blossoms that change color with her mood; a seed of soft pink light in her chest |
| **Veraxium** | Light | A sentient mirror in a frame of the purest silver, always glowing; looking into it, you see yourself as you could become |
| **Inanis** | Darkness | An empty suit of armor twice a human's size, black so deep that light doesn't reflect on it, with red and purple on the edge of every piece; his core glows dark inside the chest. Nothing was ever inside |

The first Early Access release includes the first six (Seirei to Adamar); the rest come in updates.

**Other major bosses** (full sheets in `Monsters.md`):
- **14 dragons,** one per element plus two super-bosses: Pyrrhax (Fire), Thalassor (Water), Zephyrion (Air), Gravorn (Earth), Solvyrn (Plasma), Ferrogast (Metal), Sanguis (Blood), Venoriel (Poison), Fulgrath (Storm), Verdessa (Bloom), Lumaris (Light), Umbrathal (Darkness), **Eclipsar** (Light and Darkness, two faces) and **Omnivyrn**, the First Wyrm (every element, coiled in the Heartwood's roots). Gargantuan (5 × 5); Omnivyrn is 7 × 7.
- **The Second Throne:** twelve mortal bosses, one of each race, ordinary-looking people whose covered glow bursts out when they fight (each one's cover and look: `NPCs.md`).
- **Lord Casimir Morvaine:** an aristocratic vampire lord who has hosted Aurelia's high society for three hundred years; pure Darkness, untouched by sunlight.
- **The Primordial:** see A9.

## A9. The Primordial

He has no fixed form: he **takes the shape of whoever is in front of him**. At the end, he is a darker, flickering mirror of the player's own character. His room is described above (A5). His voice is calm, bored and amused; his look should be just as quiet: never monstrous, always perfectly composed.

---

# Part B — Art direction

## B1. The style: HD-2D pixel art

**Decided 29 November 2026.** Pixel-art sprites standing in a 3D world of blocks, with **modern lighting**: bloom, glow, depth of field, soft shadows, volumetric fog and particles. The same family as *Octopath Traveler* and *Triangle Strategy*, but with a look of our own.

**Why:** it's the most striking style that can stay consistent with AI tools, it suits the tactics camera, and the Anima glow becomes a real light in the scene.

**Who does what:**
- **The art tool makes:** pixel sprites, pixel textures for blocks, props, effects sprites, icons and portraits.
- **Claude Code makes in Godot:** the lighting, bloom, depth of field, fog, shadows, glows and color grading. So **don't bake heavy lighting or glow into the sprites;** keep them evenly lit with a soft top-left light, and let the engine add the drama.

## B2. How to stand out from other HD-2D games

The style is crowded. Septimum's identity comes from three things:
1. **Glow as the light source.** Nights, caves, the deep sea and dungeons are dark, and the scene is lit by the Animas of the people in it, in their element colors. Bright players literally light up the battlefield.
2. **A palette per region** (see A6), so every region feels like a different world.
3. **The pearl-white of Eosyne** (Tears, Sigil Stones, the Crown) as the one pure color, used rarely and always on things that matter.

## B3. Pixel rules

| Rule | Value |
|---|---|
| Character height | About **48–56 pixels tall** in a 64 × 64 frame for Standard races; giants (2 × 2) in 128 × 128 |
| Resolution | Drawn at native size, displayed at whole-number scales (2×, 3×), nearest-neighbor filtering, never blurred |
| Outline | A dark, colored outline (not pure black) on characters and creatures; none on terrain |
| Palette | One master palette (about 64 colors) plus a small accent set per region |
| Shading | 2–3 tones per color, soft light from the top left |
| Optional | **Normal maps** for sprites (some tools generate them) let the engine light sprites from the glows; nice to have, not required |
| Never | Anti-aliased soft edges, gradients baked in, mixed pixel sizes in one image |

---

# Part C — What Claude Code needs (the file list)

> **Scope:** this list covers the **whole game**, so the art can be planned as one world. **Start with the prototype** (the Slice rows and C10's first batch) and build outward phase by phase.

## C1. Before generating anything

| Step | What |
|---|---|
| **Style bible** | 10–20 approved reference images: one character, one creature, one terrain tile, one prop, one UI panel, in the final HD-2D style |
| **Palette** | The master palette file (`palette.png`) and the four Early Access regional accent sets |
| **Tool** | Pick one tool and stay with it (PixelLab is the natural fit for pixel art) |

## C2. Technical rules (every asset)

| Rule | Value |
|---|---|
| Format | **PNG**, transparent background, sRGB |
| Sprite sizes | Standard creature: **64 × 64** frame. Small: 48 × 48. Large (2 × 2 blocks): 128 × 128. Huge (3 × 3): 192 × 192. Colossal to Primordial (4 × 4 to 7 × 7): 256 × 256 or 384 × 384 |
| Pivot | **Feet at the bottom center** of every frame, on the same pixel row in every frame of a sheet |
| Facings | **4 diagonal facings** for the rotating camera: **front-left, front-right, back-left, back-right**. If the tool only makes 2, give front-right and back-right; the game mirrors them |
| Sprite sheets | One PNG per animation and facing; frames left to right in one row; all frames the same size |
| Frame rate | 8–12 frames per second |
| Naming | `race_or_creature_animation_facing.png`, lowercase with underscores. Example: `mossling_walk_front_left.png` |
| Folders | `art/characters/`, `art/creatures/`, `art/terrain/`, `art/props/`, `art/vfx/`, `art/ui/`, `art/portraits/` |
| Manifest | One `art/manifest.csv` listing every file: `file, type, name, animation, facing, frames, frame_width, frame_height, fps`. Claude Code reads it to import everything automatically |

**IP safety:** nothing may copy or closely resemble an existing game, film, anime or brand character. Every design is original. Steam requires disclosing AI-made art on the store page.

## C3. Characters: the 12 playable races

### Layered characters (full customization)

**Decided 29 November 2026:** players build their character's look from **layers** at character creation, like a paper doll. Every character is assembled in the game from separate sprite sheets drawn on top of each other.

| Layer (bottom to top) | What it holds | Options per race (target) |
|---|---|---|
| 1. Body | The race's base body, all animations | 2 builds (for example slim and broad) |
| 2. Face | Eyes, brows, mouth, marks (Aelth tribal marks go here) | 6 |
| 3. Hair or head feature | Hair; feathers and crests for Ventus; flame shapes for Agni, wind shapes for Kaze, water shapes for Nymphey; stone or bark features for Omoj and Quercus; Bufos head shapes | 8 |
| 4. Outfit | Clothes worn under armor (starting looks) | 6 |
| 5. Armor | One set per armor slot shape, shown by material tint (the 7 materials) | Shared shapes, tinted |
| 6. Weapon | The 15 weapon shapes, tinted by material | Shared, tinted |
| 7. Accessory | Small extras: scarves, earrings, eyepatches, charms | 6 |

**Rules that make layers work:**
- **Every layer is drawn in every frame of every animation, in all 4 facings,** on the same canvas size and pivot as the body, so the layers line up exactly. This is the hard part: check alignment on the walk and attack animations before making the rest.
- **Colors are swapped by the game:** draw skin, hair, feather, flame, outfit and armor in **grayscale ramps (4–5 shades)** and the game recolors them from palettes. Players then pick any color without new art.
- **Naming:** `race_layer_option_animation_facing.png`. Example: `ventus_hair_03_walk_front_left.png`.
- **Races without armor** (Agni, Kaze, Nymphey, Omoj, Quercus) skip the armor layer: their body shows the **7 natural-armor evolution levels** (Raw to Primordial) as body variants.
- **Honest scale:** about 30 layer options per race × 12 races, each in every animation and facing. Build one race fully first (Humans), check that every layer lines up in game, then do the rest.

| Race | Element | Size | Look (from the design) |
|---|---|---|---|
| Humans | Fire | Standard | Ordinary people; the all-rounders |
| Elves | Air | Standard | Tall, light; archers and casters |
| Dwarves | Earth | Standard (short) | Stocky, heavy armor |
| Orcs | Fire | Standard | Big, heavy weapons |
| Undine | Water | Standard | Aquatic people, at home underwater |
| Omoj | Earth | **Large (2 × 2)** | Living stone giants; fists as weapons |
| Ventus | Air | Standard | **Bird humanoids:** feathered on top, arms are wings; they glide |
| Agni | Fire | Standard | Humanoid fire elementals |
| Kaze | Air | Standard | Humanoid air elementals |
| Quercus | Earth | **Large (2 × 2)** | Original walking tree-folk (no Groot or Ent look-alikes) |
| Nymphey | Water | Standard | Humanoid water elementals |
| Bufos | Water | Standard (bulky) | Frog humanoids, froggy eyes, bullfrog warts |

**Animations per race** (each in 4 facings):

| Animation | Frames | Notes |
|---|---|---|
| Idle | 4 | Loops |
| Walk | 6 | Loops |
| Attack (melee) | 6 | One swing |
| Attack (ranged) | 6 | Draw and shoot (races that use bows) |
| Cast (Artis) | 6 | Raise hands, release |
| Hit | 2 | Flinch |
| Death | 6 | Ends lying still |
| Glide | 4 | **Ventus only**, loops |
| Swim | 4 | Loops; shown in deep water |

**Weapons** are drawn on the sprite as one simple shape per type (15 types: dagger, short sword, shortbow, club, hand axe, longsword, spear, mace, longbow, quarterstaff, greatsword, battle axe, warhammer, halberd, composite longbow). Materials (Wood, Iron, Steel, Titanium, Elemental Crystal, Ancient Crystal, Primordial) are shown by **color tint**, not new art.

**Anima glow:** every character can glow at 7 levels, from none to "like a small sun," in their element's color. Deliver one soft glow sprite per size that the game tints and scales; no per-race glow art.

---

## C4. Creatures

### Build order

Everything is listed so the whole world can be designed with one vision, but **build in phases** and finish each before the next:

| Phase | What | Creatures |
|---|---|---|
| **Slice** (now) | The prototype's one fight | Mossling and Mossling Sprout |
| **Vetus** | Milestone 2, the first full region | 44 |
| **EA** | The rest of the first Early Access release (Ignifer, Altmontaro, Vadum) | 39 |
| **Later** | Updates (Aelth, Nefas, Tempestus, Thule, Decayas, Vernalia, Etheria, the open sea) | 54 |

Creature animations: **idle, walk (or fly or swim), attack, hit, death**, in 4 facings. Flyers use a flying idle instead of walk. Bosses and Tier 6–7 creatures also need one **special** animation (a breath, a roar, a cast). Creatures with two versions (Cadejo, Will-o'-the-wisp, Amphisbaena) need both.

### Every creature in the game

| Build phase | Creature | Tier | Size | Regions | Flies |
|---|---|---|---|---|---|
| Slice | Mossling (and the Mossling Sprout, a smaller, younger version) | 1 | Small | Aelth, Vernalia, Vetus (Hearthfield's farmland: the tutorial fights) | — |
| Vetus | Goblin | 1 | Small | Vetus (everywhere), Nefas (scavenging the wastes) | — |
| Vetus | Kobold | 1 | Small | Vetus (mines), Altmontaro (mines) | — |
| Vetus | Snapperling | 1 | Small | Vadum (shallows), Vetus (rivers) | — |
| Vetus | Ahuizotl | 2 | Small | Aelth (springs), Vetus (lakes), Vadum (shallows) | — |
| Vetus | Alux | 2 | Small | Vetus (fields and caves) | — |
| Vetus | Boggart | 2 | Small | Vetus (homes), Decayas | — |
| Vetus | Cockatrice | 2 | Small | Vetus (farmland), Altmontaro | Yes |
| Vetus | Gnome | 2 | Small | Vetus, Aelth | — |
| Vetus | Hippogriff | 2 | Standard | Altmontaro, Vetus (high plains) | Yes |
| Vetus | Hobgoblin | 2 | Standard | Vetus | — |
| Vetus | Kappa | 2 | Small | Vetus (rivers), Aelth | — |
| Vetus | Bakeneko | 3 | Small | Vetus (towns at night) | — |
| Vetus | Bonnacon | 3 | Large | Vetus (plains), Nefas | — |
| Vetus | Cadejo (two versions: White Cadejo, Black Cadejo) | 3 | Standard | Vetus (roads), Nefas | — |
| Vetus | Centaur | 3 | Large | Vetus (plains), Altmontaro | — |
| Vetus | Gargoyle | 3 | Standard | Vetus (cathedrals and ruins) | Yes |
| Vetus | Hellhound | 3 | Standard | Vetus (old roads, churchyards), Ignifer | — |
| Vetus | Kelpie | 3 | Large | Altmontaro (lakes), Vetus (lakes) | — |
| Vetus | Lindworm | 3 | Colossal | Vetus (old forests), Aelth | — |
| Vetus | Ogre | 3 | Large | Vetus | — |
| Vetus | Redcap | 3 | Small | Vetus (ruined towers) | — |
| Vetus | Revenant | 3 | Standard | Vetus, Nefas | — |
| Vetus | Tlahuelpuchi | 3 | Standard | Vetus (villages), Nefas | — |
| Vetus | Yūrei | 3 | Standard | Vetus (old wells), Vadum's shores | Yes |
| Vetus | Dirgewraith | 4 | Standard | Thule, Vetus (battlefields) | — |
| Vetus | Dullahan | 4 | Large | Vetus, Altmontaro (old roads) | — |
| Vetus | Jorōgumo | 4 | Large | Aelth, Vetus (caves) | — |
| Vetus | Minotaur | 4 | Large | Vetus (ruins and labyrinths) | — |
| Vetus | Nightgrazer | 4 | Large | Vetus (near inns), Thule | — |
| Vetus | Qilin | 4 | Large | Etheria, Vetus (sacred groves) | — |
| Vetus | Werewolf | 4 | Standard | Vetus, Altmontaro | — |
| Vetus | Banshee | 5 | Standard | Aelth, Vetus (old battlefields) | Yes |
| Vetus | Bellguard | 5 | Large | Vetus (cathedrals) | — |
| Vetus | Duskwing | 5 | Large | Vetus (villages), Nefas | Yes |
| Vetus | Golem | 5 | Huge | Vetus (ruins) | — |
| Vetus | Grimcharger | 5 | Large | Vetus (old battlefields) | — |
| Vetus | Kilnborn | 5 | Huge | Ignifer, Vetus (forges) | — |
| Vetus | Mazebull | 5 | Huge | Vetus (ruins) | — |
| Vetus | Stratorok | 6 | Gargantuan | The Stone Root (Vetus) | — |
| Vetus | Anvilgaunt | 7 | Huge | The Forsworn Forge (Vetus) | — |
| Vetus | Baku (non-hostile) | 7 | Large | Vetus (inns), Aelth | — |
| Vetus | Behemoth (boss) | 7 | Primordial | Vernalia, Vetus (great plains) | — |
| Vetus | Ferrogast the Forged (Metal) | 7 | Gargantuan | Vetus (beneath the dwarven forges) | Yes |
| Vetus | Gravorn the Mountain Heart (Earth) | 7 | Gargantuan | Vetus (deep mountains) | — |
| EA | Cinderbug | 1 | Small | Ignifer | Yes |
| EA | Ashmaw | 2 | Standard | Ignifer | — |
| EA | Harpy | 2 | Standard | Tempestus, Altmontaro (cliffs) | Yes |
| EA | Imp | 2 | Small | Ignifer, Nefas | Yes |
| EA | Salamander | 2 | Small | Ignifer | — |
| EA | Amphisbaena (two versions: Steam Amphisbaena, Twilight Amphisbaena) | 3 | Large | Ignifer's shores, Vadum | — |
| EA | Draugr | 3 | Large | Thule, Altmontaro (barrows) | — |
| EA | Griffin | 3 | Large | Altmontaro, Etheria | Yes |
| EA | Siren | 3 | Standard | Vadum (shores), Tempestus | — |
| EA | Sylph | 3 | Small | Altmontaro, Etheria | Yes |
| EA | Wyvern | 3 | Large | Altmontaro, Tempestus | Yes |
| EA | Galecrow | 4 | Standard | Altmontaro | Yes |
| EA | Kitsune | 4 | Standard | Altmontaro (forests) | — |
| EA | Nue | 4 | Large | Altmontaro (night forests) | Yes |
| EA | Pyretrice | 4 | Standard | Ignifer | — |
| EA | Reefjaw | 4 | Large | Vadum (the reefs) | — |
| EA | Tengu | 4 | Standard | Altmontaro | Yes |
| EA | Troll | 4 | Large | Altmontaro, Thule | — |
| EA | Cyclops | 5 | Huge | Ignifer | — |
| EA | Hinokitsu | 5 | Standard | Ignifer, Altmontaro | — |
| EA | Oni | 5 | Large | Ignifer, Altmontaro | — |
| EA | Pearlwraith | 5 | Standard | Vadum (the deep) | Yes |
| EA | Phoenix | 5 | Large | Ignifer, Etheria | Yes |
| EA | Rimegaze | 5 | Standard | Altmontaro (peaks), Thule | — |
| EA | Stormgriff | 5 | Large | Tempestus, Altmontaro | Yes |
| EA | Yuki-onna | 5 | Standard | Altmontaro (peaks), Thule | Yes |
| EA | Chimera (boss) | 6 | Huge | Ignifer | — |
| EA | Deephydra | 6 | Colossal | Vadum (the deep); guardian of the Drowned Stair (Lympha's Key of Origin) | — |
| EA | Kanabo Brute | 6 | Huge | Ignifer, Altmontaro; guardian of the Cinder Vaults (Seirei's Key of Origin) | — |
| EA | Kraken (boss) | 6 | Gargantuan | Vadum (the deep) | — |
| EA | Ventaurus | 6 | Huge | The Galeback Caves (Altmontaro) | Yes |
| EA | Coronalisk | 7 | Huge | The Sunward Stair (Ignifer) | Yes |
| EA | Eclipsar the Two-Faced (Light and Darkness, super-boss) | 7 | Gargantuan | Etheria and Thule (it moves between them); fought on Altmontaro's highest peak at twilight | Yes |
| EA | Leviathan (boss) | 7 | Primordial | Vadum (open sea) | — |
| EA | Pyrecrab | 7 | Ancestral | The open sea (the undersea vents near Ignifer) | Yes |
| EA | Pyrrhax the Unquenched (Fire) | 7 | Gargantuan | Ignifer | — |
| EA | Solvyrn the Dawnbreaker (Plasma) | 7 | Gargantuan | Ignifer (above the volcano's rim) | Yes |
| EA | Thalassor the Drowned King (Water) | 7 | Gargantuan | Vadum (the open sea above the trench) | — |
| EA | Zephyrion the Endless Sky (Air) | 7 | Gargantuan | Altmontaro peaks, Etheria | Yes |
| Later | Bogtick | 1 | Small | Decayas | — |
| Later | Gleamling | 1 | Small | Etheria | Yes |
| Later | Gloomling | 1 | Small | Thule | — |
| Later | Sparkgull | 1 | Small | Tempestus | Yes |
| Later | Frostgloom | 2 | Standard | Thule | Yes |
| Later | Ghoul | 2 | Standard | Nefas, Decayas | — |
| Later | Glimmerkit | 2 | Small | Etheria (cloud meadows) | — |
| Later | Mandrake | 2 | Small | Aelth, Vernalia | — |
| Later | Bogmare | 3 | Large | Decayas, Vernalia (pond edges) | — |
| Later | Lurefinch | 3 | Small | Etheria, Aelth | Yes |
| Later | Will-o'-the-wisp (two versions: Lantern Wisp, Bog Wisp) | 3 | Small | Aelth, Etheria | Yes |
| Later | Basilisk | 4 | Huge | Nefas (desert), Decayas | — |
| Later | Catoblepas | 4 | Large | Decayas | — |
| Later | Lamia | 4 | Large | Nefas | — |
| Later | Marshgut | 4 | Large | Decayas | — |
| Later | Raijū | 4 | Standard | Tempestus | Yes |
| Later | Roc | 4 | Colossal | Nefas (desert), Tempestus (islands) | Yes |
| Later | Rootwailer | 4 | Large | Vernalia, Decayas | — |
| Later | Spriggan | 4 | Standard | Aelth (ruins) | — |
| Later | Wraith | 4 | Standard | Thule, Nefas | Yes |
| Later | Gorgon | 5 | Standard | Nefas (ruins) | — |
| Later | Gravecoil | 5 | Huge | Thule (barrows) | — |
| Later | Hydra | 5 | Gargantuan | Decayas | — |
| Later | Manticore | 5 | Large | Nefas (desert) | — |
| Later | Patchbeast | 5 | Huge | Nefas | — |
| Later | Riddlefang | 5 | Huge | Nefas | — |
| Later | Silkfiend | 5 | Large | Aelth (deep woods), Nefas | — |
| Later | Sphinx | 5 | Huge | Nefas (desert ruins) | Yes |
| Later | Unicorn | 5 | Large | Aelth, Vernalia | — |
| Later | Briarwarden | 6 | Gargantuan | Aelth, Vernalia | — |
| Later | Galewright | 6 | Gargantuan | Tempestus | Yes |
| Later | Hollow Jarl | 6 | Large | Thule (the great barrows) | — |
| Later | Ifrit | 6 | Large | Nefas (desert) | Yes |
| Later | Mournmire | 6 | Gargantuan | Decayas (the deep fog) | — |
| Later | Rakshasa | 6 | Standard | Nefas | — |
| Later | Seraphyx | 6 | Huge | Etheria (the high islands) | Yes |
| Later | Vampire (boss) | 6 | Standard | Nefas (boss lair) | Yes |
| Later | Blightmaw | 7 | Huge | The Sunken Nave (Decayas) | — |
| Later | Brinemaw | 7 | Gargantuan | The open sea (far west and north) | — |
| Later | Coralith | 7 | Primordial | The open sea (warm southern waters) | — |
| Later | Final-fight balance (simulation, 21 November 2026) | 7 | Small | Where it is found | Yes |
| Later | Fulgrath the Thunderborn (Storm) | 7 | Gargantuan | Tempestus | Yes |
| Later | Fulminar | 7 | Gargantuan | The Thunder Gullet (Tempestus) | — |
| Later | Hemovore | 7 | Gargantuan | The Red Cisterns (Nefas) | — |
| Later | Lumaris the Radiant (Light) | 7 | Gargantuan | Etheria | Yes |
| Later | Omnivyrn the First Wyrm (every element, super-boss) | 7 | Primordial | **Under the Heartwood** in Aelth: coiled in the roots of the only tree that survived every | Yes |
| Later | Ourobos, the world serpent (secret world boss) | 7 | Primordial | Secret (around the edge of the world) | — |
| Later | Sanguis the Red Tide (Blood) | 7 | Gargantuan | Nefas (the red coast) | — |
| Later | Simurgh (non-hostile) | 7 | Gargantuan | Etheria: atop a giant tree on the highest floating island, near Veraxium's temple | — |
| Later | Stormback | 7 | Primordial | The open sea (around Tempestus) | — |
| Later | Thornmother | 7 | Gargantuan | The Root Hollow (Vernalia) | — |
| Later | Umbrathal the Lightless (Darkness) | 7 | Gargantuan | Thule (beneath the ice) | Yes |
| Later | Venoriel the Blighted (Poison) | 7 | Gargantuan | Decayas | Yes |
| Later | Verdessa the Overgrown (Bloom) | 7 | Gargantuan | Vernalia | Yes |

Full descriptions, elements and special traits for each are in the design docs (`Monsters.md`); ask Claude for any creature's description to paste into the tool.

### The six Ancients in Early Access (huge, story bosses)

| Ancient | Form |
|---|---|
| Seirei (Fire) | A human-sized red star; a heart-shaped core pulsing inside; the air ripples and the ground glasses over |
| Viridan (Air) | A canary no bigger than a hand; plain at night, shining emerald by day or when using power |
| Lympha (Water) | A living sphere of water, raindrop- to house-sized; a cold, brilliant blue core; viewers see themselves distorted inside |
| Primolith (Earth) | A gargantuan golem of darkstone veined with minerals, as big as part of a mountain; a brown core glows in the chest only when he speaks |
| Helion (Plasma) | A small floating sun, white-gold, with plasma arcs lashing like solar flares |
| Adamar (Metal) | A towering faceless knight of living metal; a molten orange heart seen through a crack in the breastplate |

Each Ancient needs idle, channel (a one-round wind-up), release, hit and a defeat animation. Upcoming Ancients also need a **black silhouette** version (they're shown only as silhouettes before the player meets them).

---

## C5. Terrain (the 3D blocks)

Every battle square is a block column. Blocks need **tileable pixel-art textures** for the **top** and the **sides**, at **32 × 32**. Heights go up in half-block steps.

| Terrain | Where |
|---|---|
| Grass, barley field, dirt road, cobblestone, wooden floor | Vetus, towns |
| Stone, cliff rock, cave floor | Everywhere |
| Snow, ice, frozen rock | Altmontaro |
| Lava rock, obsidian (black glass), ash | Ignifer |
| Sand, coral, seabed | Vadum |
| Shallow water, deep water | Everywhere (animated: 4 frames of gentle movement) |

Also needed: a **stairs** block, a **ladder**, and a **wall** block per region.

---

## C6. Props and objects

| Prop | Notes |
|---|---|
| Trees, bushes, barley, rocks, fences | Per region, 3–5 variations each |
| Houses and buildings | Per region's style (Vetus: farm village and the merchant capital Aurelia) |
| **Sigil Stone** | A standing stone carved with glyphs. **Unused:** bright silver glow. **Used:** a faint, dimmed silver glow |
| Chests | Closed and open |
| Doors | Simple, carved, and 12 elemental doors (one per element's color and symbol) |
| Ancient Crests | One per Ancient (examples: Seirei: a mark on obsidian; Primolith: a giant handprint in bedrock; Adamar: an always-warm anvil; Lympha: a ring of still water beside an altar) |
| Dragon doors | A stone door carved with a dragon, one per element |
| **Tear of Dawn** | A drop of pure white-pearled liquid with a faint glow (item icon and world object) |
| **Hidden Tears (35)** | Ordinary objects (a pebble, a dewdrop on a barley stalk, a bead of glass in lava, a bubble in coral...). Full list in `Items.md`, Hidden Tears. They use the normal prop art plus the glint effect below |

---

## C7. Effects (VFX)

| Effect | Spec |
|---|---|
| **Hidden Tear glint** | A small **white, colorless four-point star** that flashes in and out over **1 second**. One sprite sheet, 8–12 frames. The game shows it once every 20 seconds |
| Hit spark, crit spark, miss puff | Small, quick, 4–6 frames |
| Slice Artis | **Ember** (a fire bolt), **Tsuchi** (a stone spike from the ground), **Gaia's Gift** (healing mud closing over a wound), **Antaeus** (stone closing around feet), **Zephyr** (a thin blade of wind) |
| Early Access Artis | One effect per Artis for Fire, Water, Air, Earth, Plasma and Metal (names and descriptions in `Artis.md`). Reuse shapes (bolt, cone, sphere, line, aura) recolored per element where possible |
| Status icons over units | Bound, locked out (no Artis), burning, poisoned, bleeding, blinded |
| Anima glow | See Characters: one soft glow per size, tinted in game |
| Level-up, death fade, healing sparkle | Small, 6–8 frames |

---

## C8. User interface

Already designed in Claude Design: the **12 element symbols** and the **Artis chart**. Match their style.

| UI piece | Notes |
|---|---|
| Item icons, 32 × 32 pixel art | Potions (4), keys (Small, Complex, 12 Elemental, Key of Origin), 12 Elemental Ores, Tear of Dawn, 12 Ancient Cores (each a Tear shape in its Ancient's color), stat items (4), Anima Fruit, Anima Cage, Eagle Drops, Vadum's Root, ferry |
| Gear icons | 15 weapon types and 7 armor slots, tinted by material in game |
| Rarity frames | 7 colors: Common, Uncommon, Rare, Epic, Ancient, Legendary, Primordial |
| Battle HUD | Turn order bar, HP bars, action buttons, swift-action circle (5 slots filling to one swift action), damage numbers font |
| Grid highlights | Blue (move), red (attack), green (heal), yellow (selected) |
| Panels | Dialogue box, Codex pages, inventory grid (7 × 7), character sheet, world map frame |
| Fonts | One readable game font; one carved "ancient script" glyph font for unreadable words |

---

## C9. Named NPCs: map sprites and portraits

**Decided 29 November 2026:** every named NPC (about 130) has **a unique look on the map and a unique portrait.**

- **Map sprites:** build each named NPC **from the layer system** (C3: body, face, hair, outfit, accessory, in their own colors), plus **one unique piece** (a hat, a tool, a cloak, a prop) that makes them recognizable at a glance. That keeps 130 unique NPCs consistent with the player characters and far cheaper than 130 separate sprite sets. A few key NPCs get fully unique sprites: **Lynette** (Aurelia's Speaker and the player's guide), **Marta Hearthkin** (Hearthfield), **Captain Severa Holt** (the City Watch), and the twelve **Second Throne** members.
- **NPC animations:** idle and walk in 4 facings; talking and one gesture are nice to have.
- **Portraits:** bust portraits, 128 × 128 pixel art (shown at 2× or 3×), with a neutral face and 2–3 emotions each (happy, angry, sad, afraid, as fits the character).
- **Start with** the Vetus slice cast (Marta, Lynette, Severa), then each region's cast as the region is built. Full cast, personalities and descriptions: `NPCs.md` (ask Claude for any NPC's description to paste into the tool).

---

## C10. Handing it to Claude Code

1. Put every file in the folders from C2, named by the naming rule.
2. Fill `art/manifest.csv` (one line per file).
3. Zip the `art/` folder and give it to Claude Code with: *"Import the art in art/ using manifest.csv and replace the placeholders."*
4. Claude Code writes the import script, swaps the colored placeholder cards and blocks for the real art, and runs the automated tests.

**Start small:** the Mossling, the Mossling Sprout, the four slice races (Human, Omoj, Agni, Ventus), Hearthfield's terrain (barley, grass, dirt road, shallow and deep water) and the hit, miss and Ember effects. That's enough to make the slice look real and to test the whole pipeline before making the rest.
