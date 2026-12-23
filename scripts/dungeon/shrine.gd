class_name Shrine
extends Interactable
## Offers two boons for the next node, of which you may take one. The dungeon is paid in Omen.
## You can walk away and come back.

const OFFERS := 2

var level: NodeLevel
## The Nemesis its ritual raises, by the seed. A Cleric or Wizard can perform any of them.
var shape := "hound"
## In a contract's dungeon there's no next node for a boon: only the ritual.
var ritual_only := false

var _order: Array = []
var _flame: MeshInstance3D
var _light := OmniLight3D.new()


func _build() -> void:
	hold_seconds = 0.6
	shape = Nemeses.offered(rng)
	_order = Boons.DATA.keys()
	for i in range(_order.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var swap: Variant = _order[i]
		_order[i] = _order[j]
		_order[j] = swap
	block(Vector3(1.1, 0.3, 0.8), Vector3(0, 0.15, 0), Color("3c3a40"))
	block(Vector3(0.5, 0.8, 0.4), Vector3(0, 0.7, 0), Color("4b4852"))
	block(Vector3(0.8, 0.12, 0.6), Vector3(0, 1.16, 0), Color("3c3a40"))
	_flame = block(Vector3(0.18, 0.3, 0.18), Vector3(0, 1.4, 0), Color("a24bd6"), 3.0)
	_light.light_color = Color("a24bd6")
	_light.light_energy = 1.4
	_light.omni_range = 6.0
	_light.position.y = 1.7
	add_child(_light)


func can_use(_hero: Fighter) -> bool:
	return enabled and not Tension.fighting and (not offers().is_empty() or not Run.nemesis_charges().is_empty())


func prompt_for(_hero: Fighter) -> String:
	return "Hold to kneel at the shrine"


## Never something you're already carrying.
func offers() -> Array:
	if ritual_only:
		return []
	return _order.filter(func(id: String) -> bool: return not id in Run.boons).slice(0, OFFERS)


func use(hero: Fighter) -> void:
	level.visit_shrine(self, hero)


func accept(id: String) -> void:
	restore_used()
	level.info.shrine_used = true
	level.earn(Run.EXP_DEED, global_position)
	Run.accept_boon(id)
	Sfx.play("learn", self)
	Events.say("%s. The dungeon gains %d Omen." % [Boons.DATA[id].name, Boons.DATA[id].omen], Color("b98ad9"))


## The ritual instead of a boon: Tension poured into the Nemesis.
func call_nemesis(called: String, charge: int, who := -1) -> void:
	restore_used()
	level.info.shrine_used = true
	var feeding := not Run.nemesis.is_empty()
	Run.call_nemesis(called, charge, who)
	Sfx.play("alarm", self, -8.0)
	var hunter: String = Nemeses.SHAPES[Run.nemesis.shape].name
	Events.say(("%s grows stronger. Charge %d." if feeding else "Somewhere below, %s wakes. Charge %d.") % [hunter, Run.nemesis.charge], Lexicon.COLOR.nemesis)


func restore_used() -> void:
	enabled = false
	_flame.visible = false
	_light.visible = false
