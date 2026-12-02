# Notes for Claude Code

Steam RPG by Armando. Design docs live in the claude.ai project "Septimum: The Primordial Element" (Mechanics.md, Stats.md, Races.md, Monsters.md, Artis.md, Slice_Plan.md…). The design is **frozen for the slice**: build what Slice_Plan.md lists, nothing new.

## Working rules

- Every number goes in `data/*.json`, never in code. `scripts/battle/rules.gd` holds the formulas and reads constants through the `Data` autoload.
- The UI says **"Damage"**, never "DU". 1 DU = 10 Damage (Ember shows as 100 Fire damage).
- Don't add anything that can't be coded simply. Placeholder art until combat is fun.
- After every change run `godot --headless --path . -- --autotest` and keep it at `AUTOTEST OK`. Add a check for each new rule.
- Headless runs print lots of `Parameter "m" is null` from the dummy renderer; that's harmless noise. On a fresh clone run `godot --headless --path . --import` once first, or textures fall back to loading the PNGs directly with import errors in the log.
- Screenshots: `-- --screenshot out.png [--mode artis:tsuchi] [--hover x,y]` (needs a real renderer).
- GDScript: no `class_name`; scripts are loaded with `preload` so headless runs need no editor import.

## Layout

| Path | Role |
|---|---|
| `scripts/autoload/data.gd` | Loads every JSON file |
| `scripts/battle/rules.gd` | Distance, hit, crit, damage, Defense, matchups, height rules, movement, step height |
| `scripts/battle/battle_map.gd` | Block columns from a map JSON, water, highlights |
| `scripts/battle/unit.gd` | One combatant (billboard sprite, or a card when no art; label; facing) |
| `scripts/battle/camera_rig.gd` | 90° turns, top-down, zoom |
| `scripts/battle/battle.gd` | Turn flow, movement search, attacks, Artis, AI, UI, autotest |
| `scripts/ui/creation_catalog.gd` | Finds character creation options from sprite file names |
| `scripts/ui/character_creation.gd` | Character creation screen (`scenes/character_creation.tscn`) |

## Slice rules (confirmed with Armando, 29 November 2026)

- Settled: targeted Artis at enemies roll to hit like weapons (75% + Accuracy − Evasion, 5–95%); area Artis always land; heals and buffs always land.
- Settled: Defense reduces physical damage only (Mechanics.md).
- One move + one action per turn; swift actions not in yet.
- Settled: shallow and deep water both cost 2 per block. Fire Artis cast from shallow water deal −25%; none can be cast from deep water; 3 turns of breath in deep water, then −10% max HP per turn. Still to code: light weapons only and no shield in deep water (needs weapon sizes in data).
- Settled: allies can pass through each other; enemies block; no one stops on an occupied block. 
- Crit multiplier × material tier; everything is tier 1 (×1) in the slice.
- Settled: race HP and movement multipliers come from Races.md (Human 8 / 7 + 1.5, Omoj 10 / 4 + 0.5, Agni 15 / 7 + 1.5, Ventus 7 / 9 + 2.25); Large adds +10% HP.
- Done: swift actions (1 + 1 per 100 Agility): swap weapon, drink a Potion (+25 HP). One weapon equipped at a time.
- Done: line of sight. Terrain higher than the line between two units' eyes blocks ranged weapons and targeted Artis; adjacent units always see each other; units don't block.
- Done: deep water allows only light weapons (weapon `size` in data). Shields aren't in the slice yet.
- Done: facing. Units face one of 4 grid directions (toward where they moved, or their target; at the start, the nearest foe). Sprites come from `art/characters` by the C3 name rule; `data/battle_view.json` says which sprite facing shows from each camera angle (the camera is diagonal, so Human shows east/west profiles from the front and north from behind; front_right-only races mirror). Facing is visual only: no back or side attack bonus in the slice.
- Done: hover preview. Hovering a target shows hit chance, Damage, crit chance and HP after a hit; hovering a move block shows the cost and who the equipped weapon reaches from there; hovering any unit shows its movement range.

## Next (milestone 1 polish, then milestone 2)

1. Mossling and Mossling Sprout sprites (still cards).
2. Ventus gliding (milestone 3), small creatures sharing a block (later).
3. Milestone 2: the Vetus exploration map (Hearthfield → road → Aurelia → Gallowcross → Redcaps' tower).

## Art pipeline (PixelLab through MCP)

Armando generates the art with PixelLab, driven from Claude Code through PixelLab's MCP server. Style: HD-2D pixel art. Full specs: `docs/Art_Brief.md` (Part C has the file rules) and `docs/Throne_Room_Brief.md`.

- **One asset per generation.** Never send the briefs as a prompt. Write a short prompt per asset (what it is, look, view, "transparent background, no text").
- **Style anchor first:** generate the Human base character until Armando approves one, then use it as the style reference for everything after.
- **Show every result to Armando before importing.** He approves or asks for a reroll.
- **Save approved files** under `art/` with the naming rule from the brief, add a line to `art/manifest.csv`, then swap the placeholder in the game and run `godot --headless --path . -- --autotest`.
- **First batch:** Human base (4 facings, idle and walk), Mossling, Mossling Sprout, Hearthfield terrain (barley, grass, dirt road, shallow and deep water), hit and Ember effects.
