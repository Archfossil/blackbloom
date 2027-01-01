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
## soon after a sprint (Talents.CHARGE_FOR). Blows don't roll to hit, so advantage on an attack is a
## blow that lands harder (ADVANTAGE) and a foe's disadvantage one that lands softer (DISADVANTAGE).
## Foes make no saves: they take the whole effect, elites and Nemeses less (Spells.control_share).
## A foe is "Large" if it's a Nemesis; everything else is no larger than a hero.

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
const ADVANTAGE := 1.15              ## a blow with advantage: Ambusher, Blood in the Water, Patient Hunter
const DISADVANTAGE := 0.75           ## a foe's blow at disadvantage: Dazzle, Shield-Frill, Warning Colours
const KNOCKDOWN := 1.4               ## knocked Prone: Drag Down, Trample, Avalanche, Scrapper, Death Roll
const STILL_FOR := 1.0               ## Patient Hunter: standing still this long first
const PARTY_REACH := 4.5             ## 15 ft: War Howl, Chant of the Dunes, Roar, Warning Colours
const FAR_REACH := 9.0               ## 30 ft: Alarm Call, Last Vigil, Dazzle, Mind Grip, Warrior Caste
const BESIDE := 1.5                  ## 5 ft: Shield-Frill, Loyal Beyond Doubt, Field Surgeon
const SCENT_REACH := 3.0             ## Heady Scent, a 10-ft radius
const BLINK_REACH := 9.0             ## Shadow Step's 30 ft; Mirage's twice your speed
const POUNCE_REACH := 3.0            ## Raptor Pounce, 10 ft
const LINE_WIDTH := 0.8              ## Draconic Line: 5 ft wide
const SHORT_FALL := 6.0              ## Branch Runner: no harm from 20 ft or less
const ECHO_REACH := 3.0              ## Echolocation on land, 10 ft
const BRIGHT := 0.8                  ## brighter than this is Bright Light: no Shadow Step from or to it
const SOUR := 2                      ## Sour Mana: corrupts on this or less, and adds this when a Corrupt die churns
const CHANT := 0.75                  ## Chant of the Dunes: a condition on a friend, as a share
const GLOW_NOISE := 6.0              ## Prismatic: how far each second's glow gives you away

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

## Damage types each trait resists.
const RESISTS := {
	"Built": ["Toxic"], "Crystal Body": ["Toxic"], "Deep-Adapted": ["Cold"], "Thick Coat": ["Cold"], "Scales": ["Pierce"],
	"Sacred Plumage": ["Radiant"], "Firebox": ["Heat"], "Evergreen": ["Cold"], "Ice-Hardened": ["Cold"], "Winter-Born": ["Cold"],
	"Frostblood": ["Cold"], "Snow Coat": ["Cold"], "Wool Coat": ["Cold"], "Big Frame": ["Cold"], "Sunlit": ["Radiant"],
	"Air-Born": ["Shock"], "Frozen Grace": ["Cold", "Radiant"], "Refined Void": ["Eldritch"], "Deathless Nature": ["Curse"],
	"Grounded": ["Shock"], "Sun Roller": ["Radiant"], "Living Metal": ["Shock"], "Refraction": ["Radiant"], "Sting-Proof": ["Toxic"],
}

## Conditions each trait can't take.
const IMMUNE := {
	"Fey Ancestry": ["sleep"], "Ironclad Constitution": ["exposed", "commanded_flee"], "Air-Born": ["bleed"],
	"Gas-Breather": ["poison"],
}

## Advantage on saves against a condition: the traits that make it a quarter shorter.
const FEARLESS: Array[String] = ["Sacred Plumage", "Grave-Wary", "Warrior Caste", "Unbothered"]
const SHORTER_FOR := {
	"poison": ["Built", "Crystal Body", "Dwarven Resilience", "Rebreather", "Plague-Proof"],
	"commanded_flee": ["Fey Ancestry", "Small Folk", "Second Self"],  # Charmed
	"muddled": ["Small Folk", "Second Self"],
	"root": ["Branch Runner"], "rooted": ["Branch Runner"], "held": ["Branch Runner"],  # Restrained
	"frightened": FEARLESS,
}

## Uses that come back when a place is secured (a Short Rest). The rest come back at camp.
const SHORT_REST: Array[String] = [
	"draconic_breath", "quick_escape", "warning_colours", "roar", "mind_grip", "mire_grip", "war_howl", "alarm_call",
	"field_surgeon", "storm_trumpet", "firebox", "shadow_step", "death_roll", "gemstone_strike", "savage_blow", "venom",
	"hungry_jaws", "vampiric_bite", "crystal_flash", "dazzle", "snatch",
]

## Buttons with a use between rests: the trait, and the word when it fires.
const ONCE := {
	"warning_colours": ["Warning Colours", "WARNING COLOURS"], "roar": ["Roar", "ROAR"], "mind_grip": ["Mind Grip", "MIND GRIP"],
	"war_howl": ["War Howl", "WAR HOWL"], "alarm_call": ["Alarm Call", "ALARM CALL"], "field_surgeon": ["Field Surgeon", "FIELD SURGEON"],
	"storm_trumpet": ["Storm Trumpet", "STORM TRUMPET"], "firebox": ["Firebox", "STEAM"], "shadow_step": ["Shadow Step", "SHADOW STEP"],
	"death_roll": ["Death Roll", "DEATH ROLL"], "heady_scent": ["Heady Scent", "HEADY SCENT"],
	"calming_presence": ["Calming Presence", "CALMING PRESENCE"], "pixie_dust": ["Pixie Dust", "PIXIE DUST"],
	"chant": ["Chant of the Dunes", "CHANT OF THE DUNES"],
}

## Natural weapons that bite: the button, and the trait that gives it.
const BITES := {"bite": ["Bone Crusher", "Hungry Jaws"], "tusks": ["Tusks"], "jaws": ["Death Roll"], "fangs": ["Vampiric Bite"]}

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
	# batch 2
	"Warning Colours", "Mountain Guardian", "Branch Runner", "Sacred Plumage", "Alarm Call", "Firebox", "Void Conduit",
	"Stone Body", "Evergreen", "Winter Sleep", "Fey-Touched Bloom", "Heady Scent", "Rooted in Mud", "Mire Grip", "Sunlit",
	"Seismic Sense", "Palm Stones", "Gemstone Strike", "War Howl", "Ice-Hardened", "Small Folk", "Ironclad Constitution",
	"Inheritance", "Superior Darkvision", "Cloud of Darkness", "Darkfire", "The Cloister", "Echo Voice", "Mirage",
	"Shadow Step", "Winter-Born", "Air-Born", "One with the Winds", "Infernal Wrath", "Frozen Grace", "Last Vigil",
	"Refined Void", "Lightbender", "Dazzle", "Chant of the Dunes", "Pixie Wings", "Pixie Dust", "Savage Blow", "Daredevil",
	"Second Self", "Grave-Wary", "Big Frame", "Rescuer", "Bone Crusher", "Drag Down", "Trample", "Great Ears",
	"Storm Trumpet", "Grounded", "Calming Presence", "Vampiric Bite", "Deathless Nature", "Field Surgeon", "Shell Wings",
	"Sun Roller", "Swarm Fighter", "Scrapper", "Hard to Kill", "Roar", "Ambusher", "Echolocation", "Leviathan Hunter",
	"Blood in the Water", "Jaguar Pounce", "Frostblood", "Giant Stock", "Hungry Jaws", "Raptor Pounce", "Death Roll", "Venom",
	"Unbothered", "Plague-Proof", "Moon-Leap", "Rough Shell", "Crystal Flash", "Prismatic", "Refraction", "Living Metal",
	"Self-Tempering", "Warrior Caste", "Shell", "Tusks", "Sour Mana", "Burn-Proof", "Snow Coat", "Avalanche",
	"Loyal Beyond Doubt", "Sting-Proof", "Silvery Sight", "Patient Hunter", "Iron Hide", "Gore", "Shield-Frill", "Wool Coat",
	"Gas-Breather", "Sinkhole Senses", "Mind Grip",
	# batch 3
	"Old World Memory", "Diplomat", "Polished Finish", "Light Fingers", "Friend to All Creatures", "Counsel", "Seize the Day",
	"Borderlander", "Velvet Glove", "Slow Metabolism", "Glutton", "Photosynthesis", "Harvest Hands", "Carrion Stomach",
	"Huddle", "Overgrowth", "Many Masks", "Sworn", "Warding Charm", "Lingering Essence", "Forest Walker", "Star Navigator",
	"Stone Speaker", "Survivor", "Honey-Keeper", "Tinker", "Snatch", "Patchwork Frame", "Lucky Break", "Bear Hug",
	"Grove Rites", "Moonlit Rite", "Born in the Saddle", "Mounted Raider", "Moon Pestle", "Dead Drops",
]
const WORDS: Array[String] = [
	"Climber", "Mimicry", "Green Speech", "Trance", "Word-Bound", "Trunk", "Long Memory", "Swimmer",
	"Amphibious", "Quiet Mind",
	# batch 2: senses and moves the game has no place for
	"Small and Swift", "Small and Quick", "Small and Scrappy", "Squeeze", "Bigger Than Most", "Infravision", "Sentry Rest",
	"Spirit-Hungry", "Creeping Vines", "Unending Breath", "Levitation", "Hold Breath", "Lurker", "Hive Mind", "Torpedo Dive",
	"Light Step", "Snowplough", "Jungle Stride", "Mask of the Wild", "Flash Immunity", "Ice Swimmer", "Steppe Eyes",
	"Rooftop Runner",
	# batch 3: tests the game doesn't make yet, and people it doesn't have
	"Tufted Ears", "Bold Crest", "Noble Bearing", "Secretkeeper", "Unsettling", "Shapechanger", "Raask-Friend", "Desert Born",
]


# --- Who has what ---

## The trait names on a heritage, lineage traits and all. hybrid: another lineage, whose traits
## take the place of the heritage's own lineage's.
static func names_of(heritage: String, hybrid := "") -> Array[String]:
	var out: Array[String] = []
	for t: Array in Rulebook.heritages().get(heritage, {}).get("traits", []):
		out.append(String(t[0]))
	var own := String(Rulebook.heritages().get(heritage, {}).get("lineage", ""))
	if hybrid.is_empty() or hybrid == own:
		return out
	var shared := lineage_traits(own)
	var mixed := lineage_traits(hybrid)
	mixed.append_array(out.filter(func(t: String) -> bool: return not t in shared and not t in mixed))
	return mixed


# --- Hybrids (the wiki's Lineages page) ---

## Heritages a hybrid can't take: the other parent's lineage wins.
const RECESSIVE: Array[String] = ["Cragmaw", "Painted Elf", "Axial", "Kudzu", "Avis Natare", "Jotunn", "Magnis",
	"Scrofa", "Stark", "Gnomish", "Hob Goblin"]


## A lineage's own traits: the ones every heritage of it has.
static func lineage_traits(lineage: String) -> Array[String]:
	var out: Array[String] = []
	var first := true
	for heritage: String in Rulebook.heritages():
		if String(Rulebook.heritages()[heritage].lineage) != lineage:
			continue
		var names := names_of(heritage)
		if first:
			out = names
			first = false
		else:
			out.assign(out.filter(func(t: String) -> bool: return t in names))
	return out


## Can this heritage be taken with that lineage as a hybrid? "" (not a hybrid) always can.
static func can_cross(heritage: String, lineage: String) -> bool:
	if lineage.is_empty():
		return true
	return not heritage in RECESSIVE and Rulebook.heritages().has(heritage) and lineage != String(Rulebook.heritages()[heritage].lineage) \
		and Rulebook.heritages().values().any(func(h: Dictionary) -> bool: return String(h.lineage) == lineage)


## A lineage's usual size: Medium unless most of its heritages are Small.
static func usual_size(lineage: String) -> String:
	var small := 0
	var all := 0
	for h: Dictionary in Rulebook.heritages().values():
		if String(h.lineage) == lineage:
			all += 1
			small += int(h.size == "Small")
	return "Small" if small * 2 > all else "Medium"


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
	for name: String in f.data.get("traits", []):
		for type: String in RESISTS.get(name, []):
			if not type in out:
				out.append(type)
	if has(f, "Scaled Hide"):
		out.append(breath_type(f))
	out.append_array(MUTATIONS.get(mutation(f), {}).get("resists", []))
	return out


## Conditions that never take.
static func immune(f: Fighter, effect: String) -> bool:
	if f.faction != Fighter.Faction.PARTY:
		return false
	for name: String in f.data.get("traits", []):
		if effect in IMMUNE.get(name, []):
			return true  # Fey Ancestry: magic can't put you to sleep
	return effect in MUTATIONS.get(mutation(f), {}).get("immune", [])


## Advantage on saves: how long a condition lasts, as a share.
static func shorter(f: Fighter, effect: String) -> float:
	if f.faction != Fighter.Faction.PARTY:
		return 1.0
	var out := 1.0
	if f.has_effect("chant") and effect in Spells.HARMFUL:
		out *= CHANT  # Chant of the Dunes
	if effect == "frightened" and fearless(f):
		return out * SHORTER
	for name: String in SHORTER_FOR.get(effect, []):
		if has(f, name):
			return out * SHORTER
	return out


## Advantage against being Frightened: the Nemesis's Howl fills the dread meter a quarter less.
static func fearless(f: Fighter) -> bool:
	for name in FEARLESS:
		if has(f, name):
			return true
	return f.faction == Fighter.Faction.PARTY and (_noble_near(f) or _sworn_near(f))


## Sworn: a Tricera and the friend they swore to, side by side.
static func _sworn_near(f: Fighter) -> bool:
	if not f.is_inside_tree():
		return false
	for other: Fighter in f.get_tree().get_nodes_in_group("fighters"):
		if other == f or other.faction != f.faction or not other.is_up() or other.flat_distance(f) > BESIDE:
			continue
		if has(f, "Sworn") and sworn_to(f.data) == String(other.data.get("name", "")) \
				or has(other, "Sworn") and sworn_to(other.data) == String(f.data.get("name", "")):
			return true
	return false


## Whom a Tricera is sworn to: the one chosen at camp, or the first other hero in the party.
static func sworn_to(data: Dictionary) -> String:
	var named := String(data.get("sworn", ""))
	if not named.is_empty():
		return named
	for member: Dictionary in Run.party:
		if member.get("alive", true) and String(member.data.get("name", "")) != String(data.get("name", "")):
			return String(member.data.name)
	return ""


static func dread_share(f: Fighter) -> float:
	return SHORTER if fearless(f) else 1.0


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
	var out := 0.0
	if type in PHYSICAL:
		out += float(MUTATIONS.get(mutation(f), {}).get("dr", 0))
		if has(f, "Iron Hide") or has(f, "Rough Shell") and _bare(f):
			out += 1.0
	if type == "Crush" and has(f, "Stone Body"):
		out += 1.0
	return out


static func _bare(f: Fighter) -> bool:
	return String(f.gear_tags.get("armour", "None")) == "None"


## Shell: pulled in, a blow does half.
static func shelled(f: Fighter) -> float:
	return 0.5 if f.has_effect("shell") else 1.0


## Armour from the body, as a share of each blow (HeroKits.ARMOUR_PER_DEFENSE a point).
static func armour(f: Fighter) -> float:
	var out := HeroKits.ARMOUR_PER_DEFENSE if charmed(f) else 0.0  # a Corvus's Warding Charm: +1 Defence
	if form(f) == "sturdy" and String(f.gear_tags.get("armour", "None")) == "None":
		out += (float(f.data.get("con_value", 0)) + 0.5) * HeroKits.ARMOUR_PER_DEFENSE
	return out


## Does someone in the party carry a Warding Charm given to this hero?
static func charmed(f: Fighter) -> bool:
	if f.faction != Fighter.Faction.PARTY:
		return false
	var name := String(f.data.get("name", ""))
	for member: Dictionary in Run.party:
		if member.get("alive", true) and "Warding Charm" in member.data.get("traits", []) and name in member.data.get("charms", []):
			return true
	return false


## Agile: how far a blow pushes.
static func knockback(f: Fighter) -> float:
	if f.has_effect("shell"):
		return 0.0
	var out := KNOCKBACK if form(f) == "agile" else 1.0
	if has(f, "Daredevil"):
		out *= 0.5
	if _guarded(f):
		out *= 0.5  # Mountain Guardian
	return out


## Mountain Guardian: a Khadrill beside this hero stands between them and the foe.
static func _guarded(f: Fighter) -> bool:
	if f.faction != Fighter.Faction.PARTY or not f.is_inside_tree():
		return false
	for other: Fighter in f.get_tree().get_nodes_in_group("fighters"):
		if other != f and other.faction == f.faction and other.is_up() and has(other, "Mountain Guardian") and other.flat_distance(f) <= BESIDE:
			return true
	return false


## How long a knockdown or stagger keeps them down, as a share: Moon-Leap stands up at once,
## and nothing knocks a Kappa about inside their shell.
static func stagger_share(f: Fighter, seconds: float) -> float:
	if f.faction != Fighter.Faction.PARTY:
		return 1.0
	if f.has_effect("shell"):
		return 0.0
	return 0.5 if has(f, "Moon-Leap") and seconds >= 1.0 else 1.0


## Rescuer: carrying someone costs no pace.
static func carry_share(f: Fighter, usual: float) -> float:
	return 1.0 if has(f, "Rescuer") else usual


## Rooted in Mud: shallow water doesn't slow them.
static func wades_freely(f: Fighter) -> bool:
	return has(f, "Rooted in Mud")


## Giant Stock: a Heavy weapon in one hand does all its damage, torch or no torch.
static func one_hands_heavy(f: Fighter) -> bool:
	return has(f, "Giant Stock") and f.gear_tags.get("heavy_weapon", false)


# --- Senses ---

## Darkvision: what a second of darkness adds to the dread meter, as a share.
## Superior Darkvision: the dark adds nothing.
static func dark_fill(f: Fighter) -> float:
	if has(f, "Superior Darkvision"):
		return 0.0
	return DARK_FILL if sees_in_dark(f) else 1.0


static func sees_in_dark(f: Fighter) -> bool:
	if has(f, "Sunlit"):
		return false  # the Apollo dwarf traded it for the sun
	if f.has_effect("night_eyes"):
		return true  # a Draught of Night Eyes
	for name in ["Darkvision", "Night Eyes", "Star-Sight", "Superior Darkvision", "Deathless Nature", "Silvery Sight"]:
		if has(f, name):
			return true
	return false


## Heightened Senses: dim light is as good as bright, for Dread. Prismatic: your own glow is dim light.
static func light_for_dread(f: Fighter, light: float) -> float:
	if has(f, "Heightened Senses"):
		light = minf(light * 2.0, 1.0)
	if f.has_effect("prismatic"):
		light = maxf(light, Fighter.HALF_LIGHT)
	return light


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
	if has(f, "Keen Nose") or mutation(f) == "trembler" or has(f, "Seismic Sense") or has(f, "Sinkhole Senses"):
		return SENSE_REACH
	return ECHO_REACH if has(f, "Echolocation") else 0.0


## Can't be Surprised: a foe dropping from above doesn't knock them about.
static func unsurprised(f: Fighter) -> bool:
	if has(f, "Survivor") and (in_forest() or f.rng.randf() < 0.5):
		return true  # advantage against surprise; in a forest, always
	return has(f, "Twitching Nose") or has(f, "Great Ears") or f.has_effect("alert")  # Alarm Call


## On the road, on a Forest card.
static func in_forest() -> bool:
	return Run.journey != null and not Run.journey.current().is_empty() \
		and JourneyCards.biome_of(Run.journey.current(), Run.journey.contract) == "Forest"


## What a fall of this many metres does to them, as a share.
static func fall_share(f: Fighter, drop := INF) -> float:
	if has(f, "Glassy Wings") or form(f) == "avian" or has(f, "One with the Winds") or f.has_effect("windwalk"):
		return 0.0
	if has(f, "Branch Runner") and drop <= SHORT_FALL:
		return 0.0
	return 0.5 if has(f, "Daredevil") else 1.0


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

## Pack Tactics, Passionate Strength, Horn Charge and the claws' growth, on a blow that landed;
## advantage, and the extra dice: Leviathan Hunter, Swarm Fighter, Jaguar Pounce, Grave-Wary,
## Warrior Caste, Savage Blow.
static func extra(source: Fighter, foe: Fighter, swing: Attack, damage: float) -> float:
	if source == null or source.faction != Fighter.Faction.PARTY:
		return damage
	var out := damage
	var point := POINT * source.damage_mult * source.vigour()
	if _advantage(source, foe):
		out *= ADVANTAGE
	if has(source, "Leviathan Hunter") and foe.data.has("nemesis") and WarPaths.ready(source, "leviathan", ROUND):
		out += 3.5 * point
		Events.feature_used.emit(source, foe, "LEVIATHAN HUNTER", Color("e8c070"))
	if has(source, "Swarm Fighter") and _swarmed(source, foe) and WarPaths.ready(source, "swarm", ROUND):
		out += 2.5 * point
	if has(source, "Grave-Wary") and String(foe.data.get("race", "")) in Spells.UNHOLY:
		out += 2.5 * point
	if source.has_effect("warrior_caste") and not swing.feat in BITES and not swing.feat in ["claws", "horn", "natural_weapons", "mutant_claws"]:
		source.effects.erase("warrior_caste")
		out += 3.5 * point
		Events.feature_used.emit(source, foe, "WARRIOR CASTE", Color("e8c070"))
	if swing.ranged:
		return out
	if has(source, "Jaguar Pounce") and source.has_effect("charging") and (foe.is_unaware() or foe.target != source):
		out += 4.5 * point
		Events.feature_used.emit(source, foe, "JAGUAR POUNCE", Color("e8c070"))
	if has(source, "Pack Tactics") and _ally_beside(source, foe) and _round(source, "pack_tactics"):
		out *= PACK_TACTICS
	if has(source, "Passionate Strength") and swing.heavy and _round(source, "passionate"):
		out *= PACK_TACTICS
	if swing.feat == "horn" and source.has_effect("charging"):
		source.effects.erase("charging")
		out *= 2.0  # an extra 1d6 on the horn's 1d6
		Events.feature_used.emit(source, foe, "HORN CHARGE", Color("e8c070"))
		if has(source, "Gore"):
			foe.add_effect("bleed", ROUND)  # Punctured
	if swing.feat == "mutant_claws" and _level(source) >= 5:
		out *= 3.5 / 2.5  # 1d6, not 1d4
	if has(source, "Savage Blow") and _once(source, "savage_blow", foe, "SAVAGE BLOW"):
		out += maxf(HeroKits.rerolled_gain(_dice(source, swing)), 0.5) * point
	return out


## The weapon dice behind a blow, as the catalogue writes them.
static func _dice(f: Fighter, swing: Attack) -> String:
	match swing.feat:
		"claws", "mutant_claws", "fangs":
			return "1d4"
		"tusks", "jaws":
			return "1d8"
		"horn", "natural_weapons", "bite":
			return "1d6"
	var dice := String(f.gear_tags.get("dice", ""))
	return dice if not dice.is_empty() else "1d4"


## A blow with advantage: Ambusher (early in a fight, at a foe that hasn't swung yet), Blood in
## the Water (a bleeding foe), Patient Hunter (the first blow after standing still).
static func _advantage(source: Fighter, foe: Fighter) -> bool:
	if has(source, "Ambusher") and not foe.swung and float(source.spent.get("fight_time", 0.0)) < ROUND:
		return true
	if has(source, "Blood in the Water") and foe.has_effect("bleed"):
		return true
	if source.has_effect("patient"):
		source.effects.erase("patient")
		return true
	return false


## Swarm Fighter: someone else on the hero's side hit this foe in the last round.
static func _swarmed(source: Fighter, foe: Fighter) -> bool:
	var struck: Dictionary = foe.get_meta("struck", {})
	var now := Time.get_ticks_msec()
	for id: int in struck:
		if id != source.get_instance_id() and now - int(struck[id]) < ROUND * 1000.0:
			return true
	return false


## A once-between-rests use that fires by itself: true if it was there to spend.
static func _once(f: Fighter, key: String, foe: Fighter, word: String) -> bool:
	if f.spent.has(key):
		return false
	f.spent[key] = 1
	Events.feature_used.emit(f, foe, word, Color("e8c070"))
	return true


## After a blow lands. The hero's riders (knockdowns, Venom, Gemstone Strike, the bites), and the
## reactions of a hero who was hit (Crystal Flash, Infernal Wrath). dealt: health it took.
static func landed(source: Fighter, foe: Fighter, swing: Attack, dealt: float) -> void:
	if source == null or not is_instance_valid(foe):
		return
	if source.faction == Fighter.Faction.PARTY and source.is_hostile_to(foe):
		var struck: Dictionary = foe.get_meta("struck", {})
		struck[source.get_instance_id()] = Time.get_ticks_msec()
		foe.set_meta("struck", struck)  # Swarm Fighter
		if not swing.ranged:
			_rider(source, foe, swing, dealt)
	if foe.faction == Fighter.Faction.PARTY and source.is_hostile_to(foe) and source.is_up():
		if has(foe, "Crystal Flash") and not swing.ranged and _once(foe, "crystal_flash", source, "CRYSTAL FLASH"):
			source.add_effect("blinded", ROUND * Spells.control_share(source))
		if has(foe, "Infernal Wrath") and WarPaths.ready(foe, "infernal_wrath", ROUND):
			source.add_effect("ringed", ROUND)
			source.set_meta("ringed_by", foe)
			Events.feature_used.emit(foe, source, "INFERNAL WRATH", Color("ff9a4a"))


static func _rider(source: Fighter, foe: Fighter, swing: Attack, dealt: float) -> void:
	var point := POINT * source.damage_mult * source.vigour()
	var large := foe.data.has("nemesis")
	if source.has_effect("charging") and (has(source, "Trample") or has(source, "Avalanche")):
		source.effects.erase("charging")
		if not large:
			knock_down(source, foe, "TRAMPLE" if has(source, "Trample") else "AVALANCHE")
	if has(source, "Drag Down") and swing.heavy and not large and WarPaths.ready(source, "drag_down", ROUND):
		knock_down(source, foe, "DRAGGED DOWN")
	if has(source, "Scrapper") and swing.feat == "claws" and not large and WarPaths.ready(source, "scrapper", ROUND):
		knock_down(source, foe, "SCRAPPER")
	if has(source, "Venom") and foe.is_up() and _once(source, "venom", foe, "VENOM"):
		foe.add_effect("poison", ROUND * Spells.control_share(foe))
		foe.take_damage(3.5 * point, source, "Toxic")
	if has(source, "Gemstone Strike") and foe.is_up() and not swing.feat in BITES and _once(source, "gemstone_strike", foe, "GEMSTONE STRIKE"):
		foe.take_damage(4.5 * point, source, gem_for(foe))
	if swing.feat == "bite" and has(source, "Hungry Jaws") and _once(source, "hungry_jaws", source, "HUNGRY JAWS"):
		source.temp_hp = maxf(source.temp_hp, _level(source) * HeroKits.HP_SCALE)
	if swing.feat == "fangs" and _once(source, "vampiric_bite", source, "VAMPIRIC BITE"):
		source.heal(dealt)
	if source.has_effect("desert_fire") and foe.is_up():
		foe.take_damage(3.5 * point, source, "Heat")  # Lingering Essence: Desert
	if swing.feat == "jaws" and not large and foe.is_up():
		Grapple.seize(source, foe, ROUND * 0.5)  # grappled in the jaws: Death Roll can follow


## Gemstone Strike's element: the first of Heat, Cold, Shock and Radiant the foe doesn't resist.
static func gem_for(foe: Fighter) -> String:
	for type in ["Heat", "Cold", "Shock", "Radiant"]:
		if not type in foe.data.get("resists", []) and not type in foe.data.get("immune", []):
			return type
	return "Radiant"


## Knocked Prone: down for a moment, less for elites and Nemeses.
static func knock_down(source: Fighter, foe: Fighter, word: String) -> void:
	if not foe.is_up():
		return
	foe.stagger(KNOCKDOWN * Spells.control_share(foe))
	Events.feature_used.emit(source, foe, word, Color("e8c070"))


## A foe's blow at a hero, before it lands: Dazzle, Shield-Frill and Warning Colours make it land
## softer (once, however many); Loyal Beyond Doubt takes it instead.
static func foiled(source: Fighter, victim: Fighter, swing: Attack, damage: float) -> float:
	if source == null or victim.faction != Fighter.Faction.PARTY or not victim.is_hostile_to(source) or not victim.is_inside_tree():
		return damage
	var worse := false
	if source.has_effect("warned") and not has(victim, "Warning Colours"):
		worse = true
	for other: Fighter in victim.get_tree().get_nodes_in_group("fighters"):
		if worse or other.faction != victim.faction or not other.is_up():
			continue
		if other != victim and has(other, "Shield-Frill") and other.flat_distance(victim) <= BESIDE and WarPaths.ready(other, "shield_frill", ROUND):
			worse = true
			Events.feature_used.emit(other, source, "SHIELD-FRILL", Color("e8c070"))
		elif has(other, "Dazzle") and other.flat_distance(source) <= FAR_REACH and damage >= victim.max_hp * 0.15 \
				and _once(other, "dazzle", source, "DAZZLE"):
			worse = true
	if worse:
		damage *= DISADVANTAGE
	_snatch(source, victim)
	for other: Fighter in victim.get_tree().get_nodes_in_group("fighters"):
		if other != victim and other.faction == victim.faction and other.is_up() and has(other, "Loyal Beyond Doubt") \
				and other.flat_distance(victim) <= BESIDE and other.hp > victim.hp and WarPaths.ready(other, "loyal", ROUND):
			Events.feature_used.emit(other, victim, "LOYAL BEYOND DOUBT", Color("e8c070"))
			other.take_damage(damage, source, swing.type)
			return 0.0
	return damage


## A fighter starts a swing: Infernal Wrath's ring burns it, and Patient Hunter's stillness pays.
static func swung(f: Fighter) -> void:
	if f.has_effect("ringed"):
		f.effects.erase("ringed")
		var by: Variant = f.get_meta("ringed_by", null)
		if is_instance_valid(by) and by is Fighter:
			f.take_damage((f.rng.randi_range(1, 10) + _level(by)) * HeroKits.HP_SCALE * (by as Fighter).vigour(), by, "Heat")
	if has(f, "Patient Hunter") and float(f.spent.get("still", 0.0)) >= STILL_FOR and WarPaths.ready(f, "patient", ROUND):
		f.add_effect("patient", 2.0)


## A hero goes down: Warrior Caste.
static func fallen(f: Fighter) -> void:
	if f.faction != Fighter.Faction.PARTY or not f.is_inside_tree():
		return
	for other: Fighter in f.get_tree().get_nodes_in_group("fighters"):
		if other != f and other.faction == f.faction and other.is_up() and has(other, "Warrior Caste") and other.flat_distance(f) <= FAR_REACH:
			other.add_effect("warrior_caste", ROUND)


## A hero would drop: Hard to Kill and Winter Sleep keep them at 1, once between camps, and a
## Thein Diyo's Last Vigil does it for a friend. True if they stay up.
static func spared(f: Fighter) -> bool:
	if f.faction != Fighter.Faction.PARTY:
		return false
	for pair in [["hard_to_kill", "Hard to Kill"], ["winter_sleep", "Winter Sleep"]]:
		if has(f, pair[1]) and _once(f, pair[0], f, String(pair[1]).to_upper()):
			f.hp = minf(HeroKits.HP_SCALE, f.max_hp)
			if pair[0] == "winter_sleep":
				f.add_effect("slowed", ROUND)
			return true
	if not f.is_inside_tree():
		return false
	for other: Fighter in f.get_tree().get_nodes_in_group("fighters"):
		if other != f and other.faction == f.faction and other.is_up() and has(other, "Last Vigil") and other.flat_distance(f) <= FAR_REACH \
				and _once(other, "last_vigil", f, "LAST VIGIL"):
			f.hp = minf(HeroKits.HP_SCALE, f.max_hp)
			return true
	return false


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

## Regeneration, the run-ups, the fight's clock, standing still, Mire Grip and the Prismatic glow.
## Every frame.
static func tick(f: Fighter, delta: float) -> void:
	if f.faction != Fighter.Faction.PARTY or f.puppet:
		return
	if f.sprinting and (has(f, "Horn Charge") or has(f, "Trample") or has(f, "Avalanche") or has(f, "Jaguar Pounce")):
		f.add_effect("charging", Talents.CHARGE_FOR)
	if Tension.fighting:
		f.spent["fight_time"] = float(f.spent.get("fight_time", 0.0)) + delta
	else:
		f.spent.erase("fight_time")
	if has(f, "Patient Hunter"):
		f.spent["still"] = float(f.spent.get("still", 0.0)) + delta if Vector2(f.velocity.x, f.velocity.z).length() < 0.3 else 0.0
	if has(f, "Mire Grip") and not f.spent.has("mire_grip") and f.is_up():
		_mire_grip(f)
	if f.has_effect("prismatic"):
		var glow := float(f.spent.get("glow", 0.0)) + delta
		if glow >= 1.0:
			glow = 0.0
			Events.noise.emit(f.global_position, GLOW_NOISE, f)  # foes see the light
		f.spent["glow"] = glow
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


## A blow landed: Heat stops a Regeneration, and a calmed foe that's hurt comes on again.
static func hurt(f: Fighter, type: String, source: Fighter = null) -> void:
	if type == "Heat" and has(f, "Regeneration"):
		f.spent["scorched"] = true
	if source and f.has_effect("calmed"):
		f.effects.erase("calmed")


## Mire Grip: the first foe to move about beside them is caught in the mud.
static func _mire_grip(f: Fighter) -> void:
	if not f.is_inside_tree():
		return
	for foe in AbilityRunner.foes_within(f, BESIDE):
		if Vector2(foe.velocity.x, foe.velocity.z).length() > 1.0 and not foe.has_effect("rooted"):
			f.spent["mire_grip"] = 1
			foe.add_effect("rooted", ROUND * Spells.control_share(foe))
			Events.feature_used.emit(f, foe, "MIRE GRIP", Color("9fc08a"))
			return


## Quick Escape: once between places secured, a dodge with no breath left in you.
static func quick_escape(f: Fighter) -> bool:
	if not has(f, "Quick Escape") or f.spent.has("quick_escape"):
		return false
	f.spent["quick_escape"] = 1
	Events.feature_used.emit(f, f, "QUICK ESCAPE", Color("9fc08a"))
	return true


## Snake Doctor: whoever this hero stabilizes gets up with their level in health. Rescuer: with 1 more.
static func stabilized(f: Fighter, by: Fighter) -> void:
	if by and has(by, "Snake Doctor") and f.state == Fighter.State.DOWNED:
		f.heal(_level(by) * HeroKits.HP_SCALE)
		Events.feature_used.emit(by, f, "SNAKE DOCTOR", Color("9fc08a"))
	if by and has(by, "Rescuer") and f.state == Fighter.State.DOWNED:
		f.heal(HeroKits.HP_SCALE)


## A place secured: a Short Rest's uses come back.
static func secured(f: Fighter) -> void:
	for key in SHORT_REST:
		f.spent.erase(key)
	if not f.is_up() or not f.is_inside_tree():
		return
	if has(f, "Overgrowth"):
		f.heal(HeroKits.HP_SCALE)
	var up := AbilityRunner.friends_within(f, INF)
	if up.size() >= 2 and up.any(func(o: Fighter) -> bool: return has(o, "Huddle")):
		f.heal(HeroKits.HP_SCALE)  # Huddle
	if has(f, "Tinker"):
		var worst: Fighter = null
		for o in up:
			if o.corroded > 0 and (worst == null or o.corroded > worst.corroded):
				worst = o
		if worst:
			worst.corroded -= 1
			Events.feature_used.emit(f, worst, "TINKERED", Color("c8c0a8"))


# --- Buttons ---

## The buttons a sheet's heritage gives.
static func moves(sheet: CharacterSheet) -> Array[String]:
	var traits := sheet.traits()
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
	for id: String in BITES:
		if BITES[id].any(func(t: String) -> bool: return t in traits) and not id in out:
			out.append(id)
	for id: String in ONCE:
		if String(ONCE[id][0]) in traits:
			out.append(id)
	for pair in [["Darkfire", "darkfire"], ["Cloud of Darkness", "cloud_of_darkness"], ["Echo Voice", "echo_voice"],
			["Mirage", "mirage"], ["Raptor Pounce", "raptor_pounce"], ["Shell", "shell"], ["Prismatic", "prismatic"]]:
		if pair[0] in traits:
			out.append(pair[1])
	if "Honey-Keeper" in traits:
		out.append("eat_honey")
	for id in cantrips(sheet):
		if not id in sheet.spells:
			out.append(id)
	return out


## Cantrips cast without a Mana Pool: Fey-Touched Bloom's Guidance, Lightbender's Glimmer, and
## Palm Stones' Glimmer for someone with no pool.
static func cantrips(sheet: CharacterSheet) -> Array[String]:
	var traits := sheet.traits()
	var out: Array[String] = []
	if "Fey-Touched Bloom" in traits:
		out.append("guidance")
	if "Lightbender" in traits or "Palm Stones" in traits and sheet.mana_pool().is_empty():
		out.append("glimmer")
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
		"mirage":
			return int(f.spent.get(id, 0)) < _level(f)
		"darkfire":
			return Spells.ready_dice(f) > 0
		"eat_honey":
			return f.spent.has("honey")
	if id in ONCE:
		return not f.spent.has(id)
	return true


## Draconic Breath: a cone of the heritage's element, or with Draconic Line a 30-ft line at a foe
## further off than the cone reaches. Half for anyone who dodges it.
static func breathe(f: Fighter) -> String:
	if f.spent.has("draconic_breath"):
		return "Draconic Breath is spent until you secure a place or camp"
	f.spent["draconic_breath"] = 1
	var caught := Spells.caught(f, f.global_position, BREATH_REACH, true)
	if has(f, "Draconic Line") and is_instance_valid(f.target) and f.flat_distance(f.target) > BREATH_REACH:
		caught = in_line(f, f.global_position.direction_to(f.target.global_position), FAR_REACH)
	_exhale(f, caught, breath_type(f), "DRACONIC BREATH", Color("ff9a4a"))
	return ""


## Storm Trumpet: a cone of lightning.
static func trumpet(f: Fighter) -> String:
	_exhale(f, Spells.caught(f, f.global_position, BREATH_REACH, true), "Shock", "STORM TRUMPET", Color("9ad0ff"))
	return ""


static func _exhale(f: Fighter, caught: Array[Fighter], type: String, word: String, color: Color) -> void:
	var hurt := (BREATH_DICE_5 if _level(f) >= 5 else BREATH_DICE) * HeroKits.HP_SCALE * f.vigour()
	for other in caught:
		var part := FriendlyFire.share(f, other) if other.faction == f.faction else 1.0
		Spells.glow(f, other, func(victim: Fighter) -> void: victim.take_damage(hurt * part, f, type),
			func(victim: Fighter) -> void: victim.take_damage(hurt * part * 0.5, f, type))
	Events.feature_used.emit(f, f, word, color)
	Events.noise.emit(f.global_position, 9.0, f)


## Everyone up in a line this long and LINE_WIDTH wide from the fighter, friends included.
static func in_line(f: Fighter, dir: Vector3, length: float) -> Array[Fighter]:
	dir.y = 0.0
	dir = dir.normalized()
	var out: Array[Fighter] = []
	for other: Fighter in f.get_tree().get_nodes_in_group("fighters"):
		if other == f or not other.is_up():
			continue
		var to := other.global_position - f.global_position
		to.y = 0.0
		var along := to.dot(dir)
		if along > 0.0 and along <= length and (to - dir * along).length() <= LINE_WIDTH:
			out.append(other)
	return out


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


## The once-between-rests buttons (ONCE), and the rest of batch 2's.
static func use(f: Fighter, id: String) -> String:
	if id in ONCE:
		if f.spent.has(id):
			return "%s is spent until you %s" % [ONCE[id][0], "secure a place or camp" if id in SHORT_REST else "camp"]
		var problem := _use(f, id)
		if problem.is_empty():
			f.spent[id] = 1
			if id != "storm_trumpet":
				Events.feature_used.emit(f, f, String(ONCE[id][1]), Color("e8c070"))
		return problem
	return _use(f, id)


static func _use(f: Fighter, id: String) -> String:
	match id:
		"warning_colours":  # foes close by turn on you, and their blows at anyone else land softer
			for foe in AbilityRunner.foes_within(f, PARTY_REACH):
				foe.add_effect("warned", ROUND)
				if foe.brain:
					foe.brain.taunt(f, ROUND)
		"roar":
			for foe in AbilityRunner.foes_within(f, PARTY_REACH):
				foe.commanded_by = f
				foe.add_effect("frightened", ROUND * Spells.control_share(foe))
		"heady_scent", "calming_presence":  # they hold back from attacking until someone hurts them
			for foe in AbilityRunner.foes_within(f, SCENT_REACH if id == "heady_scent" else FAR_REACH):
				foe.add_effect("calmed", ROUND * Spells.control_share(foe))
		"mind_grip":
			var foe := _foe_ahead(f, FAR_REACH)
			if foe == null:
				return "No foe in reach of your mind"
			foe.add_effect("rooted", ROUND * Spells.control_share(foe))
		"pixie_dust":  # it floats off the ground, helpless
			var foe := _foe_ahead(f, 2.2)
			if foe == null:
				return "No foe close enough to sprinkle"
			foe.add_effect("rooted", ROUND * Spells.control_share(foe))
			foe.add_effect("dropped", ROUND * Spells.control_share(foe))
		"war_howl":
			for friend in AbilityRunner.friends_within(f, PARTY_REACH):
				friend.temp_hp = maxf(friend.temp_hp, _level(f) * HeroKits.HP_SCALE)
		"chant":
			for friend in AbilityRunner.friends_within(f, PARTY_REACH):
				friend.add_effect("chant", ROUND)
		"alarm_call":
			for friend in AbilityRunner.friends_within(f, FAR_REACH):
				friend.effects.erase("sleep")
				friend.effects.erase("muddled")
				friend.add_effect("alert", ROUND)
		"field_surgeon":
			var worst: Fighter = null
			for friend in AbilityRunner.friends_within(f, BESIDE + 0.7):
				if worst == null or friend.hp / friend.max_hp < worst.hp / worst.max_hp:
					worst = friend
			if worst == null or worst.hp >= worst.max_hp and not worst.has_effect("bleed"):
				return "No one hurt beside you"
			worst.heal((3.5 + _level(f)) * HeroKits.HP_SCALE)
			worst.effects.erase("bleed")
		"storm_trumpet":
			return trumpet(f)
		"firebox":
			AbilityRunner.smoke(f)  # steam
		"shadow_step":
			if f.brightness() > BRIGHT:
				return "Too bright here to step through shadow"
			var spot := AbilityRunner._aim_spot(f, BLINK_REACH)
			if _bright_at(f, spot):
				return "Too bright there to step through shadow"
			f.global_position = spot
		"death_roll":
			for foe in AbilityRunner.foes_within(f, 2.2):
				if foe.has_effect("rooted") or Grapple.grappled(foe) and foe.held_by == f:
					foe.take_damage(7.0 * POINT * f.damage_mult * f.vigour(), f, "Rend")
					knock_down(f, foe, "ROLLED")
					return ""
			return "Nothing in your jaws to roll"
		"darkfire":
			var foe := _foe_ahead(f, FAR_REACH)
			if foe == null:
				return "No foe in sight to wreathe"
			if Spells.ready_dice(f) < 1:
				return "No mana die Ready for Darkfire"
			Spells._spell = "Darkfire"
			Spells.spend(f, 1)
			Spells._spell = ""
			foe.add_effect("exposed", ROUND)
			Events.feature_used.emit(f, foe, "DARKFIRE", Color("8a5ad9"))
		"cloud_of_darkness":  # foes in it can't see out, and those outside lose you
			for foe in AbilityRunner.foes_within(f, 2.5):
				foe.add_effect("blinded", ROUND * Spells.control_share(foe))
			AbilityRunner._drop_pursuit(f, f)
			Events.feature_used.emit(f, f, "CLOUD OF DARKNESS", Color("5a4a7a"))
		"echo_voice":
			Events.noise.emit(AbilityRunner._aim_spot(f, FAR_REACH), 12.0, null)
			Events.feature_used.emit(f, f, "ECHO VOICE", Color("c8c0a8"))
		"mirage":
			if int(f.spent.get("mirage", 0)) >= _level(f):
				return "No Mirage left until you camp"
			f.spent["mirage"] = int(f.spent.get("mirage", 0)) + 1
			_mirage(f)
			for foe in AbilityRunner.foes_within(f, 40.0):
				if foe.brain and foe.target == f:
					foe.brain.lose_track_of(f)  # it goes after the decoy
			Events.feature_used.emit(f, f, "MIRAGE", Color("e8c070"))
		"raptor_pounce":
			var foe := _foe_ahead(f, POUNCE_REACH + 1.0)
			var to := foe.global_position if foe else AbilityRunner._aim_spot(f, POUNCE_REACH)
			var gap := to - f.global_position
			gap.y = 0.0
			f.global_position += gap.normalized() * maxf(gap.length() - 1.0, 0.0)
			if foe:  # the bite and the blow
				var bite := (3.5 + float(f.data.get("con_value", 0))) * POINT * f.damage_mult * f.vigour()
				var blow := (3.5 + maxf(float(f.data.get("str_value", 0)), float(f.data.get("dex_value", 0)))) * POINT * f.damage_mult * f.vigour()
				foe.take_damage(bite, f, "Rend")
				foe.take_damage(blow, f, "Rend")
				foe.stagger(0.4)
			Events.feature_used.emit(f, foe if foe else f, "RAPTOR POUNCE", Color("e8c070"))
		"shell":
			if f.has_effect("shell"):
				f.effects.erase("shell")
			else:
				f.add_effect("shell", INF)
				Events.feature_used.emit(f, f, "SHELL", Color("9fc08a"))
		"prismatic":
			if f.has_effect("prismatic"):
				f.effects.erase("prismatic")
			else:
				f.add_effect("prismatic", INF)
		"eat_honey":
			if not f.spent.has("honey"):
				return "No honey until you camp"
			f.spent.erase("honey")
			f.heal((3.5 + _level(f)) * HeroKits.HP_SCALE)
			Events.feature_used.emit(f, f, "HONEY", Color("e8c070"))
	return ""


## The foe they're locked onto, if it's near enough, or the nearest one in front of them.
static func _foe_ahead(f: Fighter, reach: float) -> Fighter:
	if is_instance_valid(f.target) and f.target.is_up() and f.is_hostile_to(f.target) and f.flat_distance(f.target) <= reach:
		return f.target
	var best: Fighter = null
	for foe in AbilityRunner.foes_within(f, reach):
		if f.forward().dot(f.global_position.direction_to(foe.global_position)) > 0.3 \
				and (best == null or f.flat_distance(foe) < f.flat_distance(best)):
			best = foe
	return best


## Is this spot in Bright Light, by the torches on the walls?
static func _bright_at(f: Fighter, spot: Vector3) -> bool:
	for torch: Torch in f.get_tree().get_nodes_in_group("torches"):
		if torch.lit and 1.0 - torch.global_position.distance_to(spot + Vector3.UP) / 8.0 > BRIGHT:
			return true
	return false


# --- Batch 3: camp, road, town and parley ---

## The Sanctuary Human's masks: the name, and the skill it trains (or makes Adept).
const MASKS := {"iron": ["Mask of Iron", "STR (Athletics)"], "shadows": ["Mask of Shadows", "DEX (Stealth)"],
	"silver": ["Mask of Silver", "CHA (Oration)"]}

## The Painted Elf's Lingering Essence: how Mirage changes until the next camp.
const ESSENCES := {
	"desert": ["Desert", "After a Mirage your weapon burns: each blow for 6 s does 1d6 Heat more."],
	"mountain": ["Mountain", "Where you arrive, foes beside you take 1d8 Crush and are knocked down."],
	"storm": ["Storm", "Where you left, lightning: foes within 10 ft take 1d6 Shock, and again 3 s later."],
	"swiftcurrent": ["Swiftcurrent", "No blink: you rush like a river through foes, half as far again, and strike each you pass."],
	"windwalker": ["Windwalker", "Mirage reaches twice as far, and you take no harm from a fall for 6 s after."],
}

const CHARM_COST := 5                ## Warding Charm: coin for the materials
const SUPPLIES_SLOW := 5             ## Slow Metabolism: all a Wasteland Goblin eats
const GLUTTON_EATS := 2              ## Glutton: more
const SUNLIT_SAVES := 2              ## Photosynthesis: less after a day in the sun
const BORDERLANDER := 10.0           ## Borderlander: a parley starts this much friendlier
const VELVET_GLOVE := 0.2            ## Velvet Glove: a better chance to cow a pack that has lost one
const STORM_REACH := 3.0
const SWIFT_REACH := 13.5            ## Swiftcurrent: triple a 15-ft speed


## A trait on a party member's data, for the road and town (no fighter needed).
static func trait_in(data: Dictionary, name: String) -> bool:
	return name in data.get("traits", [])


## Mirage, as the Lingering Essence changes it.
static func _mirage(f: Fighter) -> void:
	var essence := String(f.data.get("essence", "desert"))
	var from := f.global_position
	var point := POINT * f.damage_mult * f.vigour()
	match essence:
		"swiftcurrent":
			var to := AbilityRunner._aim_spot(f, SWIFT_REACH)
			var swing := Attack.from_weapon(f.weapon, Dir.TOP, false)
			var type := Weapons.type_for(f.weapon, Dir.TOP)
			for foe in AbilityRunner.foes_within(f, SWIFT_REACH + 1.0):
				var along := Geometry3D.get_closest_point_to_segment(foe.global_position, from, to)
				if Vector2(along.x - foe.global_position.x, along.z - foe.global_position.z).length() <= 1.0:
					foe.take_damage(swing.damage * f.damage_mult * f.vigour(), f, type)
			f.global_position = to
		"windwalker":
			f.global_position = AbilityRunner._aim_spot(f, BLINK_REACH * 2.0)
			f.add_effect("windwalk", ROUND)
		_:
			f.global_position = AbilityRunner._aim_spot(f, BLINK_REACH)
	match essence:
		"desert":
			f.add_effect("desert_fire", ROUND)
		"mountain":
			for foe in AbilityRunner.foes_within(f, BESIDE):
				foe.take_magic(4.5 * point, f, "Crush")
				knock_down(f, foe, "MOUNTAIN")
		"storm":
			_storm(f, from, 3.5 * point)
			f.get_tree().create_timer(ROUND * 0.5, false).timeout.connect(func() -> void:
				if is_instance_valid(f):
					_storm(f, from, 3.5 * point))


static func _storm(f: Fighter, at: Vector3, hurt: float) -> void:
	for foe: Fighter in f.get_tree().get_nodes_in_group("fighters"):
		if foe.is_up() and f.is_hostile_to(foe) and Vector2(foe.global_position.x - at.x, foe.global_position.z - at.z).length() <= STORM_REACH:
			foe.take_damage(hurt, f, "Shock")


## Snatch: a hand in the pocket of a person who swings at you, or at a friend beside you.
static func _snatch(source: Fighter, victim: Fighter) -> void:
	var race := String(source.data.get("race", ""))
	if race in Enemies.SPEECHLESS or race in Spells.UNHOLY or race == "nemesis":
		return  # beasts, the undead and the hunter have no pockets
	for other: Fighter in victim.get_tree().get_nodes_in_group("fighters"):
		if other.faction == victim.faction and other.is_up() and has(other, "Snatch") and other.flat_distance(victim) <= BESIDE \
				and not other.spent.has("snatch"):
			other.spent["snatch"] = 1
			var coins := other.rng.randi_range(1, 6)
			Run.coins += coins
			Events.feature_used.emit(other, source, "SNATCHED %d COIN" % coins, Color("e8c070"))
			return


## Camp Supplies one hero eats tonight. each: what everyone eats; sunlit: the day had a daylight leg.
static func eats(data: Dictionary, each: int, sunlit: bool) -> int:
	var out := each
	if trait_in(data, "Slow Metabolism"):
		out = mini(out, SUPPLIES_SLOW)
	if trait_in(data, "Glutton"):
		out += GLUTTON_EATS
	if sunlit and trait_in(data, "Photosynthesis"):
		out -= SUNLIT_SAVES
	return maxi(out, 0)


## Counsel: another hero's CHA or WIS test with a Sagax's word in their ear, once between camps.
## Spent when it's given: to look without spending, ask counsellor.
static func counsel(who: int, skill: String) -> bool:
	var giver := counsellor(who, skill)
	if giver < 0:
		return false
	var member: Dictionary = Run.party[giver]
	member.spent["counsel"] = 1
	Events.say("%s counsels %s." % [member.data.name, Run.party[who].data.name], Color("e8c070"))
	return true


## Who would counsel this hero's test now (a Sagax with it unspent), or -1. Spends nothing.
static func counsellor(who: int, skill: String) -> int:
	if not (skill.begins_with("CHA") or skill.begins_with("WIS")):
		return -1
	for i in Run.party.size():
		var member: Dictionary = Run.party[i]
		if i != who and member.get("alive", true) and trait_in(member.data, "Counsel") and not member.spent.has("counsel"):
			return i
	return -1


## Seize the Day: a failed test rolled again, once between camps.
static func seize_the_day(who: int) -> bool:
	var member: Dictionary = Run.party[who]
	if not trait_in(member.data, "Seize the Day") or member.spent.has("seize_the_day"):
		return false
	member.spent["seize_the_day"] = 1
	return true


## What checks mark on the party member (`Run.party[i].spent`) rather than the hero: kept when a place hands
## the hero's `spent` back (`NodeLevel`).
const MEMBER_MARKS: Array[String] = ["counsel", "seize_the_day", "honey"]


## Someone in the party has this trait (the road's traits).
static func party_has(name: String) -> bool:
	return Run.party.any(func(m: Dictionary) -> bool: return m.get("alive", true) and trait_in(m.data, name))


## The camp choices a hero has: [{field, title, options: [[value, label, about]]}]. Run.party[i].
static func camp_choices(i: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var data: Dictionary = Run.party[i].data
	var others: Array = []
	for member: Dictionary in Run.party:
		if member.get("alive", true) and member.data.name != data.name:
			others.append(String(member.data.name))
	if trait_in(data, "Many Masks"):
		var masks: Array = []
		for id: String in MASKS:
			masks.append([id, MASKS[id][0], "Trained in %s while you wear it, or Adept if you already are." % MASKS[id][1]])
		out.append({"field": "mask", "title": "Mask", "options": masks})
	if trait_in(data, "Lingering Essence"):
		var essences: Array = []
		for id: String in ESSENCES:
			essences.append([id, ESSENCES[id][0], ESSENCES[id][1]])
		out.append({"field": "essence", "title": "Essence", "options": essences})
	if trait_in(data, "Sworn") and not others.is_empty():
		out.append({"field": "sworn", "title": "Sworn to", "options": others.map(func(n: String) -> Array:
			return [n, n, "Side by side, you and %s shake off fear: it lasts a quarter less, and the Howl's dread too." % n])})
	if trait_in(data, "Grove Rites") and String(data.get("sheet", {}).get("grove", "")).is_empty():
		out.append({"field": "grove", "title": "Grove Rites", "options": Rituals.GROVE_SOURCES.map(func(s: String) -> Array:
			return [s, s, "Every level 1 %s ritual, for good: %s." % [s, ", ".join(Rituals.DATA.keys().filter(func(id: String) -> bool:
				return s in Rituals.DATA[id].sources and int(Rituals.DATA[id].level) == 1).map(Rituals.ritual_name))]])})
	if trait_in(data, "Warding Charm"):
		var friends := others.duplicate()
		friends.push_front(String(data.name))
		out.append({"field": "charms", "title": "Warding Charm", "options": friends.map(func(n: String) -> Array:
			return [n, n, "A charm for %s: +1 Defence while you live. It costs %d coin in materials. You keep %d at a time." % [n, CHARM_COST, charms_allowed(int(data.get("level", 1)))]])})
	return out


static func charms_allowed(level: int) -> int:
	return 1 + floori(level / 5.0)


## Make a camp choice: false if it can't be paid for.
static func take_camp_choice(i: int, field: String, value: String, heroes: Array) -> bool:
	var sheet := CharacterSheet.from_dict(Run.party[i].data.sheet)
	match field:
		"mask":
			sheet.mask = value
		"essence":
			sheet.essence = value
		"sworn":
			sheet.sworn = value
		"grove":
			if sheet.grove.is_empty():
				sheet.grove = value  # Grove Rites: chosen once
		"charms":
			if value in sheet.charms:
				return true
			if Run.coins < CHARM_COST:
				return false
			Run.coins -= CHARM_COST
			sheet.charms.append(value)
			while sheet.charms.size() > charms_allowed(sheet.level):
				sheet.charms.remove_at(0)  # the oldest crumbles
	refit(i, sheet, heroes)
	return true


# --- Camp ---

## A long rest: each Wasteland Goblin's mutation changes. After a chosen one it's rolled; after a
## rolled one they choose (the camp menu offers it, `mutation_owed`), and if they never do, they've
## chosen to keep it and the next is rolled. heroes: the fighters in front of you, if any.
static func rested(heroes: Array) -> Array[String]:
	var said: Array[String] = []
	for i in Run.party.size():
		var member: Dictionary = Run.party[i]
		if not member.get("alive", true):
			continue
		var here: Fighter = heroes[i] if i < heroes.size() and is_instance_valid(heroes[i]) else null
		if trait_in(member.data, "Glutton") and here:
			here.temp_hp = maxf(here.temp_hp, int(member.data.get("level", 1)) * HeroKits.HP_SCALE)  # a full meal
		if trait_in(member.data, "Honey-Keeper"):
			if Run.journey != null and Run.journey.supplies > 0:
				Run.journey.supplies -= 1
			member.spent["honey"] = 1
			if here:
				here.spent["honey"] = 1
			said.append("%s puts up a pot of honey." % member.data.name)
		var sheet: Dictionary = member.data.get("sheet", {})
		if not member.get("alive", true) or not "Beneficial Mutation" in names_of(String(sheet.get("heritage", "")), String(sheet.get("hybrid", ""))):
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
		if Run.party[i].get("alive", true) and "Natural Adaptation" in names_of(String(sheet.get("heritage", "")), String(sheet.get("hybrid", ""))) \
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
