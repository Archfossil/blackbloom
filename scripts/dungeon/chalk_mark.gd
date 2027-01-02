class_name ChalkMark
extends Interactable
## An arrow chalked on the floor at a doorway, by whoever read the room (RoomReading). Every room has
## its own laid ready and hidden, so a guest's copy of the level has them too: only their showing is sent.

const CHALK := Color("e8e2d6")
const CRAWL := Color("7fa8c9")

var room := -1
var crawlway := false


func _build() -> void:
	enabled = false
	visible = false
	var color := CRAWL if crawlway else CHALK
	block(Vector3(0.09, 0.012, 0.8), Vector3(0, 0, 0.1), color, 0.5)
	for side: float in [-1.0, 1.0]:
		var barb := block(Vector3(0.09, 0.012, 0.42), Vector3(side * 0.13, 0, -0.17), color, 0.5)
		barb.rotation.y = side * 0.72


## Nothing to use, and nothing that was ever used up.
func restore_used() -> void:
	pass


func can_use(_hero: Fighter) -> bool:
	return false
