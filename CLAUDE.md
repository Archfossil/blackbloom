# The Black Bloom

Godot 4.7, GDScript with static types. Co-op dungeon crawler, currently a single-player vertical slice. Read docs/DESIGN.md before changing a system.

## Commands

- Test everything: `bash tools/test.sh`
- Balance and stall check: `bash tools/test.sh playthrough -- 20`
- After adding a `class_name`, run Godot once with `--headless --path . --import` so other scripts can see it.

Run the suite after any gameplay change. Both commands are headless and draw nothing, so they can't judge how anything looks.

Screenshots: `godot --path . res://tests/shots.tscn -- <existing folder>` plays chart, parley and a fight in a real window; `tests/shots_new.tscn` does doors, heroes, traps and ranged poses. They're heavy on the user's PC: ask first.

## Structure

- `scripts/core` autoloads: Events, Controls, Tension, Run, Sfx
- `scripts/data` catalogues: balance changes usually belong here, not in logic
- `scripts/combat` one fighter; `scripts/control` who drives it
- `scripts/dungeon` chart, stitching, level, props; `scripts/parley` language and talks; `scripts/ui`

## Rules

- Co-op is coming. Anything that drives a fighter goes through `Intent`. Don't assume there is one player outside `PlayerController`, the HUD and `main.gd`.
- Directions are in the attacker's frame. Flip only with `Dir.mirror()`.
- Fighters are never freed mid-level; use `retire()`.
- Generation uses the level's seeded RNG, never global random.
- Input bindings live in `scripts/core/controls.gd`, not project.godot.
- `scenes/tiles/*.tscn` are hand-edited. Don't re-run `tools/build_starter_tiles.gd` without asking.
