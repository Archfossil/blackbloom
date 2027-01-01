class_name JourneyLevel
extends NodeLevel
## One leg of the road, or a night's camp. A card's leg is its own stretch of country (Wilds): pieces of
## road with the card's place somewhere along it, and side ground off it. The wagon rolls along the road
## while the party keeps up, waits at whatever blocks it, and the leg is done when it reaches the far
## end with everyone. The card's landmark is something to stop at (a RoadMark); what it does is shown
## by main.gd as a choice, through landmark_requested. A camp is still one clearing.
## Out here there is no Bloom: Tension sleeps, nothing patrols, and dread doesn't grow.

signal landmark_requested(what: String, hero: Fighter)
## The wagon is at the far end of a stitched leg with everyone: camp here, or on to the next card.
signal road_end
## A hero held the wagon's chart mark.
signal chart_requested
## A tap of B at the wagon: the Caravan's orders, for whoever asked.
signal orders_requested(who: PlayerController)
## A hero reached something off the road. index: which of `finds`.
signal find_requested(index: int, hero: Fighter)
## Everyone is at the side road's fingerpost with the wagon: choose a side path, or the old road home.
signal side_road_requested
## Break Rank's caught fight is over: everyone caught got away or went down. down: their party indices.
signal broke_away(down: Array)

const TILES := "res://scenes/tiles/road/"
const RAIDERS: Array[String] = ["giant_rat", "giant_rat", "giant_rat", "giant_rat"]
const PARTIAL_HEALTH := 0.5      ## a night broken late heals this far, no further
## Sky, ambient light and its strength by time of day.
const SKY := [[Color("8fa9c4"), Color("c8d0d8"), 0.95], [Color("c98a6a"), Color("b8907a"), 0.6], [Color("0b1020"), Color("4a5a80"), 0.16]]

## A JourneyCards id, or "camp".
var card := ""
var marks := {}
## The night's visitors, once they come.
var raiders: Pack
## A Threat card's beasts, once you fight them.
var threat: Pack
var wagon: CaravanWagon
var _on: RoadMark
## On a stitched leg: which of `tiles` is the card's own place, and the camp clearing past the far end (-1: none).
var _event := 0
var _camp_at := -1
## Things off the road: [{tile, side, kind, mark, lure}], from Wilds.plan.
var finds: Array = []
var _spinning: Array[Node3D] = []
## The card's real name has come out (uncover_here): the HUD shows it.
signal card_uncovered

## The card this ground belongs to, even once it's a camp.
var ground_card := ""


static func open_leg(id: String) -> JourneyLevel:
	var level := JourneyLevel.new()
	level.card = id
	level.setup({"id": 0, "kind": "road", "name": Run.journey.shown_name(id),
		"seed": Run.journey.rng.randi(), "chain": 1, "threat": 0, "race": "", "shrine": false, "omens": [], "boons": []})
	if id != "camp":
		level.info.ground = Run.journey.ground(id)  # the same country both ways
		level.info.back = Run.journey.home
		level.info.fork = Run.journey.forks()
	return level


## Online, on a guest's screen: the host's leg or town, built from what the host sent.
static func open_mirror(message: Dictionary) -> JourneyLevel:
	var level: JourneyLevel
	if message.info.has("lost"):
		var lost := LostLevel.new()
		lost.card = "lost"
		level = lost
	elif message.place == "town":
		var town := TownLevel.new()
		town.town = message.town
		level = town
	else:
		level = JourneyLevel.new()
		level.card = message.card
	level.setup(message.info)
	return level


func setup(node_info: Dictionary) -> void:
	info = node_info
	_rng.seed = info.seed


func outdoors() -> bool:
	return true


func air() -> String:
	return "road"


## The time of day here.
func hour() -> Journey.Hour:
	if Run.journey:
		_hour = Run.journey.now
	return _hour  # the journey's over and this road is on its way out: the last hour it had


var _hour := Journey.Hour.DAY


## Only at night do you need a light.
func burns_light() -> bool:
	return hour() == Journey.Hour.NIGHT


func _tile() -> String:
	return JourneyCards.camp_tile(Run.journey.contract) if card == "camp" else JourneyCards.tile_for(card, Wilds.look(card))


func _tiles_path() -> String:
	return TILES


func _lay_out() -> Array[Stitcher.Placed]:
	if not stitched():
		return Stitcher.fixed([{"path": _tiles_path() + _tile() + ".tscn", "entry": "DoorS", "exit": "DoorN"}])
	var camp := TILES + JourneyCards.camp_tile(Run.journey.contract if Run.journey else "") + ".tscn"
	var ground := Wilds.plan(int(info.ground), _tiles_path() + _tile() + ".tscn", Wilds.look(card), bool(info.get("back", false)), camp,
		bool(info.get("fork", false)))
	info.chain = ground.chain
	_event = ground.event
	fork_at = ground.fork
	spur.assign(ground.spur)
	_camp_at = ground.camp
	ground_card = card
	finds = (ground.finds as Array).duplicate(true)
	_wanderer(ground.tiles)
	return ground.tiles


## Someone on the road ahead of the wagon, one card in WANDERER_CHANCE: a beast or two, or wayfarers (never at night).
## From the leg's seed, so a guest's screen has the same; a find of its own, on a road piece before the card's place.
func _wanderer(laid: Array) -> void:
	var roll := RandomNumberGenerator.new()
	roll.seed = int(info.seed) + 7919
	if roll.randf() >= RoadFinds.WANDERER_CHANCE or _event < 2:
		return
	var tile := roll.randi_range(1, _event - 1)
	if (laid[tile] as Stitcher.Placed).branch:
		return
	var kind := "wayfarers" if roll.randf() < 0.5 and hour() != Journey.Hour.NIGHT else "prowlers"
	finds.append({"tile": tile, "side": ROAD_SIDE, "kind": kind, "road": true})


## The camp clearing past the far end, or null.
func camp_tile() -> Stitcher.Placed:
	return tiles[_camp_at] if _camp_at >= 0 else null


## The party makes camp at the end of this card: the wagon pulls into the clearing and the fire is laid.
## On a guest's screen it follows the host's journey (`Journey.camp_here`).
func make_camp_here() -> void:
	if card == "camp" or camp_tile() == null:
		return
	card = "camp"
	info.name = JourneyCards.CAMP.name
	_event = _camp_at
	if not mirror and Run.journey:
		Run.journey.camp_here = true
	marks.fire = _mark("Fire", "camp", "Hold to make camp", true)
	wagon.road = PackedVector3Array()
	wagon.global_transform = camp_tile().node.spot("Wagon")
	for horse in horses:
		if is_instance_valid(horse) and horse.brain is HorseBrain:
			(horse.brain as HorseBrain).wagon = wagon.global_position


func _physics_process(delta: float) -> void:
	if _done and Run.journey == null:
		return  # gone on to the road's end: this road is on its way out, and nothing on it should stir
	super(delta)
	if mirror and stitched() and card != "camp" and Run.journey and Run.journey.camp_here and ready_to_play:
		make_camp_here()
	for spin in _spinning:
		spin.rotation.y += delta * 0.6
	_mind_the_riders()
	_watch_for_the_event(delta)
	if breaking:
		_mind_the_caught()


# --- Orders at the wagon ---

const ORDERS_REACH := 3.5          ## how near the wagon a tap of B gives it orders


## A tap of B: if they're at the wagon and nothing's coming, the Caravan's orders.
func ask_orders(who: PlayerController) -> void:
	if wagon == null or who.fighter == null or not who.fighter.is_up():
		return
	var at := wagon.global_position
	var here := who.fighter.global_position
	if wagon_gone() or Vector2(here.x - at.x, here.z - at.z).length() > ORDERS_REACH + 1.8:
		return
	if wagon._fight_near():
		if can_break():
			rout_requested.emit(null)  # the one order left at the wagon in a fight: Break Rank
		return
	orders_requested.emit(who)


## What a tap of B would do here, for the prompt: the same reach and rules as ask_orders. "" for nothing.
func orders_prompt(who: PlayerController) -> String:
	if wagon == null or Run.journey == null or self is TownLevel or who.fighter == null or not who.fighter.is_up() or wagon_gone():
		return ""
	var at := wagon.global_position
	var here := who.fighter.global_position
	if Vector2(here.x - at.x, here.z - at.z).length() > ORDERS_REACH + 1.8:
		return ""
	var key := who.seat.label("focus")
	if wagon._fight_near():
		return "[%s] Break Rank: everyone scatters" % key if can_break() else ""
	return "[%s] Orders for the wagon" % key


## Where the guide walks: beside the wagon, a little behind its middle. INF for anyone else, a player's
## hero, or with no road to go along.
func guide_spot(f: Fighter) -> Vector3:
	var j := Run.journey
	if j == null or j.guide < 0 or j.guide >= heroes.size() or heroes[j.guide] != f or wagon == null:
		return Vector3.INF
	if players.any(func(p: PlayerController) -> bool: return p.fighter == f):
		return Vector3.INF  # a player guides by walking with it
	return _ground(wagon.global_transform * Vector3(-2.2, 0, 1.0))


## Retreat on the road: back to the wagon, inside its ring. Breaking rank: the nearest edge of the trees.
func retreat_point(from := Vector3.INF) -> Vector3:
	if breaking and from != Vector3.INF and not _edges.is_empty():
		return nearest_edge(from)
	return _ground(wagon.global_transform * Vector3(2.2, 0, 1.5)) if wagon and not wagon_gone() else entrance_point()


## Only Break Rank leaves: anyone caught who reaches an edge is away into the trees.
func retreat_leaves() -> bool:
	return breaking


# --- Riding on the wagon ---

func riders() -> Array[Fighter]:
	var out: Array[Fighter] = []
	for hero in heroes:
		if is_instance_valid(hero.aboard):
			out.append(hero)
	return out


## Up onto the back of the wagon: they sit on the tailboard or the sides and go where it goes.
func climb_aboard(hero: Fighter) -> void:
	if wagon == null or is_instance_valid(hero.aboard) or not hero.is_up():
		return
	if Mounts.riding(hero):
		Mounts.dismount(hero)
	var taken: Array[int] = []
	for rider in riders():
		taken.append(rider.seat_index)
	var seat := 0
	while seat in taken:
		seat += 1
	hero.seat_index = seat
	hero.aboard = wagon
	hero.add_collision_exception_with(wagon)
	hero.target = null


func climb_down(hero: Fighter) -> void:
	if not is_instance_valid(hero.aboard):
		return
	hero.aboard = null
	hero.remove_collision_exception_with(wagon)
	var side := 1.0 if hero.seat_index % 2 == 0 else -1.0
	hero.global_position = _ground(wagon.global_transform * Vector3(2.0 * side, 0, 2.6)) + Vector3.UP * 0.05


## Everyone gets down when a fight comes near, or when a player pushes off.
func _mind_the_riders() -> void:
	if wagon == null:
		return
	var danger := wagon._fight_near()
	var guide := Run.journey.guide if Run.journey else -1
	for hero in riders():
		var pushed := players.any(func(p: PlayerController) -> bool: return p.fighter == hero and hero.intent.move.length() > 0.6)
		var guiding := guide >= 0 and guide < heroes.size() and heroes[guide] == hero
		if danger or pushed or guiding or not hero.is_up():
			climb_down(hero)
			if danger:
				Events.feature_used.emit(hero, hero, "Jumps down", Color("d9cfc0"))


# --- Things off the road ---

## The side a wanderer on the road is counted as, for what's been dealt with.
const ROAD_SIDE := 100
const WANDERER_ASIDE := 3.2  ## how far off the road's middle a wanderer stands


func _spawn_finds() -> void:
	var taken: Array = Run.journey.taken.get(ground_card, []) if Run.journey and ground_card != "" else []
	var beaten: Array = Run.journey.beaten.get(ground_card, []) if Run.journey and ground_card != "" else []
	for i in finds.size():
		var find: Dictionary = finds[i]
		var placed: Stitcher.Placed = tiles[find.tile]
		var spot: Transform3D = placed.node.spot("Find1") if placed.node.has_node("Find1") else placed.at
		if find.get("road", false):
			if int(find.side) in taken or int(find.side) in beaten:
				continue  # met already
			spot = placed.at * Transform3D(Basis.IDENTITY, Vector3(WANDERER_ASIDE, 0, 0))
		else:
			var lure := RoadFinds.lure(find.kind, burns_light())
			add_child(lure)
			lure.global_transform = Transform3D(spot.basis, _ground(spot.origin))
			_spinning.append(lure.get_meta("spin"))
			find.lure = lure
		find.at = _ground(spot.origin)
		if int(find.side) in taken:
			continue  # found already, on the way out
		find.beaten = int(find.side) in beaten
		_encounter(find, spot)
		var mark := RoadMark.new()
		mark.words = RoadFinds.DATA[find.kind].words
		mark.radius = 3.0
		mark.on_use = func(hero: Fighter) -> void: find_requested.emit(i, hero)
		add_child(mark)
		var toward_road := placed.at.origin - spot.origin
		mark.global_position = _ground(spot.origin + (toward_road.normalized() * 1.6 if toward_road.length() > 0.1 else Vector3.ZERO))
		find.mark = mark


## Who's at an encounter: prowlers round their kill, bandits at their platform, wayfarers under their banner.
## Beasts and bandits are the host's to spawn (a guest's screen gets them as puppets); the wayfarers are only figures.
func _encounter(find: Dictionary, spot: Transform3D) -> void:
	if not find.kind in RoadFinds.ENCOUNTERS or find.beaten:
		return
	var at: Vector3 = find.at
	if find.kind == "wayfarers":
		if hour() == Journey.Hour.NIGHT:
			return  # bedded down out of sight; they won't answer strangers in the dark
		var who := RandomNumberGenerator.new()
		who.seed = int(info.seed) + int(find.side) * 31
		var kind: Array = RoadFinds.WAYFARER_KINDS[who.randi_range(0, RoadFinds.WAYFARER_KINDS.size() - 1)]
		find.wayfarers = kind[0]
		var coats: Array = (kind[1] as Array).map(func(c: String) -> Color: return Color(c))
		find.folk = _folk_at(Transform3D(spot.basis, _ground(spot.origin + spot.basis.z * 1.8)), coats)
		return
	if mirror:
		return
	var ids: Array[String] = []
	var spots: Array = []
	if find.kind == "prowlers":
		var id: String = RoadFinds.DEN_BEAST[look()]
		for k in (RoadFinds.PROWLERS_NIGHT if hour() == Journey.Hour.NIGHT else 1):
			ids.append(id)
		spots = [at + spot.basis.x * 1.6 + spot.basis.z * 1.2, at - spot.basis.x * 1.6 + spot.basis.z * 1.6]
	else:
		var count := RandomNumberGenerator.new()
		count.seed = int(info.seed) + int(find.side) * 17
		for k in count.randi_range(RoadFinds.BANDITS.x, RoadFinds.BANDITS.y):
			ids.append("bandit")
		spots = [at + spot.basis.z * 1.6, at + spot.basis.x * 2.0 + spot.basis.z * 0.6, at - spot.basis.x * 2.0 + spot.basis.z * 0.8]
	var pack := _make_pack(Enemies.DATA[ids[0]].race, ids, spots)
	pack.strikes_first = true  # see you before you hail them, and they come
	find.pack = pack


## An encounter's beasts or bandits dead or gone: it stays that way, and what they had is yours to search.
func _encounters_beaten() -> void:
	for find: Dictionary in finds:
		var pack: Pack = find.get("pack")
		if pack == null or find.get("beaten", false):
			continue
		_scatter(pack)
		if not pack.active_members().is_empty():
			continue
		find.beaten = true
		if Run.journey and ground_card != "":
			if not Run.journey.beaten.has(ground_card):
				Run.journey.beaten[ground_card] = []
			Run.journey.beaten[ground_card].append(int(find.side))
		Events.say("The %s are dead or gone. %s" % [Enemies.PEOPLE[pack.race],
			"Their kill is there to search." if find.kind == "prowlers" else "Their camp is yours to search."], Color("9fc08a"))


## A find dealt with: it stays dealt with, on the way home too.
func take_find(index: int) -> void:
	var find: Dictionary = finds[index]
	if Run.journey and ground_card != "":
		if not Run.journey.taken.has(ground_card):
			Run.journey.taken[ground_card] = []
		if not int(find.side) in Run.journey.taken[ground_card]:
			Run.journey.taken[ground_card].append(int(find.side))
	if find.has("mark") and is_instance_valid(find.mark):
		find.mark.queue_free()
	find.erase("mark")


## Where a find is.
func find_spot(index: int) -> Vector3:
	return finds[index].at if finds[index].has("at") else (finds[index].lure as Node3D).global_position


## Wayfarers who were bandits' scouts: the figures go, and the bandits come at whoever hailed them.
func scouts_attack(index: int, hero: Fighter) -> Pack:
	var find: Dictionary = finds[index]
	for body: Node3D in find.get("folk", []):
		if is_instance_valid(body):
			body.queue_free()
	find.erase("folk")
	var ids: Array[String] = []
	for k in RoadFinds.BANDIT_SCOUTS:
		ids.append("bandit")
	var at := find_spot(index)
	var pack := _make_pack(Enemies.DATA["bandit"].race, ids, [at + Vector3(0.8, 0, 0), at - Vector3(0.8, 0, 0)])
	pack.turn_hostile(hero)
	return pack


## A grave mound searched at night: its dead get up.
func mound_rises(index: int, hero: Fighter, count: int) -> Pack:
	var ids: Array[String] = []
	for k in count:
		ids.append("skeleton")
	var at := find_spot(index)
	var spots: Array = []
	for k in count:
		spots.append(at + Vector3(cos(TAU * k / count), 0, sin(TAU * k / count)) * 2.2)
	var pack := _make_pack(Enemies.DATA["skeleton"].race, ids, spots)
	pack.turn_hostile(hero)
	return pack


## The den's beast wakes and comes out at whoever looked in.
func wake_den(index: int, hero: Fighter) -> Pack:
	var id: String = RoadFinds.DEN_BEAST[look()]
	var ids: Array[String] = [id]
	var pack := _make_pack(Enemies.DATA[id].race, ids, [find_spot(index) + Vector3(0.0, 0.0, 0.8)])
	pack.turn_hostile(hero)
	return pack


## "forest", "mountain" or "field": what this ground looks like.
func look() -> String:
	return Wilds.look(ground_card if ground_card != "" else card)


## A card's leg, stitched from the wild kit; not a camp or a town.
func stitched() -> bool:
	return info.has("ground")


## The piece with the card's place on it.
func event_tile() -> Stitcher.Placed:
	return tiles[_event]


func _build_environment() -> void:
	super()
	var sky: Array = SKY[hour()]
	_environment.background_color = sky[0]
	_environment.ambient_light_color = sky[1]
	_environment.ambient_light_energy = sky[2]
	_environment.fog_density = 0.006
	_environment.fog_light_color = sky[0].darkened(0.3)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(deg_to_rad([-55.0, -12.0, -40.0][hour()]), deg_to_rad(35.0), 0)
	sun.light_color = [Color("fff1d8"), Color("ffb070"), Color("8ea0d0")][hour()]
	sun.light_energy = [1.3, 0.8, 0.12][hour()]
	sun.shadow_enabled = true
	add_child(sun)


## Daylight counts as light for seeing and being seen. Night has only what you carry.
func _place_torches() -> void:
	if hour() == Journey.Hour.NIGHT:
		return
	if stitched():
		for placed in tiles:  # one over the middle of every piece, and the card's place as before
			var sky := Daylight.new()
			add_child(sky)
			sky.global_position = placed.box.get_center() * Vector3(1, 0, 1)
		return
	var box := tiles[0].box
	for z in range(int(box.position.z) + 4, int(box.end.z), 8):
		var sky := Daylight.new()
		add_child(sky)
		sky.global_position = Vector3(box.get_center().x, 0, z)


## No doors out here: the way you came is behind you, and the road goes on through the gap ahead.
func _seal_doors() -> void:
	_hedge(Stitcher.door(tiles[0], tiles[0].entry))
	if stitched():
		for placed in tiles:  # openings nothing joins: growth across them
			for index in Stitcher.blueprint(placed.path).doors.size():
				var last: bool = placed == tiles[info.chain - 1] and index == placed.exit and _camp_at < 0
				if not index in placed.used or last:
					if not (placed == tiles[0] and index == placed.entry):
						_hedge(Stitcher.door(placed, index))
		_side_road()
		_footpaths()
		# The way on, at the far end: the leg ends when the wagon gets there with everyone, or here once it has.
		var last: Stitcher.Placed = tiles[info.chain - 1]
		_on = RoadMark.new()
		_on.words = "Hold to see the road ahead"
		_on.on_use = func(_hero: Fighter) -> void: _road_on()
		_region.add_child(_on)
		_on.global_transform = Stitcher.door(last, last.exit) * Transform3D(Basis.IDENTITY, Vector3(0, 0, 1.6))
		return
	# The way on is a gap in the hedge, and past it there's nothing: an invisible wall until the world goes on.
	var edge := StaticBody3D.new()
	edge.collision_layer = 1
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(3.6, 4.0, 0.5)
	shape.shape = box
	edge.add_child(shape)
	_region.add_child(edge)
	edge.global_transform = Stitcher.door(tiles[0], tiles[0].exit) * Transform3D(Basis.IDENTITY, Vector3(0, 2.0, -0.3))
	_edges.append(Stitcher.door(tiles[0], tiles[0].exit) * Vector3(0, 0, EDGE_IN))
	_on = RoadMark.new()
	_on.radius = 3.0
	_on.on_use = func(_hero: Fighter) -> void: travel_on()
	_region.add_child(_on)
	_on.global_transform = Stitcher.door(tiles[0], tiles[0].exit) * Transform3D(Basis.IDENTITY, Vector3(0, 0, 1.2))


## Growth across an opening, in the look of the ground around it.
func _hedge(at: Transform3D) -> void:
	var hedge := CSGBox3D.new()
	hedge.size = Vector3(3.2, 2.6, 0.5)
	hedge.use_collision = true
	hedge.collision_layer = 1
	hedge.material = load("res://materials/%s.tres" % ({"forest": "thicket", "mountain": "redrock"}.get(look(), "hedge") if stitched() else "hedge"))
	_region.add_child(hedge)
	hedge.global_transform = at * Transform3D(Basis.IDENTITY, Vector3(0, 1.3, 0.25))
	_edges.append((at * Vector3(0, 0, EDGE_IN)) * Vector3(1, 0, 1) + Vector3(0, at.origin.y, 0))


## How far along the road the wagon waits while the card's place blocks it: a little way into it.
const HOLD_INTO := 3.5
## Where the wagon starts: just ahead of the party, at the near end.
const WAGON_START := 8.0


func _spawn_props() -> void:
	wagon = CaravanWagon.new()
	wagon.level = self
	add_child(wagon)
	if stitched():
		wagon.road = Wilds.way(tiles, info.chain)
		wagon.set_along(WAGON_START)
		var to_place := 0.0  # the road's length up to where the card's place begins
		var entry := Stitcher.door(event_tile(), event_tile().entry).origin * Vector3(1, 0, 1)
		var best := INF
		var d := 0.0
		while d < wagon.length():
			var gap: float = (wagon.point_at(d)[0] as Vector3).distance_to(entry)
			if gap < best:
				best = gap
				to_place = d
			d += 0.5
		wagon.hold_at = maxf(to_place + HOLD_INTO, WAGON_START)
	else:
		wagon.global_transform = tiles[0].node.spot("Wagon")
	_spawn_horses()
	if stitched():
		_spawn_finds()
	if _fingerpost:
		var j := Run.journey
		if not mirror and j.can_take_side_path() and j.side_offer.is_empty():
			j.offer_side_path()  # the two ways are on the post before you get there
		_build_fingerpost()
	match card:
		"waystone":
			_mark("Stone", "read", "Hold to read the marks on the stone")
		"fellow_travellers":
			_mark("Cart", "talk", "Hold to talk to the tinkers")
			_folk(event_tile().node.spot("Cart"), [Color("8a5a7a"), Color("5a7a8a"), Color("a08a50")])
		"rutted_road":
			_mark("Ruts", "ruts", "Hold to decide how to cross the ruts")
		"camp":
			marks.fire = _mark("Fire", "camp", "Hold to make camp", true)
		"crossroads_shrine":
			_mark("Shrine", "shrine", "Hold to kneel at the shrine")
		"deadfall":
			_mark("Deadfall", "deadfall", "Hold to decide how to get past the fallen trees")
		"woodcutters_camp":
			_mark("Camp", "woodcutters", "Hold to talk to the woodcutters")
			_folk(event_tile().node.spot("Camp"), [Color("6a4a32"), Color("4a5a3a"), Color("7a6a4a")])
		"wolf_pack":
			_mark("Howl", "wolves", "Hold to decide what to do about the wolves")
		"the_grove":
			marks.fire = _mark("Fire", "grove", "Hold to rest in the grove", true)
		"webbed_hollow":
			_mark("Webs", "spiders", "Hold to decide how to get through the webs")
		"tangled_trails":
			_mark("Trails", "trails", "Hold to decide which way to go")
		"collectors":
			_mark("Stone", "collectors", "Hold to face the riders at the waystone")
		"burned_farmsteads":
			_mark("Ruins", "farmsteads", "Hold to look over the burned houses")
		"swollen_ford":
			_mark("Ford", "ford", "Hold to decide how to cross the river")
		"battlefield":
			_mark("Field", "battlefield", "Hold to look over the battlefield")
		"market_town":
			_mark("Market", "market", "Hold to go round the stalls")
			marks.fire = _mark("Fire", "market_rest", "Hold to rest here tonight", true)
			_folk(event_tile().node.spot("Market"), [Color("8a6a3a"), Color("5a6a4a"), Color("a05a4a"), Color("6a5a7a")])
		"bandit_ambush":
			_mark("Ambush", "ambush", "Hold to face the bandits")
		"bloom_seep":
			_mark("Seep", "seep", "Hold to decide how to get past the seep")
		"gatestorm":
			_mark("Storm", "storm", "Hold to decide what to do about the storm")
		"toll_bridge":
			_mark("Bridge", "bridge", "Hold to talk to the man on the bridge")
			_folk_at(event_tile().node.spot("Keeper"), [Color("6a5a48")], false)
		"lion_pride":
			_mark("Pride", "pride", "Hold to decide what to do about the lions")
		"centaur_herd":
			_mark("Herd", "herd", "Hold to meet the herd")
		"griffon_hunt":
			_mark("Outcrop", "griffon", "Hold to decide what to do about the griffon")
		"house_patrol":
			_mark("Patrol", "patrol", "Hold to speak to the patrol")
			_house_banner()
		"thing_in_the_wolfswood":
			_mark("Silence", "thing", "Hold to listen to the silence")
			var j := Run.journey
			if not mirror and j and j.now == Journey.Hour.DAY and not j.done.has("watched"):
				j.done.append("watched")  # by day it only watches, and knows you came
				j.raise(1)
				Events.say("The birds have stopped. Something in the trees is watching the road: Profile +1.", Color("c2452d"))
		"unicorn_sighting":
			_mark("Spring", "unicorn", "Hold to go to it quietly")
			_spawn_unicorn()
		"loose_scree":
			_mark("Scree", "scree", "Hold to decide how to get past the scree")
		"narrow_pass":
			_mark("Ledge", "ledge", "Hold to decide how to get past the ledge")
		"razorhail":
			_mark("Hail", "hail", "Hold to decide what to do about the hail")
		"ogre_raiders":
			_mark("Ogre", "ogre", "Hold to face what's by the fire")
		"giants_toll":
			_mark("Toll", "giant", "Hold to speak to the giant")
		"wyvern_ledge":
			_mark("Ledge", "wyvern", "Hold to decide what to do about the wyvern")
		"mountain_hermitage":
			marks.fire = _mark("Fire", "hermitage", "Hold to rest with the monks", true)
			_folk(event_tile().node.spot("Hermitage"), [Color("8a6a3a"), Color("7a5a32"), Color("9a7a48")])
		"pegasus_aerie":
			_mark("Aerie", "aerie", "Hold to look up at the herd")
			_spawn_pegasus()
	if Run.journey and Run.journey.wrecked:
		stow_wagon(Run.journey.wreck_card == card)


# --- Horses (Mounts): the road only, never a town or a dungeon ---

## Each hero's own horse, saddled, with them on its back. Hurt in the last area, it keeps its wounds.
func _spawn_horses() -> void:
	if mirror:
		return  # a guest's copy gets them from the host
	var at_wagon := wagon.global_position
	for i in mini(heroes.size(), Run.party.size()):
		var member := Run.party[i]
		var hero := heroes[i]
		var own: Dictionary = member.data.get("sheet", {}).get("mount", {})
		if own.is_empty() or not member.alive or hero.state == Fighter.State.DEAD or hero.escaped:
			continue
		var horse := Fighter.spawn(String(own.get("kind", "horse")), Mounts.data_for(own), Fighter.Faction.PARTY)
		add_child(horse)
		horse.global_position = hero.global_position
		horse.rotation.y = hero.rotation.y
		horse.hp = clampf(float(member.get("horse_hp", horse.max_hp)), 1.0, horse.max_hp)
		var brain := HorseBrain.new(horse, self, hero)
		brain.wagon = at_wagon
		horse.brain = brain
		horse.add_child(brain)
		hero.horse = horse
		horses.append(horse)
		if hero.is_up():
			Mounts.mount_up(hero, horse)


## Leaving: each horse's wounds go with it, and one that died is gone for good.
func _horses_out() -> void:
	for i in mini(heroes.size(), Run.party.size()):
		var horse := heroes[i].horse
		if not is_instance_valid(horse):
			continue
		if String(Run.party[i].data.get("sheet", {}).get("mount", {}).get("name", "")) != horse.display_name:
			continue  # let go for a pegasus at the Aerie: what became of it is nobody's business now
		if horse.state == Fighter.State.DEAD:
			var sheet: Dictionary = Run.party[i].data.get("sheet", {})
			Events.say("%s is dead" % horse.display_name, Mounts.COLOR)
			sheet["mount"] = {}
			Run.party[i].erase("horse_hp")
		else:
			Run.party[i]["horse_hp"] = horse.hp if horse.is_up() else 1.0


func _mark(spot: String, what: String, words: String, fire := false, shift := Vector3.ZERO) -> RoadMark:
	var mark := RoadMark.new()
	mark.words = words
	mark.fire = fire
	mark.on_use = func(hero: Fighter) -> void: landmark_requested.emit(what, hero)
	add_child(mark)
	mark.global_transform = event_tile().node.spot(spot) * Transform3D(Basis.IDENTITY, shift)
	marks[what] = mark
	if not fire and _event_mark == "":
		_event_mark = what  # the card's own trouble, the first thing marked on it
	return mark


## The House's colours over its checkpoint.
func _house_banner() -> void:
	var house: String = JourneyCards.HOUSE.get(Run.journey.contract if Run.journey else "", "Oakenhart")
	var colours: Array = JourneyCards.HOUSE_COLOURS.get(house, [Color("5a5a5a"), Color("c8c8c8")])
	var flag := RoadFinds._box(self, Vector3(1.0, 1.4, 0.05), Vector3.ZERO, colours[0])
	flag.global_transform = event_tile().node.spot("Banner") * Transform3D(Basis.IDENTITY, Vector3(0.55, 0, 0))
	var charge := RoadFinds._box(flag, Vector3(0.4, 0.4, 0.06), Vector3.ZERO, colours[1])
	charge.position = Vector3.ZERO


## The unicorn at the spring, watching: it won't fight, and it leaves if anyone strikes it.
var unicorn: Pack
var pegasus: Pack     ## the wild one grazing under the Pegasus Aerie


func _spawn_pegasus() -> void:
	if mirror or Run.journey.done.has("aerie"):
		return
	var ids: Array[String] = ["pegasus"]
	pegasus = _make_pack("pegasus", ids, [event_tile().node.spot("Pegasus").origin])
	pegasus.state = Pack.State.PACIFIED
	for member in pegasus.members:
		member.brain.patrol.clear()
		member.brain.pacify()


## Gone up the crag: won over, or kicked and fled.
func pegasus_leaves() -> void:
	if pegasus == null:
		return
	for member in pegasus.members:
		if is_instance_valid(member) and member.is_up():
			member.retire()
	pegasus = null
	if not Run.journey.done.has("aerie"):
		Run.journey.done.append("aerie")


func _spawn_unicorn() -> void:
	if mirror or Run.journey.done.has("unicorn"):
		return
	var ids: Array[String] = ["unicorn"]
	unicorn = _make_pack("unicorn", ids, [event_tile().node.spot("Unicorn").origin])
	unicorn.state = Pack.State.PACIFIED
	for member in unicorn.members:
		member.brain.patrol.clear()
		member.brain.pacify()
	if not Events.hit_resolved.is_connected(_unicorn_struck):
		Events.hit_resolved.connect(_unicorn_struck)


func _unicorn_struck(attacker: Node3D, victim: Node3D, _result: int, _at: Vector3) -> void:
	if unicorn == null or not victim in unicorn.members or not attacker is Fighter or (attacker as Fighter).faction != Fighter.Faction.PARTY:
		return
	unicorn_leaves("struck")


## Gone: struck, or it's given what it gives. Struck, the land hears of it.
func unicorn_leaves(how: String) -> void:
	if unicorn == null:
		return
	for member in unicorn.members:
		if is_instance_valid(member) and member.is_up():
			member.retire()
	unicorn = null
	if not Run.journey.done.has("unicorn"):
		Run.journey.done.append("unicorn")
	if how == "struck":
		Run.journey.raise(1)
		Events.say("The unicorn is gone between one blink and the next. Something in the trees saw: Profile +1", Color("c2452d"))


## People who aren't fighters: a few greybox figures standing about.
func _folk(around: Transform3D, coats: Array) -> void:
	_folk_at(around, coats)


## The figures, handed back.
func _folk_at(around: Transform3D, coats: Array, child := true) -> Array[Node3D]:
	var bodies: Array[Node3D] = []
	for i in coats.size():
		var body := Node3D.new()
		add_child(body)
		bodies.append(body)
		body.global_transform = around * Transform3D(Basis.IDENTITY, Vector3(-0.9 + 0.9 * i, 0, -0.4 * (i % 2)))
		var small := 0.65 if i == coats.size() - 1 and child else 1.0  # and a child
		for part: Array in [[Vector3(0.45, 0.75, 0.3), Vector3(0, 1.15, 0), coats[i]], [Vector3(0.3, 0.3, 0.3), Vector3(0, 1.7, 0), Color("c8a080")],
				[Vector3(0.15, 0.8, 0.15), Vector3(-0.11, 0.4, 0), Color("3a3028")], [Vector3(0.15, 0.8, 0.15), Vector3(0.11, 0.4, 0), Color("3a3028")]]:
			var mesh := MeshInstance3D.new()
			var box := BoxMesh.new()
			box.size = part[0] * small
			mesh.mesh = box
			mesh.position = part[1] * small
			var mat := StandardMaterial3D.new()
			mat.albedo_color = part[2]
			mesh.material_override = mat
			body.add_child(mesh)
	return bodies


func _spawn_packs() -> void:
	pass


## Something found the camp: it comes out of the dark at the clearing's edges.
## Without a watch, they're at the fire before anyone wakes.
func raid(watched: bool) -> void:
	var spots: Array = []
	var fire := event_tile().node.spot("Fire").origin
	var ids: Array[String] = []
	ids.assign(JourneyCards.RAIDERS.get(Run.journey.contract, RAIDERS))
	for i in ids.size():
		var at := event_tile().node.spot("Rat%d" % (i % 4 + 1)).origin
		spots.append(at if watched else at.lerp(fire, 0.55))
	var race: String = Enemies.DATA[ids[0]].race
	raiders = _make_pack(race, ids, spots)
	raiders.turn_hostile(nearest_hero(spots[0]))
	if race == "wolf":
		Events.say("Eyes in the trees, low to the ground. Wolves come for the supplies.", Color("c2452d"))
	else:
		Events.say("Something is in the grass. Rats, big as dogs, come for the supplies.", Color("c2452d"))


## A Threat card's beasts come out of the trees: from the far end of the road, or already at the wagon.
func set_on(ids: Array[String], at_wagon: bool) -> void:
	var spots: Array = []
	var by := wagon.global_position
	var tile: MapTile = event_tile().node
	for i in ids.size():
		# The Waystone's ground has no foe marks: they wait up the road, across it.
		var at: Vector3 = tile.spot("Foe%d" % (i % 5 + 1)).origin if tile.has_node("Foe1") else tile.global_transform * Vector3(-2.0 + i % 5, 0.0, -10.0)
		var round_it := by + (at - by).normalized() * 3.5 + Vector3(-1.5 + 0.75 * (i % 5), 0, 0)  # out of the trees beside it
		spots.append(_ground(round_it) if at_wagon else at)
	threat = _make_pack(Enemies.DATA[ids[0]].race, ids, spots)
	threat.turn_hostile(nearest_hero(spots[0]))
	uncover_here()


func _arrive() -> void:
	if not mirror:
		squad.command(Squad.Order.FOLLOW)


func _announce() -> void:
	var name: String = info.name
	Events.say("%s. %s" % [name, Journey.TIME_NAME[hour()]], Color("d9cfc0"))


func banner() -> String:
	return Run.journey.shown_name(card) if Run.journey else (JourneyCards.CAMP.name if card == "camp" else JourneyCards.DATA[card].name)


## How close a hero must come to the card's own ground to see what waits there.
const UNCOVER_NEAR := 16.0
var _uncover_check := 0.0


## The card's event shows itself: its real name, and what to do about it.
func uncover_here() -> void:
	if not JourneyCards.DATA.has(card) or mirror or not Run.journey or not Run.journey.uncover(card):
		return  # a camp, a town or the Estate: nothing to find
	var data: Dictionary = JourneyCards.DATA[card]
	info.name = data.name
	Events.say("%s. %s" % [data.name, String(data.get("how", ""))], Color("d8b65a"))
	card_uncovered.emit()  # the banner shows the real name


func _watch_for_the_event(delta: float) -> void:
	_uncover_check -= delta
	if _uncover_check > 0.0 or not JourneyCards.DATA.has(card) or tiles.is_empty() or Run.journey == null:
		return
	_uncover_check = 0.5
	if not Run.journey.is_uncovered(card):
		var at := event_tile().node.global_position
		for hero in heroes:
			if hero.is_up() and hero.global_position.distance_to(at) < UNCOVER_NEAR:
				uncover_here()
				break
	_reach_the_event()


## What the card's blocking trouble is marked by (a key of `marks`), or "": a card with none has nothing to stop for.
var _event_mark := ""
## Its choice has opened by itself once: after that it waits to be held, like any mark.
var _event_met := false
## How near a player must come to the card's trouble for its choice to open without a hold.
const EVENT_REACH := 4.0


## A player walks up to what blocks the road (a deadfall, a ford, a toll): its choice opens, no hold needed.
## Once a card: back out of it and it's a mark to hold like any other.
func _reach_the_event() -> void:
	if _event_met or mirror or _done or _event_mark == "" or card == "camp" or not marks.has(_event_mark) or not blocked() \
			or not (card in BLOCKING) or get_tree().paused or not ready_to_play:
		return
	var mark: Node3D = marks[_event_mark]
	if not is_instance_valid(mark) or not mark.is_inside_tree():
		return
	for p in players:
		var hero := p.fighter
		if p.enabled and hero and hero.is_up() and Vector2(hero.global_position.x - mark.global_position.x, hero.global_position.z - mark.global_position.z).length() < EVENT_REACH:
			_event_met = true
			uncover_here()
			landmark_requested.emit(_event_mark, hero)
			return


func objective() -> String:
	if JourneyCards.DATA.has(card) and Run.journey and not Run.journey.is_uncovered(card):
		return "Follow the road, or take it on from the road chart (%s)." % Controls.label("road_chart")
	if card == "camp":
		return ("Make camp at the fire, or from the road chart (%s)." if not Run.journey.done.has("camped") else "Break camp: take the road on from the road chart (%s).") % Controls.label("road_chart")
	if card == "rutted_road" and not Run.journey.done.has("crossed"):
		return "The road is washed out. Decide how to get the wagon across."
	if threat and not Run.journey.done.has("fought"):
		return "Drive off the %s." % Enemies.PEOPLE[threat.race]
	if blocked():
		return {"deadfall": "Trees are down across the road. Decide how to get past.", "wolf_pack": "Wolves are howling ahead. Decide what to do.",
			"webbed_hollow": "Webs hang over the path. Decide how to get through.", "tangled_trails": "The road splits into deer paths. Decide which way to go.",
			"collectors": "Collectors wait at the waystone. Decide what to do.",
			"swollen_ford": "The river is up over the ford. Decide how to cross.", "bandit_ambush": "Bandits block the road. Decide what to do.",
			"bloom_seep": "The Bloom has broken through across the road. Decide how to get past.",
			"gatestorm": "A storm from somewhere else is coming. Decide what to do.", "toll_bridge": "A man wants a toll for the bridge. Pay, or ford the river.",
			"lion_pride": "Lions in the long grass. Decide what to do.", "centaur_herd": "Centaurs bar the road. Meet them.",
			"griffon_hunt": "A griffon circles the caravan. Decide what to do.", "house_patrol": "A House patrol blocks the road. Speak to them.",
			"thing_in_the_wolfswood": "Something in the trees. Decide what to do.",
			"loose_scree": "A slope of loose rock hangs over the road. Decide how to get past.",
			"narrow_pass": "The road becomes a ledge. Decide how to get the wagon past.",
			"razorhail": "Hail like knives over the pass. Decide what to do.",
			"ogre_raiders": "Something big by a fire on the road. Face it.",
			"giants_toll": "A giant wants a toll for the pass. Speak to it.",
			"wyvern_ledge": "A wyvern nests above the road. Decide what to do.",
			"the_grove": "Rest at the fire, or take the road on."}.get(card, "")
	return "Take the road on from the road chart (%s), or walk it with the wagon." % Controls.label("road_chart")


## The cards whose place the wagon can't pass until you've chosen how.
const BLOCKING: Array[String] = ["rutted_road", "deadfall", "wolf_pack", "webbed_hollow", "tangled_trails", "collectors",
	"swollen_ford", "bandit_ambush", "bloom_seep", "gatestorm", "toll_bridge", "lion_pride", "centaur_herd", "griffon_hunt",
	"house_patrol", "thing_in_the_wolfswood", "loose_scree", "narrow_pass", "razorhail", "ogre_raiders", "giants_toll", "wyvern_ledge"]


## Whether the wagon has to wait for a choice before going on.
func blocked() -> bool:
	if card == "camp":
		return false
	var j := Run.journey
	if threat and not j.done.has("fought"):
		return true
	if card == "thing_in_the_wolfswood" and hour() == Journey.Hour.DAY:
		return false  # by day it only watches
	return card in BLOCKING and not j.done.has("crossed")


func _check_secured() -> void:
	_encounters_beaten()
	if raiders and raiders.active_members().is_empty() and not Run.journey.done.has("raided"):
		Run.journey.done.append("raided")
		Events.say("The %s are dead or gone" % Enemies.PEOPLE[raiders.race], Color("9fc08a"))
		landmark_requested.emit("raided", player.fighter if player else null)
	for pack: Pack in [raiders, threat]:
		_scatter(pack)
	if threat and threat.active_members().is_empty() and not Run.journey.done.has("fought"):
		Run.journey.done.append("fought")
		Events.say("The %s are dead or gone" % Enemies.PEOPLE[threat.race], Color("9fc08a"))
		landmark_requested.emit("fought", player.fighter if player else null)


## Wolves scatter once half the pack is down.
func _scatter(pack: Pack) -> void:
	if pack == null or pack.race != "wolf" or pack.active_members().is_empty():
		return
	var down := pack.members.filter(func(m: Fighter) -> bool: return not m.is_up()).size()
	if down * 2 < pack.members.size():
		return
	for member in pack.active_members():
		member.brain.flee()
	Events.say("Half the pack is down. The rest scatter into the trees.", Color("9fc08a"))


## A day on the road is one place for Experience: its fights count against the day's cap.
func exp_key(_at: Vector3) -> String:
	return "road:%d" % Run.day()


func left_behind() -> Array[Fighter]:
	return []  # the wagon takes the fallen


func camp_problem() -> String:
	return ""


## A night's Long Rest, on the heroes in front of you: wounds and Exhaustion go, the fallen get up.
## Everyone rests, or only those `only` (party index -> bool) lets. Returns how many did.
func rest_party(only := Callable()) -> int:
	var rested := 0
	for i in heroes.size():
		var hero: Fighter = heroes[i]
		if hero.state == Fighter.State.DEAD or only.is_valid() and not only.call(i):
			continue
		rested += 1
		if hero.state == Fighter.State.DOWNED:
			hero.revive()
		hero.win_back()
		hero.heal(hero.max_hp)
		var ill := false
		if not hero.disease.is_empty() and i < Run.party.size():
			Run.party[i]["disease"] = hero.disease
			ill = not Disease.shake_off(Run.party[i], i, hero.rng)  # a CON (Endurance) check each night
			hero.disease = Run.party[i].disease
		hero.exhaustion = Disease.after_rest(ill, hero.exhaustion, hero.lasting())
		hero.dread_meter = 0.0
		hero.stood = false
		hero.spent = {}
		if i < Run.party.size():
			Run.party[i].spent = {}  # what checks used up comes back too
		hero.mana_tapped = 0
		Luck.rested(hero.luck_box)
	if only.is_valid():
		return rested  # a few slept well; the party didn't camp
	Talents.camped(heroes)  # Inspiring Leader
	for line in Heritage.rested(heroes):  # a Wasteland Goblin's mutation
		Events.say(line, Color("9fc08a"))
	rest_beasts()
	for horse in horses:
		if horse.state != Fighter.State.DEAD:
			if horse.state == Fighter.State.DOWNED:
				horse.revive()
			horse.hp = horse.max_hp  # a night's grazing
	for member: Dictionary in Run.party:
		member.erase("horse_hp")
	Run.rests += 1
	return rested


## A night broken late (the 5th hour on): health back to half, half the Hit Dice and mana dice (at least 1),
## and what a short rest gives back. No Exhaustion comes off; Dread does. Followers and beasts to half.
func partial_rest() -> void:
	for hero in heroes:
		if hero.state == Fighter.State.DEAD:
			continue
		if hero.state == Fighter.State.DOWNED:
			hero.revive(0.0)
		hero.hp = maxf(hero.hp, hero.max_hp * PARTIAL_HEALTH)
		var back := maxi(HitDice.total(hero) / 2, 1)
		hero.spent["hit_dice"] = maxi(int(hero.spent.get("hit_dice", 0)) - back, 0)
		if hero.mana_dice > 0:
			hero.mana_tapped = maxi(hero.mana_tapped - maxi(hero.mana_dice / 2, 1), 0)
		hero.dread_meter = 0.0
	for f in followers:
		f.follower.erase("mended")
	for beast: Fighter in beasts + followers:
		if beast.state == Fighter.State.DEAD or beast.process_mode == Node.PROCESS_MODE_DISABLED:
			continue
		if beast.state == Fighter.State.DOWNED:
			beast.revive(0.0)
		beast.hp = maxf(beast.hp, beast.max_hp * PARTIAL_HEALTH)
	short_rest()


## Eight hours lost on the spot still wear you down.
func tire(points: float) -> void:
	for hero in heroes:
		if hero.state != Fighter.State.DEAD:
			hero.exhaustion = minf(hero.exhaustion + points, Fighter.MAX_STRAIN)


## The wagon is at the far end with everyone by it.
func wagon_through() -> void:
	if on_side_road:
		side_road_requested.emit()
		return
	road_end.emit()


## The way on at the far end: the road chart, to take the road on or camp.
func _road_on() -> void:
	if _done or Run.journey == null:
		return  # already gone on
	if card == "camp":
		travel_on()
		return
	road_end.emit()


## Why the party can't rush on to the card's end now, or "" if they can: the card's trouble first (met as
## they rush into it), then a fight, then anyone caught out in the trees.
func why_not_on() -> String:
	if _done or Run.journey == null:
		return "the road is already behind you."
	if card == "camp":
		return "" if Run.journey.done.has("camped") else "make camp first."
	if blocked():
		return objective().to_lower() if Run.journey.is_uncovered(card) else "something blocks the road ahead."
	if _foes_about():
		return "there's a fight on."
	if breaking:
		return "some of you are caught out in the trees."
	return ""


## How near a hostile foe keeps you from rushing on: to a hero on their feet, or to the wagon.
const FIGHT_REACH := 20.0


func _foes_about() -> bool:
	for pack in packs:
		if pack.state != Pack.State.HOSTILE:
			continue
		for foe in pack.active_members():
			if wagon and not wagon_gone() and foe.global_position.distance_to(wagon.global_position) < FIGHT_REACH:
				return true
			for hero in heroes:
				if hero.is_up() and foe.global_position.distance_to(hero.global_position) < FIGHT_REACH:
					return true
	return false


## Rushing on, the party runs into what blocks the road: it's known now, and its choice waits to be held.
func met_on_the_way() -> void:
	if blocked():
		uncover_here()
		_event_met = true


## Everyone round the camp's fire: making camp from the chart, they're already there.
func gather_at_fire() -> void:
	var fire: Node3D = marks.get("fire")
	if fire == null or not is_instance_valid(fire):
		return
	var round_it := party_fighters()
	for k in round_it.size():
		var who: Fighter = round_it[k]
		if who.state == Fighter.State.DEAD or who.process_mode == Node.PROCESS_MODE_DISABLED:
			continue
		if is_instance_valid(who.aboard):
			climb_down(who)
		var angle := TAU * float(k) / float(round_it.size())
		who.global_position = _ground(fire.global_position + Vector3(cos(angle), 0, sin(angle)) * 2.4) + Vector3.UP * 0.05


# --- Beasts at the wagon ---

const WAGON_GUARD := 4.0           ## a hero this near the wagon keeps beasts off it
const SUPPLIES_TORN := 5           ## Camp Supplies lost to a blow the wagon's Armor doesn't turn
const RAID_DC := 12                ## a camp raider's attack, against the wagon's Armor


## Where a beast would go to tear at the wagon, or INF: a Threat's or a raid's, with nobody guarding the
## wagon and the wagon nearer than any hero.
func wagon_prey(beast: Fighter) -> Vector3:
	if wagon == null or wagon_gone() or not beast.is_up() or not (beast.brain is EnemyBrain):
		return Vector3.INF
	var pack: Pack = (beast.brain as EnemyBrain).pack
	if pack == null or not (pack == threat or pack == raiders) or pack.state != Pack.State.HOSTILE:
		return Vector3.INF
	var at := wagon.global_position
	var to_wagon := beast.global_position.distance_to(at)
	for hero in heroes:
		if hero.is_up() and (hero.global_position.distance_to(at) < WAGON_GUARD or beast.global_position.distance_to(hero.global_position) < to_wagon):
			return Vector3.INF
	return at + (beast.global_position - at).normalized() * 1.8


## A beast's blow on the wagon: d20 + Armor against the card's DC. Every blow wears its Hold down; one the
## Armor doesn't turn tears the sacks. Out of Hold, it's torn up: a crewman and a horse lost, and it limps.
func worry_wagon(beast: Fighter) -> void:
	var j := Run.journey
	if j == null or mirror:
		return
	var dc: int = JourneyCards.dc(card) if JourneyCards.DATA.has(card) else RAID_DC
	var turned := j.rng.randi_range(1, 20) + j.armor >= dc
	j.hold = maxi(j.wagon_hold() - 1, 0)
	if not turned and j.supplies > 0:
		j.supplies = maxi(j.supplies - SUPPLIES_TORN, 0)
		Events.feature_used.emit(beast, beast, "Tears at the sacks: -%d supplies" % SUPPLIES_TORN, Color("c2452d"))
	else:
		Events.feature_used.emit(beast, beast, "Worries the wagon", Color("c8a070"))
	if j.hold == 0 and not j.limping:
		j.limping = true
		j.crew = maxi(j.crew - 1, 0)
		j.mobility -= 1
		Events.say("The wagon is torn up: a crewman and a horse are lost (Mobility -1). It limps on at half pace until a camp mends it.", Color("c2452d"))


## Everyone climbs on the wagon, and the leg is done.
func travel_on() -> void:
	if blocked():
		Events.say("The wagon can't go on yet: %s" % objective().to_lower())
		return
	if card == "camp" and not Run.journey.done.has("camped"):
		Events.say("Make camp first, at the fire")
		return
	leave()


# --- Side roads and footpaths ---

const SIGN_SEEN := 20.0          ## metres: the fingerpost's lettering can be read from this close
const SIGN_FADE := 4.0           ## and fades out over this much further
const POST_IN := 1.6               ## the fingerpost: this far inside the side road's end
const FOOTPATH_POST := Vector3(1.9, 0, 1.0)  ## a footpath's marker post, beside its opening on the road

## The road piece the side road leaves from (-1: none), and the side road's pieces, from the fork outward.
var fork_at := -1
var spur: Array[int] = []
## The wagon has been turned down the side road.
var on_side_road := false
var _fingerpost: RoadMark


## Whether this card's side road can be taken now. Its ground is there either way; shut, it's grown over.
func side_road_open() -> bool:
	return fork_at >= 0 and Run.journey != null and Run.journey.side_road_open() and not wagon_gone()


## The fork's opening onto the side road, grown over when it can't be taken; open, a fingerpost at its far
## end and nothing past it.
func _side_road() -> void:
	if fork_at < 0:
		return
	var fork: Stitcher.Placed = tiles[fork_at]
	var side: int = Stitcher.blueprint(fork.path).names.find("RoadE")
	if not side_road_open():
		_hedge(Stitcher.door(fork, side))
		return
	var last: Stitcher.Placed = tiles[spur[-1]]
	var end := Stitcher.door(last, last.exit)
	_hedge(end)
	_fingerpost = RoadMark.new()
	_fingerpost.radius = 3.0
	_fingerpost.words = "Hold at the fingerpost: the side paths"
	_fingerpost.on_use = func(_hero: Fighter) -> void: _at_fingerpost()
	_region.add_child(_fingerpost)
	_fingerpost.global_transform = end * Transform3D(Basis.IDENTITY, Vector3(0, 0, POST_IN))
	marks.fingerpost = _fingerpost


## The fingerpost itself: a tall post with an arm for each way, and what's on it.
func _build_fingerpost() -> void:
	if _fingerpost == null:
		return
	var j := Run.journey
	var ways: Array[String] = []
	for id: String in j.side_offer:
		ways.append(JourneyCards.DATA[id].name)
	if j.old_road() >= 0:
		ways.append("The old road: %s" % JourneyCards.DATA[j.detours[j.old_road()].skipped].name)
	var post := Node3D.new()
	add_child(post)
	var at := _fingerpost.global_transform * Transform3D(Basis.IDENTITY, Vector3(1.8, 0, 0))
	post.global_transform = Transform3D(at.basis, _ground(at.origin))
	var wood: Material = load("res://materials/wood.tres")
	var pole := MeshInstance3D.new()
	var pole_mesh := BoxMesh.new()
	pole_mesh.size = Vector3(0.22, 3.4, 0.22)
	pole.mesh = pole_mesh
	pole.material_override = wood
	pole.position = Vector3(0, 1.7, 0)
	post.add_child(pole)
	for k in ways.size():
		var arm := MeshInstance3D.new()
		var arm_mesh := BoxMesh.new()
		arm_mesh.size = Vector3(1.6, 0.3, 0.08)
		arm.mesh = arm_mesh
		arm.material_override = wood
		arm.position = Vector3(0.7 * (1.0 if k % 2 == 0 else -1.0), 3.0 - 0.45 * k, 0)
		post.add_child(arm)
	var label := Label3D.new()
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.text = "\n".join(ways)
	# Lettering on the post, read from the side road: never cut by the leaves round it, gone past SIGN_SEEN.
	label.font_size = 48
	label.pixel_size = 0.008
	label.outline_size = 12
	label.modulate = Color("e8dcc0")
	label.visibility_range_end = SIGN_SEEN
	label.visibility_range_end_margin = SIGN_FADE
	label.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	label.no_depth_test = true
	post.add_child(label)
	label.position = Vector3(0, 3.7, 0)
	post.set_meta("label", label)
	marks.post = post


## At the fingerpost: only with the wagon here too.
func _at_fingerpost() -> void:
	if not on_side_road or not wagon.at_end():
		Events.say("Bring the wagon down the side road first: turn it at the wagon, and walk with it.", Color("d9cfc0"))
		return
	side_road_requested.emit()


## Turn the wagon down the side road, or back onto the road. Only before it has passed the fork.
## Returns whether it turned.
func take_side_road(on: bool) -> bool:
	if on == on_side_road or (on and not side_road_open()):
		return false
	if wagon.along > _fork_along():
		Events.say("The wagon is past the fork: %s" % ("too late for the side road." if on else "walk it back first."), Color("d9cfc0"))
		return false
	var along := wagon.along
	on_side_road = on
	wagon.road = Wilds.spur_way(tiles, fork_at, spur) if on else Wilds.way(tiles, info.chain)
	wagon.set_along(along)
	return true


## How far along the road the fork's middle is: the wagon turns there.
func _fork_along() -> float:
	var length := 0.0
	var road := Wilds.way(tiles, fork_at)
	for k in range(1, road.size()):
		length += road[k - 1].distance_to(road[k])
	return length + road[-1].distance_to(tiles[fork_at].at.origin * Vector3(1, 0, 1)) if not road.is_empty() else 0.0


## Footpaths: the side ground's tracks trodden to mud, and a post on the road where each leaves it.
func _footpaths() -> void:
	var mud: Material = load("res://materials/mud.tres")
	var wood: Material = load("res://materials/wood.tres")
	for placed in tiles:
		if not placed.branch:
			continue
		for child in placed.node.get_children():
			if child is MeshInstance3D and String(child.name).begins_with("Track"):
				(child as MeshInstance3D).material_override = mud
		var door := Stitcher.door(placed, placed.entry)
		for host in tiles:  # the host's half of the track, up to the opening
			if host == placed or host.branch and not placed.branch:
				continue
			for index in Stitcher.blueprint(host.path).doors.size():
				if Stitcher.door(host, index).origin.distance_to(door.origin) < 0.5:
					var name := String(Stitcher.blueprint(host.path).names[index]).replace("Path", "Track")
					var track := host.node.get_node_or_null(name) as MeshInstance3D
					if track:
						track.material_override = mud
		var post := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(0.16, 1.3, 0.16)
		post.mesh = mesh
		post.material_override = wood
		_region.add_child(post)
		var outside := door * Transform3D(Basis.IDENTITY, Vector3(FOOTPATH_POST.x, 0.65, -FOOTPATH_POST.z))
		post.global_transform = outside
		var arm := MeshInstance3D.new()
		var arm_mesh := BoxMesh.new()
		arm_mesh.size = Vector3(0.1, 0.18, 0.7)
		arm.mesh = arm_mesh
		arm.material_override = wood
		arm.position = Vector3(0, 0.5, 0.3)
		post.add_child(arm)


# --- Break Rank ---

const EDGE_IN := 1.5               ## where an edge is reached: this far inside its opening
const EDGE_REACH := 2.6            ## a caught hero this near an edge is away into the trees
const WRECK_TILT := 1.25           ## an overrun wagon lies on its side

## The Caravan has broken and some are caught: the fight goes on until they're out or down.
var breaking := false
## ... and once it has, it stays broken: the level is only waiting to be left.
var broke := false
## Those who didn't get clear, by party index.
var caught: Array[int] = []
## Every edge of the trees: inside each grown-over opening, and the way on.
var _edges: Array[Vector3] = []


## Whether there's a fight at the wagon to break from.
func can_break() -> bool:
	return Run.journey != null and not mirror and not breaking and wagon != null and not wagon_gone() and wagon._fight_near()


## The card's DC, or a camp raider's.
func break_dc() -> int:
	return JourneyCards.dc(card) if JourneyCards.DATA.has(card) else RAID_DC


## Scatter: those in `away` are gone into the trees; those in `held` (the caught, and anyone already down) are
## left fighting, and run for the edges. Players whose hero got away watch someone still in it.
func break_rank(away_now: Array[int], held: Array[int]) -> void:
	breaking = true
	broke = true
	caught = held.duplicate()
	for i in heroes.size():
		var hero := heroes[i]
		if hero.state == Fighter.State.DEAD or hero.escaped:
			continue
		climb_down(hero)
		if i in away_now:
			_into_the_trees(hero)
	squad.command(Squad.Order.RETREAT, true, null, true)
	_watch_the_caught()
	_mind_the_caught()


func nearest_edge(from: Vector3) -> Vector3:
	var best := _edges[0]
	for at in _edges:
		if at.distance_to(from) < best.distance_to(from):
			best = at
	return _ground(best)


func _into_the_trees(hero: Fighter) -> void:
	if Mounts.riding(hero):
		var horse := hero.horse
		Mounts.dismount(hero)
		horse.retire()  # it goes with them
	hero.put_down()
	hero.escaped = true
	hero.target = null
	hero.retire()
	Events.say("%s is away into the trees" % hero.display_name, Color("c8a070"))


## Each player whose hero is out of it watches a caught hero still standing.
func _watch_the_caught() -> void:
	var standing: Array[Fighter] = []
	for i in caught:
		if heroes[i].is_up():
			standing.append(heroes[i])
	if standing.is_empty():
		return
	for p in players:
		if p.watching != null and p.watching.is_up():
			continue
		if not p.fighter.is_up() or p.watching != null:
			p.watch(standing[players.find(p) % standing.size()])


## The caught fight: out at an edge, or clear when nothing hostile is left, and over when nobody caught stands.
func _mind_the_caught() -> void:
	var clear := not packs.any(func(p: Pack) -> bool: return p.state == Pack.State.HOSTILE and not p.active_members().is_empty())
	var changed := false
	for i in caught:
		var hero := heroes[i]
		var edge := nearest_edge(hero.global_position)
		if hero.is_up() and (clear or Vector2(edge.x - hero.global_position.x, edge.z - hero.global_position.z).length() < EDGE_REACH):
			_into_the_trees(hero)
			changed = true
	if changed:
		_watch_the_caught()
	if caught.any(func(i: int) -> bool: return heroes[i].is_up()):
		return
	breaking = false
	var down: Array = caught.filter(func(i: int) -> bool: return heroes[i].state == Fighter.State.DOWNED)
	broke_away.emit(down)


## Nobody standing during Break Rank isn't the end: the caught fight's own ending sees to it.
## Those scattered elsewhere don't count as having got out: with them away, the group here going down is the end.
func give_in() -> void:
	if broke:
		return
	if heroes.any(_scattered) and not heroes.any(func(h: Fighter) -> bool: return h.escaped and not _scattered(h)):
		if not _done and not anyone_up():
			_done = true
			party_lost.emit()
		return
	super()


## Out of it because Break Rank scattered them, not because they walked out.
func _scattered(h: Fighter) -> bool:
	var i := heroes.find(h)
	return Run.journey != null and Run.journey.is_missing(i)


## Scattered by Break Rank: put away as soon as they're spawned.
func away(i: int) -> bool:
	return Run.journey != null and Run.journey.is_missing(i) and not i in _waiting_here()


## Missing heroes found in this area (a Lost area's): they wait here to be called in.
func _waiting_here() -> Array:
	return []


## No wagon here to fight over: it was overrun and left, or it's somewhere back on the road.
func wagon_gone() -> bool:
	return wagon != null and wagon.has_meta("gone")


## Put the wagon away: lying wrecked where it was, or not here at all.
func stow_wagon(wrecked_here: bool) -> void:
	wagon.set_meta("gone", true)
	wagon.rolling = false
	wagon.process_mode = Node.PROCESS_MODE_DISABLED
	if wrecked_here:
		wagon.rotation.z = WRECK_TILT
		wagon.position.y += 0.6
		if is_instance_valid(wagon.ring):
			wagon.ring.visible = false
		return
	wagon.visible = false
	wagon.collision_layer = 0
	if stitched() and not wagon.road.is_empty():
		wagon.set_along(wagon.length())  # past the end: the road's end needs only you


func _ready() -> void:
	Tension.held = true  # no Bloom out here: fights on the road don't wake anything
	await super()
	Tension.ticking = false
