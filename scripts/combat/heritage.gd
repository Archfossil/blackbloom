class_name Heritage
extends RefCounted
## Heritage traits in play: what a hero's people and family give them in a fight, and the choices
## inside them (the Wasteland Goblin's mutation, the Shifter's forms, the Dragonborn's breath, the
## Tiriande's Talent). A fighter's traits are the names on its heritage (`data.traits`); a trait the
## game has no place for yet is only words on the sheet (WORDS).
##
## Adapted, not copied: advantage on saves against a condition makes it last a quarter less; "once
## per Short Rest" comes back at each place secured and at camp, "once per Long Rest" at camp; a
## reaction happens by itself; a round is six seconds; "move 10 ft straight, then hit" is a hit
## soon after a sprint (Talents.CHARGE_FOR).

const ROUND := 6.0
const SHORTER := 0.75                ## advantage on saves against it: a quarter shorter
const DARK_FILL := 0.5               ## Darkvision: the dread meter in the dark
const SENSE_REACH := 4.5             ## Keensense and Tremorsense, 15 ft
const NOBLE_REACH := 9.0             ## Noble Presence, 30 ft
const POINT := 3.3                   ## an attack's damage for each tabletop point, as a light blow
const PACK_TACTICS := 1.15           ## Pack Tactics and Passionate Strength, for a round
const PACK_BESIDE := 1.5             ## how near the foe an ally must be
const BREATH_REACH := 4.5            ## Draconic Breath, a 15-ft cone
const BREATH_DICE := 7.0             ## 2d6
const BREATH_DICE_5 := 10.5          ## 3d6, at level 5
const LANCE_REACH := 9.0             ## Psychic Lance, 30 ft
const ACID_REACH := 3.0              ## the Radiation Eater's acid, 10 ft
const LONG_LIMBS_REACH := 0.5        ## Long Limbs: Reach
const FT_SPEED := 0.02               ## each foot of speed, as HeroKits.fighter_data has it
const KNOCKBACK := 0.5               ## the Agile form
const PHYSICAL: Array[String] = ["Crush", "Pierce", "Slash"]

## The Wasteland Goblin's Beneficial Mutation: one at a time, a new one each camp.
const MUTATIONS := {
	"alien_mind": {"name": "Alien Mind", "resists": ["Psychic"], "immune": ["commanded_flee"],
		"text": "Nothing can compel you to flee, and you resist Psychic damage. Psychic Lance: a bolt of thought at a foe within 30 ft, 1d6 Psychic (2d6 at level 5)."},
	"retractable_claws": {"name": "Retractable Claws",
		"text": "Claws: a quick strike whatever is in your hands, 1d4 Slash (1d6 at level 5)."},
	"long_limbs": {"name": "Long Limbs",
		"text": "+5 ft speed, and your blows reach further."},
	"trembler": {"name": "Trembler",
		"text": "Tremorsense out to 15 ft: you feel a lurker before you'd see it."},
	"radiation_eater": {"name": "Radiation Eater", "resists": ["Toxic"], "immune": ["poison"],
		"text": "Poison can't touch you, and you resist Toxic damage. Spit acid at a foe within 10 ft, 2d4 Toxic, as many times between camps as your level."},
	"thickened_skin": {"name": "Thickened Skin", "resists": ["Cold", "Heat", "Shock"], "dr": 1,
		"text": "You resist Cold, Heat and Shock damage, and take 1 less from each Crush, Pierce or Slash blow. An extra d6 Hit Die while it lasts."},
}

## What a Wasteland Goblin has before choosing: one that adds no button, so a kit's bar stays as it was.
const FIRST_MUTATION := "long_limbs"

## The Shifter's Natural Adaptation: one form, another at level 5, and a button to change.
const FORMS := {
	"avian": {"name": "Avian", "text": "Wings: you take no damage from a fall."},
	"agile": {"name": "Agile", "text": "Claws, hooves or suction pads: blows push you back half as far."},
	"aquatic": {"name": "Aquatic", "text": "Fins and gills: words only, until the game has deep water."},
	"equine": {"name": "Equine", "text": "Your lower body becomes a small horse: you are Large, with a speed of 30 ft, and your pack is twice the size."},
	"sturdy": {"name": "Sturdy", "text": "Powerful limbs and a thick hide: while you wear no armour, your CON die turns blows as Heavy armour does."},
}

## The Dragonborn's Draconic Line: the breath, and what they resist.
const BREATHS: Array[String] = ["Heat", "Cold", "Shock", "Toxic"]
const BREATH_OF := {"Kappa": "Cold"}  # River Breath

## Traits that do something in play (with the creator's tags), and those that are only words.
const IN_PLAY: Array[String] = [
	"Built", "Crystal Body", "Deep-Adapted", "Thick Coat", "Scales", "Scaled Hide", "Dwarven Resilience",
	"Rebreather", "Fey Ancestry", "Mud-Born", "Noble Presence", "Darkvision", "Night Eyes", "Star-Sight",
	"Heightened Senses", "Keen Nose", "Twitching Nose", "Glassy Wings", "Compound Eyes", "Pack Tactics",
	"Passionate Strength", "Snake Doctor", "Quick Escape", "Regeneration", "Draconic Breath", "Claws",
	"Horn Charge", "Thick Hide", "Relentless", "Dwarven Toughness", "Cragmaw Toughness", "Magic Ancestry",
	"Living Mana", "Prehensile Tail", "Beneficial Mutation", "Natural Adaptation", "Natural Weapons",
	"Animal Instinct", "Ambitious", "Sufficiency", "Ironheart Heritage", "Fleet of Foot", "Size and Speed",
	"Draconic Line", "River Breath",
]
const WORDS: Array[String] = [
	"Climber", "Mimicry", "Green Speech", "Trance", "Word-Bound", "Trunk", "Long Memory", "Swimmer",
	"Amphibious", "Quiet Mind",
]


# --- Who has what ---

## The trait names on a heritage, lineage traits and all.
static func names_of(heritage: String) -> Array[String]:
	var out: Array[String] = []
	for t: Array in Rulebook.heritages().get(heritage, {}).get("traits", []):
		out.append(String(t[0]))
	return out


static func has(f: Fighter, name: String) -> bool:
	return f.faction == Fighter.Faction.PARTY and name in f.data.get("traits", [])


## The mutation this hero has now, or "".
static func mutation(f: Fighter) -> String:
	return String(f.data.get("mutation", "")) if has(f, "Beneficial Mutation") else ""


## The Shifter's form now: the first, or the one they changed to.
static func form(f: Fighter) -> String:
	var forms: Array = f.data.get("forms", [])
	if forms.is_empty() or not has(f, "Natural Adaptation"):
		return ""
	return String(forms[clampi(int(f.spent.get("form", 0)), 0, forms.size() - 1)])


static func breath_type(f: Fighter) -> String:
	return String(f.data.get("breath", "Heat"))


static func _level(f: Fighter) -> int:
	return int(f.data.get("level", 1))


# --- What it turns ---

## Damage types this hero resists, beyond its body's.
static func resists(f: Fighter) -> Array[String]:
	var out: Array[String] = []
	if f.faction != Fighter.Faction.PARTY:
		return out
	if has(f, "Built") or has(f, "Crystal Body"):
		out.append("Toxic")
	if has(f, "Deep-Adapted") or has(f, "Thick Coat"):
		out.append("Cold")
	if has(f, "Scales"):
		out.append("Pierce")
	if has(f, "Scaled Hide"):
		out.append(breath_type(f))
	out.append_array(MUTATIONS.get(mutation(f), {}).get("resists", []))
	return out


## Conditions that never take.
static func immune(f: Fighter, effect: String) -> bool:
	if effect == "sleep" and has(f, "Fey Ancestry"):
		return true  # magic can't put you to sleep
	return effect in MUTATIONS.get(mutation(f), {}).get("immune", [])


## Advantage on saves: how long a condition lasts, as a share.
static func shorter(f: Fighter, effect: String) -> float:
	if f.faction != Fighter.Faction.PARTY:
		return 1.0
	match effect:
		"poison":
			if has(f, "Built") or has(f, "Crystal Body") or has(f, "Dwarven Resilience") or has(f, "Rebreather"):
				return SHORTER
		"commanded_flee":
			if has(f, "Fey Ancestry"):
				return SHORTER  # Charmed
		"frightened":
			if _noble_near(f):
				return SHORTER
	return 1.0


## Noble Presence: an Ursus within 30 ft, or this hero.
static func _noble_near(f: Fighter) -> bool:
	if not f.is_inside_tree():
		return has(f, "Noble Presence")
	for other: Fighter in f.get_tree().get_nodes_in_group("fighters"):
		if other.faction == f.faction and other.is_up() and has(other, "Noble Presence") and other.flat_distance(f) <= NOBLE_REACH:
			return true
	return false


## Mud-Born: what the Bloom's blight takes, as a share.
static func blight(f: Fighter) -> float:
	return SHORTER if has(f, "Mud-Born") else 1.0


## A flat cut from each physical blow, before HeroKits.HP_SCALE.
static func dr(f: Fighter, type: String) -> float:
	if not type in PHYSICAL:
		return 0.0
	return float(MUTATIONS.get(mutation(f), {}).get("dr", 0))


## Armour from the body, as a share of each blow (HeroKits.ARMOUR_PER_DEFENSE a point).
static func armour(f: Fighter) -> float:
	if form(f) == "sturdy" and String(f.gear_tags.get("armour", "None")) == "None":
		return (float(f.data.get("con_value", 0)) + 0.5) * HeroKits.ARMOUR_PER_DEFENSE
	return 0.0


## Agile: how far a blow pushes.
static func knockback(f: Fighter) -> float:
	return KNOCKBACK if form(f) == "agile" else 1.0


# --- Senses ---

## Darkvision: what a second of darkness adds to the dread meter, as a share.
static func dark_fill(f: Fighter) -> float:
	return DARK_FILL if sees_in_dark(f) else 1.0


static func sees_in_dark(f: Fighter) -> bool:
	return has(f, "Darkvision") or has(f, "Night Eyes") or has(f, "Star-Sight")


## Heightened Senses: dim light is as good as bright, for Dread.
static func light_for_dread(f: Fighter, light: float) -> float:
	return minf(light * 2.0, 1.0) if has(f, "Heightened Senses") else light


## The light this hero spots traps and lurkers by: Darkvision sees in the dark as by a lantern,
## Heightened Senses by a lantern as by a torch.
static func trap_light(f: Fighter, light: Run.Light) -> Run.Light:
	if light == Run.Light.DARK and sees_in_dark(f):
		return Run.Light.LANTERN
	if light == Run.Light.LANTERN and has(f, "Heightened Senses"):
		return Run.Light.TORCH
	return light


## Keensense or Tremorsense: how near a lurker must be to be felt, sight or not. 0 for none.
static func senses(f: Fighter) -> float:
	return SENSE_REACH if has(f, "Keen Nose") or mutation(f) == "trembler" else 0.0


## Can't be Surprised: a foe dropping from above doesn't knock them about.
static func unsurprised(f: Fighter) -> bool:
	return has(f, "Twitching Nose")


## What a fall does to them, as a share.
static func fall_share(f: Fighter) -> float:
	return 0.0 if has(f, "Glassy Wings") or form(f) == "avian" else 1.0


# --- Moving ---

## Long Limbs and the Equine form, as a share of the hero's own pace.
static func speed(f: Fighter) -> float:
	var feet := 0.0
	if mutation(f) == "long_limbs":
		feet += 5.0
	if form(f) == "equine":
		feet += 30.0 - float(f.data.get("feet", 15))
	if feet <= 0.0:
		return 1.0
	var base := maxf(float(f.data.get("speed", 1.0)), 0.1)
	return (base + feet * FT_SPEED) / base


## Long Limbs: how much further a melee blow reaches.
static func reach(f: Fighter) -> float:
	return LONG_LIMBS_REACH if mutation(f) == "long_limbs" else 0.0


## Prehensile Tail: the torch in the tail leaves both hands free.
static func tail_holds_torch(f: Fighter) -> bool:
	return has(f, "Prehensile Tail")


# --- Blows ---

## Pack Tactics, Passionate Strength, Horn Charge and the claws' growth, on a blow that landed.
static func extra(source: Fighter, foe: Fighter, swing: Attack, damage: float) -> float:
	if source == null or source.faction != Fighter.Faction.PARTY or swing.ranged:
		return damage
	var out := damage
	if has(source, "Pack Tactics") and _ally_beside(source, foe) and _round(source, "pack_tactics"):
		out *= PACK_TACTICS
	if has(source, "Passionate Strength") and swing.heavy and _round(source, "passionate"):
		out *= PACK_TACTICS
	if swing.feat == "horn" and source.has_effect("charging"):
		source.effects.erase("charging")
		out *= 2.0  # an extra 1d6 on the horn's 1d6
		Events.feature_used.emit(source, foe, "HORN CHARGE", Color("e8c070"))
	if swing.feat == "mutant_claws" and _level(source) >= 5:
		out *= 3.5 / 2.5  # 1d6, not 1d4
	return out


## A use lasts a round: true while one is running, or if another is left to start.
static func _round(f: Fighter, key: String) -> bool:
	if f.has_effect(key):
		return true
	if int(f.spent.get(key, 0)) >= _level(f):
		return false
	f.spent[key] = int(f.spent.get(key, 0)) + 1
	f.add_effect(key, ROUND)
	Events.feature_used.emit(f, f, "PACK TACTICS" if key == "pack_tactics" else "PASSIONATE STRENGTH", Color("e8c070"))
	return true


static func _ally_beside(f: Fighter, foe: Fighter) -> bool:
	for other: Fighter in f.get_tree().get_nodes_in_group("fighters"):
		if other != f and other.faction == f.faction and other.is_up() and other.flat_distance(foe) <= PACK_BESIDE:
			return true
	return false


# --- Over time ---

## Regeneration, and Horn Charge's run-up. Every frame.
static func tick(f: Fighter, delta: float) -> void:
	if f.faction != Fighter.Faction.PARTY or f.puppet:
		return
	if has(f, "Horn Charge") and f.sprinting:
		f.add_effect("charging", Talents.CHARGE_FOR)
	if not has(f, "Regeneration"):
		return
	if not f.is_up():
		f.spent.erase("regen")
		return
	var wait := float(f.spent.get("regen", 0.0)) + delta
	if wait >= ROUND:
		wait -= ROUND
		if f.spent.has("scorched"):
			f.spent.erase("scorched")  # fire stops it for a round
		elif f.hp < f.max_hp:
			f.heal(maxf(floorf(_level(f) / 2.0), 1.0) * HeroKits.HP_SCALE)
	f.spent["regen"] = wait


## A blow landed: Heat stops a Regeneration.
static func hurt(f: Fighter, type: String) -> void:
	if type == "Heat" and has(f, "Regeneration"):
		f.spent["scorched"] = true


## Quick Escape: once between places secured, a dodge with no breath left in you.
static func quick_escape(f: Fighter) -> bool:
	if not has(f, "Quick Escape") or f.spent.has("quick_escape"):
		return false
	f.spent["quick_escape"] = 1
	Events.feature_used.emit(f, f, "QUICK ESCAPE", Color("9fc08a"))
	return true


## Snake Doctor: whoever this hero stabilizes gets up with their level in health.
static func stabilized(f: Fighter, by: Fighter) -> void:
	if by and has(by, "Snake Doctor") and f.state == Fighter.State.DOWNED:
		f.heal(_level(by) * HeroKits.HP_SCALE)
		Events.feature_used.emit(by, f, "SNAKE DOCTOR", Color("9fc08a"))


## A place secured: a Short Rest's uses come back.
static func secured(f: Fighter) -> void:
	f.spent.erase("draconic_breath")
	f.spent.erase("quick_escape")


# --- Buttons ---

## The buttons a sheet's heritage gives.
static func moves(sheet: CharacterSheet) -> Array[String]:
	var traits := names_of(sheet.heritage)
	var out: Array[String] = []
	if "Draconic Breath" in traits:
		out.append("draconic_breath")
	if "Claws" in traits:
		out.append("claws")
	if "Horn Charge" in traits:
		out.append("horn")
	if "Natural Weapons" in traits:
		out.append("natural_weapons")
	if "Natural Adaptation" in traits and sheet.forms.size() > 1:
		out.append("shift_form")
	if "Beneficial Mutation" in traits:
		match sheet.mutation:
			"alien_mind":
				out.append("psychic_lance")
			"retractable_claws":
				out.append("mutant_claws")
			"radiation_eater":
				out.append("acid_spit")
	return out


## Is there a use left? (ClassFeatures.has_left asks.)
static func has_left(f: Fighter, id: String) -> bool:
	match id:
		"draconic_breath":
			return not f.spent.has(id)
		"acid_spit":
			return int(f.spent.get(id, 0)) < _level(f)
		"shift_form":
			return Array(f.data.get("forms", [])).size() > 1
		"psychic_lance":
			return mutation(f) == "alien_mind"
		"mutant_claws":
			return mutation(f) == "retractable_claws"
	return true


## Draconic Breath: a cone of the heritage's element. Half for anyone who dodges it.
static func breathe(f: Fighter) -> String:
	if f.spent.has("draconic_breath"):
		return "Draconic Breath is spent until you secure a place or camp"
	f.spent["draconic_breath"] = 1
	var type := breath_type(f)
	var hurt := (BREATH_DICE_5 if _level(f) >= 5 else BREATH_DICE) * HeroKits.HP_SCALE * f.vigour()
	for other in Spells.caught(f, f.global_position, BREATH_REACH, true):
		var part := FriendlyFire.share(f, other) if other.faction == f.faction else 1.0
		Spells.glow(f, other, func(victim: Fighter) -> void: victim.take_damage(hurt * part, f, type),
			func(victim: Fighter) -> void: victim.take_damage(hurt * part * 0.5, f, type))
	Events.feature_used.emit(f, f, "DRACONIC BREATH", Color("ff9a4a"))
	Events.noise.emit(f.global_position, 9.0, f)
	return ""


## Psychic Lance: a bolt of thought.
static func lance(f: Fighter) -> String:
	if mutation(f) != "alien_mind":
		return "Only an Alien Mind can do that"
	var dice := 7.0 if _level(f) >= 5 else 3.5
	AbilityRunner._throw(f, {"type": "Psychic", "damage": dice * POINT * f.damage_mult * f.vigour(), "stagger": 0.3,
		"speed": 26.0, "range": LANCE_REACH, "color": Color("c27ae8"), "magic": true})
	return ""


## The Radiation Eater's acid: as many times between camps as their level.
static func spit(f: Fighter) -> String:
	if mutation(f) != "radiation_eater":
		return "Only a Radiation Eater can do that"
	if int(f.spent.get("acid_spit", 0)) >= _level(f):
		return "No acid left until you camp"
	f.spent["acid_spit"] = int(f.spent.get("acid_spit", 0)) + 1
	AbilityRunner._throw(f, {"type": "Toxic", "damage": 5.0 * POINT * f.damage_mult * f.vigour(), "stagger": 0.25,
		"speed": 16.0, "range": ACID_REACH, "color": Color("9fd65a")})
	return ""


## The Shifter changes form.
static func shift(f: Fighter) -> String:
	var forms: Array = f.data.get("forms", [])
	if forms.size() < 2:
		return "Only one form so far"
	f.spent["form"] = (int(f.spent.get("form", 0)) + 1) % forms.size()
	Events.feature_used.emit(f, f, "%s FORM" % String(FORMS[form(f)].name).to_upper(), Color("e8c070"))
	return ""


# --- Camp ---

## A long rest: each Wasteland Goblin's mutation changes. After a chosen one it's rolled; after a
## rolled one they choose (the camp menu offers it, `mutation_owed`), and if they never do, they've
## chosen to keep it and the next is rolled. heroes: the fighters in front of you, if any.
static func rested(heroes: Array) -> Array[String]:
	var said: Array[String] = []
	for i in Run.party.size():
		var member: Dictionary = Run.party[i]
		var sheet: Dictionary = member.data.get("sheet", {})
		if not member.get("alive", true) or not "Beneficial Mutation" in names_of(String(sheet.get("heritage", ""))):
			continue
		if sheet.get("mutation_rolled", false) and not sheet.get("mutation_owed", false):
			sheet.mutation_owed = true  # the sheet in the data is what the camp menu reads
			said.append("%s's body is changing. Choose their next mutation at the fire." % member.data.name)
			continue
		var rng := RandomNumberGenerator.new()
		rng.seed = hash([Run.seed_value, Run.rests, i, "mutation"])
		var next: String = MUTATIONS.keys()[rng.randi_range(0, MUTATIONS.size() - 1)]
		set_mutation(i, next, true, heroes)
		said.append("%s wakes changed: %s." % [member.data.name, MUTATIONS[next].name])
	return said


## Give a party member a mutation, on their sheet and on them if they're in front of you.
static func set_mutation(i: int, id: String, rolled: bool, heroes: Array) -> void:
	var sheet := CharacterSheet.from_dict(Run.party[i].data.sheet)
	sheet.mutation = id
	sheet.mutation_rolled = rolled
	sheet.mutation_owed = false
	refit(i, sheet, heroes)


## A sheet changed at a rest: the numbers and buttons follow, here and now (as Main._set_spells).
static func refit(i: int, sheet: CharacterSheet, heroes: Array) -> void:
	var member: Dictionary = Run.party[i]
	sheet.exp = int(member.get("exp", sheet.exp))
	member.data = HeroKits.fighter_data(sheet)
	if i < heroes.size() and is_instance_valid(heroes[i]):
		var hero: Fighter = heroes[i]
		hero.data = member.data
		hero.specials = member.data.get("specials", [])
		hero.abilities = member.data.get("abilities", [])
		hero.cantrips = member.data.get("cantrips", [])
		hero.cantrip_at = 0


## Party members whose next mutation is theirs to choose.
static func owed() -> Array[int]:
	var out: Array[int] = []
	for i in Run.party.size():
		if Run.party[i].get("alive", true) and Run.party[i].data.get("sheet", {}).get("mutation_owed", false):
			out.append(i)
	return out


## Shifters at level 5 still to choose their second form.
static func forms_owed() -> Array[int]:
	var out: Array[int] = []
	for i in Run.party.size():
		var sheet: Dictionary = Run.party[i].data.get("sheet", {})
		if Run.party[i].get("alive", true) and "Natural Adaptation" in names_of(String(sheet.get("heritage", ""))) \
				and Array(sheet.get("forms", [])).size() < forms_allowed(int(sheet.get("level", 1))):
			out.append(i)
	return out


static func forms_allowed(level: int) -> int:
	return 2 if level >= 5 else 1


# --- The creator's words ---

## How a trait shows on the sheet: whether it does anything yet.
static func tag(name: String) -> String:
	if name in IN_PLAY:
		return "in play"
	if name in WORDS:
		return "words only"
	return "not in yet"
