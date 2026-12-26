class_name Alchemy
extends RefCounted
## Alchemy and Affinity Materials. A slain monster can be cut for the materials its wiki Spoils list
## (`harvest`, up to `harvest_best`): hold interact over the body once the fight is over, and PER (Harvesting)
## sets the quality. Materials are pack items, sold at Base Price by anyone. Anyone Trained in INT (Alchemy),
## with an Alchemy Kit in the pack, brews potions from them at a road camp (Brew Potion, an hour), or works
## one into an oil on the weapon in hand (lay it on the weapon in the backpack): the next hit adds the
## material's die and its affinity's effect. Potions are drunk with the Drink button.
## Items: {kind: "material", affinity, quality, name}, {kind: "potion", potion, name}, {kind: "kit", name}.

const SKILL := "INT (Alchemy)"
const HARVEST_SKILL := "PER (Harvesting)"
const KIT := "Alchemy Kit"
const KIT_PRICE := 25
const HARVEST_SECONDS := 3.0
const HARVEST_REACH := 2.2
## A Harvesting total at least this gets this quality; under the last, Junk.
const GRADES := [[25, "Amazing"], [20, "High"], [15, "Good"], [10, "Low"]]
## The wiki's Empower dice by quality: Amazing's 3d6 also Empowers for 1d6. Junk is too weak to oil.
const EMPOWER := {"Low": [4], "Good": [6], "High": [6, 6], "Amazing": [6, 6, 6, 6]}
const DRINK_SECONDS := 1.0       ## the Drink button's cast: no swinging or dodging meanwhile
const POISONED := 0.8              ## a poisoned fighter's blows (the wiki's disadvantage on every d20)
const ANTIDOTE_SECONDS := 60.0
const NIGHT_EYES_SECONDS := 600.0  ## ten minutes: a torch's worth
const WARD_SECONDS := 60.0
const OIL_POISON := 6.0
const OIL_SLOW := 4.0
const OIL_SHOVE := 7.0             ## Air and Void: about 3 m
const OIL_BLINK := 3.0             ## Realm: a step back through nothing
const HOLY_REACH := 3.0
const COMPANION_DRINK := 1.0 / 3.0
const COLOR := Color("8fd18a")

## The wiki's eighteen affinities: the damage type its Empower deals, what a hit with its oil does here,
## and a word for what's cut from the body.
const AFFINITIES := {
	"Air": {"type": "Disruption", "stuff": "storm feather", "does": "shoves the foe about 3 m away"},
	"Arcane": {"type": "Eldritch", "stuff": "aether dust", "does": "leaves the foe open: it takes a quarter more for 2s"},
	"Body": {"type": "Rend", "stuff": "sinew", "does": "heals you by the oil's die"},
	"Cold": {"type": "Cold", "stuff": "frost gland", "does": "slows the foe for 4s"},
	"Earth": {"type": "Crush", "stuff": "stoneheart", "does": "gives you the oil's die as extra health"},
	"Electric": {"type": "Shock", "stuff": "spark gland", "does": "the foe can't parry for 4s"},
	"Fire": {"type": "Heat", "stuff": "ember gland", "does": "sets the foe burning"},
	"Holy": {"type": "Radiant", "stuff": "blessed bone", "does": "friends within 3 m of the foe stand firm for 2s"},
	"Metal": {"type": "Pierce", "stuff": "iron gall", "does": "the oil's damage goes through armour: it counts twice"},
	"Mind": {"type": "Psychic", "stuff": "dream gland", "does": "muddles the foe: slower swings for 4s"},
	"Radiant": {"type": "Radiant", "stuff": "sunmote", "does": "the foe glows: it can't hide or vanish"},
	"Realm": {"type": "Eldritch", "stuff": "rift shard", "does": "you step back 3 m through nothing"},
	"Sonic": {"type": "Disruption", "stuff": "echo bone", "does": "staggers the foe"},
	"Spirit": {"type": "Soul", "stuff": "ghost ash", "does": "deals Soul damage, which nothing shrugs off"},
	"Toxic": {"type": "Toxic", "stuff": "venom sac", "does": "poisons the foe: its blows are weaker for 6s"},
	"Umbra": {"type": "Curse", "stuff": "grave dust", "does": "the foe can't heal for 6s"},
	"Void": {"type": "Eldritch", "stuff": "void salt", "does": "drags the foe about 3 m towards you"},
	"Water": {"type": "Crush", "stuff": "brine pearl", "does": "knocks the foe down, if it isn't huge"},
}

## The recipes are ours (the wiki's potions list no ingredients): one material of this affinity at this
## quality or better, whose Base Price is half the potion's price, as Crafting's materials are.
## heal: [dice, flat], averaged and scaled as everything else is.
const POTIONS := {
	"minor_healing": {"name": "Minor Healing Potion", "level": 1, "affinity": "Body", "quality": "Junk", "price": 10,
		"heal": [[8], 0], "text": "Heals 1d8 (×8)."},
	"antidote": {"name": "Antidote", "level": 1, "affinity": "Toxic", "quality": "Junk", "price": 15,
		"text": "Clears poison, and keeps it off for a minute."},
	"night_eyes": {"name": "Draught of Night Eyes", "level": 2, "affinity": "Umbra", "quality": "Low", "price": 50,
		"text": "See in the dark as Darkvision does, for ten minutes (a torch's worth)."},
	"healing": {"name": "Healing Potion", "level": 3, "affinity": "Body", "quality": "Low", "price": 50,
		"heal": [[8, 8], 2], "text": "Heals 2d8 + 2 (×8)."},
	"spirit_ward": {"name": "Spirit Ward", "level": 3, "affinity": "Spirit", "quality": "Good", "price": 100,
		"text": "Resist Soul and Curse damage for a minute."},
}
## What the outfitter sells. The rest have to be brewed.
const SOLD: Array[String] = ["minor_healing", "antidote"]


# --- Items ---

static func material(affinity: String, quality: String) -> Dictionary:
	return {"kind": "material", "affinity": affinity, "quality": quality,
		"name": "%s %s" % [quality, AFFINITIES[affinity].stuff]}


static func potion(id: String) -> Dictionary:
	return {"kind": "potion", "potion": id, "name": POTIONS[id].name}


static func kit() -> Dictionary:
	return {"kind": "kit", "name": KIT}


static func rank(quality: String) -> int:
	return Treasure.QUALITIES.find(quality)


static func describe(item: Dictionary) -> String:
	match item.kind:
		"material":
			var a: Dictionary = AFFINITIES[item.affinity]
			var oil := "Too weak to oil a weapon" if item.quality == "Junk" else "As an oil: +%s %s, and %s" % [dice_text(item.quality), a.type, a.does]
			return "%s Affinity Material, %s. Worth %d at Base Price to anyone. %s" % [item.affinity, item.quality,
				Treasure.base_price(item.quality), oil]
		"potion":
			return "%s Drink it with the Drink button, or pour it into a fallen friend" % POTIONS[item.potion].text \
				if POTIONS[item.potion].has("heal") else "%s Drink it with the Drink button" % POTIONS[item.potion].text
		"kit":
			return "Alchemist's tools: brew potions at a road camp, and oil a weapon (Trained in Alchemy)"
	return ""


static func dice_text(quality: String) -> String:
	var dice: Array = EMPOWER[quality]
	return "%dd6 + 1d6" % 3 if quality == "Amazing" else "%dd%d" % [dice.size(), dice[0]]


## The Empower dice's average, scaled.
static func empower(quality: String) -> float:
	var total := 0.0
	for sides: int in EMPOWER.get(quality, []):
		total += (sides + 1) / 2.0
	return total * HeroKits.HP_SCALE


static func heal_amount(id: String) -> float:
	var heal: Array = POTIONS[id].get("heal", [[], 0])
	var total := float(heal[1])
	for sides: int in heal[0]:
		total += (sides + 1) / 2.0
	return total * HeroKits.HP_SCALE


# --- Who can ---

static func trained(data: Dictionary) -> bool:
	return data.has("sheet") and CharacterSheet.from_dict(data.sheet).skill_tier(SKILL) >= 1


static func has_kit(pack: Backpack) -> bool:
	return pack != null and pack.items().any(func(i: Dictionary) -> bool: return i.kind == "kit" and i.name == KIT)


## Moon Pestle: two doses from one material.
static func doses(data: Dictionary) -> int:
	var pestle := Heritage.trait_in(data, "Moon Pestle") or data.has("sheet") and "Moon Pestle" in CharacterSheet.from_dict(data.sheet).traits()
	return 2 if pestle else 1


## [potion id, material] pairs this hero could brew now: any material that meets a recipe of their level or lower.
static func brewable(data: Dictionary, pack: Backpack) -> Array:
	var out: Array = []
	if not trained(data) or not has_kit(pack):
		return out
	var level := int(data.sheet.get("level", 1))
	for id: String in POTIONS:
		var r: Dictionary = POTIONS[id]
		if int(r.level) > level:
			continue
		for item: Dictionary in pack.items():
			if item.kind == "material" and item.affinity == r.affinity and rank(item.quality) >= rank(r.quality):
				out.append([id, item])
				break  # the poorest that will do is found in brew_with
	return out


## The poorest material in the pack that meets the recipe, so the fine ones are kept.
static func brew_with(id: String, pack: Backpack) -> Dictionary:
	var r: Dictionary = POTIONS[id]
	var best := {}
	for item: Dictionary in pack.items():
		if item.kind == "material" and item.affinity == r.affinity and rank(item.quality) >= rank(r.quality) \
				and (best.is_empty() or rank(item.quality) < rank(best.quality)):
			best = item
	return best


# --- Harvesting ---

## A body that can still be cut for something.
static func harvestable(body: Fighter) -> bool:
	return body.state == Fighter.State.DEAD and body.visible and not body.has_meta("harvested") \
		and not Array(body.data.get("harvest", [])).is_empty() and body.faction != Fighter.Faction.PARTY


## The quality a Harvesting total gets, never past the monster's best.
static func grade(total: int, best: String) -> String:
	var got := "Junk"
	for g: Array in GRADES:
		if total >= int(g[0]):
			got = g[1]
			break
	return got if rank(got) <= rank(best) else best


## The hold is done: roll PER (Harvesting) and take a material. Returns the item, or {} if there was no room.
static func harvest(hero: Fighter, body: Fighter) -> Dictionary:
	body.set_meta("harvested", true)
	var kinds: Array = body.data.harvest
	var affinity: String = kinds[hero.rng.randi_range(0, kinds.size() - 1)]
	var total := hero.rng.randi_range(1, 20)
	var sheet_data := {"sheet": hero.data.get("sheet", {})}
	for sides: int in Journey.bonus_dice(sheet_data, HARVEST_SKILL):
		total += signi(sides) * hero.rng.randi_range(1, absi(sides))
	var item := material(affinity, grade(total, String(body.data.get("harvest_best", "Junk"))))
	if hero.pack == null or not hero.pack.stow(item):
		Events.say("%s cuts %s from the %s (%d), but there's no room in the pack" % [hero.display_name, item.name, body.display_name, total], COLOR)
		return {}
	Events.say("%s cuts %s from the %s (%s, %d)" % [hero.display_name, item.name, body.display_name, HARVEST_SKILL, total], COLOR)
	Events.feature_used.emit(hero, body, item.affinity.to_upper(), COLOR)
	return item


# --- Drinking ---

## The potion this fighter would drink now: an Antidote when poisoned, else the smallest healing potion
## that doesn't spill much, else the biggest. {} when nothing helps.
static func pick(f: Fighter) -> Dictionary:
	if f.pack == null:
		return {}
	var potions := f.pack.items().filter(func(i: Dictionary) -> bool: return i.kind == "potion")
	if f.has_effect("poison"):
		for item: Dictionary in potions:
			if item.potion == "antidote":
				return item
	var missing := f.max_hp - f.hp
	if missing <= 1.0:
		return {}
	var heals := potions.filter(func(i: Dictionary) -> bool: return POTIONS[i.potion].has("heal"))
	heals.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return heal_amount(a.potion) < heal_amount(b.potion))
	for item: Dictionary in heals:
		if heal_amount(item.potion) >= missing * 0.6:
			return item
	return heals[-1] if not heals.is_empty() else {}


## Something to drink that isn't for healing or poison: out of a fight, the button drinks these too.
static func _other(f: Fighter) -> Dictionary:
	for item: Dictionary in f.pack.items():
		if item.kind == "potion" and item.potion in ["night_eyes", "spirit_ward"] and not f.has_effect(item.potion):
			return item
	return {}


## The Drink button. Returns why not, or "".
static func drink(f: Fighter) -> String:
	if f.pack == null or not f.pack.items().any(func(i: Dictionary) -> bool: return i.kind == "potion"):
		return "No potions"
	var item := pick(f)
	if item.is_empty():
		item = _other(f)
	if item.is_empty():
		return "Nothing to drink for"
	f.pack.remove(item)
	quaff(f, String(item.potion))
	return ""


## What a potion does to whoever has it.
static func quaff(f: Fighter, id: String) -> void:
	var r: Dictionary = POTIONS[id]
	match id:
		"antidote":
			f.effects.erase("poison")
			f.effects["antidote"] = ANTIDOTE_SECONDS
		"night_eyes":
			f.effects["night_eyes"] = NIGHT_EYES_SECONDS
		"spirit_ward":
			f.effects["spirit_ward"] = WARD_SECONDS
	if r.has("heal"):
		f.heal(heal_amount(id))
	Sfx.play("cast_green", f, -8.0)
	Events.feature_used.emit(f, f, String(r.name).to_upper(), COLOR)


## A healing potion for a fallen friend, from this hero's pack: the smallest. {} if none.
static func for_fallen(f: Fighter) -> Dictionary:
	if f.pack == null:
		return {}
	var best := {}
	for item: Dictionary in f.pack.items():
		if item.kind == "potion" and POTIONS[item.potion].has("heal") \
				and (best.is_empty() or heal_amount(item.potion) < heal_amount(best.potion)):
			best = item
	return best


static func pour(f: Fighter, friend: Fighter) -> void:
	var item := for_fallen(f)
	if item.is_empty() or friend.state != Fighter.State.DOWNED:
		return
	f.pack.remove(item)
	friend.heal(heal_amount(String(item.potion)))
	Events.feature_used.emit(f, friend, String(item.name).to_upper(), COLOR)


## A companion drinks below a third of its health, or when poisoned and it has the cure.
static func wants_drink(f: Fighter) -> bool:
	var item := pick(f)
	if item.is_empty():
		return false
	return item.potion == "antidote" or f.hp < f.max_hp * COMPANION_DRINK


## Neutralize Toxins: an alchemist with a kit makes the first spore trap of a node harmless to them.
static func neutralizes(f: Fighter) -> bool:
	if f.faction != Fighter.Faction.PARTY or f.has_meta("neutralized") or not trained(f.data) or not has_kit(f.pack):
		return false
	f.set_meta("neutralized", true)
	Events.feature_used.emit(f, f, "NEUTRALIZED", COLOR)
	Events.say("%s breaks a vial over the spores, and they settle harmless round them" % f.display_name, COLOR)
	return true


## What the effects mean elsewhere.
static func blocks(f: Fighter, effect: String) -> bool:
	return effect == "poison" and f.has_effect("antidote")


static func warded(f: Fighter, type: String) -> bool:
	return f.has_effect("spirit_ward") and type in ["Soul", "Curse"]


# --- Weapon Oils ---

## Lay a material on the weapon in hand. Returns why not, or "".
static func can_oil(f: Fighter, item: Dictionary) -> String:
	if item.kind != "material":
		return ""
	if not trained(f.data):
		return "Oiling a weapon needs Trained Alchemy"
	if not has_kit(f.pack):
		return "Oiling a weapon needs an Alchemy Kit in the pack"
	if item.quality == "Junk":
		return "Junk is too weak to oil a weapon"
	if Tension.fighting:
		return "Not in the middle of a fight"
	return ""


static func oil(f: Fighter, item: Dictionary) -> void:
	f.oil = {"affinity": item.affinity, "quality": item.quality}
	Events.say("%s works the %s into an oil on their weapon. The next hit carries it." % [f.display_name, item.name], COLOR)


## The next hit: the oil's damage and its affinity's effect, then it's gone. After the blow itself.
static func oiled(source: Fighter, foe: Fighter, swing: Attack) -> void:
	if source.oil.is_empty() or swing.seeking or not foe.is_hostile_to(source):
		return
	var affinity := String(source.oil.affinity)
	var die := empower(String(source.oil.quality))
	source.oil = {}
	foe.take_damage(die * (2.0 if affinity == "Metal" else 1.0), source, AFFINITIES[affinity].type)
	Events.feature_used.emit(source, foe, affinity.to_upper() + " OIL", COLOR)
	affect(source, foe, affinity, die)


## An affinity's effect on a foe that was hit (the wiki's Infuse rider, adapted): Weapon Oils and Reagents
## both come here. longer: how long its conditions last, as a share (a High reagent's).
static func affect(source: Fighter, foe: Fighter, affinity: String, die: float, longer := 1.0) -> void:
	var away := source.global_position.direction_to(foe.global_position)
	away.y = 0.0
	match affinity:
		"Air":
			foe.velocity += away.normalized() * OIL_SHOVE
		"Arcane":
			foe.add_effect("exposed", 2.0 * longer)
		"Body":
			source.heal(die)
		"Cold":
			foe.add_effect("slowed", OIL_SLOW * longer)
		"Earth":
			source.temp_hp = maxf(source.temp_hp, die)
		"Electric":
			foe.add_effect("unparrying", 4.0 * longer)
		"Fire":
			foe.add_effect("burn", 3.0 * longer)
		"Holy":
			for friend in AbilityRunner.friends_within(source, 30.0):
				if friend.flat_distance(foe) <= HOLY_REACH:
					friend.add_effect("stalwart", 2.0 * longer)
		"Mind":
			foe.add_effect("muddled", 4.0 * longer)
		"Radiant":
			foe.lurking = false
			foe.effects.erase("vanish")
			foe.effects.erase("camouflage")
		"Realm":
			source.velocity -= away.normalized() * OIL_SHOVE * OIL_BLINK / 3.0
		"Sonic":
			foe.stagger(0.6 * longer)
		"Toxic":
			foe.add_effect("poison", OIL_POISON * longer)
		"Umbra":
			foe.add_effect("festering", 6.0 * longer)
		"Void":
			foe.velocity -= away.normalized() * OIL_SHOVE
		"Water":
			if not foe.data.has("nemesis") and not foe.data.get("boss", false):
				Heritage.knock_down(source, foe, "SWEPT DOWN")


# --- Reagents ---

## A caster readies one material on the belt (the backpack's waist slot): their next levelled spell,
## Channel Divinity, Sacred Weapon or Demolitionist charge burns it. A damaging one Empowers the first foe
## its damage reaches (the reagent stays lit up to LIT seconds for it); one that deals none Infuses, if the
## affinity has something for friends (Body, Earth, Holy, Realm), else the reagent is kept. High makes the
## effect last half again; Amazing Empowers and Infuses both. Once every EVERY seconds.
const REAGENT_EVERY := 6.0
const REAGENT_LIT := 10.0
const FRIENDLY: Array[String] = ["Body", "Earth", "Holy", "Realm"]
const BODY_REACH := 9.0
const FEATURES: Array[String] = ["channel_divinity", "sacred_weapon", "throw_charge"]
## Words in a spell's text that say it deals damage.
const DAMAGE_WORDS: Array[String] = ["Radiant", "Heat", "Cold", "Shock", "Crush", "Pierce", "Slash", "Rend", "Toxic",
	"Psychic", "Eldritch", "Curse", "Soul", "Disruption", "damage", "burn"]


static func can_ready(f: Fighter, item: Dictionary) -> String:
	if item.kind != "material":
		return ""
	if item.quality == "Junk":
		return "Junk is too weak to burn as a reagent"
	if Tension.fighting:
		return "Not in the middle of a fight"
	return ""


static func ready_reagent(f: Fighter, item: Dictionary) -> Dictionary:
	var had := {}
	if not f.reagent.is_empty():
		had = material(String(f.reagent.affinity), String(f.reagent.quality))
	f.reagent = {"affinity": item.affinity, "quality": item.quality}
	Events.say("%s ties the %s at their belt, ready to burn with a spell." % [f.display_name, item.name], COLOR)
	return had


## Does this spell or feature count, and does it deal damage?
static func counts(id: String) -> bool:
	if id in FEATURES:
		return true
	return Spells.DIVINE.has(id) and int(Spells.DIVINE[id].get("level", 0)) > 0


static func damaging(f: Fighter, id: String) -> bool:
	if id == "throw_charge":
		return true
	if id == "sacred_weapon":
		return false
	var text := ""
	if id == "channel_divinity":
		text = String(Spells.DIVINE.get(AbilityRunner.channel_pick(f), {}).get("text", ""))
	else:
		text = String(Spells.DIVINE.get(id, {}).get("text", ""))
	if text.contains("Heal") or text.begins_with("heal"):
		return false
	return DAMAGE_WORDS.any(func(w: String) -> bool: return text.contains(w))


## The spell or feature went off. Light the reagent, or Infuse at once.
static func cast(f: Fighter, id: String) -> void:
	if f.reagent.is_empty() or not counts(id) or f.has_effect("reagent_wait"):
		return
	if damaging(f, id):
		f.effects["reagent_lit"] = REAGENT_LIT
		return
	var affinity := String(f.reagent.affinity)
	if not affinity in FRIENDLY:
		return  # nothing in it for friends: kept for a spell that hurts
	var quality := String(f.reagent.quality)
	_burn(f)
	infuse(f, affinity, empower(quality), 1.5 if rank(quality) >= rank("High") else 1.0)


static func _burn(f: Fighter) -> void:
	f.reagent = {}
	f.effects.erase("reagent_lit")
	f.effects["reagent_wait"] = REAGENT_EVERY


## A spell that heals or helps, with a friendly reagent.
static func infuse(f: Fighter, affinity: String, die: float, longer := 1.0) -> void:
	match affinity:
		"Body":
			var hurt: Fighter = null
			for friend in AbilityRunner.friends_within(f, BODY_REACH):
				if hurt == null or friend.max_hp - friend.hp > hurt.max_hp - hurt.hp:
					hurt = friend
			if hurt:
				hurt.heal(die)
		"Earth":
			f.temp_hp = maxf(f.temp_hp, die)
		"Holy":
			for friend in AbilityRunner.friends_within(f, HOLY_REACH):
				friend.add_effect("stalwart", 2.0 * longer)
		"Realm":
			f.velocity += f.forward() * OIL_SHOVE
	Events.feature_used.emit(f, f, affinity.to_upper() + " REAGENT", COLOR)


## The lit reagent's spell damaged a foe: Empower it, and with Amazing, Infuse it too. From take_damage.
static func empowers(source: Fighter, foe: Fighter) -> void:
	if source.reagent.is_empty() or not source.has_effect("reagent_lit") or not foe.is_hostile_to(source):
		return
	var affinity := String(source.reagent.affinity)
	var quality := String(source.reagent.quality)
	_burn(source)
	foe.take_damage(empower(quality), source, AFFINITIES[affinity].type)
	Events.feature_used.emit(source, foe, affinity.to_upper() + " REAGENT", COLOR)
	if quality == "Amazing":
		affect(source, foe, affinity, empower(quality), 1.5)


## A line for the HUD: what's on the weapon and at the belt.
static func readied(f: Fighter) -> String:
	var parts: Array[String] = []
	if not f.oil.is_empty():
		parts.append("Oil: %s %s" % [f.oil.quality, AFFINITIES[f.oil.affinity].stuff])
	if not f.reagent.is_empty():
		parts.append("Reagent: %s %s%s" % [f.reagent.quality, AFFINITIES[f.reagent.affinity].stuff, " (lit)" if f.has_effect("reagent_lit") else ""])
	return "   ".join(parts)


# --- From place to place ---

## What lasts beyond a node: the oil, and a potion's minutes. Beside `spent`.
const CARRIED: Array[String] = ["antidote", "night_eyes", "spirit_ward"]


static func carry_in(hero: Fighter, member: Dictionary) -> void:
	hero.oil = (member.get("oil", {}) as Dictionary).duplicate()
	hero.reagent = (member.get("reagent", {}) as Dictionary).duplicate()
	var left: Dictionary = member.get("draughts", {})
	for id: String in left:
		hero.effects[id] = maxf(float(hero.effects.get(id, 0.0)), float(left[id]))


static func carry_out(hero: Fighter, member: Dictionary) -> void:
	var alive := hero.state != Fighter.State.DEAD
	member["oil"] = hero.oil.duplicate() if alive else {}
	member["reagent"] = hero.reagent.duplicate() if alive else {}
	var left := {}
	for id in CARRIED:
		if alive and hero.has_effect(id):
			left[id] = float(hero.effects[id])
	member["draughts"] = left
