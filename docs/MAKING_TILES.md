# Making a map tile

Tiles are ordinary scenes in `scenes/tiles/`. The quickest start is to duplicate `crossing.tscn`.

## Rules

1. The root is a Node3D with the `MapTile` script. Set **Tile Id** and **Bounds**.
2. The floor's top surface is at **y = 0**.
3. Everything sits inside **Bounds**. Two tiles whose bounds overlap are never placed together, so keep them tight.
4. Doorways are **3 m wide and 3 m tall**, flush with the edge of the bounds.
5. Rotate in 90 degree steps only.

## Building it

- Put CSG boxes under a `CSGCombiner3D` with **Use Collision** on, layer 1. Imported models work too: give them a `StaticBody3D` on layer 1.
- Put the ceiling **outside** the combiner, on collision layer **2**. Layer 1 is what denizens can walk on.
- Cover 1.1 m high hides a crouched hero but not a standing one.

## Markers

| Node | Where | Notes |
|---|---|---|
| `TileConnector` | Centre of each doorway, on the floor | -Z points **out** of the tile. At least two per tile. |
| `TileMarker`, kind Enemy | Where denizens stand and patrol | 2-5 per tile |
| `TileMarker`, kind Trap | Chokepoints | Tripwires span 3 m along local X |
| `TileMarker`, kind Loot | Corners and alcoves | +Z faces the room |
| `TileMarker`, kind Torch | On a wall, about 2.2 m up | +Z faces the room |
| `TileMarker`, kind Campfire | Camp tiles | |
| `TileMarker`, kind Spot | Hand-made dungeons | A named place the level's script looks up with `spot("Name")` |

## Adding it to the game

Add the path to `CHAIN_TILES` (or `CAMP_TILES`) at the top of `scripts/dungeon/stitcher.gd`, then run `bash tools/test.sh`. It stitches hundreds of layouts and checks for overlaps, misaligned doors and unreachable exits.

`tools/build_starter_tiles.gd` generated the first four tiles. Running it again overwrites them, hand edits included.

The Harrow Barrow's rooms are in `scenes/tiles/barrow/`. They're joined in the order listed in `BarrowLevel.ROOMS`, not at random. Move and reshape them freely, but keep the doors and the named Spots. `tools/build_barrow_tiles.gd` made them, and running it again overwrites them too. Rooms with one door have the role `end`.
