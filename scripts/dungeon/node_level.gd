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
signal phase_changed(phase: Phase)

enum Phase { CASING, LOUD, SECURED }

const EXPOSED_TIME := 25.0       ## how long marked foes stay vulnerable once it goes loud
const SURPRISE_TIME := 12.0

var info := {}
var phase := Phase.CASING
var clock := 0.0
var heroes: Array[Fighter] = []
var packs: Array[Pack] = []
var player: PlayerController
var tiles: Array[Stitcher.Placed] = []
var ready_to_play := false
var went_loud := false

var _rng := RandomNumberGenerator.new()
var _region := NavigationRegion3D.new()
var _environment := Environment.new()
var _done := false
var _lost_timer := 0.0
var _props: Array[Interactable] = []
var _traps: Array[Trap] = []
var _residents := 0              ## packs that belong here, as opposed to hunters sent later


func setup(node_info: Dictionary) -> void:
	info = node_info
	# Tension shapes a node the first time you see it. After that it keeps its shape.
	if not info.has("budget"):
		info.budget = info.threat + Tension.extra_enemies()
		info.trap_chance = Tension.trap_chance() + (0.25 if info.kind == "cache" else 0.0)
	_rng.seed = info.seed


func _ready() -> void:
	Brain.tokens.clear()
	_build_environment()
	tiles = Stitcher.plan(_rng, info.chain, info.kind == "camp")
	add_child(_region)
	Stitcher.build(_region, tiles)
	_seal_doors()
	# CSG meshes finish building on the next frame; the bake needs them.
	await get_tree().process_frame
	await get_tree().process_frame
	_bake()
	await _navigation_ready()
	_place_torches()
	_spawn_heroes()
	_spawn_props()
	_spawn_packs()
	_residents = packs.size()
	_recall()
	player = PlayerController.new()
	player.level = self
	add_child(player)
	player.take(heroes[Run.lead] if heroes[Run.lead].is_up() else _other_hero(heroes[Run.lead]))
	_update_leaders()
	Events.pack_alerted.connect(_on_pack_alerted)
	Events.pack_challenged.connect(_on_pack_challenged)
	Events.pack_resolved.connect(_on_pack_resolved)
	Events.fighter_died.connect(_on_fighter_died)
	Events.fighter_downed.connect(_on_fighter_downed)
	Tension.tier_changed.connect(_on_tension_tier)
	Tension.ticking = true
	ready_to_play = true
	if Run.approach == Run.Approach.CASE:
		signal_partner(true)
		phase_changed.emit(phase)
	else:
		_breach()
	_check_secured()


func _exit_tree() -> void:
	Tension.ticking = false
	Tension.fighting = false


func _physics_process(delta: float) -> void:
	if not ready_to_play:
		return
	clock += delta
	for pack in packs:
		pack.tick(delta)
	# Being hunted counts; having shaken them off does not.
	Tension.fighting = packs.any(func(p: Pack) -> bool:
		return p.active_members().any(func(m: Fighter) -> bool: return m.brain.mood == EnemyBrain.Mood.COMBAT))
	# The Bloom thickens the air.
	_environment.fog_light_color = Color("0b0c0f").lerp(Color("2a1238"), Tension.value / 100.0)
	_environment.fog_density = 0.035 + Tension.value * 0.0004
	if not _done and not heroes.any(func(h: Fighter) -> bool: return h.is_up()):
		_lost_timer += delta
		if _lost_timer > 2.5:
			_done = true
			party_lost.emit()


# --- Queries ---

func party_fighters() -> Array[Fighter]:
	return heroes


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


func enemies_left() -> int:
	var count := 0
	for pack in packs:
		count += pack.active_members().size()
	return count


func objective() -> String:
	if phase == Phase.SECURED:
		return "Node secured. Take what you can and find the far door."
	if phase == Phase.CASING:
		return "Case the node. Find the far door, or deal with those in the way."
	return "%d hostile%s left. Cut them down, or lose them and reach the far door." % [enemies_left(), "" if enemies_left() == 1 else "s"]


# --- Orders from the player ---

func swap_hero() -> void:
	var next := _other_hero(player.fighter)
	if next:
		player.take(next)
		Run.lead = heroes.find(next)
		_update_leaders()


## Tell the partner to wait or to follow.
func signal_partner(force_hold := false) -> void:
	var partner := _other_hero(player.fighter)
	if partner == null:
		return
	var brain: AllyBrain = partner.brain
	if force_hold or not brain.holding:
		brain.hold_here()
		if not force_hold:
			Events.say("%s holds" % partner.display_name)
	else:
		brain.holding = false
		Events.say("%s moves up" % partner.display_name)


func start_parley(pack: Pack, hero: Fighter) -> void:
	pack.begin_parley(hero)
	player.enabled = false
	player.camera.look_target = pack.leader()
	var session := ParleySession.new(pack, hero, _rng)
	session.ended.connect(func(_how: String) -> void: player.enabled = true)
	parley_requested.emit(session)


func leave() -> void:
	if _done:
		return
	_done = true
	var secured := enemies_left() == 0
	if not went_loud and not secured:
		Tension.add(Tension.GHOSTED, "Passed unseen")
	_pack_up(0.25)
	finished.emit(secured)


## Back out through the entrance. Costs Tension, saves lives: the fallen are dragged along.
func retreat() -> void:
	if _done:
		return
	_done = true
	var secured := enemies_left() == 0
	if not secured:
		Tension.add(Tension.RETREAT, "You fall back")
	_pack_up(0.15)
	retreated.emit(secured)


func _pack_up(downed_share: float) -> void:
	for i in heroes.size():
		var hero := heroes[i]
		if hero.state == Fighter.State.DEAD:
			Run.party[i].alive = false
		else:
			Run.party[i].hp = maxf(hero.hp, hero.max_hp * downed_share)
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
	}


func _recall() -> void:
	if not info.has("memory"):
		return
	for i in _residents:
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
		if not info.memory.traps[i][0]:
			_traps[i].disable()
		elif info.memory.traps[i][1]:
			_traps[i].spot()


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
	for hero in heroes:
		hero.brain.holding = false
	phase_changed.emit(phase)


func _check_secured() -> void:
	if phase == Phase.SECURED or enemies_left() > 0:
		return
	phase = Phase.SECURED
	Tension.add(Tension.SECURED, "Node secured")
	Events.say("Node secured", Color("9fc08a"))
	for hero in heroes:
		hero.brain.holding = false
	phase_changed.emit(phase)


func _on_pack_alerted(pack: Pack) -> void:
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
	Events.say("The %s have made you out. Talk, back off, or draw." % ("goblins" if pack.race == "goblin" else "orcs"), Color("c9a24b"))


func _on_pack_resolved(_pack: Pack, _how: String) -> void:
	_check_secured()


func _on_fighter_died(fighter: Fighter) -> void:
	if fighter.faction == Fighter.Faction.PARTY:
		Events.say("%s is dead" % fighter.display_name, Color("c2452d"))
		return
	Tension.add(Tension.KILL, "Blood spilled")
	for pack in packs:
		if fighter in pack.members:
			Run.shift_standing(pack.race, -4.0)
			_drop_purse(fighter)
			_witness(fighter, pack)
			pack.member_resolved(fighter)
	_check_secured()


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
	if player.fighter == fighter:
		swap_hero()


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
	var ids: Array[String] = ["goblin_cutter", "goblin_cutter"]
	if Tension.tier() == Tension.Tier.IN_BLOOM:
		ids = ["orc_raider", "goblin_cutter"]
	var pack := _make_pack("goblin", ids, [spot, spot + Vector3(1.2, 0, 0)])
	pack.bloodthirsty = true
	pack.turn_hostile(hero)
	Events.say("Something comes hunting", Tension.color())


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
	NavigationServer3D.map_set_use_async_iterations(map, false)
	NavigationServer3D.region_set_use_async_iterations(_region.get_rid(), false)
	var middle := tiles[0].box.get_center()
	for i in 600:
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


func _ground(point: Vector3) -> Vector3:
	var map := get_world_3d().navigation_map
	var spot := NavigationServer3D.map_get_closest_point(map, Vector3(point.x, 0.2, point.z))
	return Vector3(spot.x, 0.0, spot.z)  # floors are always y=0


func _place_torches() -> void:
	for placed in tiles:
		for marker in placed.node.markers(TileMarker.Kind.TORCH):
			var torch := Torch.new()
			torch.lit = _rng.randf() < 0.75
			add_child(torch)
			torch.global_transform = marker.global_transform


func _spawn_heroes() -> void:
	var entry := Stitcher.door(tiles[0], tiles[0].entry)
	for i in Run.party.size():
		var member := Run.party[i]
		var hero := Fighter.spawn(member.id, Characters.DATA[member.id], Fighter.Faction.PARTY)
		add_child(hero)
		hero.global_position = _ground(entry * Vector3(-0.7 + 1.4 * i, 0, 2.2)) + Vector3.UP * 0.05
		hero.rotation.y = entry.basis.get_euler().y + PI
		hero.hp = member.hp
		hero.brain = AllyBrain.new(hero, self)
		hero.add_child(hero.brain)
		heroes.append(hero)
		if not member.alive:
			hero.visible = false
			hero.process_mode = Node.PROCESS_MODE_DISABLED
			hero.state = Fighter.State.DEAD
			hero.remove_from_group("fighters")


func _spawn_props() -> void:
	var loot_spots: Array[TileMarker] = []
	var stone_placed := false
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
			if placed.branch or info.kind == "cache" or _rng.randf() < 0.45:
				loot_spots.append(marker)
	for marker in loot_spots:
		var prop: Interactable
		if not stone_placed:
			stone_placed = true
			var stone := WordStone.new()
			stone.race = info.race
			prop = stone
		else:
			prop = Chest.new()
		prop.rng.seed = _rng.randi()
		add_child(prop)
		_props.append(prop)
		prop.global_transform = marker.global_transform


func _spawn_packs() -> void:
	var rooms: Array[Stitcher.Placed] = []
	for placed in tiles:
		if placed != tiles[0] and placed.node.markers(TileMarker.Kind.ENEMY).size() > 0:
			rooms.append(placed)
	var last := tiles[info.chain - 1]
	var budget: int = info.budget
	for room in rooms:
		var boss: bool = info.kind == "gate" and room == last
		if room.branch and _rng.randf() < 0.6:
			continue
		var race: String = info.race
		if info.kind == "crossing" and _rng.randf() < 0.5:
			race = "orc" if race == "goblin" else "goblin"
		var spend := clampi(budget / 2 + _rng.randi_range(0, 1), 1, 5)
		if boss:
			spend = maxi(spend + 1, 5)
		var spots: Array[Vector3] = []
		for marker in room.node.markers(TileMarker.Kind.ENEMY):
			spots.append(marker.global_position)
		_make_pack(race, Enemies.compose(race, spend, boss, _rng), spots)


func _make_pack(race: String, ids: Array[String], spots: Array) -> Pack:
	var pack := Pack.new()
	pack.level = self
	pack.race = race
	pack.disposition = clampf(float(Run.standing[race]) + _rng.randf_range(-20.0, 20.0) - Tension.disposition_penalty(), -100.0, 100.0)
	packs.append(pack)
	for i in ids.size():
		var foe := Fighter.spawn(ids[i], Enemies.DATA[ids[i]], Fighter.Faction.DENIZEN)
		foe.max_hp *= Tension.enemy_health_mult()
		foe.hp = foe.max_hp
		foe.damage_mult = Tension.enemy_damage_mult()
		add_child(foe)
		var offset := Vector3(0.9 * float(i / spots.size()), 0, 0)
		foe.global_position = _ground(spots[i % spots.size()] + offset) + Vector3.UP * 0.05
		foe.rotation.y = _rng.randf() * TAU
		var brain := EnemyBrain.new(foe, self, pack)
		foe.brain = brain
		foe.add_child(brain)
		pack.members.append(foe)
		# Every other denizen walks a beat; the rest stand watch.
		if i % 2 == 1 or ids.size() == 1:
			for spot: Vector3 in spots:
				brain.patrol.append(_ground(spot))
	return pack


func _other_hero(than: Fighter) -> Fighter:
	for hero in heroes:
		if hero != than and hero.is_up():
			return hero
	return null


func _update_leaders() -> void:
	for hero in heroes:
		hero.brain.leader = player.fighter
