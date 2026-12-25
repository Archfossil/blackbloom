extends Node
## Screenshots of heroes on horseback on the road (Mounts): standing, side-on and from behind, galloping,
## and a Warhorse beside a Riding Horse.
##   godot --path . res://tests/shots_horse.tscn -- <existing folder>
## Point APPDATA somewhere else first, or it uses the real save. Heavy on the PC: ask first.

var out := ""
var main: Node
var level: NodeLevel
var cam: CameraRig


func _ready() -> void:
	out = OS.get_cmdline_user_args()[0]
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await wait(0.5)
	main.take_contract("fernhollow")
	main.begin_with(HeroKits.companions()[0], 21, false)
	await wait(0.3)
	main.resume()
	Run.party[0].data.sheet["mount"] = {"kind": "horse", "name": "Moss"}
	Run.party[1].data.sheet["mount"] = {"kind": "warhorse", "name": "Flint"}
	Run.journey.time = Journey.Hour.DAY
	main._enter_road("camp")
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	level = main._level
	cam = level.player.camera
	for hero in level.heroes:
		hero.brain.process_mode = Node.PROCESS_MODE_DISABLED
	var rider := level.heroes[0]
	var knight := level.heroes[1]
	knight.global_position = rider.global_position + rider.global_basis.x * 2.4
	await wait(1.0)
	cam.yaw = rider.rotation.y + PI * 0.5
	cam.pitch = -0.15
	await wait(0.8)
	await shot("horse_side")
	cam.yaw = rider.rotation.y + PI * 0.8
	await wait(0.8)
	await shot("horse_three_quarter")
	cam.yaw = rider.rotation.y
	await wait(0.8)
	await shot("horse_behind")
	for i in 40:
		rider.intent.move = -rider.global_basis.z
		rider.intent.sprint = true
		await get_tree().physics_frame
	cam.yaw = rider.rotation.y + PI * 0.5
	await shot("horse_gallop")
	Mounts.dismount(rider)
	await wait(1.0)
	await shot("horse_dismounted")
	main.get_tree().quit()


func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func shot(id: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, id])
	print("shot ", id)
