extends Node
## Headless checks for every system in the slice.
##   godot --headless --fixed-fps 60 --path . res://tests/test_suite.tscn
## Exit code is the number of failures.

## Independent parts, so tools/test.sh can run them side by side. No argument runs them all.
const PARTS := {
	"rules": ["_test_map", "_test_stitcher", "_test_lexicon", "_test_tension", "_test_parley_rules", "_test_sheets", "_test_folded_skills", "_test_monsters", "_test_omen"],
	"combat": ["_test_combat", "_test_flanks", "_test_ranged", "_test_feel", "_test_grit", "_test_rolled_damage"],
	"friends": ["_test_friendly_fire"],
	"levels": ["_test_levels", "_test_stealth", "_test_escape", "_test_graphics"],
	"orders": ["_test_one_hero", "_test_hold_and_regroup"],
	"marches": ["_test_forward"],
	"retreats": ["_test_retreat_orders"],
	"places": ["_test_traps", "_test_retreat", "_test_parley_in_level"],
	"shrines": ["_test_shrines", "_test_boons"],
	"screens": ["_test_screens"],
	"how_it_works": ["_test_how_it_works"],
	"creator": ["_test_creator"],
	"fallen": ["_test_last_stand", "_test_conditions", "_test_carrying", "_test_last_crawl"],
	"ends": ["_test_who_gets_out", "_test_no_mercy", "_test_lost"],
	"features": ["_test_class_features", "_test_features_in_play"],
	"dangers": ["_test_dread", "_test_light", "_test_torch_hand", "_test_peoples", "_test_patrols"],
	"dead": ["_test_barrow_plan", "_test_damage_types", "_test_barrow_dead"],
	"barrow": ["_test_barrow_rooms", "_test_barrow_puzzle", "_test_barrow_door"],
	"king": ["_test_barrow_king", "_test_banishing", "_test_barrow_contract"],
	"treasure": ["_test_treasure", "_test_selling", "_test_packs"],
	"journey": ["_test_journey_rules", "_test_journey_road", "_test_hidden_cards"],
	"wilds": ["_test_wilds", "_test_wilds_road", "_test_road_chart"],
	"caravan": ["_test_road_finds", "_test_caravan_orders"],
	"lost": ["_test_lost_rules", "_test_lost_road"],
	"break": ["_test_break_rules", "_test_break_rank"],
	"sideroads": ["_test_side_road_ground", "_test_side_roads"],
	"encounters": ["_test_encounter_odds", "_test_encounters"],
	"cards": ["_test_deal", "_test_grassland_cards", "_test_road_cards"],
	"cards2": ["_test_beast_cards", "_test_wood_cards"],
	"quarters": ["_test_standing", "_test_temple_and_favours"],
	"city": ["_test_city_districts", "_test_city_terms", "_test_arena_bout"],
	"mountain": ["_test_mountain_rules", "_test_mountain_cards"],
	"mine": ["_test_mine_chart", "_test_mine_level", "_test_breach"],
	"holdings": ["_test_holdings", "_test_wagon_upgrades"],
	"estate": ["_test_estate", "_test_estate_b"],
	"land": ["_test_estate_land", "_test_blueprint", "_test_estate_defence", "_test_estate_raid", "_test_estate_delves"],
	"legacy": ["_test_legacy", "_test_legacy_b"],
	"ready": ["_test_playtest_ready", "_test_saves", "_test_party_table", "_test_players_screen"],
	"asked": ["_test_dice_asked"],
	"board": ["_test_board", "_test_board_levels"],
	"jobs": ["_test_board_kinds", "_test_hunt", "_test_retrieve", "_test_survey"],
	"depths": ["_test_tension_die", "_test_deep_jobs", "_test_deep_levels"],
	"town": ["_test_town_rules", "_test_town_walk", "_test_town_spacing"],
	"nemesis": ["_test_nemesis_rules", "_test_nemesis_hunt", "_test_nemesis_shrine", "_test_nemesis_shapes"],
	"omen": ["_test_omen_moves", "_test_monster_traits", "_test_resists_mundane"],
	"elites": ["_test_elite_rules", "_test_elites_in_play"],
	"beasts": ["_test_beasts_sheet", "_test_beasts_level", "_test_beasts_town"],
	"heights": ["_test_falls", "_test_ramps"],
	"overlook": ["_test_high_ways"],
	"secrets": ["_test_secrets"],
	"flashback": ["_test_flashback"],
	"doings": ["_test_doings", "_test_nerve", "_test_wants", "_test_verdict"],
	"ground": ["_test_room_doors", "_test_reclaim", "_test_water"],
	"fernhollow": ["_test_forest_rules", "_test_wolfswood", "_test_partial_rest", "_test_cellar"],
	"rituals": ["_test_rituals_sheet", "_test_rituals_camp", "_test_rituals_more"],
	"mounts": ["_test_mounts_duel", "_test_mounts_road"],
	"omen_dice": ["_test_omen_dice"],
	"ammo": ["_test_ammo", "_test_companion_throws"],
	"disease": ["_test_disease", "_test_tend"],
	"alchemy": ["_test_alchemy_rules", "_test_alchemy_fight", "_test_alchemy_camp", "_test_reagents", "_test_cultivate_rules", "_test_blade_poison", "_test_herbalist", "_test_doses", "_test_brew_forms", "_test_elixirs", "_test_craft_station"],
	"crafting": ["_test_affinity_slots", "_test_alchemy_term", "_test_hand_enchanting", "_test_alchemy_lab", "_test_codex"],
	"coop": ["_test_seats", "_test_coop_level", "_test_coop_changes", "_test_roster_news", "_test_guest_pools"],
	"growth": ["_test_growth", "_test_dice", "_test_training"],
	"magic": ["_test_enchants", "_test_enchant_fight", "_test_enchanter", "_test_item_cards"],
	"gear": ["_test_gear", "_test_shield_shown", "_test_shield", "_test_ai_shield", "_test_ranged_in_hand", "_test_gear_trade", "_test_buying_gear", "_test_masterwork", "_test_workshops"],
	"campaign": ["_test_campaign_road", "_test_debts", "_test_lifestyles", "_test_inquisitor"],
	"repute": ["_test_repute", "_test_law"],
	"fighter": ["_test_fighter_sheet", "_test_fighter_duel", "_test_fighter_screens", "_test_fighter_paths_sheet", "_test_fighter_paths_duel"],
	"paladin": ["_test_paladin_sheet", "_test_paladin_duel", "_test_paladin_screens", "_test_oaths_sheet", "_test_oaths_duel", "_test_steady_ally", "_test_tricks"],
	"cleric": ["_test_cleric_sheet", "_test_cleric_duel", "_test_cleric_camp", "_test_domains_sheet", "_test_domains_duel"],
	"rogue": ["_test_rogue_sheet", "_test_rogue_duel", "_test_rogue_kit", "_test_rogue_cant", "_test_rogue_paths_sheet", "_test_rogue_paths_duel"],
	"ranger": ["_test_ranger_sheet", "_test_ranger_duel", "_test_ranger_paths_sheet", "_test_ranger_paths_duel"],
	"wizard": ["_test_wizard_sheet", "_test_wizard_duel", "_test_wizard_paths_sheet", "_test_wizard_paths_duel", "_test_mana_on_screen"],
	"talents": ["_test_talents_sheet", "_test_talents_duel", "_test_talent_swap_sheet", "_test_talent_swap_screen"],
	"talents2": ["_test_more_talents_sheet", "_test_more_talents_duel"],
	"heritage": ["_test_heritage_sheet", "_test_heritage_duel", "_test_heritage_camp", "_test_heritage_more_sheet", "_test_heritage_more_duel", "_test_heritage_more_buttons", "_test_heritage_hybrids", "_test_heritage_road", "_test_heritage_more_camp", "_test_hit_dice", "_test_luck", "_test_grapple"],
	"buttons": ["_test_buttons_sheet", "_test_buttons_screen"],
	"crew": ["_test_crew_rules", "_test_crew_checkpoint", "_test_crew_town"],
	"followers": ["_test_followers_rules", "_test_followers_level", "_test_elemental_savant"],
	"sound": ["_test_sound_files", "_test_sound_events"],
	"march": ["_test_party_size", "_test_marching"],
	"crawl": ["_test_crawl_plan", "_test_crawl_level", "_test_back_way"],
}

var fails := 0
var checks := 0


func _ready() -> void:
	Weapons.rolling = false  # blows land at their usual weight, so numbers come out the same every run
	# Never touch the player's saves: each run of the suite keeps its own, and clears them after.
	Saves.root = "user://test_saves/suite_%d" % OS.get_process_id()
	Saves.slot = ""
	var parts := OS.get_cmdline_user_args()
	if parts.is_empty():
		parts = PackedStringArray(PARTS.keys())
	for part in parts:
		check(PARTS.has(part), "'%s' is a part of the suite" % part)
		for test: String in PARTS.get(part, []):
			await call(test)
	Saves.wipe_root()
	print("\n%d checks, %d failed" % [checks, fails])
	get_tree().quit(fails)


func check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		print("  FAIL  ", what)


func section(title: String) -> void:
	print("== ", title)


func ticks(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


# --- Pure logic ---

func _test_map() -> void:
	section("node chart")
	for map_seed in 300:
		var map := DungeonMap.generate(map_seed, 1 + map_seed % 5)
		var seen := {0: true}
		var queue: Array = [0]
		while not queue.is_empty():
			for next: int in map.nodes[queue.pop_back()].links:
				if not seen.has(next):
					seen[next] = true
					queue.append(next)
		check(seen.size() == map.nodes.size(), "seed %d: every node reachable" % map_seed)
		check(map.nodes[-1].kind == "gate", "seed %d ends at a gate" % map_seed)
		check(map.nodes.any(func(n: Dictionary) -> bool: return n.kind == "camp"), "seed %d has a camp" % map_seed)
	check(DungeonMap.generate(5, 1).nodes.size() == 5, "first map is surface + 4 nodes")
	check(str(DungeonMap.generate(9, 2).nodes) == str(DungeonMap.generate(9, 2).nodes), "same seed, same map")


func _test_stitcher() -> void:
	section("tile stitching")
	var orders := {}
	for s in 400:
		var rng := RandomNumberGenerator.new()
		rng.seed = s
		var length := 3 + s % 4
		var camp := s % 3 == 0
		var tiles := Stitcher.plan(rng, length, camp)
		check(tiles.size() >= length, "seed %d reaches length %d" % [s, length])
		for i in range(1, mini(length, tiles.size())):
			var a := Stitcher.door(tiles[i - 1], tiles[i - 1].exit)
			var b := Stitcher.door(tiles[i], tiles[i].entry)
			check(a.origin.distance_to(b.origin) < 0.01, "seed %d: doors %d meet" % [s, i])
			check(a.basis.z.dot(b.basis.z) < -0.99, "seed %d: doors %d face each other" % [s, i])
		for i in tiles.size():
			for j in range(i + 1, tiles.size()):
				check(not tiles[i].box.grow(-0.2).intersects(tiles[j].box.grow(-0.2)), "seed %d: %d and %d overlap" % [s, i, j])
		if length == 3 and not camp:
			var names := PackedStringArray()
			for i in 3:
				names.append(tiles[i].path.get_file().get_basename())
			orders[">".join(names)] = true
	var n := Stitcher.CHAIN_TILES.size()
	check(orders.size() >= mini(n * (n - 1) * (n - 2), 20), "orders of 3 tiles vary freely (saw %d of %d)" % [orders.size(), n * (n - 1) * (n - 2)])


func _test_lexicon() -> void:
	section("languages")
	var lex := Lexicon.new()
	var rng := RandomNumberGenerator.new()
	var plain: String = ParleyLines.LINES.bandit.proud[0]
	check(lex.grasp("bandit", plain) == 1.0 and lex.render("bandit", plain) == plain, "bandits speak plainly")
	for race: String in Lexicon.TONGUE:
		var forms := {}
		for word: String in Lexicon.vocabulary(race):
			forms[Lexicon.foreign(race, word)] = word
		var size := Lexicon.vocabulary(race).size()
		print("  %s: %d words, %d distinct foreign forms" % [race, size, forms.size()])
		check(forms.size() >= size - 3, "%s words rarely collide" % race)
		var line: String = ParleyLines.LINES[race].proud[0]
		var before := lex.grasp(race, line)
		lex.learn(race, 5, rng, line)
		check(lex.grasp(race, line) > before, "learning from a %s line helps read it" % race)
		check(lex.learn(race, 999, rng).size() > 0 and is_equal_approx(lex.fluency(race), 1.0), "%s can be mastered" % race)
		check(not "[color" in lex.render(race, line), "fluent %s reads as English" % race)
	lex.save_to("user://test_lexicon.json")
	var copy := Lexicon.new()
	copy.load_from("user://test_lexicon.json")
	check(copy.known.hash() == lex.known.hash(), "lexicon survives saving")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_lexicon.json"))


func _test_tension() -> void:
	section("tension")
	Tension.reset(0.0)
	check(Tension.tier() == 0 and Tension.parley_possible(), "starts dormant")
	Tension.add(60.0)
	check(Tension.tier() == Tension.Tier.BLOODTHIRSTY and Tension.attackers_per_target() == 2, "60 is bloodthirsty, two may attack")
	Tension.add(500.0)
	check(Tension.value == 100.0 and not Tension.parley_possible(), "caps at 100, no more talking")
	Tension.reset()


# --- Combat ---

func _arena() -> Node3D:
	var arena := Node3D.new()
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(60, 1, 60)
	shape.shape = box
	shape.position.y = -0.5
	body.add_child(shape)
	arena.add_child(body)
	add_child(arena)
	return arena


func _duelists(arena: Node3D, gap := 1.8) -> Array[Fighter]:
	var a := Fighter.spawn("warrior", Characters.DATA.warrior, Fighter.Faction.PARTY)
	var b := Fighter.spawn("orc_raider", Enemies.data("orc_raider"), Fighter.Faction.DENIZEN)
	arena.add_child(a)
	arena.add_child(b)
	a.global_position = Vector3(0, 0.02, 0)
	b.global_position = Vector3(0, 0.02, -gap)
	b.rotation.y = PI
	a.target = b
	b.target = a
	return [a, b]


func _test_combat() -> void:
	section("four-direction combat")
	var seen: Array = []
	var on_hit := func(_a: Node3D, _v: Node3D, result: int, _p: Vector3) -> void: seen.append(result)
	Events.hit_resolved.connect(on_hit)
	for dir in Dir.ALL:
		for guard in Dir.ALL:
			for heavy: bool in [false, true]:
				var arena := _arena()
				var pair := _duelists(arena)
				await ticks(3)
				seen.clear()
				pair[0].guard = dir
				pair[1].guard = guard
				var hp := pair[1].hp
				pair[0].intent.heavy = heavy
				pair[0].intent.light = not heavy
				await ticks(80)
				var should_block := Dir.mirror(dir) == guard
				var label := "%s %s into %s guard" % ["heavy" if heavy else "light", Dir.NAME[dir], Dir.NAME[guard]]
				check(seen.size() == 1, label + " resolves once (got %d)" % seen.size())
				if not seen.is_empty():
					check(seen[0] == (Fighter.Result.BLOCKED if should_block else Fighter.Result.HIT), label + " -> %d" % seen[0])
				if should_block and not heavy:
					check(pair[1].hp == hp, label + " does no damage")
				if not should_block:
					check(pair[1].hp < hp - 5.0, label + " hurts")
				arena.free()
	# Parry
	var arena := _arena()
	var pair := _duelists(arena)
	await ticks(3)
	seen.clear()
	pair[1].guard = Dir.LEFT
	pair[0].guard = Dir.RIGHT
	pair[1].intent.heavy = true
	await ticks(2)
	while pair[1].time_to_impact() > 0.12:
		await ticks(1)
	pair[0].intent.heavy = true
	await ticks(14)
	check(seen == [Fighter.Result.PARRIED], "late matching heavy parries: %s" % str(seen))
	check(pair[1].state == Fighter.State.STAGGER, "parried attacker staggers")
	check(pair[0].hp == pair[0].max_hp, "parry takes no damage")
	arena.free()
	# Dodge
	arena = _arena()
	pair = _duelists(arena)
	await ticks(3)
	seen.clear()
	pair[1].guard = Dir.TOP
	pair[0].guard = Dir.LOW
	pair[1].intent.heavy = true
	await ticks(2)
	while pair[1].time_to_impact() > 0.14:
		await ticks(1)
	pair[0].intent.dodge = true
	pair[0].intent.move = Vector3.RIGHT
	await ticks(20)
	check(pair[0].hp == pair[0].max_hp, "dodge avoids the blow")
	arena.free()
	# Committed
	arena = _arena()
	pair = _duelists(arena)
	await ticks(3)
	pair[0].intent.heavy = true
	await ticks(10)
	pair[0].intent.dodge = true
	await ticks(2)
	check(pair[0].state == Fighter.State.WINDUP, "dodge doesn't cancel a heavy")
	arena.free()
	arena = _arena()
	pair = _duelists(arena)
	await ticks(3)
	# Unblockable
	seen.clear()
	for dir in Dir.ALL:
		pair[1].guard = dir
	pair[0].guard = Dir.TOP
	pair[1].guard = Dir.TOP
	pair[0].intent.special = 0
	await ticks(40)
	check(seen == [Fighter.Result.HIT], "shield bash goes through a matching guard: %s" % str(seen))
	arena.free()
	# Every ability runs (blink, disarm and friends included)
	for hero: String in Characters.DATA:
		for i in 8:
			arena = _arena()
			pair = _duelists(arena, 3.5)
			pair[0].free()
			var me := Fighter.spawn(hero, Characters.DATA[hero], Fighter.Faction.PARTY)
			arena.add_child(me)
			me.target = pair[1]
			await ticks(2)
			me.intent.ability = i
			await ticks(90)
			check(me.cooldowns.has(me.abilities[i]) or me.abilities[i] in ["disarm", "smash_trap", "dispel"], "%s ability %s fires" % [hero, me.abilities[i]])
			arena.free()
	Events.hit_resolved.disconnect(on_hit)


## A side guard stops everything from that side, whichever way it is swung.
func _test_feel() -> void:
	section("how a blow lands")
	var arena := _arena()
	var pair := _duelists(arena)
	await ticks(3)
	pair[1].guard = Dir.LEFT
	pair[0].guard = Dir.LEFT  # not the mirror of LEFT: it lands
	var held := [0.0, 0.0]
	var on_hit := func(a: Node3D, v: Node3D, _r: int, _p: Vector3) -> void:
		held[0] = (a as Fighter).hitstop
		held[1] = (v as Fighter).hitstop
	Events.hit_resolved.connect(on_hit)
	pair[0].intent.heavy = true
	for i in 80:
		await ticks(1)
		if held[1] > 0.0:
			break
	Events.hit_resolved.disconnect(on_hit)
	check(is_equal_approx(held[0], Feel.HITSTOP.heavy) and is_equal_approx(held[1], Feel.HITSTOP.heavy), "a heavy blow holds both fighters %.3fs" % Feel.HITSTOP.heavy)
	var state_time := pair[0].state_time
	await ticks(2)
	check(pair[0].state_time == state_time, "and while held, nothing moves on")
	check(pair[1].rig._recoil.length() > 0.2, "the struck body is thrown back")
	await ticks(60)
	check(pair[0].hitstop <= 0.0 and pair[1].rig._recoil.length() < 0.05, "then both carry on, and the body settles")
	arena.free()


func _test_grit() -> void:
	section("tougher denizens")
	check(Grit.health_mult({}, "Minion") == 1.0 and Grit.health_mult({}, "Standard") == 1.5 and Grit.health_mult({"elite": true}, "Standard") == 2.0,
		"Minions keep their health, Standards take half again, elites double")
	var arena := _arena()
	var pair := _duelists(arena)
	await ticks(2)
	var hero := pair[0]
	var orc := pair[1]
	check(hero.max_poise == 0.0, "heroes have no poise: they stagger as ever")
	check(is_equal_approx(orc.max_poise, orc.max_hp * Grit.POISE) and orc.poise == orc.max_poise, "a Standard's poise is a quarter of its health")
	var light := Attack.new()
	var heavy := Attack.new()
	heavy.heavy = true
	check(Grit.withstands(orc, light, orc.max_poise * 0.5), "it shrugs off a light blow")
	check(not Grit.withstands(orc, light, orc.max_poise * 0.6) and orc.poise == orc.max_poise, "the next breaks its poise into a stagger, and it's whole again")
	check(not Grit.withstands(orc, heavy, 1.0), "a heavy staggers a Standard outright")
	Grit.withstands(orc, light, orc.max_poise * 0.5)
	Grit.tick(orc, Grit.POISE_BACK + 0.1)
	check(orc.poise == orc.max_poise, "left alone a moment, its poise comes back")
	var boss := Fighter.spawn("goblin_boss", Enemies.data("goblin_boss"), Fighter.Faction.DENIZEN)
	arena.add_child(boss)
	boss.global_position = Vector3(5, 0.02, 0)
	await ticks(1)
	check(is_equal_approx(boss.max_poise, boss.max_hp * Grit.ELITE_POISE), "an elite has more poise")
	check(Grit.withstands(boss, heavy, 1.0), "and keeps its feet under a heavy")
	var cutter := Fighter.spawn("goblin_cutter", Enemies.data("goblin_cutter"), Fighter.Faction.DENIZEN)
	arena.add_child(cutter)
	cutter.global_position = Vector3(-5, 0.02, 0)
	await ticks(1)
	check(cutter.max_poise == 0.0 and not Grit.withstands(cutter, light, 1.0), "a Minion has none: every blow staggers it")
	check(int(Enemies.data("goblin_cutter").band) == 3, "goblin raiders come three to a budget point")
	arena.free()


func _test_flanks() -> void:
	section("guarding the flanks")
	var seen: Array = []
	var on_hit := func(_a: Node3D, _v: Node3D, result: int, _p: Vector3) -> void: seen.append(result)
	Events.hit_resolved.connect(on_hit)
	# Degrees clockwise from straight ahead of the hero.
	for bearing: float in [-170.0, -100.0, -60.0, 0.0, 60.0, 100.0, 170.0]:
		for guard in Dir.ALL:
			for swing in Dir.ALL:
				var arena := _arena()
				var pair := _duelists(arena, 3.5)
				var other := Fighter.spawn("orc_raider", Enemies.data("orc_raider"), Fighter.Faction.DENIZEN)
				arena.add_child(other)
				other.global_position = Vector3.FORWARD.rotated(Vector3.UP, -deg_to_rad(bearing)) * 1.8
				other.look_at(Vector3.ZERO)
				other.target = pair[0]
				await ticks(2)
				seen.clear()
				pair[0].guard = guard
				other.guard = swing
				other.intent.light = true
				await ticks(55)
				var wanted := Dir.mirror(swing) if bearing == 0.0 else (Dir.LEFT if bearing < 0.0 else Dir.RIGHT)
				check(seen == [Fighter.Result.BLOCKED if guard == wanted else Fighter.Result.HIT],
					"%s swing from %d degrees into %s guard: %s" % [Dir.NAME[swing], bearing, Dir.NAME[guard], seen])
				arena.free()
	Events.hit_resolved.disconnect(on_hit)


## Heroes can hurt each other, half as much. Denizens can't.
func _test_friendly_fire() -> void:
	section("friendly fire")
	# [who swings, where the friend stands, what they do, does it hit the friend, does it hit the foe]
	for row: Array in [
			["warrior", Vector3(0, 0, -1.0), "light", true, false, "a friend in the way takes the blow"],
			["warrior", Vector3(0, 0, 1.2), "light", false, true, "a friend behind you is safe"],
			["warrior", Vector3(1.6, 0, 0.3), "light", false, true, "a friend beside you is safe"],
			["ranger", Vector3(0, 0, -1.0), "shot", true, false, "an arrow stops in a friend"],
			["ranger", Vector3(0.8, 0, -1.0), "shot", false, true, "an arrow passes a friend with room to spare"],
			["mage", Vector3(1.0, 0, -2.6), "fireball", true, true, "a fireball catches a friend beside the foe"],
			["mage", Vector3(0, 0, 3.0), "frost_ring", true, true, "a frost ring catches everyone round you"],
			["warrior", Vector3(0, 0, 1.5), "reaping_arc", true, true, "a full circle catches the friend behind"]]:
		var arena := _arena()
		var pair := _archer(arena, row[0], 2.0)
		var me := pair[0]
		var foe := pair[1]
		var friend := Fighter.spawn("cleric", Characters.DATA.cleric, Fighter.Faction.PARTY)
		arena.add_child(friend)
		friend.global_position = row[1]
		foe.data = foe.data.duplicate()
		foe.data.armor = 0.0
		friend.data = friend.data.duplicate()
		friend.data.armor = 0.0
		me.guard = Dir.TOP
		foe.guard = Dir.LOW
		await ticks(3)
		me.ranged_mode = row[2] == "shot"
		var id: String = row[2]
		if id in me.abilities:
			me.intent.ability = me.abilities.find(id)
		elif id in me.specials:
			me.intent.special = me.specials.find(id)
		else:
			me.intent.light = true
		await ticks(6)
		check((FriendlyFire.at_risk(me).get(friend, 0) == FriendlyFire.Risk.COMING) == row[3], row[5] + ": and it is foreseen")
		await ticks(80)
		var on_friend := friend.max_hp - friend.hp
		var on_foe := foe.max_hp - foe.hp
		check((on_friend > 0.0) == row[3], "%s (friend lost %.1f)" % [row[5], on_friend])
		check((on_foe > 0.0) == row[4], "%s (foe lost %.1f)" % [row[5], on_foe])
		check(me.hp == me.max_hp, row[5] + ": never the attacker")
		if id == "frost_ring":
			check(is_equal_approx(on_friend, on_foe * FriendlyFire.SHARE), "a friend takes half")
		arena.free()
	# Denizens don't hit their own, and a friend's blow can't be parried.
	var arena := _arena()
	var pair := _duelists(arena)
	var other := Fighter.spawn("orc_raider", Enemies.data("orc_raider"), Fighter.Faction.DENIZEN)
	arena.add_child(other)
	other.global_position = Vector3(0, 0, -0.9)
	var swing := Attack.from_weapon(pair[1].weapon, Dir.TOP, false)
	await ticks(2)
	check(not other in pair[1].victims_of(swing), "denizens don't hit their own")
	var ally := Fighter.spawn("cleric", Characters.DATA.cleric, Fighter.Faction.PARTY)
	arena.add_child(ally)
	pair[0].target = ally
	pair[0]._enter(Fighter.State.PARRY)
	check(pair[0].receive_attack(ally, swing) != Fighter.Result.PARRIED, "a friend's blow isn't parried")
	arena.free()
	# The AI: swings where no friend stands, and steps out of a friend's swing.
	arena = _arena()
	pair = _duelists(arena, 2.0)
	ally = Fighter.spawn("cleric", Characters.DATA.cleric, Fighter.Faction.PARTY)
	arena.add_child(ally)
	ally.global_position = Vector3(0.9, 0, -1.4)
	await ticks(2)
	var brain := AllyBrain.new(pair[0], null)
	brain._plan = {"dir": Dir.RIGHT, "heavy": false}
	check(brain._find_clear_swing() and brain._plan.dir in [Dir.TOP, Dir.LOW], "with a friend alongside it swings narrow")
	ally.global_position = Vector3(0, 0, -0.9)
	check(not brain._find_clear_swing(), "with a friend in the way it holds back")
	brain.free()
	brain = AllyBrain.new(ally, null)
	brain.active = false  # driven by hand below
	arena.add_child(brain)
	pair[0].guard = Dir.TOP
	pair[0].intent.heavy = true
	for i in 70:
		brain._heed_friends(1.0 / 60.0)
		await ticks(1)
	check(ally.hp == ally.max_hp, "and steps out of a friend's heavy swing")
	arena.free()
	# A companion hiding you from the camera turns see-through, less so if you could hit them.
	arena = _arena()
	pair = _duelists(arena, 2.0)
	ally = Fighter.spawn("cleric", Characters.DATA.cleric, Fighter.Faction.PARTY)
	arena.add_child(ally)
	var cam := CameraRig.new()
	arena.add_child(cam)
	cam.follow(pair[0])
	await ticks(40)
	var eye := cam.camera.global_position
	ally.global_position = Vector3(eye.x, 0, eye.z).lerp(Vector3.ZERO, 0.6)
	await ticks(30)
	check(is_equal_approx(ally.rig.faded(), CameraRig.FADE), "a companion in front of the camera fades (%.2f)" % ally.rig.faded())
	ally.rig.risk = FriendlyFire.Risk.IN_REACH
	await ticks(30)
	check(is_equal_approx(ally.rig.faded(), CameraRig.FADE_AT_RISK), "but stays plainer when you could hit them")
	ally.global_position = Vector3(4, 0, 0)
	await ticks(40)
	check(ally.rig.faded() == 0.0, "and is solid again out of the way")
	# A wall at your back: the camera is on top of you, and a companion just ahead could pass for you.
	var wall := StaticBody3D.new()
	var slab := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(8, 6, 0.4)
	slab.shape = box
	wall.add_child(slab)
	arena.add_child(wall)
	wall.global_position = Vector3(0, 0, 1.3)
	ally.global_position = Vector3(0.6, 0, -0.8)
	ally.rig.risk = FriendlyFire.Risk.NONE
	await ticks(40)
	check(is_equal_approx(ally.rig.faded(), CameraRig.FADE), "with a wall at your back a companion near the camera fades")
	check(pair[0].rig.visible and pair[0].rig.faded() > 0.5, "and you turn see-through rather than vanish")
	arena.free()


# --- Parley ---

func _test_parley_rules() -> void:
	section("parley odds (1000 talks each)")
	Run.start("scout", 1)
	for fluent: bool in [false, true]:
		for hero_id: String in ["scout", "warrior"]:
			for race: String in ["goblin", "bandit"]:
				var tally := {"passage": 0, "fled": 0, "walked_away": 0, "hostile": 0}
				for i in 1000:
					Run.lexicon.known = {"goblin": {}}
					Run.coins = 40
					Tension.reset()
					var rng := RandomNumberGenerator.new()
					rng.seed = i
					if fluent and Lexicon.has_tongue(race):
						Run.lexicon.learn(race, 999, rng)
					var s := _fake_session(hero_id, race, rng)
					while not s.over:
						s.choose(_sensible_choice(s, rng))
					tally[s.get_meta("how")] += 1
					s.hero.free()
					s.pack.members[0].free()
				print("  %s to %s, %s: %s" % [hero_id, race, "fluent" if fluent else "no words", str(tally)])
				if fluent and hero_id == "scout":
					check(tally.passage > 600, "a fluent scout usually talks past %ss" % race)
				if race == "bandit":
					check(tally.passage > 250 and tally.passage < 900, "bandits can be talked round, but not by just anyone")
				elif not fluent and hero_id == "warrior":
					check(tally.passage < 600, "a warrior with no words often fails with %ss" % race)
	Run.lexicon.known = {"goblin": {}}


func _fake_session(hero_id: String, race: String, rng: RandomNumberGenerator) -> ParleySession:
	var hero := Fighter.spawn(hero_id, Characters.DATA[hero_id], Fighter.Faction.PARTY)
	var enemy: String = {"goblin": "goblin_cutter", "bandit": "bandit"}[race]
	var foe := Fighter.spawn(enemy, Enemies.data(enemy), Fighter.Faction.DENIZEN)
	var pack := FakePack.new()
	pack.race = race
	pack.disposition = rng.randf_range(-20, 20) - (10 if race == "bandit" else 0) - Tension.disposition_penalty()
	pack.members = [foe]
	var s := ParleySession.new(pack, hero, rng)
	var weak: WeakRef = weakref(s)
	s.ended.connect(func(how: String) -> void: weak.get_ref().set_meta("how", how))
	return s


func _sensible_choice(s: ParleySession, rng: RandomNumberGenerator) -> String:
	if s.disposition >= 25.0 or s.patience <= 1:
		return "passage"
	if not s.mood_is_clear():
		return ["flatter", "reassure", "story", "learn"][rng.randi_range(0, 3)]
	var best: String = {"proud": "flatter", "greedy": "tribute", "nervous": "reassure", "curious": "story"}[s.mood]
	return best if s.can_choose(best) else "learn"


class FakePack extends Pack:
	func end_parley(_how: String) -> void:
		pass


# --- Whole levels ---

func _level(map_seed: int, kind: String, approach: int, chain := 4, threat := 3) -> NodeLevel:
	Run.start("scout", map_seed)
	Run.approach = approach as Run.Approach
	var level := NodeLevel.new()
	level.setup({"id": 1, "name": "Test", "kind": kind, "seed": map_seed, "chain": chain, "threat": threat, "race": "goblin" if map_seed % 2 else "orc", "shrine": map_seed % 2 == 0})
	add_child(level)
	while not level.ready_to_play:
		await get_tree().physics_frame
	return level


func _test_levels() -> void:
	section("built levels")
	for s in 12:
		var kind: String = ["den", "crossing", "cache", "camp", "gate"][s % 5]
		var level := await _level(100 + s, kind, Run.Approach.CASE, 3 + s % 3)
		var gate: DungeonDoor
		for thing in get_tree().get_nodes_in_group("interactables"):
			if thing is DungeonDoor and thing.kind == DungeonDoor.Kind.EXIT:
				gate = thing
		check(gate != null, "seed %d has a way out" % s)
		var from := level.heroes[0].global_position
		var path := NavigationServer3D.map_get_path(level.get_world_3d().navigation_map, from, gate.global_position, true)
		var reach := path[-1].distance_to(gate.global_position) if not path.is_empty() else INF
		check(reach < 1.2, "seed %d: exit reachable on foot (ends %.1fm short)" % [s, reach])
		check(level.enemies_left() > 0, "seed %d has denizens" % s)
		await ticks(30)
		for f: Fighter in get_tree().get_nodes_in_group("fighters"):
			var y := f.global_position.y
			check([0.0, 1.2, 2.0, 2.9, -2.5, -3.0, -4.0].any(func(floor_y: float) -> bool: return absf(y - floor_y) < 0.6), "seed %d: %s stands on a floor, a gallery or a pit (y=%.2f)" % [s, f.name, y])
		check(level.phase == NodeLevel.Phase.CASING, "seed %d: arriving unseen keeps the casing phase" % s)
		print("  %s: %d tiles, %d packs, %d denizens, %d traps" % [kind, level.tiles.size(), level.packs.size(), level.enemies_left(), get_tree().get_nodes_in_group("traps").size()])
		level.free()


func _test_graphics() -> void:
	section("graphics looks")
	var had := FileAccess.get_file_as_string(Graphics.PATH) if FileAccess.file_exists(Graphics.PATH) else ""
	Graphics.choose(Graphics.Preset.PLAIN)
	var level := await _level(3, "den", Run.Approach.CASE)
	var env: Environment = (level.find_children("*", "WorldEnvironment", false, false)[0] as WorldEnvironment).environment
	check(not env.volumetric_fog_enabled and env.tonemap_mode == Environment.TONE_MAPPER_FILMIC and level.get_node_or_null("Grade") == null, "Plain keeps the old look")
	Graphics.choose(Graphics.Preset.CINEMATIC)
	level.restyle()
	await ticks(3)
	var worlds := level.find_children("*", "WorldEnvironment", false, false).filter(func(w: Node) -> bool: return not w.is_queued_for_deletion())
	check(worlds.size() == 1, "restyling leaves one sky, not two")
	env = (worlds[0] as WorldEnvironment).environment
	check(env.volumetric_fog_enabled and env.ssil_enabled and env.sdfgi_enabled and env.tonemap_mode == Environment.TONE_MAPPER_ACES, "Cinematic lights the fog and bounces the light")
	check(level.get_node_or_null("Grade") != null, "with a vignette over it")
	var torch := get_tree().get_nodes_in_group("torches")[0] as Node
	var light := torch.find_children("*", "OmniLight3D", true, false)[0] as OmniLight3D
	check(light.light_size > 0.0, "torches cast soft shadows")
	var sparks := torch.get_node("Embers") as GPUParticles3D
	if not torch.lit:
		torch.use(null)
	check(sparks.visible and sparks.emitting, "and throw embers")
	torch.use(null)
	check(not sparks.emitting, "until snuffed")
	torch.use(null)
	Tension.value = 80.0
	await ticks(3)
	check(env.volumetric_fog_emission_energy > 0.05, "the Bloom makes the fog glow")
	Tension.value = 0.0
	Graphics.choose(Graphics.Preset.ATMOSPHERIC)
	Graphics._loaded = false
	check(Graphics.current() == Graphics.Preset.ATMOSPHERIC, "the choice is kept for next time")
	level.free()
	var journey_env := Environment.new()
	Graphics.dress(journey_env, true)
	check(not journey_env.sdfgi_enabled and journey_env.volumetric_fog_density < Graphics.FOG_INDOORS, "outdoors the fog is thin and needs no bounce")
	Graphics.choose(Graphics.Preset.PLAIN)
	if had.is_empty():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Graphics.PATH))
	else:
		FileAccess.open(Graphics.PATH, FileAccess.WRITE).store_string(had)
	Graphics._loaded = false


func _test_falls() -> void:
	section("falling and plunging")
	check(Falls.dice(2.0) == 0 and Falls.dice(3.1) == 1 and Falls.dice(5.9) == 1 and Falls.dice(6.2) == 2, "1d6 for every whole 10 ft: 19 ft is still 1d6")
	var arena := _arena()
	var hero := Fighter.spawn("warrior", Characters.DATA.warrior, Fighter.Faction.PARTY)
	arena.add_child(hero)
	hero.max_hp = 999.0
	hero.hp = 999.0
	hero.global_position = Vector3(0, 2.0, 0)
	await ticks(60)
	check(is_equal_approx(hero.hp, 999.0) and hero.is_on_floor(), "a 2 m drop is free")
	hero.global_position = Vector3(0, 5.0, 0)
	await ticks(90)
	var lost := 999.0 - hero.hp
	check(lost > 0.0 and lost <= 6.0 * HeroKits.HP_SCALE, "a 5 m fall hurts: 1d6 Crush, less armour (%.0f)" % lost)
	# The plunge: swing as you drop onto someone.
	var orc := Fighter.spawn("orc_raider", Enemies.data("orc_raider"), Fighter.Faction.DENIZEN)
	arena.add_child(orc)
	orc.global_position = Vector3(3, 0.02, 0)
	orc.max_hp = 9999.0
	orc.hp = 9999.0
	orc.process_mode = Node.PROCESS_MODE_DISABLED
	await ticks(5)
	hero.hp = 999.0
	hero.stamina = hero.max_stamina
	hero.global_position = Vector3(3.6, 2.6, 0)
	for i in 50:
		if not hero.is_on_floor():
			hero.intent.light = true
		await ticks(1)
	var heavy := Attack.from_weapon(hero.weapon, Dir.TOP, true).damage * hero.damage_mult
	check(9999.0 - orc.hp > heavy * 1.5, "dropping onto a foe hits far harder than a heavy (%.0f to %.0f)" % [9999.0 - orc.hp, heavy])
	check(orc.state == Fighter.State.STAGGER, "and knocks them down")
	check(is_equal_approx(hero.hp, 999.0) and hero.state != Fighter.State.WINDUP, "the plunger lands unhurt, not mid-swing")
	arena.free()


func _test_secrets() -> void:
	section("hidden doors and searching")
	var level: NodeLevel = null
	for s in 40:
		level = await _level(500 + s, "den", Run.Approach.CASE, 6)
		if not level.secrets.is_empty():
			break
		level.free()
		level = null
	check(level != null, "some layouts hide a door")
	if level == null:
		return
	_clear_out(level)
	var door: SecretDoor = level.secrets[0]
	var wall := door.wall
	var basis := wall.global_basis.orthonormalized()
	var through := basis.x if wall.size.x < wall.size.z else basis.z
	var hero := level.heroes[0]
	door.found = false
	# Eyes too poor to notice it in passing at this range, but a search reaches it.
	hero.data = hero.data.duplicate()
	var per_metre := Trap.sight(hero) / maxf(float(hero.data.spot_traps), 0.01)
	hero.data.spot_traps = 2.6 / per_metre
	var outside := level._ground(door.global_position + through * 2.6)
	hero.global_position = outside + Vector3.UP * 0.05
	await ticks(10)
	check(not door.found, "it isn't noticed from %.1f m by weak eyes (sight %.1f)" % [hero.global_position.distance_to(door.global_position), Trap.sight(hero)])
	check(not door.can_use(hero), "and can't be opened unfound")
	for each in level.secrets:
		var basis_each := each.wall.global_basis.orthonormalized()
		var across := basis_each.x if each.wall.size.x < each.wall.size.z else basis_each.z
		for side in [1.0, -1.0]:
			var spot: Vector3 = each.global_position + across * side * 1.6
			check(level._ground(spot).distance_to(Vector3(spot.x, level._ground(spot).y, spot.z)) < 0.9, "both sides of a hidden door have floor (%s)" % each.wall.name)
	var p: PlayerController = level.players[0]
	Tension.fighting = false
	await _tap("crouch")
	await ticks(110)
	check(door.found, "crouching still, with no fight on, searches and finds it")
	await _tap("crouch")
	var map := hero.get_world_3d().navigation_map
	var inside := door.global_position - through * 1.6
	var path := NavigationServer3D.map_get_path(map, hero.global_position, inside, true)
	check(path.is_empty() or path[-1].distance_to(inside) > 1.0, "shut, there's no way through")
	door.use(hero)
	await ticks(10)
	path = NavigationServer3D.map_get_path(map, hero.global_position, inside, true)
	check(door.open and not wall.use_collision and not path.is_empty() and path[-1].distance_to(inside) < 1.0, "pushed open, it's a way through (%.1f m short)" % (path[-1].distance_to(inside) if not path.is_empty() else INF))
	p.crouching = false
	_read_rooms(level, hero, door)
	level.free()


## Read the Room, in a level with a hidden door: a failure, a success, a great one, and a companion's.
func _read_rooms(level: NodeLevel, hero: Fighter, door: SecretDoor) -> void:
	section("reading a room")
	check(not level.chalk.is_empty() and level.chalk.all(func(m: ChalkMark) -> bool: return not m.visible and not m.can_use(hero)), "chalk marks are laid, and hidden")
	RoomReading.settle(level, hero, 0, RoomReading.DC - 1)
	check(RoomReading.is_read(level, 0) and level.chalk.all(func(m: ChalkMark) -> bool: return not m.visible), "a failure shows nothing, and it's the only try")
	RoomReading.settle(level, hero, 1, RoomReading.DC)
	check(level.chalk.all(func(m: ChalkMark) -> bool: return m.visible == (m.room == 1)) and level.chalk.any(func(m: ChalkMark) -> bool: return m.visible), "a success chalks that room's ways on")
	for mark in level.chalk:
		if not mark.crawlway and not level.tiles[mark.room].branch:
			var out := Stitcher.door(level.tiles[mark.room], level.tiles[mark.room].exit)
			check(level.tiles[mark.room].box.grow(0.3).has_point(mark.global_position + Vector3.UP * 0.5) and (-mark.global_basis.z).dot(-out.basis.z) > 0.9
				and (out.origin - mark.global_position).dot(-mark.global_basis.z) > 1.0, "room %d's arrow is inside it, pointing at the door" % mark.room)
	var room := -1
	for i in level.tiles.size():
		if level.tiles[i].box.grow(1.0).has_point(Vector3(door.global_position.x, level.tiles[i].box.get_center().y, door.global_position.z)):
			room = i
	door.found = false
	door.open = false
	RoomReading.settle(level, hero, room, RoomReading.DC)
	check(not door.found, "a hidden door takes a great roll")
	RoomReading.settle(level, hero, room, RoomReading.GREAT)
	check(door.found, "and shows on one")
	for i in level.tiles.size():
		for kind in RoomReading.traps_near(level, i):
			check(kind in Trap.LABEL, "a trap ahead is named: %s" % kind)
	(level.info.read_rooms as Dictionary).clear()
	var sheet := CharacterSheet.from_dict(HeroKits.companions()[1].to_dict())
	check(sheet.trained(RoomReading.SKILL) and "read_room" in HeroKits.gear_moves(sheet), "the Ironheart is Trained in it, and has the move")
	var friend: Fighter = level.heroes[1] if level.heroes.size() > 1 else null
	if friend and friend.brain is AllyBrain:
		friend.data = friend.data.duplicate()
		friend.data.sheet = sheet.to_dict()
		hero.data.sheet = CharacterSheet.from_dict(HeroKits.companions()[0].to_dict()).to_dict()
		var at := level.tiles[1].box.get_center()
		hero.global_position = level._ground(at)
		friend.global_position = hero.global_position + Vector3.RIGHT
		friend.brain.active = true
		level.search(hero)
		check(RoomReading.is_read(level, 1), "a companion who can reads the room you search")
		check(RoomReading.read(friend) == "This room's been read", "and only once")


## The plan alone, over many seeds: cheap, so it can look at lots of layouts.
func _crawl_plans(kind_seeds: int, chain: int) -> Array:
	var out: Array = []
	for s in kind_seeds:
		var rng := RandomNumberGenerator.new()
		rng.seed = 900 + s
		var tiles := Stitcher.plan(rng, chain, false)
		var roll := RandomNumberGenerator.new()
		roll.seed = 900 + s
		out.append([900 + s, tiles, CrawlTunnel.plan(tiles, chain, roll, 2)])
	return out


func _test_crawl_plan() -> void:
	section("crawlways: where they go")
	var found := 0
	var barred := 0
	var ok := true
	for plan: Array in _crawl_plans(60, 6):
		var tiles: Array[Stitcher.Placed] = plan[1]
		for way: CrawlTunnel.Way in plan[2]:
			found += 1
			barred += 1 if way.barred else 0
			ok = ok and way.a > 0 and way.b > way.a and way.b - way.a <= 2
			ok = ok and way.a_door in tiles[way.a].used and way.b_door in tiles[way.b].used
			ok = ok and CrawlTunnel._length(way.points) <= CrawlTunnel.LONGEST
			for k in way.points.size() - 1:
				var d := way.points[k + 1] - way.points[k]
				ok = ok and (absf(d.x) < 0.01 or absf(d.z) < 0.01)
	check(found >= 10, "many layouts have room for one (%d crawlways in 60)" % found)
	check(barred > 0 and barred < found, "some are barred shortcuts, some open (%d of %d)" % [barred, found])
	check(ok, "never from the first room, one or two rooms on, doorways kept, straight runs, not too long")
	var again := _crawl_plans(5, 6)
	var first := _crawl_plans(5, 6)
	var same := true
	for i in 5:
		same = same and (again[i][2] as Array).size() == (first[i][2] as Array).size()
	check(same, "the same seed digs the same crawlways")


func _test_crawl_level() -> void:
	section("crawlways: going through")
	var level: NodeLevel = null
	for s in 30:
		level = await _level(700 + s, "cache", Run.Approach.CASE, 6)
		if level.crawlways.any(func(w: CrawlTunnel.Way) -> bool: return w.barred):
			break
		level.free()
		level = null
	check(level != null, "a cache digs a barred crawlway")
	if level == null:
		return
	_clear_out(level)
	check(level.crawl_zones.size() == level.crawlways.size(), "every crawlway has its crawling zone")
	var way: CrawlTunnel.Way = level.crawlways.filter(func(w: CrawlTunnel.Way) -> bool: return w.barred)[0]
	var bar: ShortcutBar = level.shortcuts[level.crawlways.filter(func(w: CrawlTunnel.Way) -> bool: return w.barred).find(way)]
	var hero := level.heroes[0]
	var map := hero.get_world_3d().navigation_map
	var inside := way.points[1] + Vector3.UP * 0.05
	var on_mesh := NavigationServer3D.map_get_closest_point(map, inside)
	check(Vector2(on_mesh.x, on_mesh.z).distance_to(Vector2(inside.x, inside.z)) < 0.3, "the tunnel is on the navmesh, for hunters to follow")
	hero.global_position = inside
	await ticks(10)
	check(hero.has_effect("crawling") and hero.crouched, "inside, there's no standing up")
	check(not hero.sprinting, "and no running")
	var room_a := level._ground(level.tiles[way.a].box.get_center())
	var room_b := level._ground(level.tiles[way.b].box.get_center())
	var to_b := NavigationServer3D.map_get_path(map, inside, room_b, true)
	check(not to_b.is_empty() and to_b[-1].distance_to(room_b) < 1.5, "the far end opens into the room beyond")
	var long_way := NavigationServer3D.map_get_path(map, inside, room_a, true)
	var before := _path_length(long_way)
	var mouth := Stitcher.door(level.tiles[way.a], way.a_door).origin
	hero.global_position = level._ground(mouth + bar.outward * -2.0) + Vector3.UP * 0.05
	await ticks(3)
	check(not bar.can_use(hero), "from the room, the bar won't lift: it's barred from the far side")
	hero.global_position = level._ground(mouth + bar.outward * 1.0) + Vector3.UP * 0.05
	await ticks(3)
	check(bar.can_use(hero), "from inside, it lifts")
	bar.use(hero)
	await ticks(10)
	var short_way := NavigationServer3D.map_get_path(map, inside, room_a, true)
	check(long_way.is_empty() or long_way[-1].distance_to(room_a) > 1.5 or before > _path_length(short_way) + 3.0, "shut, it's no way back")
	check(bar.open and not short_way.is_empty() and short_way[-1].distance_to(room_a) < 1.5 and _path_length(short_way) < 25.0, "opened, it's a shortcut back (%.0f m)" % _path_length(short_way))
	level._remember()
	check(level.info.memory.bars.has(true), "the place remembers it open")
	check(bar.get_node_or_null("Draught") != null, "light shows past a grate, a hint of the way round to it")
	var beacon: Node3D = level.get_node_or_null("Beacon")
	check(beacon != null and beacon.global_position.distance_to(level.exit_point()) < 4.0, "warm light glows round the far door")
	var side_chests := level.get_children().filter(func(c: Node) -> bool: return c is Chest and level.tiles.any(func(p: Stitcher.Placed) -> bool: return p.branch and p.box.grow(0.3).has_point(c.global_position + Vector3.UP * 0.3)))
	check(side_chests.all(func(c: Node) -> bool: return c.get_node_or_null("Glint") != null), "and gold glints down the side rooms (%d)" % side_chests.size())
	level.free()


func _test_back_way() -> void:
	section("the back way")
	var with: Array[int] = []
	var without: Array[int] = []
	for s in 40:
		var info := {"seed": 800 + s, "chain": 6, "kind": "crossing"}
		(with if CrawlTunnel.has_back_way(info) else without).append(800 + s)
	check(not with.is_empty() and not without.is_empty(), "the chart sees a back way into some places, not all (%d of 40)" % with.size())
	var level := await _level(without[0], "crossing", Run.Approach.BACK_WAY, 6)
	check(level.crawlways.is_empty() and level.phase == NodeLevel.Phase.CASING, "where the chart saw none, there's none, and you case it from the door")
	level.free()
	level = await _level(with[0], "crossing", Run.Approach.BACK_WAY, 6)
	check(not level.crawlways.is_empty(), "where it saw one, there is one")
	await ticks(10)
	var hero := level.player.fighter
	var door := level.entrance_point()
	check(hero.has_effect("crawling") and hero.global_position.distance_to(door) > 15.0, "the player's hero starts in the crawlway, deep inside (%.0f m from the front door)" % hero.global_position.distance_to(door))
	var waiting := level.heroes.filter(func(h: Fighter) -> bool: return h != hero and h.global_position.distance_to(door) < 8.0)
	check(waiting.size() == level.heroes.size() - 1, "the others wait at the front")
	check(level.phase == NodeLevel.Phase.CASING and not level.packs.any(func(p: Pack) -> bool: return p.state == Pack.State.HOSTILE), "nobody has seen them")
	Run.approach = Run.Approach.CASE
	level.free()


func _path_length(path: PackedVector3Array) -> float:
	if path.is_empty():
		return INF
	var total := 0.0
	for i in path.size() - 1:
		total += path[i].distance_to(path[i + 1])
	return total


func _test_room_doors() -> void:
	section("doors between rooms")
	var level := await _level(41, "den", Run.Approach.CASE, 6)
	check(not level.room_doors.is_empty() and level.room_doors.size() < level.tiles.size(), "some rooms have doors, not all (%d of %d)" % [level.room_doors.size(), level.tiles.size() - 1])
	_clear_out(level)
	var door: RoomDoor = level.room_doors[0]
	var hero := level.heroes[0]
	var near := door.global_transform * Vector3(0, 0, 2.0)
	var far := door.global_transform * Vector3(0, 0, -2.0)
	hero.global_position = level._ground(near) + Vector3.UP * 0.05
	await ticks(3)
	check(door.shut and not hero.can_see(far + Vector3.UP * 1.5), "shut, it blocks sight, and so muffles noise")
	var orc := Fighter.spawn("orc_raider", Enemies.data("orc_raider"), Fighter.Faction.DENIZEN)
	level.add_child(orc)
	orc.process_mode = Node.PROCESS_MODE_DISABLED
	orc.global_position = level._ground(door.global_transform * Vector3(0, 0, -0.7))
	await ticks(3)
	check(not door.shut, "a denizen walking up pushes it open")
	await ticks(30)
	check(hero.can_see(far + Vector3.UP * 1.5), "open, you see through")
	door.use(hero)
	check(not door.shut, "it won't shut on someone in the doorway")
	orc.global_position = level._ground(far + door.global_basis.z * -2.0)
	await ticks(3)
	door.use(hero)
	await ticks(30)
	check(door.shut and not hero.can_see(far + Vector3.UP * 1.5), "a hero shuts it again")
	# A player walks straight at it: it gives, even though the leaf stops them dead first.
	check(level.driver(hero) != null, "(the hero is a player's)")
	level.players[0].process_mode = Node.PROCESS_MODE_DISABLED
	hero.global_position = level._ground(door.global_transform * Vector3(0, 0, 1.6)) + Vector3.UP * 0.05
	for i in 90:
		hero.intent.move = -door.global_basis.z
		await ticks(1)
	check(not door.shut, "a player walking into it pushes it open")
	level.players[0].process_mode = Node.PROCESS_MODE_INHERIT
	orc.retire()
	level.free()


## Every raised or sunken floor can be walked to and from, along the path the nav mesh gives.
func _test_ramps() -> void:
	section("ramps up and down")
	await _walk_rows([["pit.tscn", Vector3(-3, -4, 0), Vector3(-7, 0, 7)], ["pit.tscn", Vector3(-7, 0, 7), Vector3(-3, -4, 0)], ["undercroft.tscn", Vector3(4, 0, 6), Vector3(-6, 2, -2)], ["undercroft.tscn", Vector3(-6, 2, -2), Vector3(4, 0, 6)], ["chapel.tscn", Vector3(0, 0, -2.5), Vector3(-3, 2.9, 9)], ["chapel.tscn", Vector3(-3, 2.9, 9), Vector3(0, 0, -2.5)], ["warren.tscn", Vector3(-3, 0, 3), Vector3(3, 0, -3)], ["cistern.tscn", Vector3(-4, 0, -5), Vector3(4, -2.5, 0)], ["cistern.tscn", Vector3(4, -2.5, 0), Vector3(4, 0, 5)], ["sinkhole.tscn", Vector3(-4, 0, -5), Vector3(0, -3, 4.5)], ["sinkhole.tscn", Vector3(0, -3, 4.5), Vector3(-4, 0, 7)],
		["well.tscn", Vector3(-8, 0, 4.5), Vector3(-4.5, -4, 2)], ["well.tscn", Vector3(-1, -4, 2), Vector3(0, 0, 16)],
		["audience_hall.tscn", Vector3(0, 0, 0), Vector3(0, 1.2, -9)], ["audience_hall.tscn", Vector3(0, 1.2, -9), Vector3(7, 0, 8)],
		["cells.tscn", Vector3(0, 0, -9), Vector3(7, 0, 5)]])


## The Overlook's ledge and the Collapsed Hall's way over (Jaquaysed dungeons).
func _test_high_ways() -> void:
	section("ledges and ways over")
	await _walk_rows([["overlook.tscn", Vector3(0, 0, -7), Vector3(-6, 2.9, 6)], ["overlook.tscn", Vector3(-6, 2.9, 6), Vector3(4, 0, 0)],
		["collapsed_hall.tscn", Vector3(0, 0, -10), Vector3(4.75, 2.9, 0)], ["collapsed_hall.tscn", Vector3(4.75, 2.9, 0), Vector3(1, 0, 10.5)],
		["collapsed_hall.tscn", Vector3(-2, 2.9, -2), Vector3(-3, 0, 5)]])
	var ledge_over_post := false
	var print_data := Stitcher.blueprint("res://scenes/tiles/overlook.tscn")
	var tile: Node3D = (load("res://scenes/tiles/overlook.tscn") as PackedScene).instantiate()
	for marker in tile.get_children():
		if marker is TileMarker and marker.kind == TileMarker.Kind.ENEMY and absf(marker.position.x - -4.5) < Falls.PLUNGE_REACH + 0.5 and marker.position.z > -2.0:
			ledge_over_post = true
	tile.free()
	check(ledge_over_post and print_data.doors.size() == 3, "the Overlook's guards stand within a plunge of the ledge")


func _walk_rows(rows: Array) -> void:
	for row in rows:
		var level: NodeLevel = null
		var tile: Stitcher.Placed = null
		for s in 40:
			level = await _level(700 + s, "den", Run.Approach.CASE, 6)
			for p in level.tiles:
				if p.path.ends_with(row[0]):
					tile = p
			if tile:
				break
			level.free()
		_clear_out(level)
		var hero := level.heroes[0]
		var goal: Vector3 = tile.at * row[2]
		hero.global_position = level._ground(tile.at * row[1]) + Vector3.UP * 0.05
		await ticks(5)
		var map := hero.get_world_3d().navigation_map
		var path := NavigationServer3D.map_get_path(map, hero.global_position, goal, true)
		var i := 1
		for t in 900:
			while i < path.size() and hero.global_position.distance_to(path[i]) < 0.7:
				i += 1
			if i >= path.size():
				break
			var d := path[i] - hero.global_position
			d.y = 0
			hero.intent.move = d.normalized()
			await ticks(1)
		var ended := tile.at.affine_inverse() * hero.global_position
		check(ended.distance_to(row[2]) < 1.2, "%s: %s to %s on foot (ended %s, path %d)" % [row[0], row[1], row[2], ended, path.size()])
		level.free()


func _test_water() -> void:
	section("wading")
	var level: NodeLevel = null
	var tile: Stitcher.Placed = null
	for s in 40:
		level = await _level(800 + s, "den", Run.Approach.CASE, 6)
		for p in level.tiles:
			if p.path.ends_with("flooded.tscn"):
				tile = p
		if tile:
			break
		level.free()
	check(tile != null, "a flooded hall turns up")
	if tile == null:
		return
	_clear_out(level)
	var hero := level.heroes[0]
	level.players[0].process_mode = Node.PROCESS_MODE_DISABLED
	var paces: Array[float] = []
	for spot: Vector3 in [Vector3(5, 0, -6), Vector3(-2.5, 0, -6)]:
		hero.global_position = level._ground(tile.at * spot) + Vector3.UP * 0.05
		await ticks(10)
		var from := hero.global_position
		for i in 60:
			hero.intent.move = tile.at.basis * Vector3(0, 0, 1)
			await ticks(1)
		paces.append(hero.global_position.distance_to(from))
	check(hero.has_effect("wading"), "in the water, you wade")
	check(paces[1] < paces[0] * 0.65 and paces[1] > paces[0] * 0.3, "at about half pace (%.1f m dry, %.1f m wading)" % paces)
	level.players[0].process_mode = Node.PROCESS_MODE_INHERIT
	level.free()


func _test_crew_rules() -> void:
	section("the support crew, on paper")
	Run.start("warrior", 5)
	var crew := Run.crew
	check(crew.soldiers == Followers.ENDLESS_SOLDIERS and crew.followers.is_empty(), "the endless dungeon starts with %d Soldiers" % Followers.ENDLESS_SOLDIERS)
	check(is_equal_approx(Followers.danger(["goblin_cutter", "goblin_cutter", "goblin_spear"]), 0.75) and Followers.danger(["bandit", "bandit", "bandit"]) == 3.0
		and Followers.danger(["orc_raider", "orc_raider"]) == 4.0, "Danger: monster levels, a Minion a quarter")
	var at := crew.hold(2, ["Exposed"] as Array[String])
	check(crew.reinforcement() == 2 and at.qualities.size() == 1 and at.qualities[0] == "Exposed", "4 Soldiers, Exposed: Reinforcement 2")
	var tension := Tension.value
	check(crew.meet(0.75).outcome == "driven" and Tension.value == tension + 1.0 and crew.soldiers == 4, "a weaker patrol is driven off, and the noise is Tension +1")
	check(crew.meet(2.0).outcome == "held" and crew.soldiers == 3, "an even one costs a Soldier")
	var broke := crew.meet(9.0)
	check(broke.outcome == "broke" and broke.lost >= 1 and crew.soldiers == 3 - broke.lost, "a stronger one breaks through, and 1d4 die (%d)" % broke.lost)
	check(crew.meet(0.0).outcome == "quiet", "and no patrol at all is quiet")

	crew.soldiers = 4
	crew.new_delve()
	crew.hold(1, [] as Array[String])
	crew.hold(1, [] as Array[String])
	check(crew.checkpoints.size() == 1, "resting at the same place again is the same Checkpoint")
	crew.hold(3, [] as Array[String])
	check(crew.on_the_line() == 1 and crew.at_hand() == 3 and not crew.cut, "moving on leaves 1 Soldier on the line")
	crew.soldiers = 2
	crew.hold(4, [] as Array[String])
	check(crew.on_the_line() == 2 and crew.at_hand() == 0 and not crew.cut, "the last Soldier stays behind too, and nobody holds the front")
	crew.hold(5, [] as Array[String])
	check(crew.cut, "a Checkpoint left with nobody cuts the line")

	crew.soldiers = 4
	crew.new_delve()
	var captain := crew.recruit("sellsword")
	crew.assign(captain, "Captain")
	crew.hold(1, [] as Array[String])
	check(Crew.works_at(captain) == 1 and crew.reinforcement() == 5, "a level 0 Sellsword captains at level 1: suited")
	captain.loyalty = 9
	check(Crew.works_at(captain) == 2, "Devoted: a level higher")
	captain.loyalty = 2
	check(Crew.works_at(captain) == 0, "Restless: a level lower")
	captain.loyalty = 1
	check(crew.post_level("Captain") == -1 and crew.reinforcement() == 4, "Breaking: they won't do it")
	captain.loyalty = 5
	var scribe := crew.recruit("rune_scribe")
	crew.assign(scribe, "Engineer")
	var fort := crew.hold(2, ["Exposed"] as Array[String])
	check(fort.qualities.is_empty(), "an Engineer takes Exposed off a new Checkpoint")
	scribe.level = 2
	fort = crew.hold(3, ["Exposed"] as Array[String])
	check(fort.qualities.size() == 1 and fort.qualities[0] == "Chokepoint", "and at level 3, makes it a Chokepoint too")
	var other := crew.recruit("wanderer")
	crew.assign(other, "Engineer")
	check(scribe.post == "" and other.post == "Engineer", "one Officer a post")

	crew.followers.clear()
	var counter := crew.recruit("sellsword")
	counter.archetype = 6  # Coin-Counter
	var zealot := crew.recruit("hedge_druid")
	zealot.archetype = 3
	Run.coins = 100
	crew.pay_wages()
	check(Run.coins == 90 and counter.loyalty == 6 and zealot.loyalty == 5, "wages: 5 a head at level 0, and a Coin-Counter likes being paid")
	Run.coins = 0
	crew.pay_wages()
	check(counter.loyalty == 3 and zealot.loyalty == 3, "missed wages: -2, and a Coin-Counter takes it worse")
	crew.new_scene()
	crew.moved("boon")
	crew.moved("boon")
	check(zealot.loyalty == 2 and counter.loyalty == 3, "a Zealot hates a shrine bargain, once a scene")
	crew.new_delve()
	crew.rested()
	crew.rested()
	check(zealot.loyalty == 1 and counter.loyalty == 2, "a second rest down there costs everyone Loyalty")
	zealot.loyalty = 0
	counter.loyalty = 0
	Run.coins = 100
	var gone := crew.arrive_in_town()
	check(crew.followers.is_empty() and gone.size() == 2 and Run.coins == 100, "at 0 they leave at the next town")
	var thief := crew.recruit("wanderer")
	thief.archetype = 1  # Ruthless Scoundrel
	thief.loyalty = 0
	crew.arrive_in_town()
	check(Run.coins == 75, "and a Ruthless Scoundrel takes a quarter of the purse")

	Run.start_party(HeroKits.companions(), 5, "barrow")
	crew = Run.crew
	check(crew.soldiers == 0, "a contract's crew is hired in town")
	var druid := crew.recruit("hedge_druid")
	crew.assign(druid, "Chirurgeon")
	Run.party[0].data.sheet.injuries = 2
	crew.hold(1, [] as Array[String])
	crew.rested()
	check(int(Run.party[0].data.sheet.injuries) == 1 and Run.party[0].exhaustion == 1.0, "a Chirurgeon mends an Injury at each rest")
	check(crew.capacity() > 0 and crew.used() == 1, "Followers take their levels +1 of what you can lead (%d of %d)" % [crew.used(), crew.capacity()])
	var j := Journey.out_to("barrow", 5)
	check(j.crew == 3 + crew.people(), "Followers and Soldiers ride with the wagon")


func _test_followers_rules() -> void:
	section("Followers who fight, on paper")
	Run.start("warrior", 5)
	var crew := Run.crew
	var sword := crew.recruit("sellsword")
	var druid := crew.recruit("hedge_druid")
	var monk := crew.recruit("wanderer")
	check(Followers.numbers(sword) == [8, 12, 12, 3.5] and Followers.numbers(monk) == [6, 11, 13, 3.5], "the table, with the Sellsword's DEF and HP and the Wanderer's ATK")
	druid.level = 7
	check(Followers.numbers(druid) == [49, 18, 19, 11.0], "past level 5: +7 HP and +1 DEF and ATK a level")
	druid.level = 1
	var d := Followers.fighter_data(sword)
	check(is_equal_approx(d.hp, 8.0 * HeroKits.HP_SCALE) and is_equal_approx(d.armor, 2.0 * Enemies.ARMOUR_PER_DEF) and d.weapon == "soldier_sword", "eight times the HP, armour from DEF, sword and shield")
	check(is_equal_approx(d.damage * Weapons.DATA.soldier_sword.heavy.damage, 3.5 * HeroKits.HP_SCALE * 12.0 / 20.0 * Followers.HOLD_BACK), "a heavy deals the table's damage, scaled by ATK as a denizen's is, held back")
	check(Followers.fighter_data(monk).noise == 0.0 and Followers.fighter_data(monk).speed > 1.0, "the Wanderer is silent, and quick")
	check(Attack.from_shot(Weapons.DATA.hex_hand, Dir.TOP, false).unblockable and not Attack.from_shot(Weapons.DATA.thorn_staff, Dir.TOP, false).unblockable,
		"the Hex can't be blocked or parried; the thorns can")
	check(Weapons.DATA.thorn_staff.ranged.range == 9.0 and Weapons.DATA.rune_rod.ranged.range == 18.0 and Weapons.DATA.hex_hand.ranged.range == 9.0, "30 ft, 60 ft and 30 ft")
	crew.assign(sword, Followers.SIDE)
	crew.assign(druid, Followers.SIDE)
	crew.assign(monk, Followers.SIDE)
	check(crew.at_side().size() == 2 and monk.post == "", "no more than two at your side")
	crew.soldiers = 0
	check(not crew.any(), "those at your side don't hold a Checkpoint")
	sword.loyalty = 1
	check(crew.coming().size() == 1 and crew.coming()[0] == druid, "a Breaking Follower won't come")
	sword.loyalty = 5
	crew.saved(sword)
	check(sword.loyalty == 7, "saving their life: +2")
	crew.left_behind(sword)
	check(sword.loyalty == 4, "leaving them behind: -3")
	druid.loyalty = 5
	crew.died(sword)
	check(not sword in crew.followers and druid.loyalty == 4 and monk.loyalty == 4, "a death: gone, and the rest -1")
	crew.assign(monk, Followers.SIDE)
	check(monk.post == Followers.SIDE and crew.summary().any(func(l: String) -> bool: return l.begins_with("At your side")), "room again, and the summary says who")


func _test_sound_files() -> void:
	section("sound files and channels")
	check(Sfx.NAMES.all(func(id: String) -> bool: return Sfx.has(id)), "every sound in the list is built and loads")
	check((Sfx._streams["amb_dungeon"] as AudioStreamWAV).loop_mode == AudioStreamWAV.LOOP_FORWARD and (Sfx._streams["hit"] as AudioStreamWAV).loop_mode == AudioStreamWAV.LOOP_DISABLED, "the places' air loops; a blow doesn't")
	check(Sfx.BUSES.all(func(bus: String) -> bool: return AudioServer.get_bus_index(bus) >= 0), "four channels")
	check(Sfx.bus_of("orc_spot") == "Voices" and Sfx.bus_of("nemesis_king") == "Voices" and Sfx.bus_of("drone") == "Ambience" and Sfx.bus_of("coin") == "Interface" and Sfx.bus_of("hit_crush") == "Effects", "each sound on its channel")
	check(Sfx.hit_for("Slash") == "hit_slash" and Sfx.hit_for("Crush") == "hit_crush" and Sfx.hit_for("Radiant") == "hit_magic", "blows by damage type, magic for the rest")
	check(Sfx.cast_for("Red") == "cast_red" and Sfx.cast_for("White or Green") == "cast_white" and Sfx.cast_for("") == "cast_white", "spells by colour")
	var cries := {"goblin_raider": "goblin", "orc_raider": "orc", "wolf": "beast", "rat": "vermin"}
	for id: String in cries:
		if Enemies.DATA.has(id):
			var foe := Fighter.spawn(id, Enemies.data(id), Fighter.Faction.DENIZEN)
			check(Sfx.voice_of(foe) == cries[id], "%s cries like a %s" % [id, cries[id]])
			foe.free()
	var before: Dictionary = Sfx.volumes.duplicate()
	Sfx.set_volume("Effects", 1.0)
	Sfx.next_volume("Effects")
	check(is_equal_approx(float(Sfx.volumes.Effects), 0.8) and Sfx.label("Effects") == "Effects: 80%" and AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Effects")) < -1.0, "a press turns a channel down a step")
	Sfx.set_volume("Effects", 0.0)
	Sfx.next_volume("Effects")
	check(is_equal_approx(float(Sfx.volumes.Effects), 1.0), "below silent it comes back at full")
	for bus: String in before:
		Sfx.set_volume(bus, float(before[bus]))


func _test_sound_events() -> void:
	section("what makes a sound")
	var arena := _arena()
	var hero := Fighter.spawn("warrior", HeroKits.fighter_data(HeroKits.companions()[0]), Fighter.Faction.PARTY)
	var orc := _foe(arena, "orc_raider", Vector3(0, 0, -1.8))
	arena.add_child(hero)
	hero.global_position = Vector3(0, 0.02, 0)
	orc.rotation.y = PI
	await ticks(2)
	Sfx.heard.clear()
	orc.max_hp = 999.0
	orc.hp = 999.0
	var swing := Attack.from_weapon(hero.weapon, Dir.TOP, false)
	swing.type = "Crush"
	orc.receive_attack(hero, swing)
	check("hit_crush" in Sfx.heard and "orc_hurt" in Sfx.heard, "a crushing blow lands with a crunch, and the orc cries out")
	Sfx.heard.clear()
	orc.take_damage(1.0, hero, "Slash")
	check(not "orc_hurt" in Sfx.heard, "but not at every scratch")
	Sfx.heard.clear()
	hero.take_damage(1.0, orc, "Slash")
	check(not Sfx.heard.any(func(id: String) -> bool: return id.ends_with("_hurt")), "heroes don't cry out")
	Sfx.heard.clear()
	hero.intent.dodge = true
	await ticks(2)
	check("dodge" in Sfx.heard, "a dodge whooshes")
	await ticks(30)
	Sfx.heard.clear()
	hero.velocity = Vector3.ZERO
	for t in 40:
		hero.intent.move = Vector3.RIGHT
		await ticks(1)
	check(Sfx.heard.any(func(id: String) -> bool: return id.begins_with("step_stone")), "walking, footsteps on stone")
	hero.intent.move = Vector3.ZERO
	check(Projectile.shot_sound(hero, {"label": "Crossbow"}) == "crossbow" and Projectile.shot_sound(hero, {"drops": true}) == "throw" and Projectile.shot_sound(hero, {"label": "Hex"}) == "cast_black", "shots by what looses them")
	arena.free()
	var level := await _level(140, "den", Run.Approach.CASE, 3)
	check(Sfx.place() == "dungeon", "a dungeon's air plays in a dungeon")
	var pack: Pack = level.packs[0]
	Sfx.heard.clear()
	pack.turn_hostile(level.heroes[0])
	var kind := Sfx.voice_of(pack.leader() if pack.leader() else pack.active_members()[0])
	check(kind.is_empty() or (kind + "_spot") in Sfx.heard, "the pack's leader cries out on seeing you (%s)" % kind)
	level.free()


func _test_elemental_savant() -> void:
	section("Elemental Savant, and marks kept on leaving")
	get_tree().paused = false
	Run.start_party(HeroKits.companions(), 5)
	var level := await _enter(_nodeinfo())
	_clear_out(level)
	var target := level.heroes[0]
	var savant := level.heroes[1]
	target.global_position = level._ground(savant.global_position + Vector3(2, 0, 0))
	savant.data.talents = ["elemental_savant:Shock"]
	savant.mana_dice = 3
	savant.mana_sides = 6
	savant.mana_tapped = 0
	savant.spent.erase("mana_corrupt")
	target.data.resists = ["Shock"]
	target.max_hp = 100.0
	target.hp = 100.0
	var foe := _dummy(level, target.global_position + Vector3(0, 0, 2))
	await ticks(1)
	var said: Array[String] = []
	var listen := func(_u: Node3D, _v: Node3D, text: String, _c: Color) -> void: said.append(text)
	Events.feature_used.connect(listen)
	check(Talents.savant(target, 5.0, "Slash", foe) == "Slash" and Spells.ready_dice(savant) == 3, "a scratch isn't worth a mana die")
	check(Talents.savant(target, 30.0, "Slash", savant) == "Slash", "nor a friend's blow")
	check(Talents.savant(target, 30.0, "Slash", foe) == "Shock" and Spells.ready_dice(savant) < 3 and "ELEMENTAL SAVANT: SHOCK" in said, "a heavy blow: a mana die makes it Shock, which they resist")
	var left := Spells.ready_dice(savant)
	check(Talents.savant(target, 30.0, "Slash", foe) == "Slash" and Spells.ready_dice(savant) == left, "once every 6s")
	savant.war_waits["savant"] = 0.0
	check(Talents.savant(target, 30.0, "Shock", foe) == "Shock" and Spells.ready_dice(savant) == left, "not when it's already the type")
	target.data.resists = []
	check(Talents.savant(target, 30.0, "Slash", foe) == "Slash" and Spells.ready_dice(savant) == left, "nor when they don't resist the type")
	target.data.resists = ["Shock"]
	savant.global_position = level._ground(target.global_position + Vector3(25, 0, 0))
	check(Talents.savant(target, 30.0, "Slash", foe) == "Slash", "out of reach, nothing")
	savant.global_position = level._ground(target.global_position + Vector3(2, 0, 0))
	var before := target.hp
	target.take_damage(40.0, foe, "Slash")
	var cold_hit := before - target.hp
	savant.mana_tapped = savant.mana_dice
	target.hp = 100.0
	target.take_damage(40.0, foe, "Slash")
	check(cold_hit > 0.0 and cold_hit < 100.0 - target.hp, "the blow lands softer for it")
	Events.feature_used.disconnect(listen)
	# Marks a check made on the member while here survive leaving; short-rest marks the hero cleared don't come back.
	Run.party[0].spent["counsel"] = 1
	Run.party[0].spent["snatch"] = 1
	target.spent.erase("snatch")
	level._pack_up()
	check(Run.party[0].spent.has("counsel") and not Run.party[0].spent.has("snatch"), "Counsel used here stays used after leaving")
	level.queue_free()


func _test_followers_level() -> void:
	section("Followers who fight, in a node")
	Run.start_party(HeroKits.companions(), 5)
	var crew := Run.crew
	var sword := crew.recruit("sellsword")
	var druid := crew.recruit("hedge_druid")
	druid.level = 1
	var scribe := crew.recruit("rune_scribe")
	crew.assign(sword, Followers.SIDE)
	crew.assign(druid, Followers.SIDE)
	crew.assign(scribe, "Captain")
	var level := await _enter(_nodeinfo())
	_clear_out(level)
	for h in level.heroes:
		h.max_hp = 9999.0
		h.hp = 9999.0
	check(level.followers.size() == 2 and level.followers.all(func(f: Fighter) -> bool: return f.is_follower() and f.faction == Fighter.Faction.PARTY),
		"the two at your side come in; the Captain stays at the Checkpoint")
	var sw := level.followers[0]
	var dr := level.followers[1]
	check(sw in level.party_fighters() and not sw in level.heroes and not sw in level.squad.members(), "foes see them; seats and the hero picker don't")
	await ticks(1)
	check(sw.brain is FollowerBrain and sw.brain.leader == level.marching_line()[-1] and dr.brain.leader == sw, "single file, behind the last hero")
	level.squad.command(Squad.Order.HOLD)
	check(sw.brain.order == Squad.Order.HOLD, "orders to everyone reach them")
	level.squad.command(Squad.Order.FORWARD)
	check(sw.brain.order == Squad.Order.FOLLOW, "but they never go first")
	level.squad.command(Squad.Order.FOLLOW)
	var hero := level.heroes[0]
	sw.global_position = level._ground(hero.global_position + hero.global_basis.x * 1.0)
	await ticks(1)
	check(is_equal_approx(Followers.shield_wall(hero, 10.0), 9.0), "Shield Wall: right beside the Sellsword, a tenth less")
	sw.add_dread_meter(5.0)
	check(is_zero_approx(sw.dread_meter), "no Dread for Followers")
	# Devoted: once a delve, they take the blow that would drop you.
	sword.loyalty = 9
	hero.hp = 5.0
	hero.take_damage(400.0)
	check(hero.is_up() and sw.hp < sw.max_hp and not crew.deed_left(sword), "a Devoted Follower throws themself in the way")
	hero.hp = 9999.0
	# Down and carried, and their Loyalty.
	sw.hp = 1.0
	sw.take_damage(400.0)
	check(sw.needs_help() and sw.carriable() == false and not sw.body_left(), "down: stabilise them first")
	var loyal := int(sword.loyalty)
	sw.stabilize()
	check(sw.carriable() and sword.loyalty == mini(loyal + 2, Followers.MOST_LOYALTY), "stable, they can be carried, and saving them is +2")
	sw.revive(1.0)
	# Mend: the Hedge Druid kneels by whoever is badly hurt.
	var other := level.heroes[1]
	other.global_position = level._ground(dr.global_position + dr.global_basis.x * 1.0)
	other.hp = other.max_hp * 0.2
	var before := other.hp
	await ticks(150)
	check(druid.get("mended", false) and other.hp > before, "the Hedge Druid mends a friend, once a rest")
	level.rest_beasts()
	check(not druid.has("mended") and dr.hp == dr.max_hp and sw.is_up(), "a rest heals them and gives Mend back")
	# Leaving one lying.
	sw.hp = 1.0
	sw.take_damage(400.0)
	loyal = int(sword.loyalty)
	level._followers_out()
	check(sword.loyalty == maxi(loyal - 3, 0) and is_equal_approx(float(sword.health), NodeLevel.CARRIED_OUT), "left lying, they crawl out after you: -3")
	# A death.
	druid.loyalty = 5
	sword.loyalty = 5
	dr.hp = 1.0
	dr.take_damage(400.0)
	dr._die()
	check(not druid in crew.followers and sword.loyalty == 4, "a Follower dies for good, and the others like it less")
	# A patrol through the Checkpoint: the Officers stand with you.
	level.call_the_officers(hero.global_position)
	check(level.followers.size() == 3 and level.followers[2].follower == scribe, "the Captain comes to fight the patrol")
	level.free()


func _test_crew_checkpoint() -> void:
	section("a Checkpoint at the fire")
	var level := await _level(41, "camp", Run.Approach.BREACH)
	_clear_out(level)
	var fire: Campfire
	for prop in level._props:
		if prop is Campfire:
			fire = prop
	check(fire != null, "a camp room has a fire")
	if fire == null:
		level.free()
		return
	var hero := level.heroes[0]
	Run.crew.soldiers = 40
	await ticks(2)
	fire.use(hero)
	check(not fire.enabled and Run.crew.checkpoints.size() == 1 and "Chokepoint" in Run.crew.here().qualities and Run.crew.rests == 1,
		"camping makes the camp room a Checkpoint, a Chokepoint")
	var packs := level.packs.size()
	Tension.reset(100.0)
	var through := false
	for i in 60:
		level._crew_checked = false
		Run.crew.new_delve()
		Run.crew.soldiers = 1
		if not level.hold_checkpoint():
			through = true
			break
	check(through and level.packs.size() == packs + 1 and not level.packs[-1].passing and level._assaulted, "a patrol that breaks through comes for you")
	fire.enabled = true
	Run.crew.soldiers = 0
	Run.crew.followers.clear()
	Run.crew.new_delve()
	level._crew_checked = false
	check(level.hold_checkpoint() and level.checkpoint.is_empty(), "with no crew, a fire is just a fire")
	Run.crew.cut = true
	check(not level.porters(), "a cut line has no porters")
	Run.crew.cut = false
	level.free()
	Tension.reset()

	for s in 30:
		level = await _level(600 + s, "cache", Run.Approach.CASE)
		if not level._traps.is_empty():
			break
		level.free()
		level = null
	check(level != null, "a cache with traps")
	if level:
		var trap: Trap = level._traps[0]
		check(level.read_around(trap.global_position, {"seer": 2.0, "scholar": -1.0}) >= 1 and trap.spotted, "the Seer's reading marks traps nearby")
		Run.crew.foresight = {"seer": 1000.0, "scholar": 1000.0}
		level._read_ahead()
		check(Run.crew.foresight.is_empty() and level._traps.all(func(t: Trap) -> bool: return t.spotted or not t.armed), "and a reading waits for the next place, then is spent")
		level.free()


func _test_crew_town() -> void:
	section("hiring, and holding the chart")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	Run.start_party(HeroKits.companions(), 5, "barrow", true)
	Run.coins = 200
	main.enter_town()
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	main._tavern()
	await ticks(1)
	var hire: Array = main._pause_menu.buttons.filter(func(b: Array) -> bool: return str(b[0]).begins_with("Hire a Soldier"))
	check(hire.size() == 1, "the tavern hires Soldiers")
	hire[0][1].call()
	await ticks(2)
	check(Run.crew.soldiers == 1 and Run.coins == 190, "one Soldier, %d coin" % Followers.SOLDIER)
	main._recruit()
	await ticks(1)
	check_fills(main._pause_menu, "recruiting")
	main._pause_menu.buttons[0][1].call()
	await ticks(2)
	check(Run.crew.followers.size() == 1 and Run.coins == 160 and main._pause_menu.heading == "Your Followers", "a Follower signs on for %d" % Followers.RECRUIT)
	var f: Dictionary = Run.crew.followers[0]
	main._follower(f)
	await ticks(1)
	check_fills(main._pause_menu, "a Follower")
	main._party_sheet(func() -> void: pass)
	await ticks(1)
	check_fills(main._pause_menu, "the party sheet")
	var pages: Array = main._pause_menu.buttons
	var hero_page := String(pages[0][2])
	check(pages.size() == Run.party.size() + Run.crew.followers.size() + 1 and hero_page.contains("Attributes") and hero_page.contains("Skills")
		and String(pages[Run.party.size()][2]).contains("In a fight:") and String(pages[Run.party.size()][2]).contains("Posts"),
		"the party sheet: every hero's attributes and skills, and what each Follower does")
	var owing: CharacterSheet = main._sheet_of(0)
	owing.freed.append(0)
	owing.owed_picks.append(0)
	owing.owed_advances = 1
	main._set_sheet(0, owing)
	for step in 2:
		main._party_sheet(func() -> void: pass)
		await ticks(1)
		var ask: Array = main._pause_menu.buttons.filter(func(b: Array) -> bool: return str(b[0]).begins_with("Choose a skill for"))
		check(ask.size() == 1, "a hero with folded skills has one to choose again (%d)" % step)
		if ask.is_empty():
			break
		ask[0][1].call()
		await ticks(1)
		check_fills(main._pause_menu, "choosing a skill again")
		var wants := "INT (Alchemy)"
		var row: Array = main._pause_menu.buttons.filter(func(b: Array) -> bool: return str(b[0]).begins_with(wants))
		check(row.size() == 1, "%s is offered" % wants)
		if row.size() == 1:
			row[0][1].call()
		await ticks(2)
	var settled: CharacterSheet = main._sheet_of(0)
	check(settled.skill_tier("INT (Alchemy)") == 2 and settled.owed_picks.is_empty() and settled.owed_advances == 0, "picked, then stepped up, and nothing more owed")
	main._follower(f)
	await ticks(1)
	var post: Array = main._pause_menu.buttons.filter(func(b: Array) -> bool: return str(b[0]).begins_with("Post: Captain"))
	post[0][1].call()
	await ticks(2)
	check(f.post == "Captain", "and takes a post")
	main.resume()
	main.queue_free()
	await ticks(2)

	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.begin("warrior", 5)
	await ticks(2)
	Run.current_id = 1
	DungeonMap.secure(Run.map.nodes[1])
	Run.crew.soldiers = 40
	main._map_rest()
	await ticks(2)
	var screen: MenuScreen = main._ui.get_child(-1)
	check(screen.heading == "The Checkpoint" and Run.crew.checkpoints.size() == 1 and Run.crew.rests == 1, "camping on the chart makes a Checkpoint")
	check_fills(screen, "the Checkpoint")
	main.show_map()
	await ticks(2)
	Tension.reset(100.0)
	for i in 60:
		Run.crew.new_delve()
		Run.crew.soldiers = 1
		main._map_rest()
		if main._rest_after_fight:
			break
	check(main._rest_after_fight and Run.map.nodes[1].has("assault"), "a patrol that breaks through has to be fought there first")
	main._rest_after_fight = false
	Run.map.nodes[1].erase("assault")
	Tension.reset()
	main.queue_free()
	await ticks(2)


func _test_party_size() -> void:
	section("fewer heroes, down to one")
	var mine: Array[CharacterSheet] = [HeroKits.companions()[2]]
	check(HeroKits.fill_party_with(mine, 1).size() == 1 and HeroKits.fill_party_with(mine, 2).size() == 2 and HeroKits.fill_party_with(mine).size() == 4,
		"a party of one, two or four")
	mine.append(HeroKits.companions()[0])
	check(HeroKits.fill_party_with(mine, 1).size() == 2, "the players' own heroes always go")
	Run.start_party(HeroKits.fill_party_with([HeroKits.companions()[0]] as Array[CharacterSheet], 1), 9)
	var alone := NodeLevel.new()
	alone.setup({"id": 1, "name": "Test", "kind": "den", "seed": 9, "chain": 3, "threat": 3, "race": "goblin", "shrine": false})
	Run.start_party(HeroKits.fill_party_with([HeroKits.companions()[0]] as Array[CharacterSheet], 2), 9)
	var pair := NodeLevel.new()
	pair.setup({"id": 1, "name": "Test", "kind": "den", "seed": 9, "chain": 3, "threat": 3, "race": "goblin", "shrine": false})
	check(int(alone.info.budget) == int(pair.info.budget) - 1, "alone, the dungeon sends one less (%d against %d)" % [alone.info.budget, pair.info.budget])
	alone.free()
	pair.free()

	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.choose_hero()
	await ticks(1)
	var screen: MenuScreen = main._ui.get_child(-1)
	var size_entry: Array = screen.buttons.filter(func(b: Array) -> bool: return str(b[0]).begins_with("Party: "))
	check(size_entry.size() == 1 and str(size_entry[0][0]) == "Party: 4 heroes", "choosing a hero says how many go down")
	size_entry[0][1].call()
	await ticks(2)
	screen = main._ui.get_child(-1)
	check(screen.buttons.any(func(b: Array) -> bool: return str(b[0]) == "Party: alone") and screen.lines[0] == "You go down alone.", "and goes round to alone")
	screen.buttons[1][1].call()
	await ticks(3)
	check(Run.party.size() == 1 and main._ui.get_child(0) is MapScreen, "a run of one")
	main._party_size = HeroKits.PARTY_SIZE
	main.queue_free()
	await ticks(2)
	# Deleting characters you've made.
	var gone := _paladin()
	gone.name = "Delia Gone"
	gone.id = "delete-test-gone"
	var stays := _paladin()
	stays.name = "Stan Stays"
	stays.id = "delete-test-stays"
	Roster.add(gone)
	Roster.add(stays)
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.choose_hero()
	await ticks(1)
	screen = main._ui.get_child(-1)
	var delete: Array = screen.buttons.filter(func(b: Array) -> bool: return str(b[0]) == "Delete a character")
	check(delete.size() == 1, "the hero picker offers to delete a character")
	delete[0][1].call()
	await ticks(1)
	screen = main._ui.get_child(-1)
	var names: Array = screen.buttons.map(func(b: Array) -> String: return str(b[0]))
	check(names.any(func(n: String) -> bool: return n.begins_with("Delia Gone")) and not names.any(func(n: String) -> bool: return n.begins_with(HeroKits.companions()[0].name)), "it lists your own heroes, not the companions")
	screen.buttons.filter(func(b: Array) -> bool: return str(b[0]).begins_with("Delia Gone"))[0][1].call()
	await ticks(1)
	screen = main._ui.get_child(-1)
	check(Roster.has("delete-test-gone") and screen.heading == "Delete Delia Gone?", "and asks first")
	screen.buttons.filter(func(b: Array) -> bool: return str(b[0]).begins_with("Delete Delia"))[0][1].call()
	await ticks(1)
	check(not Roster.has("delete-test-gone") and Roster.has("delete-test-stays"), "deleted, and only them")
	Roster.remove("delete-test-stays")
	main.queue_free()
	await ticks(2)


func _test_marching() -> void:
	section("the marching order")
	Run.start_party(HeroKits.companions(), 5)
	check(Run.march() == ([0, 1, 2, 3] as Array[int]), "with no order set, you walk first and the rest as they came")
	Run.march_first(2)
	check(Run.march() == ([2, 0, 1, 3] as Array[int]), "someone else can walk first")
	Run.march_last(2)
	check(Run.march() == ([0, 1, 3, 2] as Array[int]), "or last")
	Run.marching.assign([2, 0, 1, 3])
	var level := NodeLevel.new()
	level.setup({"id": 1, "name": "Test", "kind": "den", "seed": 33, "chain": 3, "threat": 3, "race": "goblin", "shrine": false})
	add_child(level)
	while not level.ready_to_play:
		await get_tree().physics_frame
	_clear_out(level)
	var me := level.player
	var mine := level.heroes[0]
	var rogue := level.heroes[2]
	for i in int(NodeLevel.CALM_TO_LEAD * 60) + 30:
		await ticks(1)
		if me.leading:
			break
	check(me.leading and me.fighter == rogue and me.own == mine and me.camera.wide, "out of a fight, you walk whoever is first in line")
	check(mine.brain.active and level.driver(mine) == null, "and your own hero walks on their own")
	check(level.heroes[0].brain.leader == rogue and level.heroes[1].brain.leader == level.heroes[0] and level.heroes[3].brain.leader == level.heroes[1],
		"single file, each behind the one ahead")
	check(Run.lead == 0, "you're still your own hero")
	level._last_struck = level.clock
	await ticks(2)
	check(not me.leading and me.fighter == mine and not me.camera.wide, "a blow, and you're your own hero again")
	check(level.heroes[3].brain.leader == mine, "and the party gathers on you")
	for i in int(NodeLevel.CALM_TO_LEAD * 120) + 30:  # the blow's quiet, then the wait
		await ticks(1)
		if me.leading:
			break
	check(me.leading, "once it's quiet, the one in front leads again")
	rogue.take_damage(rogue.max_hp * 3.0, null)
	await ticks(2)
	check(not me.leading and me.fighter == mine, "if they fall, you're back")
	Run.marching.clear()
	level.free()


func _test_reclaim() -> void:
	section("the Bloom takes back cleared ground")
	Run.start("warrior", 77)
	var map := Run.map
	for node: Dictionary in map.nodes:
		node.status = DungeonMap.Status.SECURED
	var here := 1
	check(map.reclaim(0, here) == 0, "Dormant takes nothing back")
	var changed := map.reclaim(1, here)
	check(changed == map.nodes.size() - 2 and map.nodes[0].status == DungeonMap.Status.SECURED and map.nodes[here].status == DungeonMap.Status.SECURED,
		"a tier up: every cleared place but the way in and where you stand (%d)" % changed)
	var other: Dictionary = map.nodes[2]
	check(other.status == DungeonMap.Status.BYPASSED and other.reclaimed == 1, "no longer counted as cleared")
	map.reclaim(3, here)
	check(other.reclaimed == 3, "and it remembers the worst tier it saw")
	DungeonMap.secure(other)
	check(other.status == DungeonMap.Status.SECURED and not other.has("reclaimed"), "cleared again, it's yours")
	# Back in a place you cleared, after the Bloom has had it.
	var info := _nodeinfo({"seed": 4343, "chain": 6})
	var level := await _enter(info)
	for pack in level.packs:
		for m in pack.members:
			m.state = Fighter.State.DEAD
			m.retire()
	for trap in level._traps:
		trap.disable()
	level._remember()
	level.free()
	info.reclaimed = 3
	level = await _enter(info)
	check(level._traps.all(func(t: Trap) -> bool: return t.armed and not t.spotted), "its traps are set and hidden again")
	check(level.packs.filter(func(p: Pack) -> bool: return not p.active_members().is_empty()).size() == 1, "In Bloom, one pack has moved back in")
	var sides := level.tiles.filter(func(p: Stitcher.Placed) -> bool: return p.branch).size()
	check((level.overgrown != null) == (sides > 0), "a side way has grown shut (%d side rooms)" % sides)
	level.free()


func _test_stealth() -> void:
	section("stealth")
	var level := await _level(7, "den", Run.Approach.CASE)
	var hero := level.player.fighter
	hero.crouched = false
	var upright := hero.visibility()
	hero.crouched = true
	check(hero.visibility() < upright * 0.7, "crouching hides you (%.2f -> %.2f)" % [upright, hero.visibility()])
	hero.add_effect("vanish", 1.0)
	check(hero.visibility() == 0.0, "vanish hides you completely")
	# A silent, unwitnessed kill must not raise the alarm.
	var pack := level.packs[0]
	for extra in pack.members.slice(1):
		extra.retire()
		extra.pacified = true
	for other in level.packs.slice(1):
		for m in other.members:
			m.retire()
			m.pacified = true
	var foe := pack.members[0]
	foe.brain.patrol.clear()
	hero.effects.clear()
	hero.global_position = foe.global_position - foe.forward() * 1.3
	hero.rotation.y = foe.rotation.y
	foe.brain._wait = 99.0
	hero.intent.special = 1
	await ticks(45)
	check(foe.state == Fighter.State.DEAD, "Cutthroat kills an unaware foe from behind (hp %.0f, mood %d)" % [foe.hp, foe.brain.mood])
	check(not level.went_loud, "and nobody hears about it")
	check(level.phase == NodeLevel.Phase.SECURED, "killing the last one secures the node")
	level.free()


func _archer(arena: Node3D, hero: String, gap: float) -> Array[Fighter]:
	var pair := _duelists(arena, gap)
	pair[0].free()
	var me := Fighter.spawn(hero, Characters.DATA[hero], Fighter.Faction.PARTY)
	arena.add_child(me)
	me.global_position = Vector3(0, 0.02, 0)
	me.target = pair[1]
	pair[1].target = me
	return [me, pair[1]]


func _test_ranged() -> void:
	section("mage and ranger")
	var seen: Array = []
	var on_hit := func(_a: Node3D, _v: Node3D, result: int, _p: Vector3) -> void: seen.append(result)
	Events.hit_resolved.connect(on_hit)
	for hero: String in ["mage", "ranger"]:
		for dir in Dir.ALL:
			for guard in Dir.ALL:
				var arena := _arena()
				var pair := _archer(arena, hero, 8.0)
				await ticks(3)
				pair[0].intent.special = 0
				await ticks(20)
				check(pair[0].ranged_mode, "%s: X switches to ranged" % hero)
				pair[0].guard = dir
				pair[1].guard = guard
				seen.clear()
				var hp := pair[1].hp
				pair[0].intent.light = true
				await ticks(75)
				var label := "%s %s shot into %s guard" % [hero, Dir.NAME[dir], Dir.NAME[guard]]
				var blocked := hero == "ranger" and Dir.mirror(dir) == guard
				check(seen == [Fighter.Result.BLOCKED if blocked else Fighter.Result.HIT], label + ": %s" % str(seen))
				check((pair[1].hp == hp) == blocked, label + " damage")
				arena.free()
	# No guard in ranged mode, guard back in melee.
	for ranged: bool in [true, false]:
		var arena := _arena()
		var pair := _archer(arena, "mage", 1.8)
		pair[0].ranged_mode = ranged
		await ticks(3)
		pair[0].guard = Dir.TOP
		pair[1].guard = Dir.TOP
		seen.clear()
		pair[1].intent.light = true
		await ticks(60)
		check(seen == [Fighter.Result.HIT if ranged else Fighter.Result.BLOCKED], "mage %s block while %s" % ["can't" if ranged else "can", "channelling" if ranged else "in melee"])
		arena.free()
	# Riders
	for row: Array in [["mage", Dir.TOP, "burn"], ["mage", Dir.LEFT, "slowed"], ["ranger", Dir.LOW, "slowed"]]:
		var arena := _arena()
		var pair := _archer(arena, row[0], 6.0)
		pair[0].ranged_mode = true
		await ticks(3)
		pair[0].guard = row[1]
		pair[0].intent.light = true
		await ticks(55)
		check(pair[1].has_effect(row[2]), "%s %s shot leaves %s" % [row[0], Dir.NAME[row[1]], row[2]])
		arena.free()
	# Unlocked shots follow the crosshair.
	var range_arena := _arena()
	var duo := _archer(range_arena, "ranger", 8.0)
	duo[0].ranged_mode = true
	duo[0].target = null
	duo[0].rotation.y = 1.0
	duo[1].guard = Dir.LOW
	await ticks(3)
	seen.clear()
	duo[0].intent.light = true
	for i in 70:
		duo[0].intent.aim = duo[1].chest()
		duo[0].intent.face = Vector3.FORWARD
		await ticks(1)
	check(seen == [Fighter.Result.HIT], "free aim hits what the crosshair is on: %s" % str(seen))
	range_arena.free()
	Events.hit_resolved.disconnect(on_hit)


func _test_traps() -> void:
	section("disarming traps")
	var level := await _level(102, "cache", Run.Approach.CASE)
	for foe: Fighter in get_tree().get_nodes_in_group("fighters"):
		if foe.faction == Fighter.Faction.DENIZEN:
			foe.pacified = true
			foe.retire()
	var me := level.player.fighter
	check(not level._traps.is_empty(), "there are traps to test")
	var trap := level._traps[0]
	var before := Tension.value
	me.global_position = trap.global_position + trap.global_transform.basis.z * 1.4
	await ticks(10)
	check(trap.spotted, "the scout spots it")
	check("disarm" in level.player.prompt, "and is told how to disarm it: '%s'" % level.player.prompt)
	Input.action_press("interact")
	await ticks(30)
	check(trap.armed, "disarming takes a moment")
	await ticks(60)
	Input.action_release("interact")
	check(not trap.armed, "holding interact disarms it")
	me.global_position = trap.global_position
	await ticks(10)
	check(me.hp == me.max_hp and Tension.value - before < 2.0, "walking over it is now safe")
	var held: Array[float] = []
	var hurt: Array[float] = []
	for tier in 4:
		me.data = me.data.duplicate()
		me.data.agility = tier
		hurt.append(Talents.trap_hurt(me, 100.0))
		trap.kind = Trap.Kind.PIT
		me.effects.erase("root")
		trap._spring(me)
		held.append(float(me.effects.get("root", 0.0)))
		me.heal(1000.0)
	check(hurt[0] == hurt[1] / 0.75 and hurt[1] > hurt[2] and hurt[2] > hurt[3] and held[0] > held[1] and held[1] > held[2] and held[2] > held[3],
		"each tier of Agility takes less from a trap, and is held for less time (%s, %s)" % [hurt, held])
	level.free()


func _test_retreat() -> void:
	section("retreat and returning")
	Run.start("warrior", 5)
	var info := {"id": 1, "name": "Test", "kind": "den", "seed": 777, "chain": 4, "threat": 4, "race": "goblin"}
	var level := await _enter(info)
	var total := level.enemies_left()
	var entrance: DungeonDoor
	for thing in get_tree().get_nodes_in_group("interactables"):
		if thing is DungeonDoor and thing.kind == DungeonDoor.Kind.ENTRANCE:
			entrance = thing
	check(entrance != null and entrance.can_use(level.player.fighter), "there is a way back")
	level.packs[0].members[0]._die()
	var left := level.enemies_left()
	check(left == total - 1, "one fewer")
	level.packs[-1].turn_hostile(level.heroes[0])
	level.heroes[1].take_damage(9999.0)
	check(level.left_behind() == [level.heroes[1]], "leaving now would abandon the fallen")
	check(entrance.prompt_for(level.heroes[0]).contains(level.heroes[1].display_name), "and the door says so")
	level.heroes[1].stable = true
	level.heroes[0].pick_up(level.heroes[1])
	check(level.left_behind().is_empty(), "unless you carry them")
	var used := 0
	for prop in level._props:
		prop.restore_used()
		used += 1
	var tension := Tension.value
	var out: Array = []
	level.retreated.connect(func(secured: bool) -> void: out.append(secured))
	entrance.use(level.heroes[0])
	await ticks(45)
	check(out == [false], "you can fall back mid-fight")
	check(Tension.value > tension + Tension.RETREAT - 1.0, "it costs Tension")
	check(Run.party[1].alive and Run.party[1].hp > 0.0, "whoever you carry gets out alive")
	level.free()
	Tension.add(60.0)  # a changed dungeon must not reshuffle a node you've already seen
	level = await _enter(info)
	check(level.enemies_left() == left, "the dead stay dead (%d, expected %d)" % [level.enemies_left(), left])
	check(level._props.size() == used and level._props.all(func(p: Interactable) -> bool: return not p.enabled), "opened chests stay open")
	level.free()
	Tension.reset()


func _enter(info: Dictionary) -> NodeLevel:
	var level := NodeLevel.open(info)
	add_child(level)
	while not level.ready_to_play:
		await get_tree().physics_frame
	return level


func _test_escape() -> void:
	section("breaking away")
	var level := await _level(33, "den", Run.Approach.CASE)
	var pack := level.packs[0]
	pack.turn_hostile(level.player.fighter)
	await ticks(2)
	check(Tension.fighting, "a pack on your heels counts as a fight")
	for hero in level.heroes:
		hero.add_effect("smoked", 60.0)  # unlike vanish, attacking does not end it
	await ticks(60 * 20)
	check(not Tension.fighting, "once they lose you, it isn't")
	check(level.enemies_left() > 0, "they're still out there")
	level.free()


func _test_parley_in_level() -> void:
	section("parley inside a level")
	var talk := await _level(21, "den", Run.Approach.CASE)
	var window := ParleyWindow.new()
	talk.parley_requested.connect(func(s: ParleySession) -> void: window.session = s)
	var speaker := talk.player.fighter
	talk.start_parley(talk.packs[0], speaker)
	add_child(window)
	await ticks(2)
	speaker.take_damage(9999.0)
	await ticks(90)
	check(talk.player.enabled and not is_instance_valid(window), "losing the speaker ends the talk and returns control")
	talk.free()
	for how: String in ["passage", "fled", "walked_away", "hostile"]:
		var level := await _level(21, "den", Run.Approach.CASE)
		var pack := level.packs[0]
		var sessions: Array = []
		level.parley_requested.connect(func(s: ParleySession) -> void: sessions.append(s))
		level.start_parley(pack, level.player.fighter)
		check(sessions.size() == 1 and not level.player.enabled, "talking takes the controls")
		var count := pack.active_members().size()
		sessions[0]._finish(how)
		await ticks(5)
		check(level.player.enabled, "%s gives them back" % how)
		match how:
			"passage", "fled":
				check(count > 0 and pack.active_members().is_empty(), "%s resolves the pack" % how)
				check(not level.went_loud, "%s stays quiet" % how)
			"hostile":
				check(level.phase == NodeLevel.Phase.LOUD, "a failed talk goes loud")
		await ticks(30)
		level.free()


func _test_screens() -> void:
	section("screens and input")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(3)
	check_fills(main._ui.get_child(0), "title")
	main.show_controls()
	await ticks(3)
	check_fills(main._ui.get_child(0), "controls")
	main.choose_hero()
	await ticks(2)
	check(main._ui.get_child(0).buttons.size() == HeroKits.COMPANIONS.size() + 4, "the four companions are on offer, plus Create, Random, the party's size and Back")
	main.create_character()
	await ticks(2)
	# B steps back one screen at a time, and stops at the title.
	await _tap_b()
	check(not main._ui.get_child(0) is CreatorScreen and main._ui.get_child(0).heading == "Who are you?", "B goes back from creation to the hero list")
	await _tap_b()
	check(main._ui.get_child(0).heading == "The Black Bloom", "B goes back from hero to title")
	await _tap_b()
	check(main._ui.get_child(0).heading == "The Black Bloom", "B on the title does nothing")
	for i in 30:
		main.choose_hero()
		_press_random(main)
		var names := Run.party.map(func(m: Dictionary) -> String: return m.data.name)
		check(main._ui.get_child(0) is MapScreen and names.size() == 4 and names.all(func(n: String) -> bool: return names.count(n) == 1), "Random starts a run with four different heroes")
	main.show_controls()
	await ticks(2)
	await _tap_b()
	check(main._ui.get_child(0).heading == "The Black Bloom", "B closes the controls page")
	main.begin("warrior", 4)
	await ticks(5)
	var chart: MapScreen = main._ui.get_child(0)
	check(chart is MapScreen, "the node chart opens")
	check_fills(chart, "node chart")
	for n in Run.map.nodes:
		check(Rect2(Vector2.ZERO, chart.size).has_point(chart._at(n.id)), "chart node %d is on screen" % n.id)
	await _tap("interact")
	while main._level == null or not main._level.ready_to_play:
		await ticks(1)
	var level: NodeLevel = main._level
	check_fills(main._ui.get_child(0), "HUD")
	check(level.player.fighter.id == "warrior", "you drive who you picked")
	var start := level.player.fighter.global_position
	Input.action_press("move_forward")
	await ticks(40)
	Input.action_release("move_forward")
	check(level.player.fighter.global_position.distance_to(start) > 1.0, "the stick moves you")
	await _tap("swap_hero")
	check(level.player.fighter.id == "scout", "View swaps hero")
	var was_crouched := level.player.crouching
	await _tap("crouch")
	await ticks(2)
	check(level.player.fighter.crouched != was_crouched, "R3 toggles crouch")
	# Lock on to something put right in front of us.
	var foe := level.packs[0].members[0]
	var me := level.player.fighter
	foe.global_position = me.global_position + Vector3.FORWARD.rotated(Vector3.UP, level.player.camera.yaw) * 2.2
	Input.action_press("lock_on")
	await ticks(4)
	check(level.player.locked and me.target != null, "LT locks on")
	Input.action_press("aim_down")
	await ticks(3)
	check(me.guard == Dir.LOW, "right stick down sets the low guard")
	Input.action_release("aim_down")
	await _tap("light")
	await ticks(1)
	check(me.state == Fighter.State.WINDUP and me.attack.dir == Dir.LOW and not me.attack.heavy, "RB throws a light from that guard")
	await ticks(60)
	Input.action_press("modifier")
	await _tap("ability_up")
	Input.action_release("modifier")
	await ticks(50)
	check(me.cooldowns.has(me.abilities[4]), "LB + D-Pad up uses the fifth ability")
	# The two roses sit side by side, clear of each other, at about the same height.
	await ticks(60)
	var hud: Hud = main._ui.get_child(0)
	# Two fresh foes: raiders fall in one blow, and the partner has been busy. Everyone else sits out.
	var here := foe.global_position
	for other: Fighter in get_tree().get_nodes_in_group("fighters"):
		if other != me:
			other.process_mode = Node.PROCESS_MODE_DISABLED
			other.pacified = other.faction == Fighter.Faction.DENIZEN
	level._make_pack("goblin", ["hobgoblin", "hobgoblin"] as Array[String], [here])
	foe = level.packs[-1].members[0]
	var second := level.packs[-1].members[1]
	level.packs[-1].turn_hostile(me)  # locked onto someone who would still talk, A parleys
	second.pacified = true  # not a target until it's wanted
	second.process_mode = Node.PROCESS_MODE_DISABLED
	foe.process_mode = Node.PROCESS_MODE_DISABLED
	foe.global_position = me.global_position + me.forward() * 2.2
	foe.max_hp = 9999.0
	foe.hp = 9999.0
	me.max_hp = 9999.0
	me.hp = 9999.0
	await ticks(90)
	var cam: Camera3D = level.player.camera.camera
	var theirs := hud._project(cam, foe.global_position + Vector3.UP * 1.25 * float(foe.data.look.scale))
	var mine := hud.my_rose(cam, me, theirs)
	var raw := hud._project(cam, me.global_position + Vector3.UP * 1.25 * float(me.data.look.scale))
	print("  roses on a %s screen: yours %s (body %s), theirs %s, foe %.1fm away" % [hud.size, mine.round(), raw.round(), theirs.round(), me.flat_distance(foe)])
	var scale := 1080.0 / hud.size.y  # the headless window isn't the shape of a real one
	print("  at 1080p: %d apart, %d different in height, camera %.1fm back" % [(theirs.x - mine.x) * scale, absf(theirs.y - mine.y) * scale, level.player.camera._reach])
	check((theirs.x - mine.x) * scale > 185.0 and (theirs.x - mine.x) * scale < 300.0, "the roses are apart but close")
	check(absf(theirs.y - mine.y) * scale < 70.0, "and level with each other")
	check(mine.distance_to(raw) * scale < 60.0, "yours is on your body (%d off at 1080p)" % (mine.distance_to(raw) * scale))
	second.global_position = foe.global_position + me.global_basis.x * 0.9
	second.pacified = false
	# Three foes round the first: near left, right, and further off.
	level._make_pack("goblin", ["hobgoblin", "hobgoblin"] as Array[String], [here])
	level.packs[-1].turn_hostile(me)
	var third := level.packs[-1].members[0]
	var fourth := level.packs[-1].members[1]
	for extra: Fighter in [third, fourth]:
		extra.process_mode = Node.PROCESS_MODE_DISABLED
	var right := Vector3.RIGHT.rotated(Vector3.UP, level.player.camera.yaw)
	var away := Vector3.FORWARD.rotated(Vector3.UP, level.player.camera.yaw)
	third.global_position = foe.global_position
	foe.global_position += right * 0.6
	second.global_position = foe.global_position + right * 0.7
	fourth.global_position = foe.global_position + away * 1.2
	me.target = foe
	level.player._indicated.assign([foe])
	await ticks(2)
	check(level.player._candidates().size() == 4, "all four stand in the open")
	var visited: Array = [foe]
	for i in 3:
		await _tap_b()
		var left := [foe, second, third, fourth].filter(func(f: Fighter) -> bool: return not f in visited)
		left.sort_custom(func(a: Fighter, b: Fighter) -> bool: return me.flat_distance(a) < me.flat_distance(b))
		check(me.target == left[0], "B, press %d, goes to the nearest foe not yet locked" % (i + 1))
		visited.append(me.target)
	await _tap_b()
	check(me.target != null and me.target != visited[-1], "after the last one it goes round again")
	# Held, B turns the D-Pad into orders, and is no longer a tap.
	var on := me.target
	var spent := me.cooldowns.keys()
	Input.action_press("focus")
	await ticks(2)
	check(level.player.ordering(), "holding B opens the orders")
	await _tap("ability_left")
	check(level.squad.order == Squad.Order.HOLD and not level.squad.firm, "D-Pad left: hold")
	await _tap("ability_left")
	check(level.squad.firm, "again: hold fast")
	await _tap("ability_down")
	check(level.squad.order == Squad.Order.RETREAT and not get_tree().paused, "D-Pad down: fall back, no questions")
	await _tap("ability_down")
	check(get_tree().paused and main._pause_menu.heading == "Every man for himself?", "again: the game stops and asks")
	Input.action_release("focus")
	await ticks(3)
	main._pause_menu.buttons[0][1].call()
	await ticks(3)
	check(not get_tree().paused and not level.squad.firm, "saying no leaves them falling back")
	check(me.target == on, "giving orders doesn't change target")
	check(me.cooldowns.keys().all(func(id: String) -> bool: return id in spent), "or use an ability")
	level.squad.command(Squad.Order.FOLLOW)
	# A real A press dodges while locked, and never swaps or interacts.
	me._enter(Fighter.State.FREE)
	me.stamina = me.max_stamina
	me.exhausted = false
	await _tap_button(JOY_BUTTON_A)
	check(me.state == Fighter.State.DODGE, "A dodges")
	Input.action_release("lock_on")
	await ticks(40)
	main.pause()
	await ticks(2)
	check(get_tree().paused, "pause pauses")
	var resting := me.state
	await _tap_b()
	check(not get_tree().paused and main._pause_menu == null, "B closes the pause menu")
	check(me.state == resting and me.state != Fighter.State.DODGE, "and that press doesn't make you dodge")
	for wanted: bool in [true, false]:
		await _tap_button(JOY_BUTTON_START)
		check(get_tree().paused == wanted, "Menu button pauses and resumes")
	for wanted: bool in [true, false]:
		await _tap_key(KEY_ESCAPE)
		check(get_tree().paused == wanted, "Esc pauses and resumes")
	# Talk through the real window.
	for pack in level.packs:
		if pack.will_talk():
			level.start_parley(pack, me)
			await ticks(5)
			check(main._ui.get_children().any(func(c: Node) -> bool: return c is ParleyWindow), "the parley window opens")
			check_fills(main._ui.get_child(-1), "parley window")
			await _tap("interact")
			await ticks(5)
			await _tap("back")
			await ticks(200)
			check(level.player.enabled, "and lets go of you")
			break
	level.leave()
	await ticks(5)
	check(main._ui.get_child(0) is MapScreen and Run.current_id != 0, "leaving returns to the chart, one node on")
	Run.current_id = 0
	await _tap_b()
	check(main._ui.get_child(0) is MenuScreen, "B on the chart asks before leaving the dungeon")
	await _tap_b()
	check(main._ui.get_child(0) is MapScreen, "and B again returns to the chart")
	main.show_title()
	await ticks(2)
	main.queue_free()
	await ticks(2)


## The example characters on the wiki's own numbers (examples-of-play parts 1 and 2).
func _test_how_it_works() -> void:
	section("the How it works page")
	for id: String in HowItWorks.TOPICS:
		var said := HowItWorks.text(id)
		check(said.length() > 300 and not said.contains("%"  + "d") and not said.contains("%" + "s"), "%s has its text" % HowItWorks.TOPICS[id])
	check(HowItWorks.text("hurt").contains("%d seconds" % roundi(Fighter.BLEED_OUT)) and HowItWorks.text("hurt").contains("At %d deaths" % Run.RAISE_LIMIT)
		and HowItWorks.text("luck").contains("up to %d Omen dice" % Run.OMEN_MOST) and HowItWorks.text("luck").contains("takes %d more" % Run.RECKONING_OMEN)
		and HowItWorks.text("light").contains("%d minutes" % roundi(Run.BURN[Run.Light.TORCH] / 60.0))
		and HowItWorks.text("resting").contains("%d Camp Supplies" % Journey.SUPPLIES_EACH) and HowItWorks.text("towns").contains("%d days" % Lifestyles.DAYS),
		"its numbers are the game's own")
	check(HowItWorks.text("checks").contains("12 gives a d4, an 18 a d10") and HowItWorks.text("checks").contains("Trained d4, Adept d6, Expert d8, Master d10"), "the dice in Checks are the rules' dice")
	var all := ""
	for id: String in HowItWorks.TOPICS:
		all += HowItWorks.text(id)
	for n: String in Nemeses.SHAPES:
		check(not all.contains(String(Nemeses.SHAPES[n].name)), "no Nemesis is named (%s)" % n)
	var town := TownLevel.new()
	var road := JourneyLevel.new()
	var deep := NodeLevel.new()
	check(HowItWorks.order()[0] == "fighting" and HowItWorks.order(deep)[0] == "fighting" and HowItWorks.order(road)[0] == "journey" and HowItWorks.order(town)[0] == "towns"
		and HowItWorks.order(town).size() == HowItWorks.TOPICS.size(), "where you are comes first, and every topic is still there")
	town.free()
	road.free()
	deep.free()
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	check(main._ui.get_child(0).buttons.any(func(b: Array) -> bool: return b[0] == "How it works"), "the title offers it")
	main.show_how_it_works()
	await ticks(3)
	var page: MenuScreen = main._ui.get_child(0)
	check_fills(page, "How it works")
	check(page.buttons.size() == HowItWorks.TOPICS.size() + 1, "a button a topic, and Back")
	for i in HowItWorks.TOPICS.size():
		page.show_focus(i)
		await ticks(2)
		check(page._detail.text == page.buttons[i][2] and page._detail.get_content_height() <= page._detail.size.y,
			"%s fits its panel (%d of %d)" % [page.buttons[i][0], page._detail.get_content_height(), page._detail.size.y])
	page.buttons[3][1].call()
	await ticks(1)
	check(main._ui.get_child(0) == page, "pressing a topic stays on the page")
	await _tap_b()
	check(main._ui.get_child(0).heading == "The Black Bloom", "B goes back to the title")
	main.begin("warrior", 4)
	await ticks(3)
	await _tap("interact")
	while main._level == null or not main._level.ready_to_play:
		await ticks(1)
	main.pause()
	await ticks(1)
	var ask: Array = main._pause_menu.buttons.filter(func(b: Array) -> bool: return b[0] == "How it works")
	check(ask.size() == 1, "the pause menu offers it")
	ask[0][1].call()
	await ticks(2)
	check(main._pause_menu.heading == "How it works" and get_tree().paused, "and opens it over the paused game")
	main._pause_menu.back.call()
	await ticks(2)
	check(main._pause_menu.heading == "Paused", "Back returns to the pause menu")
	main.resume()
	main.queue_free()
	await ticks(2)


func _test_sheets() -> void:
	section("character sheets")
	#                  HP  phase PER slots followers mana     DC  wealth defense
	var expected := {
		"Ysolde Vane": [6, 3, 12, 7, 6, [6, 6], 18, 93, "d20"],
		"Mott": [12, 1, 14, 8, 4, [], 0, 29, "d20 + d10 + 2"],
		"Hrodna": [13, 3, 6, 14, 5, [4, 4], 18, 10, "d20 + d6 + 5"],
		"Tamsin Holt": [17, 3, 8, 18, 5, [], 0, 9, "d20 + d8 + d4 + 6"],
	}
	for sheet in HeroKits.companions():
		var got: Array = [sheet.max_hp(), sheet.phase(), sheet.score("PER"), sheet.inventory_slots(), sheet.follower_capacity(),
			sheet.mana_pool(), sheet.spell_dc(), sheet.wealth(), sheet.defense_text()]
		check(str(got) == str(expected[sheet.name]), "%s: %s, expected %s" % [sheet.name, got, expected[sheet.name]])
		check(sheet.problems().is_empty(), "%s is a legal character" % sheet.name)
	for pair: Array in [[1, -6], [3, -5], [4, -4], [7, -3], [9, -2], [10, 0], [11, 0], [12, 2], [15, 3], [16, 4], [19, 5], [20, 6]]:
		check(Rulebook.mod_value(pair[0]) == pair[1], "a score of %d is worth %d" % pair)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 400:
		var sheet := CharacterSheet.random(rng)
		_check_legal(sheet, "random %d" % i)
		# Changing your mind must leave a legal sheet behind.
		sheet.heritage = Rulebook.heritages().keys()[i % Rulebook.heritages().size()]
		sheet.job = HeroKits.KITS.keys()[i % HeroKits.KITS.size()]
		sheet.tidy()
		check(sheet.points_left() >= 0, "random %d: no overspending after a change" % i)
		while sheet.points_left() > 0:
			sheet.spend(Rulebook.ATTRIBUTES[rng.randi_range(0, 8)], 1)
		_check_legal(sheet, "changed %d" % i)
		var again := CharacterSheet.from_dict(JSON.parse_string(JSON.stringify(sheet.to_dict())))
		check(again.to_dict() == sheet.to_dict(), "changed %d survives saving" % i)
		var data := HeroKits.fighter_data(sheet)
		check(data.hp > 0.0 and data.speed > 0.8 and data.speed < 1.3 and data.damage > 0.6, "changed %d makes a workable fighter" % i)


func _test_folded_skills() -> void:
	section("folded skills")
	check(Rulebook.skills().size() == 26 and not Rulebook.skills().any(func(s: String) -> bool: return Rulebook.FOLDS.has(s)), "26 skills, none of them folded away (%d)" % Rulebook.skills().size())
	for job: String in Rulebook.classes():
		var list: Array = Rulebook.classes()[job].skills
		check(list.all(func(s: String) -> bool: return s in Rulebook.skills() and list.count(s) == 1), "%s chooses from real skills, each once" % job)
	for skill: String in Rulebook.skills():
		check(SheetText.in_game(skill) or skill == "INT (Psicraft)", "%s says what it does" % skill)
	for skill: String in SheetText.SKILL:
		check(skill in Rulebook.skills(), "%s is still a skill" % skill)
	# Saved under the old 33: a Scholar had Knowledge and Lore, and this one picked both of Awareness's halves.
	var old := {"name": "Old", "heritage": "Amber Elf", "origin": "Scholar", "job": "Wizard", "level": 5, "improved": ["skill", "skill"],
		"picks": ["PER (Investigation)", "WIS (Arcana)"], "advances": ["WIS (Lore)", "INT (Knowledge)", "PER (Awareness)"]}
	var sheet := CharacterSheet.from_dict(old)
	check(sheet.picks.size() == 3 and sheet.picks.slice(1) == (["PER (Awareness)", "WIS (Arcana)"] as Array[String]), "class picks stay put (%s)" % str(sheet.picks))
	check(sheet.skill_tier("INT (Knowledge)") == 2 and sheet.skill_tier("PER (Awareness)") == 1, "the higher tier of two halves, not their sum")
	check(sheet.owed_picks == ([0] as Array[int]) and sheet.owed_advances == 2, "a pick and two advances to choose again (%s, %d)" % [sheet.owed_picks, sheet.owed_advances])
	var again := CharacterSheet.from_dict(JSON.parse_string(JSON.stringify(sheet.to_dict())))
	check(again.to_dict() == sheet.to_dict(), "folded only once")
	old.picks = ["DEX (Stealth)", "PER (Awareness)", "PER (Investigation)", "STR (Athletics)"]
	old.merge({"heritage": "Khadrill", "origin": "Acolyte", "job": "Rogue", "advances": [], "calling": "Thief", "specialties": ["PER (Awareness)", "PER (Investigation)", "DEX (Stealth)"]}, true)
	sheet = CharacterSheet.from_dict(old)
	check(sheet.owed_picks == ([2] as Array[int]) and sheet.skills().all(func(s: String) -> bool: return sheet.skills().count(s) == 1), "two picks that became one leave a slot (%s)" % str(sheet.picks))
	check("INT (Crafting)" in sheet.options_for(2), "which may be any skill")
	check(sheet.specialties.size() == 3 and sheet.specialties.count("PER (Awareness)") == 1, "three specialties still (%s)" % str(sheet.specialties))
	sheet.picks[2] = "INT (Crafting)"
	sheet.tidy()
	check(sheet.picks[2] == "INT (Crafting)", "and the choice outlasts a tidy")
	var keen := CharacterSheet.from_dict(HeroKits.companions()[0].to_dict())
	var dull := float(HeroKits.fighter_data(keen).spot_traps)
	keen.advances.append("PER (Awareness)")
	check(float(HeroKits.fighter_data(keen).spot_traps) > dull, "Awareness spots traps and hidden doors from further off")


func _test_monsters() -> void:
	section("monsters on wiki numbers")
	for id: String in Enemies.DATA:
		var foe := Enemies.data(id)
		var heavy: float = foe.damage * Weapons.DATA[foe.weapon].heavy.damage
		print("  %s: %d health, %d%% armour, heavy hits for %d" % [foe.name, foe.hp, roundi(foe.armor * 100), roundi(heavy)])
		check(foe.hp > 0.0 and heavy > 10.0 and heavy < 70.0, "%s has workable numbers" % id)
	check(Enemies.data("orc_raider").hp == 18 * HeroKits.HP_SCALE * Grit.HEALTH.Standard, "an orc has the wiki's 18 HP, half again for Grit")
	check(Enemies.data("orc_captain").hp == 28 * HeroKits.HP_SCALE * Grit.ELITE, "and its Warchief 10 more, doubled as an elite")
	check(Enemies.data("goblin_cutter").minion and not Enemies.data("goblin_boss").minion, "raiders are minions, their Boss isn't")
	check(not Enemies.DATA.orc_raider.has("hp"), "building one leaves the catalogue alone")
	var rng := RandomNumberGenerator.new()
	for i in 200:
		rng.seed = i
		var race: String = ["goblin", "bandit", "orc"][i % 3]
		var budget := 1 + i % 6
		var led := i % 2 == 0
		var ids := Enemies.compose(race, budget, led, rng)
		check(ids.all(func(id: String) -> bool: return Enemies.DATA[id].race == race), "a %s pack is all %s: %s" % [race, Enemies.PEOPLE[race], ids])
		check(ids.size() >= 1 and ids.size() <= budget * 3 + 1, "a budget of %d buys a sane pack: %s" % [budget, ids])
		check((ids[0] == Enemies.LEADER[race]) == led, "a leader comes first, and only when asked for")


func _test_omen() -> void:
	section("shrines and Omen")
	var rng := RandomNumberGenerator.new()
	for i in 300:
		rng.seed = i
		var owed := i % 7
		var bought := Omens.buy(owed, rng)
		check(Omens.price(bought) == mini(owed, Omens.LIMIT), "%d Omen: spends all it can, up to the limit" % owed)
		check(bought.all(func(id: String) -> bool: return bought.count(id) == 1), "never the same twice")
	for map_seed in 100:
		var map := DungeonMap.generate(map_seed, 1 + map_seed % 4)
		check(map.nodes[1].shrine and not map.nodes[0].shrine and not map.nodes[-1].shrine, "the first node has a shrine; the surface and the gate don't")
	Run.start("warrior", 3)
	Run.accept_boon("red_edge")
	Run.accept_boon("mending")
	check(Run.omen == 4, "boons are paid for in Omen")
	var info := {"seed": 9}
	Run.settle_omen(info)
	check(info.boons == ["red_edge", "mending"] and Run.boons.is_empty(), "the next node takes the boons")
	check(Run.omen == 1 and not info.omens.is_empty(), "the dungeon spends three and keeps one")
	Run.start("warrior", 3)
	check(Run.omen == 0, "a new run starts clean")


func _nodeinfo(extra := {}) -> Dictionary:
	var info := {"id": 1, "name": "Test", "kind": "den", "seed": 4242, "chain": 4, "threat": 3, "race": "goblin", "shrine": false}
	info.merge(extra, true)
	return info


## Four heroes in a node, too tough to fall, waiting at the door.
func _squad_level(map_seed: int) -> NodeLevel:
	Run.start_party(HeroKits.companions(), 5)
	Run.approach = Run.Approach.CASE
	var level := await _enter(_nodeinfo({"seed": map_seed}))
	for hero in level.heroes:
		hero.hp = 4000.0
	return level


## LB + B picks one hero; Down is everyone again.
func _test_one_hero() -> void:
	section("orders: one hero at a time")
	var level := await _squad_level(611)
	var squad := level.squad
	var me := level.player.fighter
	var others := squad.members()
	squad.command(Squad.Order.FOLLOW)
	check(squad.slots() == [others[1], others[2], null, others[0]], "left, up, right are the others in party order, down is everyone")
	Input.action_press("modifier")
	Input.action_press("focus")
	await ticks(2)
	check(level.player.picking(), "LB + B asks who")
	await _tap("ability_up")
	check(squad.selected == others[1] and not level.player.picking() and level.player.ordering(), "picking one goes straight on to the orders")
	Input.action_release("modifier")
	await _tap("ability_left")
	check(others[1].brain.order == Squad.Order.HOLD and not others[1].brain.firm, "the order reaches them")
	check(others[0].brain.order == Squad.Order.FOLLOW and others[2].brain.order == Squad.Order.FOLLOW, "and nobody else")
	Input.action_release("focus")
	await ticks(3)
	Input.action_press("focus")
	await ticks(2)
	check(not level.player.picking() and squad.selected == others[1], "B alone keeps to the one you picked")
	await _tap("ability_left")
	check(others[1].brain.firm, "a repeat firms up their order")
	# One out scouting while another holds and the third follows.
	squad.pick(3)
	squad.give(Squad.Order.FORWARD)
	check(squad.front(false) == others[0], "someone sent alone leads themselves")
	check(others[1].brain.firm and others[2].brain.order == Squad.Order.FOLLOW, "the others carry on as they were")
	# Down: everyone.
	Input.action_press("modifier")
	await ticks(2)
	await _tap("ability_down")
	check(squad.selected == null, "down goes back to everyone")
	Input.action_release("modifier")
	await _tap("ability_left")
	check(others.all(func(h: Fighter) -> bool: return h.brain.order == Squad.Order.HOLD and not h.brain.firm), "one order for all, starting from its first phase")
	await _tap("ability_left")
	check(squad.firm, "and a repeat firms up all three")
	Input.action_release("focus")
	await ticks(3)
	# Someone who falls doesn't pass their orders on to the rest.
	squad.pick(1)
	others[2].take_damage(99999.0)
	squad.give(Squad.Order.RETREAT)
	check(others[0].brain.order == Squad.Order.HOLD and others[1].brain.order == Squad.Order.HOLD, "an order for the fallen reaches nobody")
	check(not squad.pick(1), "and they can't be picked")
	Input.action_press("focus")
	await ticks(2)
	Input.action_release("focus")
	await ticks(2)
	check(squad.selected == null, "next time you give orders they're for everyone")
	# Sending one hero home, and the question names them.
	var asked: Array = []
	level.rout_requested.connect(func(who: Fighter) -> void: asked.append(who))
	squad.pick(3)
	squad.give(Squad.Order.RETREAT)
	squad.give(Squad.Order.RETREAT)
	check(asked == [others[0]], "the rout is asked about for them alone")
	squad.rout(others[0])
	await ticks(60 * 4)
	check(others[0].escaped and not others[1].escaped and others[1].brain.order == Squad.Order.HOLD, "one leaves, the others stay")
	# Swapping heroes: the one you leave does as the rest do.
	squad.selected = null
	level.swap_hero()
	check(me.brain.order == Squad.Order.HOLD and me.brain.firm, "the hero you leave joins the hold")
	level.free()


func _test_hold_and_regroup() -> void:
	section("orders: hold and regroup")
	for firm: bool in [false, true]:
		var level := await _squad_level(611)
		var squad := level.squad
		check(squad.order == Squad.Order.HOLD and squad.members().size() == 3, "casing starts with three heroes waiting")
		squad.give(Squad.Order.HOLD)
		check(not squad.firm, "the first Hold you give is the soft one")
		if firm:
			squad.give(Squad.Order.HOLD)
			check(squad.firm, "the second is firm")
		var spots := squad.members().map(func(h: Fighter) -> Vector3: return h.global_position)
		var me := level.player.fighter
		me.global_position = level.packs[-1].leader().global_position + Vector3(0.5, 0, 0)
		level.packs[-1].turn_hostile(me)
		await ticks(60 * 5)
		var moved := 0
		for i in 3:
			if squad.members()[i].global_position.distance_to(spots[i]) > 4.0:
				moved += 1
		check(moved == (0 if firm else 3), "a fight brings %s (%d came): %s" % ["nobody" if firm else "everyone", moved,
			squad.members().map(func(h: Fighter) -> String: return "%s %.1fm away, state %d" % [h.display_name, h.flat_distance(me), h.state])])
		level.free()
	var speeds: Array = []
	for firm: bool in [false, true]:
		var level := await _squad_level(611)
		for pack in level.packs:
			for foe in pack.members:
				foe.pacified = true
				foe.retire()
		level.squad.command(Squad.Order.HOLD)
		level.player.fighter.global_position = level.exit_point()
		level.squad.give(Squad.Order.REGROUP)
		if firm:
			level.squad.give(Squad.Order.REGROUP)
		await ticks(60)
		var hero := level.squad.members()[0]
		var top := 0.0
		for i in 60:
			await ticks(1)
			top = maxf(top, Vector2(hero.velocity.x, hero.velocity.z).length())
		speeds.append(top)
		await ticks(60 * 25)
		check(level.squad.members().all(func(h: Fighter) -> bool: return h.flat_distance(level.player.fighter) < 4.5), "regroup brings them back")
		check(level.squad.order == Squad.Order.FOLLOW, "and then they simply follow")
		level.free()
	print("  regrouping: %.1f m/s, then %.1f m/s" % speeds)
	check(speeds[0] < 4.0 and speeds[1] > speeds[0] * 1.3, "first a walk, then a run")


func _test_forward() -> void:
	section("orders: move forward")
	for firm: bool in [false, true]:
		var talked := 0
		var charged := 0
		for s in 3:
			var level := await _squad_level(620 + s)
			var squad := level.squad
			var me := level.player.fighter
			squad.give(Squad.Order.FORWARD)
			if firm:
				squad.give(Squad.Order.FORWARD)
			var front := squad.front(firm)
			var door := level.entrance_point()
			var led := false
			var strayed := 0.0
			for i in 60 * 40:
				await ticks(1)
				strayed = maxf(strayed, front.flat_distance(me))
				# The player trails along, unseen, catching up now and then.
				me.add_effect("vanish", 1.0)
				if i % 60 == 0 and front.flat_distance(me) > 7.0:
					me.global_position = squad.members().filter(func(h: Fighter) -> bool: return h != front)[0].global_position
				led = led or front.global_position.distance_to(door) > me.global_position.distance_to(door) + 2.0
				if level.packs.any(func(p: Pack) -> bool: return p.state == Pack.State.PARLEY):
					talked += 1
					break
				if Tension.fighting:
					charged += 1
					break
				check(front.crouched != firm or i < 5, "seed %d: %s all the way" % [s, "upright" if firm else "sneaking"])
			check(led, "seed %d: someone goes ahead of you" % s)
			check(strayed < AllyBrain.MAX_LEAD + 1.5, "seed %d: but not out of reach (%.1fm)" % [s, strayed])
			if squad.is_talking(front):
				for i in 60 * 30:
					await ticks(1)
					if not squad.is_talking(front):
						break
				check(not squad.is_talking(front), "seed %d: the talk ends by itself" % s)
			level.free()
		print("  %s: talked %d, charged %d, of 3" % ["pushing on" if firm else "creeping", talked, charged])
		check(charged == 3 if firm else talked >= 2, "pushing on starts fights" if firm else "creeping starts talks")
	var lead := await _squad_level(630)
	lead.squad.command(Squad.Order.FORWARD, true)
	var tank := lead.squad.front(true)
	lead.squad.command(Squad.Order.FORWARD, false)
	print("  %s leads a push, %s creeps ahead" % [tank.display_name, lead.squad.front(false).display_name])
	check(tank.display_name == "Tamsin Holt", "the toughest leads a push")
	lead.free()


func _test_retreat_orders() -> void:
	section("orders: retreat")
	# Soft: out of the fight and back to the door, together.
	var level := await _squad_level(640)
	var out: Array = []
	level.retreated.connect(func(secured: bool) -> void: out.append(secured))
	for hero in level.squad.members():
		hero.global_position = level.exit_point()
	level.packs[-1].turn_hostile(level.squad.members()[0])
	await ticks(30)
	level.squad.give(Squad.Order.RETREAT)
	await ticks(60 * 25)
	var at_door := level.squad.members().filter(func(h: Fighter) -> bool: return h.global_position.distance_to(level.entrance_point()) < 5.0)
	check(at_door.size() == 3, "falling back ends at the entrance (%d of 3)" % at_door.size())
	check(out.is_empty() and not level.heroes.any(func(h: Fighter) -> bool: return h.escaped), "and nobody leaves without you")
	# Firm: they're gone. You can still walk out after them.
	var asked: Array = []
	level.rout_requested.connect(func(who: Fighter) -> void: asked.append(who))
	level.squad.give(Squad.Order.RETREAT)
	check(asked == [null] and not level.squad.firm, "a second order only asks")
	level.squad.rout()
	await ticks(60 * 5)
	check(level.squad.members().is_empty(), "every man for himself: the others are out")
	check(level.nearest_hero(Vector3.ZERO) == level.player.fighter, "nobody hunts the ones who left")
	level.retreat()
	check(out == [false] and Run.party.all(func(m: Dictionary) -> bool: return m.alive), "you follow, and everyone lives")
	level.free()
	# Left behind.
	level = await _squad_level(640)
	out.clear()
	var lost: Array = []
	level.retreated.connect(func(secured: bool) -> void: out.append(secured))
	level.party_lost.connect(func() -> void: lost.append(true))
	level.squad.rout()
	await ticks(60 * 6)
	check(level.squad.members().is_empty(), "from the door they're out in moments")
	var last := level.player.fighter
	last.global_position = level.exit_point()
	last.take_damage(99999.0)
	await ticks(60 * 4)
	check(out.is_empty() and lost.is_empty() and level.player.prompt.contains("Crawl"), "the last to fall may still crawl")
	level.give_in()
	check(out == [false] and lost.is_empty(), "if you fall after a rout the run goes on")
	check(not Run.party[0].alive and Run.party.slice(1).all(func(m: Dictionary) -> bool: return m.alive), "without you")
	check(Run.party[Run.lead].alive, "and a survivor takes the lead")
	level.free()
	Run.start("warrior", 5)


func _test_shrines() -> void:
	section("kneeling at a shrine")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	main.begin("warrior", 4)
	main.enter_node(1)
	while main._level == null or not main._level.ready_to_play:
		await ticks(1)
	var level: NodeLevel = main._level
	for pack in level.packs:
		for foe in pack.members:
			foe.pacified = true
			foe.retire()
	var shrines := level._props.filter(func(p: Interactable) -> bool: return p is Shrine)
	check(shrines.size() == 1, "the first node has one shrine")
	var shrine: Shrine = shrines[0]
	var me := level.player.fighter
	check(shrine.offers().size() == 2, "it offers two boons")
	me.global_position = level._ground(shrine.global_position + shrine.global_basis.z * 1.2)
	await ticks(5)
	Input.action_press("interact")
	await ticks(60)
	Input.action_release("interact")
	check(main._shrine_menu != null and not level.player.enabled, "holding interact kneels: '%s'" % level.player.prompt)
	check(main._shrine_menu.buttons.size() == 3, "two boons, or leave it")
	await _tap_b()
	check(main._shrine_menu == null and level.player.enabled and Run.omen == 0 and shrine.enabled, "B walks away for free")
	level.visit_shrine(shrine, me)
	Tension.fighting = true
	var hunter := level.packs[0]
	hunter.members[0].pacified = false
	hunter.members[0].state = Fighter.State.FREE
	hunter.members[0].brain.mood = EnemyBrain.Mood.COMBAT
	await ticks(3)
	check(main._shrine_menu == null and level.player.enabled, "a fight gets you off your knees")
	hunter.members[0].pacified = true
	await ticks(2)
	level.visit_shrine(shrine, me)
	var pick: String = shrine.offers()[0]
	main._shrine_menu.buttons[0][1].call()
	await ticks(2)
	check(Run.boons == [pick] and Run.omen == Boons.DATA[pick].omen, "taking one costs its Omen")
	check(not shrine.enabled and level.player.enabled and level.info.shrine_used, "and spends the shrine")
	main.queue_free()
	await ticks(2)


func _test_boons() -> void:
	section("boons and omens in a node")
	Run.start("warrior", 5)
	var plain := await _enter(_nodeinfo({"shrine": true}))
	var chests := plain._props.filter(func(p: Interactable) -> bool: return p is Chest).size()
	var foes := plain.enemies_left()
	plain.free()
	Run.start("warrior", 5)
	Run.party[0].hp = 10.0
	for id: String in Boons.DATA:
		Run.accept_boon(id)
	Run.omen = 0
	var info := _nodeinfo({"shrine": true})
	var level := await _enter(info)
	var hero := level.heroes[0]
	check(level._props.filter(func(p: Interactable) -> bool: return p is Chest).size() == chests + Boons.CHESTS, "Gilded Road adds two chests")
	for prop in level._props:
		check(prop.global_position.distance_to(level._ground(prop.global_position)) < 1.6, "every prop can be reached (%s at %s, ground %s)" % [prop.get_class() if prop.get_script() == null else prop.get_script().get_global_name(), prop.global_position, level._ground(prop.global_position)])
	check(is_equal_approx(hero.damage_mult, Boons.DAMAGE), "Red Edge")
	check(hero.has_effect("hushed"), "Soft Tread")
	check(hero.hp == hero.max_hp, "Mending heals on the way in")
	hero.take_damage(20.0)
	check(is_equal_approx(hero.max_hp - hero.hp, 20.0 * Boons.TOUGHNESS * (1.0 - hero.data.armor)), "Stone Skin")
	hero.take_damage(9999.0)
	check(hero.state == Fighter.State.DOWNED, "a hero falls")
	await ticks(130)
	check(hero.is_up(), "and Mending raises them")
	hero.take_damage(9999.0)
	await ticks(130)
	check(hero.state == Fighter.State.DOWNED, "once")
	hero.revive()
	level.retreat()
	level.free()
	level = await _enter(info)
	check(is_equal_approx(level.heroes[0].damage_mult, Boons.DAMAGE) and level.heroes[0].hp < level.heroes[0].max_hp, "coming back keeps the edge but doesn't heal again")
	level.free()
	# Every omen shows up in the node it was spent on.
	var seen := {}
	for s in 30:
		if seen.size() == Omens.DATA.size():
			break
		Run.start("warrior", 5)
		Run.omen = 3
		info = _nodeinfo({"seed": 5000 + s})
		var trial := NodeLevel.new()
		trial.setup(info)
		var fresh := false
		for id: String in info.omens:
			fresh = fresh or not seen.has(id)
		if not fresh:
			trial._region.free()  # never entered the tree, so nothing else owns it
			trial.free()
			continue
		add_child(trial)
		while not trial.ready_to_play:
			await ticks(1)
		for id: String in info.omens:
			seen[id] = true
		if "champion" in info.omens:
			check(trial.packs.any(func(p: Pack) -> bool: return p.members[0].data.get("elite", false)), "a champion leads a pack")
		if "swarm" in info.omens:
			check(info.budget == info.threat + Omens.SWARM_BUDGET, "a gathered host is bigger")
		if "snares" in info.omens:
			check(info.trap_chance > 0.75, "laid snares fill the trap spots")
		if "frenzy" in info.omens:
			var pack: Pack = trial.packs.filter(func(p: Pack) -> bool: return p.members.size() > 1)[0]
			var friend := pack.members[1]
			friend.global_position = pack.members[0].global_position + Vector3(0.6, 0, 0)
			await ticks(1)
			pack.members[0]._die()
			check(friend.has_effect("frenzied"), "a death in sight enrages the rest")
		trial.free()
	check(seen.size() == Omens.DATA.size(), "every omen was tried: %s" % str(seen.keys()))
	# Minions fall to one clean blow, but not to a sleep dart.
	var arena := _arena()
	var raider := Fighter.spawn("goblin_cutter", Enemies.data("goblin_cutter"), Fighter.Faction.DENIZEN)
	arena.add_child(raider)
	raider.take_damage(1.0, raider)
	check(raider.is_up(), "a scratch leaves a raider standing")
	raider.take_damage(Fighter.MINION_HURT, raider)
	check(not raider.is_up(), "a real blow doesn't")
	arena.free()
	Run.start("warrior", 5)
	check(foes > 0, "the plain node had denizens")


func _check_legal(sheet: CharacterSheet, what: String) -> void:
	var total := 0
	for attribute in Rulebook.ATTRIBUTES:
		total += sheet.score(attribute)
		check(sheet.score(attribute) <= Rulebook.MAX_SCORE, "%s: %s within 18" % [what, attribute])
	check(total == 100, "%s: scores add up to 100, not %d" % [what, total])
	check(sheet.problems().is_empty(), "%s has no problems: %s" % [what, sheet.problems()])
	var skills := sheet.skills()
	check(skills.all(func(s: String) -> bool: return skills.count(s) == 1), "%s: no skill twice" % what)
	check(sheet.wealth() >= 0, "%s can afford their kit" % what)


func _test_creator() -> void:
	section("character creation")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	main.create_character()
	await ticks(3)
	var screen: CreatorScreen = main._ui.get_child(0)
	check_fills(screen, "creation")
	var con := CreatorScreen.attribute_numbers(screen.sheet, "CON")
	check(con.contains("health %d" % screen.sheet.max_hp()) and CreatorScreen.attribute_numbers(screen.sheet, "STR").contains("pack room"),
		"each attribute says what it gives in numbers (%s)" % con)
	check(screen._about_attribute("CON").contains("One more point") or screen._about_attribute("CON").contains("Now:"), "and what one more point would give")
	screen.finish()
	check(main._ui.get_child(0) == screen, "an unfinished character can't leave")
	# Every page: down goes round every row and comes back.
	for page in CreatorScreen.TABS.size():
		screen.show_tab(page)
		await ticks(1)
		var seen := {}
		for i in 80:
			var focus := get_viewport().gui_get_focus_owner()
			if focus == null or seen.has(focus):
				break
			seen[focus] = true
			await _tap_ui("ui_down")
		check(seen.size() == screen._chain().size() and seen.size() >= 3, "%s: down reaches every row (%d of %d)" % [CreatorScreen.TABS[page], seen.size(), screen._chain().size()])
	check("Armor" in screen._summary.get_parsed_text() and not "d20" in screen._summary.get_parsed_text(), "the sheet shows armor, not a die")
	check("Still to do" in screen._summary.get_parsed_text() and "name" in screen._summary.get_parsed_text(), "and what's still to do")
	screen.show_tab(0)
	screen._input(_key(KEY_E))
	check(screen.tab == 1, "E turns the page")
	screen._input(_key(KEY_Q))
	screen._input(_key(KEY_Q))
	check(screen.tab == CreatorScreen.TABS.size() - 1, "Q turns it back, and wraps")
	screen.show_tab(0)
	await ticks(1)
	var heritage_row: Control = screen._rows[1]
	heritage_row.grab_focus()
	var before := screen.sheet.heritage
	await _tap_ui("ui_right")
	check(screen.sheet.heritage != before, "right changes the heritage")
	await _tap_ui("ui_left")
	check(screen.sheet.heritage == before, "left changes it back")
	var lineage_row: Button = screen._rows[0]
	var rows_before := screen._chain().size() - screen._heritage_choices().size()  # a Tiriande's Ambitious Talent
	lineage_row.pressed.emit()
	await ticks(1)
	check(screen._chain().size() == rows_before + screen._heritage_choices().size() + screen._lineages().size(), "pressing Lineage opens it, like a dropdown")
	var other: String = screen._lineages().filter(func(l: String) -> bool: return l != screen.sheet.people().lineage)[0]
	var option: Button = screen._chain().filter(func(c: Control) -> bool: return c.get_meta("option", "") == other)[0]
	option.grab_focus()
	check(screen._info.get_parsed_text().contains(other), "highlighting an option explains it before you take it")
	option.pressed.emit()
	await ticks(1)
	check(screen.sheet.people().lineage == other and screen._chain().size() == rows_before + screen._heritage_choices().size(), "taking it shuts the list")
	# Every class's pages build, and say what each choice means.
	for job: String in HeroKits.KITS:
		screen.pick("Class", job)
		for page in CreatorScreen.TABS.size():
			screen.show_tab(page)
			await get_tree().process_frame
			for c in screen.choices_on(CreatorScreen.TABS[page]):
				check(not c.options.is_empty() and String(c.about.call(c.get.call())).length() > 20, "%s: %s has options and says what it is" % [job, c.title])
	screen.randomise()
	screen.sheet.name = "Testing Tess"
	screen.finish()
	await ticks(2)
	check(main._ui.get_child(0) is MapScreen and Run.party[0].data.name == "Testing Tess" and Run.party.size() == 4, "a finished character starts a run in a party of four")
	check(Roster.all().size() == 1 and Roster.all()[0].name == "Testing Tess", "and is saved")
	# All four can walk in, and swapping goes round everyone.
	main.enter_node(1)
	while main._level == null or not main._level.ready_to_play:
		await ticks(1)
	var level: NodeLevel = main._level
	check(level.heroes.size() == 4, "four heroes enter")
	var driven := {}
	for i in 4:
		driven[level.player.fighter] = true
		level.swap_hero()
	check(driven.size() == 4, "swapping reaches all four")
	level.squad.command(Squad.Order.HOLD)
	level.squad.give(Squad.Order.REGROUP)
	check(level.squad.members().all(func(h: Fighter) -> bool: return h.brain.order == Squad.Order.REGROUP), "one order reaches everyone")
	check(not NavigationServer3D.map_get_use_async_iterations(level.get_world_3d().navigation_map), "navigation never builds async")
	await ticks(30)
	main.show_title()
	await ticks(2)
	main.queue_free()
	await ticks(2)


func _key(code: Key) -> InputEventKey:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = true
	return e


func _tap_ui(action: String) -> void:
	for down: bool in [true, false]:
		var e := InputEventAction.new()
		e.action = action
		e.pressed = down
		Input.parse_input_event(e)
		await ticks(2)


## A screen with no size draws off-screen and looks like a frozen game.
func check_fills(screen: Node, what: String) -> void:
	check(screen is Control and screen.size.x > 800.0 and screen.size.y > 450.0, "%s fills the window (is %s)" % [what, screen.get("size")])


func _press_random(main: Node) -> void:
	for button: Button in main._ui.get_child(0)._column.get_children():
		if button.text == "Random":
			button.pressed.emit()
			return
	check(false, "there is a Random button")


func _tap_b() -> void:
	await _tap_button(JOY_BUTTON_B)


## Real events, so every action bound to the button fires, as on a controller.
func _tap_button(index: JoyButton) -> void:
	for down: bool in [true, false]:
		var e := InputEventJoypadButton.new()
		e.button_index = index
		e.pressed = down
		Input.parse_input_event(e)
		await ticks(3)


func _tap_key(code: Key) -> void:
	for down: bool in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.physical_keycode = code
		e.pressed = down
		Input.parse_input_event(e)
		await ticks(3)


func _tap(action: String) -> void:
	Input.action_press(action)
	await ticks(2)
	Input.action_release(action)
	await ticks(1)


# --- Falling, and what wears you down ---

func _clear_out(level: NodeLevel) -> void:
	for pack in level.packs:
		for foe in pack.members:
			foe.pacified = true
			foe.retire()


## One hero of this class in the arena, on their own sheet's numbers.
func _of_class(arena: Node3D, job: String, at := Vector3.ZERO) -> Fighter:
	var sheet: CharacterSheet = HeroKits.companions()[1]
	sheet.job = job
	sheet.tidy()
	var hero := Fighter.spawn(HeroKits.KITS[job].body, HeroKits.fighter_data(sheet), Fighter.Faction.PARTY)
	arena.add_child(hero)
	hero.global_position = at + Vector3(0, 0.02, 0)
	return hero


func _dummy(arena: Node3D, at: Vector3) -> Fighter:
	var foe := Fighter.spawn("orc_raider", Enemies.data("orc_raider"), Fighter.Faction.DENIZEN)
	arena.add_child(foe)
	foe.global_position = at + Vector3(0, 0.02, 0)
	foe.max_hp = 1000.0
	foe.hp = 1000.0
	return foe


func _test_class_features() -> void:
	section("class features")
	for job: String in HeroKits.KITS:
		check(HeroKits.FEATURES.has(job) and HeroKits.FEATURE_TEXT.has(job), "%s has features, in numbers and words" % job)
	var arena := _arena()
	# Paladin: the foe burns for attacking anyone else, hit or miss, once in a while.
	var paladin := _of_class(arena, "Paladin")
	var friend := _of_class(arena, "Cleric", Vector3(4, 0, 0))
	var orc := _dummy(arena, Vector3(0, 0, -3))
	check(paladin.abilities.filter(_not_reading) == ["challenge", "lay_on_hands"] and paladin.special_list().is_empty(), "a level 1 paladin has Challenge and Lay on Hands, and nothing of the body's")
	paladin.target = orc
	check(paladin.use_ability("challenge"), "a paladin can challenge")
	await ticks(30)
	check(orc.challenger == paladin and orc.has_effect("challenged"), "the foe is called out")
	orc.target = paladin
	orc.begin_attack(false)
	await ticks(60)
	check(orc.hp == 1000.0, "attacking the paladin is fine")
	orc.target = friend
	orc.begin_attack(false)
	await ticks(90)
	var burned := 1000.0 - orc.hp
	check(burned > 20.0 and burned < 33.0, "attacking a friend burns, even out of reach (%.0f)" % burned)
	orc.target = friend
	orc.begin_attack(false)
	await ticks(90)
	check(is_equal_approx(1000.0 - orc.hp, burned), "not twice in one breath")
	var other := _dummy(arena, Vector3(0, 0, 3))
	ClassFeatures.single_out(paladin, other, "challenged")
	check(orc.challenger == null and not orc.has_effect("challenged") and other.challenger == paladin, "one challenge at a time")
	paladin.stood = true
	paladin.take_damage(99999.0)
	check(other.challenger == null, "it ends when the paladin falls")
	paladin.revive(1.0)
	# Lay on Hands: a pool.
	friend.global_position = paladin.global_position + Vector3(1.2, 0, 0)
	friend.hp = friend.max_hp - 25.0
	paladin.cooldowns.clear()
	paladin.use_ability("lay_on_hands")
	await ticks(45)
	check(is_equal_approx(friend.hp, friend.max_hp) and is_equal_approx(ClassFeatures.pool(paladin), 15.0), "a touch gives what's needed, no more (%.0f left)" % ClassFeatures.pool(paladin))
	friend.take_damage(99999.0)
	paladin.cooldowns.clear()
	paladin.use_ability("lay_on_hands")
	await ticks(45)
	check(friend.is_up() and is_equal_approx(friend.hp, 15.0) and ClassFeatures.pool(paladin) == 0.0, "it gets the fallen up, with what's left (%.0f)" % friend.hp)
	paladin.hp = 10.0
	paladin.spent.erase("lay_on_hands")
	paladin.cooldowns.clear()
	paladin.use_ability("lay_on_hands")
	await ticks(45)
	check(is_equal_approx(paladin.hp, minf(paladin.max_hp, 50.0)) and is_equal_approx(friend.hp, 15.0), "it works on yourself when you're the worst hurt")
	paladin.spent.lay_on_hands = paladin.feature("lay_on_hands")
	paladin.cooldowns.clear()
	check(not paladin.use_ability("lay_on_hands"), "then it's empty")
	arena.free()

	# Rogue
	arena = _arena()
	var rogue := _of_class(arena, "Rogue")
	orc = _dummy(arena, Vector3(0, 0, -1.4))
	check(ClassFeatures.extra_damage(rogue, orc, false, false) == 0.0, "no sneak attack in a fair fight")
	friend = _of_class(arena, "Fighter", Vector3(1.0, 0, -2.0))
	check(ClassFeatures.extra_damage(rogue, orc, false, false) == 28.0, "with a friend beside the foe, there is")
	check(ClassFeatures.extra_damage(rogue, orc, false, false) == 0.0, "but not on every blow")
	rogue.sneak_wait = 0.0
	friend.global_position = Vector3(20, 0, 0)
	check(ClassFeatures.extra_damage(rogue, orc, false, true) == 28.0, "nor do you need a friend if they haven't seen you")
	rogue.sneak_wait = 0.0
	check(ClassFeatures.extra_damage(rogue, friend, true, true) == 0.0, "never against a friend")
	arena.free()

	# Ranger
	arena = _arena()
	var ranger := _of_class(arena, "Ranger")
	orc = _dummy(arena, Vector3(0, 0, -1.4))
	ranger.target = orc
	ranger.use_ability("quarry")
	await ticks(20)
	check(ranger.singled_out == orc and orc.has_effect("quarry"), "a ranger names their quarry")
	var dealt: Array[float] = []
	for hunted: bool in [true, false]:
		if not hunted:
			ClassFeatures.forget(ranger)
		orc.hp = 1000.0
		orc.receive_attack(ranger, Attack.from_weapon(ranger.weapon, Dir.TOP, true))
		dealt.append(1000.0 - orc.hp)
	check(dealt[0] > dealt[1] + 12.0 and not orc.has_effect("quarry"), "and hurts it more until they let it go (%.0f against %.0f)" % dealt)
	ClassFeatures.single_out(ranger, orc, "quarry")
	check(ClassFeatures.extra_damage(ranger, orc, false, false) == 10.0, "light blows add half")
	arena.free()

	# Cleric, Fighter
	arena = _arena()
	var healed: Array[float] = []
	for features: Dictionary in [{}, HeroKits.FEATURES.Cleric]:
		var cleric := _of_class(arena, "Cleric")
		cleric.data.features = features
		cleric.hp = 1.0
		AbilityRunner.fire(cleric, "mend")
		healed.append(cleric.hp - 1.0)
		cleric.free()
	check(is_equal_approx(healed[1] - healed[0], 16.0), "a cleric's Mend is stronger")
	var soldier := _of_class(arena, "Fighter")
	soldier.hp = 1.0
	soldier.use_ability("second_wind")
	await ticks(27)
	check(is_equal_approx(soldier.hp, 49.0), "a fighter's Second Wind is quicker and deeper (%.0f)" % soldier.hp)
	arena.free()


func _test_features_in_play() -> void:
	section("class features in a level")
	var level := await _squad_level(701)
	var paladin: Fighter = level.heroes.filter(func(h: Fighter) -> bool: return h.feature("challenge") > 0.0)[0]
	paladin.use_up("lay_on_hands", 30.0)
	_clear_out(level)
	# An AI paladin calls out the first worthy foe; the foe goes for them.
	var spot := level._ground(level.tiles[1].box.get_center())
	var pack := level._make_pack("orc", ["orc_raider"] as Array[String], [spot])
	var orc := pack.leader()
	orc.max_hp = 5000.0
	orc.hp = 5000.0
	if level.player.fighter == paladin:
		level.swap_hero()
	for hero in level.heroes:
		hero.global_position = level._ground(spot + Vector3(2.0 + 0.6 * level.heroes.find(hero), 0, 1.5))
	pack.turn_hostile(level.heroes[0])
	level.squad.command(Squad.Order.FOLLOW)
	var called := false
	for i in 60 * 12:
		await ticks(1)
		called = called or orc.challenger == paladin
		if called:
			break
	check(called, "an AI paladin challenges on their own")
	await ticks(30)
	check(orc.target == paladin, "and it turns on them")
	level.escape(paladin)
	check(orc.challenger == null, "it lapses when they leave")
	level.retreat()
	var member: Dictionary = Run.party[level.heroes.find(paladin)]
	check(member.spent.get("lay_on_hands", 0.0) >= 30.0, "what's spent stays spent")
	Run.rest()
	check(member.spent.is_empty(), "until you camp")
	level.free()
	Run.start("warrior", 5)


func _test_last_stand() -> void:
	section("last stand")
	var sheet: CharacterSheet = HeroKits.companions()[1]
	check(HeroKits.fighter_data(sheet).last_stand == 0.0, "not every hero has one")
	sheet.heritage = "Blackjack"
	var orc := HeroKits.fighter_data(sheet)
	check(orc.last_stand == HeroKits.LINEAGE_STAND.Orc, "orcs are Relentless")
	var arena := _arena()
	var hero := Fighter.spawn("warrior", orc, Fighter.Faction.PARTY)
	arena.add_child(hero)
	hero.take_damage(9999.0)
	hero.heal(60.0)
	await ticks(60 * 6)
	check(hero.is_up() and hero.hp > 1.0, "healing in time saves you")
	arena.free()
	# The Fighter's Last Stand: a Hit Die's worth back, once a camp; at level 5, once a Hit Die.
	var fighter: CharacterSheet = HeroKits.companions()[1]
	fighter.job = "Fighter"
	fighter.tidy()
	var data := HeroKits.fighter_data(fighter)
	check(data.last_stand == 0.0 and data.features.rally == (5.5 + fighter.value("CON")) * HeroKits.HP_SCALE, "a d10's average and CON, in health")
	arena = _arena()
	hero = Fighter.spawn("warrior", data, Fighter.Faction.PARTY)
	arena.add_child(hero)
	hero.take_damage(9999.0)
	check(hero.is_up() and is_equal_approx(hero.hp, minf(data.features.rally, hero.max_hp)), "on your feet, with it back")
	hero.crouched = true
	hero.take_damage(9999.0)
	check(not hero.crouched, "nobody lies there hooding a lantern")
	check(hero.state == Fighter.State.DOWNED, "only once between camps")
	arena.free()
	fighter.at_level(5)
	check(HeroKits.fighter_data(fighter).features.rally_uses == 5.0, "Last Stand II: as long as the Hit Dice last")


func _test_conditions() -> void:
	section("exhaustion and dread")
	var arena := _arena()
	var hero := Fighter.spawn("warrior", Characters.DATA.warrior, Fighter.Faction.PARTY)
	arena.add_child(hero)
	hero.take_damage(20.0)
	var fresh := hero.max_hp - hero.hp
	hero.hp = hero.max_hp
	hero.exhaustion = 4.0
	hero.dread = 2.0
	hero.take_damage(20.0)
	check(is_equal_approx(hero.max_hp - hero.hp, fresh * 1.15), "six points: 15% more damage taken")
	check(is_equal_approx(hero.vigour(), 0.85), "and 15% less given")
	hero.begin_attack(true)
	check(is_equal_approx(hero.attack.damage, Attack.from_weapon(hero.weapon, hero.guard, true).damage * 0.85), "in the swing itself")
	hero.dread = 10.0
	check(hero.strain() == Fighter.MAX_STRAIN, "the two together stop at ten")
	arena.free()
	Run.start("warrior", 5)
	Run.party[0].exhaustion = 5.0
	Run.party[0].dread = 3.0
	Run.party[0].stood = true
	var level := await _enter(_nodeinfo())
	check(absf(level.heroes[0].exhaustion - 5.0) < 0.1 and absf(level.heroes[0].dread - 3.0) < 0.1, "both come with you into the next node")
	_clear_out(level)
	level.heroes[0].dread_meter = 0.5
	level.leave()
	var dread: float = Run.party[0].dread
	check(dread >= 3.0 and Run.party[0].dread_meter > 0.3, "and both are remembered, with the meter")
	Run.rest()
	check(Run.party[0].exhaustion == 0.0 and not Run.party[0].stood and Run.party[0].dread == dread and Run.party[0].dread_meter == 0.0, "camping ends exhaustion and empties the meter, but dread stays")
	level.free()
	Run.start("warrior", 5)
	check(Run.party[0].dread == 0.0, "leaving the dungeon does")


func _test_carrying() -> void:
	section("carrying the fallen out")
	var level := await _squad_level(701)
	_clear_out(level)
	var me := level.player.fighter
	var fallen: Fighter = level.squad.members()[0]
	fallen.global_position = level.exit_point()
	fallen.take_damage(99999.0)
	check(fallen.state == Fighter.State.DOWNED and fallen.exhaustion >= Fighter.FALL_EXHAUSTION, "going down is exhausting")
	# Crawling, and slowly.
	var from := fallen.global_position
	fallen.brain.active = false
	for i in 60:
		fallen.intent.move = level.exit_point().direction_to(level._ground(level.tiles[3].box.get_center()))
		await ticks(1)
	var crawled := from.distance_to(fallen.global_position)
	check(crawled > 0.4 and crawled < 1.2, "the fallen crawl (%.1f m in a second)" % crawled)
	fallen.brain.active = true
	# The nearest companion comes, stops the bleeding, and carries them out once it's safe.
	var helper: Fighter = level.squad.members()[0]
	helper.global_position = level._ground(fallen.global_position.lerp(level._ground(level.tiles[3].box.get_center()), 0.5))
	var stable_at := -1
	var carried := false
	for i in 60 * 60:
		await ticks(1)
		if fallen.stable and stable_at < 0:
			stable_at = i
		carried = carried or fallen.carried_by != null
		if fallen.escaped:
			break
	check(stable_at >= 0 and stable_at < 60 * 12, "a companion stabilizes them")
	check(carried and fallen.escaped, "and carries them to the porters")
	check(level.squad.members().all(func(h: Fighter) -> bool: return h.carrying == null), "with empty hands afterwards")
	# The player does it by hand.
	var other: Fighter = level.squad.members()[0]
	for hero in level.squad.members():
		hero.brain.obey(Squad.Order.HOLD, true)
	other.global_position = level._ground(level.tiles[2].box.get_center())
	other.take_damage(99999.0)
	me.global_position = other.global_position + Vector3(0.8, 0, 0)
	await ticks(2)
	check(level.player.prompt.contains("stabilize"), "the prompt offers to stabilize: '%s'" % level.player.prompt)
	var gang := level._make_pack("bandit", ["bandit"] as Array[String], [me.global_position + Vector3.FORWARD.rotated(Vector3.UP, level.player.camera.yaw) * 4.0])
	gang.leader().brain.process_mode = Node.PROCESS_MODE_DISABLED
	await ticks(2)
	check(level.player.prompt.contains("stabilize"), "even with someone there to talk to")
	gang.members[0].pacified = true
	gang.members[0].retire()
	Input.action_press("interact")
	await ticks(60 * 3)
	Input.action_release("interact")
	await ticks(2)
	check(other.stable and me.carrying == null, "holding does it, and lifting is a separate press")
	var bleed := other.bleed_out
	await ticks(60)
	check(other.bleed_out == bleed, "the stable don't bleed")
	await _tap("interact")
	check(me.carrying == other and other.carried_by == me, "a press picks them up")
	Input.action_press("move_forward")
	Input.action_press("sprint")
	await ticks(30)
	check(Vector2(me.velocity.x, me.velocity.z).length() < Fighter.WALK_SPEED * 0.85, "slow going, and no sprinting")
	Input.action_release("move_forward")
	Input.action_release("sprint")
	await _tap("light")
	check(me.carrying == null and other.carried_by == null, "attacking drops them")
	me.pick_up(other)
	me.stagger(0.5)
	check(me.carrying == null, "so does being hit")
	level.leave()
	check(Run.party.all(func(m: Dictionary) -> bool: return m.alive), "in a secured node the porters fetch the stable")
	check(is_equal_approx(Run.party[level.heroes.find(other)].hp, other.max_hp * NodeLevel.CARRIED_OUT), "badly hurt")
	level.free()
	# A fallen player crawls, and may take over someone else.
	level = await _squad_level(701)
	me = level.player.fighter
	me.global_position = level.exit_point()
	me.take_damage(99999.0)
	await ticks(3)
	check(level.player.fighter == me and level.player.prompt.contains("take over"), "you stay with the hero who fell")
	level.swap_hero()
	check(level.player.fighter != me and level.player.fighter.is_up(), "until you swap")
	level.retreat()
	check(not Run.party[level.heroes.find(me)].alive, "anyone left lying in a dangerous node is lost")
	level.free()
	Run.start("warrior", 5)


func _test_last_crawl() -> void:
	section("the last crawl")
	Run.start("warrior", 5)
	var level := await _enter(_nodeinfo())
	_clear_out(level)
	var lost: Array = []
	var out: Array = []
	level.party_lost.connect(func() -> void: lost.append(true))
	level.retreated.connect(func(secured: bool) -> void: out.append(secured))
	var start := level.entrance_point()
	var inward := start.direction_to(level._ground(level.tiles[0].box.get_center()))
	for hero in level.heroes:
		hero.global_position = level._ground(start + inward * 5.0)
	level.heroes[0].take_damage(9999.0)
	level.heroes[1].take_damage(9999.0)
	await ticks(60 * 8)
	check(level.heroes[1].escaped and out.is_empty(), "with everyone down, one crawls to the porters, and you may still follow")
	level.give_in()
	check(out.size() == 1 and lost.is_empty(), "their escape saves the run")
	check(Run.party[1].alive, "they live")
	level.free()
	Run.start("warrior", 5)
	level = await _enter(_nodeinfo())
	level.party_lost.connect(func() -> void: lost.append(true))
	for hero in level.heroes:
		hero.global_position = level.exit_point()
		hero.take_damage(9999.0)
	await ticks(60 * 42)
	check(lost.size() == 1, "too far away, and the dark keeps you")
	level.free()
	Run.start("warrior", 5)


func _test_dread() -> void:
	section("the dread meter")
	var arena := _arena()
	var hero := Fighter.spawn("warrior", Characters.DATA.warrior, Fighter.Faction.PARTY)
	arena.add_child(hero)
	var fill := NodeLevel.DREAD_FILL
	var ease_off := NodeLevel.DREAD_EASE
	check(fill[0] < fill[1] and fill[1] < fill[2] and fill[2] < fill[3], "it fills faster as Tension rises")
	Run.light = Run.Light.DARK
	hero.feel_the_dark(60.0, fill[0], ease_off)
	check(is_equal_approx(hero.dread_meter, 0.4) and hero.dread == 0.0, "a minute of pitch dark while Dormant: 40%% full (%.2f)" % hero.dread_meter)
	hero.feel_the_dark(100.0, fill[0], ease_off)
	check(hero.dread == 1.0 and hero.dread_meter < 0.1, "full, it adds a point and starts again")
	hero.dread_meter = 0.8
	Run.light = Run.Light.LANTERN
	hero.feel_the_dark(30.0, fill[3], ease_off)
	var by_lantern := hero.dread_meter
	check(by_lantern < 0.8 and by_lantern > 0.4, "a lantern eases it slowly (%.2f)" % by_lantern)
	hero.crouched = true
	hero.feel_the_dark(10.0, fill[3], ease_off)
	check(hero.dread_meter > by_lantern, "hooding the lantern lets it grow")
	hero.crouched = false
	hero.dread_meter = 0.8
	hero.holds_torch = true
	hero.feel_the_dark(20.0, fill[3], ease_off)
	check(is_equal_approx(hero.dread_meter, 0.8 - 20.0 / 30.0), "a torch eases it fast")
	# Fire on the wall, and in a friend's hand.
	hero.holds_torch = false
	Run.light = Run.Light.TORCH
	check(hero.brightness() == 0.0 and hero.sees_by() == Run.Light.DARK, "far from the torch you're in the dark")
	var friend := Fighter.spawn("scout", Characters.DATA.scout, Fighter.Faction.PARTY)
	arena.add_child(friend)
	friend.global_position = hero.global_position + Vector3(3, 0, 0)
	friend.holds_torch = true
	check(hero.brightness() > 0.7 and hero.sees_by() == Run.Light.TORCH, "beside its bearer you share it")
	friend.holds_torch = false
	var wall := Torch.new()
	arena.add_child(wall)
	wall.global_position = hero.global_position + Vector3(1.5, 1.5, 0)
	check(hero.brightness() > 0.6, "a wall torch does too")
	wall.use(hero)
	check(hero.brightness() == 0.0, "until someone snuffs it")
	arena.free()
	Run.start("warrior", 5)
	Tension.reset()


func _test_torch_hand() -> void:
	section("a torch takes a hand")
	var level := await _squad_level(701)
	_clear_out(level)
	Run.switch_light()
	await ticks(2)
	var me := level.player.fighter
	check(me.holds_torch and level.heroes.filter(func(h: Fighter) -> bool: return h.holds_torch).size() == 1, "one hero holds it: whoever lit it")
	level.swap_hero()
	await ticks(2)
	check(me.holds_torch and not level.player.fighter.holds_torch, "it stays in their hand when you swap")
	me.take_damage(99999.0)
	await ticks(2)
	check(not me.holds_torch and level.player.fighter.holds_torch, "if they fall, you take it up")
	Run.switch_light()
	await ticks(2)
	check(not level.heroes.any(func(h: Fighter) -> bool: return h.holds_torch), "lanterns leave everyone's hands free")
	Run.switch_light()
	check(Run.light == Run.Light.TORCH, "a tap more: the torch again")
	var left := Run.light_left[Run.Light.TORCH]
	Run.douse_or_relight()
	await ticks(2)
	check(Run.light == Run.Light.DARK and not level.heroes.any(func(h: Fighter) -> bool: return h.holds_torch), "a hold douses the torch: both hands free")
	check(is_equal_approx(Run.light_left[Run.Light.TORCH], left), "and it keeps what it had left")
	Run.find_light(Run.Light.TORCH)
	check(Run.light == Run.Light.DARK, "dark on purpose: finding a torch doesn't light it")
	Run.douse_or_relight()
	check(Run.light == Run.Light.TORCH, "a hold again: the same torch, lit")
	for member: Dictionary in Run.party:
		member.case.lantern = false
	Run.switch_light()
	check(Run.light == Run.Light.DARK, "no lantern: a tap douses the torch")
	Run.switch_light()
	check(Run.light == Run.Light.TORCH, "and lights it again")
	level.free()
	var arena := _arena()
	for row: Array in [["warrior", "shield_bash"], ["mage", "channel"], ["ranger", "volley"]]:
		var hero := Fighter.spawn(row[0], Characters.DATA[row[0]], Fighter.Faction.PARTY)
		arena.add_child(hero)
		hero.ranged_mode = hero.can_shoot()
		hero.holds_torch = true
		check(not hero.ranged_mode and not hero.can_shoot(), "%s: no ranged stance with a torch" % row[0])
		check(not hero.use_ability(row[1]) and hero.cooldown_left(row[1]) == 0.0, "%s: %s needs both hands" % row)
		hero.holds_torch = false
		check(hero.use_ability(row[1]), "%s: and works once they're free" % row[0])
	var scout := Fighter.spawn("scout", Characters.DATA.scout, Fighter.Faction.PARTY)
	arena.add_child(scout)
	scout.begin_attack(true)
	var both := scout.attack.damage
	scout.holds_torch = true
	scout.begin_attack(true)
	check(is_equal_approx(scout.attack.damage, both * 0.8), "one dagger hits less hard than two")
	arena.free()
	Run.start("warrior", 5)


func _test_who_gets_out() -> void:
	section("who gets out")
	# Nobody in trouble: the party goes as one, however far apart.
	var level := await _squad_level(701)
	var done: Array = []
	level.finished.connect(func(_s: bool) -> void: done.append("on"))
	level.retreated.connect(func(_s: bool) -> void: done.append("back"))
	check(level.go_out(level.player.fighter, true) and done == ["on"], "unnoticed, everyone slips through together")
	level.free()
	# One down inside: you get out, then carry on as whoever is left.
	level = await _squad_level(701)
	_clear_out(level)
	level._make_pack("goblin", ["goblin_cutter"] as Array[String], [level.exit_point()])
	level.packs[-1].members[0].process_mode = Node.PROCESS_MODE_DISABLED
	done.clear()
	level.finished.connect(func(_s: bool) -> void: done.append("on"))
	level.retreated.connect(func(_s: bool) -> void: done.append("back"))
	var me := level.player.fighter
	var others := level.squad.members()
	var middle := level._ground(level.tiles[2].box.get_center())
	for hero in others:
		hero.brain.obey(Squad.Order.HOLD, true)
		hero.global_position = middle
	me.global_position = level.entrance_point()
	others[0].take_damage(99999.0)
	others[0].stable = true
	others[1].global_position = level._ground(me.global_position + me.global_position.direction_to(middle) * 1.5)
	var staying := level.staying_inside(me)
	check(others[0] in staying and others[2] in staying and staying.size() == 2, "whoever is at the door comes with you, the rest stay")
	check(not level.go_out(me, false) and me.escaped and others[1].escaped and done.is_empty(), "the level goes on without you")
	check(level.player.fighter == others[2] and Run.lead == level.heroes.find(others[2]), "and you are the one still standing")
	level.player.fighter.take_damage(99999.0)
	level._hand_over(others[2])
	check(level.player.fighter == others[0], "when they're out too, you are the one on the ground")
	Run.light = Run.Light.TORCH
	Run.bearer = level.heroes.find(others[2])
	await ticks(2)
	check(Run.light == Run.Light.LANTERN, "a torch that left with its bearer is no use to you: back to the lantern")
	others[0].global_position = level._ground(level.entrance_point() + level.entrance_point().direction_to(middle) * 4.0)
	Input.action_press("move_forward")
	for i in 60 * 8:
		var to := level.entrance_point() - others[0].global_position
		level.player.camera.yaw = atan2(-to.x, -to.z)
		await ticks(1)
		if not done.is_empty():
			break
	Input.action_release("move_forward")
	check(others[0].escaped, "you can crawl to the porters yourself")
	await ticks(60 * 3)
	check(done == ["back"] and Run.party.all(func(m: Dictionary) -> bool: return m.alive), "then it's a retreat, and everyone lives")
	level.free()
	# Gone on through the far door: that becomes a way out as well.
	level = await _squad_level(701)
	_clear_out(level)
	level._make_pack("goblin", ["goblin_cutter"] as Array[String], [level.entrance_point()])
	level.packs[-1].members[0].process_mode = Node.PROCESS_MODE_DISABLED
	done.clear()
	level.finished.connect(func(_s: bool) -> void: done.append("on"))
	me = level.player.fighter
	me.global_position = level.exit_point()
	others = level.squad.members()
	for hero in others:
		hero.brain.obey(Squad.Order.HOLD, true)
		hero.global_position = me.global_position
	others[0].global_position = level._ground(level.tiles[2].box.get_center())
	others[0].take_damage(99999.0)
	others[1].global_position = level._ground(level.tiles[1].box.get_center())
	check(level.way_out(me.global_position) == level.entrance_point(), "the porters wait at the entrance")
	level.go_out(me, true)
	check(level.player.fighter == others[1] and level.way_out(level.exit_point()) == level.exit_point(), "once friends are through, the far door will do")
	check(level.go_out(others[1], true) and done == ["on"] and Run.party[Run.lead].alive, "the last one standing out, the run goes on from the far side")
	var fallen: Dictionary = Run.party[level.heroes.find(others[0])]
	check(not fallen.alive and fallen.lost, "and whoever was down inside is left behind, lost")
	level.free()
	Run.start("warrior", 5)


func _test_lost() -> void:
	section("lost in the dark")
	var level := await _squad_level(701)
	_clear_out(level)
	level._make_pack("goblin", ["goblin_cutter"] as Array[String], [level.exit_point()])
	level.packs[-1].members[0].process_mode = Node.PROCESS_MODE_DISABLED
	var me := level.player.fighter
	var others := level.squad.members()
	var middle := level._ground(level.tiles[2].box.get_center())
	for hero in others:
		hero.brain.obey(Squad.Order.HOLD, true)
		hero.global_position = middle
	me.global_position = level.entrance_point()
	var dead := others[2]
	dead._die()
	check(dead.body_left() and dead in level.left_behind() and dead.carriable(), "a body lies where they fell, and can be carried")
	others[0].pick_up(dead)
	check(others[0].carrying == dead and not dead.body_left() and not dead in level.left_behind(), "on a shoulder, it isn't left behind")
	others[0].global_position = level.entrance_point()
	await ticks(3)
	check(dead.escaped and others[0].carrying == null, "the porters take the body at the entrance")
	var asked: Array = []
	level.stranded.connect(func(standing: Array) -> void: asked.append(standing))
	level.packs[-1].turn_hostile(others[1])  # a fight: nobody slips out together now
	await ticks(2)
	var went := level.go_out(me, false)
	check(not went and asked.size() == 1 and asked[0] == [others[1]], "out in the middle of a fight, you're asked about the one still standing inside")
	level.abandon_inside()
	await ticks(2)
	var left: Dictionary = Run.party[level.heroes.find(others[1])]
	var body: Dictionary = Run.party[level.heroes.find(dead)]
	check(not left.alive and left.lost, "left on their feet inside: lost")
	check(Run.party[level.heroes.find(others[0])].alive and Run.party[0].alive, "whoever got out is fine")
	check(not body.alive and not body.lost and body.deaths == 1 and Run.raise_cost(level.heroes.find(dead)) == 50, "the body carried out can be raised")
	check(Run.raise_cost(level.heroes.find(others[1])) == -1, "the lost can't")
	level.free()
	# Dead and left in a dungeon that's still awake: lost. Secured, the porters fetch the body.
	level = await _squad_level(701)
	_clear_out(level)
	level.heroes[1]._die()
	check(level.left_behind().is_empty(), "with nothing left alive in here, the porters fetch the dead")
	level.retreat()
	check(not Run.party[1].alive and not Run.party[1].lost, "and they can be raised")
	level.free()
	Run.start("warrior", 5)


func _test_no_mercy() -> void:
	section("no mercy for the fallen")
	Run.start("warrior", 5)
	var level := await _enter(_nodeinfo())
	_clear_out(level)
	var lost: Array = []
	level.party_lost.connect(func() -> void: lost.append(true))
	var spot := level._ground(level.tiles[1].box.get_center())
	var pack := level._make_pack("goblin", ["goblin_cutter"] as Array[String], [spot])
	var foe := pack.leader()
	var down := level.heroes[1]
	var up := level.heroes[0]
	down.global_position = level._ground(spot + Vector3(1.5, 0, 0))
	up.global_position = level._ground(spot + Vector3(-1.5, 0, 0))
	up.max_hp = 99999.0
	up.hp = up.max_hp
	pack.turn_hostile(up)
	down.take_damage(99999.0)
	down.stable = true
	await ticks(60 * 8)
	check(down.state == Fighter.State.DOWNED, "nobody bothers with the fallen while a hero stands")
	up.stood = true
	up.take_damage(9999999.0)
	check(not level.anyone_up(), "now nobody does")
	await ticks(60)
	check(level.heroes.all(func(h: Fighter) -> bool: return h.state == Fighter.State.DOWNED), "there's a breath before it starts")
	var died_at := -1
	for i in 60 * 25:
		await ticks(1)
		if level.heroes.all(func(h: Fighter) -> bool: return h.state == Fighter.State.DEAD):
			died_at = i
			break
	check(died_at > 0, "then they are finished off, one after the other (%.1fs)" % (died_at / 60.0))
	await ticks(60 * 3)
	check(lost.size() == 1, "and the dark keeps you")
	level.free()
	# Out of sight, you still have a chance.
	Run.start("warrior", 5)
	level = await _enter(_nodeinfo())
	_clear_out(level)
	pack = level._make_pack("goblin", ["goblin_cutter"] as Array[String], [level.exit_point()])
	pack.turn_hostile(level.heroes[0])
	for hero in level.heroes:
		hero.take_damage(99999.0)
	await ticks(60 * 6)
	check(level.heroes.any(func(h: Fighter) -> bool: return h.escaped), "near the door with nobody close, you can crawl clear")
	level.free()
	# Someone about to get back up isn't prey.
	level = await _enter(_nodeinfo())
	level._rising.append([level.heroes[0], 2.0])
	check(level.is_rising(level.heroes[0]) and not level.is_rising(level.heroes[1]), "Mending is given its moment")
	level.free()
	Run.start("warrior", 5)


func _test_light() -> void:
	section("lantern and torch")
	Run.start("warrior", 5)
	check(Run.light == Run.Light.LANTERN and Run.BURN[Run.Light.LANTERN] == 1800.0 and Run.BURN[Run.Light.TORCH] == 600.0, "a lantern burns 30 minutes, a torch 10")
	Run.burn(1000.0)
	Run.switch_light()
	Run.burn(100.0)
	Run.switch_light()
	check(Run.light_left[Run.Light.LANTERN] == 800.0 and Run.light_left[Run.Light.TORCH] == 500.0, "what you put away keeps what it had")
	Run.burn(801.0)
	check(Run.light == Run.Light.LANTERN and Run.spare(Run.Light.LANTERN) == 0, "an empty lantern is refilled")
	Run.burn(1801.0)
	check(Run.light == Run.Light.TORCH and Run.light_left[Run.Light.TORCH] == 500.0, "with no oil you fall back on the torch")
	for i in 4:
		Run.burn(601.0)
	check(Run.light == Run.Light.DARK, "then darkness")
	Run.switch_light()
	check(Run.light == Run.Light.DARK, "with nothing to light")
	Run.find_light(Run.Light.TORCH)
	check(Run.light == Run.Light.TORCH and Run.spare(Run.Light.TORCH) == 0, "a torch you find is lit at once")
	# What light does.
	var arena := _arena()
	var hero := Fighter.spawn("warrior", Characters.DATA.warrior, Fighter.Faction.PARTY)
	arena.add_child(hero)
	var seen: Array[float] = []
	var sight: Array[float] = []
	for kind in 3:
		Run.light = kind as Run.Light
		hero.holds_torch = Run.light == Run.Light.TORCH
		hero.crouched = true
		seen.append(hero.visibility())
		hero.crouched = false
		sight.append(Trap.sight(hero))
	check(seen[0] <= seen[1] and seen[1] < 0.3 and seen[2] == 1.0, "crouching hoods a lantern but not a torch: %s" % str(seen))
	check(sight[0] < sight[1] and sight[1] < sight[2], "more light, more traps seen: %s" % str(sight))
	Run.light = Run.Light.LANTERN
	hero.holds_torch = false
	hero.sprinting = true
	check(Trap.sight(hero) < sight[1] * 0.5, "sprinting makes them hard to spot")
	arena.free()
	# The button for it.
	var level := await _level(33, "den", Run.Approach.CASE)
	await _tap("light_swap")
	check(Run.light == Run.Light.TORCH, "G lights the torch")
	Input.action_press("modifier")
	await _tap("crouch")
	Input.action_release("modifier")
	check(Run.light == Run.Light.LANTERN and not level.player.crouching, "LB + R3 goes back, without crouching")
	level.free()


func _test_peoples() -> void:
	section("bandits and the orcs of the Bloom")
	var seen := {}
	for map_seed in 60:
		for node in DungeonMap.generate(map_seed, 2).nodes:
			seen[node.race] = true
	check(seen.size() == 3, "goblins, bandits and orcs all hold nodes")
	var level := await _enter(_nodeinfo())
	_clear_out(level)
	var me := level.player.fighter
	# The roomiest tile, so there's space to charge across.
	var room := level.tiles[1]
	for placed in level.tiles:
		if placed.box.size.x * placed.box.size.z > room.box.size.x * room.box.size.z:
			room = placed
	var spot := level._ground(room.box.get_center() - Vector3(3, 0, 0))
	var orcs := level._make_pack("orc", ["orc_raider"] as Array[String], [spot])
	check(not orcs.will_talk(), "orcs can't be talked to")
	orcs.notice(orcs.leader().brain, me)
	check(orcs.state == Pack.State.HOSTILE, "they attack on sight")
	# Charge: from across the room they come at a run.
	me.global_position = spot
	orcs.leader().global_position = level._ground(spot + Vector3(6, 0, 0))
	var rushed := false
	for i in 120:
		me.hp = me.max_hp
		await ticks(1)
		rushed = rushed or orcs.leader().has_effect("rushing")
	check(rushed, "and charge")
	orcs.leader().retire()
	orcs.members[0].pacified = true
	# Not paid to die.
	var ran := 0
	for i in 40:
		var gang := level._make_pack("bandit", ["bandit"] as Array[String], [spot])
		var one := gang.leader()
		one.hp = one.max_hp * 0.4
		one.brain._test_nerve()
		ran += int(one.brain.mood == EnemyBrain.Mood.FLEEING)
		one.pacified = true
		one.retire()
	check(ran > 10 and ran < 38, "a badly hurt bandit often runs (%d of 40)" % ran)
	var led := level._make_pack("bandit", ["bandit_captain", "bandit"] as Array[String], [spot])
	check(led.will_talk(), "bandits will talk")
	led.members[1].hp = 1.0
	led.members[1].brain._test_nerve()
	check(led.members[1].brain.mood != EnemyBrain.Mood.FLEEING, "but not with their Captain watching")
	level.free()


func _test_patrols() -> void:
	section("patrols")
	var level := await _enter(_nodeinfo())
	for hero in level.heroes:
		hero.add_effect("vanish", 9999.0)
		hero.brain.obey(Squad.Order.HOLD, true)
	var before := level.packs.size()
	Run.patrol_in = 0.01
	Tension.reset(30.0)
	await ticks(2)
	check(is_equal_approx(Run.PATROL_EVERY, 300.0) and Run.patrol_in > 299.0, "one is due every five minutes")
	level.send_patrol(1)
	var patrol := level.packs[-1]
	check(level.packs.size() > before and patrol.passing, "it arrives as a pack of its own")
	var door := patrol.leader().global_position
	check(door.distance_to(level.heroes[0].global_position) > 10.0, "by the door farther from you")
	var farthest := 0.0
	for i in 60 * 120:
		await ticks(1)
		if patrol.leader() == null:
			break
		farthest = maxf(farthest, patrol.leader().global_position.distance_to(door))
	check(patrol.state == Pack.State.GONE and farthest > 15.0, "walks the whole node and leaves (%.0f m)" % farthest)
	_clear_out(level)
	for pack in level.packs:
		pack.state = Pack.State.GONE
	level._check_secured()
	Run.patrol_in = 0.5
	before = level.packs.size()
	await ticks(60)
	check(level.packs.size() == before and Run.patrol_in == 0.5, "secured ground gets none, and stops the clock")
	level.free()
	Tension.reset()
	Run.start("warrior", 5)


# --- The Harrow Barrow ---

## A fresh party of four at the barrow's mouth. The player's hero doesn't act by itself.
func _barrow(tension := 0.0) -> BarrowLevel:
	Run.start_party(HeroKits.companions(), 71, "barrow")
	Tension.reset(tension)
	return await _enter(Run.map.nodes[1]) as BarrowLevel


## Move everyone somewhere, holding still.
func _put_party(level: BarrowLevel, room: BarrowLevel.Room, spot: String, ahead := 0.0) -> void:
	for i in level.heroes.size():
		var hero := level.heroes[i]
		hero.brain.obey(Squad.Order.HOLD, true)
		hero.global_position = level._ground(level._spot(room, spot) * Vector3(0.8 * i, 0, ahead)) + Vector3.UP * 0.05


func _foe(arena: Node3D, id: String, at: Vector3) -> Fighter:
	var foe := Fighter.spawn(id, Enemies.data(id), Fighter.Faction.DENIZEN)
	arena.add_child(foe)
	foe.global_position = at + Vector3(0, 0.02, 0)
	return foe


func _test_barrow_plan() -> void:
	section("the barrow's rooms fit together")
	var rooms := Stitcher.fixed(BarrowLevel.ROOMS)
	check(rooms.size() == BarrowLevel.Room.size() and rooms.size() == BarrowLevel.TITLE.size(), "eight rooms, each with a name")
	for i in rooms.size():
		for j in range(i + 1, rooms.size()):
			check(not rooms[i].box.grow(-0.2).intersects(rooms[j].box.grow(-0.2)), "%s and %s don't overlap" % [BarrowLevel.TITLE[i], BarrowLevel.TITLE[j]])
	for i in range(1, 7):
		var a := Stitcher.door(rooms[i - 1], rooms[i - 1].exit)
		var b := Stitcher.door(rooms[i], rooms[i].entry)
		check(a.origin.distance_to(b.origin) < 0.01 and a.basis.z.dot(b.basis.z) < -0.99, "the door into %s meets" % BarrowLevel.TITLE[i])
	var map := DungeonMap.barrow(5)
	check(map.nodes.size() == 2 and map.nodes[1].kind == "barrow" and map.nodes[0].links == [1], "the chart has the wagon and the barrow")


func _test_damage_types() -> void:
	section("damage types")
	var arena := _arena()
	for row: Array in [["skeleton", "Crush", 2.0], ["skeleton", "Slash", 1.0], ["skeleton", "Pierce", 0.5], ["skeleton", "Toxic", 0.0]]:
		var foe := _foe(arena, row[0], Vector3.ZERO)
		foe.max_hp = 1000.0
		foe.hp = 1000.0
		foe.take_damage(20.0, null, row[1])
		check(is_equal_approx(1000.0 - foe.hp, 20.0 * row[2] * (1.0 - foe.data.armor)), "%s on a %s counts x%s (lost %s)" % [row[1], row[0], row[2], 1000.0 - foe.hp])
		foe.free()
	for id: String in Enemies.DATA:
		var foe := _foe(arena, id, Vector3.ZERO)
		check(not Weapons.type_for(foe.weapon, Dir.TOP).is_empty(), "%s deals a type of damage" % id)
		foe.free()
	for id: String in Characters.DATA:
		check(not Weapons.type_for(Weapons.DATA[Characters.DATA[id].weapon], Dir.TOP).is_empty(), "%s deals a type of damage" % id)
	arena.free()


func _test_barrow_dead() -> void:
	section("the dead and what they do")
	var arena := _arena()
	var hero := _of_class(arena, "Fighter")
	var body := _foe(arena, "zombie", Vector3(0, 0, -2))
	body.take_damage(9999.0, hero, "Slash")
	check(body.is_up() and body.hp == 1.0, "a zombie won't stay down")
	body.take_damage(9999.0, hero, "Slash")
	check(body.state == Fighter.State.DEAD, "the second time it does")
	body = _foe(arena, "zombie", Vector3(0, 0, -2))
	body.take_damage(9999.0, hero, "Radiant")
	check(body.state == Fighter.State.DEAD, "holy light ends one at once")

	var ooze := _foe(arena, "bloom_ooze", Vector3(3, 0, 0))
	var halves: Array = []
	ooze.split.connect(func(f: Fighter) -> void: halves.append(f.hp))
	ooze.take_damage(10.0, hero, "Crush")
	check(halves.is_empty(), "a mace doesn't split an ooze")
	var whole := ooze.hp
	ooze.take_damage(10.0, hero, "Slash")
	check(halves.size() == 1 and halves[0] < whole * 0.5, "a blade does, and each half has half the health")
	ooze.lurking = true
	check(not hero.is_hostile_to(ooze), "nobody can aim at one they take for a stain")

	var full := hero.max_hp
	hero.drain(24.0)
	check(is_equal_approx(hero.max_hp, full - 24.0), "draining takes room for health")
	hero.heal(9999.0)
	check(is_equal_approx(hero.hp, full - 24.0), "and healing can't fill it")
	hero.drain(9999.0)
	check(hero.max_hp >= full * Fighter.MIN_HEALTH - 0.01, "there is a floor to it")
	hero.win_back()
	check(is_equal_approx(hero.max_hp, full), "camping gives it back")
	arena.free()


func _test_barrow_rooms() -> void:
	section("inside the barrow")
	var level := await _barrow()
	check(level is BarrowLevel and level.packs.size() == 4, "guards, rats, the ooze and the king")
	var nav := level.get_world_3d().navigation_map
	for i in level.tiles.size():
		var goal := level._ground(level.tiles[i].box.get_center() + (Vector3(2.6, 0, 0) if i == BarrowLevel.Room.WELL else Vector3(1.5, 0, 0)))
		var path := NavigationServer3D.map_get_path(nav, level.entrance_point(), goal, true)
		check(not path.is_empty() and path[-1].distance_to(goal) < 0.6, "you can walk to %s" % BarrowLevel.TITLE[i])
	check(level.exit_point().distance_to(level._spot(BarrowLevel.Room.CHAMBER, "Heart").origin) < 1.0, "and to the flower")
	var shrines: Array = level._props.filter(func(p: Interactable) -> bool: return p is Shrine)
	check(shrines.size() == 1 and shrines[0].ritual_only and level._ground(shrines[0].global_position).distance_to(shrines[0].global_position * Vector3(1, 0, 1)) < 0.5,
		"a shrine for the ritual alone, on open floor (%s)" % [shrines.map(func(s: Shrine) -> float: return snappedf(level._ground(s.global_position).distance_to(s.global_position * Vector3(1, 0, 1)), 0.01))])
	var guards := level.packs[0]
	check(guards.members.all(func(m: Fighter) -> bool: return m.brain.dormant), "the guards stand still")
	check(level.packs[2].members[0].lurking, "the ooze can't be seen")
	check(level.packs[3].members.size() == 2, "one farmer stands with the king against four heroes")

	# Rob the niches.
	_put_party(level, BarrowLevel.Room.OSSUARY, "Niches", 1.0)
	var finds := Run.finds.size()
	for prop in level._props:
		if prop is GraveGoods and prop.disturbed.is_valid():
			prop.use(level.heroes[0])
	check(Run.finds.size() == finds + 3 and Run.finds_value() == 75, "the niches hold three Low pieces")
	check(guards.state == Pack.State.HOSTILE and not guards.members[0].brain.dormant, "and searching them wakes the guards")

	# Omen: a cut-down skeleton stands again, a smashed one doesn't.
	Run.omen = 2
	guards.fought = 99.0
	guards.members[1].take_damage(9999.0, level.heroes[0], "Crush")
	guards.members[1].last_type = "Crush"
	level._spend_omen(guards)
	check(guards.members[1].state == Fighter.State.DEAD and Run.omen == 2, "crushed bones stay down")
	guards.members[2].take_damage(9999.0, level.heroes[0], "Slash")
	level._spend_omen(guards)
	check(guards.members[2].is_up() and Run.omen == 1, "a point of Omen raises a cut-down one")
	level._spend_omen(guards)
	check(Run.omen == 1, "once per pack")
	_clear_out(level)

	# The rat tunnel.
	var tunnel: Crawlway
	for prop in level._props:
		if prop is Crawlway and tunnel == null:
			tunnel = prop
	var hero := level.heroes[0]
	hero.data = hero.data.duplicate()
	hero.data.small = false
	var stood := hero.global_position
	tunnel.use(hero)
	check(hero.global_position == stood, "too big for the rat tunnel")
	hero.data.small = true
	tunnel.use(hero)
	check(level.room_of(hero.global_position) == BarrowLevel.Room.WELL, "someone Small comes out at the well")

	# Traps.
	var frost := level._traps[3]
	Tension.reset(10.0)
	check(frost.asleep(), "the frost glyph sleeps while the barrow does")
	Tension.reset(80.0)
	check(not frost.asleep(), "and wakes with it")
	Tension.reset(0.0)
	var pit := level._traps[1]
	hero.hp = hero.max_hp
	var before := hero.hp
	hero.global_position = pit.global_position + Vector3.UP * 0.05
	await ticks(5)
	check(not pit.armed and hero.hp < before and hero.has_effect("root"), "the false floor drops whoever you're driving")
	level.free()

	level = await _barrow(100.0)
	check(level.packs[0].members.all(func(m: Fighter) -> bool: return not m.brain.dormant), "at the top of the Tension the guards don't wait")
	check(level.packs[1].members[0].id == "rat_king", "and the rats have a king")
	level.free()
	Tension.reset()


func _test_barrow_puzzle() -> void:
	section("the hall of kings")
	var level := await _barrow()
	_clear_out(level)
	_put_party(level, BarrowLevel.Room.HALL, "Bells", 5.0)
	var hero := level.heroes[0]
	check(not level._hoard.can_use(hero), "the alcove is shut")
	var temper := level.packs[3].disposition
	for prop in level._props:
		if prop is Mural:
			prop.use(hero)
	check(level.info.knows_name and level.packs[3].disposition > temper, "the last painting names the king, and he'll like that")
	var tension := Tension.value
	level._faces[2].use(hero)
	check(Tension.value > tension and level._faces.all(func(f: StoneFace) -> bool: return f.enabled), "the wrong face costs Tension and resets them")
	level._faces[0].use(hero)
	check(not level._faces[0].enabled, "wheat first")

	# Half done, out and back.
	level.retreat()
	level.free()
	level = await _enter(Run.map.nodes[1]) as BarrowLevel
	hero = level.heroes[0]
	check(level._faces.all(func(f: StoneFace) -> bool: return f.enabled), "leave it half done and the faces are out again")
	check(level._hoard._pile[0].visible and not level._hoard.can_use(hero), "with the hoard still behind the slab")
	for face in level._faces:
		face.use(hero)
	check(level.info.solved and level._hoard.can_use(hero), "wheat, spear, crown opens the alcove")
	level.retreat()
	level.free()
	level = await _enter(Run.map.nodes[1]) as BarrowLevel
	check(level._hoard.can_use(level.heroes[0]) and level._faces.all(func(f: StoneFace) -> bool: return not f.enabled), "it stays open")
	var finds := Run.finds.size()
	level._hoard.use(level.heroes[0])
	check(Run.finds.size() == finds + 1, "the sun-disc is yours")
	level.retreat()
	level.free()
	level = await _enter(Run.map.nodes[1]) as BarrowLevel
	check(not level._hoard.can_use(level.heroes[0]), "once")
	level.free()
	Tension.reset()


func _test_barrow_door() -> void:
	section("the barred door")
	var level := await _barrow()
	_clear_out(level)
	var fire: Campfire
	for prop in level._props:
		if prop is Campfire:
			fire = prop
	var hero := level.heroes[0]
	check(not level.camp_problem().is_empty(), "no camping with the door open")
	fire.use(hero)
	check(fire.enabled, "and the fire says no")
	level._bar.use(hero)
	check(not level._bar.barred, "nor barring it with friends outside")
	_put_party(level, BarrowLevel.Room.EMBALMERS, "Brazier", 1.2)
	await ticks(5)
	level._bar.use(hero)
	check(level._bar.barred and level.camp_problem().is_empty(), "everyone in, bar down")
	hero.drain(30.0)
	fire.use(hero)
	check(not fire.enabled and hero.drained == 0.0, "now you can camp, and drained health comes back")
	var moved_on := 0
	for i in 40:
		level._siege = 0.0
		level.send_patrol(2)
		if level._siege == 0.0:
			moved_on += 1
	check(moved_on > 12 and moved_on < 36, "most patrols leave a barred door alone (%d of 40)" % moved_on)
	var packs := level.packs.size()
	level._siege = 0.1
	level._behind_door = 2
	await ticks(20)
	check(level._bar.broken and level.packs.size() == packs + 1, "the rest break it down and come in")
	check(not level._bar.can_use(hero), "and it won't bar again")
	level.free()
	Tension.reset()


func _test_barrow_king() -> void:
	section("the barrow-king")
	var level := await _barrow()
	var court := level.packs[3]
	var king := court.leader()
	check(king.id == "barrow_king" and court.will_talk(), "he'll talk")
	Tension.reset(100.0)
	check(court.will_talk(), "even In Bloom")
	Tension.reset(0.0)
	_put_party(level, BarrowLevel.Room.CHAMBER, "Heart", 6.0)
	var hero := level.heroes[0]
	hero.max_hp = 9999.0
	hero.hp = 9999.0
	level.start_parley(court, hero)
	court.end_parley("duel")
	check(court.state == Pack.State.DUEL and king.rival == hero, "a duel of honour")
	check(king.is_hostile_to(hero) and not king.is_hostile_to(level.heroes[1]) and not level.heroes[1].is_hostile_to(king), "nobody else may strike")
	await ticks(30)
	check(court.state == Pack.State.DUEL, "it holds while they fight")
	king.take_damage(king.hp - king.max_hp * 0.4, hero, "Radiant")
	await ticks(3)
	check(king.is_up() and court.state == Pack.State.PACIFIED and king.has_effect("kneeling"), "beaten to half his health, he kneels")
	check(court.active_members().is_empty(), "and his court stands aside")
	level.free()

	level = await _barrow()
	court = level.packs[3]
	_put_party(level, BarrowLevel.Room.CHAMBER, "Heart", 6.0)
	hero = level.heroes[0]
	court.begin_duel(hero)
	hero.take_damage(99999.0)
	await ticks(3)
	check(court.state == Pack.State.HOSTILE and court.leader().rival == null, "if the champion falls, they come for everyone")
	check(court.active_members().size() == 2, "the farmer too")
	level.free()

	level = await _barrow()
	court = level.packs[3]
	_put_party(level, BarrowLevel.Room.CHAMBER, "Heart", 6.0)
	court.begin_duel(level.heroes[0])
	court.turn_hostile(level.heroes[1])
	check(court.state == Pack.State.HOSTILE, "interfering breaks it")
	var finds := Run.finds.size()
	court.members[0].take_damage(9999.0, level.heroes[0], "Slash")
	check(Run.finds.size() == finds + 2, "dead, he leaves his mask and ring")
	level.free()
	Tension.reset()


func _test_banishing() -> void:
	section("cutting the flower")
	var level := await _barrow(60.0)
	_put_party(level, BarrowLevel.Room.CHAMBER, "Heart", 1.0)
	var out: Array = []
	level.finished.connect(func(_s: bool) -> void: out.append("finished"))
	level.packs[3].turn_hostile(level.heroes[0])
	await ticks(2)
	check(level._heart.can_use(level.heroes[0]), "you can cut it mid-fight")
	var tension := Tension.value
	level._heart.use(level.heroes[0])
	await ticks(2)
	check(level.banished and level.enemies_left() == 0, "every dead thing lies down")
	check(Tension.value < tension - 30.0, "and the air clears")
	check(Run.finds.any(func(f: Dictionary) -> bool: return f.quality == "High"), "the king's mask is yours")
	var finds := Run.finds.size()
	level.banish()
	check(Run.finds.size() == finds, "once")
	check(level.phase == NodeLevel.Phase.SECURED, "no more patrols")
	await ticks(5)
	check(not Tension.fighting, "the fight is over")
	level._heart.use(level.heroes[0])
	check(out == ["finished"], "then the way out is open")
	level.free()

	# Kill everything, but leave the flower: that isn't the job.
	level = await _barrow()
	_clear_out(level)
	for pack in level.packs:
		pack.state = Pack.State.GONE
	level._check_secured()
	check(level.phase != NodeLevel.Phase.SECURED and level.info.cleared.size() == 4, "clearing rooms isn't banishing")
	level.free()
	Tension.reset()


func _test_barrow_contract() -> void:
	section("the contract, start to pay")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(3)
	main.take_contract("barrow")
	main.begin_with(HeroKits.companions()[0], 9, false)
	check(Run.contract == "barrow" and is_equal_approx(Tension.value, Run.CONTRACTS.barrow.tension), "the barrow is already stirring")
	await ticks(3)
	main.enter_node(1)
	while main._level == null or not main._level.ready_to_play:
		await get_tree().physics_frame
	check(main._level is BarrowLevel, "the chart leads into the barrow")
	_clear_out(main._level)
	main._level.heroes[1].dread = 3.0
	main._level.retreat()
	await ticks(5)
	check(Run.map.nodes[1].status != DungeonMap.Status.SECURED, "coming out with the flower standing isn't the end of it")
	check(Run.party[1].dread == 0.0, "but dread stays in the dark")
	main.enter_node(1)
	await ticks(3)
	while not main._level.ready_to_play:
		await get_tree().physics_frame
	var coins := Run.coins
	main._level.banish()
	main._level.leave()
	await ticks(5)
	check(Run.coins == coins + 100, "the steward pays 100")
	main.free()
	Run.start("warrior", 5)
	Tension.reset()


# --- The Nemesis ---

func _test_nemesis_rules() -> void:
	section("the Nemesis, on paper")
	check(Nemeses.level_for(1) == 2 and Nemeses.level_for(2) == 2 and Nemeses.level_for(4) == 3 and Nemeses.level_for(6) == 4, "level is the party's plus half the Charge, rounded up")
	var hound := Nemeses.data("hound", 2)
	check(is_equal_approx(hound.hp, (18.0 * 4.0 + 20.0) * Enemies.HP_SCALE), "health is four times the baseline plus 10 a Charge (%d)" % hound.hp)
	check(Nemeses.data("hound", 6).hp > hound.hp and Nemeses.data("hound", 6).damage > hound.damage, "more Charge, more of everything")
	check(Nemeses.relief(4, 1) == 20.0 and Nemeses.relief(4, 2) == 10.0 and Nemeses.relief(4, 3) == 5.0 and Nemeses.relief(4, 4) == 0.0, "put down, it takes its Charge, then half, then 1, then nothing")
	check(Nemeses.spoils("hound", 4, 1).size() == 4 and Nemeses.spoils("hound", 4, 2).size() == 1 and Nemeses.spoils("hound", 4, 4).is_empty(), "and leaves a piece a Charge, then one, then none")
	check(Nemeses.quality(2) == "Good" and Nemeses.quality(4) == "High" and Nemeses.quality(6) == "Amazing", "of a quality set by the Charge")
	check(Nemeses.spoils("hound", 2, 1)[0][1] == "Flora", "the Hound leaves Flora")

	Run.start("warrior", 5)
	Tension.reset(12.0)
	check(Run.nemesis_charges() == [], "a dungeon at 12 has too little to pour")
	Tension.reset(40.0)
	check(Run.nemesis_charges() == [2], "with 30 coin, only Charge 2 is paid for")
	Run.coins = 100
	check(Run.nemesis_charges() == [2, 4, 6], "at 40, with coin, every Charge is on offer")
	var torch: float = Run.light_left[Run.light]
	Run.call_nemesis("hound", 4)
	check(is_equal_approx(Tension.value, 20.0) and Run.nemesis.charge == 4, "the ritual pours 20 of it into the Hound")
	check(Run.coins == 60, "for 40 coin")
	check(Run.light_left[Run.light] < torch or Run.light != Run.Light.LANTERN, "and ten minutes of light")
	Run.light = Run.Light.TORCH
	Run.light_left[Run.Light.TORCH] = 100.0
	var spares: int = Run.spare(Run.Light.TORCH)
	Run.pass_time(Nemeses.RITUAL_TIME)
	check(Run.spare(Run.Light.TORCH) == spares - 1 and is_equal_approx(Run.light_left[Run.Light.TORCH], Run.BURN[Run.Light.TORCH] - 500.0), "torch after torch, if it takes that")
	Run.call_nemesis("hound", 2)
	check(is_equal_approx(Tension.value, 10.0) and Run.nemesis.charge == 6, "a second ritual feeds the one that walks")
	Run.descend()
	check(Run.nemesis.is_empty(), "a new dungeon leaves it behind")
	Tension.reset()


func _test_nemesis_hunt() -> void:
	section("the Hound hunts")
	Run.start("warrior", 5)
	Tension.reset(40.0)
	Run.coins = 100
	Run.call_nemesis("hound", 4)
	var level := await _enter(_nodeinfo())
	_clear_out(level)
	for pack in level.packs:
		pack.state = Pack.State.GONE
	level._check_secured()
	check(level.phase == NodeLevel.Phase.SECURED, "the node is secured")
	var before := level.packs.size()
	Run.nemesis.checks = 3   # by the fourth check it always finds you
	Run.hunt_in = 0.05
	await ticks(10)
	check(level.packs.size() == before + 1 and level.packs[-1].race == "nemesis", "it finds you even on secured ground")
	var hound := level.packs[-1].members[0]
	check(hound.data.nemesis == "hound" and not level.packs[-1].will_talk(), "and won't be talked to")
	check(level.enemies_left() == 0, "it doesn't unsecure the node")
	for hero in level.heroes:
		hero.add_effect("vanish", 60.0)
		hero.max_hp = 9999.0
		hero.hp = 9999.0
	hound.global_position = level._ground(level.heroes[0].global_position + Vector3(4, 0, 0))
	var tension := Tension.value
	await ticks(90)
	check(hound.target != null and hound.target.faction == Fighter.Faction.PARTY, "hiding doesn't help: it always knows where you are")
	check(Tension.fighting and Tension.only_the_nemesis, "a fight with it alone")
	check(Tension.value - tension < 0.06, "doesn't add to the Tension (%.2f)" % (Tension.value - tension))
	check(level.heroes.any(func(h: Fighter) -> bool: return h.dread_meter > 0.15), "its howl fills the dread meters (%s, howled %s)" % [level.heroes.map(func(h: Fighter) -> float: return snappedf(h.dread_meter, 0.01)), hound.brain._howled])
	var door: DungeonDoor
	for thing in get_tree().get_nodes_in_group("interactables"):
		if thing is DungeonDoor and thing.kind == DungeonDoor.Kind.EXIT:
			door = thing
	check(door.can_use(level.heroes[0]), "and the far door still opens: you can run")

	# Pack Leader: harder on someone off their feet.
	var hero := level.heroes[1]
	for other: Fighter in get_tree().get_nodes_in_group("fighters"):
		other.process_mode = Node.PROCESS_MODE_DISABLED  # nobody else's blow lands between the two bites
	hero.hp = 9999.0
	hero.dread = 0.0  # its howl may land between the two bites
	hero.exhaustion = 0.0
	hero.effects.clear()  # under load, an earlier knockdown may not have worn off yet
	hero._enter(Fighter.State.FREE)
	hero.take_damage(100.0, hound)
	var plain := 9999.0 - hero.hp
	hero.hp = 9999.0
	hero.dread = 0.0
	hero.exhaustion = 0.0
	hero.stagger(2.0)
	hero.take_damage(100.0, hound)
	check(is_equal_approx(9999.0 - hero.hp, plain * Nemeses.PACK_LEADER), "it bites harder at someone staggered (%.2f, plain %.2f, effects %s)" % [9999.0 - hero.hp, plain, hero.effects.keys()])

	# Leaving doesn't heal it.
	hound.hp = hound.max_hp * 0.5
	level._remember_the_nemesis()
	check(is_equal_approx(Run.nemesis.health, 0.5), "it remembers its wounds")

	# Put down.
	Tension.reset(60.0)
	tension = Tension.value
	var finds := Run.finds.size()
	hound.take_damage(99999.0, level.heroes[0], "Slash")
	await ticks(5)
	check(Run.nemesis.downs == 1 and Run.nemesis.checks == 0 and Run.nemesis.health == 1.0, "put down, it isn't gone: the hunt starts over")
	check(Tension.value < tension - 15.0, "the Tension drops by its Charge")
	check(Run.finds.size() == finds + 4 and Run.finds[-1].quality == "High", "and it leaves four pieces of High Flora")
	check(level.packs[-1].state == Pack.State.GONE and not Tension.fighting, "the fight is over")
	Run.hunt_in = 0.05
	Run.nemesis.checks = 3
	await ticks(10)
	check(level.packs[-1].race == "nemesis" and level.packs[-1].active_members().size() == 1, "and it comes back")
	level.free()
	Tension.reset()
	Run.start("warrior", 5)


func _test_nemesis_shrine() -> void:
	section("the ritual at a shrine")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	main.begin("warrior", 4)
	main.enter_node(1)
	while main._level == null or not main._level.ready_to_play:
		await ticks(1)
	var level: NodeLevel = main._level
	_clear_out(level)
	var shrine: Shrine = level._props.filter(func(p: Interactable) -> bool: return p is Shrine)[0]
	Tension.reset(15.0)
	level.visit_shrine(shrine, level.player.fighter)
	check(main._shrine_menu.buttons.size() == 4, "two boons, the ritual at Charge 2 alone, or leave it (%d)" % main._shrine_menu.buttons.size())
	main._leave_shrine()
	Tension.reset(45.0)
	Run.coins = 100
	level.visit_shrine(shrine, level.player.fighter)
	check(main._shrine_menu.buttons.size() == 6, "at 45, all three Charges")
	check(Nemeses.SHAPES[shrine.shape].ritual in main._shrine_menu.buttons[2][0], "it names the ritual of the shape the shrine raises: '%s'" % main._shrine_menu.buttons[2][0])
	main._shrine_menu.buttons[3][1].call()
	await ticks(2)
	check(Run.nemesis.shape == shrine.shape and Run.nemesis.charge == 4 and is_equal_approx(Tension.value, 25.0), "Charge 4 takes 20 Tension")
	check(not shrine.enabled and Run.boons.is_empty() and Run.omen == 0 and Run.coins == 60, "instead of a boon, for coin, not Omen")
	main.queue_free()
	await ticks(2)
	Tension.reset()


# --- Treasure and Factions ---

func _test_nemesis_shapes() -> void:
	section("the other four Nemeses")
	for id: String in Nemeses.ORDER:
		var d := Nemeses.data(id, 4)
		check(d.hp > 0.0 and Weapons.DATA.has(d.weapon) and Nemeses.spoils(id, 4, 1).size() == 4, "%s is whole" % Nemeses.SHAPES[id].name)
	check(Nemeses.spoils("king", 2, 1)[0][1] == "Memento Mori" and Nemeses.spoils("warden", 2, 1)[0][1] == "Vestiges"
		and Nemeses.spoils("saint", 2, 1)[0][1] == "Ornaments" and Nemeses.spoils("eater", 2, 1)[0][1] == "Enigmas", "each leaves its own Treasure")
	check(Nemeses.SHAPES.warden.scent == -1 and "Slash" in Nemeses.data("warden", 2).resists, "the Warden: slow to wake, stone hide")
	Run.start("warrior", 5)
	check(not "warden" in Nemeses.open_shapes() and Nemeses.open_shapes().size() == 4, "a level 1 party can't call the Warden")
	var pick_rng := RandomNumberGenerator.new()
	var picks := {}
	for i in 200:
		picks[Nemeses.offered(pick_rng)] = true
	check(not picks.has("warden") and picks.size() == 4, "and no shrine offers it")
	Run.party[0].data = Run.party[0].data.duplicate()
	Run.party[0].data.level = 3
	check("warden" in Nemeses.open_shapes(), "a level 3 party can")
	# The Hollow King.
	Run.start("warrior", 5)
	Tension.reset(40.0)
	Run.coins = 100
	Run.call_nemesis("king", 4, 0)
	var level := await _enter(_nodeinfo())
	_clear_out(level)
	for hero in level.heroes:
		hero.max_hp = 9999.0
		hero.hp = 9999.0
	var king := level.wake_nemesis()
	var court: Pack = king.brain.pack
	check(court.members.size() == 5 and court.members.slice(1).all(func(m: Fighter) -> bool: return m.has_meta("court") and m.id == "zombie"), "the King walks with a zombie a point of Charge")
	check(Nemeses.crowned(court.members[1]), "Crown of the Dead on his court")
	court.members[1].add_effect("rooted", 4.0)
	check(is_equal_approx(court.members[1].effects.rooted, 4.0 * Nemeses.CROWN_SHARE), "who shrug off half of a condition")
	var fallen := level.heroes[1]
	fallen.global_position = level._ground(king.global_position + Vector3(2, 0, 0))
	await ticks(1)
	fallen._die()
	await ticks(3)
	var risen: Array = court.members.filter(func(m: Fighter) -> bool: return m.has_meta("body"))
	check(risen.size() == 1 and not fallen.visible and risen[0].display_name.contains(fallen.display_name), "Rise: a hero dead near him walks in his court (%d risen, visible %s, %.1f m, %d members)" % [risen.size(), fallen.visible, fallen.flat_distance(king), court.members.size()])
	king.take_damage(999999.0, level.heroes[0], "Radiant")
	await ticks(3)
	check(court.members.filter(func(m: Fighter) -> bool: return m.has_meta("court")).all(func(m: Fighter) -> bool: return m.state == Fighter.State.DEAD),
		"put down, his court falls with him")
	check(fallen.visible and fallen.state == Fighter.State.DEAD, "and the body lies down again, to be raised")
	level.free()
	# The Stone Warden.
	Run.start("warrior", 5)
	Tension.reset(40.0)
	Run.coins = 100
	Run.call_nemesis("warden", 4, 0)
	level = await _enter(_nodeinfo())
	_clear_out(level)
	for hero in level.heroes:
		hero.max_hp = 9999.0
		hero.hp = 9999.0
	var warden := level.wake_nemesis()
	var hero := level.heroes[0]
	warden.global_position = level._ground(hero.global_position + Vector3(2.0, 0, 0))
	await ticks(1)
	MonsterMoves.fire(warden, "quake", hero)
	check(hero.hp < 9999.0 and hero.state == Fighter.State.STAGGER, "Quake: Crush, and knocked down")
	hero.hp = 9999.0
	await ticks(90)
	hero.add_effect("dodged", 0.5)
	var hp := hero.hp
	MonsterMoves.fire(warden, "quake", hero)
	check(is_equal_approx(hero.hp, hp), "unless you dodged it")
	# Somewhere well away, whichever way the rooms run.
	var away := level._ground(hero.global_position + Vector3(16.0, 0, 0))
	for dir in [Vector3(-16, 0, 0), Vector3(0, 0, 16), Vector3(0, 0, -16), Vector3(12, 0, 12), Vector3(-12, 0, -12), Vector3(12, 0, -12), Vector3(-12, 0, 12)]:
		var other := level._ground(hero.global_position + dir)
		if other.distance_to(hero.global_position) > away.distance_to(hero.global_position):
			away = other
	warden.global_position = away
	await ticks(1)
	warden._enter(Fighter.State.FREE)
	var burst: bool = warden.brain._through_the_wall(hero, MonsterMoves.BURST_AFTER + 0.1)
	check(burst and warden.flat_distance(hero) < MonsterMoves.BURST_NEAR + 1.5, "kept off, it comes through the wall (%s, %.1f m)" % [burst, warden.flat_distance(hero)])
	var soaked_slash := warden._soaked(100.0, hero, "Slash")
	var soaked_crush := warden._soaked(100.0, hero, "Crush")
	check(soaked_slash < soaked_crush, "Slash does less to stone (%.0f to %.0f)" % [soaked_slash, soaked_crush])
	var p: PlayerController = level.players[0]
	p.fighter.sprinting = true
	p.fighter.velocity = Vector3(5, 0, 0)
	check(level.outrunning(), "running flat out: the hunt's clock stands still")
	level.free()
	# The Fallen Saint.
	Run.start("warrior", 5)
	Tension.reset(40.0)
	Run.coins = 100
	Run.call_nemesis("saint", 4, 1)
	level = await _enter(_nodeinfo())
	_clear_out(level)
	for h in level.heroes:
		h.max_hp = 9999.0
		h.hp = 9999.0
	var saint := level.wake_nemesis()
	check(saint.brain.sworn == level.heroes[1], "the Vow: sworn against whoever performed the ritual")
	saint.global_position = level._ground(level.heroes[0].global_position + Vector3(3, 0, 0))
	await ticks(1)
	level.heroes[0].add_effect("vanish", 30.0)
	check(level.heroes[0].visibility() >= 1.0, "Halo: nobody in its light can hide")
	saint.brain.hurt_by[level.heroes[0]] = 50.0
	level.heroes[1]._die()
	check(saint.brain._vow() == level.heroes[0], "the sworn one falls: the Vow passes to whoever hurt it most")
	MonsterMoves.fire(saint, "penance", level.heroes[0])
	check(level.heroes[0].has_effect("grabbed") and level.heroes[0].hold_kind == "chained", "Penance: chains of light")
	level.free()
	# The Lantern-Eater.
	Run.start("warrior", 5)
	Tension.reset(40.0)
	Run.coins = 100
	Run.call_nemesis("eater", 4, 0)
	level = await _enter(_nodeinfo())
	_clear_out(level)
	var eater := level.wake_nemesis()
	eater.global_position = level._ground(level.heroes[0].global_position + Vector3(3, 0, 0))
	await ticks(1)
	check(Nemeses.light_share(level.heroes[0]) == Nemeses.EATS_SHARE, "Eats Light: your light reaches half as far near it")
	Run.light = Run.Light.LANTERN
	Run.light_left[Run.Light.LANTERN] = 100.0
	var oil := Run.spare(Run.Light.LANTERN)
	MonsterMoves.fire(eater, "snuff", level.heroes[0])
	check(Run.spare(Run.Light.LANTERN) == oil - 1 or Run.light != Run.Light.LANTERN, "Snuff: the flask is spent, and the next comes from the packs")
	check(eater.data.shadow_body and eater.data.howl_word == "whispers", "Shadow Body, and its Whisper")
	level.free()
	Tension.reset()
	Run.start("warrior", 5)


func _test_omen_moves() -> void:
	section("Omen moves for every people")
	check(Omens.DATA.frenzy.name == "Bloodlust", "the dungeon's own frenzy is Bloodlust now")
	Run.start("warrior", 5)
	var level := await _enter(_nodeinfo())
	_clear_out(level)
	for h in level.heroes:
		h.max_hp = 9999.0
		h.hp = 9999.0
	var hero := level.heroes[0]
	var near := func(dx: float) -> Vector3: return hero.global_position + Vector3(dx, 0, 1.5)
	var spend := func(pack: Pack, fought := 7.0) -> void:
		pack.turn_hostile(hero)
		for m in pack.members:
			m.brain.mood = EnemyBrain.Mood.COMBAT
		pack.fought = fought
		Run.omen = 1
		level._spend_omen(pack)
	var bandits := level._make_pack("bandit", ["bandit"] as Array[String], [near.call(3.0)])
	spend.call(bandits)
	check(bandits.members.size() >= 2 and bandits.members.size() <= 5 and Run.omen == 0, "Ambush: 1d4 more bandits (%d)" % (bandits.members.size() - 1))
	var goblins := level._make_pack("goblin", ["goblin_cutter", "goblin_spear"] as Array[String], [near.call(4.0), near.call(5.0)])
	spend.call(goblins)
	check(goblins.members.all(func(g: Fighter) -> bool: return g.has_effect("scattering")), "Scatter: every goblin darts off")
	var hobs := level._make_pack("goblin", ["hobgoblin", "hobgoblin"] as Array[String], [near.call(-4.0), near.call(-8.0)])
	spend.call(hobs)
	check(hobs.members.all(func(g: Fighter) -> bool: return g.has_effect("forming")), "Form Up: the hobgoblins close up")
	var orcs := level._make_pack("orc", ["orc_raider", "orc_raider"] as Array[String], [near.call(6.0), near.call(7.0)])
	spend.call(orcs)
	check(orcs.frenzy, "Blood Frenzy: bought")
	orcs.members[1].target = hero
	MonsterMoves.frenzy(orcs, orcs.members[0])
	check(orcs.members[1].state == Fighter.State.WINDUP and orcs.members[1].attack.heavy, "an orc that sees one fall swings a heavy at once")
	var spiders := level._make_pack("spider", ["giant_spider"] as Array[String], [near.call(-6.0)])
	var prey := level.nearest_hero(spiders.members[0].global_position)
	spend.call(spiders, 0.0)
	check(spiders.omen_spent and prey.state == Fighter.State.STAGGER and spiders.members[0].flat_distance(prey) < 2.0, "Drop: at the start of the fight, onto the nearest hero (spent %s, state %d, %.1f m)" % [spiders.omen_spent, prey.state, spiders.members[0].flat_distance(prey)])
	var wolves := level._make_pack("wolf", ["wolf"] as Array[String], [near.call(-3.0)])
	spend.call(wolves)
	check(wolves.members.size() == 1, "Howl: nobody yet")
	await get_tree().create_timer(6.4, false).timeout
	check(wolves.members.size() >= 2 and wolves.members.size() <= 5, "then 1d4 more wolves answer (%d)" % (wolves.members.size() - 1))
	level.free()


func _test_monster_traits() -> void:
	section("monster traits")
	Run.start("warrior", 5)
	var level := await _enter(_nodeinfo())
	_clear_out(level)
	for h in level.heroes:
		h.max_hp = 9999.0
		h.hp = 9999.0
	var hero := level.heroes[0]
	var friend := level.heroes[1]
	var at := func(dx: float, dz := 0.0) -> Vector3: return hero.global_position + Vector3(dx, 0, dz)
	var dead := level._make_pack("undead", ["zombie"] as Array[String], [at.call(1.2)])
	var zombie := dead.members[0]
	zombie.global_position = level._ground(at.call(1.2))
	await ticks(1)
	MonsterMoves.fire(zombie, "grab", hero)
	check(hero.has_effect("grabbed") and hero.held_by == zombie and zombie.holding == hero, "Grab: the zombie holds on")
	check(is_equal_approx(MonsterMoves.blow(zombie, hero), MonsterMoves.GRABBED_HIT), "and its Slam does more to whoever it holds")
	var left: float = hero.effects.grabbed
	hero._begin_dodge()
	check(hero.effects.grabbed < left and hero.state != Fighter.State.DODGE, "a dodge is a wriggle, not a dodge")
	zombie.take_damage(1.0, friend)
	check(not hero.has_effect("grabbed") and zombie.holding == null, "a friend's hit on it lets you go")
	hero.add_effect("dodged", 0.5)
	MonsterMoves.fire(zombie, "grab", hero)
	check(not hero.has_effect("grabbed"), "dodged in time: no grab")
	hero.effects.erase("dodged")
	var slime := level._make_pack("ooze", ["bloom_ooze"] as Array[String], [at.call(-1.2)])
	var ooze := slime.members[0]
	ooze.brain.dormant = false
	ooze.global_position = level._ground(at.call(-1.2))
	await ticks(1)
	MonsterMoves.fire(ooze, "engulf", hero)
	var hp := hero.hp
	for i in 70:
		MonsterMoves.tick_hold(hero, 1.0 / 60.0)
	check(hero.hold_kind == "engulfed" and hero.hp < hp, "Engulf: Toxic each second inside it")
	MonsterMoves.release(hero)
	MonsterMoves.hold(hero, null, 3.0, "webbed")
	friend.global_position = level._ground(at.call(0.0, 1.0))
	await ticks(1)
	left = hero.effects.grabbed
	MonsterMoves.tick_hold(hero, 0.1)
	check(left - float(hero.effects.get("grabbed", 0.0)) > 0.25, "a friend beside you cuts the web")
	MonsterMoves.release(hero)
	var wolves := level._make_pack("wolf", ["wolf", "wolf"] as Array[String], [at.call(0.0, -1.0), at.call(1.0, -1.0)])
	for w in wolves.members:
		w.global_position = level._ground(hero.global_position + Vector3(w.get_index() % 2, 0, -1.0))
	await ticks(1)
	check(is_equal_approx(MonsterMoves.blow(wolves.members[0], hero), MonsterMoves.PACK_HUNTER), "Pack Hunter: harder with another wolf on you")
	var hobs := level._make_pack("goblin", ["hobgoblin", "hobgoblin"] as Array[String], [at.call(8.0), at.call(9.0)])
	hobs.members[0].global_position = level._ground(at.call(8.0))
	hobs.members[1].global_position = level._ground(at.call(9.0))
	await ticks(1)
	check(is_equal_approx(MonsterMoves.shield_wall(hobs.members[0]), MonsterMoves.SHIELD_WALL), "Shield Wall: armour for the hobgoblin beside it")
	var band := level._make_pack("goblin", ["goblin_boss", "goblin_cutter"] as Array[String], [at.call(-8.0), at.call(-9.0)])
	check(MonsterMoves.led(band.members[1]) > 1.0 and is_equal_approx(MonsterMoves.led(band.members[0]), 1.0), "a Boss standing raises the raiders' ATK, not his own")
	band.members[0].collapse()
	check(is_equal_approx(MonsterMoves.led(band.members[1]), 1.0), "and fallen, doesn't")
	var cutter := band.members[1]
	cutter.global_position = level._ground(at.call(2.0, 2.0))
	await ticks(1)
	cutter.slip_away(hero.global_position)
	check(cutter.state == Fighter.State.DODGE, "Slippery: a goblin hops back out of reach")
	var spiders := level._make_pack("spider", ["giant_spider"] as Array[String], [at.call(0.0, 6.0)])
	MonsterMoves.fire(spiders.members[0], "web", hero)
	check(hero.hold_kind == "webbed", "Web: caught at range")
	level.free()


func _test_elite_rules() -> void:
	section("Elites of their kind, archers and the Warlord")
	Tension.reset(40.0)
	check(not Enemies.upgraded("skeleton") and Enemies.data_now("skeleton") == Enemies.data("skeleton"), "Tension 40: an ordinary skeleton")
	Tension.reset(50.0)
	check(Enemies.upgraded("skeleton") and Enemies.data_now("skeleton").get("reassembles", false), "Tension 50 (the wiki's 5+): it Reassembles")
	check(not Enemies.upgraded("bloom_ooze"), "but an ooze waits for Tension 60")
	Tension.reset(60.0)
	var ooze := Enemies.data_now("bloom_ooze")
	check(ooze.get("corrodes", false) and not Enemies.data("bloom_ooze").has("corrodes"), "an Elite ooze corrodes, an ordinary one doesn't")
	check(is_equal_approx(ooze.hp - Enemies.data("bloom_ooze").hp, 7.0 * Enemies.HP_SCALE * Grit.health_mult(Enemies.DATA.bloom_ooze, "Brute")),
		"and has the wiki's 7 health more, scaled like the rest")
	for id: String in ["giant_spider", "zombie"]:
		check(Enemies.data_now(id).get("drains", {}).get("word", "") == "BLIGHTED" and not Enemies.data(id).has("drains"), "an Elite %s's bite Blights" % id)
	check(Enemies.data_now("zombie").look.eyes == Enemies.ELITE_EYES and Enemies.data("zombie").look.eyes != Enemies.ELITE_EYES,
		"an Elite has the Bloom in its eyes")
	check(Enemies.data_now("skeleton_archer").dirs[Dir.LOW] == 3.0 and Enemies.data("skeleton_archer").dirs[Dir.LOW] == 1.0,
		"an Elite archer's Pinning Shot comes twice as often")
	check(not Enemies.data("hobgoblin").has("upgrade") and Enemies.data_now("hobgoblin") == Enemies.data("hobgoblin"), "no upgrade, no change")
	var archer := Enemies.data("skeleton_archer")
	check(archer.keeps_distance and Weapons.DATA[archer.weapon].has("ranged") and archer.attack_type == "Pierce", "a Skeleton Archer keeps its distance, with a longbow")
	check(Weapons.DATA.grave_bow.ranged.dirs[Dir.LOW].effects.has("slowed"), "its Pinning Shot slows")
	check("Crush" in archer.vulnerable and "Pierce" in archer.resists, "brittle to Crush, and arrows glance off it")
	var lord := Enemies.data("hobgoblin_warlord")
	check(lord.level == 4.0 and lord.atk == 17 and lord.elite and lord.raises_atk, "the Hobgoblin Warlord: level 4, ATK 17, and he raises the hobgoblins'")
	check(Weapons.DATA[Enemies.DATA.hobgoblin.weapon].has("ranged") and Enemies.DATA.hobgoblin.volley, "hobgoblins carry bows for a Volley")
	var rng := RandomNumberGenerator.new()
	var with_hobs := 0
	var led_by_lord := 0
	for s in 40:
		rng.seed = s
		Tension.reset(75.0)
		var band := Enemies.compose("goblin", 5, true, rng)
		rng.seed = s
		Tension.reset(60.0)
		var calmer := Enemies.compose("goblin", 5, true, rng)
		if "hobgoblin" in band:
			with_hobs += 1
			led_by_lord += int(band[0] == "hobgoblin_warlord")
		check(calmer[0] == "goblin_boss", "below Tension 70 a Goblin Boss leads (seed %d)" % s)
		if not "hobgoblin" in band:
			check(band[0] == "goblin_boss", "without hobgoblins, still the Boss (seed %d)" % s)
	check(with_hobs > 0 and led_by_lord == with_hobs, "from Tension 70 a warband with hobgoblins has a Warlord at its head (%d of %d)" % [led_by_lord, with_hobs])
	Tension.reset()


func _test_elites_in_play() -> void:
	section("Elites, archers and volleys in a fight")
	Run.start("warrior", 5)
	var level := await _enter(_nodeinfo())
	_clear_out(level)
	for h in level.heroes:
		h.max_hp = 9999.0
		h.hp = 9999.0
	var hero := level.heroes[0]
	for h in level.heroes:
		if h != hero:
			h.global_position = hero.global_position + Vector3(0, 0, 30)
	var at := func(dx: float, dz := 0.0) -> Vector3: return level._ground(hero.global_position + Vector3(dx, 0, dz))
	Tension.reset(60.0)
	# Corrosion
	var slime := level._make_pack("ooze", ["bloom_ooze"] as Array[String], [at.call(1.6)])
	var ooze := slime.members[0]
	ooze.brain.dormant = false
	ooze.global_position = at.call(1.6)
	ooze.max_hp = 99999.0
	ooze.hp = 99999.0
	await ticks(1)
	check(ooze.data.get("corrodes", false), "an ooze met at Tension 60 is an Elite")
	ooze.receive_attack(hero, Attack.from_weapon(hero.weapon, Dir.TOP, false))
	check(hero.corroded == 1, "a weapon that hits it is corroded")
	ooze.receive_attack(hero, Attack.from_shot(Weapons.DATA.war_bow, Dir.TOP, false))
	check(hero.corroded == 1, "an arrow is not")
	for i in 5:
		MonsterMoves.corrode(hero)
	check(hero.corroded == MonsterMoves.CORRODE_MOST and is_equal_approx(MonsterMoves.corroded_share(hero), 0.85), "at worst, blows do 15% less")
	hero.state = Fighter.State.FREE
	hero.ranged_mode = false
	hero.begin_attack(false)
	var dulled := hero.attack.damage
	hero.state = Fighter.State.FREE
	hero.corroded = 0
	hero.begin_attack(false)
	check(dulled < hero.attack.damage * 0.9, "and a corroded blade swings softer (%.1f to %.1f)" % [dulled, hero.attack.damage])
	hero.state = Fighter.State.FREE
	hero.corroded = 2
	level._pack_up()
	check(int(Run.party[0].corroded) == 2, "it goes with the hero out of the dungeon")
	hero.corroded = 0
	slime.state = Pack.State.GONE
	ooze.retire()
	# Reassemble
	Tension.reset(50.0)
	var dead := level._make_pack("undead", ["skeleton"] as Array[String], [at.call(-3.0)])
	var bones := dead.members[0]
	check(bones.data.get("reassembles", false), "a skeleton met at Tension 50 Reassembles")
	bones.take_damage(99999.0, hero, "Slash")
	check(bones.state == Fighter.State.DEAD, "it falls")
	level._reassemble(bones, dead)
	check(bones.is_up() and is_equal_approx(bones.hp, bones.max_hp * MonsterMoves.REASSEMBLE_HEALTH), "and gets up with a little health")
	bones.retire()
	# The archer
	Tension.reset(20.0)
	var guard := level._make_pack("undead", ["skeleton_archer"] as Array[String], [at.call(0.0, -1.5)])
	var archer := guard.members[0]
	archer.global_position = at.call(0.0, -1.5)
	await ticks(1)
	guard.turn_hostile(hero)
	var start := archer.flat_distance(hero)
	await ticks(30)
	check(archer.flat_distance(hero) > start + 0.3, "an archer backs away from a hero who gets close (%.1fm to %.1fm)" % [start, archer.flat_distance(hero)])
	archer.global_position = at.call(0.0, -9.0)
	var shot := false
	for i in 360:
		await ticks(1)
		for p: Projectile in get_tree().get_nodes_in_group("projectiles"):
			shot = shot or p.source == archer
		if shot:
			break
	check(shot, "and shoots from further off")
	archer.retire()
	guard.state = Pack.State.GONE
	# Volley
	var hobs := level._make_pack("goblin", ["hobgoblin", "hobgoblin"] as Array[String], [at.call(6.0, 3.0), at.call(7.0, 3.0)])
	for i in 2:
		hobs.members[i].global_position = at.call(6.0 + i, 3.0)
	await ticks(1)
	hobs.turn_hostile(hero)
	await ticks(2)
	for hob in hobs.members:
		hob.state = Fighter.State.FREE
	hobs._volley_in = 0.0
	hobs.tick(0.01)
	check(hobs.members.all(func(m: Fighter) -> bool: return m.has_effect("volley") and m.get_meta("volley_at") == hero), "Volley: both hobgoblins draw on the same hero")
	var loosed := {}
	for i in 300:
		await ticks(1)
		for p: Projectile in get_tree().get_nodes_in_group("projectiles"):
			if p.source in hobs.members:
				loosed[p.source] = true
		if loosed.size() == 2:
			break
	check(loosed.size() == 2, "and both loose (%d)" % loosed.size())
	await ticks(90)
	check(hobs.members.all(func(m: Fighter) -> bool: return not m.ranged_mode or not m.is_up()), "then put the bows away")
	Tension.reset()
	level.free()


func _test_treasure() -> void:
	section("treasure and who buys it")
	check(Factions.DATA.size() == 30, "thirty Factions")
	for type in Treasure.TYPES:
		for how: String in ["favours", "reduced", "rejects"]:
			var count := Factions.DATA.values().filter(func(f: Dictionary) -> bool: return f[how] == type).size()
			check(count == 3, "%s: three Factions %s it (%d)" % [type, how, count])
	var seed_pouch := {"name": "x", "type": "Flora", "quality": "Good"}
	check(Factions.price("hearthroot_granges", seed_pouch) == 100, "the Granges pay double for Flora")
	check(Factions.price("saltway_company", seed_pouch) == 25, "the Saltway Company pays half")
	check(Factions.price("hearthroot_granges", {"name": "x", "type": "Vestiges", "quality": "Good"}) == -1, "the Granges won't touch Vestiges")
	check(Factions.price(Factions.MARKET, {"name": "x", "type": "Vestiges", "quality": "High"}) == 100, "the market pays Base Price for anything")
	check(Factions.best_offer(seed_pouch, ["saltway_company", "hearthroot_granges"]) == ["hearthroot_granges", 100], "the best offer wins")
	check(Factions.offers({"name": "x", "type": "Vestiges", "quality": "Good"}, ["hearthroot_granges", "saltway_company"]) == ([Factions.MARKET, "saltway_company"] as Array[String]),
		"those who reject a type aren't asked")
	check(Factions.best_offer({"name": "x", "type": "Stones", "quality": "Good"}, ["saltway_company"]) == [Factions.MARKET, 50], "a rejected piece still sells at the market")
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var calm := 0
	var angry := 0
	var types := {}
	for i in 400:
		var low := Treasure.roll(rng, 0.0)
		var high := Treasure.roll(rng, 100.0)
		calm += Treasure.base_price(low[2])
		angry += Treasure.base_price(high[2])
		types[low[1]] = true
		check(low[0].length() > 3 and low[0].substr(0, 1) == low[0].substr(0, 1).to_upper(), "'%s' is a name" % low[0])
	check(angry > calm * 2, "an angry dungeon's Treasure is finer (%d to %d)" % [angry, calm])
	check(types.size() == 10, "all ten types turn up")
	Run.start("warrior", 5)
	check(Run.buyers.size() == 2 and Run.buyers[0] != Run.buyers[1], "two Factions buy in the endless dungeon's town")
	Run.start_party(HeroKits.companions(), 5, "barrow")
	check(Run.buyers == ["hearthroot_granges", "saltway_company"], "the Granges and the Saltway Company in Harrow's Ford")
	Run.start("warrior", 5)


## A pack of these in a level's second room, out of the way of the ones that came with it.
func _put_pack(level: NodeLevel, race: String, ids: Array[String]) -> Pack:
	var spot: Vector3 = level.packs[0].members[0].global_position
	for old in level.packs:
		for member in old.members:
			member.state = Fighter.State.DEAD
			member.retire()
		old.state = Pack.State.GONE
	var pack := level._make_pack(race, ids, [spot])
	pack.disposition = 0.0
	pack.room = RoomReading.room_at(level, spot)
	return pack


func _test_doings() -> void:
	section("caught in the act")
	var seen := {}
	for s in 6:
		var level := await _level(101 + s * 2, "den", Run.Approach.CASE, 4)
		for pack in level.packs:
			seen[pack.doing] = true
			check(pack.want in Doings.WANTS and pack.room > 0, "goblins want something, and have a room")
			if pack.doing != "watch" and pack.members.size() > 1:
				var close := pack.members.filter(func(m: Fighter) -> bool: return m.flat_distance(pack.members[0]) < 3.5).size()
				check(close * 2 >= pack.members.size(), "%s: gathered, %d of %d" % [pack.doing, close, pack.members.size()])
		level.free()
	check(seen.size() >= 3, "packs are found at different things: %s" % [seen.keys()])
	var level := await _level(21, "den", Run.Approach.CASE)
	var pack := _put_pack(level, "goblin", ["hobgoblin", "hobgoblin", "hobgoblin"])
	Doings.begin(level, pack, "sleep")
	await ticks(5)
	var asleep := func() -> int: return pack.members.filter(func(m: Fighter) -> bool: return m.has_effect("sleep")).size()
	check(asleep.call() == 2, "three asleep leave a lookout")
	check(pack.will_talk(), "they can be woken to talk")
	Events.noise.emit(pack.members[0].global_position + Vector3(8, 0, 0), 9.0, null)
	check(asleep.call() == 2, "a far-off noise doesn't wake them")
	pack.notice(pack.members[2].brain, level.heroes[0])
	check(asleep.call() == 0 and pack.state == Pack.State.WARY, "the lookout does, and then they can talk")
	pack.state = Pack.State.CALM
	Doings.begin(level, pack, "sleep")
	pack.begin_parley(level.heroes[0])
	check(asleep.call() == 0, "a talk gets them up")
	pack.state = Pack.State.CALM
	Doings.begin(level, pack, "argue")
	var piles := level.piles().size()
	pack.turn_hostile(level.heroes[0])
	for member in pack.members:
		member.brain.flee()
	check(level.piles().size() == piles + 1 and pack.spoils_dropped, "they leave what they were squabbling over")
	# Signs
	pack = _put_pack_again(level, "goblin", ["goblin_cutter", "goblin_cutter"])
	pack.doing = "dig"
	check(Signs.line(pack, false, false) == "From the next room: iron scraping on stone.", "a vague sign for everyone")
	check("Goblins, a pair of them, digging" in Signs.line(pack, true, true), "skills say who, how many and what: %s" % Signs.line(pack, true, true))
	check(not "oblin" in Signs.line(pack, false, true), "but not who, without the lore")
	check(not pack.signed, "no sign yet")
	var far := -1
	for i in level.tiles.size():
		if Signs.next_door(level, i, pack.room):
			far = i
	check(far >= 0, "the pack's room has a neighbour")
	for hero in level.heroes:
		hero.global_position = level.ground_at(level.tiles[far].box.get_center())
	Signs.tick(level, level._sign_rng)
	check(pack.signed, "next door, the party gets its sign")
	level.free()


func _put_pack_again(level: NodeLevel, race: String, ids: Array[String]) -> Pack:
	var pack := level._make_pack(race, ids, [level.packs[0].members[0].global_position])
	pack.disposition = 0.0
	pack.room = RoomReading.room_at(level, pack.members[0].global_position)
	return pack


func _test_nerve() -> void:
	section("nerve")
	var level := await _level(21, "den", Run.Approach.CASE)
	var pack := _put_pack(level, "bandit", ["bandit", "bandit", "bandit_captain"])
	check(is_equal_approx(Nerve.chance(pack, "half"), 0.3) and is_equal_approx(Nerve.chance(pack, "first"), 0.15), "a captain standing steadies them")
	var dead := _put_pack_again(level, "undead", ["skeleton", "skeleton"])
	check(Nerve.chance(dead, "half") == 0.0, "the dead never break")
	var hobs := _put_pack_again(level, "goblin", ["hobgoblin", "hobgoblin"])
	check(Nerve.chance(hobs, "half") == 0.0, "nor do hobgoblins")
	pack.bloodthirsty = true
	check(Nerve.chance(pack, "half") == 0.0, "nor anything the Bloom has touched")
	pack.bloodthirsty = false
	level._rng.seed = 4
	pack.turn_hostile(level.heroes[0])
	pack.members[2].take_damage(99999.0)
	await ticks(2)
	check(pack.tested.has("leader"), "their captain's fall tries them")
	var two := _put_pack_again(level, "bandit", ["bandit", "bandit"])
	two.turn_hostile(level.heroes[0])
	Nerve.break_pack(two)
	check(two.yielded and two.state == Pack.State.PACIFIED and two.kneeling().size() == 2, "no more of them than of you: they kneel")
	var many := _put_pack_again(level, "rat", ["giant_rat", "giant_rat"])
	many.turn_hostile(level.heroes[0])
	Nerve.break_pack(many)
	check(many.active_members().is_empty() and not many.yielded, "beasts run")
	two.turn_hostile(level.heroes[0])
	check(not two.yielded and two.kneeling().is_empty() and two.active_members().size() == 2, "strike them on their knees, and they fight")
	# Stern Word
	var hero := level.heroes[0]
	for member in two.members:
		member.global_position = hero.global_position + Vector3(1.5, 0, 0)
	hero.effects["frightened"] = 5.0
	check(Nerve.stern_word(hero) == "" and not hero.has_effect("frightened") and two.tested.has("word"), "Stern Word shakes off fear, and tries their nerve")
	level.free()


func _test_wants() -> void:
	section("what they want")
	var level := await _level(21, "den", Run.Approach.CASE)
	var pack := _put_pack(level, "goblin", ["hobgoblin", "hobgoblin"])
	var hero := level.heroes[0]
	var standing := float(Run.standing.get("goblin", 0.0))
	pack.want = "ground"
	pack.begin_parley(hero)
	var s := ParleySession.new(pack, hero, level._rng)
	var kinds := func() -> Array: return s.slots().map(func(d: Dictionary) -> String: return d.kind)
	check("read" in kinds.call() and not "grant" in kinds.call(), "first you have to work it out")
	for i in 60:
		if s.want_known:
			break
		s.patience = 9
		s.choose("read")
	check(s.want_known and s.mood_is_clear() and "grant" in kinds.call() and s.want_line() == Doings.WANTS.ground, "reading them tells you what, and their mood")
	s._insight = 0
	check(not "%" in s.label("passage"), "without Insight, only a feeling for the odds: %s" % s.label("passage"))
	s._insight = 2
	s.mood = "proud"
	check("%" in s.label("passage") and s.label("flatter").ends_with("fits"), "Insight puts a number on it, and an Adept sees what suits")
	var net := s.to_net()
	var far := RemoteParley.new()
	far.apply(net)
	check(far.slots().size() == 8 and far.can_choose("grant") and far.want_line() == s.want_line(), "a guest's screen has it all")
	s.choose("grant")
	check(s.over and pack.state == Pack.State.PACIFIED and pack.promise == "ground", "give your word, and they stand aside")
	level._taken(pack.members[0].global_position)
	check(pack.state == Pack.State.HOSTILE and pack.promise == "" and float(Run.standing.get("goblin", 0.0)) < standing + 8.0, "take something, and they come for you")
	# Food
	var hungry := _put_pack_again(level, "goblin", ["hobgoblin"])
	hungry.want = "food"
	hungry.begin_parley(hero)
	var t := ParleySession.new(hungry, hero, level._rng)
	check(not t.can_choose("grant"), "nothing to feed them with")
	Run.party[0].case.stow(Items.gear("Raw Meat"))
	check(t.can_choose("grant"), "meat will do")
	t.choose("grant")
	check(hungry.state == Pack.State.PACIFIED and Doings.food_in_hand().is_empty(), "fed, they let you by")
	# Revenge
	var foe := _put_pack_again(level, "rat", ["giant_rat"])
	var wronged := _put_pack_again(level, "goblin", ["hobgoblin"])
	for other in level.packs:
		if other != foe and other != wronged:
			other.state = Pack.State.GONE
			for member in other.members:
				member.retire()
	wronged.want = "revenge"
	wronged.begin_parley(hero)
	var r := ParleySession.new(wronged, hero, level._rng)
	r.choose("grant")
	check(wronged.promise == "revenge" and wronged.promised_on == foe, "a promise to deal with the rats")
	var before := float(Run.standing.goblin)
	foe.members[0].take_damage(99999.0)
	await ticks(2)
	check(wronged.promise == "" and is_equal_approx(float(Run.standing.goblin), before + Doings.KEPT_WORD), "kept, and remembered")
	level.free()


func _test_verdict() -> void:
	section("those who surrender")
	for kind: String in ["release", "rob", "question", ""]:
		var level := await _level(21, "den", Run.Approach.CASE)
		var pack := _put_pack(level, "bandit", ["bandit", "bandit"])
		var hero := level.player.fighter
		pack.turn_hostile(hero)
		pack.yield_up()
		await ticks(3)
		check(level.enemies_left() == 0, "on their knees, they're no threat")
		var standing := float(Run.standing.get("bandit", 0.0))
		var coins := Run.coins
		var window := ParleyWindow.new()
		level.parley_requested.connect(func(s: ParleySession) -> void: window.session = s)
		level.start_verdict(pack, hero)
		add_child(window)
		await ticks(3)
		check(not level.player.enabled and window._slots.size() == 3, "three choices")
		if kind == "":
			window.session.walk_away()
		else:
			window.session.choose(kind)
		await ticks(4)
		check(level.player.enabled, "and the controls back")
		check(pack.yielded == (kind == "") and pack.kneeling().is_empty() == (kind != ""), "%s: %s" % [kind, "they go" if kind else "they wait"])
		match kind:
			"release": check(float(Run.standing.bandit) == standing + Verdict.MERCY, "mercy is remembered")
			"rob": check(Run.coins > coins and float(Run.standing.bandit) < standing, "so is robbery")
		if is_instance_valid(window):
			window.queue_free()
		level.free()


## Read the Room and Stern Word are on the bar of anyone Trained in their skills, whatever their class.
func _not_reading(id: String) -> bool:
	return not id in ["read_room", "stern_word"]


func _test_flashback() -> void:
	section("Flashback")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	Run.start_party(HeroKits.fill_party(HeroKits.companions()[3]), 33, "fernhollow", true)
	main.enter_town()
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	Run.coins = 50
	var pack: Backpack = Run.party[0].case
	var find := func(starts: String) -> Array:
		return main._pause_menu.buttons.filter(func(b: Array) -> bool: return str(b[0]).begins_with(starts))
	main._outfitter()
	await ticks(1)
	check_fills(main._pause_menu, "the outfitter, with room to leave")
	var leave: Array = find.call("Ysolde Vane leaves room")
	check(leave.size() == 1, "a Scholar can leave room for a Flashback")
	leave[0][1].call()
	await ticks(2)
	check(Flashback.kept(pack) == 1 and find.call("Ysolde Vane leaves room").is_empty() and find.call("Ysolde Vane takes back").size() == 1, "once, while Trained")
	main.resume()
	main.pause()
	await ticks(1)
	check_fills(main._pause_menu, "paused, with a Flashback")
	var flash: Array = find.call("Flashback: Ysolde")
	check(flash.size() == 1, "the pause menu offers it")
	flash[0][1].call()
	await ticks(1)
	check_fills(main._pause_menu, "choosing a Flashback")
	var goods: Array = find.call("Raw Meat")
	goods[0][1].call()
	await ticks(2)
	check(Flashback.kept(pack) == 0 and pack.items().any(func(i: Dictionary) -> bool: return i.name == "Raw Meat") and Run.coins == 50 - Beasts.TREAT_PRICE, "the room becomes a treat, at full price")
	pack.stow(Flashback.room())
	Tension.fighting = true
	main._flashback(0, func() -> void: pass)
	await ticks(1)
	check(find.call("Raw Meat").is_empty(), "not in the middle of a fight")
	Tension.fighting = false
	Run.coins = 0
	main._flash_back_to(0, {"name": "Raw Meat", "item": Items.gear("Raw Meat"), "price": 2}, func() -> void: pass)
	await ticks(2)
	check(Flashback.kept(pack) == 1, "nor without the coin")
	var tight := Backpack.grid(1, 2)
	tight.stow(Flashback.room())
	check(not Flashback.pack_it(tight, Items.gear("Splint")).is_empty() and Flashback.kept(tight) == 1, "too big for the room: it's kept")
	check(Flashback.kept(Backpack.from_net(str_to_var(var_to_str(pack.to_net())))) == 1, "and it's saved with the pack")
	main.resume()
	main.queue_free()
	await ticks(2)


func _test_packs() -> void:
	section("the backpack grid")
	check(Backpack.cols_for(7) == 4 and Backpack.cols_for(16) == 8 and Backpack.cols_for(2) == 3, "half the STR score wide, at least 3")
	var tamsin: CharacterSheet = HeroKits.companions()[1]
	var case := Backpack.for_hero(HeroKits.fighter_data(tamsin))
	check(case.cols == Backpack.cols_for(tamsin.score("STR") + CharacterSheet.CARRY * tamsin.skill_tier("STR (Athletics)")) and case.rows == 5, "a Paladin's pack is %dx5" % case.cols)
	check(case.worn.get("body", {}).get("name") == "Splint" and case.worn.get("off", {}).get("name") == "Heater Shield"
		and case.worn.get("main", {}).get("name") == "Arming Sword" and case.worn.get("holster_1", {}).get("name") == "Javelin",
		"the kit is worn: armour, shield, sword, and the javelin holstered")
	check(case.items().size() == 1 and case.items()[0].name == "Oath Tabard", "what can't be worn is packed")
	var dressed := HeroKits.dressed({"data": HeroKits.fighter_data(tamsin), "case": case})
	check(is_equal_approx(dressed.armor, HeroKits.fighter_data(tamsin).armor), "all the armour counts")
	var shield: Dictionary = case.worn.off
	case.remove(shield)
	var bare := HeroKits.dressed({"data": HeroKits.fighter_data(tamsin), "case": case})
	check(bare.armor < dressed.armor and bare.shield.is_empty(), "without the shield, only the body armour")
	check(not case.wear(shield, "head").is_empty() and case.wear(shield, "off").is_empty(), "a shield goes on the arm, not the head")
	check(Items.cells(Items.gear("Spatha"), 1).has(Vector2i(2, 0)), "a sword turned lies flat")
	var grid := Backpack.grid(4, 5)
	var silk := Items.treasure(["silk", "Luxuries", "Good"])
	var gem := Items.treasure(["gem", "Stones", "High"])
	check(grid.place(silk, Vector2i(0, 0), 0) and not grid.place(gem, Vector2i(1, 2), 0) and grid.place(gem, Vector2i(2, 0), 0), "nothing overlaps")
	check(not grid.place(Items.gear("Quarterstaff"), Vector2i(3, 0), 1) and grid.place(Items.gear("Quarterstaff"), Vector2i(3, 0), 0), "a staff only fits standing up")
	grid.remove(silk)
	grid.place(silk, Vector2i(1, 2), 0)
	var used := grid.used()
	check(grid.organise() and grid.used() == used and is_same(grid.occupant(Vector2i(0, 0)).item, silk), "packing it tight puts the biggest first")
	var pack := Backpack.new()
	for i in Backpack.TORCH_ROOM:
		pack.stow({"kind": "torch"})
	check(pack.torches == Backpack.TORCH_ROOM and not pack.stow({"kind": "torch"}) and not pack.place({"kind": "torch"}, Vector2i.ZERO, 0),
		"torches only go in their tubes, and there are %d" % Backpack.TORCH_ROOM)

	section("carrying it out")
	var level := await _level(102, "cache", Run.Approach.CASE)
	_clear_out(level)
	var a := level.heroes[0]
	var b := level.heroes[1]
	b.global_position = a.global_position + Vector3(2, 0, 0)
	var room: int = Run.party[0].case.size() / 6  # bolts of silk: six squares each
	for i in room:
		level.stow(Items.treasure(["silk %d" % i, "Luxuries", "Low"]), a, a.global_position)
	check(Run.carried_by(0).size() == room, "the finder packs what they find (%d bolts of silk)" % room)
	level.stow(Items.treasure(["one more", "Luxuries", "Low"]), a, a.global_position)
	check(Run.carried_by(1).size() == 1, "when it won't fit, a friend takes it")
	level.stow(Items.treasure(["gem", "Stones", "Good"]), a, a.global_position)
	check(Run.carried_by(0).size() == room + 1, "a small thing still fits in a gap")
	for i in 3:
		level.stow(Items.treasure(["more", "Luxuries", "Low"]), a, a.global_position)
	check(level._piles.size() == 1 and Run.finds.size() == room * 2 + 1, "with nowhere for it, it stays on the floor")
	var pile := level._piles[0]
	pile.use(a)
	check(pile.pieces.size() == 1, "and can't be picked up into a full pack")

	section("the open pack")
	var screen := CaseScreen.create(level, 0)
	add_child(screen)
	await ticks(1)
	check(screen.ground.items().size() == 1 and not pile.enabled, "a pile beside you is laid out on the ground")
	await ticks(int(ItemCard.DELAY * 60.0) + 4)
	check(screen.card.showing() and screen.card.data.name == Items.name_of(screen.item_at("c:0:0")), "resting on a find brings up its card")
	screen.lift("c:0:0")
	check(screen.held.kind == "treasure" and Run.carried_by(0).size() == room, "picked up, it's in hand")
	screen.put("s:head")
	check(not screen.held.is_empty() and screen._note != "", "silk isn't worn")
	screen.drop()
	check(screen.ground.items().size() == 2 and screen.held.is_empty(), "dropped, it's on the ground")
	screen.lift("g:0:0")
	var picked: Dictionary = screen.held
	screen.put_back()
	check(screen.ground.holds(picked), "B puts it back where it was")
	screen.who = 1
	check(screen.reaches(1), "a friend two steps away can be reached into")
	screen.close()
	await ticks(1)
	var on_floor := 0
	for p in level._piles:
		on_floor += p.pieces.size() if p.enabled else 0
	check(on_floor == 2, "closed, what's on the ground is a pile at your feet (%d)" % on_floor)
	screen.free()

	b.state = Fighter.State.DEAD
	level._on_fighter_died(b)
	check(Run.carried_by(1).is_empty() and Run.party[1].case.torches == 0, "the dead spill their Treasure and spare light")
	Run.party[1].alive = false
	Run.party[1].lost = true
	Run.party[1].case.stow(Items.treasure(["x", "Stones", "Low"]))
	check(Run.lose_packs() == 1, "and what you leave with them is gone")
	Run.to_wagon()
	check(Run.carried_by(Run.WAGON).size() == Run.finds.size() and Run.party[0].case.treasure().is_empty(), "out at the entrance, it all goes on the wagon")
	level.free()
	Run.start("warrior", 5)


func _test_journey_rules() -> void:
	section("the river road")
	Run.start_party(HeroKits.companions(), 11, "barrow")
	var j := Journey.out_to("barrow", 11)
	Run.journey = j
	var dealt := j.deck.duplicate()
	check(j.deck.size() == 3 and j.deck.filter(func(id: String) -> bool: return JourneyCards.DATA[id].biome == "Road").size() == 1
		and j.deck.all(func(id: String) -> bool: return JourneyCards.DATA[id].biome in ["Grasslands", "Road"] and dealt.count(id) == 1),
		"three cards to the barrow, dealt: two of the Grasslands and a Road Card, none twice (%s)" % ", ".join(j.deck))
	var again := Journey.out_to("barrow", 11)
	check(again.deck == j.deck, "the same seed deals the same road")
	check(j.profile == 3 and j.low == 3, "four heroes and three crew: the Caravan's Profile is 3")
	check(j.supplies == 200 and j.armor == 5 and j.mobility == 5, "a standard wagon, 50 Camp Supplies a hero")
	check(Journey.tension_for(3) == 40.0 and Journey.face_for(40.0) == 3, "arriving at Profile 3 is Tension 40")
	j.draw()
	check(Run.party[0].exhaustion == 0.0 and j.now == Journey.Hour.DAY and j.time == Journey.Hour.TWILIGHT, "the first leg is free: drawn by day, done by twilight")
	j.draw()
	check(Run.party[0].exhaustion == 1.0 and j.time == Journey.Hour.NIGHT, "the second costs a point of Exhaustion")
	check(j.stuck() == 2.0, "the third would cost two more")
	j.profile = 4
	var night := j.camp()
	check(j.supplies == 200 - j.needed(Journey.SUPPLIES_EACH) and j.needed(Journey.SUPPLIES_EACH) == 65 and j.profile == 3, "camp: seven mouths eat 65 (Mott's Slow Metabolism eats 5), and the Profile drops by 1")
	check(night.has("found") and night.roll >= 1 and night.roll <= 4, "and the Profile Die decides if anyone finds you")
	j.rest()
	check(j.legs == 0, "after a rest the legs start again")
	j.profile = 3
	j.camp()
	check(j.profile == 3, "camping never takes it below the Caravan's Profile")
	var hrodna: Dictionary = Run.party[0].data
	check(Journey.bonus_text(hrodna, "INT (Medicine)").contains("+d4"), "a trained skill adds a d4: %s" % Journey.bonus_text(hrodna, "INT (Medicine)"))
	check(Journey.bonus_text(Characters.DATA.warrior, "INT (Knowledge)") == "+0", "a ready-made hero rolls the bare d20")
	var bare: Dictionary = Characters.DATA.warrior
	check(is_equal_approx(Journey.chance(bare, "INT (Knowledge)", 11), 0.5) and is_equal_approx(Journey.chance(bare, "INT (Knowledge)", 11, true), 0.75)
		and is_equal_approx(Journey.chance(bare, "INT (Knowledge)", 11, false, true), 0.25) and is_equal_approx(Journey.chance(bare, "INT (Knowledge)", 11, true, true), 0.5),
		"odds before a check: the bare d20 against 11 is even, three in four with advantage, one in four with disadvantage, both cancel")
	check(Journey.chance(hrodna, "INT (Medicine)", 12) > Journey.chance(bare, "INT (Medicine)", 12) and Journey.chance(hrodna, "INT (Medicine)", 60) == 0.0,
		"dice help, and out of reach is out of reach")
	check(Journey.percent(1.0) == "certain" and Journey.percent(0.0) == "no chance" and Journey.percent(0.999) == "99%" and Journey.percent(0.001) == "1%",
		"percents never round to 0 or 100 unless they are")
	check(Journey.range_text(bare, "INT (Knowledge)") == "most rolls 2 to 18", "graded checks show where most rolls land (%s)" % Journey.range_text(bare, "INT (Knowledge)"))
	var sources := Journey.dice_sources(hrodna, "INT (Medicine)")
	check(sources[0] == "d20" and sources.any(func(l: String) -> bool: return l.contains("Medicine, Trained")) and sources.any(func(l: String) -> bool: return l.contains("Intelligence")),
		"where the dice come from: the d20, the attribute, the training (%s)" % str(sources))
	check(Journey.range_detail(hrodna, "INT (Medicine)").contains("on average"), "and a graded check's panel says where rolls land")
	var long_entry := ["Work: INT (Medicine) (+d4, most rolls 3 to 21). Earn coin at a trade for the Term", func() -> void: pass, "the dice"]
	check(MenuScreen.short_label(long_entry) == "Work" and MenuScreen.detail_of(long_entry).contains("Earn coin") and MenuScreen.detail_of(long_entry).ends_with("the dice"),
		"a long button with detail stays short, its panel has both")
	var twin := ["Work: INT (Crafting) (+d6, most rolls 4 to 22). Earn coin at another trade", func() -> void: pass]
	check(MenuScreen.short_label(long_entry, [long_entry, twin]) == long_entry[0] and MenuScreen.short_label(long_entry, [long_entry]) == "Work",
		"but two buttons that would shorten alike keep their whole labels")
	for i in 30:
		var r := await j.hero_test(0, "INT (Medicine)", 12)
		if r[1] < 1 or r[1] > 30:
			check(false, "a test lands between 1 and 30 (%d)" % r[1])
	j.behind.assign(["waystone", "fellow_travellers", "rutted_road"])
	j.deck.clear()
	j.way_home(75.0)
	check(j.home and j.deck == (["rutted_road", "fellow_travellers", "waystone"] as Array[String]), "the way home is the same deck backwards")
	check(j.profile == 4, "and it starts loud if the barrow was")
	Run.journey = null


func _test_journey_road() -> void:
	section("walking the road")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.take_contract("barrow")
	main.begin_with(HeroKits.companions()[0], 9, false)
	await ticks(2)
	var screen: MenuScreen = main._ui.get_child(-1)
	check(screen.heading == "The wagon" and Run.journey != null, "the contract starts at the wagon")
	check(MenuScreen.is_heading(screen.buttons[1]) and screen.buttons[2][0].begins_with("Guide:"), "the posts, under a heading")
	screen.buttons[2][1].call()
	await ticks(2)
	screen = main._ui.get_child(-1)
	check(screen.heading == "Who is Guide?" and screen.buttons.size() == Run.party.size() + 1 and screen.buttons[0][0].contains("works at level"), "a post asks who takes it, and what each would bring")
	screen.buttons[0][1].call()
	await ticks(2)
	check(Run.journey.posts.get("guide") == 0 and main._ui.get_child(-1).heading == "The wagon", "a hero takes the Guide's post")
	Run.journey.deck.assign(["waystone", "fellow_travellers", "rutted_road"])
	main._ui.get_child(-1).buttons[0][1].call()
	await ticks(2)
	screen = main._ui.get_child(-1)
	check(screen.heading == "The River Road" and not screen.buttons.any(func(b: Array) -> bool: return String(b[0]).to_lower().contains("camp")),
		"then the road, and no camping before the first leg")
	screen.buttons[0][1].call()
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	var level: JourneyLevel = main._level
	check(level.card == "waystone" and level.banner() == Run.journey.shown_name("waystone") and main._pause_menu == null,
		"the first card is turned over and you're straight onto it, under its land's name until its event is known (%s)" % level.banner())
	check(level.outdoors() and level.threat == null and level.marks.has("read"), "the waystone is a place to walk up to")
	var far: Stitcher.Placed = level.camp_tile()  # past the road's end, the camp clearing, and past that nothing
	var gap := Stitcher.door(far, Stitcher.blueprint(far.path).names.find("DoorN"))
	var ray := PhysicsRayQueryParameters3D.create(gap * Vector3(0, 1.0, 1.5), gap * Vector3(0, 1.0, -2.0), 1)
	check(not level.get_world_3d().direct_space_state.intersect_ray(ray).is_empty(), "you can't walk off the end of the road")
	check(not Tension.ticking and not level.burns_light(), "no Tension and no lamp oil burned by day")
	main._read_stone(1)
	check(Run.journey.done.has("read"), "one try at the marks")
	main.resume()
	level.travel_on()
	await ticks(3)
	screen = main._ui.get_child(-1)
	check(screen.heading == "The River Road" and screen.buttons.any(func(b: Array) -> bool: return String(b[0]).to_lower().contains("camp")),
		"after the leg, camping is a choice")
	screen.buttons[1][1].call()
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	level = main._level
	check(level.card == "camp" and level.marks.has("camp"), "the camp has a fire")
	level.travel_on()
	await ticks(2)
	check(main._level == level, "you can't leave before you've camped")
	level.heroes[0].exhaustion = 3.0
	level.raid(false)
	check(level.raiders.members.size() == 4 and level.raiders.state == Pack.State.HOSTILE, "something finds the camp: four rats")
	for rat in level.raiders.members:
		rat.take_damage(9999.0, level.heroes[0])
	await ticks(3)
	check(Run.journey.done.has("raided"), "when they're dead the night goes on")
	main.resume()
	Run.journey.done.append("camped")
	main._after_the_night()
	check(level.heroes[0].exhaustion == 0.0 and Run.journey.legs == 0, "and the morning finds everyone rested")
	main.resume()
	level.travel_on()
	await ticks(3)
	Run.journey.deck.clear()
	main._next_leg()
	await ticks(2)
	check(Tension.value == 40.0 + 10.0 * (Run.journey.profile - 3), "at the barrow, Tension starts from the Profile (%d)" % Tension.value)
	var paid := [false]
	main._go_home(func() -> void: paid[0] = true)
	check(Run.journey.home and Run.journey.deck.size() == 1, "the way home: back over the road you walked")
	Run.journey.deck.clear()
	main._next_leg()
	check(paid[0] and Run.journey == null, "home, the steward pays")
	main.free()
	Run.start("warrior", 5)


func _test_selling() -> void:
	section("selling at the end")
	var level := await _level(102, "cache", Run.Approach.CASE)
	_clear_out(level)
	var chest: Chest
	for prop in level._props:
		if prop is Chest:
			chest = prop
	chest.use(level.heroes[0])
	check(Run.finds.size() == 1, "a chest holds a piece of Treasure")
	level.free()

	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.take_contract("barrow")
	main.begin_with(HeroKits.companions()[0], 9, false)
	for find: Array in [["seed", "Flora", "Good"], ["torc", "Heirlooms", "Low"], ["cup", "Heirlooms", "Low"], ["garnet", "Stones", "Good"]]:
		Run.take_find(find)
	check(Run.cut_owed() == 75, "the steward is owed half of 150")
	var coins := Run.coins
	main._paid()
	await ticks(2)
	check(Run.coins == coins + 100, "he pays")
	var screen: MenuScreen = main._ui.get_child(0)
	check(screen.heading == "The steward's cut" and screen.buttons.size() == 4, "then asks for his cut, and nothing is handed over yet")
	screen.buttons[1][1].call()   # the torc, the cup and the garnet: 100 at Base Price
	await ticks(2)
	main._ui.get_child(-1).buttons[2][1].call()
	await ticks(2)
	main._ui.get_child(-1).buttons[3][1].call()
	await ticks(2)
	screen = main._ui.get_child(-1)
	check(screen.buttons[0][0].begins_with("Hand them over"), "enough chosen: '%s'" % screen.buttons[0][0])
	screen.buttons[0][1].call()
	await ticks(2)
	screen = main._ui.get_child(-1)
	check(screen.heading == "Selling the Treasure" and screen.buttons.size() == 2, "then you choose who buys what's left")
	check(screen.buttons[0][0] == "Sell it all for 100", "the best offer first: the seed to the Granges at double ('%s')" % screen.buttons[0][0])
	screen.buttons[1][1].call()
	await ticks(2)
	screen = main._ui.get_child(-1)
	check(screen.heading.begins_with("Who buys") and screen.buttons.size() == 3, "pressing a piece asks who buys it, from everyone who'll take it")
	screen.buttons.filter(func(b: Array) -> bool: return str(b[0]).contains("25"))[0][1].call()
	await ticks(2)
	screen = main._ui.get_child(-1)
	check(screen.buttons[0][0] == "Sell it all for 25" and screen.focus == 1, "the Saltway Company pays half, and the list keeps its place")
	screen.buttons[1][1].call()
	await ticks(2)
	main._ui.get_child(-1).buttons.filter(func(b: Array) -> bool: return str(b[0]).contains("50"))[0][1].call()
	await ticks(2)
	screen = main._ui.get_child(-1)
	check(screen.buttons[0][0] == "Sell it all for 50", "the market pays Base Price")
	screen.buttons[0][1].call()
	await ticks(2)
	check(Run.finds.is_empty() and Run.coins == coins + 100 + 50, "sold to the market (%d)" % (Run.coins - coins - 100))
	main.free()
	Run.start("warrior", 5)


# --- The town ---

func _test_town_rules() -> void:
	section("the town, on paper")
	var sheets := HeroKits.companions()
	Run.start_party(sheets, 5, "barrow", true)
	var purse := 0
	for sheet in sheets:
		purse += sheet.wealth()
	check(Run.coins == purse and Run.from_town and Run.job == "", "you start in town with what the kits left of everyone's gold (%d)" % purse)
	check(Run.light == Run.Light.DARK and Run.spare(Run.Light.TORCH) == 0 and not Run.party.any(func(m: Dictionary) -> bool: return m.case.lantern),
		"and no light at all: that's bought")
	var case: Backpack = Run.party[0].case
	check(not case.stow({"kind": "oil"}), "oil goes in nothing without a lantern")
	check(case.stow({"kind": "lantern"}) and case.stow({"kind": "oil"}) and not case.stow({"kind": "lantern"}), "one lantern a pack, and then it takes oil")
	check(Run.has_light(Run.Light.LANTERN), "a lantern and oil are a light")
	Run.light_up()
	check(Run.light == Run.Light.LANTERN and Run.light_left[Run.Light.LANTERN] > 0.0, "lit, out of the dark")

	check(Run.terms_dc() == 12, "a d4 job haggles against DC 12")
	check(Run.terms_won(7, 12) == -1 and Run.terms_won(11, 12) == 0 and Run.terms_won(12, 12) == 1 and Run.terms_won(16, 12) == 1 and Run.terms_won(17, 12) == 2,
		"a term on a success, another every 5 over, and failing by 5 ends it")
	var coins := Run.coins
	Run.take_job(["supplies", "advance"] as Array[String])
	check(Run.job == "taken" and Run.coins == coins + 50 and Run.pay_owed() == 50, "the Advance is half the pay, now")
	check(Run.fail_job() == 50 and Run.coins == coins and Run.job == "failed", "and goes back if you fail")

	var seeds := Items.treasure(["a seed pouch", "Flora", "Good"])
	var coin := Items.treasure(["a ring of old coins", "Coins", "Good"])
	var relic := Items.treasure(["a saint's finger", "Vestiges", "Good"])
	Run.terms.assign(["supplies"])
	check(not Run.CLIENT in Run.offers(coin), "no First Refusal, no steward at the counter")
	Run.terms.assign(["first_refusal", "salvage"])
	check(Run.CLIENT in Run.offers(coin) and Run.price(Run.CLIENT, coin) == Treasure.PRICES["Good"][2], "First Refusal: the Favoured Price for Coins too")
	check(Run.price(Run.CLIENT, relic) == -1 and not Run.CLIENT in Run.offers(relic), "but not for a type the Granges reject")
	check(Run.best_offer(seeds)[1] == Treasure.PRICES["Good"][2], "the best offer counts the client")
	Run.wagon.append(seeds)
	check(Run.cut_owed() == 0, "with Salvage he takes no cut")
	Run.terms.assign(["supplies"])
	check(Run.cut_owed() > 0, "without it he does")
	Run.wagon.clear()

	Run.party[1].alive = false
	Run.party[1].deaths = 1
	Run.coins = 200
	check(Run.raise_cost(0) == -1 and Run.raise_cost(1) == 50, "the living aren't raised; the first death costs 50")
	check(Run.raise_dead(1) and Run.party[1].alive and Run.coins == 150 and is_equal_approx(Run.party[1].exhaustion, 1.0), "raised, with a point of Exhaustion for each death")
	Run.rest()
	check(is_equal_approx(Run.party[1].exhaustion, 0.0), "which rests away like any other")
	Run.party[1].alive = false
	Run.party[1].deaths = 3
	check(Run.raise_cost(1) == 150, "each death adds 50")
	Run.coins = 100
	check(not Run.raise_dead(1) and not Run.party[1].alive, "and you need the coin")
	Run.party[1].deaths = Run.RAISE_LIMIT
	check(Run.raise_cost(1) == -1, "at ten they stay dead")
	Run.party[1].deaths = 1
	Run.party[1].lost = true
	check(Run.raise_cost(1) == -1, "and the lost have no body to raise")
	Run.party[1].alive = true
	Run.party[1].lost = false
	Run.party[1].deaths = 0

	check(Run.day() == 1 and Run.hour() == Journey.Hour.DAY and Calendar.date(1) == "Estrao 1st" and Calendar.date(22) == "Estrao 22nd"
		and Calendar.date(13) == "Estrao 13th" and Calendar.date(31) == "Azrey 1st", "day 1 is the first of Estrao")
	Run.dungeon_time(Run.WATCH_SECONDS / Run.DUNGEON_PACE - 1.0)
	check(Run.watch == 0, "eighty real minutes in the dark")
	Run.dungeon_time(2.0)
	check(Run.watch == 1 and Run.hour() == Journey.Hour.TWILIGHT, "are eight hours on the clock")
	Run.watch = 0
	Run.take_job(["supplies"] as Array[String])
	check(Run.deadline == 8 and Run.days_left() == 8 and not Run.late(), "the barrow gives you eight days")
	check(Run.deadline_days(["time"]) == 16, "the Time term doubles it")
	Run.watch = 8 * Run.WATCHES_A_DAY - 1
	check(Run.day() == 8 and not Run.late(), "the last day still counts")
	Run.pass_watch()
	check(Run.day() == 9 and Run.late(), "then it's too late")
	Run.watch = 0
	Run.deadline = 0
	Run.job = ""

	Run.extra_supplies = 50
	Run.extra_crew = 2
	var j := Journey.out_to("barrow", 5)
	check(j.supplies == 50 + Journey.SUPPLIES_PER_HERO * Run.party.size() and j.crew == 5, "bought supplies and hired hands go on the wagon")
	Run.terms.clear()
	check(Journey.out_to("barrow", 5).supplies == 50, "and the steward's supplies only with the term")
	check(Rumours.knows("barrow", [0], "name") and not Rumours.knows("barrow", [1, 2], "name") and Rumours.unheard("barrow", [0, 3]).size() == 4,
		"the first rumour is the king's name")
	Run.start_party(sheets, 5, "barrow")
	check(not Run.from_town and Run.job == "taken" and Run.terms == (["supplies"] as Array[String]) and Run.light == Run.Light.LANTERN, "skipping the town, you're outfitted and on the opening term")
	Run.start("warrior", 5)
	Tension.reset()


## Room in every town: no two prompts crowding each other, none inside a wall, every one walkable from the wagon.
const MARK_GAP := 2.5


func _test_town_spacing() -> void:
	section("roomy towns")
	var was: Array[String] = Run.buyers.duplicate()
	var was_contract := Run.contract
	Run.contract = "barrow"
	Run.buyers.assign(["hearthroot_granges", "saltway_company", "quarrymasters", "red_vigil", "vendetta", "scarlet_salon",
		"counting_house", "honest_scriveners"])
	for town: String in TownLevel.TILE:
		var level := TownLevel.open_town(town)
		add_child(level)
		var waited := 0
		while not level.ready_to_play and waited < 1800:
			await get_tree().physics_frame
			waited += 1
		var up := level.ready_to_play
		check(up, "%s is up" % town)
		if not up:
			level.queue_free()
			continue
		var crowded: Array[String] = []
		var ids: Array = level.marks.keys()
		for i in ids.size():
			for j in range(i + 1, ids.size()):
				var a: Vector3 = level.marks[ids[i]].global_position
				var b: Vector3 = level.marks[ids[j]].global_position
				if Vector2(a.x - b.x, a.z - b.z).length() < MARK_GAP:
					crowded.append("%s/%s" % [ids[i], ids[j]])
		check(crowded.is_empty(), "%s: no two prompts closer than %.1f m %s" % [town, MARK_GAP, crowded])
		var map := level.get_world_3d().navigation_map
		var start: Vector3 = NavigationServer3D.map_get_closest_point(map, level.marks["leave"].global_position)
		var cut_off: Array[String] = []
		for id: String in ids:
			var at: Vector3 = level.marks[id].global_position
			var near := NavigationServer3D.map_get_closest_point(map, at)
			var path := NavigationServer3D.map_get_path(map, start, near, true)
			if Vector2(near.x - at.x, near.z - at.z).length() > 1.0 or path.is_empty() or path[-1].distance_to(near) > 0.5:
				cut_off.append(id)
		check(cut_off.is_empty(), "%s: every prompt in the open and walkable from the wagon %s" % [town, cut_off])
		check(level.marks.size() >= 12, "%s: %d places to go" % [town, level.marks.size()])
		level.queue_free()
		await ticks(2)
	# The Estate: buildings along the bottom row, doors to the gate, and still room before the hedge.
	var was_estate := Run.estate
	Run.estate = Estate.found("Thornwick", 30, 0, 0)
	Run.estate_land()
	Run.estate.land.features.clear()
	for b: Array in [["herb_garden", [0, 3]], ["stables", [1, 3]], ["vault", [3, 3]], ["training_yard", [2, 2]], ["granary", [0, 1]]]:
		Run.estate.buildings.append({"id": b[0], "upgrades": 0, "at": b[1], "turn": 0, "ready": 0})
	var home := EstateLevel.open_estate()
	add_child(home)
	var waited_home := 0
	while not home.ready_to_play and waited_home < 1800:
		await get_tree().physics_frame
		waited_home += 1
	check(home.ready_to_play, "the Estate is up")
	if home.ready_to_play:
		var close: Array[String] = []
		var keys: Array = home.marks.keys()
		for i in keys.size():
			for j in range(i + 1, keys.size()):
				var a: Vector3 = home.marks[keys[i]].global_position
				var b: Vector3 = home.marks[keys[j]].global_position
				if Vector2(a.x - b.x, a.z - b.z).length() < MARK_GAP:
					close.append("%s/%s" % [keys[i], keys[j]])
		check(close.is_empty(), "the Estate: no two prompts closer than %.1f m %s" % [MARK_GAP, close])
		var edge_z: float = (home.tiles[0].node.global_transform * Vector3(0, 0, EstateLevel.LAND_SOUTH)).z
		var hedged: Array[String] = []
		for id: String in ["estate_herbs", "wainwright", "wagons", "estate_vault"]:
			if not home.marks.has(id) or edge_z - home.marks[id].global_position.z < 3.0:
				hedged.append(id)
		check(hedged.is_empty(), "the bottom row's doors have a dooryard: 3 m or more to the hedge %s" % [hedged])
		var hmap := home.get_world_3d().navigation_map
		var gate: Vector3 = NavigationServer3D.map_get_closest_point(hmap, home.marks["estate_leave"].global_position)
		var walled_in: Array[String] = []
		for id: String in keys:
			var at: Vector3 = home.marks[id].global_position
			var near := NavigationServer3D.map_get_closest_point(hmap, at)
			var path := NavigationServer3D.map_get_path(hmap, gate, near, true)
			if Vector2(near.x - at.x, near.z - at.z).length() > 1.0 or path.is_empty() or path[-1].distance_to(near) > 0.5:
				walled_in.append(id)
		check(walled_in.is_empty(), "the Estate: every prompt walkable from the gate %s" % [walled_in])
	home.queue_free()
	await ticks(2)
	Run.estate = was_estate
	Run.buyers.assign(was)
	Run.contract = was_contract


func _test_town_walk() -> void:
	section("Harrow's Ford")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.take_contract("barrow")
	main.begin_with(HeroKits.companions()[0], 9)
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	var level: TownLevel = main._level
	check(level.town == "Harrow's Ford" and level.packs.is_empty(), "the contract starts in town")
	for what: String in ["steward", "outfitter", "healer", "market", "tavern", "hall:hearthroot_granges", "hall:saltway_company", "leave"]:
		check(level.marks.has(what), "somewhere to go: %s" % what)
	check(not level.burns_light() and not Tension.ticking, "daylight, and no Tension")
	level.travel_on()
	await ticks(2)
	check(main._pause_menu != null and main._pause_menu.heading == "The road out" and Run.journey == null, "nobody's paying you to go yet")
	main.resume()
	main._steward()
	await ticks(1)
	check(main._pause_menu.heading == "Steward Venn", "the steward makes his offer")
	main.resume()
	main._haggle(1)
	await ticks(2)
	check(main._haggled and main._haggle_note != "", "one try at haggling")
	main.resume()
	main._offer.assign(["supplies", "advance"])
	var coins: int = Run.coins
	main._take_job()
	await ticks(1)
	check(Run.job == "taken" and Run.coins == coins + 50, "the job is taken, with the Advance paid")
	main.resume()
	main._buy("oil")
	await ticks(2)
	check(Run.coins == coins + 50 and main._pause_menu.heading == "The outfitter", "no oil without a lantern")
	main.resume()
	main._buy("lantern")
	await ticks(2)
	main.resume()
	main._buy("oil")
	await ticks(2)
	main.resume()
	main._buy("torches")
	await ticks(2)
	main.resume()
	check(Run.coins == coins + 20 and Run.light == Run.Light.LANTERN and Run.spare(Run.Light.TORCH) == 5, "a lantern, oil and five torches for 30")
	main._buy("supplies")
	await ticks(2)
	main.resume()
	Run.coins += 5
	main._tavern()
	await ticks(1)
	main._pause_menu.buttons[0][1].call()
	await ticks(2)
	check(Run.rumours.size() == 1, "a round buys a rumour")
	main.resume()
	main._set_out()
	await ticks(3)
	var screen: MenuScreen = main._ui.get_child(-1)
	check(screen.heading == "The wagon" and Run.journey.supplies == 50 + Journey.SUPPLIES_PER_HERO * Run.party.size(), "then out to the wagon, loaded")

	# Home, with the barrow banished and a find on the wagon.
	Run.journey = null
	Run.job = "banished"
	Run.wagon.append(Items.treasure(["a seed pouch", "Flora", "Good"]))
	Run.party[2].alive = false
	Run.party[2].deaths = 1
	main.enter_town()
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	check(not main._level.heroes[2].visible, "the dead aren't walking about")
	Run.job = "unfinished"
	coins = Run.coins
	main._steward()
	await ticks(1)
	check(Run.job == "taken" and Run.coins == coins, "home early with the barrow awake: the job's still yours, and he wants nothing back yet")
	main.resume()
	Run.job = "banished"
	main._trade("hearthroot_granges")
	await ticks(1)
	check(main._pause_menu.lines[0].begins_with("Report") and Run.finds.size() == 1, "nothing sells before you report")
	main.resume()
	coins = Run.coins
	main._steward()
	await ticks(1)
	check(Run.coins == coins + 50 and main._pause_menu.heading == "The steward's cut", "the rest of the pay, then the cut")
	main._pause_menu.buttons[0][1].call()  # choose the seed pouch
	await ticks(2)
	main._pause_menu.buttons[0][1].call()  # hand it over
	await ticks(2)
	check(Run.job == "done" and Run.finds.is_empty(), "he takes his share")
	main.resume()
	Run.job = "banished"
	Run.watch = (Run.deadline + 1) * Run.WATCHES_A_DAY
	coins = Run.coins
	main._steward()
	await ticks(1)
	check(Run.job == "failed" and Run.coins == coins - 50, "banished too late: no pay, and the Advance goes back")
	check(Run.influence() == -Towns.FAILED_JOB, "and the town thinks less of you")
	main.resume()
	coins = Run.coins
	main._raise(2)
	await ticks(2)
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	check(Run.party[2].alive and Run.coins == coins - Towns.price(50, -Towns.FAILED_JOB) and main._level.heroes[2].visible, "the healer raises the dead, for 50 and a bit more from strangers who were let down")
	main._leave_town()
	await ticks(1)
	check(main._pause_menu.heading == "Leave Harrow's Ford?", "done, the road out ends the run")
	main.resume()
	main._leave_for_good()
	await ticks(2)
	check((main._ui.get_child(-1) as MenuScreen).heading == "The road goes on", "and that's the end of it")
	main.free()
	Run.start("warrior", 5)
	Tension.reset()


# --- Fernhollow ---

func _test_forest_rules() -> void:
	section("the Wolfswood, on paper")
	Run.start_party(HeroKits.companions(), 12, "fernhollow")
	check(Run.map.nodes.size() == 2 and Run.map.nodes[1].kind == "cellar" and Run.map.nodes[1].name == "Fernhollow", "the chart has the wagon and Fernhollow")
	var j := Journey.out_to("fernhollow", 12)
	var roads := j.deck.filter(func(id: String) -> bool: return JourneyCards.DATA[id].biome == "Road").size()
	check(j.deck.size() == 4 and roads == 1 and j.deck.all(func(id: String) -> bool: return JourneyCards.DATA[id].biome in ["Forest", "Road"]),
		"four cards to Fernhollow, dealt: the woods', and a Road Card (%s)" % ", ".join(j.deck))
	for id: String in JourneyCards.DATA:
		check(ResourceLoader.exists(JourneyLevel.TILES + JourneyCards.tile_for(id, "field") + ".tscn")
			and ResourceLoader.exists(JourneyLevel.TILES + JourneyCards.tile_for(id, "forest") + ".tscn"), "%s has a place to walk" % id)
	check(ResourceLoader.exists(JourneyLevel.TILES + JourneyCards.camp_tile("fernhollow") + ".tscn"), "and so does a camp in the woods")
	check(j.eats() == Journey.SUPPLIES_EACH, "everyone eats 10 a camp")
	j.posts.quartermaster = 0
	check(j.eats() == Journey.QUARTERMASTER_EATS, "5 with a Quartermaster")
	j.supplies = 100
	j.camp()
	check(j.supplies == 100 - j.mouths() * 5, "and the camp eats that much")
	j.now = Journey.Hour.DAY
	check(j.wolves() == 3, "three wolves by day")
	j.now = Journey.Hour.NIGHT
	check(j.wolves() == 5, "five at night")

	j = Journey.out_to("fernhollow", 12)
	var offer := j.offer_side_path()
	check(offer.size() == 2 and offer.all(func(id: String) -> bool: return JourneyCards.DATA[id].biome == "Forest" and not id in j.deck),
		"a side path offers two of the woods' cards that aren't on the road")
	var skipped: String = j.deck[0]
	var hidden := j.take_side_path(offer[0])
	check(j.deck.size() == 5 and j.deck[0] == offer[0] and j.deck[1] == hidden and hidden != offer[0], "the one chosen, then one face down: two legs for one")
	check(JourneyCards.DATA[hidden].biome == "Forest" and j.known == 1, "the face-down card is from the woods, and unknown")
	check(not skipped in j.deck.slice(2), "the card set aside is gone")
	var watch := Run.watch
	var drawn := j.draw()
	j.lose_way()
	check(j.behind.is_empty() and drawn in j.deck and j.known == 0, "Lost: the card goes back into the deck")
	check(Run.watch == watch + 1, "and the leg was spent")

	j.settled.append("wolf_pack")
	check(j.passed_free("wolf_pack"), "wolves killed or fed leave you be")
	j.cleared.append("deadfall")
	check(not j.passed_free("deadfall"), "a cleared Hazard still stands in the way out")
	j.home = true
	check(j.passed_free("deadfall"), "but not on the way home")
	j.profile = 4
	j.low = 3
	var night := j.camp(true)
	check(j.profile == 1 and not night.found, "the Grove drops the Profile by 3, past the floor, and nothing finds you")

	Run.terms.assign(["first_refusal"])
	var stones := Items.treasure(["A geode", "Stones", "Good"])
	check(Factions.price("saltway_company", stones) < 0 and Run.price(Run.CLIENT, stones) == int(Treasure.PRICES["Good"][2]), "the town itself takes anything at the Favoured Price")
	check(Rumours.knows("fernhollow", [0], "name") and Rumours.knows("fernhollow", [2], "door"), "the tavern can tell you Wenna's name and where the door is")
	check(TownLevel.TILE.has("Thornwick") and ResourceLoader.exists(TownLevel.TOWN_TILES + "thornwick.tscn"), "Thornwick has a square to walk")
	Run.start("warrior", 5)


## A card put on top of the deck, drawn, and walked into.
func _test_wilds() -> void:
	section("a card's country, stitched")
	var place := JourneyLevel.TILES + "deadfall.tscn"
	var sizes: Array[int] = []
	var sides := 0
	var joined := true
	var apart := true
	var same := true
	var mirrored := true
	for seed_value in 12:
		var ground := Wilds.plan(seed_value * 7919, place, "forest")
		var tiles: Array[Stitcher.Placed] = []
		tiles.assign(ground.tiles)
		var chain: int = ground.chain
		sizes.append(chain)
		sides += tiles.size() - chain
		joined = joined and tiles[ground.event].path == place
		for i in range(1, chain):
			var a := Stitcher.door(tiles[i - 1], tiles[i - 1].exit).origin
			var b := Stitcher.door(tiles[i], tiles[i].entry).origin
			joined = joined and a.distance_to(b) < 0.05
		for i in tiles.size():
			for k in range(i + 1, tiles.size()):
				apart = apart and not tiles[i].box.grow(-0.3).intersects(tiles[k].box.grow(-0.3))
		var again := Wilds.plan(seed_value * 7919, place, "forest")
		for i in tiles.size():
			same = same and again.tiles[i].path == tiles[i].path and again.tiles[i].at.is_equal_approx(tiles[i].at)
		var back := Wilds.plan(seed_value * 7919, place, "forest", true)
		mirrored = mirrored and back.chain == chain and back.event == chain - 1 - int(ground.event)
		for i in chain:
			var there: Stitcher.Placed = back.tiles[chain - 1 - i]
			mirrored = mirrored and there.path == tiles[i].path and there.entry == tiles[i].exit and there.at.is_equal_approx(tiles[i].at)
	check(sizes.min() >= Wilds.LENGTH.x and sizes.max() <= Wilds.LENGTH.y and sizes.min() < sizes.max(), "5 to 10 pieces of road, not always the same (%s)" % str(sizes))
	check(joined, "each piece joins the last, with the card's place on the road")
	check(apart, "and none of them overlap")
	check(sides >= 12, "side ground off the road (%d pieces over 12 cards)" % sides)
	check(same, "the same seed lays the same country")
	check(mirrored, "and the way home is the same road from the far end")
	var way := Wilds.way(Wilds.plan(5, place, "field").tiles, Wilds.plan(5, place, "field").chain)
	check(way.size() > 6, "the wagon has a way along it")
	check(Wilds.look("deadfall") == "forest" and Wilds.look("waystone") == "field", "Forest cards are woods, the rest open fields")
	for look: String in ["forest", "field"]:
		for piece: String in Wilds.ROAD_PIECES + Wilds.SIDE_PIECES:
			var path := Wilds.FOLDER + "%s_%s.tscn" % [look, piece]
			if not ResourceLoader.exists(path):
				check(false, "%s is built" % path)


func _test_wilds_road() -> void:
	section("the wagon rolls on")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.take_contract("fernhollow")
	main.begin_with(HeroKits.companions()[0], 21, false)
	await ticks(2)
	var j := Run.journey
	j.supplies = 100
	j.now = Journey.Hour.DAY
	var level := await _road_card(main, "deadfall")
	check(level.stitched() and level.info.chain >= 5 and level.event_tile().path.ends_with("deadfall.tscn"), "the Deadfall is somewhere along a stretch of woods")
	check(level.marks.has("deadfall") and level.blocked(), "and the trees are down across the road")
	var first: String = level.tiles[0].path
	var last: String = level.tiles[level.info.chain - 1].path
	var wagon := level.wagon
	var start := wagon.along
	var from := wagon.global_position
	await ticks(60)
	check(wagon.along > start and wagon.global_position.distance_to(from) > 0.5, "with the party by it, the wagon rolls (%.1f m)" % wagon.global_position.distance_to(from))
	var road_on: RoadMark = level._on
	check(road_on != null and road_on.global_position.distance_to(level.exit_point()) < 4.0, "there's a way on at the far end")
	road_on.on_use.call(level.heroes[0])
	await ticks(2)
	var chart0: MenuScreen = main._pause_menu
	check(chart0 is RoadChart and String(chart0.buttons[0][0]).begins_with("Take the road on") and chart0.lines.any(func(l: String) -> bool: return l.begins_with("Not yet: ")),
		"holding the way on opens the road chart, which says what's in the way (%s %s)" % [chart0.buttons[0][0] if chart0 else "none", chart0.lines if chart0 else []])
	chart0.buttons[1 if MenuScreen.is_heading(chart0.buttons[0]) else 0][1].call()
	await ticks(2)
	check(main._level == level and not get_tree().paused and j.is_uncovered("deadfall"), "rushing on is refused with the trees down, and you know why now")
	level._event_met = false
	for hero in level.heroes:
		hero.global_position = level.marks.deadfall.global_position + Vector3(1.5, 0.1, 0)
	await ticks(40)
	check(main._pause_menu != null and main._pause_menu.heading != "The River Road", "walking up to the trees, their choice opens with no hold (%s)" % (main._pause_menu.heading if main._pause_menu else "none"))
	main.resume()
	await ticks(40)
	check(main._pause_menu == null, "once: after that it waits to be held")
	for hero in level.heroes:
		hero.global_position = level._ground(level.tiles[0].box.get_center() * Vector3(1, 0, 1) + Vector3(0, 0, 0))
	wagon.set_along(wagon.hold_at - 0.5)
	for hero in level.heroes:
		hero.global_position = wagon.global_position + Vector3(2.5, 0.1, 0)
	await ticks(90)
	check(absf(wagon.along - wagon.hold_at) < 0.05, "and stops where the trees are down")
	var far := wagon.global_position
	for hero in level.heroes:
		hero.global_position = far + Vector3(40, 0, 40)
	j.done.append("crossed")
	var held := wagon.along
	await ticks(30)
	check(wagon.along == held, "nobody near it: it waits")
	var ended := [false]
	j.time = Journey.Hour.DAY  # by day: no finding the way first
	level.road_end.connect(func() -> void: ended[0] = true)
	wagon.set_along(wagon.length() - CaravanWagon.END_SHORT - 0.5)
	for hero in level.heroes:
		hero.global_position = wagon.global_position + Vector3(2.0, 0.1, 0)
	for i in 120:
		await get_tree().physics_frame
		if ended[0]:
			break
	check(ended[0], "at the far end, with everyone by it, the leg is done")
	await ticks(3)
	var chart: MenuScreen = main._pause_menu
	check(chart is RoadChart and get_tree().paused and chart.buttons[0][0] == "Take the road on" and chart.buttons[1][0] == "Make camp here",
		"and the chart asks: camp here, or take the road on")
	chart.buttons[1][1].call()
	await ticks(3)
	check(j.notes.get("deadfall", "") == "crossed" and j.log[-1].contains("Deadfall, crossed"), "the trip's log has the Deadfall crossed (%s)" % [j.log])
	var camp_spot: Vector3 = level.camp_tile().node.spot("Wagon").origin
	check(main._level == level and level.card == "camp" and level.marks.has("camp") and j.camp_here and main._pause_menu != null,
		"camping here: the same place, with a fire laid in the clearing past the road, and the camp's choices at once")
	check(level.heroes.all(func(h: Fighter) -> bool: return h.global_position.distance_to(level.marks.camp.global_position) < 4.0), "everyone round the fire")
	main.resume()
	check(level.wagon.global_position.distance_to(camp_spot) < 0.5 and not level.blocked(), "and the wagon pulled in beside it")
	check(j.log[-1].ends_with("Camped."), "the log says so")
	j.done.append("camped")
	level.travel_on()
	await ticks(3)
	check(main._ui.get_child(-1) is RoadChart and Run.journey.camp_here == true, "in the morning, the chart again")
	j.home = true
	level = await _road_card(main, "deadfall")
	check(level.tiles[0].path == last and level.tiles[level.info.chain - 1].path == first, "on the way home, the same country from the other end")
	main.queue_free()
	await ticks(2)


## A card goes by its land's name until its event shows, or someone finds it out.
func _test_hidden_cards() -> void:
	section("the road: cards hidden until met")
	var j := Journey.new()
	j.deck.assign(["bandit_ambush", "deadfall", "waystone"])
	check(j.shown_name("bandit_ambush") == "The open road" and j.shown_name("deadfall") == "A forest path" and not j.is_uncovered("waystone"),
		"unmet, a card is only its land")
	check(JourneyCards.DATA.keys().all(func(id: String) -> bool: return JourneyCards.COVER.has(String(JourneyCards.DATA[id].biome))), "every card's land has a cover name")
	j.known = 1
	check(j.is_uncovered("bandit_ambush") and not j.is_uncovered("deadfall"), "a card known ahead is known")
	j.known = 0
	j.augury = "deadfall"
	j.augury_named = true
	check(j.is_uncovered("deadfall"), "and one the moon named")
	check(j.uncover("waystone") and not j.uncover("waystone") and j.shown_name("waystone") == "Waystone", "met once, it keeps its name")
	check(Journey.new().is_uncovered("camp"), "camp is always camp")


func _test_road_chart() -> void:
	section("the road chart")
	var j := Journey.new()
	j.start = "Thornwick"
	j.goal = "Fernhollow"
	j.behind.assign(["crossroads_shrine", "deadfall"])
	j.deck.assign(["woodcutters_camp", "wolf_pack"])
	j.known = 1
	j.notes = {"crossroads_shrine": "passed", "deadfall": "crossed"}
	j.uncover("deadfall")
	var steps := RoadChart.steps(j, false)
	check(steps[0].label == JourneyCards.cover("crossroads_shrine") and steps[0].suit == "" and steps[1].label == "Deadfall",
		"a card whose event never showed keeps its land's name; one met shows its own")
	check(steps.map(func(s: Dictionary) -> String: return s.state) == ["walked", "walked", "known", "unknown"], "walked, known and face down")
	check(steps[1].note == "crossed" and steps[2].label == "Woodcutters' Camp" and steps[3].label == "?", "with what became of each, and names only when known")
	check(RoadChart.steps(j, true)[1].state == "here", "the card underway is marked")
	j.known = 0
	j.land_read = "woodcutters_camp"
	j.land_read_on = Run.day()
	check(RoadChart.steps(j, false)[2].label == "a Wayfarer", "reading the land shows the next card's kind")
	j.home = true
	check(RoadChart.steps(j, false).all(func(s: Dictionary) -> bool: return s.state != "unknown"), "on the way home, every card is known")
	check(RoadChart.wagon_at(j, null) == 2.0, "between cards, the wagon is past the cards walked")

	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.take_contract("fernhollow")
	main.begin_with(HeroKits.companions()[0], 21, false)
	await ticks(2)
	j = Run.journey
	check(j.start == "Thornwick" and j.goal == "Fernhollow", "the road runs from Thornwick to Fernhollow")
	main._next_leg()
	await ticks(2)
	var screen: MenuScreen = main._ui.get_child(-1)
	check(screen is RoadChart and screen.buttons[0][0] == "Take the road", "between cards, the chart, with the choices beside it")
	j.now = Journey.Hour.DAY
	var level := await _road_card(main, "wolf_pack")
	main.pause()
	await ticks(1)
	var labels: Array = main._pause_menu.buttons.map(func(e: Array) -> String: return e[0])
	check("The road chart" in labels, "the pause menu has the road chart")
	main._pause_menu.buttons[labels.find("The road chart")][1].call()
	await ticks(1)
	check(main._pause_menu is RoadChart and main._pause_menu.level == level, "which shows the wagon on the card underway")
	main.resume()
	check(RoadChart.wagon_at(j, level) > float(j.behind.size()) - 1.0 and RoadChart.wagon_at(j, level) < float(j.behind.size()), "partway through it")

	# Beasts at the wagon.
	var ids: Array[String] = ["wolf", "wolf"]
	level.set_on(ids, false)
	var wolf: Fighter = level.threat.members[0]
	for hero in level.heroes:
		hero.global_position = level.wagon.global_position + Vector3(30, 0.1, 30)
	wolf.global_position = level.wagon.global_position + Vector3(3, 0.1, 0)
	check(level.wagon_prey(wolf) != Vector3.INF, "an unguarded wagon nearer than any hero: the wolf goes for it")
	level.heroes[0].global_position = level.wagon.global_position + Vector3(1.5, 0.1, 0)
	check(level.wagon_prey(wolf) == Vector3.INF, "a hero beside it keeps it off")
	var crew := j.crew
	var mobility := j.mobility
	j.supplies = 200
	for blow in j.armor * Journey.HOLD_EACH:
		level.worry_wagon(wolf)
	check(j.limping and j.crew == crew - 1 and j.mobility == mobility - 1 and j.supplies < 200, "Hold gone: torn up, a crewman and a horse lost, sacks torn")
	j.rest()
	check(not j.limping and j.wagon_hold() == j.armor * Journey.HOLD_EACH, "a night's camp mends it")

	# On from the end of a card: the next card is turned over.
	j.deck.push_front("woodcutters_camp")
	j.done.append_array(["fought", "crossed"])  # the wolves dealt with
	j.time = Journey.Hour.DAY
	for foe in level.threat.members:
		foe.take_damage(9999.0, level.heroes[0])
	await ticks(2)
	main._end_of_card()
	await ticks(1)
	main._pause_menu.buttons[0][1].call()
	for t in 60:
		await ticks(1)
		if main._level != level and main._level and main._level.ready_to_play:
			break
	check(main._level is JourneyLevel and main._level.card == "woodcutters_camp" and main._pause_menu == null,
		"taking the road on turns the next card over, straight onto it with no card screen (%s%s)" % [main._level.card if main._level else "none",
		"" if main._level != level else ": " + level.why_not_on()])
	# The road's end on the way home: "Go on to" it, then hold the way on again before the road is gone.
	var last := main._level as JourneyLevel
	var jj := Run.journey
	jj.deck.clear()
	jj.home = true
	jj.done.append_array(["fought", "crossed"])
	main._home_then = func() -> void: pass
	main._end_of_card()
	await ticks(1)
	main._pause_menu.buttons[0][1].call()
	await ticks(1)
	if is_instance_valid(last):
		last._road_on()
	await ticks(6)
	check(Run.journey == null and not get_tree().paused and (not is_instance_valid(last) or last.hour() == Journey.Hour.DAY),
		"gone on to the road's end, holding the way on again does nothing, and the old road stays quiet till it's gone")
	main.queue_free()
	await ticks(2)


func _test_lost_rules() -> void:
	section("getting Lost: the rules")
	var j := Journey.new()
	Run.party.clear()
	j.time = Journey.Hour.DAY
	check(j.lost_dc() == 0, "by day there's no getting lost")
	j.time = Journey.Hour.TWILIGHT
	check(j.lost_dc() == 10, "at twilight, DC 10")
	j.time = Journey.Hour.NIGHT
	check(j.lost_dc() == 15, "at night, DC 15")
	j.home = true
	check(j.lost_dc() == 10, "the way home is a road you've walked: 5 lower")
	j.north_rests = Run.rests
	check(j.lost_dc() == 0, "knowing north, no getting lost")
	j.north_rests = -1
	var rng := RandomNumberGenerator.new()
	var holds := true
	var narrows := true
	for k in 200:
		rng.seed = k
		var truth := rng.randf_range(0.1, 0.95)
		var total := rng.randi_range(-2, 30)
		var seen := Journey.window(total, truth, rng)
		holds = holds and seen.x <= truth + 0.0001 and seen.y >= truth - 0.0001 and seen.x >= 0.0 and seen.y <= 1.0
		if total >= 25:
			narrows = narrows and is_equal_approx(seen.x, seen.y)
		elif total <= 5:
			narrows = narrows and seen.x == 0.0 and seen.y == 1.0
		elif total == 15:
			narrows = narrows and absf(seen.y - seen.x - 0.6) < 0.06
	check(holds, "a reading's window always holds the truth")
	check(narrows, "exact at 25, sixty points at 15, anything at 5")
	var centred := 0
	for k in 100:
		rng.seed = k
		var seen := Journey.window(15, 0.5, rng)
		if absf((seen.x + seen.y) * 0.5 - 0.5) < 0.03:
			centred += 1
	check(centred < 40, "and isn't centred on it (%d of 100 were)" % centred)
	j.lost = 3
	check(is_equal_approx(j.way_odds(0.4), 0.7) and j.way_odds(0.8) == Journey.LOST_CAP, "+15% a Lost area after the first, never past 95%")

	var sizes := true
	var steady := true
	var signs := {}
	for seed_value in 24:
		var look := "forest" if seed_value % 2 == 0 else "field"
		var area := Wilds.lost(seed_value * 17, look)
		var tiles: Array = area.tiles
		var ways: Array = area.ways
		sizes = sizes and tiles.size() >= Wilds.LOST_LENGTH.x and tiles.size() <= Wilds.LOST_LENGTH.y \
			and ways.size() >= Wilds.LOST_WAYS.x and ways.size() <= Wilds.LOST_WAYS.y and not (area.finds as Array).is_empty()
		for way: Dictionary in ways:
			sizes = sizes and float(way.odds) >= Journey.LOST_ODDS.x and float(way.odds) <= Journey.LOST_ODDS.y and int(way.tile) > 0
			signs[way.sign] = true
		var again := Wilds.lost(seed_value * 17, look)
		steady = steady and (again.ways as Array).map(func(w: Dictionary) -> float: return w.odds) == ways.map(func(w: Dictionary) -> float: return w.odds)
	check(sizes, "a Lost area: 5 to 8 pieces, 2 to 4 ways out at its edges, and something to find")
	check(steady, "the same from the same seed")
	check(signs.size() >= 4, "each way out has a sign to walk to (%s)" % ", ".join(signs.keys()))


func _test_lost_road() -> void:
	section("getting Lost")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.take_contract("fernhollow")
	main.begin_with(HeroKits.companions()[0], 21, false)
	await ticks(2)
	var j := Run.journey
	j.time = Journey.Hour.DAY
	check(main._road_on_entries("Take the road", main._take_road).size() == 1, "by day, one way on")
	j.time = Journey.Hour.NIGHT
	var entries: Array = main._road_on_entries("Take the road", main._take_road)
	check(entries.size() == Run.party.size() + 1 and MenuScreen.is_heading(entries[0]) and str(entries[1][0]).contains("finds the way") and str(entries[1][2]).contains("DC 15"),
		"at night, a way on for each hero who could find it")
	main._next_leg()
	await ticks(2)
	var chart: MenuScreen = main._ui.get_child(-1)
	check(chart.lines.any(func(l: String) -> bool: return l.contains("or you're Lost")), "the chart says so")
	j.posts.guide = 0
	var drawn := j.behind.size()
	main._take_road(0)
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	check(j.lost == 0 and j.behind.size() == drawn + 1, "with a Guide, the road is never lost")
	j.posts.erase("guide")

	var legs := j.legs
	var next := j.deck[0]
	main._get_lost(["Test."] as Array[String])
	await ticks(1)
	var screen: MenuScreen = main._ui.get_child(-1)
	check(screen.heading == "Lost" and j.lost == 1 and j.legs == legs + 1 and j.known == 0 and j.deck[0] == next, "Lost: a leg spent, the next card still next but unknown")
	check(j.strays.size() == 1 and j.log[-1].contains("Lost"), "the chart and the log know")
	screen.buttons[0][1].call()
	var level := await _lost_ready(main)
	check(level is LostLevel and level.ways.size() >= 2 and level.ways.all(func(w: Dictionary) -> bool:
		return is_instance_valid(w.mark) and is_instance_valid(w.label) and w.label.text == "?"), "a Lost area, ways out at the edges, unread")
	check(not level.finds.is_empty() and level.finds.all(func(f: Dictionary) -> bool: return is_instance_valid(f.lure)), "with finds to see over the trees")
	check(level.ways.all(func(w: Dictionary) -> bool: return is_instance_valid(w.sign_node) and w.sign_node.get_child_count() > 1), "and a sign at every way out")
	check(level.wagon != null and level.marks.has("fire"), "the wagon came too, and there's somewhere to camp")
	main._on_way(0, level.heroes[0])
	await ticks(1)
	check(main._pause_menu.buttons[0][0].contains("reads the signs"), "at a way out: read the signs, or take it")
	main._pause_menu.buttons[0][1].call()
	await ticks(2)
	var way: Dictionary = level.ways[0]
	check(way.read.has(0) and way.label.text != "?" and float(way.low) <= float(way.odds) + 0.0001 and float(way.high) >= float(way.odds) - 0.0001,
		"read: a window over the sign, holding its chance (%s)" % way.label.text)
	check(not main._pause_menu.buttons.any(func(b: Array) -> bool: return str(b[0]).begins_with(level.heroes[0].display_name)), "a hero reads a way once")
	main.resume()

	level.finds[0].kind = "hermit"
	main._on_find(0, level.heroes[0])
	await ticks(1)
	var ask: Array = main._pause_menu.buttons.filter(func(b: Array) -> bool: return b[0] == "Ask the way out")
	check(not ask.is_empty(), "a hermit out here knows the way out")
	ask[0][1].call()
	await ticks(1)
	var best: Dictionary = level.ways.reduce(func(a: Dictionary, b: Dictionary) -> Dictionary: return a if float(a.odds) >= float(b.odds) else b)
	check(is_equal_approx(float(best.low), float(best.odds)) and is_equal_approx(float(best.high), float(best.odds)), "and says exactly how good the best one is")
	main.resume()

	for w: Dictionary in level.ways:
		w.odds = 0.0
	main._take_way(0)
	await ticks(3)
	screen = main._ui.get_child(-1)
	check(screen.heading == "Lost", "the way goes nowhere")
	screen.buttons[0][1].call()
	level = await _lost_ready(main, level)
	check(level is LostLevel and j.lost == 2 and int(level.info.lost.streak) == 2, "a bad way: deeper in, another Lost area")
	var base: Dictionary = Wilds.lost(int(level.info.lost.seed), level.look()).ways[0]
	check(is_equal_approx(float(level.ways[0].odds), float(base.odds) + Journey.LOST_STREAK), "where every way is 15% likelier")

	main._lost_camp()
	await ticks(1)
	main._pause_menu.buttons[0][1].call()
	var camp := await _lost_ready(main, level)
	check(not camp is LostLevel and camp.card == "camp" and j.lost == 2, "camping lost: a night as ever")
	j.done.append("camped")
	camp.travel_on()
	await ticks(3)
	screen = main._ui.get_child(-1)
	check(screen.heading == "Lost" and j.lost == 3, "and in the morning, still lost")
	screen.buttons[0][1].call()
	level = await _lost_ready(main, camp)
	for w: Dictionary in level.ways:
		w.odds = 1.0
	var behind := j.behind.size()
	main._take_way(0)
	await ticks(3)
	screen = main._ui.get_child(-1)
	check(screen.heading == "The road" and j.lost == 0 and j.log[-1].contains("after 3 Lost areas"), "a good way: back on the road")
	check(j.strays[-1] == [behind, 3], "the chart keeps the scrawl")
	screen.buttons[0][1].call()
	await ticks(2)
	check(j.behind.size() == behind + 1, "at the start of the next card")

	# A wrong path on the tangled trails: Lost, and the trails still ahead.
	j.time = Journey.Hour.DAY
	var trails := await _road_card(main, "tangled_trails")
	j.lose_way()
	main._lose_way = true
	trails.leave()
	await ticks(3)
	screen = main._ui.get_child(-1)
	check(screen.heading == "Lost" and j.lost == 1 and j.deck.has("tangled_trails"), "the tangled trails: picking wrong, you're Lost, the trails still ahead")
	main.queue_free()
	await ticks(2)


func _test_break_rules() -> void:
	section("Break Rank: the rules")
	var j := Journey.new()
	j.rng.seed = 5
	j.scatter([1, 2, 3, 4, 5])
	var all: Array = []
	for g: Dictionary in j.missing:
		all.append_array(g.who)
	all.sort()
	check(all == [1, 2, 3, 4, 5] and j.missing.all(func(g: Dictionary) -> bool: return (g.who as Array).size() in [1, 2]), "companions scatter in ones and twos")
	check(j.is_missing(3) and not j.is_missing(0), "and are missing")
	j.missing[0].since = 3
	var found := j.search()
	check(found.has(0), "three areas on, a group is found for certain (40% + 20% an area)")
	j.missing = [{"who": [1], "since": 0, "home": false}]
	var hits := 0
	for k in 400:
		j.missing[0].since = 0
		hits += int(j.search().has(0))
	check(hits > 120 and hits < 200, "at first, about 40%% of the time (%d of 400)" % hits)
	j.rejoin([1])
	check(j.missing.is_empty(), "found, they're back")
	j.missing = [{"who": [2], "since": 1, "home": false}]
	check(j.send_home() == [2] and j.missing[0].home and j.search().is_empty(), "back on the road, the rest make their own way, and aren't searched for")
	j.armor = 5
	j.hold = -1
	var saved := 0
	for k in 200:
		saved += int(j.roll_fate(15) == "salvage")
	check(saved > 100 and saved < 180, "the wagon's fate: d20 + Armor + Hold / 4 against the DC (%d of 200 saved at DC 15)" % saved)
	j.broke_at = "deadfall"
	j.lost = 1
	check(j.streak() == 2, "the first Lost area after breaking counts as the second")
	j.signal_nights = 3
	check(j.answered(), "the third morning by a signal fire, someone comes for certain")
	var owed := Run.rescue_owed
	j.wrecked = true
	j.rescued()
	check(not j.wrecked and j.lent and j.signal_nights == 0 and Run.rescue_owed == owed + Journey.RESCUE_FEE, "a lent wagon, owed for at settling")


func _test_break_rank() -> void:
	section("Break Rank")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.take_contract("fernhollow")
	main._party_size = 4
	main.begin_with(HeroKits.companions()[0], 21, false)
	await ticks(2)
	var j := Run.journey
	j.time = Journey.Hour.DAY
	var level := await _road_card(main, "deadfall")
	check(not level.can_break(), "no fight, no breaking rank")
	var wolves: Array[String] = ["wolf", "wolf", "wolf"]
	level.set_on(wolves, true)
	await ticks(2)
	check(level.can_break(), "wolves at the wagon: you can break rank")
	var me: Fighter = level.player.fighter
	me.global_position = level.wagon.global_position + Vector3(2.5, 0.1, 0)
	level.ask_orders(level.player)
	await ticks(1)
	check(main._pause_menu != null and main._pause_menu.heading == "Break Rank?", "in a fight, the wagon's one order is Break Rank")
	main.resume()
	main._on_rout(null)
	await ticks(1)
	check(main._pause_menu.heading == "Break Rank?" and main._pause_menu.lines.any(func(l: String) -> bool: return l.contains("DEX (Agility)")), "so is Retreat twice, with the roll it takes")
	var fallen: Fighter = level.heroes[1]
	fallen.take_damage(99999.0)
	await ticks(1)
	check(fallen.state == Fighter.State.DOWNED, "(a companion is down before it starts)")
	var exhaustion := me.exhaustion
	main._pause_menu.buttons[1][1].call()
	check(level.broke and 1 in level.caught, "Break Rank: whoever's down is caught where they lie")
	check(level.heroes.all(func(h: Fighter) -> bool: return h.escaped or level.heroes.find(h) in level.caught), "everyone else got away or was caught")
	check(is_equal_approx(me.exhaustion, minf(exhaustion + Journey.BREAK_STRAIN, Fighter.MAX_STRAIN)), "running costs Exhaustion")
	check(j.log[-1].contains("broke"), "the log knows")
	if level.breaking:
		for i: int in level.caught:  # the caught run for the edges
			var hero: Fighter = level.heroes[i]
			if hero.is_up():
				hero.global_position = level.nearest_edge(hero.global_position) + Vector3.UP * 0.1
	var screen: MenuScreen = null
	for k in 200:
		await get_tree().process_frame
		screen = _menu_named(main, "Lost")
		if screen:
			break
	check(screen != null, "out at the edges, the caught fight is over: you're Lost")
	check(j.broke_at == "deadfall" and j.fate in ["salvage", "overrun"] and j.breaks == [j.behind.size()] and j.streak() == 2,
		"the wagon's fate is rolled, and the streak starts one in")
	check(Run.party[1].hp == 1.0 and j.is_missing(1), "the fallen companion was left for dead: missing, at 1 HP")
	var companions := range(1, Run.party.size())
	check(companions.all(func(i: int) -> bool: return j.is_missing(i)) and not j.is_missing(0), "the companions are scattered; the player's hero isn't")
	check(screen.lines.any(func(l: String) -> bool: return l.contains("somewhere in the trees")), "and the screen says who's where")

	j.missing[0].since = 5  # found for certain
	var found: Array = j.missing[0].who.duplicate()
	screen.buttons[0][1].call()
	var lost: LostLevel = await _lost_ready(main, level)
	check(lost.wagon_gone() and not lost.wagon.visible, "no wagon with you in the trees")
	check(lost.waiting == found and found.all(func(i: int) -> bool: return lost.heroes[i].visible and not lost.heroes[i].escaped), "a missing group, found: waiting by their fire")
	check(lost.marks.has("strays") and lost.heroes.all(func(h: Fighter) -> bool:
		var i := lost.heroes.find(h)
		return i in found or i == 0 or h.escaped), "with a mark to call them over; the rest still elsewhere")
	lost.call_in()
	check(not found.any(func(i: int) -> bool: return j.is_missing(i)) and lost.waiting.is_empty(), "called over, they're back with you")

	for w: Dictionary in lost.ways:
		w.odds = 1.0
	j.fate = "salvage"
	var supplies := j.supplies
	var still := not j.missing.is_empty()
	main._take_way(0)
	await ticks(3)
	screen = main._ui.get_child(-1)
	check(screen.heading == "The wagon" and j.supplies == supplies / 2 and j.limping and j.broke_at == "", "back at the wagon: salvageable, half the supplies gone, limping")
	check(not still or (j.missing.all(func(g: Dictionary) -> bool: return g.home) and screen.lines.any(func(l: String) -> bool: return l.contains("own way"))),
		"anyone still missing makes their own way")
	screen.buttons[0][1].call()
	var back := await _lost_ready(main, lost)
	check(back.card == "deadfall" and j.done.has("fought") and not back.blocked() and not back.wagon_gone(), "the same card, the threat gone, the wagon there")
	main.show_road_chart(main.resume)
	await ticks(1)
	check(main._pause_menu is RoadChart, "the chart draws where it broke")
	main.resume()

	# The caught fight, by hand: the caught run for the edges, and are out when they reach one.
	j.missing.clear()
	level = await _road_card(main, "deadfall")
	level.set_on(wolves, true)
	await ticks(2)
	main._break_group.assign([0])
	main._break_card = "deadfall"
	main._break_dc = 12
	for k in [0, 2]:  # by the wagon, well away from any edge
		level.heroes[k].global_position = level.wagon.global_position + Vector3(2.5, 0.1, -1.5 + 3.0 * (k / 2))
	level.break_rank([1, 3] as Array[int], [0, 2] as Array[int])
	var runner: Fighter = level.heroes[2]
	check(level.breaking and level.heroes[1].escaped and not level.heroes[1].visible and runner.is_up(), "the clear are gone; the caught are still in it")
	check(level.retreat_point(runner.global_position).distance_to(level.nearest_edge(runner.global_position)) < 0.01, "and run for the nearest edge of the trees")
	check(level.retreat_leaves(), "where they leave")
	level.heroes[0].global_position = level.nearest_edge(level.heroes[0].global_position) + Vector3.UP * 0.1
	await ticks(2)
	check(level.heroes[0].escaped and level.breaking, "the player's hero gets out at an edge; a companion's still in it")
	check(level.player.watching == runner, "and the player watches them")
	runner.global_position = level.nearest_edge(runner.global_position) + Vector3.UP * 0.1
	screen = null
	for k in 200:
		await get_tree().process_frame
		screen = _menu_named(main, "Lost")
		if screen:
			break
	check(screen != null and j.breaks.size() == 2 and not j.is_missing(0) and j.is_missing(2), "everyone out: Lost again, a second cross on the chart")
	j.missing.clear()
	j.lost = 0
	back = level

	# Overrun: walk on, hire another, or a signal fire.
	j.broke_at = "deadfall"
	j.fate = "overrun"
	Run.coins = 999
	Run.wagon.append({"kind": "treasure", "name": "Test cup", "type": "Art", "quality": "Fine"})
	var crew := j.crew
	main._back_on_road()
	await ticks(1)
	screen = main._ui.get_child(-1)
	check(Run.wagon.is_empty() and screen.lines.any(func(l: String) -> bool: return l.contains("Treasure that rode in it is gone")), "overrun: the loot on the wagon is lost")
	check(screen.heading == "Overrun" and j.wrecked and j.crew == crew - 1 and Run.wagon_damage * Run.REPAIR_PER >= Run.LOST_CART, "overrun: no wagon, a crewman lost, the cart owed")
	var labels: Array = screen.buttons.map(func(b: Array) -> String: return str(b[0]))
	check(labels.any(func(l: String) -> bool: return l.begins_with("Walk on")) and labels.any(func(l: String) -> bool: return l.contains("for another wagon"))
		and labels.any(func(l: String) -> bool: return l.contains("signal fire")), "three choices: walk on, another wagon, a signal fire")
	screen.buttons[labels.find_custom(func(l: String) -> bool: return l.contains("signal fire"))][1].call()
	var camp := await _lost_ready(main, back)
	check(camp.card == "camp" and j.signal_nights == 1 and camp.wagon_gone() and camp.wagon.visible and camp.wagon.rotation.z > 1.0, "a signal fire: camp by the wreck")
	main._sleep()
	await ticks(2)
	check(camp.raiders != null, "and something comes for the fire")
	j.signal_nights = 3
	main.resume()
	main._signal_morning()
	await ticks(1)
	screen = main._ui.get_child(-1)
	check(screen.heading == "Someone saw the smoke" and not j.wrecked and j.lent, "someone answers: a lent wagon")

	j.wrecked = true
	j.wreck_card = "deadfall"
	var walk := await _road_card(main, "rutted_road")
	check(walk.wagon_gone() and not walk.wagon.visible and walk.objective() != "Walk with the wagon to the far end of the road.", "walking on: no wagon on the next card")
	j.missing = [{"who": [2], "since": 0, "home": true}]
	var cost := j.hire_cost()
	var coins := Run.coins
	main._hire_wagon(cost)
	await ticks(2)
	check(Run.journey == null and Run.coins == coins - cost, "or back to town to hire another, paid for")
	main.queue_free()
	await ticks(2)


func _test_side_road_ground() -> void:
	section("side roads: the ground")
	var place := JourneyLevel.TILES + "deadfall.tscn"
	var camp := JourneyLevel.TILES + "forest_camp.tscn"
	var forked := 0
	var right := true
	var same := true
	for seed_value in 16:
		var ground := Wilds.plan(seed_value * 17, place, "forest", false, camp, true)
		if int(ground.fork) < 0:
			continue
		forked += 1
		var chain := int(ground.chain)
		var fork := int(ground.fork)
		right = right and fork > int(ground.event) and fork >= chain * 2 / 3 and fork <= chain - 2 \
			and str(ground.tiles[fork].path).ends_with("_fork.tscn") and (ground.spur as Array).size() in [1, 2]
		var back := Wilds.plan(seed_value * 17, place, "forest", true, camp, true)
		same = same and int(back.fork) == chain - 1 - fork and (back.spur as Array).size() == (ground.spur as Array).size()
		var way := Wilds.spur_way(ground.tiles, fork, ground.spur)
		var last: Stitcher.Placed = ground.tiles[ground.spur[-1]]
		right = right and way[-1].distance_to(Stitcher.door(last, last.exit).origin * Vector3(1, 0, 1)) < 0.6
	check(forked >= 12, "most cards fork (%d of 16)" % forked)
	check(right, "in the last third, past the card's place, on a fork piece, with a side road of 1 or 2 pieces the wagon can follow")
	check(same, "the same fork walking home")
	check(int(Wilds.plan(5, place, "forest", false, camp).fork) == -1, "no side paths on the road, no fork")


func _test_side_roads() -> void:
	section("side roads and footpaths")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.take_contract("fernhollow")
	main.begin_with(HeroKits.companions()[0], 21, false)
	await ticks(2)
	var j := Run.journey
	j.time = Journey.Hour.DAY
	var place := JourneyLevel.TILES + "deadfall.tscn"
	var camp := JourneyLevel.TILES + JourneyCards.camp_tile("fernhollow") + ".tscn"
	for s in 50:
		if int(Wilds.plan(s, place, "forest", false, camp, true).fork) >= 0:
			j.grounds["deadfall"] = s
			break
	var level := await _road_card(main, "deadfall")
	check(level.fork_at >= 0 and level.side_road_open() and level.marks.has("fingerpost"), "a fork, and a side road to a fingerpost")
	check(j.side_offer.size() == 2 and level.marks.has("post") and j.side_offer.all(func(id: String) -> bool:
		return str(level.marks.post.get_meta("label").text).contains(JourneyCards.DATA[id].name)), "its arms name the two side paths")
	var lettering: Label3D = level.marks.post.get_meta("label")
	check(not lettering.fixed_size and lettering.visibility_range_end == JourneyLevel.SIGN_SEEN,
		"read only near the post, not from across the map")
	var trodden := false
	for placed in level.tiles:
		if placed.branch:
			for child in placed.node.get_children():
				if String(child.name).begins_with("Track") and (child as MeshInstance3D).material_override == load("res://materials/mud.tres"):
					trodden = true
	check(trodden, "footpaths: the side ground's tracks are trodden")
	j.done.append("crossed")
	main._end_of_card()
	await ticks(1)
	check(not main._pause_menu.buttons.any(func(b: Array) -> bool: return str(b[0]) == "Take a side path"), "with a fork, no side path from the chart: the side road is the way")
	main.resume()
	main._caravan_orders(level.player)
	await ticks(1)
	var turn: Array = main._pause_menu.buttons.filter(func(b: Array) -> bool: return str(b[0]) == "Take the side road")
	check(not turn.is_empty(), "an order at the wagon: take the side road")
	turn[0][1].call()
	await ticks(1)
	check(level.on_side_road and level.wagon.road[-1].distance_to(level.marks.fingerpost.global_position * Vector3(1, 0, 1)) < 3.0, "the wagon's way now ends at the fingerpost")
	check(level.take_side_road(false) and not level.on_side_road and level.take_side_road(true), "and it can turn back, until it's past the fork")
	level._at_fingerpost()
	await ticks(1)
	check(main._pause_menu == null or main._pause_menu.heading != "The fingerpost", "nothing at the fingerpost without the wagon")
	level.wagon.set_along(level.wagon.length())
	j.time = Journey.Hour.DAY  # no finding the way by day
	var next: String = j.deck[0]
	level._at_fingerpost()
	await ticks(2)
	check(main._pause_menu != null and main._pause_menu.heading == "The fingerpost", "with it: the fingerpost's choice")
	var chosen: String = j.side_offer[0]
	main._pause_menu.buttons[0][1].call()
	await ticks(4)
	for k in 300:
		if j.behind[-1] == chosen:
			break
		await get_tree().process_frame
	check(j.detours.size() == 1 and j.detours[0].skipped == next and not j.deck.has(next) and j.behind[-1] == chosen,
		"a side path: the next card set aside, the side card turned over")
	var chart := RoadChart.make("Test", [] as Array[String], [], j)
	main._ui.add_child(chart)
	await ticks(2)
	check(is_instance_valid(chart), "the chart draws the card gone round")
	chart.queue_free()

	# Home: the old road through the card skipped, instead of the side path's two.
	var hidden: String = j.deck[1] if j.deck.size() > 1 else ""
	j.home = true
	j.deck.assign([j.detours[0].cards[1], j.detours[0].cards[0], "waystone"])
	check(j.old_road() == 0 and j.side_road_open(), "walking home, the side road offers the old road")
	j.take_old_road(0)
	check(j.deck[0] == next and j.deck.size() == 2 and j.detours.is_empty(), "one leg through the card you went round")
	j.home = false
	j.deck.clear()
	check(not j.side_road_open(), "at the road's end, nothing to go round")
	main.queue_free()
	await ticks(2)


## The topmost menu with this heading, or null: the dice tray may be over it.
func _menu_named(main: Node, heading: String) -> MenuScreen:
	for k in range(main._ui.get_child_count() - 1, -1, -1):
		var child: Node = main._ui.get_child(k)
		if child is MenuScreen and (child as MenuScreen).heading == heading and not child.is_queued_for_deletion():
			return child
	return null


## The level after `old`, once it's ready.
func _lost_ready(main: Node, old: Variant = null) -> JourneyLevel:
	var old_id := (old as Object).get_instance_id() if is_instance_valid(old) else 0
	for i in 600:
		await get_tree().process_frame
		if is_instance_valid(main._level) and main._level.get_instance_id() != old_id and main._level.ready_to_play:
			return main._level
	return main._level


func _test_road_finds() -> void:
	section("things off the road")
	var place := JourneyLevel.TILES + "deadfall.tscn"
	var kinds := {}
	var steady := true
	for seed_value in 16:
		var ground := Wilds.plan(seed_value * 31, place, "forest")
		var sides: Array = (ground.tiles as Array).filter(func(p: Stitcher.Placed) -> bool: return p.branch)
		steady = steady and (ground.finds as Array).size() == sides.size()
		var back := Wilds.plan(seed_value * 31, place, "forest", true)
		steady = steady and (back.finds as Array).map(func(f: Dictionary) -> String: return f.kind) == (ground.finds as Array).map(func(f: Dictionary) -> String: return f.kind)
		for f: Dictionary in ground.finds:
			kinds[f.kind] = true
	check(steady, "a find on every piece of side ground, the same both ways")
	check(kinds.size() >= 5, "and several kinds of them (%s)" % ", ".join(kinds.keys()))

	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.take_contract("fernhollow")
	main.begin_with(HeroKits.companions()[0], 21, false)
	await ticks(2)
	var j := Run.journey
	j.now = Journey.Hour.DAY
	var level := await _road_card(main, "deadfall")
	check(not level.finds.is_empty() and level.finds.all(func(f: Dictionary) -> bool: return (f.get("road", false) or is_instance_valid(f.lure)) and f.has("mark")),
		"each find has a lure to see from the road and somewhere to stop")
	check((level.finds[0].lure as Node3D).get_child_count() > 1, "the lure is built")
	var hero := level.heroes[0]
	var forced := ["shrine", "traveller", "hermit", "den"]
	var shrine := 0
	level.finds[shrine].kind = "shrine"
	hero.hp = hero.max_hp * 0.5
	main._on_find(shrine, hero)
	await ticks(1)
	main._pause_menu.buttons[0][1].call()
	await ticks(1)
	check(hero.hp > hero.max_hp * 0.5 and j.taken.get("deadfall", []).has(int(level.finds[shrine].side)) and not level.finds[shrine].has("mark"),
		"kneeling at the shrine heals, and it's found for good")
	main.resume()
	level.finds[shrine].kind = "traveller"
	var coins := Run.coins
	main._search_traveller(shrine, hero)
	check(Run.coins > coins, "a dead traveller's pack has coin in it")
	main.resume()
	level.finds[shrine].kind = "den"
	var packs := level.packs.size()
	var beast := level.wake_den(shrine, hero)
	check(level.packs.size() == packs + 1 and beast.members.size() == 1 and beast.state == Pack.State.HOSTILE, "a den's beast comes out fighting")
	for m in beast.members:
		m.take_damage(9999.0, hero)
	await ticks(2)
	var side := int(level.finds[shrine].side)
	j.home = true
	level = await _road_card(main, "deadfall")
	var same: Dictionary = level.finds.filter(func(f: Dictionary) -> bool: return int(f.side) == side)[0]
	check(not same.has("mark") and is_instance_valid(same.lure), "on the way home, what was found stays found")
	main.queue_free()
	await ticks(2)


func _test_caravan_orders() -> void:
	section("the Caravan's orders")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.take_contract("fernhollow")
	main.begin_with(HeroKits.companions()[0], 21, false)
	await ticks(2)
	var j := Run.journey
	j.now = Journey.Hour.DAY
	var level := await _road_card(main, "crossroads_shrine")
	var me: Fighter = level.player.fighter
	var wagon := level.wagon
	me.global_position = wagon.global_position + Vector3(20, 0.1, 0)
	check(level.orders_prompt(level.player) == "", "away from the wagon, no prompt for it")
	level.ask_orders(level.player)
	await ticks(1)
	check(main._pause_menu == null, "B away from the wagon gives it no orders")
	me.global_position = wagon.global_position + Vector3(2.5, 0.1, 0)
	check(level.orders_prompt(level.player).ends_with("Orders for the wagon") and level.orders_prompt(level.player).begins_with("[F]"),
		"beside it, the prompt says what a tap of B does (%s)" % level.orders_prompt(level.player))
	await ticks(2)
	check(level.player.prompt == level.orders_prompt(level.player), "and the HUD shows it")
	level.ask_orders(level.player)
	await ticks(1)
	check(main._pause_menu != null and main._pause_menu.heading == "The Caravan", "a tap of B at the wagon: the Caravan's orders")
	var labels: Array = main._pause_menu.buttons.map(func(e: Array) -> String: return e[0])
	check(["Hold the wagon here", "Climb aboard", "The road chart"].all(func(l: String) -> bool: return l in labels) and not "Double time" in labels,
		"hold, riding and the chart; no Double Time: hurrying is taking the road on (%s)" % str(labels))
	main._pause_menu.buttons[labels.find("Hold the wagon here")][1].call()
	await ticks(1)
	var at := wagon.along
	await ticks(40)
	check(j.held and wagon.along == at, "held, it waits even with everyone round it")
	j.held = false
	await ticks(40)
	check(wagon.along > at, "told to roll on, it rolls")
	level.climb_aboard(me)
	await ticks(20)
	check(is_instance_valid(me.aboard) and me.global_position.distance_to(wagon.seat(me.seat_index).origin) < 0.3, "aboard, you sit on the wagon and go where it goes")
	var ids: Array[String] = ["wolf"]
	level.set_on(ids, false)
	level.threat.members[0].global_position = wagon.global_position + Vector3(6, 0.1, 6)
	await ticks(3)
	check(not is_instance_valid(me.aboard), "something hostile near: you jump down")
	level.threat.members[0].take_damage(9999.0, me)
	await ticks(3)

	# Keep moving: a companion guides it while you go off the road.
	main._choose_guide(level.player)
	await ticks(1)
	main._pause_menu.buttons[0][1].call()
	await ticks(1)
	var guide: Fighter = level.heroes[j.guide]
	check(j.guide == 1 and level.guide_spot(guide) != Vector3.INF and level.guide_spot(me) == Vector3.INF, "a companion guides the wagon; your own hero never does")
	for hero in level.heroes:
		if hero != guide:
			hero.global_position = wagon.global_position + Vector3(0, 0.1, 40)
	guide.global_position = level.guide_spot(guide) + Vector3.UP * 0.1
	at = wagon.along
	await ticks(120)
	check(wagon.along > at + 1.0 and guide.global_position.distance_to(wagon.global_position) < CaravanWagon.NEAR, "with everyone else off exploring, the guide keeps it rolling")
	check(level.retreat_point().distance_to(wagon.global_position) < 4.0 and not level.retreat_leaves(), "Retreat on the road: back to the wagon, not out of the world")
	main.queue_free()
	await ticks(2)


func _test_encounter_odds() -> void:
	section("encounters off the road: how often")
	for look: String in ["forest", "field"]:
		var all := 0
		var met := 0
		for kind: String in RoadFinds.DATA:
			all += int(RoadFinds.DATA[kind][look])
			if kind in RoadFinds.ENCOUNTERS or kind == "mound":
				met += int(RoadFinds.DATA[kind][look])
		check(absf(float(met) / all - 0.3) < 0.04, "in the %s, about three finds in ten are encounters (%d of %d)" % [look, met, all])
	check(int(RoadFinds.DATA.mound.forest) == 0 and not RoadFinds.LOST_WEIGHTS.has("mound"), "grave mounds are in open country, and never Lost")
	check(RoadFinds.ENCOUNTERS.all(func(k: String) -> bool: return RoadFinds.LOST_WEIGHTS.has(k)), "prowlers, wayfarers and bandits turn up when Lost")
	var place := JourneyLevel.TILES + "deadfall.tscn"
	var steady := true
	for seed_value in 12:
		var out: Array = (Wilds.plan(seed_value * 17, place, "forest").finds as Array).map(func(f: Dictionary) -> String: return f.kind)
		var back: Array = (Wilds.plan(seed_value * 17, place, "forest", true).finds as Array).map(func(f: Dictionary) -> String: return f.kind)
		steady = steady and out == back
	check(steady, "the same encounters both ways")


## Sets find `i` to `kind`, and spawns whoever is at it, as if the ground had been dealt that.
func _deal_find(level: JourneyLevel, i: int, kind: String) -> Dictionary:
	var find: Dictionary = level.finds[i]
	for body: Node3D in find.get("folk", []):
		body.queue_free()
	for key: String in ["pack", "folk", "wayfarers"]:
		find.erase(key)
	find.kind = kind
	find.beaten = false
	level._encounter(find, Transform3D(Basis.IDENTITY, find.at))
	return find


func _test_encounters() -> void:
	section("encounters off the road")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.take_contract("fernhollow")
	main.begin_with(HeroKits.companions()[0], 21, false)
	await ticks(2)
	var j := Run.journey
	j.now = Journey.Hour.DAY
	var level := await _road_card(main, "deadfall")
	var hero := level.heroes[0]
	var i := 0
	var find := _deal_find(level, i, "prowlers")
	var pack: Pack = find.pack
	check(pack.members.size() == 1 and pack.race == "wolf" and pack.state == Pack.State.CALM and pack.strikes_first,
		"by day, one wolf at its kill, keeping to it")
	pack.notice(pack.members[0].brain, hero)
	check(pack.state == Pack.State.HOSTILE, "once it sees you, it comes")
	main._on_find(i, hero)
	await ticks(1)
	var labels: Array = main._pause_menu.buttons.map(func(e: Array) -> String: return e[0])
	check(labels == ["Leave it"], "the kill can't be searched with the beast still at it")
	main.resume()
	for m in pack.members:
		m.take_damage(9999.0, hero)
	await ticks(3)
	var side := int(find.side)
	check(find.beaten and j.beaten.get("deadfall", []).has(side), "dead, it stays dead")
	main._on_find(i, hero)
	await ticks(1)
	labels = main._pause_menu.buttons.map(func(e: Array) -> String: return e[0])
	var coins := Run.coins
	main._pause_menu.buttons[0][1].call()
	await ticks(1)
	check(labels[0] == "Search what was on the cart" and Run.coins > coins and j.taken.get("deadfall", []).has(side), "then the cart's load is yours: coin and something worth having")
	main.resume()

	find = _deal_find(level, i, "bandits")
	pack = find.pack
	check(pack.members.size() >= RoadFinds.BANDITS.x and pack.members.size() <= RoadFinds.BANDITS.y and pack.race == "bandit",
		"a bandit camp: %d bandits on watch" % pack.members.size())
	pack.state = Pack.State.PACIFIED
	main._on_find(i, hero)
	await ticks(1)
	labels = main._pause_menu.buttons.map(func(e: Array) -> String: return e[0])
	check("Rob them anyway" in labels, "let past, robbing them is still a choice")
	main.resume()
	pack.state = Pack.State.CALM
	pack.notice(pack.members[0].brain, hero)
	check(pack.state == Pack.State.HOSTILE, "seen before you hail them, they attack")

	find = _deal_find(level, i, "wayfarers")
	check(find.has("folk") and (find.folk as Array).size() >= 2 and not find.has("pack"), "wayfarers by day: %s under their banner" % find.get("wayfarers", "?"))
	j.profile = 30
	var before := level.packs.size()
	main._hail_wayfarers(i, hero, 0)
	await ticks(1)
	var scouts: Pack = level.packs[-1]
	check(level.packs.size() == before + 1 and scouts.race == "bandit" and scouts.members.size() == RoadFinds.BANDIT_SCOUTS
		and scouts.state == Pack.State.HOSTILE and not find.has("folk"), "hostile, they were bandits' scouts, and they draw")
	main.resume()
	find = _deal_find(level, i, "wayfarers")
	j.profile = -30
	j.known = 0
	var next: String = j.deck[0] if not j.deck.is_empty() else ""
	main._hail_wayfarers(i, hero, 0)
	await ticks(1)
	labels = main._pause_menu.buttons.map(func(e: Array) -> String: return e[0])
	check(next == "" or j.known == 1, "friendly, they say what's down the road")
	check(Run.coins < RoadFinds.WAYFARER_PRICE or labels.any(func(l: String) -> bool: return l.begins_with("Buy")), "and they'll trade")
	main.resume()
	j.profile = 3

	level.finds[i].kind = "mound"
	before = level.packs.size()
	main._search_mound(i, hero, 0)
	await ticks(1)
	check(level.packs.size() == before, "a mound dug by day: no one gets up")
	main.resume()

	j.time = Journey.Hour.NIGHT
	level = await _road_card(main, "deadfall")
	hero = level.heroes[0]
	check(level.hour() == Journey.Hour.NIGHT, "night on the road")
	check(not level.finds.any(func(f: Dictionary) -> bool: return int(f.side) == side and f.has("pack")), "on another pass the beaten stay beaten")
	var other := 1 if level.finds.size() > 1 and int(level.finds[0].side) == side else 0
	find = _deal_find(level, other, "prowlers")
	check((find.pack as Pack).members.size() == RoadFinds.PROWLERS_NIGHT, "at night they hunt in pairs")
	find = _deal_find(level, other, "wayfarers")
	main._on_find(other, hero)
	await ticks(1)
	labels = main._pause_menu.buttons.map(func(e: Array) -> String: return e[0])
	check(not find.has("folk") and not "Hail them" in labels, "wayfarers don't answer strangers in the dark")
	main.resume()
	level.finds[other].kind = "mound"
	before = level.packs.size()
	main._search_mound(other, hero, 0)
	await ticks(1)
	var dead: Pack = level.packs[-1]
	check(level.packs.size() == before + 1 and dead.members.all(func(m: Fighter) -> bool: return m.id == "skeleton")
		and dead.members.size() >= RoadFinds.MOUND_DEAD.x and dead.members.size() <= RoadFinds.MOUND_DEAD.y and dead.state == Pack.State.HOSTILE,
		"a mound dug at night: %d of its dead get up" % dead.members.size())
	main.resume()

	# Someone on the road, ahead of the wagon.
	var met := 0
	var tries := 200
	var right := true
	var keep: Array = level.finds.duplicate()
	for s in tries:
		level.finds = keep.duplicate()
		level.info.seed = s
		level._wanderer(level.tiles)
		if level.finds.size() > keep.size():
			met += 1
			var w: Dictionary = level.finds[-1]
			right = right and w.road and int(w.tile) < level._event and not (level.tiles[w.tile] as Stitcher.Placed).branch and w.kind == "prowlers"
	check(met > tries * 0.12 and met < tries * 0.35, "about one card in four has someone on the road (%d of %d)" % [met, tries])
	check(right, "ahead of the card's place, on the road; at night, only beasts")
	level.finds = keep
	var road_find := {"tile": 1, "side": JourneyLevel.ROAD_SIDE, "kind": "prowlers", "road": true}
	level.finds.append(road_find)
	var spot: Transform3D = level.tiles[1].at * Transform3D(Basis.IDENTITY, Vector3(JourneyLevel.WANDERER_ASIDE, 0, 0))
	road_find.at = level._ground(spot.origin)
	road_find.beaten = false
	level._encounter(road_find, spot)
	var prowlers: Pack = road_find.pack
	prowlers.turn_hostile(hero)
	level.wagon.global_position = road_find.at
	check(level.wagon._fight_near(), "beasts on the road stop the wagon")
	main.queue_free()
	await ticks(2)


func _test_deal() -> void:
	section("dealing a road's deck")
	var fine := true
	var cards := {}
	for s in 40:
		for contract: String in ["barrow", "fernhollow"]:
			var r := RandomNumberGenerator.new()
			r.seed = s
			var deck := JourneyCards.deal(contract, r)
			var roads := deck.filter(func(id: String) -> bool: return JourneyCards.DATA[id].biome == "Road").size()
			fine = fine and deck.size() == JourneyCards.LENGTH[contract] and roads == 1
			for id in deck:
				cards[id] = true
				fine = fine and deck.count(id) == 1 and not JourneyCards.DATA[id].get("debt", false) \
					and JourneyCards.DATA[id].biome in ["Road", JourneyCards.BIOME[contract]]
	check(fine, "a third Road Cards, the rest the biome's, none twice, never the Collectors")
	check(cards.size() >= 15, "and over many trips, most cards turn up (%d)" % cards.size())
	var marks := {"burned_farmsteads": "Ruins", "swollen_ford": "Ford", "battlefield": "Field", "market_town": "Market", "bandit_ambush": "Ambush",
		"bloom_seep": "Seep", "gatestorm": "Storm", "toll_bridge": "Bridge", "fellow_travellers": "Cart", "rutted_road": "Ruts",
		"crossroads_shrine": "Shrine", "collectors": "Stone"}
	var missing: Array[String] = []
	for id: String in marks:
		for look: String in ["field", "forest"]:
			var state := (load(JourneyLevel.TILES + JourneyCards.tile_for(id, look) + ".tscn") as PackedScene).get_state()
			var found := false
			for k in state.get_node_count():
				found = found or (state.get_node_name(k) == marks[id] and state.get_node_type(k) == "Marker3D")
			if not found:
				missing.append("%s (%s)" % [id, look])
	check(missing.is_empty(), "every card's place has its mark, in both looks (%s)" % ", ".join(missing))
	Run.start_party(HeroKits.companions(), 5, "fernhollow")
	Run.journey = Journey.out_to("fernhollow", 5)
	check(Wilds.look("bandit_ambush") == "forest" and JourneyCards.tile_for("bandit_ambush", "forest") == "ambush_forest", "a Road Card in the woods is in the woods")
	check(Run.journey.forks() and Run.journey.side_paths().all(func(id: String) -> bool: return not id in Run.journey.deck), "side paths are the woods' cards not in the deck")
	Run.start_party(HeroKits.companions(), 5, "barrow")
	Run.journey = Journey.out_to("barrow", 5)
	check(Wilds.look("bandit_ambush") == "field" and Run.journey.forks() and Run.journey.can_take_side_path(), "on the River Road it's open country, and there are side paths too")
	Run.journey = null


## A barrow road with a full party, on card `id`, by day unless `hour`.
func _grass_main() -> Node:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.take_contract("barrow")
	main.begin_with(HeroKits.companions()[0], 31, false)
	await ticks(2)
	Run.journey.time = Journey.Hour.DAY
	return main


func _test_grassland_cards() -> void:
	section("the Grasslands' cards")
	var main: Node = await _grass_main()
	var j := Run.journey
	var level := await _road_card(main, "burned_farmsteads")
	check(not level.blocked() and level.marks.has("farmsteads"), "Burned Farmsteads: passable, and the ruins to search")
	var profile := j.profile
	main._search_farms(0)
	check(j.done.has("searched") and j.profile == mini(profile + 1, j.die), "searched: someone saw, Profile +1")
	main.resume()

	level = await _road_card(main, "swollen_ford")
	check(level.blocked(), "Swollen Ford: the river is in the way")
	j.mobility = -100
	Run.wagon.append({"name": "A silver goblet", "type": "Heirlooms", "quality": "Low"})
	var armor := j.armor
	var watch := Run.watch
	main._ford_it()
	check(j.armor == armor - 1 and Run.wagon.is_empty() and Run.watch == watch + 1 and not level.blocked(), "fording and failing: Damage 1, the load in the water, Stuck")
	main.resume()
	j.mobility = 5

	j.time = Journey.Hour.NIGHT
	level = await _road_card(main, "battlefield")
	main._search_battlefield(0)
	await ticks(1)
	check(level.threat != null and level.threat.members.all(func(m: Fighter) -> bool: return m.id == "skeleton")
		and level.threat.members.size() >= 2 and level.threat.members.size() <= 5 and level.blocked(), "the Battlefield searched at night: %d of its dead get up" % level.threat.members.size())
	for m in level.threat.members:
		m.take_damage(9999.0, level.heroes[0], "Crush")
	await ticks(4)
	check(j.settled.has("battlefield") and not level.blocked(), "put down, the road goes on")
	main.resume()
	j.time = Journey.Hour.DAY

	level = await _road_card(main, "market_town")
	Run.coins = 100
	var food := j.supplies
	var crew := j.crew
	main._market()
	await ticks(1)
	var labels: Array = main._pause_menu.buttons.map(func(e: Array) -> String: return e[0])
	main._pause_menu.buttons[0][1].call()
	await ticks(2)
	check(j.supplies == food + JourneyCards.MARKET_SUPPLIES and Run.coins == 100 - JourneyCards.MARKET_SUPPLIES_PRICE, "Market Town: Camp Supplies for coin")
	main._pause_menu.buttons[labels.find("Hire a hand (%d coin)" % JourneyCards.MARKET_CREW_PRICE)][1].call()
	await ticks(2)
	check(j.crew == crew + 1, "and a hand for the wagon")
	main.resume()
	Run.take_find(["A copper bangle", "Ornaments", "Low"])
	var coins := Run.coins
	main._market()
	await ticks(1)
	labels = main._pause_menu.buttons.map(func(e: Array) -> String: return e[0])
	var sell := -1
	for k in labels.size():
		if String(labels[k]).begins_with("Sell A copper bangle"):
			sell = k
	main._pause_menu.buttons[sell][1].call()
	await ticks(2)
	check(sell >= 0 and Run.coins > coins and not Run.finds.any(func(f: Dictionary) -> bool: return f.name == "A copper bangle"), "and they buy Treasure")
	main.resume()
	j.profile = 2
	main._on_landmark("market_rest", null)
	main.resume()
	main._sleep()
	check(j.done.has("camped") and j.profile == 3 and (main._level as JourneyLevel).raiders == null, "resting there: nothing finds you, but people talk (Profile +1)")
	main.free()
	Run.start("warrior", 5)


func _test_road_cards() -> void:
	section("the Road Cards")
	var main: Node = await _grass_main()
	var j := Run.journey
	j.profile = 30
	var level := await _road_card(main, "bandit_ambush")
	check(level.blocked(), "Bandit Ambush: a tree across the road")
	main._ambush()
	await ticks(1)
	var labels: Array = main._pause_menu.buttons.map(func(e: Array) -> String: return e[0])
	check(j.done.has("hailed") and "Fight" in labels and not labels.any(func(l: String) -> bool: return l.begins_with("Pay")), "hostile, there's no toll: fight, defend or run")
	main.resume()
	main._fight_threat(false)
	check(level.threat.members.size() == JourneyCards.BANDITS and level.threat.race == "bandit", "four bandits")
	level = await _road_card(main, "bandit_ambush")
	j.armor = -100
	var crew := j.crew
	Run.wagon.append({"name": "A silver goblet", "type": "Heirlooms", "quality": "Low"})
	main._defend_wagon()
	check(j.crew == crew - 1 and Run.wagon.is_empty(), "defending and failing: a crewman and the load")
	main.resume()
	j.armor = 5
	j.profile = -30
	level = await _road_card(main, "bandit_ambush")
	main._ambush()
	check(j.done.has("crossed") and not level.blocked(), "friendly bandits drag the tree aside")
	main.resume()
	Run.coins = 100
	j.done.clear()
	main._ambush_toll(true)
	check(Run.coins == 100 - JourneyCards.BANDIT_TOLL and j.done.has("crossed"), "a toll paid, and through")
	main.resume()
	j.profile = 3

	level = await _road_card(main, "bloom_seep")
	j.mobility = -100
	crew = j.crew
	main._rush_seep()
	var hurt := level.heroes.filter(func(h: Fighter) -> bool: return h.drained > 0.0).size()
	check(j.crew == crew - 1 and not level.blocked(), "Bloom Seep, rushed and failed: a crewman, and %d Blighted" % hurt)
	main.resume()
	level = await _road_card(main, "bloom_seep")
	var watch := Run.watch
	profile_check(main, j)
	check(Run.watch == watch + 1 and j.done.has("crossed") == j.settled.has("bloom_seep"), "banishing it takes a leg, and works or doesn't")
	main.resume()
	j.mobility = 5

	level = await _road_card(main, "gatestorm")
	j.mobility = -100
	var armor := j.armor
	main._race_storm(false)
	check(j.armor == armor - 2 and level.heroes.all(func(h: Fighter) -> bool: return not h.is_up() or h.hp >= 1.0), "racing a Gatestorm and losing: Damage 2, and Shock that burns but doesn't kill")
	main.resume()
	j.mobility = 5

	level = await _road_card(main, "toll_bridge")
	Run.coins = 50
	main._toll_bridge()
	await ticks(1)
	main._pause_menu.buttons[0][1].call()
	await ticks(1)
	check(Run.coins == 50 - JourneyCards.TOLL and not level.blocked(), "the Toll Bridge: ten coin and over")
	main.resume()
	level = await _road_card(main, "toll_bridge")
	j.mobility = -100
	var food := j.supplies
	main._ford_below()
	check(j.supplies == maxi(food - JourneyCards.TOLL_LOSS, 0) and not level.blocked(), "or the ford below, and the water gets into the sacks")
	main.free()
	Run.start("warrior", 5)


func _wood_main() -> Node:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.take_contract("fernhollow")
	main.begin_with(HeroKits.companions()[0], 31, false)
	await ticks(2)
	Run.journey.time = Journey.Hour.DAY
	return main


func _test_beast_cards() -> void:
	section("lions, centaurs, a griffon and a House patrol")
	var main: Node = await _grass_main()
	var j := Run.journey
	j.time = Journey.Hour.NIGHT
	var level := await _road_card(main, "lion_pride")
	check(level.blocked() and level.marks.has("pride"), "Lion Pride: the wagon waits at the long grass")
	main._pride()
	await ticks(1)
	var labels: Array = main._pause_menu.buttons.map(func(e: Array) -> String: return e[0])
	check(not labels.any(func(l: String) -> bool: return "leads the wagon past" in l), "by night there's no slipping past the pride")
	main.resume()
	main._fight_threat(false)
	check(level.threat.members.size() == JourneyCards.LIONS and level.threat.members.all(func(m: Fighter) -> bool: return m.id == "lion"), "two lions")
	j.time = Journey.Hour.DAY
	level = await _road_card(main, "lion_pride")
	main._pride()
	await ticks(1)
	labels = main._pause_menu.buttons.map(func(e: Array) -> String: return e[0])
	check(labels.any(func(l: String) -> bool: return "leads the wagon past" in l), "by day one of you can lead the wagon past the sleeping pride")
	main.resume()
	main._slip_past_pride(0)
	check(j.done.has("crossed") and (j.cleared.has("lion_pride") or level.threat != null), "and it works, or wakes them")
	main.resume()
	level = await _road_card(main, "lion_pride")
	j.armor = -100
	var mobility := j.mobility
	var food := j.supplies
	main._defend_wagon()
	check(j.mobility == mobility - 1 and j.supplies == maxi(food - JourneyCards.PRIDE_LOSS, 0), "defending and failing: a horse and 20 Camp Supplies")
	main.resume()
	j.armor = 5
	j.mobility = 5

	level = await _road_card(main, "centaur_herd")
	check(level.blocked(), "Centaur Herd: lances across the road")
	j.supplies = 100
	main._herd()
	await ticks(1)
	main._pause_menu.buttons[0][1].call()
	await ticks(1)
	check(j.supplies == 100 - JourneyCards.CENTAUR_TOLL and not level.blocked(), "a toll of 30 Camp Supplies, and through")
	main.resume()
	level = await _road_card(main, "centaur_herd")
	j.profile = 30
	main._talk_to_herd()
	await ticks(1)
	labels = main._pause_menu.buttons.map(func(e: Array) -> String: return e[0])
	check(j.done.has("driven") and "Fight" in labels and "Be driven off" in labels, "hostile: fight, or be driven off")
	j.supplies = 100
	main._pause_menu.buttons[labels.find("Be driven off")][1].call()
	await ticks(1)
	check(j.supplies == 100 - JourneyCards.CENTAUR_TOLL and main._lose_way, "driven off: the toll gone, and Lost")
	main._lose_way = false
	main.resume()
	level = await _road_card(main, "centaur_herd")
	main._talk_to_herd()
	main.resume()
	main._fight_threat(false)
	check(level.threat.members.size() == JourneyCards.CENTAURS and level.threat.members.all(func(m: Fighter) -> bool: return m.id == "centaur"), "or fight three centaurs")
	j.profile = 3

	level = await _road_card(main, "griffon_hunt")
	j.armor = -100
	mobility = j.mobility
	var crew := j.crew
	main._defend_wagon()
	check(j.mobility == mobility - 1 and j.crew == crew, "Griffon Hunt, defended and failed: a horse carried off, Mobility -1")
	main.resume()
	j.armor = 5
	level = await _road_card(main, "griffon_hunt")
	main._fight_threat(false)
	var griffon: Fighter = level.threat.members[0]
	var hero: Fighter = level.heroes[0]
	griffon.global_position = hero.global_position + Vector3(0, 0, 10)
	check(Wings.flies(griffon), "a griffon flies")
	Wings.fly(griffon, hero, 0.1)
	var hp := griffon.hp
	griffon.take_damage(50.0, hero, "Slash")
	check(Wings.aloft(griffon) and griffon.hp == hp and griffon.collision_layer == 0, "aloft, nothing reaches it")
	griffon.set_meta("wing_t", 0.0)
	griffon.global_position = hero.global_position + Vector3(0, 0, 1)
	Wings.fly(griffon, hero, 0.1)
	check(not Wings.aloft(griffon) and griffon.collision_layer != 0, "it dives, and lands beside its prey")
	griffon.take_damage(griffon.max_hp * 0.3, hero, "Slash")
	check(griffon.hp < hp, "landed, it can be hit")
	Wings.fly(griffon, hero, 0.1)
	check(not Wings.flies(griffon) and not Wings.fly(griffon, hero, 0.1), "a quarter of its health in one landing: a wing breaks, and it fights on the ground")
	j.mobility = 5

	level = await _road_card(main, "house_patrol")
	check(level.blocked() and level.marks.has("patrol"), "House Patrol: a barrier across the road")
	j.profile = -30
	main._patrol()
	check(j.done.has("crossed") and not level.blocked(), "friendly: waved through")
	main.resume()
	level = await _road_card(main, "house_patrol")
	j.profile = 30
	Run.coins = 100
	main._patrol()
	await ticks(1)
	labels = main._pause_menu.buttons.map(func(e: Array) -> String: return e[0])
	check(labels.has("Pay the fine (%d coin)" % JourneyCards.PATROL_FINE) and "Fight" in labels, "hostile: an arrest, a fine or a fight")
	main._pause_menu.buttons[0][1].call()
	await ticks(1)
	check(Run.coins == 100 - JourneyCards.PATROL_FINE and j.done.has("crossed"), "the fine paid")
	main.resume()
	level = await _road_card(main, "house_patrol")
	main._patrol()
	main.resume()
	main._fight_threat(false)
	var soldiers := level.threat.members.filter(func(m: Fighter) -> bool: return m.id == "house_soldier").size()
	check(soldiers == 4 and level.threat.members.size() == 6, "four House Soldiers and two hounds")
	check(int(Run.grudges.get("Oakenhart", 0)) == 1, "and House Oakenhart holds a grudge")
	j.profile = 3
	main.free()
	Run.start("warrior", 5)


func _test_wood_cards() -> void:
	section("the Thing in the Wolfswood, its curse, and a unicorn")
	var main: Node = await _wood_main()
	var j := Run.journey
	j.profile = 2
	var level := await _road_card(main, "thing_in_the_wolfswood")
	check(not level.blocked() and j.profile == 3, "the Thing by day: only watching, Profile +1")
	main.resume()
	j.time = Journey.Hour.NIGHT
	level = await _road_card(main, "thing_in_the_wolfswood")
	check(level.blocked(), "by night it's in the way")
	main._fight_threat(false)
	var wolf: Fighter = level.threat.members[0]
	check(wolf.id == "werewolf" and level.threat.members.size() == 3, "a werewolf and two wolves")
	var hp := wolf.hp
	var hero: Fighter = level.heroes[0]
	wolf.take_damage(10.0, hero, "Slash")
	check(wolf.hp > hp - 10.0, "ordinary blades hardly bite it (%.1f of 10)" % (hp - wolf.hp))
	level = await _road_card(main, "thing_in_the_wolfswood")
	j.armor = -100
	var crew := j.crew
	main._defend_wagon()
	check(j.crew == maxi(crew - JourneyCards.THING_CREW, 0), "defending and failing: two crew")
	main.resume()
	j.armor = 5
	j.time = Journey.Hour.DAY
	# The curse, on hero 0.
	hero = main._level.heroes[0]
	hero.disease = "lycanthropy"
	Run.party[0]["disease"] = "lycanthropy"
	Disease.cure(hero)
	check(hero.disease == "lycanthropy", "Lycanthropy: Tend and Lay on Hands don't cure a curse")
	check(Disease.price("lycanthropy") == Disease.CURSE_PRICE and Disease.price("rat_fever") == Disease.HEALER_PRICE, "the healer can, for a big fee")
	var changes := 0
	for n in 40:
		changes += main._changes(j).size()
	check(changes > 0 and changes < 40, "one night in four the change comes (%d of 40)" % changes)
	# Unicorn: whom it chooses, and leaving when struck.
	main.resume()
	level = await _road_card(main, "unicorn_sighting")
	check(level.unicorn != null and level.marks.has("unicorn"), "Unicorn Sighting: it stands at the spring")
	hero = level.heroes[0]
	hero.disease = "lycanthropy"
	Run.party[0]["disease"] = "lycanthropy"
	hero.hp = hero.max_hp * 0.2
	j.profile = -30
	main._unicorn()
	check(hero.disease == "" and String(Run.party[0].disease) == "" and is_equal_approx(hero.hp, hero.max_hp) and level.unicorn == null and j.done.has("unicorn"),
		"friendly: it heals the cursed hero to full and lifts the curse, then goes")
	main.resume()
	j.profile = 2
	level = await _road_card(main, "unicorn_sighting")
	var horn: Fighter = level.unicorn.members[0]
	Events.hit_resolved.emit(level.heroes[0], horn, 0, horn.global_position)
	check(level.unicorn == null and j.profile == 3 and not horn.visible, "struck: it vanishes, Profile +1")
	main.free()
	Run.start("warrior", 5)


func profile_check(main: Node, j: Journey) -> void:
	var profile := j.profile
	main._banish_seep(0)
	if j.settled.has("bloom_seep"):
		check(j.profile == maxi(profile - 2, 1), "banished: Profile -2")


func _road_card(main: Node, id: String) -> JourneyLevel:
	main.resume()
	Run.journey.deck.push_front(id)
	main._enter_road(Run.journey.draw())
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	return main._level


func _test_partial_rest() -> void:
	section("broken nights and lingering in camp")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.take_contract("fernhollow")
	main.begin_with(HeroKits.companions()[0], 21, false)
	await ticks(2)
	var j := Run.journey
	main.resume()
	main._enter_road("camp")
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	var level: JourneyLevel = main._level
	var hero := level.heroes[0]
	var total := HitDice.total(hero)
	var night := func(hour: int, broken: bool) -> int:
		j.supplies = 300
		var n: Dictionary = j.camp()
		n.found = true
		n.broken = broken
		n.hour = hour
		n.hungry = false
		main._night = n
		main._work = {}
		hero.hp = hero.max_hp * 0.1
		hero.spent["hit_dice"] = total
		hero.exhaustion = 2.0
		return j.supplies
	# Broken early: the supplies back, a short rest.
	var before: int = night.call(2, true)
	var need := int(main._night.need)
	main._after_the_night()
	await ticks(1)
	check(j.supplies == before + need, "broken in the 2nd hour: the night's supplies come back")
	check(hero.hp < hero.max_hp * 0.5 and is_equal_approx(hero.exhaustion, 2.0), "only a short rest: no Hit Dice left to mend it, and no Exhaustion off")
	var screen: MenuScreen = main._ui.get_child(-1)
	check(screen.heading == "Morning" and screen.buttons.size() == 3 and screen.buttons[0][0] == "Break camp: take the road on", "the morning offers the road on, or to linger")
	# Broken late: half the share eaten, health to half, half the Hit Dice back.
	main.resume()
	before = night.call(6, true)
	need = int(main._night.need)
	var each := int(main._night.each)
	main._after_the_night()
	await ticks(1)
	check(j.supplies == before + need - j.needed(each / 2), "broken in the 6th hour: half of each share eaten")
	check(hero.hp >= hero.max_hp * 0.5 - 0.01 and hero.hp < hero.max_hp and is_equal_approx(hero.exhaustion, 2.0), "wounds half mended, Exhaustion stays")
	check(int(hero.spent.get("hit_dice", 0)) < total or hero.hp > hero.max_hp * 0.5 + 0.01, "half the Hit Dice back: still there, or already spent past half health")
	# Lingering after it: the rest they missed.
	var profile := j.profile
	before = j.supplies
	main._linger()
	await ticks(1)
	check(j.profile == maxi(profile - 1, 1) and j.supplies == before - j.needed(j.eats()), "lingering: the supplies again, the Profile down 1")
	check(is_equal_approx(hero.hp, hero.max_hp) and hero.exhaustion < 2.0, "and the proper rest the raid broke")
	screen = main._ui.get_child(-1)
	check(screen.heading == "Lingering" and screen.buttons.size() == 1, "once a night")
	# A watched raid is a short fight: a full rest. Lingering after one heals nothing.
	main.resume()
	night.call(3, false)
	main._after_the_night()
	await ticks(1)
	check(is_equal_approx(hero.hp, hero.max_hp), "the watch saw them coming: the night isn't broken")
	main.resume()
	hero.hp = hero.max_hp * 0.2
	main._linger()
	await ticks(1)
	check(hero.hp < hero.max_hp * 0.5, "one proper rest a day")
	main.resume()
	main.free()
	Run.start("warrior", 5)


func _test_wolfswood() -> void:
	section("walking the Wolfswood")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.take_contract("fernhollow")
	main.begin_with(HeroKits.companions()[0], 21, false)
	await ticks(2)
	var screen: MenuScreen = main._ui.get_child(-1)
	check(screen.heading == "The wagon" and screen.buttons.size() == 7, "the reeve's wagon, with a Quartermaster's post and an Outrider's")
	var j := Run.journey
	j.supplies = 100
	j.now = Journey.Hour.DAY

	var level := await _road_card(main, "wolf_pack")
	check(level.marks.has("wolves") and level.blocked(), "the wolves are in the way")
	level.travel_on()
	await ticks(2)
	check(main._level == level, "the wagon can't go on until you deal with them")
	main._feed_wolves()
	check(j.supplies == 100 - 10 * j.wolves() and j.settled.has("wolf_pack") and not level.blocked(), "fed: 10 Camp Supplies a wolf, and the pack is settled")
	level = await _road_card(main, "wolf_pack")
	check(not level.blocked() and j.done.has("crossed"), "and they don't stop you again")

	j.settled.clear()
	level = await _road_card(main, "wolf_pack")
	var calm := Tension.value
	main._fight_threat(false)
	var pack_size := j.wolves()
	check(level.threat.members.size() == pack_size and level.threat.state == Pack.State.HOSTILE and level.threat.race == "wolf", "fight: %d wolves come down the road" % pack_size)
	check(level.blocked(), "and you can't drive on through them")
	for wolf in level.threat.members.slice(0, ceili(pack_size / 2.0)):
		wolf.take_damage(9999.0, level.heroes[0], "Slash")
	await ticks(4)
	check(level.threat.active_members().is_empty() and j.done.has("fought"), "with half the pack down, the rest run")
	check(j.settled.has("wolf_pack") and not level.blocked(), "beaten, they're settled for the trip")
	check(Tension.value == calm and level.packs.size() == 1, "blood on the road doesn't wake the Bloom, and nothing comes hunting")

	j.settled.clear()
	level = await _road_card(main, "wolf_pack")
	var crew := j.crew
	var mobility := j.mobility
	j.armor = -100
	main._defend_wagon()
	check(j.crew == crew - 1 and j.mobility == mobility - 1 and not j.settled.has("wolf_pack"), "defending and failing costs a crewman and a horse, and settles nothing")
	j.armor = 5
	j.mobility = 100
	level = await _road_card(main, "wolf_pack")
	var profile := j.profile
	main._run_wolves()
	check(j.profile == mini(profile + 1, j.die) and not j.settled.has("wolf_pack") and not level.blocked(), "running works, but loudly")
	j.mobility = -100
	level = await _road_card(main, "wolf_pack")
	main._run_wolves()
	var wagon := level.wagon.global_position
	check(level.threat != null and level.threat.members[0].global_position.distance_to(wagon) < 6.0, "running and failing: they're on you at the wagon")
	j.mobility = 5

	level = await _road_card(main, "deadfall")
	check(level.blocked(), "trees down across the road")
	var watch := Run.watch
	j.done.append("crossed")
	j.cleared.append("deadfall")
	main._stuck("The deadfall", "Eight hours of sawing.")
	check(Run.watch == watch + 1 and not level.blocked(), "the crew saw through it: Stuck")

	level = await _road_card(main, "webbed_hollow")
	main._fight_threat(false)
	check(level.threat.members.size() == 2 and level.threat.race == "spider", "two giant spiders drop out of the canopy")
	for spider in level.threat.members:
		spider.take_damage(9999.0, level.heroes[0], "Slash")
	await ticks(4)
	check(j.settled.has("webbed_hollow"), "dead, they stay dead")

	level = await _road_card(main, "tangled_trails")
	j.posts.guide = 1
	main._pick_path(0)
	check(j.done.has("crossed") and not level.blocked() and j.current() == "tangled_trails", "with a Guide you can't get lost")

	level = await _road_card(main, "crossroads_shrine")
	Run.take_find(["A copper bangle", "Ornaments", "Low"])
	var find: Dictionary = Run.finds[-1]
	level.heroes[0].hp = level.heroes[0].max_hp * 0.5
	level.heroes[0].exhaustion = 2.0
	main._offer_at_shrine(find)
	check(not Run.finds.has(find) and level.heroes[0].hp > level.heroes[0].max_hp * 0.7 and level.heroes[0].exhaustion == 1.0, "an offering heals and rests")
	main.resume()
	main._pray_at_shrine(0)
	check(j.done.has("prayed"), "one prayer a visit")

	level = await _road_card(main, "woodcutters_camp")
	main._woodcutters()
	check(j.done.has("talked"), "the woodcutters talk to you once")

	level = await _road_card(main, "the_grove")
	j.profile = 4
	main.resume()
	main._on_landmark("grove", null)
	main.resume()
	main._sleep()
	check(j.profile == 1 and j.done.has("camped"), "resting in the grove: Profile down by 3")

	main.resume()
	main._enter_road("camp")
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	level = main._level
	level.raid(true)
	check(level.raiders.race == "wolf" and level.raiders.members.size() == 3, "in the woods, wolves find the camp")

	main.resume()
	j.side_offer.clear()
	main._side_path()
	await ticks(1)
	screen = main._ui.get_child(-1)
	check(screen.heading == "A side path" and screen.buttons.size() == 3, "off the road: two paths, or stay on it")
	screen.buttons[0][1].call()
	await ticks(1)
	check(JourneyCards.DATA[j.deck[0]].biome == "Forest" and j.detours[-1].cards[0] == j.deck[0], "the side path is next")
	main.free()
	Run.start("warrior", 5)


func _cellar(tension := 0.0, heard: Array[int] = []) -> CellarLevel:
	Run.start_party(HeroKits.companions(), 71, "fernhollow")
	Run.rumours.assign(heard)
	Tension.reset(tension)
	return await _enter(Run.map.nodes[1]) as CellarLevel


func _put_in(level: FixedLevel, room: int, spot: String, ahead := 0.0) -> void:
	for i in level.heroes.size():
		var hero := level.heroes[i]
		hero.brain.obey(Squad.Order.HOLD, true)
		hero.global_position = level._ground(level._spot(room, spot) * Vector3(0.8 * i, 0, ahead)) + Vector3.UP * 0.05


func _test_cellar() -> void:
	section("Fernhollow's cellar")
	var rooms := Stitcher.fixed(CellarLevel.ROOMS)
	check(rooms.size() == CellarLevel.Room.size() and rooms.size() == CellarLevel.TITLE.size(), "six rooms, each with a name")
	for i in rooms.size():
		for k in range(i + 1, rooms.size()):
			check(not rooms[i].box.grow(-0.2).intersects(rooms[k].box.grow(-0.2)), "%s and %s don't overlap" % [CellarLevel.TITLE[i], CellarLevel.TITLE[k]])
	var level := await _cellar()
	check(level is CellarLevel and level.packs.size() == 4, "rats, farmhands, the ooze and the seed-keeper")
	var nav := level.get_world_3d().navigation_map
	var shrines: Array = level._props.filter(func(p: Interactable) -> bool: return p is Shrine)
	check(shrines.size() == 1 and shrines[0].ritual_only and level._ground(shrines[0].global_position).distance_to(shrines[0].global_position * Vector3(1, 0, 1)) < 0.5,
		"a shrine for the ritual alone, on open floor (%s)" % [shrines.map(func(s: Shrine) -> float: return snappedf(level._ground(s.global_position).distance_to(s.global_position * Vector3(1, 0, 1)), 0.01))])
	for i in level.tiles.size():
		var goal := level._ground(level.tiles[i].box.get_center() + Vector3(1.5, 0, 1.0))
		var path := NavigationServer3D.map_get_path(nav, level.entrance_point(), goal, true)
		check(not path.is_empty() and path[-1].distance_to(goal) < 0.6, "you can walk to %s" % CellarLevel.TITLE[i])
	var household := level.packs[3]
	check(household.members.size() == 3 and household.leader().id == "wenna" and household.will_talk(), "Wenna and two farmhands, and she'll talk")
	Tension.reset(100.0)
	check(household.will_talk(), "even In Bloom")
	Tension.reset(0.0)
	var kinds := level._traps.map(func(t: Trap) -> Trap.Kind: return t.kind)
	check(Trap.Kind.SNARE in kinds and Trap.Kind.SPORES in kinds, "a root snare on the stair, spore pods in the roots")
	var pods: Trap = level._traps[kinds.find(Trap.Kind.SPORES)]
	check(pods.asleep(), "the pods are shut while the Tension is low")

	_put_in(level, CellarLevel.Room.CELLAR, "Bins", 0.5)
	var rats := level.packs[0]
	check(level.feed.can_use(level.heroes[0]), "the rats would take food")
	level.feed.use(level.heroes[0])
	await ticks(2)
	check(rats.state == Pack.State.GONE and rats.active_members().is_empty(), "fed, they go about their business")

	check(not level.door.found and not level.door.can_use(level.heroes[0]), "the vault door is hidden")
	_put_in(level, CellarLevel.Room.ROOTS, "Hidden", 1.4)
	for i in 400:
		await get_tree().physics_frame
		if level.door.found:
			break
	check(level.door.found, "someone unhurried with a light finds it")
	level.door.use(level.heroes[0])
	check(level.door.open and level.info.door_open, "the roots come away")

	_put_in(level, CellarLevel.Room.VAULT, "Heart", 1.0)
	var finds := Run.finds.size()
	Tension.reset(60.0)
	var tension := Tension.value
	level._heart.use(level.heroes[0])
	await ticks(2)
	check(level.banished and level.enemies_left() == 0, "the heart is cut: everything dead lies down, Wenna too")
	check(Run.finds.size() == finds + 1 and Run.finds[-1].type == "Memento Mori", "her ring is yours")
	check(Tension.value < tension - 30.0, "and the air clears")
	level.free()

	var plain := await _cellar()
	var temper: float = plain.packs[3].disposition
	plain.free()
	level = await _cellar(0.0, [0, 2] as Array[int])
	check(level.info.knows_name and level.info.knows_door, "what the tavern said comes with you")
	check(is_equal_approx(level.packs[3].disposition, minf(temper + ParleyLines.KNOWS_HIS_NAME, 100.0)), "called by her name, Wenna listens")
	_put_in(level, CellarLevel.Room.ROOTS, "Hidden", 1.4)
	for i in 120:
		await get_tree().physics_frame
		if level.door.found:
			break
	check(level.door.found, "and knowing where to look, the door is quick to find")
	household = level.packs[3]
	_put_in(level, CellarLevel.Room.VAULT, "Heart", 4.0)
	level.start_parley(household, level.heroes[0])
	household.end_parley("passage")
	check(household.state == Pack.State.PACIFIED and household.active_members().is_empty(), "a bargain: she steps aside")
	var ooze: Fighter = level.packs[2].members[0]
	ooze.take_damage(99999.0, level.heroes[0], "Crush")
	await ticks(2)
	check(Run.finds.any(func(f: Dictionary) -> bool: return f.type == "Stones"), "something glints inside the ooze")
	level.free()
	Tension.reset()

	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.take_contract("fernhollow")
	main.begin_with(HeroKits.companions()[0], 9)
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	var town: TownLevel = main._level
	check(town.town == "Thornwick" and town.marks.has("workshops"), "Fernhollow starts in Thornwick, which has Workshops")
	main._on_town_place("workshops", null)
	await ticks(1)
	check(main._pause_menu.heading == "The Workshops", "where nothing is for sale yet")
	main.resume()
	main._steward()
	await ticks(1)
	check(main._pause_menu.heading == "Reeve Odile Marsh" and main._pause_menu.lines.any(func(l: String) -> bool: return "seed chest" in l), "the reeve offers the job")
	main.resume()
	main._take_job()
	check(Run.job == "taken" and Run.deadline == 15, "15 days to bring the chest home")
	main.free()
	Run.start("warrior", 5)


# --- Sharing a screen ---

func _pad(device: int, button: JoyButton, down: bool) -> void:
	var e := InputEventJoypadButton.new()
	e.device = device
	e.button_index = button
	e.pressed = down
	Input.parse_input_event(e)


func _stick(device: int, axis: JoyAxis, value: float) -> void:
	var e := InputEventJoypadMotion.new()
	e.device = device
	e.axis = axis
	e.axis_value = value
	Input.parse_input_event(e)


func _test_seats() -> void:
	section("seats")
	var first := Seat.new(0)
	var second := Seat.new(1)
	var keys := Seat.new(Seat.KEYBOARD)
	_pad(0, JOY_BUTTON_A, true)
	Input.flush_buffered_events()
	for seat in [first, second, keys]:
		seat.poll()
	check(first.just_pressed("dodge") and first.pressed("dodge"), "a controller's own seat sees its A")
	check(not second.pressed("dodge") and not keys.pressed("dodge"), "nobody else's does")
	first.poll()
	check(first.pressed("dodge") and not first.just_pressed("dodge"), "held is not pressed again")
	_pad(0, JOY_BUTTON_A, false)
	_stick(1, JOY_AXIS_LEFT_X, 1.0)
	Input.flush_buffered_events()
	for seat in [first, second]:
		seat.poll()
	check(second.move_vector().x > 0.9 and first.move_vector() == Vector2.ZERO, "each stick moves its own hero")
	_stick(1, JOY_AXIS_LEFT_X, 0.0)
	var w := InputEventKey.new()
	w.physical_keycode = KEY_W
	w.pressed = true
	Input.parse_input_event(w)
	Input.flush_buffered_events()
	keys.poll()
	first.poll()
	check(keys.move_vector().y < -0.9 and first.move_vector() == Vector2.ZERO, "W is the keyboard's alone")
	check(keys.label("dodge") == "Space" and first.label("dodge") == "A", "prompts name each player's own buttons")
	var up := w.duplicate() as InputEventKey
	up.pressed = false
	Input.parse_input_event(up)
	# Sharing a screen, only the host's controller drives the menus.
	Controls.set_seats([0, 1])
	check(Controls.sharing() and Controls.seats[1].device == 1, "two seats, one a controller each")
	_pad(1, JOY_BUTTON_A, true)
	Input.flush_buffered_events()
	check(not Input.is_action_pressed("ui_accept") and not Input.is_action_pressed("dodge"), "a guest's A doesn't press the host's menus")
	_pad(1, JOY_BUTTON_A, false)
	_pad(0, JOY_BUTTON_A, true)
	Input.flush_buffered_events()
	check(Input.is_action_pressed("ui_accept"), "the host's does")
	_pad(0, JOY_BUTTON_A, false)
	Controls.hand_menus_to(1)
	_pad(1, JOY_BUTTON_A, true)
	Input.flush_buffered_events()
	check(Input.is_action_pressed("ui_accept"), "handed over to choose a hero, the guest's does")
	_pad(1, JOY_BUTTON_A, false)
	Controls.set_seats([0])
	check(not Controls.sharing() and Controls.seats[0].device == Seat.ANY, "one player alone plays on anything")
	_pad(3, JOY_BUTTON_A, true)
	Input.flush_buffered_events()
	check(Input.is_action_pressed("ui_accept"), "and any controller drives the menus again")
	_pad(3, JOY_BUTTON_A, false)
	Input.flush_buffered_events()
	Controls.set_seats([])
	# Each player's own hero leads the party, in seat order; companions fill it out.
	var mine := HeroKits.companions()
	var chosen: Array[CharacterSheet] = [mine[2], mine[0]]
	var party := HeroKits.fill_party_with(chosen)
	var names := party.map(func(c: CharacterSheet) -> String: return c.name)
	check(party.size() == HeroKits.PARTY_SIZE and party[0] == mine[2] and party[1] == mine[0], "the players' heroes come first")
	check(names.all(func(n: String) -> bool: return names.count(n) == 1), "and nobody is in it twice")
	# Each player chooses in turn, on their own controller, then the run starts with both.
	Controls.set_seats([Seat.KEYBOARD, 0])
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.take_contract("")
	await ticks(2)
	var menu: MenuScreen = main._ui.get_child(0)
	check(menu.heading == "Player 1: who are you?", "player 1 chooses first")
	main._picked(mine[1])
	await ticks(2)
	menu = main._ui.get_child(0)
	check(menu.heading == "Player 2: who are you?" and menu.lines[0].begins_with("Controller 1"), "then player 2, on their controller")
	check(not menu.buttons.any(func(b: Array) -> bool: return str(b[0]).begins_with(mine[1].name)), "and can't take player 1's hero")
	main._unpick()
	await ticks(2)
	check(main._ui.get_child(0).heading == "Player 1: who are you?", "back lets player 1 choose again")
	main._picked(mine[1])
	await ticks(2)
	main._picked(mine[3])
	await ticks(2)
	check(Run.party.size() == 4 and Run.party[0].data.name == mine[1].name and Run.party[1].data.name == mine[3].name, "the run starts with both players' heroes first")
	main.free()
	# Online, each guest's player chooses after the players here, one at a time. One who leaves it to a
	# companion still holds their place, so the next one's hero lands on the next one's seat.
	Controls.set_seats([])
	Controls.set_remote_seats(77, 2)
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.take_contract("")
	await ticks(2)
	main._picked(mine[1])
	await ticks(2)
	check(main._ui.get_child(0).heading == "Player 2 chooses", "then the first online player chooses, over there")
	main._on_hero_chosen(77, 1, mine[3].to_dict())
	check(main._asking == 0, "an answer out of turn is ignored")
	main._on_hero_chosen(77, 0, {})
	await ticks(2)
	check(main._ui.get_child(0).heading == "Player 3 chooses", "one left it to a companion: the next one chooses")
	main._on_hero_chosen(77, 1, mine[3].to_dict())
	await ticks(2)
	check(main._asking == -1 and Run.party.size() == 4 and Run.party[0].data.name == mine[1].name and Run.party[2].data.name == mine[3].name,
		"the run starts with each online player's hero on their own seat")
	check(Run.party.map(func(m: Dictionary) -> String: return m.data.name).count(Run.party[1].data.name) == 1, "and the companion between them is nobody else")
	main.free()
	Controls.set_remote_seats(77, 0)
	Controls.set_seats([])


func _coop_level(seats: Array[int]) -> NodeLevel:
	Controls.set_seats(seats)
	Run.start_party(HeroKits.fill_party(HeroKits.companions()[0]), 31)
	var level := NodeLevel.new()
	level.setup({"id": 1, "name": "Test", "kind": "den", "seed": 31, "chain": 3, "threat": 2, "race": "goblin", "shrine": false})
	add_child(level)
	while not level.ready_to_play:
		await get_tree().physics_frame
	return level


func _test_coop_level() -> void:
	section("sharing a screen")
	var level := await _coop_level([Seat.KEYBOARD, 0, 1])
	var p := level.players
	check(p.size() == 3 and level.player == p[0], "a controller for each seat, the host first")
	check(p[0].fighter == level.heroes[0] and p[1].fighter == level.heroes[1] and p[2].fighter == level.heroes[2], "each takes their own hero")
	check(p.all(func(c: PlayerController) -> bool: return not c.fighter.brain.active), "none of them are left to the AI")
	check(level.squad.members() == ([level.heroes[3]] as Array[Fighter]), "orders go to the one hero nobody holds")
	check(level.heroes[3].brain.leader == p[0].fighter, "who follows the host")
	check(p[1].seat.device == 0 and p[2].seat.device == 1 and p[1].camera.seat == p[1].seat, "each with their own controller, rumble and all")
	level.swap_hero(p[1])
	check(p[1].fighter == level.heroes[3] and level.heroes[1].brain.active, "swapping takes the free hero, and hands yours to the AI")
	level.swap_hero(p[1])
	check(p[1].fighter == level.heroes[1], "and never a hero another player holds")
	# The split screen: a pane each, with its own camera and HUD.
	var split := SplitScreen.new()
	split.level = level
	add_child(split)
	await ticks(3)
	check(split.huds.size() == 3 and split.huds[1].player == p[1], "three panes, each with its player's HUD")
	check(p.all(func(c: PlayerController) -> bool: return c.camera.camera.get_viewport() is SubViewport and c.camera.camera.is_current()),
		"every camera draws into its own pane")
	var views := p.map(func(c: PlayerController) -> Viewport: return c.camera.camera.get_viewport())
	check(views[0] != views[1] and views[1] != views[2] and views[0].world_3d == null and views[0].find_world_3d() == get_viewport().find_world_3d(), "one world, seen three ways")
	# Fall, and you take whoever is free; with nobody free, you watch.
	level.heroes[1]._die()
	await ticks(2)
	check(p[1].fighter == level.heroes[3] and p[1].watching == null, "a dead hero's player takes the free one")
	level.heroes[3]._die()
	await ticks(2)
	check(p[1].watching != null and p[1].watching != level.heroes[3] and p[1].prompt.begins_with("Watching"), "with nobody free, they watch the others")
	var was := p[1].watching
	p[1].seat._now = {"swap_hero": true}
	p[1].seat._was = {}
	p[1]._watch(1.0 / 60.0)
	check(p[1].watching != was, "and swap moves on to someone else")
	check(level.squad.members().is_empty(), "nobody is left for orders")
	# The host falls too: the AI would follow whoever is still on their feet.
	level._update_leaders()
	check(level.heroes[2].brain.leader == p[0].fighter, "the host still leads")
	split.free()
	level.free()
	Controls.set_seats([])
	check(Controls.seats.size() == 1, "back to one player")


func _test_roster_news() -> void:
	section("a guest's heroes come home")
	var mine: CharacterSheet = HeroKits.companions()[3]
	mine.id = "news-test-mine"
	mine.name = "Tobin Testwell"
	var doomed: CharacterSheet = HeroKits.companions()[2]
	doomed.id = "news-test-doomed"
	doomed.name = "Ada Doomed"
	Roster.add(mine)
	Roster.add(doomed)
	var back := CharacterSheet.from_dict(mine.to_dict())
	back.exp = 450
	var stranger: CharacterSheet = HeroKits.companions()[1]
	stranger.id = "news-test-not-mine"
	Net.apply_roster_news([back.to_dict(), stranger.to_dict()], ["news-test-doomed", "news-test-never-here"])
	var kept := Roster.all().filter(func(s: CharacterSheet) -> bool: return s.id == "news-test-mine")
	check(kept.size() == 1 and kept[0].exp == 450, "a hero of ours comes back as they came out")
	check(not Roster.has("news-test-doomed"), "one dead for good is struck off")
	check(not Roster.has("news-test-not-mine"), "someone else's hero isn't added to our roster")
	Roster.remove("news-test-mine")


func _test_guest_pools() -> void:
	section("a guest's HUD sees their hero's pools")
	var host := Fighter.new()
	host.shield_guard = 12.5
	host.mana_dice = 4
	host.mana_sides = 6
	host.mana_tapped = 1
	host.spent = {"mana_corrupt": 1, "exploits": 2, "arcane_ward": 9.0}
	var guest := Fighter.new()
	guest.mana_dice = 4
	Net.apply_pools(guest, Net.pools(host))
	check(is_equal_approx(guest.shield_guard, 12.5), "the shield's guard as the host has it, not full")
	check(guest.mana_sides == 6 and Spells.ready_dice(guest) == 2 and Spells.corrupt(guest) == 1, "mana: spent and Corrupt dice show")
	check(int(guest.spent.get("exploits", 0)) == 2 and is_equal_approx(ArcanePaths.ward_left(guest), 9.0), "and the class's spent dice and ward")
	host.spent["exploits"] = 3
	check(int(guest.spent.get("exploits", 0)) == 2, "a copy, not the host's own")
	Net.apply_pools(guest, [])
	check(is_equal_approx(guest.shield_guard, 12.5), "an empty row (nobody driven) changes nothing")
	host.free()
	guest.free()


func _test_coop_changes() -> void:
	section("joining, leaving and dropping out")
	var level := await _coop_level([Seat.KEYBOARD, 0, 1])
	var split := SplitScreen.new()
	split.level = level
	add_child(split)
	await ticks(3)
	var p := level.players.duplicate()
	var second: Fighter = p[1].fighter
	# A controller drops out: the AI has its hero until it's back.
	Controls._on_joy_connection(0, false)
	await ticks(2)
	check(p[1].away and second.brain.active and level.driver(second) == null, "a dropped controller's hero goes to the AI")
	check(second in level.squad.members() and p[1].prompt.contains("disconnected"), "takes orders, and the pane says why")
	second.global_position = p[0].fighter.global_position + Vector3(1, 0, 0)
	level.heroes[3]._die()
	await ticks(2)
	check(p[1].away and p[1].fighter == second, "nobody's death drags an absent player back in")
	Controls._on_joy_connection(0, true)
	await ticks(2)
	check(not p[1].away and p[1].fighter == second and not second.brain.active, "back again, they have their own hero back")
	# Mid-run: the keyboard leaves, controller 2 stays, controller 3 joins.
	Controls.set_seats([1, 0, 2])
	level.reseat()
	split.rebuild()
	await ticks(3)
	var q := level.players
	check(q.size() == 3 and q[0] == p[2] and q[1] == p[1] and level.player == p[2], "whoever stays keeps their place, and the first seat hosts")
	check(not is_instance_valid(p[0]) or p[0].is_queued_for_deletion(), "the one who left is gone")
	check(q[2].fighter == level.heroes[0] and q[2].seat.device == 2, "the newcomer takes the hero they left")
	await ticks(2)
	check(split.huds.size() == 3 and q.all(func(c: PlayerController) -> bool: return c.camera.camera.get_viewport() is SubViewport and c.camera.camera.is_current()),
		"the panes are rebuilt, a camera in each")
	Controls.set_seats([1, 0])
	level.reseat()
	split.rebuild()
	await ticks(2)
	check(level.players.size() == 2 and level.heroes[0].brain.active and level.heroes[0] in level.squad.members(), "someone leaves, and their hero fights on under the AI")
	# Down to one: back to the whole screen.
	Controls.set_seats([])
	level.reseat()
	split.dissolve()
	await ticks(2)
	check(level.players.size() == 1 and level.player.seat.device == Seat.ANY and level.player.fighter == p[2].fighter, "alone again, the host plays on with their hero")
	check(level.player.camera.camera.get_viewport() == get_viewport() and level.player.camera.camera.is_current(), "on the whole screen")
	level.free()



# --- Growth: heroes kept between runs, Experience, levels ---

func _test_growth() -> void:
	print("== growth")
	var mates := HeroKits.companions()
	var hero := mates[1]
	Roster.add(hero)
	check(not hero.id.is_empty() and Roster.has(hero.id), "a saved hero has an id")
	# A run: they earn, pick something up, and come home.
	var party: Array[CharacterSheet] = [hero]
	Run.start_party(HeroKits.fill_party_with(party), 31)
	check(Run.party[0].exp == 0 and Run.party[0].data.sheet.id == hero.id, "the run starts from the saved hero")
	check(Run.earn(30, "a place") == Run.EXP_CAP and Run.earn(5, "a place") == 0, "a place gives Experience up to its cap, and no more")
	check(Run.earn(4, "another place") == 4 and Run.party[0].exp == Run.EXP_CAP + 4 and Run.party[1].exp == Run.EXP_CAP + 4, "everyone in the party earns it")
	Run.party[3].alive = false
	Run.earn(2, "a third place")
	check(Run.party[3].exp == Run.EXP_CAP + 4, "except the dead")
	Run.party[0].case.stow(Items.treasure(["a silver comb", "Luxuries", "Good"]))
	Run.party[0].deaths = 2
	Run.settle_roster()
	var back: CharacterSheet = Roster.all().filter(func(s: CharacterSheet) -> bool: return s.id == hero.id)[0]
	check(back.exp == Run.EXP_CAP + 6 and back.deaths == 2 and not back.kit.is_empty(), "home: the roster has their Experience, deaths and pack")
	var again: Array[CharacterSheet] = [back]
	Run.start_party(HeroKits.fill_party_with(again), 32)
	check(Run.party[0].exp == back.exp and Run.party[0].deaths == 2, "the next run starts where they left off")
	check(Run.party[0].case.items().any(func(i: Dictionary) -> bool: return Items.name_of(i) == "a silver comb"), "with what they carried")
	Run.party[0].alive = false
	Run.settle_roster()
	check(not Roster.has(hero.id), "dead and not raised: gone from the roster for good")
	Roster.add(back)
	Run.start_party(HeroKits.fill_party_with(again), 33)
	Run.party[0].lost = true
	Run.settle_roster()
	check(not Roster.has(back.id), "and so are the lost")

	# Levels.
	check(CharacterSheet.exp_for(2) == 100 and CharacterSheet.exp_for(3) == 300 and CharacterSheet.exp_for(5) == 1000, "levels cost Milestones equal to the level before")
	var sheet := HeroKits.companions()[2]
	sheet.exp = 650
	check(sheet.ready_level() == 4 and sheet.training_cost() == 20 * 2 + 20 * 3 + 20 * 4, "650 Experience: training to level 4, for 180 coin")
	sheet.exp = 5000
	check(sheet.ready_level() == CharacterSheet.MAX_LEVEL, "and never past level 5")
	var hp := sheet.max_hp()
	check(sheet.gain_level(4) == maxi(4 + sheet.value("CON"), 1) and sheet.max_hp() == hp + sheet.hp_gained[0] and sheet.level == 2, "a level adds a Hit Die and CON to HP")
	check(CharacterSheet.from_dict(sheet.to_dict()).max_hp() == sheet.max_hp(), "and it's saved")
	sheet.at_level(3)
	check(HeroKits.features(sheet).sneak_attack == 3.5 * 2 * HeroKits.HP_SCALE, "a level 3 Rogue's Sneak Attack is 2d6")
	check(sheet.gear_tier("arsenal") == 2 and sheet.gear_tier("armory") == 1, "and their Arsenal is Adept, their Armory still Trained")
	var priest := HeroKits.companions()[0]
	priest.at_level(5)
	check(priest.gear_tier("arsenal") == 1 and HeroKits.features(priest).divine_healer > HeroKits.FEATURES.Cleric.divine_healer, "a Cleric's gear stays Simple; their healing grows at 5")
	var skill: String = sheet.picks[0]
	var tier := sheet.skill_tier(skill)
	sheet.advances.append(skill)
	check(sheet.skill_tier(skill) == tier + 1, "a Skill Advance steps a skill up a tier")
	var dice := Journey.bonus_dice(HeroKits.fighter_data(sheet), skill)
	check(dice.has([4, 6, 8][tier]), "and its die grows (%s)" % str(dice))
	# Companions come at the players' level.
	var veteran := HeroKits.companions()[1]
	veteran.at_level(3)
	var lead: Array[CharacterSheet] = [veteran]
	var with := HeroKits.fill_party_with(lead)
	check(with.slice(1).all(func(s: CharacterSheet) -> bool: return s.level == 3 and s.max_hp() > CharacterSheet.from_dict({"name": s.name, "heritage": s.heritage,
		"origin": s.origin, "job": s.job, "spent": s.spent, "picks": s.picks}).max_hp()), "companions come along at the party's level")


func _test_dice() -> void:
	print("== dice")
	Run.start_party(HeroKits.fill_party(HeroKits.companions()[0]), 31)
	Journey.pending.clear()
	var j := Journey.out_to("barrow", 31)
	var result := await j.hero_test(0, "INT (Medicine)", 12, true)
	check(Journey.pending.size() == 1, "a check leaves its roll for the tray")
	var roll: Dictionary = Journey.pending[0]
	var sum: int = roll.flat
	var d20s := 0
	for die: Array in roll.dice:
		if die[0] == 20:
			d20s += 1
		if die[2]:
			sum += signi(die[0]) * int(die[1])
	check(d20s == 2 and roll.dice.filter(func(d: Array) -> bool: return d[0] == 20 and d[2]).size() == 1, "with advantage, two d20s and one kept")
	check(sum == roll.total and roll.total == result[1] and roll.dc == 12, "the dice add up to the total (%d)" % roll.total)
	j.mobility_test(13)
	check(Journey.pending[1].flat == j.mobility and Journey.pending[1].label.contains("Mobility"), "the wagon's tests show its number")
	for sides in [4, 6, 8, 10, 12, 20]:
		var shape := DiceTray._shape(sides)
		check(shape.faces.size() >= sides and shape.rest > 0.0, "a d%d has a shape (%d faces)" % [sides, shape.faces.size()])
	var tray := DiceTray.show_pending(self)
	check(tray != null and Journey.pending.is_empty() and tray.rolls.size() == 2, "the tray takes what's waiting")
	await ticks(2)
	check(DiceTray.up == 1, "and while it's up, menus don't take Back")
	await ticks(260)
	check(tray._settled, "the dice come to rest")
	for die: Dictionary in tray._dice:
		var body: Node3D = die.body
		check(absf(body.position.x) <= DiceTray.TRAY.x / 2 and absf(body.position.z) <= DiceTray.TRAY.y / 2 and (die.label as Label3D).visible, "inside the tray, numbers showing")
	tray.free()
	check(DiceTray.up == 0, "gone")


func _test_training() -> void:
	print("== training")
	var mates := HeroKits.companions()
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	Run.start_party(HeroKits.fill_party(mates[1]), 31, "barrow", true)
	Run.coins = 500
	main.enter_town()
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	check(main._level.marks.has("train"), "the inn's back yard is for training")
	Run.party[0].exp = 650
	Run.party[1].exp = 40
	var day := Run.day()
	main._train()
	await ticks(1)
	var menu: MenuScreen = main._pause_menu
	check(menu.heading == "Training" and menu.buttons.any(func(b: Array) -> bool: return str(b[0]).contains("level 1 to 4 (180 coin)")), "who can train, and for how much")
	check(menu.buttons.any(func(b: Array) -> bool: return str(b[0]).contains("60 Experience to level 2")), "and who needs more Experience")
	Journey.pending.clear()
	main._do_training([0])
	await ticks(2)
	check(Run.coins == 320 and Run.day() == day + 5, "5 days and 180 coin")
	check(Journey.pending.is_empty() and main._ui.get_children().any(func(c: Node) -> bool: return c is DiceTray), "the Hit Dice roll out in the tray")
	check(main._sheet_of(0).level == 4 and main._sheet_of(0).hp_gained.size() == 3, "three levels gained")
	check(Run.party[0].hp == Run.party[0].data.hp and Run.party[0].data.level == 4, "and their numbers follow")
	menu = main._pause_menu
	# A Paladin's levels come first: a Fighting Style, then cantrips and spells.
	var asked: Array[String] = []
	for k in 12:
		if menu.heading.ends_with("Improvement"):
			break
		asked.append(menu.heading)
		menu.buttons[0][1].call()
		await ticks(2)
		menu = main._pause_menu
	var grown: CharacterSheet = main._sheet_of(0)
	check(grown.job != "Paladin" or (asked[0].ends_with("Fighting Style") and grown.style in Spells.STYLES
		and grown.chosen_spells(true).size() == 2 and grown.chosen_spells(false).size() == 2 and "searing_smite" in grown.spells),
		"a Paladin chooses a Style, two cantrips and two spells, and the Oath's Searing Smite makes three (%s)" % str(asked))
	check(menu.heading.ends_with("Improvement"), "level 4 brings an Improvement")
	for c in main._ui.get_children():
		if c is DiceTray:
			c.free()
	var str_before: int = main._sheet_of(0).score("STR")
	var advances: int = main._sheet_of(0).advances.size()
	check(str(menu.buttons[0][0]) == "A Talent" and str(menu.buttons[1][0]) == "A Skill Advance", "a Talent, a Skill Advance or a gear step")
	menu.buttons[0][1].call()  # a Talent
	await ticks(2)
	check(str(main._pause_menu.buttons[0][0]).begins_with("Attribute Score Increase"), "the Talents open to them")
	main._pause_menu.buttons[0][1].call()  # Attribute Score Increase
	await ticks(2)
	main._pause_menu.buttons[0][1].call()  # +2 and +1
	await ticks(2)
	main._pause_menu.buttons[0][1].call()  # STR
	await ticks(2)
	main._pause_menu.buttons[0][1].call()  # the next one along
	await ticks(2)
	check(main._pause_menu.heading.ends_with("Improvement"), "then the second pick")
	main._pause_menu.buttons[1][1].call()  # a Skill Advance
	await ticks(2)
	main._pause_menu.buttons[0][1].call()
	await ticks(2)
	var after: CharacterSheet = main._sheet_of(0)
	check(after.score("STR") == mini(str_before + 2, 20) and after.bonus.size() == 2 and after.talents.size() == 1
		and after.advances.size() == advances + 1 and after.improved.size() == 2, "+2 STR and +1 to another, and a skill up a tier (%s)" % str(after.bonus))
	check(main._pause_menu.heading == "Training" and main._pause_menu.lines.size() >= 3, "then what came of it")
	main.free()


func _test_gear() -> void:
	section("gear")
	check(is_equal_approx(Catalog.average({"damage": "1d4 + 1 Pierce or Slash"}), 3.5) and is_equal_approx(Catalog.average({"damage": "2d6 Slash"}), 7.0), "average damage off the dice")
	var plate := Items.info("Full Plate")
	var tower := Items.info("Tower Shield")
	var longsword := Items.info("Longsword")
	check(plate.slots == ["body"] and plate.armour == "body" and tower.slots == ["off"] and tower.armour == "shield", "catalogue armour goes on the body, shields on the arm")
	check("main" in longsword.slots and longsword.armour == "" and Items.info("Twin Sabres").slots.has("off"), "weapons in hand, light ones in either")
	check(Items.info("Oath Tabard").slots.is_empty() and Items.info("Nothing at all").slots.is_empty(), "kit odds and ends are carried")
	check(Catalog.shield_size(Catalog.entry("Heater Shield", "Paladin")) == "Small" and Catalog.shield_size(Catalog.entry("Clipeus", "Fighter")) == "Medium"
		and Catalog.shield_size(Catalog.entry("Tower Shield", "Paladin")) == "Large", "small, medium and large shields")
	var tamsin: CharacterSheet = HeroKits.companions()[1]
	var ysolde: CharacterSheet = HeroKits.companions()[3]
	check(tamsin.can_use("Arming Sword") and not tamsin.can_use("Longsword"), "a level 1 Paladin has Simple arms, not Advanced")
	check(not tamsin.can_use("Rapier") and not ysolde.can_use("Splint") and ysolde.can_use("Oath Tabard"), "another calling's gear is out; what's in no catalogue isn't")
	var trained := CharacterSheet.from_dict(tamsin.to_dict())
	trained.at_level(3)
	check(trained.can_use("Longsword") and trained.can_use("Full Plate") and not trained.can_use("Rapier"), "level 3 opens the Paladin's Advanced arms and armour")
	check(Catalog.refusal("Longsword", tamsin.proficiency()).contains("level 3") and Catalog.refusal("Rapier", tamsin.proficiency()).contains("Paladin"), "and says why not")
	var case := Backpack.for_hero(HeroKits.fighter_data(tamsin))
	var blade := Items.gear("Longsword")
	case.stow(blade)
	check(case.wear(blade, "main") == blade and case.in_slot("main") == "Arming Sword", "the pack won't put on what they aren't trained in")
	case.proficiency = trained.proficiency()
	check(case.wear(blade, "main").get("name") == "Arming Sword" and case.in_slot("main") == "Longsword", "trained, it goes on")
	var member := {"data": HeroKits.fighter_data(tamsin), "case": case}
	var kit := HeroKits.dressed({"data": member.data, "case": Backpack.for_hero(member.data)})
	var heavy := HeroKits.dressed(member)
	check(kit.hand.damage == 1.0 and kit.hand.windup == 1.0 and kit.hand.block == 1.0, "the kit weapon is the yardstick")
	check(heavy.hand.damage > 1.2 and heavy.hand.windup > 1.0, "a Heavy longsword hits harder and swings slower (%.2f, %.2f)" % [heavy.hand.damage, heavy.hand.windup])
	var rapier := Catalog.hand(Catalog.entry("Rapier", "Fighter"), Catalog.entry("Spatha", "Fighter"))
	check(rapier.windup < 1.0 and rapier.block < 1.0 and rapier.damage < 1.0, "a Light, Defensive rapier: quicker, cheaper to block with, lighter blows")
	check(kit.shield.size == "Small" and is_equal_approx(kit.armor, HeroKits.fighter_data(tamsin).armor), "the kit's shield and armour")
	case.remove(case.worn.body)
	check(HeroKits.dressed(member).armor < kit.armor, "armour off, less turned")
	case.stow(Items.gear("Tower Shield"))
	var held_shield: Dictionary = case.worn.off
	case.remove(held_shield)
	case.wear(case.items().filter(func(i: Dictionary) -> bool: return i.name == "Tower Shield")[0], "off")
	check(HeroKits.dressed(member).shield.size == "Large", "a tower shield is large")
	check(tamsin.defense_bonus([]) < tamsin.defense_bonus() and tamsin.defense_bonus(["Splint"]) < tamsin.defense_bonus(), "defence from what's worn")
	var sale := Catalog.for_sale(["Paladin"]).map(func(p: Dictionary) -> String: return p.name)
	check("Longsword" in sale and "Arming Sword" in sale and not "Rapier" in sale, "the outfitter keeps a calling's Simple and Advanced pieces")
	check(Catalog.for_sale(["Paladin", "Cleric"]).all(func(p: Dictionary) -> bool: return Catalog.tier(p.entry) <= Catalog.SOLD_UP_TO), "nothing Elite")
	var saved := Backpack.from_net(case.to_net())
	check(saved.proficiency == case.proficiency, "what they're trained for travels with the pack")


func _test_shield() -> void:
	section("the shield's guard")
	var tamsin: CharacterSheet = HeroKits.companions()[1]
	var arena := _arena()
	var hero := Fighter.spawn("paladin", HeroKits.fighter_data(tamsin), Fighter.Faction.PARTY)
	var orc := Fighter.spawn("orc_raider", Enemies.data("orc_raider"), Fighter.Faction.DENIZEN)
	arena.add_child(hero)
	arena.add_child(orc)
	hero.global_position = Vector3(0, 0.02, 0)
	orc.global_position = Vector3(0, 0.02, -1.8)
	orc.rotation.y = PI
	hero.target = orc
	orc.target = hero
	await ticks(2)
	check(hero.shield.size == "Small" and hero.shield_guard == float(hero.shield.capacity), "a Paladin's heater shield, its guard full")
	hero.guard = Dir.LEFT
	check(hero.shield_sides() == ([Dir.LOW, Dir.LEFT] as Array[int]), "small: low and the guard's side")
	hero.put_on({"shield": Catalog.shield_guard(Catalog.entry("Clipeus", "Fighter"))})
	check(not Dir.RIGHT in hero.shield_sides() and hero.shield_sides().size() == 3, "medium: all but across from the guard")
	hero.guard = Dir.TOP
	check(Dir.LOW in hero.shield_sides() and not Dir.RIGHT in hero.shield_sides(), "and never low: a high guard drops the right")
	hero.put_on({"shield": Catalog.shield_guard(Catalog.entry("Tower Shield", "Paladin"))})
	check(hero.shield_sides().size() == 4, "large: all four")
	hero.put_on({"shield": Catalog.shield_guard(Catalog.entry("Heater Shield", "Paladin"))})
	hero.guard = Dir.LEFT
	hero.intent.shield = true
	await ticks(2)
	check(hero.has_effect("shield_up"), "held, the shield is up")
	var hp := hero.hp
	var stamina := hero.stamina
	var full := hero.shield_guard
	check(hero.receive_attack(orc, Attack.from_weapon(orc.weapon, Dir.LOW, false)) == Fighter.Result.BLOCKED and hero.hp == hp, "a low blow is caught on the shield, the guard left")
	check(hero.shield_guard < full and hero.stamina == stamina, "it chips the shield's guard, not stamina")
	check(hero.receive_attack(orc, Attack.from_weapon(orc.weapon, Dir.LEFT, false)) == Fighter.Result.HIT and hero.hp < hp, "a small shield leaves the far side open")
	hero._enter(Fighter.State.FREE)  # over the stagger from that hit
	hero.intent.shield = true
	await ticks(2)
	hero.shield_guard = 1.0
	check(hero.receive_attack(orc, Attack.from_weapon(orc.weapon, Dir.LOW, false)) == Fighter.Result.GUARD_BROKEN, "emptied, the guard breaks")
	check(hero.state == Fighter.State.STAGGER and not hero.has_effect("shield_up"), "and the arm is jarred, as if parried")
	hero._tick_timers(1.0)
	check(hero.shield_guard == 0.0, "a broken guard waits before it comes back")
	hero._tick_timers(Fighter.SHIELD_MENDS)
	check(hero.shield_guard > 0.0, "then it comes back on its own")
	hero.intent.shield = false
	hero._enter(Fighter.State.FREE)
	hero._chain = 0
	hero.begin_attack(false)
	var plain := [hero.attack.damage, hero.attack.windup]
	hero._enter(Fighter.State.FREE)
	hero._chain = 0
	hero.put_on({"hand": {"damage": 1.5, "windup": 1.2, "block": 1.0}})
	hero.begin_attack(false)
	check(is_equal_approx(hero.attack.damage, plain[0] * 1.5) and is_equal_approx(hero.attack.windup, plain[1] * 1.2), "the weapon in hand sets the blow")
	arena.free()


func _test_ai_shield() -> void:
	section("companions raise their shields")
	get_tree().paused = false
	var arena := _arena()
	var hero := Fighter.spawn("paladin", HeroKits.fighter_data(HeroKits.companions()[1]), Fighter.Faction.PARTY)
	var orc := Fighter.spawn("orc_raider", Enemies.data("orc_raider"), Fighter.Faction.DENIZEN)
	arena.add_child(hero)
	arena.add_child(orc)
	hero.global_position = Vector3(0, 0.02, 0)
	orc.global_position = Vector3(0, 0.02, -1.8)
	orc.rotation.y = PI
	await ticks(2)
	var brain := AllyBrain.new(hero, null)
	brain._raise_shield(0.1)
	check(not hero.intent.shield, "nothing coming: the shield stays down")
	orc.attack = Attack.from_weapon(orc.weapon, Dir.TOP, true)
	orc._enter(Fighter.State.WINDUP)
	brain._raise_shield(0.1)
	check(hero.intent.shield, "a blow wound up at them: up it goes")
	hero.intent.shield = false
	hero.intent.light = true
	brain._raise_shield(0.1)
	check(not hero.intent.shield, "but not when they want to swing")
	hero.intent.light = false
	hero.shield_guard = float(hero.shield.capacity) * 0.1
	brain._raise_shield(0.1)
	check(not hero.intent.shield, "nor with the guard nearly spent")
	hero.shield_guard = float(hero.shield.capacity)
	orc._enter(Fighter.State.FREE)
	orc.global_position = Vector3(0, 0.02, -7.0)
	brain._shield_for = 0.0
	orc.target = hero
	Projectile.launch(orc, {"speed": 20.0, "color": Color.WHITE, "damage": 1.0, "stagger": 0.1})
	brain._raise_shield(0.1)
	check(hero.intent.shield, "and against a shot coming at them")
	brain.free()
	arena.free()


func _test_ranged_in_hand() -> void:
	section("Ranged and Thrown weapons in hand")
	var shortbow := Thrown.shots(Catalog.entry("Shortbow", "Rogue"))
	var bow: Dictionary = Weapons.DATA.war_bow.ranged
	check(is_equal_approx(shortbow.light.damage, bow.light.damage) and shortbow.range > 20.0, "a Shortbow shoots as the Ranger's bow always has (%.0f m)" % shortbow.range)
	check(Thrown.shots(Catalog.entry("Longbow", "Ranger")).light.damage > shortbow.light.damage and Thrown.shots(Catalog.entry("Longbow", "Ranger")).range > shortbow.range, "a Longbow harder and further")
	check(Thrown.shots(Catalog.entry("Cranequin", "Fighter")).light.windup > Weapons.DATA.light_crossbow.ranged.light.windup, "Slow Loading winds up slower")
	check(Thrown.shots(Catalog.entry("Spatha", "Fighter")).is_empty() and Thrown.ready_move(Catalog.entry("Sling", "Cleric")) == "draw_sling", "a sword doesn't shoot; a sling has Ready Sling")
	check(Thrown.thrown_average(Catalog.entry("Pilum", "Fighter")) == 5.5, "a Pilum throws as a d10")
	var fighter := _fighter(1)
	check("draw_crossbow" in HeroKits.fighter_moves(fighter, "Cranequin").abilities and "throw_weapon" in HeroKits.fighter_moves(fighter, "Javelin").abilities
		and not "throw_weapon" in HeroKits.fighter_moves(fighter, "Spatha").abilities, "the hand gives the buttons")
	check(not "throw_weapon" in HeroKits.rogue_moves(_rogue(1), ["throw_dagger"] as Array[String], "Dagger").abilities, "a Rogue's dagger keeps Throw Dagger")
	var ranger := HeroKits.caster_moves(_ranger(1), "Hand Crossbow")
	check(not "draw_crossbow" in ranger.abilities and "draw_bow" in Array(ranger.specials) + Array(ranger.abilities), "a Ranger's own Ready Bow serves a crossbow too")
	# In a fight.
	get_tree().paused = false
	var arena := _arena()
	var hero := Fighter.spawn("warrior", HeroKits.fighter_data(fighter), Fighter.Faction.PARTY)
	arena.add_child(hero)
	await ticks(2)
	var pack := Backpack.new()
	var javelin := Items.gear("Javelin")
	var spare := Items.gear("Javelin")
	pack.wear(javelin, "main")
	pack.stow(spare)
	hero.pack = pack
	Thrown.redress(hero)
	check(hero.gear_tags.main == "Javelin" and "throw_weapon" in hero.abilities and not hero.can_shoot(), "a javelin in hand: Throw, and no shooting")
	check(Thrown.throw(hero) == "" and not pack.holds(spare) and pack.in_slot("main") == "Javelin", "the spare goes first")
	check(Thrown.throw(hero) == "" and pack.in_slot("main") == "" and hero.gear_tags.main == "" and not "throw_weapon" in hero.abilities, "then the one in hand: bare-handed")
	check(Thrown.throw(hero) != "" and hero.thrown_items.size() == 2, "nothing left to throw")
	Thrown.secured(hero, [])
	check(pack.in_slot("main") == "Javelin" and pack.holds(spare) and hero.thrown_items.is_empty() and "throw_weapon" in hero.abilities, "the node secured: both found, one back in hand")
	var crossbow := Backpack.new()
	crossbow.wear(Items.gear("Cranequin"), "main")
	crossbow.wear(Ammo.case("Quarrel case"), "waist")
	hero.pack = crossbow
	Thrown.redress(hero)
	check(hero.can_shoot() and hero.weapon.ranged.label == "Crossbow" and "draw_crossbow" in hero.abilities, "a Cranequin in hand: Ready Crossbow, and shots")
	hero.ranged_mode = true
	var sword := Backpack.new()
	sword.wear(Items.gear("Spatha"), "main")
	hero.pack = sword
	Thrown.redress(hero)
	check(not hero.can_shoot() and not hero.ranged_mode and not hero.use_ability("draw_crossbow"), "a sword in hand: no shooting")
	hero.retire()
	arena.free()


func _test_gear_trade() -> void:
	section("buying and selling gear")
	check(is_equal_approx(Catalog.resale_share(0), 0.25) and is_equal_approx(Catalog.resale_share(40), 0.75), "a quarter to start, three quarters at best")
	check(Catalog.resale_share(14) > Catalog.resale_share(10) and Catalog.resale("Splint") == 15, "a better haggle, a better price")
	var mates := HeroKits.companions()
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	Run.start_party(HeroKits.fill_party(mates[1]), 32, "barrow", true)
	Run.coins = 200
	main.enter_town()
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	main._outfitter()
	await ticks(1)
	check(main._pause_menu.buttons.any(func(b: Array) -> bool: return str(b[0]).begins_with("Arms and armour for Tamsin")), "the outfitter sells arms and armour, hero by hero")
	var who := Run.party.map(func(m: Dictionary) -> String: return m.data.name).find("Tamsin Holt")
	main._buy_arms(who, "Longsword", 25)
	await ticks(1)
	var pack: Backpack = Run.party[who].case
	check(Run.coins == 175 and pack.items().any(func(i: Dictionary) -> bool: return i.name == "Longsword"), "bought, it goes in their pack")
	check(main._pause_menu.buttons.any(func(b: Array) -> bool: return str(b[0]).contains("takes level 3")), "pieces above their tier say so")
	main._sell_gear("")
	await ticks(1)
	var sell: Array = main._pause_menu.buttons.filter(func(b: Array) -> bool: return str(b[0]).begins_with("Sell Longsword"))
	check(sell.size() == 1 and str(sell[0][0]).contains("for 6"), "the stall offers a quarter")
	check(not main._pause_menu.buttons.any(func(b: Array) -> bool: return str(b[0]).begins_with("Sell Splint")), "worn gear has to come off first")
	var blade: Dictionary = pack.items().filter(func(i: Dictionary) -> bool: return i.name == "Longsword")[0]
	Journey.pending.clear()
	main._haggle_over(blade, false)
	await ticks(2)
	var total: int = main._haggle_total(blade)
	check(total > 0 and Catalog.resale("Longsword", total) >= 6 and Catalog.resale("Longsword", total) <= 18, "a haggle, rolled in the tray (%d)" % total)
	check(not main._pause_menu.buttons.any(func(b: Array) -> bool: return str(b[0]).contains("Haggle over the Longsword")), "once a day")
	var coins: int = Run.coins
	main._gear_sold(who, blade, Catalog.resale("Longsword", total))
	await ticks(1)
	check(Run.coins == coins + Catalog.resale("Longsword", total) and not pack.items().has(blade), "sold")
	Run.job = "unfinished"
	main._trade(Factions.MARKET)
	await ticks(1)
	check(main._pause_menu.buttons.any(func(b: Array) -> bool: return str(b[0]) == "Sell gear"), "your own gear sells even while the client has a claim")
	for c in main._ui.get_children():
		if c is DiceTray:
			c.free()
	main.free()


func _test_repute() -> void:
	section("a name in town")
	check(Towns.price(100, 5) == 90 and Towns.price(100, -3) == 106 and Towns.price(1, 10) == 1, "Influence takes 2% a point off prices, ill repute adds it")
	check(Towns.limelight(40.0) == 4 and Towns.limelight(99.0) == 6, "fame from how awake the dungeon got")
	check(is_equal_approx(Catalog.resale_share(0, 4), 0.35) and is_equal_approx(Catalog.resale_share(0, -5), 0.125)
		and is_equal_approx(Catalog.resale_share(40, 10), 0.75) and Catalog.resale_share(0, -20) >= Towns.SALE_FLOOR, "the stall's first offer moves with your name, never past three quarters")
	check(Catalog.for_sale(["Paladin"], 1).all(func(p: Dictionary) -> bool: return Catalog.tier(p.entry) == 1), "a Common keeps only Simple gear")
	check(Towns.limit("Harrow's Ford") == 10 and Towns.drain("Thornwick") == 2 and Towns.has_district("Harrow's Ford", "Market"), "both towns are Medium, with a Market")
	var mates := HeroKits.companions()
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	Run.start_party(HeroKits.fill_party(mates[1]), 33, "barrow", true)
	check(Run.influence() == 0 and Run.town() == "Harrow's Ford", "strangers to start")
	Run.add_influence(1, 30)
	Run.add_influence(2, 3)
	check(Run.influence_of(1) == 10 and Run.influence() == 10 and Run.best_known() == 1, "held up to the town's limit, and the best known speaks for you")
	check(Run.spend_influence(4) and Run.influence_of(1) == 6 and not Run.spend_influence(7), "a favour comes off the best known")
	Run.shame(20)
	check(Run.influence_of(0) == Towns.LEAST and Run.influence_of(1) == Towns.LEAST, "ill repute sticks to everyone, down to %d" % Towns.LEAST)
	var sheet := CharacterSheet.from_dict(Run.party[1].data.sheet)
	check(sheet.influence.get("Harrow's Ford") == Towns.LEAST and CharacterSheet.from_dict(sheet.to_dict()).influence == sheet.influence, "it's kept on the hero's sheet")
	Run.add_influence(1, 5 - Towns.LEAST)
	Run.set_limelight(1, 7)
	Run.set_limelight(2, 1)
	var gains := Run.invest_limelight()
	check(Run.influence_of(1) == 8 and Run.limelight_of(1) == 0 and Run.limelight_of(2) == 0, "leaving: two Limelight to one Influence, the rest fades")
	check(gains.size() == 1 and gains[0][1] == 3, "and says who gained")
	Run.job = "taken"
	Run.come_home(60.0)
	check(Run.limelight_due == 0, "no proof, no glory")
	Run.job = "banished"
	Run.come_home(60.0)
	check(Run.limelight_due == 5, "home with the job done")
	Journey.pending.clear()
	main.enter_town()
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	await ticks(2)
	check(Run.limelight_due == 0 and main._pause_menu != null and main._pause_menu.heading == "Home", "the town talks about you when you get home")
	check(Run.party.all(func(m: Dictionary) -> bool: return not m.alive or int(m.data.sheet.get("limelight", 0)) >= 0) and Run.limelight_of(0) > 0, "each hero's Limelight, rolled")
	for c in main._ui.get_children():
		if c is DiceTray:
			c.free()
	main._pause_menu.queue_free()
	await ticks(1)
	Run.coins = 100
	main._outfitter()
	await ticks(1)
	check(main._pause_menu.buttons.any(func(b: Array) -> bool: return str(b[0]).begins_with("Lantern (8 coin)")), "the outfitter knows you: a lantern for 8")
	main._sell_gear("")
	await ticks(1)
	check(main._pause_menu.lines.any(func(l: String) -> bool: return l.begins_with("Your name in Harrow's Ford: Influence 8 of 10")), "the market says what your name is worth")
	main._tavern()
	await ticks(1)
	var favour: Array = main._pause_menu.buttons.filter(func(b: Array) -> bool: return str(b[0]).begins_with("Call in a favour: someone tells you"))
	check(favour.size() == 1, "a favour buys a rumour")
	var heard := Run.rumours.size()
	favour[0][1].call()
	await ticks(2)
	check(Run.rumours.size() == heard + 1 and Run.influence() == 7, "and costs a point")
	Run.shame(20)
	main._on_town_place("hall:saltway_company", null)
	await ticks(1)
	check(main._pause_menu.lines.any(func(l: String) -> bool: return l.contains("door stays shut")), "shunned, the halls turn you away")
	main._tavern()
	await ticks(1)
	check(not main._pause_menu.buttons.any(func(b: Array) -> bool: return str(b[0]).begins_with("Hire a hand")) or Run.journey != null, "and nobody signs on")
	main.free()


func _test_law() -> void:
	section("dice, theft and the law")
	check(Towns.fine("Harrow's Ford", 30) == 60 and Towns.fine("Harrow's Ford", 2) == Towns.LEAST_FINE, "a fine is twice the worth, at least %d" % Towns.LEAST_FINE)
	check(Towns.theft_dc("Thornwick") == 12 and Towns.watch_size("Harrow's Ford") == 3 and Towns.stakes("Harrow's Ford") == Towns.STAKES, "a market town's eyes, watch and stakes")
	var dice := Journey.new()
	dice.rng.seed = 7
	Journey.pending.clear()
	var fair := dice.bones(false)
	var loaded := dice.bones(true)
	check(fair.won == (fair.you > fair.house) and Journey.pending.size() == 4, "bones: the house's roll, then yours, in the tray")
	check(loaded.you >= 7 and Journey.pending[3].dice.any(func(d: Array) -> bool: return d[1] == 6 and d[2]), "a helped die shows a six")
	Journey.pending.clear()
	var mates := HeroKits.companions()
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	Run.start_party(HeroKits.fill_party(mates[1]), 34, "barrow", true)
	main.enter_town()
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	var level: TownLevel = main._level
	check(level.marks.has("den"), "Harrow's Ford has dice in the tavern's back room")
	Run.coins = 1000
	main._on_town_place("den", null)
	await ticks(1)
	check(main._pause_menu.heading == "The back room" and main._pause_menu.buttons.any(func(b: Array) -> bool: return str(b[0]) == "Bet 25"), "stakes of 5, 10 and 25")
	var before: int = Run.coins
	main._bones(10, false)
	await ticks(1)
	check(absi(Run.coins - before) == 10, "a fair game: win or lose the stake")
	var tries := 0
	while main._den_caught == 0 and tries < 60:
		main._den_shut_day = -1
		main._bones(5, true)
		tries += 1
	await ticks(1)
	check(main._den_caught == 1 and main._den_shut_day == Run.day() and Run.influence() == -Towns.THROWN_OUT, "caught cheating: thrown out, the door barred, a point of Influence gone")
	tries = 0
	while main._den_caught == 1 and tries < 60:
		main._den_shut_day = -1
		main._bones(5, true)
		tries += 1
	await ticks(1)
	main._on_town_place("den", null)  # the rounds before queued their own screens: ask again
	await ticks(1)
	check(Run.wanted() == Towns.LEAST_FINE and main._pause_menu.heading == "The watch", "caught again: the watch")
	main._pause_menu.buttons[0][1].call()  # pay
	await ticks(2)
	check(Run.wanted() == 0, "a fine paid settles it")
	Journey.pending.clear()
	main._crime("Caught.", 40)
	await ticks(1)
	check(Run.wanted() == 80, "a crime makes you wanted, for twice its worth")
	main._pause_menu.queue_free()
	main._pause_menu = null
	main._on_town_place("outfitter", null)
	await ticks(1)
	check(main._pause_menu.heading == "The watch", "while you're wanted, the keepers call the watch instead of serving you")
	var day := Run.day()
	main._pause_menu.buttons.filter(func(b: Array) -> bool: return str(b[0]).begins_with("A night in the cells"))[0][1].call()
	await ticks(2)
	check(Run.wanted() == 0 and Run.day() == day + 1 and Run.influence() == -Towns.THROWN_OUT - Towns.CELLS_INFLUENCE, "a night in the cells: a day and a point")
	Run.add_influence(0, 10)
	main._crime("Caught.", 10)
	await ticks(1)
	var favour: Array = main._pause_menu.buttons.filter(func(b: Array) -> bool: return str(b[0]).begins_with("Call in a favour"))
	check(favour.size() == 1, "%d Influence can make it go away" % Towns.CLEARED_BY)
	main._crime("Caught.", 10)
	await ticks(1)
	var inf: int = Run.influence()
	main._pause_menu.buttons.filter(func(b: Array) -> bool: return str(b[0]).begins_with("Resist"))[0][1].call()
	await ticks(3)
	check(level.watch_out() and level.watch.members.size() == 3 and Run.influence() == inf - Towns.RESISTED, "resisting brings the watch, and costs %d" % Towns.RESISTED)
	check(Run.wanted() == 20 and not main._counters_open(), "no counters with the watch in the street")
	var man: Fighter = level.watch.members[0]
	check(man.data.spares and man.data.surrenders, "the watch spares the fallen")
	man.hp = man.max_hp * 0.2
	man.brain._after_attack(level.heroes[0])
	check(man.pacified and man.has_effect("kneeling"), "beaten, a watchman kneels")
	var hero: Fighter = level.heroes[1]
	hero.take_damage(hero.hp + 50.0)
	await ticks(2)
	check(hero.state == Fighter.State.DOWNED and hero.stable, "a hero beaten down is bound, not left to bleed")
	var coins: int = Run.coins
	day = Run.day()
	main._jailed()
	await ticks(2)
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	check(Run.coins == coins - 20 and Run.wanted() == 0 and Run.day() == day + 1, "beaten by the watch: the fine from your purse, and the cells")
	main._pause_menu.queue_free()
	main._pause_menu = null
	main._blood_on_the_street()
	check(Run.banned() and Run.influence() == Towns.LEAST, "a watchman killed: banned, and your name is mud")
	check(not main._counters_open(), "no counter will deal with you again")
	var sheet := CharacterSheet.from_dict(Run.party[0].data.sheet)
	check(sheet.banned.has("Harrow's Ford") and CharacterSheet.from_dict(sheet.to_dict()).banned == sheet.banned, "and the hero remembers it")
	Run.set_wanted(15)
	check(CharacterSheet.from_dict(Run.party[0].data.sheet).wanted.get("Harrow's Ford") == 15, "so does being wanted")
	for c in main._ui.get_children():
		if c is DiceTray:
			c.free()
	main.free()


func _fighter(level := 1, calling := "Professional Soldier") -> CharacterSheet:
	var sheet: CharacterSheet = HeroKits.companions()[1]
	sheet.job = "Fighter"
	sheet.calling_choice = calling
	sheet.tidy()
	sheet.at_level(level)
	return sheet


func _test_fighter_sheet() -> void:
	section("the Fighter on paper")
	var f1 := _fighter()
	check(f1.feats == (["sure_strike", "tide_of_iron"] as Array[String]) and f1.calling_choice == "Professional Soldier", "two Feats and a Calling to start")
	check(_fighter(2).feats.size() == 3 and _fighter_path("Champion", 5).feats.size() == 6, "one more Feat a level: 6 at level 5")
	check(_fighter(5).feats.all(func(id: String) -> bool: return int(Feats.FIGHTER[id].level) <= 5), "none above their level")
	var back := CharacterSheet.from_dict(f1.to_dict())
	check(back.feats == f1.feats and back.calling_choice == f1.calling_choice, "kept on the sheet")
	var paladin: CharacterSheet = HeroKits.companions()[1]
	check(paladin.feats.is_empty() and paladin.calling_choice == "Avenger", "only Fighters have Feats; a Paladin's calling is an Oath")
	var iron := _fighter(1, "Ironclad Protector")
	check(iron.gear_tier("armory") == 2 and iron.can_use("Nemesis Cuirass") and not f1.can_use("Nemesis Cuirass"), "an Ironclad Protector wears Advanced armour from level 1")
	var d1 := HeroKits.fighter_data(f1)
	check(d1.specials == ["sure_strike"] and d1.abilities.filter(_not_reading) == ["second_wind"], "level 1: Sure Strike on X, Second Wind on the bar, Tide of Iron needs no button")
	check(not "war_cry" in d1.abilities and not "shield_bash" in d1.specials and not "earthshaker" in d1.abilities, "the Warrior's old powers are gone")
	var d5 := HeroKits.fighter_data(_fighter(5))
	check(d5.specials.size() == 2 and "action_surge" in d5.abilities and d5.abilities.size() <= 8, "level 5: two strikes on X and Y, the rest on the bar (%s / %s)" % [d5.specials, d5.abilities])
	check(d1.features.superiority == 20.0 and HeroKits.fighter_data(_fighter_path("Champion", 5)).features.superiority == 28.0, "the Superiority Die: a d4, a d6 at level 5")
	check(d5.features.multi_attack == 1.0 and not d1.features.has("multi_attack") and d5.features.has("action_surge") and not d1.features.has("action_surge"), "Action Surge at 2, Multi-Attack at 5")
	check(HeroKits.fighter_data(iron).features.dr == 8.0 and HeroKits.fighter_data(_fighter(5, "Ironclad Protector")).features.dr == 24.0 and not d1.features.has("dr"), "Ironclad's DR: 8, then 24")
	var soldier := HeroKits.dressed({"data": d1, "case": Backpack.for_hero(d1)})
	var plain_sheet := _fighter()
	plain_sheet.calling_choice = "Ironclad Protector"
	var plain := HeroKits.worn_numbers(plain_sheet, HeroKits.kit_hands(plain_sheet))
	check(is_equal_approx(soldier.hand.damage, 1.125) and is_equal_approx(soldier.armor - plain.armor, 2.5 * HeroKits.ARMOUR_PER_DEFENSE), "a Professional Soldier hits and turns blows better in Fighter gear")
	check("Slash" in soldier.tags.types and "Pierce" in soldier.tags.types and soldier.tags.shield and not soldier.bash, "a spatha slashes and stabs; a clipeus is a shield, with no bash")
	check(Feats.ready("sweeping_blow", soldier.tags) and not Feats.ready("crushing_blow", soldier.tags) and not Feats.ready("riposte", soldier.tags), "feats follow the weapon in hand")
	check(Catalog.has_quality(Catalog.entry("Scutum", "Fighter"), "Bash"), "a scutum bashes")


func _test_fighter_duel() -> void:
	section("the Fighter's Feats in a duel")
	var arena := _arena()
	var sheet := _fighter(5)
	sheet.feats.assign(["sure_strike", "reaping_strike", "riposte", "tide_of_iron", "villains_menace", "steel_serpent"])
	var data := HeroKits.fighter_data(sheet)
	var hero := Fighter.spawn("fighter", data, Fighter.Faction.PARTY)
	var orc := Fighter.spawn("orc_raider", Enemies.data("orc_raider"), Fighter.Faction.DENIZEN)
	arena.add_child(hero)
	arena.add_child(orc)
	hero.global_position = Vector3(0, 0.02, 0)
	orc.global_position = Vector3(0, 0.02, -1.8)
	orc.rotation.y = PI
	hero.target = orc
	orc.target = hero
	await ticks(2)
	# Sure Strike can't be parried.
	orc._enter(Fighter.State.PARRY)
	orc.guard = Dir.TOP
	var sure := Attack.from_special(Abilities.DATA.sure_strike.attack, Dir.TOP)
	sure.dir = Dir.TOP
	check(orc.receive_attack(hero, sure) != Fighter.Result.PARRIED, "Sure Strike: no parrying it")
	orc._enter(Fighter.State.FREE)
	# Reaping Strike: a blocked blow still cuts.
	var wall := Fighter.spawn("cleric", HeroKits.fighter_data(HeroKits.companions()[0]), Fighter.Faction.PARTY)
	arena.add_child(wall)
	wall.global_position = Vector3(3, 0.02, -1.8)
	var reaper := Enemies.data("orc_raider").duplicate()
	reaper.feats = ["reaping_strike"]
	var brute := Fighter.spawn("orc_raider", reaper, Fighter.Faction.DENIZEN)
	arena.add_child(brute)
	brute.global_position = Vector3(3, 0.02, -3.6)
	brute.rotation.y = PI
	wall.target = brute
	wall.guard = Dir.TOP
	await ticks(2)
	var hp := wall.hp
	check(wall.receive_attack(brute, Attack.from_weapon(brute.weapon, Dir.TOP, false)) == Fighter.Result.BLOCKED and wall.hp < hp, "Reaping Strike: blocked, and it still cuts")
	# Riposte, with a Defensive weapon.
	hero.put_on({"tags": {"defensive": true, "types": ["Pierce"], "shield": true}})
	hero.guard = Dir.TOP
	hero._enter(Fighter.State.PARRY)
	check(hero.receive_attack(orc, Attack.from_weapon(orc.weapon, Dir.TOP, false)) == Fighter.Result.PARRIED and hero.has_effect("riposte"), "a parry opens a Riposte")
	hero._enter(Fighter.State.FREE)
	hero._chain = 0
	var plain := Attack.from_weapon(hero.weapon, hero.guard, false)
	hero.begin_attack(false)
	check(hero.attack.damage > plain.damage * hero.damage_mult and not hero.has_effect("riposte"), "and the counter hits harder")
	# Tide of Iron, with a shield.
	hero._enter(Fighter.State.FREE)
	hero._chain = 0
	hero.begin_attack(true)
	check(hero.attack.knockback == Feats.TIDE_PUSH, "Tide of Iron: heavies drive them back")
	hero._enter(Fighter.State.FREE)
	check(hero._longest_chain() == Fighter.MAX_CHAIN + 1, "Multi-Attack: one more in the chain")
	hero.put_on({"tags": {"finesse": true, "dex": 16, "types": ["Pierce"]}})
	hero.data.feats = hero.data.feats + ["rain_of_blows"]
	hero._landed = true
	check(hero._longest_chain() == Feats.RAIN_LONGEST, "Rain of Blows: on while they land")
	hero._landed = false
	check(not hero.use_ability("crushing_blow"), "a feat refuses the wrong weapon")
	# On a hit.
	var menace := Attack.from_special(Abilities.DATA.villains_menace.attack, Dir.TOP)
	menace.feat = "villains_menace"
	Feats.on_hit(hero, orc, menace)
	check(hero.menaced == orc and ClassFeatures.extra_damage(hero, orc, false, false) >= hero.feature("superiority"), "Villain's Menace: more to that foe from now on")
	menace.feat = "steel_serpent"
	Feats.on_hit(hero, orc, menace)
	orc.intent.dodge = true
	orc._begin_dodge()
	check(orc.has_effect("hobbled") and orc.state != Fighter.State.DODGE, "Steel Serpent: slowed, and no dodging")
	menace.feat = "armor_piercing"
	Feats.on_hit(hero, orc, menace)
	check(orc.armor_lost == Feats.PIERCED, "Armor-Piercing Thrust: its armour turns less")
	# Abilities.
	hero.cooldowns.clear()
	hero.stamina = 10.0
	AbilityRunner.fire(hero, "action_surge")
	check(hero.stamina == hero.max_stamina and hero.has_effect("surging") and not ClassFeatures.has_left(hero, "action_surge"), "Action Surge: stamina back, quicker swings, once a camp")
	AbilityRunner.fire(hero, "unstoppable")
	var buffer := hero.temp_hp
	hp = hero.hp
	hero.take_damage(10.0)
	check(buffer > 0.0 and hero.hp == hp and hero.temp_hp < buffer, "Unstoppable soaks the blows first")
	hero._spend(20.0)
	check(hero.temp_hp < buffer - 10.0, "and wears down as you spend stamina")
	orc.hp = orc.max_hp
	AbilityRunner.fire(hero, "rain_of_steel")
	await ticks(2)
	check(orc.hp < orc.max_hp, "Rain of Steel strikes whoever's close")
	# Ironclad: less from every hit.
	var iron := Fighter.spawn("fighter", HeroKits.fighter_data(_fighter(1, "Ironclad Protector")), Fighter.Faction.PARTY)
	var soft := Fighter.spawn("fighter", HeroKits.fighter_data(_fighter(1)), Fighter.Faction.PARTY)
	arena.add_child(iron)
	arena.add_child(soft)
	iron.data.armor = 0.0
	soft.data.armor = 0.0
	iron.take_damage(40.0, orc)
	soft.take_damage(40.0, orc)
	check(is_equal_approx(iron.max_hp - iron.hp, soft.max_hp - soft.hp - 8.0), "Ironclad Protector: 8 less from each hit")
	iron.hp = iron.max_hp
	iron.take_damage(8.0, orc)
	check(is_equal_approx(iron.max_hp - iron.hp, 2.0), "never below a quarter")
	# A shield with Bash.
	hero.put_on({"bash": true})
	check(hero.special_list()[0] == "shield_bash" and hero.special_list().size() == 3, "a scutum's bash goes on X, ahead of the strikes")
	arena.free()


func _test_fighter_screens() -> void:
	section("choosing and training Feats")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	main.create_character()
	await ticks(3)
	var screen: CreatorScreen = main._ui.get_child(0)
	screen.sheet.job = "Fighter"
	screen.sheet.tidy()
	screen._refresh()
	await ticks(1)
	var labels := screen.titles()
	check("Calling" in labels and "Feat 1" in labels and "Feat 2" in labels, "creation asks a Fighter for a Calling and two Feats")
	screen.show_tab(CreatorScreen.TABS.find("Calling"))
	var row: CreatorScreen.OptionRow = screen._rows.filter(func(r: CreatorScreen.OptionRow) -> bool: return r.label == "Feat 1")[0]
	row.stepped.emit(1)
	check(screen.sheet.feats[0] != "sure_strike" and screen.sheet.feats[0] != screen.sheet.feats[1], "and the Feats can be changed, never to the same one twice")
	main.free()
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	var party := HeroKits.fill_party(_fighter())
	Run.start_party(party, 35, "barrow", true)
	Run.coins = 500
	main.enter_town()
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	Run.party[0].exp = CharacterSheet.exp_for(2)
	Journey.pending.clear()
	main._do_training([0])
	await ticks(2)
	check(main._pause_menu.heading.ends_with("a new Feat"), "levelling up, a Fighter learns a Feat")
	main._pause_menu.buttons[0][1].call()
	await ticks(2)
	check(main._sheet_of(0).feats.size() == 3 and "action_surge" in Run.party[0].data.abilities, "a third Feat, and Action Surge at level 2")
	main._pause_menu.queue_free()
	main._swap_feats(0, "")
	await ticks(1)
	main._pause_menu.buttons[0][1].call()
	await ticks(1)
	var was: String = main._sheet_of(0).feats[0]
	main._pause_menu.buttons[0][1].call()
	await ticks(1)
	check(main._sheet_of(0).feats[0] != was and main._pause_menu.heading.begins_with("Feats"), "Feats can be swapped in the yard")
	for c in main._ui.get_children():
		if c is DiceTray:
			c.free()
	main.free()


func _paladin(level := 1) -> CharacterSheet:
	var sheet: CharacterSheet = HeroKits.companions()[1]
	sheet.tidy()
	sheet.at_level(level)
	return sheet


func _oath(oath: String, level := 5) -> CharacterSheet:
	var sheet := _paladin(level)
	sheet.calling_choice = oath
	sheet.tidy_spells()
	return sheet


func _test_oaths_sheet() -> void:
	section("the Paladin's Oaths on paper")
	check(Spells.OATHS.size() == 5, "five Oaths")
	for oath: String in Spells.OATHS:
		var sheet := _oath(oath)
		var granted := Spells.granted("Paladin", oath, 5)
		check(granted.all(func(id: String) -> bool: return id in sheet.spells) and sheet.chosen_spells(false).size() == sheet.spell_choices(false), "%s: its spells, and the rest chosen (%s)" % [oath, sheet.spells])
	var glory: Dictionary = HeroKits.fighter_data(_oath("Glory")).features
	check(glory.peerless == 1.0 and glory.glorious == 80.0 and glory.alacrity == Oaths.ALACRITY and not HeroKits.fighter_data(_oath("Glory", 3)).features.has("alacrity"),
		"Glory: Peerless Athlete, Glorious Deeds (2d4 + level), Alacrity from 4")
	check(Oaths.advantage({"features": glory}, "STR (Athletics)") and not Oaths.advantage({"features": glory}, "CHA (Oration)"), "Peerless Athlete: Athletics with advantage")
	var aegis := HeroKits.fighter_data(_oath("Aegis"))
	var avenger := HeroKits.fighter_data(_oath("Avenger"))
	check(aegis.features.interpose == 1.0 and aegis.features.bulwark == 76.0 and "aegis_bash" in aegis.abilities and aegis.armor > avenger.armor,
		"Aegis: Interpose, the Bulwark, a Shield Bash, and +1 Defense with a shield")
	var virtue := HeroKits.fighter_data(_oath("Virtue"))
	check("sacred_weapon" in virtue.abilities and virtue.features.sacred_weapon >= Oaths.SACRED_PER and virtue.features.devotion == 40.0
		and Oaths.advantage(virtue, "CHA (Oration)"), "Virtue: Sacred Weapon, Devotion, and Oration with advantage")
	var blade: Dictionary = HeroKits.fighter_data(_oath("Blade")).features
	check(blade.superiority == 28.0 and blade.techniques >= 1.0 and blade.blade_saint == 1.0 and HeroKits.fighter_data(_oath("Blade", 4)).features.superiority == 20.0,
		"Blade: the Superiority Die, techniques, Blade Saint")
	var back := CharacterSheet.from_dict(_oath("Blade").to_dict())
	check(back.calling_choice == "Blade", "kept on the sheet")


func _test_oaths_duel() -> void:
	section("the Paladin's Oaths in a duel")
	get_tree().paused = false  # the screens before leave the game paused
	var arena := _arena()
	var friend := Fighter.spawn("cleric", HeroKits.fighter_data(HeroKits.companions()[0]), Fighter.Faction.PARTY)
	arena.add_child(friend)
	friend.global_position = Vector3(1.5, 0.02, 0)
	var orc := _dummy(arena, Vector3(0, 0, -1.8))
	orc.rotation.y = PI
	# Glory.
	var glory := Fighter.spawn("warrior", HeroKits.fighter_data(_oath("Glory")), Fighter.Faction.PARTY)
	arena.add_child(glory)
	glory.global_position = Vector3(0, 0.02, 0)
	await ticks(2)
	check(is_equal_approx(Oaths.alacrity(friend), 1.0 + Oaths.ALACRITY), "Aura of Alacrity: a friend near is quicker")
	var weak := _dummy(arena, Vector3(-3, 0, -1.8))
	weak.take_damage(weak.max_hp * 5.0, glory)
	check(friend.temp_hp >= 80.0 and glory.temp_hp == 0.0, "Glorious Deeds: a kill gives friends near temporary health")
	glory.retire()
	# Aegis.
	var aegis := Fighter.spawn("warrior", HeroKits.fighter_data(_oath("Aegis")), Fighter.Faction.PARTY)
	arena.add_child(aegis)
	aegis.global_position = Vector3(0, 0.02, 0)
	await ticks(2)
	aegis.add_effect("shield_up", 5.0)
	var hp := friend.hp
	var blow := Attack.from_weapon(orc.weapon, Dir.TOP, true)
	check(friend.receive_attack(orc, blow) == Fighter.Result.BLOCKED and friend.hp == hp, "Aegis: the blow at a friend strikes the Paladin")
	check(orc.challenger == aegis, "and the attacker answers the Paladin's Challenge")
	aegis.effects.erase("shield_up")
	check(aegis.use_ability("aegis_bash"), "Shield Bash with a shield")
	aegis.retire()
	# Virtue.
	var virtue := Fighter.spawn("warrior", HeroKits.fighter_data(_oath("Virtue")), Fighter.Faction.PARTY)
	arena.add_child(virtue)
	virtue.global_position = Vector3(0, 0.02, 0)
	await ticks(2)
	check(Oaths.sacred_weapon(virtue) == "" and virtue.has_effect("sacred_weapon") and Oaths.blow_mult(virtue) > 1.0 and virtue.lit_lantern(), "Sacred Weapon: harder blows, and light")
	check(Oaths.sacred_weapon(virtue) != "", "once a node")
	hp = orc.hp
	friend.temp_hp = 0.0
	friend.take_damage(10.0, orc)
	check(virtue.spent.has("rebuke") and orc.has_effect("glowing"), "Rebuke the Violent: a foe that hurts a friend glows")
	await ticks(int(Spells.GLOW * 60.0) + 10)
	check(orc.hp < hp, "and burns")
	virtue.spent["lay_on_hands"] = 100.0
	Oaths.spared(orc)
	check(is_equal_approx(float(virtue.spent.lay_on_hands), 60.0), "Aura of Devotion: a foe spared, Lay on Hands back")
	Oaths.secured(virtue)
	check(not virtue.spent.has("sacred_weapon") and not virtue.spent.has("rebuke"), "a node secured: both back")
	virtue.retire()
	# Blade.
	var blade := Fighter.spawn("warrior", HeroKits.fighter_data(_oath("Blade")), Fighter.Faction.PARTY)
	arena.add_child(blade)
	blade.global_position = Vector3(0, 0.02, 0)
	await ticks(2)
	var techniques := Oaths.techniques_left(blade)
	check(Oaths.sacred_edge(blade, orc, false) == 0.0 and Oaths.sacred_edge(blade, orc, true) == blade.feature("superiority"), "Sacred Edge: a heavy blow spends a technique")
	check(Oaths.techniques_left(blade) == techniques - 1, "one fewer left")
	check(Oaths.riposte(blade) == (techniques >= 2) and Oaths.techniques_left(blade) == maxi(techniques - 2, 0), "Riposte: a parry spends one too")
	Oaths.secured(blade)
	check(Oaths.techniques_left(blade) == techniques, "a node secured: techniques back")
	blade.retire()


func _test_paladin_sheet() -> void:
	section("the Paladin on paper")
	var p1 := _paladin()
	check(p1.calling_choice == "Avenger" and p1.style == "" and p1.spells.is_empty() and p1.mana_pool().is_empty(), "level 1: an Oath, and no spells or mana yet")
	var p2 := _paladin(2)
	check(p2.style in Spells.STYLES and p2.chosen_spells(true).size() == 1 and p2.chosen_spells(false).size() == 1 and "searing_smite" in p2.spells,
		"level 2: a Style, a cantrip, and two spells, Searing Smite from the Oath among them (%s)" % str(p2.spells))
	check(not p2.mana_pool().is_empty() and p2.mana_pool()[0] >= 1, "and mana dice")
	var p5 := _paladin(5)
	check(p5.chosen_spells(true).size() == 2 and p5.chosen_spells(false).size() == 2 and "hold_fast" in p5.spells, "level 5: two cantrips, and four spells, the Oath's two among them")
	check(p5.spells.all(func(id: String) -> bool: return Spells.DIVINE[id].colour in ["White", "Red"]), "only White and the Avenger's Red")
	check(Spells.open_to("Paladin", "Avenger", 4, false).all(func(id: String) -> bool: return Spells.cost(id) <= 1) and "spirit_weapon" in Spells.open_to("Paladin", "Avenger", 5, false), "level 2 spells open at level 5")
	var back := CharacterSheet.from_dict(p5.to_dict())
	check(back.spells == p5.spells and back.style == p5.style and back.calling_choice == "Avenger", "kept on the sheet")
	var d1 := HeroKits.fighter_data(p1)
	var d2 := HeroKits.fighter_data(p2)
	var d5 := HeroKits.fighter_data(p5)
	check(d1.abilities.filter(_not_reading) == ["challenge", "lay_on_hands"] and d1.specials.is_empty(), "level 1: Challenge and Lay on Hands, nothing on X or Y")
	check(not "war_cry" in d2.abilities and not "earthshaker" in d5.abilities and not "shield_bash" in d2.specials, "the Warrior's old powers are gone")
	check(d2.specials == ["divine_smite"] and d2.cantrips.size() == 1 and d2.abilities.slice(0, 3) == ["challenge", "lay_on_hands", "refocus"] and "searing_smite" in d2.abilities,
		"level 2: Divine Smite on X, the cantrip on Y, Refocus and Searing Smite on the bar")
	check(d5.abilities.filter(_not_reading).size() == 7 and d5.cantrips.size() == 2 and d5.features.smite_dice == 2.0 and d5.features.multi_attack == 1.0 and d5.features.aura >= 0.1
		and d5.features.retribution == 36.0 and not d2.features.has("retribution"), "level 5: a bar with room for one more, two smite dice, Multi-Attack and the Aura; Retribution from 4")
	check(d5.mana[0] == p5.mana_pool()[0] and d5.ess == p5.score("ESS"), "the duel knows the pool")
	check(is_equal_approx(HeroKits.rerolled_gain("1d10 Slash"), 0.8) and is_equal_approx(HeroKits.rerolled_gain("2d6 Slash"), 4.0 / 3.0), "Great Weapon Fighting, on average")
	var hands := HeroKits.kit_hands(p2)
	p2.style = "Duelling"
	check(HeroKits.worn_numbers(p2, hands).style_damage == 16.0, "Duelling: +2 with the arming sword and a shield")
	p2.style = "Great Weapon Fighting"
	check(HeroKits.worn_numbers(p2, hands).style_damage == 0.0, "Great Weapon Fighting does nothing for a sword that isn't Heavy")
	p2.style = "Protection"
	check(HeroKits.worn_numbers(p2, hands).protects, "Protection, with a shield")
	var plain: float = HeroKits.worn_numbers(p2, hands).armor
	p2.style = "Defence"
	check(is_equal_approx(HeroKits.worn_numbers(p2, hands).armor - plain, HeroKits.ARMOUR_PER_DEFENSE), "Defence: +1 Defense in armour")


func _test_paladin_duel() -> void:
	section("the Paladin in a duel")
	var arena := _arena()
	var hero := Fighter.spawn("warrior", HeroKits.fighter_data(_paladin(5)), Fighter.Faction.PARTY)
	var friend := Fighter.spawn("cleric", HeroKits.fighter_data(HeroKits.companions()[0]), Fighter.Faction.PARTY)
	var orc := _dummy(arena, Vector3(0, 0, -1.8))
	arena.add_child(hero)
	arena.add_child(friend)
	hero.global_position = Vector3(0, 0.02, 0)
	friend.global_position = Vector3(1.2, 0.02, -0.6)
	orc.rotation.y = PI
	hero.target = orc
	orc.target = hero
	hero.rng.seed = 7
	await ticks(2)
	check(hero.mana_dice >= 1 and Spells.ready_dice(hero) == hero.mana_dice, "a full pool to start (%d)" % hero.mana_dice)
	hero.mana_dice = 3
	# Divine Smite: dice burn through a blow that lands.
	var smite := Attack.from_special(Abilities.DATA.divine_smite.attack, Dir.TOP)
	smite.feat = "divine_smite"
	var hp := orc.hp
	Spells.on_hit(hero, orc, smite)
	check(orc.hp < hp - 70.0 and Spells.ready_dice(hero) == hero.mana_dice - 2, "Divine Smite spends two dice for 2d8 and the Mana Roll")
	check(not Spells.affordable(hero, "bless") or Spells.ready_dice(hero) > 0, "spells need Ready dice")
	# Out of the fight, spent dice come back; Refocus brings some back sooner.
	hero.mana_tapped = 2
	check(Spells.refocus(hero) == "" and hero.mana_tapped < 2, "Refocus brings dice back")
	if hero.data.has("sheet"):  # Refresh: Trained means never fewer than the skill's dice
		var was_sheet: Dictionary = hero.data.sheet
		var trained := CharacterSheet.from_dict(was_sheet)
		trained.advances.append(Spells.REFRESH)
		trained.advances.append(Spells.REFRESH)
		hero.data.sheet = trained.to_dict()
		var floor_ok := Spells.refresh_dice(hero) == trained.skill_tier(Spells.REFRESH) + 1 and Spells.refresh_dice(hero) >= 2
		var all_floor := true
		for k in 20:
			hero.mana_tapped = 9
			hero.spent["bloodstone"] = 1
			Spells.refocus(hero)
			all_floor = all_floor and 9 - hero.mana_tapped >= Spells.refresh_dice(hero)
		check(floor_ok and all_floor, "Trained in Refresh, Refocus never returns fewer than the skill's dice")
		hero.data.sheet = was_sheet
		hero.spent.erase("bloodstone")
	hero.mana_tapped = 0
	hero.spent["mana_corrupt"] = 1
	check(Spells.refocus(hero) != "" and Spells.corrupt(hero) == 1, "Refocus doesn't clean a Corrupt die")
	hero.spent.erase("mana_corrupt")
	hero.mana_tapped = 2
	orc.pacified = true
	for k in 22:
		Spells.settle(hero, 0.5)
	check(hero.mana_tapped == 0, "and so does a quiet moment")
	orc.pacified = false
	# Corrupt dice, and Mana Burn.
	hero.mana_sides = 1
	Spells.spend(hero, 1)
	check(Spells.corrupt(hero) == 1 and hero.mana_tapped == 0, "a 1 turns a die Corrupt")
	hp = hero.hp
	Spells.spend(hero, 1)
	check(Spells.burned(hero) == 1 and hero.hp < hp, "casting while Corrupt churns it, and a 1 burns: hurt, and the die gone until camp")
	hero.mana_sides = 4
	hero.spent.erase("mana_corrupt")
	hero.spent.erase("mana_burned")
	hero.mana_tapped = 0
	hero.hp = hero.max_hp
	# Searing Smite waits for the next hit, and is Concentration.
	check(Spells.cast(hero, "searing_smite") == "" and hero.has_effect("searing") and Spells.holding(hero, "searing_smite"), "Searing Smite readies the next blow")
	Spells.on_hit(hero, orc, Attack.from_weapon(hero.weapon, Dir.TOP, false))
	check(orc.has_effect("burn") and hero.concentrating.is_empty(), "the hit sets the foe alight, and the spell is done")
	# Bless, and what ends Concentration.
	hero.mana_tapped = 0
	check(Spells.cast(hero, "bless") == "" and hero.has_effect("blessed") and friend.has_effect("blessed"), "Bless takes in a friend")
	hero._enter(Fighter.State.FREE)
	hero.guard = Dir.LEFT
	orc.receive_attack(orc, Attack.new())  # nothing
	hero.receive_attack(orc, Attack.from_weapon(orc.weapon, Dir.TOP, true))
	check(not friend.has_effect("blessed") and hero.concentrating.is_empty(), "a heavy blow breaks Concentration")
	hero._enter(Fighter.State.FREE)
	# A save: glow, and dodge in time.
	var landed := [0]
	var count := func(_v: Fighter) -> void: landed[0] += 1
	Spells.glow(hero, orc, count)
	orc.stamina = orc.max_stamina
	orc._begin_dodge()
	Spells.land(hero, orc, count)
	check(landed[0] == 0, "a foe that dodges the glow slips it")
	orc._enter(Fighter.State.FREE)
	orc.effects.erase("slipped")
	Spells.land(hero, orc, count)
	check(landed[0] == 1, "one that doesn't, doesn't")
	# Guiding Bolt: no parrying the next blow.
	orc.add_effect("guided", Spells.TURN)
	orc._enter(Fighter.State.PARRY)
	orc.guard = Dir.TOP
	check(orc.receive_attack(hero, Attack.from_weapon(hero.weapon, Dir.TOP, false)) != Fighter.Result.PARRIED and not orc.has_effect("guided"), "a guided foe can't parry the next blow")
	orc._enter(Fighter.State.FREE)
	# Command reads the stick.
	hero.intent.move = Vector3.ZERO
	var halt := Spells.command_word(hero)
	hero.intent.move = hero.forward()
	var come := Spells.command_word(hero)
	hero.intent.move = -hero.forward()
	check(halt == "Halt" and come == "Approach" and Spells.command_word(hero) == "Grovel", "Command: no lean Halts, forward Approaches, back Grovels")
	hero.intent.move = Vector3.ZERO
	# The Avenger.
	ClassFeatures.single_out(hero, orc, "challenged")
	check(is_equal_approx(ClassFeatures.enmity(hero, orc), Spells.ENMITY), "Oath of Enmity: more against the challenged foe")
	var other := _dummy(arena, Vector3(0.8, 0, 0.8))
	check(is_equal_approx(ClassFeatures.enmity(hero, orc), 1.0), "but not with another foe close")
	other.retire()
	ClassFeatures.wronged(orc, friend)
	check(hero.has_effect("retribution") and ClassFeatures.extra_damage(hero, orc, false, false) >= 36.0 and not hero.has_effect("retribution"), "Retribution: it hurt a friend, so the next hit burns")
	hero.intent.move = hero.global_position.direction_to(orc.global_position)
	hero.stamina = hero.max_stamina
	hero._begin_dodge()
	check(hero.has_effect("pursuing"), "Pursuing Step: a dodge toward it")
	hero._enter(Fighter.State.FREE)
	hero.intent.move = Vector3.ZERO
	# Protection: shield up beside a friend.
	hero.protects = true
	hero.add_effect("shield_up", 5.0)
	var guard_was := hero.shield_guard
	check(is_equal_approx(Spells.protect(orc, friend, 40.0), 20.0) and hero.shield_guard < guard_was, "Protection halves a blow on a friend beside you, and the shield pays")
	check(is_equal_approx(Spells.protect(orc, friend, 40.0), 40.0), "once every few seconds")
	hero.protects = false
	hero.effects.erase("shield_up")
	# Warding Bond, the Aura of Protection, and Lay on Hands' cure.
	friend.bonded_to = hero
	friend.add_effect("warded", INF)
	var mine := hero.hp
	var theirs := friend.hp
	friend.take_damage(40.0, orc, "Slash")
	check(hero.hp < mine and is_equal_approx(mine - hero.hp, theirs - friend.hp), "Warding Bond: you take what they take")
	friend.effects.erase("warded")
	check(Spells.aura(friend) >= 0.1, "the Aura reaches a friend close by")
	theirs = friend.hp
	friend.take_damage(40.0)
	var eased := theirs - friend.hp
	friend.global_position = Vector3(8, 0.02, 0)
	theirs = friend.hp
	friend.take_damage(40.0)
	check(eased < theirs - friend.hp, "and turns some of a trap's or a burst's harm")
	friend.global_position = Vector3(1.2, 0.02, -0.6)
	friend.hp = friend.max_hp
	hero.hp = hero.max_hp
	friend.add_effect("bleed", 6.0)
	var pool := ClassFeatures.pool(hero)
	check(ClassFeatures.lay_on_hands(hero) == "" and not friend.has_effect("bleed") and is_equal_approx(pool - ClassFeatures.pool(hero), ClassFeatures.CURE), "Lay on Hands cures bleeding for 5 points")
	arena.queue_free()


func _test_paladin_screens() -> void:
	section("choosing a Paladin's Oath, Style and spells")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	main.create_character()
	await ticks(3)
	var screen: CreatorScreen = main._ui.get_child(0)
	screen.sheet.job = "Paladin"
	screen.sheet.tidy()
	screen._refresh()
	await ticks(1)
	var labels := screen.titles()
	check("Oath" in labels and not "Calling" in labels and screen._about_calling().contains("Avenger"), "creation asks a Paladin for an Oath")
	main.free()
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	Run.start_party(HeroKits.fill_party(_paladin()), 36, "barrow", true)
	Run.coins = 500
	main.enter_town()
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	Run.party[0].exp = CharacterSheet.exp_for(2)
	Journey.pending.clear()
	main._do_training([0])
	await ticks(2)
	check(main._pause_menu.heading.ends_with("Fighting Style"), "level 2: a Fighting Style first")
	main._pause_menu.buttons[2][1].call()
	await ticks(2)
	check(main._sheet_of(0).style == "Great Weapon Fighting" and main._pause_menu.heading.ends_with("a new cantrip"), "then a cantrip")
	for k in 2:
		main._pause_menu.buttons[0][1].call()
		await ticks(2)
	var sheet: CharacterSheet = main._sheet_of(0)
	check(sheet.spells.size() == 3 and "searing_smite" in sheet.spells and main._pause_menu.heading == "Training", "a spell, and the Oath's Searing Smite (%s)" % str(sheet.spells))
	check("refocus" in Run.party[0].data.abilities and Run.party[0].data.specials == ["divine_smite"] and Run.party[0].data.cantrips.size() == 1, "on the bar, on X, and the cantrip on Y")
	main._pause_menu.queue_free()
	main._caster_spells(0, "")
	await ticks(1)
	var swap: Array = main._pause_menu.buttons.filter(func(b: Array) -> bool: return str(b[0]).begins_with("Swap"))
	var was: String = main._sheet_of(0).chosen_spells(false)[0]
	swap[1][1].call()
	await ticks(1)
	main._pause_menu.buttons[0][1].call()
	await ticks(1)
	check(not was in main._sheet_of(0).spells and main._pause_menu.heading.begins_with("Spells"), "spells can be swapped in the yard")
	for c in main._ui.get_children():
		if c is DiceTray:
			c.free()
	main.free()


func _domain(domain: String, level := 5) -> CharacterSheet:
	var sheet := _cleric(level)
	sheet.calling_choice = domain
	sheet.tidy_feats()
	return sheet


func _test_domains_sheet() -> void:
	section("the Cleric's Domains on paper")
	check(Spells.DOMAINS.size() == 5, "five Domains")
	for domain: String in Spells.DOMAINS:
		var sheet := _domain(domain)
		var granted := Spells.granted("Cleric", domain, 5)
		check(granted.all(func(id: String) -> bool: return id in sheet.spells) and sheet.chosen_spells(false).size() == sheet.spell_choices(false)
			and sheet.chosen_spells(true).size() == mini(sheet.spell_choices(true), Spells.open_to("Cleric", domain, 5, true, sheet.spell_colours()).size()), "%s: its spells, and the rest chosen (%s; %d of %d, %d of %d)" % [domain, sheet.spells, sheet.chosen_spells(false).size(), sheet.spell_choices(false), sheet.chosen_spells(true).size(), sheet.spell_choices(true)])
		check(sheet.channels().size() == (1 if domain == "Forge" else 2) and sheet.channel in sheet.channels(), "%s: its Channel Divinity" % domain)
	var life: Dictionary = HeroKits.fighter_data(_domain("Life")).features
	check(life.disciple == 1.0 and life.preserve == 200.0 and life.blessed_healer == 1.0 and not HeroKits.fighter_data(_domain("Life", 3)).features.has("blessed_healer"),
		"Life: Disciple, Preserve Life (5 x level), Blessed Healer from 4")
	var war := _domain("War")
	check(war.gear_tier("arsenal") == _domain("Hearth").gear_tier("arsenal") + 1 and HeroKits.fighter_data(war).features.war_priest >= 1.0
		and HeroKits.fighter_data(war).features.war_blessing == 1.0, "War: a higher Arsenal tier, War Priest, War God's Blessing")
	var solar: Dictionary = HeroKits.fighter_data(_domain("Solar")).features
	check(solar.warding_flare >= 1.0 and solar.radiance == 128.0 and solar.has("sunlit") and "holy_flame" in _domain("Solar").spells,
		"Solar: Warding Flare, Radiance of the Dawn (2d10 + level), Sunlit Soul, Holy Flame")
	var forge := _domain("Forge")
	var hearth_data := HeroKits.fighter_data(_domain("Hearth"))
	var forge_data := HeroKits.fighter_data(forge)
	check("INT (Knowledge)" in forge.given_skills() and forge_data.features.forge_soul == 16.0 and forge_data.armor > hearth_data.armor,
		"Forge: Trained in Knowledge; Soul of the Forge, and more Defense in Heavy armour")
	forge.forge = "weapon"
	check(HeroKits.fighter_data(forge).style_damage == forge_data.style_damage + HeroKits.HP_SCALE, "Blessing of the Forge: a weapon hits harder")
	forge.forge = "armour"
	check(HeroKits.fighter_data(forge).armor > forge_data.armor, "or armour turns more")
	check(CharacterSheet.from_dict(forge.to_dict()).forge == "armour", "kept on the sheet")


func _test_domains_duel() -> void:
	section("the Cleric's Domains in a duel")
	get_tree().paused = false  # the screens before leave the game paused
	var arena := _arena()
	var friend := Fighter.spawn("warrior", HeroKits.fighter_data(_paladin(1)), Fighter.Faction.PARTY)
	arena.add_child(friend)
	friend.global_position = Vector3(1.5, 0.02, 0)
	var orc := _dummy(arena, Vector3(0, 0, -1.8))
	orc.rotation.y = PI
	# Life.
	var life := Fighter.spawn("cleric", HeroKits.fighter_data(_domain("Life")), Fighter.Faction.PARTY)
	arena.add_child(life)
	life.global_position = Vector3(0, 0.02, 0)
	await ticks(2)
	check(Domains.disciple(life, "natural_healing") == 24.0, "Disciple of Life: a level 1 spell heals 24 more")
	friend.hp = friend.max_hp * 0.2
	check(Domains.preserve_life(life) == "" and friend.hp > friend.max_hp * 0.2 and friend.hp <= friend.max_hp * 0.5 + 0.01, "Preserve Life: up to half, no further")
	life.hp = life.max_hp * 0.5
	var hp := life.hp
	Domains.blessed_healer(life, friend, "natural_healing")
	check(life.hp > hp, "Blessed Healer: healing a friend heals the Cleric")
	friend._die()
	check(Domains.rekindle_target(life, 2.2) == friend, "Rekindle Life: a friend just dead")
	Domains.rekindle(life, friend)
	check(friend.is_up(), "breathes again")
	life.retire()
	# War.
	var war := Fighter.spawn("cleric", HeroKits.fighter_data(_domain("War")), Fighter.Faction.PARTY)
	arena.add_child(war)
	war.global_position = Vector3(0, 0.02, 0)
	await ticks(2)
	var swing := Attack.from_weapon(war.weapon, Dir.TOP, false)
	swing.damage = 20.0
	hp = orc.hp
	Domains.landed(war, orc, swing)
	check(orc.hp < hp and Domains.uses_left(war, "war_priest") == int(war.feature("war_priest")) - 1, "War Priest: a blow lands again")
	hp = orc.hp
	Domains.landed(war, orc, swing)
	check(orc.hp == hp, "not again so soon")
	check(Domains.guided_strike(war) == "" and war.has_effect("guided_strike") and friend.has_effect("guided_strike"), "Guided Strike, and War God's Blessing")
	check(Domains.true_strike(war, orc, swing) and not war.has_effect("guided_strike"), "the guided blow gets past every defence, once")
	Domains.secured(war)
	check(Domains.uses_left(war, "war_priest") == int(war.feature("war_priest")), "a node secured: War Priest back")
	war.retire()
	friend.effects.erase("guided_strike")
	# Solar.
	var solar := Fighter.spawn("cleric", HeroKits.fighter_data(_domain("Solar")), Fighter.Faction.PARTY)
	arena.add_child(solar)
	solar.global_position = Vector3(0, 0.02, 0)
	await ticks(2)
	var heavy := Attack.from_weapon(orc.weapon, Dir.TOP, true)
	check(Domains.flare(friend, orc, heavy) == Domains.FLARE and solar.spent.get("warding_flare", 0) == 1, "Warding Flare: a heavy blow at a friend is dazzled")
	check(Domains.flare(friend, orc, Attack.from_weapon(orc.weapon, Dir.TOP, false)) == 1.0, "a light one isn't")
	hp = orc.hp
	check(Domains.radiance(solar) == "" and orc.has_effect("glowing"), "Radiance of the Dawn: foes near glow")
	await ticks(int(Spells.GLOW * 60.0) + 10)
	check(orc.hp < hp, "and burn")
	solar.target = orc
	solar.mana_dice = 8
	hp = orc.hp
	check(Spells.cast(solar, "kindle") == "", "Kindle")
	await ticks(int(Spells.GLOW * 60.0) + 10)
	check(orc.hp < hp, "the foe catches fire (%s)" % str(orc.effects.keys()))
	solar.retire()
	# Forge.
	var forge := Fighter.spawn("cleric", HeroKits.fighter_data(_domain("Forge")), Fighter.Faction.PARTY)
	arena.add_child(forge)
	forge.global_position = Vector3(0, 0.02, 0)
	await ticks(2)
	check(Domains.soak(forge, 100.0, "Heat") == 84.0 and Domains.soak(forge, 100.0, "Cold") == 100.0, "Soul of the Forge: Heat does 16 less")
	Domains.protect(forge, "elemental_protection")
	check(forge.has_effect("protected_heat") and friend.has_effect("protected_heat") and Domains.soak(friend, 100.0, "Heat") == 50.0,
		"Elemental Protection: Heat, with no foe dealing another element")
	hp = orc.hp
	Domains.overheat(forge, orc, 2)
	check(orc.hp < hp and orc.has_effect("overheated") and Spells.holding(forge, "overheat"), "Overheat: the foe's metal burns")
	check(not friend.has_effect("protected_heat"), "and the protection, held before, ends")
	hp = orc.hp
	await ticks(int(Spells.TURN * 60.0) + 10)
	check(orc.hp < hp, "and burns again while held")
	Spells.lose_focus(forge)
	forge.retire()


func _cleric(level := 1) -> CharacterSheet:
	var sheet: CharacterSheet = HeroKits.companions()[0]
	sheet.tidy()
	sheet.at_level(level)
	return sheet


func _test_cleric_sheet() -> void:
	section("the Cleric on paper")
	var c1 := _cleric()
	check(c1.calling_choice == "Hearth" and c1.chosen_spells(true).size() == 2 and c1.chosen_spells(false).size() == 0, "level 1: the Hearth, whose three count toward three cantrips and two spells (%s)" % str(c1.spells))
	check(["hearthflame", "sanctuary", "mend_wounds"].all(func(id: String) -> bool: return id in c1.spells), "and the Hearth's own: Hearthflame, Sanctuary and Mend Wounds")
	check(c1.mana_pool()[0] >= 2, "two class mana dice at least")
	var c4 := _cleric(4)
	var c5 := _cleric(5)
	check(c4.chosen_spells(true).size() == 3, "a fourth cantrip waits: White and Red have only three to choose")
	check(c5.chosen_spells(false).size() == 3 and "wall_of_hearthfire" in c5.spells and "hearths_welcome" in c5.spells, "level 5: six prepared, three of them the Domain's, and Hearth's Welcome, which takes no button")
	check("guardian_spirits" in Spells.open_to("Cleric", "Hearth", 5, false) and not "guardian_spirits" in Spells.open_to("Cleric", "Hearth", 4, false), "level 3 spells at level 5")
	check(not "hearthflame" in Spells.open_to("Cleric", "Hearth", 1, true) and "hearthflame" in Spells.open_to("Paladin", "Avenger", 2, true), "what the Domain gives isn't chosen")
	var back := CharacterSheet.from_dict(c5.to_dict())
	check(back.spells == c5.spells and back.calling_choice == "Hearth", "kept on the sheet")
	var d1 := HeroKits.fighter_data(c1)
	var d2 := HeroKits.fighter_data(_cleric(2))
	var d5 := HeroKits.fighter_data(c5)
	check(d1.specials.size() == 1 and Spells.cost(d1.specials[0]) > 0 and d1.cantrips.size() == 3 and d1.abilities[0] == "refocus", "level 1: a spell on X, the cantrips on Y, Refocus first on the bar")
	var old := ["shield_bash", "force_wave", "dispel", "mend", "brace", "war_cry", "tongues", "rescue", "hush", "second_wind"]
	check(not old.any(func(id: String) -> bool: return id in d1.specials or id in d5.abilities), "the old powers are gone")
	check("channel_divinity" in d2.abilities and not "destroy_the_profane" in d2.abilities and not "channel_divinity" in d1.abilities, "one Channel Divinity button from level 2")
	var c2 := _cleric(2)
	var both: Array[String] = ["destroy_the_profane", "warmth_of_home"]
	check(c2.channel == "destroy_the_profane" and c2.channels() == both, "it calls on Destroy the Profane, or the Hearth's Warmth of Home")
	c2.channel = "warmth_of_home"
	check(CharacterSheet.from_dict(c2.to_dict()).channel == "warmth_of_home", "the choice is kept")
	check(not "hearths_welcome" in d5.abilities and not "hearths_welcome" in d5.specials and d5.abilities.size() <= 8, "camp spells take no button")
	check(d2.features.channel == 1.0 and d5.features.channel == 2.0 and HeroKits.fighter_data(_cleric(3)).features.sacred_strike == 28.0
		and d5.features.destroys == 1.0 and not d2.features.has("sacred_strike"), "Channel Divinity once, twice at 5; Sacred Strike at 3; destroying at 5")
	var d4 := HeroKits.fighter_data(c4)
	check(d4.features.hearthguard == 1.0 and "Cold" in d4.resists and not d2.features.has("hearthguard"), "Hearthguard at 4")
	check(d1.steady == c1.trained("CON (Concentration)"), "steady with CON (Concentration)")


func _test_cleric_duel() -> void:
	section("the Cleric in a duel")
	var arena := _arena()
	var hero := Fighter.spawn("cleric", HeroKits.fighter_data(_cleric(5)), Fighter.Faction.PARTY)
	var friend := Fighter.spawn("warrior", HeroKits.fighter_data(_paladin(1)), Fighter.Faction.PARTY)
	arena.add_child(hero)
	arena.add_child(friend)
	hero.global_position = Vector3(0, 0.02, 0)
	friend.global_position = Vector3(1.5, 0.02, 0)
	hero.mana_dice = 8
	hero.rng.seed = 3
	var skel := Fighter.spawn("skeleton", Enemies.data("skeleton"), Fighter.Faction.DENIZEN)
	arena.add_child(skel)
	skel.global_position = Vector3(0, 0.02, -4)
	await ticks(2)
	# Destroy the Profane: at level 5 an ordinary undead falls.
	check(Spells.destroy_the_profane(hero) == "" and not Spells.channel_left(hero) == false, "Destroy the Profane, one use of two")
	await ticks(45)
	check(skel.state == Fighter.State.DEAD, "the skeleton is destroyed")
	# At level 2 it's frightened instead, until something hurts it.
	var low := Fighter.spawn("cleric", HeroKits.fighter_data(_cleric(2)), Fighter.Faction.PARTY)
	arena.add_child(low)
	low.global_position = Vector3(10, 0.02, 0)
	var zombie := Fighter.spawn("zombie", Enemies.data("zombie"), Fighter.Faction.DENIZEN)
	arena.add_child(zombie)
	zombie.global_position = Vector3(10, 0.02, -4)
	await ticks(2)
	check(Spells.destroy_the_profane(low) == "" and not Spells.channel_left(low), "a level 2 Cleric's only use")
	await ticks(45)
	check(zombie.has_effect("frightened") and zombie.commanded_by == low, "the zombie is frightened of them")
	zombie.take_damage(5.0, friend)
	check(not zombie.has_effect("frightened"), "until it's hurt")
	low.spent["mana_corrupt"] = 1
	Spells.short_rest(low)
	check(Spells.channel_left(low) and Spells.corrupt(low) == 0, "securing a node is a short rest: Channel Divinity back, Corrupt dice clean")
	zombie.retire()
	low.retire()
	# Warmth of Home, Mend Wounds, Divine Healer.
	friend.hp = friend.max_hp * 0.3
	var was := friend.hp
	check(Spells.warmth_of_home(hero) == "" and friend.hp >= minf(was + hero.feature("warmth"), friend.max_hp) - 0.1, "Warmth of Home heals a friend near you")
	friend.global_position = Vector3(1.0, 0.02, 0)
	friend.hp = friend.max_hp * 0.3
	was = friend.hp
	check(Spells.cast(hero, "mend_wounds") == "" and friend.hp >= was + 3.0 * 8.0 + hero.feature("divine_healer") - 0.1, "Mend Wounds, with Divine Healer")
	# A companion Cleric with the moment to spare mends anyone hurt, not only the badly hurt.
	var tender := AllyBrain.new(hero, null)
	friend.hp = friend.max_hp * 0.95
	hero.cooldowns.erase("mend_wounds")
	check(not tender._tend(), "out of a fight: barely scratched, nobody bothers")
	friend.hp = friend.max_hp * 0.7
	tender._ability_wait = 0.0  # a fresh brain waits a moment before its first
	check(tender._heal_move(0.7) == "mend_wounds" and tender._tend() and (hero.intent.ability >= 0 or hero.intent.special >= 0),
		"out of a fight: a friend at 70% gets Mend Wounds")
	hero.intent.ability = -1
	hero.intent.special = -1
	tender.free()
	# Sacred Strike, once a turn.
	var orc := _dummy(arena, Vector3(0, 0, -1.8))
	await ticks(1)
	var first := ClassFeatures.extra_damage(hero, orc, false, false)
	var second := ClassFeatures.extra_damage(hero, orc, false, false)
	check(first >= 28.0 and second < 28.0, "Sacred Strike: 1d6 once every few seconds")
	# Prayer of Mending wants a quiet moment.
	check(Spells.cast(hero, "prayer_of_mending") != "", "no Prayer of Mending with a foe aware of you")
	orc.pacified = true
	friend.hp = friend.max_hp * 0.3
	was = friend.hp
	check(Spells.cast(hero, "prayer_of_mending") == "" and friend.hp > was, "with none, it heals")
	orc.pacified = false
	# Guardian Spirits.
	var hp := orc.hp
	check(Spells.cast(hero, "guardian_spirits") == "" and hero.has_effect("guardian_spirits"), "Guardian Spirits circle you")
	Spells.tend_spirits(hero, 0.1)
	check(orc.hp < hp and orc.has_effect("slowed"), "and burn and slow a foe close by")
	hp = orc.hp
	Spells.tend_spirits(hero, 0.1)
	check(is_equal_approx(orc.hp, hp), "every few seconds, not every moment")
	# Searing Daylight.
	hero.mana_tapped = 0
	hero.spent.erase("mana_corrupt")
	check(Spells.cast(hero, "searing_daylight") == "" and is_equal_approx(hero.brightness(), 1.0) and Spells.in_daylight(friend), "Searing Daylight lights you and those near you")
	# Wall of Hearthfire.
	hero.mana_tapped = 0
	hero.spent.erase("mana_corrupt")
	hero.rotation.y = 0.0
	check(Spells.cast(hero, "wall_of_hearthfire") == "" and Spells.holding(hero, "wall_of_hearthfire"), "a Wall of Hearthfire, held")
	await ticks(1)
	var walls := get_tree().get_nodes_in_group("hearth_walls")
	check(walls.size() == 1 and (walls[0] as HearthWall).touches(hero.global_position + hero.forward() * HearthWall.AHEAD + hero.global_basis.x * 3.0)
		and not (walls[0] as HearthWall).touches(hero.global_position), "across your way, ahead of you")
	Spells.lose_focus(hero)
	await ticks(2)
	check(get_tree().get_nodes_in_group("hearth_walls").is_empty(), "and gone when you let go")
	# Hearthguard: dread comes slower near a Hearth Cleric of level 4.
	friend.dread_meter = 0.0
	friend.add_dread_meter(0.5)
	check(is_equal_approx(friend.dread_meter, 0.5 * Spells.HEARTH_DREAD), "Hearthguard: dread comes slower close by")
	# Trained in CON (Concentration): a heavy blow doesn't break it.
	hero.data.steady = true
	hero.mana_tapped = 0
	hero.spent.erase("mana_corrupt")
	Spells.cast(hero, "bless")
	hero._enter(Fighter.State.FREE)
	hero.guard = Dir.LEFT
	orc.rotation.y = PI
	hero.receive_attack(orc, Attack.from_weapon(orc.weapon, Dir.TOP, true))
	check(Spells.holding(hero, "bless"), "steady: a heavy blow doesn't end Concentration")
	arena.queue_free()


func _test_cleric_camp() -> void:
	section("the Cleric at camp")
	Run.start_party(HeroKits.fill_party(_cleric(3)), 37, "barrow", true)
	var j := Journey.new()
	j.supplies = 500
	j.profile = 3
	j.low = 2
	var plain := j.camp()
	check(j.profile == 2 and 500 - j.supplies == j.needed(j.eats()), "a plain camp: the Profile to the floor, 10 each (5 for Mott)")
	j.profile = 3
	j.supplies = 500
	var kept := j.camp(false, true, true)
	check(j.profile == 1 and 500 - j.supplies == j.mouths() * 5 and not kept.found, "a Hearth camp with Hearth's Welcome: past the floor, 5 each, nobody gets in")
	check(plain.has("found"), "")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	Run.coins = 500
	main.enter_town()
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	main._caster_spells(0, "")
	await ticks(1)
	check(main._pause_menu.heading.begins_with("Spells") and main._pause_menu.buttons.any(func(b: Array) -> bool: return str(b[0]).begins_with("Prepare")), "a Cleric prepares spells in town")
	var hp: float = Run.party[0].hp
	var was: String = main._sheet_of(0).chosen_spells(false)[0]
	var prepare: Array = main._pause_menu.buttons.filter(func(b: Array) -> bool: return str(b[0]).begins_with("Prepare %s" % Spells.spell_name(was)))
	prepare[0][1].call()
	await ticks(1)
	main._pause_menu.buttons[0][1].call()
	await ticks(1)
	check(not was in main._sheet_of(0).spells and Run.party[0].hp == hp, "another spell prepared, and nobody healed by it")
	check(main._level.heroes[0].abilities == Run.party[0].data.abilities, "the hero in front of you has it now")
	main._pause_menu.queue_free()
	main._on_camped()
	await ticks(1)
	check(main._pause_menu.heading == "The camp" and str(main._pause_menu.buttons[0][0]).begins_with("Prepare spells"), "after a campfire, a Cleric may prepare others")
	main.free()


# --- The Rogue ---

func _rogue_path(path: String, level := 5) -> CharacterSheet:
	var sheet := _rogue(level)
	sheet.calling_choice = path
	sheet.tidy_rogue()
	return sheet


func _test_rogue_paths_sheet() -> void:
	section("the Rogue's subclasses on paper")
	check(_rogue(1).calling_choice == "" and _rogue(2).calling_choice == "Thief", "none at level 1; the Thief unless chosen")
	var five: Array[String] = ["Thief", "Assassin", "Scout", "Chirurgeon", "Saboteur"]
	check(RoguePaths.subclasses() == five, "five subclasses")
	var assassin := HeroKits.fighter_data(_rogue_path("Assassin"))
	check(assassin.features.assassinate == 1.0 and assassin.features.killing_blow == 1.0 and "INT (Alchemy)" in _rogue_path("Assassin").given_skills(),
		"Assassin: Assassinate, Killing Blow, Alchemy")
	var scout := _rogue_path("Scout")
	check(HeroKits.fighter_data(scout).features.mobility == RoguePaths.MOBILITY and "INT (Survival)" in scout.all_specialties()
		and "PER (Awareness)" in scout.all_specialties() and scout.specialties.size() == Exploits.specialty_count(5), "Scout: Mobility, and Survival and Awareness as specialties besides")
	check(RoguePaths.scouts_ahead(HeroKits.fighter_data(scout)) and not RoguePaths.scouts_ahead(HeroKits.fighter_data(_rogue_path("Scout", 3))), "Scout Ahead with advantage from 4")
	var chirurgeon := _rogue_path("Chirurgeon")
	check("first_aid" in chirurgeon.exploits and chirurgeon.chosen_exploits().size() == Exploits.known_count(5) and not "first_aid" in chirurgeon.chosen_exploits(),
		"Chirurgeon: First Aid free (%s)" % str(chirurgeon.exploits))
	var saboteur := _rogue_path("Saboteur")
	var sab_data := HeroKits.fighter_data(saboteur)
	check("sabotage" in saboteur.exploits and "throw_charge" in sab_data.abilities and sab_data.features.charges >= 1.0 and sab_data.features.wrecker == 1.0,
		"Saboteur: Sabotage, charges on the bar, Wrecker")
	check(not "sabotage" in Exploits.open_at(5), "nobody else learns Sabotage")
	var back := CharacterSheet.from_dict(saboteur.to_dict())
	check(back.calling_choice == "Saboteur" and "sabotage" in back.exploits, "kept on the sheet")
	var thief := _rogue_path("Thief")
	thief.calling_choice = "Chirurgeon"
	thief.tidy_rogue()
	check(thief.exploits.count("first_aid") == 1 and thief.chosen_exploits().size() == Exploits.known_count(5), "a known First Aid isn't counted twice")


func _test_rogue_paths_duel() -> void:
	section("the Rogue's subclasses in a duel")
	get_tree().paused = false  # the screens before leave the game paused
	var arena := _arena()
	var friend := Fighter.spawn("warrior", HeroKits.fighter_data(_paladin(1)), Fighter.Faction.PARTY)
	arena.add_child(friend)
	friend.global_position = Vector3(6, 0.02, 0)
	var orc := _dummy(arena, Vector3(0, 0, -1.6))
	orc.rotation.y = PI
	# Assassin.
	var assassin := Fighter.spawn("scout", HeroKits.fighter_data(_rogue_path("Assassin")), Fighter.Faction.PARTY)
	arena.add_child(assassin)
	assassin.global_position = Vector3(0, 0.02, 0)
	await ticks(2)
	var dice := assassin.feature("sneak_attack")
	check(ClassFeatures.extra_damage(assassin, orc, false, false) == dice * 2.0, "Assassinate: a foe that hasn't swung is open, and Killing Blow doubles the dice")
	assassin.sneak_wait = 0.0
	check(ClassFeatures.extra_damage(assassin, orc, false, true) == dice + RoguePaths.ASSASSIN_DIE * HeroKits.HP_SCALE, "an unaware foe: a die more; Killing Blow once a node")
	assassin.sneak_wait = 0.0
	orc.swung = true
	check(ClassFeatures.extra_damage(assassin, orc, false, false) == 0.0, "once it has swung, a fair fight")
	orc.swung = false
	assassin.retire()
	# Scout.
	var scout := Fighter.spawn("scout", HeroKits.fighter_data(_rogue_path("Scout")), Fighter.Faction.PARTY)
	arena.add_child(scout)
	scout.global_position = Vector3(0, 0.02, 0)
	await ticks(2)
	check(RoguePaths.skirmish(scout, Vector3(0, 0, 1)) and not RoguePaths.skirmish(scout, Vector3(0, 0, 1)), "Skirmisher: a dodge away from a foe close by, once every few seconds")
	check(RoguePaths.speed(scout) > 1.0, "Superior Mobility")
	scout.retire()
	# Chirurgeon.
	var surgeon := Fighter.spawn("scout", HeroKits.fighter_data(_rogue_path("Chirurgeon")), Fighter.Faction.PARTY)
	arena.add_child(surgeon)
	surgeon.global_position = Vector3(0, 0.02, 0)
	await ticks(2)
	check(RoguePaths.field_medic(surgeon) == surgeon.feature("sneak_attack") and RoguePaths.field_medic(surgeon) == 0.0, "Field Medic: the Sneak Attack dice on First Aid, once a node")
	orc.swung = true
	orc.add_effect("blinded", 4.0)
	ClassFeatures.extra_damage(surgeon, orc, false, false)
	await ticks(int(Spells.GLOW * 60.0) + 10)
	check(orc.has_effect("bleed"), "Vivisection: the foe bleeds")
	orc.effects.erase("bleed")
	friend.global_position = Vector3(1.0, 0.02, 0)
	check(RoguePaths.tended(friend) == RoguePaths.TENDED, "and a friend beside the Chirurgeon bleeds out slower")
	friend.global_position = Vector3(6, 0.02, 0)
	surgeon.retire()
	# Saboteur.
	var saboteur := Fighter.spawn("scout", HeroKits.fighter_data(_rogue_path("Saboteur")), Fighter.Faction.PARTY)
	arena.add_child(saboteur)
	saboteur.global_position = Vector3(0, 0.02, 0)
	await ticks(2)
	var lost := orc.armor_lost
	RoguePaths.sabotage(orc)
	check(orc.armor_lost > lost or orc.has_effect("sabotaged"), "Sabotage: armour cut, or weapon jammed")
	saboteur.target = orc
	var charges := RoguePaths.charges_left(saboteur)
	var hp := orc.hp
	check(RoguePaths.throw_charge(saboteur) == "" and RoguePaths.charges_left(saboteur) == charges - 1, "a charge thrown")
	await ticks(int(Spells.GLOW * 60.0) + 10)
	check(orc.hp < hp - RoguePaths.CHARGE_DICE * HeroKits.HP_SCALE * 0.5, "it burns, the Sneak Attack dice with it (Wrecker)")
	RoguePaths.secured(saboteur)
	check(RoguePaths.charges_left(saboteur) == charges, "a node secured: charges back")
	saboteur.retire()


func _rogue(level := 1) -> CharacterSheet:
	var sheet: CharacterSheet = HeroKits.companions()[2]
	sheet.tidy()
	sheet.at_level(level)
	return sheet


func _test_rogue_sheet() -> void:
	section("the Rogue on paper")
	var r1 := _rogue()
	check(r1.exploits.is_empty() and r1.calling_choice == "", "level 1: no Exploits, no Thief yet")
	check(r1.specialties.size() == 2 and r1.specialties.all(func(s: String) -> bool: return r1.trained(s)) and "DEX (Stealth)" in r1.specialties,
		"two Specialist skills from those trained, Stealth first (%s)" % str(r1.specialties))
	var r2 := _rogue(2)
	check(r2.calling_choice == "Thief" and r2.exploits.size() == 2, "level 2: the Thief, two Exploits (%s)" % str(r2.exploits))
	var r5 := _rogue(5)
	check(r5.exploits.size() == 4 and r5.specialties.size() == 3, "level 5: four Exploits, three specialties")
	var back := CharacterSheet.from_dict(r5.to_dict())
	check(back.exploits == r5.exploits and back.specialties == r5.specialties and back.calling_choice == "Thief", "kept on the sheet")
	var d1 := HeroKits.fighter_data(r1)
	check(d1.specials.is_empty() and d1.abilities.filter(_not_reading) == ["smoke_pellet", "caltrops", "throw_dagger"], "level 1: the kit's buttons, nothing on X and Y (%s)" % str(d1.abilities))
	var old := ["mark", "disarm", "vanish", "pebble", "sleep_dart", "snare", "smoke", "throwing_knife", "viper_lunge", "cutthroat"]
	check(not (d1.specials + d1.abilities).any(func(id: String) -> bool: return id in old), "the scout's old powers are gone")
	var d2 := HeroKits.fighter_data(r2)
	check(d2.specials == ["cheap_shot"] and d2.abilities[0] == "cunning_action" and "feint" in d2.abilities, "level 2: a strike Exploit on X, Cunning Action first on the bar (%s / %s)" % [str(d2.specials), str(d2.abilities)])
	check(d2.features.exploit_dice == 2.0 and d2.features.exploit_sides == 4.0 and d2.features.fast_hands == Exploits.FAST_HANDS and not d2.features.has("uncanny"), "two d4 Exploit Dice, and Fast Hands")
	var d5 := HeroKits.fighter_data(r5)
	check(d5.features.exploit_dice == 4.0 and d5.features.exploit_sides == 6.0 and d5.features.has("uncanny") and d5.features.has("evasion") and d5.features.has("supreme_sneak"),
		"level 5: four d6, Uncanny Dodge, Evasion, Supreme Sneak")
	check(is_equal_approx(d5.features.sneak_attack, 3 * 3.5 * HeroKits.HP_SCALE), "Sneak Attack: three dice at level 5")
	check(d1.tags.sneaky, "a shortsword is Finesse: Sneak Attack works with it")
	# Magpie: Simple gear of any class at level 4.
	check(not Catalog.usable("Spatha", _rogue(3).proficiency()) and Catalog.usable("Spatha", _rogue(4).proficiency()), "Magpie: a Fighter's Simple sword at level 4")
	# Specialist: a d4 more in the tray.
	var with := Journey.bonus_dice(d1, "DEX (Stealth)")
	var plain := CharacterSheet.from_dict(r1.to_dict())
	plain.specialties.clear()
	plain.specialties.append("DEX (Agility)")
	check(with.size() == Journey.bonus_dice(HeroKits.fighter_data(plain), "DEX (Stealth)").size() + 1 and 4 in with, "Specialist: a d4 on the skill")
	# Patter: a die on Oration, as many a day as Exploit Dice.
	Exploits._town = {}
	r2.exploits.assign(["patter", "cheap_shot"])
	var talker := HeroKits.fighter_data(r2)
	check(Exploits.town_die(talker, "CHA (Oration)") == 4 and Exploits.town_die(talker, "CHA (Oration)") == 4, "Patter: a d4 on Oration, and looking doesn't use it")
	Exploits.town_die(talker, "CHA (Oration)", true)
	Exploits.town_die(talker, "CHA (Oration)", true)
	check(Exploits.town_die(talker, "CHA (Oration)") == 0 and Exploits.town_die(talker, "DEX (Sleight of Hand)") == 0, "two a day at level 2, and not on other skills")
	Exploits._town = {}


func _test_rogue_duel() -> void:
	section("the Rogue in a duel")
	var arena := _arena()
	var sheet := _rogue(5)
	sheet.exploits.assign(["cheap_shot", "slip_away", "expose_weakness", "sudden_escape"])
	var rogue := Fighter.spawn("scout", HeroKits.fighter_data(sheet), Fighter.Faction.PARTY)
	var friend := Fighter.spawn("warrior", HeroKits.fighter_data(_paladin(1)), Fighter.Faction.PARTY)
	arena.add_child(rogue)
	arena.add_child(friend)
	rogue.global_position = Vector3(0, 0.02, 0)
	friend.global_position = Vector3(6, 0.02, 0)
	rogue.rng.seed = 5
	var orc := _dummy(arena, Vector3(0, 0, -1.6))
	await ticks(2)
	# Sneak Attack wants an edge.
	check(ClassFeatures.extra_damage(rogue, orc, false, false) == 0.0, "no Sneak Attack in a fair fight")
	orc.add_effect("blinded", 4.0)
	check(is_equal_approx(ClassFeatures.extra_damage(rogue, orc, false, false), 3 * 3.5 * HeroKits.HP_SCALE), "on a blinded foe, three dice")
	check(ClassFeatures.extra_damage(rogue, orc, false, false) == 0.0, "once every few seconds")
	rogue.sneak_wait = 0.0
	rogue.gear_tags.sneaky = false
	check(ClassFeatures.extra_damage(rogue, orc, false, false) == 0.0, "not with a heavy club")
	check(ClassFeatures.extra_damage(rogue, orc, false, false, true) > 0.0, "but a thrown blade or a shot will do")
	rogue.gear_tags.sneaky = true
	orc.effects.erase("blinded")
	# Cheap Shot: the die on the blow, and the foe's next blow halved.
	var swing := Attack.from_special(Abilities.DATA.cheap_shot.attack.merged({"name": "Cheap Shot"}), Dir.TOP)
	swing.feat = "cheap_shot"
	var hp := orc.hp
	Exploits.on_hit(rogue, orc, swing)
	check(orc.hp < hp and Exploits.dice_left(rogue) == 3 and orc.has_effect("cheap_shot"), "Cheap Shot spends a die and marks the foe")
	orc.begin_attack(false)
	var halved := orc.attack.damage
	orc._enter(Fighter.State.FREE)
	orc.begin_attack(false)
	check(is_equal_approx(halved * 2.0, orc.attack.damage) and not orc.has_effect("cheap_shot"), "its next blow is halved, only that one")
	orc._enter(Fighter.State.FREE)
	# Expose Weakness: the next friend to hit adds the die.
	swing.feat = "expose_weakness"
	Exploits.on_hit(rogue, orc, swing)
	check(orc.has_effect("weakness") and orc.weakness > 0.0, "Expose Weakness marks it")
	check(Exploits.exposed(rogue, orc) == 0.0, "not for the Rogue who found it")
	check(ClassFeatures.extra_damage(friend, orc, false, false) >= orc.weakness and not orc.has_effect("weakness"), "a friend's hit adds the die, once")
	# Slip Away: a blow that catches you mid-dodge misses, for a die.
	var left := Exploits.dice_left(rogue)
	rogue._enter(Fighter.State.DODGE)
	rogue.state_time = Fighter.IFRAMES.y + 0.05
	check(rogue.receive_attack(orc, Attack.from_weapon(orc.weapon, Dir.TOP, false)) == Fighter.Result.DODGED and Exploits.dice_left(rogue) == left - 1, "Slip Away")
	rogue._enter(Fighter.State.FREE)
	# Out of dice, the strikes are only blows.
	rogue.spent.exploits = rogue.feature("exploit_dice")
	swing.feat = "cheap_shot"
	Exploits.on_hit(rogue, orc, swing)
	check(not orc.has_effect("cheap_shot"), "with no dice left, an Exploit strike is a plain blow")
	Exploits.secured(rogue)
	check(Exploits.dice_left(rogue) == 4, "a node secured brings them back")
	# Sudden Escape.
	var escaped := 0
	for i in 4:
		rogue.effects.erase("rooted")
		rogue.add_effect("rooted", 2.0)
		escaped += 0 if rogue.has_effect("rooted") else 1
	check(escaped > 0 and Exploits.dice_left(rogue) == 0, "Sudden Escape: a die frees you on a 3 or more (%d of 4)" % escaped)
	rogue.effects.erase("rooted")
	rogue.add_effect("rooted", 2.0)
	check(rogue.has_effect("rooted"), "and with no dice, you're caught")
	rogue.effects.erase("rooted")
	Exploits.short_rest(rogue)
	# Uncanny Dodge and Evasion.
	check(Exploits.uncanny(rogue) == 0.5 and Exploits.uncanny(rogue) == 1.0, "Uncanny Dodge halves one blow every few seconds")
	rogue._blasted = true
	var free := rogue._soaked(100.0, orc, "Fire")
	rogue._enter(Fighter.State.DODGE)
	var dodging := rogue._soaked(100.0, orc, "Fire")
	rogue._blasted = false
	rogue._enter(Fighter.State.FREE)
	check(free > 0.0 and dodging == 0.0, "Evasion: bursts halved, and nothing mid-dodge")
	# Feint: the next blow can't be parried.
	rogue.global_position = Vector3(0, 0.02, 0)
	orc.global_position = Vector3(0, 0.02, -1.6)
	orc.rotation.y = PI
	rogue.rotation.y = 0.0
	orc.guard = Dir.TOP
	var light := Attack.from_weapon(rogue.weapon, Dir.TOP, false)
	light.dir = Dir.TOP
	orc._enter(Fighter.State.PARRY)
	check(orc.receive_attack(rogue, light) == Fighter.Result.PARRIED, "a matched guard parries a plain blow")
	check(Exploits.use(rogue, "feint") == "" and rogue.has_effect("feinting"), "Feint")
	orc._enter(Fighter.State.PARRY)
	check(orc.receive_attack(rogue, light) == Fighter.Result.HIT, "and the next blow can't be parried")
	Exploits.on_hit(rogue, orc, light)
	check(not rogue.has_effect("feinting"), "it's spent on the hit")
	orc._enter(Fighter.State.FREE)
	# Throw Grit: blinded, unless it dodges.
	check(Exploits.use(rogue, "throw_grit") == "", "Throw Grit")
	await ticks(45)
	check(orc.has_effect("blinded"), "blinds the foe")
	orc._enter(Fighter.State.PARRY)
	check(orc.receive_attack(rogue, light) == Fighter.Result.HIT, "a blinded foe can't parry")
	orc._enter(Fighter.State.FREE)
	# First Aid.
	rogue.hp = rogue.max_hp * 0.4
	hp = rogue.hp
	check(Exploits.use(rogue, "first_aid") == "" and rogue.hp > hp, "First Aid patches you up")
	arena.queue_free()


func _test_rogue_kit() -> void:
	section("the Rogue's kit")
	var arena := _arena()
	var rogue := Fighter.spawn("scout", HeroKits.fighter_data(_rogue(2)), Fighter.Faction.PARTY)
	arena.add_child(rogue)
	rogue.global_position = Vector3(0, 0.02, 0)
	var pack := Backpack.new()
	pack.cols = 6
	for item_name in ["Caltrops", "Dagger", "Smoke Pellet"]:
		pack.stow(Items.gear(item_name))
	Exploits.refit(rogue, pack)
	check(rogue.abilities.has("caltrops") and rogue.abilities.has("throw_dagger") and rogue.abilities.has("smoke_pellet"), "the pack gives the buttons")
	var orc := _dummy(arena, Vector3(0, 0, -6))
	await ticks(2)
	check(Exploits.use(rogue, "caltrops") == "" and Exploits.use(rogue, "caltrops") != "", "Caltrops, one bag")
	await ticks(1)
	var spikes: Caltrops = null
	for child in arena.get_children():
		if child is Caltrops:
			spikes = child
	orc.global_position = spikes.global_position + Vector3(0, 0.02, 0)
	var hp := orc.hp
	await ticks(3)
	check(orc.has_effect("slowed") and orc.hp < hp, "a foe who crosses them is slowed and nicked")
	hp = orc.hp
	await ticks(3)
	check(is_equal_approx(orc.hp, hp), "once")
	orc.global_position = Vector3(0, 0.02, -6)
	rogue.look_at(orc.global_position * Vector3(1, 0, 1) + Vector3(0, rogue.global_position.y, 0), Vector3.UP, true)
	check(Exploits.use(rogue, "throw_dagger") == "" and rogue.thrown_daggers == 1 and not pack.items().any(func(i: Dictionary) -> bool: return i.name == "Dagger"), "a dagger thrown")
	Exploits.secured(rogue)
	check(rogue.thrown_daggers == 0 and pack.items().any(func(i: Dictionary) -> bool: return i.name == "Dagger"), "and found again once the node is secured")
	check(Exploits.use(rogue, "smoke_pellet") == "" and not pack.items().any(func(i: Dictionary) -> bool: return i.name == "Smoke Pellet"), "a smoke pellet, used up")
	# Cunning Action.
	var from := rogue.global_position
	check(Exploits.cunning_action(rogue) == "", "Cunning Action")
	await ticks(20)
	check(rogue.global_position.distance_to(from) > 2.0, "a dash clear (%.1fm)" % rogue.global_position.distance_to(from))
	# The Thief: Supreme Sneak.
	var sneak := Fighter.spawn("scout", HeroKits.fighter_data(_rogue(4)), Fighter.Faction.PARTY)
	var plain := Fighter.spawn("scout", HeroKits.fighter_data(_rogue(1)), Fighter.Faction.PARTY)
	arena.add_child(sneak)
	arena.add_child(plain)
	sneak.global_position = Vector3(10, 0.02, 0)
	plain.global_position = Vector3(10.5, 0.02, 0)
	sneak.carries_lantern = false
	plain.carries_lantern = false
	sneak.crouched = true
	plain.crouched = true
	await ticks(2)
	check(sneak.visibility() <= plain.visibility() and sneak.feature("supreme_sneak") > 0.0, "Supreme Sneak: harder to see, crouched")
	arena.queue_free()


func _test_rogue_cant() -> void:
	section("Rogue's Cant")
	Run.start_party(HeroKits.fill_party(_rogue(1)), 41, "barrow", true)
	var rng := RandomNumberGenerator.new()
	var hero := Fighter.spawn("scout", Run.party[0].data, Fighter.Faction.PARTY)
	var foe := Fighter.spawn("bandit", Enemies.data("bandit"), Fighter.Faction.DENIZEN)
	var pack := FakePack.new()
	pack.race = "bandit"
	pack.disposition = 0.0
	pack.members = [foe]
	var s := ParleySession.new(pack, hero, rng)
	check(is_equal_approx(s.disposition, ParleySession.CANT), "bandits warm to a Rogue in the party")
	var again := ParleySession.new(pack, hero, rng)
	check(is_equal_approx(again.disposition, ParleySession.CANT), "once, not every time they talk")
	hero.free()
	foe.free()


# --- The Ranger ---

func _ranger_path(path: String, level := 5, pick := "") -> CharacterSheet:
	var sheet := _ranger(level)
	sheet.calling_choice = path
	for choice: Array in RangerPaths.CHOICES.get(path, []):
		if pick in choice[1]:
			sheet.set(choice[0], pick)
	sheet.tidy_feats()
	return sheet


func _wizard_path(path: String, level := 5) -> CharacterSheet:
	var sheet := HeroKits.companions()[3]
	sheet.tidy()
	sheet.at_level(level)
	sheet.calling_choice = path
	sheet.tidy_feats()
	return sheet


func _test_wizard_paths_sheet() -> void:
	section("the Wizard's subclasses on paper")
	var three: Array[String] = ["Evoker", "Abjurer", "Bladesinger"]
	check(ArcanePaths.subclasses() == three, "three subclasses")
	var abjurer := _wizard_path("Abjurer")
	check(abjurer.job == "Wizard" and "White" in abjurer.spell_colours() and HeroKits.fighter_data(abjurer).features.arcane_ward > 0.0
		and HeroKits.fighter_data(abjurer).features.projected_ward == 1.0, "Abjurer: White, the Arcane Ward, Projected Ward")
	var singer := _wizard_path("Bladesinger")
	singer.blade = "Rapier"
	singer.tidy_feats()
	var data := HeroKits.fighter_data(singer)
	check(singer.blade == "Rapier" and singer.can_use("Rapier") and singer.can_use("Padded Leathers") and not _wizard_path("Evoker").can_use("Rapier"),
		"Bladesinger: their chosen weapon and light armour")
	check(not singer.can_use("Splint") and not "Greatsword" in Catalog.blades() and not "Shortbow" in Catalog.blades() and "Dagger" in Catalog.blades(), "but not heavy armour, two-handers or bows")
	check("bladesong" in data.abilities and data.features.bladesong >= 1.0 and data.features.song_strike == 1.0, "Bladesong on the bar, and Extra Attack")
	var back := CharacterSheet.from_dict(singer.to_dict())
	check(back.calling_choice == "Bladesinger" and back.blade == "Rapier", "kept on the sheet")
	singer.calling_choice = "Evoker"
	singer.tidy_feats()
	check(singer.blade == "", "no weapon for anyone else")


func _test_wizard_paths_duel() -> void:
	section("the Wizard's subclasses in a duel")
	get_tree().paused = false  # the screens before leave the game paused
	var arena := _arena()
	var friend := Fighter.spawn("warrior", HeroKits.fighter_data(_paladin(1)), Fighter.Faction.PARTY)
	arena.add_child(friend)
	friend.global_position = Vector3(1.5, 0.02, 0)
	var orc := _dummy(arena, Vector3(0, 0, -1.8))
	# Abjurer.
	var abjurer := Fighter.spawn("mage", HeroKits.fighter_data(_wizard_path("Abjurer")), Fighter.Faction.PARTY)
	arena.add_child(abjurer)
	abjurer.global_position = Vector3(0, 0.02, 0)
	await ticks(2)
	ArcanePaths.on_cast(abjurer, "frost_needle")
	check(ArcanePaths.ward_left(abjurer) == 0.0, "a cantrip weaves no ward")
	ArcanePaths.on_cast(abjurer, "ward")
	var cap := abjurer.feature("arcane_ward")
	check(ArcanePaths.ward_left(abjurer) == cap, "a spell weaves the Arcane Ward")
	var hp := abjurer.hp
	abjurer.take_damage(16.0, orc)
	check(abjurer.hp == hp and ArcanePaths.ward_left(abjurer) < cap, "it takes the damage first")
	ArcanePaths.on_cast(abjurer, "ward")
	check(ArcanePaths.ward_left(abjurer) == cap, "a spell mends it")
	hp = friend.hp
	friend.take_damage(10.0, orc)
	check(friend.hp == hp and ArcanePaths.ward_left(abjurer) < cap, "Projected Ward: it takes a friend's damage too")
	friend.take_damage(10.0, orc)
	check(friend.hp < hp, "once every few seconds")
	abjurer.retire()
	# Bladesinger.
	var sheet := _wizard_path("Bladesinger")
	var singer := Fighter.spawn("mage", HeroKits.fighter_data(sheet), Fighter.Faction.PARTY)
	arena.add_child(singer)
	singer.global_position = Vector3(0, 0.02, 0)
	await ticks(2)
	var before := Spells.armour_bonus(singer)
	check(ArcanePaths.bladesong(singer) == "" and singer.has_effect("bladesong") and Spells.armour_bonus(singer) >= before and ArcanePaths.speed(singer) > 1.0,
		"Bladesong: Defense and speed")
	var swing := Attack.from_weapon(singer.weapon, Dir.TOP, false)
	ArcanePaths.landed(singer, swing)
	check(ArcanePaths.quick_cantrip(singer, "frost_needle") and not ArcanePaths.quick_cantrip(singer, "frost_needle"), "Extra Attack: a blow readies one instant cantrip")
	singer.gear_tags.shield = true
	await ticks(2)
	check(not singer.has_effect("bladesong"), "a shield ends the song")
	singer.gear_tags.shield = false
	ArcanePaths.secured(singer)
	check(ArcanePaths.songs_left(singer) == int(singer.feature("bladesong")), "a node secured: the songs back")
	singer.retire()


func _test_ranger_paths_sheet() -> void:
	section("the Ranger's subclasses on paper")
	var six: Array[String] = ["Monster Slayer", "Hunter", "Stargazer", "Witch Hunter", "Bounty Hunter", "Master of Hounds"]
	check(RangerPaths.subclasses() == six, "six subclasses")
	var hunter := _ranger_path("Hunter", 5, "Hard to Pin")
	check(hunter.prey == "Giant Killer" and hunter.tactic == "Hard to Pin" and _ranger_path("Hunter", 3).tactic == "", "Hunter: a Prey, and Tactics from 4")
	check(HeroKits.fighter_data(hunter).features.hard_to_pin == 1.0 and HeroKits.fighter_data(hunter).features.hunters_eye == 1.0, "Hard to Pin, Hunter's Eye")
	var star := _ranger_path("Stargazer", 5, "The Archer")
	var star_data := HeroKits.fighter_data(star)
	check(star.constellation == "The Archer" and star_data.features.archer == 8.0 and "starfall" in star_data.abilities
		and not "starfall" in HeroKits.fighter_data(_ranger_path("Stargazer", 3)).abilities, "Stargazer: the Archer, and Starfall from 4")
	var witch := HeroKits.fighter_data(_ranger_path("Witch Hunter"))
	check(witch.imbue == "Silvered" and "imbue_arrow" in witch.abilities and witch.features.spellbreaker == 1.0, "Witch Hunter: Imbue Arrow, Silvered unless changed; Spellbreaking Shot")
	var bounty: Dictionary = HeroKits.fighter_data(_ranger_path("Bounty Hunter")).features
	check(bounty.bring_in == 1.0 and bounty.no_escape == 1.0 and bounty.pursuing == 1.0, "Bounty Hunter: Bring Them In, No Escape")
	var back := CharacterSheet.from_dict(star.to_dict())
	check(back.calling_choice == "Stargazer" and back.constellation == "The Archer", "kept on the sheet")
	star.calling_choice = "Hunter"
	star.tidy_feats()
	check(star.constellation == "" and star.prey == "Giant Killer", "a choice that isn't the subclass's goes")


func _test_ranger_paths_duel() -> void:
	section("the Ranger's subclasses in a duel")
	get_tree().paused = false  # the screens before leave the game paused
	var arena := _arena()
	var orc := _dummy(arena, Vector3(0, 0, -1.6))
	orc.rotation.y = PI
	var other := _dummy(arena, Vector3(0.8, 0, -1.8))
	# Hunter.
	var hunter := Fighter.spawn("ranger", HeroKits.fighter_data(_ranger_path("Hunter", 5, "Giant Killer")), Fighter.Faction.PARTY)
	arena.add_child(hunter)
	hunter.global_position = Vector3(0, 0.02, 0)
	await ticks(2)
	var die := hunter.feature("quarry")
	orc.data.monster = "Ogre"
	check(ClassFeatures.quarry_die(hunter, orc) == die + HeroKits.HP_SCALE, "Giant Killer: a size larger on a Large foe")
	orc.data.monster = "Orc"
	hunter.data.prey = "Wounding Shot"
	orc.hp = orc.max_hp * 0.4
	check(ClassFeatures.quarry_die(hunter, orc) == die * 2.0, "Wounding Shot: twice on a quarry below half")
	orc.hp = orc.max_hp
	hunter.data.prey = "Horde Breaker"
	var hp := other.hp
	RangerPaths.horde_breaker(hunter, orc, die)
	check(other.hp < hp, "Horde Breaker: the foe beside it is hurt too")
	ClassFeatures.single_out(hunter, other, "quarry")
	other.take_damage(other.max_hp * 5.0, hunter)
	check(hunter.singled_out == orc, "Hunter's Eye: the next foe is marked when the quarry falls")
	hunter.data.features["hard_to_pin"] = 1.0
	RangerPaths.was_hit(hunter, orc)
	check(RangerPaths.pinned(hunter, orc) > 0.0 and RangerPaths.pinned(hunter, null) == 0.0, "Hard to Pin")
	hunter.retire()
	# Stargazer.
	var star := Fighter.spawn("ranger", HeroKits.fighter_data(_ranger_path("Stargazer", 5, "The Lantern")), Fighter.Faction.PARTY)
	arena.add_child(star)
	star.global_position = Vector3(0, 0.02, 0)
	await ticks(2)
	star.target = orc
	ClassFeatures.quarry(star)
	orc.lurking = true
	await ticks(2)
	check(not orc.lurking and orc.has_effect("starlit"), "Starlit Mark: the quarry can't lurk")
	var skel := Fighter.spawn("skeleton", Enemies.data("skeleton"), Fighter.Faction.DENIZEN)
	arena.add_child(skel)
	skel.global_position = Vector3(5, 0.02, -5)
	check(ClassFeatures.quarry_die(star, skel) == star.feature("quarry") * 2.0, "the Quarry Die is Radiant: twice on the undead")
	skel.retire()
	star.dread_meter = 0.0
	star.feel_the_dark(1.0, 1.0, 0.0)
	check(star.dread_meter == 0.0, "the Lantern: darkness doesn't fill the Dread")
	hp = orc.hp
	check(RangerPaths.starfall(star) == "" and RangerPaths.starfall(star) != "", "Starfall, once a node")
	await ticks(int(Spells.GLOW * 60.0) + 10)
	check(orc.hp < hp, "the star burns")
	star.retire()
	# Witch Hunter.
	var witch := Fighter.spawn("ranger", HeroKits.fighter_data(_ranger_path("Witch Hunter", 5, "Grasping")), Fighter.Faction.PARTY)
	arena.add_child(witch)
	witch.global_position = Vector3(0, 0.02, 0)
	await ticks(2)
	var dice := Spells.ready_dice(witch)
	check(RangerPaths.imbue_arrow(witch) == "" and witch.has_effect("imbued"), "Imbue Arrow")
	var shot := Attack.from_weapon(witch.weapon, Dir.TOP, false)
	shot.ranged = true
	RangerPaths.imbued_hit(witch, orc, shot)
	check(orc.has_effect("rooted") and Spells.ready_dice(witch) == dice - 1 and not witch.has_effect("imbued"), "a Grasping arrow roots, for a mana die")
	check(RangerPaths.breaks_omen(orc) and not RangerPaths.breaks_omen(orc), "Spellbreaking Shot, once a node")
	witch.retire()
	# Bounty Hunter.
	var bounty := Fighter.spawn("ranger", HeroKits.fighter_data(_ranger_path("Bounty Hunter")), Fighter.Faction.PARTY)
	arena.add_child(bounty)
	bounty.global_position = Vector3(0, 0.02, 0)
	var bandit := Fighter.spawn("bandit", Enemies.data("bandit"), Fighter.Faction.DENIZEN)
	arena.add_child(bandit)
	bandit.global_position = Vector3(2, 0.02, -2)
	await ticks(2)
	ClassFeatures.single_out(bounty, bandit, "quarry")
	var coins := Run.coins
	bandit.take_damage(bandit.max_hp * 5.0, bounty)
	check(bandit.state != Fighter.State.DEAD and bandit.pacified and bandit.has_effect("kneeling") and Run.coins > coins, "Bring Them In: the bandit kneels, and pays")
	bandit.retire()
	bounty.retire()


func _ranger(level := 1) -> CharacterSheet:
	var sheet: CharacterSheet = HeroKits.companions()[2]
	sheet.name = "Wren"
	sheet.job = "Ranger"
	sheet.tidy()
	sheet.at_level(level)
	return sheet


func _test_ranger_sheet() -> void:
	section("the Ranger on paper")
	var r1 := _ranger()
	check(r1.calling_choice == "Monster Slayer" and r1.spells.is_empty() and r1.style == "", "level 1: the Monster Slayer waiting, no spells, no style")
	var d1 := HeroKits.fighter_data(r1)
	check(d1.specials == ["draw_bow", "quarry"] and d1.abilities.filter(_not_reading).is_empty(), "Ready Bow on X, Favoured Quarry on Y (%s)" % str(d1.abilities))
	var old := ["piercing_shot", "read_tracks", "field_dressing", "camouflage", "volley", "whistler", "snare", "barbed_arrow", "pinning_shot"]
	check(not (d1.specials + d1.abilities).any(func(id: String) -> bool: return id in old), "the old powers are gone")
	check(not d1.features.has("slayer") and is_equal_approx(d1.features.quarry, 2.5 * HeroKits.HP_SCALE), "a d4 Quarry Die, no Slayer's Mark yet")
	var r2 := _ranger(2)
	check(r2.style == "Archery" and r2.chosen_spells(true).size() == 1 and r2.chosen_spells(false).size() == 2, "level 2: a Fighting Style, a cantrip and two spells (%s)" % str(r2.spells))
	check(r2.spells.all(func(id: String) -> bool: return Spells.DIVINE[id].get("source", "") == "Primordial"), "all of them Primordial")
	check("natural_healing" in Spells.open_to("Ranger", "Monster Slayer", 2, false) and not "bless" in Spells.open_to("Ranger", "Monster Slayer", 2, false)
		and not "natural_healing" in Spells.open_to("Paladin", "Avenger", 2, false), "Green and Primordial only; the Paladin doesn't get Natural Healing")
	check(not "spike_growth" in Spells.open_to("Ranger", "Monster Slayer", 4, false) and "spike_growth" in Spells.open_to("Ranger", "Monster Slayer", 5, false), "level 2 spells at level 5")
	var d2 := HeroKits.fighter_data(r2)
	check(d2.specials == ["draw_bow"] and d2.cantrips.size() == 1 and d2.abilities.slice(0, 2) == ["quarry", "refocus"] and d2.features.slayer == 1.0 and is_equal_approx(d2.shot_mult, Spells.ARCHERY),
		"from level 2 the cantrip takes Y and Quarry leads the bar; Slayer's Mark, Archery")
	check(not d2.mana.is_empty(), "a mana pool from level 2")
	var d5 := HeroKits.fighter_data(_ranger(5))
	check(d5.abilities[2] == "primeval_awareness" and d5.features.has("supernatural_defense") and d5.features.has("multi_attack")
		and is_equal_approx(d5.features.quarry, 3.5 * HeroKits.HP_SCALE), "level 5: Primeval Awareness, Supernatural Defense, Multi-Attack, a d6")
	var back := CharacterSheet.from_dict(r2.to_dict())
	check(back.spells == r2.spells and back.style == "Archery" and back.calling_choice == "Monster Slayer", "kept on the sheet")
	# Two-Weapon Fighting: a Light blade in each hand.
	r2.style = "Two-Weapon Fighting"
	var sabre := Catalog.entry("Twin Sabres", "Ranger")
	var twin := HeroKits.style_numbers(r2, sabre, sabre, [])
	check(twin.twin_damage > 0.0 and HeroKits.style_numbers(r2, sabre, {}, []).twin_damage == 0.0, "Two-Weapon Fighting wants a Light weapon in each hand (%.0f)" % twin.twin_damage)
	# Fighting Styles stay with those who have them.
	var cleric := _cleric(3)
	check(cleric.style == "" and Spells.styles("Cleric").is_empty(), "no Fighting Style for a Cleric")
	# Wilderness Explorer.
	Run.start_party(HeroKits.fill_party(_ranger(3)), 43, "barrow", true)
	var j := Journey.new()
	Run.journey = j
	j.posts["guide"] = 0
	j.posts["wainwright"] = 1
	check(j.level_of("guide") == 5 and j.level_of("wainwright") == int(Run.party[1].data.level), "posts work at the hero's level, a Ranger's two higher as Guide")
	check(Journey.explorer(0) and Journey.has_snares(0), "a Ranger forages with advantage, and carries snares")
	Run.journey = null


func _test_ranger_duel() -> void:
	section("the Ranger in a duel")
	var arena := _arena()
	var ranger := Fighter.spawn("ranger", HeroKits.fighter_data(_ranger(5)), Fighter.Faction.PARTY)
	var friend := Fighter.spawn("warrior", HeroKits.fighter_data(_paladin(1)), Fighter.Faction.PARTY)
	arena.add_child(ranger)
	arena.add_child(friend)
	ranger.global_position = Vector3(0, 0.02, 0)
	friend.global_position = Vector3(1.2, 0.02, 0)
	ranger.mana_dice = 10
	ranger.rng.seed = 7
	var orc := _dummy(arena, Vector3(0, 0, -2.0))
	orc.rotation.y = PI
	ranger.target = orc
	await ticks(2)
	# Favoured Quarry.
	check(ClassFeatures.quarry(ranger) == "" and ranger.singled_out == orc, "Favoured Quarry")
	var die := 4.5 * HeroKits.HP_SCALE  # an orc is Bloomspawn: Slayer's Mark makes the d6 a d8
	check(is_equal_approx(ClassFeatures.extra_damage(ranger, orc, true, false), die) and is_equal_approx(ClassFeatures.extra_damage(ranger, orc, false, false), die * 0.5)
		and is_equal_approx(ClassFeatures.extra_damage(ranger, orc, false, false, true), die), "the Quarry Die: heavies and shots in full, light blows half")
	# Slayer's Mark on the undead.
	var skel := Fighter.spawn("skeleton", Enemies.data("skeleton"), Fighter.Faction.DENIZEN)
	arena.add_child(skel)
	skel.global_position = Vector3(-6, 0.02, -2)
	skel.data.resists = ["Pierce"]
	await ticks(1)
	check(ClassFeatures.kind_of(skel.data) == "Undead" and ClassFeatures.kind_of(orc.data) == "Bloomspawn", "monster kinds from the monster data")
	ClassFeatures.single_out(ranger, skel, "quarry")
	check(is_equal_approx(ClassFeatures.extra_damage(ranger, skel, true, false), die), "Slayer's Mark: a d8 against the undead too")
	ranger.data.features.slayer = 0.0
	check(is_equal_approx(ClassFeatures.quarry_die(ranger, skel), 3.5 * HeroKits.HP_SCALE), "a d6 without it")
	ranger.data.features.slayer = 1.0
	check(is_equal_approx(skel._taken_from("Pierce", ranger), 1.0) and is_equal_approx(skel._taken_from("Pierce", friend), 0.5), "and its resistance doesn't count against you")
	check(ClassFeatures.lore(skel).contains("resists Pierce"), "Monster Lore: %s" % ClassFeatures.lore(skel))
	# Supernatural Defense: what the quarry does wears off twice as fast.
	ranger.take_damage(1.0, skel)
	ranger.add_effect("slowed", 4.0)
	check(is_equal_approx(ranger.effects.slowed, 2.0), "Supernatural Defense")
	ranger.effects.erase("slowed")
	skel.retire()
	ClassFeatures.single_out(ranger, orc, "quarry")
	# Guidance: a friend's next blow can't be parried.
	check(Spells.cast(ranger, "guidance") == "" and friend.has_effect("guidance"), "Guidance on the friend beside you")
	friend.global_position = Vector3(0, 0.02, 0.0)
	ranger.global_position = Vector3(1.2, 0.02, 0)
	friend.rotation.y = 0.0
	orc.guard = Dir.TOP
	orc._enter(Fighter.State.PARRY)
	var light := Attack.from_weapon(friend.weapon, Dir.TOP, false)
	light.dir = Dir.TOP
	check(orc.receive_attack(friend, light) == Fighter.Result.HIT, "the guided blow can't be parried")
	orc._enter(Fighter.State.FREE)
	friend.effects.erase("guidance")
	friend.global_position = Vector3(8, 0.02, 4)
	ranger.global_position = Vector3(0, 0.02, 0)
	ranger.rotation.y = 0.0
	await ticks(2)
	# Gale Burst and Ground Tremor.
	var hp := orc.hp
	check(Spells.cast(ranger, "gale_burst") == "", "Gale Burst")
	await ticks(45)
	check(orc.hp < hp, "blasts the foe ahead")
	orc.global_position = Vector3(0, 0.02, -2.0)
	orc.velocity = Vector3.ZERO
	await ticks(2)
	hp = orc.hp
	check(Spells.cast(ranger, "ground_tremor") == "", "Ground Tremor")
	await ticks(45)
	check(orc.hp < hp and orc.state == Fighter.State.STAGGER, "the ground throws it off its feet")
	# Natural Healing.
	ranger.hp = ranger.max_hp * 0.4
	hp = ranger.hp
	check(Spells.cast(ranger, "natural_healing") == "" and ranger.hp > hp, "Natural Healing")
	# Mold Earth: churned ground slows.
	orc._enter(Fighter.State.FREE)
	orc.global_position = Vector3(0, 0.02, -5.0)
	await ticks(2)
	check(Spells.cast(ranger, "mold_earth") == "", "Mold Earth")
	await ticks(3)
	check(orc.has_effect("slowed"), "churned ground slows the foe on it")
	# Grasping Roots, held.
	check(Spells.cast(ranger, "grasping_roots") == "" and Spells.holding(ranger, "grasping_roots"), "Grasping Roots")
	await ticks(45)
	check(orc.has_effect("rooted"), "the foe is rooted")
	Spells.lose_focus(ranger)
	await ticks(20)
	check(not orc.has_effect("rooted") and get_tree().get_nodes_in_group("wild_patches").filter(func(p: Node) -> bool: return (p as WildPatch).kind == "roots").is_empty(), "letting go frees it")
	# Spike Growth: wounds for walking.
	check(Spells.cast(ranger, "spike_growth") == "", "Spike Growth")
	await ticks(2)
	hp = orc.hp
	for step in 12:
		orc.global_position = Vector3(-2.0 + step * 0.35, 0.02, -5.0)
		await ticks(1)
	check(orc.hp < hp, "a foe walking through the spikes is cut (%.0f)" % (hp - orc.hp))
	# Glowmoss Dust.
	var plain := orc._soaked(100.0, ranger, "Slash")
	check(Spells.cast(ranger, "glowmoss_dust") == "", "Glowmoss Dust")
	await ticks(45)
	check(orc.has_effect("glowmoss") and orc._soaked(100.0, ranger, "Slash") > plain, "the lit foe takes more")
	# Nature's Resilience.
	var bare := ranger._soaked(100.0, orc, "Slash")
	check(Spells.cast(ranger, "natures_resilience") == "" and ranger.has_effect("resilient"), "Nature's Resilience")
	check(is_equal_approx(ranger._soaked(100.0, orc, "Slash"), bare - Spells.RESILIENT * HeroKits.HP_SCALE) and is_equal_approx(ranger._soaked(100.0, orc, "Heat"), bare), "16 less from weapons, not fire")
	# Primeval Awareness.
	var ready := Spells.ready_dice(ranger)
	check(Spells.primeval_awareness(ranger) == "" and Spells.ready_dice(ranger) < ready, "Primeval Awareness spends a mana die")
	# Archery.
	check(is_equal_approx(ranger.shot_mult, Spells.ARCHERY), "Archery: shots do 10% more")
	arena.queue_free()


# --- Mounts ---

func _horse(arena: Node3D, kind := "horse", at := Vector3.ZERO) -> Fighter:
	var horse := Fighter.spawn(kind, Mounts.data_for({"kind": kind, "name": "Moss"}), Fighter.Faction.PARTY)
	arena.add_child(horse)
	horse.global_position = at + Vector3(0, 0.02, 0)
	return horse


func _test_mounts_duel() -> void:
	section("riding")
	get_tree().paused = false
	var arena := _arena()
	var hero := _hero_of(arena, "Tiriande Human")
	var horse := _horse(arena)
	await ticks(2)
	check(is_equal_approx(horse.max_hp, float(Enemies.data("horse").hp)) and horse.data.look.form == "horse", "a Riding Horse on the wiki's Horse (%d health)" % horse.max_hp)
	Mounts.mount_up(hero, horse)
	check(Mounts.riding(hero) and horse.ridden_by == hero and not horse.is_in_group("fighters") and hero.has_effect("riding"), "up in the saddle: the horse leaves the fight's reckoning")
	hero.intent.move = Vector3(0, 0, -1)
	hero.intent.sprint = true
	var stamina := horse.stamina
	for i in 30:
		hero.intent.move = Vector3(0, 0, -1)
		hero.intent.sprint = true
		await get_tree().physics_frame
	var pace := Vector2(hero.velocity.x, hero.velocity.z).length()
	check(pace > Fighter.SPRINT_SPEED * 1.2 and horse.stamina < stamina, "a gallop: faster than a sprint, on the horse's stamina (%.1f m/s)" % pace)
	check(horse.global_position.distance_to(hero.global_position) < 0.2, "the horse goes where its rider goes")
	hero.intent.clear()
	var ahead := _dummy(arena, hero.global_position + hero.forward() * 1.5)
	var beside := _dummy(arena, hero.global_position + hero.global_basis.x * 1.5)
	await ticks(1)
	check(Mounts.takes_blow(hero, ahead) == horse and Mounts.takes_blow(hero, beside) == null, "a blow from in front lands on the horse; from the side, on the rider")
	hero.data.riding = 0
	check(is_equal_approx(Mounts.blow(hero, 100.0, false), 100.0 * Mounts.UNTRAINED_BLOW) and Mounts.armour_lost(hero) > 0.0 and Mounts.armour_lost(horse) > 0.0, "untrained: weaker blows, and both defend worse")
	hero.data.riding = 1
	check(is_equal_approx(Mounts.blow(hero, 100.0, false), 100.0) and is_zero_approx(Mounts.armour_lost(hero)), "trained in Ancient Customs: no penalty")
	hero.gear_tags["main"] = "Lance"
	hero.charge_run = Mounts.LANCE_RUN + 1.0
	check(Mounts.blow(hero, 100.0, false) > 100.0, "the Lance, after a straight run")
	# Skittish
	horse.take_damage(5.0, ahead, "Crush")
	check(horse.has_effect("bolting") and Mounts.bolting(hero), "a Riding Horse panics the first time it's hurt")
	horse.effects.erase("bolting")
	horse.take_damage(5.0, ahead, "Crush")
	check(not horse.has_effect("bolting"), "only the first time")
	# Thrown
	hero.data.dex_value = -100
	Mounts.shaken(hero)
	check(not Mounts.riding(hero) and horse.is_in_group("fighters") and horse.ridden_by == null, "a poor seat: thrown by a knockdown")
	await ticks(2)
	hero.target = ahead
	hero.global_position = ahead.global_position + Vector3(0, 0, 1.0)
	check(Mounts.blow(hero, 100.0, false) < 100.0, "the Lance on foot, against a foe close in, is weaker")
	hero.gear_tags["main"] = ""
	# Born in the Saddle
	var filux := _hero_of(arena, "Filux", Vector3(8, 0, 0))
	var mare := _horse(arena, "horse", Vector3(8, 0, 0))
	await ticks(2)
	Mounts.mount_up(filux, mare)
	filux.data.dex_value = -100
	Mounts.shaken(filux)
	mare.take_damage(5.0, ahead, "Crush")
	check(Mounts.riding(filux) and not mare.has_effect("bolting"), "Born in the Saddle: never thrown, and the horse stays calm")
	check(is_equal_approx(Mounts.pace(filux, 1.0, false, 0.0), Mounts.RAIDER_PACE), "and a sixth faster")
	# Mounted Raider
	var raider := _hero_of(arena, "Tamagun", Vector3(14, 0, 0))
	var steed := _horse(arena, "horse", Vector3(14, 0, 0))
	await ticks(2)
	Mounts.mount_up(raider, steed)
	raider.data.riding = 1
	raider.moved_recent = Mounts.RAIDER_MOVED + 1.0
	check(Mounts.blow(raider, 100.0, false) > 100.0, "Mounted Raider: a blow on the move hits harder")
	raider.moved_recent = 0.0
	check(is_equal_approx(Mounts.blow(raider, 100.0, false), 100.0), "standing still, it doesn't")
	# A Warhorse tramples, and doesn't panic.
	var knight := _hero_of(arena, "Tiriande Human", Vector3(-10, 0, 0))
	var charger := _horse(arena, "warhorse", Vector3(-10, 0, 0))
	await ticks(2)
	check(charger.max_hp > horse.max_hp, "a Warhorse has more health")
	Mounts.mount_up(knight, charger)
	var under := _dummy(arena, knight.global_position + Vector3(0.5, 0, 0))
	await ticks(1)
	var hp := under.hp
	knight.velocity = Vector3(0, 0, -8.0)
	Mounts.trample(knight)
	check(under.hp < hp and under.state == Fighter.State.STAGGER, "galloping through a foe tramples it")
	charger.take_damage(5.0, ahead, "Crush")
	check(not charger.has_effect("bolting"), "and doesn't panic")
	# The horse falls: its rider is thrown.
	charger.take_damage(charger.max_hp * 10.0, ahead, "Crush")
	await ticks(2)
	check(not Mounts.riding(knight), "a horse that falls throws its rider")
	arena.queue_free()


func _test_alchemy_rules() -> void:
	section("alchemy: materials and recipes")
	var skeleton := Enemies.data("skeleton")
	check(skeleton.harvest == ["Umbra"] and skeleton.harvest_best == "Low", "a Skeleton's Spoils: Umbra, up to Low")
	check(Rulebook.monsters()["Wight"].harvest_best == "Good", "a Wight's go up to Good")
	check(Array(Enemies.data("goblin_cutter").harvest).is_empty(), "a goblin has nothing worth cutting")
	check(Alchemy.grade(8, "Good") == "Junk" and Alchemy.grade(12, "Good") == "Low" and Alchemy.grade(17, "Good") == "Good", "Harvesting sets the quality")
	check(Alchemy.grade(30, "Low") == "Low", "never past the monster's best")
	for id: String in Alchemy.POTIONS:
		var r: Dictionary = Alchemy.POTIONS[id]
		if id != "antidote":  # 15 coin, on a Junk material worth 5
			check(Treasure.base_price(r.quality) * 2 == int(r.price), "%s: its material is worth half its price" % r.name)
	check(is_equal_approx(Alchemy.heal_amount("minor_healing"), 4.5 * HeroKits.HP_SCALE) and is_equal_approx(Alchemy.empower("Low"), 2.5 * HeroKits.HP_SCALE), "a d8 heals 36; a Low oil adds a d4")
	var paxiu := _of("Paxiu")
	var data := {"sheet": paxiu.to_dict()}
	check(Alchemy.trained(data) and Alchemy.doses(data) == Alchemy.DOSES + 1, "a Paxiu is Trained in Alchemy, and Moon Pestle puts a dose more in the vial")
	check(not Alchemy.trained({"sheet": _of("Tiriande Human").to_dict()}), "a Human paladin isn't")
	var pack := Backpack.grid(6, 6)
	pack.stow(Alchemy.material("Body", "Good"))
	pack.stow(Alchemy.material("Body", "Junk"))
	check(Alchemy.brewable(data, pack).is_empty(), "no kit, no brewing")
	pack.stow(Alchemy.kit())
	var ids := Alchemy.brewable(data, pack).map(func(p: Array) -> String: return p[0])
	check("minor_healing" in ids and not "healing" in ids, "a level 1 brewer makes a Minor Healing Potion, not a level 3 one")
	check(Alchemy.brew_with("minor_healing", pack).quality == "Junk", "from the poorest material that will do")
	check(Items.describe(Alchemy.material("Cold", "Low")).contains("slows"), "a material says what its oil does")


func _test_alchemy_fight() -> void:
	section("alchemy: potions, oils and harvesting")
	get_tree().paused = false
	var arena := _arena()
	var hero := _hero_of(arena, "Paxiu")
	hero.pack = Backpack.grid(6, 6)
	await ticks(2)
	hero.pack.stow(Alchemy.potion("minor_healing", "", 1))
	hero.pack.stow(Alchemy.potion("antidote", "", 1))
	var moves := HeroKits.buttons(CharacterSheet.from_dict(hero.data.sheet), hero.pack)
	check("drink" in moves.abilities, "a potion in the pack puts Drink on the bar")
	check(not "drink" in HeroKits.buttons(CharacterSheet.from_dict(hero.data.sheet), Backpack.grid(6, 6)).abilities, "no potion, no Drink button")
	hero.hp = hero.max_hp * 0.5
	var before := hero.hp
	check(Alchemy.drink(hero) == "" and hero.hp > before and hero.pack.items().size() == 1, "Drink heals, and the potion is gone")
	hero.add_effect("poison", 6.0)
	check(Alchemy.pick(hero).potion == "antidote", "poisoned, it reaches for the Antidote")
	Alchemy.drink(hero)
	hero.add_effect("poison", 6.0)
	check(not hero.has_effect("poison") and hero.has_effect("antidote"), "the Antidote clears poison and keeps it off")
	check(Alchemy.drink(hero) == "No potions", "an empty pack has nothing to drink")
	Alchemy.quaff(hero, "spirit_ward")
	check(is_equal_approx(hero.type_share("Soul", null), 0.5), "a Spirit Ward: Soul damage resisted")
	Alchemy.quaff(hero, "night_eyes")
	check(Heritage.sees_in_dark(hero), "a Draught of Night Eyes: sees in the dark")
	# A Weapon Oil
	hero.pack.stow(Alchemy.kit())
	var oil := Alchemy.material("Cold", "Low")
	check(Alchemy.can_oil(hero, oil) == "" and Alchemy.can_oil(hero, Alchemy.material("Cold", "Junk")) != "", "Trained, with a kit: Low or better makes an oil")
	Alchemy.oil(hero, oil)
	var foe := _dummy(arena, Vector3(0, 0, -1.4))
	await ticks(1)
	var swing := Attack.new()
	swing.damage = 1.0
	var hp := foe.hp
	foe.receive_attack(hero, swing)
	check(foe.has_effect("slowed") and hp - foe.hp > Alchemy.empower("Low") * 0.5 and hero.oil.is_empty(), "the next hit carries the oil: a d4 of Cold, slowed, and it's used up")
	# Harvesting
	var wolf := _foe(arena, "wolf", Vector3(3, 0, 0))
	await ticks(1)
	check(not Alchemy.harvestable(wolf), "nothing to cut from the living")
	wolf.take_damage(wolf.max_hp * 10.0, hero)
	await ticks(1)
	check(Alchemy.harvestable(wolf), "a slain wolf can be harvested")
	var got := Alchemy.harvest(hero, wolf)
	check(got.kind == "material" and got.affinity == "Body" and Alchemy.rank(got.quality) <= Alchemy.rank("Low") and hero.pack.holds(got), "it gives Body material, no better than Low, into the pack")
	check(not Alchemy.harvestable(wolf), "once")
	# A fallen friend
	var friend := _hero_of(arena, "Tiriande Human", Vector3(-2, 0, 0))
	await ticks(1)
	friend.take_damage(friend.max_hp * 2.0, foe)
	await ticks(1)
	hero.pack.stow(Alchemy.potion("healing"))
	check(friend.state == Fighter.State.DOWNED and not Alchemy.for_fallen(hero).is_empty(), "a friend down, and a healing potion to hand")
	Alchemy.pour(hero, friend)
	check(friend.is_up() and friend.hp > 1.0, "poured into them, they're back up with its healing")
	# Neutralize Toxins
	check(Alchemy.neutralizes(hero) and not Alchemy.neutralizes(hero), "an alchemist shrugs off the first spore trap of a node, no more")
	# Poison weakens blows, and companions drink
	hero.effects.erase("antidote")
	hero.pack.stow(Alchemy.potion("minor_healing"))
	hero.hp = hero.max_hp * 0.2
	check(Alchemy.wants_drink(hero), "a companion drinks below a third of its health")
	hero.hp = hero.max_hp * 0.9
	check(not Alchemy.wants_drink(hero), "not when it's nearly whole")
	arena.queue_free()


func _test_resists_mundane() -> void:
	section("resistance to ordinary weapons")
	var wraith: Dictionary = Rulebook.monsters()["Wraith"]
	check("Slash" in wraith.resists_mundane and not wraith.get("silver_bites", false), "a Wraith shrugs off ordinary weapons")
	check(Rulebook.monsters()["Werewolf"].get("silver_bites", false), "a Werewolf's can be got past with silver too")
	var arena := _arena()
	var hero := _hero_of(arena, "Tiriande Human")
	var foe := _dummy(arena, Vector3(0, 0, -1.4))
	await ticks(2)
	foe.data = foe.data.duplicate(true)
	foe.data["resists_mundane"] = ["Crush", "Pierce", "Slash", "Rend"]
	check(is_equal_approx(foe.type_share("Slash", hero), 0.5) and is_equal_approx(foe.type_share("Radiant", hero), 1.0), "a plain blade: half; Radiant: all of it")
	hero.add_effect("sacred_weapon", 5.0)
	check(is_equal_approx(foe.type_share("Slash", hero), 1.0), "Sacred Weapon makes the blade magic")
	hero.effects.erase("sacred_weapon")
	hero.oil = {"affinity": "Cold", "quality": "Low"}
	check(is_equal_approx(foe.type_share("Slash", hero), 1.0), "so does a Weapon Oil")
	hero.oil = {}
	var hp := foe.hp
	foe.take_damage(100.0, hero, "Crush")
	var plain := hp - foe.hp
	hp = foe.hp
	foe.take_magic(100.0, hero, "Crush")
	check(hp - foe.hp > plain * 1.8, "a spell's Crush gets through where a hammer's doesn't")
	foe.data["silver_bites"] = true
	check(ClassFeatures.lore(foe).contains("ordinary weapons") and ClassFeatures.lore(foe).contains("silver"), "Monster Lore says so")
	arena.queue_free()


func _test_ammo() -> void:
	section("ammunition, counted")
	var arena := _arena()
	var hero := Fighter.spawn("warrior", HeroKits.fighter_data(_ranger()), Fighter.Faction.PARTY)
	arena.add_child(hero)
	await ticks(2)
	var pack := Backpack.for_hero(hero.data)
	hero.pack = pack
	Thrown.redress(hero)
	var quiver: Dictionary = pack.worn.get("waist", {})
	check(Ammo.is_case(quiver) and Ammo.counts(hero) and Ammo.left(hero) == 20 and hero.can_shoot(), "a Ranger's quiver at the waist: 20 arrows")
	check(Items.name_of(quiver) == "Arrow quiver (20)", "the count is in its name")
	for i in 15:
		Ammo.spend(hero)
	check(Ammo.left(hero) == 5 and Items.name_of(quiver) == "Arrow quiver (5)", "15 loosed, 5 left")
	hero.ranged_mode = true
	for i in 5:
		Ammo.spend(hero)
	check(Ammo.left(hero) == 0 and not hero.ranged_mode and not hero.can_shoot(), "the last one drops the bow out of the stance")
	hero.use_ability("draw_bow")
	await ticks(30)
	check(not hero.ranged_mode, "and Ready Bow won't take it back up")
	check(Ammo.recover(hero) == 10 and Ammo.left(hero) == 10 and hero.can_shoot(), "the place secured: half the arrows found again")
	var spare := Ammo.case("Arrow quiver", 3)
	pack.stow(spare)
	Ammo.spend(hero)
	check(Ammo.shots_in(quiver) == 9 and Ammo.shots_in(spare) == 3 and Ammo.left(hero) == 12, "the worn quiver goes first, then the spare")
	var line := Ammo.fletch({"case": pack, "alive": true, "data": {"name": "Wren"}})
	check(Ammo.shots_in(spare) == 13 and line.contains("Wren"), "a blade at camp: 10 more, into the emptiest (%s)" % line)
	var cost: Array[int] = Ammo.refill_cost([{"case": pack, "alive": true}])
	check(cost == [5, 18], "topping up 18 arrows costs 5 coin (%s)" % str(cost))
	var wizard := Backpack.new()
	wizard.wear(Items.gear("Quarterstaff"), "main")
	var bolts := Ammo.case("Bolt case", 0)
	wizard.wear(bolts, "waist")
	check(Ammo.fletch({"case": wizard, "alive": true, "data": {"name": "Ash"}}) == "" and Ammo.shots_in(bolts) == 0, "no blade: no bolts made")
	var pouch := Ammo.case("Bullet pouch", 0)
	wizard.stow(pouch)
	check(Ammo.fletch({"case": wizard, "alive": true, "data": {"name": "Ash"}}) != "" and Ammo.shots_in(pouch) == 30, "but stones fill a bullet pouch")
	check(Catalog.usable("Bolt case", {"job": "Cleric"}) and Catalog.usable("Arrow quiver", {"job": "Wizard"}), "anyone can carry any case")
	hero.pack = null
	check(not Ammo.counts(hero) and Ammo.has_shot(hero), "a fighter with no pack shoots freely, like a monster")
	hero.retire()
	arena.free()


func _test_companion_throws() -> void:
	section("companions throw their spares")
	get_tree().paused = false
	var arena := _arena()
	var hero := Fighter.spawn("warrior", HeroKits.fighter_data(_fighter(1)), Fighter.Faction.PARTY)
	arena.add_child(hero)
	var foe := _dummy(arena, Vector3(0, 0, -8.0))
	await ticks(2)
	var pack := Backpack.new()
	var held := Items.gear("Javelin")
	pack.wear(held, "main")
	hero.pack = pack
	Thrown.redress(hero)
	var brain := AllyBrain.new(hero, null)
	brain.rng.seed = 3
	hero.target = foe
	var tried := false
	for i in 40:
		tried = tried or brain._throw_spare(foe)
	check(not tried and Thrown.spares(hero) == 0, "only the javelin in hand: kept, never thrown")
	var spare := Items.gear("Javelin")
	pack.stow(spare)
	check(Thrown.spares(hero) == 1, "a spare in the pack")
	foe.global_position = Vector3(0, 0.02, -2.0)
	tried = false
	for i in 40:
		tried = tried or brain._throw_spare(foe)
	check(not tried, "not at arm's length")
	foe.global_position = Vector3(0, 0.02, -8.0)
	var friend := Fighter.spawn("warrior", HeroKits.fighter_data(_fighter(1)), Fighter.Faction.PARTY)
	arena.add_child(friend)
	friend.global_position = Vector3(0, 0.02, -4.0)
	await ticks(2)
	tried = false
	for i in 40:
		tried = tried or brain._throw_spare(foe)
	check(not tried, "not with a friend in the line")
	friend.global_position = Vector3(6, 0.02, 0)
	await ticks(2)
	brain.order = Squad.Order.RETREAT
	tried = false
	for i in 40:
		tried = tried or brain._throw_spare(foe)
	check(not tried, "not while retreating")
	brain.order = Squad.Order.FOLLOW
	tried = false
	for i in 40:
		hero.intent.ability = -1
		tried = tried or brain._throw_spare(foe)
	check(tried, "a foe at 8 m in sight: the spare flies")
	check(Thrown.throw(hero) == "" and not pack.holds(spare) and pack.in_slot("main") == "Javelin", "the spare goes, the one in hand stays")
	# The pile, and walking over to it once the fight is done.
	var level := NodeLevel.new()
	brain.level = level
	var pile := TreasurePile.new()
	pile.pieces.assign([spare, Items.gear("Dagger")])
	arena.add_child(pile)
	pile.global_position = Vector3(0, 0, -5.0)
	level._piles.append(pile)
	foe.retire()
	await ticks(2)
	check(brain._fetch_thrown() and hero.intent.move.z < -0.5, "the fight over: off to fetch it")
	hero.global_position = Vector3(0, 0.02, -4.5)
	check(brain._fetch_thrown() and pack.holds(spare) and hero.thrown_items.is_empty(), "picked up, back in the pack")
	check(pile.pieces.size() == 1 and pile.pieces[0].name == "Dagger" and pile.enabled, "and only their own")
	check(not brain._fetch_thrown(), "nothing more to fetch")
	brain.free()
	level._region.free()  # never in the tree, so not freed with it
	level.free()
	friend.retire()
	hero.retire()
	arena.free()


func _test_disease() -> void:
	section("diseases: Rat Fever")
	check(Enemies.data("rat_king").get("disease", "") == "rat_fever" and Enemies.data("giant_rat").get("disease", "") == "", "the Rat King carries Rat Fever; its rats don't")
	get_tree().paused = false
	var arena := _arena()
	var hero := _hero_of(arena, "Tiriande Human")
	var king := Fighter.spawn("rat_king", Enemies.data("rat_king"), Fighter.Faction.DENIZEN)
	arena.add_child(king)
	king.global_position = Vector3(0, 0.02, -1.5)
	await ticks(2)
	Disease.bitten(king, hero, 0.0)
	check(hero.disease == "" and not king.has_meta("bit"), "a bite that doesn't hurt: no save")
	var caught := 0
	var shrugged := 0
	for s in 200:
		hero.rng.seed = s
		hero.disease = ""
		king.set_meta("bit", [])
		Disease.bitten(king, hero, 5.0)
		if hero.disease == "rat_fever":
			caught += 1
		else:
			shrugged += 1
	check(caught > 20 and shrugged > 20, "a CON (Endurance) save against DC 12: caught %d times in 200" % caught)
	var clean_seed := 0
	for s in 200:
		hero.rng.seed = s
		hero.disease = ""
		king.set_meta("bit", [])
		Disease.bitten(king, hero, 5.0)
		if hero.disease == "":
			clean_seed = s
			break
	for i in 50:
		Disease.bitten(king, hero, 5.0)
	check(hero.disease == "", "one save a hero for each Rat King: shrugged off, it can't catch them again")
	check(Disease.immune({"sheet": {"job": "Paladin", "level": 3}}) and not Disease.immune({"sheet": {"job": "Paladin", "level": 2}}), "Divine Health from Paladin level 3")
	check(Disease.hardy(HeroKits.fighter_data(_of("Nazaru"))) and not Disease.hardy(hero.data), "Plague-Proof gives advantage")
	hero.disease = "rat_fever"
	var member := {"disease": ""}
	Disease.carry_out(hero, member)
	var again := _hero_of(arena, "Tiriande Human", Vector3(3, 0, 0))
	Disease.carry_in(again, member)
	check(member.disease == "rat_fever" and again.disease == "rat_fever", "carried from one level to the next")
	again.disease = ""
	check(Disease.after_rest(true, 3.0, 0.0) == 3.0 and Disease.after_rest(false, 3.0, 0.0) == 0.0, "a rest leaves the Exhaustion while it lasts")
	var paladin := Fighter.spawn("paladin", HeroKits.fighter_data(HeroKits.companions()[1]), Fighter.Faction.PARTY)
	arena.add_child(paladin)
	paladin.global_position = Vector3(0.8, 0.02, 0)
	await ticks(2)
	check(ClassFeatures._ailing(hero), "a disease is something Lay on Hands looks for")
	ClassFeatures.lay_on_hands(paladin)
	check(hero.disease == "", "Lay on Hands cures it")
	var saved_journey = Run.journey
	Run.journey = null
	var sick := {"disease": "rat_fever", "data": {"name": "Wren"}}
	var gone := 0
	for s in 100:
		sick["disease"] = "rat_fever"
		var dice := RandomNumberGenerator.new()
		dice.seed = s
		if Disease.shake_off(sick, 0, dice):
			gone += 1
	check(gone > 10 and gone < 100 and sick.disease in ["", "rat_fever"], "a long rest's check shakes it off sometimes (%d in 100)" % gone)
	Run.journey = saved_journey
	paladin.retire()
	again.retire()
	king.retire()
	hero.retire()
	arena.free()


func _test_tend() -> void:
	section("Tend, a camp task")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.take_contract("fernhollow")
	main.begin_with(HeroKits.companions()[0], 21, false)
	await ticks(2)
	var j := Run.journey
	main.resume()
	main._enter_road("camp")
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	var level: JourneyLevel = main._level
	check("Tend" in main.CAMP_WORK, "Tend is one of the camp's tasks")
	var a := level.heroes[0]
	var b := level.heroes[1]
	var night := func() -> void:
		j.supplies = 300
		var n: Dictionary = j.camp()
		n.found = true
		n.broken = true
		n.hour = 2
		n.hungry = false
		main._night = n
		main._work = {0: "Tend"}
	# A broken night: the worst hurt gets half the roll in health.
	night.call()
	a.hp = a.max_hp
	b.hp = b.max_hp * 0.2
	b.spent["hit_dice"] = HitDice.total(b)
	var low := b.hp
	main._after_the_night()
	await ticks(1)
	var screen: MenuScreen = _menu_of(main)
	var said := "\n".join(screen.lines)
	check(b.hp > low + 1.0 and said.contains("tends %s" % Run.party[1].data.name), "a broken night: the worst hurt is tended (%s)" % said.get_slice("tends", 1).get_slice("\n", 0))
	main.resume()
	# A disease: cured on 20 or more, healed otherwise.
	var cured := false
	var helped := false
	for s in 30:
		night.call()
		j.rng.seed = s
		b.disease = "rat_fever"
		Run.party[1]["disease"] = "rat_fever"
		b.hp = b.max_hp * 0.5
		main._after_the_night()
		await ticks(1)
		screen = _menu_of(main)
		said = "\n".join(screen.lines)
		if said.contains("the Rat Fever breaks"):
			cured = cured or (b.disease == "" and Run.party[1].disease == "")
		elif said.contains("tends %s" % Run.party[1].data.name):
			helped = true
		main.resume()
		if cured and helped:
			break
	check(cured, "20 or more: the fever breaks")
	check(helped, "under 20: the sick hero is healed instead")
	night.call()
	main._work = {0: "Tend"}
	check(main._tend_plan(0).contains("worst hurt") or main._tend_plan(0).contains("Rat Fever"), "the task says who it's for")
	main.resume()
	main.free()
	Run.start("warrior", 5)


## The newest menu on screen, past the dice tray.
func _menu_of(main: Node) -> MenuScreen:
	for k in range(main._ui.get_child_count() - 1, -1, -1):
		if main._ui.get_child(k) is MenuScreen:
			return main._ui.get_child(k)
	return null


func _test_rituals_more() -> void:
	section("Beast Messenger, Skyreading, Leyline Passage, and ritual books")
	check(Rituals.DATA.has("beast_messenger") and Rituals.DATA.has("skyreading") and Rituals.DATA.has("leyline_passage") and Rituals.DATA.has("disenchant_magic_item"),
		"three more rituals, and Disenchant with the magic items")
	var wiz1 := {"sheet": {"job": "Wizard", "level": 1, "rituals": [], "mastered": [], "ritual_book": []}}
	var wiz5 := {"sheet": {"job": "Wizard", "level": 5, "rituals": [], "mastered": [], "ritual_book": []}}
	check(Rituals.for_spellbook(wiz1).is_empty() and "leyline_passage" in Rituals.for_spellbook(wiz5) and not "skyreading" in Rituals.for_spellbook(wiz5),
		"Ritual Caster from level 2: Arcane rituals, Leyline Passage at level 5, no Primordial")
	wiz5.sheet.ritual_book.append("leyline_passage")
	check("leyline_passage" in Rituals.known(wiz5) and Rituals.from_spellbook(wiz5, "leyline_passage") and not "leyline_passage" in Rituals.for_spellbook(wiz5),
		"in the spellbook: performed, ten minutes longer")
	var student := {"alive": true, "data": {"name": "Ash", "sheet": {"studying": ["tongues_of_ink"], "mastered": []}}}
	var said := Rituals.study([student])
	check(student.data.sheet.mastered == ["tongues_of_ink"] and student.data.sheet.studying.is_empty() and said.size() == 1, "a Ritualist's book is mastered at the next camp")
	var book := Rituals.book("alarm_ward")
	check(Items.shape(book).size() == 2 and Rituals.book_resale(book) == (50 + Rituals.BOOK_PRICE) / 2, "a ritual book: two squares, half its price back")
	# On the road.
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.take_contract("fernhollow")
	main.begin_with(HeroKits.companions()[0], 21, false)
	await ticks(2)
	main.resume()
	main._enter_road("camp")
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	var j := Run.journey
	Run.job = "taken"
	Run.deadline = Run.day() + 5
	Run.coins = 2000
	main._rites.clear()
	var deadline := Run.deadline
	main._perform(0, "beast_messenger", {}, func() -> void: pass)
	await ticks(1)
	main._rites.clear()
	check(Run.deadline == deadline + 1 and main._ritual_blocked(0, "beast_messenger", {}) == "word sent already this job", "Beast Messenger: a day more, once a job")
	main.resume()
	j.north_rests = -1
	main._perform(0, "skyreading", {}, func() -> void: pass)
	await ticks(1)
	check(j.knows_north(), "Skyreading: north, so no getting Lost tomorrow")
	Run.rests += 2
	check(not j.knows_north(), "until the next proper rest")
	main.resume()
	Run.visited.assign([])
	check(main._leyline_places().is_empty() and main._ritual_blocked(0, "leyline_passage", {}) == "no circle you know to go to", "no town been to: no circle")
	Run.visited.assign([Run.contract])
	check(main._leyline_places() == [Run.contract], "a job still to do: only its own town")
	var coins := Run.coins
	main._leyline_to(Run.contract)
	await ticks(3)
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	check(Run.journey == null and main._level is TownLevel, "the Caravan steps out in town")
	Run.job = "done"
	check(main._leyline_places().is_empty(), "in town, the town you're in isn't a place to go")
	check(coins == Run.coins, "(the coin is paid at the circle's menu)")
	main.resume()
	main.free()
	Run.start("warrior", 5)


func _test_omen_dice() -> void:
	section("Omen dice on a check")
	Run.start_party(HeroKits.fill_party(HeroKits.companions()[1]), 36, "barrow", true)
	var j := Journey.new()
	Run.omen = 0
	Run.omen_call = 0
	check(await j._omen(0, "CHA (Oration)", 10, 12) == [false, 10] and Run.omen == 0, "the party's call is never: no Omen")
	Run.omen_call = 1
	check(await j._omen(0, "CHA (Oration)", 10, 17) == [false, 10] and Run.omen == 0, "one die can't close a gap of 7: it isn't rolled")
	Run.omen_call = 3
	var saved := false
	var reckoned := false
	var most := 0
	for s in 300:
		j.rng.seed = s
		Run.omen = 0
		Run.reckoning = false
		var result: Array = await j._omen(0, "CHA (Oration)", 10, 14)
		most = maxi(most, Run.omen)
		if result[0]:
			saved = true
			check_once("saved", Run.omen >= 1 and not Run.reckoning, "Omen saves a check, and every die goes to the dungeon")
		if Run.reckoning:
			reckoned = true
			check_once("reckoned", not result[0] and Run.omen >= Run.RECKONING_OMEN + 1, "a 1 is a Reckoning: it fails, and the dungeon takes 3 more")
	check(saved and reckoned, "both happen")
	check(most <= Run.OMEN_MOST + Run.RECKONING_OMEN, "no more than the party's call is rolled")
	# The dungeon's spend after a Reckoning
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	check(Omens.price(Omens.buy(9, rng)) <= Omens.LIMIT, "the dungeon spends up to 3 at a node")
	rng.seed = 4
	check(Omens.price(Omens.buy(9, rng, 9)) > Omens.LIMIT, "after a Reckoning, more")
	Run.omen = 9
	Run.reckoning = true
	var info := {"seed": 5, "omens": []}
	Run.settle_omen(info)
	check(not Run.reckoning and Omens.price(info.omens) > Omens.LIMIT, "it spends it all on the next new node, and the Reckoning is settled")
	Run.omen = 0


## Checks one thing the first time it happens in a loop.
var _checked_once := {}


func check_once(key: String, ok: bool, what: String) -> void:
	if _checked_once.has(key):
		return
	_checked_once[key] = true
	check(ok, what)


func _test_reagents() -> void:
	section("reagents")
	get_tree().paused = false
	check(Alchemy.counts("guiding_bolt") and Alchemy.counts("channel_divinity") and not Alchemy.counts("holy_flame"), "levelled spells and Channel Divinity count; cantrips don't")
	var arena := _arena()
	var hero := Fighter.spawn("cleric", HeroKits.fighter_data(_cleric(2)), Fighter.Faction.PARTY)
	arena.add_child(hero)
	var friend := _hero_of(arena, "Tiriande Human", Vector3(1.5, 0, 0))
	var foe := _dummy(arena, Vector3(0, 0, -3))
	await ticks(2)
	check(Alchemy.damaging(hero, "guiding_bolt") and not Alchemy.damaging(hero, "mend_wounds") and not Alchemy.damaging(hero, "shield_of_faith"), "Guiding Bolt hurts; Mend Wounds and Shield of Faith don't")
	check(Alchemy.can_ready(hero, Alchemy.material("Cold", "Junk")) != "" and Alchemy.can_ready(hero, Alchemy.material("Cold", "Good")) == "", "Junk is too weak to burn")
	Alchemy.ready_reagent(hero, Alchemy.material("Cold", "Good"))
	check(Alchemy.readied(hero).contains("frost gland"), "the HUD shows the readied reagent")
	# A weapon blow doesn't burn it.
	var swing := Attack.new()
	swing.damage = 1.0
	Alchemy.cast(hero, "guiding_bolt")
	foe.receive_attack(hero, swing)
	check(not hero.reagent.is_empty(), "a weapon blow leaves it lit")
	var hp := foe.hp
	foe.take_damage(10.0, hero, "Radiant")
	check(hero.reagent.is_empty() and hp - foe.hp > 10.0 + Alchemy.empower("Good") * 0.5 and hero.has_effect("reagent_wait"), "the spell's damage carries the reagent's die, and it's burned")
	check(not foe.has_effect("slowed"), "a Good reagent Empowers; it doesn't Infuse too")
	# Not again within 6s
	Alchemy.ready_reagent(hero, Alchemy.material("Fire", "Low"))
	Alchemy.cast(hero, "guiding_bolt")
	check(not hero.has_effect("reagent_lit"), "one every 6s")
	hero.effects.erase("reagent_wait")
	# A spell that hurts nobody keeps a harmful reagent, and burns a friendly one.
	Alchemy.cast(hero, "mend_wounds")
	check(not hero.reagent.is_empty(), "a Fire reagent stays for a spell that hurts")
	Alchemy.ready_reagent(hero, Alchemy.material("Body", "Good"))
	friend.hp = friend.max_hp * 0.5
	var before := friend.hp
	Alchemy.cast(hero, "mend_wounds")
	check(hero.reagent.is_empty() and friend.hp > before, "Body Infuses a healing spell: the most hurt friend near you heals")
	hero.effects.erase("reagent_wait")
	# Amazing: both
	Alchemy.ready_reagent(hero, Alchemy.material("Cold", "Amazing"))
	Alchemy.cast(hero, "guiding_bolt")
	foe.take_damage(10.0, hero, "Radiant")
	check(foe.has_effect("slowed"), "an Amazing reagent Empowers and Infuses both")
	# Carried between places
	var member := {}
	Alchemy.ready_reagent(hero, Alchemy.material("Void", "Low"))
	Alchemy.carry_out(hero, member)
	hero.reagent = {}
	Alchemy.carry_in(hero, member)
	check(hero.reagent.affinity == "Void", "a readied reagent goes with you to the next place")
	arena.queue_free()


func _test_alchemy_camp() -> void:
	section("alchemy: the outfitter, the counter and the fire")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	Run.start_party(HeroKits.fill_party(HeroKits.companions()[1]), 32, "barrow", true)
	Run.coins = 1000
	main.enter_town()
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	main._apothecary("")
	await ticks(1)
	check(main._pause_menu.heading == "Potions" and main._pause_menu.buttons.size() == Alchemy.SOLD.size() + 3, "the outfitter sells the kit, Herbalist's Tools, Minor Healing Potions and Antidotes")
	main._pause_menu.buttons[0][1].call()
	await ticks(1)
	check(Run.party.any(func(m: Dictionary) -> bool: return Alchemy.has_kit(m.case)) and Run.coins == 1000 - main._cost(Alchemy.KIT_PRICE), "an Alchemy Kit, bought")
	var cut := Alchemy.material("Umbra", "Good")
	Run.party[0].case.stow(cut)
	var coins := Run.coins
	main._trade(Factions.MARKET)
	await ticks(1)
	var sale: Array = main._pause_menu.buttons.filter(func(b: Array) -> bool: return String(b[0]).contains(cut.name))
	check(sale.size() == 1, "the market buys Affinity Materials")
	if not sale.is_empty():
		sale[0][1].call()
		await ticks(1)
	check(Run.coins == coins + Treasure.base_price("Good") and not Run.party[0].case.holds(cut), "at Base Price")
	main.queue_free()
	await ticks(2)
	# Brewing at a road camp
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.take_contract("fernhollow")
	main.begin_with(HeroKits.companions()[0], 21, false)
	await ticks(2)
	main.resume()
	var who := 0
	Run.party[who].case.stow(Alchemy.kit())
	var sheet := CharacterSheet.from_dict(Run.party[who].data.sheet)
	sheet.heritage = "Paxiu"
	sheet.tidy()
	Run.party[who].data.sheet = sheet.to_dict()
	Run.party[who].case.stow(Alchemy.material("Body", "Junk"))
	main._enter_road("camp")
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	var options: Array = main._alchemy_options()
	var brew: Array = options.filter(func(o: Array) -> bool: return String(o[0]).contains("Minor Healing"))
	check(brew.size() == 1 and String(brew[0][0]).contains("%d doses" % (Alchemy.DOSES + 1)), "a Paxiu at a road camp brews a vial with a dose more")
	brew[0][1].call()
	var potions: int = Run.party.reduce(func(n: int, m: Dictionary) -> int:
		return n + (m.case as Backpack).items().filter(func(i: Dictionary) -> bool: return i.kind == "potion").map(func(i: Dictionary) -> int: return Alchemy.doses_in(i)).reduce(func(a: int, b: int) -> int: return a + b, 0), 0)
	check(potions == Alchemy.DOSES + 1, "one vial of four doses from one material")
	var smoke: Array = main._alchemy_options().filter(func(o: Array) -> bool: return String(o[0]).contains("Volatile"))
	check(smoke.size() == 1, "and a Volatile Reaction")
	smoke[0][1].call()
	check(main._alchemy_options().filter(func(o: Array) -> bool: return String(o[0]).contains("Volatile")).is_empty(), "once a camp")
	main.queue_free()
	await ticks(2)


func _test_cultivate_rules() -> void:
	section("alchemy: Batches, the workshop's potions and a companion's own brewing")
	var data := {"sheet": _of("Paxiu").to_dict()}
	var pack := Backpack.grid(6, 6)
	pack.stow(Alchemy.kit())
	var herbs := Alchemy.batch()
	pack.stow(herbs)
	check(Alchemy.brew_with("minor_healing", pack) == herbs, "a Batch stands in for a material")
	pack.stow(Alchemy.material("Body", "Junk"))
	check(Alchemy.brew_with("minor_healing", pack).kind == "material", "but Junk goes first: it's worth less")
	var good := Alchemy.material("Body", "Good")
	var only_good := Backpack.grid(6, 6)
	only_good.stow(good)
	only_good.stow(Alchemy.batch())
	check(Alchemy.brew_with("minor_healing", only_good).kind == "batch", "and a Batch before anything better than Low")
	check(not Alchemy.takes_batch("blade_poison") and not Alchemy.takes_batch("greater_healing") and not Alchemy.takes_batch("resistance") and Alchemy.takes_batch("spirit_ward"),
		"a Batch stands in up to Good: not for poison, Greater Healing or a Draught of Resistance")
	var drakes := Alchemy.made_from("resistance", Alchemy.material("Fire", "Low"))
	check(drakes.name == "Draught of Heat Resistance" and drakes.resists == "Heat", "a Draught of Resistance takes its type from the material")
	data.sheet.level = 5
	var at_camp := Backpack.grid(6, 6)
	at_camp.stow(Alchemy.kit())
	at_camp.stow(Alchemy.material("Air", "Good"))
	at_camp.stow(Alchemy.material("Fire", "Good"))
	check(Alchemy.brewable(data, at_camp).all(func(b: Array) -> bool: return String(b[0]).begins_with("tincture_")), "the workshop's potions aren't brewed at a camp's fire (a tincture is)")
	check("haste" in Lifestyles.term_potions({"sheet": {"level": 1}}) and not "greater_healing" in Lifestyles.term_potions({"sheet": {"level": 1}}),
		"a Term brews up to two levels past the hero's own")
	var own := Lifestyles.own_brew(data, at_camp)
	check(own.id == "alchemy" and own.potion == "haste" and own.own, "a companion picks the dearest thing it has the makings of")
	check(Lifestyles.own_brew({"sheet": _of("Tiriande Human").to_dict()}, at_camp).is_empty(), "nothing, untrained")
	check(Items.describe(Alchemy.herb_tools()).contains("Herbalist") and Items.describe(herbs).contains("Good"), "the tools and a Batch say what they're for")


func _test_blade_poison() -> void:
	section("alchemy: blade poison and the workshop's draughts")
	get_tree().paused = false
	var arena := _arena()
	var hero := _hero_of(arena, "Paxiu")
	hero.pack = Backpack.grid(6, 6)
	await ticks(2)
	var vial := Alchemy.potion("blade_poison")
	hero.pack.stow(vial)
	check(Alchemy.drink(hero) == "No potions", "a blade poison isn't drunk")
	check(Alchemy.can_coat(vial) == "", "anyone can coat a blade, out of a fight")
	Alchemy.coat(hero, vial)
	check(int(hero.oil.poison) == Alchemy.BLADE_HITS and Alchemy.readied(hero).contains("3 hits"), "three hits' worth, on the HUD")
	var foe := _dummy(arena, Vector3(0, 0, -1.4))
	await ticks(1)
	var swing := Attack.new()
	swing.damage = 1.0
	foe.receive_attack(hero, swing)
	check(foe.has_effect("poison") and foe.has_effect("venom") and int(hero.oil.poison) == 2, "a hit poisons, and the venom eats at it")
	var hp := foe.hp
	await get_tree().create_timer(1.1).timeout
	check(foe.hp < hp, "Toxic damage over time")
	foe.receive_attack(hero, swing)
	foe.receive_attack(hero, swing)
	check(hero.oil.is_empty(), "three hits, and it's spent")
	var sheet: Dictionary = hero.data.get("sheet", {})
	sheet["job"] = "Rogue"
	sheet["calling"] = "Assassin"
	hero.data["sheet"] = sheet
	foe.effects.erase("poison")
	Alchemy.coat(hero, vial)
	foe.receive_attack(hero, swing)
	check(float(foe.effects.get("poison", 0.0)) > Alchemy.BLADE_POISON * 1.5, "an Assassin's lasts twice as long")
	Alchemy.quaff(hero, "resistance", "Cold")
	check(is_equal_approx(hero.type_share("Cold", null), 0.5) and is_equal_approx(hero.type_share("Heat", null), 1.0), "a Draught of Cold Resistance")
	var member := {}
	Alchemy.carry_out(hero, member)
	check(member.draughts.has("resist_cold"), "and it lasts past the place")
	Alchemy.quaff(hero, "haste")
	check(hero.has_effect("quickened"), "a Quicksilver Draught quickens")
	arena.queue_free()


func _test_herbalist() -> void:
	section("alchemy: Herbalist's Tools, Cultivate and the Herbalist")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.take_contract("fernhollow")
	main.begin_with(HeroKits.companions()[0], 21, false)
	await ticks(2)
	main.resume()
	main._enter_road("camp")
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	var j := Run.journey
	main._choose_work(0)
	await ticks(1)
	check(not main._pause_menu.buttons.any(func(b: Array) -> bool: return str(b[0]).begins_with("Cultivate")), "no tools, no Cultivate")
	Run.party[0].case.stow(Alchemy.herb_tools())
	main._choose_work(0)
	await ticks(1)
	check(main._pause_menu.buttons.any(func(b: Array) -> bool: return str(b[0]).begins_with("Cultivate")), "with Herbalist's Tools, a bed of herbs")
	# The Herbalist
	check(main._herbalist_level(j) == 0 and main._herbalist(j).is_empty(), "no Herbalist's Table, no Herbalist")
	j.kit["upgrades"] = ["herb_table"]
	j.crew = Caravan.CREW + 1
	check(j.has("herb_table"), "a Herbalist's Table, with a hand to water it")
	j.posts["herbalist"] = 0
	check(main._herbalist_level(j) == int(Run.party[0].data.get("level", 1)), "at their level")
	var hurt: Fighter = main._level.heroes[1]
	hurt.hp = hurt.max_hp * 0.5
	var before := hurt.hp
	var said: Array[String] = main._herbalist(j)
	check(hurt.hp > before and said.any(func(l: String) -> bool: return l.contains("Herbalist's Table")), "each night, health for whoever is worst hurt")
	Run.party[0].data["level"] = 5
	var potions := 0
	for n in 12:
		for h: Fighter in main._level.heroes:
			h.hp = h.max_hp
		main._herbalist(j)
		potions = Run.party.reduce(func(c: int, m: Dictionary) -> int:
			return c + (m.case as Backpack).items().filter(func(i: Dictionary) -> bool: return i.kind == "potion").size(), 0)
		if potions > 0:
			break
	check(potions > 0, "with nobody hurt, every 8 makes a Minor Healing Potion")
	j.posts.erase("herbalist")
	Run.crew.followers.append({"name": "Mabli", "template": "hedge_druid", "archetype": 0, "level": 2, "loyalty": 5})
	check(main._herbalist_level(j) == 2, "a Hedge Druid tends the beds with nobody on the post")
	Run.crew.followers.clear()
	# Cultivate, through the night
	main._work = {0: "Cultivate"}
	main._night = {}
	await main._after_the_night()
	check((Run.party[0].case as Backpack).items().any(func(i: Dictionary) -> bool: return i.kind == "batch"), "a Batch of herbs by morning")
	main.show_caravan()
	await ticks(1)
	var wagon_menu: Array = main._ui.get_children().filter(func(c: Node) -> bool: return c is MenuScreen)
	check(not wagon_menu.is_empty() and (wagon_menu[-1] as MenuScreen).buttons.any(func(b: Array) -> bool: return str(b[0]).begins_with("Herbalist")), "and the post can be held")
	main.queue_free()
	await ticks(2)


func _test_doses() -> void:
	section("alchemy: vials, doses and pouring them together")
	get_tree().paused = false
	var arena := _arena()
	var hero := _hero_of(arena, "Paxiu")
	hero.pack = Backpack.grid(6, 6)
	await ticks(2)
	check(float(Abilities.DATA.drink.cast) == Alchemy.DRINK_SECONDS and Alchemy.DRINK_SECONDS == 2.0, "a drink takes two seconds")
	var vial := Alchemy.potion("minor_healing")
	hero.pack.stow(vial)
	hero.hp = hero.max_hp * 0.3
	Alchemy.drink(hero)
	check(Alchemy.doses_in(vial) == Alchemy.DOSES - 1 and hero.pack.holds(vial), "a dose drunk, the vial kept")
	Alchemy.drink(hero)
	hero.hp = hero.max_hp * 0.3
	Alchemy.drink(hero)
	check(not hero.pack.holds(vial), "three doses, and the vial is empty")
	var sheet: Dictionary = hero.data.sheet
	check(Alchemy.dose_cap({"sheet": sheet}) == 3, "Trained: three doses to a vial")
	# Pouring together
	var fire := Alchemy.potion("resistance", "Heat", 2)
	var mend := Alchemy.potion("minor_healing", "", 1)
	var said := Alchemy.combine(hero, mend, fire)
	if fire.get("spoiled", false):
		check(said.contains("Spoiled") and Alchemy.effects(fire).is_empty() and Alchemy.doses_in(fire) == 3, "a failed pour spoils both, and a spoiled vial does nothing")
	else:
		check(fire.name == "Heat Resist + Minor Healing" and Alchemy.doses_in(fire) == 3 and Alchemy.doses_in(mend) == 0, "two draughts in one vial, the doses added")
		check(Alchemy.effects(fire).all(func(e: Array) -> bool: return is_equal_approx(float(e[2]), 0.5)), "each at half strength")
		check(is_equal_approx(Alchemy.heals(fire), Alchemy.heal_amount("minor_healing") * 0.5), "so a dose heals half as much")
	var full := Alchemy.potion("antidote")
	check(Alchemy.combine(hero, Alchemy.potion("antidote", "", 1), full) == "That vial is full", "a full vial takes no more")
	var part := Alchemy.potion("antidote", "", 1)
	var more := Alchemy.potion("antidote", "", 1)
	check(Alchemy.combine(hero, more, part).begins_with("Topped up") and Alchemy.doses_in(part) == 2, "the same draught just tops up, no test")
	var two := Alchemy.potion("night_eyes", "", 1)
	two["mix"] = [{"potion": "night_eyes"}, {"potion": "antidote"}]
	check(Alchemy.combine(hero, Alchemy.potion("haste", "", 1), two).contains("Expert") and Alchemy.spoiled(two), "a third draught needs an Expert: below that it spoils")
	check(not Alchemy.drinkable(Alchemy.potion("blade_poison")) and Alchemy.combine(hero, Alchemy.potion("blade_poison", "", 1), part) == "Blade Poison doesn't mix", "poison doesn't mix")
	# Single doses find a vial
	var party := [{"alive": true, "case": hero.pack}]
	var tops := Alchemy.potion("minor_healing", "", 2)
	hero.pack.stow(tops)
	check(Alchemy.add_doses(party, "minor_healing", 2) == 2 and Alchemy.doses_in(tops) == 3, "a single dose tops a vial up, and the rest makes a new one")
	arena.queue_free()


func _test_brew_forms() -> void:
	section("alchemy: troches, syringes, Potent brews, oils and tinctures")
	get_tree().paused = false
	var arena := _arena()
	var hero := _hero_of(arena, "Paxiu")
	hero.pack = Backpack.grid(6, 6)
	await ticks(2)
	var tin := Alchemy.potion("healing", "", Alchemy.TROCHE_DOSES, "troche")
	var jab := Alchemy.potion("healing", "", 2, "syringe")
	var strong := Alchemy.potion("healing", "", 3, "", true)
	check(tin.name == "Tin of Healing Troches" and jab.name == "Healing Syringe" and strong.name == "Potent Healing Potion", "named by form")
	check(is_equal_approx(Alchemy.heals(tin), Alchemy.heal_amount("healing") * 0.5) and is_equal_approx(Alchemy.heals(jab), Alchemy.heal_amount("healing"))
		and is_equal_approx(Alchemy.heals(strong), Alchemy.heal_amount("healing") * 1.5), "troches half strength, syringes full, Potent half again")
	check(Alchemy.use_seconds(tin) == 1.0 and Alchemy.use_seconds(jab) == 0.3 and Alchemy.use_seconds(strong) == 2.0, "a second for a troche, a moment for a syringe")
	hero.pack.stow(jab)
	hero.hp = hero.max_hp * 0.3
	check(Alchemy.next_use(hero) == 0.3, "the Drink button's time is the syringe's")
	hero.pack.stow(Alchemy.potion("healing", "", 3))
	check(Alchemy.form(Alchemy.pick(hero)) == "syringe", "in the same strength, the quicker one is taken first")
	check(Alchemy.room_of(tin, hero.data) == Alchemy.TROCHE_DOSES and Alchemy.room_of(jab, hero.data) == Alchemy.SYRINGE_STACK, "a tin holds ten, a square three syringes")
	var one := Alchemy.potion("healing", "", 1, "syringe")
	check(Alchemy.combine(hero, one, jab).begins_with("Topped up") and Alchemy.doses_in(jab) == 3, "syringes of the same stack")
	check(Alchemy.combine(hero, Alchemy.potion("antidote", "", 1, "syringe"), Alchemy.potion("healing", "", 1, "syringe")).begins_with("Only"), "not different ones")
	check(Alchemy.combine(hero, Alchemy.potion("healing", "", 1), tin).begins_with("Only"), "nor a vial into a tin")
	check(Alchemy.combine(hero, Alchemy.potion("healing", "", 1), Alchemy.potion("healing", "", 1, "", true)).contains("Potent"), "only a Potent brew tops up a Potent one")
	# Base for the cauldron
	check(Alchemy.base_of(Alchemy.potion("greater_healing")) == 12 and Alchemy.base_of(Alchemy.potion("minor_healing", "", 2)) == 2, "a vial's doses at their level")
	var bad := Alchemy.potion("healing", "", 3)
	bad["spoiled"] = true
	check(Alchemy.base_of(bad) == 3 and Alchemy.base_of(tin) == Alchemy.TROCHE_DOSES / 2 and Alchemy.base_of(Alchemy.batch()) == 1, "spoiled brews, troches and Batches only dregs")
	check(Alchemy.base_of(tin) < Alchemy.base_for("healing", "troche"), "a tin poured back gives less than it took")
	check(Alchemy.base_for("healing", "syringe", true) == 20 and Alchemy.base_for("oil_flaming") == 3 and Alchemy.base_for("tincture_thorned") == 0, "what each form wants")
	# Oils and tinctures
	var spatha := Items.gear("Spatha")
	hero.pack.wear(spatha, "main")
	var oil := Alchemy.potion("oil_flaming", "", 1)
	check(Alchemy.coats_at(oil) == "main" and not Alchemy.drinkable(oil) and Alchemy.can_coat(oil, hero) == "", "a brewed oil goes on the weapon in hand")
	check(Alchemy.can_coat(Alchemy.potion("oil_thundering", "", 1), hero).begins_with("It won't take"), "if it's the kind of weapon that takes it")
	Alchemy.coat(hero, oil)
	check(Enchants.has(hero, "flaming") and Enchants.weapon_glow(hero) == Enchants.GLOW.flaming, "and it's Flaming, glow and all")
	var tincture := Alchemy.potion("tincture_thorned", "", 1)
	check(Alchemy.coats_at(tincture) == "body" and Alchemy.can_coat(tincture, hero).begins_with("There's no armour"), "a tincture wants armour on")
	hero.pack.wear(Items.gear("Splint"), "body")
	check(Alchemy.can_coat(tincture, hero) == "", "heavy armour takes Thorned")
	Alchemy.coat(hero, tincture)
	check(Enchants.has(hero, "thorned"), "and it's Thorned")
	Enchants.secured([hero])
	check(not Enchants.has(hero, "flaming") and not Enchants.has(hero, "thorned"), "until the place is made safe")
	check(not "oil_flaming" in Lifestyles.term_potions({"sheet": {"level": 3}}) and "oil_flaming" in Lifestyles.term_potions({"sheet": {"level": 3}}, true),
		"brewed oils only at the Lab")
	arena.queue_free()


## The cauldron played by hand: put in, grind to the fill line, heat in the band, stir steady, decant.
func _test_craft_station() -> void:
	section("alchemy: the cauldron, by hand")
	var herb := {"name": "Wolfsbane", "kind": "material", "affinity": "Toxic"}
	check(CraftStation.grind_target(herb) == CraftStation.grind_target(herb.duplicate()) and CraftStation.grind_target(herb) >= 0.3
		and CraftStation.grind_target(herb) <= 0.85, "each material always wants the same fill line")
	check(CraftStation.bonus_for(1.0) == 3 and CraftStation.bonus_for(0.5) == 0 and CraftStation.bonus_for(0.0) == -3, "the average is -3 to +3 on the roll")
	var st := CraftStation.create(null, "Test", herb, Color.GREEN, 0)
	var got: Array[Dictionary] = []
	st.finished.connect(func(r: Dictionary) -> void: got.append(r))
	check(CraftStation.create(null, "Test", herb, Color.GREEN, 2).widen() > st.widen(), "skill widens the bands")
	st.feed(Vector2.ZERO, true, true, 0.05)
	for k in 10:
		st.feed(Vector2.ZERO, false, false, 0.1)
	check(st.current() == "grind", "in, then the grind")
	st.feed(Vector2.ZERO, false, false, 0.5)
	var guard := 0
	while st.ground < st.target and guard < 5000:  # the rod worked up and down through it
		st.feed(Vector2(0, 1) if guard % 2 == 0 else Vector2(0, -0.15), false, false, 0.05)
		guard += 1
	check(st.ground > 0.0 and guard < 5000, "working the rod through it grinds it down")
	check(st.grind_score() == 1.0, "stopped at the line: full marks")
	st.feed(Vector2.ZERO, false, true, 0.016)
	check(st.current() == "heat" and is_equal_approx(float(st.scores.grind), 1.0), "then the fire")
	guard = 0
	while st.current() == "heat" and guard < 5000:  # pump when it's below the middle
		st.feed(Vector2.ZERO, st.heat < CraftStation.HEAT_AT, false, 1.0 / 30.0)
		guard += 1
	check(st.current() == "stir" and not st.spoiled and float(st.scores.heat) > 0.7, "kept in the band, it takes (%.2f)" % float(st.scores.get("heat", 0.0)))
	var a := 0.0
	guard = 0
	while st.current() == "stir" and guard < 5000:  # round at the steady pace
		a += TAU * CraftStation.STIR_TURN / 60.0
		st.feed(Vector2.from_angle(a), false, false, 1.0 / 60.0)
		guard += 1
	check(st.current() == "decant" and float(st.scores.stir) > 0.8, "a steady stir (%.2f)" % float(st.scores.get("stir", 0.0)))
	st.feed(Vector2.ZERO, false, true, 0.05)
	for k in 20:
		st.feed(Vector2.ZERO, false, false, 0.1)
	check(got.size() == 1 and not got[0].skipped and int(got[0].bonus) >= 2, "decanted: good work is a bonus on the roll (%s)" % [got])
	var hot := CraftStation.create(null, "Test", herb, Color.GREEN, 0, "", ["heat"] as Array[String])
	var burnt: Array[Dictionary] = []
	hot.finished.connect(func(r: Dictionary) -> void: burnt.append(r))
	for k in 600:
		hot.feed(Vector2.ZERO, true, false, 1.0 / 30.0)
	check(burnt.size() == 1 and burnt[0].spoiled, "bellows held past the red: it spoils")
	var left := CraftStation.create(null, "Test", herb, Color.GREEN, 0)
	var skipped: Array[Dictionary] = []
	left.finished.connect(func(r: Dictionary) -> void: skipped.append(r))
	left.skip()
	check(skipped.size() == 1 and skipped[0].skipped and int(skipped[0].bonus) == 0, "left to the dice: a plain roll")
	check(Alchemy.camp_doses({"score": 0.9}) == 1 and Alchemy.camp_doses({"score": 0.1}) == -1 and Alchemy.camp_doses({}) == 0
		and Alchemy.camp_doses({"skipped": true, "score": 0.5}) == 0, "at camp: fine work a dose more, rough one fewer")
	check(not Journey.chooser.is_valid(), "under a test nobody is at the bench: the dice decide")
	for s2 in [st, hot, left]:
		s2.free()


func _test_elixirs() -> void:
	section("alchemy: the Elixirs")
	get_tree().paused = false
	var arena := _arena()
	var hero := _hero_of(arena, "Paxiu")
	hero.pack = Backpack.grid(6, 6)
	await ticks(2)
	var ids: Array = Alchemy.POTIONS.keys().filter(func(id: String) -> bool: return Alchemy.POTIONS[id].get("elixir", false))
	check(ids.size() == 18 and ids.all(func(id: String) -> bool: return Alchemy.AFFINITIES.has(String(Alchemy.POTIONS[id].affinity))), "eighteen, one per affinity")
	check(ids.all(func(id: String) -> bool: return int(Alchemy.POTIONS[id].base) == 20 and Alchemy.POTIONS[id].quality == "High"), "each a High material and 20 base")
	check(not "elixir_fire" in Lifestyles.term_potions({"sheet": {"level": 2}}, true) and "elixir_fire" in Lifestyles.term_potions({"sheet": {"level": 3}}, true)
		and not "elixir_fire" in Lifestyles.term_potions({"sheet": {"level": 5}}), "only at the Lab, from level 3")
	var anvil := Alchemy.potion("elixir_metal", "", 1)
	check(Alchemy.combine(hero, Alchemy.potion("elixir_metal", "", 1), anvil) == "An Elixir doesn't mix", "never mixed")
	hero.pack.stow(anvil)
	hero.hp = hero.max_hp * 0.2
	check(Alchemy.pick(hero).is_empty(), "the Drink button leaves Elixirs be")
	# Drunk: what each does, a few
	Alchemy.quaff(hero, "elixir_metal")
	check(Alchemy.elixir_of(hero) == "elixir_metal" and is_equal_approx(Alchemy.armour(hero), Alchemy.ANVIL * HeroKits.ARMOUR_PER_DEFENSE), "the Anvil: +2 Defense")
	Alchemy.quaff(hero, "elixir_earth")
	check(Alchemy.elixir_of(hero) == "elixir_earth" and Alchemy.armour(hero) == 0.0, "a new Elixir ends the last")
	check(is_equal_approx(Alchemy.soak(hero, 10.0 * HeroKits.HP_SCALE, "Slash"), 8.0 * HeroKits.HP_SCALE) and Alchemy.soak(hero, 10.0, "Heat") == 10.0, "Stoneskin: 2 off a blow")
	Alchemy.quaff(hero, "elixir_body")
	check(hero.hp == hero.max_hp, "the Elixir of Life heals fully")
	Alchemy.quaff(hero, "elixir_cold")
	check(Enchants.has(hero, "frostbitten") and Alchemy.warded(hero, "Cold"), "Winter's Blood: Frostbitten hits and Cold resisted")
	Alchemy.quaff(hero, "elixir_toxic")
	hero.add_effect("poison", 5.0)
	check(not hero.has_effect("poison") and Enchants.has(hero, "venomous"), "Mithridate: no poison takes you")
	Alchemy.quaff(hero, "elixir_electric")
	check(hero.has_effect("quickened") and Enchants.watchful(hero), "Quicksilver Nerves: quicker, and watchful")
	Alchemy.quaff(hero, "elixir_air")
	check(not hero.has_effect("quickened") and Alchemy.speed(hero) > 1.0 and Alchemy.dodge(hero) > 1.0, "its quickness ends quietly; the Gale: quicker and farther")
	Alchemy.quaff(hero, "elixir_void")
	hero.add_effect("grabbed", 3.0)
	check(not hero.has_effect("grabbed") and Alchemy.unmoved(hero) and Alchemy.sure_footed(hero), "the Hollow: nothing grabs or moves you")
	Alchemy.quaff(hero, "elixir_fire", "", 1.5)
	hero.take_pure(hero.max_hp * 3.0)
	check(hero.is_up() and is_equal_approx(hero.hp, hero.max_hp * Alchemy.PHOENIX * 1.5) and hero.elixir.get("spent", false), "the Phoenix: once, a Potent quarter and a half back")
	hero.take_pure(hero.max_hp * 3.0)
	check(not hero.is_up(), "only once")
	hero.revive(1.0)
	hero.hp = hero.max_hp * 0.5
	Alchemy.quaff(hero, "elixir_water")
	var was := hero.hp
	await ticks(30)
	check(hero.hp > was, "the Tide mends you slowly")
	Enchants.secured([hero])
	check(hero.elixir.is_empty(), "until the place is made safe")
	# Drunk from the Head, in the pack
	var arcane := Alchemy.potion("elixir_arcane", "", 2, "", true)
	check(Alchemy.effects(arcane)[0][2] == Alchemy.POTENT and Items.describe(arcane) != "", "a Potent Elixir")
	arena.queue_free()


func _test_codex() -> void:
	section("the Enchanter's Codex: absorbing, runes, Rune Scrolls and salts")
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var book := Enchants.codex()
	var blade := Enchants.make("Spatha", "flaming")
	check(Enchants.absorbable(blade) and not Enchants.absorbable(Enchants.worn_item("Helm of the Watch")), "an enchanted piece can be absorbed, a Worn Item can't")
	var entry := Enchants.absorb(blade, book)
	check(entry == "flaming" and Enchants.of(blade).is_empty() and book.known == ["flaming"] and int(book.runes) == Enchants.RUNES[2], "the piece goes plain; the Codex knows it, and has 5 runes")
	var warded := Enchants.make("Gambeson", "resistant", "Cold")
	check(Enchants.absorb(warded, book) == "resistant:Cold" and Enchants.known_name("resistant:Cold") == "Resistant (Cold)", "a Resistant one keeps its type")
	check(Enchants.runes_for("balanced") == 2 and Enchants.runes_for("quick") == 12, "Simple 2, Elite 12")
	var scroll := {"kind": "rune_scroll", "name": "Rune Scroll (4 runes)", "runes": 4}
	var had := int(book.runes)
	Enchants.read_into(scroll, book)
	check(int(book.runes) == had + 4, "a Rune Scroll's runes go in")
	check(Enchants.read_into({"kind": "rune_scroll", "teaches": "guarding"}, book).contains("Guarding") and "guarding" in book.known, "or it teaches one")
	check(Enchants.read_into({"kind": "rune_scroll", "teaches": "guarding"}, book).contains("runes instead"), "known already: runes instead")
	var salts := Alchemy.salts(rng)
	check(int(salts.base) >= Alchemy.SALTS_BASE[0] and int(salts.base) <= Alchemy.SALTS_BASE[1] and Alchemy.base_of(salts) == int(salts.base), "salts: 10 to 25 base")
	var found := Enchants.arcana_find(rng, 1.0)
	check(found.get("kind", "") in ["salts", "rune_scroll"] and Enchants.arcana_find(rng, 0.0).is_empty(), "found in chests and hoards, now and then")
	# At home and in town
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	Run.start_party(HeroKits.fill_party(HeroKits.companions()[1]), 33, "fernhollow", true)
	main.enter_town()
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	var who := 3
	var sheet: CharacterSheet = main._sheet_of(who)
	sheet.advances.append(Lifestyles.CRAFT_SKILL)
	main._set_sheet(who, sheet)
	var pack: Backpack = Run.party[who].case
	Run.coins = 2000
	var piece: Dictionary = Catalog.for_sale([sheet.job], 1)[0]
	var plain := Items.gear(piece.name)
	pack.stow(plain)
	var old := Enchants.make(piece.name, Enchants.fitting(piece.name, 1)[0])
	pack.stow(old)
	main._enchanter()
	await ticks(1)
	var buy: Array = main._pause_menu.buttons.filter(func(b: Array) -> bool: return str(b[0]).begins_with("Buy an Enchanter's Codex"))
	check(buy.size() == 1, "the Workshops' enchanter sells a Codex")
	(buy[0][1] as Callable).call()
	await ticks(2)
	var codex: Dictionary = main._codex_for(who)
	check(not codex.is_empty(), "bought")
	var absorb: Array = main._pause_menu.buttons.filter(func(b: Array) -> bool: return str(b[0]).begins_with("Absorb") and str(b[0]).contains("coin"))
	check(not absorb.is_empty(), "and lifts an enchantment out for a fee")
	var coins := Run.coins
	(absorb[0][1] as Callable).call()
	await ticks(2)
	check(Run.coins < coins and not Array(codex.known).is_empty() and int(codex.runes) >= Enchants.RUNES[1], "paid, and in the Codex")
	main.resume()
	if not pack.holds(codex):  # into the enchanter's own pack, for laying by hand
		for m: Dictionary in Run.party:
			(m.case as Backpack).remove(codex)
		pack.stow(codex)
	codex.runes = 20
	codex.known = [Enchants.fitting(piece.name, 1)[0]]
	var rows: Array = main._hand_enchants(who).filter(func(r: Array) -> bool: return r[2].get("kind", "") == "codex")
	check(not rows.is_empty(), "a known enchantment can be laid by hand for runes")
	main._pick_hand_enchant(who)
	await ticks(1)
	var lay: Array = main._pause_menu.buttons.filter(func(b: Array) -> bool: return str(b[0]).contains("runes from the Codex"))
	check(not lay.is_empty(), "the hand list says so")
	(lay[0][1] as Callable).call()
	await ticks(2)
	var line: String = await main._craft(who, main._life[who])
	check(int(codex.runes) == 20 - Enchants.runes_for(String(codex.known[0])), "the runes are spent, no material (%s)" % line)
	for c in main._ui.get_children():
		if c is DiceTray:
			c.free()
	main.free()


func _test_alchemy_lab() -> void:
	section("the Alchemist's Lab: the cauldron, base, and brewing forms")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.take_contract("fernhollow")
	main.begin_with(HeroKits.companions()[1], 41, true)
	while main._level == null or not main._level.ready_to_play:
		await ticks(1)
	Run.add_influence(0, Estate.GRANT_INFLUENCE, "Thornwick")
	Run.add_holdings(Estate.FOUND_HOLDINGS + 2, "test")
	check(Run.found_estate(9), "an Estate")
	Run.estate.buildings.append({"id": "alchemy_lab", "upgrades": 0})
	check(Estate.has(Run.estate, "alchemy_lab") and "alchemy" in Estate.home_life(Run.estate), "the Lab: Alchemy at home")
	main.enter_estate()
	while not (main._level is EstateLevel) or not main._level.ready_to_play:
		await ticks(1)
	check(main._lab_here(), "at the Lab")
	var who := 3
	var sheet: CharacterSheet = main._sheet_of(who)
	if sheet.skill_tier(Alchemy.SKILL) < 1:
		sheet.advances.append(Alchemy.SKILL)
	main._set_sheet(who, sheet)
	var pack: Backpack = Run.party[who].case
	for item in pack.items().filter(func(i: Dictionary) -> bool: return i.get("kind", "") == "potion"):
		pack.remove(item)
	var bad := Alchemy.potion("minor_healing", "", 3)
	bad["spoiled"] = true
	pack.stow(bad)
	pack.stow(Alchemy.potion("greater_healing"))
	Run.estate["batches"] = 2
	Run.estate["base"] = 0
	main._lab()
	await ticks(1)
	var buttons: Array = main._pause_menu.buttons
	check(buttons.any(func(b: Array) -> bool: return str(b[0]).begins_with("Pour in every spoiled brew (1, +3)")), "the spoiled brews all at once")
	check(buttons.any(func(b: Array) -> bool: return str(b[0]).contains("Greater Healing Potion (+12)")), "a vial, at its doses' levels")
	check(buttons.any(func(b: Array) -> bool: return str(b[0]).contains("Batches (2, +2)")), "and the Herb Garden's Batches")
	for label in ["Pour in every spoiled", "Greater Healing", "Batches"]:
		for b: Array in main._pause_menu.buttons:
			if str(b[0]).contains(label):
				(b[1] as Callable).call()
				break
		await ticks(1)
	check(int(Run.estate.base) == 17 and not pack.holds(bad) and int(Run.estate.batches) == 0, "poured: 17 base")
	main.resume()
	main._pick_brew(who)
	await ticks(1)
	check(main._pause_menu.buttons.any(func(b: Array) -> bool: return str(b[0]).contains("Flaming Oil") and str(b[0]).contains("only the Lab")), "brewed oils on the Lab's list")
	main.resume()
	main._pick_form(who, {"id": "alchemy", "potion": "minor_healing"})
	await ticks(1)
	check(main._pause_menu.buttons.any(func(b: Array) -> bool: return str(b[0]).contains("Tins of Minor Healing Troches (10 base each)")), "a vial, troches or syringes, plain or Potent")
	main.resume()
	Run.coins = 1000
	var choice := {"id": "alchemy", "potion": "minor_healing", "form": "troche"}
	var tins: Array = []
	for n in 8:
		var line: String = await main._alchemy_term(who, choice)
		tins = pack.items().filter(func(i: Dictionary) -> bool: return Alchemy.form(i) == "troche") \
			+ Run.wagon.filter(func(i: Dictionary) -> bool: return Alchemy.form(i) == "troche")
		if not tins.is_empty():
			check(line.contains("base left"), "the line says what's left in the cauldron")
			break
	check(tins.size() == 1 and Alchemy.doses_in(tins[0]) >= Alchemy.TROCHE_DOSES and int(Run.estate.base) == 7, "a tin of troches, ten base from the cauldron")
	Run.party[who].erase("brewing")
	var dry := ""
	for n in 8:
		dry = await main._alchemy_term(who, {"id": "alchemy", "potion": "minor_healing", "form": "syringe"})
		if dry.contains("base"):
			break
	check(dry.contains("hasn't the 15 base"), "too little base: nothing made")
	# An Elixir: High material and 20 base, a dose (two from an Expert), Potent from Amazing
	Run.party[who].erase("brewing")
	Run.estate.base = 40
	pack.stow(Alchemy.material("Fire", "Amazing"))
	var elixirs: Array = []
	for n in 12:
		await main._alchemy_term(who, {"id": "alchemy", "potion": "elixir_fire"})
		elixirs = pack.items().filter(func(i: Dictionary) -> bool: return Alchemy.elixir(i)) + Run.wagon.filter(func(i: Dictionary) -> bool: return Alchemy.elixir(i))
		if not elixirs.is_empty():
			break
	check(elixirs.size() == 1 and Alchemy.doses_in(elixirs[0]) <= 2 and Alchemy.potent(elixirs[0]) and int(Run.estate.base) == 20, "an Elixir of the Phoenix, Potent from the Amazing ember, 20 base gone")
	# The Enchanting Table: bind a Codex, absorb with no fee
	Run.estate.buildings.append({"id": "enchanting_table", "upgrades": 0})
	check(Estate.has(Run.estate, "enchanting_table"), "an Enchanting Table")
	pack.stow(Enchants.make("Spatha", "balanced"))
	Run.coins = 100
	main._enchanting_table()
	await ticks(1)
	var bind: Array = main._pause_menu.buttons.filter(func(b: Array) -> bool: return str(b[0]).begins_with("A Codex for %s" % Run.party[who].data.name))
	check(bind.size() == 1, "binds a Codex")
	(bind[0][1] as Callable).call()
	await ticks(2)
	var free: Array = main._pause_menu.buttons.filter(func(b: Array) -> bool: return str(b[0]).contains("Balanced") and str(b[0]).begins_with("Absorb") and not str(b[0]).contains("coin)"))
	check(not free.is_empty(), "and absorbs for nothing")
	main.resume()
	for c in main._ui.get_children():
		if c is DiceTray:
			c.free()
	main.free()


func _test_affinity_slots() -> void:
	section("Affinity-made pieces: two enchantments")
	var sword := Items.gear("Spatha")
	check(Enchants.room(sword) and not Enchants.room(Enchants.make("Spatha", "balanced")), "a plain piece has room for one")
	sword["affinity_made"] = true
	Enchants.lay(sword, "balanced")
	check(Enchants.room(sword) and not "balanced" in Enchants.can_take(sword) and "flaming" in Enchants.can_take(sword), "an Affinity-made one for a second, not the same twice")
	Enchants.lay(sword, "flaming")
	check(not Enchants.room(sword) and Enchants.title(sword) == "Balanced Flaming Spatha" and Enchants.ids(sword) == ["balanced", "flaming"], "both, named")
	check(Enchants.price(sword) == int(Catalog.entry("Spatha").price) + 150 + 500 and Items.describe(sword).contains("Affinity-made"), "worth both")
	var expert := _fighter(1, "Ironclad Protector")
	expert.gear_steps.assign(["arsenal"])
	var held := Backpack.new()
	held.wear(sword, "main")
	var tags: Dictionary = HeroKits.worn_numbers(expert, held.hands()).tags
	check(tags.enchants.has("balanced") and tags.enchants.has("flaming"), "and both work")
	var taken := Enchants.take(sword)
	check(taken[0] == "balanced" and Enchants.of(sword) == "flaming" and Enchants.second(sword).is_empty(), "taking one out moves the other up")
	check(Lifestyles.affinity_material("Spatha", [Alchemy.material("Fire", "High")]).size() > 0 and Lifestyles.affinity_material("Spatha", [Alchemy.material("Fire", "Good")]).is_empty(),
		"Affinity-made wants High or better, of an affinity the piece takes")
	# Buying cheap with Influence and selling dear can't go round and round.
	var list := int(Catalog.entry("Spatha").price)
	for inf in [0, 10, 20]:
		var paid := Towns.price(list, inf)
		var shop_sword := Catalog.bought(Items.gear("Spatha"), list, int(paid * Estate.FORGE))
		check(Catalog.resale_item(shop_sword, 30, inf) < int(paid * Estate.FORGE), "a bought piece never sells for what it cost (Influence %d)" % inf)
	var found := Items.gear("Spatha")
	check(Catalog.resale_item(found, 30, 20) == floori(list * Catalog.RESALE.y), "a found one sells as before")
	var enchanted := Catalog.bought(Items.gear("Spatha"), 150, 90)
	check(Catalog.resale_item(enchanted, 30, 20) <= floori(list * Catalog.RESALE.y + 90 * Catalog.SHOP_BACK), "a shop's enchantment fetches no more than it cost")
	check(Lifestyles.enchant_material("flaming", [Alchemy.material("Fire", "Good")]).is_empty() and not Lifestyles.enchant_material("balanced", [Alchemy.material("Metal", "Good")]).is_empty(),
		"an Advanced enchantment wants High; a Simple one Good")


func _test_alchemy_term() -> void:
	section("a Term of Alchemy")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	Run.start_party(HeroKits.fill_party(HeroKits.companions()[1]), 33, "fernhollow", true)
	main.enter_town()
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	check(main._life_open("alchemy"), "Thornwick's Workshops have stills")
	var who := 3
	var sheet: CharacterSheet = main._sheet_of(who)
	if sheet.skill_tier(Alchemy.SKILL) < 1:
		sheet.advances.append(Alchemy.SKILL)
	main._set_sheet(who, sheet)
	var pack: Backpack = Run.party[who].case
	check(main._is_companion(who) and main._life_of(who).id == "work", "a companion with no kit works")
	pack.stow(Alchemy.kit())
	pack.stow(Alchemy.material("Body", "Junk"))
	check(main._life_of(who).id == "alchemy" and main._life_label(who).contains("their own idea"), "with a kit and the makings, they brew on their own")
	check(not main._is_companion(0), "the player's hero waits to be told")
	Run.coins = 1000
	var choice := {"id": "alchemy", "potion": "minor_healing"}
	main._life[who] = choice
	check(main._life_cost(who) == 0, "nothing up front: materials as they're used")
	var made := 0
	for n in 6:
		main._alchemy_term(who, choice)
		made = pack.items().filter(func(i: Dictionary) -> bool: return i.kind == "potion").size() \
			+ Run.wagon.filter(func(i: Dictionary) -> bool: return i.get("kind", "") == "potion").size()
		if made > 0:
			break
	check(made > 0 and made <= (Lifestyles.BREW_MOST + 1) * Alchemy.doses(Run.party[who].data), "potions made, a few at most")
	check(not pack.items().any(func(i: Dictionary) -> bool: return i.kind == "material"), "the material went in first")
	check(Run.coins < 1000, "and coin for the rest")
	main._pick_brew(who)
	await ticks(1)
	check(main._pause_menu.buttons.any(func(b: Array) -> bool: return str(b[0]).contains("only a workshop")), "the workshop's own potions on the list")
	main.resume()
	pack.stow(Alchemy.potion("minor_healing"))
	main._sell_gear("")
	await ticks(1)
	check(main._pause_menu.lines.any(func(l: String) -> bool: return l.contains("right mind")) and not main._pause_menu.buttons.any(func(b: Array) -> bool: return str(b[0]).contains("Potion")),
		"nobody buys potions, and the stall says why")
	for c in main._ui.get_children():
		if c is DiceTray:
			c.free()
	main.free()


func _test_hand_enchanting() -> void:
	section("Crafting: Affinity-made, and enchanting and moving by hand")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	Run.start_party(HeroKits.fill_party(HeroKits.companions()[1]), 33, "fernhollow", true)
	main.enter_town()
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	var who := 3
	var sheet: CharacterSheet = main._sheet_of(who)
	sheet.advances.append(Lifestyles.CRAFT_SKILL)
	main._set_sheet(who, sheet)
	var pack: Backpack = Run.party[who].case
	Run.coins = 2000
	# Affinity-made
	var ember := Alchemy.material("Fire", "High")
	pack.stow(ember)
	var piece: Dictionary = Catalog.for_sale([sheet.job], 1)[0]
	var stuff := Lifestyles.affinity_material(piece.name, pack.items())
	var made := {}
	if not stuff.is_empty():
		var choice := {"id": "crafting", "piece": piece.name, "price": int(piece.entry.price), "material": stuff, "worth": Treasure.base_price("High")}
		main._life[who] = choice
		check(main._life_cost(who) == maxi(int(piece.entry.price) / 2 - Treasure.base_price("High"), 0), "the material counts at its Base Price")
		for n in 40:
			if main._craft(who, choice).contains("finished"):
				break
		for i: Dictionary in pack.items() + Run.wagon:
			if i.get("affinity_made", false):
				made = i
		check(not made.is_empty() and Enchants.room(made) and not pack.holds(ember), "Affinity-made, round the material")
		var cheap := {"id": "crafting", "piece": "Sling", "price": 1, "material": Alchemy.material("Fire", "High"), "worth": Treasure.base_price("High")}
		pack.stow(cheap.material)
		var said: String = main._craft(who, cheap)
		check(said.contains("of %d done" % Treasure.base_price("High")) or said.contains("botches"), "a cheap piece is still the material's worth of work")
		var cleared: CharacterSheet = main._sheet_of(who)
		cleared.crafting = {}
		main._set_sheet(who, cleared)
	else:
		check(Enchants.fitting(piece.name).is_empty(), "(nothing in this catalogue takes an enchantment)")
	# By hand
	var sword := Items.gear("Spatha")
	var metal := Alchemy.material("Metal", "Good")
	pack.stow(sword)
	pack.stow(metal)
	var rows: Array = main._hand_enchants(who)
	var row: Array = []
	for r: Array in rows:
		if r[0] == sword and r[1] == "balanced":
			row = r
	check(not row.is_empty(), "Balanced, in the Spatha, with the Metal")
	var lay := {"id": "crafting", "piece": "Spatha", "enchant": "balanced", "resist": "", "item": sword, "material": metal, "price": int(150 * Lifestyles.ENCHANT_SHARE)}
	main._life[who] = lay
	check(main._life_cost(who) == 0, "no coin: the material is the cost")
	var took := false
	for n in 40:
		if main._craft(who, lay).contains("It takes"):
			took = true
			break
	check(took and Enchants.of(sword) == "balanced" and not pack.holds(metal), "laid by hand")
	# Moved by hand
	var javelin := Items.gear("Javelin")
	pack.stow(javelin)
	var moves: Array = main._hand_moves(who).filter(func(r: Array) -> bool: return r[0] == sword and r[1] == javelin)
	check(moves.size() == 1, "the Balanced can go into the javelin")
	var move := {"id": "crafting", "piece": "Spatha", "move": true, "item": sword, "other": javelin, "from": who, "to": who, "price": int(150 * Lifestyles.MOVE_SHARE)}
	main._life[who] = move
	check(main._life_cost(who) == int(150 * Lifestyles.MOVE_SHARE), "a quarter of its price in materials")
	var line: String = main._craft(who, move)
	if line.contains("won't come"):
		check(Enchants.of(sword) == "balanced" and Enchants.of(javelin).is_empty(), "under 10: the materials are spent, nothing moves")
	elif line.contains("ruined"):
		check(Enchants.of(javelin) == "balanced" and not pack.holds(sword), "10 to 14: it moves, and the old piece breaks")
	else:
		check(Enchants.of(javelin) == "balanced" and pack.holds(sword) and Enchants.of(sword).is_empty(), "15 or more: it moves clean")
	for c in main._ui.get_children():
		if c is DiceTray:
			c.free()
	main.free()


func _test_mounts_road() -> void:
	section("horses on the road")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.take_contract("fernhollow")
	main.begin_with(HeroKits.companions()[0], 21, false)
	await ticks(2)
	var j := Run.journey
	main.resume()
	Run.party[0].data.sheet["mount"] = {"kind": "horse", "name": "Moss"}
	check(CharacterSheet.from_dict(Run.party[0].data.sheet).mount.name == "Moss", "a horse is kept on the sheet")
	check(Mounts.eats("Road") == Mounts.EATS and Mounts.eats("Forest") == 0, "it eats at camp, unless it can graze")
	main._enter_road("camp")
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	var level: JourneyLevel = main._level
	check(level.horses.size() == 1 and Mounts.riding(level.heroes[0]) and level.heroes[0].horse == level.horses[0], "on the road, the hero starts in the saddle")
	check(not Mounts.riding(level.heroes[1]), "a hero without a horse walks")
	# A horse that dies is gone.
	var horse := level.horses[0]
	horse.take_damage(horse.max_hp * 10.0, null)
	horse.state = Fighter.State.DEAD
	level._horses_out()
	check(Run.party[0].data.sheet.mount.is_empty(), "a dead horse is gone for good")
	# The stable
	Run.coins = 1000
	Run.holdings = 0
	main._buy_horse(1, "warhorse")
	await ticks(1)
	check(Run.party[1].data.sheet.mount.is_empty(), "no Warhorse without a Holding")
	Run.add_holdings(1, "test")
	main._buy_horse(1, "warhorse")
	await ticks(1)
	check(Run.party[1].data.sheet.mount.get("kind", "") == "warhorse" and Run.coins == 1000 and Run.holdings == 0, "the stable sells a Warhorse for a Holding")
	# The Outrider
	j.posts["outrider"] = 1
	j.legs = 0
	j.outrider_day = -1
	if j.deck.size() >= 2:
		check(main._outrider() == 1, "the Outrider rides ahead before the day's travel")
		var before := j.deck.size()
		var lines: Array[String] = []
		var entries: Array = []
		main._outrider_news(lines, entries, func() -> void: pass)
		check(lines.size() >= mini(3, before) + 1 and entries.size() == mini(3, before), "on the chart: the next cards' suits and ranks, one to set aside")
		entries[0][1].call()
		await ticks(2)
		check(j.deck.size() == before - 1 and main._outrider() < 0, "set aside, and once a day")
		lines.clear()
		entries.clear()
		main._outrider_news(lines, entries, func() -> void: pass)
		check(entries.is_empty(), "and only one")
	check("Born in the Saddle" in Heritage.IN_PLAY and "Mounted Raider" in Heritage.IN_PLAY, "both traits in play")
	main.resume()
	main.free()
	Run.start("warrior", 5)


# --- Rituals ---

func _test_rituals_sheet() -> void:
	section("rituals on paper")
	var c1 := _cleric()
	check(c1.rituals.size() == 1 and Rituals.DATA[c1.rituals[0]].sources.has("Divine") and int(Rituals.DATA[c1.rituals[0]].level) == 1, "a level 1 Cleric knows one level 1 Divine ritual (%s)" % str(c1.rituals))
	var c5 := _cleric(5)
	check(c5.rituals.size() == 3 and c5.rituals.all(func(id: String) -> bool: return not Rituals.is_nemesis(id)), "level 5: three, none of them a Nemesis ritual (%s)" % str(c5.rituals))
	check("call_back_the_fallen" in Rituals.choosable("Cleric", 5) and not "call_back_the_fallen" in Rituals.choosable("Cleric", 4), "Call Back the Fallen opens with level 3 spells")
	check(_wizard().rituals.is_empty() and _wizard(2).rituals.size() == 1, "a Wizard's come with Ritual Caster, at level 2")
	check(_wizard(5).rituals.size() == Rituals.known_count("Wizard", 5) and Rituals.known_count("Wizard", 5) <= Rituals.choosable("Wizard", 5).size(), "and never more than there are to know")
	check(_paladin(5).rituals.is_empty(), "a Paladin has none of their own")
	var data := HeroKits.fighter_data(c1)
	var known := Rituals.known(data)
	check(known.filter(Rituals.is_nemesis).size() == 5 and c1.rituals[0] in known, "a Cleric knows every Nemesis ritual besides")
	var copy := CharacterSheet.from_dict(c5.to_dict())
	check(copy.rituals == c5.rituals, "kept on the sheet")
	var old := c1.to_dict()
	old.erase("rituals")
	check(CharacterSheet.from_dict(old).rituals.size() == 1, "an older save gets its rituals")
	# Heritage
	var ursus := _of("Moonlit Ursus")
	check(Rituals.known(HeroKits.fighter_data(ursus)) == Rituals.MOONLIT, "a Moonlit Ursus knows the Vigil and the Augury without casting (%s)" % str(Rituals.known(HeroKits.fighter_data(ursus))))
	var elf := _of("Noble Elf")
	Run.start_party([elf] as Array[CharacterSheet], 5)
	check(Rituals.known(Run.party[0].data).filter(func(id: String) -> bool: return not Rituals.is_nemesis(id)).is_empty(), "a Noble Elf hasn't chosen a Source yet")
	var asked := Heritage.camp_choices(0).filter(func(c: Dictionary) -> bool: return c.field == "grove")
	check(asked.size() == 1 and asked[0].options.size() == 2, "the fire asks: Primordial or Divine")
	Heritage.take_camp_choice(0, "grove", "Primordial", [])
	var grove := Rituals.known(Run.party[0].data)
	check("moonlit_vigil" in grove and "call_the_hound_below" in grove and not "grove_sanctuary" in grove and not "tongues_of_ink" in grove, "every level 1 Primordial ritual, the Hound's too (%s)" % str(grove))
	Heritage.take_camp_choice(0, "grove", "Divine", [])
	check(String(Run.party[0].data.sheet.grove) == "Primordial" and Heritage.camp_choices(0).filter(func(c: Dictionary) -> bool: return c.field == "grove").is_empty(), "and it stays chosen")
	check("Grove Rites" in Heritage.IN_PLAY and "Moonlit Rite" in Heritage.IN_PLAY, "both traits in play")
	# The Ritualist
	var pal := _paladin(4)
	check(Rituals.for_sale(pal.to_dict()).is_empty(), "no Ritualist, no books")
	pal.talents.append(Rituals.RITUALIST)
	var books := Rituals.for_sale(pal.to_dict())
	check(not books.is_empty() and books.all(func(id: String) -> bool: return "Divine" in Rituals.DATA[id].sources and int(Rituals.DATA[id].level) <= 1), "a Ritualist Paladin's books: level 1 Divine (%s)" % str(books))
	pal.mastered.append("tongues_of_ink")
	check("tongues_of_ink" in Rituals.known(HeroKits.fighter_data(pal)), "bought and known")
	check(Talents.DATA.has("ritualist") and Talents.DATA.ritualist.get("casts", false), "the Ritualist talent, for casters")
	check(Nemeses.SHAPES.king.ritual == "Raise the Hollow King" and Rituals.of_shape("warden") == "wake_the_stone_warden", "the wiki's names for the Nemesis rituals")
	var scroll := Rituals.scroll("alarm_ward")
	check(Items.shape(scroll) == Items.SQUARE and Items.describe(scroll).contains("salt"), "a scroll is one square")
	check(Rituals.omen_of("wolf_pack") == "woe" and Rituals.fits("tongues_of_ink", "dungeon") and not Rituals.fits("alarm_ward", "dungeon"), "omens, and where each can be done")
	Run.start("warrior", 5)


func _test_rituals_camp() -> void:
	section("rituals at the fire")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.take_contract("fernhollow")
	main.begin_with(HeroKits.companions()[0], 21, false)
	await ticks(2)
	var j := Run.journey
	main.resume()
	main._enter_road("camp")
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	var level: JourneyLevel = main._level
	var back := func() -> void: pass
	Run.coins = 5000
	check(main._ritual_options().any(func(o: Array) -> bool: return o[0] == 0 and not Rituals.is_nemesis(o[1])), "the Cleric has a ritual for the road camp")
	check(not main._ritual_options().any(func(o: Array) -> bool: return Rituals.is_nemesis(o[1])), "Nemesis rituals stay the shrine's")
	# A scroll, read once.
	var scroll := Rituals.scroll("alarm_ward")
	Run.give(scroll, 1)
	check(main._ritual_options().any(func(o: Array) -> bool: return o[0] == 1 and o[2] == scroll), "anyone can read a scroll")
	main._perform(1, "alarm_ward", scroll, back)
	await ticks(1)
	main.resume()
	check(Rituals.scrolls().is_empty() and Run.coins == 4990 and main._rites.has("alarm_ward"), "the scroll crumbles and the components are paid")
	check(main._ritual_blocked(0, "alarm_ward", {}) != "", "once a camp")
	j.die = 1
	j.profile = 10
	main._sleep()
	await ticks(1)
	main.resume()
	check(not main._night.get("broken", true), "the ward cries out: a raid doesn't break the night, with nobody on watch")
	# Wards
	j.profile = 10
	check(not j.camp(false, false, false, true).found, "under the Vigil or the Sanctuary nothing finds the camp")
	# Lunar Augury
	main._rites.clear()
	if not j.deck.is_empty():
		main._perform(0, "lunar_augury", {}, back)
		await ticks(1)
		main.resume()
		check(j.augury == j.deck[0], "the Augury reads the next card")
	# Tongues of Ink
	main._perform(0, "tongues_of_ink", {}, back)
	await ticks(1)
	main.resume()
	var hero := level.heroes[0]
	check(hero.has_effect("tongues") and is_equal_approx(float(Run.party[0].tongues), Rituals.TONGUES_SECONDS), "Tongues of Ink: every tongue for an hour")
	hero.effects["tongues"] = 120.0
	Rituals.carry_out(hero, Run.party[0])
	hero.effects.erase("tongues")
	Rituals.carry_in(hero, Run.party[0])
	check(is_equal_approx(float(hero.effects.get("tongues", 0.0)), 120.0), "and it carries from place to place")
	# Preserve the Fallen
	main._perform(0, "preserve_the_fallen", {}, back)
	await ticks(1)
	main.resume()
	check(Run.party.all(Rituals.preserved), "Preserve the Fallen: the whole party made ready")
	Run.party[2].preserved = Run.day() - 1
	check(not Rituals.preserved(Run.party[2]), "for ten days")
	# Speak with the Departed
	Run.map = DungeonMap.generate(7, 1)
	var told := 0
	for attempt in 8:
		main._rites.clear()
		main._perform(0, "speak_with_the_departed", {}, back)
		await ticks(1)
		main.resume()
		told = Run.map.nodes.filter(func(n: Dictionary) -> bool: return n.get("told", false)).size()
		if told > 0:
			break
	check(told > 0 and Run.map.nodes.filter(func(n: Dictionary) -> bool: return n.get("told", false)).all(func(n: Dictionary) -> bool: return n.status == DungeonMap.Status.UNKNOWN), "the dead tell of rooms you haven't been to (%d)" % told)
	# Call Back the Fallen
	for h in level.heroes:
		h.data.level = 5
	var dead := level.heroes[3]
	dead.take_damage(dead.max_hp * 10.0, null)
	dead.state = Fighter.State.DEAD
	dead.visible = false
	dead.process_mode = Node.PROCESS_MODE_DISABLED
	Run.party[3].alive = false
	check(Array(main._fallen()) == [3], "a body to call back")
	var risen := false
	var paid := true
	for attempt in 12:
		for h in level.heroes:
			h.spent["hit_dice"] = 0
		Run.coins = 1000
		main._calling_back = 3
		main._work[0] = main.CALL_BACK_TASK
		var said: String = main._call_back(0, j)
		var spent := 0
		for h in level.heroes:
			spent += int(h.spent.get("hit_dice", 0))
		paid = paid and Run.coins == 500 and spent == Rituals.CALL_BACK_DICE
		if Run.party[3].alive:
			risen = true
			break
	check(paid, "every try costs 500 coin and 5 Hit Dice from the living")
	check(risen and dead.is_up() and is_equal_approx(dead.hp, Rituals.CALL_BACK_HEALTH) and Run.party[3].exhaustion >= Rituals.CALL_BACK_EXHAUSTION, "and the heart starts: 1 health and 3 Exhaustion")
	check(main._work[0] == main.CAMP_WORK[0] and main._calling_back < 0, "the task is done with")
	# The outfitter's scrolls
	main._scroll_shop("")
	await ticks(1)
	var screen: MenuScreen = main._ui.get_children().filter(func(n: Node) -> bool: return n is MenuScreen)[-1]
	check(screen.heading == "Ritual scrolls" and screen.buttons.size() == Rituals.DATA.size() + 1, "a scroll of every ritual at the outfitter")
	main.resume()
	main.free()
	Run.map = null
	Run.start("warrior", 5)


# --- The Wizard ---

func _wizard(level := 1, colour := "Red") -> CharacterSheet:
	var sheet: CharacterSheet = HeroKits.companions()[3]
	sheet.job = "Wizard"
	sheet.colour = colour
	sheet.tidy()
	sheet.at_level(level)
	return sheet


func _test_wizard_sheet() -> void:
	section("the Wizard on paper")
	var w1 := _wizard()
	check(w1.calling_choice == "Evoker" and w1.colour == "Red", "the Evoker waiting, and Red beside Blue")
	check(w1.chosen_spells(true).size() == 3 and w1.chosen_spells(false).size() == 2, "three cantrips and two spells prepared (%s)" % str(w1.spells))
	check(w1.spells.all(func(id: String) -> bool: return Spells.DIVINE[id].get("source", "") == "Arcane"), "all of them Arcane")
	var d1 := HeroKits.fighter_data(w1)
	check(d1.specials == ["draw_crossbow"] and d1.cantrips == w1.chosen_spells(true), "Ready Crossbow on X, the cantrips on Y (%s)" % str(d1.cantrips))
	check(d1.abilities[0] == "refocus" and d1.abilities.filter(_not_reading).size() == 1 + w1.chosen_spells(false).size(), "Refocus, then the spells (%s)" % str(d1.abilities))
	var old := ["channel", "force_wave", "dispel", "mend", "blink", "fireball", "tongues", "glyph", "hush", "frost_ring", "arcane_recovery"]
	check(not (d1.specials + d1.abilities).any(func(id: String) -> bool: return id in old), "the old powers are gone")
	check(d1.weapon == "light_crossbow" and Weapons.DATA.light_crossbow.has("ranged"), "a light crossbow in hand")
	check(is_equal_approx(d1.features.arcane_recovery, 1.0) and not d1.features.has("sculpt") and not d1.features.has("scholar"), "Arcane Recovery; no Evoker yet")
	# Colours.
	var red := Spells.open_to("Wizard", "Evoker", 3, false, ["Red"])
	var black := Spells.open_to("Wizard", "Evoker", 3, false, ["Black"])
	check("burning_fan" in red and not "grip_of_shadow" in red and "grip_of_shadow" in black and not "burning_fan" in black, "Red opens fire, Black shadow")
	check("ward" in red and "ward" in black and not "bless" in red, "Blue for every Wizard; nothing Divine")
	check(not "fireburst" in Spells.open_to("Wizard", "Evoker", 4, false, ["Red"]) and "fireburst" in Spells.open_to("Wizard", "Evoker", 5, false, ["Red"]), "level 3 spells at level 5")
	var shadow := _wizard(1, "Black")
	check(shadow.spells.all(func(id: String) -> bool: return not String(Spells.DIVINE[id].colour) == "Red"), "a Black Wizard has no Red spells (%s)" % str(shadow.spells))
	var back := CharacterSheet.from_dict(shadow.to_dict())
	check(back.colour == "Black" and back.spells == shadow.spells, "kept on the sheet")
	# Scholar.
	var d2 := HeroKits.fighter_data(_wizard(2))
	check(d2.features.scholar == 1.0 and is_equal_approx(d2.disarm[2], d1.disarm[2] * HeroKits.SCHOLAR) and is_equal_approx(d2.disarm[0], d1.disarm[0]), "Scholar: glyphs in half the time")
	# The Evoker.
	var w3 := _wizard(3)
	var black_first: Array[String] = ["Black", "Red"]
	var red_first: Array[String] = ["Red", "Black"]
	check(w3.spell_colours() == red_first and _wizard(3, "Black").spell_colours() == black_first, "the Evoker gains the other colour")
	var d3 := HeroKits.fighter_data(w3)
	check(d3.features.sculpt == 1.0 and d3.features.potent == 1.0 and not d3.features.has("overcharge"), "Sculpt Spells and Potent Cantrip at 3")
	var d5 := HeroKits.fighter_data(_wizard(5))
	check(d5.features.overcharge == 1.0 and d5.features.source_adept == 1.0 and is_equal_approx(d5.features.arcane_recovery, 2.0), "level 5: Overcharge, Source Adept, two dice back")
	check(d5.abilities.size() <= 8, "never more than eight on the bar")
	# Scholar on the road.
	Run.start_party(HeroKits.fill_party(_wizard(2)), 44, "barrow", true)
	check(Journey.scholar(0) and not Journey.scholar(1), "a Wizard uses magic devices with advantage")


func _test_wizard_duel() -> void:
	section("the Wizard in a duel")
	var arena := _arena()
	var wizard := Fighter.spawn("mage", HeroKits.fighter_data(_wizard(5)), Fighter.Faction.PARTY)
	var friend := Fighter.spawn("warrior", HeroKits.fighter_data(_paladin(1)), Fighter.Faction.PARTY)
	arena.add_child(wizard)
	arena.add_child(friend)
	wizard.global_position = Vector3(0, 0.02, 0)
	friend.global_position = Vector3(8, 0.02, 4)
	wizard.mana_dice = 20
	wizard.rng.seed = 11
	var orc := _dummy(arena, Vector3(0, 0, -2.0))
	orc.rotation.y = PI
	wizard.target = orc
	await ticks(2)
	# Ready Crossbow.
	AbilityRunner.fire(wizard, "draw_crossbow")
	check(wizard.ranged_mode and wizard.can_shoot(), "the crossbow drawn")
	AbilityRunner.fire(wizard, "draw_crossbow")
	check(not wizard.ranged_mode, "and put up")
	# The cantrips share Y: LB + Y loads the next.
	var y := wizard.special_list()
	check(wizard.cantrips.size() == 4 and y.size() == 2 and y[1] == wizard.cantrips[0], "the first cantrip on Y (%s)" % str(y))
	wizard.intent.cantrip = 1
	wizard._read_intent()
	wizard.intent.clear()
	check(wizard.special_list()[1] == wizard.cantrips[1] and wizard.has_move(wizard.cantrips[3]), "LB + Y loads the next")
	wizard.cantrip_at = 0
	# Spark Lance.
	var hp := orc.hp
	check(Spells.cast(wizard, "spark_lance") == "", "Spark Lance")
	await ticks(40)
	check(orc.hp < hp, "the lance strikes (%.0f)" % (hp - orc.hp))
	# Charged Edge: the next blow crackles, and the foe can't parry.
	check(Spells.cast(wizard, "charged_edge") == "" and wizard.has_effect("charged"), "Charged Edge")
	hp = orc.hp
	Spells.on_hit(wizard, orc, Attack.from_weapon(wizard.weapon, Dir.TOP, false))
	check(orc.hp < hp and orc.has_effect("unparrying") and not wizard.has_effect("charged"), "the blow crackles; no parrying")
	orc.guard = Dir.TOP
	orc._enter(Fighter.State.PARRY)
	var light := Attack.from_weapon(friend.weapon, Dir.TOP, false)
	light.dir = Dir.TOP
	friend.global_position = Vector3(0, 0.02, 0.0)
	wizard.global_position = Vector3(1.2, 0.02, 0)
	check(orc.receive_attack(friend, light) == Fighter.Result.HIT, "so a friend's blow lands")
	orc._enter(Fighter.State.FREE)
	orc.effects.erase("unparrying")
	# Ward.
	var bare := wizard._soaked(100.0, orc, "Slash")
	check(Spells.cast(wizard, "ward") == "" and wizard.has_effect("warding") and wizard._soaked(100.0, orc, "Slash") < bare, "Ward: blows do less (%d)" % wizard.ward_roll)
	wizard.effects.erase("warding")
	# Mirror Self.
	check(Spells.cast(wizard, "mirror_self") == "" and wizard.mirrors == Spells.MIRRORS, "Mirror Self: three copies")
	wizard.effects.erase("mirrored")
	await ticks(2)
	check(wizard.mirrors == 0, "gone when the spell ends")
	# Burning Fan: friends in it burn, unless the Evoker sculpts it.
	friend.global_position = Vector3(0.6, 0.02, -1.5)
	wizard.global_position = Vector3(0, 0.02, 0)
	wizard.rotation.y = 0.0
	orc.global_position = Vector3(-0.6, 0.02, -2.0)
	await ticks(2)
	check(Spells.caught(wizard, wizard.global_position, 4.5, true).has(orc) and not Spells.caught(wizard, wizard.global_position, 4.5, true).has(friend), "Sculpt Spells: the fan spares friends")
	wizard.data.features.sculpt = 0.0
	check(Spells.caught(wizard, wizard.global_position, 4.5, true).has(friend), "without it, a friend in front is caught")
	wizard.data.features.sculpt = 1.0
	hp = orc.hp
	check(Spells.cast(wizard, "burning_fan") == "", "Burning Fan")
	await ticks(45)
	check(orc.hp < hp, "the fan burns the foe")
	friend.global_position = Vector3(8, 0.02, 4)
	# Quickening, held.
	check(Spells.cast(wizard, "quickening") == "" and (wizard.has_effect("quickened") or friend.has_effect("quickened")), "Quickening")
	Spells.lose_focus(wizard)
	await ticks(2)
	check(not wizard.has_effect("quickened") and not friend.has_effect("quickened"), "letting go ends it")
	# Void Lash: no healing.
	orc.add_effect("festering", 4.0)
	hp = orc.hp
	orc.heal(50.0)
	check(is_equal_approx(orc.hp, hp), "a festering foe can't heal")
	orc.effects.erase("festering")
	# Arcane Recovery on a node secured.
	wizard.spent["mana_burned"] = 3
	Spells.short_rest(wizard)
	check(Spells.burned(wizard) == 1, "Arcane Recovery: two Burned dice back at level 5")
	Spells.short_rest(wizard)
	check(Spells.burned(wizard) == 1, "once between camps")
	# Overcharge rolls a highest die again, Red spells only.
	check(Spells.DIVINE.fireburst.colour.contains("Red") and not Spells.DIVINE.ward.colour.contains("Red"), "Overcharge knows Red from Blue")
	arena.free()


# --- The Fighter's subclasses ---

func _fighter_path(path: String, level := 3) -> CharacterSheet:
	var sheet := _fighter(level)
	sheet.subclass = path
	sheet.tidy()
	return sheet


func _test_fighter_paths_sheet() -> void:
	section("the Fighter's subclasses on paper")
	check(_fighter(2).subclass == "" and _fighter(3).subclass == "Warmonger", "none before level 3; the Warmonger unless chosen")
	var war3 := _fighter_path("Warmonger")
	var d3 := HeroKits.fighter_data(war3)
	check(war3.feats.size() == Feats.count(3) + Feats.STUDENT, "Student of War: three more Feats (%d)" % war3.feats.size())
	check(d3.features.war_dice == 3.0 and is_equal_approx(d3.features.war_die, 2.5 * HeroKits.HP_SCALE), "three War Dice, a d4 each")
	var d5 := HeroKits.fighter_data(_fighter_path("Warmonger", 5))
	check(d5.features.war_dice == 4.0 and is_equal_approx(d5.features.superiority, 2.0 * d5.features.war_die) and d5.features.turn_tide == 1.0,
		"level 5: four War Dice, Combat Supremacy, Turn the Tide")
	var champ := _fighter_path("Champion", 5)
	var dc := HeroKits.fighter_data(champ)
	check(dc.features.champion == 1.0 and dc.features.survivor > 0.0 and not d3.features.has("champion"), "the Champion: criticals, and Survivor at 5")
	var untrained := ""
	for skill: String in Rulebook.skills():
		if skill.get_slice(" ", 0) in ["STR", "DEX", "CON"] and champ.skill_tier(skill) == 0:
			untrained = skill
			break
	check(untrained != "" and 4 in Journey.bonus_dice(dc, untrained) and not 4 in Journey.bonus_dice(HeroKits.fighter_data(_fighter(5)), untrained),
		"Remarkable Athlete: a d4 on %s" % untrained)
	var guard := HeroKits.fighter_data(_fighter_path("Guardian", 5))
	check(guard.features.interpose == 1.0 and guard.features.hold_line == 1.0 and guard.features.unbroken == 1.0, "the Guardian")
	var exalted := _fighter_path("Exalted", 5)
	check(exalted.trained("ATT (Divinity)") and HeroKits.fighter_data(exalted).features.ascendant == 1.0, "the Exalted: Divinity, and Ascendant at 5")
	var kensei := _fighter_path("Kensei")
	var dk := HeroKits.fighter_data(kensei)
	var plain := HeroKits.fighter_data(_fighter_path("Champion"))
	check(kensei.kensei.size() == 2 and kensei.kensei.all(func(n: String) -> bool: return n in WarPaths.arsenal()), "two Kensei weapons from the Fighter Arsenal (%s)" % str(kensei.kensei))
	check(dk.tags.kensei and dk.armor > plain.armor, "the kit's own weapon among them: +1 Defense")
	var back := CharacterSheet.from_dict(kensei.to_dict())
	check(back.subclass == "Kensei" and back.kensei == kensei.kensei, "kept on the sheet")
	check(_fighter_path("Kensei", 2).subclass == "" and _fighter_path("Kensei", 2).kensei.is_empty(), "nothing before level 3")


func _test_fighter_paths_duel() -> void:
	section("the Fighter's subclasses in a duel")
	get_tree().paused = false  # the screens before leave the game paused
	var arena := _arena()
	var hero := Fighter.spawn("warrior", HeroKits.fighter_data(_fighter_path("Warmonger", 5)), Fighter.Faction.PARTY)
	var friend := Fighter.spawn("cleric", HeroKits.fighter_data(HeroKits.companions()[0]), Fighter.Faction.PARTY)
	arena.add_child(hero)
	arena.add_child(friend)
	hero.global_position = Vector3(0, 0.02, 0)
	friend.global_position = Vector3(1.5, 0.02, 0)
	var orc := _dummy(arena, Vector3(0, 0, -1.8))
	orc.rotation.y = PI
	await ticks(2)
	# War Dice: a feat strike that lands.
	var sure := Attack.from_special(Abilities.DATA.sure_strike.attack, Dir.TOP)
	sure.feat = "sure_strike"
	var hp := orc.hp
	Feats.on_hit(hero, orc, sure)
	check(WarPaths.war_left(hero) == 3 and orc.hp < hp and orc.has_effect("frightened"), "Break Their Will: a War Die, more hurt, and frightened")
	orc.effects.erase("frightened")
	# Fresh Fury.
	hero.spent["action_surge"] = 1
	check(ClassFeatures.has_left(hero, "action_surge") and ClassFeatures.action_surge(hero) == "" and WarPaths.war_left(hero) == 1, "Fresh Fury: two War Dice for another Action Surge")
	check(not ClassFeatures.has_left(hero, "action_surge"), "once a node")
	# Grim Endurance.
	check(is_equal_approx(WarPaths.grim_endurance(hero), hero.feature("war_die")) and WarPaths.war_left(hero) == 0, "Grim Endurance")
	# Turn the Tide.
	var weak := _dummy(arena, Vector3(-3, 0, -1.8))
	weak.take_damage(weak.max_hp * 5.0, hero)
	check(WarPaths.war_left(hero) == 1 and friend.has_effect("tide"), "Turn the Tide: a War Die back, and a friend ready to hit harder")
	WarPaths.secured(hero)
	check(WarPaths.war_left(hero) == 4 and not hero.spent.has("fresh_fury"), "a node secured: War Dice back")
	hero.retire()
	# The Champion's criticals.
	var champ := Fighter.spawn("warrior", HeroKits.fighter_data(_fighter_path("Champion", 5)), Fighter.Faction.PARTY)
	arena.add_child(champ)
	champ.global_position = Vector3(0, 0.02, 0)
	champ.rng.seed = 3
	await ticks(1)
	var crits := 0
	for k in 300:
		if WarPaths.blow_mult(champ, orc) > 1.5:
			crits += 1
	check(crits > 10 and crits < 60, "about 1 in 10 blows is a critical (%d of 300)" % crits)
	champ.hp = champ.max_hp * 0.4
	hp = champ.hp
	await ticks(10)
	check(champ.hp > hp, "Survivor: knits at half health")
	champ.retire()
	# The Guardian.
	var guard := Fighter.spawn("warrior", HeroKits.fighter_data(_fighter_path("Guardian", 5)), Fighter.Faction.PARTY)
	arena.add_child(guard)
	guard.global_position = Vector3(0, 0.02, 0)
	await ticks(2)
	check(guard.gear_tags.shield, "the Guardian has a shield")
	var bare := friend._soaked(100.0, orc, "Slash")
	friend.global_position = Vector3(5, 0.02, 0)
	var alone := friend._soaked(100.0, orc, "Slash")
	friend.global_position = Vector3(1.5, 0.02, 0)
	check(bare < alone, "Shield Wall: a friend beside the Guardian is harder to hurt")
	check(WarPaths.steadfast(friend), "Unbroken: and can't be pushed")
	guard.add_effect("shield_up", 5.0)
	hp = friend.hp
	var blow := Attack.from_weapon(orc.weapon, Dir.TOP, true)
	check(friend.receive_attack(orc, blow) == Fighter.Result.BLOCKED and friend.hp == hp, "Interpose: the blow at a friend strikes the Guardian")
	check(guard.spent.has("unbroken"), "and once a node, it does half")
	guard.effects.erase("shield_up")
	orc.velocity = Vector3(0, 0, -3.0)
	WarPaths.landed(guard, orc)
	check(orc.has_effect("rooted"), "Hold the Line: a foe moving away is rooted")
	orc.effects.erase("rooted")
	orc.velocity = Vector3.ZERO
	guard.retire()
	# The Exalted.
	var holy := Fighter.spawn("warrior", HeroKits.fighter_data(_fighter_path("Exalted", 5)), Fighter.Faction.PARTY)
	arena.add_child(holy)
	holy.global_position = Vector3(0, 0.02, 0)
	await ticks(1)
	check(is_equal_approx(WarPaths.extra_damage(holy, orc), holy.feature("superiority")) and WarPaths.extra_damage(holy, orc) == 0.0, "Exalted Strike, once every few seconds")
	check(Spells.hearthguarded(friend), "Herald's Presence: friends near fill with dread slower")
	ClassFeatures.action_surge(holy)
	check(holy.has_effect("ascendant") and WarPaths.extra_damage(holy, orc) > 0.0, "Ascendant: every hit is exalted")
	friend.hp = friend.max_hp * 0.5
	hp = friend.hp
	await ticks(10)
	check(friend.hp > hp, "and friends near heal")
	holy.retire()
	# The Kensei.
	var blade := Fighter.spawn("warrior", HeroKits.fighter_data(_fighter_path("Kensei", 5)), Fighter.Faction.PARTY)
	arena.add_child(blade)
	blade.global_position = Vector3(0, 0.02, 0)
	await ticks(1)
	check(blade.gear_tags.kensei and WarPaths.extra_damage(blade, orc) > 0.0, "a Kensei weapon in hand: the Superiority Die on a hit")
	blade.add_effect("agile_parry", 4.0)
	check(is_equal_approx(WarPaths.defense(blade), Feats.AGILE_DEFENSE), "Agile Parry: +2 Defense")
	hp = orc.hp
	WarPaths.through_guard(blade, orc, Attack.from_weapon(blade.weapon, Dir.TOP, false), 1.0)
	check(orc.hp < hp, "One with the Blade: a blocked blow still lands for half")
	arena.free()



# --- Talents ---

## A hero at level 4 who hasn't made the Improvement yet: no Talents.
func _unimproved(sheet: CharacterSheet) -> CharacterSheet:
	while sheet.level < 4:
		sheet.gain_level(5)
	return sheet


func _test_talents_sheet() -> void:
	section("Talents on paper")
	check(Talents.lists_for("Fighter") == (["General", "Technical", "Martial"] as Array[String]) and "Magic" in Talents.lists_for("Wizard")
		and not "Martial" in Talents.lists_for("Wizard") and Talents.lists_for("Paladin").size() == 4, "Martial, Magic, or both for Paladins and Rangers")
	var paladin := _unimproved(_paladin(3))
	check(paladin.talents.is_empty() and paladin.improved.is_empty(), "training to level 4 leaves the choice to the player")
	var open := Talents.open_for(paladin)
	check("slasher" in open and "arcanist" in open and "toughness" in open, "a Paladin sees Martial and Magic Talents")
	check(not Talents.refusal(_paladin(3), "slasher").is_empty() and Talents.refusal(_paladin(3), "toughness").is_empty(), "some take level 4")
	var wizard := _unimproved(_wizard(3))
	check(not "slasher" in Talents.open_for(wizard) and "war_caster" in Talents.open_for(wizard), "a Wizard sees no Martial ones")
	# Raises.
	var dex := paladin.score("DEX")
	paladin.take_talent("slasher", "", "DEX")
	check(paladin.score("DEX") == mini(dex + 1, 20) and paladin.talents == (["slasher:DEX"] as Array[String]) and not "slasher" in Talents.open_for(paladin), "Slasher: +1 DEX, once")
	var strength := paladin.score("STR")
	var con := paladin.score("CON")
	paladin.take_talent("attribute_increase", "STR+2,CON+1")
	check(paladin.score("STR") == mini(strength + 2, 20) and paladin.score("CON") == mini(con + 1, 20) and "attribute_increase" in Talents.open_for(paladin),
		"Attribute Score Increase: +2 and +1, and again if wanted")
	# Toughness, Arcanist, Mana Specialization.
	var hp := wizard.max_hp()
	var mana := wizard.mana_pool()[0]
	wizard.take_talent("toughness")
	wizard.take_talent("arcanist")
	wizard.take_talent("mana_specialization", "Green")
	check(wizard.max_hp() == hp + 12 and 12 in wizard.hit_dice(), "Toughness: 3 HP a level and a d12 Hit Die")
	check(wizard.mana_pool()[0] == mana + 1, "Arcanist: a mana die more")
	check("Green" in wizard.spell_colours() and not "Green" in Talents.choices(wizard, "mana_specialization"), "Mana Specialization: a colour more, once each")
	# Gear: Quartermaster, a gear step.
	var fighter_weapon := ""
	var fighter_gear: Dictionary = Rulebook.classes().Fighter.gear
	for name: String in fighter_gear:
		if Catalog.is_weapon(fighter_gear[name]) and Catalog.tier(fighter_gear[name]) == 1 and not wizard.can_use(name):
			fighter_weapon = name
			break
	wizard.take_talent("quartermaster", "Fighter")
	check(not fighter_weapon.is_empty() and wizard.can_use(fighter_weapon) and fighter_weapon in Talents.weapons(wizard), "Quartermaster: another class's Simple weapons (%s)" % fighter_weapon)
	var armory := paladin.gear_tier("armory")
	paladin.gear_steps.append("armory")
	check(paladin.gear_tier("armory") == mini(armory + 1, 3), "a gear step")
	# In the numbers.
	var plain := HeroKits.fighter_data(_unimproved(_paladin(3)))
	var steady := _unimproved(_paladin(3))
	var main := String(HeroKits.kit_hands(steady).main)
	steady.take_talent("combat_casting")
	steady.take_talent("weapon_discipline", main)
	steady.take_talent("skulker", "", "DEX")
	steady.take_talent("dungeon_dweller")
	var data := HeroKits.fighter_data(steady)
	check(data.steady and data.style_damage > plain.style_damage and data.noise < plain.noise, "Combat Casting, Weapon Discipline (%s), Skulker" % main)
	check(data.spot_traps > plain.spot_traps and data.disarm[0] < plain.disarm[0] and data.talents.size() == 4, "Dungeon Dweller")
	# Companions choose for themselves.
	var cleric := _cleric(4)
	check(cleric.talents.has("combat_casting") and cleric.has_talent("toughness") and cleric.improved.size() == 2, "a companion takes its usual two (%s)" % str(cleric.talents))
	var fighter := _fighter(4)
	check(fighter.talents.has("weapon_discipline:%s" % String(HeroKits.kit_hands(fighter).main)), "a Fighter, Weapon Discipline with their own weapon")
	var back := CharacterSheet.from_dict(wizard.to_dict())
	check(back.talents == wizard.talents and back.improved.is_empty(), "kept on the sheet")
	var old := wizard.to_dict()
	old.erase("improved")
	old.erase("talents")
	var before := CharacterSheet.from_dict(old)
	before.tidy_talents()
	check(before.talents.is_empty() and before.improved == (["earlier"] as Array[String]), "a hero who improved before Talents keeps what they chose")


func _test_talents_duel() -> void:
	section("Talents in a duel")
	get_tree().paused = false
	var arena := _arena()
	var data := HeroKits.fighter_data(_paladin(1))
	data.talents = ["slasher:STR", "bludgeoner:STR", "impaler:DEX", "furious_charge", "weapon_discipline:Longsword", "durable", "field_medic",
		"quick", "defensive_duelist:DEX", "armor_expert", "shield_mastery", "war_caster", "elemental_adept:Heat", "mana_specialization:Red", "dungeon_dweller"]
	data.inspiration = 6
	var hero := Fighter.spawn("warrior", data, Fighter.Faction.PARTY)
	arena.add_child(hero)
	hero.global_position = Vector3(0, 0.02, 0)
	var friend := Fighter.spawn("warrior", HeroKits.fighter_data(_paladin(1)), Fighter.Faction.PARTY)
	arena.add_child(friend)
	friend.global_position = Vector3(1.5, 0.02, 0)
	var orc := _dummy(arena, Vector3(0, 0, -1.8))
	await ticks(2)
	var swing := Attack.new()
	swing.type = "Slash"
	Talents.landed(hero, orc, swing)
	check(orc.has_effect("slashed"), "Slasher: a Slash hit slows")
	orc.velocity = Vector3.ZERO
	swing.type = "Crush"
	Talents.landed(hero, orc, swing)
	check(orc.velocity.length() > 1.0, "Bludgeoner: a Crush hit knocks back")
	swing.type = "Pierce"
	check(is_equal_approx(Talents.extra(hero, orc, swing, 10.0), 10.0 * Talents.IMPALED), "Impaler: a Pierce hit goes deeper")
	swing.type = "Slash"
	hero.gear_tags.light = false
	hero.add_effect("charging", 1.0)
	check(Talents.extra(hero, orc, swing, 10.0) > 10.0 and not hero.has_effect("charging"), "Furious Charge: once, out of a sprint")
	check(is_equal_approx(Talents.extra(hero, orc, swing, 10.0), 10.0), "and not without one")
	hero.gear_tags.main = "Longsword"
	hero.temp_hp = 0.0
	Talents.on_kill(hero, orc)
	check(hero.temp_hp > 0.0, "Weapon Discipline: temporary HP from a kill")
	check(Talents.bleed(hero) < 1.0 and Talents.bleed(friend) == 1.0, "Durable: a slower bleed")
	friend.tended = 0.0
	friend.tend(0.1, hero)
	var quick_tend := friend.tended
	friend.tended = 0.0
	friend.tend(0.1, friend)
	check(is_equal_approx(quick_tend, friend.tended * Talents.MEDIC), "Field Medic: twice as fast to stabilize")
	friend.tended = 0.0
	hero.gear_tags.armour = "Light"
	check(Talents.speed(hero) > 1.0 and Talents.knockback(hero) == 1.0, "Quick, out of heavy armour")
	hero.gear_tags.armour = "Heavy"
	check(Talents.speed(hero) == 1.0 and Talents.knockback(hero) == 0.5, "Armor Expert, in it")
	hero.gear_tags.finesse = true
	check(Talents.parry_window(hero) > 1.0 and Talents.parry_window(friend) == 1.0, "Defensive Duelist: a later parry with a Finesse weapon")
	hero.add_effect("shield_up", 5.0)
	orc.velocity = Vector3.ZERO
	Talents.shield_shove(hero, orc)
	check(Talents.behind_shield(hero) == 0.5 and orc.velocity.length() > 1.0, "Shield Mastery: half from bursts, and a shove")
	check(Talents.keeps_focus(hero) and not Talents.keeps_focus(friend), "War Caster: a broken guard keeps Concentration")
	check(Talents.pierces(hero, "Heat") and not Talents.pierces(hero, "Cold") and not Talents.pierces(null, "Heat"), "Elemental Adept: through Heat resistance")
	check(Talents.mana_bonus(hero, "Red or Black") == 1 and Talents.mana_bonus(hero, "Blue") == 0, "Mana Specialization: Red spells roll higher")
	check(Talents.trap_hurt(hero, 20.0) == 10.0 and Talents.trap_hurt(friend, 20.0) == 20.0, "Dungeon Dweller: half from traps")
	friend.temp_hp = 0.0
	Talents.camped([hero, friend])
	check(friend.temp_hp == 6.0 * HeroKits.HP_SCALE, "Inspiring Leader: temporary HP for the party at camp")
	hero.retire()
	friend.retire()
	orc.retire()


func _test_more_talents_sheet() -> void:
	section("the second batch of Talents, on paper")
	for id: String in ["resilience", "spell_duelist", "spell_sniper", "spiritual_fortitude", "physical_fortitude", "critical_training",
			"heavy_weapon_mastery", "opportunist", "sentry", "vanguard_tactics", "dual_wielder", "hand_to_hand", "mage_slayer", "drill_routine",
			"actor", "personality_mimic", "scrutinous", "horizon_walker", "aware", "covert", "comrade", "chef"]:
		check(Talents.DATA.has(id), "%s is a Talent" % id)
	for id: String in ["keen_mind", "mental_fortitude", "psycanist", "telekinetic", "telepathic", "mind_tendrils", "ventriloquist", "bountiful_luck", "hybrid_class"]:
		check(not Talents.DATA.has(id), "%s waits" % id)
	var paladin := _unimproved(_paladin(3))
	var open := Talents.open_for(paladin)
	check("physical_fortitude" in open and "spiritual_fortitude" in open and "comrade" in open and not Talents.refusal(_paladin(3), "sentry").is_empty(), "a Paladin sees both lists' new ones; some take level 4")
	var wizard := _unimproved(_wizard(3))
	check("spell_duelist" in Talents.open_for(wizard) and not "critical_training" in Talents.open_for(wizard), "a Wizard sees Magic, not Martial")
	var four := _paladin(4)
	four.bonus["WIS"] = 0
	four.bonus["ATT"] = 0
	var why := Talents.unmet(four, "scrutinous")
	check(why.is_empty() == (four.score("INT") >= 13 or four.score("PER") >= 13), "Scrutinous: INT or PER 13, either will do (%s)" % why)
	var per := four.skill_tier("PER (Awareness)")
	four.take_talent("scrutinous")
	check(four.skill_tier("PER (Awareness)") == per + 1 and four.skill_tier("STR (Athletics)") == _paladin(4).skill_tier("STR (Athletics)"), "and every PER skill goes up a tier")
	var slots := four.inventory_slots()
	four.take_talent("drill_routine")
	check(four.inventory_slots() == slots + Talents.DRILL_STR and HeroKits.fighter_data(four).case_cols >= Backpack.cols_for(slots), "Drill Routine: a pack for STR 5 higher")
	var esse := four.score("ESS")
	four.take_talent("resilience", "", "ESS")
	check(four.score("ESS") == mini(esse + 1, 20) and "resilience:ESS" in four.talents, "Resilience: +1 to any attribute")
	var cook := _paladin(4)
	cook.take_talent("chef", "", "CON")
	var data := HeroKits.fighter_data(cook)
	check(data.treats == Talents.TREATS and data.treat_hp >= Rulebook.TRAINED and "eat_treat" in HeroKits.buttons(cook, null).get("abilities", []) + HeroKits.buttons(cook, null).get("book", []),
		"Chef: two treats a camp, and a button to eat one")
	check(Talents.tongues(cook) >= 1 and (Talents.unmet(cook, "personality_mimic").is_empty() == (Talents.tongues(cook) >= 3)), "Personality Mimic takes three languages")


# --- Heritage traits ---

func _of(heritage: String, level := 1) -> CharacterSheet:
	var sheet := _paladin(level)
	sheet.heritage = heritage
	sheet.tidy()
	return sheet


## ESS (Manipulation): the Trick button.
func _test_tricks() -> void:
	section("Manipulation: tricks")
	get_tree().paused = false
	var arena := _arena()
	var hero := _hero_of(arena, "Paxiu")
	var torch := Torch.new()
	arena.add_child(torch)
	torch.global_position = Vector3(0, 1.4, -4)
	await ticks(2)
	check("trick" in HeroKits.gear_moves(CharacterSheet.from_dict(hero.data.sheet)), "everyone has a Trick")
	hero.intent.aim = torch.global_position
	check(torch.lit and Tricks.trick(hero) == "" and not torch.lit, "anyone can snuff a torch they're looking at")
	check(Tricks.trick(hero) == "Lighting it from here takes a hand Trained in Manipulation", "lighting one takes training")
	var sheet := CharacterSheet.from_dict(hero.data.sheet)
	sheet.advances.append(Tricks.SKILL)
	hero.data.sheet = sheet.to_dict()
	for k in 40:
		Tricks.rest(hero)
		Tricks.trick(hero)
		if torch.lit:
			break
	check(torch.lit, "Trained, a DC 15 trick lights it")
	torch.lit = false
	hero.spent[Tricks.LOCK + str(torch.get_instance_id())] = 1
	check(Tricks.trick(hero) == "That trick won't take on it again until a short rest" and not torch.lit, "a failed trick is locked on that thing")
	Spells.short_rest(hero)
	check(not hero.spent.has(Tricks.LOCK + str(torch.get_instance_id())), "until a short rest")
	var heard: Array[Vector3] = []
	var listen := func(at: Vector3, _r: float, source: Node3D) -> void:
		if source == null:
			heard.append(at)
	Events.noise.connect(listen)
	hero.intent.aim = Vector3(4, 0.5, -4)
	for k in 30:
		Tricks.rest(hero)
		Tricks.trick(hero)
		if not heard.is_empty():
			break
	Events.noise.disconnect(listen)
	check(not heard.is_empty() and heard[0].distance_to(hero.global_position) > 3.0, "a clatter over there draws foes to it, not you")
	arena.queue_free()


## ESS (Refresh)'s Steady Ally: a hand on a friend who casts.
func _test_steady_ally() -> void:
	section("Refresh: Steady Ally")
	get_tree().paused = false
	var arena := _arena()
	var steadier := _hero_of(arena, "Paxiu")
	var caster := _hero_of(arena, "Paxiu", Vector3(1.2, 0, 0))
	await ticks(2)
	check(Spells.steady_ally(steadier) == "You aren't Trained in Refresh", "untrained, there's no Steady Ally")
	var sheet := CharacterSheet.from_dict(steadier.data.sheet)
	sheet.advances.append(Spells.REFRESH)
	check("steady_ally" in HeroKits.gear_moves(sheet) and not "steady_ally" in HeroKits.gear_moves(CharacterSheet.from_dict(caster.data.sheet)),
		"Trained in Refresh, it's a move")
	steadier.data.sheet = sheet.to_dict()
	check(Spells.steady_ally(steadier) == "Nobody beside you has mana to steady", "nobody spent: nothing to do")
	var landed := false
	for k in 30:  # a DC 15 roll: it lands sooner or later
		caster.mana_tapped = 5
		caster.spent.erase("steadied")
		Spells.steady_ally(steadier)
		if caster.mana_tapped < 5:
			landed = 5 - caster.mana_tapped == Spells.refresh_dice(steadier)
			break
	check(landed, "on a pass, the friend gets the Refresh dice back")
	caster.mana_tapped = 5
	Spells.steady_ally(steadier)
	check(caster.mana_tapped == 5 and Spells.steady_ally(steadier) == "Nobody beside you has mana to steady", "not the same friend twice in a moment")
	check(steadier.cooldown_left("refocus") > 0.0, "Refocus waits a moment after")
	caster.add_effect("poison", 12.0)
	caster.add_effect("resist_fire", 30.0)
	caster.add_effect("shield_up", 5.0)
	caster.coats["main"] = "flaming"
	var chips: Array = Hud.on_you(caster).map(func(c: Array) -> String: return String(c[0]))
	check("Poisoned 12s" in chips and "Resist Fire 30s" in chips and "Blade: Flaming" in chips and not chips.any(func(c: String) -> bool: return c.contains("Shield")),
		"the HUD names what's on you, with time left, and leaves out the inner workings (%s)" % [chips])
	arena.queue_free()


func _hero_of(arena: Node3D, heritage: String, at := Vector3.ZERO, level := 1) -> Fighter:
	var hero := Fighter.spawn("warrior", HeroKits.fighter_data(_of(heritage, level)), Fighter.Faction.PARTY)
	arena.add_child(hero)
	hero.global_position = at + Vector3(0, 0.02, 0)
	return hero


func _test_shield_shown() -> void:
	section("a hero's figure shows a shield only with one in hand")
	get_tree().paused = false
	var arena := _arena()
	var hero := _hero_of(arena, "Paxiu")
	await ticks(2)
	hero.gear_tags["shield"] = false
	check(not hero.rig._shows_shield(hero), "no shield in the off hand: none on the figure")
	hero.gear_tags["shield"] = true
	check(hero.rig._shows_shield(hero) == hero.rig._shield, "one in hand: shown, if the figure carries one")
	arena.queue_free()


func _test_heritage_sheet() -> void:
	section("heritage traits: the sheet and its choices")
	var goblin := _of("Wasteland Goblin")
	check(goblin.mutation in Heritage.MUTATIONS and goblin.forms.is_empty() and goblin.breath.is_empty() and goblin.ambition.is_empty(), "a Wasteland Goblin starts with a mutation, and nothing else to choose")
	var shifter := _of("Shifter")
	check(shifter.forms == ["sturdy"] and shifter.mutation.is_empty(), "a Shifter starts in one form")
	shifter.forms.assign(["avian", "equine"])
	shifter.tidy()
	check(shifter.forms == ["avian"], "only one before level 5")
	var five := _of("Shifter", 5)
	five.forms.assign(["avian", "equine"])
	five.tidy()
	check(five.forms == ["avian", "equine"] and Heritage.forms_allowed(5) == 2, "two from level 5")
	check(five.inventory_slots() - CharacterSheet.CARRY * five.skill_tier("STR (Athletics)") == five.score("STR") * 2, "and the Equine form's pack is twice the size")
	var dragon := _of("Dragonborn")
	check(dragon.breath == "Heat" and HeroKits.fighter_data(dragon).breath == "Heat", "a Dragonborn breathes Heat until they choose")
	check(HeroKits.fighter_data(_of("Kappa")).breath == "Cold" and _of("Kappa").breath.is_empty(), "a Kappa's River Breath is Cold, no choice")
	var human := _of("Tiriande Human")
	check(not human.ambition.is_empty() and human.ambition in human.talents, "a Tiriande Human gets an Ambitious Talent (%s)" % human.ambition)
	var options := human.ambition_options()
	check(not options.is_empty() and not options.any(func(e: String) -> bool: return Talents.id_of(e) == "attribute_increase"), "chosen from what they could take, Attribute Score Increase aside")
	var other: String = options.filter(func(e: String) -> bool: return e != human.ambition and not Talents.DATA[Talents.id_of(e)].has("raise"))[0]
	var count := human.talents.size()
	human.take_ambition(other)
	check(human.ambition == other and human.talents.size() == count, "choosing another replaces it")
	var back := CharacterSheet.from_dict(human.to_dict())
	check(back.ambition == human.ambition and back.talents == human.talents, "and it's saved")
	back.swap_talent(back.talents.find(back.ambition), "durable" if back.ambition != "durable" else "toughness")
	check(back.ambition == back.talents[-1] and back.talents.size() == count, "swapped at a rest, it's still the Ambitious one")
	human.heritage = "Wasteland Goblin"
	human.tidy()
	check(human.ambition.is_empty() and human.talents.size() == count - 1, "and it goes with the heritage")
	var round := CharacterSheet.from_dict(_of("Wasteland Goblin").to_dict())
	check(round.mutation == _of("Wasteland Goblin").mutation, "a mutation is saved too")
	five.forms.assign(["sturdy"])
	var five_back := CharacterSheet.from_dict(five.to_dict())
	check(five_back.forms == ["sturdy"], "a level 5 Shifter with one form keeps one: the second is chosen at the fire")
	# The numbers on the sheet.
	var thick := _of("Wasteland Goblin")
	thick.mutation = "thickened_skin"
	check(thick.hit_dice().size() == _of("Wasteland Goblin").hit_dice().size() + 1, "Thickened Skin: an extra Hit Die")
	check(_of("Stark").defense([]).flat == _of("Tiriande Human").defense([]).flat + 1, "Thick Hide: +1 Armor Rating unarmoured")
	check(_of("Stark").defense().flat == _of("Tiriande Human").defense().flat, "but not in Medium or Heavy armour")
	var geode := _wizard(1)
	geode.heritage = "Geode"
	geode.tidy()
	check(geode.mana_pool()[0] == maxi(geode.value("ESS") + geode.class_mana_dice() + 1, 1), "Living Mana: an extra mana die")
	# Buttons.
	check("draconic_breath" in HeroKits.gear_moves(dragon), "Draconic Breath is a button")
	check("claws" in HeroKits.gear_moves(_of("Filux")) and "horn" in HeroKits.gear_moves(_of("Stark")), "and so are a Nijidi's claws and a Vifaru's horn")
	check("natural_weapons" in HeroKits.gear_moves(shifter) and not "shift_form" in HeroKits.gear_moves(shifter) and not "shift_form" in HeroKits.gear_moves(five_back), "a Shifter's Natural Weapons; Shift only with two forms")
	five.forms.assign(["sturdy", "agile"])
	check("shift_form" in HeroKits.gear_moves(five), "two forms, and Shift")
	for pair: Array in [["alien_mind", "psychic_lance"], ["retractable_claws", "mutant_claws"], ["radiation_eater", "acid_spit"]]:
		goblin.mutation = pair[0]
		check(pair[1] in HeroKits.gear_moves(goblin), "%s: %s" % pair)
	var laid := HeroKits.buttons(dragon, null)
	check("draconic_breath" in laid.abilities or "draconic_breath" in laid.specials or "draconic_breath" in laid.get("book", []), "it finds a button on the bar")
	# Words.
	check(Heritage.tag("Darkvision") == "in play" and Heritage.tag("Trance") == "words only" and Heritage.tag("Dead Drops") == "in play", "the creator tags each trait")
	for heritage: String in Rulebook.heritages():
		for t: Array in Rulebook.heritages()[heritage].traits:
			if String(t[0]) in Heritage.IN_PLAY and String(t[0]) in Heritage.WORDS:
				check(false, "%s is both in play and words" % t[0])
	# The creator asks.
	var screen := CreatorScreen.new()
	screen.sheet = _of("Wasteland Goblin")
	var c := screen.choice("Mutation")
	check(not c.is_empty() and c.options.size() == 6, "the creator asks a Wasteland Goblin for a mutation")
	c.set.call("long_limbs")
	check(screen.sheet.mutation == "long_limbs", "and takes it")
	screen.sheet = _of("Shifter")
	check(not screen.choice("Form").is_empty() and screen.choice("Mutation").is_empty(), "a Shifter for a form")
	screen.sheet = _of("Dragonborn")
	check(screen.choice("Breath").options.size() == 4, "a Dragonborn for a breath")
	screen.sheet = _of("Tiriande Human")
	var ask := screen.choice("Ambitious Talent")
	check(not ask.is_empty() and screen.sheet.ambition in ask.options, "a Tiriande Human for a Talent")
	screen.free()


func _test_heritage_duel() -> void:
	section("heritage traits in a fight")
	get_tree().paused = false
	var arena := _arena()
	var raask := _hero_of(arena, "Akvi Raask")
	var human := _hero_of(arena, "Tiriande Human", Vector3(3, 0, 0))
	await ticks(2)
	check(raask._taken_from("Pierce", null) == 0.5 and human._taken_from("Pierce", null) == 1.0, "Scales: Pierce halved")
	var axial := _hero_of(arena, "Axial", Vector3(6, 0, 0))
	await ticks(1)
	axial.add_effect("poison", 4.0)
	check(is_equal_approx(axial.effects.poison, 3.0) and axial._taken_from("Toxic", null) == 0.5, "Built: poison a quarter shorter, Toxic halved")
	var fey := _hero_of(arena, "Averi", Vector3(9, 0, 0))
	await ticks(1)
	fey.add_effect("sleep", 10.0)
	check(not fey.has_effect("sleep"), "Fey Ancestry: magic can't put them to sleep")
	var bear := _hero_of(arena, "Grizzled Ursus", Vector3(3, 0, 3))
	await ticks(1)
	human.add_effect("frightened", 4.0)
	check(is_equal_approx(human.effects.frightened, 3.0), "Noble Presence: a friend nearby is frightened a quarter less")
	human.effects.erase("frightened")
	bear.global_position = Vector3(30, 0.02, 30)
	human.luck_box["luck"] = 0  # the first fright's Luck would halve this one
	human.add_effect("frightened", 4.0)
	check(is_equal_approx(human.effects.frightened, 4.0), "but not from across the hall")
	human.effects.erase("frightened")
	# The dark.
	var dwarf := _hero_of(arena, "Cragmaw", Vector3(-3, 0, 0))
	await ticks(1)
	var light_was := Run.light
	Run.light = Run.Light.DARK
	dwarf.dread_meter = 0.0
	human.dread_meter = 0.0
	dwarf.feel_the_dark(1.0, 0.2, 0.0)
	human.feel_the_dark(1.0, 0.2, 0.0)
	Run.light = light_was
	check(human.dread_meter > 0.0 and is_equal_approx(dwarf.dread_meter, human.dread_meter * Heritage.DARK_FILL), "Darkvision: the dark fills the meter half as fast (%.3f, %.3f)" % [dwarf.dread_meter, human.dread_meter])
	check(Heritage.trap_light(dwarf, Run.Light.DARK) == Run.Light.LANTERN and Heritage.trap_light(human, Run.Light.DARK) == Run.Light.DARK, "and sees traps in the dark as by a lantern")
	var elf := _hero_of(arena, "Amber Elf", Vector3(-6, 0, 0))
	await ticks(1)
	check(is_equal_approx(Heritage.light_for_dread(elf, 0.3), 0.6) and Heritage.trap_light(elf, Run.Light.LANTERN) == Run.Light.TORCH, "Heightened Senses: dim light is as good as bright")
	var wolf := _hero_of(arena, "Lupos", Vector3(-9, 0, 0))
	check(Heritage.senses(wolf) == Heritage.SENSE_REACH and Heritage.senses(human) == 0.0, "Keen Nose: a lurker felt within 15 ft")
	check(Heritage.unsurprised(_hero_of(arena, "Huptus", Vector3(-12, 0, 0))), "Twitching Nose: can't be surprised")
	check(Heritage.fall_share(_hero_of(arena, "Scarab", Vector3(-15, 0, 0))) == 0.0 and Heritage.fall_share(human) == 1.0, "Glassy Wings: no fall damage")
	check(Heritage.blight(_hero_of(arena, "Blackjack", Vector3(-18, 0, 0))) == Heritage.SHORTER, "Mud-Born: the Bloom's blight takes a quarter less")
	# Blows.
	var orc := _dummy(arena, Vector3(-9, 0, -1.8))
	var swing := Attack.from_weapon(wolf.weapon, Dir.TOP, false)
	check(Heritage.extra(wolf, orc, swing, 10.0) == 10.0, "Pack Tactics: nothing with no friend beside the foe")
	human.global_position = Vector3(-8, 0.02, -2.5)
	await ticks(1)
	check(is_equal_approx(Heritage.extra(wolf, orc, swing, 10.0), 10.0 * Heritage.PACK_TACTICS) and int(wolf.spent.pack_tactics) == 1, "with one, a round of harder blows")
	check(is_equal_approx(Heritage.extra(wolf, orc, swing, 10.0), 10.0 * Heritage.PACK_TACTICS) and int(wolf.spent.pack_tactics) == 1, "the round is one use")
	wolf.effects.erase("pack_tactics")
	check(Heritage.extra(wolf, orc, swing, 10.0) == 10.0, "and a level 1 hero has one between camps")
	var bull := _hero_of(arena, "Stark", Vector3(-9, 0, 3))
	await ticks(1)
	var horn := Attack.from_special(Abilities.DATA.horn.attack, Dir.LOW)
	horn.feat = "horn"
	check(Heritage.extra(bull, orc, horn, 10.0) == 10.0, "a horn without a run-up")
	bull.sprinting = true
	Heritage.tick(bull, 0.1)
	bull.sprinting = false
	check(Heritage.extra(bull, orc, horn, 10.0) == 20.0, "Horn Charge: twice, straight after a sprint")
	var heavy := Attack.from_weapon(bear.weapon, Dir.TOP, true)
	check(is_equal_approx(Heritage.extra(bear, orc, heavy, 10.0), 10.0 * Heritage.PACK_TACTICS) and is_equal_approx(Heritage.extra(bear, orc, heavy, 10.0), 10.0 * Heritage.PACK_TACTICS), "Passionate Strength: heavy blows, for a round")
	check(Heritage.extra(bear, orc, swing, 10.0) == 10.0, "light ones as they were")
	# Over time.
	var troll := _hero_of(arena, "Scrofa", Vector3(12, 0, 0))
	await ticks(1)
	troll.hp = troll.max_hp * 0.5
	var hp := troll.hp
	Heritage.tick(troll, Heritage.ROUND + 0.01)
	check(is_equal_approx(troll.hp, hp + HeroKits.HP_SCALE), "Regeneration: health back every round")
	troll.take_damage(1.0, orc, "Heat")
	hp = troll.hp
	Heritage.tick(troll, Heritage.ROUND)
	check(troll.hp == hp, "but not after fire")
	Heritage.tick(troll, Heritage.ROUND)
	check(troll.hp > hp, "for a round")
	var rabbit := _hero_of(arena, "Huptus", Vector3(15, 0, 0))
	await ticks(1)
	rabbit.exhausted = true
	rabbit._begin_dodge()
	check(rabbit.state == Fighter.State.DODGE and rabbit.spent.has("quick_escape"), "Quick Escape: a dodge with no breath left")
	rabbit._enter(Fighter.State.FREE)
	rabbit._begin_dodge()
	check(rabbit.state == Fighter.State.FREE, "once between places secured")
	Heritage.secured(rabbit)
	check(not rabbit.spent.has("quick_escape"), "and back when one is")
	var doctor := _hero_of(arena, "Hebiisha", Vector3(18, 0, 0))
	var patient := _hero_of(arena, "Tiriande Human", Vector3(19, 0, 0))
	await ticks(1)
	patient._fall()
	patient.tend(Fighter.TEND_TIME + 0.1, doctor)
	check(patient.is_up() and is_equal_approx(patient.hp, HeroKits.HP_SCALE), "Snake Doctor: whoever they stabilize gets up")
	var tail := _hero_of(arena, "Khadrill", Vector3(21, 0, 0))
	tail.holds_torch = true
	human.holds_torch = true
	check(not tail.hand_on_torch() and human.hand_on_torch(), "Prehensile Tail: the torch leaves both hands free")
	human.holds_torch = false
	# The breath.
	var dragon := _hero_of(arena, "Dragonborn", Vector3(24, 0, 0))
	var foes: Array[Fighter] = [_dummy(arena, Vector3(24, 0, -2)), _dummy(arena, Vector3(25, 0, -2.5))]
	var behind := _dummy(arena, Vector3(24, 0, 3))
	await ticks(2)
	dragon.look_at(foes[0].global_position, Vector3.UP)
	dragon.rotation.x = 0.0
	check(dragon._taken_from("Heat", null) == 0.5, "Scaled Hide: they resist their breath")
	check(Heritage.breathe(dragon).is_empty() and dragon.spent.has("draconic_breath"), "Draconic Breath")
	await get_tree().create_timer(Spells.GLOW + 0.3).timeout
	check(foes.all(func(f: Fighter) -> bool: return f.hp < 1000.0) and behind.hp == 1000.0, "burns what's in front, not behind")
	check(not Heritage.breathe(dragon).is_empty() and not Heritage.has_left(dragon, "draconic_breath"), "once")
	Heritage.secured(dragon)
	check(Heritage.has_left(dragon, "draconic_breath"), "until a place is secured")
	# Mutations and forms.
	var goblin := _hero_of(arena, "Wasteland Goblin", Vector3(27, 0, 0))
	await ticks(1)
	goblin.data.mutation = "thickened_skin"
	check(goblin._taken_from("Heat", null) == 0.5 and Heritage.dr(goblin, "Slash") == 1.0 and Heritage.dr(goblin, "Heat") == 0.0, "Thickened Skin: resists, and 1 off each blow")
	goblin.data.mutation = "long_limbs"
	check(Heritage.speed(goblin) > 1.0 and Heritage.reach(goblin) == Heritage.LONG_LIMBS_REACH, "Long Limbs: faster, and further")
	goblin.data.mutation = "radiation_eater"
	goblin.add_effect("poison", 3.0)
	check(not goblin.has_effect("poison"), "Radiation Eater: poison can't touch them")
	var shots := get_tree().get_nodes_in_group("projectiles").size()
	check(Heritage.spit(goblin).is_empty() and int(goblin.spent.acid_spit) == 1, "and they spit acid")
	check(not Heritage.spit(goblin).is_empty(), "their level's worth between camps")
	goblin.data.mutation = "alien_mind"
	check(Heritage.lance(goblin).is_empty() and get_tree().get_nodes_in_group("projectiles").size() == shots + 2, "Alien Mind: Psychic Lance")
	goblin.data.mutation = "trembler"
	check(Heritage.senses(goblin) == Heritage.SENSE_REACH, "Trembler: Tremorsense")
	var shifter := _hero_of(arena, "Shifter", Vector3(30, 0, 0), 5)
	await ticks(1)
	shifter.data.forms = ["agile", "equine"]
	var pushed := Talents.knockback(shifter)
	check(Heritage.form(shifter) == "agile" and Heritage.knockback(shifter) == Heritage.KNOCKBACK and Heritage.speed(shifter) == 1.0, "Agile: blows push them half as far")
	check(Heritage.shift(shifter).is_empty() and Heritage.form(shifter) == "equine" and Heritage.speed(shifter) > 1.2 and Talents.knockback(shifter) == pushed * 2.0, "Shift: now Equine, and fast")
	shifter.data.forms = ["sturdy"]
	shifter.spent.erase("form")
	shifter.gear_tags.armour = "None"
	check(Heritage.armour(shifter) > 0.0 and not Heritage.shift(shifter).is_empty(), "Sturdy: the CON die unarmoured; one form, no shifting")
	shifter.data.forms = ["avian"]
	check(Heritage.fall_share(shifter) == 0.0, "Avian: no fall damage")
	arena.queue_free()


func _test_heritage_more_sheet() -> void:
	section("heritage traits, batch 2: the sheet")
	var pixie := _of("Pixie")
	check(pixie.inventory_slots() - CharacterSheet.CARRY * pixie.skill_tier("STR (Athletics)") == maxi(floori(pixie.score("STR") / 2.0), 1), "Pixie Wings: half the pack")
	var lithos := _of("Lithos")
	check(lithos.defense([]).dice == [lithos.value("CON") * 2], "Stone Body: the CON die unarmoured")
	check(_of("Scarab").defense([]).flat == _of("Tiriande Human").defense([]).flat + 1, "Shell Wings: +1 Armor Rating unarmoured")
	check(_of("Magnis").defense().flat == _of("Tiriande Human").defense().flat + 1, "Self-Tempering: +1 Armor Rating")
	var gem := _wizard(1)
	gem.heritage = "Gempalm"
	gem.tidy()
	check(gem.mana_pool()[1] == mini(maxi(gem.value("ESS") * 2, 4) + 2, 12), "Palm Stones: mana dice a size larger")
	check("glimmer" in HeroKits.gear_moves(_of("Gempalm")) and not "glimmer" in HeroKits.gear_moves(gem), "and Glimmer without a Mana Pool")
	check("guidance" in HeroKits.gear_moves(_of("Lotus")) and "glimmer" in HeroKits.gear_moves(_of("Averi")), "Fey-Touched Bloom's Guidance, Lightbender's Glimmer")
	for pair: Array in [["Leonis", "roar"], ["Ferix", "bite"], ["Scrofa", "tusks"], ["Maaw Raask", "jaws"], ["Maaw Raask", "death_roll"],
			["Dhampir", "fangs"], ["Kappa", "shell"], ["Ash Elf", "darkfire"], ["Painted Elf", "mirage"], ["Kasogo", "storm_trumpet"]]:
		check(pair[1] in HeroKits.gear_moves(_of(pair[0])), "%s: %s" % pair)
	check(Heritage.tag("Mirage") == "in play" and Heritage.tag("Levitation") == "words only" and Heritage.tag("Dead Drops") == "in play", "the creator's tags")
	for id: String in Heritage.ONCE:
		check(Abilities.DATA.has(id), "%s has a button" % id)


func _test_heritage_more_duel() -> void:
	section("heritage traits, batch 2: in a fight")
	get_tree().paused = false
	var arena := _arena()
	var human := _hero_of(arena, "Tiriande Human", Vector3(0, 0, 10))
	await ticks(2)
	var grace := _hero_of(arena, "Thein Diyo", Vector3(3, 0, 10))
	var air := _hero_of(arena, "Aetheri", Vector3(6, 0, 10))
	var iron := _hero_of(arena, "Ironheart", Vector3(9, 0, 10))
	var gnome := _hero_of(arena, "Gnomish", Vector3(12, 0, 10))
	var tamirn := _hero_of(arena, "Tamirn", Vector3(15, 0, 10))
	var rabbit := _hero_of(arena, "Huptus", Vector3(18, 0, 10))
	await ticks(1)
	check(grace._taken_from("Cold", null) == 0.5 and grace._taken_from("Radiant", null) == 0.5 and human._taken_from("Cold", null) == 1.0, "Frozen Grace: Cold and Radiant halved")
	air.add_effect("bleed", 4.0)
	iron.add_effect("exposed", 4.0)
	check(not air.has_effect("bleed") and not iron.has_effect("exposed"), "Air-Born can't bleed; Ironclad can't be Exposed")
	gnome.add_effect("muddled", 4.0)
	tamirn.add_effect("rooted", 4.0)
	check(is_equal_approx(gnome.effects.muddled, 3.0) and is_equal_approx(tamirn.effects.rooted, 3.0), "Small Folk and Branch Runner: a quarter shorter")
	check(Heritage.dread_share(rabbit) == Heritage.SHORTER and Heritage.dread_share(human) == 1.0, "Unbothered: the Howl's dread a quarter less")
	check(Heritage.fall_share(tamirn, 5.0) == 0.0 and Heritage.fall_share(tamirn, 8.0) == 1.0, "Branch Runner: no harm from 20 ft or less")
	check(Heritage.fall_share(_hero_of(arena, "Jat Kittag Goblin", Vector3(21, 0, 10)), 8.0) == 0.5 and Heritage.fall_share(air, 30.0) == 0.0, "Daredevil halves a fall; One with the Winds takes none")
	var stark := _hero_of(arena, "Stark", Vector3(24, 0, 10))
	var lithos := _hero_of(arena, "Lithos", Vector3(27, 0, 10))
	await ticks(1)
	check(Heritage.dr(stark, "Slash") == 1.0 and Heritage.dr(lithos, "Crush") == 1.0 and Heritage.dr(lithos, "Slash") == 0.0, "Iron Hide and Stone Body: 1 off a blow")
	var apollo := _hero_of(arena, "Apollo", Vector3(0, 0, 13))
	var ash := _hero_of(arena, "Ash Elf", Vector3(3, 0, 13))
	await ticks(1)
	check(not Heritage.sees_in_dark(apollo) and apollo._taken_from("Radiant", null) == 0.5, "Sunlit: no Darkvision, Radiant halved")
	check(Heritage.dark_fill(ash) == 0.0, "Superior Darkvision: the dark adds no dread")
	check(Heritage.senses(_hero_of(arena, "Cragmaw", Vector3(6, 0, 13))) == Heritage.SENSE_REACH and Heritage.senses(_hero_of(arena, "Verculo", Vector3(9, 0, 13))) == Heritage.ECHO_REACH, "Seismic Sense and Echolocation")
	check(Heritage.unsurprised(_hero_of(arena, "Jaga", Vector3(12, 0, 13))), "Great Ears: can't be surprised")
	var paxiu := _hero_of(arena, "Paxiu", Vector3(15, 0, 13))
	await ticks(1)
	paxiu.stagger(2.0)
	check(is_equal_approx(paxiu._stagger_length, 1.0), "Moon-Leap: up from a knockdown in half the time")
	check(Heritage.carry_share(_hero_of(arena, "Borustus", Vector3(18, 0, 13)), Fighter.CARRY_SPEED) == 1.0 and Heritage.wades_freely(_hero_of(arena, "Marshlands", Vector3(21, 0, 13))), "Rescuer carries at full pace; Rooted in Mud wades freely")
	var jotunn := _hero_of(arena, "Jotunn", Vector3(24, 0, 13))
	await ticks(1)
	jotunn.gear_tags.heavy_weapon = true
	check(Heritage.one_hands_heavy(jotunn) and not Heritage.one_hands_heavy(human), "Giant Stock: a Heavy weapon in one hand")
	# Blows.
	var orc := _dummy(arena, Vector3(0, 0, 18))
	var swing := Attack.from_weapon(human.weapon, Dir.TOP, false)
	var vorax := _hero_of(arena, "Vorax", Vector3(1, 0, 18))
	var lynix := _hero_of(arena, "Lynix", Vector3(-1, 0, 18))
	await ticks(1)
	check(Heritage.extra(vorax, orc, swing, 10.0) == 10.0, "Blood in the Water: nothing on a foe that isn't bleeding")
	orc.add_effect("bleed", 3.0)
	check(is_equal_approx(Heritage.extra(vorax, orc, swing, 10.0), 10.0 * Heritage.ADVANTAGE), "a bleeding one, harder")
	orc.effects.erase("bleed")
	check(is_equal_approx(Heritage.extra(lynix, orc, swing, 10.0), 10.0 * Heritage.ADVANTAGE), "Ambusher: early on, a foe that hasn't swung")
	orc.swung = true
	check(Heritage.extra(lynix, orc, swing, 10.0) == 10.0, "not once it has")
	var polis := _hero_of(arena, "Polis Ursus", Vector3(0, 0, 19.5))
	await ticks(1)
	polis.spent["still"] = 2.0
	Heritage.swung(polis)
	check(is_equal_approx(Heritage.extra(polis, orc, swing, 10.0), 10.0 * Heritage.ADVANTAGE) and Heritage.extra(polis, orc, swing, 10.0) == 10.0, "Patient Hunter: the first blow after standing still")
	var verculo := _hero_of(arena, "Verculo", Vector3(-1, 0, 19.5))
	await ticks(1)
	var point := Heritage.POINT * verculo.damage_mult * verculo.vigour()
	check(Heritage.extra(verculo, orc, swing, 10.0) == 10.0, "Leviathan Hunter: nothing on a small foe")
	orc.data["nemesis"] = "test"
	check(is_equal_approx(Heritage.extra(verculo, orc, swing, 10.0), 10.0 + 3.5 * point) and Heritage.extra(verculo, orc, swing, 10.0) == 10.0, "1d6 more on a Nemesis, once a round")
	orc.data.erase("nemesis")
	var zour := _hero_of(arena, "Zourlands Human", Vector3(1, 0, 19.5))
	await ticks(1)
	orc.data["race"] = "undead"
	check(is_equal_approx(Heritage.extra(zour, orc, swing, 10.0), 10.0 + 2.5 * Heritage.POINT * zour.damage_mult * zour.vigour()), "Grave-Wary: 1d4 more on the undead")
	orc.data.erase("race")
	var swarm := _hero_of(arena, "Synoeca", Vector3(2, 0, 19.5))
	await ticks(1)
	check(Heritage.extra(swarm, orc, swing, 10.0) == 10.0, "Swarm Fighter: nothing alone")
	orc.set_meta("struck", {human.get_instance_id(): Time.get_ticks_msec()})
	check(Heritage.extra(swarm, orc, swing, 10.0) > 10.0, "1d4 more when a friend struck it this round")
	var hob := _hero_of(arena, "Hob Goblin", Vector3(-2, 0, 19.5))
	await ticks(1)
	check(Heritage.extra(hob, orc, swing, 10.0) > 10.0 and hob.spent.has("savage_blow") and Heritage.extra(hob, orc, swing, 10.0) == 10.0, "Savage Blow: once between places secured")
	var caste := _hero_of(arena, "Dragonborn", Vector3(3, 0, 20))
	var friend := _hero_of(arena, "Tiriande Human", Vector3(4, 0, 21))
	await ticks(1)
	friend._fall()
	check(caste.has_effect("warrior_caste") and Heritage.extra(caste, orc, swing, 10.0) > 10.0 and not caste.has_effect("warrior_caste"), "Warrior Caste: a friend falls, and the next blow does 1d6 more")
	# Riders.
	var wolf := _hero_of(arena, "Lupos", Vector3(-3, 0, 18))
	await ticks(1)
	Heritage.landed(wolf, orc, Attack.from_weapon(wolf.weapon, Dir.TOP, true), 10.0)
	check(orc.state == Fighter.State.STAGGER and is_equal_approx(orc._stagger_length, Heritage.KNOCKDOWN), "Drag Down: a heavy blow knocks it down")
	orc._enter(Fighter.State.FREE)
	var snake := _hero_of(arena, "V'Siar Raask", Vector3(-3, 0, 19))
	await ticks(1)
	var hp := orc.hp
	Heritage.landed(snake, orc, swing, 10.0)
	check(orc.has_effect("poison") and orc.hp < hp and snake.spent.has("venom"), "Venom: poisoned, and 1d6 Toxic")
	var gempalm := _hero_of(arena, "Gempalm", Vector3(-4, 0, 19))
	await ticks(1)
	hp = orc.hp
	Heritage.landed(gempalm, orc, swing, 10.0)
	check(orc.hp < hp and orc.last_type == Heritage.gem_for(orc), "Gemstone Strike: 1d8 of an element it doesn't resist (%s)" % orc.last_type)
	var akvi := _hero_of(arena, "Akvi Raask", Vector3(-5, 0, 19))
	var dhampir := _hero_of(arena, "Dhampir", Vector3(-6, 0, 19))
	await ticks(1)
	var bite := Attack.from_special(Abilities.DATA.bite.attack, Dir.TOP)
	bite.feat = "bite"
	Heritage.landed(akvi, orc, bite, 10.0)
	check(akvi.temp_hp == HeroKits.HP_SCALE, "Hungry Jaws: health over their own")
	dhampir.hp = dhampir.max_hp - 20.0
	var fangs := Attack.from_special(Abilities.DATA.fangs.attack, Dir.TOP)
	fangs.feat = "fangs"
	Heritage.landed(dhampir, orc, fangs, 12.0)
	check(is_equal_approx(dhampir.hp, dhampir.max_hp - 8.0), "Vampiric Bite: back what it did")
	var jaga := _hero_of(arena, "Jaga", Vector3(-7, 0, 19))
	await ticks(1)
	jaga.sprinting = true
	Heritage.tick(jaga, 0.1)
	jaga.sprinting = false
	Heritage.landed(jaga, orc, swing, 10.0)
	check(orc.state == Fighter.State.STAGGER and not jaga.has_effect("charging"), "Trample: straight after a sprint, knocked down")
	orc._enter(Fighter.State.FREE)
	var gore := _hero_of(arena, "Stark", Vector3(-8, 0, 19))
	await ticks(1)
	gore.sprinting = true
	Heritage.tick(gore, 0.1)
	gore.sprinting = false
	var horn := Attack.from_special(Abilities.DATA.horn.attack, Dir.LOW)
	horn.feat = "horn"
	Heritage.extra(gore, orc, horn, 10.0)
	check(orc.has_effect("bleed"), "Gore: a Horn Charge leaves it bleeding")
	# Reactions.
	var geode := _hero_of(arena, "Geode", Vector3(0, 0, 23))
	var iachar := _hero_of(arena, "Iachar", Vector3(2, 0, 23))
	await ticks(1)
	var claw := Attack.from_weapon(orc.weapon, Dir.TOP, false)
	Heritage.landed(orc, geode, claw, 5.0)
	check(orc.has_effect("blinded") and geode.spent.has("crystal_flash"), "Crystal Flash: what hit them is blinded")
	Heritage.landed(orc, iachar, claw, 5.0)
	hp = orc.hp
	Heritage.swung(orc)
	check(orc.hp < hp and not orc.has_effect("ringed"), "Infernal Wrath: it burns when it next swings")
	var khadrill := _hero_of(arena, "Khadrill", Vector3(0, 0, 25))
	await ticks(1)
	orc.global_position = Vector3(0, 0.02, 27)
	check(Heritage.use(khadrill, "warning_colours").is_empty() and orc.has_effect("warned"), "Warning Colours")
	check(Heritage.foiled(orc, human, claw, 100.0) == 75.0 and Heritage.foiled(orc, khadrill, claw, 100.0) == 100.0, "its blows at anyone else land softer")
	orc.effects.erase("warned")
	var frill := _hero_of(arena, "Tricera", Vector3(10, 0, 26))
	var guarded := _hero_of(arena, "Tiriande Human", Vector3(11, 0, 26))
	await ticks(1)
	check(Heritage.foiled(orc, guarded, claw, 100.0) == 75.0 and Heritage.foiled(orc, guarded, claw, 100.0) == 100.0, "Shield-Frill: once a round, a friend's blow softer")
	var bear := _hero_of(arena, "Grizzled Ursus", Vector3(-10, 0, 26))
	var weak := _hero_of(arena, "Tiriande Human", Vector3(-11, 0, 26))
	await ticks(1)
	weak.hp = weak.max_hp * 0.3
	hp = bear.hp
	check(Heritage.foiled(orc, weak, claw, 20.0) == 0.0 and bear.hp < hp, "Loyal Beyond Doubt: the Ursus takes it instead")
	# Staying up.
	var jakali := _hero_of(arena, "Jakali", Vector3(15, 0, 23))
	await ticks(1)
	jakali.take_damage(jakali.max_hp * 5.0, orc, "Slash")
	check(jakali.is_up() and jakali.hp == HeroKits.HP_SCALE, "Hard to Kill: once at 1 instead of down")
	jakali.take_damage(jakali.max_hp * 5.0, orc, "Slash")
	check(not jakali.is_up(), "once between camps")
	var alpine := _hero_of(arena, "Alpine", Vector3(18, 0, 23))
	await ticks(1)
	alpine.take_damage(alpine.max_hp * 5.0, orc, "Slash")
	check(alpine.is_up() and alpine.has_effect("slowed"), "Winter Sleep: up, and slowed")
	var vigil := _hero_of(arena, "Thein Diyo", Vector3(21, 0, 23))
	var saved := _hero_of(arena, "Tiriande Human", Vector3(24, 0, 23))
	await ticks(1)
	saved.take_damage(saved.max_hp * 5.0, orc, "Slash")
	check(saved.is_up() and vigil.spent.has("last_vigil"), "Last Vigil: a friend in sight stays up")
	# Shell.
	var kappa := _hero_of(arena, "Kappa", Vector3(-15, 0, 23))
	await ticks(1)
	check(Heritage.use(kappa, "shell").is_empty() and kappa.has_effect("shell") and Heritage.shelled(kappa) == 0.5 and Heritage.knockback(kappa) == 0.0, "Shell: half damage, nothing knocks them about")
	kappa.stagger(1.0)
	check(kappa.state != Fighter.State.STAGGER and not kappa.use_ability("draconic_breath"), "they can't be staggered, or do anything but come out")
	Heritage.use(kappa, "shell")
	check(not kappa.has_effect("shell"), "and out again")
	arena.queue_free()


func _test_heritage_more_buttons() -> void:
	section("heritage traits, batch 2: buttons")
	get_tree().paused = false
	var arena := _arena()
	var leonis := _hero_of(arena, "Leonis")
	var orc := _dummy(arena, Vector3(0, 0, -2))
	await ticks(2)
	check(Heritage.use(leonis, "roar").is_empty() and orc.has_effect("frightened") and orc.commanded_by == leonis, "Roar: frightened of you")
	check(not Heritage.use(leonis, "roar").is_empty() and not Heritage.has_left(leonis, "roar"), "once")
	Heritage.secured(leonis)
	check(Heritage.has_left(leonis, "roar"), "until a place is secured")
	orc.effects.erase("frightened")
	var star := _hero_of(arena, "Starchild", Vector3(1, 0, 0))
	await ticks(1)
	star.target = orc
	check(Heritage.use(star, "mind_grip").is_empty() and orc.has_effect("rooted"), "Mind Grip: held where it stands")
	orc.effects.erase("rooted")
	var lotus := _hero_of(arena, "Lotus", Vector3(-1, 0, 0))
	await ticks(1)
	check(Heritage.use(lotus, "heady_scent").is_empty() and orc.has_effect("calmed"), "Heady Scent: it holds back")
	orc.take_damage(1.0, lotus, "Slash")
	check(not orc.has_effect("calmed"), "until it's hurt")
	var dust := _hero_of(arena, "Pixie", Vector3(0, 0, -1))
	await ticks(1)
	dust.target = orc
	check(Heritage.use(dust, "pixie_dust").is_empty() and orc.has_effect("rooted") and orc.has_effect("dropped") and dust.spent.has("pixie_dust"), "Pixie Dust: it floats, helpless")
	Heritage.secured(dust)
	check(not Heritage.has_left(dust, "pixie_dust"), "once between camps")
	var roller := _hero_of(arena, "Maaw Raask", Vector3(0.5, 0, -1))
	await ticks(1)
	var hp := orc.hp
	check(Heritage.use(roller, "death_roll").is_empty() and orc.hp < hp and orc.state == Fighter.State.STAGGER, "Death Roll: on a foe held fast")
	orc._enter(Fighter.State.FREE)
	orc.effects.erase("rooted")
	# Friends.
	var howl := _hero_of(arena, "Glammettle", Vector3(10, 0, 0))
	var near := _hero_of(arena, "Tiriande Human", Vector3(11, 0, 0))
	await ticks(1)
	check(Heritage.use(howl, "war_howl").is_empty() and howl.temp_hp == HeroKits.HP_SCALE and near.temp_hp == HeroKits.HP_SCALE, "War Howl: health over their own, for everyone near")
	var surgeon := _hero_of(arena, "Hebiisha", Vector3(10, 0, 1.5))
	await ticks(1)
	check(not Heritage.use(surgeon, "field_surgeon").is_empty() and not surgeon.spent.has("field_surgeon"), "Field Surgeon: nobody hurt, nothing spent")
	near.hp = near.max_hp * 0.4
	near.add_effect("bleed", 4.0)
	hp = near.hp
	check(Heritage.use(surgeon, "field_surgeon").is_empty() and near.hp > hp and not near.has_effect("bleed"), "a friend beside them healed, the bleeding stopped")
	var bird := _hero_of(arena, "Cyanocitta", Vector3(14, 0, 0))
	await ticks(1)
	near.add_effect("sleep", 10.0)
	check(Heritage.use(bird, "alarm_call").is_empty() and not near.has_effect("sleep") and Heritage.unsurprised(near), "Alarm Call: awake, and can't be surprised")
	var chant := _hero_of(arena, "Khahara", Vector3(12, 0, 2))
	await ticks(1)
	Heritage.use(chant, "chant")
	near.add_effect("slowed", 4.0)
	check(is_equal_approx(near.effects.slowed, 3.0), "Chant of the Dunes: conditions a quarter shorter")
	# Breath and lightning.
	var dragon := _hero_of(arena, "Dragonborn", Vector3(-10, 0, 0))
	var far := _dummy(arena, Vector3(-10, 0, -7))
	var trumpeter := _hero_of(arena, "Kasogo", Vector3(-20, 0, 0))
	var close := _dummy(arena, Vector3(-20, 0, -2))
	await ticks(2)
	for pair: Array in [[dragon, far], [trumpeter, close]]:
		(pair[0] as Fighter).look_at((pair[1] as Fighter).global_position, Vector3.UP)
		(pair[0] as Fighter).rotation.x = 0.0
	dragon.target = far
	check(Heritage.use(trumpeter, "storm_trumpet").is_empty() and Heritage.breathe(dragon).is_empty(), "Storm Trumpet, and Draconic Breath")
	await get_tree().create_timer(Spells.GLOW + 0.3).timeout
	check(close.hp < 1000.0 and close.last_type == "Shock", "lightning in a cone")
	check(far.hp < 1000.0, "Draconic Line: the breath reaches a foe 30 ft off")
	# Shadow and light.
	var ash := _hero_of(arena, "Ash Elf", Vector3(20, 0, 0))
	var lit := _dummy(arena, Vector3(20, 0, -4))
	await ticks(1)
	ash.target = lit
	check(Heritage.has_left(ash, "darkfire") and Heritage.use(ash, "darkfire").is_empty() and lit.has_effect("exposed"), "Darkfire: for a mana die, it's Exposed")
	check(not Heritage.has_left(ash, "darkfire"), "and the Cloister's one die is gone")
	lit.global_position = Vector3(20, 0.02, -1.5)
	await ticks(1)
	check(Heritage.use(ash, "cloud_of_darkness").is_empty() and lit.has_effect("blinded"), "Cloud of Darkness: it can't see out")
	var shade := _hero_of(arena, "Shadow Elf", Vector3(-20, 0, 10))
	await ticks(1)
	var was := shade.global_position
	check(Heritage.use(shade, "shadow_step").is_empty() and shade.global_position.distance_to(was) > 3.0, "Shadow Step, from dark to dark")
	var painted := _hero_of(arena, "Painted Elf", Vector3(-10, 0, 10))
	await ticks(1)
	was = painted.global_position
	check(Heritage.use(painted, "mirage").is_empty() and painted.global_position.distance_to(was) > 3.0 and not Heritage.has_left(painted, "mirage"), "Mirage: away, their level's worth between camps")
	var glazier := _hero_of(arena, "Glazier", Vector3(0, 0, 10))
	await ticks(1)
	Heritage.use(glazier, "prismatic")
	check(Heritage.light_for_dread(glazier, 0.0) == Fighter.HALF_LIGHT, "Prismatic: their glow is dim light")
	var marsh := _hero_of(arena, "Marshlands", Vector3(5, 0, 10))
	var mover := _dummy(arena, Vector3(5, 0, 9))
	await ticks(1)
	mover.velocity = Vector3(2, 0, 0)
	Heritage.tick(marsh, 0.016)
	check(mover.has_effect("rooted") and marsh.spent.has("mire_grip"), "Mire Grip: a foe moving beside them is caught")
	var raptor := _hero_of(arena, "Ayrari Raask", Vector3(10, 0, 10))
	var prey := _dummy(arena, Vector3(10, 0, 7.5))
	await ticks(1)
	raptor.target = prey
	check(Heritage.use(raptor, "raptor_pounce").is_empty() and raptor.flat_distance(prey) < 1.5 and prey.hp < 1000.0, "Raptor Pounce: a leap, a bite and a blow")
	# Mana.
	var skeg := _wizard(1)
	skeg.heritage = "Skeg"
	skeg.tidy()
	var troll := Fighter.spawn("warrior", HeroKits.fighter_data(skeg), Fighter.Faction.PARTY)
	arena.add_child(troll)
	troll.global_position = Vector3(25, 0.02, 10)
	await ticks(1)
	troll.mana_sides = 2
	Spells.spend(troll, 1)
	check(Spells.corrupt(troll) == 1, "Sour Mana: a 2 corrupts too")
	troll.mana_sides = 6
	var seed_rng := RandomNumberGenerator.new()
	seed_rng.state = troll.rng.state
	var churn := seed_rng.randi_range(1, 6)
	var rolled := seed_rng.randi_range(1, 6)
	var total := Spells.spend(troll, 1)
	check(churn == 1 or total == rolled + Heritage.SOUR, "and a Corrupt die that churns adds 2 (%d, %d)" % [total, rolled])
	var dynamo := _wizard(1)
	dynamo.heritage = "Dynamo"
	dynamo.tidy()
	var conduit := Fighter.spawn("warrior", HeroKits.fighter_data(dynamo), Fighter.Faction.PARTY)
	arena.add_child(conduit)
	conduit.global_position = Vector3(27, 0.02, 10)
	await ticks(1)
	conduit.mana_sides = 1
	Spells.spend(conduit, 1)
	check(conduit.spent.has("void_conduit"), "Void Conduit: a 1 is rolled again, once between camps")
	arena.queue_free()


func _test_heritage_camp() -> void:
	section("heritage traits at camp")
	var party: Array[CharacterSheet] = [_of("Wasteland Goblin"), _of("Shifter", 5)]
	party[1].forms.assign(["sturdy"])
	Run.start_party(party, 5)
	var first := String(Run.party[0].data.mutation)
	check(not Run.party[0].data.sheet.mutation_rolled, "the first mutation was chosen")
	var said := Heritage.rested([])
	check(Run.party[0].data.sheet.mutation_rolled and not Run.party[0].data.sheet.mutation_owed and said.size() == 1, "so at camp the next is rolled (%s to %s)" % [first, Run.party[0].data.mutation])
	Heritage.rested([])
	check(Run.party[0].data.sheet.mutation_owed and Heritage.owed() == [0], "after a rolled one, the next is theirs to choose")
	Heritage.set_mutation(0, "trembler", false, [])
	check(Run.party[0].data.mutation == "trembler" and not Run.party[0].data.sheet.mutation_owed and Heritage.owed().is_empty(), "chosen at the fire")
	Heritage.rested([])
	check(Run.party[0].data.sheet.mutation_rolled, "and rolled again after")
	Heritage.rested([])
	Heritage.rested([])
	check(Run.party[0].data.sheet.mutation_rolled and not Run.party[0].data.sheet.mutation_owed, "a choice never made: they kept it, and the next is rolled")
	Heritage.set_mutation(0, "radiation_eater", false, [])
	check("acid_spit" in Run.party[0].data.abilities or "acid_spit" in Run.party[0].data.specials or "acid_spit" in Run.party[0].data.get("book", []), "a new mutation brings its button")
	check(Heritage.forms_owed() == [1], "a level 5 Shifter with one form is owed a second")
	var sheet := CharacterSheet.from_dict(Run.party[1].data.sheet)
	sheet.forms.append("equine")
	Heritage.refit(1, sheet, [])
	check(Heritage.forms_owed().is_empty() and "shift_form" in (Array(Run.party[1].data.abilities) + Array(Run.party[1].data.specials) + Array(Run.party[1].data.get("book", []))), "chosen, and Shift is a button")


func _test_heritage_hybrids() -> void:
	section("heritage traits: hybrids")
	var half := _of("Amber Elf")
	half.hybrid = "Dwarf"
	half.tidy()
	var traits := half.traits()
	check(half.lineage() == "Dwarf" and "Darkvision" in traits and "Dwarven Toughness" in traits and "Forest Walker" in traits and "Dead Drops" in traits, "an Amber Elf of a dwarf parent: dwarven lineage traits, and the heritage's own (%s)" % ", ".join(traits))
	check(not "Trance" in traits and not "Heightened Senses" in traits, "and not the elven ones")
	check(half.hit_dice().size() == _of("Amber Elf").hit_dice().size() + 1, "Dwarven Toughness follows the lineage")
	check(HeroKits.fighter_data(half).traits == traits, "the hero has them in a fight")
	var back := CharacterSheet.from_dict(half.to_dict())
	check(back.hybrid == "Dwarf", "a hybrid is saved")
	var recessive := _of("Cragmaw")
	recessive.hybrid = "Elf"
	recessive.tidy()
	check(recessive.hybrid.is_empty(), "a Recessive heritage can't be a hybrid")
	var own := _of("Amber Elf")
	own.hybrid = "Elf"
	own.tidy()
	check(own.hybrid.is_empty(), "nor can a heritage be half its own lineage")
	var tall := _of("Tamirn")
	tall.hybrid = "Human"
	tall.tidy()
	check(tall.size() == "Medium" and _of("Tamirn").size() == "Small" and Heritage.usual_size("Goblin") == "Small", "the body's size follows the lineage")
	var screen := CreatorScreen.new()
	screen.sheet = _of("Amber Elf")
	var ask := screen.choice("Hybrid")
	check(not ask.is_empty() and "None" in ask.options and not "Elf" in ask.options, "the creator asks about a hybrid")
	ask.set.call("Orc")
	check(screen.sheet.hybrid == "Orc" and "Relentless" in screen.sheet.traits(), "and takes it")
	screen.sheet = _of("Cragmaw")
	check(screen.choice("Hybrid").is_empty(), "not for a Recessive heritage")
	screen.free()


func _test_heritage_road() -> void:
	section("heritage traits: camp, road and town")
	var party: Array[CharacterSheet] = [_of("Sanctuary Human"), _of("Wasteland Goblin"), _of("Scrofa"), _of("Apollo")]
	Run.start_party(party, 7)
	var each := Journey.SUPPLIES_EACH
	check(Heritage.eats(Run.party[1].data, each, false) == Heritage.SUPPLIES_SLOW and Heritage.eats(Run.party[2].data, each, false) == each + Heritage.GLUTTON_EATS, "Slow Metabolism eats 5, a Glutton 2 more")
	check(Heritage.eats(HeroKits.fighter_data(_of("Alpine")), each, true) == each - Heritage.SUNLIT_SAVES and Heritage.eats(HeroKits.fighter_data(_of("Alpine")), each, false) == each, "Photosynthesis: 2 less after a day in the sun")
	var j := Journey.out_to("barrow", 5)
	Run.journey = j
	check(j.needed(each) == j.crew * each + each + Heritage.SUPPLIES_SLOW + each + Heritage.GLUTTON_EATS + each - 1, "the camp counts each hero's own, and Harvest Hands saves one")
	# Masks.
	var masked := CharacterSheet.from_dict(Run.party[0].data.sheet)
	check(masked.mask == "iron" and masked.skill_tier("STR (Athletics)") == _of("Tiriande Human").skill_tier("STR (Athletics)") + 1, "Many Masks: the Mask of Iron trains Athletics")
	var choices := Heritage.camp_choices(0)
	check(choices.size() == 1 and choices[0].field == "mask", "the camp offers a mask")
	Heritage.take_camp_choice(0, "mask", "silver", [])
	check(String(Run.party[0].data.sheet.mask) == "silver", "and it's changed")
	# Counsel and Seize the Day.
	var sagax := _of("Sagax")
	var voidkin := _of("Voidkin")
	Run.start_party([_of("Tiriande Human"), sagax, voidkin] as Array[CharacterSheet], 7)
	j = Journey.out_to("barrow", 5)
	Run.journey = j
	check(j.odds(0, "CHA (Oration)", 15).contains("with advantage") and j.odds_detail(0, "CHA (Oration)", 15).contains("Counsel") and not Run.party[1].spent.has("counsel"),
		"the odds before a check count a Sagax's Counsel, without spending it")
	check(Heritage.counsel(0, "CHA (Oration)") and Run.party[1].spent.has("counsel") and not Heritage.counsel(0, "CHA (Oration)"), "Counsel: a Sagax's word, once between camps")
	check(not Heritage.counsel(0, "STR (Athletics)"), "on CHA and WIS tests only")
	var tests := j.pending.size()
	var result := await j.hero_test(2, "STR (Athletics)", 99)
	check(not result[0] and j.pending.size() == tests + 2 and Run.party[2].spent.has("seize_the_day"), "Seize the Day: a failed test rolled again")
	tests = j.pending.size()
	await j.hero_test(2, "STR (Athletics)", 99)
	check(j.pending.size() == tests + 1, "once between camps")
	# The road.
	Run.start_party([_of("Amber Elf"), _of("Tiriande Human"), _of("Cragmaw")] as Array[CharacterSheet], 7)
	j = Journey.out_to("barrow", 5)
	Run.journey = j
	j.deck.assign(["deadfall", "wolf_pack", "deadfall"])
	j.legs = 2
	j.known = 0
	j.draw()
	check(float(Run.party[0].exhaustion) < float(Run.party[1].exhaustion), "Forest Walker: a Forest leg costs them no Exhaustion")
	check(j.known == 1 and j.stone_day == Run.day(), "Stone Speaker: a stone shows the next card")
	j.draw()
	check(j.known == 0, "once a day")
	Run.journey = null
	# Honey and the Glutton's meal.
	get_tree().paused = false
	var arena := _arena()
	Run.start_party([_of("Hive Nomad Ursus"), _of("Scrofa")] as Array[CharacterSheet], 7)
	var heroes: Array = []
	for i in 2:
		var hero := Fighter.spawn("warrior", Run.party[i].data, Fighter.Faction.PARTY)
		arena.add_child(hero)
		hero.global_position = Vector3(i * 3, 0.02, 0)
		heroes.append(hero)
	await ticks(2)
	Heritage.rested(heroes)
	check(heroes[0].spent.has("honey") and heroes[1].temp_hp == HeroKits.HP_SCALE, "Honey-Keeper puts up honey; a Glutton wakes full")
	heroes[0].hp = heroes[0].max_hp * 0.5
	var hp: float = heroes[0].hp
	check(Heritage.use(heroes[0], "eat_honey").is_empty() and heroes[0].hp > hp and not Heritage.has_left(heroes[0], "eat_honey"), "and eats it")
	arena.queue_free()


func _test_heritage_more_camp() -> void:
	section("heritage traits: places secured, charms and essences")
	get_tree().paused = false
	var arena := _arena()
	var named: Array[CharacterSheet] = []
	for heritage: String in ["Corvus", "Tiriande Human", "Kudzu", "Gnomish", "Avis Natare"]:
		var sheet := _of(heritage)
		sheet.name = "%s Hero" % heritage
		named.append(sheet)
	Run.start_party(named, 7)
	var heroes: Array[Fighter] = []
	for i in Run.party.size():
		var hero := Fighter.spawn("warrior", Run.party[i].data, Fighter.Faction.PARTY)
		arena.add_child(hero)
		hero.global_position = Vector3(i * 2, 0.02, 0)
		heroes.append(hero)
	await ticks(2)
	Run.coins = 7
	check(Heritage.take_camp_choice(0, "charms", String(Run.party[1].data.name), heroes) and Run.coins == 2, "Warding Charm: made for 5 coin")
	check(Heritage.charmed(heroes[1]) and not Heritage.charmed(heroes[2]) and Heritage.armour(heroes[1]) == HeroKits.ARMOUR_PER_DEFENSE, "the friend carrying it is harder to hit")
	check(not Heritage.take_camp_choice(0, "charms", String(Run.party[2].data.name), heroes), "no coin, no charm")
	for hero in heroes:
		hero.hp = hero.max_hp * 0.5
	heroes[1].corroded = 2
	var before := heroes.map(func(h: Fighter) -> float: return h.hp)
	for hero in heroes:
		Heritage.secured(hero)
	check(is_equal_approx(heroes[2].hp, before[2] + 2.0 * HeroKits.HP_SCALE), "Overgrowth and Huddle: a little back at a place secured")
	check(is_equal_approx(heroes[1].hp, before[1] + HeroKits.HP_SCALE), "Huddle warms everyone")
	check(heroes[1].corroded == 1, "Tinker mends a step of corrosion")
	# Snatch.
	var bird := _hero_of(arena, "Cardinalis", Vector3(0, 0, 6))
	var orc := _dummy(arena, Vector3(0, 0, 7.5))
	await ticks(1)
	var coins := Run.coins
	Heritage.foiled(orc, bird, Attack.from_weapon(orc.weapon, Dir.TOP, false), 10.0)
	check(Run.coins > coins and bird.spent.has("snatch"), "Snatch: coin from whoever swings at them")
	coins = Run.coins
	Heritage.foiled(orc, bird, Attack.from_weapon(orc.weapon, Dir.TOP, false), 10.0)
	check(Run.coins == coins, "once between places secured")
	# Mirage's essences.
	var painted := _hero_of(arena, "Painted Elf", Vector3(10, 0, 0))
	await ticks(1)
	painted.data.essence = "desert"
	Heritage.use(painted, "mirage")
	check(painted.has_effect("desert_fire"), "Desert: their blows burn after a Mirage")
	var far := _dummy(arena, Vector3(20, 0, -12))
	painted.global_position = Vector3(20, 0.02, -2)
	painted.look_at(far.global_position, Vector3.UP)
	painted.rotation.x = 0.0
	painted.spent.erase("mirage")
	painted.data.essence = "windwalker"
	await ticks(1)
	var was := painted.global_position
	Heritage.use(painted, "mirage")
	check(painted.has_effect("windwalk") and Heritage.fall_share(painted, 30.0) == 0.0 and painted.global_position.distance_to(was) > Heritage.BLINK_REACH, "Windwalker: further, and no harm from the fall")
	arena.queue_free()


func _test_hit_dice() -> void:
	section("Hit Dice at a short rest")
	get_tree().paused = false
	var arena := _arena()
	var hero := Fighter.spawn("warrior", HeroKits.fighter_data(_paladin(4)), Fighter.Faction.PARTY)
	arena.add_child(hero)
	await ticks(2)
	var con := int(hero.data.con_value)
	check(HitDice.sides(hero) == int(_paladin(4).calling().hit_die) and HitDice.total(hero) == 4 and HitDice.left(hero) == 4, "one Hit Die a level, of the class's die")
	var heard: Array[Dictionary] = []
	var listen := func(_who: Node3D, roll: Dictionary) -> void: heard.append(roll)
	Events.hit_dice_rolled.connect(listen)
	hero.hp = hero.max_hp - 1.0
	check(HitDice.short_rest(hero) == 0.0 and HitDice.left(hero) == 4 and heard.is_empty(), "a scratch isn't worth a die")
	hero.hp = HeroKits.HP_SCALE
	var healed := HitDice.short_rest(hero)
	var rolls: Array = heard[0].rolls if not heard.is_empty() else []
	var sum := 0
	for face: int in rolls:
		sum += face
	var expected := 0.0
	for face: int in rolls:
		expected += maxf(face + con, 1.0) * HeroKits.HP_SCALE
	check(not rolls.is_empty() and rolls.size() == 4 - HitDice.left(hero) and is_equal_approx(minf(expected, hero.max_hp - HeroKits.HP_SCALE), healed), "spent one at a time: each the roll plus CON, ×8")
	check(rolls.size() == 4 or hero.max_hp - hero.hp < HitDice.average(hero), "they stop once the wounds are under an average die")
	check(hero.has_effect("kneeling") and int(heard[0].left) == HitDice.left(hero), "they kneel to bind their wounds, and the HUD hears what's left")
	hero.spent["hit_dice"] = 4
	hero.hp = HeroKits.HP_SCALE
	check(HitDice.short_rest(hero) == 0.0, "none left, no healing")
	hero.spent = {}
	check(HitDice.left(hero) == 4, "camp gives them all back")
	# The fallen: stable ones bind their wounds and get up; the dying can't.
	hero.hp = 1.0
	hero.take_damage(2.0)
	check(hero.state == Fighter.State.DOWNED, "down")
	check(HitDice.short_rest(hero) == 0.0, "still dying: no Hit Dice")
	hero.stabilize()
	check(HitDice.short_rest(hero) > 0.0 and hero.is_up(), "stabilised, a short rest gets them back on their feet")
	# Patchwork Frame rerolls 1s.
	var automus := _hero_of(arena, "Axial", Vector3(4, 0, 0), 5)
	var plain := _hero_of(arena, "Tiriande Human", Vector3(8, 0, 0), 5)
	await ticks(1)
	var patched := 0
	var unpatched := 0
	for k in 40:
		for f: Fighter in [automus, plain]:
			f.spent = {}
			f.hp = 1.0
			heard.clear()
			HitDice.short_rest(f)
			if f == automus:
				patched += int(heard[0].rerolled)
			else:
				unpatched += int(heard[0].rerolled)
	check(patched > 0 and unpatched == 0, "Patchwork Frame: an Axial rerolls their 1s")
	# Followers have none: no class, no hit_die.
	var follower := _hero_of(arena, "Tiriande Human", Vector3(12, 0, 0))
	await ticks(1)
	follower.data.erase("hit_die")
	follower.hp = 1.0
	check(HitDice.total(follower) == 0 and HitDice.short_rest(follower) == 0.0, "no Hit Dice without a class")
	Events.hit_dice_rolled.disconnect(listen)
	arena.queue_free()


func _test_luck() -> void:
	section("Luck")
	get_tree().paused = false
	var sheet := _paladin(2)
	sheet.luck = 3
	check(CharacterSheet.from_dict(sheet.to_dict()).luck == 3 and CharacterSheet.from_dict({"name": "X", "luck": 9}).luck == Luck.MOST, "Luck is kept on the sheet, 5 at most")
	var arena := _arena()
	var hero := _hero_of(arena, "Tiriande Human")
	await ticks(2)
	check(Luck.has_luck(hero) and Luck.points(hero) == 0, "every hero has Luck, starting at 0")
	Luck.blow_result(hero, Fighter.Result.BLOCKED)
	check(Luck.points(hero) == 1, "a blow turned aside: 1 Luck")
	Luck.blow_result(hero, Fighter.Result.DODGED)
	check(Luck.points(hero) == 1, "once a round")
	Luck.blow_result(hero, Fighter.Result.HIT)
	hero.war_waits["luck"] = 0.0
	check(Luck.points(hero) == 1, "a blow that lands gives none")
	hero.luck_box["luck"] = 5
	Luck.blow_result(hero, Fighter.Result.PARRIED)
	check(Luck.points(hero) >= 1 and Luck.points(hero) <= 4, "over 5, it rolls over to a d4")
	# Conditions: a failed save. Luck halves one that stops you acting.
	hero.luck_box["luck"] = 2
	hero.war_waits["luck"] = 0.0
	hero.add_effect("held", 4.0)
	check(is_equal_approx(float(hero.effects.held), 2.0) and Luck.points(hero) == 2, "held: 1 Luck spent to halve it, and 1 back for the failed save")
	hero.war_waits["luck"] = 0.0
	hero.add_effect("bleed", 4.0)
	check(is_equal_approx(float(hero.effects.bleed), 4.0) and Luck.points(hero) == 3, "bleeding isn't halved, but it's a failed save")
	hero.war_waits["luck"] = 0.0
	hero.add_effect("shield_up", 4.0)
	check(Luck.points(hero) == 3, "a buff is no save")
	# Touch of Luck.
	hero.data.talents = ["touch_of_luck"]
	hero.war_waits["luck"] = 0.0
	hero.luck_box["luck"] = 0
	Luck.blow_result(hero, Fighter.Result.BLOCKED)
	check(Luck.points(hero) == 2, "Touch of Luck: 2 from a failure")
	hero.luck_box["luck"] = 5
	hero.war_waits["luck"] = 0.0
	Luck.blow_result(hero, Fighter.Result.BLOCKED)
	check(Luck.points(hero) >= 2 and Luck.points(hero) <= 5, "and a d4 + 1 when it rolls over")
	# Physical Fortitude: Luck every round under a condition.
	hero.data.talents = ["physical_fortitude"]
	hero.luck_box["luck"] = 0
	hero.effects["slowed"] = 10.0
	Luck.tick(hero)
	Luck.tick(hero)
	check(Luck.points(hero) == 1, "Physical Fortitude: a point a round under a condition")
	hero.effects.erase("slowed")
	# Lucky Break: once between short rests, a point more.
	var orc := _hero_of(arena, "Blackjack", Vector3(3, 0, 0))
	await ticks(1)
	Luck.blow_result(orc, Fighter.Result.BLOCKED)
	orc.war_waits["luck"] = 0.0
	Luck.blow_result(orc, Fighter.Result.BLOCKED)
	check(Luck.points(orc) == 3, "Lucky Break: one more, once")
	Luck.short_rest(orc)
	orc.war_waits["luck"] = 0.0
	Luck.blow_result(orc, Fighter.Result.BLOCKED)
	check(Luck.points(orc) == 5, "back at a short rest")
	# Checks: spent by itself, only when it could save the roll.
	var party: Array[CharacterSheet] = [_of("Tiriande Human"), _of("Tiriande Human"), _of("Blackjack")]
	for k in party.size():
		party[k].name = "Lucky %d" % k
	Run.start_party(party, 7)
	var j := Journey.out_to("barrow", 5)
	Run.journey = j
	Run.party[0].luck = 5
	var r := await j.hero_test(0, "STR (Athletics)", 99)
	check(not r[0] and int(Run.party[0].luck) == 5, "not spent on a check it can't save")
	var per := Luck.most_per(Run.party[0].data)
	var saved := 0
	var spent_any := false
	for k in 40:
		Run.party[0].luck = 5
		var res := await j.hero_test(0, "STR (Athletics)", 14)
		if int(Run.party[0].luck) < 5:
			spent_any = true
			if res[0]:
				saved += 1
	check(spent_any and saved > 0, "spent on a check it could save, and it saves some")
	Run.party[1].luck = 0
	Run.party[0].data.talents = ["bountiful_luck"]
	var lent := false
	for k in 40:
		Run.party[0].luck = 5
		await j.hero_test(1, "STR (Athletics)", 14)
		lent = lent or int(Run.party[0].luck) < 5
	check(lent, "Bountiful Luck: theirs saves a friend's check")
	Run.party[2].luck = 0
	Run.party[2].erase("lucky_break")
	await j.hero_test(2, "STR (Athletics)", 99)
	check(int(Run.party[2].luck) == 1 and Run.party[2].has("lucky_break"), "Lucky Break on a failed check")
	Run.rest()
	check(not Run.party[2].has("lucky_break") and int(Run.party[2].luck) == 1, "camp gives Lucky Break back, and Luck stays")
	arena.queue_free()


func _test_grapple() -> void:
	section("grappling")
	get_tree().paused = false
	var plain := HeroKits.buttons(_paladin(2), null)
	var bear := HeroKits.buttons(_of("Grizzled Ursus", 2), null)
	check("grapple" in plain.book and not "grapple" in plain.abilities, "everyone knows Grapple; it waits in the book for most")
	check("grapple" in bear.abilities, "on the bar by itself for a Bear Hug")
	var arena := _arena()
	var hero := _hero_of(arena, "Tiriande Human")
	var foe := _dummy(arena, Vector3(0, 0, -1.5))
	await ticks(2)
	hero.look_at(foe.global_position, Vector3.UP)
	hero.rotation.x = 0.0
	hero.target = foe
	check(Grapple.press(hero) == "" and Grapple.grappled(foe) and foe.held_by == hero, "Grapple: the foe in front is held")
	var left := float(foe.effects.grabbed)
	check(left > 0.0 and left <= Grapple.HOLD + 0.01, "for 3s, as its standing allows")
	foe.begin_attack(false)
	check(foe.attack == null or foe.state != Fighter.State.WINDUP, "held, it can't swing")
	check(not foe.use_ability("war_cry"), "nor use a move")
	hero.data.athletics = 0
	check(is_zero_approx(Grapple.speed(hero)), "the one holding stands still without Trained Athletics")
	hero.data.athletics = 1
	check(is_equal_approx(Grapple.speed(hero), Grapple.DRAG), "with it, they drag it at half pace")
	var other := _dummy(arena, Vector3(2, 0, 0))
	await ticks(1)
	hero.take_damage(5.0, other, "Slash")
	check(Grapple.grappled(foe), "a light blow on the holder doesn't shake it loose")
	check(Grapple.press(hero) == "" and not Grapple.grappled(foe), "pressed again: let go")
	check(Grapple.press(hero) == "Not yet", "once every 6s")
	hero.war_waits["grapple"] = 0.0
	Grapple.press(hero)
	hero.stagger(0.5)
	await ticks(2)
	check(not Grapple.grappled(foe), "a stagger shakes it loose")
	# Nothing to hold: a Nemesis, an ooze.
	foe.data["nemesis"] = true
	hero.war_waits["grapple"] = 0.0
	check(Grapple.press(hero) == "Nothing to get hold of" and not Grapple.grappled(foe), "no grappling a Nemesis")
	foe.data.erase("nemesis")
	# Bear Hug: a squeeze, and longer.
	var ursus := _hero_of(arena, "Grizzled Ursus", Vector3(6, 0, 0))
	var prey := _dummy(arena, Vector3(6, 0, -1.5))
	await ticks(2)
	ursus.look_at(prey.global_position, Vector3.UP)
	ursus.rotation.x = 0.0
	ursus.target = prey
	var hp := prey.hp
	Grapple.press(ursus)
	check(prey.hp < hp and float(prey.effects.grabbed) > Grapple.HOLD, "Bear Hug: a squeeze, held half as long again")
	# Hand-to-Hand: it crushes what it holds.
	ursus.data.talents = ["hand_to_hand"]
	hp = prey.hp
	for k in 70:
		Grapple.tick(ursus, 1.0 / 60.0)
	check(prey.hp < hp, "Hand-to-Hand: STR in Crush each second to the foe held")
	arena.queue_free()


func _test_mana_on_screen() -> void:
	section("mana dice on screen")
	get_tree().paused = false
	var arena := _arena()
	var hero := Fighter.spawn("warrior", HeroKits.fighter_data(_wizard(1)), Fighter.Faction.PARTY)
	arena.add_child(hero)
	await ticks(2)
	var heard: Array = []
	var listen := func(caster: Node3D, roll: Dictionary) -> void: heard.append([caster, roll])
	Events.mana_rolled.connect(listen)
	var ready := Spells.ready_dice(hero)
	var cantrip := ""
	for id: String in Spells.DIVINE:
		if int(Spells.DIVINE[id].get("level", 0)) >= 1 and Spells.cost(id) >= 1 and String(Spells.DIVINE[id].get("colour", "")).contains("Red") and not Spells.DIVINE[id].get("camp", false) and not Spells.DIVINE[id].get("calm", false):
			cantrip = id
			break
	hero.mana_sides = 6
	var problem := Spells.cast(hero, cantrip)
	check(problem.is_empty() and heard.size() == 1 and heard[0][0] == hero, "casting %s rolls its mana dice for the screen" % cantrip)
	var roll: Dictionary = heard[0][1] if not heard.is_empty() else {}
	check(roll.get("what", "") == Spells.spell_name(cantrip) and Array(roll.get("rolls", [])).size() == Spells.cost(cantrip) and int(roll.get("sides", 0)) == 6, "named, with a face for each die")
	check(int(roll.get("ready", -1)) == Spells.ready_dice(hero) and Spells.ready_dice(hero) < ready, "and what's left Ready")
	heard.clear()
	hero.mana_tapped = 0
	hero.mana_sides = 1  # every die a 1
	Spells.spend(hero, 1)
	check(heard.size() == 1 and int(heard[0][1].soured) == 1 and int(heard[0][1].corrupt) == 1 and heard[0][1].what == "Mana", "a 1 turns Corrupt, and it's said")
	heard.clear()
	Spells.spend(hero, 1)
	check(heard.size() == 1 and Array(heard[0][1].burns).size() == 1, "a Corrupt die that burns is said too")
	# The HUD: the caster's own pane shows the dice and says so.
	var hud := Hud.new()
	var pc := PlayerController.new()
	pc.fighter = hero
	hud.player = pc
	hud._on_mana(hero, {"what": "Fire Bolt", "rolls": [3, 1], "sides": 6, "total": 4, "soured": 1, "corrupt": 1, "ready": 2, "burns": [12]})
	check(hud._mana_time > 0.0 and Array(hud._mana.rolls) == [3, 1], "the caster's HUD puts the dice at the top")
	check(hud._toasts.size() == 3 and hud._toasts[1].text.contains("Corrupt") and hud._toasts[2].text.contains("Mana Burn"), "with a line for the spend, the Corrupt die and the burn")
	Events.mana_rolled.disconnect(listen)
	hud.free()
	pc.free()
	arena.queue_free()


func _test_more_talents_duel() -> void:
	section("the second batch of Talents, in a fight")
	get_tree().paused = false
	var arena := _arena()
	var data := HeroKits.fighter_data(_paladin(1))
	data.talents = ["physical_fortitude", "spiritual_fortitude", "resilience:CON", "critical_training", "heavy_weapon_mastery", "opportunist",
		"sentry:STR", "vanguard_tactics", "dual_wielder:DEX", "hand_to_hand", "mage_slayer:STR", "drill_routine", "horizon_walker", "aware",
		"covert", "comrade", "spell_duelist", "spell_sniper:WIS", "actor", "personality_mimic"]
	data.str_value = 3
	data.treats = 2
	data.treat_hp = 4
	var hero := Fighter.spawn("warrior", data, Fighter.Faction.PARTY)
	arena.add_child(hero)
	hero.global_position = Vector3(0, 0.02, 0)
	var friend := Fighter.spawn("warrior", HeroKits.fighter_data(_paladin(1)), Fighter.Faction.PARTY)
	arena.add_child(friend)
	friend.global_position = Vector3(1.5, 0.02, 0)
	var orc := _dummy(arena, Vector3(0, 0, -1.8))
	await ticks(2)
	# Fortitudes and Resilience
	hero.add_effect("slowed", 3.0)
	check(not hero.has_effect("slowed"), "Physical Fortitude: a slow shrugged off")
	hero.add_effect("rooted", 2.0)
	check(is_equal_approx(float(hero.effects.get("rooted", 0.0)), 2.0 * Talents.RESILIENT), "once a minute; then Resilience (CON) cuts a body condition by a quarter")
	hero.effects.erase("rooted")
	hero.add_effect("frightened", 2.0)
	check(is_equal_approx(float(hero.effects.frightened), 2.0), "but not one of the mind")
	hero.effects.erase("frightened")
	MonsterMoves.hold(hero, null, 2.0, "chained")
	check(not hero.has_effect("grabbed"), "Spiritual Fortitude: chains of light shrugged off")
	check(Talents.knockback(hero) == 0.5, "and blows push you half as far")
	# Criticals
	check(is_equal_approx(Talents.crit_chance(hero), Talents.CRIT_TRAINED) and Talents.crit_chance(friend) == 0.0, "Critical Training: one in twenty")
	hero.gear_tags.heavy_weapon = true
	Talents.critical(hero)
	check(hero.has_effect("follow_through"), "Heavy Weapon Mastery: a critical, and the next swing comes quick")
	hero.state = Fighter.State.FREE
	hero.ranged_mode = false
	hero.begin_attack(false)
	var quick := hero.attack.windup
	hero.state = Fighter.State.FREE
	hero.begin_attack(false)
	check(quick < hero.attack.windup * 0.7 and not hero.has_effect("follow_through"), "twice as fast, once (%.2f to %.2f)" % [quick, hero.attack.windup])
	hero.state = Fighter.State.FREE
	var heavy := Attack.from_weapon(hero.weapon, Dir.TOP, true)
	heavy.type = "Slash"
	orc.data = orc.data.duplicate(true)
	orc.data.resists = ["Slash"]
	Talents.extra(hero, orc, heavy, 10.0)
	check(Talents.pierces(hero, "Slash"), "and a heavy blow goes through resistance")
	hero.effects.erase("mastered")
	Talents.extra(hero, orc, heavy, 10.0)
	check(not Talents.pierces(hero, "Slash"), "every few seconds, not every blow")
	# Openings
	var swing := Attack.from_weapon(hero.weapon, Dir.TOP, false)
	swing.type = "Crush"
	orc.target = friend
	orc.state = Fighter.State.WINDUP
	var hit := Talents.extra(hero, orc, swing, 10.0)
	check(hit >= 10.0 + Rulebook.TRAINED * HeroKits.HP_SCALE and orc.has_effect("slowed") and orc.has_effect("rooted"), "Vanguard Tactics and Sentry: a foe swinging at a friend is open")
	orc.state = Fighter.State.FREE
	orc.effects.erase("comraded")
	orc.state = Fighter.State.STAGGER
	check(is_equal_approx(Talents.extra(hero, orc, swing, 10.0), 10.0 * Talents.OPPORTUNIST), "Opportunist: more on a staggered foe")
	orc.state = Fighter.State.FREE
	check(is_equal_approx(Talents.extra(friend, orc, swing, 10.0), 10.0 * Talents.COMRADE), "Comrade: the friend's next blow lands harder")
	check(is_equal_approx(Talents.extra(friend, orc, swing, 10.0), 10.0), "once")
	orc.effects.erase("comraded")
	var witch := Fighter.spawn("zombie", Enemies.data("zombie"), Fighter.Faction.DENIZEN)
	arena.add_child(witch)
	witch.global_position = Vector3(3, 0.02, -2)
	await ticks(1)
	check(Talents.casts(witch) and not Talents.casts(orc), "a zombie's Grab is a move with a wind-up; an orc has none")
	check(Talents.extra(hero, witch, swing, 10.0) > 10.0, "Mage Slayer: a little more on anything that casts")
	witch.state = Fighter.State.CAST
	Talents.landed(hero, witch, swing)
	check(witch.state == Fighter.State.STAGGER, "and any blow spoils its wind-up")
	witch.retire()
	# Dual Wielder, Hand-to-Hand
	check(Talents.twin(hero) == Talents.TWIN and Talents.twin(friend) == 1.0, "Dual Wielder: the off hand half as strong again")
	var zombie := Fighter.spawn("zombie", Enemies.data("zombie"), Fighter.Faction.DENIZEN)
	arena.add_child(zombie)
	zombie.global_position = Vector3(0, 0.02, 1.2)
	await ticks(1)
	hero.effects.erase("grabbed")
	hero.war_waits.erase("physical_fortitude")
	hero.war_waits["physical_fortitude"] = 999.0
	MonsterMoves.hold(hero, zombie, 3.0, "grabbed")
	var zhp := zombie.hp
	for i in 70:
		MonsterMoves.tick_hold(hero, 1.0 / 60.0)
	check(hero.hold_kind == "grabbed" and zombie.hp < zhp, "Hand-to-Hand: whatever holds you takes Crush")
	var left: float = hero.effects.grabbed
	MonsterMoves.struggle(hero)
	check(left - float(hero.effects.get("grabbed", 0.0)) >= 2.0 * MonsterMoves.STRUGGLE - 0.01, "and you wriggle twice as hard")
	MonsterMoves.release(hero)
	zombie.retire()
	# Horizon Walker, Drill Routine, Aware, Covert
	hero.exhaustion = 1.0
	friend.exhaustion = 1.0
	check(hero.strain() == 0.0 and friend.strain() == 1.0, "Horizon Walker: the first point of Exhaustion doesn't touch you")
	check(Talents.road_spared([{"alive": true, "data": {"talents": ["horizon_walker"]}}]) == 1.0 and Talents.road_spared([{"alive": true, "data": {}}]) == 0.0, "and the road tires the party a point less")
	hero.exhaustion = 3.0
	Talents.secured(hero)
	var once := hero.exhaustion
	Talents.secured(hero)
	check(once == 2.0 and hero.exhaustion == 2.0, "Drill Routine: a point off at a secured place, once between camps")
	Talents.fight_starts([hero, friend])
	check(hero.has_effect("vanish") and not friend.has_effect("vanish"), "Covert: a smoke pellet as the fight breaks out")
	# Spells
	check(Talents.shot_reach(hero, 18.0) == 36.0 + Talents.SNIPER_REACH and Talents.shot_reach(friend, 18.0) == 18.0, "Spell Duelist and Sniper: spells reach further")
	check(Talents.as_cast(hero, {"range": 2.2}).range == Talents.SPELL_TOUCH and Talents.as_cast(hero, {"range": 9.0}).range == 9.0, "and touch spells reach 4.5m")
	# Talk
	check(Talents.parley_mult(hero, "goblin", true) == Talents.ACTOR * Talents.MIMIC_OWN_TONGUE and Talents.parley_mult(hero, "bandit", false) == Talents.MIMIC,
		"Actor and Personality Mimic: good answers land better")
	# Chef
	hero.temp_hp = 0.0
	check(Talents.eat_treat(hero).is_empty() and hero.temp_hp == 4.0 * HeroKits.HP_SCALE, "Chef: a treat for temporary HP")
	Talents.eat_treat(hero)
	check(not Talents.eat_treat(hero).is_empty(), "two a camp")
	hero.retire()
	friend.retire()
	orc.retire()


# --- Buttons, at a rest ---

func _test_buttons_sheet() -> void:
	section("buttons on the sheet")
	var sheet := _fighter(5)
	var plain := HeroKits.fighter_moves(sheet)
	check(plain.specials.size() == 2 and plain.abilities.size() <= HeroKits.BAR and Array(plain.book) == ["trick", "grapple", "drink"], "the class's own layout to start, Trick, Grapple and Drink waiting in the book")
	var x: String = plain.specials[0]
	var first: String = plain.abilities[0]
	var known: Array = Array(plain.specials) + Array(plain.abilities)
	var bar: Array = [x] + Array(plain.abilities).slice(1)
	sheet.layout = {"x": first, "y": plain.specials[1], "bar": bar, "seen": known}
	var moved := HeroKits.fighter_moves(sheet)
	check(moved.specials[0] == first and moved.abilities[0] == x, "a swap: X and D-Up trade")
	bar[1] = ""
	sheet.layout.bar = bar
	moved = HeroKits.fighter_moves(sheet)
	check(moved.abilities[1] == "" and Array(moved.book) == [plain.abilities[1], "trick", "grapple", "drink"], "a button left empty: its move waits in the book")
	sheet.layout.seen = known.filter(func(id: String) -> bool: return id != plain.abilities[1])
	moved = HeroKits.fighter_moves(sheet)
	check(moved.abilities[1] == plain.abilities[1] and Array(moved.book) == ["trick", "grapple", "drink"], "a move learned since takes the first empty button")
	sheet.layout.seen = known
	bar[1] = "forgotten_move"
	sheet.layout.bar = bar
	moved = HeroKits.fighter_moves(sheet)
	check(moved.abilities[1] == "" and not "forgotten_move" in moved.abilities, "a move no longer known leaves its button empty")
	var back := CharacterSheet.from_dict(sheet.to_dict())
	check(back.layout.bar == sheet.layout.bar and back.layout.x == first, "kept on the sheet")
	# A caster's Y is their cantrips.
	var cleric := _cleric(3)
	var moves := HeroKits.caster_moves(cleric)
	var spell: String = moves.abilities[-1]
	cleric.layout = {"x": spell, "y": "refocus", "bar": Array(moves.specials) + Array(moves.abilities).filter(func(id: String) -> bool: return id != spell), "seen": Array(moves.specials) + Array(moves.abilities)}
	var laid := HeroKits.caster_moves(cleric)
	check(laid.specials == ([spell] as Array[String]) and not "refocus" in Array(laid.book) and "refocus" in laid.abilities, "a caster's Y stays the cantrips (%s)" % str(laid.specials))
	# In a duel: an empty button does nothing, and the AI still finds a moved move.
	get_tree().paused = false
	var arena := _arena()
	var data := HeroKits.fighter_data(sheet)
	var hero := Fighter.spawn("warrior", data, Fighter.Faction.PARTY)
	arena.add_child(hero)
	await ticks(2)
	check(not hero.use_ability("") and hero.has_move(first) and hero.special_list()[0] == first, "an empty button does nothing; a moved move still works")
	hero.retire()


func _test_buttons_screen() -> void:
	section("buttons at a rest")
	Run.start_party(HeroKits.fill_party(_fighter(5)), 37, "barrow", true)
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.enter_town()
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	var before: Dictionary = main._moves_of(0)
	main._on_camped()
	await ticks(1)
	var menu: MenuScreen = main._pause_menu
	var entry: Array = menu.buttons.filter(func(b: Array) -> bool: return str(b[0]) == "Buttons")
	check(menu.heading == "The camp" and entry.size() == 1, "a camp offers Buttons")
	entry[0][1].call()
	await ticks(1)
	check(main._pause_menu.heading == "Buttons" and str(main._pause_menu.buttons[0][0]) == Run.party[0].data.name, "whose")
	main._pause_menu.buttons[0][1].call()
	await ticks(1)
	check(main._pause_menu.heading.begins_with("Buttons: ") and str(main._pause_menu.buttons[0][0]).begins_with("X (Q): "), "every button, by the player's names for them")
	main._pause_menu.buttons[0][1].call()  # X
	await ticks(1)
	var swap: Array = main._pause_menu.buttons.filter(func(b: Array) -> bool: return str(b[0]).contains("swaps with D-Up"))
	check(swap.size() == 1, "what could go there, and where it comes from")
	swap[0][1].call()
	await ticks(2)
	var after: Dictionary = main._moves_of(0)
	check(after.specials[0] == before.abilities[0] and after.abilities[0] == before.specials[0], "X and D-Up swapped")
	check(main._level.heroes[0].special_list()[0] == before.abilities[0] and Run.party[0].data.abilities[0] == before.specials[0], "the hero in front of you has it now")
	check(main._pause_menu.heading.begins_with("Buttons: "), "and back to the buttons")
	main.free()


func _test_talent_swap_sheet() -> void:
	section("swapping a Talent on paper")
	var sheet := _unimproved(_paladin(3))
	var dex := sheet.score("DEX")
	var strength := sheet.score("STR")
	sheet.take_talent("slasher", "", "DEX")
	check(sheet.swap_problem(0, "impaler", "", "STR").is_empty(), "Slasher for Impaler: fine")
	sheet.swap_talent(0, "impaler", "", "STR")
	check(sheet.score("DEX") == dex and sheet.score("STR") == mini(strength + 1, 20) and sheet.talents == (["impaler:STR"] as Array[String]),
		"what Slasher raised comes off, and Impaler's goes on")
	var wizard := _unimproved(_wizard(3))
	wizard.take_talent("war_caster")
	var gains := wizard.talent_gains(wizard.talents[0])
	check(Talents.choice_of(wizard.talents[0]).contains("+") and gains.size() == 2, "War Caster keeps what it gave (%s)" % wizard.talents[0])
	check(wizard.talent_gains("war_caster").size() == 2 and wizard.talent_gains("toughness").is_empty(), "one taken before it kept that gave it all")
	var con := wizard.score("CON")
	wizard.drop_talent(0)
	check(wizard.score("CON") == con - int(gains.get("CON", 0)) and wizard.talents.is_empty(), "put aside, it comes off")
	# A Talent another one stands on.
	var quick := _unimproved(_paladin(3))
	quick.bonus["DEX"] = int(quick.bonus.get("DEX", 0)) + 14 - quick.score("DEX")
	quick.take_talent("slasher", "", "DEX")
	quick.take_talent("speedy", "", "CON")
	check(quick.score("DEX") == 15 and quick.has_talent("speedy"), "Speedy, on Slasher's DEX")
	var why := quick.swap_problem(0, "toughness")
	check(why.contains("Speedy") and why.contains("DEX 15"), "so Slasher can't go: %s" % why)
	check(quick.swap_problem(0, "slasher", "", "DEX").is_empty() and not quick.swap_problem(0, "bludgeoner", "", "STR").is_empty(), "unless DEX stays")
	# A choice changed.
	var fighter := _fighter(5)
	var k := fighter.talents.find("weapon_discipline:%s" % String(HeroKits.kit_hands(fighter).main))
	var other: String = Talents.weapons(fighter).filter(func(w: String) -> bool: return w != String(HeroKits.kit_hands(fighter).main))[0]
	check(k >= 0 and fighter.swap_problem(k, "weapon_discipline", other).is_empty(), "Weapon Discipline for another weapon")
	check(not fighter.swap_problem(k, "weapon_discipline", "Nothing").is_empty(), "but only one they can use")


func _test_talent_swap_screen() -> void:
	section("swapping a Talent at a rest")
	Run.start_party(HeroKits.fill_party(_fighter(5)), 37, "barrow", true)
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.enter_town()
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	main._on_camped()
	await ticks(1)
	var entry: Array = main._pause_menu.buttons.filter(func(b: Array) -> bool: return str(b[0]) == "Talents")
	check(entry.size() == 1, "a camp offers Talents")
	entry[0][1].call()
	await ticks(1)
	main._pause_menu.buttons[0][1].call()  # the Fighter
	await ticks(1)
	var put_aside: Array = main._pause_menu.buttons.filter(func(b: Array) -> bool: return str(b[0]).begins_with("Put aside Weapon Discipline"))
	check(put_aside.size() == 1, "their Talents, to put one aside")
	put_aside[0][1].call()
	await ticks(1)
	var durable: Array = main._pause_menu.buttons.filter(func(b: Array) -> bool: return str(b[0]).begins_with("Durable"))
	check(durable.size() == 1, "what could take its place")
	var hp: float = Run.party[0].hp
	durable[0][1].call()
	await ticks(2)
	var sheet: CharacterSheet = main._sheet_of(0)
	check(sheet.has_talent("durable") and not sheet.has_talent("weapon_discipline") and Run.party[0].swapped_at == Run.rests, "swapped")
	check(Run.party[0].hp <= hp and main._level.heroes[0].data.talents == Run.party[0].data.talents, "nobody healed by it, and the hero in front of you has it")
	check(main._pause_menu.buttons.size() == 1 and str(main._pause_menu.lines).contains("this rest"), "one a rest")
	Run.rests += 1
	main._talent_swap(0, func() -> void: pass)
	await ticks(1)
	check(main._pause_menu.buttons.size() > 1, "the next rest brings another")
	# Gear they can't use any more comes off.
	var case: Backpack = Run.party[0].case
	sheet.take_talent("quartermaster", "Wizard")
	main._refit_hero(0, sheet)
	var blade := ""
	var wizard_gear: Dictionary = Rulebook.classes().Wizard.gear
	for name: String in wizard_gear:
		if Catalog.is_weapon(wizard_gear[name]) and Catalog.catalogue_of(wizard_gear[name]) == "arsenal" and Catalog.tier(wizard_gear[name]) == 1 \
				and not Rulebook.classes().Fighter.gear.has(name) and Items.fits_slot(Items.gear(name), "main"):
			blade = name
			break
	var item := Items.gear(blade)
	case.wear(item, "main")
	check(not blade.is_empty() and case.in_slot("main") == blade, "a Quartermaster wears a Wizard's %s" % blade)
	var k := sheet.talents.find("quartermaster:Wizard")
	sheet.swap_talent(k, "toughness") if not sheet.has_talent("toughness") else sheet.swap_talent(k, "quick")
	var said: Array[String] = main._refit_hero(0, sheet)
	check(case.in_slot("main") != blade and case.holds(item) and said.size() == 1 and said[0].contains("in their pack"), "swapped out, it comes off into the pack: %s" % str(said))
	sheet = main._sheet_of(0)
	var k2 := sheet.talents.size()
	sheet.take_talent("quartermaster", "Wizard")
	main._refit_hero(0, sheet)
	case.wear(item, "main")
	var cols := case.cols
	case.cols = 0
	sheet.swap_talent(k2, "dungeon_dweller")
	said = main._refit_hero(0, sheet)
	case.cols = cols
	check(not case.holds(item) and said.size() == 1 and said[0].contains("on the floor") and main._level._piles.any(func(p: TreasurePile) -> bool: return item in p.pieces),
		"with no room in the pack, onto the floor: %s" % str(said))
	main.free()


func _test_buying_gear() -> void:
	section("buying gear at creation")
	var sheet := _rogue(1)
	var kit_wealth := sheet.wealth()
	sheet.shopped = true
	check(sheet.gear().is_empty() and sheet.wealth() == 100 + (50 if sheet.heritage == "Amber Elf" else 0), "buying your own: nothing yet, 100 gp")
	sheet.bought.assign(["Shortbow", "Shortsword", "Dagger", "Dagger"])
	check(sheet.gear().size() == 4 and sheet.wealth() == kit_wealth + _rogue(1).gear().map(func(i: String) -> int: return sheet.price(i)).reduce(func(a: int, b: int) -> int: return a + b) - 39,
		"what's bought is carried, and paid for")
	var pack := Backpack.for_hero(HeroKits.fighter_data(sheet))
	check(pack.in_slot("main") == "Shortbow" and not "caltrops" in HeroKits.fighter_data(sheet).abilities, "and worn: no Caltrops bought, no Caltrops")
	var back := CharacterSheet.from_dict(sheet.to_dict())
	check(back.shopped and back.bought == sheet.bought, "kept on the sheet")
	sheet.job = "Wizard"
	sheet.tidy()
	check(not "Shortbow" in sheet.bought and not "Shortsword" in sheet.bought, "another class: what it can't buy goes back")
	# The screen.
	var made: Array = []
	var creator := CreatorScreen.open(Callable())
	creator.created.connect(func(s: CharacterSheet) -> void: made.append(s))
	add_child(creator)
	await ticks(1)
	creator.sheet = _rogue(1)
	creator.sheet.shopped = true
	creator.finish()
	await ticks(1)
	check(is_instance_valid(creator._shop) and creator._shop.heading == "Buy your gear" and made.is_empty(), "Finish opens the shop")
	var buy: Array = creator._shop.buttons.filter(func(b: Array) -> bool: return str(b[0]).begins_with("Buy Shortbow"))
	check(buy.size() == 1, "the class's Simple gear, with prices")
	buy[0][1].call()
	await ticks(2)
	check(creator.sheet.bought == (["Shortbow"] as Array[String]) and creator._shop.buttons.any(func(b: Array) -> bool: return str(b[0]).begins_with("Put back Shortbow")), "bought, and it can go back")
	check(not creator._shop.buttons.any(func(b: Array) -> bool: return str(b[0]).begins_with("Buy") and creator.sheet.price(str(b[0]).trim_prefix("Buy ").get_slice(" (", 0)) > creator.sheet.wealth()),
		"only what's affordable")
	creator._shop.buttons[-1][1].call()  # Done
	await ticks(1)
	check(made.size() == 1 and made[0].bought == (["Shortbow"] as Array[String]), "Done: the hero, with what they bought")
	creator.queue_free()


func _test_masterwork() -> void:
	section("Masterwork")
	check(Materials.DATA.size() == 11, "eleven materials")
	var light := Materials.fitting("Gambeson")
	check("Shadowsilk" in light and "Drakescale" in light and "Living Bark" in light and not "Deep-Iron" in light and not "Stormglass" in light, "Light armour takes Light materials")
	var shield := Materials.fitting("Heater Shield")
	check(shield.size() == 7 and "Stormglass" in shield and not "Windweave" in shield, "a shield takes what fits Medium")
	check(Materials.fitting("Spatha").is_empty(), "weapons wait")
	var splint := Materials.make("Splint", "Bloom-Forged")
	check(Items.name_of(splint) == "Bloom-Forged Splint" and Items.describe(splint).begins_with("Masterwork"), "named and described")
	check(Items.shape(splint).size() == 4 and Items.shape(Items.gear("Splint")).size() == 6, "Bloom-Forged: Bulky armour packs smaller")
	check(Materials.price(splint) == int(Catalog.entry("Splint").price) + 800 and Catalog.resale_item(splint) == floori(Materials.price(splint) * 0.25), "worth the piece and the material")
	# Only an Expert gets it.
	var expert := _fighter(1, "Ironclad Protector")
	expert.gear_steps.assign(["armory"])
	check(expert.proficiency().armory == 3 and _fighter(1).proficiency().armory == 1, "Ironclad Protector and a gear step: Expert Armory")
	var plain := {"main": "Spatha", "off": "", "worn": ["Gambeson"], "materials": {}}
	var drake := {"main": "Spatha", "off": "", "worn": ["Gambeson"], "materials": {"Gambeson": "Drakescale"}}
	var gain: float = HeroKits.worn_numbers(expert, drake).armor - HeroKits.worn_numbers(expert, plain).armor
	check(is_equal_approx(gain, HeroKits.ARMOUR_PER_DEFENSE) and HeroKits.worn_numbers(expert, drake).tags.materials == (["Drakescale"] as Array[String]), "+1 AR, and the property")
	check(HeroKits.worn_numbers(_fighter(1), drake).armor == HeroKits.worn_numbers(_fighter(1), plain).armor
		and HeroKits.worn_numbers(_fighter(1), drake).tags.materials.is_empty(), "without Expert, the plain piece")
	var pack := Backpack.new()
	pack.wear(Materials.make("Gambeson", "Drakescale"), "body")
	check(pack.hands().materials == {"Gambeson": "Drakescale"}, "the pack knows what it's made of")
	# The properties, in a fight.
	get_tree().paused = false
	var arena := _arena()
	var hero := Fighter.spawn("warrior", HeroKits.fighter_data(expert), Fighter.Faction.PARTY)
	arena.add_child(hero)
	var foe := _foe(arena, "goblin_cutter", Vector3(0, 0, 3))
	await ticks(2)
	var hurt := func(type: String) -> float:
		hero.hp = hero.max_hp
		hero.take_damage(40.0, null, type)
		return hero.max_hp - hero.hp
	var heat: float = hurt.call("Heat")
	hero.put_on({"tags": {"materials": ["Drakescale"]}})
	check(is_equal_approx(hurt.call("Heat"), heat * 0.5), "Drakescale: Heat halved")
	var crush: float = hurt.call("Crush")
	hero.put_on({"tags": {"materials": ["Deep-Iron"]}})
	check(absf(crush - hurt.call("Crush") - HeroKits.HP_SCALE) < 0.5, "Deep-Iron: DR 1 off a blow")
	hero.put_on({"tags": {"materials": ["Stormglass"]}})
	var before := foe.hp
	Materials.struck(hero, foe, Attack.new())
	check(foe.hp < before, "Stormglass: a jolt for whoever hit them in melee")
	var shot := Attack.new()
	shot.shot = {"speed": 1.0}
	before = foe.hp
	Materials.struck(hero, foe, shot)
	check(foe.hp == before, "not for a shot")
	hero.put_on({"tags": {"materials": ["Wyrmbone", "Shadowsilk", "Windweave"]}})
	check(Materials.steady(hero) and Materials.noise(hero) == Materials.QUIET and Materials.speed(hero) > 1.0 and Materials.falls(hero, 28.0) == 0.0, "Wyrmbone, Shadowsilk, Windweave")
	hero.put_on({"tags": {"materials": ["Living Bark"]}})
	hero.hp = 10.0
	Materials.secured([hero])
	check(is_equal_approx(hero.hp, 10.0 + HeroKits.HP_SCALE), "Living Bark: HP back as the place is made safe")
	# A last hoard.
	var finds := 0
	var rng := RandomNumberGenerator.new()
	var fits := true
	for seed_value in 100:
		rng.seed = seed_value + 1
		var piece := Materials.hoard_find(rng, ["Fighter", "Rogue"])
		if not piece.is_empty():
			finds += 1
			fits = fits and Materials.material_of(piece) in Materials.fitting(piece.name) and Catalog.tier(Catalog.entry(piece.name)) <= 2
	check(finds > 5 and finds < 40 and fits, "now and then, a masterwork piece in the last hoard (%d in 100)" % finds)
	arena.queue_free()


func _test_rolled_damage() -> void:
	section("rolled damage, each way by the weapon, and the card that shows it")
	check(Weapons.profile_of("1d10 Slash or Pierce") == {"profile": "blade", "types": ["Slash", "Pierce"] as Array[String]}, "a blade that cuts and stabs: even all round")
	check(Array(Weapons.profile_of("1d6 Pierce or Slash").types) == ["Pierce", "Slash"], "the types in the order the weapon gives them")
	check(Weapons.profile_of("1d8 Crush").profile == "crush" and Weapons.profile_of("2d4 Rend").profile == "slash" and Weapons.profile_of("—").is_empty(), "a head crushes, a flail rends like an edge, a bomb has no profile")
	var sheet := _fighter(1)
	var arena := _arena()
	var hero := Fighter.spawn("warrior", HeroKits.fighter_data(sheet), Fighter.Faction.PARTY)
	arena.add_child(hero)
	await ticks(2)
	var pack := Backpack.new()
	pack.wear(Items.gear("Mace"), "main")
	hero.pack = pack
	Thrown.redress(hero)
	check(hero.hand.get("profile", "") == "crush", "a mace in hand: a crushing head")
	var chop := Attack.from_weapon(hero.weapon, Dir.TOP, false, hero.hand)
	var thrust := Attack.from_weapon(hero.weapon, Dir.LOW, false, hero.hand)
	check(chop.type == "Crush" and is_equal_approx(thrust.damage / chop.damage, 0.3 / 1.2), "strong from above, barely anything low: %.1f and %.1f" % [chop.damage, thrust.damage])
	var spatha := Backpack.new()
	spatha.wear(Items.gear("Spatha"), "main")
	hero.pack = spatha
	Thrown.redress(hero)
	var low := Attack.from_weapon(hero.weapon, Dir.LOW, false, hero.hand)
	check(Attack.from_weapon(hero.weapon, Dir.RIGHT, false, hero.hand).type == "Slash" and low.type == Weapons.profile_of(String(Catalog.entry("Spatha").damage)).types[-1], "a sword cuts from the side and stabs low (%s)" % low.type)
	# The card's ranges are the swing's: no roll gives the middle, and the ends are the spread.
	var orc := Fighter.spawn("orc_raider", Enemies.data("orc_raider"), Fighter.Faction.DENIZEN)
	arena.add_child(orc)
	orc.position = Vector3(0, 0, -6)
	await ticks(1)
	hero.target = orc  # locked on, so the swing goes the way it's asked
	var card := ItemCards.card(spatha.worn.main, sheet.proficiency(), hero)
	var dagger := ItemCards.card(Items.gear("Dagger"), sheet.proficiency(), hero)
	ItemCards.compare(dagger, card)
	check(dagger.blows.size() == card.blows.size() and dagger.blows.all(func(r: Dictionary) -> bool: return r.has("light_delta") and r.has("heavy_delta"))
		and int(dagger.blows[0].heavy_delta) == roundi((dagger.blows[0].heavy[0] + dagger.blows[0].heavy[1]) / 2.0 - (card.blows[0].heavy[0] + card.blows[0].heavy[1]) / 2.0),
		"a weapon against the one in hand: each way's change, light and heavy, from the middle of its range (%s)" % [dagger.blows[0]])
	var wrong: Array[String] = []
	for row: Dictionary in card.blows:
		for heavy: bool in [false, true]:
			hero.attack = null
			hero.state = Fighter.State.FREE
			hero.exhausted = false
			hero.stamina = hero.max_stamina
			hero._chain = 0
			hero.guard = int(row.dir)
			hero.begin_attack(heavy)
			var shown: Array = row.heavy if heavy else row.light
			var middle := hero.attack.damage
			var spread := (middle - hero.style_damage * hero.vigour()) * Weapons.SPREAD
			if absi(int(shown[0]) - roundi(middle - spread)) > 0 or absi(int(shown[1]) - roundi(middle + spread)) > 0 or hero.attack.type != row.type:
				wrong.append("%s %s: card %s, swing %.1f %s" % [row.name, "heavy" if heavy else "light", shown, middle, hero.attack.type])
	check(card.blows.size() == 3 and wrong.is_empty(), "the card's damage is the swing's, each way: %s" % [wrong])
	var dice := false
	for st: Array in card.stats:
		dice = dice or RegEx.create_from_string("\\d+d\\d+").search(String(st[0])) != null
	check(not dice, "no dice on the card %s" % [card.stats])
	# Rolling: within the spread, and not all the same.
	Weapons.rolling = true
	var seen := {}
	var outside := 0
	for i in 60:
		hero.attack = null
		hero.state = Fighter.State.FREE
		hero.stamina = hero.max_stamina
		hero._chain = 0
		hero.guard = Dir.RIGHT
		hero.begin_attack(false)
		var d := hero.attack.damage
		var row: Dictionary = card.blows[1]
		if roundi(d) < int(row.light[0]) or roundi(d) > int(row.light[1]):
			outside += 1
		seen[roundi(d)] = true
	Weapons.rolling = false
	check(outside == 0 and seen.size() >= 4, "every blow lands in the card's range, and they vary (%d different, %d outside)" % [seen.size(), outside])
	# The number that rises off a hit is what it took off, and it's the hitter's.
	var heard: Array = []
	var listen := func(by: Node3D, on: Node3D, amount: float, heavy: bool) -> void: heard.append([by, on, amount, heavy])
	Events.damage_dealt.connect(listen)
	var before := orc.hp
	orc.take_damage(20.0, hero, "Slash")
	Events.damage_dealt.disconnect(listen)
	check(heard.size() == 1 and heard[0][0] == hero and heard[0][1] == orc and is_equal_approx(float(heard[0][2]), before - orc.hp), "a hit tells what it took off, after armour: %s" % [heard])
	# A minion drops to any solid blow, but the number is still the blow's.
	var goblin := Fighter.spawn("goblin_cutter", Enemies.data("goblin_cutter"), Fighter.Faction.DENIZEN)
	arena.add_child(goblin)
	goblin.position = Vector3(3, 0, -6)
	await ticks(1)
	heard.clear()
	Events.damage_dealt.connect(listen)
	var blow := Attack.from_weapon(hero.weapon, Dir.RIGHT, false, hero.hand)
	blow.damage = 20.0
	var minion: bool = goblin.data.get("minion", false)
	goblin.receive_attack(hero, blow)
	Events.damage_dealt.disconnect(listen)
	check(minion and not goblin.is_up() and heard.size() == 1 and float(heard[0][2]) <= 20.0 and float(heard[0][2]) > 5.0, "a minion falls to it, and the number is the blow's own: %s" % [heard])
	goblin.retire()
	orc.retire()
	hero.retire()
	arena.free()


func _test_item_cards() -> void:
	section("Item cards in the backpack")
	var pieces: Array[Dictionary] = []
	for name: String in ["Spatha", "Heater Shield", "Round Shield", "Ringmail", "Leather Jack", "Shortbow", "Light Crossbow", "Javelin",
			"Quarterstaff", "Yew Wand", "Dagger", "Mace", "Arrow quiver", "Basic Holy Symbol", "Healer's Satchel", "Oath Tabard",
			"Thieves' Tools", "Caltrops", "Raw Meat"]:
		pieces.append(Items.gear(name))
	pieces.append_array([Enchants.make("Spatha", "flaming"), Enchants.worn_item("Helm of the Watch"), Materials.make("Leather Jack", "Shadowsilk"),
		{"kind": "torch"}, {"kind": "oil"}, {"kind": "lantern"}, Rituals.scroll("alarm_ward"), Rituals.book("alarm_ward"),
		Alchemy.material("Cold", "Low"), Alchemy.material("Body", "Junk"), Alchemy.potion("minor_healing"), {"kind": "kit", "name": Alchemy.KIT}])
	for type: String in Items.TREASURE_SHAPE:
		pieces.append(Items.treasure(["a find", type, "Good"]))
	var blank: Array[String] = []
	var no_model: Array[String] = []
	for item in pieces:
		var c := ItemCards.card(item)
		if String(c.name) == "" or String(c.grade[0]) == "" or String(c.kind) == "" or c.uses.is_empty() and c.text == "":
			blank.append(Items.name_of(item))
		var model := ItemModel.build(item)
		if not model.get_children().any(func(n: Node) -> bool: return n is MeshInstance3D):
			no_model.append(Items.name_of(item))
		model.free()
	check(blank.is_empty(), "every kind of item has a card: grade, name, kind and something to say %s" % [blank])
	check(no_model.is_empty(), "and a model to turn in its picture %s" % [no_model])
	var spatha := ItemCards.card(Items.gear("Spatha"))
	check(spatha.kind.begins_with("Weapon") and spatha.stats[0][1] == "RANGE" and spatha.uses[0].begins_with("Worn: Main hand"), "a weapon: its range first, and where it's worn")
	check(ItemCards.card(Enchants.make("Spatha", "flaming")).grade[0] == "ADVANCED ENCHANTMENT" and "Magical" in ItemCards.card(Enchants.make("Spatha", "flaming")).tags, "an enchantment: its tier, and Magical")
	var hero: CharacterSheet = HeroKits.companions()[0]
	var helm := ItemCards.card(Enchants.worn_item("Helm of the Watch"), hero.proficiency())
	check(hero.level < 3 and helm.badge[0] == "Needs level 3", "a worn item above the hero's level says so: %s" % [helm.badge])
	var was: Array[String] = Run.buyers.duplicate()
	Run.buyers.assign(["hearthroot_granges", "saltway_company"])
	var flora := ItemCards.card(Items.treasure(["herbs", "Flora", "Good"]))
	check(flora.stats[1][1] == "BEST HERE" and int(flora.stats[1][0]) == Factions.price("hearthroot_granges", Items.treasure(["herbs", "Flora", "Good"])), "treasure: the best price in this town, and who pays it")
	Run.buyers.assign(was)
	var card := ItemCard.new()
	add_child(card)
	await ticks(1)
	card.show_item(Enchants.make("Spatha", "flaming"), hero.proficiency())
	check(card.showing() and card.height() > card.height(true), "the card comes up; split screen's has no picture, so it's shorter")
	card.show_item({})
	check(not card.showing(), "and goes with nothing under the cursor")
	# Against what's worn.
	var worn := {"body": Items.gear("Leather Jack"), "main": Items.gear("Spatha")}
	check(ItemCards.worn_against(Items.gear("Ringmail"), worn) == ["body", worn.body] and ItemCards.worn_against(Items.gear("Round Shield"), worn) == ["off", {}]
		and ItemCards.worn_against(Items.treasure(["a find", "Flora", "Good"]), worn).is_empty(), "a piece is set against what's worn where it'd go; a free place, nothing; treasure, never")
	check(ItemCards.worn_against(Items.gear("Mace"), worn) == ["main", worn.main], "a weapon against the one in hand, not the empty holster it also fits")
	var rings := {"ring_1": Enchants.worn_item("Ring of Protection")} if Enchants.WORN.has("Ring of Protection") else {}
	if not rings.is_empty():
		check(ItemCards.worn_against(Enchants.worn_item("Ring of Protection"), rings)[0] == "ring_2", "a second ring goes to the free finger, so nothing to set it against")
	check(ItemCards.number("3") == 3 and ItemCards.number("3 +1") == 4 and ItemCards.number("+2") == 2 and ItemCards.number("24 m") == 24 and ItemCards.number("Reach") == null, "a card's numbers read as numbers")
	var ringmail := ItemCards.card(Items.gear("Ringmail"))
	ItemCards.compare(ringmail, ItemCards.card(Items.gear("Leather Jack")))
	var gain := int(Catalog.entry("Ringmail").ar) - int(Catalog.entry("Leather Jack").ar)
	check(ringmail.stats[0].size() == 4 and String(ringmail.stats[0][2]) == "%+d" % gain and ringmail.stats[1][2] == "was %s" % Catalog.entry("Leather Jack").armour,
		"armour against armour: %s, and the weight it was (%s)" % [ringmail.stats[0][2] if ringmail.stats[0].size() > 2 else "nothing", ringmail.stats[1]])
	var same := ItemCards.card(Items.gear("Spatha"))
	ItemCards.compare(same, ItemCards.card(Items.gear("Spatha")))
	check(same.stats.all(func(st: Array) -> bool: return st.size() == 2), "the same piece changes nothing")
	card = ItemCard.new()
	add_child(card)
	await ticks(1)
	card.show_item(Items.gear("Ringmail"), hero.proficiency(), null, ItemCards.worn_against(Items.gear("Ringmail"), worn))
	check(card.beside.showing() and String(card.beside.data.grade[0]).begins_with("WORN NOW · BODY") and card.data.uses.any(func(u: String) -> bool: return u.contains("Set against the Leather Jack")),
		"the worn piece's card comes up beside it")
	card.show_item(Items.gear("Round Shield"), hero.proficiency(), null, ItemCards.worn_against(Items.gear("Round Shield"), worn))
	check(not card.beside.showing() and card.data.uses.any(func(u: String) -> bool: return u.contains("Nothing is worn on the Off hand")), "and says so when nothing's worn there")
	card.free()
	var said := ItemCards.against_text(Items.gear("Ringmail"), worn)
	check(said.begins_with("Against the Leather Jack on the Body: Armour") and said.contains("(%+d)" % gain), "the outfitter's panel says it in words: %s" % said)


func _test_enchants() -> void:
	section("Magic items: enchantments and worn items")
	check(Enchants.WEAPON.size() == 14 and Enchants.ARMOUR.size() == 7 and Enchants.FOCUS.size() == 4, "the wiki's weapon and armour enchantments, and four for a focus")
	check(Enchants.WORN.size() == 23, "and its 23 worn items")
	var spatha := Enchants.fitting("Spatha")
	check("balanced" in spatha and "flaming" in spatha and "guarding" in spatha and "wounding" in spatha and not "returning" in spatha and not "far_flying" in spatha and not "thundering" in spatha, "a sword takes what fits a sword")
	check(Enchants.fits("Javelin", "returning") and Enchants.fits("Javelin", "far_flying") and Enchants.fits("Javelin", "venomous"), "a javelin: thrown, and a Spear")
	check(Enchants.fits("Gambeson", "featherlight") and Enchants.fits("Gambeson", "mending") and not Enchants.fits("Gambeson", "thorned") and not Enchants.fits("Gambeson", "flaming"), "Light armour takes Light armour's")
	check(Enchants.fits("Yew Wand", "potent") and Enchants.fits("Yew Wand", "mana_bound") and not Enchants.fits("Yew Wand", "blessed") and Enchants.fits("Basic Holy Symbol", "blessed"), "a focus, by its type")
	check(Enchants.fitting("Gambeson", 1).size() == 2, "Simple only, when that's all there is: Featherlight and Warded")
	var flaming := Enchants.make("Spatha", "flaming")
	check(Items.name_of(flaming) == "Flaming Spatha" and Items.describe(flaming).contains("Advanced") and Items.describe(flaming).contains("Heat"), "named and described")
	check(Enchants.price(flaming) == int(Catalog.entry("Spatha").price) + 500 and Catalog.resale_item(flaming) == floori(Enchants.price(flaming) * 0.25), "worth the piece and the enchantment")
	check(Enchants.title(Enchants.make("Gambeson", "resistant", "Cold")) == "Resistant Gambeson" and Enchants.text(Enchants.make("Gambeson", "resistant", "Cold")).contains("Cold"), "Resistant names its type")
	var both := Materials.make("Gambeson", "Drakescale")
	both["enchant"] = "warded"
	check(Enchants.title(both) == "Warded Drakescale Gambeson", "masterwork and enchanted, both")
	# Who gets it: the enchantment's tier and the piece's, in that catalogue.
	var novice := _fighter(1)
	var expert := _fighter(1, "Ironclad Protector")
	expert.gear_steps.assign(["arsenal"])
	check(Enchants.works_for(Enchants.make("Spatha", "balanced"), novice.proficiency()) and not Enchants.works_for(flaming, novice.proficiency()), "Simple works for anyone trained; Advanced needs Advanced")
	var held := Backpack.new()
	held.wear(Items.gear("Spatha"), "main")
	var plain_numbers := HeroKits.worn_numbers(novice, held.hands())
	held.worn.main = Enchants.make("Spatha", "balanced")
	var balanced_numbers := HeroKits.worn_numbers(novice, held.hands())
	check(is_equal_approx(balanced_numbers.style_damage - plain_numbers.style_damage, HeroKits.HP_SCALE) and balanced_numbers.tags.enchants.has("balanced"), "Balanced: a little more on every blow")
	held.worn.main = Enchants.make("Spatha", "guarding")
	check(HeroKits.worn_numbers(novice, held.hands()).armor > plain_numbers.armor, "Guarding: Defense")
	held.worn.main = flaming
	check(HeroKits.worn_numbers(novice, held.hands()).tags.enchants.is_empty(), "an Advanced one works as the plain piece for a Simple hand")
	# Worn items: a level, no proficiency.
	var ring := Enchants.worn_item("Ring of Protection")
	check(Items.fits_slot(ring, "ring_2") and Items.fits_slot(Enchants.worn_item("Cloak of Shadows"), "shoulders") and "shoulders" in Items.SLOTS, "worn items have their places, cloaks on the shoulders")
	var pack := Backpack.new()
	pack.proficiency = novice.proficiency()
	check(not pack.trained_for(ring) and pack.trained_for(Enchants.worn_item("Traveller's Hat")), "a level-1 hero can't use a level-3 ring")
	held.worn.ring_1 = ring
	var third := _fighter(3)
	check(HeroKits.worn_numbers(third, held.hands()).armor > HeroKits.worn_numbers(third, {"main": "Spatha", "off": "", "worn": ["Spatha"]}).armor
		and HeroKits.worn_numbers(novice, held.hands()).tags.worn_items.is_empty(), "at level 3 it works; under, it doesn't")
	held.worn.ring_2 = Enchants.worn_item("Ring of Warmth")
	check(not "Ring of Warmth" in HeroKits.worn_numbers(third, held.hands()).tags.worn_items, "the words-only ones don't pretend")
	# Finding them.
	var rng := RandomNumberGenerator.new()
	var easy := 0
	var challenging := 0
	var difficult := 0
	var sound := true
	for seed_value in 60:
		rng.seed = seed_value + 1
		easy += 0 if Enchants.hoard_find(rng, ["Fighter", "Wizard"], 4, 3).is_empty() else 1
		challenging += 0 if Enchants.hoard_find(rng, ["Fighter", "Wizard"], 6, 3).is_empty() else 1
		var found := Enchants.hoard_find(rng, ["Fighter", "Wizard"], 8, 3)
		difficult += 0 if found.is_empty() else 1
		if not found.is_empty():
			sound = sound and (Enchants.is_worn_item(String(found.name)) and int(Enchants.WORN[found.name].level) <= 3 or Enchants.fits(String(found.name), Enchants.of(found)))
	check(easy == 0 and difficult == 60 and challenging > 15 and challenging < 45 and sound, "a heart's hoard: none Easy, half Challenging, always from Difficult (%d, %d)" % [challenging, difficult])
	check(Enchants.aether(flaming) == 100 and Enchants.of(Enchants.plain(flaming)).is_empty(), "disenchanted: a fifth of the enchantment in Aether Crystals, and a plain piece")
	check(Rituals.DATA.has("disenchant_magic_item") and int(Rituals.DATA.disenchant_magic_item.level) == 2, "Disenchant Magic Item, a level-2 ritual")


func _test_enchant_fight() -> void:
	section("Magic items in a fight, and Item Powers")
	get_tree().paused = false
	var arena := _arena()
	var hero := Fighter.spawn("warrior", HeroKits.fighter_data(_fighter(1)), Fighter.Faction.PARTY)
	arena.add_child(hero)
	var foe := _foe(arena, "goblin_cutter", Vector3(0, 0, 3))
	await ticks(2)
	foe.data.minion = false
	foe.max_hp = 5000.0  # it has to live through all of this
	foe.hp = foe.max_hp
	var swing := Attack.new()
	hero.put_on({"tags": {"enchants": {"flaming": "main"}}})
	var before := foe.hp
	Enchants.struck(hero, foe, swing)
	check(foe.hp < before and not foe.has_effect("burn"), "Flaming: Heat on a hit")
	swing.heavy = true
	foe.hp = foe.max_hp
	Enchants.struck(hero, foe, swing)
	check(foe.has_effect("burn"), "and a heavy blow that lands sets it alight")
	hero.put_on({"tags": {"enchants": {"wounding": "main"}}})
	foe.hp = foe.max_hp
	Enchants.struck(hero, foe, swing)
	check(foe.has_effect("bleed"), "Wounding: it bleeds")
	hero.put_on({"tags": {"enchants": {"thorned": "body", "bulwark": "body"}, "resist": ["Cold"]}})
	foe.hp = foe.max_hp
	before = foe.hp
	Enchants.struck(foe, hero, Attack.new())
	check(foe.hp < before, "Thorned: whoever hits you in melee pays")
	var hurt := func(type: String) -> float:
		hero.hp = hero.max_hp
		hero.take_damage(40.0, null, type)
		return hero.max_hp - hero.hp
	var cold: float = hurt.call("Cold")
	var crush: float = hurt.call("Crush")
	hero.put_on({"tags": {}})
	check(is_equal_approx(cold * 2.0, hurt.call("Cold")), "Resistant: its type halved")
	check(absf(hurt.call("Crush") - crush - HeroKits.HP_SCALE) < 0.5, "Bulwark: DR 1")
	hero.put_on({"tags": {"enchants": {"featherlight": "body", "warded": "body"}, "worn_items": ["Helm of the Watch", "Boots of Striding", "Boots of the Quiet Step"]}})
	hero.add_effect("slowed", 4.0)
	check(Enchants.falls(hero, 28.0) == 0.0 and is_equal_approx(hero.effects.slowed, 3.0), "Featherlight; Warded shortens what harms you")
	check(Enchants.watchful(hero) and Enchants.speed(hero) > 1.0 and Enchants.noise(hero) < 1.0, "the Helm of the Watch, Boots of Striding and the Quiet Step")
	# Item Powers: two at level 1, each from a different item; a Rally once a place is safe.
	hero.spent = {}
	hero.put_on({"tags": {"enchants": {"mending": "body"}, "worn_items": ["Torc of Vigour", "Amulet of the Last Breath"]}})
	check(Enchants.activations(hero) == 2 and Enchants.has_powers(hero), "two activations at level 1")
	hero.hp = hero.max_hp
	hero.take_pure(hero.max_hp * 0.6)
	check(hero.hp > hero.max_hp * 0.4 + HeroKits.HP_SCALE and hero.temp_hp > 0.0 and Enchants.left(hero) == 0, "Bloodied: Mending heals and the Torc steadies, two Powers spent")
	hero.temp_hp = 0.0
	check(not Enchants.ready(hero, "Amulet of the Last Breath"), "no third: the Last Breath can't wake")
	hero.hp = hero.max_hp
	Enchants.secured([hero])
	check(Enchants.left(hero) == 1 and not Enchants.ready(hero, "mending"), "a Rally: one more, but not the same item's Long Rest power")
	hero.use_up("rally", 1.0)  # the Fighter's own Last Stand, spent
	hero.take_pure(hero.max_hp * 2.0)
	check(hero.is_up() and is_equal_approx(hero.hp, 1.0), "the Last Breath: on 1 HP instead")
	hero.spent = {}
	hero.put_on({"tags": {"enchants": {"spirit_cutting": "main"}}})
	check(foe._magical(hero), "Spirit-Cutting: magic blows")
	arena.queue_free()


func _test_enchanter() -> void:
	section("the enchanter's bench")
	var mates := HeroKits.companions()
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	Run.start_party(HeroKits.fill_party(mates[1]), 33, "fernhollow", true)
	Run.coins = 600
	main.enter_town()
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	var who := 0
	var pack: Backpack = Run.party[who].case
	var name: String = Run.party[who].data.name
	var piece := Items.gear("Spatha")
	check(pack.stow(piece), "a sword in the pack")
	main._workshops()
	await ticks(1)
	check(main._pause_menu.buttons.any(func(b: Array) -> bool: return str(b[0]) == "The enchanter's bench"), "the Workshops have an enchanter")
	main._enchanter()
	await ticks(1)
	check(main._pause_menu.buttons.any(func(b: Array) -> bool: return str(b[0]) == "Enchant %s's Spatha" % name), "enchant what's in a pack")
	main._enchant_piece(who, piece)
	await ticks(1)
	var shown: Array = main._pause_menu.buttons.map(func(b: Array) -> String: return str(b[0]))
	check(shown.any(func(s: String) -> bool: return s.begins_with("Balanced (150 coin)")), "Simple ones at their price")
	check(shown.any(func(s: String) -> bool: return s.begins_with("Flaming")) == Towns.has_district(Run.town(), "Market"), "Advanced ones only with a Market")
	main._enchant(who, piece, "balanced", 150, "")
	await ticks(1)
	check(Run.coins == 450 and not pack.holds(piece) and Run.commissions.size() == 1, "paid for, and taken in")
	Run.watch += Run.WATCHES_A_DAY * Materials.DAYS
	Run.collect_commissions()
	check(pack.items().any(func(i: Dictionary) -> bool: return Enchants.of(i) == "balanced"), "ready, and in the pack")
	# Moved: half the price, and the old piece left plain.
	var old := Enchants.make("Spatha", "flaming")
	var other := Items.gear("Javelin")
	check(pack.stow(old) and pack.stow(other), "a flaming sword and a plain javelin")
	main._move_enchant(who, old, who, other, 250)
	await ticks(1)
	check(Enchants.of(other) == "flaming" and Enchants.of(old).is_empty() and Run.coins == 200, "the fire moves into the javelin")
	check(main._magic_items().size() >= 2, "Disenchant sees the magic in the packs")
	for c in main._ui.get_children():
		if c is DiceTray:
			c.free()
	main.free()


func _test_workshops() -> void:
	section("the Workshops")
	var mates := HeroKits.companions()
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	Run.start_party(HeroKits.fill_party(mates[1]), 33, "fernhollow", true)
	Run.coins = 600
	main.enter_town()
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	var who := 0
	var pack: Backpack = Run.party[who].case
	var piece := Items.gear("Gambeson")
	check(pack.stow(piece), "a piece in the pack")
	main._workshops()
	await ticks(1)
	var name: String = Run.party[who].data.name
	check(main._pause_menu.buttons.any(func(b: Array) -> bool: return str(b[0]) == "Rebuild %s's Gambeson" % name), "the Workshops rebuild what's in a pack")
	main._commission_piece(who, piece)
	await ticks(1)
	check(main._pause_menu.buttons.any(func(b: Array) -> bool: return str(b[0]).begins_with("Drakescale (500 coin)")), "materials that fit, at their price")
	main._commission(who, piece, "Drakescale", 500)
	await ticks(1)
	check(Run.coins == 100 and not pack.holds(piece) and Run.commissions.size() == 1 and Run.commissions[0].ready == Run.day() + Materials.DAYS, "paid for, and taken in for three days")
	check(Run.collect_commissions().is_empty(), "not ready yet")
	Run.watch += Run.WATCHES_A_DAY * Materials.DAYS
	var told := Run.collect_commissions()
	check(told.size() == 1 and pack.items().any(func(i: Dictionary) -> bool: return Materials.material_of(i) == "Drakescale"), "three days on: ready, and in the pack")
	# Sent on after a hero who left first.
	var sheet := CharacterSheet.from_dict(Run.party[who].data.sheet)
	sheet.waiting.assign([Materials.make("Gambeson", "Frostlace")])
	check(CharacterSheet.from_dict(sheet.to_dict()).waiting.size() == 1, "kept on the sheet")
	Run.party[who].data.sheet = sheet.to_dict()
	Run._sent_on(who)
	check(pack.items().any(func(i: Dictionary) -> bool: return Materials.material_of(i) == "Frostlace") and Run.party[who].data.sheet.waiting.is_empty(), "and in the pack next time")
	for c in main._ui.get_children():
		if c is DiceTray:
			c.free()
	main.free()


func _test_campaign_road() -> void:
	section("the road between the towns")
	var mates := HeroKits.companions()
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	Run.start_party(HeroKits.fill_party(mates[1]), 34, "barrow", true)
	main._start_in_town()
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	check(Run.roads() == (["fernhollow", "workings"] as Array[String]), "from Harrow's Ford, roads to Thornwick and the Silver City")
	main._leave_town()
	await ticks(1)
	check(not main._pause_menu.buttons.any(func(b: Array) -> bool: return str(b[0]).begins_with("Take the road")), "not while there's no job done")
	Run.job = "done"
	Run.coins = 77
	Run.extra_supplies = 50
	main._leave_town()
	await ticks(1)
	var road: Array = main._pause_menu.buttons.filter(func(b: Array) -> bool: return str(b[0]).begins_with("Take the road to Thornwick"))
	check(road.size() == 1, "the job done: the road to Thornwick")
	road[0][1].call()
	await ticks(2)
	var j: Journey = Run.journey
	check(j != null and j.to == "fernhollow" and j.deck.size() == 3 and j.supplies == 50 and not j.home, "on the road, with the supplies bought")
	check(main._ui.get_children().any(func(c: Node) -> bool: return c is MenuScreen and c.heading == "The wagon"), "the wagon first")
	var day := Run.day()
	j.deck.clear()
	main._arrive()
	while main._level == null or not main._level is TownLevel or not main._level.ready_to_play:
		await get_tree().process_frame
	check(Run.contract == "fernhollow" and Run.job == "" and Run.settled.get("barrow", "") == "done" and Run.coins == 77 - main._carter(), "Thornwick: new work, the same purse, less the carter")
	check(Run.town() == "Thornwick" and Run.day() >= day and Run.map != null and Run.extra_supplies == 0, "its own dungeon and its own wagon to load")
	Run.job = "done"
	main._travel("barrow")
	await ticks(2)
	check(Run.journey.deck.size() == JourneyCards.LENGTH.between and Run.journey.deck.all(func(id: String) -> bool:
		return JourneyCards.DATA[id].biome in ["Grasslands", "Road"]), "the road between the towns, dealt from the Grasslands")
	Run.journey.deck.clear()
	main._arrive()
	while main._level == null or not main._level is TownLevel or not main._level.ready_to_play:
		await get_tree().process_frame
	check(Run.contract == "barrow" and Run.job == "done" and Run.settled.get("fernhollow", "") == "done", "back at Harrow's Ford: its job is still done")
	main._steward()
	await ticks(1)
	check(main._pause_menu.heading == Run.CONTRACTS.barrow.client_name, "the steward has nothing more")
	for c in main._ui.get_children():
		if c is DiceTray:
			c.free()
	main.free()


func _test_inquisitor() -> void:
	section("lifestyles: the Inquisitor (Dead Drops)")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	Run.start_party(HeroKits.fill_party(HeroKits.companions()[1]), 36, "barrow", true)
	main._start_in_town()
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	check(not Lifestyles.inquisitor(main._sheet_of(0)), "most heroes can't tap the network")
	var sheet: CharacterSheet = main._sheet_of(0)
	sheet.heritage = "Amber Elf"
	sheet.tidy()
	main._set_sheet(0, sheet)
	check(Lifestyles.inquisitor(main._sheet_of(0)) and "Dead Drops" in Heritage.IN_PLAY, "an Amber Elf's Dead Drops can")
	main._pick_life(0)
	await ticks(1)
	var ways: Array = main._pause_menu.buttons.filter(func(b: Array) -> bool: return str(b[0]).begins_with("Inquisitor"))
	check(ways.size() == 2 * Lifestyles.DROPS.size(), "serve or rob, for any of three drops")
	main._pick_life(1)
	await ticks(1)
	check(not main._pause_menu.buttons.any(func(b: Array) -> bool: return str(b[0]).begins_with("Inquisitor")), "not for a hero without it")
	main.resume()
	main._life[0] = {"id": "inquisitor", "way": "serve", "drop": "potions"}
	check(main._life_of(0).id == "inquisitor" and main._life_cost(0) == 0 and main._life_label(0).contains("serving"), "it costs nothing up front")
	# Serving: coin, and at 15 the drop.
	var dropped := false
	var paid := true
	for n in 60:
		var coins := Run.coins
		var lines: Array[String] = main._inquisitor(0, {"id": "inquisitor", "way": "serve", "drop": "potions"})
		paid = paid and Run.coins >= coins
		if lines.any(func(l: String) -> bool: return l.contains("A drop is left")):
			dropped = true
			break
	var potions: int = Run.party.reduce(func(n: int, m: Dictionary) -> int:
		return n + (m.case as Backpack).items().filter(func(i: Dictionary) -> bool: return i.kind == "potion").size(), 0)
	check(paid and dropped and potions >= 1, "serving pays, and a good Term leaves a drop: here, potions")
	# Robbing: caught sometimes, and then shut out.
	var caught := false
	for n in 200:
		main._inquisitor(0, {"id": "inquisitor", "way": "rob", "drop": "supplies"})
		if not main._term_crime.is_empty():
			caught = true
			break
	check(caught and main._sheet_of(0).shut_out, "caught robbing a drop: the Inquisition won't forget it")
	main._life[0] = {"id": "inquisitor", "way": "serve", "drop": "potions"}
	check(main._life_of(0).id == "work", "and won't have them serve again")
	main._life[0] = {"id": "inquisitor", "way": "rob", "drop": "light"}
	main._life[1] = {"id": "work"}
	main._life[2] = {"id": "work"}
	main._term_crime = ["caught", Lifestyles.ROB_WORTH]
	Run.coins = 500
	main._spend_term()
	await ticks(1)
	var end: Array = main._pause_menu.buttons
	check(end.size() == 1 and str(end[0][0]).contains("watch") and main._term_crime.is_empty(), "the watch is at the door once the Term is told")
	main.resume()
	main.queue_free()
	await ticks(2)


func _test_lifestyles() -> void:
	section("lifestyles: a Term in town")
	var mates := HeroKits.companions()
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	Run.start_party(HeroKits.fill_party(mates[1]), 36, "barrow", true)
	main._start_in_town()
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	check(main._level.marks.has("terms"), "a place at the inn to spend a Term")
	check(Lifestyles.step("Harrow's Ford") == 2 and Lifestyles.cost("rest", "Harrow's Ford") == 10 and Lifestyles.cost("carousing", "Harrow's Ford") == 20, "a Medium town: Rest 10, Carousing 20")
	check(Lifestyles.open_in("carousing", "Harrow's Ford") and Lifestyles.open_in("trade", "Harrow's Ford") and not Lifestyles.open_in("crafting", "Harrow's Ford")
		and Lifestyles.open_in("crafting", "Thornwick") and not Lifestyles.open_in("carousing", "Thornwick"), "each Lifestyle where its district is")
	check(Lifestyles.stakes("Harrow's Ford") == ([25, 50, 100] as Array[int]), "ventures up to 100")
	check(Lifestyles.trade_return(50, 9) == 25 and Lifestyles.trade_return(50, 12) == 50 and Lifestyles.trade_return(50, 17) == 75 and Lifestyles.trade_return(50, 20) == 100, "Trade: half, back, half again, double")
	check(Lifestyles.carouse_influence(14) == 0 and Lifestyles.carouse_influence(15) == 1 and Lifestyles.carouse_influence(22) == 2, "Carousing: Influence at 15 and 20")
	# Work, for everyone.
	Run.coins = 0
	var day := Run.day()
	var rests := Run.rests
	main._terms()
	await ticks(1)
	check(main._pause_menu.buttons[0][0] == "Spend the Term (0 coin)", "everyone works, by default: nothing up front")
	main._pause_menu.buttons[0][1].call()
	await ticks(1)
	check(Run.day() == day + Lifestyles.DAYS and Run.terms_spent == 1 and Run.rests == rests + 1, "five days pass, and it's a rest")
	check(Run.coins >= Run.party.size() * Lifestyles.WORK_STEP, "Work pays: the result, and 5 more in a Medium town")
	check(main._pause_menu.buttons.any(func(b: Array) -> bool: return b[0] == "Spend another Term"), "another, if you like")
	main.resume()
	# Injuries.
	var full := float(Run.party[0].data.hp)
	main._injure(0, 2)
	check(main._sheet_of(0).injuries == 2 and is_equal_approx(float(Run.party[0].data.hp), full - 2 * HeroKits.HP_SCALE), "an Injury is a point off max HP")
	check(Run.party[0].exhaustion >= 2.0, "and a point of Exhaustion")
	Run.rest()
	check(is_equal_approx(Run.party[0].exhaustion, 2.0), "that camping doesn't clear")
	check(CharacterSheet.from_dict(Run.party[0].data.sheet).injuries == 2, "kept on the sheet, between runs")
	main._terms()
	await ticks(1)
	check(main._pause_menu.lines.any(func(l: String) -> bool: return l.contains("only Recovery clears")), "the Term menu says so")
	main._pick_life(0)
	await ticks(1)
	var picks: Array = main._pause_menu.buttons.map(func(b: Array) -> String: return str(b[0]).get_slice(" ", 0))
	check("Recovery" in picks and "Carousing" in picks and "Trade," in picks and not "Crafting" in picks, "a hero's choices: what this town has")
	main.resume()
	main._life[0] = {"id": "recovery"}
	main._life[1] = {"id": "carousing"}
	main._life[2] = {"id": "trade", "stake": 25}
	Run.coins = 200
	check(main._life_cost(0) == 10 and main._life_cost(1) == 20 and main._life_cost(2) == 25, "what each costs up front")
	main._spend_term()
	await ticks(1)
	check(main._sheet_of(0).injuries < 2 and Run.party[0].exhaustion < 2.0, "Recovery mends 1d4 of them")
	check(main._pause_menu.lines.any(func(l: String) -> bool: return l.contains("venture of 25")), "the venture comes back as something")
	main.resume()
	# The Bloom calls.
	Run.terms_spent = Lifestyles.CALLS_AFTER
	main._life.clear()
	main._spend_term()
	await ticks(1)
	check(is_equal_approx(Run.called, Lifestyles.CALL_DREAD * Lifestyles.DAYS), "past 6 Terms, every day is Dread to come")
	check(is_equal_approx(Run.town_days(5), 5.0) and is_equal_approx(Run.called, 10.0), "training days too")
	main.resume()
	Run.left_town()
	check(Run.terms_spent == 0 and is_equal_approx(Run.called, 10.0), "the road starts the count over; the call waits")
	check(is_equal_approx(Run.answer_call(), 10.0) and Run.party.all(func(m: Dictionary) -> bool: return is_equal_approx(float(m.dread), 10.0)) and Run.called == 0.0, "the dungeon: Dread on everyone")
	# A lucky night: Limelight that doesn't fade.
	Run.set_limelight(0, 1)
	Run.set_limelight(1, 1)
	Run.party[1].erase("undrained")  # the night out above may have rolled a six
	Run.party[0].undrained = true
	Run.invest_limelight()
	check(Run.limelight_of(0) == 1 and Run.limelight_of(1) == 0 and not Run.party[0].has("undrained"), "Carousing's six: Limelight kept, once")
	# Crafting.
	var sheet: CharacterSheet = main._sheet_of(3)
	sheet.advances.append(Lifestyles.CRAFT_SKILL)
	main._set_sheet(3, sheet)
	check(Lifestyles.craft_tier(main._sheet_of(3)) >= 1, "trained in Crafting")
	var piece: Dictionary = Catalog.for_sale([sheet.job], 1)[0]
	var choice := {"id": "crafting", "piece": piece.name, "price": int(piece.entry.price)}
	main._life[3] = choice
	check(main._life_cost(3) == int(piece.entry.price) / 2, "materials: half the price, up front")
	Run.coins = 1000
	var done := false
	for i in 30:
		var line: String = main._craft(3, choice)
		if line.contains("finished"):
			done = true
			break
		if i == 0:
			check(not main._sheet_of(3).crafting.is_empty(), "the work carries over")
	check(done and main._sheet_of(3).crafting.is_empty() and ((Run.party[3].case as Backpack).items().any(func(it: Dictionary) -> bool: return it.get("name", "") == piece.name)
		or Run.wagon.any(func(it: Dictionary) -> bool: return it.get("name", "") == piece.name)), "made, and handed over")
	for c in main._ui.get_children():
		if c is DiceTray:
			c.free()
	main.free()


# --- The Goathorns: the Mountain road ---

const MOUNTAIN_CARDS := {"loose_scree": "Scree", "narrow_pass": "Ledge", "razorhail": "Hail", "ogre_raiders": "Ogre", "giants_toll": "Toll",
	"wyvern_ledge": "Ledge", "mountain_hermitage": "Fire", "pegasus_aerie": "Aerie"}


func _test_mountain_rules() -> void:
	section("the Mountain road: its deck, its look, its places and its foes")
	check(JourneyCards.biome("Mountain").size() == 8 and MOUNTAIN_CARDS.keys().all(func(id: String) -> bool: return JourneyCards.DATA[id].biome == "Mountain"),
		"eight Mountain cards")
	var fine := true
	for s in 40:
		for contract: String in ["climb", "workings"]:
			var r := RandomNumberGenerator.new()
			r.seed = s
			var deck := JourneyCards.deal(contract, r)
			fine = fine and deck.size() == JourneyCards.LENGTH[contract] and deck.all(func(id: String) -> bool:
				return JourneyCards.DATA[id].biome == "Mountain" or JourneyCards.DATA[id].has("mountain_tile"))
	check(fine, "a Mountain road deals Mountain cards, and only the Road Cards with a place up there")
	var missing: Array[String] = []
	for id: String in JourneyCards.road_cards("Mountain") + JourneyCards.biome("Mountain"):
		var mark: String = MOUNTAIN_CARDS.get(id, {"fellow_travellers": "Cart", "rutted_road": "Ruts", "bandit_ambush": "Ambush", "house_patrol": "Patrol"}.get(id, ""))
		var path: String = JourneyLevel.TILES + JourneyCards.tile_for(id, "mountain") + ".tscn"
		var found := false
		if ResourceLoader.exists(path):
			var state := (load(path) as PackedScene).get_state()
			for k in state.get_node_count():
				found = found or (state.get_node_name(k) == mark and state.get_node_type(k) == "Marker3D")
		if not found:
			missing.append(id)
	check(missing.is_empty(), "every card up there has its place and its mark (%s)" % ", ".join(missing))
	var pieces: Array[String] = []
	pieces.append_array(Wilds.ROAD_PIECES)
	pieces.append_array(Wilds.SIDE_PIECES)
	check(pieces.all(func(p: String) -> bool: return ResourceLoader.exists(Wilds.FOLDER + "mountain_%s.tscn" % p))
		and ResourceLoader.exists(JourneyLevel.TILES + "mountain_camp.tscn"), "the whole wild kit in red rock, and a camp")
	check(RoadFinds.DATA.values().all(func(d: Dictionary) -> bool: return d.has("mountain")) and RoadFinds.DEN_BEAST.has("mountain"), "things off the road up there")
	Run.start_party(HeroKits.companions(), 5, "workings")
	Run.journey = Journey.out_to("workings", 5)
	check(Wilds.look("loose_scree") == "mountain" and Wilds.look("bandit_ambush") == "mountain" and JourneyCards.tile_for("bandit_ambush", "mountain") == "ambush_mountain",
		"out to the Deep Workings, it's all mountain")
	check(Run.journey.forks() and Run.journey.side_paths().all(func(id: String) -> bool: return JourneyCards.DATA[id].biome == "Mountain"), "with Mountain side paths")
	check(Wilds.plan(7, JourneyLevel.TILES + "scree.tscn", "mountain").tiles.size() >= Wilds.LENGTH.x, "a Mountain card's ground stitches")
	Run.journey = Journey.between("barrow", "workings", 5)
	check(Run.journey.contract == "climb" and JourneyCards.HOUSE.climb == "Carmesi" and Run.journey.deck.size() == JourneyCards.LENGTH.climb, "the road up to the Silver City climbs, through House Carmesi's mountains")
	Run.journey = Journey.between("barrow", "fernhollow", 5)
	check(Run.journey.contract == "between", "the road between the lowland towns doesn't")
	Run.journey = null
	var ogre := Enemies.data("ogre")
	check(ogre.hp > Enemies.data("orc_captain").hp and Weapons.DATA[ogre.weapon].has("ranged") and ogre.get("hurls", false), "an ogre: big, a club, and rocks to throw")
	check(Enemies.data("giant").hp > Enemies.data("troll").hp and Enemies.data("troll").hp > ogre.hp, "a giant outweighs a troll, a troll an ogre")
	check(Enemies.data("wyvern").get("flies", false) and ResourceLoader.exists("res://models/wyvern.glb") and ResourceLoader.exists("res://models/pegasus.glb"), "a wyvern flies; both new beasts have models")
	check(Mounts.KINDS.has("pegasus") and not "pegasus" in Mounts.for_sale(), "a pegasus is a mount, and no stable sells one")
	check(Mounts.data_for({"kind": "pegasus", "name": "Gale"}).look.body == Enemies.data("pegasus").look.body, "and it's always white")


func _test_mine_chart() -> void:
	section("the Deep Workings: the chart, the tiles, the foes")
	var totals: Array[int] = []
	var shaped := true
	for s in 30:
		var map := DungeonMap.mine(s)
		totals.append(map.trapped())
		var galleries := map.nodes.filter(func(n: Dictionary) -> bool: return n.mine)
		shaped = shaped and map.nodes[0].name == "The Pithead" and map.nodes[0].kind == "surface" and map.nodes[-1].kind == "breach" \
			and galleries.size() == map.nodes.size() - 2 and galleries.all(func(n: Dictionary) -> bool: return n.race == "workings") \
			and galleries.filter(func(n: Dictionary) -> bool: return n.kind == "camp").size() == 1 and galleries.any(func(n: Dictionary) -> bool: return n.deep) \
			and map.nodes.all(func(n: Dictionary) -> bool: return n.kind != "camp" or int(n.get("trapped", 0)) == 0)
	check(shaped, "the Pithead, mine galleries going down with a camp among them, and the Breach at the bottom")
	check(totals.all(func(t: int) -> bool: return t >= 1 and t <= 3), "one to three miners trapped somewhere (%s)" % [totals])
	Run.start_party(HeroKits.companions(), 71, "workings")
	check(Run.map.nodes[-1].kind == "breach" and Run.map.nodes.size() > 4, "the Workings contract gets the mine chart")
	var missing: Array[String] = []
	for path: String in Stitcher.MINE_TILES + Stitcher.MINE_CAMPS:
		if not ResourceLoader.exists(path):
			missing.append(path)
			continue
		var tile: MapTile = (load(path) as PackedScene).instantiate()
		if tile.role == "chain" and (not tile.has_node("Rubble") or tile.markers(TileMarker.Kind.ENEMY).is_empty()):
			missing.append(path)
		if tile.role == "camp" and tile.markers(TileMarker.Kind.CAMPFIRE).is_empty():
			missing.append(path)
		tile.free()
	check(missing.is_empty(), "every mine tile is there, with rubble to dig and foes to hold it (%s)" % ", ".join(missing))
	var shaft: MapTile = (load(Stitcher.MINE_TILES[1]) as PackedScene).instantiate()
	check(shaft.has_node("Lift") and shaft.has_node("Sump") and shaft.has_node("Ladder") and shaft.get_node("Sump").position.y < -5.0, "the shaft has its cage, its sump and a ladder")
	shaft.free()
	var junction: MapTile = (load(Stitcher.MINE_TILES[3]) as PackedScene).instantiate()
	check(junction.has_node("Cart") and junction.has_node("CartEnd"), "the junction has a cart and somewhere for it to run to")
	junction.free()
	var rng := RandomNumberGenerator.new()
	var lengths := true
	for s in 20:
		rng.seed = s
		var plan := Stitcher.plan(rng, 4, s % 2 == 0, Stitcher.MINE_TILES, Stitcher.MINE_CAMPS)
		lengths = lengths and plan.size() >= 4 and plan.all(func(p: Stitcher.Placed) -> bool: return p.path.begins_with("res://scenes/tiles/mine/"))
	check(lengths, "the mine stitches out of its own tiles")
	rng.seed = 3
	var deep := Enemies.compose("workings", 6, true, rng)
	check(deep[0] == "earth_elemental" and deep.all(func(id: String) -> bool: return Enemies.DATA[id].race == "workings"), "a deep gallery has an Earth Elemental leading the Bloom-taken (%s)" % [deep])
	check(Enemies.data("earth_elemental").look.model == "elemental" and ResourceLoader.exists("res://models/elemental.glb"), "the elemental is its own rock")
	check(Enemies.data("taken_miner").lightshy and Enemies.data("taken_miner").silver_burns and Enemies.data("foreman").elite, "the night shift shies from light and burns at silver; the foreman leads")
	check(Enemies.PEOPLE.workings == "Bloom-taken" and "workings" in Enemies.SPEECHLESS, "and none of them talk")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.take_contract("workings")
	main.begin_with(HeroKits.companions()[0], 33, false)
	await ticks(2)
	Run.journey = null
	Run.job = "taken"
	var gallery: int = Run.map.nodes.find_custom(func(n: Dictionary) -> bool: return n.get("mine", false))
	main._on_node_finished(true, gallery)
	await ticks(3)
	check(Run.job == "taken" and Run.map.nodes[gallery].status == DungeonMap.Status.SECURED, "clearing a gallery doesn't end the job: it's back to the chart")
	Run.rescued = 2
	var coins := Run.coins
	var said: Array[String] = main._miners_brought_up()
	check(Run.coins == coins + 2 * Run.RESCUE_PAY and Run.rescued == 0 and said.size() >= 1, "the client pays for every miner brought up")
	main.queue_free()
	await ticks(2)


func _test_mine_level() -> void:
	section("down the Deep Workings: set pieces, lamplight and silver")
	Run.start_party(HeroKits.companions(), 71, "workings")
	Tension.reset(0.0)
	var node: Dictionary = Run.map.nodes.filter(func(n: Dictionary) -> bool: return n.get("mine", false) and n.kind != "camp")[0]
	node.trapped = 2
	var level := await _enter(node)
	check(level.tiles.all(func(p: Stitcher.Placed) -> bool: return p.path.begins_with("res://scenes/tiles/mine/")), "a gallery is built from the mine's tiles")
	check(level.packs.size() > 0 and level.packs.all(func(p: Pack) -> bool: return p.race == "workings"), "the Bloom-taken hold it")
	var hero := level.heroes[0]
	var miners: Array = level._props.filter(func(p: Interactable) -> bool: return p is TrappedMiners)
	check(miners.size() == 1, "the trapped miners are behind the rubble somewhere")
	if miners.size() == 1:
		check(miners[0].seconds_for(hero) > 0.0 and miners[0].can_use(hero), "they can be dug out")
		miners[0].use(hero)
		check(Run.rescued == 2 and int(level.info.freed) == 2 and not miners[0].enabled, "dug out, both go up and count for the pay")
	var foe := level._add_foe(level.packs[0], "taken_miner", level._ground(hero.global_position + Vector3(3.0, 0, 0)))
	await ticks(2)
	# Silver.
	foe.hp = foe.max_hp
	foe._in_swing = true
	foe.take_damage(10.0, hero, "Slash")
	var plain := foe.max_hp - foe.hp
	foe.hp = foe.max_hp
	hero.data.sheet["silvered"] = true
	foe.take_damage(10.0, hero, "Slash")
	var burned := foe.max_hp - foe.hp
	foe._in_swing = false
	hero.data.sheet["silvered"] = false
	foe.hp = foe.max_hp
	check(burned > plain * 1.4, "a silvered edge burns the Bloom-taken (%.1f against %.1f)" % [burned, plain])
	# Lamplight.
	hero.holds_torch = true
	foe.global_position = hero.global_position + Vector3(3.0, 0, 0)
	check(EnemyBrain.lamp_over(hero) == hero, "a held torch throws a bright ring")
	check(foe.brain._balks(hero, 0.1), "the light-shy hang back from it")
	foe.brain._balked = EnemyBrain.BALK_MOST
	check(not foe.brain._balks(hero, 0.1), "...for a few seconds")
	foe.brain._balked = 0.0
	foe.hp -= 1.0
	check(not foe.brain._balks(hero, 0.1), "and not once they're hurt")
	foe.hp = foe.max_hp
	hero.holds_torch = false
	check(EnemyBrain.lamp_over(hero) == null or hero.lit_lantern(), "no light, no ring")
	# A cart down the line.
	var start := level._ground(hero.global_position + Vector3(0, 0, -1.5))
	var cart := MineCart.new()
	cart.to = start + Vector3(0, 0, -6.0)
	level._place_prop(cart, Transform3D(Basis.IDENTITY, start))
	foe.global_position = start + Vector3(0, 0.05, -3.0)
	foe.velocity = Vector3.ZERO
	var before := foe.hp
	cart.use(hero)
	await ticks(90)
	check(foe.hp < before and cart.global_position.distance_to(cart.to) < 0.3, "a shoved cart runs down whoever's on the line (%.0f to %.0f)" % [before, foe.hp])
	# Rotten timbers.
	await ticks(100)
	foe.hp = foe.max_hp
	var props := RottenTimbers.new()
	props.level = level
	level._place_prop(props, Transform3D(Basis.IDENTITY, foe.global_position))
	Events.noise.emit(props.global_position, 14.0, null)
	await ticks(int(60 * (RottenTimbers.WARNING + 0.3)))
	check(not props.enabled and foe.hp < foe.max_hp, "a loud noise by the rotten props brings the roof down on whoever's under it")
	# The cage, and the ladder back.
	var cage := LiftCage.new()
	cage.level = level
	cage.there = Transform3D(Basis.IDENTITY, hero.global_position + Vector3(0, 0, 4.0))
	level._place_prop(cage, Transform3D(Basis.IDENTITY, hero.global_position + Vector3(0.5, 0, 0)))
	Tension.fighting = false
	cage.use(hero)
	check(hero.global_position.distance_to(cage.there.origin) < 2.5 and not cage.enabled, "the cage takes whoever's in it down, once")
	var vein := OreVein.new()
	level._place_prop(vein, Transform3D(Basis.IDENTITY, hero.global_position))
	var tension := Tension.value
	check(vein.seconds_for(hero) <= OreVein.DIG, "hacking out silver takes a while")
	vein.use(hero)
	check(Tension.value > tension and not vein.enabled, "and it's loud")
	level.free()
	Tension.reset()


func _test_breach() -> void:
	section("the Breach")
	var rooms := Stitcher.fixed(BreachLevel.ROOMS)
	check(rooms.size() == 2 and not rooms[0].box.grow(-0.2).intersects(rooms[1].box.grow(-0.2)), "the last drift and the Breach")
	Run.start_party(HeroKits.companions(), 71, "workings")
	Tension.reset(0.0)
	var level := await _enter(Run.map.nodes[-1]) as BreachLevel
	check(level != null and level.packs.size() == 2, "the shift in the drift, the foreman's guard at the flower")
	if level == null:
		return
	check(level.packs[1].members[0].id == "foreman" and level.packs[1].members[0].data.elite, "the foreman leads them")
	var nav := level.get_world_3d().navigation_map
	var goal := level._ground(level._spot(BreachLevel.Room.BREACH, "Foreman").origin)
	var path := NavigationServer3D.map_get_path(nav, level.entrance_point(), goal, true)
	check(not path.is_empty() and path[-1].distance_to(goal) < 0.6, "you can walk down to it")
	_put_in(level, BreachLevel.Room.BREACH, "Heart", 1.0)
	level._heart.use(level.heroes[0])
	check(level.banished and level.packs.all(func(p: Pack) -> bool: return p.state == Pack.State.GONE), "cut, and every Bloom-taken thing lies down")
	check(level._heart.prompt_for(level.heroes[0]).contains("pithead"), "then it's the climb back up")
	level.free()
	Tension.reset()


func _test_holdings() -> void:
	section("Holdings: bought, sold, a wagon of your own")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.take_contract("fernhollow")
	main.begin_with(HeroKits.companions()[0], 33, true)
	await ticks(2)
	var elves := Run.party.filter(func(m: Dictionary) -> bool: return String(m.data.get("sheet", {}).get("heritage", "")) == "Amber Elf").size()
	check(Run.holdings == elves and Run.own_wagon.is_empty() and not Run.wagon_rolls(), "no wagon to start, and a Holding only for an Amber Elf's Inheritance")
	Run.holdings = 0
	Run.holding_paid = {}
	Run.coins = 600
	var who := String(Run.party[0].data.name)
	main._buy_holding(who)
	main._buy_holding(who)
	await ticks(2)
	check(Run.holdings == 2 and Run.coins == 600 - 2 * Caravan.HOLDING and int(Run.holding_paid[who]) == 2, "a Holding is 250 at the moneychanger, written in someone's name")
	main._sell_holding()
	await ticks(2)
	check(Run.holdings == 1 and Run.coins == 600 - 2 * Caravan.HOLDING + Caravan.SELL_BACK, "an unspent one sells back for 125")
	main._buy_wagon()
	await ticks(2)
	check(Run.holdings == 0 and Run.wagon_rolls() and Caravan.max_armor(Run.own_wagon) == 5 and Caravan.cargo(Run.own_wagon) == 20, "a standard wagon is a Holding")
	check(main._carter() == 0, "between towns you drive your own")
	var j := Journey.out_to("fernhollow", 5)
	check(j.own and j.armor == 5 and j.mobility == 5 and j.max_armor == 5, "out on the road in your own wagon")
	j.armor -= 2
	j.return_wagon()
	check(int(Run.own_wagon.damage) == 2 and Run.wagon_damage == 0, "its damage stays with it, and nobody bills you")
	var j2 := Journey.out_to("fernhollow", 6)
	check(j2.armor == 3, "next road it's still dented")
	Run.coins = 7
	main._mend_wagon()
	await ticks(2)
	check(int(Run.own_wagon.damage) == 1 and Run.coins == 2, "the wainwright mends it at 5 a point, as far as the coin goes")
	# Cargo.
	Run.own_wagon.damage = 0
	Run.wagon.clear()
	for k in 25:
		Run.party[0].case.stow(Items.treasure(["A pebble %d" % k, "Stones", "Junk"]))
	Run.to_wagon()
	check(Run.wagon.size() <= Caravan.CARGO and Run.cargo_left() >= 0, "the wagon carries its Cargo, and no more (%d on it)" % Run.wagon.size())
	check(not Run.give(Items.treasure(["One more", "Stones", "Junk"]), Run.WAGON) or Run.wagon.size() <= Caravan.CARGO, "a full wagon takes nothing else")
	Run.wagon.clear()
	# Repossession.
	Run.holdings = 1
	Run.own_wagon.upgrades = ["plating"]
	Run.add_debt("fernhollow", 600)
	check(Run.repossess() == "an unspent Holding" and Run.holdings == 0 and Run.debt_total() == 600 - Caravan.HOLDING, "a repossession takes unspent Holdings first, toward the debt")
	check(Run.repossess() == "Steel Plating" and Caravan.fitted(Run.own_wagon).is_empty(), "then the wagon's upgrades")
	check(Run.repossess() == "your wagon" and Run.own_wagon.is_empty(), "then the wagon")
	Run.pay_debt("fernhollow", 9999)
	Run.debt_terms = 0
	check(main._debt_term().is_empty() and Run.debt_terms == 0, "no debt, no writ")
	# The Warhorse.
	check(Mounts.KINDS.warhorse.get("holding", false), "a Warhorse is a Holding")
	Run.holdings = 1
	main._buy_horse(0, "warhorse")
	await ticks(2)
	check(Run.holdings == 0 and String(Run.party[0].data.sheet.mount.kind) == "warhorse", "bought with one")
	main.queue_free()
	await ticks(2)
	# Inheritance.
	var sheets := HeroKits.companions()
	sheets[0].heritage = "Amber Elf"
	Run.start_party(sheets, 9, "fernhollow", true)
	var heirs := sheets.filter(func(s: CharacterSheet) -> bool: return s.heritage == "Amber Elf").size()
	check(Run.holdings == heirs and Run.holding_paid.has(sheets[0].name), "every Amber Elf's Inheritance is a Holding (%d)" % heirs)


func _test_wagon_upgrades() -> void:
	section("the wagon's upgrades")
	Run.start_party(HeroKits.companions(), 9, "fernhollow", true)
	Run.own_wagon = {"damage": 0, "upgrades": ["plating", "iron_wheels", "trunk"], "nest": 0}
	check(Caravan.max_armor(Run.own_wagon) == 8 and Caravan.mobility(Run.own_wagon) == 4 and Caravan.cargo(Run.own_wagon) == 23 and Caravan.frame_left(Run.own_wagon) == 0,
		"plating and iron wheels add Armor (wheels cost Mobility), a trunk Cargo, and they fill the Frame")
	Run.own_wagon.upgrades = ["ballistae", "crows_nest"]
	check(Caravan.working(Run.own_wagon, 3).is_empty() and Caravan.working(Run.own_wagon, 5) == ["ballistae"] and Caravan.working(Run.own_wagon, 6).size() == 2,
		"stations work only with their hands aboard, past the wagon's own three")
	var j := Journey.out_to("fernhollow", 3)
	j.crew = 6
	j.posts = {"warden": 0}
	var plain := int(Run.party[0].data.get("level", 1))
	check(j.level_of("warden") == plain + Caravan.NEST_LEVELS, "a Crow's Nest lifts the Warden's level")
	Run.own_wagon.nest = 2
	j = Journey.out_to("fernhollow", 3)
	j.crew = 6
	j.posts = {"warden": 0}
	check(j.level_of("warden") == plain + 3 * Caravan.NEST_LEVELS, "raised twice, +6")
	Run.own_wagon = {"damage": 0, "upgrades": ["lamps"], "nest": 0}
	j = Journey.out_to("fernhollow", 3)
	Run.own_wagon = {}
	var bare := Journey.out_to("fernhollow", 3)
	check(j.caravan_profile() > bare.caravan_profile() or j.caravan_profile() == j.die, "Carriage Lamps make the caravan easier to see")
	Run.own_wagon = {"damage": 0, "upgrades": ["tarps", "stew_pot", "ram"], "nest": 0}
	j = Journey.out_to("fernhollow", 3)
	j.crew = 4
	j.supplies = 1000
	var found := false
	for k in 30:
		j.profile = j.die
		found = found or bool(j.camp().found)
	check(not found, "under Obfuscating Tarps the camp isn't found")
	check(j.needed(10) < bare.needed(10) + (j.crew - bare.crew) * 10, "the Stew Pot feeds the crew on less")
	check(j.defence() == j.armor + Caravan.RAM, "a Spiked Ram counts on Defend")
	Run.own_wagon = {"damage": 0, "upgrades": ["flares"], "nest": 0}
	j = Journey.out_to("fernhollow", 3)
	check(j.fire_flares() and j.flares_left == Caravan.FLARES_CARDS and j.lost_dc() == 0 and not j.fire_flares(), "Signal Flares: once, and nobody gets Lost for three cards")
	j.return_wagon()
	check(not "flares" in Caravan.fitted(Run.own_wagon), "then they're gone")
	Run.own_wagon = {"damage": 0, "upgrades": ["cabinet"], "nest": 0}
	Run.extra_crew = 1
	var piece := Items.treasure(["A silver cup", "Heirlooms", "Good"])
	Run.wagon.clear()
	check(Run.give(piece, Run.WAGON) and piece.get("restored", false), "Treasure in the Restoration Cabinet is restored")
	var plain_piece := Items.treasure(["A silver cup", "Heirlooms", "Good"])
	check(Run.price(Factions.MARKET, piece) > Run.price(Factions.MARKET, plain_piece), "and sells for more")
	Run.wagon.clear()
	Run.extra_crew = 0
	Run.own_wagon = {"damage": 0, "upgrades": ["strongbox"], "nest": 0}
	Run.wagon.append(Items.treasure(["Locked away", "Coins", "Low"]))
	check(Run._wagon_treasure().is_empty(), "nobody takes what's in the Strongbox")
	Run.wagon.clear()
	Run.own_wagon = {"damage": 0, "upgrades": ["climbing"], "nest": 0}
	check(Journey.out_to("workings", 3).climbing, "Climbing Gear fitted for good")
	Run.own_wagon = {}


func _test_estate_land() -> void:
	section("The Estate's land: a blueprint grid")
	var land := EstateLand.grant(7, "wildwood")
	check((land.cells as Array).size() == 16 and EstateLand.tier_for(land) == 0, "the grant: 4 x 4, a Homestead")
	var features := EstateLand.feature_cells(land)
	check((land.features as Array).size() >= 2 and features.all(func(c: Vector2i) -> bool: return c.y < 3 and not Rect2i(EstateLand.HOUSE_AT, EstateLand.HOUSE).has_point(c)),
		"two or three features, off the house and the south row")
	check(EstateLand.grant(7, "wildwood") == land and EstateLand.grant(8, "wildwood") != land, "the same seed, the same land")
	var e := {"tier": 0, "retainers": 10, "buildings": [], "works": [], "plans": [], "land": land, "term": 0, "stock": 0, "vault": [], "herbs": 0}
	land.features.clear()
	land.features.append({"kind": "stream", "cells": [[0, 0], [0, 1]], "left": 0})
	land.features.append({"kind": "outcrop", "cells": [[3, 0]], "left": 2})
	check(EstateLand.cant_place(e, "barracks", Vector2i(2, 2), 0) == "", "a Barracks fits on 2 x 2 of open ground")
	check(EstateLand.cant_place(e, "barracks", Vector2i(3, 2), 0) != "", "not off the edge")
	check(EstateLand.cant_place(e, "barracks", Vector2i(1, 1), 0) != "", "not on the house")
	check(EstateLand.cant_place(e, "granary", Vector2i(0, 1), 0) != "" and EstateLand.cant_place(e, "granary", Vector2i(0, 2), 0) == "", "not on a stream")
	check(EstateLand.cant_place(e, "granary", Vector2i(3, 2), 0) != "" and EstateLand.cant_place(e, "granary", Vector2i(3, 2), 1) == "",
		"turned a quarter, a 2 x 1 stands 1 x 2")
	check(EstateLand.cant_work(e, "waterwheel", Vector2i(0, 0)) == "" and EstateLand.cant_work(e, "quarry", Vector2i(0, 0)) != ""
		and EstateLand.cant_work(e, "quarry", Vector2i(3, 0)) == "", "works go on their own feature")
	# A building and a waterwheel beside it.
	e.buildings.append({"id": "granary", "upgrades": 0, "at": [0, 2], "turn": 0, "ready": 0})
	e.works.append({"id": "waterwheel", "at": [0, 1], "ready": 0})
	check(Estate.ups(e, "granary") == 1 and EstateLand.wheel_turns(e) == (["granary"] as Array[String]), "the waterwheel turns for the Granary: one upgrade higher")
	# The quarry wears the outcrop away.
	e.works.append({"id": "quarry", "at": [3, 0], "ready": 0})
	check(EstateLand.cant_work(e, "quarry", Vector2i(3, 0)) != "", "one work a feature")
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var running := Estate.works_running(e)
	check("quarry" in running and "waterwheel" in running, "staffed after the buildings")
	EstateLand.work_term(e, rng, running)
	check(int(e.stock) == 1 and int(EstateLand.feature_at(land, Vector2i(3, 0)).left) == 1, "a Term: a load of stone, the outcrop a Term smaller")
	var said := EstateLand.work_term(e, rng, running)
	check(int(e.stock) == 2 and EstateLand.feature_at(land, Vector2i(3, 0)).is_empty() and not e.works.any(func(w: Dictionary) -> bool: return w.id == "quarry") and said.size() == 1,
		"quarried flat: the ground's clear and the quarry's done")
	check(EstateLand.cant_place(e, "watchtower", Vector2i(3, 0), 0) == "", "and can be built on")
	e.stock = 3
	check(EstateLand.stock_pays(e, 2) == 1 and Estate.cant_build(e, "bank", 1) == "", "three loads pay a Holding of a building")
	# Lots and sizes.
	var lots := EstateLand.lots(land)
	check(not lots.is_empty() and lots.all(func(l: Vector2i) -> bool: return l.x % 2 == 0 and l.y % 2 == 0), "lots of 2 x 2 touching the land")
	check(EstateLand.lot_price(land) == EstateLand.LOT_PRICE, "the first lot: 100 coin")
	EstateLand.buy_lot(land, lots[0], 7)
	check((land.cells as Array).size() == 20 and EstateLand.lot_price(land) == EstateLand.LOT_PRICE + EstateLand.LOT_RISE, "bought: 4 more squares, and the next costs 50 more")
	while (land.cells as Array).size() < EstateLand.TIER_AT[2]:
		EstateLand.buy_lot(land, EstateLand.lots(land)[0], 7)
	check(EstateLand.tier_for(land) == 2 and EstateLand.buys_out(land), "44 squares: a Hall, and the neighbours next")
	# An Estate from before the grid.
	var old := {"town": "Thornwick", "tier": 1, "retainers": 8, "buildings": [{"id": "granary", "upgrades": 1}, {"id": "barracks", "upgrades": 0}, {"id": "abbey", "upgrades": 0}], "term": 0}
	EstateLand.carry_over(old, 11)
	check((old.land.cells as Array).size() >= EstateLand.TIER_AT[1] and (old.land.features as Array).is_empty(), "an old Manor gets a Manor's land, already cleared")
	check(old.buildings.all(func(b: Dictionary) -> bool: return b.has("at")) and EstateLand.used(old).size() == 4 + 2 + 4 + 6, "and its buildings stand on it, none on another")
	check(Array(Estate.working(old)) == ["granary", "barracks", "abbey"] and Estate.ups(old, "granary") == 1, "working as before")
	# Planning.
	var fresh := {"tier": 0, "retainers": 4, "buildings": [], "works": [], "plans": [], "land": EstateLand.grant(5), "term": 0, "stock": 0}
	fresh.land.features.clear()
	check(EstateLand.plan(fresh, "forge", Vector2i(0, 2), 0) == "" and EstateLand.plan(fresh, "vault", Vector2i(1, 2), 0) != "", "staked: a second can't share its ground")
	check(EstateLand.plan(fresh, "forge", Vector2i(2, 2), 0) != "", "nor be staked twice")
	EstateLand.unplan(fresh, "forge")
	check((fresh.plans as Array).is_empty(), "the stakes come up")


func _test_estate_defence() -> void:
	section("Defence by where things stand")
	var e := {"tier": 0, "retainers": 10, "buildings": [], "works": [], "plans": [], "land": EstateLand.grant(5), "term": 0, "walls": false}
	e.land.features.clear()
	check(EstateLand.edges(e.land).size() == 12, "the grant's outline: 12 square sides, the gate's row left out")
	check(EstateLand.open_side(e) == "north", "all open: north on a tie (4 a side)")
	e.buildings.append({"id": "watchtower", "upgrades": 0, "at": [3, 1], "turn": 0, "ready": 0})
	check(EstateLand.covered(e).has(Vector2i(1, 0)) and not EstateLand.covered(e).has(Vector2i(0, 0)), "a Watchtower sees 2 squares round")
	check(EstateLand.open_side(e) == "west", "the tower watches north and east: they come from the west")
	var base := Estate.defense(e)
	EstateLand.wall_round(e)
	check(EstateLand.wall_share(e) == 1.0 and Estate.defense(e) == base + Estate.WALLS, "walls all round: Defense +4")
	EstateLand.buy_lot(e.land, Vector2i(-2, 0), 5)
	check(EstateLand.wall_share(e) < 1.0 and Estate.defense(e) < base + Estate.WALLS and EstateLand.open_side(e) == "north"
		and EstateLand.edge_squares(e, "north").has(Vector2i(-2, 0)), "new ground is open, and that's where they come (north, a tie with the west)")
	check(Estate.cant_start(e, "walls", 2, 0, 0) == "", "the walls can be raised round it too")
	EstateLand.wall_round(e)
	check(EstateLand.wall_share(e) == 1.0, "and then it's all walled")


func _test_estate_raid() -> void:
	section("A Raid fought on the land")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.take_contract("fernhollow")
	main.begin_with(HeroKits.companions()[0], 41, true)
	while main._level == null or not main._level.ready_to_play:
		await ticks(1)
	Run.add_influence(0, Estate.GRANT_INFLUENCE, "Thornwick")
	Run.add_holdings(Estate.FOUND_HOLDINGS, "test")
	check(Run.found_estate(9), "an Estate with 9 Retainers")
	main.enter_estate()
	while not (main._level is EstateLevel) or not main._level.ready_to_play:
		await ticks(1)
	check(Run.at_estate, "the run knows the party's home")
	var rng := RandomNumberGenerator.new()
	Run._season_event(1, "Estrao", rng, 1)
	check(Run.estate.has("raid") and String(Run.estate.raid.side) == EstateLand.open_side(Run.estate), "a Raid while you're home waits for you on the land")
	var level: EstateLevel = main._level
	await ticks(40)
	check(level.raiders_here != null and level.raiders_here.members.size() == Estate.RAID_BAND, "raiders come over the hedge")
	check(level.followers.size() == 3, "and three Retainers take up arms beside you")
	for raider in level.raiders_here.members:
		raider.take_pure(raider.max_hp * 10.0)
	await ticks(60)
	check(not Run.estate.has("raid"), "all down: the Raid is over")
	main.resume()
	for c in main._ui.get_children():
		if c is DiceTray:
			c.free()
	main.free()
	Run.estate = {}


func _test_estate_delves() -> void:
	section("Down under the Estate")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.take_contract("fernhollow")
	main.begin_with(HeroKits.companions()[0], 43, true)
	while main._level == null or not main._level.ready_to_play:
		await ticks(1)
	Run.add_influence(0, Estate.GRANT_INFLUENCE, "Thornwick")
	Run.add_holdings(Estate.FOUND_HOLDINGS, "test")
	check(Run.found_estate(9), "an Estate")
	Run.estate.land.features.clear()
	Run.estate.buildings.append({"id": "granary", "upgrades": 0, "at": [0, 2], "turn": 0, "ready": 0})
	Run.estate.haunted = "granary"
	var ruin: Array = [3, 3]
	Run.estate.land.features.append({"kind": "ruin", "cells": [ruin], "left": 0})
	main.enter_estate()
	while not (main._level is EstateLevel) or not main._level.ready_to_play:
		await ticks(1)
	var land: EstateLevel = main._level
	check(land.marks.has("estate_haunt"), "the haunted building's door leads below")
	check(land.marks.has("estate_ruin"), "and so does the old ruin")
	main._on_town_place("estate_haunt", null)
	while not (main._level is NodeLevel) or main._level is EstateLevel or not main._level.ready_to_play:
		await ticks(1)
	check(String(main._level.info.name).begins_with("Under the"), "down under the haunted building")
	check(main._level.info.race == "crypt", "where the dead are")
	main._level.finished.emit(true)
	while not (main._level is EstateLevel) or not main._level.ready_to_play:
		await ticks(1)
	check(String(Run.estate.get("haunted", "")) == "", "put down: the spirits are laid")
	check(not main._level.marks.has("estate_haunt"), "and the door's an ordinary door again")
	var kept: int = Run.estate.vault.size()
	main._on_town_place("estate_ruin", null)
	while main._level is EstateLevel or not main._level.ready_to_play:
		await ticks(1)
	main._level.finished.emit(true)
	while not (main._level is EstateLevel) or not main._level.ready_to_play:
		await ticks(1)
	check(EstateLand.ruins(Run.estate).is_empty(), "the ruin's emptied and the ground cleared")
	check(EstateLand.feature_at(Run.estate.land, EstateLand.cell(ruin)).is_empty(), "and it can be built on")
	check(Run.estate.vault.size() == kept + 1, "what was down there is kept at the house")
	main.resume()
	for c in main._ui.get_children():
		if c is DiceTray:
			c.free()
	main.free()
	Run.estate = {}


func _test_blueprint() -> void:
	section("The blueprint table")
	Run.estate = Estate.found("Thornwick", 4, 0, 0)
	Run.estate["land"] = EstateLand.grant(5)
	Run.estate.land.features.clear()
	Run.estate["works"] = []
	Run.estate["plans"] = []
	Run.estate["stock"] = 0
	Run.coins = 500
	Run.holdings = 0
	var table := BlueprintScreen.create()
	add_child(table)
	await ticks(1)
	check(table.pens()[0] == "granary" and BlueprintScreen.LAND in table.pens(), "buildings to stake out, and land to buy")
	table.pen = "barracks"
	table.cursor = Vector2i(0, 2)
	table.press()
	check(Run.estate.plans.size() == 1 and not "barracks" in table.pens(), "staked out where the cursor is")
	table.pen = "vault"
	table.cursor = Vector2i(1, 3)
	table.press()
	check(Run.estate.plans.size() == 1 and table.note != "", "not on top of it")
	table.pen = BlueprintScreen.LAND
	table.cursor = Vector2i(4, 0)
	table.press()
	check((Run.estate.land.cells as Array).size() == 20 and Run.coins == 400, "a lot bought from the table")
	table.pen = BlueprintScreen.CLEAR
	table.cursor = Vector2i(1, 3)
	table.press()
	check(Run.estate.plans.is_empty(), "and the stakes lifted")
	# Moving a building: picked up, set down, and a Term carries it over for half its Holdings.
	var granary := {"id": "granary", "upgrades": 2, "at": [0, 2], "turn": 0, "ready": 0}
	Run.estate.buildings.append(granary)
	Run.estate.stock = 0
	table.pen = BlueprintScreen.MOVE
	table.cursor = Vector2i(0, 2)
	table.press()
	table.cursor = Vector2i(0, 3)
	table.press()
	check(EstateLand.moving(Run.estate, "granary") and granary.at == [0, 2], "a building staked to move stands where it is till then")
	check(Estate.cant_build(Run.estate, "granary", 100).is_empty(), "and the move can be done though there's one already")
	Run.holdings = 10
	check(Run.raise_planned("granary"), "a Term moves it")
	check(granary.at == [0, 3] and int(granary.upgrades) == 2 and int(granary.ready) == int(Run.estate.term) + 1, "to the new spot, improvements and all, idle the Term it moves")
	check(Run.holdings == 10 - EstateLand.cost("granary") / 2 and Run.estate.buildings.size() == 1, "for half its Holdings, and still only one")
	Run.estate.buildings.erase(granary)
	table.pen = BlueprintScreen.CLEAR
	Run.holdings = 0
	Run.estate.buildings.append({"id": "vault", "upgrades": 0, "at": [3, 3], "turn": 0, "ready": 0})
	table.cursor = Vector2i(3, 3)
	table.press()
	check(Run.estate.buildings.size() == 1, "pulling down asks twice")
	table.press()
	check(Run.estate.buildings.is_empty() and Run.holdings == 0, "down, and half of 1 Holding back is nothing")
	table.queue_free()
	Run.estate = {}


func _test_estate() -> void:
	section("The Estate: founding, buildings, Officers, the rent, a Term at home")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.take_contract("fernhollow")
	main.begin_with(HeroKits.companions()[0], 41, true)
	while main._level == null or not main._level.ready_to_play:
		await ticks(1)
	check(main._level.marks.has("estate"), "the town has somewhere to ask about land")
	Run.holdings = 0
	check(not Run.found_estate(3), "no land without the Influence and the Holdings")
	Run.add_influence(0, Estate.GRANT_INFLUENCE, "Thornwick")
	Run.add_holdings(Estate.FOUND_HOLDINGS, "test")
	check(Run.found_estate(3) and Run.estate_here() and Run.holdings == 0 and Run.influence() == 0, "a grant for 3 Influence and 2 Holdings")
	var e: Dictionary = Run.estate
	check(int(e.tier) == 0 and int(e.retainers) == 3 and (e.land.cells as Array).size() == 16 and not (e.land.features as Array).is_empty(), "a Homestead: 4 x 4 squares with something on them, and the Retainers who came with the land")
	check(not Run.found_estate(2), "one Estate a party")
	# Buildings and their staff.
	e.buildings.append({"id": "granary", "upgrades": 0})
	e.buildings.append({"id": "herb_garden", "upgrades": 0})
	check(Array(Estate.working(e)) == ["granary", "herb_garden"], "3 Retainers staff a Granary (2) and a Herb Garden (1)")
	check(Estate.cant_build(e, "vault", 5) == "" and Estate.cant_build(e, "granary", 5) != "", "no plots to run out of: only one of each")
	e.retainers = 2
	check(Array(Estate.working(e)) == ["granary"], "too few hands: the last one built stops")
	e.retainers = 3
	# Officers.
	check(Estate.income(e, Run.officer_level("Steward")) == 0, "no Steward, no rent")
	var f := Run.crew.recruit("sellsword")
	Run.crew.assign(f, "Steward")
	check(Run.officer_level("Steward") >= 0 and Run.crew.people() == 0 and not Run.crew.any(), "the Steward stays home: not on the wagon, not at the Checkpoints")
	var steward := Run.officer_level("Steward")
	var gross := Estate.income(e, steward)
	check(gross == (1 + steward) * Estate.INCOME, "rent: (tier + the Steward's level) x 10")
	# The Estate runs while you're away.
	var before := int(e.treasury)
	Run.watch += Run.WATCHES_A_DAY * Lifestyles.DAYS * 2
	Run.run_estate()
	check(int(e.treasury) == before + 2 * (gross - Estate.house_share(gross, steward)) and int(e.herbs) == 2, "two Terms away: two Terms of rent, less the House's quarter, and two from the garden")
	check(not e.news.is_empty(), "and the Steward has news for you")
	var month := Run.month_now()
	while Run.month_now() == month:
		Run.watch += Run.WATCHES_A_DAY * Lifestyles.DAYS
	Run.run_estate()
	check(int(e.stores) == Estate.GRANARY_SUPPLIES, "a month turns: the Granary puts by 100 Camp Supplies")
	check(int(e.retainers) > 3 and int(e.retainers) <= Estate.most_retainers(e), "and in spring people come for the surplus, as many as the land holds")
	# Home.
	main.enter_estate()
	while not (main._level is EstateLevel) or not main._level.ready_to_play:
		await ticks(1)
	check(main._at_home() and main._level.marks.has("estate_hall") and main._level.marks.has("estate_terms") and main._level.marks.has("estate_leave"),
		"the Estate is a place: the house, the Term at home, the gate")
	check(main._level.marks.has("estate_granary") and main._level.marks.has("estate_herbs"), "the working buildings have doors to walk up to")
	main.resume()
	check(main._life_open("estate") and main._life_open("rest") and not main._life_open("work") and not main._life_open("crafting"), "at home: Estate Management and rest, not Work")
	main._life.clear()
	check(main._life_of(0).id == "rest" and main._life_cost(0) == 0, "Peaceful Rest at home is free")
	check(main._estate_acts().all(func(a: Array) -> bool: return a[1].get("act", "") != "grow"), "no growing with Holdings: land grows it")
	Run.coins = 2000
	while int(e.tier) < 1:
		Run.buy_lot(EstateLand.lots(e.land)[0])
	check((e.land.cells as Array).size() >= EstateLand.TIER_AT[1] and Run.coins < 2000, "bought land makes it a Manor")
	Run.add_holdings(1, "test")
	var spot := EstateLand.first_fit(e, "vault")
	check(EstateLand.plan(e, "vault", Vector2i(spot.x, spot.y), spot.z) == "", "a Vault staked out at the blueprint table")
	check(main._estate_acts().any(func(a: Array) -> bool: return a[1].get("what", "") == "vault"), "and a Term could build it")
	main._live(0, {"id": "estate", "act": "build", "what": "vault", "label": ""})
	check("vault" in Estate.built(e) and not "vault" in Estate.working(e) and (e.plans as Array).is_empty(), "it goes up over the Term")
	var term_was := int(e.term)
	while int(e.term) == term_was:
		Run.watch += Run.WATCHES_A_DAY
		Run.run_estate()
	check("vault" in Estate.working(e), "and works from the next: a Vault needs no staff")
	var g := Run.crew.recruit("rune_scribe")
	main._live(0, {"id": "estate", "act": "appoint", "what": "Cartographer", "who": g.name, "label": ""})
	check(g.post == "Cartographer", "and appoints Officers")
	main._live(0, {"id": "estate", "act": "promote", "who": g.name, "label": ""})
	check(int(g.level) == 1, "and promotes them, for no coin")
	# The Vault.
	Run.wagon.clear()
	Run.wagon.append(Items.treasure(["A gilt reliquary", "Vestiges", "Good"]))
	main._vault()
	await ticks(1)
	main._pause_menu.buttons[0][1].call()
	await ticks(2)
	check(Run.wagon.is_empty() and e.vault.size() == 1, "Treasure goes into the Vault")
	main.resume()
	# The Atlas Guild and the Cartographer.
	var cart := Run.officer_level("Cartographer")
	e.buildings.append({"id": "atlas_guild", "upgrades": 0})
	e.retainers = 20
	check(Run.officer_level("Cartographer") == cart + Estate.ATLAS, "the Atlas Guild: the Cartographer counts 2 higher")
	Run.journey = Journey.out_to("fernhollow", 9)
	var second: String = Run.journey.deck[1]
	main._chart_ahead()
	await ticks(1)
	main._pause_menu.buttons[1][1].call()
	await ticks(2)
	check(Run.journey.deck[0] == second, "the Cartographer's maps: the card you choose comes first")
	main.resume()
	# A Term at home.
	main.enter_estate()
	while not (main._level is EstateLevel) or not main._level.ready_to_play:
		await ticks(1)
	main.resume()
	var day := Run.day()
	main._life.clear()
	main._spend_term()
	await ticks(2)
	check(Run.day() == day + Lifestyles.DAYS, "a Term at home passes five days")
	main.resume()
	# Saved with the run.
	var snap := Run.net_snapshot()
	var kept := Run.estate.duplicate(true)
	Run.estate = {}
	Run.load_net_snapshot(snap)
	check(Run.estate.town == kept.town and int(Run.estate.tier) == 1 and Run.estate.vault.size() == 1, "the Estate is in the net snapshot")
	Run.estate = {}
	main.queue_free()
	await ticks(2)


## Every button's text under a node.
## Presses the newest menu's entry whose words begin with these.
func _menu_press(main: Node, words: String) -> bool:
	var screens: Array = main._ui.get_children().filter(func(n: Node) -> bool: return n is MenuScreen)
	if screens.is_empty():
		return false
	for b: Array in (screens[-1] as MenuScreen).buttons:
		if str(b[0]).begins_with(words) and (b[1] as Callable).is_valid():
			(b[1] as Callable).call()
			return true
	return false


func _test_saves() -> void:
	section("Save slots, and a trip saved and picked up again")
	Saves.slot = ""
	var first := Saves.new_slot("First")
	Roster.add(CharacterSheet.from_dict(HeroKits.companions()[0].to_dict()))
	Saves.note([["Ada", "Fighter", 2]], "in Harrow's Ford")
	var second := Saves.new_slot("Second")
	check(Roster.all().is_empty(), "a new slot has its own heroes: none yet")
	Saves.use(first)
	check(Roster.all().size() == 1, "and the first keeps its own")
	var listed := Saves.slots().map(func(m: Dictionary) -> String: return m.id)
	check(listed.size() == 2 and first in listed and second in listed, "Load Game lists both")
	Saves.delete_slot(second)
	check(Saves.slots().size() == 1 and not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(Saves.folder(second))), "Delete Saves: gone, folder and all")
	# The one save from before slots becomes a slot of its own.
	var old := Saves.root + "/_old/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(old))
	FileAccess.open(old + "household.json", FileAccess.WRITE).store_string(JSON.stringify({"holdings": 2}))
	Saves.migrate(old)
	var moved: Array = Saves.slots().filter(func(m: Dictionary) -> bool: return m.name == "Your first party")
	check(moved.size() == 1 and not FileAccess.file_exists(old + "household.json"), "an old save moves into its own slot, once")
	Saves.use(moved[0].id)
	check(int(Household.load_saved().get("holdings", 0)) == 2, "with its household")
	# A trip: everything in Run and Tension comes back as it was.
	Saves.use(first)
	Run.start_party(HeroKits.fill_party(HeroKits.companions()[1]), 41, "fernhollow", true)
	Run.coins = 77
	Run.journey = Journey.out_to("fernhollow", Run.seed_value)
	Run.journey.supplies = 13
	Run.party[1].case.stow(Items.gear("Spatha"))
	Run.party[2].hp = 5.0
	Tension.value = 31.0
	Run.map = DungeonMap.generate(41, 2)
	Run.current_id = 3
	var before := {}
	for prop in Run.get_property_list():
		if prop.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and not prop.name in Saves.SKIP:
			before[prop.name] = Saves.pack(Run.get(prop.name))
	Saves.save_run("road")
	check(Saves.has_run() and Saves.slots().any(func(m: Dictionary) -> bool: return m.id == first and m.trip), "the trip is saved, and the list says so")
	Run.start_party(HeroKits.fill_party(HeroKits.companions()[2]), 99, "barrow", true)
	Run.journey = null
	Tension.value = 0.0
	check(Saves.load_run() == "road", "picked up on the road")
	var differ: Array[String] = []
	for name: String in before:
		if JSON.stringify(JSON.from_native(before[name])) != JSON.stringify(JSON.from_native(Saves.pack(Run.get(name)))):
			differ.append(name)
	check(differ.is_empty(), "every part of the run comes back the same %s" % [differ])
	check(Run.coins == 77 and Run.journey.supplies == 13 and Run.party[1].case.items().any(func(it: Dictionary) -> bool: return it.get("name", "") == "Spatha") and is_equal_approx(Run.party[2].hp, 5.0) and is_equal_approx(Tension.value, 31.0),
		"coin, the wagon's supplies, a pack's sword, a hero's wounds, the Tension")
	check(Run.map is DungeonMap and Run.map.nodes.size() > 0 and Run.current_id == 3 and Run.party[0].case is Backpack, "the dungeon's chart and the packs are themselves again")
	Saves.clear_run()
	check(not Saves.has_run(), "a finished trip clears its save")
	check(Saves.unpack({"$class": "res://tests/test_suite.gd", "$props": {}}) == null, "a save names only the game's own classes")
	Saves.slot = ""


func _seat_key(code: Key) -> InputEventKey:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.pressed = true
	return e


func _seat_pad(device: int, button: JoyButton) -> InputEventJoypadButton:
	var e := InputEventJoypadButton.new()
	e.device = device
	e.button_index = button
	e.pressed = true
	return e


func _test_players_screen() -> void:
	section("who's playing: taking a player out, and going back")
	Controls.set_seats([])
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main._loading = false
	main._offline()
	await ticks(1)
	var s: PlayersScreen = main._ui.get_child(0)
	s._input(_seat_pad(0, JOY_BUTTON_A))
	s._input(_seat_key(KEY_ENTER))
	check(s.devices == [0, Seat.KEYBOARD], "a controller, then the keyboard by accident")
	s._input(_seat_pad(0, JOY_BUTTON_X))
	check(s.devices == [0], "the host takes the last player out")
	s._input(_seat_pad(0, JOY_BUTTON_X))
	check(s.devices == [0], "but never themselves")
	s._input(_seat_key(KEY_ENTER))
	s._input(_seat_key(KEY_BACKSPACE))
	check(s.devices == [0, Seat.KEYBOARD], "only the host may")
	s._input(_seat_key(KEY_ESCAPE))
	check(s.devices == [0], "Esc gives up the keyboard's own seat")
	s._input(_seat_key(KEY_ENTER))
	await ticks(2)
	check(s._removes[1].visible and not s._removes[2].visible, "a Remove button for each player seated")
	s._removes[1].pressed.emit()
	check(s.devices == [0], "and the mouse takes one out")
	s._input(_seat_pad(0, JOY_BUTTON_B))
	await ticks(1)
	check(main._ui.get_child(0) is MenuScreen and main._ui.get_child(0).heading == "New Party" and Controls.local_seats().size() == 1 and main._fresh_slot == "",
		"alone, B goes back to offline or online, not on to the party")
	main._offline()
	await ticks(1)
	main._ui.get_child(0)._input(_seat_key(KEY_ESCAPE))
	await ticks(1)
	check(main._ui.get_child(0).heading == "New Party" and main._fresh_slot == "", "and with nobody seated, Esc goes back too")
	# From the party table: the accidental second player goes, and everyone else keeps their hero.
	Controls.set_seats([0, Seat.KEYBOARD])
	main._new_party()
	var ready := HeroKits.companions()
	main._places[0].sheet = ready[0]
	main._places[1].sheet = ready[1]
	main._places[2].sheet = ready[2]
	main._party_table()
	await ticks(1)
	var entry: Array = main._ui.get_child(0).buttons.filter(func(b: Array) -> bool: return str(b[0]) == "Players at this screen: 2")
	check(entry.size() == 1, "the party table says how many play here")
	entry[0][1].call()
	await ticks(1)
	s = main._ui.get_child(0)
	s._input(_seat_pad(0, JOY_BUTTON_X))
	s._input(_seat_pad(0, JOY_BUTTON_START))
	await ticks(1)
	check(Controls.local_seats().size() == 1 and main._places.size() == 4 and main._places[0].sheet == ready[0] and main._places[1].kind == "ai"
		and main._places[1].sheet == ready[2] and not ready[1] in main._places.map(func(p: Dictionary) -> CharacterSheet: return p.sheet),
		"Player 2 and their hero are gone, Player 1 and the companion stay")
	Controls.set_seats([0, Seat.KEYBOARD])
	main._new_places()
	main._places[0].sheet = ready[0]
	main._places[1].sheet = ready[1]
	main._table_players()
	await ticks(1)
	s = main._ui.get_child(0)
	s._input(_seat_pad(0, JOY_BUTTON_B))
	s._input(_seat_key(KEY_ENTER))
	await ticks(1)
	check(main._places[0].sheet == ready[1] and main._places[0].kind == "player", "if Player 1 leaves, Player 2 keeps their own hero")
	main._table_players()
	await ticks(1)
	main._ui.get_child(0)._input(_seat_key(KEY_ESCAPE))
	await ticks(1)
	check(main._ui.get_child(0).heading == "New Party" and main._places[0].sheet == ready[1], "backing out changes nothing")
	main._drop_fresh_slot()
	main.queue_free()
	Controls.set_seats([])
	await ticks(2)


func _test_party_table() -> void:
	section("New Party: the party table, the starting area, and Load Game picking it up")
	Controls.set_seats([Seat.KEYBOARD])
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main._loading = false
	main._new_party()
	check(main._places.size() == HeroKits.PARTY_SIZE and main._places[0].kind == "player" and main._places.slice(1).all(func(p: Dictionary) -> bool: return p.kind == "ai" and p.sheet == null),
		"one player's place, three empty companions' places")
	var slot := Saves.slot
	check(slot != "" and Saves.meta().name == "A new party", "a new party has a save of its own")
	main._party_sets_out()
	check(_texts(main._ui).has("Player 1: choose a hero"), "nobody sets out without a hero")
	main._choose_place(0)
	var ready: String = HeroKits.companions()[3].name
	check(_menu_press(main, ready), "a ready-made hero to play")
	main._choose_companion(1)
	check(_menu_press(main, HeroKits.companions()[0].name), "a companion, picked by name")
	main._fill_places()
	var names: Array = main._places.map(func(p: Dictionary) -> String: return (p.sheet as CharacterSheet).name if p.sheet else "")
	check(not "" in names and names[0] == ready and names[1] == HeroKits.companions()[0].name, "the rest filled with our companions (%s)" % [names])
	main._choose_companion(3)
	_menu_press(main, "Leave the place empty")
	check(main._places[3].sheet == null, "and a place can be left empty")
	main._party_sets_out()
	var areas: Array = _texts(main._ui)
	check(areas.has("Harrow's Ford") and areas.has("Thornwick") and areas.has("The endless dungeon (practice)"), "then where to start: the towns (%s)" % [areas])
	main._start_at("fernhollow")
	await _town_ready(main)
	check(Run.party.size() == 3 and Run.party[0].data.name == ready and Run.party[1].data.name == HeroKits.companions()[0].name and main._level is TownLevel,
		"three go, in the table's order, and the trip starts in town")
	check(Saves.meta().name == "%s's party" % ready, "the save takes the lead hero's name")
	Run.coins = 123
	main._autosave("town")
	check(Saves.has_run() and String(Saves.meta().where) == "in Thornwick", "a Term's end saves the trip, and where it is")
	# A camp in a dungeon or on the road is written once the party steps away from the fire.
	var had_map: DungeonMap = Run.map
	Run.map = DungeonMap.generate(Run.seed_value, 1)
	main._save_due = "dungeon"
	main.show_map()
	check(main._save_due == "" and String(Saves.meta().where).begins_with("in "), "back on the dungeon's chart after a camp: saved (%s)" % Saves.meta().where)
	Run.journey = Journey.out_to("fernhollow", Run.seed_value)
	main._save_due = "road"
	main._next_leg()
	check(String(Saves.meta().where).begins_with("on the road"), "back on the road after a night: saved (%s)" % Saves.meta().where)
	Run.journey = null
	Run.map = had_map
	main._autosave("town")
	main.queue_free()
	await ticks(2)
	Run.coins = 0
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main._loading = true
	main._load_list()
	check(_texts(main._ui).has("%s's party" % ready) and _texts(main._ui).has("Delete Saves"), "Load Game lists it, and Delete Saves")
	main._open_slot(slot)
	await _town_ready(main)
	check(Run.coins == 123 and Run.party.size() == 3 and main._level is TownLevel, "and picks the trip up in town, coin and all")
	main._end("Done", [] as Array[String])
	check(not Saves.has_run(), "a trip's end clears the save")
	main._open_slot(slot)
	await ticks(1)
	check(main._places[0].kind == "player" and _texts(main._ui).any(func(t: String) -> bool: return t.begins_with("Player 1")), "with no trip, Load Game goes to the party table")
	main._delete_saves()
	_menu_press(main, "%s's party" % ready)
	_menu_press(main, "Delete it for good")
	check(not Saves.slots().any(func(m: Dictionary) -> bool: return m.id == slot), "Delete Saves, confirmed: gone")
	Saves.slot = ""
	main.queue_free()
	await ticks(2)


## Until the level main just opened has finished building (navigation and all).
func _town_ready(main: Node) -> void:
	for i in 600:
		if main._level and main._level.ready_to_play:
			return
		await get_tree().physics_frame


func _texts(node: Node) -> Array:
	var out: Array = []
	if node is Button:
		out.append((node as Button).text)
	for child in node.get_children():
		out.append_array(_texts(child))
	return out


func _test_playtest_ready() -> void:
	section("Ready for playtests: How to play, a new household, the build check")
	check(Net.build() > 0 and Net.build() == Net.build(), "the build has a fingerprint, the same every time it's asked")
	check(Net.unreachable().contains(str(Net.PORT)), "a failed join says which port to forward")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.show_title()
	var title: Array = _texts(main._ui)
	check(title.slice(0, 6) == ["New Party", "Load Game", "Settings", "How to play", "How it works", "Quit"], "the title: New Party, Load Game, Settings, How to play, How it works, Quit (%s)" % [title])
	main.show_settings()
	var settings: Array = _texts(main._ui)
	check(settings.has("Controls") and settings.any(func(t: String) -> bool: return t.begins_with("Graphics")) and settings.has("Sound"), "Settings holds Controls, Graphics and Sound")
	main._ask_way(false)
	check(_texts(main._ui).slice(0, 2) == ["Offline", "Online"], "New Party asks offline or online")
	main.show_online()
	check(_texts(main._ui).has("Host a game") and _texts(main._ui).has("Join a game"), "and online, host or join")
	main.take_contract("barrow")
	check(not _texts(main._ui).has("Start a new household"), "a new household is a New Party now, not a button on the hero list")
	var plain := CharacterSheet.from_dict(HeroKits.companions()[0].to_dict())
	plain.id = ""
	plain.name = "Keeper"
	Roster.add(plain)
	Roster.remove(plain.id)
	main.queue_free()
	await ticks(2)


func _test_dice_asked() -> void:
	section("Luck and Omen: the player's choice on a failed check")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	check(not Journey.chooser.is_valid(), "under a test, nobody is asked: the dice decide")
	Run.start_party(HeroKits.fill_party(HeroKits.companions()[1]), 36, "barrow", true)
	var j := Journey.new()
	var asked: Array = []
	var answers: Array[int] = []
	Journey.chooser = func(who: int, heading: String, lines: Array[String], choices: Array) -> int:
		asked.append({"who": who, "heading": heading, "choices": choices.map(func(c: Array) -> String: return c[0])})
		return answers.pop_front() if not answers.is_empty() else -1
	Run.ask_luck = true
	Run.ask_omen = true
	# Luck: short by 2, with 5 to spend
	var box: Dictionary = Run.party[0]
	box["luck"] = 5
	answers.assign([-1])  # backing out keeps the roll
	var total: int = await j._lucky(0, "STR (Athletics)", 10, 12, 14)
	check(asked.size() == 1 and asked[0].choices[0].begins_with("Spend Luck") and asked[0].choices[-1] == "Keep the roll", "Luck that could save it: asked first (%s)" % str(asked))
	check(total == 12 and int(box.luck) == 5, "kept: no Luck spent, still failed")
	check(asked[0].choices.has("Roll the d20 again for %d Luck" % Luck.REROLL), "with 3 Luck, a reroll is offered too")
	asked.clear()
	answers.assign([0])
	total = await j._lucky(0, "STR (Athletics)", 10, 12, 14)
	check(asked.size() == 1 and int(box.luck) < 5 and (total >= 14 or int(box.luck) == 0), "spent: Luck goes in until it's enough")
	asked.clear()
	box["luck"] = 5
	Run.ask_luck = false
	total = await j._lucky(0, "STR (Athletics)", 10, 12, 14)
	check(asked.is_empty() and int(box.luck) < 5, "with the question off, Luck is spent for you")
	Run.ask_luck = true
	box["luck"] = 0
	total = await j._lucky(0, "STR (Athletics)", 10, 12, 14)
	check(asked.is_empty(), "no Luck to spend: nothing asked")
	# Omen: short by 4
	Run.omen = 0
	answers.assign([3])  # up to 1, 2, 3, or take the failure
	var result: Array = await j._omen(0, "CHA (Oration)", 10, 14)
	check(asked.size() == 1 and asked[0].choices.size() == 4 and asked[0].choices[-1] == "Take the failure", "Omen that could save it: asked how many (%s)" % str(asked))
	check(result == [false, 10] and Run.omen == 0, "the failure taken: the dungeon gets nothing")
	asked.clear()
	answers.assign([0])
	result = await j._omen(0, "CHA (Oration)", 10, 14)
	check(Run.omen == 1 or Run.omen == 1 + Run.RECKONING_OMEN, "up to 1: one die rolled, and it goes to the dungeon (and a Reckoning on a 1)")
	asked.clear()
	Run.omen = 0
	Run.omen_call = 3
	answers.assign([3])
	result = await j._omen(0, "CHA (Oration)", 10, 17)
	check(asked.size() == 1 and asked[0].choices.size() == 3, "short by 7: it takes two dice at least, so the choices start there")
	asked.clear()
	Run.ask_omen = false
	result = await j._omen(0, "CHA (Oration)", 10, 14)
	check(asked.is_empty() and Run.omen == 0, "with the question off, never Omen, whatever the old call was")
	Run.ask_omen = true
	result = await j._omen(0, "CHA (Oration)", 10, 40)
	check(asked.is_empty(), "past saving: nothing asked")
	# A whole check: nothing can save a 99
	box["luck"] = 9
	result = await j.hero_test(0, "STR (Athletics)", 99)
	check(asked.is_empty() and not result[0], "a check nothing could save asks nothing")
	asked.clear()
	result = j.hero_test_now(0, "STR (Athletics)", 22)
	check(asked.is_empty(), "a check made where nothing can stop decides for itself")
	Journey.chooser = Callable()
	Run.omen_call = 1
	# The question on screen: over whatever was there, which comes back after
	main.show_title()
	await ticks(1)
	var got := [-2]
	var ask := func() -> void:
		got[0] = await main._choose_dice(0, "Hale's STR (Athletics) failed", ["12 against 14: short by 2."] as Array[String],
			[["Spend Luck", "x"], ["Keep the roll", "y"]])
	ask.call()
	await ticks(1)
	var title: MenuScreen = null
	for child in main._ui.get_children():
		if child is MenuScreen and child.heading == "The Black Bloom":
			title = child
	check(get_tree().paused and title != null and not title.visible and _texts(main._ui).has("Keep the roll"), "the question waits over the paused game, the menu below hidden")
	for b in main._ui.find_children("*", "Button", true, false):
		if (b as Button).text == "Keep the roll":
			(b as Button).pressed.emit()
	await ticks(2)
	check(got[0] == 1 and title.visible and not _texts(main._ui).has("Keep the roll"), "answered: the choice comes back, and the menu below with it")
	check(main._luck_omen_label() == "Luck and Omen: ask me", "the pause menu says the questions are on")
	Run.ask_omen = false
	check(main._luck_omen_label() == "Luck: ask me, Omen: never", "and when one is off (%s)" % main._luck_omen_label())
	Run.ask_omen = true
	check(main.HOW_TO_PLAY.any(func(l: String) -> bool: return l.contains("orders")) and main.HOW_TO_PLAY.any(func(l: String) -> bool: return l.begins_with("Failed checks")),
		"How to play tells of the wagon's orders and failed checks")
	main.queue_free()
	await ticks(2)
	get_tree().paused = false


func _test_board() -> void:
	section("the contract board: Banish jobs by rank")
	check(Board.rank_for(1) == 4 and Board.rank_for(3) == 6 and Board.rank_for(9) == 12, "the rank die follows the party's level, d4 to d12")
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var offers := Board.offers("barrow", 4, rng)
	check(offers.size() == Board.OFFERS and offers.map(func(o: Dictionary) -> int: return o.die) == [4, 6, 8], "three offers: one below the party's rank, one at it, one above")
	var kinds := {}
	for i in 60:
		var one := Board.job(["barrow", "fernhollow", "workings"][i % 3], Board.RANKS[i % 5], rng)
		kinds[one.client_kind] = true
		if int(one.pay) != int(Board.PAY[one.die]) or int(one.days) > Run.LONGEST_DEADLINE or int(one.cards) != Board.TRAVEL[one.die] * Board.CARDS_A_DAY:
			check(false, "a job's pay, deadline and road follow its die (%s)" % str(one))
			break
		if (one.client_kind == "faction") != (String(one.client) != "") or not one.opening in Board.OPENINGS or not String(one.client_name).contains(" of "):
			check(false, "a client is a Faction only if it's a Faction's job, and opens with a term (%s)" % str(one))
			break
	check(kinds.size() == 3, "clients: the town's Factions, the town, and its Great House (%s)" % str(kinds.keys()))
	check(Board.label(offers[1]).begins_with("Challenging %s, " % Board.KIND_NAME[offers[1].kind]) and Board.label(offers[1]).ends_with("coin") and Board.label(offers[1]).length() <= 32, "how the board shows one: %s" % Board.label(offers[1]))
	check(Board.tension_line(4) == "Most Tension 45 (Stirring)" and Board.tension_line(12) == "Most Tension 100 (In Bloom)" and Board.difficulty(10) == "Dangerous", "each difficulty says how far its Tension can climb")
	check(offers[0].intro[1] != offers[1].intro[1] and offers[1].intro[1] != offers[2].intro[1] and offers[0].intro[1] != offers[2].intro[1]
		and offers[0].name != offers[1].name, "no two notices alike")
	var faction_job := {"client": "x"}
	check("standing" in Board.terms_for(faction_job) and not "good_word" in Board.terms_for(faction_job), "Standing is a Faction's to give")
	check("good_word" in Board.terms_for({"client": ""}) and not "standing" in Board.terms_for({"client": ""}), "Good Word a town's or a House's")
	# The chart by rank
	for die: int in Board.RANKS:
		var map := DungeonMap.job(die * 7, die, "crypt")
		var places := map.nodes.filter(func(n: Dictionary) -> bool: return n.kind != "surface")
		var hearts := map.nodes.filter(func(n: Dictionary) -> bool: return n.kind == "heart")
		var stair := 1 if Board.step(die) >= DungeonMap.LOWER_FROM else 0
		check(places.size() == die + stair and hearts.size() == 1 and map.nodes[-1].kind == "heart" and map.nodes[0].kind == "surface",
			"a d%d job is %d places, the heart last%s" % [die, die, " (and the stair between its levels)" if stair else ""])
		check(map.nodes.all(func(n: Dictionary) -> bool: return n.look == "crypt" and n.race == "crypt"), "every place in the region's look and people")
	var d12 := DungeonMap.job(3, 12, "wildwood")
	check(d12.nodes.filter(func(n: Dictionary) -> bool: return n.kind == "camp").size() == 2, "a camp for every four places or so")
	check(d12.nodes[-1].threat > DungeonMap.job(3, 4, "wildwood").nodes[-1].threat, "the higher the die, the worse what waits")
	# Taking one, talking it over, walking away
	Run.start_party(HeroKits.companions(), 41, "barrow", true)
	var own_pay: int = Run.job_info().pay
	check(Run.board_here().size() == 3 and Run.board_shut() == "", "a new town's board: three jobs, and nothing to stop you")
	check(not Run.terms_open().any(func(t: String) -> bool: return t in Board.BOARD_TERMS), "the town's own job talks over the old terms only")
	var pick: Dictionary = Run.board_here()[2]
	Run.take_board(2)
	check(Run.job_info().pay == pick.pay and Run.job_info().client_name == pick.client_name and Run.job_info().name == pick.name, "a board job lies over the town's own")
	check(Run.map.nodes[-1].kind == "heart" and Run.map.nodes.size() == pick.die + 1, "and its dungeon is the job's")
	check(Run.terms_open() == Board.terms_for(Run.job_info()), "with the board's own terms to talk over")
	Run.drop_board()
	check(Run.job_info().pay == own_pay and Run.board_job.is_empty() and Run.map.nodes[-1].kind == "barrow", "walked away: the town's own job is back")
	# Shaken on, done, paid
	Run.take_board(0)
	var seed: int = Run.board_job.seed
	var agreed: Array[String] = ["supplies", "influence", "fame", "good_word" if Run.board_job.client == "" else "standing"]
	Run.take_job(agreed)
	check(Run.board_shut() != "", "one board job at a time")
	var j := Journey.out_to("barrow", 9)
	check(j.deck.size() == int(Run.board_job.cards) or j.deck.size() == int(Run.board_job.cards) + 1, "the road there is as long as the job says (%d)" % j.deck.size())
	check(j.goal == Run.board_job.name, "and leads to it")
	check(Run.pay_owed() == int(Run.board_job.pay) - Board.INFLUENCE_PAY, "Influence: 100 less pay")
	check(Run.job_limelight() == int(Run.board_job.limelight) * 2, "Fame: the Limelight bonus doubles")
	var before := Run.influence_of(0)
	var said := Run.board_rewards()
	check(Run.influence_of(0) == before + Board.INFLUENCE_GAIN and said.size() >= 1, "and 2 Influence each, paid with the job")
	Run.job = "done"
	check(Run.settle_board() and Run.board_job.is_empty() and Run.job == "", "settled: the town's own job back as it was")
	check(Run.board_here().size() == 3 and not Run.board_here().any(func(o: Dictionary) -> bool: return o.seed == seed), "the job comes down, and a new one goes up")
	var oldest: Dictionary = Run.board_here()[0]
	Run.board_term()
	check(Run.board_here().size() == 3 and not oldest in Run.board_here(), "each Term: the oldest notice down, a new one up")
	# In town: the board beside the inn
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main._starting_area()
	await ticks(1)
	check(_texts(main._ui).has("Thornwick") and main._ui.get_child(-1).buttons.any(func(b: Array) -> bool: return str(b[2] if b.size() > 2 else "").contains("contract board")),
		"every starting town has its contract board")
	main.take_contract("fernhollow", true)
	main.begin_with(HeroKits.companions()[0], 52, true)
	await ticks(3)
	while main._level is TownLevel and not (main._level as TownLevel).ready_to_play:
		await get_tree().physics_frame
	check(main._level is TownLevel and (main._level as TownLevel).marks.has("board"), "every town has its board (%s)" % str(main._level.marks.keys() if main._level is TownLevel else main._level))
	check(_texts(main._ui).any(func(t: String) -> bool: return Board.DIFFICULTY.values().any(func(w: String) -> bool: return t.begins_with(w)) and t.ends_with(" coin")), "and the run opens on it")
	var up: Dictionary = Run.board_here()[1]
	main._take_board(1)
	await ticks(2)
	var talk: Array = main._ui.get_children().filter(func(c: Node) -> bool: return c is MenuScreen and (c as MenuScreen).heading == up.client_name)
	check(main._offer == [up.opening] and not talk.is_empty(), "the client opens with a term: %s" % up.opening)
	main._not_yet()
	check(Run.board_job.is_empty() and main._offer == ["supplies"], "Not yet: back on the board")
	main.queue_free()
	await ticks(2)
	get_tree().paused = false


func _test_board_levels() -> void:
	section("the heart of a board job, in every region")
	for region: String in ["crypt", "wildwood", "deep"]:
		Run.start_party(HeroKits.companions(), 61, "barrow")
		Run.board_job = {"region": region, "die": 6, "seed": 7, "tension": 45.0}
		var map := DungeonMap.job(11, 6, region)
		var level := await _enter(map.nodes[-1]) as HeartLevel
		check(level != null and level.region() == region, "%s: the heart opens" % region)
		if level == null:
			continue
		check(level.packs.size() == 2 and level.packs[1].members.size() >= 2, "%s: a pack on the stair, and the Bloom's best over the flower" % region)
		var nav := level.get_world_3d().navigation_map
		var goal := level._ground(level._spot(HeartLevel.Room.HEART, "Foreman").origin)
		var path := NavigationServer3D.map_get_path(nav, level.entrance_point(), goal, true)
		check(not path.is_empty() and path[-1].distance_to(goal) < 0.6, "%s: you can walk down to it" % region)
		_put_in(level, HeartLevel.Room.HEART, "Heart", 1.0)
		level._heart.use(level.heroes[0])
		check(level.banished, "%s: cut, and it's done" % region)
		level.free()
		var middle: Dictionary = map.nodes.filter(func(n: Dictionary) -> bool: return n.kind in ["den", "crossing", "cache", "camp"])[0]
		var place := await _enter(middle)
		check(place.tiles.size() >= 3 and place.tiles.all(func(t: Variant) -> bool: return region == "deep" or String(t.path).contains("/crypt/" if region == "crypt" else "/ruin/")),
			"%s: its places stitched from the region's tiles" % region)
		place.free()
		Tension.reset()
	Run.board_job = {}


func _test_board_kinds() -> void:
	section("the board's kinds: Banish, Hunt, Retrieve, Survey")
	var rng := RandomNumberGenerator.new()
	var seen := {}
	var one_banish := true
	for s in 40:
		rng.seed = s
		var offers := Board.offers(["barrow", "fernhollow", "workings"][s % 3], 1 + s % 9, rng)
		one_banish = one_banish and offers.filter(func(o: Dictionary) -> bool: return o.kind == "banish").size() == 1
		for o: Dictionary in offers:
			seen[o.kind] = true
			if o.kind == "hunt" and not (o.has("quarry") and Enemies.DATA.has(o.quarry.id) and String(o.intro[0]).contains(o.quarry.name)):
				check(false, "a Hunt names its quarry (%s)" % str(o))
			if o.kind == "survey" and int(o.marks) != Board.step(o.die):
				check(false, "a Survey's marks follow the die (%s)" % str(o))
			if o.kind == "retrieve" and o.has("relic") == o.has("captive"):
				check(false, "a Retrieve is a thing or a person (%s)" % str(o))
	check(one_banish, "every board has one Banish")
	check(seen.size() == 4, "and the rest Hunts, Retrieves and Surveys (%s)" % str(seen.keys()))
	var hunt := DungeonMap.job(5, 8, "crypt", "hunt")
	var lairs := hunt.nodes.filter(func(n: Dictionary) -> bool: return n.get("job", "") == "lair")
	check(lairs.size() == 1 and lairs[0].kind == "den" and lairs[0].layer > 0 and lairs[0].layer < hunt.nodes[-1].layer, "a Hunt's lair: one den, between the way in and the heart")
	check(hunt.nodes[-1].kind == "heart", "and the heart still at the bottom")
	var rescue := DungeonMap.job(5, 6, "wildwood", "retrieve", true)
	check(rescue.nodes.filter(func(n: Dictionary) -> bool: return n.get("job", "") == "hold" and n.get("captive_here", false)).size() == 1, "a Retrieve's hold, with the lost one in it")
	var survey := DungeonMap.job(5, 10, "deep", "survey")
	var depth := survey.nodes.filter(func(n: Dictionary) -> bool: return n.get("job", "") == "depth")
	check(not depth.is_empty() and depth.all(func(n: Dictionary) -> bool: return n.layer == survey.nodes[-1].layer - 1), "a Survey's depth: the layer above the heart")
	check(survey.nodes.all(func(n: Dictionary) -> bool: return n.get("survey_mark", false) == not n.kind in ["surface", "heart"]), "a mark to set in every place")
	check(survey.nodes.all(func(n: Dictionary) -> bool: return MapScreen.KIND_MARK.has(n.kind) and Lexicon.COLOR.has(n.race) and Enemies.PEOPLE.has(n.race)),
		"the chart can draw every place and say who's in it")


## A board job of this kind taken in this town, on a fresh run.
func _board_job(kind: String, town: String, die: int, captive := false) -> Dictionary:
	Run.start_party(HeroKits.companions(), 81, town, true)
	var rng := RandomNumberGenerator.new()
	var job := {}
	for s in 50:
		rng.seed = s
		job = Board.job(town, die, rng, kind)
		if kind != "retrieve" or job.has("captive") == captive:
			break
	Run.boards[Run.contract] = [job]
	Run.take_board(0)
	var agreed: Array[String] = ["supplies"]
	Run.take_job(agreed)
	return job


func _test_tension_die() -> void:
	section("the Tension Die: a job's cap, a quiet hour, the Followers' camp, Serenity")
	Run.start_party(HeroKits.companions(), 81, "barrow", true)
	check(Tension.ceiling() == 100.0, "the town's own contract has the whole scale")
	_board_job("banish", "barrow", 4)
	Tension.held = false
	Tension.reset(80.0)
	check(Tension.value == 45.0 and Tension.ceiling() == 45.0, "a d4 starts no higher than its cap: %d" % roundi(Tension.value))
	Tension.add(30.0, "noise")
	check(Tension.value == 45.0 and Tension.tier() == Tension.Tier.STIRRING, "and never gets past Stirring")
	for die: int in Board.RANKS:
		check(Board.CAP[die] >= Board.TENSION[die], "a d%d starts under its cap" % die)
	check(Board.CAP[12] == 100.0, "a d12 can go all the way")
	# A quiet hour
	Tension.reset(30.0)
	Tension.fighting = false
	Tension.tick(Tension.SETTLE)
	var settled := Tension.value
	check(settled > 30.0, "for a minute after the noise the Bloom still stirs")
	Tension.tick(60.0)
	check(is_equal_approx(Tension.value, settled), "then the passive climb stops while it's quiet")
	Tension.tick(Tension.QUIET_AFTER - Tension.SETTLE - 59.0)
	check(is_equal_approx(Tension.value, settled - Tension.QUIET_STEP), "three quiet minutes lower it a step: %.1f" % Tension.value)
	Tension.tick(100.0)
	Tension.add(Tension.KILL, "Blood spilled")
	check(Tension.quiet == 0.0, "anything that raises it breaks the quiet")
	Tension.fighting = true
	Tension.quiet = 100.0
	Tension.tick(1.0)
	check(Tension.quiet == 0.0, "and so does a fight")
	Tension.fighting = false
	# The Followers' camp
	check(Run.rest_tension() == Tension.REST, "camping alone, hours pass and the Bloom stirs")
	var f := Run.crew.recruit("sellsword")
	Run.crew.assign(f, Followers.SIDE)
	check(Run.rest_tension() == -Tension.QUIET_STEP, "with Followers keeping the camp it settles a step")
	Tension.reset(30.0)
	Run.rest()
	check(is_equal_approx(Tension.value, 30.0 - Tension.QUIET_STEP), "and a rest lowers it")
	# Serenity between visits
	Run.job = "unfinished"
	Run.come_home(40.0)
	check(Run.serenity_left() == 40.0, "back the same day, the crypt is as awake as you left it")
	Run.watch += Run.WATCHES_A_DAY
	check(Run.serenity_left() == 0.0, "a night away, and the mindless dead have forgotten you")
	_board_job("banish", "fernhollow", 4)
	Run.job = "unfinished"
	Run.come_home(40.0)
	Run.watch += Run.WATCHES_A_DAY * 2
	check(Run.serenity_left() == 40.0 - Tension.QUIET_STEP * 2, "the cunning calm a step a day: %.0f" % Run.serenity_left())
	# The deadline leaves room for a trip home and back
	for die: int in Board.RANKS:
		check(Board.deadline(die) >= Board.TRAVEL[die] * 4 + 2, "a d%d's %d days leave room to go home and back" % [die, Board.deadline(die)])
	Tension.reset()


func _test_deep_jobs() -> void:
	section("deep jobs: two levels, who's down there, a Nemesis, finer treasure, the warning")
	for die: int in Board.RANKS:
		for region: String in ["crypt", "wildwood", "deep"]:
			for kind: String in Board.KINDS:
				var map := DungeonMap.job(die * 31 + region.length(), die, region, kind)
				var gates := map.nodes.filter(func(n: Dictionary) -> bool: return n.kind == "gate")
				if Board.step(die) < DungeonMap.LOWER_FROM:
					check(gates.is_empty() and not map.nodes.any(func(n: Dictionary) -> bool: return n.lower), "a d%d %s is one level" % [die, region])
					continue
				check(gates.size() == 1 and int(gates[0].lanes) == 1, "a d%d %s %s has one stair down" % [die, region, kind])
				var gate: Dictionary = gates[0]
				var below := map.nodes.filter(func(n: Dictionary) -> bool: return n.lower)
				check(below.all(func(n: Dictionary) -> bool: return int(n.layer) > int(gate.layer)) and map.nodes[-1].lower, "everything past it is the lower level, the heart too")
				var camps := map.nodes.filter(func(n: Dictionary) -> bool: return n.kind == "camp")
				check(camps.any(func(n: Dictionary) -> bool: return n.lower) and camps.any(func(n: Dictionary) -> bool: return not n.lower), "a camp on each level")
				check(not gate.has("job") and below.all(func(n: Dictionary) -> bool: return n.kind == "heart" or int(n.chain) == 5 + mini(Board.step(die) - 1, 2)), "the job isn't on the stair; the places below are longer")
				var next: int = gate.links.filter(func(id: int) -> bool: return map.nodes[id].lower)[0]
				check(map.held(gate.id, next), "the stair is held until it's cleared")
				DungeonMap.secure(gate)
				check(not map.held(gate.id, next), "then the way down is open")
	check(not DungeonMap.generate(5, 3).held(0, 1), "the endless dungeon's gate holds nothing back")
	# Who turns up at each die
	check(not "ghoul" in Enemies.pool("crypt", 4) and "ghoul" in Enemies.pool("crypt", 6), "ghouls from a d6")
	check(not "giant_spider" in Enemies.pool("wildwood", 4) and not "bloom_ooze" in Enemies.pool("wildwood", 4), "spiders and oozes from a d6")
	check(Enemies.pool("workings", 4) == ["taken_miner", "taken_miner"], "only the taken at a d4 in the Workings")
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var all: Array[String] = []
	for i in 40:
		all.append_array(Enemies.compose("crypt", 4, false, rng, 4))
	check(not "ghoul" in all, "a d4 crypt sends rats, skeletons and zombies")
	# A Nemesis at the top
	var at10 := 0
	for s in 60:
		var job := {"die": 10, "seed": s, "region": "crypt"}
		at10 += int(not Run.job_nemesis(job).is_empty())
		if s < 3:
			check(Run.job_nemesis({"die": 8, "seed": s, "region": "crypt"}).is_empty(), "never at a d8")
	check(at10 > 10 and at10 < 30, "one d10 in three has a Nemesis in it: %d of 60" % at10)
	var hunter := Run.job_nemesis({"die": 12, "seed": 1, "region": "crypt"})
	check(hunter.shape == "king" and hunter.charge == Board.NEMESIS_CHARGE[12], "a d12 always: the Hollow King in a crypt")
	check(Run.job_nemesis({"die": 12, "seed": 1, "region": "wildwood"}).shape == "hound" and Run.job_nemesis({"die": 12, "seed": 1, "region": "deep"}).shape == "eater", "the Hound in the wood, the Eater in the deep")
	for shape: String in Board.NEMESIS_SHAPE.values():
		check(Nemeses.SHAPES.has(shape), "%s is a Nemesis" % shape)
	_board_job("banish", "barrow", 12)
	check(not Run.nemesis.is_empty() and Run.nemesis.shape == "king", "taking a d12 job, its Nemesis is waiting")
	check(Run.loot_step() == 2 and Treasure.better("Low", Run.loot_step()) == "High" and Treasure.better("Amazing", 1) == "Amazing", "a d12's chests are two steps finer")
	var piece := Treasure.roll(rng, 0.0, "", Run.loot_step())
	check(Treasure.QUALITIES.find(piece[2]) >= 2, "no Junk in a d12's chests: %s" % piece[2])
	Run.drop_board()
	check(Run.nemesis.is_empty() and Run.loot_step() == 0, "walking away from it, nothing follows")
	_board_job("banish", "barrow", 8)
	check(Run.loot_step() == 1, "a d8's a step finer")
	# The warning
	check(Board.beyond({"die": 6}, 1.0) and not Board.beyond({"die": 4}, 2.0) and not Board.beyond({"die": 8}, 5.0), "a job above the party's rank is beyond them")
	check(Board.level_for(4) == 1 and Board.level_for(8) == 5 and Board.level_for(12) == 9, "the level each die wants")


func _test_deep_levels() -> void:
	section("deep jobs in play: the stair, the lower level's look, the chart")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	_board_job("banish", "barrow", 10)
	var gate: Dictionary = Run.map.nodes.filter(func(n: Dictionary) -> bool: return n.kind == "gate")[0]
	var lower: Dictionary = Run.map.nodes.filter(func(n: Dictionary) -> bool: return n.lower and n.kind != "heart")[0]
	var level := await _enter(gate)
	check(level._guarded(), "the stair's place has a leader in its last room")
	level.free()
	level = await _enter(lower)
	check(level._environment.ambient_light_color == NodeLevel.LOWER_AMBIENT, "below the stair the air is colder and darker")
	level.free()
	level = await _enter(Run.map.nodes[1])
	check(level._environment.ambient_light_color != NodeLevel.LOWER_AMBIENT, "above it, as ever")
	var faller: Fighter = level.packs[0].members[0]
	faller.global_position.y = NodeLevel.OUT_OF_THE_WORLD - 20.0
	await ticks(32)
	check(faller.state == Fighter.State.DEAD, "a foe that falls out of the world is dead, not lurking where nobody can reach")
	level.free()
	Run.current_id = gate.id
	main.show_map()
	await ticks(2)
	var chart: Node = main.find_children("*", "MapScreen", true, false)[0]
	var down: int = gate.links.filter(func(id: int) -> bool: return Run.map.nodes[id].lower)[0]
	chart._selected = down
	var went := []
	chart.travel.connect(func(id: int) -> void: went.append(id))
	chart._confirm()
	check(went.is_empty(), "the chart won't take you down a held stair")
	DungeonMap.secure(gate)
	chart._confirm()
	check(went == [down], "once it's cleared, down you go")
	main.queue_free()
	await ticks(1)


func _test_hunt() -> void:
	section("a Hunt: the quarry, its trophy, home")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	var job := _board_job("hunt", "fernhollow", 6)
	var lair: Dictionary = Run.map.nodes.filter(func(n: Dictionary) -> bool: return n.get("job", "") == "lair")[0]
	Tension.reset(40.0)
	var level := await _enter(lair)
	var quarry: Array = []
	for pack in level.packs:
		for m in pack.members:
			if m.has_meta("quarry"):
				quarry.append(m)
	check(quarry.size() == 1 and quarry[0].display_name == Board._cap(job.quarry.name), "the quarry is there, by name: %s" % job.quarry.name)
	if quarry.is_empty():
		level.free()
		main.queue_free()
		return
	var plain := Fighter.spawn(job.quarry.id, Enemies.data_now(job.quarry.id), Fighter.Faction.DENIZEN)
	check(quarry[0].max_hp > plain.max_hp * 1.5, "and worse than others of its kind (%d against %d)" % [quarry[0].max_hp, plain.max_hp])
	plain.free()
	check(level._trophy != null and not level._trophy.enabled, "its trophy is nothing yet")
	check(not Run.job_ready(), "the job isn't done while it lives")
	level.quarry_fell(quarry[0])
	check(lair.get("quarry_dead", false) and level._trophy.enabled and level._trophy.visible, "dead: its trophy lies where it fell")
	level._trophy.use(level.heroes[0])
	check(Run.job_item() != "" and Run.job_ready(), "taken: %s, and the job's as good as done" % Run.job_item())
	level.free()
	Run.current_id = 0
	Run.from_town = true
	main._on_extract()
	await ticks(3)
	check(Run.job == "banished", "out of the dungeon with it: home to report")
	var coins := Run.coins
	main._steward()
	await ticks(2)
	check(Run.job == "done" and Run.coins > coins, "reported at the board: paid")
	main.queue_free()
	await ticks(2)
	get_tree().paused = false
	Tension.reset()


func _test_retrieve() -> void:
	section("a Retrieve: the relic, and the lost one")
	var job := _board_job("retrieve", "barrow", 6, false)
	var hold: Dictionary = Run.map.nodes.filter(func(n: Dictionary) -> bool: return n.get("job", "") == "hold")[0]
	Tension.reset(40.0)
	var level := await _enter(hold)
	var relics := level._props.filter(func(p: Interactable) -> bool: return p is JobPrize)
	check(relics.size() == 1 and relics[0].enabled and String(relics[0].prompt_for(level.heroes[0])).contains(job.relic.name), "the relic waits where the client said")
	relics[0].use(level.heroes[0])
	check(Run.job_ready(), "taken, it's the job item")
	level.free()
	var lost := _board_job("retrieve", "workings", 6, true)
	check(lost.has("captive") and Run.job_progress.captive.name == lost.captive.name, "a lost one to find: %s" % lost.captive.name)
	hold = Run.map.nodes.filter(func(n: Dictionary) -> bool: return n.get("job", "") == "hold")[0]
	level = await _enter(hold)
	var tied := level._props.filter(func(p: Interactable) -> bool: return p is Captive)
	check(tied.size() == 1, "tied up in the place the client named")
	if tied.is_empty():
		level.free()
		return
	tied[0].use(level.heroes[0])
	var walking := level.followers.filter(func(f: Fighter) -> bool: return f.has_meta("captive"))
	check(walking.size() == 1 and Run.job_progress.captive.with and not hold.captive_here and Run.job_ready(), "cut loose, they walk with you")
	walking[0].state = Fighter.State.DOWNED
	level._followers_out()
	check(not Run.job_progress.captive.with and hold.captive_here and not Run.job_ready(), "left lying, they stay where they fell")
	level.free()
	level = await _enter(hold)
	tied = level._props.filter(func(p: Interactable) -> bool: return p is Captive)
	check(tied.size() == 1, "and are there when you come back")
	tied[0].use(level.heroes[0])
	walking = level.followers.filter(func(f: Fighter) -> bool: return f.has_meta("captive"))
	level._follower_died(walking[0])
	check(Run.job_progress.captive.dead and not Run.job_ready(), "dead, there's nobody to bring home")
	level.free()
	Tension.reset()


func _test_survey() -> void:
	section("a Survey: marks, the depth, and the heart as you like it")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	var job := _board_job("survey", "barrow", 4)
	check(int(job.marks) == 1, "a d4 Survey wants one mark")
	var shallow: Dictionary = Run.map.nodes.filter(func(n: Dictionary) -> bool: return n.get("survey_mark", false) and n.get("job", "") != "depth")[0]
	Tension.reset(40.0)
	var level := await _enter(shallow)
	var marks := level._props.filter(func(p: Interactable) -> bool: return p is SurveyMark)
	check(marks.size() == 1, "a cairn to mark in every place")
	var tension := Tension.value
	marks[0].use(level.heroes[0])
	check(shallow.surveyed and Run.survey_marks() == 1 and Tension.value > tension, "marked: slow, loud work")
	check(not Run.job_ready(), "but not at the depth the client wants")
	level.free()
	var deep: Dictionary = Run.map.nodes.filter(func(n: Dictionary) -> bool: return n.get("job", "") == "depth")[0]
	level = await _enter(deep)
	level._props.filter(func(p: Interactable) -> bool: return p is SurveyMark)[0].use(level.heroes[0])
	check(Run.survey_deep() and Run.job_ready(), "at the depth: done")
	level.free()
	# The heart too, though nobody asked: the job's done all the same, and the town hears of it
	Run.from_town = true
	main._on_node_finished(true, Run.map.nodes.size() - 1)
	await ticks(3)
	check(Run.job == "banished" and Run.job_progress.get("heart", false), "the heart cut on a Survey: still the Survey that's paid")
	Run.come_home(0.0)
	check(Run.limelight_due == Towns.limelight(0.0) + Run.job_limelight() + 1, "and the town hears of it: one more Limelight (%d)" % Run.limelight_due)
	Run.job_progress.erase("heart")
	Run.come_home(0.0)
	check(Run.limelight_due == Towns.limelight(0.0) + Run.job_limelight(), "which a Survey alone doesn't earn")
	main.queue_free()
	await ticks(2)
	get_tree().paused = false
	Tension.reset()


func _test_legacy() -> void:
	section("Legacy: the household, Lines, Scions, retiring and heirs")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Household.path()))
	var plain: CharacterSheet = HeroKits.companions().filter(func(s: CharacterSheet) -> bool: return s.heritage != "Amber Elf")[0]
	var hero := CharacterSheet.from_dict(plain.to_dict())
	hero.name = "Wren Holt"
	hero.id = ""
	Roster.add(hero)
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.take_contract("fernhollow")
	main.begin_with(hero, 41, true)
	while main._level == null or not main._level.ready_to_play:
		await ticks(1)
	check(Run.household_on, "a run from town keeps a household")
	main._terms()
	check(_texts(main._ui).has("Your Line"), "the inn's Term menu leads to your Line")
	main.resume()
	check(Run.has_line(0) and not Run.has_line(1), "a hero from the roster can have a Line; a companion can't")
	# Deeds.
	var said := Run.earn_lp(0, Legacy.CONTRACT, "a test")
	check(Run.line_of(0) == "Holt" and int(Run.bloodlines.Holt.lp) == 1 and said.contains("the Holt line"), "the first Legacy begins a Line, named for the family: the Holt line")
	check(Run.earn_lp(1, 1, "a test") == "", "a companion earns no Legacy")
	Run.add_standing(0, "saltway_company", Factions.TOP)
	Run.add_standing(0, "saltway_company", 1)
	check(int(Run.bloodlines.Holt.lp) == 1 + Legacy.OFFICER and Run.legacy_news().size() == 1, "Officer of a Faction: 2 Legacy, once")
	var job: Array[String] = main._contract_legacy()
	check(job.size() == 1 and int(Run.bloodlines.Holt.lp) == 3 + Legacy.BANISH + Legacy.CONTRACT, "a d4 dungeon banished and the job done: 2 Legacy to everyone with a Line")
	Run.earn_lp(0, Legacy.TOP_LEVEL, "the top", "top_level")
	check(Run.earn_lp(0, Legacy.TOP_LEVEL, "the top", "top_level") == "" and int(Run.bloodlines.Holt.earned) == 6, "the top level earns its Legacy once")
	check(Run.spend_lp("Holt", 5) and not Run.spend_lp("Holt", 2) and int(Run.bloodlines.Holt.lp) == 1, "Legacy spends, and no further than the Line has")
	main._rename_line("Holt")
	check(Legacy.title("Holt", {"form": 1}) == "House Holt", "a Line can be called something else")
	main.resume()
	# Scions.
	var f: Dictionary = Run.crew.recruit("sellsword")
	f.scion_of = hero.id
	check(Run.crew.scion_of(hero.id) == f and Run.scion_cap(f) == 0, "a level 1 hero's Scion stays at level 0")
	main._your_line()
	check(main._ui.get_child_count() > 0, "the Line's menu opens")
	main.resume()
	# Mentorship at home, with a retired mentor.
	Run.estate = Estate.found("Thornwick", 3, Run.term_now(), Run.month_now())
	check(not "mentorship" in Estate.home_life(Run.estate), "no Mentorship at home without a Barracks or a Library")
	Run.estate.buildings.append({"id": "library", "upgrades": 0})
	check("mentorship" in Estate.home_life(Run.estate), "a Library at home teaches: Mentorship")
	var mentor := {"name": "Old Holt", "template": "wanderer", "archetype": 0, "level": 3, "loyalty": 10, "post": "", "retired": true, "hero": "x", "job": "Fighter"}
	Run.crew.followers.append(mentor)
	var wages := Run.crew.wages()
	var used := Run.crew.used()
	check(Run.scion_cap(f) == 3 and wages == Followers.wage(0) and used == 1, "a retired hero mentors the Scion up to their level, draws no wages and takes no room")
	Run.party[0].exp = CharacterSheet.exp_for(1) + Legacy.MENTOR_EXP
	main.enter_estate()
	while not (main._level is EstateLevel) or not main._level.ready_to_play:
		await ticks(1)
	main.resume()
	main._pick_life(0)
	var offered := _texts(main._ui).filter(func(t: String) -> bool: return t.begins_with("Mentorship"))
	check(offered.size() == 1 and String(offered[0]).contains("raise %s to level 1" % f.name), "a Term at home can be Mentorship")
	main.resume()
	main._mentor(0)
	check(int(f.level) == 1 and Run.party[0].exp == CharacterSheet.exp_for(1), "Mentorship: 100 of the hero's own Experience, a level for the Scion")
	# Retiring, and the heir.
	Run.party[0].data.sheet.retiring = true
	Run.party[0].data.sheet.influence = {"Thornwick": 5}
	Run.add_holdings(2, "Wren Holt")
	var holdings := Run.holdings
	Run.settle_roster()
	check(not Roster.has(hero.id) and Run.retired.size() == 1, "a retired hero leaves the roster, and stays with the household")
	var home: Dictionary = Household.ints(Household.load_saved())
	var heirs: Array = home.get("heirs", [])
	check(heirs.size() == 1 and heirs[0].name == f.name and int(heirs[0].level) == 1 and int(heirs[0].influence.Thornwick) == 2 and heirs[0].line == "Holt",
		"the Scion is their heir: level 1, half the Influence, the same Line")
	var kept: Array = home.followers
	check(kept.any(func(k: Dictionary) -> bool: return k.get("retired", false) and k.name == "Wren Holt") and not kept.any(func(k: Dictionary) -> bool: return k.name == f.name),
		"the household keeps its Followers and the retired; the heir has left them")
	check(int(home.holdings) == holdings and home.lines.has("Holt") and not home.estate.is_empty(), "and the Holdings, the Lines and the Estate")
	check(Legacy.heirs().size() == 1, "the heir waits for the creator")
	var heir := CharacterSheet.from_dict(plain.to_dict())
	heir.name = String(heirs[0].name)
	heir.id = ""
	Legacy.raise_heir(heir, heirs[0])
	check(heir.line == "Holt" and heir.exp == CharacterSheet.exp_for(1) and int(heir.influence.get("Thornwick", 0)) >= 2, "the heir comes in with the Line and what they were left")
	check(Legacy.heirs().is_empty() and int(Household.load_saved().holding_paid.get(heir.name, 0)) == 2, "and the Holdings put in go under their name")
	heir.free_to = 3
	heir.exp = CharacterSheet.exp_for(3)
	check(heir.training_cost() == 0, "an heir's first training, to the level they came in at, is free")
	# The next run starts with the household; coin doesn't carry.
	Roster.add(heir)
	Run.coins = 999
	Run.start_party([heir] as Array[CharacterSheet], 9, "fernhollow", true)
	check(Run.household_on and int(Run.bloodlines.Holt.earned) == 6 and Run.holdings == holdings and Run.estate.town == "Thornwick" and Run.coins < 999,
		"the next run: the Lines, Holdings and Estate are home, and coin starts again")
	check(int(Run.estate.term) == Run.term_now() and Run.crew.followers.any(func(k: Dictionary) -> bool: return k.get("retired", false)), "the Estate's calendar starts with the run, and the retired are still home")
	# A hero gone for good, with a Scion.
	var g: Dictionary = Run.crew.recruit("wanderer")
	g.scion_of = heir.id
	Run.party[0].alive = false
	Run.settle_roster()
	check(not Roster.has(heir.id) and Legacy.heirs().size() == 1 and Legacy.heirs()[0].name == g.name, "dead for good: their Scion is the next heir")
	# An Amber Elf's Inheritance comes once.
	var elf := CharacterSheet.from_dict(HeroKits.companions().filter(func(s: CharacterSheet) -> bool: return s.heritage == "Amber Elf")[0].to_dict())
	elf.id = "elf-test"
	var had := int(Household.load_saved().get("holdings", 0))
	Run.start_party([elf] as Array[CharacterSheet], 9, "fernhollow", true)
	check(Run.holdings == had + 1, "an Amber Elf's Inheritance: a Holding")
	Run.save_household()
	Run.start_party([elf] as Array[CharacterSheet], 9, "fernhollow", true)
	check(Run.holdings == had + 1, "once, not every run")
	# Runs without a town keep no household.
	Run.start_party([elf] as Array[CharacterSheet], 9, "fernhollow")
	check(not Run.household_on and Run.holdings == 0, "a run sent straight out has no household")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Household.path()))
	main.queue_free()
	await ticks(2)


func _test_legacy_b() -> void:
	section("Legacy: Heirlooms, Family Talents and Sworn Houses")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Household.path()))
	var plain: CharacterSheet = HeroKits.companions().filter(func(s: CharacterSheet) -> bool: return s.heritage != "Amber Elf")[0]
	var hero := CharacterSheet.from_dict(plain.to_dict())
	hero.name = "Wren Holt"
	hero.id = ""
	Roster.add(hero)
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.take_contract("fernhollow")
	main.begin_with(hero, 41, true)
	while main._level == null or not main._level.ready_to_play:
		await ticks(1)
	Run.earn_lp(0, 20, "a test")
	var line: Dictionary = Run.bloodlines.Holt
	# Heirlooms.
	var pack := Run.party[0].case as Backpack
	var sword: Dictionary = pack.worn.get("main", {})
	check(not sword.is_empty() and Legacy.can_heirloom(sword) and not Legacy.can_heirloom({"kind": "torch"}), "a weapon can be an Heirloom; a torch can't")
	var before := float(HeroKits.worn_numbers(main._sheet_of(0), pack.hands()).style_damage)
	check(Run.make_heirloom(0, sword) == "" and sword.heirloom == "Holt" and int(line.lp) == 18 and Materials.title(sword) == "the Holt %s" % sword.name,
		"2 Legacy makes it an Heirloom of the Line: the Holt %s" % sword.name)
	check(float(HeroKits.worn_numbers(main._sheet_of(0), pack.hands()).style_damage) == before, "a new Heirloom is no stronger yet")
	sword.step = 1
	check(is_equal_approx(float(HeroKits.worn_numbers(main._sheet_of(0), pack.hands()).style_damage), before + HeroKits.HP_SCALE) and Materials.title(sword).ends_with("+1"),
		"a step on, its blows do 1 more")
	sword.step = 0
	check(int(Legacy.grown({"kind": "gear", "name": "x", "step": 2}).step) == 3 and int(Legacy.grown({"kind": "gear", "name": "x", "step": 3}).step) == 3, "it grows a step a generation, as far as +3")
	check(Run.make_heirloom(0, sword) != "", "not twice")
	main._sell_gear("")
	check(not _texts(main._ui).any(func(t: String) -> bool: return t.contains("the Holt")), "an Heirloom isn't for sale")
	main.resume()
	# Family Talents.
	var sheet: CharacterSheet = main._sheet_of(0)
	var foreign := ""
	for id: String in Talents.DATA:
		if Talents.refusal(sheet, id).begins_with("not a") and not Talents.DATA[id].has("choice"):
			foreign = id
			break
	check(foreign != "" and Legacy.family_room(line) == 2, "20 Legacy earned: room for 2 Family Talents")
	line.talents = [foreign]
	check(Talents.refusal(main._sheet_of(0), foreign) == "" and foreign in Talents.open_for(main._sheet_of(0)), "a Family Talent is open to the Line whatever its class")
	main._your_line()
	check(_texts(main._ui).has("Make an Heirloom (2 Legacy)") and _texts(main._ui).has("Choose a Family Talent (3 Legacy)"), "Your Line offers Heirlooms and Family Talents")
	main.resume()
	# A Sworn House.
	check(Legacy.house_of("Thornwick") == "Umber" and Legacy.house_of("Harrow's Ford") == "Oakenhart", "every town has its Great House")
	check(Run.cant_swear("Holt", "Umber") != "", "no Sworn House without the Estate and the Influence")
	Run.estate = Estate.found("Thornwick", 3, Run.term_now(), Run.month_now())
	Run.estate.tier = Legacy.SWORN_TIER
	Run.add_influence(0, Legacy.SWORN_INFLUENCE, "Thornwick")
	check(Run.cant_swear("Holt", "Umber") == "" and Run.cant_swear("Holt", "Oakenhart") != "", "15 earned, a Hall, and 5 Influence in an Umber town: Umber will have you, Oakenhart not")
	main._estate_hall()
	check(_texts(main._ui).any(func(t: String) -> bool: return t.begins_with("Swear the Holt line to House Umber")), "the Steward puts it to you")
	main.resume()
	line.sworn = "Umber"
	check(Run.patron_cost(0) == Lifestyles.PATRON_COST - Legacy.SWORN_PATRONAGE, "nobility in Umber's towns: Patronage costs less")
	var had := Run.influence_of(0, "Thornwick")
	check(Run.sworn_welcome().size() == 1 and Run.influence_of(0, "Thornwick") == had + 1 and Run.sworn_welcome().is_empty(), "welcome in a town of the House: Influence +1, once")
	# Passing down.
	var f: Dictionary = Run.crew.recruit("sellsword")
	f.scion_of = hero.id
	Run.party[0].data.sheet.retiring = true
	Run.settle_roster()
	var heir_rec: Dictionary = Legacy.heirs()[0]
	check(Array(heir_rec.heirlooms).size() == 1 and int(heir_rec.heirlooms[0].step) == 1, "the heir inherits the Heirloom, a step stronger")
	var heir := CharacterSheet.from_dict(plain.to_dict())
	heir.name = String(heir_rec.name)
	heir.id = ""
	Legacy.raise_heir(heir, heir_rec)
	check(heir.waiting.size() == 1 and heir.waiting[0].heirloom == "Holt", "and it's sent on into their pack")
	Roster.add(heir)
	Run.start_party([heir] as Array[CharacterSheet], 9, "fernhollow", true)
	check(Run.heirlooms_on(0).size() == 1, "on their first run, they have it")
	# No Scion: it waits for the next of the Line.
	Run.party[0].alive = false
	Run.settle_roster()
	check(Array(Household.ints(Household.load_saved()).heirlooms_waiting.get("Holt", [])).size() == 1, "no Scion: the Heirloom goes home and waits")
	var cousin := CharacterSheet.from_dict(plain.to_dict())
	cousin.name = "Bran Holt"
	cousin.id = ""
	Roster.add(cousin)
	Run.start_party([cousin] as Array[CharacterSheet], 9, "fernhollow", true)
	check(Run.line_of(0) == "Holt" and Run.heirlooms_on(0).size() == 1 and Run.heirlooms_waiting.is_empty(), "the next of the name joins the Line, and brings it home")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Household.path()))
	main.queue_free()
	await ticks(2)


func _test_estate_b() -> void:
	section("The Estate's clocks, projects, upgrades and Season Events")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Household.path()))  # an earlier test's Term saved its own
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.take_contract("fernhollow")
	main.begin_with(HeroKits.companions()[0], 43, true)
	while main._level == null or not main._level.ready_to_play:
		await ticks(1)
	Run.add_influence(0, Estate.GRANT_INFLUENCE, "Thornwick")
	Run.holdings = Estate.FOUND_HOLDINGS
	Run.found_estate(4)
	var e: Dictionary = Run.estate
	e.tier = 2
	e.retainers = 20
	for id: String in ["granary", "watchtower", "vault", "herb_garden"]:
		e.buildings.append({"id": id, "upgrades": 0})
	# Upgrades.
	Run.holdings = 2
	var defense := Estate.defense(e)
	main._live(0, {"id": "estate", "act": "upgrade", "what": "watchtower", "label": ""})
	check(Estate.ups(e, "watchtower") == 1 and Estate.defense(e) == defense + 1 and Run.holdings == 1, "an upgraded Watchtower: Defense +1, for a Holding")
	check(Estate.cant_upgrade(e, "vault", 5) != "", "a Vault has nothing to upgrade")
	main._live(0, {"id": "estate", "act": "upgrade", "what": "herb_garden", "label": ""})
	var herbs := int(e.herbs)
	Run._estate_term(int(e.term) + 1)
	check(int(e.herbs) == herbs + 2, "an upgraded Herb Garden grows two a Term")
	# Projects.
	Run.holdings = 2
	var hands := int(e.retainers)
	main._live(0, {"id": "estate", "act": "project", "what": "walls", "label": "raising the walls"})
	check(Estate.running(e, "walls") and Run.holdings == 0, "raising the walls: 2 Holdings, and a clock starts")
	defense = Estate.defense(e)
	Run.clocks_turn(Estate.project_segments("walls"))
	check(e.walls and Estate.defense(e) == defense + Estate.WALLS and not Estate.running(e, "walls"), "the clock fills: the walls are up, Defense +4")
	Run.start_project("clear_land")
	check(int(e.retainers) == hands - 5, "clearing land uses 5 Retainers up")
	var slots := Estate.slots(e)
	Run.clocks_turn(8)
	check(Estate.slots(e) == slots + 1, "and gives another plot")
	Run.start_project("orchard")
	check(int(e.tied) == 3 and Estate.free_hands(e) == int(e.retainers) - 3 - 5, "the Orchard ties 3 Retainers up (5 more staff the buildings)")
	Run.clocks_turn(12)
	check(e.orchard and int(e.tied) == 0, "and gives them back when it's grown")
	var kept: int = e.vault.size()
	Run._estate_month(int(e.month) + 1)
	check(e.vault.size() == kept + 1 and e.vault[-1].get("quality", "") == "High", "a grown Orchard: a High Flora every month")
	var inf := Run.influence_of(0, "Thornwick")
	Run.coins = 500
	Run.start_project("feast")
	Run.clocks_turn(2)
	check(Run.influence_of(0, "Thornwick") == inf + Estate.FEAST_INFLUENCE and Run.coins == 400, "a Feast: 100 coin, Influence +2 each")
	var spy := Run.crew.recruit("sellsword")
	Run.crew.assign(spy, "Spy")
	check(Estate.cant_start(e, "spy", 0, 0, Run.officer_level("Spy")) == "", "a Spy can be sent abroad")
	Run.start_project("spy")
	Run.clocks_turn(6)
	var great := Run.secrets.filter(func(s: Dictionary) -> bool: return s.get("great", false))
	check(great.size() == 1 and great[0].town == "Thornwick", "and comes home with a great secret")
	Run.start_project("map", "fernhollow")
	Run.clocks_turn(4)
	check("fernhollow" in e.maps, "a map of the road to Fernhollow")
	Run.start_project("shrine", "Azrey")
	Run.clocks_turn(6)
	check(e.shrine == "Azrey" and "devotion" in Estate.home_life(e), "a Shrine to Azrey: Devotion at home")
	# The Shrine's favour.
	Run.party[0].favour = "Azrey"
	Run.answer_call()
	check(String(Run.party[0].get("favour_live", "")) == "Azrey" and not Run.party[0].has("favour"), "the favour goes into the dungeon")
	await main._dice.hero_test(0, "STR (Athletics)", 99)
	check(not Run.party[0].has("favour_live"), "and the first failed test there is rolled again, once")
	# Season Events.
	var rng := RandomNumberGenerator.new()
	e.treasury = 100
	e.retainers = 20
	var built: Array = e.buildings
	e.buildings = [{"id": "vault", "upgrades": 0}]
	e.walls = false
	e.tier = 0
	var before := int(e.retainers)
	for k in 40:  # Defense 1 now: a raid gets through sooner or later
		if int(e.retainers) < before:
			break
		Run._season_event(int(e.month), "Test", rng, 1)
	check(int(e.retainers) < before and int(e.treasury) == 100, "a raid that gets through takes Retainers, but can't touch a Treasury in the Vault")
	e.buildings = [] as Array
	e.retainers = 20
	before = int(e.retainers)
	for k in 40:
		if int(e.retainers) < before:
			break
		Run._season_event(int(e.month), "Test", rng, 1)
	check(int(e.treasury) == 50, "without a Vault it takes half the Treasury")
	e.treasury = 100
	e.buildings = built
	e.walls = true
	e.tier = 2
	Run._season_event(int(e.month) + 1, "Test", rng, 3)
	check(e.matters.size() == 1 and e.matters[0].kind == "tax", "the tax collector waits at the Steward")
	e.treasury = 10
	Run._settle_matters("Test")
	check(int(e.treasury) == 0 and int(e.tax_owed) == Estate.TAX_PER_TIER * 3 - 10 and e.matters.is_empty(), "unpaid by the month's turn: the Treasury pays, the rent owes the rest")
	e.tax_owed = 0
	e.retainers = 10
	Run._season_event(int(e.month), "Test", rng, 5)
	var count := int(e.matters[0].count)
	Run._settle_matters("Test")
	check(int(e.retainers) == 10 + count, "refugees nobody turned away: the Steward takes them in")
	var steward := Run.crew.recruit("sellsword")
	Run.crew.assign(steward, "Steward")
	e.rival = false
	Run._season_event(int(e.month), "Test", rng, 6)
	var full := Estate.income(e, Run.officer_level("Steward"))
	if not e.rival:
		e.rival = true  # the Spy found leverage: make one up
	var t0 := int(e.treasury)
	Run._estate_term(int(e.term) + 1)
	var half := full / 2
	check(int(e.treasury) - t0 == half - Estate.house_share(half, Run.officer_level("Steward")), "a rival halves the rent")
	Run.add_influence(0, Estate.RIVAL_INFLUENCE, "Thornwick")
	main.enter_estate()
	while not (main._level is EstateLevel) or not main._level.ready_to_play:
		await ticks(1)
	main.resume()
	main._estate_hall()
	await ticks(1)
	var settle: int = main._pause_menu.buttons.find_custom(func(b: Array) -> bool: return String(b[0]).begins_with("Settle it through friends"))
	check(settle >= 0, "the Steward offers to settle it")
	if settle >= 0:
		main._pause_menu.buttons[settle][1].call()
		await ticks(2)
	check(not e.rival, "3 Influence settles the rival")
	main.resume()
	e.rival = true
	main._rival_duel()
	await ticks(2)
	check(main._level.bout != null, "or a duel with their champion, on the land")
	var ring := EstateLand.ring(e)
	check(EstateLand.owns(e.land, ring) and not ring in EstateLand.used(e) and EstateLand.feature_at(e.land, ring).is_empty(), "on an open square of it")
	check(main._level.player.fighter.global_position.distance_to(main._level.square(ring)) < 4.0, "and the hero's sent there")
	main._duel_over(main._level.player.fighter, true)
	check(not e.rival, "won, and the claim is dropped")
	main.resume()
	e.haunted = ""
	Run._season_event(int(e.month), "Test", rng, 4)
	var shut := String(e.haunted)
	check(shut != "" and not shut in Estate.working(e), "restless spirits shut a building")
	e.haunted = ""
	Run._season_event(int(e.month) + 1, "Test", rng, 2)
	var t1 := int(e.treasury)
	var blighted := int(e.blight)
	Run._estate_term(blighted * Calendar.MONTH_DAYS / Lifestyles.DAYS)
	check(int(e.treasury) == t1, "blight: no rent that month")
	Run.estate = {}
	Run.secrets.clear()
	main.queue_free()
	await ticks(2)


func _mountain_main() -> Node:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	main.take_contract("workings")
	main.begin_with(HeroKits.companions()[0], 33, false)
	await ticks(2)
	Run.journey.time = Journey.Hour.DAY
	return main


func _test_mountain_cards() -> void:
	section("the Mountain cards")
	var main: Node = await _mountain_main()
	var j := Run.journey
	var level := await _road_card(main, "loose_scree")
	check(level.blocked() and level.marks.has("scree") and level.look() == "mountain", "Loose Scree: in the way, on red rock")
	j.mobility = -100
	var armor := j.armor
	var crew := j.crew
	var hurt := level.heroes.map(func(h: Fighter) -> float: return h.hp)
	main._rush_scree()
	check(j.armor == armor - 2 and j.crew == crew - 1 and not level.blocked() and level.heroes.all(func(h: Fighter) -> bool: return h.hp >= 1.0),
		"rushed and failed: Damage 2, a crewman under it, and nobody killed")
	main.resume()

	level = await _road_card(main, "narrow_pass")
	Run.wagon.append({"name": "A silver goblet", "type": "Heirlooms", "quality": "Low"})
	var mobility := j.mobility
	var watch := Run.watch
	main._take_ledge()
	check(j.mobility == mobility - 1 and Run.wagon.is_empty() and Run.watch == watch + 1 and not level.blocked(), "the ledge, failed: a horse and the load over the edge, and the long way anyway")
	main.resume()
	j.mobility = 5
	Run.climbing_gear = true
	check(Journey.out_to("workings", 9).climbing, "Climbing Gear rides with every wagon after it's bought")
	Run.climbing_gear = false

	level = await _road_card(main, "razorhail")
	j.mobility = -100
	main._cross_hail()
	check(level.heroes.all(func(h: Fighter) -> bool: return not h.is_up() or h.has_effect("bleed")) and not level.blocked(), "Razorhail crossed and failed: everyone bleeds")
	main.resume()
	j.mobility = 5

	level = await _road_card(main, "ogre_raiders")
	j.profile = 30
	main._ogre()
	main.resume()
	check(j.done.has("troll") and level.blocked(), "Ogre Raiders on a loud road: a troll came instead")
	main._fight_threat(false)
	check(level.threat.members.size() == 1 and level.threat.members[0].id == "troll", "and that's what you fight")
	j.profile = 2
	level = await _road_card(main, "ogre_raiders")
	j.done.append("hailed")
	j.armor = -100
	j.supplies = 100
	main._defend_wagon()
	check(j.supplies == 100 - JourneyCards.OGRE_BRIBE, "defended and failed: it makes off with the food")
	main.resume()
	j.armor = 5
	level = await _road_card(main, "ogre_raiders")
	main._fight_threat(false)
	var ogre: Fighter = level.threat.members[0]
	var hero: Fighter = level.heroes[0]
	ogre.global_position = hero.global_position + Vector3(0, 0, 12)
	(ogre.brain as EnemyBrain)._hurl(hero, 0.1)
	check(ogre.ranged_mode, "an ogre throws rocks at anyone far off")
	ogre.global_position = hero.global_position + Vector3(0, 0, 2)
	check(not (ogre.brain as EnemyBrain)._hurl(hero, 0.1) and not ogre.ranged_mode, "and clubs anyone close")
	main.resume()

	level = await _road_card(main, "giants_toll")
	Run.wagon.append({"name": "A cask of salt", "type": "Luxuries", "quality": "Low", "kind": "treasure"})
	main._giants_toll()
	await ticks(1)
	var labels: Array = main._pause_menu.buttons.map(func(e: Array) -> String: return e[0])
	check(labels.has("Give it A cask of salt"), "Giant's Toll: a Luxury will do")
	main._pause_menu.buttons[labels.find("Give it A cask of salt")][1].call()
	check(Run.wagon.is_empty() and not level.blocked(), "and it lets you by")
	main.resume()
	level = await _road_card(main, "giants_toll")
	j.profile = 30
	main._talk_to_giant()
	main.resume()
	j.armor = -100
	armor = j.armor
	main._defend_wagon()
	check(j.armor == armor - JourneyCards.GIANT_DAMAGE, "angered and defended badly: Damage 3")
	main.resume()
	j.armor = 5
	j.profile = 2

	level = await _road_card(main, "wyvern_ledge")
	main._fight_threat(false)
	check(level.threat.members[0].id == "wyvern" and Wings.flies(level.threat.members[0]), "Wyvern's Ledge: a wyvern, on the wing")
	main.resume()
	j.time = Journey.Hour.TWILIGHT
	level = await _road_card(main, "wyvern_ledge")
	main._wyvern()
	await ticks(1)
	labels = main._pause_menu.buttons.map(func(e: Array) -> String: return e[0])
	check(labels.any(func(l: String) -> bool: return l.contains("leads the wagon past")), "at twilight it's out hunting: sneak past")
	main.resume()
	j.time = Journey.Hour.DAY

	level = await _road_card(main, "mountain_hermitage")
	check(not level.blocked() and level.marks.has("fire"), "the Hermitage: a fire to rest at")
	j.supplies = 60
	j.profile = 4
	main._hermitage_rest = true
	main._sleep()
	check(j.supplies == 60 and j.profile == 2, "the monks feed you, and the road goes quiet: Profile -2")
	main.resume()

	level = await _road_card(main, "pegasus_aerie")
	check(level.pegasus != null and level.pegasus.members[0].id == "pegasus", "the Aerie: a pegasus grazing under the crag")
	j.helped = true  # advantage against the disadvantage: a plain roll
	var old_seed := j.rng.seed
	var won := false
	for attempt in 30:
		j.done.erase("aerie")
		if level.pegasus == null:
			level._spawn_pegasus()
		j.rng.seed = old_seed + attempt
		main._win_pegasus(0)
		main.resume()
		if Run.party[0].data.sheet.get("mount", {}).get("kind", "") == "pegasus":
			won = true
			break
	check(won and level.pegasus == null and j.done.has("aerie"), "won over: a pegasus to ride from now on")
	main.free()
	Run.start("warrior", 5)


func _quarters_main(contract: String) -> Node:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	Run.start_party(HeroKits.fill_party(HeroKits.companions()[1]), 41, contract, true)
	main._start_in_town()
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	return main


func _quarters_done(main: Node) -> void:
	for c in main._ui.get_children():
		if c is DiceTray:
			c.free()
	main.free()


func _test_standing() -> void:
	section("quarters: Faction Standing and Faction Work")
	var flora := {"name": "x", "type": "Flora", "quality": "Good"}
	var vestige := {"name": "x", "type": "Vestiges", "quality": "Good"}
	var prices: Array = Treasure.PRICES["Good"]
	check(Factions.price("saltway_company", flora) == prices[0] and Factions.price("saltway_company", flora, Factions.AGENT) == prices[1], "an Agent sells its reduced type at the Base Price")
	check(Factions.price("hearthroot_granges", vestige, Factions.TRUSTED) == -1 and Factions.price("hearthroot_granges", vestige, Factions.OFFICER) == prices[0], "an Officer sells even what it rejects, at the Reduced Price")
	check(Factions.rank(0) == "Stranger" and Factions.rank(4) == "Officer" and Factions.RANKS.size() == Factions.GIVES.size(), "five ranks, each with what it gives")
	check(Factions.DATA.values().all(func(f: Dictionary) -> bool: return f.work.size() == 2 and f.work.all(func(s: String) -> bool: return s in Rulebook.skills())), "every Faction's work wants two real skills")
	check(Factions.promotion_bonus(9, false) == 0 and Factions.promotion_bonus(20, true) == 3 and Factions.promotion_dc(0) == 5 and Factions.promotion_dc(2) == 15, "Promotion: +1 per 5 over 10 and for its colour; DC 5, +5 a Promotion")
	var main: Node = await _quarters_main("barrow")
	var first := Factions.id_of(str(Run.party[0].data.sheet.faction))
	check(first != "" and Run.standing_of(0, first) == Factions.STARTING, "a hero starts as an Associate of the Faction they worked for")
	check(Run.party.all(func(m: Dictionary) -> bool: return Run.buyers.any(func(b: String) -> bool: return Run.standing_of(Run.party.find(m), b) >= 1)), "in town, everyone has Standing with a Faction there")
	# Word travels ahead.
	Run.party[1].data.sheet.faction = "The Red Vigil"
	Run.party[1].data.sheet.standing = {}
	check(Run.buyers.all(func(b: String) -> bool: return Run.standing_of(1, b) == 0), "a hero who worked elsewhere is a stranger here")
	var word: Array = Run.word_travels()
	check(word.size() == 1 and word[0][1] in Run.buyers and Run.standing_of(1, word[0][1]) == 1 and Run.standing_of(1, "red_vigil") == 1, "word travels ahead: an Associate here too, and still of their own")
	# The best of you counts; Standing changes prices.
	for i in Run.party.size():
		Run.party[i].data.sheet.standing = {"red_vigil": 1}
	Run.add_standing(2, "saltway_company", 2)
	check(Run.faction_standing("saltway_company") == 2 and Run.standings()["hearthroot_granges"] == 0, "the hall deals with the best of you")
	check(Run.price("saltway_company", flora) == prices[1], "so an Agent's party sells Flora there at Base Price")
	check(Run.add_standing(2, "saltway_company", 9) == Factions.TOP and Run.add_standing(2, "saltway_company", -9) == 0, "Standing stays between Stranger and Officer")
	# Contracts.
	var changed: Array = Run.client_standing(1)
	check(changed.size() == Run.party.size() and Run.standing_of(0, "hearthroot_granges") == 1, "a Faction's job done: Standing up for everyone there")
	Run.client_standing(-1)
	check(Run.standing_of(0, "hearthroot_granges") == 0, "and down for one failed")
	Run.add_standing(0, "hearthroot_granges", Factions.TRUSTED)
	check(Run.trusted_client(), "Trusted by the client")
	main._start_in_town()
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	check(main._picks == 1, "its contract opens with two terms")
	main._life[0] = {"id": "rest"}
	check(main._life_cost(0) == 0, "a Trusted hero rests free in its halls")
	# Promotion.
	var before := Run.standing_of(1, "saltway_company")
	var won: String = main._promotion(1, "saltway_company", 50)
	check(won.contains("promoted") and Run.standing_of(1, "saltway_company") == before + 1 and int(Run.party[1].data.sheet.promotions.saltway_company) == 1, "a Promotion raises Standing")
	var lost: String = main._promotion(1, "saltway_company", -10)
	check(lost.begins_with("No Promotion") and Run.standing_of(1, "saltway_company") == before + 1, "a poor roll doesn't")
	check(CharacterSheet.from_dict(Run.party[1].data.sheet).promotions.get("saltway_company", 0) == 1, "kept on the sheet")
	# Faction Work.
	main._life[1] = {"id": "faction_work", "faction": "hearthroot_granges"}
	check(main._life_of(1).id == "faction_work" and main._life_cost(1) == 0 and main._life_label(1).contains("Hearthroot"), "Faction Work costs nothing")
	main._life[1] = {"id": "faction_work", "faction": "red_vigil"}
	check(main._life_of(1).id == "work", "only for a Faction with a hall here")
	main._pick_life(1)
	await ticks(1)
	check(main._pause_menu.buttons.filter(func(b: Array) -> bool: return str(b[0]).begins_with("Faction Work for")).size() == Run.buyers.size(), "one for each hall in town")
	main.resume()
	Run.coins = 0
	var lines: Array[String] = main._faction_work(1, "hearthroot_granges")
	check(lines.size() == 2 and lines[0].contains("works for") and Run.coins >= 0, "half the result in coin, then the Promotion roll")
	# The hall.
	main._trade("hearthroot_granges")
	await ticks(1)
	check(main._pause_menu.lines.any(func(l: String) -> bool: return l.begins_with("Standing:")), "the hall says who it knows")
	check(not main._pause_menu.buttons.any(func(b: Array) -> bool: return str(b[0]).begins_with("Ask for an audience")), "no audience without the Influence")
	main.resume()
	Run.add_influence(0, Towns.AUDIENCE)
	Run.add_standing(0, "hearthroot_granges", Factions.TOP)
	main._trade("hearthroot_granges")
	await ticks(1)
	var backing: Array = main._pause_menu.buttons.filter(func(b: Array) -> bool: return str(b[0]).contains("Officer's due"))
	check(backing.size() == 1 and main._pause_menu.buttons.any(func(b: Array) -> bool: return str(b[0]).begins_with("Ask for an audience")), "an Officer's backing, and an audience")
	var soldiers: int = Run.crew.soldiers
	backing[0][1].call()
	await ticks(2)
	check(Run.crew.soldiers == soldiers + Towns.BACKING_SOLDIERS and Run.extra_supplies == Towns.BACKING_SUPPLIES, "backed: Soldiers and supplies")
	check(not main._pause_menu.buttons.any(func(b: Array) -> bool: return str(b[0]).contains("Officer's due")), "once a visit")
	main._audience("hearthroot_granges")
	await ticks(1)
	check(main._pause_menu.buttons.size() == Run.party.size(), "anyone not yet an Officer can go in")
	main._pause_menu.buttons[0][1].call()
	await ticks(2)
	check(Run.influence_of(0) == 0 and "hearthroot_granges" in main._audiences, "an audience costs 3 Influence, once a visit")
	main.resume()
	_quarters_done(main)


func _test_temple_and_favours() -> void:
	section("quarters: the Temple, Devotion and favours")
	check(Towns.has_district("Harrow's Ford", "Temple") and not Towns.has_district("Thornwick", "Temple"), "Harrow's Ford has a Temple")
	check(Lifestyles.blessing(9) == 0 and Lifestyles.blessing(10) == Lifestyles.BLESS and Lifestyles.blessing(20) == Lifestyles.BLESS_HIGH, "Devotion: blessed at 10, more at 20")
	check(Lifestyles.care_dice(4) == 0 and Lifestyles.care_dice(14) == 2, "a Caretaker: a d4 for every 5")
	var main: Node = await _quarters_main("barrow")
	check(main._level.marks.healer.words.contains("temple"), "the healer's door is the temple's")
	main._pick_life(0)
	await ticks(1)
	check(main._pause_menu.buttons.any(func(b: Array) -> bool: return str(b[0]).begins_with("Devotion")), "Devotion, at the Temple")
	main.resume()
	main._life[0] = {"id": "devotion"}
	check(main._life_cost(0) == Lifestyles.DONATION, "a donation up front")
	var member: Dictionary = Run.party[0]
	member.disease = "lycanthropy"
	var lifted := false
	var blessed := false
	for n in 80:
		main._devotion(0)
		blessed = blessed or int(member.get("blessed", 0)) > 0
		if member.disease == "":
			lifted = true
			break
	check(blessed and lifted, "blessed for the next dungeon, and a curse lifted")
	# The blessing.
	member.blessed = 2
	Run.called = 3.0
	var dread := float(member.dread)
	Run.answer_call()
	check(is_equal_approx(float(member.dread), dread + 1.0) and int(member.blessed) == 0, "it turns aside the Bloom's call")
	var hero := Fighter.spawn("warrior", Characters.DATA.warrior, Fighter.Faction.PARTY)
	add_child(hero)
	hero.blessing = 2
	hero.add_dread_meter(3.0)
	check(is_equal_approx(hero.dread, 1.0) and hero.blessing == 0, "and the first Dread in the dungeon")
	hero.free()
	# Recovery's free Caretaker.
	main._injure(1, 3)
	var lines: Array[String] = main._live(1, {"id": "recovery"})
	check(lines[0].contains("priest"), "Recovery at the Temple: a priest tends you")
	# The hospice.
	Run.coins = 100
	main._healer()
	await ticks(1)
	check(main._pause_menu.heading == "The temple", "the healer's is the temple")
	var draught: Array = main._pause_menu.buttons.filter(func(b: Array) -> bool: return str(b[0]).begins_with("Buy a healing draught"))
	check(draught.size() == 1, "it sells healing draughts")
	draught[0][1].call()
	await ticks(2)
	check(Run.coins == 100 - main._cost(Towns.TEMPLE_DRAUGHT), "for 10 coin")
	main.resume()
	# Favours.
	for i in Run.party.size():
		Run.add_influence(i, -Run.influence_of(i))
	main._life.clear()
	main._life[1] = {"id": "rest", "favour": true}
	check(main._life_of(1).get("favour", false) and main._term_favours() == Lifestyles.FAVOUR_REST, "a free Peaceful Rest on a favour")
	main._terms()
	await ticks(1)
	check(not main._pause_menu.buttons.any(func(b: Array) -> bool: return str(b[0]).begins_with("Spend the Term")), "not without the Influence")
	main.resume()
	Run.add_influence(0, 1)
	main._spend_term()
	await ticks(1)
	check(Run.influence() == 0, "called in when the Term is spent")
	main.resume()
	# One more term, the town's backing, and a Follower who comes to you.
	Run.add_influence(0, 10)
	main._negotiate()
	await ticks(1)
	var extra: Array = main._pause_menu.buttons.filter(func(b: Array) -> bool: return str(b[0]).contains("one more term"))
	check(extra.size() == 1 and main._pause_menu.buttons.any(func(b: Array) -> bool: return str(b[0]).contains("backs you")), "favours at the steward's table")
	extra[0][1].call()
	await ticks(2)
	check(main._picks == 1 and main._favoured and Run.influence() == 8, "2 Influence: a term more to choose")
	main.resume()
	main._tavern()
	await ticks(1)
	var follower: Array = main._pause_menu.buttons.filter(func(b: Array) -> bool: return str(b[0]).contains("a Follower comes to you"))
	check(follower.size() == 1, "a Follower who comes to you, for 3 Influence")
	main.resume()
	_quarters_done(main)
	# Thornwick: no Temple, but someone owes you.
	main = await _quarters_main("fernhollow")
	Run.add_influence(0, 5)
	main._pick_life(0)
	await ticks(1)
	check(main._pause_menu.buttons.any(func(b: Array) -> bool: return str(b[0]).begins_with("Devotion, on a favour")), "Devotion on a favour where there's no Temple")
	check(main._pause_menu.buttons.any(func(b: Array) -> bool: return str(b[0]).begins_with("Carousing, on a favour")), "and Carousing where there's no Tavern")
	main.resume()
	main._life[0] = {"id": "devotion", "favour": true}
	check(main._life_of(0).id == "devotion" and main._term_favours() == Lifestyles.FAVOUR_DISTRICT, "2 Influence for a District the town hasn't got")
	main._life[0] = {"id": "devotion"}
	check(main._life_of(0).id == "work", "and none without it")
	var lines2: Array[String] = main._live(1, {"id": "recovery"})
	check(not lines2[0].contains("priest"), "no priest to tend you here")
	_quarters_done(main)


func _test_city_districts() -> void:
	section("the Silver City: its districts")
	check(Towns.size_of("The Silver City").limit == 20 and Towns.DATA["The Silver City"].districts.size() == 6, "a City: six Districts, Influence up to 20")
	for id: String in ["prize_fighting", "patronage", "smuggling", "skulduggery", "research"]:
		check(Lifestyles.open_in(id, "The Silver City") and not Lifestyles.open_in(id, "Harrow's Ford"), "%s, only in the city" % id)
	check(200 in Lifestyles.stakes("The Silver City") and not 200 in Lifestyles.stakes("Harrow's Ford"), "a City takes bigger stakes")
	check(Lifestyles.smuggle_return(100, 3) == 0 and Lifestyles.smuggle_return(100, 12) == 100 and Lifestyles.smuggle_return(100, 21) == 300, "Smuggling: caught, back, threefold")
	check(Lifestyles.patron_influence(8) == -1 and Lifestyles.patron_influence(12) == 0 and Lifestyles.patron_influence(16) == 2 and Lifestyles.patron_influence(20) == 3, "Patronage: offence, nothing, 2, 3")
	check(Lifestyles.findings(14) == 0 and Lifestyles.findings(21) == 2, "Research: a finding for every 5 over 10")
	check(Factions.price(Factions.FENCE, {"name": "x", "type": "Vestiges", "quality": "Good"}) == Treasure.PRICES["Good"][0], "the fence: the Reduced Price for anything")
	var main: Node = await _quarters_main("workings")
	var level: TownLevel = main._level
	check(level.town == "The Silver City" and level.tiles[0].node.tile_id == "silver_city", "the party starts in the Silver City")
	for mark: String in ["library", "noble", "arena", "undercity", "market", "tavern", "healer", "outfitter", "steward", "terms"]:
		check(level.marks.has(mark), "a place for the %s" % mark)
	check(Run.buyers.size() == 6 and Run.buyers.all(func(b: String) -> bool: return level.marks.has("hall:" + b)), "six Faction halls, each with its door")
	check(Run.CONTRACTS.workings.client == "quarrymasters" and JourneyCards.HOUSE.workings == "Carmesi", "the Quarrymasters' job, in Carmesi's country")
	check(level.tiles[0].node.find_children("*Banner*", "MeshInstance3D").size() >= 4, "Carmesi's banners on the walls")
	check("workings" in Run.roads() or Run.roads().size() == 2, "roads lead from the city to the other towns")
	main._undercity()
	await ticks(1)
	check(main._pause_menu.heading == "The Undercity" and main._pause_menu.buttons[0][0] == "Sell to the fence", "the Undercity's fence")
	main.resume()
	for place: String in ["_library", "_noble", "_arena"]:
		main.call(place)
		await ticks(1)
		check(main._pause_menu != null and not main._pause_menu.lines.is_empty(), "%s says what's there" % place)
		main.resume()
	_quarters_done(main)
	# The other towns' roads lead here.
	main = await _quarters_main("barrow")
	check("workings" in Run.roads(), "a road from Harrow's Ford to the Silver City")
	Run.travel_to("workings")
	check(Run.town() == "The Silver City" and Run.buyers.size() == 6, "and the city's Factions when you get there")
	_quarters_done(main)


func _test_city_terms() -> void:
	section("the Silver City: Terms in the city")
	var main: Node = await _quarters_main("workings")
	# Skulduggery and secrets.
	var found := false
	for n in 60:
		main._skulduggery(0)
		if not Run.secrets_here().is_empty():
			found = true
			break
	check(found and Run.secrets_here()[0].text.ends_with("."), "Skulduggery turns up a secret")
	for i in Run.party.size():
		Run.add_influence(i, -Run.influence_of(i))
	main._noble()
	await ticks(1)
	var slip: Array = main._pause_menu.buttons.filter(func(b: Array) -> bool: return str(b[0]).begins_with("Let a secret slip"))
	check(slip.size() == Run.secrets_here().size(), "the Noble Quarter would hear it")
	var held: int = Run.secrets.size()
	slip[0][1].call()
	await ticks(2)
	check(Run.secrets.size() == held - 1 and Run.influence_of(Run.lead) == Lifestyles.SECRET_INFLUENCE, "let slip: Influence +2")
	main.resume()
	Run.secrets.append({"town": "The Silver City", "text": "A test secret."})
	Run.coins = 0
	main._undercity()
	await ticks(1)
	main._pause_menu.buttons.filter(func(b: Array) -> bool: return str(b[0]).begins_with("Sell a secret"))[0][1].call()
	await ticks(2)
	check(Run.coins == Lifestyles.SECRET_COIN * 4, "or sold to the fence, 10 coin a size step")
	main.resume()
	# Research: rumours first, then study.
	var learned := false
	for n in 40:
		var lines: Array[String] = main._research(1)
		if lines.any(func(l: String) -> bool: return l.begins_with("The scholars know")):
			learned = true
			break
	check(learned, "Research tells you something true about the job")
	Run.rumours.assign(range(Rumours.DATA.workings.size()))
	var piece := {"name": "Lodestone Riddle", "kind": "treasure", "type": "Enigmas", "quality": "Low"}
	Run.wagon.append(piece)
	check(main._study().contains("Good") and piece.quality == "Good", "and studies an Enigma up a quality")
	piece.quality = "High"
	check(main._study() == "", "but never past High")
	# Patronage and Smuggling.
	Run.set_limelight(2, 0)
	main._life[2] = {"id": "patronage"}
	check(main._life_of(2).id == "work", "Patronage needs 3 Limelight")
	Run.set_limelight(2, 3)
	check(main._life_of(2).id == "patronage", "and takes them")
	main._live(2, {"id": "patronage"})
	check(Run.limelight_of(2) == 0, "spent at the dinners")
	main._life[3] = {"id": "smuggling", "stake": 200}
	check(main._life_cost(3) == 200 and main._life_label(3).begins_with("Smuggling"), "a load of 200, up front")
	var smuggled: Array[String] = main._live(3, {"id": "smuggling", "stake": 50})
	check(smuggled[0].contains("caught") or smuggled[0].contains("comes back"), "it comes back, or they're caught")
	# Prize Fighting without a ring: the wiki's roll.
	var outcomes := {}
	for n in 40:
		var line: String = main._prize_fight(0)[0]
		outcomes["draw" if line.contains("draw") else ("won" if line.contains("wins") else "lost")] = true
	check(outcomes.size() >= 2, "without a ring, the roll decides")
	Run.coins = 0
	main._bouts[0] = {"won": true, "clean": true}
	var limelight: int = Run.limelight_of(0)
	main._prize_fight(0)
	check(Run.coins >= Lifestyles.purse(int(Run.party[0].data.sheet.get("level", 1)), 0), "a bout won: the purse")
	check(Run.limelight_of(0) == limelight + 1, "and a point of Limelight")
	var injuries: int = main._sheet_of(0).injuries
	main._bouts[0] = {"won": false, "clean": false}
	main._prize_fight(0)
	check(main._sheet_of(0).injuries == injuries + 1, "a bout lost: an Injury")
	main._bouts.clear()
	_quarters_done(main)


func _test_arena_bout() -> void:
	section("the Silver City: a bout in the Arena")
	var main: Node = await _quarters_main("workings")
	var level: TownLevel = main._level
	main._life.clear()
	main._life[1] = {"id": "prize_fighting"}
	Run.coins = 100
	main._spend_term()
	await ticks(2)
	check(level.bout != null and level.bout.bout and level.bout_hero == level.heroes[1], "the Term's fighter steps into the ring")
	check(level.bout.state == Pack.State.DUEL and not level.heroes[0].is_hostile_to(level.bout.leader()), "one on one: nobody else may strike")
	check(main._bouts_on(), "and nothing else is open while it's fought")
	var foe: Fighter = level.bout.leader()
	foe.hp = foe.max_hp * 0.4
	for n in 30:
		await get_tree().physics_frame
		if level.bout == null:
			break
	check(level.bout == null and main._bouts.get(1, {}).get("won", false), "he yields at half his health: a win")
	check(not foe.visible, "and goes back to the pits")
	await get_tree().create_timer(main.BOUT_GAP + 0.5).timeout
	await ticks(2)
	check(main._pause_menu != null and main._pause_menu.lines.any(func(l: String) -> bool: return l.contains("wins in the ring")), "then the Term goes on, and tells of it")
	main.resume()
	# A lost bout: the hero beaten, helped up, and nobody turns on anyone.
	var hero: Fighter = level.heroes[2]
	var pack: Pack = level.start_bout(hero)
	hero.hp = 1.0
	hero._enter(Fighter.State.DOWNED)
	for n in 30:
		await get_tree().physics_frame
		if level.bout == null:
			break
	check(level.bout == null and pack.state == Pack.State.PACIFIED and hero.is_up(), "beaten: the bout ends, the hero is helped up, the crowd stays calm")
	main._fighting.clear()
	await get_tree().create_timer(main.BOUT_GAP + 0.5).timeout
	_quarters_done(main)


func _test_debts() -> void:
	section("debts and the lent wagon")
	var mates := HeroKits.companions()
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	Run.start_party(HeroKits.fill_party(mates[1]), 35, "barrow", true)
	main._start_in_town()
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	# The lent wagon, damaged, goes back at settling.
	Run.take_job(["supplies"] as Array[String])
	Run.job = "banished"
	Run.wagon_damage = 2
	var coins := Run.coins
	main._steward()
	await ticks(1)
	check(Run.coins == coins + Run.pay_owed() - 20 and Run.wagon_damage == 0 and Run.job == "done", "the wagon goes back, and mending two Armor comes out of the pay")
	check(main._pause_menu.lines.any(func(l: String) -> bool: return l.contains("Mending it comes out of the pay: 20")), "and they say so")
	main.resume()
	# A wagon lent after a signal fire on the road is paid for at settling too.
	Run.job = "banished"
	Run.rescue_owed = Journey.RESCUE_FEE
	coins = Run.coins
	main._steward()
	await ticks(1)
	check(Run.coins == coins + Run.pay_owed() - Journey.RESCUE_FEE and Run.rescue_owed == 0, "a wagon lent on the road comes out of the pay")
	check(main._pause_menu.lines.any(func(l: String) -> bool: return l.contains("signal fire")), "and they say whose it was")
	main.resume()
	# Failing with the Advance spent.
	Run.job = "taken"
	Run.terms.assign(["advance"])
	Run.coins = 10
	Run.add_influence(0, 3)
	Run.wagon_damage = 3
	check(Run.fail_job() == 10 and Run.debt("barrow") == Run.advance() - 10 and Run.wagon_damage == 0, "the Advance back, as much as there is: the rest is a debt, and no mending")
	check(Run.party.all(func(m: Dictionary) -> bool: return int(m.data.sheet.debts.barrow) == Run.advance() - 10), "every hero carries it")
	check(Run.influence_of(0) == 0 and Run.blacklisted("hearthroot_granges") and not Run.blacklisted("saltway_company"), "blacklisted: no name here, and the client's Faction won't deal")
	var sheet := CharacterSheet.from_dict(Run.party[0].data.sheet)
	check(CharacterSheet.from_dict(sheet.to_dict()).debts.barrow == Run.advance() - 10, "kept on the sheet, between runs")
	main._trade("hearthroot_granges")
	await ticks(1)
	check(main._pause_menu.lines[0].begins_with("Nobody at the hall"), "the hall turns you away")
	main.resume()
	# Collectors on every road.
	var j := Journey.between("barrow", "fernhollow", 35)
	check("collectors" in j.deck and j.deck.size() == 4, "a Collectors card in the deck")
	check(Run.collectors().size() == 4 and Run.collectors()[0] == "bandit_captain", "one a hero, a captain at their head")
	Run.coins = 15
	Run.wagon.append(Items.treasure(["A silver cup", "Ornaments", "Good"]))
	var took: Array = Run.collected()
	check(int(took[0]) == 15 and took[1] == (["A silver cup"] as Array[String]) and Run.debt("barrow") == 0 and Run.coins == 0, "defend failed: they take coin, then Treasure, and it pays the debt")
	Run.add_debt("barrow", 30)
	Run.journey = j
	var level: JourneyLevel = await _road_card(main, "collectors")
	check(level.blocked() and level.marks.has("collectors"), "the riders wait at the waystone")
	main._on_landmark("collectors", null)
	await ticks(1)
	check(main._pause_menu.heading == "The collectors" and not main._pause_menu.buttons.any(func(b: Array) -> bool: return str(b[0]).begins_with("Run")), "no running from them")
	main.resume()
	main._fight_threat(false)
	await ticks(2)
	check(level.threat != null and level.threat.race == "bandit" and level.threat.members.size() == 4, "or fight them: bandits, on the waystone's road")
	main.resume()
	# Paying it off at the client.
	Run.journey = null
	main._start_in_town()
	while main._level == null or not main._level is TownLevel or not main._level.ready_to_play:
		await get_tree().process_frame
	Run.coins = 10
	main._steward()
	await ticks(1)
	check(main._pause_menu.buttons.any(func(b: Array) -> bool: return str(b[0]) == "Pay what you can (10 coin)"), "the steward wants paying first")
	main._pay_debt(10)
	await ticks(2)
	check(Run.debt("barrow") == 20, "some of it")
	Run.coins = 50
	main._pay_debt(20)
	await ticks(1)
	check(Run.debt_total() == 0 and not Run.blacklisted("hearthroot_granges") and Run.party.all(func(m: Dictionary) -> bool: return m.data.sheet.debts.is_empty()), "paid: off every sheet, and the collectors called off")
	main.resume()
	# Giving up: then the road, or the end.
	Run.job = "taken"
	Run.terms.assign(["supplies"])
	main._give_up()
	await ticks(1)
	check(Run.job == "failed" and main._pause_menu.heading == Run.CONTRACTS.barrow.client_name, "giving up fails the job")
	main._pause_menu.buttons[0][1].call()
	await ticks(1)
	check(main._pause_menu.buttons.any(func(b: Array) -> bool: return str(b[0]).begins_with("Take the road to Thornwick")), "and the road's still open")
	Run.coins = 5
	main._travel("fernhollow")
	await ticks(1)
	check(Run.journey == null and Run.coins == 5, "a carter wants paying: %d a head" % Run.CARTER)
	Run.coins = 100
	main._travel("fernhollow")
	await ticks(2)
	check(Run.journey != null and Run.coins == 100 - Run.CARTER * 4, "paid, and on the road")
	for c in main._ui.get_children():
		if c is DiceTray:
			c.free()
	main.free()


# --- Beasts, treats and bonding ---

func _hound_master(level := 5) -> CharacterSheet:
	var sheet := _ranger_path(Beasts.SUBCLASS, level)
	Beasts.first_hound(sheet)
	return sheet


## The hero's own dice, seeded so the next Ancient Customs roll is at least (or below) the DC.
func _rig_roll(hero: Fighter, dc: int, pass_it: bool) -> void:
	for s in 500:
		var probe := RandomNumberGenerator.new()
		probe.seed = s
		var got := Beasts.roll(hero.data, Beasts.SKILL, probe)
		if (got >= dc) == pass_it and (pass_it or got <= dc - Beasts.FAIL_BADLY):
			hero.rng.seed = s
			return


func _test_beasts_sheet() -> void:
	section("beasts on paper")
	check(RangerPaths.subclasses().size() == 6 and Beasts.SUBCLASS in RangerPaths.subclasses(), "six Ranger subclasses, with the Master of Hounds")
	var master := _hound_master()
	check(master.beast.kind == "hound" and master.beast.name in Beasts.NAMES, "a Master of Hounds starts with a hound")
	var data := HeroKits.fighter_data(master)
	check(Beasts.is_master(data) and data.features.hounds == 1.0 and data.features.coordinated == 1.0, "Coordinated Hunt from level 4")
	check(not HeroKits.fighter_data(_hound_master(3)).features.has("coordinated"), "not before")
	check(not Beasts.is_master(HeroKits.fighter_data(_ranger_path("Hunter"))), "other Rangers soothe, but keep nothing")
	var hound := Beasts.companion(master.beast, data)
	var wis := float(master.value("WIS"))
	check(is_equal_approx(hound.hp, 30.0 * HeroKits.HP_SCALE), "health: 5 x level + 5, eight times over")
	check(is_equal_approx(hound.armor, maxf(1.0 + wis, 0.0) * Enemies.ARMOUR_PER_DEF), "Defense 11 + WIS")
	check(not hound.minion and not hound.has("omen_move") and not hound.has("swarm") and hound.look.has("collar"), "never a Minion, no Omen move, and a collar")
	var ooze := Beasts.companion({"kind": "bloom_ooze", "name": "Moss"}, data)
	check(ooze.engulfs and not ooze.has("dormant") and not ooze.has("splits") and ooze.speed >= 1.0, "an ooze keeps its Engulf, not its lurking or splitting, and keeps up")
	var rat := Beasts.companion({"kind": "giant_rat", "name": "Burr"}, data)
	check(not rat.minion and is_equal_approx(rat.hp, hound.hp), "a rat gets the full numbers")
	var walking: String = master.beast.name
	var named := Beasts.bond(master, "wolf")
	check(master.beast == {"kind": "wolf", "name": named} and master.kennel.size() == 1 and master.kennel[0].name == walking and named != walking,
		"bonding: the new beast walks with them, the hound goes to the stable")
	var back := CharacterSheet.from_dict(master.to_dict())
	check(back.beast == master.beast and back.kennel == master.kennel, "kept on the sheet, between runs")
	check(Beasts.TREATS.wolf == "Raw Meat" and Beasts.TREATS.spider == "Live Grubs" and Items.GEAR.has("Bloom-Sap"), "a treat for each kind, in the pack")
	check(not "hound" in Enemies.BY_RACE.values().reduce(func(a: Array, b: Array) -> Array: return a + b, []), "hounds are never met as foes")


func _test_beasts_level() -> void:
	section("beasts in a node")
	var mates := HeroKits.companions()
	var master := _hound_master()
	Run.start_party([master, mates[0], mates[1], mates[3]] as Array[CharacterSheet], 5)
	var level := await _enter(_nodeinfo())
	_clear_out(level)
	var hero := level.heroes[0]
	var other := level.heroes[1]
	for h in level.heroes:
		h.max_hp = 9999.0
		h.hp = 9999.0
	check(level.beasts.size() == 1 and hero.beast == level.beasts[0] and hero.beast.master == hero and hero.beast.faction == Fighter.Faction.PARTY, "the hound comes in with its Ranger")
	var hound := hero.beast
	check(hound in level.party_fighters() and not hound in level.heroes and not hound in level.squad.members(), "foes see it; orders and seats don't count it")
	var at := func(dx: float, dz := 0.0) -> Vector3: return level._ground(hero.global_position + Vector3(dx, 0, dz))
	# The wary moment, and soothing.
	var wolves := level._make_pack("wolf", ["wolf", "wolf"] as Array[String], [at.call(0.0, -6.0), at.call(1.0, -6.0)])
	for w in wolves.members:
		w.global_position = at.call(w.get_index() % 2, -6.0)
	await ticks(1)
	wolves.notice(wolves.members[0].brain, hero)
	check(wolves.state == Pack.State.WARY, "beasts that make you out stop and watch")
	check(Beasts.dc(wolves) == 12, "the wolves: DC 10 + 2 a level")
	Run.give(Items.gear("Raw Meat"), 0)
	check(Beasts.has_treat(hero, "wolf") and not Beasts.has_treat(other, "wolf"), "the meat is in the Ranger's pack")
	_rig_roll(hero, 12, true)
	var tension := Tension.value
	check(level.soothe(wolves, hero) == "", "the Ranger offers it")
	check(wolves.state == Pack.State.PACIFIED and wolves.soothed and wolves.parley_spent and not Beasts.has_treat(hero, "wolf"), "it's eaten, and the wolves settle")
	check(Tension.value < tension and wolves.members[0].has_node("Calm"), "Tension falls, and they show it")
	check(level.soothe(wolves, hero) != "", "one try a pack")
	# Bonding.
	var wolf := wolves.members[0]
	level.bond(wolf, hero)
	check(hero.beast != hound and hero.beast.id == "wolf" and hero.beast in level.beasts and not hound in level.beasts, "a Master of Hounds bonds with a soothed wolf")
	check(not wolf.visible and wolves.bonded and String(Run.party[0].data.sheet.beast.kind) == "wolf" and Run.party[0].data.sheet.kennel.size() == 1, "the hound goes back to the stable")
	level.bond(wolves.members[0], hero)
	check(String(Run.party[0].data.sheet.beast.kind) == "wolf" and Run.party[0].data.sheet.kennel.size() == 1, "one beast a pack")
	var mine := hero.beast
	# A failed try.
	var rats := level._make_pack("rat", ["giant_rat", "giant_rat"] as Array[String], [at.call(-8.0), at.call(-9.0)])
	Run.give(Items.gear("Grain Cake"), 0)
	_rig_roll(hero, Beasts.dc(rats), false)
	tension = Tension.value
	level.soothe(rats, hero)
	check(rats.state == Pack.State.HOSTILE and rats.parley_spent, "failing, the rats take it and come for you")
	check(Tension.value >= tension + Tension.ALARM - 0.5, "failing by 5 is as loud as an alarm")
	check(Beasts.dc(level._make_pack("spider", ["giant_spider"] as Array[String], [at.call(20.0)])) == 16, "Bloomspawn are harder: a spider is DC 16")
	# Anyone can throw one.
	var spiders := level._make_pack("spider", ["giant_spider", "giant_spider"] as Array[String], [at.call(6.0), at.call(7.0)])
	spiders.members[0].global_position = at.call(6.0)
	spiders.members[1].global_position = at.call(7.0)
	await ticks(1)
	spiders.notice(spiders.members[0].brain, other)
	Run.give(Items.gear("Live Grubs"), 1)
	check(level.toss_treat(spiders, other), "a Fighter throws the grubs")
	check(spiders.members.all(func(s: Fighter) -> bool: return s.has_effect("eating")) and not Beasts.has_treat(other, "spider"), "the spiders stop to eat")
	var share := spiders.standoff_share()
	spiders.tick(1.0)
	check(spiders.state == Pack.State.WARY and spiders.standoff_share() >= share, "and the wait holds while they do")
	spiders.members[0].brain._on_attacked(other)
	check(not spiders.members[0].has_effect("eating"), "a blow ends the meal")
	# The beast in a fight.
	var foes := level._make_pack("goblin", ["goblin_cutter"] as Array[String], [at.call(0.0, 3.0)])
	var cutter := foes.members[0]
	cutter.global_position = at.call(0.0, 3.0)
	# A line through the goblin with floor both sides, whatever the layout puts nearby.
	var line := Vector3.RIGHT
	for each: Vector3 in [Vector3.RIGHT, Vector3.BACK, Vector3.LEFT, Vector3.FORWARD]:
		var ends := [level._ground(cutter.global_position + each * 0.8), level._ground(cutter.global_position - each * 0.8)]
		if ends.all(func(e: Vector3) -> bool: return Vector2(e.x, e.z).distance_to(Vector2(cutter.global_position.x, cutter.global_position.z)) > 0.7):
			line = each
			break
	mine.global_position = level._ground(cutter.global_position + line * 0.8)
	await ticks(1)
	check((mine.brain as BeastBrain).pick_foe() == null, "with no quarry, it leaves the goblin alone")
	ClassFeatures.single_out(hero, cutter, "quarry")
	check((mine.brain as BeastBrain).pick_foe() == cutter, "it goes for the quarry")
	check(Beasts.bite(mine, cutter, true) > 0.0 and cutter.state == Fighter.State.STAGGER, "its bite adds the Quarry Die, and knocks a Medium one down")
	hero.global_position = level._ground(cutter.global_position - line * 0.8)
	await ticks(1)
	check(is_equal_approx(Beasts.pack_tactics(hero, cutter), Beasts.PACK_TACTICS) and is_equal_approx(Beasts.pack_tactics(mine, cutter), Beasts.PACK_TACTICS), "Pack Tactics, both ways")
	var hp := cutter.hp
	Beasts.coordinated(hero, cutter)
	check(cutter.hp < hp and mine.cooldown_left("coordinated") > 0.0, "Coordinated Hunt: it bites when you hit your quarry")
	check(is_equal_approx(Beasts.shielded(mine, 10.0), 5.0) and is_equal_approx(Beasts.shielded(mine, 10.0), 10.0), "and a blow on it lands for half, once every few seconds")
	# Down, up, and dead.
	mine.add_dread_meter(5.0)
	check(is_zero_approx(mine.dread_meter), "beasts don't feel Dread")
	mine._fall()
	check(mine.needs_help() and not mine.carriable() and level.casualty_for(other) in [mine, null], "fallen, it can be stabilised, never carried")
	mine.stabilize()
	_clear_out(level)
	await ticks(2)
	check(mine.is_up() and is_equal_approx(mine.hp, 1.0), "stable, it limps up once the fighting stops")
	level.rest_beasts()
	check(is_equal_approx(mine.hp, mine.max_hp), "a rest heals it")
	mine._die()
	check(Run.party[0].data.sheet.beast.is_empty() and Run.party[0].data.sheet.kennel.size() == 1, "dead is dead: the stable keeps the rest")
	level.free()


func _test_beasts_town() -> void:
	section("beasts in town")
	var mates := HeroKits.companions()
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await ticks(2)
	var master := _hound_master()
	master.beast = {}
	master.kennel = [{"kind": "wolf", "name": "Fen"}]
	Run.start_party([master, mates[0], mates[1], mates[3]] as Array[CharacterSheet], 36, "barrow", true)
	main._start_in_town()
	while main._level == null or not main._level.ready_to_play:
		await get_tree().process_frame
	check(main._level.beasts.is_empty(), "no beast walks with them")
	Run.coins = 10
	main._treats("")
	await ticks(1)
	check(main._pause_menu.buttons.size() == Beasts.TREAT_TEXT.size() + 1, "a treat for each kind at the stall")
	main._buy_treat("Raw Meat")
	await ticks(1)
	check((Run.party[0].case as Backpack).items().any(func(it: Dictionary) -> bool: return it.get("name", "") == "Raw Meat") and Run.coins < 10, "bought, into the Ranger's pack")
	main._stable("")
	await ticks(1)
	check(main._pause_menu.buttons.any(func(b: Array) -> bool: return String(b[0]).contains("takes Fen")), "the stable offers Fen")
	main._swap_beast(0, 0)
	await ticks(1)
	check(main._sheet_of(0).beast.name == "Fen" and main._sheet_of(0).kennel.is_empty(), "Fen walks with them now")
	main._sheet_of(0)
	var kept: Dictionary = Run.party[0].data.sheet
	kept.beast = {}
	kept.kennel = [{"kind": "wolf", "name": "Fen"}]
	var raised: Array[String] = main._raise_hounds()
	check(raised.size() == 1 and main._sheet_of(0).beast.kind == "hound" and main._sheet_of(0).beast.name != "Fen", "a Term raises a new hound")
	check(main._raise_hounds().is_empty(), "only one")
	main.resume()
	for c in main._ui.get_children():
		if c is DiceTray:
			c.free()
	main.free()
