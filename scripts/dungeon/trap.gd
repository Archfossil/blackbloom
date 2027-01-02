class_name Trap
extends Interactable
## Hidden until someone with a good eye gets close, or the room is cased.
## Once spotted, anyone can hold interact to disarm it safely; how long depends on the hero.
## TRIPWIRE rings bells, SPIKES hurt, WARD explodes. LINTEL, PIT and FROST belong to the Harrow Barrow:
## the lintel falls on you, the floor opens under you, the frost sleeps until the Tension is high.
## SNARE and SPORES belong to Fernhollow: a loop of root grabs your ankle and drags you down, and spore
## pods burst on whoever brushes them, once the Tension is high enough to open them.

enum Kind { TRIPWIRE, SPIKES, WARD, LINTEL, PIT, FROST, SNARE, SPORES }

const LABEL: Array[String] = ["tripwire", "spike plate", "warding glyph", "rotten lintel", "false floor", "frost glyph", "root snare", "spore pods"]
## Which of a hero's three disarm times applies.
const SKILL: Array[int] = [0, 1, 2, 1, 1, 2, 0, 1]
const VERB: Array[String] = ["disarm", "disarm", "disarm", "prop up", "plank over", "scrape out", "cut", "burst"]
const DONE: Array[String] = ["disarmed", "disarmed", "disarmed", "propped up", "planked over", "scraped out", "cut", "burst, out of reach"]
const SIZE: Array[Vector2] = [Vector2(3.0, 0.35), Vector2(1.5, 1.5), Vector2(1.7, 1.7), Vector2(3.0, 0.8), Vector2(1.9, 1.9), Vector2(2.6, 1.2),
	Vector2(2.8, 0.6), Vector2(2.4, 1.6)]
const COLOR: Array[Color] = [Color("a89c7c"), Color("8c8f94"), Color("9a5bd0"), Color("b0a48c"), Color("8a6a44"), Color("8fd6f0"),
	Color("6a5232"), Color("a3c45a")]

const GLOW: Array[float] = [1.4, 0.12, 0.5, 0.1, 0.1, 0.6, 0.15, 0.5]   ## a whole plate lit like a wire turns into a white slab

const SPRINT_SIGHT := 0.35

var kind := Kind.TRIPWIRE
var armed := true
var spotted := false


func net_extra() -> Array:
	return [armed, spotted]


func net_apply_extra(extra: Array) -> void:
	if extra[1] and not spotted:
		spot()
	armed = extra[0]

var _mesh := MeshInstance3D.new()
var _mat := StandardMaterial3D.new()


func label() -> String:
	return LABEL[kind]


func is_ward() -> bool:
	return kind == Kind.WARD or kind == Kind.FROST


## Frost glyphs and spore pods only wake with the dungeon.
func asleep() -> bool:
	return (kind == Kind.FROST or kind == Kind.SPORES) and Tension.tier() < Tension.Tier.BLOODTHIRSTY


func can_use(_hero: Fighter) -> bool:
	return armed and spotted


## Scouts are quick with anything, mages with wards.
func seconds_for(hero: Fighter) -> float:
	return hero.data.disarm[SKILL[kind]] / hero.vigour()


func prompt_for(_hero: Fighter) -> String:
	return "Hold to %s the %s" % [VERB[kind], label()]


func use(_hero: Fighter) -> void:
	disable()
	var level := owning_level()
	if level:
		level.earn(Run.EXP_DEED, global_position)
	Sfx.play("tick", self)
	Events.say("%s %s" % [label().capitalize(), DONE[kind]], Color("9fc08a"))


func _build() -> void:
	add_to_group("traps")
	radius = 2.5
	var box := BoxMesh.new()
	box.size = Vector3(SIZE[kind].x, 0.015, 0.02 if kind == Kind.TRIPWIRE else SIZE[kind].y)
	_mesh.mesh = box
	_mesh.position.y = 0.22 if kind == Kind.TRIPWIRE else 0.012
	_mat.albedo_color = COLOR[kind].darkened(0.65)
	_mat.emission = COLOR[kind]
	_mesh.material_override = _mat
	add_child(_mesh)


func _physics_process(_delta: float) -> void:
	if not armed:
		return
	for fighter: Fighter in get_tree().get_nodes_in_group("fighters"):
		if fighter.faction != Fighter.Faction.PARTY or not fighter.is_up():
			continue
		# AI heroes step over traps: only a human can blunder into one. Sent ahead, they point them out.
		if not looks_out(fighter):
			continue
		var at := to_local(fighter.global_position)
		if not spotted and at.length() < sight(fighter) and fighter.can_see(global_position + Vector3.UP * 0.3):
			spot()
			Events.say("%s spots %s %s" % [fighter.display_name, "some" if label().ends_with("s") else "a", label()], COLOR[kind])
		if fighter.brain is AllyBrain and fighter.brain.active or asleep():
			continue
		if fighter.state != Fighter.State.DODGE and absf(at.x) < SIZE[kind].x * 0.5 and absf(at.z) < SIZE[kind].y * 0.5 + 0.15:
			_spring(fighter)
			return


## Does this hero point things out? You do, and so does an AI hero you send ahead.
static func looks_out(hero: Fighter) -> bool:
	return not (hero.brain is AllyBrain and hero.brain.active and hero.brain.order != Squad.Order.FORWARD)


## How near this hero has to be to notice a trap. Good light helps; haste, exhaustion and dread don't.
static func sight(hero: Fighter) -> float:
	var light := hero.sees_by()
	if light == Run.Light.DARK and Talents.has(hero, "skulker"):
		light = Run.Light.TORCH  # Skulker: Keensense
	light = Heritage.trap_light(hero, light)  # Darkvision, Heightened Senses
	return float(hero.data.get("spot_traps", 0.0)) * hero.vigour() * float(Run.TRAP_SIGHT[light]) * (SPRINT_SIGHT if hero.sprinting else 1.0)


func spot() -> void:
	spotted = true
	_mat.albedo_color = COLOR[kind]
	_mat.emission_enabled = true
	_mat.emission_energy_multiplier = GLOW[kind]


func disable() -> void:
	armed = false
	_mesh.visible = false


func _spring(victim: Fighter) -> void:
	disable()
	Tension.add(Tension.TRAP, "A trap springs")
	match kind:
		Kind.TRIPWIRE:
			Run.omen += 1
			Events.say("Bells clatter in the dark. The dungeon gains Omen.", COLOR[kind])
			Sfx.play("parry", self)
			Events.noise.emit(global_position, 30.0, null)
		Kind.SPIKES:
			Events.say("Spikes!", Color("c2452d"))
			victim.take_damage(Talents.trap_hurt(victim, 28.0))
			victim.stagger(0.8 * Talents.nimble(victim))
			Events.noise.emit(global_position, 9.0, null)
		Kind.LINTEL:
			Events.say("The lintel comes down!", Color("c2452d"))
			Sfx.play("block", self)
			victim.take_damage(Talents.trap_hurt(victim, 36.0), null, "Crush")
			victim.stagger(1.2 * Talents.nimble(victim))
			Events.noise.emit(global_position, 24.0, null)
		Kind.PIT:
			Events.say("%s goes through the floor!" % victim.display_name, Color("c2452d"))
			victim.take_damage(Enchants.falls(victim, Materials.falls(victim, Talents.trap_hurt(victim, 28.0))), null, "Crush")  # Windweave; Featherlight
			victim.stagger(0.8 * Talents.nimble(victim))
			victim.add_effect("root", 3.0 * Talents.nimble(victim))
			Events.noise.emit(global_position, 9.0, null)
		Kind.FROST:
			Events.say("The glyph wakes, and the air freezes", COLOR[kind])
			Sfx.play("alarm", self)
			Events.noise.emit(global_position, 18.0, null)
			for fighter: Fighter in get_tree().get_nodes_in_group("fighters"):
				if fighter.global_position.distance_to(global_position) < 3.0:
					fighter.take_damage(Talents.trap_hurt(fighter, 56.0), null, "Cold")
					fighter.add_effect("slowed", 5.0 * Talents.nimble(fighter))
		Kind.SNARE:
			Events.say("A root whips round %s's ankle and drags them down!" % victim.display_name, Color("c2452d"))
			victim.take_damage(Talents.trap_hurt(victim, 14.0), null, "Crush")
			victim.stagger(1.0 * Talents.nimble(victim))
			victim.add_effect("root", 4.0 * Talents.nimble(victim))
			Events.noise.emit(global_position, 9.0, null)
		Kind.SPORES:
			Events.say("The pods burst. Black spores fill the air", COLOR[kind])
			Sfx.play("alarm", self, -6.0)
			Events.noise.emit(global_position, 12.0, null)
			for fighter: Fighter in get_tree().get_nodes_in_group("fighters"):
				if fighter.global_position.distance_to(global_position) < 3.5:
					if Alchemy.neutralizes(fighter):
						continue
					fighter.take_damage(Talents.trap_hurt(fighter, 30.0), null, "Poison")
					fighter.add_effect("slowed", 6.0 * Talents.nimble(fighter))
					fighter.add_effect("poison", 6.0 * Talents.nimble(fighter))
		Kind.WARD:
			Events.say("The ward bursts", COLOR[kind])
			Sfx.play("alarm", self)
			Events.noise.emit(global_position, 18.0, null)
			for fighter: Fighter in get_tree().get_nodes_in_group("fighters"):
				if fighter.global_position.distance_to(global_position) < 3.5:
					fighter.take_damage(Talents.trap_hurt(fighter, 24.0))
					fighter.stagger(1.0 * Talents.nimble(fighter))
