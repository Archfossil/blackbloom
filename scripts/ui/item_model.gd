class_name ItemModel
## A small model of a backpack item for its card (ItemCard): built from plain shapes, the long way along
## Y, about a metre at most, centred. Weapons and armour by their names and catalogue entries, worn items by
## where they're worn, treasure by its type, and the rest by kind. Magic glows.

const STEEL := Color("9aa0a6")
const WOOD := Color("5a4030")
const LEATHER := Color("6a4a30")
const BRASS := Color("b8964a")
const CLOTH := Color("8a7a6a")
const GLASS := Color("a8c8d0")


static func build(item: Dictionary) -> Node3D:
	var root := Node3D.new()
	var glow := Color.TRANSPARENT
	match item.kind:
		"gear":
			glow = _gear(root, item)
		"treasure":
			_treasure(root, item)
		"torch":
			_cyl(root, 0.035, 0.045, 0.55, Vector3.ZERO, WOOD)
			_cyl(root, 0.06, 0.05, 0.12, Vector3(0, 0.3, 0), Color("3a2a1a"))
		"oil":
			_flask(root, Color("c8a040"), 0.09)
		"lantern":
			_cyl(root, 0.11, 0.11, 0.03, Vector3(0, -0.15, 0), BRASS)
			_cyl(root, 0.09, 0.09, 0.24, Vector3.ZERO, GLASS, 0.0, 0.5)
			_cyl(root, 0.05, 0.11, 0.08, Vector3(0, 0.16, 0), BRASS)
			_ring(root, 0.06, 0.012, Vector3(0, 0.25, 0), BRASS, true)
			_ball(root, 0.035, Vector3.ZERO, Color("ffcf70"), 2.0)
		"potion":
			var c := _potion_colour(String(item.get("potion", "")), String(item.get("resists", "")))
			if Alchemy.spoiled(item):
				c = Color("5a5240")  # murky
			elif item.has("mix"):
				var mix: Array = item.mix
				c = _potion_colour(String(mix[0].potion), String(mix[0].get("resists", ""))).lerp(_potion_colour(String(mix[-1].potion), String(mix[-1].get("resists", ""))), 0.5)
			match Alchemy.form(item):
				"troche":  # a flat round tin, its lid the brew's colour
					_cyl(root, 0.14, 0.14, 0.05, Vector3(0, -0.02, 0), Color("9aa0a6"))
					_cyl(root, 0.135, 0.135, 0.02, Vector3(0, 0.02, 0), c, 0.4)
				"syringe":  # thin glass tubes with a plunger, one for each in the stack
					var n := Alchemy.doses_in(item)
					for k in n:
						var x := (k - (n - 1) / 2.0) * 0.07
						var tube := _cyl(root, 0.022, 0.022, 0.24, Vector3(x, 0, 0), Color(c, 0.9), 0.4)
						tube.rotation.z = 0.5
						var needle := _cyl(root, 0.004, 0.004, 0.08, Vector3(x + 0.07, -0.14, 0), Color("c8ccd0"))
						needle.rotation.z = 0.5
				_ when Alchemy.elixir(item):  # a tall flask, glowing, with a gilt stopper
					_ball(root, 0.11, Vector3(0, -0.05, 0), Color(c, 0.9), 1.4)
					_cyl(root, 0.022, 0.03, 0.16, Vector3(0, 0.12, 0), GLASS, 0.0, 0.5)
					_cyl(root, 0.03, 0.03, 0.04, Vector3(0, 0.21, 0), Color("d8b65a"))
				_:
					_flask(root, c, 0.08 if Alchemy.POTIONS.get(String(item.get("potion", "")), {}).get("coat", false) else 0.1)
					if Alchemy.potent(item):
						_ring(root, 0.085, 0.012, Vector3(0, 0.0, 0), Color("d8b65a"), true)
		"material":
			var colour := _affinity_colour(String(item.get("affinity", "")))
			for i in 3:
				var shard := _box(root, Vector3(0.07, 0.22 - i * 0.05, 0.07), Vector3((i - 1) * 0.08, -0.04 * i, 0), colour, 1.2 if item.get("quality", "Junk") != "Junk" else 0.0)
				shard.rotation = Vector3(0.3 * (i - 1), 0.7 * i, 0.2 * (1 - i))
		"batch":
			for i in 4:
				var stem := _cyl(root, 0.012, 0.012, 0.32, Vector3((i - 1.5) * 0.04, 0, 0), Color("5f8a3e"))
				stem.rotation.z = (i - 1.5) * 0.12
				_ball(root, 0.05, Vector3((i - 1.5) * 0.06, 0.17, 0), Color("7aa860").lerp(Color("c8d070"), i / 4.0))
			_cyl(root, 0.03, 0.03, 0.04, Vector3(0, -0.02, 0), Color("b08a50"))  # the twine
		"kit" when item.get("name", "") == Alchemy.HERB_TOOLS:
			_box(root, Vector3(0.34, 0.16, 0.2), Vector3.ZERO, Color("5a6a3a"))
			_cyl(root, 0.015, 0.015, 0.22, Vector3(0.03, 0.18, 0), Color("8a6a40")).rotation.z = 0.5  # trowel handle
			_box(root, Vector3(0.025, 0.12, 0.07), Vector3(-0.04, 0.32, 0), Color("a0a4a8")).rotation.z = 0.5  # and its blade
		"kit":
			_box(root, Vector3(0.36, 0.2, 0.22), Vector3.ZERO, LEATHER)
			_box(root, Vector3(0.38, 0.03, 0.24), Vector3(0, 0.11, 0), Color("4a3020"))
			for x: float in [-0.08, 0.0, 0.08]:
				_cyl(root, 0.025, 0.025, 0.1, Vector3(x, 0.17, 0), GLASS, 0.0, 0.3)
		"scroll":
			var roll := _cyl(root, 0.05, 0.05, 0.36, Vector3.ZERO, Color("e8dcc0"))
			roll.rotation.z = PI / 2.0
			_cyl(root, 0.052, 0.052, 0.04, Vector3.ZERO, Color("a8322c")).rotation.z = PI / 2.0
			glow = Color("9fd0ff")
		"rune_scroll":
			var roll := _cyl(root, 0.05, 0.05, 0.36, Vector3.ZERO, Color("d8c8e8"))
			roll.rotation.z = PI / 2.0
			_cyl(root, 0.052, 0.052, 0.04, Vector3.ZERO, Color("6a4a9a")).rotation.z = PI / 2.0
			glow = Color("b89cff")
		"codex":  # a thick roll on two dark spindles
			var roll := _cyl(root, 0.08, 0.08, 0.3, Vector3.ZERO, Color("e8dcc0"))
			roll.rotation.z = PI / 2.0
			for side: float in [-1.0, 1.0]:
				_cyl(root, 0.03, 0.03, 0.08, Vector3(side * 0.19, 0, 0), Color("3a2a4a")).rotation.z = PI / 2.0
			_cyl(root, 0.082, 0.082, 0.05, Vector3.ZERO, Color("6a4a9a")).rotation.z = PI / 2.0
			glow = Color("b89cff")
		"salts":  # a stoppered jar of pale crystals
			_cyl(root, 0.09, 0.1, 0.2, Vector3(0, -0.04, 0), GLASS, 0.0, 0.5)
			for k in 4:
				_box(root, Vector3(0.05, 0.05, 0.05), Vector3((k % 2) * 0.06 - 0.03, -0.1 + (k / 2) * 0.05, 0.0), Color("e8e0c8"), 0.4)
			_cyl(root, 0.07, 0.07, 0.04, Vector3(0, 0.08, 0), WOOD)
		"ritual_book":
			_box(root, Vector3(0.3, 0.4, 0.08), Vector3.ZERO, Color("4a2a2a"))
			_box(root, Vector3(0.28, 0.38, 0.06), Vector3(0.01, 0, 0), Color("e8dcc0"))
			_box(root, Vector3(0.06, 0.06, 0.09), Vector3(0, 0.05, 0), BRASS)
			glow = Color("b08ad8")
	if glow.a > 0.0:
		var light := OmniLight3D.new()
		light.light_color = glow
		light.light_energy = 1.4
		light.omni_range = 1.2
		root.add_child(light)
		_tint(root, glow)
	return root


## Weapons, armour, shields and the rest of the kit. Returns the glow, if it's magic.
static func _gear(root: Node3D, item: Dictionary) -> Color:
	var name := String(item.name)
	var e := Catalog.entry(name)
	var glow := Color.TRANSPARENT
	if Enchants.of(item):
		glow = ItemCards.TIER_COLOUR.get(int(Enchants.data(Enchants.of(item)).tier), Color("9fd0ff"))
	elif Enchants.is_worn_item(name):
		glow = ItemCards.WORN_COLOUR
	var metal := STEEL if not Materials.material_of(item) else Color("c8ccd4")
	if Enchants.is_worn_item(name):
		_worn(root, String(Enchants.WORN[name].slot))
	elif Catalog.is_shield(e) or name.contains("Shield") or name == "Clipeus":
		if not name.contains("Heater") and (name.contains("Round") or name == "Clipeus" or Catalog.shield_size(e) == "Small"):
			var disc := _cyl(root, 0.3, 0.3, 0.04, Vector3.ZERO, WOOD)
			disc.rotation.x = PI / 2.0
			_ball(root, 0.08, Vector3(0, 0, 0.03), metal)
			_ring(root, 0.3, 0.02, Vector3.ZERO, metal)
		else:
			_box(root, Vector3(0.5, 0.42, 0.05), Vector3(0, 0.12, 0), WOOD)
			_box(root, Vector3(0.36, 0.3, 0.05), Vector3(0, -0.22, 0), WOOD).rotation.z = 0.0
			_box(root, Vector3(0.18, 0.18, 0.05), Vector3(0, -0.4, 0), WOOD).rotation.z = PI / 4.0
			_box(root, Vector3(0.06, 0.8, 0.06), Vector3(0, -0.05, 0.02), metal)
	elif Catalog.is_armour(e) or name in ["Splint", "Bronze Cuirass", "Ringmail", "Leather Jack", "Studded Jerkin"]:
		var light := String(e.get("armour", "")) == "Light" or name.contains("Leather") or name.contains("Jerkin")
		var colour := LEATHER if light else (Color("a8804a") if name.contains("Bronze") else metal)
		_box(root, Vector3(0.44, 0.5, 0.24), Vector3.ZERO, colour)
		for side: float in [-1.0, 1.0]:
			_box(root, Vector3(0.16, 0.1, 0.28), Vector3(side * 0.26, 0.22, 0), colour)
		_box(root, Vector3(0.46, 0.06, 0.26), Vector3(0, -0.2, 0), LEATHER)
	elif Catalog.is_weapon(e) or Items.GEAR.has(name) and Items.info(name).slots.has("main"):
		_weapon(root, name, e, metal)
	elif name.contains("Staff"):
		_cyl(root, 0.025, 0.03, 1.2, Vector3.ZERO, WOOD)
		_ball(root, 0.06, Vector3(0, 0.62, 0), Color("6f86a8"), 1.0)
	elif name.contains("Wand") or name.contains("Rod") or name.contains("Orb") or name.contains("Censer"):
		_cyl(root, 0.015, 0.022, 0.4, Vector3.ZERO, WOOD)
		_ball(root, 0.035, Vector3(0, 0.22, 0), Color("9fd0ff"), 1.0)
	elif name.contains("Symbol") or name.contains("stone"):
		_ring(root, 0.13, 0.01, Vector3(0, 0.12, 0), LEATHER)
		var disc := _cyl(root, 0.08, 0.08, 0.02, Vector3(0, -0.04, 0), BRASS)
		disc.rotation.x = PI / 2.0
	elif Ammo.is_case(item) or name.contains("quiver") or name.contains("case") or name.contains("pouch"):
		_cyl(root, 0.08, 0.07, 0.5 if name.contains("quiver") else 0.3, Vector3.ZERO, LEATHER)
		for i in 4:
			_cyl(root, 0.006, 0.006, 0.2, Vector3(-0.03 + i * 0.02, 0.3 if name.contains("quiver") else 0.2, 0.0), WOOD)
	elif name.contains("Satchel") or name.contains("Tools") or name.contains("Kit"):
		_box(root, Vector3(0.34, 0.24, 0.12), Vector3.ZERO, LEATHER)
		_box(root, Vector3(0.35, 0.1, 0.13), Vector3(0, 0.08, 0.005), Color("4a3020"))
	elif name.contains("Tabard"):
		_box(root, Vector3(0.36, 0.6, 0.02), Vector3.ZERO, Color("8a2a2a"))
		_box(root, Vector3(0.14, 0.14, 0.025), Vector3(0, 0.1, 0), Color("d8c8a0")).rotation.z = PI / 4.0
	elif name in ["Raw Meat"]:
		_box(root, Vector3(0.22, 0.12, 0.14), Vector3.ZERO, Color("8a3a3a")).rotation.z = 0.3
	elif name in ["Caltrops"]:
		for i in 4:
			_box(root, Vector3(0.02, 0.1, 0.02), Vector3((i % 2) * 0.12, 0, (i / 2) * 0.12), metal).rotation = Vector3(0.6 * i, 0.9 * i, 0.4)
	else:
		_box(root, Vector3(0.2, 0.16, 0.14), Vector3.ZERO, CLOTH)
		_box(root, Vector3(0.21, 0.03, 0.15), Vector3(0, 0.03, 0), LEATHER)
	return glow


## A weapon, by what its name and catalogue say it is.
static func _weapon(root: Node3D, name: String, e: Dictionary, metal: Color) -> void:
	var low := name.to_lower()
	var ranged := Catalog.qualities(e).any(func(x: String) -> bool: return x.begins_with("Ranged"))
	if low.contains("crossbow"):
		_box(root, Vector3(0.06, 0.62, 0.07), Vector3.ZERO, WOOD)
		_box(root, Vector3(0.62, 0.05, 0.04), Vector3(0, 0.25, 0), WOOD)
		_box(root, Vector3(0.6, 0.008, 0.008), Vector3(0, 0.15, 0.03), Color("d9cfc0"))
	elif low.contains("bow") or ranged and not (low.contains("javelin") or low.contains("sling") or low.contains("dart")):
		for side: float in [-1.0, 1.0]:
			_box(root, Vector3(0.04, 0.4, 0.05), Vector3(0.04, side * 0.22, 0), WOOD).rotation.z = side * 0.18
			_box(root, Vector3(0.032, 0.34, 0.04), Vector3(0.12, side * 0.55, 0), WOOD).rotation.z = side * 0.45
		_box(root, Vector3(0.008, 1.38, 0.008), Vector3(-0.03, 0, 0), Color("d9cfc0"))
	elif low.contains("axe") or low.contains("hatchet"):
		_cyl(root, 0.025, 0.03, 0.8, Vector3.ZERO, WOOD)
		_box(root, Vector3(0.24, 0.2, 0.03), Vector3(0.12, 0.3, 0), metal)
	elif low.contains("mace") or low.contains("hammer") or low.contains("maul") or low.contains("club") or low.contains("flail") or low.contains("morning"):
		_cyl(root, 0.025, 0.03, 0.75, Vector3.ZERO, WOOD)
		_box(root, Vector3(0.16, 0.16, 0.16), Vector3(0, 0.38, 0), metal)
		_box(root, Vector3(0.24, 0.05, 0.08), Vector3(0, 0.38, 0), metal)
	elif low.contains("staff"):
		_cyl(root, 0.025, 0.03, 1.3, Vector3.ZERO, WOOD)
		for y: float in [-0.6, 0.6]:
			_cyl(root, 0.034, 0.034, 0.08, Vector3(0, y, 0), metal)
	elif low.contains("spear") or low.contains("javelin") or low.contains("pike") or low.contains("glaive") or low.contains("halberd") or low.contains("trident") or Catalog.has_quality(e, "Reach"):
		_cyl(root, 0.02, 0.025, 1.3, Vector3(0, -0.1, 0), WOOD)
		_box(root, Vector3(0.06, 0.26, 0.015), Vector3(0, 0.66, 0), metal)
	elif low.contains("wand") or low.contains("rod"):
		_cyl(root, 0.015, 0.022, 0.4, Vector3.ZERO, WOOD)
		_ball(root, 0.035, Vector3(0, 0.22, 0), Color("9fd0ff"), 1.0)
	else:  # a blade: dagger, knife, shortsword or sword, by its size
		var short := low.contains("dagger") or low.contains("knife") or Catalog.has_quality(e, "Light")
		var blade := 0.32 if short else (0.62 if low.contains("short") else 0.85)
		_box(root, Vector3(0.05, blade, 0.015), Vector3(0, blade / 2.0 + 0.05, 0), metal)
		_box(root, Vector3(0.022, 0.08, 0.016), Vector3(0, blade + 0.08, 0), metal).rotation.z = PI / 4.0
		_box(root, Vector3(0.2 if not short else 0.12, 0.035, 0.04), Vector3(0, 0.04, 0), BRASS)
		_cyl(root, 0.018, 0.02, 0.16, Vector3(0, -0.06, 0), LEATHER)
		_ball(root, 0.028, Vector3(0, -0.15, 0), BRASS)


## A worn magic item, by where it's worn.
static func _worn(root: Node3D, slot: String) -> void:
	match slot:
		"head":
			_ring(root, 0.13, 0.02, Vector3.ZERO, BRASS, true)
			_ball(root, 0.03, Vector3(0, 0.02, 0.13), Color("7aa0e0"), 1.0)
		"neck":
			_ring(root, 0.14, 0.008, Vector3(0, 0.1, 0), BRASS)
			_ball(root, 0.05, Vector3(0, -0.07, 0), Color("a8322c"), 0.8)
		"ring_1", "ring_2", "ring":
			_ring(root, 0.06, 0.015, Vector3.ZERO, BRASS)
			_ball(root, 0.022, Vector3(0, 0.07, 0), Color("7ab8b0"), 1.0)
		"shoulders", "body":
			_box(root, Vector3(0.5, 0.7, 0.04), Vector3(0, -0.05, 0), Color("4a3a5a"))
			_box(root, Vector3(0.3, 0.1, 0.08), Vector3(0, 0.32, 0), Color("4a3a5a"))
			_ball(root, 0.03, Vector3(0, 0.32, 0.05), BRASS)
		"hands", "arms":
			for side: float in [-1.0, 1.0]:
				_box(root, Vector3(0.1, 0.22 if slot == "arms" else 0.16, 0.08), Vector3(side * 0.09, 0, 0), LEATHER)
		"feet":
			for side: float in [-1.0, 1.0]:
				_box(root, Vector3(0.1, 0.24, 0.1), Vector3(side * 0.08, 0.04, 0), LEATHER)
				_box(root, Vector3(0.1, 0.07, 0.2), Vector3(side * 0.08, -0.1, 0.06), LEATHER)
		"waist":
			_ring(root, 0.16, 0.025, Vector3.ZERO, LEATHER, true)
			_box(root, Vector3(0.06, 0.06, 0.02), Vector3(0, 0, 0.17), BRASS)
		_:
			_ball(root, 0.08, Vector3.ZERO, BRASS)


## Treasure by its type.
static func _treasure(root: Node3D, item: Dictionary) -> void:
	var colour: Color = Items.TREASURE_COLOR.get(item.type, BRASS)
	match String(item.type):
		"Coins":
			for i in 6:
				_cyl(root, 0.07, 0.07, 0.018, Vector3((i % 3) * 0.04 - 0.04, -0.1 + i * 0.02, (i % 2) * 0.02), colour, 0.9)
		"Stones":
			var gem := SphereMesh.new()
			gem.radius = 0.12
			gem.height = 0.3
			gem.radial_segments = 6
			gem.rings = 2
			_mesh(root, gem, Vector3.ZERO, colour, 0.6, 0.2)
		"Flora":
			_cyl(root, 0.008, 0.01, 0.4, Vector3.ZERO, Color("4a6a2a"))
			for i in 4:
				_box(root, Vector3(0.12, 0.02, 0.05), Vector3(0.05 * (1 if i % 2 else -1), -0.1 + i * 0.08, 0), colour).rotation.z = 0.5 * (1 if i % 2 else -1)
			_ball(root, 0.05, Vector3(0, 0.22, 0), Color("d8a0c0"))
		"Heirlooms":
			_ring(root, 0.1, 0.006, Vector3(0, 0.12, 0), colour)
			var locket := _cyl(root, 0.07, 0.07, 0.025, Vector3(0, -0.02, 0), colour, 0.8)
			locket.rotation.x = PI / 2.0
		"Luxuries":
			_cyl(root, 0.1, 0.06, 0.16, Vector3(0, 0.1, 0), colour, 0.6)
			_cyl(root, 0.015, 0.015, 0.14, Vector3(0, -0.05, 0), colour, 0.6)
			_cyl(root, 0.08, 0.08, 0.02, Vector3(0, -0.12, 0), colour, 0.6)
		"Memento Mori":
			_ball(root, 0.12, Vector3(0, 0.04, 0), colour)
			_box(root, Vector3(0.12, 0.07, 0.1), Vector3(0, -0.09, 0.03), colour)
			for x: float in [-0.045, 0.045]:
				_ball(root, 0.03, Vector3(x, 0.05, 0.1), Color("2a2622"))
		"Ornaments":
			_cyl(root, 0.06, 0.08, 0.06, Vector3(0, -0.18, 0), colour, 0.7)
			_cyl(root, 0.025, 0.035, 0.3, Vector3(0, 0, 0), colour, 0.7)
			_ball(root, 0.05, Vector3(0, 0.18, 0), colour, 0.0, 0.7)
		"Vestiges":
			_box(root, Vector3(0.18, 0.3, 0.14), Vector3.ZERO, colour)
			_ball(root, 0.08, Vector3(0, 0.2, 0), colour)
		"Anomalies":
			_ring(root, 0.14, 0.015, Vector3.ZERO, colour)
			_ball(root, 0.06, Vector3.ZERO, colour, 1.5)
		"Enigmas":
			for i in 8:
				_box(root, Vector3(0.09, 0.09, 0.09), Vector3((i % 2) * 0.1 - 0.05, ((i / 2) % 2) * 0.1 - 0.05, (i / 4) * 0.1 - 0.05), colour if i % 3 else Color("3a2a4a"))
		_:
			_box(root, Vector3(0.2, 0.2, 0.2), Vector3.ZERO, colour)


static func _flask(root: Node3D, colour: Color, radius: float) -> void:
	_ball(root, radius, Vector3(0, -0.05, 0), Color(colour, 0.9), 0.5)
	_cyl(root, 0.025, 0.03, 0.1, Vector3(0, radius + 0.01, 0), GLASS, 0.0, 0.5)
	_cyl(root, 0.028, 0.028, 0.03, Vector3(0, radius + 0.07, 0), WOOD)


static func _potion_colour(id: String, resists := "") -> Color:
	var p: Dictionary = Alchemy.POTIONS.get(id, {})
	if id == "resistance":  # the colour of what made it
		for affinity: String in Alchemy.RESIST_BY:
			if Alchemy.RESIST_BY[affinity] == (resists if resists else "Heat"):
				return _affinity_colour(affinity)
	return _affinity_colour(String(p.get("affinity", "Body")))


static func _affinity_colour(affinity: String) -> Color:
	return {"Air": Color("c8e0f0"), "Arcane": Color("b08ad8"), "Body": Color("c83a3a"), "Cold": Color("8ac8f0"), "Earth": Color("8a7a4a"),
		"Fire": Color("e0702a"), "Heat": Color("e0702a"), "Light": Color("f0e090"), "Toxic": Color("7ab04a"), "Shadow": Color("4a3a5a"),
		"Mind": Color("d88ac8"), "Water": Color("4a8ac8"), "Electric": Color("e8e070"), "Holy": Color("f0e0a0"),
		"Metal": Color("9aa0a6"), "Radiant": Color("f8d870"), "Realm": Color("6a5ab0"), "Sonic": Color("90d0c0"), "Spirit": Color("c0d8e8")}.get(affinity, Color("a8a8a8"))


# --- Shapes ---

static func _mat(colour: Color, glow := 0.0, see_through := 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(colour, minf(colour.a, see_through))
	m.roughness = 0.55
	if colour == STEEL or colour == BRASS or colour == Color("c8ccd4"):
		m.metallic = 0.35  # little to reflect in the card's small world: much more and steel goes black
		m.roughness = 0.4
	if see_through < 1.0 or colour.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if glow > 0.0:
		m.emission_enabled = true
		m.emission = colour
		m.emission_energy_multiplier = glow
	return m


static func _mesh(root: Node3D, mesh: Mesh, at: Vector3, colour: Color, glow := 0.0, see_through := 1.0) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.position = at
	m.material_override = _mat(colour, glow, see_through)
	root.add_child(m)
	return m


static func _box(root: Node3D, size: Vector3, at: Vector3, colour: Color, glow := 0.0) -> MeshInstance3D:
	var b := BoxMesh.new()
	b.size = size
	return _mesh(root, b, at, colour, glow)


static func _cyl(root: Node3D, top: float, bottom: float, height: float, at: Vector3, colour: Color, glow := 0.0, see_through := 1.0) -> MeshInstance3D:
	var c := CylinderMesh.new()
	c.top_radius = top
	c.bottom_radius = bottom
	c.height = height
	c.radial_segments = 16
	return _mesh(root, c, at, colour, glow, see_through)


static func _ball(root: Node3D, radius: float, at: Vector3, colour: Color, glow := 0.0, see_through := 1.0) -> MeshInstance3D:
	var s := SphereMesh.new()
	s.radius = radius
	s.height = radius * 2.0
	return _mesh(root, s, at, colour, glow, see_through)


## A hoop standing up (or lying flat).
static func _ring(root: Node3D, radius: float, thick: float, at: Vector3, colour: Color, flat := false) -> MeshInstance3D:
	var t := TorusMesh.new()
	t.inner_radius = radius - thick
	t.outer_radius = radius + thick
	var m := _mesh(root, t, at, colour)
	if not flat:
		m.rotation.x = PI / 2.0
	return m


## Magic: every part takes on a little of the glow.
static func _tint(root: Node3D, glow: Color) -> void:
	for child in root.get_children():
		if child is MeshInstance3D:
			var m: StandardMaterial3D = (child as MeshInstance3D).material_override
			if m and not m.emission_enabled:
				m.emission_enabled = true
				m.emission = glow
				m.emission_energy_multiplier = 0.25
