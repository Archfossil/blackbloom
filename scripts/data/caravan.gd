class_name Caravan
## Holdings and the party's own wagon (the wiki's Holdings and Caravan pages). A Holding is 250 coin put into
## something big; it buys a standard wagon at any Common and upgrades at a Workshop. The wagon is
## Run.own_wagon: {} for none, or {damage, upgrades: [ids], nest: extra Crow's Nest levels}. Without one,
## the client lends a cart for the job (the standard wagon, with nothing fitted).

const HOLDING := 250               ## what a Holding costs at a Market's moneychanger
const SELL_BACK := 125             ## an unspent one, sold back
const REPAIR := 5                  ## coin a point of Armor at a Workshop

## The standard wagon, as it comes with its two horses.
const ARMOR := 5
const MOBILITY := 5
const PROFILE := 1
const FRAME := 3
const CARGO := 20
const CREW := 3                    ## the fewest hands who can move it
const NEST_MOST := 2               ## the Crow's Nest can be raised this many times past the first

## Each costs 1 Holding and a point of Frame unless it says otherwise. crew: hands it needs, past the wagon's
## own three, or it does nothing. group: how the Workshop lists them.
const UPGRADES := {
	# Profile
	"camouflage": {"name": "Camouflage Canvas", "group": "Profile", "text": "Profile -5 in the Forest (and the Tropics)."},
	"lamps": {"name": "Carriage Lamps", "group": "Profile", "text": "Advantage on PER checks at camp. Profile +5."},
	"false_flag": {"name": "False Flag Set", "group": "Profile", "text": "Profile -3 on the first two and last two cards of a road, near a town."},
	"tarps": {"name": "Obfuscating Tarps", "group": "Profile", "text": "Profile -10 at camp: much harder to find."},
	"ornate_torch": {"name": "Ornate Torch", "group": "Profile", "text": "Profile +3. Night cards are met as if at Twilight."},
	"pennant": {"name": "Pennant of Renown", "group": "Profile", "text": "Profile +4. Each of you gains 1d6 Limelight coming into a town."},
	"flares": {"name": "Signal Flares", "group": "Profile", "once": true,
		"text": "Once: the first time you'd get Lost, the flares go up and you can't get Lost for three cards. Profile +10 for the rest of that road. Then they're gone."},
	# Armor
	"crows_nest": {"name": "Crow's Nest", "group": "Armor", "crew": 1, "text": "The Warden's level +2 (raise it twice more, 1 Holding each, up to +6). Needs a Warden and a hand aloft."},
	"iron_wheels": {"name": "Iron Banded Wheels", "group": "Armor", "text": "Armor +2, Mobility -1."},
	"ballistae": {"name": "Mounted Ballistae", "group": "Armor", "crew": 2, "text": "Armor +3, Profile +2. Needs two hands on the winches."},
	"axles": {"name": "Reinforced Axles", "group": "Armor", "text": "Armor +1. A failed test never leaves you Stuck (waiting by choice still does)."},
	"ram": {"name": "Spiked Ram", "group": "Armor", "text": "Armor +3 on Defend tests."},
	"plating": {"name": "Steel Plating", "group": "Armor", "text": "Armor +1."},
	# Mobility
	"suspension": {"name": "Cutting Edge Suspension", "group": "Mobility", "text": "Mobility +1."},
	"sail": {"name": "Enchanted Sail", "group": "Mobility", "crew": 1, "text": "Mobility +2 on Grasslands (and Badlands, Coast, Desert, Tundra). Needs a hand on the sheets."},
	"double_hitch": {"name": "Double Hitch", "group": "Mobility", "text": "Four horses instead of two: Mobility +4, Profile +2."},
	# Cargo
	"trunk": {"name": "Storage Trunk", "group": "Cargo", "text": "Cargo +3."},
	"deep_trunk": {"name": "Deep Storage Trunk", "group": "Cargo", "text": "Cargo +7."},
	"smugglers_trunk": {"name": "Smuggler's Trunk", "group": "Cargo", "text": "Cargo +2. Nobody finds what's inside without knowing it's there."},
	"strongbox": {"name": "Strongbox", "group": "Cargo", "text": "Cargo +4. What's in it can't be stolen."},
	"deep_strongbox": {"name": "Deep Strongbox", "group": "Cargo", "text": "Cargo +6. What's in it can't be stolen."},
	# Comfort
	"cabinet": {"name": "Artifact Restoration Cabinet", "group": "Comfort", "crew": 1, "text": "Cargo +3. Treasure that rode home in the wagon sells for 10% more. Needs a hand to tend it."},
	"medical": {"name": "Medical Supplies", "group": "Comfort", "text": "Hit Dice spent at camp always roll their highest."},
	"stew_pot": {"name": "Stew Pot", "group": "Comfort", "crew": 1, "text": "The crew and Followers each eat 2 fewer Camp Supplies at camp. Needs a cook."},
	"herb_table": {"name": "Herbalist's Table", "group": "Comfort", "crew": 1, "text": "Beds of herbs along the wagon's side: a Herbalist post can be held. Needs a hand to keep them watered."},
	"tea": {"name": "Tea Service", "group": "Comfort", "text": "Once a card, a hostile Wayfarer's mood is rolled again."},
	"waffles": {"name": "Waffle Iron", "group": "Comfort", "text": "Makes delicious waffles. Everyone likes waffles."},
	# Equipment
	"climbing": {"name": "Climbing Gear", "group": "Equipment", "text": "Advantage on Mobility tests in the Mountains."},
}
const GROUPS: Array[String] = ["Profile", "Armor", "Mobility", "Cargo", "Comfort", "Equipment"]
## What each upgrade adds. armor_defend counts only on Defend tests; profile is the floor.
const ARMOR_ADD := {"iron_wheels": 2, "ballistae": 3, "axles": 1, "plating": 1}
const MOBILITY_ADD := {"iron_wheels": -1, "suspension": 1, "double_hitch": 4}
const PROFILE_ADD := {"lamps": 5, "ornate_torch": 3, "pennant": 4, "ballistae": 2, "double_hitch": 2}
const CARGO_ADD := {"trunk": 3, "deep_trunk": 7, "smugglers_trunk": 2, "strongbox": 4, "deep_strongbox": 6, "cabinet": 3}
const RAM := 3
const SAIL := 2
const SAIL_LANDS: Array[String] = ["Grasslands", "Badlands", "Coast", "Desert", "Tundra"]
const CAMO := 5
const CAMO_LANDS: Array[String] = ["Forest", "Tropic"]
const FALSE_FLAG := 3
const FLAG_CARDS := 2              ## how many cards at each end of a road count as near a town
const TARPS := 10
const FLARES_PROFILE := 10
const FLARES_CARDS := 3
const NEST_LEVELS := 2             ## the Warden's level, each step of the nest
const STEW := 2
const CABINET := 1.1
const PENNANT_DIE := 6


static func fitted(wagon: Dictionary) -> Array[String]:
	var out: Array[String] = []
	out.assign(wagon.get("upgrades", []))
	return out


static func frame_used(wagon: Dictionary) -> int:
	return fitted(wagon).size()


static func frame_left(wagon: Dictionary) -> int:
	return FRAME - frame_used(wagon)


## The upgrades whose crew stations are filled, with this many hands along: the wagon's own three move it,
## and each station after that takes its hands in the order they were fitted.
static func working(wagon: Dictionary, crew: int) -> Array[String]:
	var out: Array[String] = []
	var spare := crew - CREW
	for id in fitted(wagon):
		var hands := int(UPGRADES[id].get("crew", 0))
		if hands <= spare:
			spare -= hands
			out.append(id)
	return out


static func max_armor(wagon: Dictionary) -> int:
	var total := ARMOR
	for id in fitted(wagon):
		total += int(ARMOR_ADD.get(id, 0))
	return total


static func mobility(wagon: Dictionary) -> int:
	var total := MOBILITY
	for id in fitted(wagon):
		total += int(MOBILITY_ADD.get(id, 0))
	return total


static func cargo(wagon: Dictionary) -> int:
	var total := CARGO
	for id in fitted(wagon):
		total += int(CARGO_ADD.get(id, 0))
	return total


## Holdings sunk into it, for the record (and Legacy): the wagon, every upgrade, each step of the nest.
static func worth(wagon: Dictionary) -> int:
	return 0 if wagon.is_empty() else 1 + frame_used(wagon) + int(wagon.get("nest", 0))


## The last thing a repossession takes before the wagon itself: the most recent upgrade, or a step of the nest.
static func strip(wagon: Dictionary) -> String:
	if int(wagon.get("nest", 0)) > 0:
		wagon.nest = int(wagon.nest) - 1
		return "a step of the Crow's Nest"
	var ups := fitted(wagon)
	if ups.is_empty():
		return ""
	var gone: String = ups.pop_back()
	wagon.upgrades = ups
	return UPGRADES[gone].name


static func describe(wagon: Dictionary) -> String:
	if wagon.is_empty():
		return "No wagon of your own: clients lend one for the job."
	var ups := fitted(wagon).map(func(id: String) -> String: return UPGRADES[id].name + (" +%d" % int(wagon.nest) if id == "crows_nest" and int(wagon.get("nest", 0)) > 0 else ""))
	return "Your wagon: Armor %d of %d, Mobility %d, Cargo %d, Frame %d of %d used%s." % [max_armor(wagon) - int(wagon.get("damage", 0)),
		max_armor(wagon), mobility(wagon), cargo(wagon), frame_used(wagon), FRAME, (": " + ", ".join(ups)) if not ups.is_empty() else ""]
