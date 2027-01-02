class_name Items
## What goes in a backpack, and its shape on the grid. An item is a Dictionary with a kind:
##   {kind: "treasure", name, type, quality}   a find, sold in town
##   {kind: "gear", name}                       a piece of a class kit, worn or packed
##   {kind: "torch"} and {kind: "oil"}          spare light, kept in their own compartments
##   {kind: "lantern"}                          hangs under the pack and holds the oil
##   {kind: "scroll", name, ritual}             a ritual anyone can read once (Rituals.scroll)
##   {kind: "ritual_book", name, ritual}        a Ritualist's book (Rituals.book)
##   {kind: "flashback", name}                  room left for a Flashback
##   {kind: "material" | "potion" | "kit" | "batch", ...}  Affinity Materials, potions, the Alchemy Kit and
##     Herbalist's Tools, and Batches of cultivated herbs (Alchemy)
## A shape is the squares it covers, from its top-left corner, before turning.

const SQUARE: Array[Vector2i] = [Vector2i(0, 0)]
const PAIR: Array[Vector2i] = [Vector2i(0, 0), Vector2i(0, 1)]
const ROD: Array[Vector2i] = [Vector2i(0, 0), Vector2i(0, 1), Vector2i(0, 2)]
const POLE: Array[Vector2i] = [Vector2i(0, 0), Vector2i(0, 1), Vector2i(0, 2), Vector2i(0, 3)]
const STAFF: Array[Vector2i] = [Vector2i(0, 0), Vector2i(0, 1), Vector2i(0, 2), Vector2i(0, 3), Vector2i(0, 4)]
const BLOCK: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]
const SLAB: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(0, 2), Vector2i(1, 2)]
const CORNER: Array[Vector2i] = [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1)]
const ELL: Array[Vector2i] = [Vector2i(0, 0), Vector2i(0, 1), Vector2i(0, 2), Vector2i(1, 2)]
const TEE: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(1, 1)]
const ESS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1)]
const BOW: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(1, 1), Vector2i(1, 2)]

## Each type of Treasure has its own awkwardness. Quality doesn't change the size.
const TREASURE_SHAPE := {
	"Anomalies": TEE, "Coins": SQUARE, "Enigmas": ESS, "Flora": CORNER, "Heirlooms": PAIR,
	"Luxuries": SLAB, "Memento Mori": ELL, "Ornaments": ROD, "Stones": SQUARE, "Vestiges": BLOCK,
}
const TREASURE_COLOR := {
	"Anomalies": Color("6fa8a0"), "Coins": Color("c9a24a"), "Enigmas": Color("8a6fb0"), "Flora": Color("6c9a4a"),
	"Heirlooms": Color("b8b0a0"), "Luxuries": Color("b0573f"), "Memento Mori": Color("d8d0bc"),
	"Ornaments": Color("c98a3a"), "Stones": Color("5f8fc0"), "Vestiges": Color("7d7f86"),
}

## Where a hero wears things, laid out on the figure. "holster" and "ring" each have two places.
const SLOTS: Array[String] = ["head", "neck", "shoulders", "body", "arms", "hands", "waist", "feet",
	"ring_1", "ring_2", "main", "off", "holster_1", "holster_2"]
const SLOT_NAME := {"head": "Head", "neck": "Neck", "shoulders": "Shoulders", "body": "Body", "arms": "Arms", "hands": "Hands",
	"waist": "Waist", "feet": "Feet", "ring_1": "Ring", "ring_2": "Ring", "main": "Main hand",
	"off": "Off hand", "holster_1": "Holster", "holster_2": "Holster"}

## shape, slots: where it can be worn, in the order a fresh kit fills them. armour: body or shield,
## the two that turn blows, so the duel only counts them while they're worn.
const GEAR := {
	"Splint": {"shape": SLAB, "slots": ["body"], "armour": "body"},
	"Bronze Cuirass": {"shape": SLAB, "slots": ["body"], "armour": "body"},
	"Ringmail": {"shape": SLAB, "slots": ["body"], "armour": "body"},
	"Leather Jack": {"shape": BLOCK, "slots": ["body"], "armour": "body"},
	"Studded Jerkin": {"shape": BLOCK, "slots": ["body"], "armour": "body"},
	"Heater Shield": {"shape": SLAB, "slots": ["off"], "armour": "shield"},
	"Clipeus": {"shape": SLAB, "slots": ["off"], "armour": "shield"},
	"Round Shield": {"shape": BLOCK, "slots": ["off"], "armour": "shield"},
	"Arming Sword": {"shape": ROD, "slots": ["main", "holster"]},
	"Spatha": {"shape": ROD, "slots": ["main", "holster"]},
	"Mace": {"shape": ROD, "slots": ["main", "holster"]},
	"Shortsword": {"shape": PAIR, "slots": ["main", "holster", "off"]},
	"Dagger": {"shape": PAIR, "slots": ["off", "holster", "main"]},
	"Hunting Knife": {"shape": SQUARE, "slots": ["holster", "off", "main"]},
	"Javelin": {"shape": POLE, "slots": ["holster", "main"]},
	"Shortbow": {"shape": POLE, "slots": ["main", "holster"]},
	"Quarterstaff": {"shape": STAFF, "slots": ["main", "holster"]},
	"Yew Wand": {"shape": PAIR, "slots": ["off", "holster", "main"]},
	"Light Crossbow": {"shape": BOW, "slots": ["holster", "main"]},
	"Arrow quiver": {"shape": ROD, "slots": ["waist"]},
	"Bolt case": {"shape": PAIR, "slots": ["waist"]},
	"Bullet pouch": {"shape": SQUARE, "slots": ["waist"]},
	"Basic Holy Symbol": {"shape": SQUARE, "slots": ["neck"]},
	"Healer's Satchel": {"shape": BLOCK, "slots": ["waist"]},
	"Oath Tabard": {"shape": BLOCK, "slots": []},
	"Thieves' Tools": {"shape": [Vector2i(0, 0), Vector2i(1, 0)], "slots": []},
	"Smoke Pellet": {"shape": SQUARE, "slots": []},
	"Caltrops": {"shape": SQUARE, "slots": []},
	"Snare Kit": {"shape": CORNER, "slots": []},
	# Treats for beasts (Beasts.TREATS): one soothes or distracts a pack, and is gone.
	"Raw Meat": {"shape": SQUARE, "slots": []},
	"Grain Cake": {"shape": SQUARE, "slots": []},
	"Live Grubs": {"shape": SQUARE, "slots": []},
	"Bloom-Sap": {"shape": SQUARE, "slots": []},
}
const GEAR_COLOR := {"body": Color("8a6a48"), "shield": Color("7a5a3a"), "": Color("9aa0a6")}


## What a piece of gear is: hand-made in GEAR if it's there, else read off the class catalogues.
## {shape, slots, armour}, armour "" for anything that doesn't turn blows.
static func info(name: String) -> Dictionary:
	if GEAR.has(name):
		return GEAR[name]
	if Enchants.is_worn_item(name):  # a Worn Item: its one place on the figure
		return {"shape": SQUARE, "slots": [Enchants.WORN[name].slot], "armour": ""}
	var e := Catalog.entry(name)
	if e.is_empty():
		return {"shape": SQUARE, "slots": [], "armour": ""}
	if Catalog.is_armour(e):
		return {"shape": BLOCK if e.armour == "Light" else SLAB, "slots": ["body"], "armour": "body"}
	if Catalog.is_shield(e):
		return {"shape": SLAB if Catalog.bulky(e) or int(e.shield) >= 2 else BLOCK, "slots": ["off"], "armour": "shield"}
	if Catalog.is_weapon(e):
		var q := Catalog.qualities(e)
		if q.any(func(x: String) -> bool: return x.begins_with("Ranged")):
			return {"shape": BOW if String(e.get("group", "")) == "Crossbow" or name.contains("rossbow") else POLE,
				"slots": ["main", "holster"], "armour": ""}
		if Catalog.bulky(e) or Catalog.has_quality(e, "Reach"):
			return {"shape": STAFF if Catalog.has_quality(e, "Reach") else POLE, "slots": ["main", "holster"], "armour": ""}
		if Catalog.has_quality(e, "Light"):
			return {"shape": PAIR, "slots": ["main", "holster", "off"], "armour": ""}
		return {"shape": ROD, "slots": ["main", "holster"], "armour": ""}
	# Equipment: foci are held, symbols hang at the neck, the rest is carried.
	for word: String in ["Wand", "Rod", "Orb", "Censer"]:
		if name.contains(word):
			return {"shape": PAIR, "slots": ["off", "holster"], "armour": ""}
	if name.contains("Staff"):
		return {"shape": STAFF, "slots": ["main", "holster"], "armour": ""}
	if name.contains("Symbol") or name.contains("stone"):
		return {"shape": SQUARE, "slots": ["neck"], "armour": ""}
	return {"shape": SQUARE, "slots": [], "armour": ""}


static func treasure(t: Array) -> Dictionary:
	return {"kind": "treasure", "name": t[0], "type": t[1], "quality": t[2]}


static func gear(name: String) -> Dictionary:
	return {"kind": "gear", "name": name}


static func shape(item: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	match item.kind:
		"treasure":
			out.assign(TREASURE_SHAPE[item.type])
		"gear":
			out.assign(info(item.name).shape)
			if Materials.material_of(item) == "Bloom-Forged" and out == SLAB and info(item.name).armour == "body":
				out.assign(BLOCK)  # Bloom-Forged: its weight is strange
		"torch", "ritual_book", "flashback":
			out.assign(PAIR)
		_:
			out.assign(SQUARE)
	return out


## The squares it covers turned a quarter clockwise `turns` times, moved back to the top-left.
static func cells(item: Dictionary, turns: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var low := Vector2i(1000, 1000)
	for c in shape(item):
		var p := c
		for i in posmod(turns, 4):
			p = Vector2i(-p.y, p.x)
		out.append(p)
		low = Vector2i(mini(low.x, p.x), mini(low.y, p.y))
	for i in out.size():
		out[i] -= low
	return out


## A slot such as "holster_2" takes what's listed for "holster".
static func fits_slot(item: Dictionary, slot: String) -> bool:
	if item.kind != "gear":
		return false
	var kind := slot.trim_suffix("_1").trim_suffix("_2")
	return kind in info(item.name).slots


static func name_of(item: Dictionary) -> String:
	match item.kind:
		"torch":
			return "Torch"
		"oil":
			return "Flask of oil"
		"lantern":
			return "Lantern"
		"gear":
			if Ammo.is_case(item):
				return "%s (%d)" % [Materials.title(item), Ammo.shots_in(item)]
			return Enchants.title(item)
	return item.name


## A line about it for the screen.
static func describe(item: Dictionary) -> String:
	match item.kind:
		"treasure":
			return "%s %s, worth %d at Base Price" % [item.quality, item.type, Treasure.base_price(item.quality)]
		"gear":
			if Enchants.is_worn_item(String(item.name)):
				var w: Dictionary = Enchants.WORN[item.name]
				return "A worn magic item, from level %d. %s. Worth %d" % [int(w.level), w.text, int(w.price)]
			if Enchants.of(item):
				var tier: String = ["", "Simple", "Advanced", "Elite"][int(Enchants.data(Enchants.of(item)).tier)]
				return "%s, enchanted (%s: needs that tier to work)%s. %s. Worth %d" % [gear_line(item.name), tier,
					", Affinity-made" if Enchants.affinity_made(item) else "", Enchants.text(item), Enchants.price(item)]
			if Enchants.affinity_made(item):
				return "%s. Affinity-made: it takes two enchantments" % gear_line(item.name)
			var material := Materials.material_of(item)
			if material:
				return "Masterwork (Elite: needs Expert to work). %s, +1. %s. %s" % [gear_line(item.name), Materials.DATA[material].text, "Worth %d" % Materials.price(item)]
			if Ammo.is_case(item):
				var c := Ammo.info(item)
				return "%d of %d %s, for a %s. Half of what's loosed is found again when a place is secured; a blade makes %d more at camp" % [Ammo.shots_in(item), c.holds, c.shots, String(c["for"]).to_lower(), Ammo.FLETCH]
			return gear_line(item.name)
		"torch":
			return "Ten minutes of bright light. Goes in the torch tubes"
		"oil":
			return "Half an hour of lantern light. Goes in the lantern"
		"lantern":
			return "A poor light that leaves your hands free. Hangs under the pack"
		"ritual_book":
			return "A ritual book: %s Sells for %d" % [Rituals.DATA[item.ritual].text, Rituals.book_resale(item)]
		"scroll":
			return "A ritual anyone can perform once, at a camp's fire: %s It crumbles after" % Rituals.DATA[item.ritual].text
		"material", "potion", "kit", "batch":
			return Alchemy.describe(item)
		"salts":
			return "Alchemical salts: pour them into the Alchemist's Lab's cauldron for %d base. Nobody buys them" % int(item.get("base", 0))
		"codex":
			return "An Enchanter's Codex: %d runes, %d enchantments known" % [int(item.get("runes", 0)), Array(item.get("known", [])).size()]
		"flashback":
			return "Room left on purpose. Out of a fight, Flashback in the pause menu fills it with something you packed all along"
		"rune_scroll":
			return "A Rune Scroll: put it on an Enchanter's Codex to read it in. Nobody buys it"
	return ""


static func color(item: Dictionary) -> Color:
	match item.kind:
		"treasure":
			return TREASURE_COLOR[item.type]
		"gear":
			return GEAR_COLOR[info(item.name).get("armour", "")]
		"torch":
			return Color("c0702a")
		"oil":
			return Color("d8a440")
		"lantern":
			return Color("b08a50")
		"scroll":
			return Color("cbbd96")
		"ritual_book":
			return Color("7a5a8a")
		"material":
			return Color("8fb58a").lerp(Color("e8d27a"), Alchemy.rank(item.quality) / 4.0)
		"potion":
			if Alchemy.spoiled(item):
				return Color("6a6050")
			if Alchemy.elixir(item):
				return Color("c9a04a")
			return Color("c95a6a") if Alchemy.heals(item) > 0.0 else Color("7a8fd0")
		"kit":
			return Color("6f8a5a") if item.name == Alchemy.HERB_TOOLS else Color("9a8466")
		"batch":
			return Color("7aa860")
		"salts":
			return Color("d8d0b8")
		"codex", "rune_scroll":
			return Color("8a7ab0")
		"flashback":
			return Color("4a4f58")
	return Color.GRAY


## Its numbers from the catalogue, then where it's worn.
static func gear_line(name: String) -> String:
	var e := Catalog.entry(name)
	var parts: Array[String] = []
	if e.has("tier"):
		parts.append(String(e.tier))
	if Catalog.is_weapon(e):
		parts.append(String(e.damage))
	elif Catalog.is_shield(e):
		parts.append("%s shield, Defense +%d" % [Catalog.shield_size(e), int(e.shield)])
	elif Catalog.is_armour(e):
		parts.append("%s armour, AR %d" % [e.armour, int(e.ar)])
	if e.get("qualities", ""):
		parts.append(String(e.qualities))
	var slots: Array = info(name).slots
	if slots.is_empty():
		parts.append("carried in the pack")
	else:
		parts.append("worn: " + ", ".join(slots.map(func(s: String) -> String: return SLOT_NAME.get(s, s.capitalize()).to_lower())))
	var line := ". ".join(parts)
	return line[0].to_upper() + line.substr(1)
