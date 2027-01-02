extends Node
## Screenshots of Harrow's Ford in a real window: the square on arrival, each place from in front,
## the steward's offer, the outfitter, the tavern, a Faction hall, the healer with a dead hero,
## a pack with no lantern yet, and the road out.
##   godot --path . res://tests/shots_town.tscn -- <existing folder> [city]
## With "city": the Silver City instead, each district from in front, their menus and a bout in the Arena.
## With "holdings": Thornwick's moneychanger, wagon yard and wainwright with their menus, and an owned,
## upgraded wagon in town and on the road.
## With "estate": the Estate. With "legacy": the Term menu's way to Your Line, Your Line, a Scion, Mentorship at home,
## retiring, the heir on the hero list and in the creator, an Heirloom, a Family Talent and a Sworn House at the Steward.
## Point APPDATA somewhere else first, or it uses the real save. Heavy on the PC: ask first.

var out := ""
var main: Node


func _ready() -> void:
	out = OS.get_cmdline_user_args()[0]
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await wait(0.5)
	if "city" in OS.get_cmdline_user_args():
		await _city()
		get_tree().quit()
		return
	if "holdings" in OS.get_cmdline_user_args():
		await _holdings()
		get_tree().quit()
		return
	if "crafting" in OS.get_cmdline_user_args():
		await _crafting()
		get_tree().quit()
		return
	if "bench" in OS.get_cmdline_user_args():
		await _bench()
		get_tree().quit()
		return
	if "lab" in OS.get_cmdline_user_args():
		await _lab()
		get_tree().quit()
		return
	if "estate" in OS.get_cmdline_user_args():
		await _estate()
		get_tree().quit()
		return
	if "legacy" in OS.get_cmdline_user_args():
		await _legacy()
		get_tree().quit()
		return
	if "board" in OS.get_cmdline_user_args():
		await _board()
		get_tree().quit()
		return
	if "jobs" in OS.get_cmdline_user_args():
		await _jobs()
		get_tree().quit()
		return
	if "deep" in OS.get_cmdline_user_args():
		await _deep()
		get_tree().quit()
		return
	if "arms" in OS.get_cmdline_user_args():
		await _arms_views()
		get_tree().quit()
		return
	if "grid" in OS.get_cmdline_user_args():
		await _grid()
		get_tree().quit()
		return
	main.take_contract("barrow")
	main.begin_with(HeroKits.companions()[1], 7)
	await ready_level()
	await shot("01_arrival")
	main.open_case()
	await wait(0.4)
	await shot("02_pack_no_lantern")
	main._case.close()
	await wait(0.3)
	var n := 3
	for view: Array in [[Vector3(0, 0, -24), Vector3(0, 0, 10)], [Vector3(0, 0, 22), Vector3(0, 0, -10)]]:
		await look_over(view[0], view[1], -0.35)
		await shot("%02d_street" % n)
		n += 1
	for place: String in ["Inn", "Terms", "Train", "Board", "Outfitter", "Wagons", "Healer", "Market", "Moneychanger", "Hearthroot", "Saltway", "Tavern", "Den", "Estate", "Wagon"]:
		await stand_at(place)
		await shot("%02d_at_%s" % [n, place.to_lower()])
		n += 1
	main._steward()
	await wait(0.3)
	await shot("%02d_steward" % n)
	n += 1
	main.resume()
	main._haggle(0)
	await wait(0.3)
	await shot("%02d_haggled" % n)
	n += 1
	main.resume()
	main._take_job()
	main.resume()
	main._buy("lantern")
	main.resume()
	main._buy("oil")
	await wait(0.3)
	await shot("%02d_outfitter" % n)
	n += 1
	main.resume()
	Run.coins += 5
	main._tavern()
	await wait(0.2)
	main._pause_menu.buttons[0][1].call()
	await wait(0.3)
	await shot("%02d_tavern" % n)
	n += 1
	main.resume()
	Run.wagon.append(Items.treasure(["a seed pouch", "Flora", "Good"]))
	Run.wagon.append(Items.treasure(["a saint's finger", "Vestiges", "Good"]))
	main._trade("hearthroot_granges")
	await wait(0.3)
	await shot("%02d_hall" % n)
	n += 1
	main.resume()
	Run.party[2].alive = false
	Run.party[2].deaths = 2
	Run.party[3].alive = false
	Run.party[3].lost = true
	main._healer()
	await wait(0.3)
	await shot("%02d_healer" % n)
	n += 1
	main.resume()
	main._leave_town()
	await wait(0.3)
	await shot("%02d_set_out" % n)
	get_tree().quit()


func _city() -> void:
	main.take_contract("workings")
	main.begin_with(HeroKits.companions()[1], 7)
	await ready_level()
	await shot("01_arrival")
	var level: TownLevel = main._level
	var n := 2
	for view: Array in [[Vector3(0, 0, -36), Vector3(0, 0, 10)], [Vector3(24, 0, -29), Vector3(24, 0, 14)], [Vector3(-12, 0, 12), Vector3(20, 0, 31)],
			[Vector3(-6, 0, 30), Vector3(-30, 0, 40)]]:
		await look_over(view[0], view[1], -0.35)
		await shot("%02d_view" % n)
		n += 1
	var places: Array[String] = ["Inn", "Train", "Wagons", "Board", "Outfitter", "Healer", "Library", "Noble", "Market", "Moneychanger", "Arena", "Tavern", "Den", "Undercity", "Estate", "Wagon"]
	for b: String in Run.buyers:
		places.append(level.hall_spot(b))
	for place: String in places:
		await stand_at(place)
		await shot("%02d_at_%s" % [n, place.to_lower()])
		n += 1
	for menu: String in ["_library", "_noble", "_arena", "_undercity"]:
		main.call(menu)
		await wait(0.3)
		await shot("%02d_menu%s" % [n, menu])
		n += 1
		main.resume()
	main._pick_life(0)
	await wait(0.3)
	await shot("%02d_city_lifestyles" % n)
	n += 1
	main.resume()
	# A bout: the camera on the ring.
	for hero in level.squad.members():
		hero.brain.process_mode = Node.PROCESS_MODE_INHERIT
	level.start_bout(level.heroes[1])
	var ring: Transform3D = level.tiles[0].node.spot("Ring")
	var lead: Fighter = level.player.fighter
	lead.global_position = ring.origin + Vector3(0, 0, -12.5) + Vector3.UP * 0.05
	level.player.camera.yaw = PI
	for k in 4:
		await wait(1.2)
		await shot("%02d_bout_%d" % [n, k])
		n += 1


## Thornwick's Terms with Alchemy and Crafting: a companion brewing on their own, the stills, enchanting and
## moving by hand, Affinity-made at the bench, and the wagon's Herbalist post.
func _crafting() -> void:
	main.take_contract("fernhollow")
	main.begin_with(HeroKits.companions()[1], 7)
	await ready_level()
	Run.coins = 2000
	var who := 3
	var sheet: CharacterSheet = main._sheet_of(who)
	if sheet.skill_tier(Alchemy.SKILL) < 1:
		sheet.advances.append(Alchemy.SKILL)
	sheet.advances.append(Lifestyles.CRAFT_SKILL)
	main._set_sheet(who, sheet)
	var pack: Backpack = Run.party[who].case
	for item: Dictionary in [Alchemy.kit(), Alchemy.material("Air", "Good"), Alchemy.batch(), Alchemy.material("Fire", "High"),
			Alchemy.material("Metal", "Good"), Items.gear("Spatha"), Enchants.make("Javelin", "returning")]:
		pack.stow(item)
	var n := 1
	main._terms()
	await wait(0.3)
	await shot("%02d_terms_companion_brews" % n)
	n += 1
	var names: Array[String] = ["life", "brew", "craft", "hand_enchant", "hand_move"]
	var steps: Array[Callable] = [main._pick_life.bind(who), main._pick_brew.bind(who), main._pick_craft.bind(who), main._pick_hand_enchant.bind(who), main._pick_hand_move.bind(who)]
	for k in steps.size():
		main.resume()
		steps[k].call()
		await wait(0.3)
		await shot("%02d_%s" % [n, names[k]])
		n += 1
	main.resume()
	if Run.journey == null:
		return  # the wagon's posts come with a road
	Run.journey.kit["upgrades"] = ["herb_table"]
	Run.journey.crew = Caravan.CREW + 1
	Run.journey.posts["herbalist"] = who
	main.show_caravan()
	await wait(0.3)
	await shot("%02d_wagon_herbalist" % n)


## The Alchemist's Lab: the building, its cauldron, the Lab's brew list and its forms.
func _lab() -> void:
	main.take_contract("fernhollow")
	main.begin_with(HeroKits.companions()[1], 7)
	await ready_level()
	Run.add_influence(0, Estate.GRANT_INFLUENCE, "Thornwick")
	Run.add_holdings(Estate.FOUND_HOLDINGS + 3, "shots")
	main._found_estate()
	await wait(0.2)
	await ready_level()
	main.resume()
	Run.estate.tier = 1
	Run.estate.retainers = 10
	for id: String in ["alchemy_lab", "herb_garden", "enchanting_table"]:
		Run.estate.buildings.append({"id": id, "upgrades": 0})
	Run.estate["batches"] = 3
	Run.estate["base"] = 14
	var who := 3
	var sheet: CharacterSheet = main._sheet_of(who)
	if sheet.skill_tier(Alchemy.SKILL) < 1:
		sheet.advances.append(Alchemy.SKILL)
	main._set_sheet(who, sheet)
	var bad := Alchemy.potion("healing", "", 2)
	bad["spoiled"] = true
	for item: Dictionary in [Alchemy.kit(), bad, Alchemy.potion("antidote", "", 2), Alchemy.material("Fire", "Good")]:
		Run.party[who].case.stow(item)
	main.enter_estate()
	await ready_level()
	var n := 1
	for far: float in [5.0, -9.0]:
		await face_mark("estate_lab", far)
		await shot("%02d_lab_%d" % [n, int(far)])
		n += 1
	main._lab()
	await wait(0.3)
	await shot("%02d_cauldron" % n)
	n += 1
	main.resume()
	main._pick_brew(who)
	await wait(0.3)
	await shot("%02d_lab_brews" % n)
	n += 1
	main.resume()
	main._pick_form(who, {"id": "alchemy", "potion": "healing"})
	await wait(0.3)
	await shot("%02d_lab_forms" % n)
	n += 1
	main.resume()
	Run.party[who].case.stow({"kind": "codex", "name": Enchants.CODEX_NAME, "known": ["guarding"], "runes": 4})
	Run.party[who].case.stow(Enchants.make("Spatha", "flaming"))
	await face_mark("estate_table", 4.0)
	await shot("%02d_table" % n)
	n += 1
	main._enchanting_table()
	await wait(0.3)
	await shot("%02d_table_menu" % n)


## The cauldron played by hand, a step at a time: driven here rather than by a player.
func _bench() -> void:
	main.take_contract("fernhollow")
	main.begin_with(HeroKits.companions()[1], 7)
	await ready_level()
	get_tree().paused = true
	var stuff := Alchemy.material("Fire", "Good")
	var st := CraftStation.create(null, "Paxiu at the cauldron: Healing Draught", stuff, ItemModel._affinity_colour("Fire"), 1)
	st.set_process(false)
	main._ui.add_child(st)
	var n := [1]
	var snap := func(on: CraftStation, what: String) -> void:
		on.queue_redraw()
		await wait(0.2)
		await shot("%02d_bench_%s" % [n[0], what])
		n[0] += 1
	await snap.call(st, "put_in")
	st.feed(Vector2.ZERO, true, true, 0.05)
	st.feed(Vector2.ZERO, false, false, 0.15)
	await snap.call(st, "falling")
	for k in 10:
		st.feed(Vector2.ZERO, false, false, 0.1)
	var k := 0
	while st.ground < st.target * 0.45:
		st.feed(Vector2(0.2, 1) if k % 2 == 0 else Vector2(-0.2, -0.15), false, false, 0.05)
		k += 1
	st.feed(Vector2(0.3, 0.75), false, false, 0.05)
	await snap.call(st, "grinding")
	while st.ground < st.target:
		st.feed(Vector2(0, 1) if k % 2 == 0 else Vector2(0, -0.15), false, false, 0.05)
		k += 1
	st.feed(Vector2(-0.5, 0.2), false, false, 0.2)
	await snap.call(st, "at_the_line")
	st.feed(Vector2.ZERO, false, true, 0.016)
	for j in 60:
		st.feed(Vector2.ZERO, st.heat < CraftStation.HEAT_AT, false, 1.0 / 30.0)
	await snap.call(st, "heat")
	while st.current() == "heat":
		st.feed(Vector2.ZERO, st.heat < CraftStation.HEAT_AT, false, 1.0 / 30.0)
	var a := 0.0
	for j in 150:
		a += TAU * CraftStation.STIR_TURN / 60.0
		st.feed(Vector2.from_angle(a), false, false, 1.0 / 60.0)
	await snap.call(st, "stir")
	while st.current() == "stir":
		a += TAU * CraftStation.STIR_TURN / 60.0
		st.feed(Vector2.from_angle(a), false, false, 1.0 / 60.0)
	st.feed(Vector2.ZERO, false, true, 0.05)
	st.feed(Vector2.ZERO, false, false, 0.4)
	await snap.call(st, "decant")
	st.queue_free()
	var hot := CraftStation.create(null, "Too hot", stuff, ItemModel._affinity_colour("Fire"), 0, "", ["heat"] as Array[String])
	hot.set_process(false)
	main._ui.add_child(hot)
	for j in 75:
		hot.feed(Vector2.ZERO, true, false, 1.0 / 30.0)
	await snap.call(hot, "too_hot")


func _holdings() -> void:
	main.take_contract("fernhollow")
	main.begin_with(HeroKits.companions()[1], 7)
	await ready_level()
	Run.coins = 2000
	Run.add_holdings(6, "shots")
	var n := 1
	for view: Array in [[Vector3(0, 0, -28), Vector3(0, 0, 10)], [Vector3(0, 0, 26), Vector3(0, 0, -10)]]:
		await look_over(view[0], view[1], -0.35)
		await shot("%02d_street" % n)
		n += 1
	for place: String in ["Board", "Train", "Moneychanger", "Wagons", "Wainwright"]:
		await stand_at(place)
		await shot("%02d_mark_%s" % [n, place.to_lower()])
		n += 1
	main._moneychanger()
	await wait(0.3)
	await shot("%02d_moneychanger" % n)
	n += 1
	main.resume()
	main._wagon_yard()
	await wait(0.3)
	await shot("%02d_wagon_yard" % n)
	n += 1
	main.resume()
	main._buy_wagon()
	await wait(0.3)
	main.resume()
	await wait(0.2)
	Run.own_wagon.upgrades = ["lamps", "plating", "crows_nest"]
	main._wainwright()
	await wait(0.3)
	await shot("%02d_wainwright" % n)
	n += 1
	main.resume()
	main._wainwright("", "Armor")
	await wait(0.3)
	await shot("%02d_wainwright_armor" % n)
	n += 1
	main.resume()
	# Every fitting at once (more than the Frame allows), to see them all: the town, then the road.
	var all := ["lamps", "plating", "crows_nest", "trunk", "ram", "ballistae", "sail", "double_hitch", "pennant"]
	Run.own_wagon.upgrades = all.duplicate()
	Run.own_wagon.nest = 1
	main.enter_town()
	await ready_level()
	await stand_at("Wagon")
	await shot("%02d_town_wagon" % n)
	n += 1
	main.take_contract("fernhollow")
	main.begin_with(HeroKits.companions()[1], 7, false)
	await wait(0.3)
	Run.journey.kit = {"damage": 0, "upgrades": all.duplicate(), "nest": 1}
	Run.journey.own = true
	main._enter_road("camp")
	await ready_level()
	var level: JourneyLevel = main._level
	await side_on(level.wagon.global_transform)
	await shot("%02d_road_wagon" % n)


## Thornwick's mark for land, the grant, then a Manor with a building on every plot: the lane, the house,
## the Steward, the Vault, a Term at home and its Estate Management.
func _estate() -> void:
	main.take_contract("fernhollow")
	main.begin_with(HeroKits.companions()[1], 7)
	await ready_level()
	var n := 1
	await stand_at("Wagon", Vector3(-3.0, 0, 1.5))
	await shot("%02d_town_mark" % n)
	n += 1
	Run.add_influence(0, Estate.GRANT_INFLUENCE, "Thornwick")
	Run.add_holdings(Estate.FOUND_HOLDINGS + 3, "shots")
	main._estate_gate()
	await wait(0.3)
	await shot("%02d_grant" % n)
	n += 1
	main.resume()
	main._found_estate()
	await wait(0.2)
	await ready_level()
	await shot("%02d_homestead" % n)
	n += 1
	main.resume()
	Run.estate.tier = 1
	Run.estate.retainers = 10
	for id: String in ["granary", "vault", "herb_garden", "watchtower"]:
		Run.estate.buildings.append({"id": id, "upgrades": 0})
	var f := Run.crew.recruit("sellsword")
	Run.crew.assign(f, "Steward")
	Run.estate.treasury = 45
	main.enter_estate()
	await ready_level()
	await shot("%02d_manor_arrival" % n)
	n += 1
	for mark: String in ["estate_granary", "estate_herbs", "estate_terms"]:  # the buildings' doors, and the house's
		await face_mark(mark, 4.0)
		await shot("%02d_at_%s" % [n, mark.trim_prefix("estate_")])
		n += 1
	main._estate_hall()
	await wait(0.3)
	await shot("%02d_steward" % n)
	n += 1
	main.resume()
	main._terms()
	await wait(0.3)
	await shot("%02d_term_at_home" % n)
	n += 1
	main.resume()
	main._pick_life(0)
	await wait(0.3)
	await shot("%02d_estate_management" % n)
	n += 1
	main.resume()
	# Batch b: what's waiting at the Steward, a project under way, and a rival's champion in the lane.
	Run.estate.matters = [{"kind": "tax", "amount": 100}, {"kind": "refugees", "count": 3}]
	Run.estate.rival = true
	Run.estate.haunted = "granary"
	Run.start_project("walls")
	Run.estate.projects[0].filled = 4
	main._estate_hall()
	await wait(0.3)
	await shot("%02d_steward_matters" % n)
	n += 1
	main.resume()
	main._rival_duel()
	for k in 3:
		await wait(1.2)
		await shot("%02d_duel_%d" % [n, k])
		n += 1


## The Estate on its grid, with magic items: a Manor with works on its features, a stake, a lot bought and
## walls part-way round; the land from its corners; the blueprint table (a building, moving one, buying land);
## the haunted building's door and the delve under it; a Raid on the land with a Flaming sword and a Cloak
## of Shadows; then the backpack and the enchanter's bench.
func _grid() -> void:
	main.take_contract("fernhollow")
	main.begin_with(HeroKits.companions()[1], 7)
	await ready_level()
	var n := 1
	Run.add_influence(0, Estate.GRANT_INFLUENCE + 2, "Thornwick")
	Run.add_holdings(Estate.FOUND_HOLDINGS + 6, "shots")
	Run.found_estate(10)
	var e := Run.estate
	e.tier = 1
	Run.crew.assign(Run.crew.recruit("sellsword"), "Steward")
	for id: String in ["granary", "vault", "herb_garden", "watchtower", "training_yard"]:
		e.buildings.append({"id": id, "upgrades": 0})
	Run.estate_land()
	EstateLand.wall_round(e)
	Run.coins = 2000
	var lots := EstateLand.lots(e.land)
	if not lots.is_empty():
		Run.buy_lot(lots[0])
	for f: Dictionary in e.land.features:
		for w: String in EstateLand.W_ORDER:
			if String(EstateLand.WORKS[w].on) == String(f.kind) and EstateLand.cant_work(e, w, EstateLand.cell(f.cells[0])).is_empty():
				e.works.append({"id": w, "at": f.cells[0], "ready": 0})
				break
	for c in EstateLand.owned(e.land):
		if EstateLand.plan(e, "barracks", c, 0).is_empty():
			break
	if EstateLand.ruins(e).is_empty():
		for c in EstateLand.owned(e.land):
			if not c in EstateLand.used(e) and EstateLand.feature_at(e.land, c).is_empty() and EstateLand.cant_place(e, "barracks", c, 0) != "":
				e.land.features.append({"kind": "ruin", "cells": [EstateLand.key(c)], "left": 0})
				break
	e.haunted = "granary"
	e.retainers = 12
	# Magic: a Flaming blade in the leader's hand and a Cloak of Shadows on their shoulders.
	var pack: Backpack = Run.party[0].case
	var blade: Dictionary = pack.worn.get("main", {})
	if not blade.is_empty():
		blade["enchant"] = "flaming"
	pack.wear(Enchants.worn_item("Cloak of Shadows"), "shoulders")
	pack.stow(Enchants.make("Chain Shirt", "warded"))
	main.enter_estate()
	await ready_level()
	await shot("%02d_land_arrival" % n)
	n += 1
	var level: EstateLevel = main._level
	var owned := EstateLand.owned(e.land)
	var low := Vector2i(1000, 1000)
	var high := Vector2i(-1000, -1000)
	for c in owned:
		low = Vector2i(mini(low.x, c.x), mini(low.y, c.y))
		high = Vector2i(maxi(high.x, c.x), maxi(high.y, c.y))
	var middle := (level.square(low) + level.square(high)) / 2.0
	for corner: Vector2i in [low, Vector2i(high.x, low.y), high, Vector2i(low.x, high.y)]:
		if not corner in owned:
			continue
		await look_over(level.square(corner), middle)
		await shot("%02d_land_from_%d_%d" % [n, corner.x, corner.y])
		n += 1
	level.player.camera.pitch = -0.2
	# The blueprint table.
	main._blueprint()
	await wait(0.4)
	await shot("%02d_blueprint" % n)
	n += 1
	var table: BlueprintScreen = main._table
	table.pen = "bank"
	table.cursor = owned[owned.size() / 2]
	await wait(0.3)
	await shot("%02d_blueprint_placing" % n)
	n += 1
	table.pen = BlueprintScreen.MOVE
	table.cursor = EstateLand.cell(e.buildings[0].at)
	table.press()
	table.cursor += Vector2i(1, 1)
	await wait(0.3)
	await shot("%02d_blueprint_moving" % n)
	n += 1
	table.cycle(-1)
	table.pen = BlueprintScreen.LAND
	if not EstateLand.lots(e.land).is_empty():
		table.cursor = EstateLand.lots(e.land)[0]
	await wait(0.3)
	await shot("%02d_blueprint_land" % n)
	n += 1
	table.closed.emit()
	await wait(0.5)
	main.resume()
	await ready_level()
	level = main._level
	for what: String in ["estate_haunt", "estate_ruin"]:
		if level.marks.has(what):
			var mark: Node3D = level.marks[what]
			var out_front := mark.global_transform.basis.z.normalized() * 5.0  # a door's mark stands out from its door
			await look_over(mark.global_position + out_front, mark.global_position, -0.25)
			await shot("%02d_mark_%s" % [n, what.trim_prefix("estate_")])
			n += 1
	# A Raid on the land.
	e["raid"] = {"side": EstateLand.open_side(e), "count": Estate.RAID_BAND + 1, "month": int(e.month)}
	main.enter_estate()
	await ready_level()
	level = main._level
	for hero in level.squad.members():
		hero.brain.process_mode = Node.PROCESS_MODE_INHERIT
	await wait(1.5)
	for k in 4:
		if level.raiders_here and not level.raiders_here.active_members().is_empty():
			var foe: Fighter = level.raiders_here.active_members()[0]
			var hero: Fighter = level.player.fighter
			var to := foe.global_position - hero.global_position
			level.player.camera.yaw = atan2(-to.x, -to.z)
		await wait(1.6)
		await shot("%02d_raid_%d" % [n, k])
		n += 1
	for raider in level.raiders_here.members if level.raiders_here else []:
		raider.take_pure(raider.max_hp * 10.0)
	await wait(1.5)
	main.resume()
	await wait(0.5)
	# Down under the haunted granary.
	main._estate_delve("estate_haunt")
	await ready_level()
	await shot("%02d_delve_under" % n)
	n += 1
	main._level.finished.emit(true)
	await wait(0.5)
	await ready_level()
	main.resume()
	# The backpack, and the enchanter.
	main.open_case()
	await wait(0.5)
	await shot("%02d_pack_magic" % n)
	n += 1
	main._case.close()
	await wait(0.3)
	main._enchanter()
	await wait(0.3)
	await shot("%02d_enchanter" % n)
	n += 1
	main._enchant_piece(0, pack.items().filter(func(i: Dictionary) -> bool: return i.kind == "gear" and not Enchants.of(i) and not i.has("worn"))[0] if pack.items().any(func(i: Dictionary) -> bool: return i.kind == "gear" and not Enchants.of(i) and not i.has("worn")) else blade)
	await wait(0.3)
	await shot("%02d_enchant_piece" % n)
	n += 1
	main.resume()


## The lead standing at a spot, looking down over another.
func look_over(from: Vector3, at: Vector3, pitch := -0.55) -> void:
	var level: NodeLevel = main._level
	var hero: Fighter = level.player.fighter
	hero.global_position = from + Vector3.UP * 0.05
	var to := at - from
	level.player.camera.yaw = atan2(-to.x, -to.z)
	level.player.camera.pitch = pitch
	await wait(1.0)


func _legacy() -> void:
	var plain: CharacterSheet = HeroKits.companions().filter(func(s: CharacterSheet) -> bool: return s.heritage != "Amber Elf")[0]
	var hero := CharacterSheet.from_dict(plain.to_dict())
	hero.name = "Wren Holt"
	hero.id = ""
	Roster.add(hero)
	main.take_contract("fernhollow")
	main.begin_with(hero, 7)
	await ready_level()
	var n := 1
	main._terms()
	await wait(0.3)
	await shot("%02d_term_menu" % n)
	n += 1
	main.resume()
	Run.earn_lp(0, 20, "the shots")
	var f: Dictionary = Run.crew.recruit("hedge_druid")
	main._follower(f)
	await wait(0.3)
	await shot("%02d_follower_scion" % n)
	n += 1
	main.resume()
	f.scion_of = hero.id
	Run.crew.followers.append({"name": "Aldo Holt", "template": "wanderer", "archetype": 0, "level": 4, "loyalty": 10, "post": "", "retired": true, "hero": "old", "job": "Fighter"})
	main._your_line()
	await wait(0.3)
	await shot("%02d_your_line" % n)
	n += 1
	main.resume()
	main._followers_menu()
	await wait(0.3)
	await shot("%02d_followers" % n)
	n += 1
	main.resume()
	# Batch b: an Heirloom, a Family Talent, and the Line's menu with both.
	main._make_heirloom("Holt")
	await wait(0.3)
	await shot("%02d_make_heirloom" % n)
	n += 1
	main.resume()
	Run.make_heirloom(0, (Run.party[0].case as Backpack).worn.get("main", {}))
	main._family_talent("Holt")
	await wait(0.3)
	await shot("%02d_family_talent" % n)
	n += 1
	main.resume()
	Run.bloodlines.Holt.talents = [Talents.DATA.keys()[0]]
	Run.spend_lp("Holt", Legacy.FAMILY_LP)
	main._your_line()
	await wait(0.3)
	await shot("%02d_your_line_b" % n)
	n += 1
	main.resume()
	Run.add_influence(0, Estate.GRANT_INFLUENCE, "Thornwick")
	Run.add_holdings(Estate.FOUND_HOLDINGS, "shots")
	main._found_estate()
	await wait(0.2)
	await ready_level()
	Run.estate.tier = Legacy.SWORN_TIER
	Run.estate.retainers = 10
	Run.estate.buildings.append({"id": "library", "upgrades": 0})
	Run.add_influence(0, Legacy.SWORN_INFLUENCE, "Thornwick")
	main._estate_hall()
	await wait(0.3)
	await shot("%02d_steward_sworn" % n)
	n += 1
	main.resume()
	Run.party[0].exp = CharacterSheet.exp_for(1) + 250
	main.resume()
	main._pick_life(0)
	await wait(0.3)
	await shot("%02d_mentorship" % n)
	n += 1
	main.resume()
	main._confirm_retire(0)
	await wait(0.3)
	await shot("%02d_retire" % n)
	n += 1
	main.resume()
	Run.party[0].data.sheet.retiring = true
	Run.party[0].data.sheet.influence = {"Thornwick": 6}
	main._end("The road goes on", ["You end the run."] as Array[String])
	await wait(0.4)
	await shot("%02d_run_end" % n)
	n += 1
	main.choose_hero()
	await wait(0.4)
	await shot("%02d_hero_list" % n)
	n += 1
	main._raise_heir(Legacy.heirs()[0])
	await wait(0.6)
	await shot("%02d_heir_creator" % n)


## The contract board in each town, its offers, a client's opening term, and the title's way in.
func _board() -> void:
	main.show_title()
	await wait(0.4)
	await shot("01_title")
	main._board_towns()
	await wait(0.3)
	await shot("02_board_towns")
	main.resume()
	var n := 3
	for key: String in ["barrow", "fernhollow", "workings"]:
		main.take_contract(key, true)
		main.begin_with(HeroKits.companions()[1], 7)
		await ready_level()
		main.resume()
		await stand_at("Board")
		await shot("%02d_%s_board" % [n, key])
		n += 1
		main._board()
		await wait(0.3)
		await shot("%02d_%s_offers" % [n, key])
		n += 1
		main.resume()
		if key == "barrow":
			main._take_board(2)
			await wait(0.3)
			await shot("%02d_client" % n)
			n += 1
			main.resume()
		main.show_title()
		await wait(0.3)


## Hunt, Retrieve and Survey: the board, the chart's marked place, the quarry and its trophy, the lost
## one cut loose, and a survey mark before and after.
func _jobs() -> void:
	main.take_contract("fernhollow", true)
	main.begin_with(HeroKits.companions()[1], 9)
	await ready_level()
	await shot("01_board")
	main.resume()
	await _job_run("hunt", "fernhollow", "lair", 2)
	await _job_run("retrieve", "barrow", "hold", 10)
	await _job_run("survey", "workings", "depth", 20)


func _job_run(kind: String, town: String, mark: String, n: int) -> void:
	main.show_title()
	await wait(0.2)
	main.take_contract(town)
	main.begin_with(HeroKits.companions()[1], 11 + n)
	await ready_level()
	var rng := RandomNumberGenerator.new()
	for s in 40:
		rng.seed = s
		var job := Board.job(town, 6, rng, kind)
		if kind != "retrieve" or job.has("captive"):
			Run.boards[Run.contract] = [job]
			break
	Run.take_board(0)
	var agreed: Array[String] = ["supplies"]
	Run.take_job(agreed)
	var target: Dictionary = Run.map.nodes.filter(func(x: Dictionary) -> bool: return x.get("job", "") == mark)[0]
	main.show_map()
	await wait(0.4)
	for child in main._ui.get_children():
		if child is MapScreen:
			child._selected = int(target.id)
			child.queue_redraw()
	await wait(0.3)
	await shot("%02d_%s_chart" % [n, kind])
	main.enter_node(int(target.id))
	await ready_level()
	var level: NodeLevel = main._level
	for pack in level.packs:
		for foe in pack.members:
			foe.pacified = true
	var thing: Node3D = null
	for p in level._props:
		if p is JobPrize or p is Captive or p is SurveyMark:
			thing = p
			if p is Captive:
				break
	if kind == "hunt":
		for pack in level.packs:
			for foe in pack.members:
				if foe.has_meta("quarry"):
					await face(foe.global_position, 5.0)
					await shot("%02d_quarry" % (n + 1))
					level.quarry_fell(foe)
					foe.retire()
		thing = level._trophy
	if thing:
		await face(thing.global_position, 3.5)
		await shot("%02d_%s_thing" % [n + 2, kind])
		(thing as Interactable).use(level.player.fighter)
		await wait(1.5)
		await shot("%02d_%s_done" % [n + 3, kind])


## Batch c: a board with a job beyond a new party, then a d10 or d12 job in each region: its chart, the
## stair held, the stair's place, and a place above and below it to compare their air.
func _deep() -> void:
	main.take_contract("barrow", true)
	main.begin_with(HeroKits.companions()[1], 9)
	await ready_level()
	main.resume()
	main._board()
	await wait(0.4)
	await shot("01_board_beyond")
	main.resume()
	var n := 2
	for row: Array in [["barrow", 12], ["fernhollow", 10], ["workings", 10]]:
		main.show_title()
		await wait(0.2)
		main.take_contract(row[0])
		main.begin_with(HeroKits.companions()[1], 21 + n)
		await ready_level()
		var rng := RandomNumberGenerator.new()
		rng.seed = n
		Run.boards[Run.contract] = [Board.job(row[0], row[1], rng, "banish")]
		Run.take_board(0)
		var agreed: Array[String] = ["supplies"]
		Run.take_job(agreed)
		var gate: Dictionary = Run.map.nodes.filter(func(x: Dictionary) -> bool: return x.kind == "gate")[0]
		var below: Dictionary = Run.map.nodes.filter(func(x: Dictionary) -> bool: return x.lower and not x.kind in ["heart", "camp"])[0]
		var above: Dictionary = Run.map.nodes.filter(func(x: Dictionary) -> bool: return not x.lower and int(x.layer) >= 1 and not x.kind in ["gate", "camp"])[0]
		main.show_map()
		await wait(0.4)
		_chart_select(int(gate.id))
		await wait(0.3)
		await shot("%02d_%s_d%d_chart" % [n, row[0], row[1]])
		Run.current_id = int(gate.id)
		main.show_map()
		await wait(0.4)
		_chart_select(int(below.id) if int(below.id) in gate.links else int(gate.links.filter(func(id: int) -> bool: return Run.map.nodes[id].lower)[0]))
		await wait(0.3)
		await shot("%02d_%s_stair_held" % [n + 1, row[0]])
		for pair: Array in [[gate, "stair"], [above, "above"], [below, "below"]]:
			main.show_map()
			await wait(0.3)
			main.enter_node(int(pair[0].id))
			await ready_level()
			for pack in main._level.packs:
				for foe in pack.members:
					foe.pacified = true
			await wait(0.6)
			await shot("%02d_%s_%s" % [n + 2, row[0], pair[1]])
			n += 1
		n += 3


func _chart_select(id: int) -> void:
	for child in main._ui.get_children():
		if child is MapScreen:
			child._selected = id
			child.queue_redraw()


## The lead a few metres from a spot, facing it, coming from the way in.
func face(at: Vector3, away: float) -> void:
	var level: NodeLevel = main._level
	var hero: Fighter = level.player.fighter
	var back := (level.entrance_point() - at)
	back.y = 0
	hero.global_position = level._ground(at + back.normalized() * away) + Vector3.UP * 0.05
	var to := at - hero.global_position
	level.player.camera.yaw = atan2(-to.x, -to.z)
	await wait(1.0)


## The lead 6 m off a wagon's side, facing it.
func side_on(at: Transform3D) -> void:
	var hero: Fighter = main._level.player.fighter
	hero.global_position = at.origin + at.basis.x.normalized() * 6.0 + Vector3.UP * 0.05
	var to := at.origin - hero.global_position
	main._level.player.camera.yaw = atan2(-to.x, -to.z)
	await wait(1.0)


## The lead a few steps in front of a place, facing it.
func stand_at(place: String, shift := Vector3.ZERO) -> void:
	var level: TownLevel = main._level
	var spot: Transform3D = level.tiles[0].node.spot(place) * Transform3D(Basis.IDENTITY, shift)
	var hero: Fighter = level.player.fighter
	var back := -spot.basis.z.normalized()  # the spots face the door
	if place == "Wagon":
		back = Vector3(0, 0, 1)
	hero.global_position = spot.origin + back * 4.5 + Vector3.UP * 0.05
	var to := spot.origin - hero.global_position
	level.player.camera.yaw = atan2(-to.x, -to.z)
	await wait(1.0)


## Stand back from a mark on the Estate (a building's door), looking at it and the building behind.
func face_mark(what: String, far: float) -> void:
	var level: EstateLevel = main._level
	var mark: Node3D = level.marks[what]
	var hero: Fighter = level.player.fighter
	var out := mark.global_transform.basis.z.normalized()  # the door side
	var side := mark.global_transform.basis.x.normalized()
	hero.global_position = mark.global_position + out * 1.5 + side * far + Vector3.UP * 0.05  # along the dooryard, clear of the hedge
	var to := mark.global_position - hero.global_position
	level.player.camera.yaw = atan2(-to.x, -to.z)
	await wait(1.0)


func ready_level() -> void:
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	for hero in main._level.squad.members():
		hero.brain.process_mode = Node.PROCESS_MODE_DISABLED
	await wait(1.2)


## The outfitter's pieces, each set against what the hero wears.
func _arms_views() -> void:
	main.take_contract("barrow")
	main.begin_with(HeroKits.companions()[1], 7)
	await ready_level()
	main._arms(0, "")
	await wait(0.4)
	var menu: MenuScreen = main._pause_menu
	var n := 1
	for want: String in ["Armour", "swing", "Nothing is worn"]:
		for i in menu.buttons.size():
			if menu.buttons[i].size() > 2 and String(menu.buttons[i][2]).contains(want):
				menu.show_focus(i)
				await wait(0.3)
				await shot("arms_%d_%s" % [n, want.to_snake_case()])
				n += 1
				break


func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func shot(id: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, id])
	print("shot ", id)
