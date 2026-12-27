extends Node
## Screenshots of every denizen and creature in a real window, one at a time, side-on under a lamp: for
## judging the bodies. Then each Nemesis, and each Follower template, the same way.
##   godot --path . res://tests/shots_beasts.tscn -- <existing folder> [id ...]
## Ids after the folder: only those denizens, and no Nemeses or Followers.
## Point APPDATA somewhere else first, or it uses the real save. Heavy on the PC: ask first.

var out := ""
var main: Node
var level: NodeLevel
var cam: CameraRig


func _ready() -> void:
	out = OS.get_cmdline_user_args()[0]
	var only := OS.get_cmdline_user_args().slice(1)
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await wait(0.5)
	main.begin("warrior", 1)
	main.enter_node(1)
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	level = main._level
	cam = level.player.camera
	for pack in level.packs:
		for foe in pack.members:
			foe.pacified = true
			foe.retire()
	for hero in level.squad.members():
		hero.brain.process_mode = Node.PROCESS_MODE_DISABLED
		hero.retire()
	level.player.fighter.visible = false
	var lamp := OmniLight3D.new()
	lamp.light_energy = 1.6
	lamp.omni_range = 9.0
	level.add_child(lamp)
	for id: String in Enemies.DATA:
		if not only.is_empty() and not id in only:
			continue
		var foe := Fighter.spawn(id, Enemies.data(id), Fighter.Faction.DENIZEN)
		level.add_child(foe)
		await stand(foe, lamp)
		await shot(id)
		foe.retire()
		foe.visible = false
	if not only.is_empty():
		main.get_tree().quit()
		return
	for shape: String in Nemeses.ORDER:
		var beast := Fighter.spawn(shape, Nemeses.data(shape, 4), Fighter.Faction.DENIZEN)
		level.add_child(beast)
		await stand(beast, lamp)
		await shot("nemesis_" + shape)
		beast.retire()
		beast.visible = false
	for template: String in Followers.TEMPLATES:
		var f := {"name": template, "template": template, "archetype": 0, "level": 1, "loyalty": Followers.START_LOYALTY, "post": Followers.SIDE}
		var follower := Fighter.spawn("follower", Followers.fighter_data(f), Fighter.Faction.PARTY)
		level.add_child(follower)
		await stand(follower, lamp)
		await shot("follower_" + template)
		follower.retire()
		follower.visible = false
	main.get_tree().quit()


## Side-on, a few metres off, lit from beside the camera.
func stand(foe: Fighter, lamp: OmniLight3D) -> void:
	var me := level.player.fighter
	var size := float(foe.data.look.get("scale", 1.0)) * (2.4 if foe.data.look.get("form", "") == "hound" else 1.0)
	var gap := 2.2 + 1.4 * size
	var ahead := -me.global_basis.z
	ahead.y = 0.0
	ahead = ahead.normalized()
	foe.global_position = level._ground(me.global_position + ahead * gap) + Vector3.UP * 0.05
	foe.rotation.y = atan2(ahead.cross(Vector3.UP).x, ahead.cross(Vector3.UP).z)
	lamp.global_position = me.global_position + ahead * (gap * 0.3) + ahead.cross(Vector3.UP) * 1.5 + Vector3.UP * 2.2
	cam.yaw = atan2(-ahead.x, -ahead.z)
	cam.pitch = -0.12
	await wait(0.6)


func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func shot(id: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, id])
	print("shot ", id)
