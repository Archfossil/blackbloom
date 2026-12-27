class_name LiftCage
extends Interactable
## The cage at the head of a shaft. It goes down, once, loudly, with whoever stands in it, to the sump
## below; a ladder climbs back. `down` false: this is the ladder at the bottom.

const GATHER := 4.0               ## who's close enough to be in the cage with you
const CLANK := 16.0

var down := true
var level: NodeLevel
var there := Transform3D.IDENTITY ## where it lets you off, in global space


func _build() -> void:
	radius = 2.2
	if down:
		for x in [-1.0, 1.0]:
			for z in [-1.0, 1.0]:
				block(Vector3(0.1, 2.6, 0.1), Vector3(x, 1.3, z), Color("3a3a3c"))
		block(Vector3(2.1, 0.1, 2.1), Vector3(0, 0.05, 0), Color("4a3a28"))
		block(Vector3(2.1, 0.1, 2.1), Vector3(0, 2.6, 0), Color("3a3a3c"))
		post(0.03, 0.03, 6.0, Vector3(0, 5.6, 0), Color("6a6a6a"))  # the cable
	else:
		hold_seconds = 3.0
		for x in [-0.3, 0.3]:
			block(Vector3(0.08, 6.4, 0.08), Vector3(x, 3.2, -0.2), Color("4a3a28"))
		for i in 12:
			block(Vector3(0.6, 0.06, 0.06), Vector3(0, 0.4 + 0.5 * i, -0.2), Color("4a3a28"))


func can_use(hero: Fighter) -> bool:
	return super(hero) and not (down and Tension.fighting)


func prompt_for(_hero: Fighter) -> String:
	return "Ride the cage down the shaft" if down else "Hold to climb the ladder"


func use(_hero: Fighter) -> void:
	if level == null:
		return
	var riders: Array[Fighter] = []
	for f in level.party_fighters():
		if f.carried_by == null and f.global_position.distance_to(global_position) < (GATHER if down else 8.0):
			riders.append(f)
	for i in riders.size():
		var at := there.origin + there.basis * Vector3((i % 3 - 1) * 0.9, 0.05, -0.9 * (i / 3))
		riders[i].global_position = at
		riders[i].velocity = Vector3.ZERO
	Events.noise.emit(global_position, CLANK, null)
	Events.noise.emit(there.origin, CLANK, null)
	Sfx.play("block", self)
	if down:
		enabled = false
		Events.say("The cage drops with a shriek of cable and slams into the sump.", Color("c8b090"))
