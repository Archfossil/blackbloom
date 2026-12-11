extends Node
## Two AI heroes play whole maps with no human. Not a measure of fun: it catches stalls,
## crashes and lopsided numbers.
##   bash tools/test.sh playthrough -- 20      (20 runs)

const PAIRS := [["warrior", "scout"], ["warrior", "mage"], ["warrior", "ranger"], ["scout", "mage"], ["scout", "ranger"], ["mage", "ranger"]]
const NODE_LIMIT := 420.0        ## seconds of game time before a node counts as stuck


func _ready() -> void:
	var runs := 8
	for arg in OS.get_cmdline_user_args():
		runs = int(arg)
	var wins := 0
	var stuck := 0
	var cleared_total := 0
	var breach := true
	for i in runs:
		var pair: Array = PAIRS[i % PAIRS.size()]
		Run.start(pair[0], 1000 + i, pair[1])
		var log_line := "%s+%s:" % pair
		var route := [1, 2 + i % 2, 4]
		for id: int in route:
			Run.approach = Run.Approach.BREACH if breach else Run.Approach.CASE
			Tension.add(Tension.TRAVEL)
			var outcome: Array = await _play(Run.map.nodes[id])
			log_line += "  %s %.0fs T%d hp%d/%d" % [outcome[0], outcome[1], roundi(Tension.value), roundi(Run.party[0].hp), roundi(Run.party[1].hp)]
			if outcome[0] == "STUCK":
				stuck += 1
			if outcome[0] != "secured" and outcome[0] != "bypassed":
				break
			cleared_total += 1
			Run.rest()
			if id == route[-1]:
				wins += 1
		print(log_line, "  coin ", Run.coins)
	print("%d/%d runs won, %d nodes cleared, %d stuck" % [wins, runs, cleared_total, stuck])
	get_tree().quit(stuck)


func _play(info: Dictionary) -> Array:
	var level := NodeLevel.new()
	level.setup(info)
	add_child(level)
	while not level.ready_to_play:
		await get_tree().physics_frame
	level.player.process_mode = Node.PROCESS_MODE_DISABLED
	var result: Array = []
	level.finished.connect(func(secured: bool) -> void: result.append("secured" if secured else "bypassed"))
	level.party_lost.connect(func() -> void: result.append("LOST"))
	var lure := 0
	while result.is_empty() and level.clock < NODE_LIMIT:
		for hero in level.heroes:
			hero.brain.active = true
			hero.brain.holding = false
		await get_tree().physics_frame
		var lead := level.nearest_hero(Vector3.ZERO)
		if lead == null:
			continue
		for hero in level.heroes:
			if hero.state == Fighter.State.DOWNED and lead != hero and not Tension.fighting:
				hero.revive()
		level.player.fighter = lead
		for hero in level.heroes:
			hero.brain.leader = lead
		if lead.brain._pick_foe():
			continue
		# Nobody to fight: go and find someone, then the door.
		var goal: Vector3
		var foes := AbilityRunner.foes_within(lead, 400.0)
		if foes.is_empty():
			for thing in get_tree().get_nodes_in_group("interactables"):
				if thing is DungeonDoor and thing.kind == DungeonDoor.Kind.EXIT:
					goal = thing.global_position
					if lead.global_position.distance_to(goal) < 2.0 and thing.enabled and not Tension.fighting:
						thing.use(lead)
		else:
			foes.sort_custom(func(a: Fighter, b: Fighter) -> bool: return lead.flat_distance(a) < lead.flat_distance(b))
			goal = foes[0].global_position
			if lead.flat_distance(foes[0]) < 2.4 and lead.can_see(foes[0].chest()):
				foes[0].brain.pack.turn_hostile(lead)
				lure += 1
		lead.brain.steer_to(goal, 1.0)
	if result.is_empty():
		result.append("STUCK")
		for pack in level.packs:
			for foe in pack.active_members():
				print("   left: ", foe.name, " mood ", foe.brain.mood, " at ", foe.global_position)
		print("   heroes: ", level.heroes.map(func(h: Fighter) -> String: return "%s %s %d" % [h.name, h.global_position, h.state]))
	var took := level.clock
	level.free()
	return [result[0], took]
