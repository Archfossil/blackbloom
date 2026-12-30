class_name Enchants
## Magic items: enchantments laid into gear, the Worn Items anyone can wear, and Item Powers.
##
## An enchanted item is the plain one's gear dict with "enchant" added (and "resist" for Resistant), so
## everything that looks a piece up by name still finds it. An Affinity-made piece ("affinity_made", crafted
## round a High or Amazing material) takes a second, "enchant2". It's tiered like the piece: the hero needs
## the piece's tier and the enchantment's tier in that catalogue, or it works as the plain piece. A
## worn item is {kind: "gear", name, worn: true}: it needs only the hero's level.
##
## Adapted to real time: +1 to ATK is a little more on every blow, +1 Defense is armour, a Critical is a
## heavy blow that lands, "once per turn" is once in a few seconds, and a Short Rest is a place made safe.

## fits: weapon groups, or these words: "weapon", "melee", "thrown", "light", "ranged"; armour weights or
## "armour"; focus types or "focus". tier 1 Simple, 2 Advanced, 3 Elite. affinity: what enchanting needs.
const WEAPON := {
	"balanced": {"name": "Balanced", "tier": 1, "price": 150, "fits": ["weapon"], "affinity": "Metal",
		"text": "Every blow lands a little harder"},
	"returning": {"name": "Returning", "tier": 1, "price": 150, "fits": ["thrown"], "affinity": "Air",
		"text": "Thrown, it flies back to your hand"},
	"far_flying": {"name": "Far-Flying", "tier": 1, "price": 150, "fits": ["Bow", "Crossbow", "Sling", "Firearm", "thrown"], "affinity": "Air",
		"text": "Its shots carry half as far again"},
	"guarding": {"name": "Guarding", "tier": 1, "price": 200, "fits": ["melee"], "affinity": "Earth",
		"text": "+1 Defense while you hold it"},
	"flaming": {"name": "Flaming", "tier": 2, "price": 500, "fits": ["weapon"], "affinity": "Fire",
		"text": "Hits deal 1d4 more Heat. A heavy blow that lands sets the foe alight"},
	"frostbitten": {"name": "Frostbitten", "tier": 2, "price": 500, "fits": ["weapon"], "affinity": "Cold",
		"text": "Hits deal 1d4 more Cold. A heavy blow that lands slows the foe"},
	"storm_struck": {"name": "Storm-Struck", "tier": 2, "price": 500, "fits": ["weapon"], "affinity": "Electric",
		"text": "Hits deal 1d4 more Shock. A heavy blow that lands leaves the foe unable to parry"},
	"thundering": {"name": "Thundering", "tier": 2, "price": 500, "fits": ["Hammer", "Flail", "Staff", "Shield"], "affinity": "Sonic",
		"text": "A hit shoves the foe back, every few seconds. A heavy blow deals 1d6 Disruption and shoves twice as far"},
	"wounding": {"name": "Wounding", "tier": 2, "price": 500, "fits": ["Axe", "Knife", "Dagger", "Sword", "Spear", "Polearm", "Bow", "Crossbow"], "affinity": "Body",
		"text": "A heavy blow that lands leaves the foe bleeding"},
	"venomous": {"name": "Venomous", "tier": 2, "price": 600, "fits": ["Knife", "Dagger", "Fencing", "Dart", "Spear", "Bow", "Crossbow"], "affinity": "Toxic",
		"text": "Power: a heavy blow that lands poisons the foe"},
	"sunlit": {"name": "Sunlit", "tier": 2, "price": 500, "fits": ["weapon"], "affinity": "Radiant",
		"text": "It sheds light (crouch to hood it). Hits deal 1d4 more Radiant"},
	"spirit_cutting": {"name": "Spirit-Cutting", "tier": 2, "price": 600, "fits": ["weapon"], "affinity": "Spirit",
		"text": "Its blows are magic, and bite spirits fully. Hits deal 1d4 more Soul"},
	"quick": {"name": "Quick", "tier": 3, "price": 1500, "fits": ["light"], "affinity": "Air",
		"text": "Your swings with it come quicker"},
	"vampiric": {"name": "Vampiric", "tier": 3, "price": 1500, "fits": ["melee"], "affinity": "Umbra",
		"text": "Felling a foe with it gives you back HP: your level and CON. A heavy blow that fells one gives back half its damage too"},
}
const ARMOUR := {
	"featherlight": {"name": "Featherlight", "tier": 1, "price": 150, "fits": ["Light"], "affinity": "Air",
		"text": "A fall through the floor doesn't hurt you"},
	"warded": {"name": "Warded", "tier": 1, "price": 200, "fits": ["armour"], "affinity": "Any",
		"text": "Harmful conditions on you wear off sooner"},
	"shadow_woven": {"name": "Shadow-Woven", "tier": 2, "price": 400, "fits": ["Light"], "affinity": "Umbra",
		"text": "Harder to spot in dim light and darkness"},
	"resistant": {"name": "Resistant", "tier": 2, "price": 600, "fits": ["armour"], "affinity": "Any",
		"text": "Resistance to %s damage"},
	"thorned": {"name": "Thorned", "tier": 2, "price": 500, "fits": ["Medium", "Heavy"], "affinity": "Metal",
		"text": "Whoever hits you in melee takes 1d4 Pierce"},
	"mending": {"name": "Mending", "tier": 2, "price": 600, "fits": ["armour"], "affinity": "Body",
		"text": "Power: when you're Bloodied, you get back 2d6 HP"},
	"bulwark": {"name": "Bulwark", "tier": 3, "price": 1500, "fits": ["Heavy"], "affinity": "Earth",
		"text": "Takes 1 off every Crush, Pierce, Slash and Rend blow (DR 1). It stacks"},
}
const FOCUS := {
	"potent": {"name": "Potent", "tier": 1, "price": 200, "fits": ["focus"], "affinity": "Arcane",
		"text": "Your spells hit a little harder"},
	"far_reaching": {"name": "Far-Reaching", "tier": 1, "price": 150, "fits": ["focus"], "affinity": "Air",
		"text": "Your spells reach farther"},
	"blessed": {"name": "Blessed", "tier": 2, "price": 500, "fits": ["Holy Symbol", "Relic", "Totem"], "affinity": "Holy",
		"text": "Spells that heal heal 1d4 more"},
	"mana_bound": {"name": "Mana-Bound", "tier": 2, "price": 600, "fits": ["Wand", "Orb", "Rod", "Staff", "Tome"], "affinity": "Arcane",
		"text": "Power: when you spend your last mana die, one comes back"},
}
## Resistant's types: what a hoard's piece can be.
const RESIST_TYPES: Array[String] = ["Heat", "Cold", "Shock", "Toxic", "Soul", "Curse", "Radiant", "Sonic"]

## The catalogue has no focus types: they're read off the names, as the classes use them.
const FOCUS_TYPE := {
	"Yew Wand": "Wand", "Thornwood Wand": "Wand", "Scholar's Orb": "Orb", "Wellspring Orb": "Orb",
	"Ember Rod": "Rod", "Heirloom Rod": "Rod", "Rod of the Pact": "Rod", "Staff of the Magister": "Staff",
	"Basic Holy Symbol": "Holy Symbol", "Symbol of Hope": "Holy Symbol", "Censer": "Holy Symbol", "Hearthstone": "Holy Symbol",
	"Basic Totem": "Totem", "Ancestor Totem": "Totem", "Autumn Harvest Totem": "Totem", "Elemental Totem": "Totem",
	"Summer Growth Totem": "Totem", "Watchful Spirit Totem": "Totem", "Winter's Grasp Totem": "Totem", "Spirit Fetish": "Totem",
	"Reliquary": "Relic", "Shard of Night": "Relic", "Eye of the Patron": "Relic", "Pact Token": "Relic",
	"Omen Bones": "Relic", "Seal of Binding": "Relic", "Crown of Many Voices": "Relic",
	"Focusing Crystal": "Crystal", "Mindstone": "Crystal", "Crown of Stillness": "Crystal", "Ram's Circlet": "Crystal",
	"Lens of Clarity": "Crystal", "Quartz Pendulum": "Crystal", "Third Eye Circlet": "Crystal", "Void Shard": "Crystal",
	"Bloodstone Pendant": "Crystal", "Archivist's Codex": "Tome", "Naturalist's Herbarium": "Tome",
	"Lute, Fiddle or Flute": "Instrument", "Herald's Speaking-Horn": "Instrument",
	"Chain of the Old Lawspeakers": "Token", "Signet or Staff of Office": "Token",
}

## The Worn Items. slot: where on the figure. works: false for the ones that are words for now (the
## weather, climbing, languages and carrying aren't in the game yet). power: an Item Power.
const WORN := {
	"Traveller's Hat": {"slot": "head", "level": 1, "price": 50, "works": false,
		"text": "Rain and sun don't bother you"},
	"Helm of the Watch": {"slot": "head", "level": 3, "price": 600, "works": true,
		"text": "You can't be caught unaware while you're awake"},
	"Circlet of Clear Thought": {"slot": "head", "level": 5, "price": 1000, "works": true, "power": true,
		"text": "Power: when something takes hold of your mind, it's thrown off at once"},
	"Amulet of the Hearth": {"slot": "neck", "level": 1, "price": 75, "works": true,
		"text": "When a place is made safe, you get back a little HP"},
	"Torc of Vigour": {"slot": "neck", "level": 3, "price": 600, "works": true, "power": true,
		"text": "Power: when you're Bloodied, you gain temporary HP, twice your level"},
	"Amulet of the Last Breath": {"slot": "neck", "level": 5, "price": 1000, "works": true, "power": true,
		"text": "Power: a blow that would drop you leaves you on 1 HP instead"},
	"Oilskin Cloak": {"slot": "shoulders", "level": 1, "price": 25, "works": false,
		"text": "You stay dry, and the cold bites less on the road"},
	"Cloak of Shadows": {"slot": "shoulders", "level": 3, "price": 500, "works": true,
		"text": "Harder to spot in dim light and darkness"},
	"Cloak of the Bat": {"slot": "shoulders", "level": 5, "price": 1000, "works": true, "power": true,
		"text": "Power: a fall through the floor, you glide down unhurt and unseen"},
	"Bracers of the Archer": {"slot": "arms", "level": 2, "price": 400, "works": true,
		"text": "Your Bow and Crossbow shots hit a little harder"},
	"Shield-Bracer": {"slot": "arms", "level": 3, "price": 500, "works": true, "power": true,
		"text": "Power: a heavy blow on you is turned partly aside"},
	"Climber's Gloves": {"slot": "hands", "level": 1, "price": 50, "works": false,
		"text": "Climbing comes easier"},
	"Gloves of the Quick Draw": {"slot": "hands", "level": 2, "price": 400, "works": false,
		"text": "Drawing or stowing a weapon is quicker"},
	"Gauntlets of the Giant": {"slot": "hands", "level": 5, "price": 1000, "works": false,
		"text": "You carry as one size larger"},
	"Belt of Many Pouches": {"slot": "waist", "level": 1, "price": 100, "works": false,
		"text": "Two more places in the pack, for light things"},
	"Belt of Endurance": {"slot": "waist", "level": 3, "price": 600, "works": true, "power": true,
		"text": "Power: when a place is made safe, one step of Exhaustion lifts"},
	"Boots of Striding": {"slot": "feet", "level": 2, "price": 400, "works": true,
		"text": "A little quicker on your feet"},
	"Boots of the Quiet Step": {"slot": "feet", "level": 3, "price": 500, "works": true,
		"text": "Your footsteps make no sound"},
	"Boots of Springing": {"slot": "feet", "level": 5, "price": 1000, "works": true,
		"text": "A fall through the floor doesn't hurt you"},
	"Ring of Warmth": {"slot": "ring", "level": 1, "price": 75, "works": false,
		"text": "Cold weather and cold water bite less"},
	"Ring of Protection": {"slot": "ring", "level": 3, "price": 600, "works": true,
		"text": "+1 Defense"},
	"Ring of the Ram": {"slot": "ring", "level": 4, "price": 800, "works": true, "power": true,
		"text": "Power: a heavy blow on you throws the one who struck it back, with 2d6 Disruption"},
	"Ring of Many Tongues": {"slot": "ring", "level": 5, "price": 1000, "works": false,
		"text": "You understand any spoken tongue you hear"},
}

const DIE := 2.5                   ## 1d4, before HP_SCALE
const BALANCED := 1.0              ## +1 ATK: more on each blow, before HP_SCALE
const QUICK := 0.85                ## a Quick weapon's windup
const FAR := 1.5                   ## Far-Flying shots' range
const FAR_REACH := 9.0             ## Far-Reaching: +30 ft, in metres
const THUNDER_SHOVE := 3.5
const THUNDER_EVERY := 3.0         ## "once per turn"
const SLOWED := 3.0
const UNPARRYING := 3.0
const BLEED := 6.0
const POISON := 8.0
const QUIET := 0.7                 ## Boots of the Quiet Step: the noise you make
const SHADE := 0.7                 ## Shadow-Woven, Cloak of Shadows: how visible you are in dim light
const DIM := 0.5                   ## light under this is dim
const SWIFT := 1.05                ## Boots of Striding: +5 ft
const SUNLIT_GLOW := 0.55
const SUNLIT_REACH := 6.0
const MENDING := 7.0               ## 2d6, before HP_SCALE
const RAM := 7.0                   ## 2d6
const RAM_SHOVE := 6.0
const BRACER := 3.5                ## 1d6 off the blow, before HP_SCALE
const HEARTH := 1.0                ## Amulet of the Hearth: this a level when a place is made safe, before HP_SCALE
const MIND: Array[String] = ["charmed", "muddled", "frightened", "dominated", "sleep"]
const GLOW := {"flaming": Color("ff8a3a"), "frostbitten": Color("8fd0ff"), "storm_struck": Color("b8c8ff"),
	"sunlit": Color("fff0b0"), "spirit_cutting": Color("c8b8ff"), "vampiric": Color("b0303a"), "venomous": Color("8ad04a")}
const COLOR := Color("b89cff")
const HOARD_FROM := 6              ## a heart's hoard always holds one from Difficult (d8); Challenging (d6) half the time
const CHEST_CHANCE := 0.04
const CONTRACT_DIE := 8            ## the Harrow Barrow and the cellar count as Difficult
const DISENCHANT_SHARE := 0.2      ## Aether Crystals: a fifth of the enchantment's price
const ACTIVATIONS := [2, 2, 2, 3, 3, 4]  ## Item Powers between camps, by level


static func data(id: String) -> Dictionary:
	for table: Dictionary in [WEAPON, ARMOUR, FOCUS]:
		if table.has(id):
			return table[id]
	return {}


static func of(item: Dictionary) -> String:
	return String(item.get("enchant", ""))


static func second(item: Dictionary) -> String:
	return String(item.get("enchant2", ""))


## Every enchantment in it: one, or two in an Affinity-made piece.
static func ids(item: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for id in [of(item), second(item)]:
		if id:
			out.append(id)
	return out


static func affinity_made(item: Dictionary) -> bool:
	return bool(item.get("affinity_made", false))


## Has it room for another enchantment?
static func room(item: Dictionary) -> bool:
	if item.get("kind", "") != "gear" or is_worn_item(String(item.get("name", ""))):
		return false
	return of(item).is_empty() or affinity_made(item) and second(item).is_empty()


## What this piece can still take, up to a tier: not what's in it already, and only one Resistant.
static func can_take(item: Dictionary, up_to := 3) -> Array[String]:
	var out: Array[String] = []
	if not room(item):
		return out
	for id in fitting(String(item.name), up_to):
		if id != of(item):
			out.append(id)
	return out


## Lay an enchantment in the first free slot.
static func lay(item: Dictionary, id: String, resist := "") -> void:
	if of(item).is_empty():
		item["enchant"] = id
	else:
		item["enchant2"] = id
	if id == "resistant":
		item["resist"] = resist if resist else "Heat"


## Take the first enchantment out (the second moves up): [id, resist].
static func take(item: Dictionary) -> Array:
	var id := of(item)
	var resist := String(item.get("resist", "")) if id == "resistant" else ""
	item.erase("enchant")
	if id == "resistant":
		item.erase("resist")
	if second(item):
		item["enchant"] = second(item)
		item.erase("enchant2")
	return [id, resist]


static func is_worn_item(name: String) -> bool:
	return WORN.has(name)


static func make(name: String, enchant: String, resist := "") -> Dictionary:
	var out := {"kind": "gear", "name": name, "enchant": enchant}
	if enchant == "resistant":
		out["resist"] = resist if resist else "Heat"
	return out


static func worn_item(name: String) -> Dictionary:
	return {"kind": "gear", "name": name, "worn": true}


## "Flaming Arming Sword".
static func title(item: Dictionary) -> String:
	var id := of(item)
	if id.is_empty():
		return Materials.title(item)
	if second(item):
		return "%s %s %s" % [data(id).name, data(second(item)).name, Materials.title(item)]
	return "%s %s" % [data(id).name, Materials.title(item)]


## What an enchantment does, in a line.
static func text(item: Dictionary) -> String:
	var parts: Array[String] = []
	for id in ids(item):
		parts.append(ARMOUR.resistant.text % String(item.get("resist", "Heat")) if id == "resistant" else String(data(id).get("text", "")))
	return ". ".join(parts) if parts else String(data(of(item)).get("text", ""))


static func price(item: Dictionary) -> int:
	if WORN.has(String(item.get("name", ""))):
		return int(WORN[item.name].price)
	return Materials.price(item) + int(data(of(item)).get("price", 0)) + int(data(second(item)).get("price", 0))


static func focus_type(name: String) -> String:
	return String(FOCUS_TYPE.get(name, ""))


## Can this enchantment go on this piece?
static func fits(name: String, id: String) -> bool:
	var e := Catalog.entry(name)
	var fit: Array = data(id).get("fits", [])
	if fit.is_empty() or e.is_empty():
		return false
	if FOCUS.has(id):
		var kind := focus_type(name)
		return not kind.is_empty() and ("focus" in fit or kind in fit)
	if ARMOUR.has(id):
		if not Catalog.is_armour(e) or Catalog.is_shield(e):
			return false
		return "armour" in fit or String(e.get("armour", "")) in fit
	if Catalog.is_shield(e):
		return "Shield" in fit
	if not Catalog.is_weapon(e):
		return false
	var ranged := Catalog.qualities(e).any(func(q: String) -> bool: return q.begins_with("Ranged"))
	if "weapon" in fit or ("melee" in fit and not ranged):
		return true
	if "thrown" in fit and Catalog.qualities(e).any(func(q: String) -> bool: return q.begins_with("Thrown")):
		return true
	if "light" in fit and Catalog.has_quality(e, "Light"):
		return true
	for group: String in String(e.get("group", "")).split(","):
		if group.strip_edges() in fit:
			return true
	return false


## The enchantments this piece can take, cheapest first.
static func fitting(name: String, up_to := 3) -> Array[String]:
	var out: Array[String] = []
	for table: Dictionary in [WEAPON, ARMOUR, FOCUS]:
		for id: String in table:
			if int(table[id].tier) <= up_to and fits(name, id):
				out.append(id)
	return out


## Does this hero get the enchantment? The piece's catalogue, at the enchantment's tier and the piece's.
static func works_for(item: Dictionary, proficiency: Dictionary, id := "") -> bool:
	if id.is_empty():
		id = of(item)
	if id.is_empty():
		return false
	var e := Catalog.entry(String(item.name), String(proficiency.get("job", "")))
	var reached := int(proficiency.get(Catalog.catalogue_of(e), 1))
	return reached >= maxi(int(data(id).tier), Catalog.tier(e)) and Catalog.usable(String(item.name), proficiency)


## Can this hero wear this worn item: their level.
static func wearable(name: String, level: int) -> bool:
	return not WORN.has(name) or level >= int(WORN[name].level)


## The enchantments and worn items this hero has working, for Fighter.gear_tags: {enchants: {id: slot},
## resist: [types], worn_items: [names], focus: id}. pieces: Backpack.hands().magic.
static func working(pieces: Array, proficiency: Dictionary, level: int, main: String) -> Dictionary:
	var enchants := {}
	var resist: Array[String] = []
	var worn_items: Array[String] = []
	var taken := {}
	var focus := ""
	for piece: Dictionary in pieces:
		var item: Dictionary = piece.item
		var slot := String(piece.slot)
		var name := String(item.get("name", ""))
		if WORN.has(name):
			var kind := String(WORN[name].slot)
			var room := 2 if kind == "ring" else 1
			if bool(WORN[name].works) and wearable(name, level) and int(taken.get(kind, 0)) < room and not name in worn_items:
				taken[kind] = int(taken.get(kind, 0)) + 1
				worn_items.append(name)
			continue
		var focused := false
		for id in ids(item):
			if not works_for(item, proficiency, id):
				continue
			if WEAPON.has(id):
				if slot == "main" and name == main or slot == "off" and Catalog.is_shield(Catalog.entry(name)):
					enchants[id] = slot
			elif ARMOUR.has(id):
				if slot == "body":
					enchants[id] = slot
					if id == "resistant":
						resist.append(String(item.get("resist", "Heat")))
			elif FOCUS.has(id) and (focus.is_empty() or focused):
				focus = id  # one focus at a time: the first worn, else carried (both of an Affinity-made one)
				focused = true
				enchants[id] = slot
	return {"enchants": enchants, "resist": resist, "worn_items": worn_items}


# --- Reading a fighter ---

static func has(f: Fighter, id: String) -> bool:
	return f.gear_tags.get("enchants", {}).has(id) or f.coats.values().has(id) or Alchemy.grants(f, id)  # or a brewed oil, tincture or Elixir


static func wears(f: Fighter, name: String) -> bool:
	return name in f.gear_tags.get("worn_items", [])


static func resists(f: Fighter) -> Array:
	return f.gear_tags.get("resist", [])


## The weapon's own enchantment, for its glow: the one in the main hand.
static func weapon_glow(f: Fighter) -> Color:
	for id: String in f.gear_tags.get("enchants", {}):
		if f.gear_tags.enchants[id] == "main" and GLOW.has(id):
			return GLOW[id]
	return GLOW.get(String(f.coats.get("main", "")), Color.TRANSPARENT)


# --- Numbers: HeroKits.worn_numbers ---

## {defense, damage, windup} the enchantments and worn items add.
static func numbers(tags: Dictionary, main: Dictionary) -> Dictionary:
	var enchants: Dictionary = tags.get("enchants", {})
	var worn_items: Array = tags.get("worn_items", [])
	var out := {"defense": 0.0, "damage": 0.0, "windup": 1.0, "shot": 0.0}
	if enchants.has("guarding"):
		out.defense += 1.0
	if "Ring of Protection" in worn_items:
		out.defense += 1.0
	var ranged := Catalog.has_quality(main, "Ranged")
	if enchants.has("balanced"):
		if ranged:
			out.shot += BALANCED * HeroKits.HP_SCALE
		else:
			out.damage += BALANCED * HeroKits.HP_SCALE
	if enchants.has("quick"):
		out.windup *= QUICK
	var group := String(main.get("group", ""))
	if "Bracers of the Archer" in worn_items and (group.contains("Bow") or group.contains("Crossbow")):
		out.shot += HeroKits.HP_SCALE
	return out


# --- Hooks ---

static func noise(f: Fighter) -> float:
	return QUIET if wears(f, "Boots of the Quiet Step") else 1.0


static func speed(f: Fighter) -> float:
	return SWIFT if wears(f, "Boots of Striding") else 1.0


## Featherlight, Boots of Springing: no harm from a fall through the floor. The Cloak of the Bat, as a Power.
static func falls(f: Fighter, amount: float) -> float:
	if amount <= 0.0 or has(f, "featherlight") or wears(f, "Boots of Springing"):
		return 0.0 if amount > 0.0 else amount
	if wears(f, "Cloak of the Bat") and power(f, "Cloak of the Bat", "GLIDES DOWN"):
		f.add_effect("vanish", 2.0)
		return 0.0
	return amount


## Shadow-Woven, the Cloak of Shadows: harder to spot in dim light.
static func shade(f: Fighter, light: float) -> float:
	if light < DIM and Alchemy.shade(f) < 1.0:
		return Alchemy.shade(f)  # the Elixir of Shadow
	if light < DIM and (has(f, "shadow_woven") or wears(f, "Cloak of Shadows")):
		return SHADE
	return 1.0


## A Sunlit blade's light, while it's not hooded.
static func glow(f: Fighter) -> float:
	return SUNLIT_GLOW if has(f, "sunlit") and not f.crouched and f.is_up() else 0.0


## Spirit-Cutting: the blade is magic.
static func magical(f: Fighter) -> bool:
	return has(f, "spirit_cutting")


## Helm of the Watch: never caught unaware while awake.
static func watchful(f: Fighter) -> bool:
	return (wears(f, "Helm of the Watch") or Alchemy.watchful(f)) and not f.has_effect("sleep")


## Warded: harmful conditions wear off sooner. The Circlet's Power throws one off the mind.
static func shorter(f: Fighter, effect: String) -> float:
	if effect in MIND and wears(f, "Circlet of Clear Thought") and power(f, "Circlet of Clear Thought", "CLEAR THOUGHT"):
		return 0.0
	if has(f, "warded") and effect in Spells.HARMFUL:
		return 0.75
	return 1.0


## Bulwark: DR 1 against blows. It stacks with Deep-Iron.
static func soak(f: Fighter, amount: float, type: String) -> float:
	if has(f, "bulwark") and type in Materials.PHYSICAL:
		return maxf(amount - HeroKits.HP_SCALE, 0.0)
	return amount


## The Shield-Bracer: a heavy blow on you, turned partly aside.
static func bracer(f: Fighter, swing: Attack, damage: float) -> float:
	if swing.heavy and damage > 0.0 and wears(f, "Shield-Bracer") and power(f, "Shield-Bracer", "SHIELD-BRACER"):
		return maxf(damage - BRACER * HeroKits.HP_SCALE, 0.0)
	return damage


## A blow landed on this foe. The weapon's enchantment, and what the foe wears answering it.
static func struck(source: Fighter, foe: Fighter, swing: Attack) -> void:
	if source == null or source == foe:
		return
	_landed(source, foe, swing)
	if foe.is_up() or foe.faction == Fighter.Faction.PARTY:
		_answered(foe, source, swing)


static func _landed(source: Fighter, foe: Fighter, swing: Attack) -> void:
	if source.gear_tags.get("enchants", {}).is_empty() and source.coats.is_empty() and source.elixir.is_empty() or not foe.is_hostile_to(source):
		return
	if swing.seeking or swing.shot.has("magic"):
		return  # spells: the focus does those
	var bite := DIE * HeroKits.HP_SCALE
	for pair: Array in [["flaming", "Heat", "Fire"], ["frostbitten", "Cold", "Cold"], ["storm_struck", "Shock", "Electric"], ["sunlit", "Radiant", ""], ["spirit_cutting", "Soul", ""]]:
		if has(source, pair[0]) and foe.is_up():
			foe.take_magic(bite, source, pair[1])
			if swing.heavy and foe.is_up():
				match String(pair[0]):
					"flaming":
						foe.add_effect("burn", 3.0)
					"frostbitten":
						foe.add_effect("slowed", SLOWED)
					"storm_struck":
						foe.add_effect("unparrying", UNPARRYING)
	if has(source, "thundering") and foe.is_up() and (swing.heavy or not source.has_effect("thundered")):
		source.add_effect("thundered", THUNDER_EVERY)
		var away := source.global_position.direction_to(foe.global_position) * Vector3(1, 0, 1)
		if not WarPaths.steadfast(foe) and not foe.data.get("boss", false):
			foe.velocity += away.normalized() * THUNDER_SHOVE * (2.0 if swing.heavy else 1.0)
		if swing.heavy:
			foe.take_magic(3.5 * HeroKits.HP_SCALE, source, "Disruption")
	if has(source, "wounding") and swing.heavy and foe.is_up():
		foe.add_effect("bleed", BLEED)
	if has(source, "venomous") and swing.heavy and foe.is_up() and (Alchemy.elixir_of(source) == "elixir_toxic" or power(source, "venomous", "VENOMOUS")):
		foe.add_effect("poison", POISON)
	if Alchemy.elixir_of(source) == "elixir_void" and swing.heavy and foe.is_up() and not foe.data.get("boss", false) and not foe.data.has("nemesis"):
		foe.velocity += foe.global_position.direction_to(source.global_position) * Vector3(1, 0, 1) * Alchemy.HOLLOW_DRAG  # the Hollow drags it in


## Thorned, the Ring of the Ram: whoever struck the blow in melee pays.
static func _answered(f: Fighter, source: Fighter, swing: Attack) -> void:
	if not swing.shot.is_empty() or not source.is_up() or not f.is_hostile_to(source):
		return
	if has(f, "thorned"):
		source.take_damage(DIE * HeroKits.HP_SCALE, f, "Pierce")
		Events.feature_used.emit(f, source, "THORNED", COLOR)
	if Alchemy.elixir_of(f) == "elixir_holy" and String(source.data.get("race", "")) in Spells.UNHOLY:
		source.take_magic(DIE * HeroKits.HP_SCALE, f, "Radiant")  # the Elixir of Sanctity burns the dead that touch you
		Events.feature_used.emit(f, source, "SANCTITY", Alchemy.COLOR)
	if swing.heavy and source.is_up() and f.is_up() and wears(f, "Ring of the Ram") and power(f, "Ring of the Ram", "RING OF THE RAM"):
		source.take_magic(RAM * HeroKits.HP_SCALE, f, "Disruption")
		if not WarPaths.steadfast(source) and not source.data.get("boss", false):
			source.velocity += f.global_position.direction_to(source.global_position) * Vector3(1, 0, 1) * RAM_SHOVE
			source.stagger(0.6)


## Vampiric: a foe felled with it, in melee.
static func felled(source: Fighter, foe: Fighter, swing: Attack, damage: float) -> void:
	if source == null or not has(source, "vampiric") or not source.is_up() or swing.ranged or not swing.shot.is_empty():
		return
	var con := Rulebook.mod_value(CharacterSheet.from_dict(source.data.sheet).score("CON")) if source.data.has("sheet") else 0
	var back := float(source.data.get("level", 1)) + float(con)
	source.heal(back * HeroKits.HP_SCALE + (damage * 0.5 if swing.heavy else 0.0))
	Events.feature_used.emit(source, foe, "VAMPIRIC", GLOW.vampiric)


## Became Bloodied: Mending and the Torc of Vigour.
static func bloodied(f: Fighter) -> void:
	if f.faction != Fighter.Faction.PARTY or not f.is_up():
		return
	if has(f, "mending") and power(f, "mending", "MENDING"):
		f.heal(MENDING * HeroKits.HP_SCALE)
	if wears(f, "Torc of Vigour") and power(f, "Torc of Vigour", "TORC OF VIGOUR"):
		f.temp_hp = maxf(f.temp_hp, 2.0 * float(f.data.get("level", 1)) * HeroKits.HP_SCALE)


## A blow would drop this hero: the Amulet of the Last Breath.
static func last_breath(f: Fighter) -> bool:
	return wears(f, "Amulet of the Last Breath") and power(f, "Amulet of the Last Breath", "LAST BREATH")


## A spell's damage through the focus: Potent.
static func potent(f: Fighter) -> float:
	return (HeroKits.HP_SCALE if has(f, "potent") else 0.0) + Alchemy.potent_spells(f)


## A spell's reach through the focus: Far-Reaching, for spells that reach 30 ft (9 m) or more.
static func reach(f: Fighter, metres: float) -> float:
	return metres + FAR_REACH if has(f, "far_reaching") and metres >= FAR_REACH else metres


## Blessed: healing spells heal 1d4 more.
static func blessed(f: Fighter) -> float:
	return DIE * HeroKits.HP_SCALE if has(f, "blessed") else 0.0


## Mana-Bound: the last mana die spent comes back, as a Power.
static func mana_spent(f: Fighter) -> void:
	if has(f, "mana_bound") and f.mana_tapped > 0 and Spells.ready_dice(f) == 0 and power(f, "mana_bound", "MANA-BOUND"):
		f.mana_tapped -= 1


# --- Item Powers ---

## How many Item Powers this hero can wake between camps.
static func activations(f: Fighter) -> int:
	return int(ACTIVATIONS[clampi(int(f.data.get("level", 1)), 0, ACTIVATIONS.size() - 1)])


static func used(f: Fighter) -> Array:
	return f.spent.get("powers", [])


## Powers that come back after a Short Rest: a Rally can wake them a second time.
const SHORT: Array[String] = ["venomous", "Shield-Bracer", "Ring of the Ram"]


## Can this item's Power wake now? Each from a different item, and as many as the hero has.
static func ready(f: Fighter, id: String) -> bool:
	var spent := used(f)
	var rallied := int(f.spent.get("rallied", 0))
	if spent.size() >= activations(f) + rallied:
		return false
	return not id in spent or (id in SHORT and rallied > 0 and spent.count(id) <= rallied)


## Wake a Power, if it can: true when it did.
static func power(f: Fighter, id: String, word: String) -> bool:
	if not ready(f, id):
		return false
	var spent := used(f).duplicate()
	spent.append(id)
	f.spent["powers"] = spent
	Events.feature_used.emit(f, f, word, COLOR)
	return true


static func left(f: Fighter) -> int:
	return maxi(activations(f) + int(f.spent.get("rallied", 0)) - used(f).size(), 0)


## Does this hero carry any Powers at all? For the HUD's pips.
static func has_powers(f: Fighter) -> bool:
	for id: String in f.gear_tags.get("enchants", {}).keys() + f.coats.values():
		if id in ["venomous", "mending", "mana_bound"]:
			return true
	for name: String in f.gear_tags.get("worn_items", []):
		if WORN[name].get("power", false):
			return true
	return false


## A place made safe: the Rally (one Power back, once between camps), and the Belt of Endurance.
static func secured(heroes: Array) -> void:
	for f: Fighter in heroes:
		if is_instance_valid(f) and not f.coats.is_empty():
			f.coats.clear()  # brewed oils and tinctures last a place
			Events.say("The brews on %s's gear have worn off" % f.display_name, Alchemy.COLOR)
		if is_instance_valid(f) and not f.elixir.is_empty():
			Events.say("%s's %s has run its course" % [f.display_name, Alchemy.POTIONS[Alchemy.elixir_of(f)].name], Alchemy.COLOR)
			Alchemy.end_elixir(f)  # an Elixir lasts the place
		if not is_instance_valid(f) or not f.is_up():
			continue
		if wears(f, "Amulet of the Hearth"):
			f.heal(HEARTH * float(f.data.get("level", 1)) * HeroKits.HP_SCALE)
		if not used(f).is_empty() and int(f.spent.get("rallied", 0)) == 0:
			f.spent["rallied"] = 1
		if f.exhaustion >= 1.0 and wears(f, "Belt of Endurance") and power(f, "Belt of Endurance", "BELT OF ENDURANCE"):
			f.exhaustion = maxf(f.exhaustion - 1.0, 0.0)


# --- The Enchanter's Codex ---
## A rolled scroll in the pack, one to an enchanter: the enchantments absorbed into it, and rune points.
## Absorbing (at the Estate's Enchanting Table, or the Workshops' enchanter for a fee) lifts an enchantment
## out of a piece, leaving it plain, onto the Codex's list with its runes. Laying a known one by hand then
## costs its runes in place of its Affinity Material. Rune Scrolls, found, add runes or teach one.
## known: ids, "resistant:Cold" for a Resistant one.

const RUNES := {1: 2, 2: 5, 3: 12}        ## Simple, Advanced, Elite: given absorbing, spent laying
const CODEX_NAME := "Enchanter's Codex"
const CODEX_PRICE := 50
const ABSORB_FEE := 0.1                   ## the Workshops' enchanter: a tenth of the enchantment's price
const SCROLL_RUNES := [2, 6]
const SCROLL_TEACHES := 0.4               ## the share of Rune Scrolls that teach an enchantment, not runes
const ARCANA_CHANCE := 0.04               ## a chest's chance of salts or a Rune Scroll (as of a magic piece)
const HOARD_ARCANA := 0.5                 ## a hoard's


static func codex() -> Dictionary:
	return {"kind": "codex", "name": CODEX_NAME, "known": [], "runes": 0}


static func codex_in(pack: Backpack) -> Dictionary:
	if pack == null:
		return {}
	for item: Dictionary in pack.items():
		if item.get("kind", "") == "codex":
			return item
	return {}


static func runes_for(id: String) -> int:
	return int(RUNES.get(int(data(id.get_slice(":", 0)).get("tier", 1)), 2))


## "Flaming", "Resistant (Cold)".
static func known_name(entry: String) -> String:
	var id := entry.get_slice(":", 0)
	return "%s (%s)" % [data(id).name, entry.get_slice(":", 1)] if entry.contains(":") else String(data(id).name)


## Can this piece's (first) enchantment be lifted into a Codex? Worn Items are made, not enchanted.
static func absorbable(item: Dictionary) -> bool:
	return item.get("kind", "") == "gear" and not of(item).is_empty() and not is_worn_item(String(item.get("name", "")))


## Lift the piece's enchantment into the Codex: the piece goes plain (or keeps its second), the Codex learns
## it and gains its runes. Returns what was learnt, for the line.
static func absorb(item: Dictionary, book: Dictionary) -> String:
	var taken := take(item)
	var entry := "resistant:%s" % taken[1] if taken[0] == "resistant" else String(taken[0])
	var known: Array = book.get("known", [])
	if not entry in known:
		known.append(entry)
	book["known"] = known
	book["runes"] = int(book.get("runes", 0)) + runes_for(entry)
	return entry


## A found Rune Scroll: runes, or one enchantment to know.
static func rune_scroll(rng: RandomNumberGenerator) -> Dictionary:
	if rng.randf() < SCROLL_TEACHES:
		var ids: Array[String] = []
		for table: Dictionary in [WEAPON, ARMOUR, FOCUS]:
			for id: String in table:
				if int(table[id].tier) <= 2 and id != "resistant":
					ids.append(id)
		var id := ids[rng.randi_range(0, ids.size() - 1)]
		return {"kind": "rune_scroll", "name": "Rune Scroll: %s" % data(id).name, "teaches": id}
	var runes := rng.randi_range(SCROLL_RUNES[0], SCROLL_RUNES[1])
	return {"kind": "rune_scroll", "name": "Rune Scroll (%d runes)" % runes, "runes": runes}


## Read a Rune Scroll into a Codex: its runes, or its enchantment (runes instead if it's known). The scroll
## crumbles. Returns the line.
static func read_into(scroll: Dictionary, book: Dictionary) -> String:
	if scroll.has("teaches"):
		var id := String(scroll.teaches)
		var known: Array = book.get("known", [])
		if not id in known:
			known.append(id)
			book["known"] = known
			return "The Codex takes in %s" % data(id).name
		book["runes"] = int(book.get("runes", 0)) + runes_for(id)
		return "%s is known already: %d runes instead" % [data(id).name, runes_for(id)]
	book["runes"] = int(book.get("runes", 0)) + int(scroll.get("runes", 0))
	return "+%d runes: the Codex holds %d" % [int(scroll.get("runes", 0)), int(book.runes)]


## Salts or a Rune Scroll, half and half: neither sells.
static func arcana(rng: RandomNumberGenerator) -> Dictionary:
	return Alchemy.salts(rng) if rng.randf() < 0.5 else rune_scroll(rng)


static func arcana_find(rng: RandomNumberGenerator, chance := ARCANA_CHANCE) -> Dictionary:
	return arcana(rng) if rng.randf() < chance else {}


# --- Finding them ---

## A random enchanted piece one of these classes uses, Simple or Advanced (Elite at the deepest), or {}.
static func find(rng: RandomNumberGenerator, jobs: Array, up_to := 2) -> Dictionary:
	var pieces: Array[String] = []
	for job: String in jobs:
		for name: String in Rulebook.classes().get(job, {}).get("gear", {}):
			var e: Dictionary = Rulebook.classes()[job].gear[name]
			if Catalog.tier(e) <= 2 and not name in pieces and not fitting(name, up_to).is_empty():
				pieces.append(name)
	if pieces.is_empty():
		return {}
	pieces.sort()
	var name := pieces[rng.randi_range(0, pieces.size() - 1)]
	var ids := fitting(name, up_to)
	var id := ids[rng.randi_range(0, ids.size() - 1)]
	return make(name, id, RESIST_TYPES[rng.randi_range(0, RESIST_TYPES.size() - 1)])


## A chest, now and then: an enchanted piece one of the party could use.
static func chest_find(rng: RandomNumberGenerator) -> Dictionary:
	if rng.randf() >= CHEST_CHANCE:
		return {}
	return find(rng, party_jobs(), 2)


static func party_jobs() -> Array:
	var jobs: Array = []
	for member: Dictionary in Run.party:
		jobs.append(String(member.data.get("sheet", {}).get("job", "")))
	return jobs


## A worn item of the hero's level or under, or {}.
static func find_worn(rng: RandomNumberGenerator, level: int) -> Dictionary:
	var names: Array[String] = []
	for name: String in WORN:
		if int(WORN[name].level) <= level:
			names.append(name)
	if names.is_empty():
		return {}
	names.sort()
	return worn_item(names[rng.randi_range(0, names.size() - 1)])


## A heart's hoard: one magic item from Difficult jobs, half the time at Challenging. An enchanted piece
## or a worn item, Elite enchantments from Dangerous.
static func hoard_find(rng: RandomNumberGenerator, jobs: Array, die: int, level: int) -> Dictionary:
	if die < HOARD_FROM or die == HOARD_FROM and rng.randf() >= 0.5:
		return {}
	if rng.randf() < 0.35:
		return find_worn(rng, maxi(level, 1))
	return find(rng, jobs, 3 if die >= 10 else 2)


## Disenchant Magic Item: Aether Crystals' worth.
static func aether(item: Dictionary) -> int:
	if WORN.has(String(item.get("name", ""))):
		return floori(int(WORN[item.name].price) * DISENCHANT_SHARE)
	return floori((int(data(of(item)).get("price", 0)) + int(data(second(item)).get("price", 0))) * DISENCHANT_SHARE)


## A plain piece, the magic taken out.
static func plain(item: Dictionary) -> Dictionary:
	var out := item.duplicate()
	out.erase("enchant")
	out.erase("enchant2")
	out.erase("resist")
	return out
