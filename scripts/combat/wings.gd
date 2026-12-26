class_name Wings
## A griffon's flight, adapted: the game has no flying, so it circles high over its prey, out of reach, then
## dives. Landed, it fights on the ground for a few seconds and can be hit; then it climbs again. Lose a
## quarter of its health in one landing and a wing is broken: it fights on the ground from then on.
## Its body stays on the ground below, where its shadow is; only the rig rises. Aloft it takes no harm
## and nobody bumps into it. On a guest's screen it's a puppet: the host decides all of this.

const HEIGHT := 6.0               ## metres up, circling
const CIRCLE := 7.0               ## how far out from its prey it circles
const CLIMB := 4.0                ## metres a second, up or down
const DIVE_EVERY := Vector2(5.0, 8.0)
const DOWN_FOR := 4.0             ## seconds on the ground after a dive
const LANDS_WITHIN := 2.0         ## a dive ends this near its prey
const BROKEN_SHARE := 0.25        ## of its health, lost in one landing, breaks a wing


static func flies(f: Fighter) -> bool:
	return f.data.get("flies", false) and not f.get_meta("grounded", false)


## Out of reach: nothing it can be hit by gets up there.
static func aloft(f: Fighter) -> bool:
	return f.get_meta("aloft", false)


## Its turn, while it can still fly. True if the flight took the turn; false: fight on the ground as usual.
static func fly(f: Fighter, foe: Fighter, delta: float) -> bool:
	if not flies(f):
		return false
	if not f.has_meta("aloft"):
		_take_off(f, f.rng.randf_range(DIVE_EVERY.x, DIVE_EVERY.y) * 0.5)
	var t: float = f.get_meta("wing_t", 0.0) - delta
	f.set_meta("wing_t", t)
	if not aloft(f):
		if float(f.get_meta("landed_hp", f.hp)) - f.hp >= f.max_hp * BROKEN_SHARE:
			_break(f)
			return false
		if t <= 0.0:
			_take_off(f, f.rng.randf_range(DIVE_EVERY.x, DIVE_EVERY.y))
		else:
			_lift(f, 0.0, delta)
			return false
	var to := foe.global_position - f.global_position
	to.y = 0.0
	if t > 0.0:
		# Circle: hold off at CIRCLE, going round.
		var out := -to.normalized() if to.length() > 0.1 else Vector3.FORWARD
		var goal := foe.global_position + out.rotated(Vector3.UP, 0.6) * CIRCLE
		var step := goal - f.global_position
		step.y = 0.0
		f.intent.move = step.normalized() if step.length() > 0.5 else Vector3.ZERO
		f.intent.sprint = false
		f.intent.face = to
		_lift(f, HEIGHT, delta)
		return true
	# Dive: straight at it, dropping as it closes.
	f.intent.move = to.normalized()
	f.intent.sprint = true
	f.intent.face = to
	_lift(f, minf(HEIGHT, to.length() * 0.6), delta * 2.0)
	if to.length() <= LANDS_WITHIN:
		_land(f)
	return true


static func _take_off(f: Fighter, wait: float) -> void:
	f.set_meta("aloft", true)
	f.set_meta("wing_t", wait)
	if not f.has_meta("layer"):
		f.set_meta("layer", f.collision_layer)
	f.collision_layer = 0


static func _land(f: Fighter) -> void:
	f.set_meta("aloft", false)
	f.set_meta("wing_t", DOWN_FOR)
	f.set_meta("landed_hp", f.hp)
	f.collision_layer = int(f.get_meta("layer", f.collision_layer))
	if f.rig:
		f.rig.position.y = 0.0
	Events.say("The griffon drops out of the sky!", Color("e0913a"))


static func _break(f: Fighter) -> void:
	f.set_meta("grounded", true)
	f.set_meta("aloft", false)
	f.collision_layer = int(f.get_meta("layer", f.collision_layer))
	if f.rig:
		f.rig.position.y = 0.0
	Events.say("A wing hangs broken: the griffon can't get back up", Color("9fc08a"))


static func _lift(f: Fighter, height: float, delta: float) -> void:
	if f.rig:
		f.rig.position.y = move_toward(f.rig.position.y, height, CLIMB * delta)
