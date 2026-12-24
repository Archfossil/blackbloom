class_name Terrain
extends RefCounted
## Ground that hampers you. Shallow water is Difficult Terrain: you wade through it at half pace.
## A tile marks water with a CSGBox3D named "Water…" outside its combiner and without collision;
## the box is the surface you see, and the space under it is where you wade.

const WADE := 0.5         ## of your pace, in water
const WADE_DEPTH := 1.6   ## metres under the surface that count as in it


## One wading zone per water surface in a laid-out tile.
static func flood(tile: Node3D, into: Node3D) -> Array[Area3D]:
	var out: Array[Area3D] = []
	for block in tile.get_children():
		if not (block is CSGBox3D and String(block.name).begins_with("Water")):
			continue
		var zone := Area3D.new()
		zone.name = "Wading"
		zone.collision_layer = 0
		zone.collision_mask = 4  # fighters
		zone.monitorable = false
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(block.size.x, WADE_DEPTH, block.size.z)
		shape.shape = box
		shape.position.y = -WADE_DEPTH * 0.5 + 0.1
		zone.add_child(shape)
		into.add_child(zone)
		zone.global_transform = block.global_transform
		out.append(zone)
	return out


## Everyone in a crawlway's zone has to crawl this tick.
static func crawl(zones: Array[Area3D]) -> void:
	for zone in zones:
		for body in zone.get_overlapping_bodies():
			if body is Fighter:
				(body as Fighter).add_effect("crawling", 0.15)


## Everyone standing in water wades this tick.
static func wade(zones: Array[Area3D]) -> void:
	for zone in zones:
		for body in zone.get_overlapping_bodies():
			if body is Fighter:
				(body as Fighter).add_effect("wading", 0.15)
