class_name Catalog
## Every class's Arsenal (weapons and shields), Armory (armour) and Equipment, as the wiki lists
## them, and what each piece means in a duel. The same name can be in two catalogues with
## different numbers (a Paladin's Javelin isn't a Fighter's): ask with the job when you know it.

const TIERS := {"Simple": 1, "Advanced": 2, "Elite": 3, "Masterwork": 4}
## The outfitter keeps Simple and Advanced. Elite and Masterwork are found, or made, later.
const SOLD_UP_TO := 2

## A shield's guard, by size: how much it soaks before it breaks, how fast it comes back,
## and which directions it holds.
const SHIELD := {
	"Small": {"capacity": 40.0, "recovery": 22.0},
	"Medium": {"capacity": 60.0, "recovery": 15.0},
	"Large": {"capacity": 85.0, "recovery": 10.0},
}
const DEFENSIVE_GUARD := 1.2       ## Defensive shields hold this much more
## Weapon qualities in a duel, against the hero's kit weapon. windup: longer is slower.
const LIGHT := {"windup": 0.88, "damage": 1.0}
const HEAVY := {"windup": 1.15, "damage": 1.1}
const DEFENSIVE_BLOCK := 0.75      ## stamina a block costs
## Selling gear back: a quarter of its price, and a good haggle (CHA (Oration)) brings it up to
## three quarters, never more. Each point the roll makes over HAGGLE_FROM adds a step.
const RESALE := Vector2(0.25, 0.75)
const HAGGLE_STEP := 0.05
const HAGGLE_FROM := 10
const HAGGLE_SKILL := "CHA (Oration)"
## What a shop's work fetches back: never more than this share of what was paid for it, so buying cheap
## with Influence and selling dear can't be done round and round. Found, crafted and stolen value sells as before.
const SHOP_BACK := 0.9
const BARE_HANDS := 2.0            ## a fist's average, for an empty main hand
const HAND_LIMITS := Vector2(0.5, 1.8)


## The entry for a name: from the job's own catalogue if it's there, else the first that has it.
static func entry(name: String, job := "") -> Dictionary:
	var classes := Rulebook.classes()
	if job and classes.has(job) and classes[job].get("gear", {}).has(name):
		return classes[job].gear[name]
	for calling: String in classes:
		var gear: Dictionary = classes[calling].get("gear", {})
		if gear.has(name):
			return gear[name]
	return {}


static func tier(e: Dictionary) -> int:
	return int(TIERS.get(e.get("tier", "Simple"), 1))


static func qualities(e: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for q: String in String(e.get("qualities", "")).replace(".", ",").split(","):
		if q.strip_edges():
			out.append(q.strip_edges())
	return out


static func has_quality(e: Dictionary, quality: String) -> bool:
	return qualities(e).any(func(q: String) -> bool: return q.begins_with(quality))


static func bulky(e: Dictionary) -> bool:
	return String(e.get("slots", "")).begins_with("Bulky")


static func is_weapon(e: Dictionary) -> bool:
	return e.has("damage")


static func is_shield(e: Dictionary) -> bool:
	return e.has("shield")


## A Bladesinger's choices: Simple or Advanced, one-handed, not ranged and not a shield, from the
## Arsenals of the classes in the game.
static func blades() -> Array[String]:
	var out: Array[String] = []
	for job: String in HeroKits.KITS:
		for name: String in Rulebook.classes().get(job, {}).get("gear", {}):
			var e: Dictionary = Rulebook.classes()[job].gear[name]
			if e.get("catalog", "") == "arsenal" and tier(e) <= 2 and is_weapon(e) and not is_shield(e) and not bulky(e) \
					and not has_quality(e, "Heavy") and not has_quality(e, "Ranged") and not name in out:
				out.append(name)
	return out


static func is_armour(e: Dictionary) -> bool:
	return e.has("armour")


## "1d4 + 1 Pierce or Slash" is 3.5. "2d6 Slash" is 7.
static func average(e: Dictionary) -> float:
	var text := String(e.get("damage", ""))
	var found := RegEx.create_from_string("(\\d+)d(\\d+)(?:\\s*\\+\\s*(\\d+))?").search(text)
	if found == null:
		return BARE_HANDS
	var dice := int(found.get_string(1))
	var sides := int(found.get_string(2))
	var flat := int(found.get_string(3)) if found.get_string(3) else 0
	return dice * (sides + 1) / 2.0 + flat


## Large if it's Bulky, Medium if it turns 2 or more, else Small.
static func shield_size(e: Dictionary) -> String:
	if bulky(e):
		return "Large"
	return "Medium" if int(e.get("shield", 0)) >= 2 else "Small"


## What a worn shield does in a duel. Empty if it isn't one.
static func shield_guard(e: Dictionary) -> Dictionary:
	if not is_shield(e):
		return {}
	var size := shield_size(e)
	var capacity: float = SHIELD[size].capacity * (DEFENSIVE_GUARD if has_quality(e, "Defensive") else 1.0)
	return {"size": size, "capacity": capacity, "recovery": SHIELD[size].recovery}


## How a weapon swings next to another: {damage, windup, block}, each a multiplier.
static func hand(worn: Dictionary, kit: Dictionary) -> Dictionary:
	var damage := average(worn) / average(kit) if is_weapon(kit) else 1.0
	var windup := 1.0
	var block := 1.0
	for e: Dictionary in [worn, kit]:
		var toward := 1.0 if e == worn else -1.0
		if has_quality(e, "Light"):
			windup *= pow(LIGHT.windup, toward)
		if has_quality(e, "Heavy"):
			windup *= pow(HEAVY.windup, toward)
			damage *= pow(HEAVY.damage, toward)
		if has_quality(e, "Defensive"):
			block *= pow(DEFENSIVE_BLOCK, toward)
	var out := {"damage": clampf(damage, HAND_LIMITS.x, HAND_LIMITS.y), "windup": windup, "block": block}
	if is_weapon(worn):
		out.merge(Weapons.profile_of(String(worn.get("damage", ""))))  # {profile, types}: how each direction lands
	return out


## What the outfitter has for these callings: [{name, job, entry}], cheapest first, each name once.
## up_to: the best tier on the shelf. A town's Common keeps only Simple; a Market has Advanced.
static func for_sale(jobs: Array, up_to := SOLD_UP_TO) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var seen := {}
	var classes := Rulebook.classes()
	for job: String in jobs:
		for name: String in classes.get(job, {}).get("gear", {}):
			var e: Dictionary = classes[job].gear[name]
			if seen.has(name) or tier(e) > mini(up_to, SOLD_UP_TO) or int(e.get("price", 0)) <= 0:
				continue
			seen[name] = true
			out.append({"name": name, "job": job, "entry": e})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.entry.price) < int(b.entry.price))
	return out


## Which catalogue a piece is from: arsenal, armory or equipment.
static func catalogue_of(e: Dictionary) -> String:
	return String(e.get("catalog", "equipment"))


## Can someone with this proficiency (CharacterSheet.proficiency()) wear it? Only pieces from their
## own class's catalogues, and only tiers they've reached. Things in no catalogue are anyone's.
static func usable(name: String, proficiency: Dictionary) -> bool:
	if proficiency.is_empty() or Ammo.CASES.has(Ammo.case_name(name)):
		return true  # anyone can carry the cases for their shots
	var own: Dictionary = Rulebook.classes().get(proficiency.get("job", ""), {}).get("gear", {})
	if not own.has(name):
		var other := entry(name)
		return other.is_empty() or proficiency.get("magpie", false) and tier(other) <= 1 \
			or name == proficiency.get("blade", "") or _quartermaster(name, proficiency) \
			or proficiency.get("light_armour", false) and String(other.get("armour", "")) == "Light"  # the Thief's Magpie; the Bladesinger's
	var e: Dictionary = own[name]
	return tier(e) <= int(proficiency.get(catalogue_of(e), 1))


## Quartermaster: another class's Arsenal and Armory, at the tier the Talent reached.
static func _quartermaster(name: String, proficiency: Dictionary) -> bool:
	var also: Dictionary = proficiency.get("also", {})
	for job: String in also:
		var gear: Dictionary = Rulebook.classes().get(job, {}).get("gear", {})
		if gear.has(name) and catalogue_of(gear[name]) in ["arsenal", "armory"] and tier(gear[name]) <= int(also[job]):
			return true
	return false


## Why not, for the screen. Empty if it can be worn.
static func refusal(name: String, proficiency: Dictionary) -> String:
	if usable(name, proficiency):
		return ""
	var own: Dictionary = Rulebook.classes().get(proficiency.get("job", ""), {}).get("gear", {})
	if not own.has(name):
		return "A %s isn't trained in that" % String(proficiency.job)
	var adept: int = int(HeroKits.ADEPT_AT.get(proficiency.job, {}).get(catalogue_of(own[name]), 0))
	if adept > 0:
		return "%s gear takes level %d" % [own[name].tier, adept]
	return "%s gear isn't for a %s yet" % [own[name].tier, String(proficiency.job)]


## The share of its price a stall offers after a haggle that totalled `total` (0: no haggle yet),
## to a party with this much Influence in town: that moves the first offer (Towns.SALE_STEP).
static func resale_share(total: int, influence := 0) -> float:
	var start := RESALE.x + Towns.SALE_STEP * influence
	var haggle := maxf(HAGGLE_STEP * (total - HAGGLE_FROM + 1), 0.0) if total > 0 else 0.0
	return clampf(start + haggle, Towns.SALE_FLOOR, RESALE.y)


static func resale(name: String, total := 0, influence := 0) -> int:
	return floori(int(entry(name).get("price", 0)) * resale_share(total, influence))


## The same for a piece in hand: a masterwork one is worth its material too. The part of its worth bought
## from a shop ("bought", at list price, for "paid" coin) fetches no more than SHOP_BACK of what was paid.
static func resale_item(item: Dictionary, total := 0, influence := 0) -> int:
	var share := resale_share(total, influence)
	var value := Enchants.price(item)
	var bought := mini(int(item.get("bought", 0)), value)
	if bought <= 0:
		return floori(value * share)
	return floori((value - bought) * share + minf(bought * share, int(item.get("paid", 0)) * SHOP_BACK))


## A shop's work on a piece: its list worth and the coin paid for it, remembered for resale.
static func bought(item: Dictionary, list: int, paid: int) -> Dictionary:
	item["bought"] = int(item.get("bought", 0)) + list
	item["paid"] = int(item.get("paid", 0)) + paid
	return item
