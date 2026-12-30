class_name Alchemy
extends RefCounted
## Alchemy and Affinity Materials. A slain monster can be cut for the materials its wiki Spoils list
## (`harvest`, up to `harvest_best`): hold interact over the body once the fight is over, and PER (Harvesting)
## sets the quality. Materials are pack items, sold at Base Price by anyone. Anyone Trained in INT (Alchemy),
## with an Alchemy Kit in the pack, brews potions from them at a road camp (Brew Potion, an hour), or works
## one into an oil on the weapon in hand (lay it on the weapon in the backpack): the next hit adds the
## material's die and its affinity's effect. Potions are drunk with the Drink button.
## Items: {kind: "material", affinity, quality, name}, {kind: "potion", potion, name (resists: a Draught of
## Resistance's type)}, {kind: "kit", name} (the Alchemy Kit or Herbalist's Tools), {kind: "batch", name}.
##
## Cultivate Ingredients: a hero with Herbalist's Tools tends a bed of herbs at camp, and the Herb Garden grows
## them at home. A Batch stands in for any material a recipe wants up to Good, but it's no good as an oil.

const SKILL := "INT (Alchemy)"
const HARVEST_SKILL := "PER (Harvesting)"
const KIT := "Alchemy Kit"
const KIT_PRICE := 25
const HERB_TOOLS := "Herbalist's Tools"
const HERB_TOOLS_PRICE := 25
const BATCH := "Batch of herbs"
const BATCH_UP_TO := "Good"         ## the best a Batch stands in for
const BATCH_WORTH := "Low"          ## the grade its card shows: nobody buys a Batch
## Blade poison: three hits, each poisoning the foe and eating at it; an Assassin's lasts twice as long.
const BLADE_HITS := 3
const BLADE_POISON := 8.0
const BLADE_VENOM := 4.0           ## seconds of Toxic damage, as a burn's
const ASSASSIN_LONGER := 2.0
const HASTE_SECONDS := 60.0
const RESIST_SECONDS := 600.0      ## ten minutes, as Night Eyes
## A Draught of Resistance: the material's affinity sets what it keeps off.
const RESIST_BY := {"Fire": "Heat", "Cold": "Cold", "Electric": "Shock", "Toxic": "Toxic", "Spirit": "Soul", "Umbra": "Curse"}
const HARVEST_SECONDS := 3.0
const HARVEST_REACH := 2.2
## A Harvesting total at least this gets this quality; under the last, Junk.
const GRADES := [[25, "Amazing"], [20, "High"], [15, "Good"], [10, "Low"]]
## The wiki's Empower dice by quality: Amazing's 3d6 also Empowers for 1d6. Junk is too weak to oil.
const EMPOWER := {"Low": [4], "Good": [6], "High": [6, 6], "Amazing": [6, 6, 6, 6]}
const DRINK_SECONDS := 2.0       ## the Drink button's cast: no swinging or dodging meanwhile
## Doses: a vial holds DOSES as it's brewed or bought, more from a better hand (by INT (Alchemy) tier).
## Each dose is the effect a whole potion used to be. Vials can be poured together: two effects against
## MIX_DC, a third (diluted) only for an Expert, against DILUTE_DC; each dose then gives every effect at
## an equal share. A failed pour spoils the lot, and a spoiled vial does nothing.
const DOSES := 3
const DOSE_CAP := {0: 3, 1: 3, 2: 4, 3: 5}
const MIX_DC := 10
const DILUTE_DC := 15
const MIX_MOST := 3
const SPOILED_NAME := "Spoiled brew"
## Forms a brew can take at the Alchemist's Lab, past the plain vial: a tin of troches (many weak doses,
## quick to take) or syringes (one full dose each, quicker still, a few to a square). Each wants base from
## the cauldron; a brewed oil does too, and any of them can be made Potent with a little more.
const USE_SECONDS := {"": 2.0, "troche": 1.0, "syringe": 0.3}
const TROCHE_DOSES := 10
const TROCHE_STRENGTH := 0.5
const SYRINGE_STACK := 3
const POTENT := 1.5                ## half again as strong, or as long
const BASE := {"": 0, "oil": 3, "troche": 10, "syringe": 15}
const BASE_POTENT := 5
const BASE_DREGS := 1              ## a spoiled dose, a troche or a syringe's dose, or a Batch, poured into the cauldron
const FORM_NAME := {"": "vial", "troche": "tin of troches", "syringe": "syringes"}
## Alchemical salts, found: a base enhancer, poured into the cauldron for this much base.
const SALTS_BASE := [10, 25]
## Elixirs: what each does, in numbers. Strength (a Potent one's 1.5) scales the numbers that scale.
const GALE_SPEED := 0.2
const GALE_DODGE := 1.3
const THRESHOLD_DODGE := 1.5
const STONESKIN := 2.0             ## off each blow, before HP_SCALE
const ANVIL := 2.0                 ## Defense
const PHOENIX := 0.25              ## of max HP back
const PHOENIX_REACH := 3.0
const ROAR_REACH := 6.0
const ROAR_STAGGER := 0.8
const ROAR_FRIGHT := 2.0
const TIDE := 0.005                ## of max HP a second
const SHADOW := 0.4                ## how visible in dim light (Shadow-Woven's is 0.7)
const HOLLOW_DRAG := 6.0
const FOREVER := 99999.0           ## an effect that lasts the place: cleared when it's made safe
## The enchantments an Elixir gives while it works, read through Enchants.has.
const ELIXIR_GRANTS := {"elixir_cold": ["frostbitten"], "elixir_radiant": ["sunlit"], "elixir_sonic": ["thundering"],
	"elixir_spirit": ["spirit_cutting"], "elixir_toxic": ["venomous"]}
const ELIXIR_RESISTS := {"elixir_cold": ["Cold"], "elixir_holy": ["Soul", "Curse"], "elixir_spirit": ["Soul"], "elixir_toxic": ["Toxic"]}
const SHORT := {"minor_healing": "Minor Healing", "antidote": "Antidote", "night_eyes": "Night Eyes", "healing": "Healing",
	"spirit_ward": "Spirit Ward", "blade_poison": "Blade Poison", "resistance": "%s Resist", "haste": "Quicksilver",
	"greater_healing": "Greater Healing"}
## Brewed oils and tinctures: an enchantment's effect on the weapon in hand, or the armour worn, until the
## place is made safe. The ones that bite as a blow lands, or guard as you're struck.
const OIL_FROM: Array[String] = ["flaming", "frostbitten", "storm_struck", "thundering", "wounding", "venomous", "sunlit", "spirit_cutting"]
const TINCTURE_FROM: Array[String] = ["featherlight", "warded", "shadow_woven", "thorned", "mending"]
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
	# Not drunk: laid on the weapon in hand, as an oil is.
	"blade_poison": {"name": "Blade Poison", "level": 2, "affinity": "Toxic", "quality": "Low", "price": 50, "coat": true,
		"text": "Coat the weapon in hand with it: its next three hits poison the foe (weaker blows) and eat at it with Toxic damage. An Assassin's poison lasts twice as long."},
	# Only a Term of Alchemy makes these: they want a workshop, not a camp's fire.
	"resistance": {"name": "Draught of Resistance", "level": 2, "affinity": "Any", "quality": "Low", "price": 50, "term": true,
		"text": "Resist one type of damage for ten minutes: the material's affinity sets which (Fire for Heat, Cold, Electric for Shock, Toxic, Spirit for Soul, Umbra for Curse)."},
	"haste": {"name": "Quicksilver Draught", "level": 3, "affinity": "Air", "quality": "Good", "price": 100, "term": true,
		"text": "Your swings and spells come quicker for a minute."},
	"greater_healing": {"name": "Greater Healing Potion", "level": 4, "affinity": "Body", "quality": "High", "price": 200, "term": true,
		"heal": [[8, 8, 8, 8], 4], "text": "Heals 4d8 + 4 (×8)."},
	# Brewed oils: rubbed on the weapon in hand, an enchantment's effect until the place is made safe.
	# Each wants the cauldron's base, so only the Alchemist's Lab makes them.
	"oil_flaming": {"name": "Flaming Oil", "level": 3, "affinity": "Fire", "quality": "Good", "price": 100, "coat": true, "term": true, "base": 3,
		"enchant": "flaming", "text": "Rub it on the weapon in hand: until the place is made safe, it's Flaming."},
	"oil_frostbitten": {"name": "Frostbitten Oil", "level": 3, "affinity": "Cold", "quality": "Good", "price": 100, "coat": true, "term": true, "base": 3,
		"enchant": "frostbitten", "text": "Rub it on the weapon in hand: until the place is made safe, it's Frostbitten."},
	"oil_storm_struck": {"name": "Storm-Struck Oil", "level": 3, "affinity": "Electric", "quality": "Good", "price": 100, "coat": true, "term": true, "base": 3,
		"enchant": "storm_struck", "text": "Rub it on the weapon in hand: until the place is made safe, it's Storm-Struck."},
	"oil_thundering": {"name": "Thundering Oil", "level": 3, "affinity": "Sonic", "quality": "Good", "price": 100, "coat": true, "term": true, "base": 3,
		"enchant": "thundering", "text": "Rub it on a hammer, flail, staff or shield in hand: until the place is made safe, it's Thundering."},
	"oil_wounding": {"name": "Wounding Oil", "level": 3, "affinity": "Body", "quality": "Good", "price": 100, "coat": true, "term": true, "base": 3,
		"enchant": "wounding", "text": "Rub it on an edged or pointed weapon in hand: until the place is made safe, it's Wounding."},
	"oil_venomous": {"name": "Venomous Oil", "level": 3, "affinity": "Toxic", "quality": "Good", "price": 100, "coat": true, "term": true, "base": 3,
		"enchant": "venomous", "text": "Rub it on a knife, dagger, fencing blade, dart, spear or bow in hand: until the place is made safe, it's Venomous."},
	"oil_sunlit": {"name": "Sunlit Oil", "level": 3, "affinity": "Radiant", "quality": "Good", "price": 100, "coat": true, "term": true, "base": 3,
		"enchant": "sunlit", "text": "Rub it on the weapon in hand: until the place is made safe, it's Sunlit."},
	"oil_spirit_cutting": {"name": "Spirit-Cutting Oil", "level": 3, "affinity": "Spirit", "quality": "Good", "price": 100, "coat": true, "term": true, "base": 3,
		"enchant": "spirit_cutting", "text": "Rub it on the weapon in hand: until the place is made safe, it's Spirit-Cutting."},
	# Tinctures: brushed on the armour worn, the same for armour. No base: a camp's fire will do.
	"tincture_featherlight": {"name": "Featherlight Tincture", "level": 2, "affinity": "Air", "quality": "Good", "price": 100, "coat": true,
		"enchant": "featherlight", "worn": true, "text": "Brush it on light armour you wear: until the place is made safe, it's Featherlight."},
	"tincture_warded": {"name": "Warded Tincture", "level": 2, "affinity": "Any", "quality": "Good", "price": 100, "coat": true,
		"enchant": "warded", "worn": true, "text": "Brush it on armour you wear: until the place is made safe, it's Warded. Any of the Resistance affinities makes it."},
	"tincture_shadow_woven": {"name": "Shadow-Woven Tincture", "level": 3, "affinity": "Umbra", "quality": "Good", "price": 100, "coat": true,
		"enchant": "shadow_woven", "worn": true, "text": "Brush it on light armour you wear: until the place is made safe, it's Shadow-Woven."},
	"tincture_thorned": {"name": "Thorned Tincture", "level": 3, "affinity": "Metal", "quality": "Good", "price": 100, "coat": true,
		"enchant": "thorned", "worn": true, "text": "Brush it on medium or heavy armour you wear: until the place is made safe, it's Thorned."},
	"tincture_mending": {"name": "Mending Tincture", "level": 3, "affinity": "Body", "quality": "Good", "price": 100, "coat": true,
		"enchant": "mending", "worn": true, "text": "Brush it on armour you wear: until the place is made safe, it's Mending."},
	# Elixirs: one per affinity, a High or better material and the cauldron's base, over a Term at the Lab. One
	# works at a time, until the place is made safe. Never mixed, nor made as troches or syringes.
	"elixir_air": {"name": "Elixir of the Gale", "level": 5, "affinity": "Air", "quality": "High", "price": 200, "term": true, "base": 20, "elixir": true,
		"text": "A fifth quicker on your feet, and your dodges carry farther. Until the place is made safe."},
	"elixir_arcane": {"name": "Elixir of the Wellspring", "level": 5, "affinity": "Arcane", "quality": "High", "price": 200, "term": true, "base": 20, "elixir": true,
		"text": "All your mana dice come back, and your spells hit harder, as a Potent focus does. Until the place is made safe."},
	"elixir_body": {"name": "Elixir of Life", "level": 5, "affinity": "Body", "quality": "High", "price": 200, "term": true, "base": 20, "elixir": true,
		"text": "Heals you fully and stops bleeding. Poured into a fallen friend, they're up on half their HP. Until the place is made safe."},
	"elixir_cold": {"name": "Elixir of Winter's Blood", "level": 5, "affinity": "Cold", "quality": "High", "price": 200, "term": true, "base": 20, "elixir": true,
		"text": "You resist Cold, and your hits slow foes as Frostbitten does. Until the place is made safe."},
	"elixir_earth": {"name": "Elixir of Stoneskin", "level": 5, "affinity": "Earth", "quality": "High", "price": 200, "term": true, "base": 20, "elixir": true,
		"text": "Takes 2 off every Crush, Pierce, Slash and Rend blow. Until the place is made safe."},
	"elixir_electric": {"name": "Elixir of Quicksilver Nerves", "level": 5, "affinity": "Electric", "quality": "High", "price": 200, "term": true, "base": 20, "elixir": true,
		"text": "Your swings and spells come quicker, and you can't be caught unaware. Until the place is made safe."},
	"elixir_fire": {"name": "Elixir of the Phoenix", "level": 5, "affinity": "Fire", "quality": "High", "price": 200, "term": true, "base": 20, "elixir": true,
		"text": "Once, a blow that would drop you leaves you burning instead: a quarter of your HP back, and foes close by catch fire. Until the place is made safe."},
	"elixir_holy": {"name": "Elixir of Sanctity", "level": 5, "affinity": "Holy", "quality": "High", "price": 200, "term": true, "base": 20, "elixir": true,
		"text": "You resist Soul and Curse, nothing frightens you, and undead that strike you in melee are burned by it. Until the place is made safe."},
	"elixir_metal": {"name": "Elixir of the Anvil", "level": 5, "affinity": "Metal", "quality": "High", "price": 200, "term": true, "base": 20, "elixir": true,
		"text": "+2 Defense. Until the place is made safe."},
	"elixir_mind": {"name": "Elixir of Clarity", "level": 5, "affinity": "Mind", "quality": "High", "price": 200, "term": true, "base": 20, "elixir": true,
		"text": "Nothing takes hold of your mind (charm, muddle, fear, domination, sleep), and you hear foes before they're on you. Until the place is made safe."},
	"elixir_radiant": {"name": "Elixir of Daylight", "level": 5, "affinity": "Radiant", "quality": "High", "price": 200, "term": true, "base": 20, "elixir": true,
		"text": "You shed a torch's light hands-free, and your hits deal 1d4 more Radiant, as Sunlit does. Until the place is made safe."},
	"elixir_realm": {"name": "Elixir of the Threshold", "level": 5, "affinity": "Realm", "quality": "High", "price": 200, "term": true, "base": 20, "elixir": true,
		"text": "Your dodges become steps through nothing: half as far again, and nothing touches you on the way. Until the place is made safe."},
	"elixir_sonic": {"name": "Elixir of the Roar", "level": 5, "affinity": "Sonic", "quality": "High", "price": 200, "term": true, "base": 20, "elixir": true,
		"text": "Drinking it, you roar: foes within 6 m stagger and take fright. Your blows then shove, as Thundering does. Until the place is made safe."},
	"elixir_spirit": {"name": "Elixir of the Veil", "level": 5, "affinity": "Spirit", "quality": "High", "price": 200, "term": true, "base": 20, "elixir": true,
		"text": "Your blows bite spirits fully, as Spirit-Cutting does, and you resist Soul. Until the place is made safe."},
	"elixir_toxic": {"name": "Elixir of Mithridate", "level": 5, "affinity": "Toxic", "quality": "High", "price": 200, "term": true, "base": 20, "elixir": true,
		"text": "No poison takes you, you resist Toxic, and your heavy blows poison foes without spending a Power. Until the place is made safe."},
	"elixir_umbra": {"name": "Elixir of Shadow", "level": 5, "affinity": "Umbra", "quality": "High", "price": 200, "term": true, "base": 20, "elixir": true,
		"text": "You see in the dark, and in dim light you're much harder to spot. Until the place is made safe."},
	"elixir_void": {"name": "Elixir of the Hollow", "level": 5, "affinity": "Void", "quality": "High", "price": 200, "term": true, "base": 20, "elixir": true,
		"text": "Nothing shoves, grabs or knocks you down, and your heavy blows drag the foe to you. Until the place is made safe."},
	"elixir_water": {"name": "Elixir of the Tide", "level": 5, "affinity": "Water", "quality": "High", "price": 200, "term": true, "base": 20, "elixir": true,
		"text": "Your wounds close slowly through the place, and nothing knocks you off your feet. Until the place is made safe."},
}
## What the outfitter sells. The rest have to be brewed.
const SOLD: Array[String] = ["minor_healing", "antidote"]


# --- Items ---

static func material(affinity: String, quality: String) -> Dictionary:
	return {"kind": "material", "affinity": affinity, "quality": quality,
		"name": "%s %s" % [quality, AFFINITIES[affinity].stuff]}


static func potion(id: String, resists := "", doses := DOSES, form := "", potent := false) -> Dictionary:
	var out := {"kind": "potion", "potion": id, "doses": doses}
	if id == "resistance":
		out["resists"] = resists if resists else "Heat"
	if form:
		out["form"] = form
	if potent:
		out["potent"] = true
	out["name"] = named(id, String(out.get("resists", "")), form, potent)
	return out


## "Draught of Cold Resistance", "Tin of Healing Troches", "Potent Minor Healing Syringe".
static func named(id: String, resists := "", form := "", potent := false) -> String:
	var name := "Draught of %s Resistance" % (resists if resists else "Heat") if id == "resistance" else String(POTIONS[id].name)
	match form:
		"troche":
			name = "Tin of %s Troches" % short_name(id, resists)
		"syringe":
			name = "%s Syringe" % short_name(id, resists)
	return "Potent " + name if potent else name


static func kit() -> Dictionary:
	return {"kind": "kit", "name": KIT}


static func herb_tools() -> Dictionary:
	return {"kind": "kit", "name": HERB_TOOLS}


static func batch() -> Dictionary:
	return {"kind": "batch", "name": BATCH}


## Is this recipe one a Batch can stand in for? Not a blade poison, and not past Good.
static func takes_batch(id: String) -> bool:
	var r: Dictionary = POTIONS[id]
	return not r.get("coat", false) and r.affinity != "Any" and rank(String(r.quality)) <= rank(BATCH_UP_TO)


## What a recipe wants from this material: its affinity (any of RESIST_BY's for a Draught of Resistance,
## or the one for `resists`).
static func suits(id: String, item: Dictionary, resists := "") -> bool:
	var r: Dictionary = POTIONS[id]
	if item.kind == "batch":
		return takes_batch(id)
	if item.kind != "material" or rank(String(item.quality)) < rank(String(r.quality)):
		return false
	if r.affinity == "Any":
		return RESIST_BY.has(item.affinity) and (resists.is_empty() or RESIST_BY[item.affinity] == resists)
	return item.affinity == r.affinity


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
			var r: Dictionary = POTIONS[item.potion]
			if r.get("coat", false):
				return "%s Lay it on the weapon in hand, in the backpack" % r.text
			if item.potion == "resistance":
				return "Resist %s damage for ten minutes. Drink it with the Drink button" % String(item.get("resists", "Heat"))
			return "%s Drink it with the Drink button, or pour it into a fallen friend" % r.text \
				if r.has("heal") else "%s Drink it with the Drink button" % r.text
		"kit":
			if item.name == HERB_TOOLS:
				return "Herbalist's tools: tend a bed of herbs at camp (Cultivate) for a Batch, and hold the wagon's Herbalist post"
			return "Alchemist's tools: brew potions at a road camp, and oil a weapon (Trained in Alchemy)"
		"batch":
			return "Cultivated herbs: stand in for any material a potion wants, up to Good. No good as an oil, and nobody buys them"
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
	return has_tools(pack, KIT)


static func has_tools(pack: Backpack, name: String) -> bool:
	return pack != null and pack.items().any(func(i: Dictionary) -> bool: return i.kind == "kit" and i.name == name)


## How many doses this hand gets into a vial: by INT (Alchemy) tier, and a vial holds no more when pouring.
static func dose_cap(data: Dictionary) -> int:
	var tier := CharacterSheet.from_dict(data.sheet).skill_tier(SKILL) if data.has("sheet") else 0
	return int(DOSE_CAP[clampi(tier, 0, 3)])


## A camp brew has no roll: worked by hand at the kit (CraftStation), fine work fills one more dose and
## rough work one fewer. Left to the dice, or a companion's, it's as it always was.
const CAMP_FINE := 0.8
const CAMP_ROUGH := 0.3


static func camp_doses(work: Dictionary) -> int:
	if work.is_empty() or work.get("skipped", false):
		return 0
	return 1 if float(work.score) >= CAMP_FINE else -1 if float(work.score) < CAMP_ROUGH else 0


## What one brew fills: the hand's doses, and Moon Pestle's one more.
static func doses(data: Dictionary) -> int:
	return dose_cap(data) + (1 if pestle(data) else 0)


static func pestle(data: Dictionary) -> bool:
	return Heritage.trait_in(data, "Moon Pestle") or data.has("sheet") and "Moon Pestle" in CharacterSheet.from_dict(data.sheet).traits()


## [potion id, material] pairs this hero could brew at a camp now: any material (or a Batch) that meets a
## recipe of their level or lower. A Term's recipes wait for a workshop.
static func brewable(data: Dictionary, pack: Backpack) -> Array:
	var out: Array = []
	if not trained(data) or not has_kit(pack):
		return out
	var level := int(data.sheet.get("level", 1))
	for id: String in POTIONS:
		var r: Dictionary = POTIONS[id]
		if int(r.level) > level or r.get("term", false):
			continue
		var stuff := brew_with(id, pack)
		if not stuff.is_empty():
			out.append([id, stuff])
	return out


## What a recipe is made from: the poorest material in the pack that meets it, so the fine ones are kept,
## and a Batch before anything better than Low.
static func brew_with(id: String, pack: Backpack) -> Dictionary:
	return brew_from(id, pack.items() if pack != null else [])


static func brew_from(id: String, items: Array, resists := "") -> Dictionary:
	var best := {}
	var herbs := {}
	for item: Dictionary in items:
		if item.kind == "batch":
			if herbs.is_empty() and takes_batch(id):
				herbs = item
		elif suits(id, item, resists) and (best.is_empty() or rank(item.quality) < rank(best.quality)):
			best = item
	if not herbs.is_empty() and (best.is_empty() or rank(best.quality) > rank("Low")):
		return herbs
	return best


## The potion a material makes: a Draught of Resistance takes its type from it.
static func made_from(id: String, stuff: Dictionary, doses := DOSES, form := "", potent := false) -> Dictionary:
	if id == "resistance":
		return potion(id, String(RESIST_BY.get(stuff.get("affinity", ""), "Heat")), doses, form, potent)
	return potion(id, "", doses, form, potent)


## Single doses (a Herbalist's, a temple's draught): topped into a vial of the same in someone's pack with
## room, else a vial of their own. Returns how many found a place.
static func add_doses(party: Array, id: String, count: int) -> int:
	var placed := 0
	for member: Dictionary in party:
		if not member.get("alive", true) or member.get("case") == null:
			continue
		for item: Dictionary in (member.case as Backpack).items():
			while placed < count and item.get("kind", "") == "potion" and String(item.potion) == id and not item.has("mix") \
					and not spoiled(item) and form(item).is_empty() and not potent(item) and doses_in(item) < DOSES:
				item["doses"] = doses_in(item) + 1
				placed += 1
	if placed < count:
		var rest := potion(id, "", count - placed)
		for member: Dictionary in party:
			if member.get("alive", true) and member.get("case") != null and (member.case as Backpack).stow(rest):
				return count
	return placed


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


# --- Vials and doses ---

static func doses_in(item: Dictionary) -> int:
	return int(item.get("doses", 1))


static func spoiled(item: Dictionary) -> bool:
	return bool(item.get("spoiled", false))


## A vial you drink (not a blade poison you lay on a weapon).
static func drinkable(item: Dictionary) -> bool:
	return item.get("kind", "") == "potion" and not POTIONS[item.potion].get("coat", false)


## What a vial does, a dose: [[id, resists, strength]]. A mixed one gives each effect an equal share; a
## spoiled one, nothing.
static func effects(item: Dictionary) -> Array:
	if spoiled(item):
		return []
	var strength := (TROCHE_STRENGTH if form(item) == "troche" else 1.0) * (POTENT if potent(item) else 1.0)
	var mix: Array = item.get("mix", [])
	if mix.is_empty():
		return [[String(item.potion), String(item.get("resists", "")), strength]]
	var out: Array = []
	for e: Dictionary in mix:
		out.append([String(e.potion), String(e.get("resists", "")), strength / mix.size()])
	return out


static func form(item: Dictionary) -> String:
	return String(item.get("form", ""))


static func potent(item: Dictionary) -> bool:
	return bool(item.get("potent", false))


## Seconds to take a dose: a vial's two, a troche's one, a syringe's moment.
static func use_seconds(item: Dictionary) -> float:
	return float(USE_SECONDS.get(form(item), DRINK_SECONDS))


## The Drink button's time: whatever it would take now.
static func next_use(f: Fighter) -> float:
	if f.pack == null:
		return DRINK_SECONDS
	var item := pick(f)
	if item.is_empty():
		item = _other(f)
	return DRINK_SECONDS if item.is_empty() else use_seconds(item)


## How many doses it holds at most: a tin's ten (or what it was made with), a stack of syringes, a vial
## as much as this hand can pour into one.
static func room_of(item: Dictionary, data: Dictionary) -> int:
	match form(item):
		"troche":
			return maxi(TROCHE_DOSES, doses_in(item))
		"syringe":
			return SYRINGE_STACK
	return maxi(dose_cap(data), doses_in(item))


## What it gives the cauldron poured in: a vial's doses at their draughts' levels; spoiled brews, syringes
## and Batches only dregs, and troches half that.
static func base_of(item: Dictionary) -> int:
	match String(item.get("kind", "")):
		"batch":
			return BASE_DREGS
		"salts":
			return int(item.get("base", SALTS_BASE[0]))
		"potion":
			if form(item) == "troche":
				return doses_in(item) * BASE_DREGS / 2  # half-strength doses: half the dregs
			if spoiled(item) or form(item):
				return doses_in(item) * BASE_DREGS
			var per := 0.0
			for e: Dictionary in _kinds(item):
				per += float(POTIONS[e.potion].level) / _kinds(item).size()
			return doses_in(item) * maxi(roundi(per), 1)
	return 0


## The base a brew wants from the cauldron: its form's, or an oil's, and BASE_POTENT more to be Potent.
static func base_for(id: String, form_id := "", is_potent := false) -> int:
	var need := maxi(int(BASE.get(form_id, 0)), int(POTIONS[id].get("base", 0)))
	return need + (BASE_POTENT if is_potent else 0)


static func gives(item: Dictionary, id: String) -> bool:
	return effects(item).any(func(e: Array) -> bool: return e[0] == id)


## A dose's healing, its shares counted.
static func heals(item: Dictionary) -> float:
	var total := 0.0
	for e: Array in effects(item):
		total += heal_amount(String(e[0])) * float(e[2])
	return total


## "Fire Resist", "Minor Healing".
static func short_name(id: String, resists := "") -> String:
	var said := String(SHORT.get(id, POTIONS[id].name))
	return said % (resists if resists else "Heat") if said.contains("%s") else said


## One dose gone from a vial in this pack; the empty vial goes too.
static func sip(pack: Backpack, item: Dictionary) -> void:
	item["doses"] = doses_in(item) - 1
	if doses_in(item) <= 0 and pack != null:
		pack.remove(item)


# --- Drinking ---

## The vial this fighter would drink from now: one with an Antidote in it when poisoned, else the smallest
## healing that doesn't spill much, else the biggest. {} when nothing helps.
static func pick(f: Fighter) -> Dictionary:
	if f.pack == null:
		return {}
	var potions := f.pack.items().filter(func(i: Dictionary) -> bool: return drinkable(i) and not spoiled(i))
	if f.has_effect("poison"):
		for item: Dictionary in potions:
			if gives(item, "antidote"):
				return item
	var missing := f.max_hp - f.hp
	if missing <= 1.0:
		return {}
	var mending := potions.filter(func(i: Dictionary) -> bool: return heals(i) > 0.0)
	mending.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return heals(a) < heals(b) or is_equal_approx(heals(a), heals(b)) and use_seconds(a) < use_seconds(b))
	for item: Dictionary in mending:
		if heals(item) >= missing * 0.6:
			return item
	return mending[-1] if not mending.is_empty() else {}


## Something to drink that isn't for healing or poison: out of a fight, the button drinks these too.
static func _other(f: Fighter) -> Dictionary:
	for item: Dictionary in f.pack.items():
		if not drinkable(item) or spoiled(item):
			continue
		for e: Array in effects(item):
			if e[0] in ["night_eyes", "spirit_ward", "haste", "resistance"] and not f.has_effect(effect_of({"potion": e[0], "resists": e[1]})):
				return item
	return {}


## The Drink button: a dose. Returns why not, or "".
static func drink(f: Fighter) -> String:
	if f.pack == null or not f.pack.items().any(func(i: Dictionary) -> bool: return drinkable(i) and not spoiled(i)):
		return "No potions"
	var item := pick(f)
	if item.is_empty():
		item = _other(f)
	if item.is_empty():
		return "Nothing to drink for"
	sip(f.pack, item)
	quaff_item(f, item)
	return ""


## A dose of a vial, every effect in it.
static func quaff_item(f: Fighter, item: Dictionary) -> void:
	for e: Array in effects(item):
		quaff(f, String(e[0]), String(e[1]), float(e[2]), false)
	Sfx.play("cast_green", f, -8.0)
	Events.feature_used.emit(f, f, String(item.name).to_upper(), COLOR)


## The effect a draught puts on whoever drinks it.
static func effect_of(item: Dictionary) -> String:
	match String(item.get("potion", "")):
		"haste":
			return "quickened"
		"resistance":
			return "resist_" + String(item.get("resists", "Heat")).to_lower()
	return String(item.get("potion", ""))


## What a potion does to whoever has it, at a share of its strength (a mixed vial's).
static func quaff(f: Fighter, id: String, resists := "", strength := 1.0, say := true) -> void:
	var r: Dictionary = POTIONS[id]
	match id:
		"haste":
			f.add_effect("quickened", HASTE_SECONDS * strength)
		"resistance":
			f.effects["resist_" + (resists if resists else "Heat").to_lower()] = RESIST_SECONDS * strength
		"antidote":
			f.effects.erase("poison")
			f.effects["antidote"] = ANTIDOTE_SECONDS * strength
		"night_eyes":
			f.effects["night_eyes"] = NIGHT_EYES_SECONDS * strength
		"spirit_ward":
			f.effects["spirit_ward"] = WARD_SECONDS * strength
	if r.has("heal"):
		f.heal(heal_amount(id) * strength)
	if r.get("elixir", false):
		take_elixir(f, id, strength)
	if say:
		Sfx.play("cast_green", f, -8.0)
		Events.feature_used.emit(f, f, String(r.name).to_upper(), COLOR)


## A healing vial for a fallen friend, from this hero's pack: the smallest. {} if none.
static func for_fallen(f: Fighter) -> Dictionary:
	if f.pack == null:
		return {}
	var best := {}
	for item: Dictionary in f.pack.items():
		if drinkable(item) and heals(item) > 0.0 and (best.is_empty() or heals(item) < heals(best)):
			best = item
	if best.is_empty():  # nothing else: the Elixir of Life
		for item: Dictionary in f.pack.items():
			if drinkable(item) and gives(item, "elixir_body"):
				return item
	return best


static func pour(f: Fighter, friend: Fighter) -> void:
	var item := for_fallen(f)
	if item.is_empty() or friend.state != Fighter.State.DOWNED:
		return
	sip(f.pack, item)
	if gives(item, "elixir_body"):  # the Elixir of Life: up on half their HP
		friend.heal(friend.max_hp * 0.5 * float(effects(item)[0][2]))
		Events.feature_used.emit(f, friend, String(item.name).to_upper(), COLOR)
		return
	friend.heal(heals(item))
	for e: Array in effects(item):
		if not POTIONS[e[0]].has("heal"):
			quaff(friend, String(e[0]), String(e[1]), float(e[2]), false)
	Events.feature_used.emit(f, friend, String(item.name).to_upper(), COLOR)


## A companion drinks below a third of its health, or when poisoned and it has the cure.
static func wants_drink(f: Fighter) -> bool:
	var item := pick(f)
	if item.is_empty():
		return false
	return f.has_effect("poison") and gives(item, "antidote") or f.hp < f.max_hp * COMPANION_DRINK


# --- Pouring vials together ---

## Pour `from` into `into` (both vials, `into` left in place). A hand's dose cap is the room. The same
## draught just tops up; another needs a test, and a failure spoils both. Returns what happened, for the
## pack screen; `from` keeps what didn't fit.
static func combine(hero: Fighter, from: Dictionary, into: Dictionary) -> String:
	if Tension.fighting:
		return "Not in the middle of a fight"
	if not drinkable(from) or not drinkable(into):
		return "%s doesn't mix" % String((into if drinkable(from) else from).name)
	if elixir(from) or elixir(into):
		return "An Elixir doesn't mix"
	var same := _kinds(from) == _kinds(into) and potent(from) == potent(into) and not spoiled(from) and not spoiled(into)
	if form(from) or form(into):
		if form(from) != form(into) or not same:
			return "Only %s of the same goes in with it" % ("troches" if form(into) == "troche" else "syringes" if form(into) == "syringe" else "a vial")
	elif potent(from) != potent(into) and _kinds(from) == _kinds(into):
		return "Only a Potent brew tops up a Potent one"
	var room := room_of(into, hero.data) - doses_in(into)
	if room <= 0:
		return "That's full" if form(into) else "That vial is full"
	var poured := mini(room, doses_in(from))
	var kinds := _kinds(into)
	for k: Dictionary in _kinds(from):
		if not kinds.any(func(o: Dictionary) -> bool: return o.potion == k.potion and String(o.get("resists", "")) == String(k.get("resists", ""))):
			kinds.append(k)
	from["doses"] = doses_in(from) - poured
	into["doses"] = doses_in(into) + poured
	if spoiled(from) or spoiled(into):
		_spoil(into)
		return "It's spoiled: %d doses of nothing" % doses_in(into)
	if kinds.size() == _kinds(into).size():
		return "Topped up: %d doses" % doses_in(into)
	into.erase("potent")  # two draughts in one: the strength is shared out, not kept
	var tier := CharacterSheet.from_dict(hero.data.sheet).skill_tier(SKILL) if hero.data.has("sheet") else 0
	if kinds.size() > MIX_MOST or kinds.size() == MIX_MOST and tier < 3:
		_spoil(into)
		return "Three draughts in one vial needs an Expert's hand: it's spoiled"
	var dc := DILUTE_DC if kinds.size() == MIX_MOST else MIX_DC
	var total := hero.rng.randi_range(1, 20)
	for sides: int in Journey.bonus_dice({"sheet": hero.data.get("sheet", {})}, SKILL):
		total += signi(sides) * hero.rng.randi_range(1, absi(sides))
	if total < dc:
		_spoil(into)
		return "%s (%d against %d): it curdles. Spoiled" % [SKILL, total, dc]
	into["mix"] = kinds
	into["potion"] = String(kinds[0].potion)
	into["resists"] = String(kinds[0].get("resists", ""))
	into["name"] = " + ".join(kinds.map(func(k: Dictionary) -> String: return short_name(String(k.potion), String(k.get("resists", "")))))
	return "%s (%d against %d): %s, %d doses" % [SKILL, total, dc, into.name, doses_in(into)]


static func _kinds(item: Dictionary) -> Array:
	var mix: Array = item.get("mix", [])
	if not mix.is_empty():
		return mix.duplicate(true)
	var one := {"potion": String(item.potion)}
	if item.has("resists"):
		one["resists"] = String(item.resists)
	return [one]


static func _spoil(item: Dictionary) -> void:
	item["spoiled"] = true
	item.erase("mix")
	item["name"] = SPOILED_NAME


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
	return effect == "poison" and f.has_effect("antidote") or elixir_blocks(f, effect)


static func warded(f: Fighter, type: String) -> bool:
	return f.has_effect("spirit_ward") and type in ["Soul", "Curse"] or f.has_effect("resist_" + type.to_lower()) or elixir_resists(f, type)


static func salts(rng: RandomNumberGenerator) -> Dictionary:
	var base := rng.randi_range(SALTS_BASE[0], SALTS_BASE[1])
	return {"kind": "salts", "name": "Alchemical salts", "base": base}


# --- Elixirs ---

static func elixir(item: Dictionary) -> bool:
	return item.get("kind", "") == "potion" and bool(POTIONS.get(String(item.get("potion", "")), {}).get("elixir", false))


## The Elixir working on this fighter now ("elixir_fire"), or "".
static func elixir_of(f: Fighter) -> String:
	return String(f.elixir.get("id", ""))


static func _elixir_strength(f: Fighter) -> float:
	return float(f.elixir.get("strength", 1.0))


## Drunk: it replaces whatever Elixir was working, and does what it does at once.
static func take_elixir(f: Fighter, id: String, strength := 1.0) -> void:
	end_elixir(f)
	f.elixir = {"id": id, "strength": strength}
	match id:
		"elixir_arcane":
			f.mana_tapped = 0
		"elixir_body":
			f.effects.erase("bleed")
			f.heal(f.max_hp * strength)
		"elixir_electric":
			f.effects["quickened"] = FOREVER
		"elixir_umbra":
			f.effects["night_eyes"] = FOREVER
		"elixir_sonic":
			Events.feature_used.emit(f, f, "ROAR", COLOR)
			for foe in AbilityRunner.foes_within(f, ROAR_REACH):
				foe.stagger(ROAR_STAGGER * strength)
				foe.add_effect("frightened", ROAR_FRIGHT * strength)
	Events.say("%s drinks the %s" % [f.display_name, POTIONS[id].name], COLOR)


## The place is made safe (Enchants.secured), or another Elixir is drunk: this one's done.
static func end_elixir(f: Fighter) -> void:
	match elixir_of(f):
		"elixir_electric":
			if float(f.effects.get("quickened", 0.0)) > FOREVER / 2.0:
				f.effects.erase("quickened")
				f._was_quick = false  # an Elixir's quickness ends without the stagger a spell's does
		"elixir_umbra":
			if float(f.effects.get("night_eyes", 0.0)) > FOREVER / 2.0:
				f.effects.erase("night_eyes")
	f.elixir = {}


## Read by Enchants.has: the enchantments an Elixir lends.
static func grants(f: Fighter, id: String) -> bool:
	return id in ELIXIR_GRANTS.get(elixir_of(f), [])


static func elixir_resists(f: Fighter, type: String) -> bool:
	return type in ELIXIR_RESISTS.get(elixir_of(f), [])


## Conditions an Elixir keeps off.
static func elixir_blocks(f: Fighter, effect: String) -> bool:
	match elixir_of(f):
		"elixir_toxic":
			return effect == "poison"
		"elixir_holy":
			return effect == "frightened"
		"elixir_mind":
			return effect in Enchants.MIND
		"elixir_void":
			return effect in ["grabbed", "held"]
	return false


static func speed(f: Fighter) -> float:
	return 1.0 + GALE_SPEED * _elixir_strength(f) if elixir_of(f) == "elixir_air" else 1.0


static func dodge(f: Fighter) -> float:
	match elixir_of(f):
		"elixir_air":
			return GALE_DODGE
		"elixir_realm":
			return THRESHOLD_DODGE
	return 1.0


## The Threshold: nothing touches you the whole way through a dodge.
static func untouchable(f: Fighter) -> bool:
	return elixir_of(f) == "elixir_realm"


static func soak(f: Fighter, amount: float, type: String) -> float:
	if elixir_of(f) == "elixir_earth" and type in Materials.PHYSICAL:
		return maxf(amount - STONESKIN * HeroKits.HP_SCALE * _elixir_strength(f), 0.0)
	return amount


static func armour(f: Fighter) -> float:
	return ANVIL * HeroKits.ARMOUR_PER_DEFENSE * _elixir_strength(f) if elixir_of(f) == "elixir_metal" else 0.0


static func potent_spells(f: Fighter) -> float:
	return HeroKits.HP_SCALE * _elixir_strength(f) if elixir_of(f) == "elixir_arcane" else 0.0


static func watchful(f: Fighter) -> bool:
	return elixir_of(f) in ["elixir_electric", "elixir_mind"]


static func shade(f: Fighter) -> float:
	return SHADOW if elixir_of(f) == "elixir_umbra" else 1.0


## The Hollow and the Tide keep you on your feet; only the Hollow stops a shove.
static func sure_footed(f: Fighter) -> bool:
	return elixir_of(f) in ["elixir_void", "elixir_water"]


static func unmoved(f: Fighter) -> bool:
	return elixir_of(f) == "elixir_void"


## The Phoenix: a blow that would drop you, once. Returns true when it caught you.
static func phoenix(f: Fighter) -> bool:
	if elixir_of(f) != "elixir_fire" or f.elixir.get("spent", false):
		return false
	f.elixir["spent"] = true
	f.hp = maxf(f.max_hp * PHOENIX * _elixir_strength(f), 1.0)
	Events.feature_used.emit(f, f, "PHOENIX", Color("ff8a3a"))
	for foe in AbilityRunner.foes_within(f, PHOENIX_REACH):
		foe.add_effect("burn", 3.0 * _elixir_strength(f))
	return true


## Every frame: the Tide's slow mending.
static func tick(f: Fighter, delta: float) -> void:
	if elixir_of(f) == "elixir_water" and f.is_up() and f.hp < f.max_hp:
		f.heal(f.max_hp * TIDE * _elixir_strength(f) * delta)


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


## Where it goes: the Main hand for a blade poison or an oil, the Body for a tincture; "" if it's drunk.
static func coats_at(item: Dictionary) -> String:
	if item.get("kind", "") != "potion" or not POTIONS[item.potion].get("coat", false):
		return ""
	return "body" if POTIONS[item.potion].get("worn", false) else "main"


## Lay a blade poison or an oil on the weapon in hand, or a tincture on the armour worn: anyone can, out of
## a fight. Returns why not, or "".
static func can_coat(item: Dictionary, f: Fighter = null) -> String:
	var at := coats_at(item)
	if at.is_empty():
		return ""
	if Tension.fighting:
		return "Not in the middle of a fight"
	var enchant := String(POTIONS[item.potion].get("enchant", ""))
	if f == null or f.pack == null or enchant.is_empty():
		return ""
	var piece := f.pack.in_slot(at)
	if piece.is_empty():
		return "There's no armour on to brush it on" if at == "body" else "There's no weapon in hand to coat"
	if not Enchants.fits(piece, enchant):
		return "It won't take on the %s" % piece
	return ""


static func coat(f: Fighter, item: Dictionary) -> void:
	var enchant := String(POTIONS[item.potion].get("enchant", ""))
	if enchant:
		var at := coats_at(item)
		f.coats[at] = enchant
		Events.say("%s works %s into their %s. Until the place is made safe, it's %s." % [f.display_name, item.name,
			"armour" if at == "body" else "weapon", Enchants.data(enchant).name], COLOR)
		return
	f.oil = {"affinity": "Toxic", "quality": "Low", "poison": BLADE_HITS}
	Events.say("%s coats their weapon with %s. The next %d hits carry it." % [f.display_name, item.name, BLADE_HITS], COLOR)


## Is this hero an Assassin, whose poisons last twice as long?
static func assassin(f: Fighter) -> bool:
	var sheet: Dictionary = f.data.get("sheet", {})
	return sheet.get("job", "") == "Rogue" and sheet.get("calling", "") == "Assassin"


static func oil(f: Fighter, item: Dictionary) -> void:
	f.oil = {"affinity": item.affinity, "quality": item.quality}
	Events.say("%s works the %s into an oil on their weapon. The next hit carries it." % [f.display_name, item.name], COLOR)


## The next hit: the oil's damage and its affinity's effect, then it's gone. After the blow itself.
static func oiled(source: Fighter, foe: Fighter, swing: Attack) -> void:
	if source.oil.is_empty() or swing.seeking or not foe.is_hostile_to(source):
		return
	if source.oil.has("poison"):
		_envenom(source, foe)
		return
	var affinity := String(source.oil.affinity)
	var die := empower(String(source.oil.quality))
	source.oil = {}
	foe.take_magic(die * (2.0 if affinity == "Metal" else 1.0), source, AFFINITIES[affinity].type)
	Events.feature_used.emit(source, foe, affinity.to_upper() + " OIL", COLOR)
	affect(source, foe, affinity, die)


## A blade poison's hit: Poisoned, and the venom eats at the foe. Spent after its hits.
static func _envenom(source: Fighter, foe: Fighter) -> void:
	var longer := ASSASSIN_LONGER if assassin(source) else 1.0
	foe.add_effect("poison", BLADE_POISON * longer)
	foe.add_effect("venom", BLADE_VENOM * longer)
	var left := int(source.oil.poison) - 1
	if left <= 0:
		source.oil = {}
	else:
		source.oil["poison"] = left
	Events.feature_used.emit(source, foe, "POISONED", COLOR)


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
	foe.take_magic(empower(quality), source, AFFINITIES[affinity].type)
	Events.feature_used.emit(source, foe, affinity.to_upper() + " REAGENT", COLOR)
	if quality == "Amazing":
		affect(source, foe, affinity, empower(quality), 1.5)


## A line for the HUD: what's on the weapon and at the belt.
static func readied(f: Fighter) -> String:
	var parts: Array[String] = []
	if f.oil.has("poison"):
		parts.append("Blade poison: %d hit%s" % [int(f.oil.poison), "" if int(f.oil.poison) == 1 else "s"])
	elif not f.oil.is_empty():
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
	for id: String in hero.effects:
		if alive and (id in CARRIED or id.begins_with("resist_")) and hero.has_effect(id):
			left[id] = float(hero.effects[id])
	member["draughts"] = left
