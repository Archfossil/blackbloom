class_name Disease
## Diseases: caught from a bite, carried for the run, and shaken off at a rest or cured. A hero's
## disease lives on their party member as `disease` (an id, or none) and on their fighter as
## `Fighter.disease` while a level runs (`carry_in`, `carry_out`). Only Rat Fever is in so far.

const DATA := {
	"rat_fever": {"name": "Rat Fever", "dc": 12, "text": "Rests don't take Exhaustion off until it's gone"},
	# A curse, not a fever: no rest shakes it, no Tend or Lay on Hands cures it. The healer can, dearly; so can a unicorn.
	"lycanthropy": {"name": "Lycanthropy", "dc": 14, "curse": true, "text": "One night in four at camp, the change comes"},
}
const CURSE_PRICE := 100           ## the town healer, for a curse
const CHANGE_DIE := 4              ## a cursed hero changes on a 1 of this, each night at camp
const SKILL := "CON (Endurance)"
## Advantage on the save, and on shaking it off.
const HARDY: Array[String] = ["Grave-Wary", "Carrion Stomach", "Deathless Nature", "Plague-Proof"]
const DIVINE_HEALTH_AT := 3        ## a Paladin's level for Divine Health
const HEALER_PRICE := 25           ## the town healer's cure, the Temple's donation
const SICK := Color("a8b86a")


static func name_of(id: String) -> String:
	return String(DATA.get(id, {}).get("name", ""))


## Divine Health: a Paladin from level 3.
static func immune(data: Dictionary) -> bool:
	var sheet: Dictionary = data.get("sheet", {})
	return String(sheet.get("job", "")) == "Paladin" and int(sheet.get("level", 1)) >= DIVINE_HEALTH_AT


static func hardy(data: Dictionary) -> bool:
	return HARDY.any(func(t: String) -> bool: return Heritage.trait_in(data, t))


## A quiet CON (Endurance) roll, for a fight: d20 (the better of two when hardy) and the skill's dice.
static func roll(data: Dictionary, rng: RandomNumberGenerator) -> int:
	var nat := rng.randi_range(1, 20)
	if hardy(data):
		nat = maxi(nat, rng.randi_range(1, 20))
	var total := nat
	for sides: int in Journey.bonus_dice(data, SKILL):
		total += signi(sides) * rng.randi_range(1, absi(sides))
	return total


## A blow landed. The first one that hurts from a foe that carries a disease calls for the save,
## once for each hero it bites.
static func bitten(source: Fighter, victim: Fighter, hurt: float) -> void:
	if source == null or hurt <= 0.0 or victim.faction != Fighter.Faction.PARTY or not victim.data.has("sheet"):
		return
	var id := String(source.data.get("disease", ""))
	if id.is_empty() or not victim.disease.is_empty():
		return
	var bit: Array = source.get_meta("bit", [])
	if victim in bit:
		return
	bit.append(victim)
	source.set_meta("bit", bit)
	if immune(victim.data):
		Events.feature_used.emit(victim, victim, "DIVINE HEALTH", ClassFeatures.HOLY)
		return
	if roll(victim.data, victim.rng) >= int(DATA[id].dc):
		Events.feature_used.emit(victim, victim, "SHRUGS IT OFF", SICK)
		return
	victim.disease = id
	Events.feature_used.emit(victim, victim, name_of(id).to_upper(), SICK)
	Events.say("%s has caught %s: %s." % [victim.display_name, name_of(id), String(DATA[id].text).to_lower()], SICK)
	Luck.failed(victim, "a failed save")


## Cured: by Lay on Hands, the healer, Tend. Not a curse: only the healer or a unicorn (`lift`) ends that.
static func cure(f: Fighter) -> void:
	if not is_curse(f.disease):
		f.disease = ""


static func lift(f: Fighter) -> void:
	f.disease = ""


static func is_curse(id: String) -> bool:
	return bool(DATA.get(id, {}).get("curse", false))


## The healer's price for it.
static func price(id: String) -> int:
	return CURSE_PRICE if is_curse(id) else HEALER_PRICE


## A long rest: a CON (Endurance) check against the disease's DC, on the tray when the road has one.
## True if it's gone. member: the party member, i: their place in the party.
static func shake_off(member: Dictionary, i: int, rng: RandomNumberGenerator) -> bool:
	var id := String(member.get("disease", ""))
	if id.is_empty() or is_curse(id):
		return true  # a curse doesn't keep the Exhaustion on; it isn't shaken off either
	var dc := int(DATA[id].dc)
	var passed := false
	if Run.journey:
		passed = bool(Run.journey.hero_test_now(i, SKILL, dc, hardy(member.data))[0])
	else:
		passed = roll(member.data, rng) >= dc
	var who := String(member.data.get("name", "Someone"))
	if passed:
		member["disease"] = ""
		Events.say("%s sweats out the %s." % [who, name_of(id)], SICK)
	else:
		Events.say("%s still has %s: Exhaustion stays." % [who, name_of(id)], SICK)
	return passed


## The Exhaustion a rest leaves: what lasts anyway, or all of it while the disease does.
static func after_rest(ill: bool, now: float, lasting: float) -> float:
	return maxf(now, lasting) if ill else lasting


static func carry_in(hero: Fighter, member: Dictionary) -> void:
	hero.disease = String(member.get("disease", ""))


static func carry_out(hero: Fighter, member: Dictionary) -> void:
	member["disease"] = hero.disease
