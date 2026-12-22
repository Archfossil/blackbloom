class_name Chest
extends Interactable
## A piece of Treasure and a little coin. Finer the angrier the dungeon is.

const LIGHT_CHANCE := 0.3

var _lid: MeshInstance3D


func _build() -> void:
	hold_seconds = 0.8
	block(Vector3(0.9, 0.45, 0.55), Vector3(0, 0.23, 0), Color("4a3321"))
	_lid = block(Vector3(0.94, 0.16, 0.6), Vector3(0, 0.53, 0), Color("6b4a2b"))
	block(Vector3(0.12, 0.16, 0.04), Vector3(0, 0.45, 0.31), Color("b08d3e"))


func prompt_for(_hero: Fighter) -> String:
	return "Hold to open the chest"


func restore_used() -> void:
	enabled = false
	_lid.position = Vector3(0, 0.62, -0.32)
	_lid.rotation.x = -1.2


func use(hero: Fighter) -> void:
	restore_used()
	var amount := int(rng.randi_range(3, 8) * Tension.loot_mult())
	Run.coins += amount
	Sfx.play("coin", self)
	Events.noise.emit(global_position, 4.0, null)
	var found := "%d coin" % amount
	Events.item_found.emit(Items.treasure(Treasure.roll(rng, Tension.value)), hero, global_position)
	if rng.randf() < LIGHT_CHANCE:
		var torch := rng.randf() < 0.65
		Events.item_found.emit({"kind": "torch" if torch else "oil"}, hero, global_position)
		found += ", with a torch" if torch else ", with a flask of oil"
	Events.say("Found %s" % found, Color("d8b65a"))
