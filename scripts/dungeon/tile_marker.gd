@tool
class_name TileMarker
extends Marker3D
## A spot in a tile where the level director may put something.

enum Kind { ENEMY, TRAP, LOOT, TORCH, CAMPFIRE }

@export var kind := Kind.ENEMY
