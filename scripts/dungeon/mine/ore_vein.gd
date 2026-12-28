class_name OreVein
extends Interactable
## A seam of silver in the rock face. Hacking it out takes a while, less for the Trained in Athletics,
## and every blow of the pick rings down the galleries.

const DIG := 6.0                  ## seconds at the face
const DIG_TRAINED := 3.5          ## with STR (Athletics) Trained
const RING := 14.0                ## how far the pick is heard
const TENSION := 3.0

var _glints: Array[MeshInstance3D] = []


func _build() -> void:
	radius = 2.0
	hold_seconds = DIG
	block(Vector3(1.6, 1.5, 0.5), Vector3(0, 0.75, -0.3), Color("5a3a30").darkened(0.15))
	for i in 6:
		var streak := block(Vector3(0.5 - 0.05 * i, 0.06, 0.06), Vector3(-0.5 + 0.2 * i, 0.35 + 0.18 * i, -0.04),
			Color("c8d0dc"), 0.6)
		streak.rotation.z = 0.5 - 0.2 * i
		_glints.append(streak)


func seconds_for(hero: Fighter) -> float:
	return DIG_TRAINED if MineWork.trained(hero, "STR (Athletics)") else DIG


func prompt_for(_hero: Fighter) -> String:
	return "Hold to hack out the silver"


func use(hero: Fighter) -> void:
	restore_used()
	var quality := Treasure.better(Treasure.quality_for(rng, Tension.value), Run.loot_step())
	if quality == "Junk":
		quality = "Low"
	Events.item_found.emit(Items.treasure(["Silver ore from the Workings", "Stones", quality]), hero, global_position)
	Events.noise.emit(global_position, RING, hero)
	Tension.add(TENSION, "The pick rings down the galleries")
	Sfx.play("block", self)


func restore_used() -> void:
	enabled = false
	for streak in _glints:
		streak.visible = false
