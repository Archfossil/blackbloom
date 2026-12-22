extends Node
## Screenshots of the Harrow Barrow in a real window: every room, its denizens, the duel and the flower.
##   godot --path . res://tests/shots_barrow.tscn -- <existing folder>
## Point APPDATA somewhere else first, or it uses the real save. Heavy on the PC: ask first.

const Room := BarrowLevel.Room

var out := ""
var main: Node
var level: BarrowLevel
var cam: CameraRig


func _ready() -> void:
	out = OS.get_cmdline_user_args()[0]
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await wait(0.5)
	await shot("01_title")
	main.take_contract("barrow")
	await wait(0.3)
	await shot("02_briefing")
	main.begin_with(HeroKits.companions()[0], 7, false)
	await wait(0.3)
	await shot("03_chart")
	main.enter_node(1)
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	level = main._level
	cam = level.player.camera
	for hero in level.squad.members():
		hero.brain.process_mode = Node.PROCESS_MODE_DISABLED
	for pack in level.packs:
		for foe in pack.members:
			foe.brain.process_mode = Node.PROCESS_MODE_DISABLED
	Run.switch_light(0)  # the torch, so there's something to see
	await wait(1.5)
	await shot("04_mound")

	await walk_into(Room.PASSAGE, 1.5)
	for trap in level._traps:
		trap.spot()
		trap.process_mode = Node.PROCESS_MODE_DISABLED  # look, don't touch
	await shot("05_passage_traps")
	await walk_into(Room.OSSUARY, 2.0)
	await shot("06_ossuary_guards")
	await walk_into(Room.WARREN, 2.0)
	await shot("07_warren_rats")
	await close_up(level.packs[1].members[0], 2.6)
	await shot("08_rat")
	await walk_into(Room.HALL, 2.0)
	await shot("09_hall")
	stand_at(level._spot(Room.HALL, "Warrior") * Vector3(0, 0, 3.2))
	face(level._spot(Room.HALL, "Warrior").origin + Vector3.UP)
	await wait(0.8)
	await shot("10_murals")
	stand_at(level._spot(Room.HALL, "SpearFace") * Vector3(0, 0, 3.0))
	face(level._spot(Room.HALL, "SpearFace").origin)
	await wait(0.8)
	await shot("11_faces")
	for face_stone in level._faces:
		level.press(face_stone)
	await wait(1.6)
	await shot("12_alcove_open")
	await walk_into(Room.EMBALMERS, 1.5)
	face(level._spot(Room.EMBALMERS, "Brazier").origin)
	await wait(0.6)
	await shot("13_embalmers")
	stand_at(level._spot(Room.EMBALMERS, "Bar") * Vector3(0, 0, 2.5))
	face(level._spot(Room.EMBALMERS, "Bar").origin + Vector3.UP)
	level._bar.barred = true
	level._bar._show()
	await wait(0.6)
	await shot("14_barred_door")
	level._bar.barred = false
	level._bar._show()
	await walk_into(Room.WELL, 2.0)
	await shot("15_well_ooze_hidden")
	var ooze := level.packs[2].members[0]
	ooze.brain.dormant = false
	await close_up(ooze, 3.2)
	await shot("16_ooze")
	await walk_into(Room.CHAMBER, 2.0)
	await shot("17_king_and_court")
	var king := level.packs[3].leader()
	await close_up(king, 3.0)
	await shot("18_king")

	# The duel, then the king on his knees.
	var me := level.player.fighter
	level.packs[3].begin_duel(me)
	king.rival = me
	await wait(0.6)
	await shot("19_duel")
	king.hp = king.max_hp * 0.45
	level.packs[3]._watch_duel()
	await wait(1.2)
	await shot("20_king_kneels")

	# The flower, then the barrow banished.
	stand_at(level._spot(Room.CHAMBER, "Heart") * Vector3(0, 0, 2.5))
	var heart := level._spot(Room.CHAMBER, "Heart")
	stand_at(heart * Vector3(1.2, 0, 2.5))
	face(heart * Vector3(-0.8, 1.5, -1.4))
	await wait(0.8)
	await shot("21_black_flower")
	level._heart.use(me)
	await wait(1.5)
	await shot("22_banished")
	main.get_tree().quit()


## Through the room's door, looking in, the others behind.
func walk_into(room: int, step: float) -> void:
	var placed := level.tiles[room]
	var door := Stitcher.door(placed, placed.entry)
	stand_at(door * Vector3(0, 0, step))  # -Z points out of the room
	face(placed.box.get_center())
	var others := level.squad.members()
	for i in others.size():
		others[i].global_position = level._ground(door * Vector3(-1.0 + 1.0 * i, 0, step - 1.4)) + Vector3.UP * 0.05
		others[i].rotation.y = level.player.fighter.rotation.y
	await wait(1.0)


func close_up(foe: Fighter, gap: float) -> void:
	var me := level.player.fighter
	var away := me.global_position - foe.global_position
	away.y = 0.0
	away = away.normalized()
	var side := away.cross(Vector3.UP)
	stand_at(foe.global_position + away * gap)
	face(foe.global_position + side * 1.3)  # look past it, so your own back doesn't hide it
	var others := level.squad.members()
	for i in others.size():  # and the others out of the camera's way
		others[i].global_position = level._ground(foe.global_position + away * gap - side * (2.0 + i)) + Vector3.UP * 0.05
	foe.rotation.y = atan2(away.x, away.z)
	await wait(0.8)


func stand_at(point: Vector3) -> void:
	level.player.fighter.global_position = level._ground(point) + Vector3.UP * 0.05
	level.player.fighter.velocity = Vector3.ZERO


func face(point: Vector3) -> void:
	var me := level.player.fighter
	var to := point - me.global_position
	cam.yaw = atan2(-to.x, -to.z)
	me.rotation.y = cam.yaw


func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func shot(id: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, id])
	print("shot ", id)
