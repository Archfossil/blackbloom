class_name Ammo
## Ammunition, counted. A bow, crossbow or sling shoots only from a case of the right shots: the
## one worn at the waist first, then spares in the pack. A case is gear, {kind: "gear", name, shots};
## without `shots` it's full. Half the shots loosed in a place come back when it's secured, and
## a hero with a blade makes more at camp. Only heroes count: a fighter with no pack shoots freely.

## Each case: the weapon group it feeds, how many it holds, its price, and the word when it's out.
const CASES := {
	"Arrow quiver": {"for": "Bow", "holds": 20, "price": 5, "shots": "arrows"},
	"Bolt case": {"for": "Crossbow", "holds": 15, "price": 5, "shots": "bolts"},
	"Bullet pouch": {"for": "Sling", "holds": 30, "price": 1, "shots": "bullets"},
}
## The catalogues' other names for the same cases.
const ALIAS := {"Quiver": "Arrow quiver", "Bolt Case": "Bolt case", "Quarrel case": "Bolt case", "Bullet Pouch": "Bullet pouch"}
const FEW := 5                ## "FEW ARROWS" when a hero is down to this many
const BACK := 0.5             ## of the shots loosed in a place, found again when it's secured
const FLETCH := 10            ## shots a hero with a blade makes at camp, into one case
const GREY := Color("b9b2a6")


static func case_name(name: String) -> String:
	return ALIAS.get(name, name)


static func is_case(item: Dictionary) -> bool:
	return item.get("kind", "") == "gear" and CASES.has(case_name(String(item.get("name", ""))))


static func info(item: Dictionary) -> Dictionary:
	return CASES[case_name(item.name)]


static func shots_in(item: Dictionary) -> int:
	return int(item.get("shots", info(item).holds))


## A fresh case, full or with this many.
static func case(name: String, shots := -1) -> Dictionary:
	var c := case_name(name)
	return {"kind": "gear", "name": c, "shots": int(CASES[c].holds) if shots < 0 else shots}


## The group a fighter's ranged weapon shoots from: "Bow", "Crossbow", "Sling", or "" for none
## (a wand, a staff, a monster's bow: no ammunition).
static func group_of(f: Fighter) -> String:
	var label := String(f.weapon.get("ranged", {}).get("label", ""))
	for c: String in CASES:
		if CASES[c]["for"] == label:
			return label
	return ""


static func counts(f: Fighter) -> bool:
	return f.pack != null and f.data.has("sheet") and group_of(f) != ""


## Cases of shots for this group: the worn one first, then the grid.
static func cases(pack: Backpack, group: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if pack == null:
		return out
	for item: Dictionary in pack.worn.values():
		if is_case(item) and info(item)["for"] == group:
			out.append(item)
	for item in pack.items():
		if is_case(item) and info(item)["for"] == group:
			out.append(item)
	return out


static func left(f: Fighter) -> int:
	var total := 0
	for c in cases(f.pack, group_of(f)):
		total += shots_in(c)
	return total


## Can it shoot at all? Always, for anything that doesn't count.
static func has_shot(f: Fighter) -> bool:
	return not counts(f) or left(f) > 0


static func word(f: Fighter) -> String:
	for c: String in CASES:
		if CASES[c]["for"] == group_of(f):
			return String(CASES[c].shots).to_upper()
	return "SHOTS"


## One shot loosed. Out of the worn case first; the last one drops the hero out of the stance.
static func spend(f: Fighter) -> void:
	if not counts(f):
		return
	for c in cases(f.pack, group_of(f)):
		var n := shots_in(c)
		if n > 0:
			c["shots"] = n - 1
			f.set_meta("loosed", int(f.get_meta("loosed", 0)) + 1)
			break
	var now := left(f)
	if now == 0:
		f.ranged_mode = false
		Events.feature_used.emit(f, f, "OUT OF %s" % word(f), GREY)
	elif now == FEW:
		Events.feature_used.emit(f, f, "FEW %s" % word(f), GREY)
	show(f)


## Ready Bow with nothing to shoot.
static func refused(f: Fighter) -> void:
	Events.feature_used.emit(f, f, "NO %s" % word(f), GREY)


## The place secured: half of what was loosed here is found again, into the cases it came from.
static func recover(f: Fighter) -> int:
	var loosed := int(f.get_meta("loosed", 0))
	f.set_meta("loosed", 0)
	if f.pack == null or loosed <= 0:
		return 0
	var found := int(loosed * BACK)
	var back := found
	for item: Dictionary in f.pack.worn.values() + f.pack.items():
		if back <= 0:
			break
		if is_case(item):
			var room := int(info(item).holds) - shots_in(item)
			var put := mini(room, back)
			item["shots"] = shots_in(item) + put
			back -= put
	show(f)
	return found - back


## A Slash or Pierce weapon that isn't shot from: something to whittle shafts with.
static func has_blade(pack: Backpack) -> bool:
	if pack == null:
		return false
	for item: Dictionary in pack.worn.values() + pack.items():
		if item.get("kind", "") != "gear":
			continue
		var e := Catalog.entry(String(item.name))
		if Catalog.is_weapon(e) and not Catalog.has_quality(e, "Ranged") and not Catalog.has_quality(e, "Ammunition"):
			var dmg := String(e.get("damage", ""))
			if "Slash" in dmg or "Pierce" in dmg:
				return true
	return false


## Camp: a hero with a blade makes FLETCH shots for their emptiest case (a bullet pouch is filled:
## stones are everywhere). The morning's line, or "".
static func fletch(member: Dictionary) -> String:
	var pack: Backpack = member.get("case")
	if pack == null or not member.get("alive", true):
		return ""
	var emptiest: Dictionary = {}
	for item: Dictionary in pack.worn.values() + pack.items():
		if is_case(item) and shots_in(item) < int(info(item).holds):
			if emptiest.is_empty() or shots_in(item) - int(info(item).holds) < shots_in(emptiest) - int(info(emptiest).holds):
				emptiest = item
	if emptiest.is_empty():
		return ""
	var holds := int(info(emptiest).holds)
	var who := String(member.get("data", {}).get("name", "Someone"))
	if info(emptiest)["for"] == "Sling":
		emptiest["shots"] = holds
		return "%s gathers stones and fills a bullet pouch." % who
	if not has_blade(pack):
		return ""
	var made := mini(FLETCH, holds - shots_in(emptiest))
	emptiest["shots"] = shots_in(emptiest) + made
	return "%s whittles %d %s by the fire (%d in the %s)." % [who, made, info(emptiest).shots, shots_in(emptiest), String(emptiest.name).to_lower()]


## Every living hero's fletching, for the morning.
static func fletch_party(party: Array) -> Array[String]:
	var out: Array[String] = []
	for member: Dictionary in party:
		var line := fletch(member)
		if line:
			out.append(line)
	return out


## What it would cost to top up every case the party carries: [coin, shots].
static func refill_cost(party: Array) -> Array[int]:
	var coin := 0.0
	var shots := 0
	for member: Dictionary in party:
		var pack: Backpack = member.get("case")
		if pack == null or not member.get("alive", true):
			continue
		for item: Dictionary in pack.worn.values() + pack.items():
			if is_case(item):
				var missing := int(info(item).holds) - shots_in(item)
				shots += missing
				coin += missing * float(info(item).price) / float(info(item).holds)
	return [ceili(coin), shots]


static func refill(party: Array) -> void:
	for member: Dictionary in party:
		var pack: Backpack = member.get("case")
		if pack == null or not member.get("alive", true):
			continue
		for item: Dictionary in pack.worn.values() + pack.items():
			if is_case(item):
				item["shots"] = int(info(item).holds)


## The quiver on the back: an arrow for every fifth of what's left (any left shows one).
static func show(f: Fighter) -> void:
	if f.rig == null or not f.rig.has_method("show_arrows") or group_of(f) != "Bow" or not counts(f):
		return
	var holds := 0
	var total := 0
	for c in cases(f.pack, "Bow"):
		holds += int(info(c).holds)
		total += shots_in(c)
	f.rig.show_arrows(0 if total == 0 else clampi(ceili(5.0 * total / maxf(float(holds), 1.0)), 1, 5))
