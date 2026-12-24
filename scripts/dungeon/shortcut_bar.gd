class_name ShortcutBar
extends SecretDoor
## A grate across a crawlway's near mouth, barred from inside: from the room it's a dead end, but
## whoever comes through the tunnel the long way can lift it, and it stays open, a quick way back to
## ground already taken. Not hidden, so nobody has to find it.

var outward := Vector3.FORWARD   ## from the room into the tunnel


func _build() -> void:
	super()
	remove_from_group("secrets")
	found = true


func can_use(hero: Fighter) -> bool:
	return enabled and not open and from_inside(hero)


func from_inside(hero: Fighter) -> bool:
	return (hero.global_position - global_position).dot(outward) > 0.0


func prompt_for(_hero: Fighter) -> String:
	return "Lift the bar"


func use(hero: Fighter) -> void:
	swing_open()
	Events.say("%s lifts the bar: a way back." % hero.display_name if hero else "The bar lifts.", FOUND_GLOW)


func _physics_process(_delta: float) -> void:
	pass  # nothing to notice: it's in plain sight


func reveal(_by: Fighter, _say := true) -> void:
	found = true
