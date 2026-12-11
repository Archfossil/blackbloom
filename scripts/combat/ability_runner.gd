class_name AbilityRunner
## What every non-attack ability actually does. Attack-type specials live in Abilities.DATA.


static func fire(f: Fighter, id: String) -> void:
	var spec: Dictionary = Abilities.DATA[id]
	if spec.has("noise"):
		Events.noise.emit(f.global_position, spec.noise, f)
	match id:
		"war_cry":
			f.add_effect("stalwart", 8.0)
			for foe in foes_within(f, 14.0):
				if foe.brain:
					foe.brain.taunt(f, 8.0)
		"second_wind":
			f.heal(40.0)
			f.stamina = f.max_stamina
			f.exhausted = false
		"brace":
			f.add_effect("brace", 4.0)
		"hand_axe":
			_throw(f, {"damage": 22.0, "stagger": 0.7, "speed": 17.0, "color": Color("9aa0a6")})
		"intimidate":
			_intimidate(f)
		"earthshaker":
			for foe in foes_within(f, 5.0):
				foe.take_damage(10.0, f)
				foe.stagger(1.1)
				foe.attacked_by.emit(f)
		"rescue":
			_rescue(f)
		"smash_trap":
			var trap := nearest_trap(f, 4.0, false)
			if trap:
				trap.disable()
				Events.say("%s wrecks the %s" % [f.display_name, trap.label()])
			else:
				_refund(f, id, "No trap within reach")
		"mark":
			_mark(f, 22.0)
		"disarm":
			var found := nearest_trap(f, 3.5, true)
			if found:
				found.disable()
				Events.say("%s disarmed" % found.label().capitalize(), Color("9fc08a"))
			else:
				_refund(f, id, "No spotted trap within reach")
		"vanish":
			f.add_effect("vanish", 6.0)
			_drop_pursuit(f, f)
		"pebble":
			_toss_pebble(f)
		"snare":
			var snare := Snare.new()
			f.get_parent().add_child(snare)
			snare.global_position = f.global_position + f.forward() * 0.6
		"throwing_knife":
			_throw(f, {"damage": 11.0, "stagger": 0.25, "speed": 22.0, "unaware_mult": 3.0, "color": Color("c8ccd0")})
		"sleep_dart":
			_throw(f, {"damage": 1.0, "stagger": 0.6, "speed": 20.0, "sleep": true, "color": Color("7fb6c9")})
		"smoke":
			for foe in foes_within(f, 5.0):
				foe.stagger(0.9)
			for friend: Fighter in f.get_tree().get_nodes_in_group("fighters"):
				if friend.faction == f.faction and friend.flat_distance(f) < 5.0:
					friend.add_effect("smoked", 3.0)
					_drop_pursuit(f, friend)


static func foes_within(f: Fighter, radius: float) -> Array[Fighter]:
	var out: Array[Fighter] = []
	for other: Fighter in f.get_tree().get_nodes_in_group("fighters"):
		if other.is_up() and f.is_hostile_to(other) and f.flat_distance(other) <= radius:
			out.append(other)
	return out


static func nearest_trap(f: Fighter, radius: float, spotted_only: bool) -> Trap:
	var best: Trap = null
	var best_d := radius
	for trap: Trap in f.get_tree().get_nodes_in_group("traps"):
		if not trap.armed or (spotted_only and not trap.spotted):
			continue
		var d := trap.global_position.distance_to(f.global_position)
		if d <= best_d:
			best = trap
			best_d = d
	return best


static func _refund(f: Fighter, id: String, why: String) -> void:
	f.cooldowns[id] = 0.5
	Events.say(why)


static func _mark(f: Fighter, radius: float) -> void:
	var found := 0
	for foe in foes_within(f, radius):
		if not foe.has_effect("marked"):
			found += 1
		foe.add_effect("marked", 90.0)
	for trap: Trap in f.get_tree().get_nodes_in_group("traps"):
		if trap.armed and not trap.spotted and trap.global_position.distance_to(f.global_position) < radius:
			trap.spot()
			found += 1
	Events.say("%d new threat%s cased" % [found, "" if found == 1 else "s"] if found else "Nothing new here")


static func _intimidate(f: Fighter) -> void:
	var fled := 0
	for foe in foes_within(f, 8.0):
		var courage: float = foe.data.courage * (0.35 + 0.65 * foe.hp / foe.max_hp)
		if foe.brain and courage < 0.2 + float(f.data.might) * 0.07:
			foe.brain.flee()
			fled += 1
	if fled:
		Tension.add(Tension.INTIMIDATE, "Foes driven off")
		Events.say("%d break and run" % fled, Color("e0913a"))


## Charge to your partner: shield both, and drag their attackers onto you.
static func _rescue(f: Fighter) -> void:
	f.add_effect("stalwart", 6.0)
	f.add_effect("rushing", 2.5)
	for friend: Fighter in f.get_tree().get_nodes_in_group("fighters"):
		if friend != f and friend.faction == f.faction and friend.is_up():
			friend.add_effect("stalwart", 6.0)
			for foe in foes_within(friend, 7.0):
				if foe.brain and not foe.is_unaware():
					foe.brain.taunt(f, 5.0)


static func _toss_pebble(f: Fighter) -> void:
	var from := f.chest()
	var spot := f.global_position + f.forward() * 9.0
	var hit := f.get_world_3d().direct_space_state.intersect_ray(
		PhysicsRayQueryParameters3D.create(from, Vector3(spot.x, from.y, spot.z), 1))
	if hit:
		spot = hit.position - f.forward() * 0.6
	spot.y = f.global_position.y
	Sfx.play("tick", f)
	Events.noise.emit(spot, 11.0, null)


static func _drop_pursuit(f: Fighter, friend: Fighter) -> void:
	for foe in foes_within(f, 40.0):
		if foe.brain:
			foe.brain.lose_track_of(friend)


static func _throw(f: Fighter, spec: Dictionary) -> void:
	var p := Projectile.new()
	p.source = f
	p.spec = spec
	p.direction = f.forward()
	if is_instance_valid(f.target):
		p.direction = (f.target.chest() - f.chest()).normalized()
	elif f.intent.face.length() > 0.1:
		p.direction = f.intent.face.normalized()
	f.get_parent().add_child(p)
	p.global_position = f.chest() + p.direction * 0.5
