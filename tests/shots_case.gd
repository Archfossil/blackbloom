extends Node
## Screenshots of the backpack screen in a real window: a full pack, item cards (gear on the figure,
## magic, alchemy, treasure, the ground), an item in hand, a friend's pack, the ground, and the HUD after.
##   godot --path . res://tests/shots_case.tscn -- <existing folder>
## Point APPDATA somewhere else first, or it uses the real save. Heavy on the PC: ask first.

var out := ""
var main: Node
var level: NodeLevel


func _ready() -> void:
	out = OS.get_cmdline_user_args()[0]
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await wait(0.5)
	main.take_contract("barrow")
	main.begin_with(HeroKits.companions()[1], 7, false)  # Tamsin leads: the widest pack
	await wait(0.3)
	main.enter_node(1)
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	level = main._level
	for hero in level.squad.members():
		hero.brain.process_mode = Node.PROCESS_MODE_DISABLED
	for i in level.heroes.size():  # everyone close, so their packs can be reached
		level.heroes[i].global_position = level.heroes[0].global_position + Vector3(1.2 * i, 0, 0)
	var a := level.heroes[0]
	var magic: Array[Dictionary] = [Enchants.make("Spatha", "flaming"), Enchants.worn_item("Helm of the Watch"), Alchemy.potion("minor_healing"),
		Alchemy.material("Cold", "Good"), Rituals.scroll("alarm_ward")]
	if "alchemy" in OS.get_cmdline_user_args():  # the newer pieces: herbs, tools, poison, draughts, Affinity-made
		var twice := Enchants.make("Arming Sword", "balanced")
		twice["affinity_made"] = true
		Enchants.lay(twice, "flaming")
		var room := Items.gear("Gambeson")
		room["affinity_made"] = true
		magic = [Alchemy.batch(), Alchemy.herb_tools(), Alchemy.potion("blade_poison"), Alchemy.potion("resistance", "Cold"),
			Alchemy.potion("haste"), Alchemy.potion("greater_healing"), twice, room]
	if "brews" in OS.get_cmdline_user_args():  # batch two: troches, syringes, Potent, oils, tinctures, spoiled and mixed
		var bad := Alchemy.potion("healing", "", 2)
		bad["spoiled"] = true
		var mixed := Alchemy.potion("antidote", "", 3)
		mixed["mix"] = [{"potion": "antidote"}, {"potion": "minor_healing"}]
		mixed["name"] = "Antidote + Minor Healing"
		magic = [Alchemy.potion("healing", "", Alchemy.TROCHE_DOSES, "troche"), Alchemy.potion("minor_healing", "", 3, "syringe"),
			Alchemy.potion("healing", "", 3, "", true), Alchemy.potion("oil_flaming", "", 1), Alchemy.potion("tincture_thorned", "", 1), bad, mixed]
	if "elixirs" in OS.get_cmdline_user_args():  # batch three: a few Elixirs, one Potent
		magic = [Alchemy.potion("elixir_fire", "", 1), Alchemy.potion("elixir_metal", "", 2), Alchemy.potion("elixir_realm", "", 1, "", true),
			Alchemy.potion("elixir_body", "", 1), Alchemy.potion("elixir_umbra", "", 1),
			{"kind": "codex", "name": Enchants.CODEX_NAME, "known": ["flaming", "resistant:Cold", "balanced"], "runes": 9},
			{"kind": "rune_scroll", "name": "Rune Scroll: Guarding", "teaches": "guarding"}, {"kind": "salts", "name": "Alchemical salts", "base": 18}]
	var compare := "compare" in OS.get_cmdline_user_args()
	if compare:  # pieces set against what's worn: a weapon, armour, a shield, worn magic
		magic = [Items.gear("Mace"), Items.gear("Ringmail"), Items.gear("Dagger"), Items.gear("Round Shield"), Enchants.worn_item("Helm of the Watch")]
	for item in magic:
		Run.party[0].case.stow(item)
	for t: Array in [["a bolt of dyed silk", "Luxuries", "Good"], ["a carved skull", "Memento Mori", "High"],
			["a puzzle box", "Enigmas", "Low"], ["a humming brass sphere", "Anomalies", "Good"],
			["an uncut gem", "Stones", "Amazing"], ["a silver goblet", "Heirlooms", "Low"],
			["a jar of black seed", "Flora", "Junk"], ["a bronze icon", "Ornaments", "Good"]]:
		level.stow(Items.treasure(t), a, a.global_position)
	level.drop_pile([Items.treasure(["a rune-scored plate", "Vestiges", "High"]), {"kind": "torch"},
		Items.treasure(["a purse of old square coins", "Coins", "Low"])], a.global_position)
	await wait(1.0)
	await shot("01_hud")
	main.open_case()
	await wait(0.4)
	await shot("02_tamsin_pack")
	var screen: CaseScreen = main._case
	var n := 0
	var spots: Array[String] = ["s:main", "s:body", "s:off"]
	for item in magic:
		for p: Dictionary in screen._case().placed:
			if p.item == item:
				spots.append("c:%d:%d" % [p.at.x, p.at.y])
	for p: Dictionary in screen._case().placed:
		if p.item.kind == "treasure":
			spots.append("c:%d:%d" % [p.at.x, p.at.y])
			break
	spots.append("g:0:0")
	for spot in spots:
		screen._cursor = spot
		await wait(0.7)
		n += 1
		await shot("02_card_%02d_%s" % [n, Items.name_of(screen.item_at(spot)).to_snake_case().validate_filename().left(24)])
	if compare:  # armour in hand, over the body it'd go on
		for p: Dictionary in screen._case().placed:
			if p.item.get("name", "") == "Ringmail":
				screen.lift("c:%d:%d" % [p.at.x, p.at.y])
		screen._cursor = "s:body"
		await wait(0.4)
		await shot("02_held_over_body")
		screen.put_back()
		get_tree().quit()
		return
	screen.lift("s:off")
	screen._cursor = "c:2:2"
	await wait(0.2)
	await shot("03_shield_in_hand_blocked")
	screen.held_turns = 1
	screen._cursor = "g:2:2"
	await wait(0.2)
	await shot("04_shield_over_ground")
	screen.put_back()
	screen.switch(1)
	screen.switch(1)
	await wait(0.2)
	await shot("05_friend_pack")
	screen.switch(1)
	screen._cursor = "t:0"
	await wait(0.2)
	await shot("06_rogue_pack_tubes")
	screen.close()
	await wait(0.6)
	await shot("07_after_close")
	get_tree().quit()


func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func shot(id: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, id])
	print("shot ", id)
