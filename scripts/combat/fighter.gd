class_name Fighter
extends CharacterBody3D
## One body in the world: hero or denizen. Reads an Intent, runs the combat state machine,
## and never asks who is driving it.

signal died(fighter: Fighter)
signal attacked_by(source: Fighter)

enum State { FREE, WINDUP, RECOVER, PARRY, CAST, DODGE, STAGGER, DOWNED, DEAD }
enum Result { MISS, HIT, BLOCKED, PARRIED, DODGED, GUARD_BROKEN }
enum Faction { PARTY, DENIZEN }

# --- Tuning: the feel of combat lives here ---
const WALK_SPEED := 3.4
const SPRINT_SPEED := 5.7
const CROUCH_SPEED := 1.9
const STANCE_SPEED := 2.7
const PARRY_WINDOW := 0.24        ## press heavy this late before impact, guard matching
const PARRY_STAGGER := 1.25
const DODGE_TIME := 0.42
const DODGE_SPEED := 8.2
const DODGE_COST := 18.0
const IFRAMES := Vector2(0.04, 0.32)
const FEINT_COST := 8.0
const FEINT_UNTIL := 0.7          ## a heavy can be feinted for this share of its wind-up
const BLOCK_ARC := 150.0
const HEAVY_CHIP := 0.15
const STAMINA_REGEN := 20.0
const REGEN_DELAY := 0.8
const EXHAUSTED_UNTIL := 0.35     ## once empty, stays exhausted until this share refills
const AMBUSH_MULT := 2.5
const BUFFER_TIME := 0.35
const CHAIN_AT := 0.45            ## share of recovery after which the next swing may start
const MAX_CHAIN := 3
const BLEED_OUT := 40.0
const FRIENDLY_FIRE := false      ## the white sheet wants this on eventually

var id := ""
var data := {}
var weapon := {}
var faction := Faction.DENIZEN
var display_name := ""

var hp := 100.0
var max_hp := 100.0
var stamina := 100.0
var max_stamina := 100.0
var exhausted := false
var damage_mult := 1.0

var state := State.FREE
var state_time := 0.0
var intent := Intent.new()
var guard := Dir.TOP
var target: Fighter              ## locked opponent. Having one puts you in combat stance.
var attack: Attack
var ranged_mode := false         ## bow drawn or staff channelling: shoots, but can't block
var crouched := false
var brain: Node                  ## set by whichever brain drives this body, may be null
var specials: Array = []
var abilities: Array = []
var cooldowns := {}              ## ability id -> seconds left
var effects := {}                ## effect name -> seconds left
var pacified := false            ## resolved without killing: no longer a threat or a target
var bleed_out := BLEED_OUT
var revive_progress := 0.0

var rig: Rig
var lantern: OmniLight3D

var _stagger_length := 0.0
var _casting := ""
var _dodge_dir := Vector3.ZERO
var _regen_wait := 0.0
var _buffer := ""
var _buffer_time := 0.0
var _buffer_index := 0
var _chain := 0
var _step_distance := 0.0
var _wound_tick := 0.0


static func spawn(p_id: String, p_data: Dictionary, p_faction: Faction) -> Fighter:
	var f := Fighter.new()
	f.id = p_id
	f.name = p_id.to_pascal_case()
	f.data = p_data
	f.faction = p_faction
	f.display_name = p_data.name
	f.weapon = Weapons.DATA[p_data.weapon]
	f.max_hp = p_data.hp
	f.hp = f.max_hp
	f.max_stamina = p_data.stamina
	f.stamina = f.max_stamina
	f.specials = p_data.get("specials", [])
	f.abilities = p_data.get("abilities", [])
	return f


func _ready() -> void:
	add_to_group("fighters")
	collision_layer = 4
	collision_mask = 1
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.34
	capsule.height = 1.7
	shape.shape = capsule
	shape.position.y = 0.86
	add_child(shape)
	rig = Rig.new()
	rig.setup(data.look, data.weapon)
	add_child(rig)
	if faction == Faction.PARTY:
		lantern = OmniLight3D.new()
		lantern.light_color = Color("ffb469")
		lantern.omni_range = 9.0
		lantern.light_energy = 1.5
		lantern.shadow_enabled = true
		lantern.position = Vector3(-0.35, 2.1, -0.7)
		add_child(lantern)


func _physics_process(delta: float) -> void:
	_tick_timers(delta)
	state_time += delta
	if is_up():
		_read_intent()
	match state:
		State.WINDUP:
			if state_time >= attack.windup:
				_resolve_attack()
		State.RECOVER:
			if state_time >= attack.recover:
				_chain = 0
				_enter(State.FREE)
		State.PARRY:
			if state_time >= 0.34:
				_enter(State.FREE)
		State.CAST:
			if state_time >= float(Abilities.DATA[_casting].get("cast", 0.3)):
				_enter(State.FREE)
				AbilityRunner.fire(self, _casting)
		State.DODGE:
			if state_time >= DODGE_TIME:
				_enter(State.FREE)
		State.STAGGER:
			if state_time >= _stagger_length:
				_enter(State.FREE)
		State.DOWNED:
			bleed_out -= delta
			if bleed_out <= 0.0:
				_die()
	_consume_buffer()
	_move(delta)
	_update_lantern(delta)
	rig.pose(self, delta)
	intent.clear()


# --- Queries ---

func is_up() -> bool:
	return state != State.DOWNED and state != State.DEAD


func in_stance() -> bool:
	return is_up() and is_instance_valid(target) and target.is_up()


func is_hostile_to(other: Fighter) -> bool:
	return other.faction != faction and not pacified and not other.pacified


func has_effect(effect: String) -> bool:
	return effects.get(effect, 0.0) > 0.0


func is_unaware() -> bool:
	return has_effect("sleep") or (brain != null and brain.has_method("is_unaware") and brain.is_unaware())


func forward() -> Vector3:
	return -global_transform.basis.z


func chest() -> Vector3:
	return global_position + Vector3.UP * (0.75 if crouched else 1.25)


func time_to_impact() -> float:
	return attack.windup - state_time if state == State.WINDUP else INF


func flat_distance(other: Fighter) -> float:
	var d := other.global_position - global_position
	d.y = 0.0
	return d.length()


func can_see(point: Vector3) -> bool:
	var query := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 1.5, point, 1)
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()


## 0 = a shadow, 1 = standing under a torch with the lantern out. Denizens use this to spot you.
func visibility() -> float:
	if has_effect("vanish") or has_effect("smoked"):
		return 0.0
	var hidden := 0.45 if has_effect("camouflage") else 1.0
	var light := 0.3
	for torch: Torch in get_tree().get_nodes_in_group("torches"):
		if torch.lit:
			var d := torch.global_position.distance_to(global_position + Vector3.UP)
			light = maxf(light, 1.0 - d / 8.0)
	if lantern and not crouched:
		light = maxf(light, 0.75)
	if crouched:
		light *= 0.5
	return clampf(light * hidden, 0.08, 1.0)


func can_shoot() -> bool:
	return weapon.has("ranged")


## Where a shot or throw goes: the locked target, else the crosshair, else straight ahead.
func aim_direction() -> Vector3:
	if is_instance_valid(target):
		return chest().direction_to(target.chest())
	if intent.aim != Vector3.INF:
		return chest().direction_to(intent.aim)
	return forward()


func make_noise(radius: float) -> void:
	Events.noise.emit(global_position, radius * (0.35 if has_effect("hushed") else 1.0), self)


func cooldown_left(ability: String) -> float:
	return cooldowns.get(ability, 0.0)


# --- Driving ---

func _read_intent() -> void:
	crouched = intent.crouch and not in_stance() and state in [State.FREE, State.CAST] and not intent.sprint
	if intent.guard >= 0 and state != State.STAGGER and state != State.WINDUP:
		guard = intent.guard
	if intent.dodge:
		# B during a heavy wind-up is a feint.
		if state == State.WINDUP and attack.heavy and attack.special_name.is_empty() \
				and state_time < attack.windup * FEINT_UNTIL:
			_spend(FEINT_COST)
			_buffer = ""
			_enter(State.FREE)
			return
		_buffer_action("dodge")
	if intent.heavy:
		if not _try_parry():
			_buffer_action("heavy")
	elif intent.light:
		_buffer_action("light")
	if intent.special >= 0:
		_buffer_action("special", intent.special)
	if intent.ability >= 0:
		_buffer_action("ability", intent.ability)


func _buffer_action(action: String, index := 0) -> void:
	_buffer = action
	_buffer_index = index
	_buffer_time = BUFFER_TIME


func _consume_buffer() -> void:
	if _buffer.is_empty() or not is_up() or has_effect("sleep"):
		return
	var chaining := state == State.RECOVER and state_time >= attack.recover * CHAIN_AT
	if state != State.FREE and not chaining:
		return
	var action := _buffer
	if chaining and _chain >= MAX_CHAIN and action in ["light", "heavy"]:
		return
	_buffer = ""
	match action:
		"light", "heavy":
			begin_attack(action == "heavy")
		"dodge":
			_begin_dodge()
		"special":
			if _buffer_index < specials.size():
				use_ability(specials[_buffer_index])
		"ability":
			if _buffer_index < abilities.size():
				use_ability(abilities[_buffer_index])


func begin_attack(heavy: bool) -> void:
	if ranged_mode and not in_stance():
		guard = Dir.TOP
	elif not in_stance() and faction == Faction.PARTY:
		# Unlocked flurries alternate sides so mashing still looks like swordplay.
		guard = Dir.RIGHT if _chain % 2 == 0 else Dir.LEFT
	# Exhausted fighters can only manage slow, weak lights.
	var really_heavy := heavy and not exhausted
	var next := Attack.from_shot(weapon, guard, really_heavy) if ranged_mode else Attack.from_weapon(weapon, guard, really_heavy)
	var numbers: Dictionary = weapon.ranged if ranged_mode else weapon
	if exhausted:
		next.windup *= 1.35
		next.damage *= 0.7
	_spend((numbers.heavy if really_heavy else numbers.light).stamina)
	_chain += 1
	if _chain > 1 and not really_heavy:
		next.windup *= 0.88
	_start(next)


func use_ability(ability: String) -> bool:
	var spec: Dictionary = Abilities.DATA[ability]
	if cooldown_left(ability) > 0.0:
		return false
	if spec.stamina > 0.0 and (exhausted or stamina < spec.stamina * 0.5):
		return false
	_spend(spec.stamina)
	cooldowns[ability] = spec.cooldown
	if spec.has("attack"):
		var block: Dictionary = spec.attack.duplicate()
		block["name"] = spec.name
		_start(Attack.from_special(block, guard))
	else:
		_casting = ability
		_enter(State.CAST)
	return true


func _start(next: Attack) -> void:
	attack = next
	attack.damage *= damage_mult
	effects.erase("vanish")
	_enter(State.WINDUP)
	Sfx.play("swing", self, -16.0)


func _begin_dodge() -> void:
	if exhausted:
		return
	_spend(DODGE_COST)
	_dodge_dir = intent.move.normalized() if intent.move.length() > 0.2 else -forward()
	_chain = 0
	_enter(State.DODGE)


func _try_parry() -> bool:
	if ranged_mode or not in_stance() or not (state == State.FREE or state == State.RECOVER):
		return false
	for other: Fighter in get_tree().get_nodes_in_group("fighters"):
		if not other.is_hostile_to(self) or other.state != State.WINDUP or other.attack.unblockable:
			continue
		if other.time_to_impact() <= PARRY_WINDOW and Dir.mirror(other.attack.dir) == guard \
				and flat_distance(other) <= other.attack.reach + 0.8 and _faces(other, BLOCK_ARC):
			_enter(State.PARRY)
			return true
	return false


# --- Hitting and being hit ---

func _resolve_attack() -> void:
	var swing := attack
	_enter(State.RECOVER)
	if swing.ranged:
		make_noise(swing.shot.noise)
		Projectile.loose(self, swing)
		return
	make_noise(7.0)
	if swing.wide and _clangs_on_wall(swing):
		swing.damage *= 0.4
		swing.recover += 0.45
		swing.max_targets = 1
		Sfx.play("block", self)
	var victims: Array[Fighter] = []
	for other: Fighter in get_tree().get_nodes_in_group("fighters"):
		if other == self or not other.is_up():
			continue
		if other.faction == faction and not FRIENDLY_FIRE:
			continue
		if other.pacified and other != target:
			continue
		if flat_distance(other) <= swing.reach + 0.3 and (swing.arc >= 360.0 or _faces(other, swing.arc)) \
				and can_see(other.chest()):
			victims.append(other)
	victims.sort_custom(func(a: Fighter, b: Fighter) -> bool:
		if a == target or b == target:
			return a == target and b != target
		return flat_distance(a) < flat_distance(b))
	for i in mini(victims.size(), swing.max_targets):
		var victim := victims[i]
		var result := victim.receive_attack(self, swing)
		Events.hit_resolved.emit(self, victim, result, victim.chest())
		if result == Result.PARRIED:
			stagger(PARRY_STAGGER)
			return
		if result == Result.BLOCKED:
			swing.recover += 0.12
			return  # a solid block stops the whole sweep


func _clangs_on_wall(swing: Attack) -> bool:
	if swing.arc >= 360.0:
		return false
	var side := global_transform.basis.x * (-1.0 if swing.dir == Dir.LEFT else 1.0)
	var query := PhysicsRayQueryParameters3D.create(chest(), chest() + side * float(weapon.side_space), 1)
	return not get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func receive_attack(source: Fighter, swing: Attack) -> Result:
	if not is_up():
		return Result.MISS
	if state == State.DODGE and state_time >= IFRAMES.x and state_time <= IFRAMES.y:
		return Result.DODGED
	var caught_unaware := is_unaware()
	attacked_by.emit(source)
	var matches := Dir.mirror(swing.dir) == guard and _faces(source, BLOCK_ARC)
	if state == State.PARRY and matches and not swing.unblockable:
		stamina = minf(stamina + 20.0, max_stamina)
		Sfx.play("parry", self, -4.0)
		make_noise(13.0)
		return Result.PARRIED
	if not caught_unaware and _can_block(source, swing, matches):
		_spend(swing.damage * 0.8 * float(weapon.block_cost))
		Sfx.play("block", self)
		make_noise(12.0)
		if exhausted:
			take_damage(swing.damage * 0.5, source)
			stagger(1.0)
			return Result.GUARD_BROKEN
		if swing.heavy:
			take_damage(swing.damage * HEAVY_CHIP, source)
		return Result.BLOCKED
	var damage := swing.damage
	if caught_unaware:
		if swing.ambush and not data.get("elite", false):
			damage = max_hp * 5.0
		else:
			damage *= 4.0 if swing.ambush else AMBUSH_MULT
	elif swing.ambush and state == State.STAGGER:
		damage *= 2.5
	effects.erase("sleep")
	take_damage(damage, source)
	Sfx.play("hit", self)
	if is_up() and not (state == State.WINDUP and attack.armored):
		stagger(swing.stagger)
	if swing.knockback > 0.0:
		velocity += source.global_position.direction_to(global_position) * swing.knockback
	return Result.HIT


func _can_block(source: Fighter, swing: Attack, matches: bool) -> bool:
	if swing.unblockable or not (state == State.FREE or state == State.PARRY):
		return false
	if has_effect("brace"):
		return _faces(source, 220.0)
	return matches and in_stance() and not ranged_mode


func take_damage(amount: float, _source: Fighter = null) -> void:
	if not is_up():
		return
	amount *= 1.0 - float(data.get("armor", 0.0))
	if has_effect("stalwart"):
		amount *= 0.67
	if has_effect("exposed"):
		amount *= 1.25
	hp -= amount
	rig.flash()
	if hp > 0.0:
		return
	hp = 0.0
	if faction == Faction.PARTY:
		bleed_out = BLEED_OUT
		revive_progress = 0.0
		target = null
		_enter(State.DOWNED)
		Events.fighter_downed.emit(self)
	else:
		_die()


func stagger(seconds: float) -> void:
	if not is_up():
		return
	_stagger_length = seconds
	_chain = 0
	_buffer = ""
	_enter(State.STAGGER)


func revive(share := 0.35) -> void:
	hp = max_hp * share
	stamina = max_stamina * 0.5
	exhausted = false
	_enter(State.FREE)


func heal(amount: float) -> void:
	if is_up():
		hp = minf(hp + amount, max_hp)


func add_effect(effect: String, seconds: float) -> void:
	effects[effect] = maxf(effects.get(effect, 0.0), seconds)


func _die() -> void:
	hp = 0.0
	target = null
	_enter(State.DEAD)
	collision_layer = 0
	if lantern:
		lantern.visible = false
	died.emit(self)
	Events.fighter_died.emit(self)


## Leave play without dying. Never freed mid-level, so nobody is left holding a dead reference.
func retire() -> void:
	visible = false
	remove_from_group("fighters")
	set_deferred("process_mode", Node.PROCESS_MODE_DISABLED)
	collision_layer = 0


func _spend(amount: float) -> void:
	if amount <= 0.0:
		return
	stamina -= amount
	_regen_wait = REGEN_DELAY
	if stamina <= 0.0:
		stamina = 0.0
		exhausted = true


func _enter(next: State) -> void:
	state = next
	state_time = 0.0


func _faces(other: Fighter, arc: float) -> bool:
	var to := other.global_position - global_position
	to.y = 0.0
	if to.length() < 0.35:
		return true
	return forward().dot(to.normalized()) >= cos(deg_to_rad(arc * 0.5))


# --- Bodies in motion ---

func _tick_timers(delta: float) -> void:
	for bag: Dictionary in [effects, cooldowns]:
		for key: String in bag.keys():
			bag[key] -= delta
			if bag[key] <= 0.0:
				bag.erase(key)
	_buffer_time -= delta
	if _buffer_time <= 0.0:
		_buffer = ""
	_regen_wait -= delta
	if _regen_wait <= 0.0 and is_up():
		stamina = minf(stamina + STAMINA_REGEN * delta, max_stamina)
	if exhausted and stamina >= max_stamina * EXHAUSTED_UNTIL:
		exhausted = false
	if (has_effect("burn") or has_effect("bleed")) and is_up() and not pacified:
		_wound_tick -= delta
		if _wound_tick <= 0.0:
			_wound_tick = 0.5
			take_damage(2.0)
	if target != null and (not is_instance_valid(target) or not target.is_up()):
		target = null


func _move(delta: float) -> void:
	var wish := Vector3.ZERO
	var sprinting := false
	match state:
		State.FREE, State.PARRY:
			var speed := WALK_SPEED
			if crouched:
				speed = CROUCH_SPEED
			elif in_stance():
				speed = STANCE_SPEED
			if intent.sprint and not exhausted and intent.move.length() > 0.5:
				speed = SPRINT_SPEED
				sprinting = true
			if has_effect("rushing"):
				speed *= 1.5
			wish = intent.move.limit_length() * speed * float(data.speed)
		State.WINDUP:
			wish = intent.move.limit_length() * 0.9
			if attack.ranged:
				wish *= 1.3  # shooting on the move, slowly
			elif is_instance_valid(target):
				if flat_distance(target) > attack.reach * 0.75 and state_time > attack.windup * 0.35:
					wish = global_position.direction_to(target.global_position) * attack.drive
			elif state_time > attack.windup * 0.5:
				wish = forward() * attack.drive * 0.5
		State.DODGE:
			wish = _dodge_dir * DODGE_SPEED * (1.0 - 0.7 * state_time / DODGE_TIME)
		State.CAST, State.RECOVER:
			wish = intent.move.limit_length() * 0.8
	if has_effect("slowed"):
		wish *= 0.5
	if has_effect("root") or has_effect("sleep"):
		wish = Vector3.ZERO
	if is_up():
		wish += _separation()
	var accel := 60.0 if state == State.DODGE else 20.0
	velocity.x = move_toward(velocity.x, wish.x, accel * delta)
	velocity.z = move_toward(velocity.z, wish.z, accel * delta)
	velocity.y = -0.5 if is_on_floor() else velocity.y - 20.0 * delta
	move_and_slide()
	if is_up():
		_turn(delta)
		_footsteps(delta, sprinting)


func _turn(delta: float) -> void:
	if state == State.STAGGER or has_effect("sleep"):
		return
	var look := Vector3.ZERO
	var rate := 9.0
	if is_instance_valid(target) and not intent.sprint:
		look = target.global_position - global_position
		rate = 4.0 if state == State.WINDUP else 12.0
	elif intent.face.length() > 0.1:
		look = intent.face
	elif state == State.FREE and intent.move.length() > 0.1:
		look = intent.move
	look.y = 0.0
	if look.length() < 0.05:
		return
	rotation.y = rotate_toward(rotation.y, atan2(-look.x, -look.z), rate * delta)


## Soft shoving instead of body collision, so nobody gets wedged in a corridor.
func _separation() -> Vector3:
	var push := Vector3.ZERO
	for other: Fighter in get_tree().get_nodes_in_group("fighters"):
		if other == self or not other.is_up():
			continue
		var away := global_position - other.global_position
		away.y = 0.0
		var d := away.length()
		if d < 0.95:
			var dir := away / d if d > 0.01 else Vector3.RIGHT.rotated(Vector3.UP, float(get_index()))
			push += dir * (0.95 - d) * 6.0
	return push.limit_length(2.5)


func _footsteps(delta: float, sprinting: bool) -> void:
	_step_distance += Vector2(velocity.x, velocity.z).length() * delta
	if _step_distance < 1.7:
		return
	_step_distance = 0.0
	if faction == Faction.PARTY:
		var radius := 1.0 if crouched else (9.0 if sprinting else 4.5)
		make_noise(radius * float(data.noise))


func _update_lantern(delta: float) -> void:
	if lantern == null or state == State.DEAD:
		return
	# Crouching hoods the lantern: harder to see with, harder to be seen by.
	var hooded := crouched or has_effect("vanish")
	var k := 1.0 - exp(-6.0 * delta)
	var energy := 0.35 if hooded else 1.5 * (1.0 - Tension.value * 0.004)
	lantern.light_energy = lerpf(lantern.light_energy, energy, k)
	lantern.omni_range = lerpf(lantern.omni_range, 4.5 if hooded else 9.0, k)
