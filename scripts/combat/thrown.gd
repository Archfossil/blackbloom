class_name Thrown
## Ranged and Thrown weapons in hand. A Ranged one (bow, crossbow, sling) gives its wielder shots,
## scaled from a template by its damage, and a Ready move; a melee weapon takes them away. A
## Thrown one gives Throw: spares in the pack go first, then the one in hand. Thrown weapons
## land as a pile to pick up, and come back when the node is secured.

const READY: Array[String] = ["draw_bow", "draw_crossbow", "draw_sling"]
## The body weapon whose shots a group borrows, and the damage that template is made for.
const TEMPLATE := {"Crossbow": ["light_crossbow", 4.5], "Bow": ["war_bow", 3.5], "Sling": ["war_bow", 3.5]}
const PER_FOOT := 0.45              ## metres of range a foot of the catalogue's range gives
const SHOT_RANGE := Vector2(12.0, 30.0)
const THROW_RANGE := Vector2(8.0, 18.0)
const THROW_SPEED := 22.0
const SLOW := 1.2                   ## windup for Slow Loading


static func ready_move(e: Dictionary) -> String:
	match String(e.get("group", "")):
		"Crossbow":
			return "draw_crossbow"
		"Sling":
			return "draw_sling"
	return "draw_bow"


## "Ranged (60/120 ft)" or "Thrown (20/40 ft)": [normal, long] in feet, or [] without it.
static func reach_of(e: Dictionary, quality: String) -> Array[float]:
	for q in Catalog.qualities(e):
		if q.begins_with(quality):
			var found := RegEx.create_from_string("(\\d+)\\s*/\\s*(\\d+)").search(q)
			if found:
				return [float(found.get_string(1)), float(found.get_string(2))]
	return []


## The shots a Ranged weapon gives, for Weapons' `ranged` block; {} for anything else.
static func shots(e: Dictionary) -> Dictionary:
	if not Catalog.has_quality(e, "Ranged"):
		return {}
	var template: Array = TEMPLATE.get(String(e.get("group", "")), TEMPLATE.Bow)
	var mode: Dictionary = Weapons.DATA[template[0]].ranged.duplicate(true)
	var scale := Catalog.average(e) / float(template[1])
	var slow := SLOW if Catalog.has_quality(e, "Slow Loading") else 1.0
	for kind: String in ["light", "heavy"]:
		mode[kind].damage = float(mode[kind].damage) * scale
		mode[kind].windup = float(mode[kind].windup) * slow
	var feet := reach_of(e, "Ranged")
	if not feet.is_empty():
		mode.range = clampf(feet[0] * PER_FOOT, SHOT_RANGE.x, SHOT_RANGE.y)
	mode.label = String(e.get("group", mode.label))
	return mode


## Its damage when thrown: "1d8 Pierce (1d10 thrown)" throws as 1d10.
static func thrown_average(e: Dictionary) -> float:
	var found := RegEx.create_from_string("\\((\\d+d\\d+) thrown\\)").search(String(e.get("damage", "")))
	return Catalog.average({"damage": found.get_string(1)}) if found else Catalog.average(e)


static func damage_type(e: Dictionary) -> String:
	for type: String in ["Pierce", "Slash", "Crush", "Rend"]:
		if String(e.get("damage", "")).contains(type):
			return type
	return "Pierce"


## Spares of the Thrown weapon in hand, in the pack.
static func spares(f: Fighter) -> int:
	var named := String(f.gear_tags.get("main", ""))
	if f.pack == null or named.is_empty():
		return 0
	return f.pack.items().filter(func(i: Dictionary) -> bool: return String(i.get("name", "")) == named).size()


## Throw: a spare from the pack, or the one in hand. "" when it flew, or why it didn't.
static func throw(f: Fighter) -> String:
	var pack := f.pack
	var named := String(f.gear_tags.get("main", ""))
	var e := Catalog.entry(named, String(f.data.get("job", "")))
	if pack == null or not Catalog.has_quality(e, "Thrown"):
		return "Nothing to throw"
	var item: Dictionary = {}
	for spare in pack.items():
		if String(spare.get("name", "")) == named:
			item = spare
			break
	var from_hand := item.is_empty()
	if from_hand:
		item = pack.worn.get("main", {})
	pack.remove(item)
	f.thrown_items.append(item)
	var feet := reach_of(e, "Thrown")
	Projectile.launch(f, {"type": damage_type(e), "damage": thrown_average(e) * HeroKits.HP_SCALE * f.damage_mult, "stagger": 0.3,
		"speed": THROW_SPEED, "range": (clampf(feet[1] * PER_FOOT, THROW_RANGE.x, THROW_RANGE.y) if not feet.is_empty() else THROW_RANGE.x) * (Enchants.FAR if Enchants.has(f, "far_flying") else 1.0),
		"color": Color("c8ccd0"), "thrown": true, "drops": item, "returns": Enchants.of(item) == "returning" and Enchants.has(f, "returning")})
	if from_hand:
		redress(f)
		Events.say("%s throws their %s: bare-handed until it's picked up" % [f.display_name, named], Color("d8b65a"))
	return ""


## What's in hand changed: the numbers and the buttons follow.
static func redress(f: Fighter) -> void:
	if f.pack == null or not f.data.has("sheet"):
		return
	f.put_on(HeroKits.worn_numbers(CharacterSheet.from_dict(f.data.sheet), f.pack.hands()))
	Exploits.refit(f, f.pack)


## Picked up: back in hand if the hand is empty, else into the pack. False if there's no room.
static func take_back(f: Fighter, item: Dictionary) -> bool:
	f.thrown_items.erase(item)
	if f.pack == null:
		return false
	if f.pack.in_slot("main").is_empty() and f.pack.wear(item, "main").is_empty():
		redress(f)
		return true
	return f.pack.stow(item)


## The node secured: whatever they threw comes back, from wherever it lies.
static func secured(f: Fighter, piles: Array) -> void:
	for item: Dictionary in f.thrown_items.duplicate():
		for pile: TreasurePile in piles:
			var at := pile.pieces.find(item)
			if at >= 0:
				pile.pieces.remove_at(at)
				pile.enabled = not pile.pieces.is_empty()
		take_back(f, item)
	f.thrown_items.clear()
