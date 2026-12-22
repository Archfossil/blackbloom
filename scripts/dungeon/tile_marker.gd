@tool
class_name TileMarker
extends Marker3D
## A spot in a tile where the level director may put something.
## A SPOT is for one particular thing: the level looks it up by the node's name.

enum Kind { ENEMY, TRAP, LOOT, TORCH, CAMPFIRE, SPOT }

@export var kind := Kind.ENEMY
