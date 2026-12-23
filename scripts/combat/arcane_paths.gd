class_name ArcanePaths
## The Wizard's subclasses past the Evoker (Spells.SCHOOLS), in a duel: the Abjurer and the
## Bladesinger. Numbers come from HeroKits.wizard_features; the hooks are in Fighter, Spells,
## Catalog and main.

const SUBCLASS_AT := 3
const PROJECT_REACH := 9.0          ## Projected Ward
const PROJECT_EVERY := 4.0
const SONG_FOR := 30.0              ## Bladesong: "1 minute"
const SONG_SPEED := 1.15
const SONG_CAST := 2.0              ## Extra Attack: a cantrip this soon after a blow lands is instant
const WARD := Color("cfe3ff")
const SONG := Color("9fe0d0")


static func subclasses() -> Array[String]:
	var out: Array[String] = []
	out.assign(Spells.SCHOOLS.keys())
	return out


## A node secured: Bladesong's uses come back.
static func secured(f: Fighter) -> void:
	f.spent.erase("bladesong")


# --- Abjurer ---

static func ward_left(f: Fighter) -> float:
	return float(f.spent.get("arcane_ward", 0.0))


## A spell of level 1 or higher cast: the first weaves the Arcane Ward, once a camp; later ones
## mend it while it holds.
static func on_cast(f: Fighter, id: String) -> void:
	var cap := f.feature("arcane_ward")
	if cap <= 0.0 or Spells.cost(id) < 1:
		return
	if not f.spent.has("ward_woven"):
		f.spent["ward_woven"] = 1
		f.spent["arcane_ward"] = cap
		Events.feature_used.emit(f, f, "ARCANE WARD", WARD)
	elif ward_left(f) > 0.0:
		f.spent["arcane_ward"] = minf(ward_left(f) + Spells.cost(id) * 2.0 * HeroKits.HP_SCALE, cap)


## Damage on its way to a hero: their own ward takes it first, or a Projected Ward near them.
## What gets through.
static func ward(f: Fighter, amount: float) -> float:
	if amount <= 0.0:
		return amount
	var abjurer: Fighter = null
	if ward_left(f) > 0.0:
		abjurer = f
	else:
		for other: Fighter in f.get_tree().get_nodes_in_group("fighters"):
			if other != f and other.faction == f.faction and other.feature("projected_ward") > 0.0 and other.is_up() \
					and ward_left(other) > 0.0 and other.flat_distance(f) <= PROJECT_REACH \
					and WarPaths.ready(other, "projected_ward", PROJECT_EVERY):
				abjurer = other
				Events.feature_used.emit(other, f, "PROJECTED WARD", WARD)
				break
	if abjurer == null:
		return amount
	var held := minf(ward_left(abjurer), amount)
	abjurer.spent["arcane_ward"] = ward_left(abjurer) - held
	if ward_left(abjurer) <= 0.0:
		Events.feature_used.emit(abjurer, abjurer, "THE WARD BREAKS", WARD)
	return amount - held


# --- Bladesinger ---

## Bladesong wants light armour or none, no shield, and no Heavy weapon.
static func can_sing(f: Fighter) -> bool:
	return not String(f.gear_tags.get("armour", "None")) in ["Medium", "Heavy"] and not f.gear_tags.get("shield", false) \
		and not f.gear_tags.get("heavy_weapon", false)


static func songs_left(f: Fighter) -> int:
	return maxi(int(f.feature("bladesong")) - int(f.spent.get("bladesong", 0)), 0)


static func bladesong(f: Fighter) -> String:
	if songs_left(f) <= 0:
		return "Bladesong is spent until a node is secured"
	if not can_sing(f):
		return "Bladesong wants light armour, no shield and no heavy weapon"
	f.spent["bladesong"] = int(f.spent.get("bladesong", 0)) + 1
	f.add_effect("bladesong", SONG_FOR)
	Events.feature_used.emit(f, f, "BLADESONG", SONG)
	return ""


static func defense(f: Fighter) -> float:
	return f.feature("song_defense") if f.has_effect("bladesong") else 0.0


static func speed(f: Fighter) -> float:
	return SONG_SPEED if f.has_effect("bladesong") else 1.0


## Each frame: the song ends in the wrong gear.
static func tick(f: Fighter) -> void:
	if f.has_effect("bladesong") and not can_sing(f):
		f.effects.erase("bladesong")
		Events.feature_used.emit(f, f, "THE SONG ENDS", SONG)


## Extra Attack: a melee blow that lands mid-song readies an instant cantrip.
static func landed(f: Fighter, swing: Attack) -> void:
	if f.feature("song_strike") > 0.0 and f.has_effect("bladesong") and not swing.ranged:
		f.add_effect("song_cast", SONG_CAST)


## Is this the instant cantrip? Spends it.
static func quick_cantrip(f: Fighter, id: String) -> bool:
	if not f.has_effect("song_cast") or not Spells.known(id) or Spells.cost(id) != 0:
		return false
	f.effects.erase("song_cast")
	f.add_effect("song_casting", 0.3)
	return true
