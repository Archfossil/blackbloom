extends Node
## Two AI heroes play whole maps with no human. Not a measure of fun: it catches stalls,
## crashes and lopsided numbers.
##   bash tools/test.sh playthrough -- 20      (20 runs)
##   bash tools/test.sh playthrough -- 12 four hound   (with the Hound Below hunting them; or king, warden, saint, eater)
##   add "fighter" to any of these and Tamsin is a Fighter instead of a Paladin
##   add "level2" to "level5" and the party starts at that level, with what it would have chosen (5 is the most)
##   bash tools/test.sh playthrough -- 6 four board hunt d8 level3   (a board job at the party's rank)
##   bash tools/test.sh playthrough -- 12 four barrow [duel] [late]   (the Harrow Barrow instead)
##   bash tools/test.sh playthrough -- 12 four cellar [late]   (Fernhollow's cellar instead)
##   bash tools/test.sh playthrough -- 6 four board hunt [d8]   (a board job: hunt, retrieve, survey or banish; d4 unless named)
##   bash tools/test.sh playthrough -- 6 four estate [tier2] [walls]   (a Raid on the party's Estate while they're home)
##   add "back" and they come in the back way wherever a place has a crawlway
##   add "followers" and a level 1 Sellsword and Hedge Druid walk at the party's side

const PAIRS := [["warrior", "scout"], ["warrior", "mage"], ["warrior", "ranger"], ["scout", "mage"], ["scout", "ranger"], ["mage", "ranger"]]
const NODE_LIMIT := 420.0        ## seconds of game time before a node counts as stuck
const BARROW_LIMIT := 1500.0

var _duel := false               ## in the barrow, the leader fights the king alone
var _crawlways := 0              ## dug in the places played
var _back_ways := 0              ## places come into by one
var _lift: LiftCage = null       ## the cage or ladder the party is making for
var _unreachable: Array = []     ## foes no path reaches, checked now and then


func _ready() -> void:
	# [how many runs, which run to start from, then any of: "four" (the full party of companions), "shrines"]
	var args := OS.get_cmdline_user_args()
	var runs := int(args[0]) if args.size() > 0 else 8
	var first := int(args[1]) if args.size() > 1 else 0
	var four := "four" in args
	var shrines := "shrines" in args  # take the first boon on offer in every node that has a shrine
	var hunter := ""                  # call this Nemesis at Charge 4 on the way in; it finds them early
	for shape: String in Nemeses.ORDER:
		if shape in args:
			hunter = shape
	_duel = "duel" in args
	if "barrow" in args:
		await _barrows(first, runs)
		return
	if "cellar" in args:
		await _cellars(first, runs)
		return
	if "board" in args:
		await _board_jobs(first, runs)
		return
	if "estate" in args:
		await _raids(first, runs)
		return
	var wins := 0
	var stuck := 0
	var cleared_total := 0
	var breach := true
	for i in range(first, first + runs):
		var pair: Array = PAIRS[i % PAIRS.size()]
		if four:
			Run.start_party(_party(), 1000 + i)
		else:
			Run.start(pair[0], 1000 + i, pair[1])
		_bring_followers()
		if hunter:
			Tension.add(20.0)
			Run.coins += 40
			Run.call_nemesis(hunter, 4, 0)
			Run.hunt_in = 20.0
		var log_line: String = "four:" if four else "%s+%s:" % pair
		var route := [1, 2 + i % 2, 4]
		for id: int in route:
			Run.approach = Run.Approach.BACK_WAY if "back" in args else (Run.Approach.BREACH if breach else Run.Approach.CASE)
			Tension.add(Tension.TRAVEL)
			var outcome: Array = await _play(Run.map.nodes[id])
			log_line += "  %s %.0fs T%d hp%s" % [outcome[0], outcome[1], roundi(Tension.value), _hp(outcome)]
			if outcome[0] == "STUCK":
				stuck += 1
			if outcome[0] != "secured" and outcome[0] != "bypassed":
				break
			cleared_total += 1
			if shrines and Run.map.nodes[id].shrine:
				Run.accept_boon(Boons.DATA.keys()[(i + id) % Boons.DATA.size()])
			Run.rest()
			if id == route[-1]:
				wins += 1
		print(log_line, "  coin ", Run.coins, ("  %s put down %d" % [hunter, Run.nemesis.downs]) if hunter else "")
	print("%d/%d runs won, %d nodes cleared, %d stuck" % [wins, runs, cleared_total, stuck])
	print("%d crawlways dug, %d places come into the back way" % [_crawlways, _back_ways])
	get_tree().quit(stuck)


## Two level 1 Followers at the party's side, with "followers".
func _bring_followers() -> void:
	if not "followers" in OS.get_cmdline_user_args():
		return
	for template: String in ["sellsword", "hedge_druid"]:
		var f := Run.crew.recruit(template)
		f.level = 1
		Run.crew.assign(f, Followers.SIDE)


## The Harrow Barrow, once per run, with no going back out.
func _barrows(first: int, runs: int) -> void:
	var wins := 0
	var lost := 0
	var stuck := 0
	for i in range(first, first + runs):
		Run.start_party(_party(), 2000 + i, "barrow")
		_bring_followers()
		if "late" in OS.get_cmdline_user_args():  # a slow, careful party: the barrow is awake, and a patrol is due
			Tension.reset(60.0)
			Run.patrol_in = 20.0
		var outcome: Array = await _play(Run.map.nodes[1])
		print("barrow %d: %s %.0fs T%d hp%s, Treasure %d" % [i, outcome[0], outcome[1], roundi(Tension.value), _hp(outcome), Run.finds_value()])
		wins += int(outcome[0] == "secured")
		lost += int(outcome[0] == "LOST")
		stuck += int(outcome[0] == "STUCK")
	print("%d/%d barrows banished, %d lost, %d stuck" % [wins, runs, lost, stuck])
	get_tree().quit(stuck)


## A Raid on the party's own land, once per run: an Estate at a tier ("tier0" to "tier4"), walled all
## round with "walls", and the raiders over the hedge on its most open side, with the Retainers who'll fight.
func _raids(first: int, runs: int) -> void:
	var args := OS.get_cmdline_user_args()
	var tier := 0
	for arg: String in args:
		if arg.begins_with("tier"):
			tier = clampi(int(arg.trim_prefix("tier")), 0, Estate.SIZES.size() - 1)
	var won := 0
	var lost := 0
	var stuck := 0
	for i in range(first, first + runs):
		Run.start_party(_party(), 3000 + i, "fernhollow")
		_bring_followers()
		Run.estate = {}
		Run.add_influence(0, Estate.GRANT_INFLUENCE, Run.town())
		Run.add_holdings(Estate.FOUND_HOLDINGS, "playthrough")
		Run.found_estate(6 + 3 * tier)
		var e := Run.estate
		e.tier = tier
		e.retainers = 6 + 3 * tier
		if "walls" in args:
			EstateLand.wall_round(e)
		e["raid"] = {"side": EstateLand.open_side(e), "count": Estate.RAID_BAND + tier, "month": int(e.month)}
		var outcome: Array = await _play({}, EstateLevel.open_estate())
		print("raid %d tier %d (%d raiders, %d Retainers): %s %.0fs hp%s" % [i, tier, Estate.RAID_BAND + tier, int(e.retainers), outcome[0], outcome[1], outcome[2]])
		won += int(outcome[0] == "secured")
		lost += int(outcome[0] == "LOST")
		stuck += int(outcome[0] == "STUCK")
	print("%d/%d raids beaten off, %d lost, %d stuck" % [won, runs, lost, stuck])
	get_tree().quit(stuck)


## A board job each run, in each town in turn: down the shortest way to the job's place (for a Survey, to
## its depth), doing the job on the way, then out. A Banish goes on to the heart.
func _board_jobs(first: int, runs: int) -> void:
	var args := OS.get_cmdline_user_args()
	var kind := "banish"
	for k: String in Board.KINDS:
		if k in args:
			kind = k
	var die := 4
	for d: int in Board.RANKS:
		if "d%d" % d in args:
			die = d
	var done := 0
	var lost := 0
	var stuck := 0
	for i in range(first, first + runs):
		var town: String = ["barrow", "fernhollow", "workings"][i % 3]
		Run.start_party(_party(), 4000 + i, town, true)
		_bring_followers()
		var rng := RandomNumberGenerator.new()
		rng.seed = 4000 + i
		Run.boards[Run.contract] = [Board.job(town, die, rng, kind)]
		Run.take_board(0)
		var agreed: Array[String] = ["supplies"]
		Run.take_job(agreed)
		var log_line := "%s d%d %s:" % [kind, die, town]
		var outcome: Array = []
		for id: int in _way_to_job():
			Tension.add(Tension.TRAVEL)
			outcome = await _play(Run.map.nodes[id])
			log_line += "  %s %s %.0fs T%d hp%s" % [Run.map.nodes[id].kind, outcome[0], outcome[1], roundi(Tension.value), _hp(outcome)]
			if outcome[0] != "secured" and outcome[0] != "bypassed":
				break
			if outcome[0] == "bypassed" and Run.map.nodes[id].kind == "gate":
				break  # the stair is still held: no way down
			if outcome[0] == "secured":
				DungeonMap.secure(Run.map.nodes[id])
			Run.current_id = id
			Run.rest()
		var ready: bool = Run.job_ready() or (kind == "banish" and not outcome.is_empty() and outcome[0] == "secured")
		print(log_line, "  job %s" % ("DONE" if ready else "not done"), "  ", Run.job_progress_line())
		done += int(ready)
		lost += int(not outcome.is_empty() and outcome[0] == "LOST")
		stuck += int(not outcome.is_empty() and outcome[0] == "STUCK")
	print("%d/%d %s jobs done, %d lost, %d stuck" % [done, runs, kind, lost, stuck])
	get_tree().quit(stuck)


## The places on the shortest way from the way in to where the job is (the heart for a Banish).
func _way_to_job() -> Array[int]:
	var goal := Run.map.nodes.size() - 1
	for n: Dictionary in Run.map.nodes:
		if n.get("job", "") in ["lair", "hold", "depth"]:
			goal = n.id
			break
	var back := {0: -1}
	var queue: Array[int] = [0]
	while not queue.is_empty():
		var at: int = queue.pop_front()
		if at == goal:
			break
		for next: int in Run.map.nodes[at].links:
			if not back.has(next):
				back[next] = at
				queue.append(next)
	var way: Array[int] = []
	var at := goal
	while at > 0:
		way.push_front(at)
		at = back.get(at, -1)
	return way


## Fernhollow's cellar, once per run, with no going back out.
func _cellars(first: int, runs: int) -> void:
	var wins := 0
	var lost := 0
	var stuck := 0
	for i in range(first, first + runs):
		Run.start_party(_party(), 3000 + i, "fernhollow")
		_bring_followers()
		if "late" in OS.get_cmdline_user_args():
			Tension.reset(60.0)
			Run.patrol_in = 20.0
		var outcome: Array = await _play(Run.map.nodes[1])
		print("cellar %d: %s %.0fs T%d hp%s, Treasure %d" % [i, outcome[0], outcome[1], roundi(Tension.value), _hp(outcome), Run.finds_value()])
		wins += int(outcome[0] == "secured")
		lost += int(outcome[0] == "LOST")
		stuck += int(outcome[0] == "STUCK")
	print("%d/%d cellars banished, %d lost, %d stuck" % [wins, runs, lost, stuck])
	get_tree().quit(stuck)


## What a sensible party does in the cellar: feed the rats, clear the rest, find the door, then Wenna and the heart.
func _cellar_goal(level: CellarLevel, lead: Fighter) -> Vector3:
	if level.banished:
		level.leave()
		return lead.global_position
	var household := level.packs[3]
	if level.feed.can_use(lead):
		if lead.global_position.distance_to(level.feed.global_position) < 2.5:
			level.feed.use(lead)
		return level.feed.global_position
	var foes := AbilityRunner.foes_within(lead, 400.0).filter(func(f: Fighter) -> bool: return f.brain.pack != household)
	foes.sort_custom(func(a: Fighter, b: Fighter) -> bool: return lead.flat_distance(a) < lead.flat_distance(b))
	if not foes.is_empty() and (level.door.open or level.room_of(foes[0].global_position) != CellarLevel.Room.VAULT):
		var foe: Fighter = foes[0]
		if lead.flat_distance(foe) < 2.4 and lead.can_see(foe.chest()):
			foe.brain.pack.turn_hostile(lead)
		return foe.global_position
	if not level.door.open:
		var front := level.door.global_transform * Vector3(0, 0, 1.6)
		if level.door.found and lead.global_position.distance_to(front) < 2.0:
			level.door.use(lead)
		return front
	for keeper in household.active_members():
		if lead.flat_distance(keeper) < 3.0 and lead.can_see(keeper.chest()):
			household.turn_hostile(lead)
	if lead.global_position.distance_to(level.exit_point()) < 1.5 and not Tension.fighting:
		print("   heart cut at %.0fs, T%d, up %d" % [level.clock, roundi(Tension.value), level.heroes.filter(func(h: Fighter) -> bool: return h.is_up()).size()])
		level._heart.use(lead)
	return level.exit_point()


## What a sensible party does next in the barrow: guards and rats, camp behind the bar, the ooze, the king, the flower.
func _barrow_goal(level: BarrowLevel, lead: Fighter) -> Vector3:
	if level.banished:
		level.leave()
		return lead.global_position
	var king := level.packs[3]
	var foes := AbilityRunner.foes_within(lead, 400.0)
	foes.sort_custom(func(a: Fighter, b: Fighter) -> bool: return lead.flat_distance(a) < lead.flat_distance(b))
	for thing: Interactable in level._props:
		if thing is Campfire and thing.enabled:
			foes = foes.filter(func(f: Fighter) -> bool: return f.brain.pack.race in ["rat", "undead"])
			if foes.is_empty():
				if thing.can_use(lead) and level.all_with_you() and lead.global_position.distance_to(thing.global_position) < 2.0:
					level._bar.use(lead)
					thing.use(lead)
					level._bar.use(lead)
					print("   camped at %.0fs, T%d" % [level.clock, roundi(Tension.value)])
				return thing.global_position
	var others := foes.filter(func(f: Fighter) -> bool: return f.brain.pack != king)
	if not others.is_empty():
		foes = others
	if foes.is_empty():
		if lead.global_position.distance_to(level.exit_point()) < 1.5 and not Tension.fighting:
			print("   heart cut at %.0fs, T%d, up %d" % [level.clock, roundi(Tension.value), level.heroes.filter(func(h: Fighter) -> bool: return h.is_up()).size()])
			level._heart.use(lead)
		return level.exit_point()
	var foe := foes[0]
	if lead.flat_distance(foe) < (5.0 if foe.brain.pack == king else 2.4) and lead.can_see(foe.chest()):
		if _duel and foe.brain.pack == king and king.state in [Pack.State.CALM, Pack.State.WARY]:
			king.begin_duel(lead)
		elif king.state != Pack.State.DUEL:
			foe.brain.pack.turn_hostile(lead)
	return foe.global_position


## info: the place to open, or {} with the level made already.
func _play(info: Dictionary, made: NodeLevel = null) -> Array:
	var level := made if made else NodeLevel.open(info)
	var limit := BARROW_LIMIT if level is FixedLevel else NODE_LIMIT
	add_child(level)
	while not level.ready_to_play:
		await get_tree().physics_frame
	level.player.process_mode = Node.PROCESS_MODE_DISABLED
	_crawlways += level.crawlways.size()
	if OS.has_environment("SHOW_PACKS"):
		print("   %s %s budget %d: %s" % [info.kind, info.race, int(info.budget), level.packs.map(func(p: Pack) -> String: return ",".join(p.members.map(func(m: Fighter) -> String: return "%s:%d" % [m.name.get_slice("@", 0), roundi(m.max_hp)])))])
	if Run.approach == Run.Approach.BACK_WAY and not level.crawlways.is_empty():
		_back_ways += 1
	var result: Array = []
	level.finished.connect(func(secured: bool) -> void: result.append("secured" if secured else "bypassed"))
	level.party_lost.connect(func() -> void: result.append("LOST"))
	level.retreated.connect(func(_secured: bool) -> void: result.append("RETREATED"))
	if level.has_signal("landmark_requested"):  # only the road's levels ask; the Estate's Raid ends that way
		level.connect("landmark_requested", func(what: String, _hero: Fighter) -> void:
			if what in ["estate_raid_won", "estate_raid_lost"]:
				result.append("secured" if what == "estate_raid_won" else "LOST"))
	var lure := 0
	var lead: Fighter = null
	var frames := 0
	var ride := false                # the goal is down a shaft: take the cage
	while result.is_empty() and level.clock < limit:
		frames += 1
		for hero in level.heroes:
			hero.brain.active = true
			if hero.brain.order != Squad.Order.FOLLOW:
				hero.brain.obey(Squad.Order.FOLLOW)
		await get_tree().physics_frame
		# Keep one leader while they stand. Re-picking every frame sends a party of four in circles.
		if lead == null or not lead.is_up():
			lead = level.nearest_hero(Vector3.ZERO)
		if lead == null:
			continue
		level.player.fighter = lead
		for hero in level.heroes:
			hero.brain.leader = lead
		if lead.brain.helping or lead.brain._pick_foe():
			continue
		if level is BarrowLevel:
			lead.brain.steer_to(_barrow_goal(level, lead), 1.0)
			continue
		if level is CellarLevel:
			lead.brain.steer_to(_cellar_goal(level, lead), 1.0)
			continue
		if level is HeartLevel and AbilityRunner.foes_within(lead, 400.0).is_empty():
			if level.banished:
				level.leave()
				continue
			var heart: Vector3 = level._heart.global_position
			if lead.global_position.distance_to(heart) < 1.8 and not Tension.fighting:
				level._heart.use(lead)
			lead.brain.steer_to(heart, 1.0)
			continue
		# Nobody to fight: go and find someone, then the job's own things, then the door.
		var goal: Vector3
		var foes := AbilityRunner.foes_within(lead, 400.0)
		if frames % 30 == 0:
			_unreachable = foes.filter(func(f: Fighter) -> bool:
				return absf(f.global_position.y - lead.global_position.y) > 1.5 and _out_of_reach(level, lead.global_position, f.global_position))
		foes = foes.filter(func(f: Fighter) -> bool: return not f in _unreachable)  # wedged in a shaft: leave it
		var job_thing := _job_thing(lead)
		if foes.is_empty() and job_thing:
			goal = job_thing.global_position
			if Vector2(lead.global_position.x - goal.x, lead.global_position.z - goal.z).length() < 1.6:
				job_thing.use(lead)
		elif foes.is_empty():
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
		# The Deep Workings: what's wanted is down a shaft, or back up out of its sump. Cage or ladder.
		if frames % 30 == 0:
			var climb := goal.y - lead.global_position.y
			ride = absf(climb) > 3.0 and _out_of_reach(level, lead.global_position, goal)
			_lift = _cage(level, climb > 0.0) if ride else null
		if ride and _lift:
			goal = _lift.global_position
			if Vector2(lead.global_position.x - goal.x, lead.global_position.z - goal.z).length() < 1.2 and not Tension.fighting:
				for hero in level.party_fighters():
					hero.global_position = goal + (hero.global_position - goal).limit_length(2.0)  # gathered in
				_lift.use(lead)
				ride = false
		lead.brain.steer_to(goal, 1.0)
	if result.is_empty():
		result.append("STUCK")
		for pack in level.packs:
			for foe in pack.active_members():
				print("   left: ", foe.name, " mood ", foe.brain.mood, " at ", foe.global_position)
		print("   tiles: ", level.tiles.map(func(p: Stitcher.Placed) -> String: return "%s %s" % [p.path.get_file(), p.at.origin]))
		print("   doors: ", level.room_doors.map(func(d: RoomDoor) -> String: return "%s shut %s" % [d.global_position, d.shut]))
		print("   hidden doors: ", level.secrets.map(func(d: SecretDoor) -> String: return "%s open %s" % [d.global_position, d.open]))
		var exit := level.exit_point()
		var path := NavigationServer3D.map_get_path(level.get_world_3d().navigation_map, level.heroes[0].global_position, exit, true)
		print("   exit ", exit, " path ends ", path[-1] if not path.is_empty() else null, " via ", path)
		var near := AbilityRunner.foes_within(level.heroes[0], 400.0)
		if not near.is_empty():
			near.sort_custom(func(a: Fighter, b: Fighter) -> bool: return level.heroes[0].flat_distance(a) < level.heroes[0].flat_distance(b))
			var to_foe := NavigationServer3D.map_get_path(level.get_world_3d().navigation_map, level.heroes[0].global_position, near[0].global_position, true)
			print("   to the nearest foe ", near[0].global_position, " path ends ", to_foe[-1] if not to_foe.is_empty() else null, " (", to_foe.size(), " points)")
		print("   stitching: ", level.tiles.map(func(p: Stitcher.Placed) -> String: return "%s entry %d exit %d used %s branch %s" % [p.path.get_file(), p.entry, p.exit, p.used, p.branch]))
		print("   crawlways: ", level.crawlways.size(), "  props: ", level._props.map(func(p: Interactable) -> String: return "%s %s" % [p.get_script().get_global_name(), p.global_position]))
		print("   heroes: ", level.heroes.map(func(h: Fighter) -> String: return "%s %s %d" % [h.name, h.global_position, h.state]))
		print("   followers: ", level.followers.map(func(h: Fighter) -> String: return "%s %s %d stable %s carried %s escaped %s" % [h.display_name, h.global_position, h.state, h.stable, h.carried_by != null, h.escaped]))
		if lead:
			var aim := level.casualty_for(lead)
			print("   helping: ", "%s %s carrying %s" % [aim.display_name if aim else "nobody", aim.global_position if aim else null, lead.carrying.display_name if lead.carrying else "nothing"])
		print("   lead ", lead.name if lead else "none", " helping ", lead.brain.helping if lead else null, " fighting ", Tension.fighting, " crawling ", lead.has_effect("crawling") if lead else false,
			" foes ", AbilityRunner.foes_within(lead, 400.0).map(func(f: Fighter) -> String: return "%s %s mood %d" % [f.name, f.global_position, f.brain.mood if f.brain else -1]) if lead else [])
	var took := level.clock
	# A party that falls never goes back to the run: say how they fell, not how they came in.
	var fell := "/".join(level.heroes.map(func(h: Fighter) -> String: return str(roundi(h.hp)) if h.is_up() else "down"))
	level.free()
	return [result[0], took, fell]


## A lift cage that hasn't gone down yet, or the ladder up out of its sump.
func _cage(level: NodeLevel, up: bool) -> LiftCage:
	for thing in level._props:
		if thing is LiftCage and thing.down != up and thing.enabled:
			return thing
	return null


func _out_of_reach(level: NodeLevel, from: Vector3, to: Vector3) -> bool:
	var path := NavigationServer3D.map_get_path(level.get_world_3d().navigation_map, from, to, true)
	return path.is_empty() or Vector2(path[-1].x - to.x, path[-1].z - to.z).length() > 2.5 or absf(path[-1].y - to.y) > 2.0


## A board job's thing still to do here: a trophy or relic to take, someone to cut loose, a mark to set.
func _job_thing(lead: Fighter) -> Interactable:
	for thing in get_tree().get_nodes_in_group("interactables"):
		if (thing is JobPrize or thing is Captive or thing is SurveyMark) and thing.enabled and thing.is_visible_in_tree():
			return thing
	return null


## The heroes' health after a place: as they came out, or, for a party lost there, as they fell.
func _hp(outcome: Array) -> String:
	if outcome[0] == "LOST":
		return String(outcome[2])
	return "/".join(Run.party.map(func(m: Dictionary) -> String: return str(roundi(m.hp)) if m.alive else "dead"))


## The companions, with Tamsin a Fighter if the run asks for one.
func _party() -> Array[CharacterSheet]:
	var party := HeroKits.companions()
	if "fighter" in OS.get_cmdline_user_args():
		party[1].job = "Fighter"
		party[1].tidy()
	if "ranger" in OS.get_cmdline_user_args():
		party[2].job = "Ranger"  # the Rogue's place
		party[2].tidy()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("level"):
			for sheet in party:
				sheet.at_level(int(arg.trim_prefix("level")))
	return party
