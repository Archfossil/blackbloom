extends Node
## Headless checks for every system in the slice.
##   godot --headless --fixed-fps 60 --path . res://tests/test_suite.tscn
## Exit code is the number of failures.

var fails := 0
var checks := 0


func _ready() -> void:
	# Never touch the player's real save from a test.
	var real_save := ""
	if FileAccess.file_exists(Run.LEXICON_PATH):
		real_save = FileAccess.get_file_as_string(Run.LEXICON_PATH)
	_test_map()
	_test_stitcher()
	_test_lexicon()
	_test_tension()
	await _test_combat()
	_test_parley_rules()
	await _test_levels()
	await _test_stealth()
	await _test_escape()
	await _test_ranged()
	await _test_traps()
	await _test_retreat()
	await _test_parley_in_level()
	await _test_screens()
	if real_save.is_empty():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Run.LEXICON_PATH))
	else:
		var f := FileAccess.open(Run.LEXICON_PATH, FileAccess.WRITE)
		f.store_string(real_save)
	print("\n%d checks, %d failed" % [checks, fails])
	get_tree().quit(fails)


func check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		print("  FAIL  ", what)


func section(title: String) -> void:
	print("== ", title)


func ticks(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


# --- Pure logic ---

func _test_map() -> void:
	section("node chart")
	for map_seed in 300:
		var map := DungeonMap.generate(map_seed, 1 + map_seed % 5)
		var seen := {0: true}
		var queue: Array = [0]
		while not queue.is_empty():
			for next: int in map.nodes[queue.pop_back()].links:
				if not seen.has(next):
					seen[next] = true
					queue.append(next)
		check(seen.size() == map.nodes.size(), "seed %d: every node reachable" % map_seed)
		check(map.nodes[-1].kind == "gate", "seed %d ends at a gate" % map_seed)
		check(map.nodes.any(func(n: Dictionary) -> bool: return n.kind == "camp"), "seed %d has a camp" % map_seed)
	check(DungeonMap.generate(5, 1).nodes.size() == 5, "first map is surface + 4 nodes")
	check(str(DungeonMap.generate(9, 2).nodes) == str(DungeonMap.generate(9, 2).nodes), "same seed, same map")


func _test_stitcher() -> void:
	section("tile stitching")
	var orders := {}
	for s in 400:
		var rng := RandomNumberGenerator.new()
		rng.seed = s
		var length := 3 + s % 4
		var camp := s % 3 == 0
		var tiles := Stitcher.plan(rng, length, camp)
		check(tiles.size() >= length, "seed %d reaches length %d" % [s, length])
		for i in range(1, mini(length, tiles.size())):
			var a := Stitcher.door(tiles[i - 1], tiles[i - 1].exit)
			var b := Stitcher.door(tiles[i], tiles[i].entry)
			check(a.origin.distance_to(b.origin) < 0.01, "seed %d: doors %d meet" % [s, i])
			check(a.basis.z.dot(b.basis.z) < -0.99, "seed %d: doors %d face each other" % [s, i])
		for i in tiles.size():
			for j in range(i + 1, tiles.size()):
				check(not tiles[i].box.grow(-0.2).intersects(tiles[j].box.grow(-0.2)), "seed %d: %d and %d overlap" % [s, i, j])
		if length == 3 and not camp:
			var names := PackedStringArray()
			for i in 3:
				names.append(tiles[i].path.get_file().get_basename())
			orders[">".join(names)] = true
	check(orders.size() == 6, "all 6 orders of the 3 tiles turn up (saw %d)" % orders.size())


func _test_lexicon() -> void:
	section("languages")
	var lex := Lexicon.new()
	var rng := RandomNumberGenerator.new()
	for race: String in ["goblin", "orc"]:
		var forms := {}
		for word: String in Lexicon.vocabulary(race):
			forms[Lexicon.foreign(race, word)] = word
		var size := Lexicon.vocabulary(race).size()
		print("  %s: %d words, %d distinct foreign forms" % [race, size, forms.size()])
		check(forms.size() >= size - 3, "%s words rarely collide" % race)
		var line: String = ParleyLines.LINES[race].proud[0]
		var before := lex.grasp(race, line)
		lex.learn(race, 5, rng, line)
		check(lex.grasp(race, line) > before, "learning from a %s line helps read it" % race)
		check(lex.learn(race, 999, rng).size() > 0 and is_equal_approx(lex.fluency(race), 1.0), "%s can be mastered" % race)
		check(not "[color" in lex.render(race, line), "fluent %s reads as English" % race)
	lex.save_to("user://test_lexicon.json")
	var copy := Lexicon.new()
	copy.load_from("user://test_lexicon.json")
	check(copy.known.hash() == lex.known.hash(), "lexicon survives saving")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_lexicon.json"))


func _test_tension() -> void:
	section("tension")
	Tension.reset(0.0)
	check(Tension.tier() == 0 and Tension.parley_possible(), "starts dormant")
	Tension.add(60.0)
	check(Tension.tier() == Tension.Tier.BLOODTHIRSTY and Tension.attackers_per_target() == 2, "60 is bloodthirsty, two may attack")
	Tension.add(500.0)
	check(Tension.value == 100.0 and not Tension.parley_possible(), "caps at 100, no more talking")
	Tension.reset()


# --- Combat ---

func _arena() -> Node3D:
	var arena := Node3D.new()
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(60, 1, 60)
	shape.shape = box
	shape.position.y = -0.5
	body.add_child(shape)
	arena.add_child(body)
	add_child(arena)
	return arena


func _duelists(arena: Node3D, gap := 1.8) -> Array[Fighter]:
	var a := Fighter.spawn("warrior", Characters.DATA.warrior, Fighter.Faction.PARTY)
	var b := Fighter.spawn("orc_raider", Enemies.DATA.orc_raider, Fighter.Faction.DENIZEN)
	arena.add_child(a)
	arena.add_child(b)
	a.global_position = Vector3(0, 0.02, 0)
	b.global_position = Vector3(0, 0.02, -gap)
	b.rotation.y = PI
	a.target = b
	b.target = a
	return [a, b]


func _test_combat() -> void:
	section("four-direction combat")
	var seen: Array = []
	var on_hit := func(_a: Node3D, _v: Node3D, result: int, _p: Vector3) -> void: seen.append(result)
	Events.hit_resolved.connect(on_hit)
	for dir in Dir.ALL:
		for guard in Dir.ALL:
			for heavy: bool in [false, true]:
				var arena := _arena()
				var pair := _duelists(arena)
				await ticks(3)
				seen.clear()
				pair[0].guard = dir
				pair[1].guard = guard
				var hp := pair[1].hp
				pair[0].intent.heavy = heavy
				pair[0].intent.light = not heavy
				await ticks(80)
				var should_block := Dir.mirror(dir) == guard
				var label := "%s %s into %s guard" % ["heavy" if heavy else "light", Dir.NAME[dir], Dir.NAME[guard]]
				check(seen.size() == 1, label + " resolves once (got %d)" % seen.size())
				if not seen.is_empty():
					check(seen[0] == (Fighter.Result.BLOCKED if should_block else Fighter.Result.HIT), label + " -> %d" % seen[0])
				if should_block and not heavy:
					check(pair[1].hp == hp, label + " does no damage")
				if not should_block:
					check(pair[1].hp < hp - 5.0, label + " hurts")
				arena.free()
	# Parry
	var arena := _arena()
	var pair := _duelists(arena)
	await ticks(3)
	seen.clear()
	pair[1].guard = Dir.LEFT
	pair[0].guard = Dir.RIGHT
	pair[1].intent.heavy = true
	await ticks(2)
	while pair[1].time_to_impact() > 0.12:
		await ticks(1)
	pair[0].intent.heavy = true
	await ticks(14)
	check(seen == [Fighter.Result.PARRIED], "late matching heavy parries: %s" % str(seen))
	check(pair[1].state == Fighter.State.STAGGER, "parried attacker staggers")
	check(pair[0].hp == pair[0].max_hp, "parry takes no damage")
	arena.free()
	# Dodge
	arena = _arena()
	pair = _duelists(arena)
	await ticks(3)
	seen.clear()
	pair[1].guard = Dir.TOP
	pair[0].guard = Dir.LOW
	pair[1].intent.heavy = true
	await ticks(2)
	while pair[1].time_to_impact() > 0.14:
		await ticks(1)
	pair[0].intent.dodge = true
	pair[0].intent.move = Vector3.RIGHT
	await ticks(20)
	check(pair[0].hp == pair[0].max_hp, "dodge avoids the blow")
	arena.free()
	# Feint
	arena = _arena()
	pair = _duelists(arena)
	await ticks(3)
	pair[0].intent.heavy = true
	await ticks(10)
	pair[0].intent.dodge = true
	await ticks(2)
	check(pair[0].state == Fighter.State.FREE, "B cancels a heavy wind-up")
	# Unblockable
	seen.clear()
	for dir in Dir.ALL:
		pair[1].guard = dir
	pair[0].guard = Dir.TOP
	pair[1].guard = Dir.TOP
	pair[0].intent.special = 0
	await ticks(40)
	check(seen == [Fighter.Result.HIT], "shield bash goes through a matching guard: %s" % str(seen))
	arena.free()
	# Every ability runs (blink, disarm and friends included)
	for hero: String in Characters.DATA:
		for i in 8:
			arena = _arena()
			pair = _duelists(arena, 3.5)
			pair[0].free()
			var me := Fighter.spawn(hero, Characters.DATA[hero], Fighter.Faction.PARTY)
			arena.add_child(me)
			me.target = pair[1]
			await ticks(2)
			me.intent.ability = i
			await ticks(90)
			check(me.cooldowns.has(me.abilities[i]) or me.abilities[i] in ["disarm", "smash_trap", "dispel"], "%s ability %s fires" % [hero, me.abilities[i]])
			arena.free()
	Events.hit_resolved.disconnect(on_hit)


# --- Parley ---

func _test_parley_rules() -> void:
	section("parley odds (1000 talks each)")
	Run.start("scout", 1)
	for fluent: bool in [false, true]:
		for hero_id: String in ["scout", "warrior"]:
			for race: String in ["goblin", "orc"]:
				var tally := {"passage": 0, "fled": 0, "walked_away": 0, "hostile": 0}
				for i in 1000:
					Run.lexicon.known = {"goblin": {}, "orc": {}}
					Run.coins = 40
					Tension.reset()
					var rng := RandomNumberGenerator.new()
					rng.seed = i
					if fluent:
						Run.lexicon.learn(race, 999, rng)
					var s := _fake_session(hero_id, race, rng)
					while not s.over:
						s.choose(_sensible_choice(s, rng))
					tally[s.get_meta("how")] += 1
					s.hero.free()
					s.pack.members[0].free()
				print("  %s to %s, %s: %s" % [hero_id, race, "fluent" if fluent else "no words", str(tally)])
				if fluent and hero_id == "scout":
					check(tally.passage > 600, "a fluent scout usually talks past %ss" % race)
				if not fluent and hero_id == "warrior":
					check(tally.passage < 600, "a warrior with no words often fails with %ss" % race)
	Run.lexicon.known = {"goblin": {}, "orc": {}}


func _fake_session(hero_id: String, race: String, rng: RandomNumberGenerator) -> ParleySession:
	var hero := Fighter.spawn(hero_id, Characters.DATA[hero_id], Fighter.Faction.PARTY)
	var enemy: String = {"goblin": "goblin_cutter", "orc": "orc_raider"}[race]
	var foe := Fighter.spawn(enemy, Enemies.DATA[enemy], Fighter.Faction.DENIZEN)
	var pack := FakePack.new()
	pack.race = race
	pack.disposition = rng.randf_range(-20, 20) - (10 if race == "orc" else 0) - Tension.disposition_penalty()
	pack.members = [foe]
	var s := ParleySession.new(pack, hero, rng)
	var weak: WeakRef = weakref(s)
	s.ended.connect(func(how: String) -> void: weak.get_ref().set_meta("how", how))
	return s


func _sensible_choice(s: ParleySession, rng: RandomNumberGenerator) -> String:
	if s.disposition >= 25.0 or s.patience <= 1:
		return "passage"
	if not s.mood_is_clear():
		return ["flatter", "reassure", "story", "learn"][rng.randi_range(0, 3)]
	var best: String = {"proud": "flatter", "greedy": "tribute", "nervous": "reassure", "curious": "story"}[s.mood]
	return best if s.can_choose(best) else "learn"


class FakePack extends Pack:
	func end_parley(_how: String) -> void:
		pass


# --- Whole levels ---

func _level(map_seed: int, kind: String, approach: int, chain := 4, threat := 3) -> NodeLevel:
	Run.start("scout", map_seed)
	Run.approach = approach as Run.Approach
	var level := NodeLevel.new()
	level.setup({"id": 1, "name": "Test", "kind": kind, "seed": map_seed, "chain": chain, "threat": threat, "race": "goblin" if map_seed % 2 else "orc"})
	add_child(level)
	while not level.ready_to_play:
		await get_tree().physics_frame
	return level


func _test_levels() -> void:
	section("built levels")
	for s in 12:
		var kind: String = ["den", "crossing", "cache", "camp", "gate"][s % 5]
		var level := await _level(100 + s, kind, Run.Approach.CASE, 3 + s % 3)
		var gate: DungeonDoor
		for thing in get_tree().get_nodes_in_group("interactables"):
			if thing is DungeonDoor and thing.kind == DungeonDoor.Kind.EXIT:
				gate = thing
		check(gate != null, "seed %d has a way out" % s)
		var from := level.heroes[0].global_position
		var path := NavigationServer3D.map_get_path(level.get_world_3d().navigation_map, from, gate.global_position, true)
		var reach := path[-1].distance_to(gate.global_position) if not path.is_empty() else INF
		check(reach < 1.2, "seed %d: exit reachable on foot (ends %.1fm short)" % [s, reach])
		check(level.enemies_left() > 0, "seed %d has denizens" % s)
		await ticks(30)
		for f: Fighter in get_tree().get_nodes_in_group("fighters"):
			check(absf(f.global_position.y) < 0.6, "seed %d: %s stands on the floor (y=%.2f)" % [s, f.name, f.global_position.y])
		check(level.phase == NodeLevel.Phase.CASING, "seed %d: arriving unseen keeps the casing phase" % s)
		print("  %s: %d tiles, %d packs, %d denizens, %d traps" % [kind, level.tiles.size(), level.packs.size(), level.enemies_left(), get_tree().get_nodes_in_group("traps").size()])
		level.free()


func _test_stealth() -> void:
	section("stealth")
	var level := await _level(7, "den", Run.Approach.CASE)
	var hero := level.player.fighter
	hero.crouched = false
	var upright := hero.visibility()
	hero.crouched = true
	check(hero.visibility() < upright * 0.7, "crouching hides you (%.2f -> %.2f)" % [upright, hero.visibility()])
	hero.add_effect("vanish", 1.0)
	check(hero.visibility() == 0.0, "vanish hides you completely")
	# A silent, unwitnessed kill must not raise the alarm.
	var pack := level.packs[0]
	for extra in pack.members.slice(1):
		extra.retire()
		extra.pacified = true
	for other in level.packs.slice(1):
		for m in other.members:
			m.retire()
			m.pacified = true
	var foe := pack.members[0]
	foe.brain.patrol.clear()
	hero.effects.clear()
	hero.global_position = foe.global_position - foe.forward() * 1.3
	hero.rotation.y = foe.rotation.y
	foe.brain._wait = 99.0
	hero.intent.special = 1
	await ticks(45)
	check(foe.state == Fighter.State.DEAD, "Cutthroat kills an unaware foe from behind (hp %.0f, mood %d)" % [foe.hp, foe.brain.mood])
	check(not level.went_loud, "and nobody hears about it")
	check(level.phase == NodeLevel.Phase.SECURED, "killing the last one secures the node")
	level.free()


func _archer(arena: Node3D, hero: String, gap: float) -> Array[Fighter]:
	var pair := _duelists(arena, gap)
	pair[0].free()
	var me := Fighter.spawn(hero, Characters.DATA[hero], Fighter.Faction.PARTY)
	arena.add_child(me)
	me.global_position = Vector3(0, 0.02, 0)
	me.target = pair[1]
	pair[1].target = me
	return [me, pair[1]]


func _test_ranged() -> void:
	section("mage and ranger")
	var seen: Array = []
	var on_hit := func(_a: Node3D, _v: Node3D, result: int, _p: Vector3) -> void: seen.append(result)
	Events.hit_resolved.connect(on_hit)
	for hero: String in ["mage", "ranger"]:
		for dir in Dir.ALL:
			for guard in Dir.ALL:
				var arena := _arena()
				var pair := _archer(arena, hero, 8.0)
				await ticks(3)
				pair[0].intent.special = 0
				await ticks(20)
				check(pair[0].ranged_mode, "%s: X switches to ranged" % hero)
				pair[0].guard = dir
				pair[1].guard = guard
				seen.clear()
				var hp := pair[1].hp
				pair[0].intent.light = true
				await ticks(75)
				var label := "%s %s shot into %s guard" % [hero, Dir.NAME[dir], Dir.NAME[guard]]
				var blocked := hero == "ranger" and Dir.mirror(dir) == guard
				check(seen == [Fighter.Result.BLOCKED if blocked else Fighter.Result.HIT], label + ": %s" % str(seen))
				check((pair[1].hp == hp) == blocked, label + " damage")
				arena.free()
	# No guard in ranged mode, guard back in melee.
	for ranged: bool in [true, false]:
		var arena := _arena()
		var pair := _archer(arena, "mage", 1.8)
		pair[0].ranged_mode = ranged
		await ticks(3)
		pair[0].guard = Dir.TOP
		pair[1].guard = Dir.TOP
		seen.clear()
		pair[1].intent.light = true
		await ticks(60)
		check(seen == [Fighter.Result.HIT if ranged else Fighter.Result.BLOCKED], "mage %s block while %s" % ["can't" if ranged else "can", "channelling" if ranged else "in melee"])
		arena.free()
	# Riders
	for row: Array in [["mage", Dir.TOP, "burn"], ["mage", Dir.LEFT, "slowed"], ["ranger", Dir.LOW, "slowed"]]:
		var arena := _arena()
		var pair := _archer(arena, row[0], 6.0)
		pair[0].ranged_mode = true
		await ticks(3)
		pair[0].guard = row[1]
		pair[0].intent.light = true
		await ticks(55)
		check(pair[1].has_effect(row[2]), "%s %s shot leaves %s" % [row[0], Dir.NAME[row[1]], row[2]])
		arena.free()
	# Unlocked shots follow the crosshair.
	var range_arena := _arena()
	var duo := _archer(range_arena, "ranger", 8.0)
	duo[0].ranged_mode = true
	duo[0].target = null
	duo[0].rotation.y = 1.0
	duo[1].guard = Dir.LOW
	await ticks(3)
	seen.clear()
	duo[0].intent.light = true
	for i in 70:
		duo[0].intent.aim = duo[1].chest()
		duo[0].intent.face = Vector3.FORWARD
		await ticks(1)
	check(seen == [Fighter.Result.HIT], "free aim hits what the crosshair is on: %s" % str(seen))
	range_arena.free()
	Events.hit_resolved.disconnect(on_hit)


func _test_traps() -> void:
	section("disarming traps")
	var level := await _level(102, "cache", Run.Approach.CASE)
	for foe: Fighter in get_tree().get_nodes_in_group("fighters"):
		if foe.faction == Fighter.Faction.DENIZEN:
			foe.pacified = true
			foe.retire()
	var me := level.player.fighter
	check(not level._traps.is_empty(), "there are traps to test")
	var trap := level._traps[0]
	var before := Tension.value
	me.global_position = trap.global_position + trap.global_transform.basis.z * 1.4
	await ticks(10)
	check(trap.spotted, "the scout spots it")
	check("disarm" in level.player.prompt, "and is told how to disarm it: '%s'" % level.player.prompt)
	Input.action_press("interact")
	await ticks(30)
	check(trap.armed, "disarming takes a moment")
	await ticks(60)
	Input.action_release("interact")
	check(not trap.armed, "holding interact disarms it")
	me.global_position = trap.global_position
	await ticks(10)
	check(me.hp == me.max_hp and Tension.value - before < 2.0, "walking over it is now safe")
	level.free()


func _test_retreat() -> void:
	section("retreat and returning")
	Run.start("warrior", 5)
	var info := {"id": 1, "name": "Test", "kind": "den", "seed": 777, "chain": 4, "threat": 4, "race": "goblin"}
	var level := await _enter(info)
	var total := level.enemies_left()
	var entrance: DungeonDoor
	for thing in get_tree().get_nodes_in_group("interactables"):
		if thing is DungeonDoor and thing.kind == DungeonDoor.Kind.ENTRANCE:
			entrance = thing
	check(entrance != null and entrance.can_use(level.player.fighter), "there is a way back")
	level.packs[0].members[0]._die()
	var left := level.enemies_left()
	check(left == total - 1, "one fewer")
	level.packs[-1].turn_hostile(level.heroes[0])
	level.heroes[1].take_damage(9999.0)
	await ticks(3)
	var used := 0
	for prop in level._props:
		prop.restore_used()
		used += 1
	var tension := Tension.value
	var out: Array = []
	level.retreated.connect(func(secured: bool) -> void: out.append(secured))
	entrance.use(level.heroes[0])
	await ticks(45)
	check(out == [false], "you can fall back mid-fight")
	check(Tension.value > tension + Tension.RETREAT - 1.0, "it costs Tension")
	check(Run.party[1].alive and Run.party[1].hp > 0.0, "the fallen are dragged out alive")
	level.free()
	Tension.add(60.0)  # a changed dungeon must not reshuffle a node you've already seen
	level = await _enter(info)
	check(level.enemies_left() == left, "the dead stay dead (%d, expected %d)" % [level.enemies_left(), left])
	check(level._props.size() == used and level._props.all(func(p: Interactable) -> bool: return not p.enabled), "opened chests stay open")
	level.free()
	Tension.reset()


func _enter(info: Dictionary) -> NodeLevel:
	var level := NodeLevel.new()
	level.setup(info)
	add_child(level)
	while not level.ready_to_play:
		await get_tree().physics_frame
	return level


func _test_escape() -> void:
	section("breaking away")
	var level := await _level(33, "den", Run.Approach.CASE)
	var pack := level.packs[0]
	pack.turn_hostile(level.player.fighter)
	await ticks(2)
	check(Tension.fighting, "a pack on your heels counts as a fight")
	for hero in level.heroes:
		hero.add_effect("smoked", 60.0)  # unlike vanish, attacking does not end it
	await ticks(60 * 20)
	check(not Tension.fighting, "once they lose you, it isn't")
	check(level.enemies_left() > 0, "they're still out there")
	level.free()


func _test_parley_in_level() -> void:
	section("parley inside a level")
	var talk := await _level(21, "den", Run.Approach.CASE)
	var window := ParleyWindow.new()
	talk.parley_requested.connect(func(s: ParleySession) -> void: window.session = s)
	var speaker := talk.player.fighter
	talk.start_parley(talk.packs[0], speaker)
	add_child(window)
	await ticks(2)
	speaker.take_damage(9999.0)
	await ticks(90)
	check(talk.player.enabled and not is_instance_valid(window), "losing the speaker ends the talk and returns control")
	talk.free()
	for how: String in ["passage", "fled", "walked_away", "hostile"]:
		var level := await _level(21, "den", Run.Approach.CASE)
		var pack := level.packs[0]
		var sessions: Array = []
		level.parley_requested.connect(func(s: ParleySession) -> void: sessions.append(s))
		level.start_parley(pack, level.player.fighter)
		check(sessions.size() == 1 and not level.player.enabled, "talking takes the controls")
		var count := pack.active_members().size()
		sessions[0]._finish(how)
		await ticks(5)
		check(level.player.enabled, "%s gives them back" % how)
		match how:
			"passage", "fled":
				check(count > 0 and pack.active_members().is_empty(), "%s resolves the pack" % how)
				check(not level.went_loud, "%s stays quiet" % how)
			"hostile":
				check(level.phase == NodeLevel.Phase.LOUD, "a failed talk goes loud")
		await ticks(30)
		level.free()


func _test_screens() -> void:
	section("screens and input")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(3)
	check_fills(main._ui.get_child(0), "title")
	main.show_controls()
	await ticks(3)
	check_fills(main._ui.get_child(0), "controls")
	main.choose_hero()
	await ticks(2)
	check(main._ui.get_child(0).buttons.size() == Characters.DATA.size() + 2, "every hero is on offer, plus Random and Back")
	main.choose_partner("mage")
	await ticks(2)
	# B steps back one screen at a time, and stops at the title.
	await _tap_b()
	check(main._ui.get_child(0).heading == "Who are you?", "B goes back from partner to hero")
	await _tap_b()
	check(main._ui.get_child(0).heading == "The Black Bloom", "B goes back from hero to title")
	await _tap_b()
	check(main._ui.get_child(0).heading == "The Black Bloom", "B on the title does nothing")
	for i in 30:
		main.choose_hero()
		_press_random(main)
		check(main._ui.get_child(0).heading.begins_with("Who goes with the "), "Random hero leads on to the partner")
		_press_random(main)
		check(main._ui.get_child(0) is MapScreen and Run.party.size() == 2 and Run.party[0].id != Run.party[1].id, "Random partner starts a run with two different heroes")
	main.show_controls()
	await ticks(2)
	await _tap_b()
	check(main._ui.get_child(0).heading == "The Black Bloom", "B closes the controls page")
	main.begin("warrior", 4)
	await ticks(5)
	var chart: MapScreen = main._ui.get_child(0)
	check(chart is MapScreen, "the node chart opens")
	check_fills(chart, "node chart")
	for n in Run.map.nodes:
		check(Rect2(Vector2.ZERO, chart.size).has_point(chart._at(n.id)), "chart node %d is on screen" % n.id)
	await _tap("interact")
	while main._level == null or not main._level.ready_to_play:
		await ticks(1)
	var level: NodeLevel = main._level
	check_fills(main._ui.get_child(0), "HUD")
	check(level.player.fighter.id == "warrior", "you drive who you picked")
	var start := level.player.fighter.global_position
	Input.action_press("move_forward")
	await ticks(40)
	Input.action_release("move_forward")
	check(level.player.fighter.global_position.distance_to(start) > 1.0, "the stick moves you")
	await _tap("swap_hero")
	check(level.player.fighter.id == "scout", "View swaps hero")
	var was_crouched := level.player.crouching
	await _tap("crouch")
	await ticks(2)
	check(level.player.fighter.crouched != was_crouched, "R3 toggles crouch")
	# Lock on to something put right in front of us.
	var foe := level.packs[0].members[0]
	var me := level.player.fighter
	foe.global_position = me.global_position + Vector3.FORWARD.rotated(Vector3.UP, level.player.camera.yaw) * 2.2
	Input.action_press("lock_on")
	await ticks(4)
	check(level.player.locked and me.target != null, "LT locks on")
	Input.action_press("aim_down")
	await ticks(3)
	check(me.guard == Dir.LOW, "right stick down sets the low guard")
	Input.action_release("aim_down")
	await _tap("light")
	await ticks(1)
	check(me.state == Fighter.State.WINDUP and me.attack.dir == Dir.LOW and not me.attack.heavy, "RB throws a light from that guard")
	await ticks(60)
	Input.action_press("modifier")
	await _tap("ability_up")
	Input.action_release("modifier")
	await ticks(50)
	check(me.cooldowns.has(me.abilities[4]), "LB + D-Pad up uses the fifth ability")
	Input.action_release("lock_on")
	main.pause()
	await ticks(2)
	check(get_tree().paused, "pause pauses")
	var resting := me.state
	await _tap_b()
	check(not get_tree().paused and main._pause_menu == null, "B closes the pause menu")
	check(me.state == resting and me.state != Fighter.State.DODGE, "and that press doesn't make you dodge")
	for wanted: bool in [true, false]:
		await _tap_button(JOY_BUTTON_START)
		check(get_tree().paused == wanted, "Menu button pauses and resumes")
	for wanted: bool in [true, false]:
		await _tap_key(KEY_ESCAPE)
		check(get_tree().paused == wanted, "Esc pauses and resumes")
	# Talk through the real window.
	for pack in level.packs:
		if pack.will_talk():
			level.start_parley(pack, me)
			await ticks(5)
			check(main._ui.get_children().any(func(c: Node) -> bool: return c is ParleyWindow), "the parley window opens")
			check_fills(main._ui.get_child(-1), "parley window")
			await _tap("interact")
			await ticks(5)
			await _tap("dodge")
			await ticks(200)
			check(level.player.enabled, "and lets go of you")
			break
	level.leave()
	await ticks(5)
	check(main._ui.get_child(0) is MapScreen and Run.current_id != 0, "leaving returns to the chart, one node on")
	Run.current_id = 0
	await _tap_b()
	check(main._ui.get_child(0) is MenuScreen, "B on the chart asks before leaving the dungeon")
	await _tap_b()
	check(main._ui.get_child(0) is MapScreen, "and B again returns to the chart")
	main.show_title()
	await ticks(2)
	main.queue_free()
	await ticks(2)


## A screen with no size draws off-screen and looks like a frozen game.
func check_fills(screen: Node, what: String) -> void:
	check(screen is Control and screen.size.x > 800.0 and screen.size.y > 450.0, "%s fills the window (is %s)" % [what, screen.get("size")])


func _press_random(main: Node) -> void:
	for button: Button in main._ui.get_child(0)._column.get_children():
		if button.text == "Random":
			button.pressed.emit()
			return
	check(false, "there is a Random button")


func _tap_b() -> void:
	await _tap_button(JOY_BUTTON_B)


## Real events, so every action bound to the button fires, as on a controller.
func _tap_button(index: JoyButton) -> void:
	for down: bool in [true, false]:
		var e := InputEventJoypadButton.new()
		e.button_index = index
		e.pressed = down
		Input.parse_input_event(e)
		await ticks(3)


func _tap_key(code: Key) -> void:
	for down: bool in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.physical_keycode = code
		e.pressed = down
		Input.parse_input_event(e)
		await ticks(3)


func _tap(action: String) -> void:
	Input.action_press(action)
	await ticks(2)
	Input.action_release(action)
	await ticks(1)
