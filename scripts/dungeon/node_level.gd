class_name NodeLevel
extends Node3D
## One map node being played: builds it, fills it, and runs its phases.
##   CASING  - nobody knows you're here. Scout, mark, disarm, talk.
##   LOUD    - the alarm is up. Everyone piles in.
##   SECURED - every denizen is dead, gone or bought. Safe ground.

signal finished(secured: bool)
signal retreated(secured: bool)
signal party_lost
signal parley_requested(session: ParleySession)
signal shrine_requested(shrine: Shrine, hero: Fighter)
## The party camped at a campfire: a Cleric may prepare other spells.
signal camped
## Null: the whole party.
signal rout_requested(who: Fighter)
## You got out, and these are still inside on their feet: play one's daring escape, or abandon_inside().
signal stranded(standing: Array)
signal phase_changed(phase: Phase)
## A player asked for their backpack.
signal case_requested(player: PlayerController)
## A player asked for the road chart.
signal chart_wanted(player: PlayerController)

enum Phase { CASING, LOUD, SECURED }

const EXPOSED_TIME := 25.0       ## how long marked foes stay vulnerable once it goes loud
const SURPRISE_TIME := 12.0
const HANDOVER := 2.4             ## how near the entrance the porters come to meet you
const CARRIED_OUT := 0.25         ## health of the fallen by the next node
const LAST_CRAWL := 40.0          ## seconds the last of the party has to reach the entrance

const GATHERED := 6.0             ## who counts as at the door with you

## What a second of pitch darkness adds to a hero's dread meter, by Tension tier, and what full light takes off.
const DREAD_FILL: Array[float] = [1.0 / 150.0, 1.0 / 110.0, 1.0 / 75.0, 1.0 / 45.0]
const DREAD_EASE := 1.0 / 30.0
const OMEN_AFTER := 6.0           ## seconds of fighting before a pack spends Omen
const EXHAUSTION := 0.1           ## points a minute, between camps

## Who may come through on patrol. The roll is capped by the Tension tier.
const PATROLS: Array = [
	[],
	["goblin", ["goblin_cutter", "goblin_cutter", "goblin_spear"]],
	["bandit", ["bandit", "bandit", "bandit"]],
	["orc", ["orc_raider", "orc_raider"]],
	["orc", ["orc_captain", "orc_raider"]],
]

var info := {}
var phase := Phase.CASING
var clock := 0.0
var heroes: Array[Fighter] = []
## Masters of Hounds' beasts (Beasts): on the party's side, but not heroes, so not in `heroes`.
var beasts: Array[Fighter] = []
var horses: Array[Fighter] = []      ## heroes' horses, on the road (JourneyLevel)
## Followers who fight (Followers): at the party's side, or Officers standing with you when a patrol broke
## through the Checkpoint. On the party's side, carried like heroes, but not heroes.
var followers: Array[Fighter] = []
var packs: Array[Pack] = []
## The host: the first seat. Alone, the only player.
var player: PlayerController
## Everyone sharing the screen, host first.
var players: Array[PlayerController] = []
var squad := Squad.new(self)
var tiles: Array[Stitcher.Placed] = []
var ready_to_play := false
## Online, on a guest's machine: the host runs this level. This copy only shows what it sends.
var mirror := false
## What the host says the objective is, while mirroring.
var net_objective := ""
var went_loud := false

var _rng := RandomNumberGenerator.new()
var _region := NavigationRegion3D.new()
var _environment := Environment.new()
## Shallow water to wade through.
var waters: Array[Area3D] = []
## Hidden doors, found or not.
var secrets: Array[SecretDoor] = []
var _sign_rng := RandomNumberGenerator.new()   ## Signs and Doings roll their own, so the place stays as its seed made it
var _sign_in := 1.0
var chalk: Array[ChalkMark] = []          ## RoomReading: arrows, hidden until the room is read
var crawlways: Array[CrawlTunnel.Way] = []
var crawl_zones: Array[Area3D] = []
var shortcuts: Array[ShortcutBar] = []
## The Checkpoint the crew made at this place's fire, once someone tries to camp; {} with no crew.
var checkpoint := {}
var _crew_checked := false
const SECRET_CHANCE := 0.65
const SECRET_CHANCE_STEALTHY := 0.85   ## caches and crossings lean to stealth: more ways round
## Reclaimed ground: the growth across a side room's door, if any.
var overgrown: CSGBox3D
## Doors hung between rooms, so a fight stays where it starts.
var room_doors: Array[RoomDoor] = []
const ROOM_DOOR_CHANCE := 0.6
var _done := false
## A patrol broke through a Checkpoint here: everyone comes in together to meet it.
var _assaulted := false
var _lost_timer := 0.0
var _giving_up := false          ## nobody left worth handing the controls to
## Left standing inside when you chose to go: lost.
var _stranded: Array[Fighter] = []
var _passed := false             ## somebody has gone on through the far door
var _door_in := Vector3.ZERO
var _props: Array[Interactable] = []
## Treasure on the floor. Not remembered: what you leave behind is gone.
var _piles: Array[TreasurePile] = []
var _traps: Array[Trap] = []
var _rising: Array = []          ## [[fallen hero, seconds until Mending raises them]]
var _residents := 0              ## packs that belong here, as opposed to hunters sent later


## The right kind of level for a place on the chart.
static func open(node_info: Dictionary) -> NodeLevel:
	var level: NodeLevel
	match node_info.kind:
		"barrow":
			level = BarrowLevel.new()
		"cellar":
			level = CellarLevel.new()
		"breach":
			level = BreachLevel.new()
		"heart":
			level = HeartLevel.new()
		_:
			level = NodeLevel.new()
	level.setup(node_info)
	return level


func setup(node_info: Dictionary) -> void:
	info = node_info
	# Tension shapes a node the first time you see it. After that it keeps its shape.
	if not info.has("budget"):
		# Threat is set for two heroes. Bigger parties meet more denizens.
		# A lone hero meets one less: solo is meant to be risky, not a pair's fight.
		info.budget = maxi(info.threat + Tension.extra_enemies() + maxi(0, Run.party.size() - 2) - (1 if Run.party.size() == 1 else 0), 1)
		info.trap_chance = Tension.trap_chance() + (0.25 if info.kind == "cache" else 0.0)
		Run.settle_omen(info)
		if "swarm" in info.omens:
			info.budget += Omens.SWARM_BUDGET
		if "snares" in info.omens:
			info.trap_chance += Omens.SNARE_CHANCE
	_rng.seed = info.seed
	_sign_rng.seed = hash([info.seed, "doings"])


func _ready() -> void:
	if not self is JourneyLevel:
		Tension.held = false
	Brain.tokens.clear()
	Sfx.ambience(air())
	_build_environment()
	Graphics.dress(_environment, outdoors())
	_deeper()
	_grade()
	tiles = _lay_out()
	_plan_crawlways()
	add_child(_region)
	Stitcher.build(_region, tiles)
	_seal_doors()
	_dig_crawlways()
	_place_secrets()
	RoomReading.lay_marks(self)
	_overgrow()
	_before_bake()
	for placed in tiles:
		waters.append_array(Terrain.flood(placed.node, self))
	# CSG meshes finish building on the next frame; the bake needs them.
	await get_tree().process_frame
	await get_tree().process_frame
	_bake()
	await _navigation_ready()
	if not is_inside_tree():
		return  # taken away while it loaded: nothing to set up
	_door_in = entrance_point()
	_place_torches()
	_hang_doors()
	_spawn_heroes()
	_spawn_props()
	if not (self is FixedLevel or outdoors() or self is JourneyLevel):
		Weenie.light_the_way(self)
	_spawn_packs()
	_residents = packs.size()
	_recall()
	if not mirror and not self is JourneyLevel:
		Run.crew.new_scene()
		_read_ahead()
		if info.get("told", false):
			read_around(_door_in, {"seer": INF, "scholar": INF}, "What the dead told you")  # Speak with the Departed
		if info.has("assault"):
			send_patrol(int(info.assault), true)
			info.erase("assault")
	if mirror:
		_become_a_mirror()
	_seat_players()
	_update_leaders()
	Events.pack_alerted.connect(_on_pack_alerted)
	Events.pack_challenged.connect(_on_pack_challenged)
	Events.pack_resolved.connect(_on_pack_resolved)
	Events.fighter_died.connect(_on_fighter_died)
	Events.hit_resolved.connect(_on_struck)
	Events.item_found.connect(func(item: Dictionary, finder: Node3D, at: Vector3) -> void:
		stow(item, finder as Fighter, at)
		_taken(at))
	Events.fighter_downed.connect(_on_fighter_downed)
	Controls.seat_dropped.connect(_on_seat_dropped)
	Controls.seat_returned.connect(_on_seat_returned)
	Tension.tier_changed.connect(_on_tension_tier)
	Tension.ticking = not mirror
	ready_to_play = true
	_announce()
	_arrive()
	if not self is JourneyLevel:
		earn(Run.EXP_ENTER, _door_in)
	_check_secured()


func _lay_out() -> Array[Stitcher.Placed]:
	if Stitcher.LOOKS.has(info.get("look", "")):
		var set: Array = Stitcher.LOOKS[info.look]
		return Stitcher.plan(_rng, info.chain, info.kind == "camp", set[0], set[1])
	if info.get("mine", false):
		return Stitcher.plan(_rng, info.chain, info.kind == "camp", Stitcher.MINE_TILES, Stitcher.MINE_CAMPS)
	return Stitcher.plan(_rng, info.chain, info.kind == "camp")


## Where a beast would go to tear at the wagon instead of a hero, or INF. Only the road has one (JourneyLevel).
func wagon_prey(_beast: Fighter) -> Vector3:
	return Vector3.INF


## A beast's blow on the wagon.
func worry_wagon(_beast: Fighter) -> void:
	pass


## Whether this hero (by party index) is somewhere else entirely: on the road, scattered by Break Rank.
## They're spawned and put away at once, like the escaped.
func away(_i: int) -> bool:
	return false


## Where a companion told to Retreat goes: the way in, here; the wagon, on the road. from: where they are.
func retreat_point(_from := Vector3.INF) -> Vector3:
	return entrance_point()


## Whether a firm Retreat leaves the place altogether. On the road there's nowhere to leave to.
func retreat_leaves() -> bool:
	return true


## Where a companion guiding the wagon walks, or INF if they aren't (JourneyLevel).
func guide_spot(_f: Fighter) -> Vector3:
	return Vector3.INF


func _arrive() -> void:
	if Run.approach == Run.Approach.BACK_WAY and not _assaulted and not crawlways.is_empty():
		_come_the_back_way()
		squad.command(Squad.Order.HOLD)
		phase_changed.emit(phase)
	elif Run.approach != Run.Approach.BREACH and not _assaulted:
		squad.command(Squad.Order.HOLD)
		phase_changed.emit(phase)
	else:
		_breach()


## The back way: the players' heroes come in alone through a crawlway's far end, unseen, deep in
## the place. The rest wait at the front door, as when casing it, until called or the alarm goes.
func _come_the_back_way() -> void:
	var way := crawlways[0]
	for each in crawlways:
		if not each.barred:
			way = each  # one you can go both ways along, if there is one
			break
	var mouth := Stitcher.door(tiles[way.b], way.b_door)
	var start := way.points[-2]  # the turn before the far mouth
	var on := (mouth.origin - start).normalized()
	var across := mouth.basis.x
	var placed := 0
	for p in players:
		var hero := p.fighter
		if hero == null or not hero.is_up():
			continue
		var spot := start + on * 0.8 * float(placed / 2) + across * (0.7 * float(placed % 2) - 0.35)
		hero.global_position = _ground(spot) + Vector3.UP * 0.05
		hero.rotation.y = mouth.basis.get_euler().y + PI  # facing out, into the room
		placed += 1
	Events.say("You come in the back way, by a crawlway, unseen. The others wait at the front.", Color("7fa8c9"))


func _exit_tree() -> void:
	Tension.ticking = false
	Tension.fighting = false


func _physics_process(delta: float) -> void:
	if not ready_to_play:
		return
	if mirror:
		if not outdoors():
			Graphics.bloom_air(_environment, Tension.value)
		return
	clock += delta
	_lost_below()
	Terrain.wade(waters)
	Terrain.crawl(crawl_zones)
	if burns_light():
		Run.burn(delta)
	_mind_the_torch()
	if not outdoors():
		_wear_down(delta)
		Run.dungeon_time(delta)
	_watch_the_fallen()
	_hunt(delta)
	if phase != Phase.SECURED and not outdoors():
		Run.patrol_in -= delta
		if Run.patrol_in <= 0.0:
			Run.patrol_in = Run.PATROL_EVERY
			send_patrol(_rng.randi_range(0, mini(Tension.tier() + 1, _patrols().size() - 1)))
	for pack in packs.duplicate():
		pack.tick(delta)
		_spend_omen(pack)
	# Being hunted counts; having shaken them off does not.
	var on_you := packs.filter(func(p: Pack) -> bool:
		return p.active_members().any(func(m: Fighter) -> bool: return m.brain.mood == EnemyBrain.Mood.COMBAT))
	Tension.fighting = not on_you.is_empty()
	Tension.only_the_nemesis = Tension.fighting and on_you.all(func(p: Pack) -> bool: return p.race == "nemesis")
	_sign_in -= delta
	if _sign_in <= 0.0:
		_sign_in = Signs.EVERY
		Signs.tick(self, _sign_rng)
	squad.tick(delta)
	_lead_followers()
	# The Bloom thickens the air.
	if not outdoors():
		Graphics.bloom_air(_environment, Tension.value)
	_raise_the_mended(delta)
	if anyone_up():
		_lost_timer = 0.0
	elif not _done:
		_lost_timer += delta
		if _lost_timer > LAST_CRAWL or (_lost_timer > 2.5 and not heroes.any(func(h: Fighter) -> bool: return h.needs_help())):
			give_in()


## Nobody is standing and nobody will crawl any further.
func give_in() -> void:
	if _done or anyone_up():
		return
	if heroes.any(func(h: Fighter) -> bool: return h.escaped):
		_leave_the_fallen()
	else:
		_done = true
		party_lost.emit()


## The hours tell on everyone still in here, and so does the dark.
func _wear_down(seconds: float) -> void:
	for hero in heroes:
		if hero.escaped or hero.state == Fighter.State.DEAD:
			continue
		if hero.is_up():
			hero.exhaustion = minf(hero.exhaustion + EXHAUSTION * seconds / 60.0, Fighter.MAX_STRAIN)
		hero.feel_the_dark(seconds, DREAD_FILL[Tension.tier()], DREAD_EASE)


## One torch, in one hero's hand. If they fall or leave, somebody else takes it up.
func _mind_the_torch() -> void:
	if Run.light == Run.Light.TORCH and not heroes[Run.bearer].is_up() and anyone_up():
		var next := player.fighter if is_instance_valid(player.fighter) and player.fighter.is_up() else nearest_hero(heroes[Run.bearer].global_position)
		Run.bearer = heroes.find(next)
		Events.say("%s takes up the torch" % next.display_name, Color("e0913a"))
	elif Run.light == Run.Light.TORCH and heroes[Run.bearer].escaped:
		# It went out of the door with them. The fallen still have the lanterns on their belts.
		Run.light = Run.Light.LANTERN if Run.light_left[Run.Light.LANTERN] > 0.0 else Run.Light.DARK
	for i in heroes.size():
		var holding := Run.light == Run.Light.TORCH and i == Run.bearer
		if heroes[i].holds_torch != holding:
			heroes[i].holds_torch = holding


# --- The fallen ---

## The nearest door with somebody waiting beyond it: porters at the entrance, and friends at the far
## door once any have gone through.
func way_out(from: Vector3) -> Vector3:
	if _passed and from.distance_to(exit_point()) < from.distance_to(_door_in):
		return exit_point()
	return _door_in


## Bring someone to a way out, or crawl there yourself, and they're safe.
func _watch_the_fallen() -> void:
	for hero: Fighter in heroes + followers:
		if hero.carrying and _at_way_out(hero):
			var friend := hero.carrying
			hero.put_down()
			_hand_over(friend)
		elif hero.needs_help() and hero.state_time > 3.0 and _at_way_out(hero):
			_hand_over(hero)


func _at_way_out(hero: Fighter) -> bool:
	return hero.global_position.distance_to(way_out(hero.global_position)) < HANDOVER


func _hand_over(hero: Fighter) -> void:
	hero.escaped = true
	hero.retire()
	Events.say("The porters have %s" % hero.display_name, Color("9fc08a"))
	for p in players:
		if p.fighter == hero and p.watching == null:
			_take_over_inside(p)


## The fallen hero this one should see to, if nobody nearer will. The player is free to do it too.
func casualty_for(helper: Fighter) -> Fighter:
	var best: Fighter = null
	for fallen in party_fighters():
		if not fallen.needs_help() and not fallen.body_left() or fallen.is_beast() and fallen.stable:
			continue
		if fallen.body_left() and enemies_left() == 0 and porters():
			continue  # the porters will fetch them
		if helper.brain is AllyBrain and (helper.brain as AllyBrain).gave_up_on(fallen):
			continue  # can't get to them just now
		var nearest: Fighter = null
		for hero in heroes:
			if hero.is_up() and hero.carrying == null and hero.brain.active \
					and (nearest == null or hero.flat_distance(fallen) < nearest.flat_distance(fallen)):
				nearest = hero
		if nearest == helper and (best == null or _sooner(fallen, best)):
			best = fallen
	return best


## The bleeding before the stable, and the living before the dead.
func _sooner(fallen: Fighter, than: Fighter) -> bool:
	var rank := func(h: Fighter) -> int: return 2 if h.body_left() else (1 if h.stable else 0)
	return rank.call(fallen) < rank.call(than)


## Who would be abandoned if the party left now. Porters fetch the stable once a node is secured.
## Out under the sky, on the road: no Bloom, no dread, no patrols.
func outdoors() -> bool:
	return false


## The place's air, for Sfx.ambience.
func air() -> String:
	return "dungeon"


func burns_light() -> bool:
	return true


## The dead too: once a node is secured the porters fetch them, and before that someone has to carry them.
func left_behind() -> Array[Fighter]:
	return heroes.filter(func(h: Fighter) -> bool:
		return (h.needs_help() and not (h.stable and enemies_left() == 0 and porters())) or (h.body_left() and (enemies_left() > 0 or not porters())))


## Mending will have them back on their feet in a moment.
func is_rising(hero: Fighter) -> bool:
	return _rising.any(func(entry: Array) -> bool: return entry[0] == hero)


func anyone_up() -> bool:
	return heroes.any(func(h: Fighter) -> bool: return h.is_up())


# --- The Nemesis ---

## It always knows where you are. At each of its checks it may find you: a d4 against the checks since
## it woke, so by the fourth it always does. Its clock runs on secured ground too.
func _hunt(delta: float) -> void:
	if Run.nemesis.is_empty() or packs.any(func(p: Pack) -> bool: return p.race == "nemesis" and not p.active_members().is_empty()):
		return
	if outrunning():
		return  # a Fast Pace takes no time it can hunt you in
	Run.hunt_in -= delta
	if Run.hunt_in > 0.0:
		return
	Run.hunt_in = Run.PATROL_EVERY
	Run.nemesis.checks += 1
	var scent: int = Nemeses.SHAPES[Run.nemesis.shape].get("scent", 0)
	if _rng.randi_range(1, Nemeses.HUNT_DIE) <= Run.nemesis.checks + scent:
		wake_nemesis()


## It comes in by whichever way in is farther from you, and straight for you.
func wake_nemesis() -> Fighter:
	var route := _patrol_route()
	var hero := nearest_hero(route[0])
	var at := route[0]
	if hero and hero.global_position.distance_to(route[0]) < hero.global_position.distance_to(route[-1]):
		at = route[-1]
	var pack := Pack.new()
	pack.level = self
	pack.race = "nemesis"
	pack.disposition = -100.0
	packs.append(pack)
	var stats := Nemeses.data(Run.nemesis.shape, Run.nemesis.charge)
	var beast := Fighter.spawn(Run.nemesis.shape, stats, Fighter.Faction.DENIZEN)
	add_child(beast)
	beast.global_position = _ground(at) + Vector3.UP * 0.05
	beast.hp = beast.max_hp * float(Run.nemesis.health)
	beast.brain = EnemyBrain.new(beast, self, pack)
	beast.add_child(beast.brain)
	pack.members.append(beast)
	if stats.get("halo", false):
		var halo := OmniLight3D.new()  # it weeps light
		halo.light_color = Color("fff6c8")
		halo.light_energy = 1.8
		halo.omni_range = Nemeses.HALO_REACH
		halo.position.y = 1.8
		beast.add_child(halo)
	if stats.get("vow", false):
		var who := int(Run.nemesis.get("sworn", -1))
		beast.brain.sworn = heroes[who] if who >= 0 and who < heroes.size() and heroes[who].is_up() else nearest_hero(at)
	if stats.get("court", false):
		for i in mini(int(Run.nemesis.charge), Nemeses.COURT_MOST):
			var spot := _ground(beast.global_position + Vector3.RIGHT.rotated(Vector3.UP, TAU * i / mini(int(Run.nemesis.charge), Nemeses.COURT_MOST)) * 1.8)
			_add_foe(pack, "zombie", spot).set_meta("court", true)
	pack.turn_hostile(nearest_hero(at))
	Events.say("%s has found you" % stats.name, Lexicon.COLOR.nemesis)
	Sfx.play("nemesis_" + String(Run.nemesis.shape), null, -6.0)
	return beast


## Can take a find: up, inside, and with hands free to take it.
func can_carry(hero: Fighter) -> bool:
	return hero.visible and not hero.escaped and hero.state != Fighter.State.DOWNED and hero.state != Fighter.State.DEAD


## A find goes into the finder's pack, or the pack of the nearest friend it fits in.
## If it fits nowhere, it stays on the floor. item: see Items.
func stow(item: Dictionary, finder: Fighter, at: Vector3) -> void:
	var order: Array[Fighter] = []
	order.assign(heroes.filter(can_carry))
	order.sort_custom(func(a: Fighter, b: Fighter) -> bool:
		if a == finder:
			return b != finder
		if b == finder:
			return false
		return a.global_position.distance_squared_to(at) < b.global_position.distance_squared_to(at))
	for hero in order:
		var who := heroes.find(hero)
		var taken := false
		if item.kind == "torch" or item.kind == "oil":
			taken = Run.find_light(Run.Light.TORCH if item.kind == "torch" else Run.Light.LANTERN, who)
		elif item.kind == "treasure":
			taken = Run.take_find([item.name, item.type, item.quality], who)
		else:
			taken = Run.give(item, who)
		if taken:
			if finder and hero != finder:
				Events.say("No room in %s's pack: %s takes it" % [finder.display_name, hero.display_name], Color("d8b65a"))
			return
	drop_pile([item], at)
	Events.say("No room in anyone's pack. %s stays on the floor" % Items.name_of(item), Color("d8b65a"))


## Joins a pile already lying there.
func drop_pile(pieces: Array, at: Vector3) -> TreasurePile:
	var spot := _ground(at)
	for pile in _piles:
		if pile.enabled and pile.global_position.distance_to(spot) < 1.2:
			pile.pieces.append_array(pieces)
			return pile
	var pile := TreasurePile.new()
	pile.pieces.assign(pieces)
	pile.pick_up = _pick_up
	add_child(pile)
	pile.global_position = spot
	_piles.append(pile)
	Net.pile_dropped(pile)
	return pile


## Online, on a guest's screen: the host's pile, to see. What's in it stays with the host.
func show_pile(id: int, at: Vector3) -> void:
	var pile := TreasurePile.new()
	pile.net_id = id
	add_child(pile)
	pile.global_position = at
	pile.process_mode = Node.PROCESS_MODE_DISABLED
	_piles.append(pile)


## Piles still on the floor.
func piles() -> Array[TreasurePile]:
	var out: Array[TreasurePile] = []
	out.assign(_piles.filter(func(p: TreasurePile) -> bool: return is_instance_valid(p) and p.enabled))
	return out


## Piles within reach of a spot, nearest first.
func piles_near(at: Vector3, reach: float) -> Array[TreasurePile]:
	var out: Array[TreasurePile] = []
	out.assign(_piles.filter(func(p: TreasurePile) -> bool: return p.enabled and p.global_position.distance_to(at) < reach))
	out.sort_custom(func(a: TreasurePile, b: TreasurePile) -> bool: return a.global_position.distance_to(at) < b.global_position.distance_to(at))
	return out


## Whatever fits goes in, wherever it fits. Hands back the rest.
func _pick_up(hero: Fighter, pieces: Array[Dictionary]) -> Array[Dictionary]:
	var who := heroes.find(hero)
	var left: Array[Dictionary] = []
	for piece in pieces:
		var thrown := heroes.any(func(h: Fighter) -> bool: return h.thrown_items.has(piece))
		if thrown:
			for h in heroes:
				h.thrown_items.erase(piece)
			if Thrown.take_back(hero, piece):
				continue  # a thrown weapon: back in hand if it's empty
		if not Run.give(piece, who):
			left.append(piece)
	if left.size() < pieces.size():
		Sfx.play("coin", hero)
	if not left.is_empty():
		Events.say("No room in %s's pack" % hero.display_name, Color("d8b65a"))
	return left


## The dead drop their Treasure and spare light where they fall. Their kit stays on them.
func _spill_pack(hero: Fighter) -> void:
	var case: Backpack = Run.party[heroes.find(hero)].case
	var held: Array = case.take_treasure()
	for i in case.torches:
		held.append({"kind": "torch"})
	for i in case.oil:
		held.append({"kind": "oil"})
	case.torches = 0
	case.oil = 0
	if held.is_empty():
		return
	drop_pile(held, hero.global_position)
	Events.say("%s's pack spills where they fell" % hero.display_name, Color("d8b65a"))


## Armour counts in a duel only while it's worn, and the weapon in hand is the one that swings.
func dress(who: int) -> void:
	heroes[who].put_on(HeroKits.dressed(Run.party[who]))
	Exploits.refit(heroes[who], Run.party[who].case)
	heroes[who].carries_lantern = Run.party[who].case.lantern


## Not destroyed: it falls apart and sinks into the floor, and the hunt starts over.
func _put_down(beast: Fighter) -> void:
	var hunter := Run.nemesis
	hunter.downs += 1
	hunter.checks = 0
	hunter.health = 1.0
	Run.hunt_in = Run.PATROL_EVERY
	Events.say("%s falls apart and sinks into the floor. It will be back." % beast.display_name, Lexicon.COLOR.nemesis)
	var relief := Nemeses.relief(hunter.charge, hunter.downs)
	if relief > 0.0:
		Tension.add(-minf(relief, Tension.value - Nemeses.PER_CHARGE), "It's put down")
	for treasure: Array in Nemeses.spoils(hunter.shape, hunter.charge, hunter.downs):
		stow(Items.treasure(treasure), null, beast.global_position)
	create_tween().tween_property(beast, "position:y", -2.5, 2.0).set_delay(1.0)
	for pack in packs:
		if beast in pack.members:
			for courtier in pack.active_members():
				if courtier != beast and courtier.has_meta("court"):
					courtier.collapse()  # its court falls with it
			pack.member_resolved(beast)


## Leaving doesn't heal it. It waits for you.
func _remember_the_nemesis() -> void:
	for pack in packs:
		if pack.race == "nemesis":
			for beast in pack.active_members():
				Run.nemesis.health = beast.hp / beast.max_hp


# --- Patrols ---

func _patrols() -> Array:
	return MINE_PATROLS if info.get("mine", false) else PATROLS


## Who walks the Deep Workings' galleries.
const MINE_PATROLS: Array = [
	[],
	["workings", ["taken_miner", "taken_miner"]],
	["workings", ["taken_miner", "taken_miner", "taken_miner"]],
	["workings", ["deep_ghoul", "taken_miner"]],
	["workings", ["deep_ghoul", "deep_ghoul", "taken_miner"]],
]


func _patrol_route() -> Array[Vector3]:
	var route: Array[Vector3] = [entrance_point()]
	for i in int(info.chain):
		route.append(_ground(tiles[i].box.get_center()))
	route.append(exit_point())
	return route


## which: a row of _patrols(). They come in by the door farther from you, walk every room and go.
## hunting: they broke through a Checkpoint, and come straight for you. Hands back the pack, or null.
func send_patrol(which: int, hunting := false) -> Pack:
	var row: Array = _patrols()[which]
	if row.is_empty():
		Events.say("Footsteps pass by outside", Color("8d8a80"))
		return null
	var route := _patrol_route()
	var hero := nearest_hero(route[0])
	if hero and hero.global_position.distance_to(route[0]) < hero.global_position.distance_to(route[-1]):
		route.reverse()
	var ids: Array[String] = []
	ids.assign(row[1])
	var pack := _make_pack(row[0], ids, [route[0], route[0].lerp(route[1], 0.15)])
	if hunting:
		_assaulted = true
		pack.turn_hostile(nearest_hero(route[0]))
		Events.say("The patrol is through the Checkpoint", Color("c2452d"))
		Sfx.play("alarm", null, -6.0)
		return pack
	pack.passing = true
	for member in pack.members:
		member.brain.patrol = route.duplicate()
	Events.say("A patrol is coming through", Color("e0913a"))
	Sfx.play("alarm", null, -14.0)
	return pack


# --- The support crew ---

## Someone wants to camp at this place's fire: the crew moves up and holds it as a Checkpoint, and a
## patrol may test it. False if one breaks through: fight it, then camp. Once a visit.
func hold_checkpoint() -> bool:
	if _crew_checked:
		return true
	_crew_checked = true
	checkpoint = Run.crew.hold(int(info.id), Followers.qualities(str(info.kind), true))
	if checkpoint.is_empty():
		return true
	var roster := _patrols()
	var which := Run.crew.draw(roster, Tension.tier())
	var row: Array = roster[which]
	var met := Run.crew.meet(Followers.danger(row[1]) if not row.is_empty() else 0.0)
	for line: String in met.lines:
		Events.say(line, Color("c2452d") if met.outcome == "broke" else Color("9fc08a"))
	if met.outcome == "broke":
		send_patrol(which, true)
		if is_instance_valid(player.fighter):
			call_the_officers(player.fighter.global_position)
		return false
	return true


## Rested at a Checkpoint: the Officers do their work. at: the fire.
func checkpoint_rested(at: Vector3) -> void:
	if checkpoint.is_empty():
		return
	for line in Run.crew.rested():
		Events.say(line, Color("9fc08a"))
	read_around(at, Run.crew.foresight)
	Run.crew.foresight = {}


## Coming in from a Checkpoint where the Seer or Scholar read the way ahead.
func _read_ahead() -> void:
	if not Run.crew.foresight.is_empty():
		read_around(_door_in, Run.crew.foresight)
		Run.crew.foresight = {}


## The Seer marks traps, and the Scholar finds hidden doors, within their reach of a spot.
## sight: {seer: metres, scholar: metres}, -1 for nobody.
## told: who did the telling, for the line.
func read_around(at: Vector3, sight: Dictionary, told := "The Officers' reading") -> int:
	var found := 0
	for trap: Trap in _traps:
		if trap.armed and not trap.spotted and trap.global_position.distance_to(at) < float(sight.get("seer", -1.0)):
			trap.spot()
			found += 1
	for door in secrets:
		if not door.found and door.global_position.distance_to(at) < float(sight.get("scholar", -1.0)):
			door.reveal(null, false)
			found += 1
	if found:
		Events.say("%s turns up %d hidden thing%s" % [told, found, "" if found == 1 else "s"], Color("b98ad9"))
	return found


## Porters fetch the fallen while the supply line holds. Cut it, and you carry your own.
func porters() -> bool:
	return not Run.crew.cut


# --- Queries ---

## Why nobody can camp here just now, or "".
func camp_problem() -> String:
	return ""


func banner() -> String:
	return ["Case the node", "It goes loud", "Node secured"][phase]



## Everyone on the party's side that foes see and strike: the heroes, their beasts and the Followers.
func party_fighters() -> Array[Fighter]:
	if beasts.is_empty() and followers.is_empty():
		return heroes
	var out := heroes.duplicate()
	out.append_array(beasts)
	out.append_array(followers)
	return out


func nearest_hero(to: Vector3) -> Fighter:
	var best: Fighter = null
	for hero in heroes:
		if hero.is_up() and (best == null or hero.global_position.distance_to(to) < best.global_position.distance_to(to)):
			best = hero
	return best


## Somewhere far from the party, for denizens who have had enough.
func flee_point(from: Vector3) -> Vector3:
	var hero := nearest_hero(from)
	var best := from
	var best_d := -1.0
	for placed in tiles:
		var spot := _ground(placed.box.get_center())
		var d := spot.distance_to(hero.global_position) if hero else 0.0
		if d > best_d:
			best_d = d
			best = spot
	return best


## Where you stand to use each door.
func entrance_point() -> Vector3:
	return _ground(Stitcher.door(tiles[0], tiles[0].entry) * Vector3(0, 0, DungeonDoor.SET_BACK))


func exit_point() -> Vector3:
	var last := tiles[info.chain - 1]
	return _ground(Stitcher.door(last, last.exit) * Vector3(0, 0, DungeonDoor.SET_BACK))


## Not counting the Nemesis: it walks secured ground as easily as the Bloom.
func enemies_left() -> int:
	var count := 0
	for pack in packs:
		if pack.race != "nemesis":
			count += pack.active_members().size()
	return count


func objective() -> String:
	if phase == Phase.SECURED:
		return "Node secured. Take what you can and find the far door."
	if phase == Phase.CASING:
		return "Case the node. Find the far door, or deal with those in the way."
	return "%d hostile%s left. Cut them down, or lose them and reach the far door." % [enemies_left(), "" if enemies_left() == 1 else "s"]


# --- Orders from the player ---

## One controller a seat. The host leads; everyone else takes their own hero, or the next free one, and
## anyone left over watches until a hero comes free.
func _seat_players() -> void:
	for seat in Controls.seats:
		# Online players are played on the host's copy. A guest's own copy seats only its own.
		if seat.is_remote() and mirror:
			continue
		players.append(_new_player(seat))
	player = players[0]
	player.take(heroes[Run.lead] if heroes[Run.lead].is_up() else _other_hero(heroes[Run.lead], player))
	# Everyone chose a hero in seat order, so the party is in seat order too.
	for i in range(1, players.size()):
		var p := players[i]
		var own := heroes[(Run.lead + i) % heroes.size()]
		var next := own if own.is_up() and driver(own) == null else _other_hero(own, p)
		if next:
			p.take(next)
		else:
			p.watch(player.fighter)


## Nothing in here thinks for itself: the host's fighters come in as puppets, and nothing ticks.
func _become_a_mirror() -> void:
	Tension.ticking = false
	Net.mirror(self)
	for thing in get_tree().get_nodes_in_group("interactables"):
		thing.process_mode = Node.PROCESS_MODE_DISABLED


func _new_player(seat: Seat) -> PlayerController:
	var p := PlayerController.new()
	p.level = self
	p.seat = seat
	p.case_requested.connect(func(who: PlayerController) -> void: case_requested.emit(who))
	p.chart_wanted.connect(func(who: PlayerController) -> void: chart_wanted.emit(who))
	add_child(p)
	return p


# --- Marching order ---

const CALM_TO_LEAD := 2.0         ## seconds of quiet before the one in front leads again
## When a hero of the party was last struck, or struck at.
var _last_struck := -100.0


## The party in marching order, those standing and inside.
func marching_line() -> Array[Fighter]:
	var line: Array[Fighter] = []
	for i in Run.march():
		if i < heroes.size() and heroes[i].is_up() and heroes[i].visible and not heroes[i].escaped:
			line.append(heroes[i])
	return line


## Who walks in front for this player: the first in line nobody else is driving. Null with no order set.
func point_man(for_player: PlayerController) -> Fighter:
	if Run.marching.is_empty() or for_player != player:
		return null
	for hero in marching_line():
		if driver(hero) in [null, for_player]:
			return hero
	return null


## No fight on, nobody hunting the party, and nobody struck lately: the one in front may lead.
func calm() -> bool:
	if Tension.fighting or clock - _last_struck < CALM_TO_LEAD:
		return false
	return not packs.any(func(p: Pack) -> bool:
		return p.active_members().any(func(m: Fighter) -> bool: return m.brain.mood == EnemyBrain.Mood.COMBAT))


func _on_struck(_attacker: Node3D, victim: Node3D, _result: int, _at: Vector3) -> void:
	if victim in heroes or _attacker in heroes:
		_last_struck = clock


## The player driving this hero, if anyone is.
func driver(hero: Fighter) -> PlayerController:
	for p in players:
		if p.fighter == hero and p.watching == null and not p.away:
			return p
	return null


## The seats changed mid-run. Whoever is still playing keeps their hero, newcomers take a free one or
## watch, and the heroes of those who left go back to the AI. Seats are matched by device; going
## from one player to several or back, the one who was playing stays the host.
func reseat() -> void:
	var left := players.duplicate()
	var next: Array[PlayerController] = []
	var fresh: Array[Seat] = []
	for seat in Controls.seats:
		if seat.is_remote() and mirror:
			continue
		var found: PlayerController = null
		for p: PlayerController in left:
			if p.seat.same_as(seat):
				found = p
				break
		if found == null and not seat.is_remote():
			for p: PlayerController in left:
				if not p.seat.is_remote() and (p.seat.device == Seat.ANY or seat.device == Seat.ANY):
					found = p
					break
		if found:
			left.erase(found)
			found.seat = seat
			found.camera.seat = seat
			next.append(found)
			if found.away:
				_return_player(found)
		else:
			fresh.append(seat)
			next.append(null)
	# Those who left let go first, so newcomers can take their heroes.
	for p: PlayerController in left:
		_release(p)
		p.camera.queue_free()
		p.queue_free()
	# Newcomers count as soon as they sit, so two never take the same hero.
	players.assign(next.filter(func(p: PlayerController) -> bool: return p != null))
	for i in next.size():
		if next[i] == null:
			var p := _new_player(fresh.pop_front())
			next[i] = p
			players.append(p)
			var free := _other_hero(null, p)
			if free:
				p.take(free)
			else:
				var someone := heroes.filter(func(h: Fighter) -> bool: return not h.escaped and h.state != Fighter.State.DEAD)
				if not someone.is_empty():
					p.watch(someone[0])
	players = next
	player = players[0]
	if player.watching == null and is_instance_valid(player.fighter):
		Run.lead = heroes.find(player.fighter)
	_update_leaders()


## This player's hero goes back to the AI.
func _release(p: PlayerController) -> void:
	var hero := p.fighter if p.watching == null and not p.away else null
	p.step_away()
	if hero and hero.is_up():
		squad.enlist(hero)


func _on_seat_dropped(seat: Seat) -> void:
	for p in players:
		if p.seat == seat and not p.away:
			var hero := p.fighter if p.watching == null else null
			_release(p)
			Events.say("Player %d's controller is gone.%s" % [players.find(p) + 1, " The AI has %s" % hero.display_name if hero else ""], Color("e0913a"))
			_update_leaders()


func _on_seat_returned(seat: Seat) -> void:
	for p in players:
		if p.seat == seat and p.away:
			_return_player(p)
			Events.say("Player %d is back" % (players.find(p) + 1), Color("d8b65a"))
			_update_leaders()


## Back from away: your own hero if nobody else has taken them, else a free one, else watch.
func _return_player(p: PlayerController) -> void:
	p.away = false
	var own := p.fighter
	if p.watching == null and is_instance_valid(own) and own.is_up() and not own.escaped and driver(own) in [null, p]:
		p.take(own)
		return
	var free := _other_hero(own, p)
	if free:
		p.take(free)
	elif p.watching == null:
		var someone := heroes.filter(func(h: Fighter) -> bool: return h != own and not h.escaped and h.state != Fighter.State.DEAD)
		if not someone.is_empty():
			p.watch(someone[0])


func swap_hero(who: PlayerController = null) -> void:
	if who == null:
		who = player
	var before := who.fighter
	var next := _other_hero(before, who)
	if next:
		who.take(next)
		squad.enlist(before)
		if who == player:
			Run.lead = heroes.find(next)
		_update_leaders()


## Your hero is out, or dead. Whoever nobody else is driving in here is yours now, standing or not.
## If there's nobody, you watch the others.
func _take_over_inside(who: PlayerController = null) -> void:
	if who == null:
		who = player
	if _giving_up or who.away:
		return
	var before := who.fighter
	var next := _other_hero(before, who)
	if next == null:
		for hero in heroes:
			if hero != before and hero.needs_help() and driver(hero) == null and (next == null or hero.stable and not next.stable):
				next = hero
	if next == null:
		var others := heroes.filter(func(h: Fighter) -> bool: return driver(h) != null and h != before)
		if not others.is_empty():
			who.watch(others[0])
		return
	take_over(next, who)


## You drive this hero now.
func take_over(next: Fighter, who: PlayerController = null) -> void:
	if who == null:
		who = player
	who.take(next)
	if who == player:
		Run.lead = heroes.find(next)
	_update_leaders()
	Events.say("%s %s now" % ["You are" if players.size() == 1 else "Player %d is" % (players.find(who) + 1), next.display_name], Color("d8b65a"))
	# Whoever was watching for want of a hero may have one now.
	for p in players:
		if p.watching and p != who and not p.away:
			var free := _other_hero(null, p)
			if free:
				p.take(free)


# --- Leaving ---

## Is anyone in danger of being abandoned? If not, the party goes through a door as one.
func in_trouble() -> bool:
	return Tension.fighting or not left_behind().is_empty()


## Who would still be in here if this hero went through the door now.
func staying_inside(hero: Fighter) -> Array[Fighter]:
	if not in_trouble():
		return []
	return heroes.filter(func(h: Fighter) -> bool:
		if h == hero or h.escaped or h.state == Fighter.State.DEAD or _is_coming(h, hero):
			return false
		return h.carried_by == null or not (h.carried_by == hero or _is_coming(h.carried_by, hero)))


## Standing at the door too, and not busy with the fallen.
func _is_coming(friend: Fighter, hero: Fighter) -> bool:
	return friend != hero and friend.is_up() and friend.flat_distance(hero) < GATHERED \
		and (friend.carrying != null or not friend.brain.helping)


## A hero goes through a door with whoever is beside them. True if that was the last of the party,
## or there was no danger and everyone left together. Otherwise you play on as someone still inside.
func go_out(hero: Fighter, onward: bool) -> bool:
	if _done:
		return true
	_passed = _passed or onward
	var staying := staying_inside(hero)
	if staying.is_empty():
		_end()
		return true
	for friend in heroes.duplicate():
		if friend == hero or friend.is_up() and _is_coming(friend, hero):
			escape(friend)
	var out := players.filter(func(p: PlayerController) -> bool: return p.watching == null and not p.away and p.fighter.escaped)
	if out.is_empty():
		return false
	var standing := heroes.filter(func(h: Fighter) -> bool: return h.is_up())
	if standing.is_empty():
		_end()  # only the fallen and the dead are left in here: nobody gets them out now
		return true
	# While any player is still on their feet in here, the rest watch them, or take a free hero.
	var playing := players.any(func(p: PlayerController) -> bool: return p.watching == null and not p.away and not p.fighter.escaped and p.fighter.is_up())
	if playing or stranded.get_connections().is_empty():
		for p in out:
			_take_over_inside(p)
	else:
		stranded.emit(standing)
	return false


## Out with whoever got out: anyone still standing inside is lost, and so is everyone lying in here.
func abandon_inside() -> void:
	_stranded.assign(heroes.filter(func(h: Fighter) -> bool: return h.is_up()))
	_end()


## Everyone who is getting out has. If any went on, the party meets up beyond the far door.
func _end() -> void:
	if _passed:
		leave()
	else:
		retreat()


## Out and safe, with whoever is on their shoulder, whatever becomes of the rest.
func escape(hero: Fighter) -> void:
	var friend := hero.carrying
	hero.put_down()
	if friend:
		_hand_over(friend)
	hero.escaped = true
	hero.target = null
	hero.retire()
	Events.say("%s gets out" % hero.display_name, Color("9fc08a"))


## After a rout: some got out, nobody inside is standing, and nobody is coming back for them.
func _leave_the_fallen() -> void:
	_giving_up = true
	for hero in heroes:
		if hero.needs_help():
			hero._die()
	_end()


func start_parley(pack: Pack, hero: Fighter) -> void:
	pack.begin_parley(hero)
	# The whole party listens: the talk has the screen.
	for p in players:
		p.enabled = false
	var speaker := driver(hero) if driver(hero) else player
	speaker.camera.look_target = pack.leader()
	var session := ParleySession.new(pack, hero, _rng)
	session.seat = speaker.seat
	# An online speaker picks the words on their own screen; this one follows along.
	if speaker.seat.is_remote():
		Net.open_parley(session)
	session.ended.connect(func(_how: String) -> void:
		for p in players:
			p.enabled = true)
	parley_requested.emit(session)


## They've surrendered: the same wheel, to say what becomes of them.
func start_verdict(pack: Pack, hero: Fighter) -> void:
	for p in players:
		p.enabled = false
	var speaker := driver(hero) if driver(hero) else player
	speaker.camera.look_target = pack.kneeling()[0]
	var session := Verdict.new(pack, hero, _rng)
	session.seat = speaker.seat
	if speaker.seat.is_remote():
		Net.open_parley(session)
	session.ended.connect(func(_how: String) -> void:
		for p in players:
			p.enabled = true)
	parley_requested.emit(session)


## The hero kneels: stand still until whoever shows the offer calls leave_shrine().
func visit_shrine(shrine: Shrine, hero: Fighter) -> void:
	for p in players:
		p.enabled = false
	shrine_requested.emit(shrine, hero)


func leave_shrine() -> void:
	for p in players:
		p.enabled = true


func leave() -> void:
	if _done:
		return
	_done = true
	var secured := enemies_left() == 0
	if not went_loud and not secured:
		Tension.add(Tension.GHOSTED, "Passed unseen")
	_break_promises()
	_pack_up()
	finished.emit(secured)


## Back out through the entrance. Costs Tension. Anyone still lying inside is lost.
func retreat() -> void:
	if _done:
		return
	_done = true
	var secured := enemies_left() == 0
	if not secured:
		Tension.add(Tension.RETREAT, "You fall back")
	_pack_up()
	retreated.emit(secured)


func _pack_up() -> void:
	_remember_the_nemesis()
	var abandoned := left_behind()
	for i in heroes.size():
		var hero := heroes[i]
		var member := Run.party[i]
		var was_alive: bool = member.alive
		member.alive = hero.state != Fighter.State.DEAD and not hero in abandoned and not hero in _stranded
		if was_alive and hero.state == Fighter.State.DEAD:
			member.deaths += 1
			Run.crew.moved("hero_died")
		if was_alive and (hero in abandoned or hero in _stranded):
			member.lost = true  # no body for the healer
			Run.crew.moved("hero_lost")
		member.exhaustion = hero.exhaustion
		member.dread = hero.dread
		member.dread_meter = hero.dread_meter
		if not self is JourneyLevel:
			member.blessed = hero.blessing
		member.stood = hero.stood
		for key: String in Heritage.MEMBER_MARKS:
			if member.spent.has(key) and not hero.spent.has(key):
				hero.spent[key] = member.spent[key]  # used up by a check while here, on the member
		member.spent = hero.spent
		Rituals.carry_out(hero, member)  # Tongues of Ink
		Alchemy.carry_out(hero, member)  # a Weapon Oil, a potion's minutes
		Disease.carry_out(hero, member)  # Rat Fever
		member.corroded = hero.corroded
		if member.alive:
			member.drained = hero.drained
			member.hp = hero.max_hp * CARRIED_OUT if hero.state == Fighter.State.DOWNED else hero.hp
		if is_instance_valid(hero.beast) and hero.beast.state != Fighter.State.DEAD:
			member.beast_hp = hero.beast.hp if hero.beast.is_up() else 0.0
	_followers_out()
	_horses_out()
	if not Run.party[Run.lead].alive and Run.anyone_alive():
		Run.lead = Run.party.find_custom(func(m: Dictionary) -> bool: return m.alive)
	Run.lose_packs()
	_remember()


## A node remembers its dead, its opened chests and its sprung traps, so coming back is
## finishing the job, not starting over. Survivors have had time to heal.
func _remember() -> void:
	var pack_notes: Array = []
	for i in _residents:
		var pack := packs[i]
		var alive: Array = pack.members.map(func(m: Fighter) -> bool: return m.is_up() and (not m.pacified or pack.state == Pack.State.PACIFIED))
		pack_notes.append({"alive": alive, "peace": pack.state == Pack.State.PACIFIED, "talked": pack.parley_spent})
	info.memory = {
		"packs": pack_notes,
		"props": _props.map(func(p: Interactable) -> bool: return p.enabled),
		"traps": _traps.map(func(t: Trap) -> Array: return [t.armed, t.spotted]),
		"bars": shortcuts.map(func(b: ShortcutBar) -> bool: return b.open),
	}


func _recall() -> void:
	if not info.has("memory"):
		return
	var reclaimed := int(info.get("reclaimed", 0))
	# In Bloom, something moves back in: the largest pack that was put down or driven off.
	var returning := -1
	if reclaimed >= Tension.Tier.IN_BLOOM:
		for i in _residents:
			if not info.memory.packs[i].alive.has(true) and (returning < 0 or packs[i].members.size() > packs[returning].members.size()):
				returning = i
	for i in _residents:
		if i == returning:
			continue
		var note: Dictionary = info.memory.packs[i]
		var pack := packs[i]
		pack.parley_spent = note.talked
		for j in range(pack.members.size() - 1, -1, -1):
			if not note.alive[j]:
				pack.members[j].state = Fighter.State.DEAD
				pack.members[j].retire()
		if note.peace:
			pack.state = Pack.State.PACIFIED
			for member in pack.active_members():
				member.brain.pacify()
		elif pack.active_members().is_empty():
			pack.state = Pack.State.GONE
	for i in _props.size():
		if not info.memory.props[i]:
			_props[i].restore_used()
	for i in _traps.size():
		if reclaimed > 0:
			break  # set again, and hidden again
		if not info.memory.traps[i][0]:
			_traps[i].disable()
		elif info.memory.traps[i][1]:
			_traps[i].spot()
	var bars: Array = info.memory.get("bars", [])
	for i in mini(bars.size(), shortcuts.size()):
		if bars[i]:
			shortcuts[i].swing_open(false)  # a way back stays a way back


# --- Boons and Omen ---

func _announce() -> void:
	var reclaimed := int(info.get("reclaimed", 0))
	if reclaimed > 0:
		var news: Array[String] = ["its traps are set again"]
		if overgrown:
			news.append("a side way has grown shut")
		if reclaimed >= Tension.Tier.IN_BLOOM:
			news.append("something has moved back in")
		Events.say("The Bloom has crept back in: %s." % ", ".join(news), Tension.TIER_COLOR[mini(reclaimed, 3)])
	if info.has("memory"):
		return
	for id: String in info.boons:
		Events.say("%s: %s" % [Boons.DATA[id].name, Boons.DATA[id].text], Color("9fc08a"))
	for id: String in info.omens:
		Events.say("Omen spent. %s: %s" % [Omens.DATA[id].name, Omens.DATA[id].text], Color("b98ad9"))


## Boons stay with the node they were spent on, even if you retreat and come back.
func _bless(hero: Fighter) -> void:
	if "red_edge" in info.boons:
		hero.damage_mult *= Boons.DAMAGE
	if "stone_skin" in info.boons:
		hero.hurt_mult *= Boons.TOUGHNESS
	if "soft_tread" in info.boons:
		hero.add_effect("hushed", INF)
	if "mending" in info.boons and not info.has("memory"):
		hero.hp = hero.max_hp


func _raise_the_mended(delta: float) -> void:
	for entry: Array in _rising.duplicate():
		entry[1] -= delta
		var down: bool = entry[0].state == Fighter.State.DOWNED and not entry[0].escaped
		if entry[1] <= 0.0 or not down:
			_rising.erase(entry)
			if down:
				entry[0].revive()
				Events.say("%s gets back up" % entry[0].display_name, Color("9fc08a"))


## Bloodlust: the dead one's friends saw it.
func _enrage(body: Fighter, pack: Pack) -> void:
	for member in pack.active_members():
		if member.flat_distance(body) < 12.0 and member.can_see(body.global_position + Vector3.UP * 0.5):
			member.add_effect("frenzied", Omens.FRENZY_TIME)


## What a pack does with a point of the dungeon's Omen, once a fight has gone on a while.
func _spend_omen(pack: Pack) -> void:
	if Run.omen <= 0 or pack.omen_spent or pack.state != Pack.State.HOSTILE:
		return
	for member in pack.active_members():
		var move: Dictionary = member.data.get("omen_move", {})
		if member.brain.mood != EnemyBrain.Mood.COMBAT or move.is_empty() or pack.fought < OMEN_AFTER and not move.get("at_start", false):
			continue
		if move.has("raises"):
			var at := pack.members.find_custom(func(m: Fighter) -> bool:
				return m.state == Fighter.State.DEAD and m.data.get("omen_move", {}).has("raises") and not m.last_type in ["Crush", "Radiant"])
			if at < 0:
				continue
			pack.members[at].rise(move.raises)
			pack.members[at].brain.engage(nearest_hero(pack.members[at].global_position))
		elif move.has("brings"):
			var ids: Array = move.brings
			if move.has("roll"):
				ids = []
				for i in _rng.randi_range(1, int(move.roll)):
					ids.append(move.brings[0])
			if move.has("delay"):
				get_tree().create_timer(float(move.delay), false).timeout.connect(_bring.bind(pack, ids, _far_edge()))
			else:
				_bring(pack, ids, member.global_position)
		elif move.has("scatter"):
			for goblin in pack.active_members():
				if goblin.data.get("omen_move", {}).has("scatter"):
					goblin.add_effect("scattering", MonsterMoves.SCATTER_TIME)
		elif move.has("form_up"):
			for hob in pack.active_members():
				if hob.data.get("shield_wall", false):
					hob.add_effect("forming", MonsterMoves.FORM_UP_TIME)
		elif move.has("frenzy"):
			pack.frenzy = true
		elif move.has("drops"):
			var prey := nearest_hero(member.global_position)
			if prey == null:
				continue
			member.global_position = prey.global_position + prey.forward() * 1.2 + Vector3.UP * 2.5
			if not Talents.has(prey, "aware") and not Heritage.unsurprised(prey):  # Twitching Nose
				prey.stagger(MonsterMoves.DROP_DAZE)
		pack.omen_spent = true
		Run.omen -= 1
		if RangerPaths.breaks_omen(member):
			Events.say("Omen spent, and shot down before it takes hold.", Color("b98ad9"))
			return
		Events.say("Omen spent. %s" % move.text, Color("b98ad9"))
		Sfx.play("alarm", member, -10.0)
		return


## Those an Omen move brings, round a point, straight into the fight.
func _bring(pack: Pack, ids: Array, around: Vector3) -> void:
	if _done:
		return
	for i in ids.size():
		var spot := around + Vector3.RIGHT.rotated(Vector3.UP, TAU * i / ids.size()) * 1.6
		_add_foe(pack, ids[i], _ground(spot)).brain.engage(nearest_hero(spot))


## The way in farther from the party: where those who answer a howl come from.
func _far_edge() -> Vector3:
	var route := _patrol_route()
	var hero := nearest_hero(route[0])
	if hero and hero.global_position.distance_to(route[0]) < hero.global_position.distance_to(route[-1]):
		return route[-1]
	return route[0]


## Everyone the players drive is running: the Nemesis's clock stands still.
func outrunning() -> bool:
	var runners := players.filter(func(p: PlayerController) -> bool: return p.fighter != null and p.fighter.is_up())
	return not runners.is_empty() and runners.all(func(p: PlayerController) -> bool: return p.fighter.sprinting and p.fighter.velocity.length() > 1.0)


func ground_at(point: Vector3) -> Vector3:
	return _ground(point)


## Stone flung out of a wall: a few blocks that tumble and stay.
func rubble_at(at: Vector3) -> void:
	for i in 5:
		var block := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3.ONE * _rng.randf_range(0.2, 0.45)
		block.mesh = box
		block.material_override = load("res://materials/rubble.tres")
		add_child(block)
		block.global_position = at + Vector3(_rng.randf_range(-1.2, 1.2), box.size.y * 0.5, _rng.randf_range(-1.2, 1.2))
		block.rotation.y = _rng.randf() * TAU
	Sfx.play("block", null, -2.0)


# --- The Hollow King ---

## Rise: what died near the King gets up in his court. A hero's body walks, but not their soul.
func _rise_in_court(body: Fighter, king: Fighter) -> void:
	if _done or not king.is_up() or body.state != Fighter.State.DEAD or body.carried_by != null:
		return
	var pack: Pack = (king.brain as EnemyBrain).pack
	var stats := Enemies.data("zombie").duplicate(true)
	stats.name = "%s's body" % body.display_name if body.faction == Fighter.Faction.PARTY else "The risen %s" % body.display_name.to_lower()
	stats.look = body.data.look.duplicate(true)
	stats.look.erase("form")
	if body.data.look.has("form"):
		stats.look = Enemies.data("zombie").look.duplicate(true)
	var risen := Fighter.spawn("zombie", stats, Fighter.Faction.DENIZEN)
	add_child(risen)
	risen.global_position = body.global_position + Vector3.UP * 0.05
	risen.brain = EnemyBrain.new(risen, self, pack)
	risen.add_child(risen.brain)
	risen.set_meta("court", true)
	risen.set_meta("body", body)
	pack.members.append(risen)
	risen.brain.engage(nearest_hero(risen.global_position))
	body.visible = false
	Events.say("%s gets up in the Hollow King's court" % body.display_name, Lexicon.COLOR.nemesis)


## A walking body falls again: the corpse lies where it fell, and can still be raised.
func _lay_down(risen: Fighter) -> void:
	var body: Fighter = risen.get_meta("body")
	risen.remove_meta("body")
	if is_instance_valid(body):
		body.global_position = risen.global_position
		body.visible = true
	risen.visible = false


# --- Phases ---

func _breach() -> void:
	Tension.add(Tension.ALARM, "The door comes down")
	Events.say("Breach! They're off balance.", Color("e0913a"))
	_go_loud()
	for pack in packs:
		for member in pack.active_members():
			member.add_effect("exposed", SURPRISE_TIME)
			member.brain.awareness = 0.5


func _go_loud() -> void:
	if phase != Phase.CASING:
		return
	phase = Phase.LOUD
	went_loud = true
	Sfx.play("alarm")
	# Casing pays off here: whatever you marked is easier to kill.
	var marked := 0
	for pack in packs:
		for member in pack.active_members():
			if member.has_effect("marked"):
				member.add_effect("exposed", EXPOSED_TIME)
				marked += 1
	if marked:
		Events.say("%d marked foes exposed: +25%% damage" % marked, Color("e0913a"))
	squad.stand_easy()
	phase_changed.emit(phase)


func _check_secured() -> void:
	if phase == Phase.SECURED or enemies_left() > 0:
		return
	phase = Phase.SECURED
	Tension.add(Tension.SECURED, "Node secured")
	Events.say("Node secured", Color("9fc08a"))
	short_rest()
	squad.stand_easy()
	phase_changed.emit(phase)


## A short rest for the party: a node secured, a hungry or broken night. What comes back once a short rest
## comes back, and Hit Dice are spent.
func short_rest() -> void:
	for hero in heroes:
		Spells.short_rest(hero)  # a short rest: Channel Divinity back, Corrupt dice clean
		Exploits.secured(hero)  # Exploit Dice back, thrown daggers found
		WarPaths.secured(hero)  # War Dice back
		Oaths.secured(hero)  # Sacred Weapon, Rebuke, Blade Techniques
		Domains.secured(hero)  # War Priest, Warding Flare
		RoguePaths.secured(hero)  # Killing Blow, Field Medic, charges
		RangerPaths.secured(hero)  # Starfall, Spellbreaking Shot
		ArcanePaths.secured(hero)  # Bladesong
		Thrown.secured(hero, _piles)  # thrown weapons found again
		Ammo.recover(hero)  # and half the arrows
		Talents.secured(hero)  # Drill Routine
		Heritage.secured(hero)  # Draconic Breath, Quick Escape
		HitDice.short_rest(hero)  # wounds bound, after the traits that heal
		Luck.short_rest(hero)  # Lucky Break
	Materials.secured(heroes)  # Living Bark
	Enchants.secured(heroes)  # the Item Powers' Rally, the Amulet of the Hearth, the Belt of Endurance


func _on_pack_alerted(pack: Pack) -> void:
	if pack.race == "nemesis":
		_go_loud()
		return
	if phase == Phase.CASING:
		Events.say("They've seen you!", Color("c2452d"))
		Tension.add(Tension.ALARM, "Alarm raised")
		_go_loud()
	var head := pack.leader()
	if head == null:
		return
	# Shouting carries. Neighbours of the same people come running.
	for other in packs:
		if other == pack or other.state != Pack.State.CALM or other.race != pack.race or other.leader() == null:
			continue
		if other.leader().global_position.distance_to(head.global_position) < 16.0:
			for member in other.active_members():
				member.brain._become_suspicious(head.global_position)


func _on_pack_challenged(pack: Pack) -> void:
	if Beasts.soothable(pack) and not pack.will_talk():
		Events.say("The %s have your scent, and stop to watch. Back off, or offer a treat." % Enemies.PEOPLE[pack.race], Color("c9a24b"))
		return
	Events.say("The %s have made you out. Talk, back off, or draw." % (Enemies.PEOPLE[pack.race]), Color("c9a24b"))


func _on_pack_resolved(pack: Pack, how: String) -> void:
	if how in ["passage", "yielded", "soothed", "surrendered"]:
		earn(Run.EXP_DEED, pack.leader().global_position if pack.leader() else _door_in)
		if how != "surrendered":
			Run.crew.moved("mercy")  # a surrender's mercy is in what you do next (Verdict)
	if how in ["surrendered", "gone"]:
		Doings.drop_spoils(pack, _sign_rng)
	if how == "gone":
		_keep_promises(pack)
	_check_secured()


## The party gave its word to somebody that this pack would be dealt with.
func _keep_promises(beaten: Pack) -> void:
	for pack in packs:
		if pack.promise == "revenge" and pack.promised_on == beaten:
			pack.promise = ""
			Run.shift_standing(pack.race, Doings.KEPT_WORD)
			Events.say("You kept your word to the %s. They'll remember it." % Enemies.PEOPLE[pack.race], Color("9fc08a"))


## Something in a room was taken. If you'd promised whoever lives there not to, they come for you.
func _taken(at: Vector3) -> void:
	for pack in packs:
		if pack.promise == "ground" and pack.state == Pack.State.PACIFIED and RoomReading.room_at(self, at) == pack.room:
			pack.promise = ""
			Events.say("You gave your word. The %s saw that." % Enemies.PEOPLE[pack.race], Color("c2452d"))
			pack.turn_hostile(nearest_hero(at))  # which costs standing, as striking them would


## Gone, and a promised revenge not taken.
func _break_promises() -> void:
	for pack in packs:
		if pack.promise == "revenge" and pack.promised_on and not pack.promised_on.active_members().is_empty():
			pack.promise = ""
			Run.shift_standing(pack.race, Doings.BROKEN_WORD)
			Events.say("You left without keeping your word to the %s." % Enemies.PEOPLE[pack.race], Color("c2452d"))


## Where Experience is counted, for something that happened here: one place, with one cap.
## Empty where nothing is earned.
func exp_key(_at: Vector3) -> String:
	return "%s:%d:%d" % [Run.contract, Run.depth, int(info.id)]


func earn(amount: int, at: Vector3) -> void:
	if not mirror:
		Run.earn(amount, exp_key(at))


func _on_fighter_died(fighter: Fighter) -> void:
	if fighter.data.has("nemesis"):
		_put_down(fighter)
		return
	if fighter.is_beast():
		_beast_died(fighter)
		return
	if fighter.is_follower():
		_follower_died(fighter)
		return
	if fighter.has_meta("quarry"):
		quarry_fell(fighter)
	if fighter.has_meta("body"):
		_lay_down(fighter)
	var king := Nemeses.near(get_tree(), fighter.global_position, "rises", Nemeses.CROWN_REACH)
	var preserved := fighter.faction == Fighter.Faction.PARTY and heroes.has(fighter) and heroes.find(fighter) < Run.party.size() \
		and Rituals.preserved(Run.party[heroes.find(fighter)])  # Preserve the Fallen
	if king and not fighter.has_meta("court") and fighter.carried_by == null and not preserved:
		_rise_in_court.call_deferred(fighter, king)
	if fighter.has_meta("court"):
		for pack in packs:
			if fighter in pack.members:
				pack.member_resolved(fighter)
		return
	if fighter.faction == Fighter.Faction.PARTY:
		Events.say("%s is dead" % fighter.display_name, Color("c2452d"))
		_spill_pack(fighter)
		for p in players:
			if p.fighter == fighter and p.watching == null:
				_take_over_inside(p)
		return
	earn(Run.EXP_DEED, fighter.global_position)
	for pack in packs:
		if fighter in pack.members:
			Grit.fell(pack, _rng)
			Nerve.fell(pack, fighter, _rng)
			if fighter.data.get("reassembles", false) and not fighter.last_type in ["Crush", "Radiant"] \
					and _rng.randf() < MonsterMoves.REASSEMBLE_CHANCE:
				get_tree().create_timer(MonsterMoves.REASSEMBLE_AFTER, false).timeout.connect(_reassemble.bind(fighter, pack))
	# Minions come in bands for the price of one, so each spills that much less.
	Tension.add(Tension.KILL / float(fighter.data.get("band", 1)), "Blood spilled")
	for pack in packs:
		if fighter in pack.members:
			Run.shift_standing(pack.race, -2.0 if fighter.data.get("minion", false) else -4.0)
			_drop_purse(fighter)
			_witness(fighter, pack)
			if "frenzy" in info.omens:
				_enrage(fighter, pack)
			if pack.frenzy:
				MonsterMoves.frenzy(pack, fighter)  # the orcs' Blood Frenzy
			pack.member_resolved(fighter)
	_check_secured()


## Reassemble: an Elite skeleton's bones pull back together, unless something crushed them or holy light burned them.
func _reassemble(bones: Fighter, pack: Pack) -> void:
	if _done or bones.state != Fighter.State.DEAD or bones.carried_by != null:
		return
	bones.rise(bones.max_hp * MonsterMoves.REASSEMBLE_HEALTH)
	if pack.state == Pack.State.GONE:
		pack.state = Pack.State.HOSTILE
	bones.brain.engage(nearest_hero(bones.global_position))
	Events.say("The bones pull themselves together, and %s stands again" % bones.display_name.to_lower(), Lexicon.COLOR.undead)


## A quiet kill only stays quiet if nobody was looking.
func _witness(body: Fighter, pack: Pack) -> void:
	for member in pack.active_members():
		if member.flat_distance(body) < 12.0 and not member.has_effect("sleep") \
				and member._faces(body, 160.0) and member.can_see(body.global_position + Vector3.UP * 0.5):
			pack.turn_hostile(nearest_hero(body.global_position))
			return


func _drop_purse(fighter: Fighter) -> void:
	Run.coins += int(_rng.randi_range(1, 4) * int(fighter.data.cost) * Tension.loot_mult())


func _on_fighter_downed(fighter: Fighter) -> void:
	Events.say("%s is down!" % fighter.display_name, Color("c2452d"))
	var place := heroes.find(fighter)
	if place >= 0 and "mending" in info.boons and not place in info.get_or_add("mended", []):
		info.mended.append(place)
		_rising.append([fighter, Boons.RISE_AFTER])


func _on_tension_tier(tier: int, previous: int) -> void:
	Events.say("The Bloom is %s" % ("stirring" if tier == 1 else Tension.TIER_NAME[tier].to_lower()), Tension.color())
	if tier > previous and tier >= Tension.Tier.BLOODTHIRSTY and phase != Phase.SECURED:
		_send_hunters()


## Crossing into the upper tiers drives something mad straight at you.
func _send_hunters() -> void:
	var hero := nearest_hero(Vector3.ZERO)
	if hero == null:
		return
	var spot := flee_point(hero.global_position)
	var row := _hunters()
	var ids: Array[String] = []
	ids.assign(row[1])
	var pack := _make_pack(row[0], ids, [spot, spot + Vector3(1.2, 0, 0)])
	pack.bloodthirsty = true
	pack.turn_hostile(hero)
	Events.say("Something comes hunting", Tension.color())


func _hunters() -> Array:
	if info.has("look") and Enemies.BY_RACE.has(info.race):
		var pool: Array = Enemies.pool(info.race, int(info.get("die", 12)))
		var count := 3 if Tension.tier() == Tension.Tier.IN_BLOOM else 2
		var ids: Array = []
		for i in count:
			ids.append(pool[_rng.randi_range(0, pool.size() - 1)])
		return [info.race, ids]
	if info.get("mine", false):
		return ["workings", ["deep_ghoul", "deep_ghoul"] if Tension.tier() == Tension.Tier.IN_BLOOM else ["deep_ghoul", "taken_miner"]]
	if Tension.tier() == Tension.Tier.IN_BLOOM:
		return ["orc", ["orc_raider", "orc_raider"]]
	return ["goblin", ["hobgoblin", "goblin_cutter", "goblin_cutter"]]


# --- Construction ---

func _build_environment() -> void:
	_environment.background_mode = Environment.BG_COLOR
	_environment.background_color = Color.BLACK
	_environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_environment.ambient_light_color = Color("56607a")
	_environment.ambient_light_energy = 0.26
	_environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	_environment.fog_enabled = true
	_environment.fog_density = 0.035
	_environment.ssao_enabled = true
	_environment.glow_enabled = true
	_environment.glow_intensity = 0.5
	var world := WorldEnvironment.new()
	world.environment = _environment
	add_child(world)


const OUT_OF_THE_WORLD := -30.0


## A denizen that fell through somewhere it shouldn't (down a shaft past its floor) is dead, not
## lurking forever where nobody can reach it to secure the place.
func _lost_below() -> void:
	if Engine.get_physics_frames() % 30 != 0:
		return
	for pack in packs:
		for foe in pack.members:
			if foe.state != Fighter.State.DEAD and foe.global_position.y < OUT_OF_THE_WORLD and foe.is_inside_tree():
				foe._die()


## Below a board job's stair: the same stone, older and colder, and less light to see it by.
func _deeper() -> void:
	if not info.get("lower", false):
		return
	_environment.ambient_light_color = LOWER_AMBIENT
	_environment.ambient_light_energy *= LOWER_LIGHT
	_environment.adjustment_brightness *= 0.9
	_environment.adjustment_saturation *= 0.75


const LOWER_AMBIENT := Color("3a4660")
const LOWER_LIGHT := 0.6


## The graphics setting changed: relight the air and the fires without rebuilding anything.
func restyle() -> void:
	_build_environment_again()
	_grade()
	for light in find_children("*", "Light3D", true, false):
		if light is OmniLight3D and (light as OmniLight3D).shadow_enabled:
			Graphics.dress_light(light as Light3D)
	for sparks in get_tree().get_nodes_in_group("embers"):
		var fire := sparks.get_parent()
		sparks.visible = Graphics.fancy()
		(sparks as GPUParticles3D).emitting = Graphics.fancy() and (not fire is Torch or (fire as Torch).lit)


## Vignette and grain, with the fancier looks.
func _grade() -> void:
	var old := get_node_or_null("Grade")
	if old:
		old.free()
	if Graphics.fancy():
		add_child(Graphics.grade())


func _build_environment_again() -> void:
	for node in get_children():
		if node is WorldEnvironment:
			node.queue_free()
		if node is DirectionalLight3D:
			node.queue_free()
	_environment = Environment.new()
	_build_environment()
	Graphics.dress(_environment, outdoors())
	_deeper()
	if not outdoors():
		Graphics.bloom_air(_environment, Tension.value)


## Each tile's "Secret" blocks: most stay as hidden doors, the rest are plain gaps in the wall.
## Their own RNG, so the rest of the level's draws don't shift with them.
func _place_secrets() -> void:
	var roll := RandomNumberGenerator.new()
	roll.seed = hash([int(info.get("seed", 0)), "secrets"])
	for placed in tiles:
		for block in placed.node.get_children():
			if not (block is CSGBox3D and String(block.name).begins_with("Secret")):
				continue
			if roll.randf() >= (SECRET_CHANCE_STEALTHY if leans_to_stealth() else SECRET_CHANCE):
				block.free()
				continue
			var door := SecretDoor.new()
			add_child(door)
			door.fit(block)
			secrets.append(door)


## A place's crawlways (CrawlTunnel): planned before the build so their doorways aren't sealed.
## Places that lean to stealth get more of them.
func _plan_crawlways() -> void:
	if self is FixedLevel or outdoors() or self is JourneyLevel:
		return
	crawlways = CrawlTunnel.dig(info, tiles)


func _dig_crawlways() -> void:
	for way in crawlways:
		var made := CrawlTunnel.build(way, tiles, _region)
		crawl_zones.append(made[0])
		if made[1]:
			var bar := ShortcutBar.new()
			add_child(bar)
			bar.fit(made[1])
			bar.outward = -Stitcher.door(tiles[way.a], way.a_door).basis.z
			shortcuts.append(bar)


## Ground the Bloom took back (DungeonMap.reclaim) from tier 2: a side room's way in grown shut.
func _overgrow() -> void:
	if int(info.get("reclaimed", 0)) < 2:
		return
	var sides := tiles.filter(func(p: Stitcher.Placed) -> bool: return p.branch)
	if sides.is_empty():
		return
	var roll := RandomNumberGenerator.new()
	roll.seed = hash([int(info.get("seed", 0)), "overgrown"])
	var side: Stitcher.Placed = sides[roll.randi_range(0, sides.size() - 1)]
	var growth := CSGBox3D.new()
	growth.name = "Overgrowth"
	growth.size = Vector3(3.2, 3.2, 1.2)
	growth.use_collision = true
	growth.material = load("res://materials/roots.tres")
	_region.add_child(growth)
	growth.global_transform = Stitcher.door(side, side.entry) * Transform3D(Basis.IDENTITY, Vector3(0, 1.6, 0))
	overgrown = growth


## Doors between rooms on the way through and into side rooms; never on the ways in and out.
## Their own RNG, like the secrets.
func _hang_doors() -> void:
	if self is FixedLevel or outdoors():
		return  # hand-made places hang their own
	var roll := RandomNumberGenerator.new()
	roll.seed = hash([int(info.get("seed", 0)), "doors"])
	for placed in tiles:
		if placed == tiles[0] or placed.entry < 0:
			continue
		var joint := Stitcher.door(placed, placed.entry)
		# The room you arrive in is always shut off from the rest: you get to look about first.
		var off_the_first := tiles[0].box.grow(0.5).has_point(joint.origin + Vector3.UP * 0.5)
		if roll.randf() >= ROOM_DOOR_CHANCE and not off_the_first:
			continue
		var door := RoomDoor.new()
		add_child(door)
		door.global_transform = joint
		room_doors.append(door)


## Search (crouch, out of a fight, and keep still): finds traps and hidden doors further off than
## a passing glance would. Returns how many turned up.
func search(hero: Fighter) -> int:
	var found := 0
	for trap: Trap in _traps:
		if trap.armed and not trap.spotted and trap.global_position.distance_to(hero.global_position) < Trap.sight(hero) * SecretDoor.SEARCH \
				and hero.can_see(trap.global_position + Vector3.UP * 0.3):
			trap.spot()
			found += 1
	for door in secrets:
		if door.searchable_by(hero):
			door.reveal(hero)
			found += 1
	Events.say("%s searches: %s." % [hero.display_name, "nothing hidden here" if found == 0 else "%d found" % found], Color("c8c0a8"))
	_read_with(hero)
	return found


## A companion Trained in Dungeoneering, in the room with whoever's searching, reads it for them.
func _read_with(hero: Fighter) -> void:
	var room := RoomReading.room_at(self, hero.global_position)
	if room < 0 or outdoors() or RoomReading.is_read(self, room) or RoomReading.trained(hero):
		return
	for friend in heroes:
		if friend != hero and friend.is_up() and friend.brain is AllyBrain and friend.brain.active \
				and RoomReading.room_at(self, friend.global_position) == room and RoomReading.trained(friend):
			RoomReading.read(friend)
			return


func armed_traps() -> Array[Trap]:
	var out: Array[Trap] = []
	out.assign(_traps.filter(func(t: Trap) -> bool: return is_instance_valid(t) and t.armed))
	return out


func _seal_doors() -> void:
	for placed in tiles:
		for index in Stitcher.blueprint(placed.path).doors.size():
			var is_entry: bool = placed == tiles[0] and index == placed.entry
			var is_exit: bool = placed == tiles[info.chain - 1] and index == placed.exit
			if index in placed.used and not is_entry and not is_exit:
				continue
			var at := Stitcher.door(placed, index)
			if is_entry or is_exit:
				var door := DungeonDoor.new()
				door.kind = DungeonDoor.Kind.EXIT if is_exit else DungeonDoor.Kind.ENTRANCE
				door.level = self
				_region.add_child(door)
				door.global_transform = at * Transform3D(Basis.IDENTITY, Vector3(0, 0, DungeonDoor.SET_BACK))
				continue
			var plug := CSGBox3D.new()
			plug.size = Vector3(3.1, 3.1, 0.4)
			plug.use_collision = true
			plug.collision_layer = 1
			plug.material = load("res://materials/rubble.tres")
			_region.add_child(plug)
			plug.global_transform = at * Transform3D(Basis.IDENTITY, Vector3(0, 1.5, 0.25))


## Ground a level lays itself, before the navigation is baked (the Estate's land).
func _before_bake() -> void:
	pass


func _bake() -> void:
	var mesh := NavigationMesh.new()
	mesh.cell_size = 0.25
	mesh.cell_height = 0.25
	mesh.agent_radius = 0.5
	mesh.agent_height = 1.75
	mesh.agent_max_climb = 0.25
	mesh.region_min_size = 8.0
	var source := NavigationMeshSourceGeometryData3D.new()
	_collect_solids(_region, source)
	NavigationServer3D.bake_from_source_geometry_data(mesh, source)
	_region.navigation_mesh = mesh


## The navigation map syncs on its own schedule. Wait until it can actually answer questions.
func _navigation_ready() -> void:
	var map := get_world_3d().navigation_map
	var middle := tiles[0].box.get_center()
	for i in 600:
		if not is_inside_tree():
			return  # taken away while it loaded
		await get_tree().physics_frame
		if NavigationServer3D.map_get_closest_point_owner(map, middle) == _region.get_rid():
			return
	push_error("Navigation never became ready")


## Gather walkable geometry from collision, on the CPU. Letting Godot parse CSG for us would
## read meshes back from the GPU and stall. Ceilings are on layer 2 and stay out.
func _collect_solids(node: Node, source: NavigationMeshSourceGeometryData3D) -> void:
	if node is CSGShape3D:
		if node.use_collision and node.collision_layer & 1:
			source.add_faces(node.bake_collision_shape().get_faces(), node.global_transform)
		return  # a CSG root already includes its children
	if node is CollisionShape3D and node.get_parent() is StaticBody3D and node.get_parent().collision_layer & 1:
		var shape: Shape3D = node.shape
		if shape is ConcavePolygonShape3D:
			source.add_faces(shape.get_faces(), node.global_transform)
		elif shape is BoxShape3D:
			var box := BoxMesh.new()
			box.size = shape.size
			source.add_mesh_array(box.get_mesh_arrays(), node.global_transform)
		else:
			source.add_mesh_array(shape.get_debug_mesh().surface_get_arrays(0), node.global_transform)
	for child in node.get_children():
		_collect_solids(child, source)


## The walkable floor nearest a point: the ground, or a raised gallery if the point is up there.
func _ground(point: Vector3) -> Vector3:
	var map := get_world_3d().navigation_map
	var spot := NavigationServer3D.map_get_closest_point(map, Vector3(point.x, point.y + 0.2, point.z))
	# The nav mesh floats a little over the floor; the stone itself is what to stand on.
	var ray := PhysicsRayQueryParameters3D.create(spot + Vector3.UP * 0.6, spot + Vector3.DOWN * 1.0, 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	return Vector3(spot.x, (hit.position as Vector3).y if hit else 0.0, spot.z)


func _place_torches() -> void:
	for placed in tiles:
		for marker in placed.node.markers(TileMarker.Kind.TORCH):
			var torch := Torch.new()
			torch.lit = _rng.randf() < (0.2 if info.get("mine", false) else 0.75)  # the Workings' lamps mostly burnt out
			add_child(torch)
			torch.global_transform = marker.global_transform


func _spawn_heroes() -> void:
	var entry := Stitcher.door(tiles[0], tiles[0].entry)
	for i in Run.party.size():
		var member := Run.party[i]
		var hero := Fighter.spawn(member.id, member.data.duplicate(), Fighter.Faction.PARTY)
		hero.put_on(HeroKits.dressed(member))
		Exploits.refit(hero, member.case)
		hero.carries_lantern = member.case.lantern
		add_child(hero)
		hero.global_position = _ground(entry * Vector3(-0.7 + 1.4 * (i % 2), 0, 2.2 + 1.3 * (i / 2))) + Vector3.UP * 0.05
		hero.rotation.y = entry.basis.get_euler().y + PI
		hero.drain(member.drained)
		hero.corroded = int(member.get("corroded", 0))
		hero.hp = member.hp
		hero.exhaustion = member.exhaustion
		hero.dread = member.dread
		hero.dread_meter = member.dread_meter
		if not self is JourneyLevel:  # Devotion's blessing: for the dungeon it's carried into
			hero.blessing = int(member.get("blessed", 0))
			member.blessing_begun = hero.blessing > 0
		elif member.get("blessing_begun", false):  # out of that dungeon: what's left of it is gone
			member.erase("blessed")
			member.erase("blessing_begun")
		hero.stood = member.stood
		hero.spent = member.spent.duplicate()
		hero.luck_box = member  # Luck: the same in a fight and a check
		Rituals.carry_in(hero, member)  # Tongues of Ink
		Alchemy.carry_in(hero, member)  # a Weapon Oil, a potion's minutes
		Disease.carry_in(hero, member)  # Rat Fever
		if member.alive:
			_bless(hero)
		hero.brain = AllyBrain.new(hero, self)
		hero.add_child(hero.brain)
		heroes.append(hero)
		if member.alive and away(i):
			hero.escaped = true  # somewhere else: kept out of it, never freed
			hero.retire()
		if not member.alive:
			hero.visible = false
			hero.process_mode = Node.PROCESS_MODE_DISABLED
			hero.state = Fighter.State.DEAD
			hero.remove_from_group("fighters")
	for i in heroes.size():
		var beast := spawn_beast(i)
		if beast:
			beast.global_position = _ground(entry * Vector3(-0.7 + 1.4 * (beasts.size() % 2), 0, 5.0 + 1.3 * (beasts.size() / 2))) + Vector3.UP * 0.05
			beast.rotation.y = entry.basis.get_euler().y + PI
	if mirror or self is JourneyLevel:
		return  # on the road and in town they ride with the wagon
	var coming := Run.crew.coming()
	for f in Run.crew.at_side():
		if not f in coming:
			Events.say("%s won't come any further with you" % f.name, Color("c2452d"))
	if info.has("assault"):
		coming.append_array(Run.crew.on_post())  # the Officers come back in with you, to fight the patrol
	for f in coming:
		var spot := entry * Vector3(-0.7 + 1.4 * (followers.size() % 2), 0, 7.0 + 1.3 * (followers.size() / 2))
		spawn_follower(f, _ground(spot), entry.basis.get_euler().y + PI)
	var lost: Dictionary = Run.job_progress.get("captive", {})
	if lost.get("with", false) and not lost.get("dead", false):
		_spawn_captive(entry * Vector3(0, 0, 7.0 + 1.3 * (followers.size() / 2 + 1)), entry.basis.get_euler().y + PI)


# --- Beasts ---

## Horses: only the road has them (JourneyLevel).
func _horses_out() -> void:
	pass


## A Master of Hounds' beast, by their side. Hurt at the last node, it keeps its wounds; fallen there, it
## limps in on 1. Null if they have none.
func spawn_beast(i: int) -> Fighter:
	var member := Run.party[i]
	var hero := heroes[i]
	var bond: Dictionary = member.data.get("sheet", {}).get("beast", {})
	if not member.alive or hero.state == Fighter.State.DEAD or hero.escaped or bond.is_empty() or not Beasts.is_master(member.data):
		return null
	var beast := Fighter.spawn(String(bond.kind), Beasts.companion(bond, member.data), Fighter.Faction.PARTY)
	beast.master = hero
	add_child(beast)
	beast.global_position = _ground(hero.global_position + hero.global_basis.x * 1.0) + Vector3.UP * 0.05
	beast.rotation.y = hero.rotation.y
	beast.hp = clampf(float(member.get("beast_hp", beast.max_hp)), 1.0, beast.max_hp)
	beast.brain = BeastBrain.new(beast, self, hero)
	beast.add_child(beast.brain)
	hero.beast = beast
	beasts.append(beast)
	return beast


## The hold is done. "" when it was tried, or why it wasn't.
func soothe(pack: Pack, hero: Fighter) -> String:
	return Beasts.soothe(self, pack, hero)


func toss_treat(pack: Pack, hero: Fighter) -> bool:
	return Beasts.toss(self, pack, hero)


## A Master of Hounds takes a soothed beast home: it walks with them from now on, and the one that did
## goes back to the stable in town.
func bond(member: Fighter, hero: Fighter) -> void:
	var i := heroes.find(hero)
	var pack: Pack = null
	for p in packs:
		if member in p.members:
			pack = p
	if i < 0 or pack == null or not pack.soothed or pack.bonded or not Beasts.bondable(member) or not Beasts.is_master(Run.party[i].data):
		return
	pack.bonded = true
	var sheet := CharacterSheet.from_dict(Run.party[i].data.sheet)
	var before := String(sheet.beast.get("name", ""))
	var name := Beasts.bond(sheet, member.id)
	var kept: Dictionary = Run.party[i].data.sheet  # the hero's own data shares it
	kept.beast = sheet.beast
	kept.kennel = sheet.kennel
	Run.party[i].erase("beast_hp")
	var at := member.global_position
	var facing := member.rotation.y
	pack.members.erase(member)
	member.retire()
	pack.member_resolved(member)
	if is_instance_valid(hero.beast):
		hero.beast.retire()
		beasts.erase(hero.beast)
		hero.beast = null
	var beast := spawn_beast(i)
	if beast:
		beast.global_position = at
		beast.rotation.y = facing
	Events.say("The %s follows %s now. They call it %s.%s" % [member.display_name.to_lower(), hero.display_name, name,
		" %s goes back to the stable in town." % before if before else ""], Beasts.CALM)


## A long rest in front of you: beasts and Followers get up and heal, as the heroes do.
func rest_beasts() -> void:
	for f in followers:
		f.follower.erase("mended")
		f.follower.erase("health")
	for beast: Fighter in beasts + followers:
		if beast.state == Fighter.State.DEAD or beast.process_mode == Node.PROCESS_MODE_DISABLED:
			continue
		if beast.state == Fighter.State.DOWNED:
			beast.revive()
		beast.heal(beast.max_hp)


# --- Followers who fight ---

## A Follower in the level: behind the last hero, on the companions' brain. Hurt in the last place, they
## keep their wounds.
func spawn_follower(f: Dictionary, at: Vector3, facing: float) -> Fighter:
	var body := Fighter.spawn("follower", Followers.fighter_data(f), Fighter.Faction.PARTY)
	body.follower = f
	add_child(body)
	body.global_position = at + Vector3.UP * 0.05
	body.rotation.y = facing
	body.hp = body.max_hp * clampf(float(f.get("health", 1.0)), 0.1, 1.0)
	body.brain = FollowerBrain.new(body, self)
	body.add_child(body.brain)
	followers.append(body)
	return body


## Single file behind the last hero in the marching order. Officers who came to fight a patrol stay
## with whoever leads.
func _lead_followers() -> void:
	if followers.is_empty():
		return
	var line := marching_line()
	var ahead: Fighter = line[-1] if not line.is_empty() else (player.fighter if is_instance_valid(player.fighter) else null)
	for f in followers:
		if not f.is_up():
			continue
		f.brain.leader = ahead
		ahead = f


## The patrol is through the Checkpoint: the Officers there stand and fight it beside you.
func call_the_officers(at: Vector3) -> void:
	var officers := Run.crew.on_post()
	for i in officers.size():
		spawn_follower(officers[i], _ground(at + Vector3.RIGHT.rotated(Vector3.UP, TAU * i / maxf(officers.size(), 1.0)) * 1.6), 0.0)
	if not officers.is_empty():
		Events.say("%s stand%s with you" % [", ".join(officers.map(func(f: Dictionary) -> String: return f.name)), "s" if officers.size() == 1 else ""], Color("9fc08a"))


func _follower_died(body: Fighter) -> void:
	Events.say("%s is dead" % body.display_name, Color("c2452d"))
	if body.has_meta("captive"):
		if not mirror:
			Run.job_progress.captive.dead = true
			Events.say("There's nobody to bring home now. %s" % Run.job_progress_line(), Color("c2452d"))
		return
	if not mirror:
		Run.crew.died(body.follower)


## Out of the place: wounds are kept, and anyone left lying here crawls out after the party, bitter.
## The porters fetch the stable from a place you cleared, as they do heroes.
func _followers_out() -> void:
	for body in followers:
		var f := body.follower
		if body.has_meta("captive"):
			_captive_out(body)
			continue
		if body.state == Fighter.State.DEAD or not f in Run.crew.followers:
			continue
		if body.needs_help() and not (body.stable and enemies_left() == 0 and porters()):
			Run.crew.left_behind(f)
			Events.say("%s crawls out after you. They won't forget it." % body.display_name, Color("c2452d"))
		f.health = CARRIED_OUT if body.state == Fighter.State.DOWNED else body.hp / body.max_hp


## The lost one, leaving a place: their wounds go with them. Left lying here, they're here to be found again.
func _captive_out(body: Fighter) -> void:
	if mirror or body.state == Fighter.State.DEAD or not Run.job_progress.has("captive"):
		return
	var c: Dictionary = Run.job_progress.captive
	if body.needs_help() and not (body.stable and enemies_left() == 0 and porters()):
		c.with = false
		info.captive_here = true
		c.health = 0.3
		Events.say("%s is left lying here. Come back for them." % body.display_name, Color("c2452d"))
		return
	c.health = CARRIED_OUT if body.state == Fighter.State.DOWNED else body.hp / body.max_hp


## At a campfire, each Ranger looks for a treat (INT (Survival)).
func forage_treats() -> void:
	if mirror:
		return
	for i in heroes.size():
		if heroes[i].state == Fighter.State.DEAD or heroes[i].escaped:
			continue
		var found := Beasts.forage(Run.party[i].data, heroes[i].rng)
		if found.is_empty():
			continue
		if Run.give(Items.gear(found), i):
			Events.say("%s forages %s" % [heroes[i].display_name, found.to_lower()], Beasts.CALM)


func _beast_died(beast: Fighter) -> void:
	Events.say("%s is dead" % beast.display_name, Color("c2452d"))
	var i := heroes.find(beast.master)
	if mirror or i < 0 or beast.process_mode == Node.PROCESS_MODE_DISABLED:
		return
	var sheet: Dictionary = Run.party[i].data.get("sheet", {})
	if String(sheet.get("beast", {}).get("name", "")) == beast.display_name:
		sheet.beast = {}
	Run.party[i].erase("beast_hp")


func _spawn_props() -> void:
	var loot_spots: Array[TileMarker] = []
	var spare_spots: Array[TileMarker] = []
	var stone_placed: bool = not Lexicon.has_tongue(info.race)
	for placed in tiles:
		for marker in placed.node.markers(TileMarker.Kind.CAMPFIRE):
			var fire := Campfire.new()
			fire.level = self
			add_child(fire)
			_props.append(fire)
			fire.global_position = marker.global_position
		for marker in placed.node.markers(TileMarker.Kind.TRAP):
			if placed != tiles[0] and _rng.randf() < float(info.trap_chance):
				var trap := Trap.new()
				trap.kind = _rng.randi_range(0, 2) as Trap.Kind
				add_child(trap)
				_traps.append(trap)
				trap.global_transform = marker.global_transform
		for marker in placed.node.markers(TileMarker.Kind.LOOT):
			# Dead ends always pay. The main road only sometimes does.
			if placed.branch or info.kind == "cache" or String(marker.name).begins_with("Secret") or _rng.randf() < 0.45:
				loot_spots.append(marker)
			else:
				spare_spots.append(marker)
	if info.get("shrine", false):
		var spot: TileMarker = spare_spots.pop_back() if not spare_spots.is_empty() else loot_spots.pop_back()
		var shrine := Shrine.new()
		shrine.level = self
		_place_prop(shrine, spot.global_transform)
	if "gilded_road" in info.boons:
		for i in Boons.CHESTS:
			# An empty corner if there is one, otherwise beside another chest.
			var at: Transform3D = spare_spots.pop_back().global_transform if not spare_spots.is_empty() else _beside(loot_spots[i % loot_spots.size()], i)
			_place_prop(Chest.new(), at)
	for marker in loot_spots:
		var prop: Interactable
		if not stone_placed:
			stone_placed = true
			var stone := WordStone.new()
			stone.race = info.race
			prop = stone
		else:
			prop = Chest.new()
		_place_prop(prop, marker.global_transform)
	if info.get("mine", false):
		_spawn_mine_props()
	_spawn_job_props()


# --- A board job's own things (Board, DungeonMap.job) ---

var _trophy: JobPrize


## In the place the client named: the quarry's trophy (shown when it dies), the relic, or the lost one.
## A Survey's cairn in every place. Made last, from the run's state, so the host's and a guest's match.
func _spawn_job_props() -> void:
	if Run.board_job.is_empty() or not info.has("seed") or info.kind in ["surface", "heart"]:
		return
	var job: Dictionary = Run.board_job
	var at := _job_spot(0)
	if info.get("survey_mark", false):
		var mark := SurveyMark.new()
		mark.level = self
		_place_prop(mark, _job_spot(-1))
		if info.get("surveyed", false):
			mark.restore_used.call_deferred()
	match String(info.get("job", "")):
		"lair":
			_trophy = JobPrize.new()
			_trophy.trophy = true
			_trophy.what = "%s's %s" % [Board._cap(job.quarry.name), String(job.quarry.trophy).trim_prefix("its ")]
			_place_prop(_trophy, at)
			if info.get("quarry_dead", false) and Run.job_item() == "":
				_trophy.reveal.call_deferred(at.origin)
		"hold":
			if job.has("relic"):
				var relic := JobPrize.new()
				relic.what = _cap_first(job.relic.name)
				_place_prop(relic, at)
				if Run.job_item() != "":
					relic.restore_used.call_deferred()
	if info.get("captive_here", false) and job.has("captive"):
		var lost := Captive.new()
		lost.level = self
		lost.who = String(job.captive.name)
		_place_prop(lost, _job_spot(1))
	if info.has("job") or info.get("captive_here", false):
		Events.say.call_deferred(Run.job_progress_line(), Color("d8b65a"))


static func _cap_first(text: String) -> String:
	return text.left(1).to_upper() + text.substr(1)


## Where a job's thing stands, at the far end of the place: on one of its last room's guard spots, which
## are always open floor (the quarry and the hold's keepers stand there too). -1: the last of them.
func _job_spot(which: int) -> Transform3D:
	var last := tiles[info.chain - 1]
	var spots := last.node.markers(TileMarker.Kind.ENEMY)
	if spots.is_empty():
		return Transform3D(Basis.IDENTITY, _ground(last.box.get_center()))
	var marker: TileMarker = spots[posmod(which, spots.size())]
	return Transform3D(marker.global_basis, _ground(marker.global_transform * Vector3(0, 0, -0.9)))


## The quarry: a named one of its kind, worse for the job's die, with a few of the place's own about it.
func _spawn_quarry(room: Stitcher.Placed) -> void:
	var quarry: Dictionary = Run.board_job.quarry
	var pool: Array = Enemies.pool(info.race, int(Run.board_job.die)) if Enemies.BY_RACE.has(info.race) else ["goblin_cutter"]
	var ids: Array[String] = [String(quarry.id)]
	for i in 1 + int(Board.step(int(Run.board_job.die)) >= 3):
		ids.append(String(pool[_rng.randi_range(0, pool.size() - 1)]))
	var spots: Array[Vector3] = []
	for marker in room.node.markers(TileMarker.Kind.ENEMY):
		spots.append(marker.global_position)
	var pack := _make_pack(info.race, ids, spots)
	var beast := pack.members[0]
	beast.set_meta("quarry", true)
	beast.display_name = String(quarry.name).left(1).to_upper() + String(quarry.name).substr(1)
	beast.max_hp *= Board.QUARRY_HP + Board.QUARRY_HP_STEP * (Board.step(int(Run.board_job.die)) - 1)
	beast.hp = beast.max_hp
	beast.damage_mult *= Board.QUARRY_DAMAGE
	beast.brain.patrol.clear()
	_face_the_way_in(pack, room)


## The quarry is dead: its trophy lies where it fell.
func quarry_fell(body: Fighter) -> void:
	info.quarry_dead = true
	Events.say("%s is dead." % body.display_name, Color("d8b65a"))
	if _trophy and Run.job_item() == "":
		_trophy.reveal(_ground(body.global_position))


## The lost one, cut loose: from here they walk with the party, an unarmed Follower, until they're home.
func free_captive(at: Transform3D) -> void:
	info.captive_here = false
	var c: Dictionary = Run.job_progress.captive
	c.with = true
	_spawn_captive(at.origin, at.basis.get_euler().y)


func _spawn_captive(at: Vector3, facing: float) -> void:
	var c: Dictionary = Run.job_progress.captive
	var f := {"template": "wanderer", "name": c.name, "level": 1, "health": float(c.get("health", 1.0)), "captive": true}
	var body := spawn_follower(f, _ground(at), facing)
	body.set_meta("captive", true)


# --- The Deep Workings' set pieces, from SPOT markers by name (tools/build_mine_tiles.gd) ---

## Vein*: silver to hack out. Timbers*: rotten pit props. Cart (and CartEnd): a cart on rails.
## Lift (and Sump, Ladder): the cage down the shaft. Rubble: where trapped miners are, if this place has any.
func _spawn_mine_props() -> void:
	var rubble_left := int(info.get("trapped", 0)) > 0
	for placed in tiles:
		var tile: MapTile = placed.node
		for marker in tile.markers(TileMarker.Kind.SPOT):
			var id := String(marker.name)
			if id.begins_with("Vein") and _rng.randf() < 0.75:
				_place_prop(OreVein.new(), marker.global_transform)
			elif id.begins_with("Timbers"):
				var props := RottenTimbers.new()
				props.level = self
				_place_prop(props, marker.global_transform)
			elif id == "Cart" and tile.has_node("CartEnd"):
				var cart := MineCart.new()
				cart.to = tile.spot("CartEnd").origin
				_place_prop(cart, marker.global_transform)
			elif id == "Lift" and tile.has_node("Sump") and tile.has_node("Ladder"):
				var cage := LiftCage.new()
				cage.level = self
				cage.there = tile.spot("Sump")
				_place_prop(cage, marker.global_transform)
				var ladder := LiftCage.new()
				ladder.down = false
				ladder.level = self
				ladder.there = marker.global_transform.translated_local(Vector3(0, 0, 2.2))
				_place_prop(ladder, tile.spot("Ladder"))
			elif id == "Rubble" and rubble_left and not placed.branch:
				rubble_left = false
				var miners := TrappedMiners.new()
				miners.level = self
				miners.count = int(info.trapped)
				_place_prop(miners, marker.global_transform)
				if int(info.get("freed", 0)) >= int(info.trapped):
					miners.restore_used.call_deferred()


func _place_prop(prop: Interactable, at: Transform3D) -> void:
	prop.rng.seed = _rng.randi()
	add_child(prop)
	_props.append(prop)
	prop.global_transform = at


func _beside(marker: TileMarker, step: int) -> Transform3D:
	var side := Vector3((1.3 + 0.8 * (step / 2)) * (1.0 if step % 2 == 0 else -1.0), 0, 0)
	return Transform3D(marker.global_basis, _ground(marker.global_transform * side))


func _spawn_packs() -> void:
	var rooms: Array[Stitcher.Placed] = []
	for placed in tiles:
		if placed != tiles[0] and placed.node.markers(TileMarker.Kind.ENEMY).size() > 0:
			rooms.append(placed)
	var last := tiles[info.chain - 1]
	var budget: int = info.budget
	# A champion takes a room on the main road, but not the one the gate's own leader holds.
	var champion: Stitcher.Placed = null
	if "champion" in info.omens:
		var halls := rooms.filter(func(r: Stitcher.Placed) -> bool: return not r.branch and not (_guarded() and r == last))
		champion = halls[_rng.randi_range(0, halls.size() - 1)] if not halls.is_empty() else null
	var lair: bool = info.get("job", "") == "lair" and not Run.board_job.is_empty() and Run.board_job.has("quarry")
	for room in rooms:
		if lair and room == last:
			_spawn_quarry(room)
			continue
		var boss: bool = (_guarded() and room == last) or room == champion
		if room.branch and _rng.randf() < 0.6:
			continue
		var race: String = info.race
		if info.kind == "crossing" and not info.get("mine", false) and _rng.randf() < 0.5:
			var others := Enemies.WANDERERS.filter(func(r: String) -> bool: return r != info.race)
			race = others[_rng.randi_range(0, others.size() - 1)]
		var spend := clampi(budget / 2 + _rng.randi_range(0, 1), 1, 5)
		if info.kind == "den" and _roomy(room):
			spend += 1  # a den's big rooms hold its crowds
		if boss:
			spend = maxi(spend + 1, 5)
		var spots: Array[Vector3] = []
		for marker in room.node.markers(TileMarker.Kind.ENEMY):
			spots.append(marker.global_position)
		var pack := _make_pack(race, Grit.thin(Enemies.compose(race, spend, boss, _rng, int(info.get("die", 12)))), spots)
		_face_the_way_in(pack, room)
		pack.room = tiles.find(room)
		Doings.settle(self, pack, _sign_rng, boss)


## The gate's last room has a leader in it, and so does a deep gallery of the Workings (an Earth Elemental).
func _guarded() -> bool:
	return info.kind == "gate" or info.get("deep", false)


## Caches and crossings favour sneaking: more crawlways, hidden doors and guards standing watch.
## Dens favour fighting: crowds in the big rooms.
func leans_to_stealth() -> bool:
	return str(info.kind) in CrawlTunnel.STEALTHY


const ROOMY := 150.0              ## square metres of floor that makes a room a big one


func _roomy(room: Stitcher.Placed) -> bool:
	return room.box.size.x * room.box.size.z >= ROOMY


## Those standing watch face the doorway the party is expected to come in by, so a way round comes
## out behind them. In a place that favours sneaking, all but one stand watch.
func _face_the_way_in(pack: Pack, room: Stitcher.Placed) -> void:
	var door_at := Stitcher.door(room, room.entry).origin
	for i in pack.members.size():
		var foe := pack.members[i]
		if leans_to_stealth() and i > 0:
			foe.brain.patrol.clear()
		if not foe.brain.patrol.is_empty():
			continue
		var look := Vector3(door_at.x, foe.global_position.y, door_at.z)
		if look.distance_to(foe.global_position) > 0.5:
			foe.look_at(look, Vector3.UP)
			foe.brain.post_facing = (look - foe.global_position).normalized()


func _make_pack(race: String, ids: Array[String], spots: Array) -> Pack:
	var pack := Pack.new()
	pack.level = self
	pack.race = race
	pack.disposition = clampf(float(Run.standing.get(race, 0.0)) + _rng.randf_range(-20.0, 20.0) - Tension.disposition_penalty(), -100.0, 100.0)
	packs.append(pack)
	for i in ids.size():
		var offset := Vector3(0.9 * float(i / spots.size()), 0, 0)
		var brain: EnemyBrain = _add_foe(pack, ids[i], _ground(spots[i % spots.size()] + offset)).brain
		# Every other denizen walks a beat; the rest stand watch.
		if i % 2 == 1 or ids.size() == 1:
			for spot: Vector3 in spots:
				brain.patrol.append(_ground(spot))
	return pack


func _add_foe(pack: Pack, id: String, at: Vector3) -> Fighter:
	var foe := Fighter.spawn(id, Enemies.data_now(id), Fighter.Faction.DENIZEN)  # an Elite of its kind at high Tension
	var die := int(Run.board_job.get("die", 0)) if info.has("look") else 0  # a board job's place
	foe.max_hp *= Tension.enemy_health_mult() * float(Board.FOE_HP.get(die, 1.0))
	foe.hp = foe.max_hp
	Grit.ready(foe)
	foe.damage_mult *= Tension.enemy_damage_mult() * float(Board.FOE_DAMAGE.get(die, 1.0))
	add_child(foe)
	foe.global_position = at + Vector3.UP * 0.05
	foe.rotation.y = _rng.randf() * TAU
	foe.brain = EnemyBrain.new(foe, self, pack)
	foe.add_child(foe.brain)
	foe.split.connect(_on_split.bind(pack))
	pack.members.append(foe)
	return foe


## The other half of an ooze that was cut in two. Deferred: this comes in the middle of a blow.
func _on_split(half: Fighter, pack: Pack) -> void:
	half.max_hp = half.hp
	Events.say("The ooze comes apart, and both halves come on", Lexicon.COLOR.ooze)
	(func() -> void:
		if _done:
			return
		var other := _add_foe(pack, half.id, _ground(half.global_position + half.global_basis.x * 1.2))
		other.max_hp = half.max_hp
		other.hp = half.max_hp
		other.brain.engage(nearest_hero(half.global_position))).call_deferred()


## The next hero still standing, in party order, that no other player is driving.
func _other_hero(than: Fighter, who: PlayerController = null) -> Fighter:
	var at := heroes.find(than)
	for i in range(1, heroes.size() + 1):
		var hero := heroes[(at + i) % heroes.size()]
		if hero != than and hero.is_up() and driver(hero) in [null, who]:
			return hero
	return null


## The AI follows the host, or whichever player is still on their feet.
func _update_leaders() -> void:
	if mirror:
		return
	var lead := player.fighter
	if lead == null or player.watching or player.away or not lead.is_up():
		for p in players:
			if p.watching == null and not p.away and is_instance_valid(p.fighter) and p.fighter.is_up():
				lead = p.fighter
				break
	for hero in heroes:
		hero.brain.leader = lead
	# Out of a fight with someone else leading, single file: each follows the one ahead of them.
	if player.leading:
		var line := marching_line()
		for i in range(1, line.size()):
			line[i].brain.leader = line[i - 1]
