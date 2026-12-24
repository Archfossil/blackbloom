class_name Chest
extends Interactable
## A piece of Treasure and a little coin. Finer the angrier the dungeon is.

const LIGHT_CHANCE := 0.3

var _lid: MeshInstance3D


func _build() -> void:
	hold_seconds = 0.8
	var iron := Color("2a2826")
	block(Vector3(0.9, 0.44, 0.55), Vector3(0, 0.22, 0), Color("4a3321"))
	for x: float in [-0.33, 0.33]:
		block(Vector3(0.06, 0.46, 0.57), Vector3(x, 0.22, 0), iron)  # iron bands
	block(Vector3(0.92, 0.05, 0.57), Vector3(0, 0.03, 0), iron)
	# The lid: a flat board under a rounded top, banded like the rest. Its pieces open with it.
	_lid = block(Vector3(0.94, 0.08, 0.6), Vector3(0, 0.48, 0), Color("5a3e25"))
	var arch := post(0.29, 0.29, 0.92, Vector3(0, 0.03, 0), Color("6b4a2b"), 0.0, _lid, 10)
	arch.rotation.z = PI / 2.0
	arch.scale = Vector3(0.55, 1.0, 1.0)
	for x: float in [-0.33, 0.33]:
		var band := post(0.3, 0.3, 0.06, Vector3(x, 0.03, 0), iron, 0.0, _lid, 10)
		band.rotation.z = PI / 2.0
		band.scale = Vector3(0.57, 1.0, 1.0)
	block(Vector3(0.13, 0.17, 0.04), Vector3(0, 0.42, 0.3), Color("b08d3e"))  # the lock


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
