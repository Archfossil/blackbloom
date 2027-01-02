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
		"challenge":
			_or_refund(f, id, ClassFeatures.challenge(f))
		"eat_treat":
			_or_refund(f, id, Talents.eat_treat(f))
		"grapple":
			_or_refund(f, id, Grapple.press(f))
		"drink":
			_or_refund(f, id, Alchemy.drink(f))
		"draconic_breath":
			_or_refund(f, id, Heritage.breathe(f))
		"psychic_lance":
			_or_refund(f, id, Heritage.lance(f))
		"acid_spit":
			_or_refund(f, id, Heritage.spit(f))
		"shift_form":
			_or_refund(f, id, Heritage.shift(f))
		"warning_colours", "roar", "mind_grip", "heady_scent", "calming_presence", "pixie_dust", "war_howl", "chant", \
				"alarm_call", "field_surgeon", "storm_trumpet", "firebox", "shadow_step", "death_roll", "darkfire", \
				"cloud_of_darkness", "echo_voice", "mirage", "raptor_pounce", "shell", "prismatic", "eat_honey":
			_or_refund(f, id, Heritage.use(f, id))
		"lay_on_hands":
			_or_refund(f, id, ClassFeatures.lay_on_hands(f))
		"quarry":
			_or_refund(f, id, ClassFeatures.quarry(f))
		"primeval_awareness":
			_or_refund(f, id, Spells.primeval_awareness(f))
		"action_surge":
			_or_refund(f, id, ClassFeatures.action_surge(f))
		"unstoppable":
			_or_refund(f, id, ClassFeatures.unstoppable(f))
		"get_over_here":
			_or_refund(f, id, ClassFeatures.get_over_here(f))
		"refocus":
			_or_refund(f, id, Spells.refocus(f))
		"trick":
			_or_refund(f, id, Tricks.trick(f))
		"read_room":
			_or_refund(f, id, RoomReading.read(f))
		"stern_word":
			_or_refund(f, id, Nerve.stern_word(f))
		"steady_ally":
			_or_refund(f, id, Spells.steady_ally(f))
		"sacred_weapon":
			_or_refund(f, id, Oaths.sacred_weapon(f))
		"channel_divinity":
			_or_refund(f, id, channel(f, channel_pick(f)))
		"destroy_the_profane":
			_or_refund(f, id, Spells.destroy_the_profane(f))
		"warmth_of_home":
			_or_refund(f, id, Spells.warmth_of_home(f))
		"crushing_blow":
			f.add_effect("crushing", 6.0)
		"rain_of_steel":
			f.add_effect("rain_of_steel", 4.0)
		"second_wind":
			f.heal(40.0 + f.feature("battle_stamina") + WarPaths.grim_endurance(f))
			f.stamina = f.max_stamina
			f.exhausted = false
		"brace":
			f.add_effect("brace", 4.0)
		"hand_axe":
			_throw(f, {"type": "Slash", "damage": 22.0, "stagger": 0.7, "speed": 17.0, "color": Color("9aa0a6")})
		"intimidate":
			_intimidate(f)
		"earthshaker":
			for other in FriendlyFire.everyone_within(f, FriendlyFire.BURST[id]):
				FriendlyFire.hurt(f, other, 10.0, 1.1, {}, "Crush")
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
			var found := nearest_trap(f, 10.0, true)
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
		"channel", "draw_bow", "draw_crossbow", "draw_sling":
			if id != "channel" and not f.ranged_mode and not Ammo.has_shot(f):
				Ammo.refused(f)
			f.ranged_mode = not f.ranged_mode and (id == "channel" or f.can_shoot())
		"throw_weapon":
			_or_refund(f, id, Thrown.throw(f))
		"dispel":
			_dispel(f, id)
		"tongues":
			f.add_effect("tongues", 60.0)
		"blink":
			_blink(f)
		"fireball":
			_throw(f, {"type": "Heat", "damage": 18.0, "stagger": 0.7, "speed": 15.0, "effects": {"burn": 4.0}, "blast": FriendlyFire.THROWN[id], "color": Color("ff7a2e")})
		"glyph":
			var ward := Snare.new()
			ward.explosive = true
			f.get_parent().add_child(ward)
			ward.global_position = f.global_position + f.forward() * 0.8
		"mend":
			for friend in to_heal(f, 12.0):
				friend.heal(28.0 + f.feature("divine_healer"))
		"hush":
			for friend in friends_within(f, 30.0):
				friend.add_effect("hushed", 15.0)
		"frost_ring":
			for other in FriendlyFire.everyone_within(f, FriendlyFire.BURST[id]):
				FriendlyFire.hurt(f, other, 8.0, 0.6, {"slowed": 4.0}, "Cold")
		"read_tracks":
			_mark(f, 40.0, false)
		"camouflage":
			f.add_effect("camouflage", 20.0)
		"volley":
			var strike := AreaStrike.new()
			strike.source = f
			f.get_parent().add_child(strike)
			strike.global_position = volley_spot(f)
		"whistler":
			Events.noise.emit(_aim_spot(f, 24.0), 14.0, null)
			Sfx.play("learn", f, -14.0)
		"barbed_arrow":
			_throw(f, {"damage": 14.0, "stagger": 0.35, "speed": 30.0, "effects": {"bleed": 6.0}, "color": Color("c2452d")})
		"field_dressing":
			var worst: Fighter = f
			for friend in to_heal(f, 6.0):
				if friend.hp / friend.max_hp < worst.hp / worst.max_hp:
					worst = friend
			worst.heal(45.0)
			worst.effects.erase("bleed")
		"pinning_shot":
			_throw(f, {"damage": 12.0, "stagger": 0.2, "speed": 30.0, "effects": {"root": 3.0}, "color": Color("9fc08a")})
		"smoke":
			smoke(f)
		"cunning_action", "feint", "first_aid", "throw_grit", "smoke_pellet", "caltrops", "throw_dagger":
			_or_refund(f, id, Exploits.use(f, id))
		"throw_charge":
			_or_refund(f, id, RoguePaths.throw_charge(f))
		"imbue_arrow":
			_or_refund(f, id, RangerPaths.imbue_arrow(f))
		"starfall":
			_or_refund(f, id, RangerPaths.starfall(f))
		"bladesong":
			_or_refund(f, id, ArcanePaths.bladesong(f))
		_ when Spells.known(id):
			_or_refund(f, id, Spells.cast(f, id))


## Smoke: foes within 5m reel, and lose sight of every friend in it.
static func smoke(f: Fighter) -> void:
	for foe in foes_within(f, 5.0):
		foe.stagger(0.9)
	for friend: Fighter in f.get_tree().get_nodes_in_group("fighters"):
		if friend.faction == f.faction and friend.flat_distance(f) < 5.0:
			friend.add_effect("smoked", 3.0)
			_drop_pursuit(f, friend)


static func volley_spot(f: Fighter) -> Vector3:
	return f.target.global_position if is_instance_valid(f.target) else _aim_spot(f, 18.0)


## Which Channel Divinity the button calls on: the one the Cleric chose, or for a hero the AI
## drives, Warmth of Home when two friends near are hurt and Destroy the Profane otherwise.
static func channel(f: Fighter, pick: String) -> String:
	match pick:
		"warmth_of_home":
			return Spells.warmth_of_home(f)
		"preserve_life":
			return Domains.preserve_life(f)
		"guided_strike":
			return Domains.guided_strike(f)
		"radiance_of_the_dawn":
			return Domains.radiance(f)
	return Spells.destroy_the_profane(f)


static func channel_pick(f: Fighter) -> String:
	var pick := String(f.data.get("channel", "destroy_the_profane"))
	var channels: Array = f.data.get("channels", [])
	if f.brain is AllyBrain and (f.brain as AllyBrain).active and channels.size() > 1:
		var hurt := to_heal(f, 9.0).filter(func(h: Fighter) -> bool: return h.hp < h.max_hp * 0.5 or h.needs_help())
		var own := String(channels[1])
		var wanted := false
		match own:
			"warmth_of_home":
				wanted = hurt.size() >= 2
			"preserve_life":
				wanted = not hurt.is_empty()
			"guided_strike":
				wanted = not foes_within(f, 3.0).is_empty()
			"radiance_of_the_dawn":
				wanted = foes_within(f, Domains.REACH).size() >= 2
		return own if wanted else "destroy_the_profane"
	return pick if pick in channels else "destroy_the_profane"


static func foes_within(f: Fighter, radius: float) -> Array[Fighter]:
	var out: Array[Fighter] = []
	for other: Fighter in f.get_tree().get_nodes_in_group("fighters"):
		if other.is_up() and f.is_hostile_to(other) and f.flat_distance(other) <= radius:
			out.append(other)
	return out


static func friends_within(f: Fighter, radius: float) -> Array[Fighter]:
	var out: Array[Fighter] = []
	for other: Fighter in f.get_tree().get_nodes_in_group("fighters"):
		if other.is_up() and other.faction == f.faction and f.flat_distance(other) <= radius:
			out.append(other)
	return out


## Friends standing or fallen: healing gets the fallen up.
static func to_heal(f: Fighter, radius: float) -> Array[Fighter]:
	var out: Array[Fighter] = []
	for other: Fighter in f.get_tree().get_nodes_in_group("fighters"):
		if (other.is_up() or other.needs_help()) and other.faction == f.faction and f.flat_distance(other) <= radius:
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


static func _or_refund(f: Fighter, id: String, problem: String) -> void:
	if not problem.is_empty():
		_refund(f, id, problem)
	else:
		Alchemy.cast(f, id)  # a Reagent at the belt


static func _refund(f: Fighter, id: String, why: String) -> void:
	f.cooldowns[id] = 0.5
	Events.say(why)


static func _mark(f: Fighter, radius: float, traps := true) -> void:
	var found := 0
	for foe in foes_within(f, radius):
		if not foe.has_effect("marked"):
			found += 1
		foe.add_effect("marked", 90.0)
	for trap: Trap in f.get_tree().get_nodes_in_group("traps"):
		if traps and trap.armed and not trap.spotted and trap.global_position.distance_to(f.global_position) < radius:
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


static func _dispel(f: Fighter, id: String) -> void:
	var count := 0
	for trap: Trap in f.get_tree().get_nodes_in_group("traps"):
		if trap.armed and trap.is_ward() and trap.global_position.distance_to(f.global_position) < 16.0:
			trap.disable()
			count += 1
	if count:
		Events.say("%d ward%s unmade" % [count, "" if count == 1 else "s"], Color("9a5bd0"))
	else:
		_refund(f, id, "No wards nearby")


static func _blink(f: Fighter) -> void:
	var dir := f.intent.move.normalized() if f.intent.move.length() > 0.2 else f.forward()
	var from := f.global_position + Vector3.UP * 0.8
	var hit := f.get_world_3d().direct_space_state.intersect_ray(
		PhysicsRayQueryParameters3D.create(from, from + dir * 6.5, 1))
	var reach := maxf(from.distance_to(hit.position) - 0.6, 0.0) if hit else 6.0
	f.global_position += dir * minf(reach, 6.0)


## The floor under the crosshair, or under the first wall in the way.
static func _aim_spot(f: Fighter, reach: float) -> Vector3:
	var from := f.chest()
	var end := from + f.aim_direction() * reach
	if not is_instance_valid(f.target) and f.intent.aim != Vector3.INF and from.distance_to(f.intent.aim) < reach:
		end = f.intent.aim
	var hit := f.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, end, 1))
	if hit:
		end = hit.position + hit.normal * 0.5
	return Vector3(end.x, f.global_position.y, end.z)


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
	Projectile.launch(f, spec)
