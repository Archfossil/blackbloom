# The Black Bloom

Godot 4.8, GDScript with static types. Co-op dungeon crawler, currently a single-player vertical slice. It is being turned into the digital version of the tabletop RPG *Silver Moons & Golden Suns*: read docs/SMGS.md first for the plan and rules sources, and docs/DESIGN.md before changing a system.

## Commands

- Test everything: `bash tools/test.sh` (every part in `PARTS`, side by side)
- One part: `bash tools/test.sh test_suite -- combat` (parts: `PARTS` in tests/test_suite.gd)
- Online: `bash tools/test.sh online` starts a second copy of the game as a guest, on port 24599
- Balance and stall check: `bash tools/test.sh playthrough -- 20`, `-- 20 four` for a full party, `-- 20 four shrines` with a boon from every shrine, `-- 12 four barrow [duel] [late]` for the Harrow Barrow, `-- 12 four cellar [late]` for Fernhollow's cellar, `-- 6 four estate [tier2] [walls]` for a Raid on the party's Estate while they're home, `-- 12 four hound` with the Nemesis hunting (or `king`, `warden`, `saint`, `eater`); `-- 6 four board hunt [d8] [level5]` for a contract-board job (`banish`, `hunt`, `retrieve` or `survey`), with the party at a level if you like (5 is the most); add `followers` to any of these for a Sellsword and Hedge Druid at the party's side
- Windows build for playtesters: `bash tools/export.sh` (or `debug`) makes `export/BlackBloom.exe` and `BlackBloom.console.exe`; it needs Godot's Windows x86_64 export templates under `%APPDATA%/Godot/export_templates/4.8.stable`
- Refresh the rules from a wiki export: `python tools/import_rules.py <smgs-tiddlers.json>`
- Models: `bash tools/models.sh [name]` builds `models/<name>.glb` from `tools/models/<name>.py` with headless Blender (portable 5.3 in `~/tools/blender`, or `BLENDER=`), shared helpers in `tools/models/kit.py`. Set `PREVIEWS=<folder>` to keep each model's lit preview render, and look at it before using the model.
- Sounds: `python tools/sounds.py [name ...]` synthesises `sounds/<name>.wav` (plain Python). Add a new one to `NAMES` there and in `scripts/core/sfx.gd`.
- After adding a `class_name`, run Godot once with `--headless --path . --import` so other scripts can see it.

Run the suite after any gameplay change. Tests are headless and draw nothing, so they can't judge how anything looks.

Screenshots: `godot --audio-driver Dummy --path . res://tests/shots.tscn -- <existing folder>` plays chart, parley and a fight in a real window; `tests/shots_new.tscn` does doors, heroes, traps and ranged poses; `tests/shots_party.tscn` does character creation, shrines, the duel rings and party orders; `tests/shots_fallen.tscn` does light, falling, carrying and executions. `tests/shots_barrow.tscn` does the Harrow Barrow, `tests/shots_case.tscn` the backpack (add `compare` for gear against what's worn) and `tests/shots_road.tscn` the River Road, `tests/shots_town.tscn` Harrow's Ford (or `city`, `holdings` for the moneychanger, wainwright and an upgraded wagon, or `estate` for the Estate, or `arms` for the outfitter's pieces against what's worn, or `legacy` for Lines, Scions, retiring and heirs), `tests/shots_fernhollow.tscn` Thornwick, the Wolfswood and the cellar, and `tests/shots_coop.tscn` split screen, `tests/shots_ready.tscn` the title, Settings, New Party, the party table, the starting area, Load Game and Delete Saves (add `menus` after the folder for only those, or `howto` for only the How it works topics), the Online screens and the road's Luck questions, `tests/shots_horse.tscn` riding, `tests/shots_nemesis.tscn` the five Nemeses, `tests/shots_beasts.tscn` every denizen, creature, Nemesis and Follower side-on under a lamp, and `tests/shots_tiles.tscn` the newest map tiles from inside (or name tiles after the folder), and `tests/shots_wilds.tscn` a Journey card's stitched country, its finds, riding and the orders, the road chart, Lost areas, Break Rank, and side roads with footpaths (add `lost`, `broke`, `sideroads`, `roadchart` or `odds` (the check buttons' odds and dice) after the folder for only those, or `cards <id> ...` for named cards' places and foes). Set `APPDATA` to a scratch folder so they don't use the real save. They're heavy on the user's PC: always ask first, and always run them muted (`--audio-driver Dummy`).

## Structure

- `scripts/core` autoloads: Events, Controls, Tension, Run, Sfx
- `scripts/rules` tabletop characters, on data in `data/rules` (generated: never edit by hand)
- `scripts/data` catalogues: balance changes usually belong here, not in logic
- `scripts/combat` one fighter; `scripts/control` who drives it
- `scripts/dungeon` chart, stitching, level, props; `scripts/dungeon/road` the journey's areas and the towns; `scripts/dungeon/barrow` and `scripts/dungeon/cellar` the two contract dungeons, on `FixedLevel`; `scripts/parley` language and talks; `scripts/ui`

## Rules

- Split screen is in and online co-op is coming. Anything that drives a fighter goes through `Intent`. A level has `players`, one per `Seat`; `player` is the host. Read a player's input through their `Seat`, never `Input` directly.
- Directions are in the attacker's frame. Flip only with `Dir.mirror()`.
- Fighters are never freed mid-level; use `retire()`.
- Generation uses the level's seeded RNG, never global random.
- Input bindings live in `scripts/core/controls.gd`, not project.godot.
- `scenes/tiles/*.tscn` are hand-edited. Don't re-run `tools/build_starter_tiles.gd`, `tools/build_barrow_tiles.gd`, `tools/build_road_tiles.gd`, `tools/build_town_tiles.gd`, `tools/build_forest_tiles.gd`, `tools/build_cellar_tiles.gd`, `tools/build_wild_tiles.gd`, `tools/build_card_tiles.gd`, `tools/build_city_tiles.gd`, `tools/build_mountain_tiles.gd`, `tools/build_mine_tiles.gd`, `tools/build_estate_tiles.gd` or `tools/build_board_tiles.gd` without asking.
