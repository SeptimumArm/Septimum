# Septimum: The Primordial Element — Vetus slice

Milestone 1: **combat core.** One fight on Hearthfield's barley field: Human, Omoj, Agni and Ventus against three Mossling Sprouts. Placeholder art (colored blocks and cards).

## Open it

1. Install **Godot 4.3** (standard build, not .NET): https://godotengine.org/download
2. Open Godot → **Import** → pick `project.godot` in this folder → **Import & Edit**.
3. Press **F5** (or the ▶ button) to play.

## Character creation

Open `scenes/character_creation.tscn` and press **F6** (run current scene). Pick a race, step through bodies and colors with the arrows, turn the sprite with the arrows under it (or Q / E), type a name and press **Create character**. The choice is saved to `user://character.json`.

To add an option, drop a sprite in `art/characters/` named `race_layer_NN_idle_facing.png` (for example `omoj_body_02_idle_front_right.png`). It shows up next run. Other layers (`face`, `hair`, `outfit`, `accessory`) work the same way and are drawn on top of the body. Nicer names, colors and race text live in `data/character_creation.json`.

## Controls

| Input | What it does |
|---|---|
| Left-click a blue block | Move there |
| Weapon or Artis button, then a red block | Attack or cast |
| Right-click | Cancel |
| Space / End turn | End the unit's turn |
| Q / E | Turn the view 90° |
| T | Top-down view |
| Mouse wheel | Zoom |

Each unit gets one move and one action per turn, in either order. Turn order goes by Mind.

## Change numbers without code

Everything tunable is in `data/`:

| File | What's in it |
|---|---|
| `balance.json` | Hit chance, crit cap, Defense curve, step height, water cost, armor penalty, Soul and Mind bonuses |
| `races.json` | The four slice presets (stats, HP and movement multipliers, gear, matchups) |
| `weapons.json` | Damage in DU (1 DU = 10 Damage), type, crit, range |
| `artis.json` | Ember, Tsuchi, Gaia's Gift, Antaeus, Zephyr |
| `monsters.json` | Mossling Sprout, Mossling |
| `matchups.json` | The 12-element weakness table |
| `maps/hearthfield.json` | Heights (0–9 per block), terrain (`.` field, `s` shallow, `d` deep, `r` rock), spawns, party |

To test the solo tutorial, set `"party": ["human"]` (or one race) in `maps/hearthfield.json`.

## Checks

```
godot --headless --path . -- --autotest
```

Runs the rule checks (plus character creation) (distance, hit, damage, HP, movement, matchups, height) and auto-plays the fight with AI on both sides. Prints `AUTOTEST OK` and exits 0 when everything passes.

`godot --path . -- --screenshot shot.png` saves one frame and quits.
