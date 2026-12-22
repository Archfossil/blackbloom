@tool
class_name MapTile
extends Node3D
## Root script for every hand-made tile scene. See docs/MAKING_TILES.md.
## Rules: floor at y=0, every wall inside `bounds`, doorways 3m wide with a TileConnector in each.

@export var tile_id := ""
## Space this tile claims. Two tiles whose bounds overlap are never placed together.
@export var bounds := AABB(Vector3(-4, 0, -4), Vector3(8, 4.5, 8)):
	set(value):
		bounds = value
		update_configuration_warnings()
## "chain" tiles form the main path, "camp" tiles are rest rooms, "end" ones lead nowhere else.
@export_enum("chain", "camp", "end") var role := "chain"


func connectors() -> Array[TileConnector]:
	var out: Array[TileConnector] = []
	for child in find_children("*", "Marker3D", true, false):
		if child is TileConnector:
			out.append(child)
	return out


func markers(kind: TileMarker.Kind) -> Array[TileMarker]:
	var out: Array[TileMarker] = []
	for child in find_children("*", "Marker3D", true, false):
		if child is TileMarker and child.kind == kind:
			out.append(child)
	return out


func spot(id: String) -> Transform3D:
	return (get_node(id) as TileMarker).global_transform


func _get_configuration_warnings() -> PackedStringArray:
	var out := PackedStringArray()
	if connectors().size() < (1 if role == "end" else 2):
		out.append("A tile needs at least two TileConnector doorways to sit in a chain.")
	for c in connectors():
		if not bounds.grow(0.05).has_point(c.position + Vector3.UP * 0.1):
			out.append("%s is outside the tile's bounds." % c.name)
	return out
