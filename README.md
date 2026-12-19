# Survivor WT

A cozy fairy-tale survivorlike in 16-bit style: a little hedgehog monk fights waves of monsters with elemental powers. Built with **Godot 4.8** (GDScript).

Design: see [docs/vision.md](docs/vision.md) (German).

## Requirements

- [Godot 4.8](https://godotengine.org/) (standard build, not .NET)
- Optional: VS Code with the *godot-tools* extension (recommended in the workspace)
- Optional: Aseprite for sprites

## Run

Open the project in the Godot editor and press **F5**, or:

```sh
godot --path .            # play
godot --path . --editor   # open the editor
```

## Controls

| Action | Keyboard / Mouse | Gamepad |
|---|---|---|
| Move | WASD / arrow keys | left stick / D-pad |
| Cycle aim mode (auto nearest → auto strongest → mouse) | Q | Y |
| Pause | Esc | Start |
| Menus | mouse / Enter | A |

## Tests

```sh
tools/run_tests.sh        # needs `godot` on PATH, or GODOT=/path/to/godot
```

- `tools/check_project.gd` – resolution, pixel settings, input map, main scene, skill data
- `tools/sim_test.gd` – headless gameplay simulation of the first two waves (spawns, kills, XP, level-up, wave end)

The script fails on any check failure **and** on any `SCRIPT ERROR` in Godot's output.

## Sprites

1. Draw in Aseprite at 1× and save the `.aseprite` file under `assets/sprites/<group>/` (e.g. `assets/sprites/player/kirpi.aseprite`).
2. Run `tools/export_sprites.sh` – exports every `.aseprite` to a PNG sheet + JSON next to it.
3. Godot picks up the PNG automatically (switch to the editor window).

Conventions: characters face **left** (the game flips them), feet at the bottom centre of the canvas, animations as Aseprite tags.

## Technical notes

| | |
|---|---|
| Internal resolution | 640 × 360 (16:9), integer-scaled: ×2 = 720p window, ×3 = 1080p, ×6 = 4K |
| Arena | the whole screen, no camera movement. Art 640 × 360 (`assets/sprites/arena/arena.aseprite`): HUD strip y 0–20, top wall 40 px (HUD + 20 px wall face), side + bottom walls 16 px, floor `Arena.RECT` = 608 × 304 (38 × 19 tiles of 16 px). Template: `docs/arena_template.png` |
| Texture filter | nearest (pixel-sharp) |
| Renderer | Compatibility (OpenGL) – lightweight, web export possible |
| Physics layers | 2 player, 3 enemies, 4 player projectiles, 5 enemy projectiles |

## Project layout

```
assets/            sprites, audio, fonts (raw material)
data/classes/      one ClassData .tres per playable class (animal, stats, default attack, skill pool)
data/skills/       one SkillData .tres per skill – tweak numbers in the inspector
docs/              design documents
scenes/            scenes by feature; scene + script live together
  main/            game scene, game flow, wave director
  player/          the hedgehog
  enemies/         enemy base class + types, spawn marker
  powers/          Power base class + one script per power
  combat/          projectiles, effects
  pickups/         XP gems
  ui/              HUD, modal choice screen
scripts/           shared code: Run + Sfx autoloads, Arena, Targeting, SkillData, ClassData, UpgradePool
tools/             test and helper scripts, not part of the game
```

`.uid` and `.import` files belong in the repo, `.godot/` (cache) does not.

## Adding a power

1. Create `scenes/powers/<name>.gd` extending `Power` (read values with `stat("damage")`) and a scene with that script.
2. Create `data/skills/<name>.tres` (*New Resource → SkillData*), set `power_scene`, `base_stats`, `per_level`.
3. Add it to the `skill_pool` of the class(es) in `data/classes/` (inspector).

## Adding a class

1. *New Resource → ClassData* in `data/classes/`: name, animal, stats, sprite (optional – placeholder otherwise), `starting_skill`, `skill_pool`.
2. Add it to the `classes` list in `scenes/main/main.gd`.

## Sound

`Sfx.play("punch")` – names and files are listed in `scripts/autoload/sfx.gd`. All sounds are CC0, sources in [CREDITS.md](CREDITS.md).
