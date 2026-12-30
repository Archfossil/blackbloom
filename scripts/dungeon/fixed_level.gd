class_name FixedLevel
extends NodeLevel
## A contract's dungeon: hand-made rooms in a fixed order, played as one level. It has no far door.
## You're done when somebody cuts down the Bloom's heart: see banish().
##   CASING  - nobody is after you. It comes back once a fight is over.
##   LOUD    - somebody is.
##   SECURED - the dungeon is banished.
## What must outlast a retreat is in info: seen, cleared, ooze_find, and whatever the dungeon adds.
## A dungeon says what's in it through the hooks under "For each dungeon".

const QUIET_AFTER := 10.0         ## seconds without a fight before you can sneak again
const RELIEF := -40.0             ## what cutting the heart does to Tension
## Beasts run when the Bloom lets go. Everything else it was holding up falls down.
const BEASTS := ["rat", "wolf", "spider"]

var banished := false
var _heart: BloomHeart
var _quiet := 0.0
var _where := -1


# --- For each dungeon ---

## See Stitcher.fixed(). Each room's index is its number in the dungeon's Room enum.
func _rooms() -> Array[Dictionary]:
	return []


func _titles() -> Array[String]:
	return []


## The room with the heart in it.
func _heart_room() -> int:
	return 0


## What's inside a Bloom ooze, dropped when the last one dies: [name, type, quality], or [].
func _ooze_find() -> Array:
	return []


func _banish_line() -> String:
	return "The miasma sinks into the floor. Every dead thing here lies down."


## Anything else that happens when the heart falls.
func _on_banish() -> void:
	pass


func _tick_rooms(_delta: float) -> void:
	pass


# --- Shared ---

func _lay_out() -> Array[Stitcher.Placed]:
	return Stitcher.fixed(_rooms())


func exit_point() -> Vector3:
	return _ground(_spot(_heart_room(), "Heart").origin)


func _spot(room: int, id: String) -> Transform3D:
	return tiles[room].node.spot(id)


func _physics_process(delta: float) -> void:
	super(delta)
	if not ready_to_play or _done or mirror:
		return
	_note_room()
	_tick_rooms(delta)
	_quiet = 0.0 if Tension.fighting else _quiet + delta
	if phase == Phase.LOUD and _quiet > QUIET_AFTER:
		phase = Phase.CASING
		phase_changed.emit(phase)


## Every room is a place of its own for Experience: the whole dungeon is one node on the chart.
func exp_key(at: Vector3) -> String:
	var room := room_of(at)
	return "%s:room:%d" % [Run.contract, room if room >= 0 else maxi(_where, 0)]


## -1 between rooms.
func room_of(point: Vector3) -> int:
	return tiles.find_custom(func(placed: Stitcher.Placed) -> bool:
		return placed.box.has_point(Vector3(point.x, placed.box.get_center().y, point.z)))


## The name of a room the first time you walk into it.
func _note_room() -> void:
	var here := room_of(player.fighter.global_position)
	if here < 0 or here == _where:
		return
	_where = here
	var seen: Array = info.get_or_add("seen", [0])
	if not here in seen:
		seen.append(here)
		Events.say(_titles()[here], Color("d8b65a"))
		earn(Run.EXP_ENTER, player.fighter.global_position)
		_entered(here)


## The first time anyone walks into a room.
func _entered(_room: int) -> void:
	pass


## Clearing a room doesn't secure the dungeon, but the air gets easier.
func _check_secured() -> void:
	if phase == Phase.SECURED:
		return
	var cleared: Array = info.get_or_add("cleared", [])
	for i in mini(_residents, packs.size()):
		if packs[i].state in [Pack.State.GONE, Pack.State.PACIFIED] and not i in cleared:
			cleared.append(i)
			Tension.add(Tension.SECURED, "The air clears")


## The heart falls: the Bloom lets go of everything it was holding up.
func banish() -> void:
	if banished:
		return
	banished = true
	phase = Phase.SECURED
	_on_banish()
	for pack in packs:
		pack.state = Pack.State.GONE
		for member in pack.members:
			if not member.is_up() or not member.visible:
				continue
			if pack.race in BEASTS or member.data.race in BEASTS:
				member.brain.flee()
			else:
				member.crumble()
	Tension.add(RELIEF, "The Bloom lets go")
	Events.say(_banish_line(), Color("9fc08a"))
	Sfx.play("learn", _heart)
	squad.stand_easy()
	phase_changed.emit(phase)


## Out through the entrance with the job done is the same as walking out.
func retreat() -> void:
	if banished:
		leave()
	else:
		super()


## An ooze cut in two comes back whole if either half lived.
func _remember() -> void:
	super()
	for i in _residents:
		if packs[i].race == "ooze" and not packs[i].active_members().is_empty():
			info.memory.packs[i].alive[0] = true


func _on_fighter_died(fighter: Fighter) -> void:
	super(fighter)
	if fighter.id == "bloom_ooze" and not info.get("ooze_find", false) and not _ooze_find().is_empty() \
			and packs.all(func(p: Pack) -> bool: return p.race != "ooze" or p.active_members().is_empty()):
		info.ooze_find = true
		stow(Items.treasure(_ooze_find()), null, fighter.global_position)


func _place_heart() -> void:
	_heart = BloomHeart.new()
	_heart.level = self
	_place_prop(_heart, _spot(_heart_room(), "Heart"))


## A shrine for the Nemesis ritual alone: there's no next node here for a boon to wait for.
func _ritual_shrine(room: int, id: String, shift: Vector3) -> Shrine:
	var shrine := Shrine.new()
	shrine.level = self
	shrine.ritual_only = true
	var at := _spot(room, id)
	at.origin = at * shift
	at.origin.y = 0.0
	_place_prop(shrine, at)
	if info.get("shrine_used", false):
		shrine.restore_used.call_deferred()
	return shrine


func _goods(room: int, id: String, words: String, treasures: Array) -> GraveGoods:
	var goods := GraveGoods.new()
	goods.words = words
	goods.treasures = treasures
	_place_prop(goods, _spot(room, id))
	return goods


## The last hoard: now and then a masterwork piece one of the party could wear lies in it.
func _masterwork_in(goods: GraveGoods) -> void:
	var jobs: Array = []
	for member: Dictionary in Run.party:
		jobs.append(String(member.data.get("sheet", {}).get("job", "")))
	var piece := Materials.hoard_find(_rng, jobs)
	if not piece.is_empty():
		goods.gear.append(piece)
	var magic := Enchants.hoard_find(_rng, jobs, int(Run.board_job.get("die", Enchants.CONTRACT_DIE)), roundi(Run.party_level()))
	if not magic.is_empty():
		goods.gear.append(magic)  # a magic item: always from Difficult jobs
	var arcana := Enchants.arcana_find(_rng, Enchants.HOARD_ARCANA)
	if not arcana.is_empty():
		goods.gear.append(arcana)


func _trap(room: int, id: String, kind: Trap.Kind) -> Trap:
	var snag := Trap.new()
	snag.kind = kind
	add_child(snag)
	_traps.append(snag)
	snag.global_transform = _spot(room, id)
	return snag


func _group(room: int, race: String, ids: Array, spots: Array) -> Pack:
	var who: Array[String] = []
	who.assign(ids)
	return _make_pack(race, who, spots.map(func(id: String) -> Vector3: return _spot(room, id).origin))
