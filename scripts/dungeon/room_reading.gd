class_name RoomReading
## INT (Dungeoneering), Read the Room: someone built this, and a trained eye can tell how. One try a
## room, for the whole party, out of a fight. At DC, chalk arrows mark the way on and any crawlway.
## At GREAT or better, the room's hidden doors show too, and what kind of traps lie here and in the
## next room on (not where they are). A companion with the skill does it when you search the room.

const SKILL := "INT (Dungeoneering)"
const DC := 12
const GREAT := 17
const INK := Color("c8c0a8")


static func trained(f: Fighter) -> bool:
	return f.data.has("sheet") and CharacterSheet.from_dict(f.data.sheet).skill_tier(SKILL) > 0


static func level_of(f: Fighter) -> NodeLevel:
	var at := f.get_parent()
	while at and not at is NodeLevel:
		at = at.get_parent()
	return at as NodeLevel


## Which of the level's tiles a spot is in, or -1 between them.
static func room_at(level: NodeLevel, at: Vector3) -> int:
	return level.tiles.find_custom(func(placed: Stitcher.Placed) -> bool:
		return placed.box.has_point(Vector3(at.x, placed.box.get_center().y, at.z)))


static func is_read(level: NodeLevel, room: int) -> bool:
	return (level.info.get("read_rooms", {}) as Dictionary).has(str(room))


## Laid with the level, hidden: an arrow at each room's way on (a side room's points back out), and
## one at each end of a crawlway. Rooms read on an earlier visit still have theirs.
static func lay_marks(level: NodeLevel) -> void:
	if level is FixedLevel or level.outdoors():
		return
	for i in level.tiles.size():
		var placed := level.tiles[i]
		var out := placed.entry if placed.branch else placed.exit
		if out >= 0:
			_mark(level, i, Stitcher.door(placed, out), false)
	for way in level.crawlways:
		_mark(level, way.a, Stitcher.door(level.tiles[way.a], way.a_door), true)
		_mark(level, way.b, Stitcher.door(level.tiles[way.b], way.b_door), true)


static func _mark(level: NodeLevel, room: int, door: Transform3D, crawlway: bool) -> void:
	var mark := ChalkMark.new()
	mark.room = room
	mark.crawlway = crawlway
	level.add_child(mark)
	mark.global_transform = door * Transform3D(Basis.IDENTITY, Vector3(0, 0.03, 1.4))
	mark.visible = bool((level.info.get("read_rooms", {}) as Dictionary).get(str(room), false))
	level.chalk.append(mark)


## "" when it was tried, or why it couldn't be.
static func read(f: Fighter) -> String:
	var level := level_of(f)
	if level == null or level.outdoors():
		return "Nobody built this: there's nothing to read"
	if Tension.fighting:
		return "Not in the middle of a fight"
	var room := room_at(level, f.global_position)
	if room < 0:
		return "Stand in a room to read it"
	if is_read(level, room):
		return "This room's been read"
	var total := f.rng.randi_range(1, 20)
	for sides: int in Journey.bonus_dice(f.data, SKILL):
		total += signi(sides) * f.rng.randi_range(1, absi(sides))
	settle(level, f, room, total)
	return ""


static func settle(level: NodeLevel, f: Fighter, room: int, total: int) -> void:
	(level.info.get_or_add("read_rooms", {}) as Dictionary)[str(room)] = total >= DC
	Events.feature_used.emit(f, f, "READ THE ROOM (%d of %d)" % [total, DC], INK)
	if total < DC:
		Events.say("%s can't make sense of how this room was built." % f.display_name, INK)
		return
	var marks := level.chalk.filter(func(m: ChalkMark) -> bool: return m.room == room)
	for mark: ChalkMark in marks:
		mark.visible = true
	var said: Array[String] = []
	if marks.any(func(m: ChalkMark) -> bool: return not m.crawlway):
		said.append("the way out of this side room" if level.tiles[room].branch else "the way on")
	if marks.any(func(m: ChalkMark) -> bool: return m.crawlway):
		said.append("a crawlway")
	Events.say("%s reads the room, and chalks %s." % [f.display_name, " and ".join(said)] if not said.is_empty()
		else "%s reads the room: no way through but the ones you see." % f.display_name, INK)
	if total < GREAT:
		return
	var box := level.tiles[room].box.grow(1.0)
	for door in level.secrets:
		if not door.found and box.has_point(Vector3(door.global_position.x, box.get_center().y, door.global_position.z)):
			door.reveal(f)
	var kinds := traps_near(level, room)
	Events.say("Built to hurt: look out for %s, here or in the next room." % ", ".join(kinds) if not kinds.is_empty()
		else "No traps here, or in the next room.", INK)


## The kinds of hidden trap in a room and the next one on, each named once.
static func traps_near(level: NodeLevel, room: int) -> Array[String]:
	var rooms: Array[int] = [room]
	if not level.tiles[room].branch and room + 1 < level.tiles.size() and not level.tiles[room + 1].branch and not level is FixedLevel:
		rooms.append(room + 1)
	var out: Array[String] = []
	for trap in level.armed_traps():
		if not trap.spotted and room_at(level, trap.global_position) in rooms and not trap.label() in out:
			out.append(trap.label())
	return out
