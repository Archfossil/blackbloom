class_name TreasurePile
extends Interactable
## Treasure on the floor: what wouldn't fit in anyone's pack, or what a hero put down or died holding.
## Left behind when the party leaves the node.

## Items: Treasure, spare light, dropped kit.
var pieces: Array[Dictionary] = []
## Puts what fits into the hero's pack and hands back what didn't.
var pick_up: Callable


func _build() -> void:
	hold_seconds = 0.5
	radius = 1.8
	block(Vector3(0.42, 0.3, 0.34), Vector3(0, 0.15, 0), Color("6b5a3a"))
	block(Vector3(0.16, 0.06, 0.16), Vector3(0.28, 0.03, 0.1), Color("d8b65a"), 0.35)
	block(Vector3(0.1, 0.12, 0.1), Vector3(-0.26, 0.06, -0.08), Color("d8b65a"), 0.35)


func can_use(hero: Fighter) -> bool:
	return not pieces.is_empty() and super(hero)


func prompt_for(_hero: Fighter) -> String:
	if pieces.size() == 1:
		return "Hold to pick up %s" % Items.name_of(pieces[0])
	return "Hold to pick up %d things" % pieces.size()


func use(hero: Fighter) -> void:
	pieces = pick_up.call(hero, pieces)
	if pieces.is_empty():
		enabled = false
		visible = false
