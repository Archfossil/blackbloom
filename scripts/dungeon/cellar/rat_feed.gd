class_name RatFeed
extends Interactable
## The cold cellar's rats would rather eat than fight. While they're only wary, food thrown into the
## far corner sends them off through a crack in the wall. No roll: it's what they want.

var level: CellarLevel
var pack: Pack


func _build() -> void:
	radius = 3.4
	hold_seconds = 1.2


func can_use(hero: Fighter) -> bool:
	return pack != null and not pack.bloodthirsty and pack.state in [Pack.State.CALM, Pack.State.WARY] \
		and not pack.active_members().is_empty() and super(hero)


func prompt_for(_hero: Fighter) -> String:
	return "Hold to throw the rats some food"


func use(_hero: Fighter) -> void:
	enabled = false
	for member in pack.active_members():
		member.brain.flee()
	pack.state = Pack.State.GONE
	Run.shift_standing("rat", 5.0)
	Events.say("The rats fall on the food, then slip away through a crack in the wall", Color("9fc08a"))
	level._check_secured()
