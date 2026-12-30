class_name Chest
extends Interactable
## A piece of Treasure and a little coin. Finer the angrier the dungeon is.

const LIGHT_CHANCE := 0.3

var _lid: Node3D


## Planks bound in iron, a brass lock, and an arched lid on a hinge at the back (models/chest.glb).
func _build() -> void:
	hold_seconds = 0.8
	_lid = model("chest").find_child("Hinge", true, false)


func prompt_for(_hero: Fighter) -> String:
	return "Hold to open the chest"


func restore_used() -> void:
	enabled = false
	_lid.rotation.x = -1.9  # thrown back on its hinge


func use(hero: Fighter) -> void:
	restore_used()
	var amount := int(rng.randi_range(3, 8) * Tension.loot_mult())
	Run.coins += amount
	Sfx.play("coin", self)
	Events.noise.emit(global_position, 4.0, null)
	var found := "%d coin" % amount
	Events.item_found.emit(Items.treasure(Treasure.roll(rng, Tension.value, "", Run.loot_step())), hero, global_position)
	if rng.randf() < LIGHT_CHANCE:
		var torch := rng.randf() < 0.65
		Events.item_found.emit({"kind": "torch" if torch else "oil"}, hero, global_position)
		found += ", with a torch" if torch else ", with a flask of oil"
	var magic := Enchants.chest_find(rng)
	if not magic.is_empty():
		Events.item_found.emit(magic, hero, global_position)
		found += ", and %s" % Enchants.title(magic)
	var arcana := Enchants.arcana_find(rng)  # alchemical salts, or a Rune Scroll
	if not arcana.is_empty():
		Events.item_found.emit(arcana, hero, global_position)
		found += ", and %s" % arcana.name
	Events.say("Found %s" % found, Color("d8b65a"))
