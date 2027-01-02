class_name HeroKits
## Where the tabletop meets the duels: which classes can enter the dungeon so far, what they
## carry, and how a CharacterSheet becomes the numbers a Fighter runs on.

const HP_SCALE := 8.0             ## one tabletop hit point is this much health in a duel
const ARMOUR_PER_DEFENSE := 0.015 ## each point of average Defense bonus turns this share of a hit
const DAMAGE_PER_VALUE := 0.05    ## each point of the attacking attribute's Mod Value
const SOLDIER_PER_POINT := 0.05   ## Professional Soldier: each point of the Superiority Die on a blow
const PARTY_SIZE := 4
const AWARE: Array[int] = [0, 2, 3, 5]  ## PER (Awareness) by tier: points of PER more for spotting traps and hidden doors

## body: the entry in Characters that supplies the weapon, abilities and AI.
## gear: Simple items from the class's own catalogue. attack: attribute behind the blows.
## wants: where a random character puts its points.
const KITS := {
	"Paladin": {"body": "warrior", "attack": "STR", "wants": ["STR", "CON", "ATT"],
		"gear": ["Splint", "Heater Shield", "Arming Sword", "Javelin", "Oath Tabard"]},
	"Fighter": {"body": "warrior", "attack": "STR", "wants": ["STR", "CON", "DEX"],
		"gear": ["Bronze Cuirass", "Clipeus", "Spatha"]},
	"Cleric": {"body": "cleric", "attack": "STR", "wants": ["ATT", "CON", "STR", "ESS"],
		"gear": ["Ringmail", "Round Shield", "Mace", "Basic Holy Symbol", "Healer's Satchel"]},
	"Rogue": {"body": "scout", "attack": "DEX", "wants": ["DEX", "PER", "CON"],
		"gear": ["Shortsword", "Dagger", "Dagger", "Leather Jack", "Thieves' Tools", "Smoke Pellet", "Caltrops"]},
	"Ranger": {"body": "ranger", "attack": "PER", "wants": ["PER", "DEX", "CON"],
		"gear": ["Shortbow", "Arrow quiver", "Shortsword", "Studded Jerkin", "Hunting Knife", "Snare Kit"]},
	"Wizard": {"body": "mage", "attack": "WIS", "wants": ["WIS", "ESS", "CON"],
		"gear": ["Quarterstaff", "Yew Wand", "Light Crossbow", "Bolt case"]},
}

## The four from the examples of play. They fill the empty places in a party.
const COMPANIONS: Array[Dictionary] = [
	{"name": "Hrodna", "heritage": "Moonlit Ursus", "origin": "Acolyte", "job": "Cleric",
		"spent": {"STR": 2, "DEX": 2, "CON": 3, "ATT": 6, "ESS": 2}, "picks": ["INT (Medicine)", "CON (Endurance)"],
		"language": "Gladespeech", "primary": "Jade", "secondary": "Rose", "faction": "The Hearthroot Granges"},
	{"name": "Tamsin Holt", "heritage": "Ironheart", "origin": "Legionnaire", "job": "Paladin",
		"spent": {"STR": 3, "CON": 1, "CHA": 2, "ATT": 4}, "picks": ["PER (Insight)", "ATT (Divinity)"],
		"language": "Zoetic", "primary": "Gold", "secondary": "White", "faction": "The Hearthroot Granges"},
	{"name": "Mott", "heritage": "Wasteland Goblin", "origin": "Smuggler", "job": "Rogue",
		"spent": {"STR": 2, "DEX": 4, "CON": 4, "INT": 1, "PER": 4, "CHA": 2, "ATT": 1, "WIS": 2},
		"picks": ["DEX (Stealth)", "DEX (Agility)", "PER (Awareness)", "INT (Use Magic Device)"],
		"language": "Wastespeak", "primary": "Black", "secondary": "Gold", "faction": "The Saltway Company"},
	{"name": "Ysolde Vane", "heritage": "Amber Elf", "origin": "Scholar", "job": "Wizard",
		"spent": {"CON": 3, "ESS": 4, "WIS": 8}, "picks": ["INT (Use Magic Device)", "WIS (Arcana)", "PER (Awareness)"],
		"language": "Amberwood", "primary": "Indigo", "secondary": "Teal", "faction": "The Saltway Company"},
]

const NAMES: Array[String] = ["Aldric", "Bryn", "Corvane", "Dessa", "Edda", "Faolan", "Greta", "Halvard", "Ilse", "Joren",
	"Kestrel", "Lorn", "Maren", "Nettle", "Osric", "Petra", "Quill", "Runa", "Sorrel", "Tovin", "Una", "Vesper", "Wren", "Yarrow"]

## Placeholder skin and build per lineage, until there is art.
const LOOKS := {
	"Anahar": {"skin": Color("a58a6a"), "scale": 0.95},
	"Arkimyd": {"skin": Color("2f3140"), "scale": 0.96},
	"Automus": {"skin": Color("7c8087"), "bulk": 1.15},
	"Dryad": {"skin": Color("5f7d4a"), "bulk": 0.95},
	"Dwarf": {"skin": Color("b98d6f"), "scale": 0.88, "bulk": 1.25},
	"Elf": {"skin": Color("d0ab86"), "scale": 1.02, "bulk": 0.88, "ears": true},
	"Elirzi": {"skin": Color("8f9bb0"), "bulk": 0.85},
	"Fey": {"skin": Color("c4a3c0"), "scale": 0.86, "bulk": 0.8, "ears": true},
	"Goblin": {"skin": Color("6f8443"), "bulk": 0.85, "ears": true},
	"Human": {"skin": Color("b98d6f")},
	"Kanid": {"skin": Color("7a6248"), "bulk": 1.05},
	"Mastodon": {"skin": Color("7d7470"), "scale": 1.15, "bulk": 1.4},
	"Meta-Human": {"skin": Color("8d6b4c"), "bulk": 1.05},
	"Monyi": {"skin": Color("4a4a3a"), "bulk": 0.9},
	"Nijidi": {"skin": Color("a87f4e"), "scale": 1.0, "bulk": 0.92},
	"Okeanis": {"skin": Color("4f7288"), "bulk": 1.05},
	"Orc": {"skin": Color("6d7f5c"), "scale": 1.08, "bulk": 1.25, "tusks": true},
	"Raask": {"skin": Color("4f7a62"), "scale": 1.0, "bulk": 1.0},
	"Rodentai": {"skin": Color("9a8672"), "scale": 0.85, "bulk": 0.85},
	"Sliverkin": {"skin": Color("7fa3ad"), "bulk": 1.05},
	"Tarragon": {"skin": Color("7d4a35"), "scale": 1.05, "bulk": 1.2},
	"Troll": {"skin": Color("5d7065"), "scale": 1.15, "bulk": 1.35},
	"Ursus": {"skin": Color("5a4536"), "scale": 1.15, "bulk": 1.4},
	"Vifaru": {"skin": Color("71685d"), "scale": 1.1, "bulk": 1.35},
	"Zohis": {"skin": Color("6a5f8a"), "bulk": 0.92},
}
const SMALL := 0.8                ## the tallest a Small heritage gets, whatever its lineage

## Seconds on your feet after your health runs out: see Fighter.take_damage(). The longest you have counts.
const LAST_STAND := {}                        ## by class: none now. The Fighter's Last Stand heals instead.
const LINEAGE_STAND := {"Orc": 5.0}           ## Relentless, by lineage


const LEVEL := 1                  ## the only one there is so far
const TRAINED := 2                ## a Trained proficiency's flat value

## Level 1 class features, in duel numbers. Fighter.feature() reads them; what they do is in class_features.gd.
## Dice become their average, and tabletop points become health like everything else.
const FEATURES := {
	"Paladin": {"challenge": (3 + LEVEL) * HP_SCALE, "lay_on_hands": 5 * LEVEL * HP_SCALE},
	"Fighter": {"battle_stamina": LEVEL * HP_SCALE},
	"Cleric": {"divine_healer": TRAINED * HP_SCALE},
	"Rogue": {"sneak_attack": 3.5 * HP_SCALE},
	"Ranger": {"quarry": 2.5 * HP_SCALE},
	"Wizard": {"arcane_recovery": 1.0},
}
const SCHOLAR := 0.5              ## Wizard: what disarming a glyph takes
## Rogue Sneak Attack dice, Ranger Quarry Die and so on, by level: the class tables, from level 1 to 5.
const SNEAK_DICE := [1, 1, 2, 2, 3]
## The level each class's Arsenal or Armory turns Adept, opening Advanced gear.
const ADEPT_AT := {
	"Fighter": {"arsenal": 3, "armory": 3},
	"Paladin": {"arsenal": 3, "armory": 3},
	"Ranger": {"arsenal": 3, "armory": 3},
	"Rogue": {"arsenal": 3},
}


## A hero's features at their level: FEATURES is level 1.
static func features(sheet: CharacterSheet) -> Dictionary:
	var level := sheet.level
	var out: Dictionary = FEATURES[sheet.job].duplicate()
	match sheet.job:
		"Paladin":
			out.merge(paladin_features(sheet), true)
		"Fighter":
			out.merge(fighter_features(sheet), true)
		"Cleric":
			out.merge(cleric_features(sheet), true)
		"Rogue":
			out.merge(rogue_features(sheet), true)
		"Ranger":
			out.merge(ranger_features(sheet), true)
		"Wizard":
			out.merge(wizard_features(sheet), true)
	return out


## The Fighter's numbers in a duel. The Superiority Die is its average: a d4, a d6 at level 5.
static func fighter_features(sheet: CharacterSheet) -> Dictionary:
	var level := sheet.level
	var die := (2.5 if level < 5 else 3.5) * HP_SCALE
	# The Warmonger's Combat Supremacy: feats add the die twice. A War Die is always one.
	var superiority := die * (2.0 if sheet.subclass == "Warmonger" and level >= 5 else 1.0)
	var con := sheet.value("CON")
	var con_die := (absi(con) * 2 + 1) / 2.0 * signf(con) if con != 0 else 0.0
	var out := {
		"battle_stamina": level * HP_SCALE,
		"superiority": superiority,
		# Last Stand: a Hit Die's average and CON, once a camp; at level 5, once for every Hit Die.
		"rally": (int(sheet.calling().hit_die) / 2.0 + 0.5 + con) * HP_SCALE,
		"rally_uses": 1.0 if level < 5 else float(level),
		"crushing": superiority + con_die * HP_SCALE,
		"unstoppable": (2.0 * level + superiority / HP_SCALE + con) * HP_SCALE,
	}
	if level >= 2:
		out.action_surge = 1.0
	if level >= 5:
		out.multi_attack = 1.0
	if sheet.calling_choice == "Ironclad Protector":
		out.dr = (1.0 if level < 5 else 3.0) * HP_SCALE
	match sheet.subclass:
		"Warmonger":
			out.war_dice = float(Feats.WAR_DICE[level - 1])
			out.war_die = die
			if level >= 5:
				out.turn_tide = 1.0
		"Champion":
			out.champion = 1.0
			if level >= 5:
				out.survivor = maxf(3.5 + con, 1.0) * HP_SCALE  # 1d6 + CON
		"Guardian":
			out.guardian = 1.0
			out.interpose = 1.0
			out.hold_line = 1.0
			if level >= 5:
				out.unbroken = 1.0
		"Exalted":
			out.exalted = 1.0
			out.herald = 1.0
			if level >= 5:
				out.ascendant = 1.0
		"Kensei":
			out.kensei = 1.0
			out.agile_parry = 1.0
			if level >= 5:
				out.one_with_blade = 1.0
	return out


## The Paladin's numbers in a duel, and the Avenger's.
static func paladin_features(sheet: CharacterSheet) -> Dictionary:
	var level := sheet.level
	var out := {"challenge": (3 + level) * HP_SCALE, "lay_on_hands": 5 * level * HP_SCALE}
	if level >= 2:
		out.smite_dice = float(Spells.table("Paladin", "level", level))
	if level >= 5:
		out.multi_attack = 1.0
		out.aura = maxi(sheet.value("ATT"), 1) * Spells.AURA_PER
	match sheet.calling_choice:
		"Avenger":
			out.enmity = 1.0
			out.pursuing = 1.0
			if level >= 4:
				out.retribution = Spells.SMITE_DIE * HP_SCALE
		"Glory":
			out.peerless = 1.0
			out.glorious = (5.0 + level) * HP_SCALE  # Glorious Deeds: 2d4 + level, shared
			if level >= 4:
				out.alacrity = Oaths.ALACRITY
		"Aegis":
			out.interpose = 1.0  # the Guardian's Interpose
			out.aegis = 1.0
			if level >= 4:
				out.bulwark = (4.5 + level) * HP_SCALE  # Unbreakable Bulwark: 1d8 + level
		"Virtue":
			out.sacred_weapon = maxi(sheet.value("ATT"), 1) * Oaths.SACRED_PER
			out.rebuke = 1.0
			out.emissary = 1.0
			if level >= 4:
				out.devotion = 5.0 * HP_SCALE
		"Blade":
			out.superiority = (2.5 if level < 5 else 3.5) * HP_SCALE
			out.techniques = float(maxi(sheet.value("ATT"), 0) + 1)
			out.blade_riposte = 1.0
			out.sacred_edge = 1.0
			if level >= 4:
				out.blade_saint = 1.0
	return out


## The Cleric's numbers in a duel, and the Hearth's.
static func cleric_features(sheet: CharacterSheet) -> Dictionary:
	var level := sheet.level
	var out := {"divine_healer": (TRAINED if level < 5 else 3.5) * HP_SCALE}  # Source Adept at 5
	if level >= 2:
		out.channel = float(Spells.CHANNEL_USES[level - 1])
		out.warmth = (7.0 + level) * HP_SCALE  # Warmth of Home: 2d6 + level
	if level >= 3:
		out.sacred_strike = 3.5 * HP_SCALE
	if level >= 5:
		out.destroys = 1.0
	var att := float(maxi(sheet.value("ATT"), 1))
	match sheet.calling_choice:
		"Hearth":
			out.keeper = 1.0
			if level >= 4:
				out.hearthguard = 1.0
		"Life":
			out.disciple = 1.0
			out.preserve = 5.0 * level * HP_SCALE
			if level >= 4:
				out.blessed_healer = 1.0
		"War":
			out.war_priest = att
			if level >= 4:
				out.war_blessing = 1.0
		"Solar":
			out.warding_flare = att
			out.radiance = (11.0 + level) * HP_SCALE  # 2d10 + level
			if level >= 4:
				out.sunlit = maxi(sheet.value("ATT"), 0) * HP_SCALE
		"Forge":
			if level >= 4:
				out.forge_soul = 2.0 * HP_SCALE
	return out


## The Rogue's numbers in a duel, and the Thief's. Exploit Dice are rolled, not averaged.
static func rogue_features(sheet: CharacterSheet) -> Dictionary:
	var level := sheet.level
	var out := {"sneak_attack": 3.5 * SNEAK_DICE[level - 1] * HP_SCALE,
		"exploit_dice": float(Exploits.DICE[level - 1]), "exploit_sides": float(Exploits.SIDES[level - 1])}
	if level >= 3:
		out.uncanny = 1.0
	if level >= 5:
		out.evasion = 1.0
	match sheet.calling_choice:
		"Thief":
			out.fast_hands = Exploits.FAST_HANDS
			if level >= 4:
				out.supreme_sneak = Exploits.SNEAKY
		"Assassin":
			out.assassinate = 1.0
			if level >= 4:
				out.killing_blow = 1.0
		"Scout":
			out.skirmisher = 1.0
			if level >= 4:
				out.mobility = RoguePaths.MOBILITY
		"Chirurgeon":
			out.field_medic = 1.0
			out.anatomy = 1.0
			if level >= 4:
				out.vivisection = 1.0
		"Saboteur":
			out.charges = float(maxi(sheet.value("INT"), 1))
			if level >= 4:
				out.wrecker = 1.0
	return out


## A Rogue's buttons: the first two strike Exploits on X and Y; Cunning Action, the other Exploits
## that need a button, then what's in the pack to throw or scatter. kit: Exploits.kit_buttons().
static func rogue_moves(sheet: CharacterSheet, kit: Array[String], main: Variant = null) -> Dictionary:
	var strikes: Array[String] = []
	var others: Array[String] = []
	if sheet.level >= 2:
		others.append("cunning_action")
	if sheet.calling_choice == "Saboteur":
		others.append("throw_charge")  # Demolitionist
	for id in sheet.exploits:
		match String(Exploits.ROGUE[id].kind):
			"strike":
				strikes.append(id)
			"ability":
				others.append(id)
	others.append_array(strikes.slice(2))
	others.append_array(kit)
	return lay_out(sheet, _with_gear(sheet, {"specials": strikes.slice(0, 2), "abilities": others}, main))


## The Ranger's numbers in a duel, and the Monster Slayer's.
static func ranger_features(sheet: CharacterSheet) -> Dictionary:
	var level := sheet.level
	var out := {"quarry": (2.5 if level < 5 else 3.5) * HP_SCALE}  # the Quarry Die: d4, then d6
	if level >= 3:
		out.primeval = 1.0
	if level >= 5:
		out.multi_attack = 1.0
	if level < RangerPaths.SUBCLASS_AT:
		return out
	match sheet.calling_choice:
		"Monster Slayer":
			out.slayer = 1.0
			if level >= 4:
				out.supernatural_defense = 1.0
		"Hunter":
			out.hunters_eye = 1.0
			if level >= 4:
				var tactic: String = {"Escape the Horde": "escape_horde", "Steel Will": "steel_will", "Hard to Pin": "hard_to_pin"}.get(sheet.tactic, "")
				if not tactic.is_empty():
					out[tactic] = 1.0
		"Stargazer":
			out.starlit = 1.0
			match sheet.constellation:
				"The Archer":
					out.archer = RangerPaths.ARCHER * HP_SCALE
				"The Chalice":
					out.chalice = 1.0
				"The Lantern":
					out.lantern_star = 1.0
		"Witch Hunter":
			out.witch_sense = 1.0
			if level >= 4:
				out.spellbreaker = 1.0
		"Bounty Hunter":
			out.bring_in = 1.0
			if level >= 4:
				out.no_escape = 1.0
				out.pursuing = 1.0  # a dodge toward the quarry goes twice as far, as the Avenger's
		"Master of Hounds":
			out.hounds = 1.0  # the beast itself is Beasts', from the sheet
			if level >= 4:
				out.coordinated = 1.0
	return out


## The Wizard's numbers in a duel, and the Evoker's.
static func wizard_features(sheet: CharacterSheet) -> Dictionary:
	var level := sheet.level
	var out := {"arcane_recovery": 1.0 if level < 5 else 2.0}
	if level >= 2:
		out.scholar = 1.0
	if level >= 5:
		out.source_adept = 1.0
	if level < ArcanePaths.SUBCLASS_AT:
		return out
	var wis := sheet.value("WIS")
	match sheet.calling_choice:
		"Evoker":
			out.sculpt = 1.0
			out.potent = 1.0
			if level >= 5:
				out.overcharge = 1.0
		"Abjurer":
			out.arcane_ward = maxf(2.0 * level + wis, 1.0) * HP_SCALE
			if level >= 5:
				out.projected_ward = 1.0
		"Bladesinger":
			out.bladesong = float(maxi(wis, 1))
			out.song_defense = wis + 0.5 if wis > 0 else 0.0  # the WIS die, on average
			if level >= 5:
				out.song_strike = 1.0
	return out


## Buttons for anyone who casts: the Paladin's, the Cleric's, the Ranger's or the Wizard's. Every
## caster's cantrips share Y (LB + Y loads the next), in `cantrips`; X and the bar are the class's.
static func caster_moves(sheet: CharacterSheet, main: Variant = null) -> Dictionary:
	var moves: Dictionary
	match sheet.job:
		"Paladin":
			moves = paladin_moves(sheet)
		"Ranger":
			moves = ranger_moves(sheet)
		"Wizard":
			moves = wizard_moves(sheet)
		_:
			moves = cleric_moves(sheet)
	moves.cantrips = cantrips_of(sheet)
	return lay_out(sheet, _with_gear(sheet, moves, main))


## Moves the weapon in hand gives: Ready to shoot a Ranged one, Throw for a Thrown one.
## main: its name, or null for the kit's own.
static func gear_moves(sheet: CharacterSheet, main: Variant = null) -> Array[String]:
	var named := String(kit_hands(sheet).main) if main == null else String(main)
	var e := Catalog.entry(named, sheet.job)
	var out: Array[String] = []
	if sheet.job != "Wizard" and Catalog.has_quality(e, "Ranged"):
		out.append(Thrown.ready_move(e))
	if Catalog.has_quality(e, "Thrown"):
		out.append("throw_weapon")
	if sheet.has_talent("chef"):
		out.append("eat_treat")  # not gear, but a button the same way
	out.append_array(Heritage.moves(sheet))  # breath, claws, horn, a mutation's
	if sheet.skill_tier(Spells.REFRESH) > 0:
		out.append("steady_ally")  # Trained in Refresh, with or without mana of their own
	if sheet.skill_tier(RoomReading.SKILL) > 0:
		out.append("read_room")  # Trained in Dungeoneering
	if sheet.skill_tier(Nerve.WORD) > 0:
		out.append("stern_word")  # Trained in Poise
	out.append("trick")  # everyone's (Prestidigitation); on the bar by itself only for the Trained (lay_out)
	out.append("grapple")  # everyone's; on the bar by itself only for a grappler (lay_out)
	out.append("drink")  # everyone's; on the bar by itself while there's a potion in the pack (buttons)
	return out


static func _with_gear(sheet: CharacterSheet, moves: Dictionary, main: Variant) -> Dictionary:
	var known: Array = Array(moves.specials) + Array(moves.abilities)
	var abilities: Array = Array(moves.abilities).duplicate()
	for id in gear_moves(sheet, main):
		if id in Thrown.READY and known.any(func(k: String) -> bool: return k in Thrown.READY):
			continue  # the class's own Ready Bow or Crossbow does it
		if id == "throw_weapon" and "throw_dagger" in known and String(main if main != null else kit_hands(sheet).main) == "Dagger":
			continue  # the Rogue's own Throw Dagger
		abilities.append(id)
	var out := moves.duplicate()
	out.abilities = abilities
	return out


## A hero's buttons for what's in their pack now: the weapon in hand, and a Rogue's kit.
static func buttons(sheet: CharacterSheet, pack: Backpack) -> Dictionary:
	var main: Variant = pack.in_slot("main") if pack else null
	var out := {}
	if sheet.job == "Fighter":
		out = fighter_moves(sheet, main)
	elif sheet.job == "Rogue":
		out = rogue_moves(sheet, Exploits.kit_buttons(pack) if pack else Exploits.kit_names(sheet.gear()), main)
	elif Spells.casts_spells(sheet.job):
		out = caster_moves(sheet, main)
	if not out.is_empty() and pack:
		_from_pack(out, pack)
	return out


## What the pack gives a button while it's in there, if no button has it yet: Drink for a potion, and Smoke
## Pellet for a hero who isn't a Rogue (a Rogue's kit is their own). It takes the first empty button.
static func _from_pack(moves: Dictionary, pack: Backpack) -> void:
	var items := pack.items()
	var wanted: Array[String] = []
	if items.any(func(i: Dictionary) -> bool: return Alchemy.drinkable(i) and not Alchemy.spoiled(i)):
		wanted.append("drink")
	if items.any(func(i: Dictionary) -> bool: return i.get("name", "") == "Smoke Pellet") and not "smoke_pellet" in moves.specials + moves.abilities:
		wanted.append("smoke_pellet")
	var bar: Array[String] = []
	bar.assign(moves.abilities)
	for id in wanted:
		if id in moves.specials or id in bar:
			continue
		var gap := bar.find("")
		if gap >= 0:
			bar[gap] = id
		elif bar.size() < BAR:
			bar.append(id)
		else:
			continue
		var book: Array = Array(moves.get("book", [])).filter(func(b: String) -> bool: return b != id)
		moves.book = book
	moves.abilities = bar


const BAR := 8                      ## the D-Pad's four, and four more with LB


## The buttons a hero's moves sit on: the class's own layout, or the one set at a rest
## (CharacterSheet.layout). A caster's Y is their cantrips. A move learned since the layout was
## set takes the first empty button; one forgotten leaves its button empty, and takes it back if
## it's known again. Whatever has no button waits in `book`.
static func lay_out(sheet: CharacterSheet, moves: Dictionary) -> Dictionary:
	var caster := not Array(moves.get("cantrips", [])).is_empty()
	var known: Array[String] = []
	for id: String in Array(moves.specials) + Array(moves.abilities):
		if not id in known:
			known.append(id)
	var quiet: Array[String] = []  # known, but waits in the book unless set on a button at a rest
	if not Grapple.is_grappler(sheet):
		quiet.append("grapple")
	quiet.append("drink")
	if sheet.skill_tier(Tricks.SKILL) <= 0:
		quiet.append("trick")
	var slots: Array[String] = []  # X, Y, then the bar
	slots.resize(2 + BAR)
	slots.fill("")
	if sheet.layout.is_empty():
		var specials: Array = Array(moves.specials).slice(0, 1 if caster else 2)
		for k in specials.size():
			slots[k] = specials[k]
		var rest := known.filter(func(id: String) -> bool: return not id in specials and not id in quiet)
		for k in mini(rest.size(), BAR):
			slots[2 + k] = rest[k]
	else:
		var stored: Array = [sheet.layout.get("x", ""), sheet.layout.get("y", "")] + Array(sheet.layout.get("bar", []))
		for k in mini(stored.size(), slots.size()):
			var id := String(stored[k])
			if id in known and not id in slots and not (k == 1 and caster):
				slots[k] = id
		var seen: Array = sheet.layout.get("seen", [])
		for id in known:
			if id in slots or id in seen or id in quiet:
				continue
			for k in slots.size():
				if slots[k].is_empty() and not (k == 1 and caster):
					slots[k] = id
					break
	var out := moves.duplicate()
	var specials: Array[String] = []
	specials.assign(slots.slice(0, 1 if caster else 2))
	while not caster and not specials.is_empty() and specials[-1].is_empty():
		specials.pop_back()
	var bar: Array[String] = []
	bar.assign(slots.slice(2))
	while not bar.is_empty() and bar[-1].is_empty():
		bar.pop_back()
	out.specials = specials
	out.abilities = bar
	out.book = known.filter(func(id: String) -> bool: return not id in slots)
	return out


## A caster's cantrips, in the order they keep them: what Y cycles through.
static func cantrips_of(sheet: CharacterSheet) -> Array[String]:
	return sheet.spells.filter(func(id: String) -> bool:
		return int(Spells.DIVINE[id].level) == 0 and not Spells.DIVINE[id].get("camp", false))


## Levelled spells that need a button, in the order the caster keeps them.
static func _bar_spells(sheet: CharacterSheet) -> Array[String]:
	return sheet.spells.filter(func(id: String) -> bool:
		return int(Spells.DIVINE[id].level) > 0 and not Spells.DIVINE[id].get("camp", false))


## A Wizard's buttons: Ready Crossbow on X; Refocus, then the spells.
static func wizard_moves(sheet: CharacterSheet) -> Dictionary:
	var abilities: Array[String] = ["refocus"]
	if sheet.calling_choice == "Bladesinger" and sheet.level >= ArcanePaths.SUBCLASS_AT:
		abilities.append("bladesong")
	abilities.append_array(_bar_spells(sheet))
	return {"specials": ["draw_crossbow"], "abilities": abilities}


## A Ranger's buttons: Ready Bow on X, Favoured Quarry on Y until there are cantrips to put there;
## then Quarry leads the bar, before Refocus, Primeval Awareness and the spells.
static func ranger_moves(sheet: CharacterSheet) -> Dictionary:
	var specials: Array[String] = ["draw_bow"]
	var abilities: Array[String] = []
	if cantrips_of(sheet).is_empty():
		specials.append("quarry")
	else:
		abilities.append("quarry")
	if sheet.level >= 2:
		abilities.append("refocus")
	if sheet.level >= 3:
		abilities.append("primeval_awareness")
	if sheet.calling_choice == "Witch Hunter" and sheet.level >= RangerPaths.SUBCLASS_AT:
		abilities.append("imbue_arrow")
	if sheet.calling_choice == "Stargazer" and sheet.level >= 4:
		abilities.append("starfall")
	abilities.append_array(_bar_spells(sheet))
	return {"specials": specials, "abilities": abilities}


## A Cleric's buttons: the first spell on X; Refocus, Channel Divinity, then the rest.
static func cleric_moves(sheet: CharacterSheet) -> Dictionary:
	var spells := _bar_spells(sheet)
	var abilities: Array[String] = ["refocus"]
	if sheet.level >= 2:
		abilities.append("channel_divinity")
	abilities.append_array(spells.slice(1))
	return {"specials": spells.slice(0, 1), "abilities": abilities}


## A Paladin's buttons: Divine Smite on X; Challenge, Lay on Hands, Refocus, then the spells.
static func paladin_moves(sheet: CharacterSheet) -> Dictionary:
	var specials: Array[String] = []
	var abilities: Array[String] = ["challenge", "lay_on_hands"]
	match sheet.calling_choice:
		"Aegis":
			abilities.append("aegis_bash")
		"Virtue":
			abilities.append("sacred_weapon")
	if sheet.level >= 2:
		specials.append("divine_smite")
		abilities.append("refocus")
	abilities.append_array(_bar_spells(sheet))
	return {"specials": specials, "abilities": abilities}


## A Fighter's buttons: the first two strike feats on X and Y; Second Wind, Action Surge and the
## other active feats on the bar. Passive feats need none.
static func fighter_moves(sheet: CharacterSheet, main: Variant = null) -> Dictionary:
	var strikes: Array[String] = []
	var others: Array[String] = ["second_wind"]
	if sheet.level >= 2:
		others.append("action_surge")
	for id in sheet.feats:
		match String(Feats.FIGHTER[id].kind):
			"strike":
				strikes.append(id)
			"ability":
				others.append(id)
	var specials: Array[String] = strikes.slice(0, 2)
	others.append_array(strikes.slice(2))
	return lay_out(sheet, _with_gear(sheet, {"specials": specials, "abilities": others}, main))


## The same in words, for the creation screen.
const FEATURE_TEXT := {
	"Paladin": [["Divine Challenge", "Call out one foe. While you stand, it's burned by holy light whenever it attacks someone else."],
		["Lay on Hands", "Healing by touch, from a pool that camping refills. It gets a fallen friend back on their feet, and cures poison, bleeding and burning."],
		["Oath", "Chosen at creation, for good: the Avenger, Glory, the Aegis, Virtue or the Blade. See Oath."],
		["Spells and Divine Smite", "From level 2: Divine spells, cast with mana dice: cantrips share Y (LB + Y loads the next), the rest go on the ability bar; and a smiting blow on X that burns mana into the foe."],
		["Fighting Style", "From level 2: Defence, Duelling, Great Weapon Fighting or Protection."],
		["Divine Health", "From level 3, disease can't touch you."],
		["Aura of Protection", "From level 5, you and friends close by shake off harm faster, and bursts and traps hurt you less."]],
	"Fighter": [["Fighter Calling", "Professional Soldier or Ironclad Protector: see Calling."],
		["Fighter Feats", "Two combat techniques, and one more each level. Strikes go on X and Y, the rest on the ability bar."],
		["Last Stand", "Once between camps, when you'd go down, you stay up and get back your Hit Die's worth of health. Every time at level 5, while your Hit Dice last."],
		["Battle Stamina", "Your Second Wind comes quicker and heals more."],
		["Subclass", "From level 3: the Warmonger, Champion, Guardian, Exalted or Kensei, chosen in training."]],
	"Cleric": [["Spellcasting", "Divine spells, cast with mana dice: cantrips, and spells prepared from the whole list at camp or in town. The first spell goes on X, the cantrips share Y (LB + Y loads the next), the rest go on the bar."],
		["Divine Healer", "Every spell of yours that heals, heals more."],
		["Warpriest", "Heavy armour never gets in the way of your prayers."],
		["Domain", "Chosen at creation, for good: the Hearth, Life, War, Solar or the Forge. See Domain."],
		["Channel Divinity", "From level 2, once each node you secure or camp (twice at level 5): Destroy the Profane turns the undead to flight, or your Domain's own. One button: you choose which in town or at camp."],
		["Sacred Strike", "From level 3, a weapon hit burns with holy light, once every few seconds."]],
	"Rogue": [["Sneak Attack", "Once every few seconds, a hit with a Finesse, Precision or ranged weapon cuts far deeper, if the foe hasn't noticed you, is guided or blinded, or has one of your friends beside them."],
		["Specialist", "Two of your trained skills, three at level 5: a d4 on them in town, and Stealth or Sleight of Hand go further still."],
		["Rogue's Cant", "Bandits and smugglers take you for one of their own: talks with them start friendlier."],
		["Kit", "Smoke pellets, caltrops and spare daggers in your pack each get a button. Thrown daggers turn up again once the node is secured."],
		["Cunning Action", "From level 2, a quick dash that sheds whoever has you, and in the dark, hides you."],
		["Exploits", "From level 2, dirty tricks fuelled by Exploit Dice that come back whenever a node is secured. Strikes go on X and Y, the rest on the ability bar."],
		["Subclass", "From level 2, chosen in training for good: the Thief, Assassin, Scout, Chirurgeon or Saboteur."],
		["Uncanny Dodge", "From level 3, the first blow that lands on you every few seconds does half."],
		["Evasion", "From level 5, bursts and traps do half, and nothing at all if you're mid-dodge."]],
	"Ranger": [["Favoured Quarry", "Name one foe. Your weapons hurt it more, and you can see where it is through walls, until it dies, you name another or you camp."],
		["Wilderness Explorer", "On the wagon, as Guide, Quartermaster or Warden, you count as two levels higher. Foraging and scouting ahead, you roll twice and keep the better."],
		["Fighting Style", "From level 2: Archery, Duelling or Two-Weapon Fighting."],
		["Spells", "From level 2: Primordial spells, cast with mana dice from WIS. The cantrip takes Y, so Favoured Quarry moves to the bar, with the spells."],
		["Subclass", "From level 2, chosen in training for good: the Monster Slayer, Hunter, Stargazer, Witch Hunter, Bounty Hunter or Master of Hounds. See Subclass."],
		["Primeval Awareness", "From level 3, a mana die tells you which kinds of creature haunt the dungeon. On the road, once a day, it tells you what kind of card comes next."],
		["Multi-Attack", "From level 5, one more light blow in a chain."]],
	"Wizard": [["Spellcasting", "Arcane spells, cast with mana dice from WIS: cantrips, and spells prepared from your spellbook at camp or in town. Your cantrips share Y (LB + Y loads the next), your spells go on the ability bar."],
		["Colours", "Blue, and Red or Black, chosen now. Your spellbook holds every spell of your colours you can cast."],
		["Light Crossbow", "On X: draw it to shoot, put it up to swing it."],
		["Arcane Recovery", "Once between camps, when a node is secured, a Burned mana die comes back. Two at level 5."],
		["Scholar", "From level 2, warding glyphs take you half the time to disarm, and you roll twice to use a magic device in town."],
		["Subclass", "From level 3, chosen in training for good: the Evoker, Abjurer or Bladesinger. See Subclass."],
		["Source Adept", "From level 5, foes get less time to dodge your spells."]],
}


## The dictionary Fighter.spawn() takes.
static func fighter_data(sheet: CharacterSheet) -> Dictionary:
	var kit: Dictionary = KITS[sheet.job]
	var out: Dictionary = Characters.DATA[kit.body].duplicate(true)
	out.name = sheet.name
	out.job = sheet.job
	out.hp = sheet.max_hp() * HP_SCALE
	out.stamina = 100.0 + sheet.value("CON") * 5.0
	out.speed = 1.0 + sheet.value("DEX") * 0.02 + (int(sheet.people().speed) - 15) * 0.02
	out.damage = 1.0 + sheet.value(kit.attack) * DAMAGE_PER_VALUE
	out.might = _one_to_five(sheet, "STR")
	out.finesse = _one_to_five(sheet, "DEX")
	out.wits = _one_to_five(sheet, "INT")
	out.charisma = _one_to_five(sheet, "CHA")
	out.attunement = _one_to_five(sheet, "ATT")
	out.spot_traps = (sheet.score("PER") + AWARE[mini(sheet.skill_tier("PER (Awareness)"), 3)]) * 0.5
	out.case_cols = Backpack.cols_for(sheet.inventory_slots())
	out.gear = sheet.gear().duplicate()
	out.proficiency = sheet.proficiency()
	out.merge(worn_numbers(sheet, kit_hands(sheet)), true)
	out.sheet = sheet.to_dict()  # for tests out of a fight: the road, the town
	if sheet.trained("DEX (Stealth)"):
		out.noise *= 0.8 * (Exploits.SKILLED if "DEX (Stealth)" in sheet.specialties else 1.0)
	if sheet.trained("DEX (Sleight of Hand)"):
		var deft := 0.75 * (Exploits.SKILLED if "DEX (Sleight of Hand)" in sheet.specialties else 1.0)
		out.disarm = out.disarm.map(func(seconds: float) -> float: return seconds * deft)
	out.look.merge(LOOKS[sheet.lineage()], true)
	out.look.calling = sheet.job  # what they wear: the Paladin's tabard, the Wizard's hat
	if sheet.size() == "Small":
		out.look.scale = minf(out.look.scale, SMALL)
		out.small = true
	out.features = features(sheet)
	out.level = sheet.level
	out.feats = sheet.feats.duplicate()
	out.dex = sheet.score("DEX")
	out.ess = sheet.score("ESS")
	out.mana = sheet.mana_pool()
	if sheet.job == "Fighter":
		out.merge(fighter_moves(sheet), true)
	if sheet.job == "Rogue":
		out.merge(rogue_moves(sheet, Exploits.kit_names(sheet.gear())), true)
		out.exploits = sheet.exploits.duplicate()
		out.int_value = sheet.value("INT")
	if Spells.casts_spells(sheet.job):
		out.merge(caster_moves(sheet), true)
	out.channel = sheet.channel
	out.channels = sheet.channels() if sheet.job == "Cleric" else []
	for key: String in ["prey", "tactic", "constellation", "imbue"]:
		out[key] = sheet.get(key)
	if sheet.job == "Wizard":
		out.weapon = "light_crossbow"
		if sheet.level >= 2:  # Scholar: glyphs
			out.disarm[2] = float(out.disarm[2]) * SCHOLAR
	if sheet.job == "Cleric" and sheet.level >= 4 and sheet.calling_choice == "Hearth":
		out.resists = out.get("resists", []) + ["Cold"]  # Hearthguard
	out.steady = sheet.trained("CON (Concentration)") or sheet.has_talent("combat_casting") or sheet.has_talent("war_caster")
	out.talents = sheet.talents.duplicate()
	out.arsenal_pbv = Rulebook.TRAINED * sheet.gear_tier("arsenal")
	out.inspiration = Talents.inspiration(sheet)  # Inspiring Leader
	out.str_value = sheet.value("STR")  # Hand-to-Hand
	out.agility = sheet.skill_tier("DEX (Agility)")  # Talents.nimble: traps hurt less, and for less time
	out.athletics = sheet.skill_tier("STR (Athletics)")  # Grapple: Trained drags what it holds
	out.riding = sheet.skill_tier("WIS (Ancient Customs)")  # Mounts: untrained riders fight worse
	out.dex_value = sheet.value("DEX")  # Mounts: staying in the saddle
	if sheet.has_talent("chef"):
		out.treats = Talents.TREATS
		out.treat_hp = Rulebook.TRAINED * maxi(sheet.skill_tier("INT (Crafting)"), 1)
	if sheet.has_talent("skulker"):
		out.noise *= Talents.SKULKER_NOISE
	if sheet.has_talent("dungeon_dweller"):
		out.spot_traps *= Talents.DWELLER_SIGHT
		out.disarm = out.disarm.map(func(seconds: float) -> float: return seconds * Talents.DWELLER_DISARM)
	out.last_stand = maxf(LAST_STAND.get(sheet.job, 0.0), LINEAGE_STAND.get(sheet.lineage(), 0.0))
	# Heritage traits (Heritage): their names, and the choices inside them.
	out.traits = sheet.traits()
	out.mutation = sheet.mutation
	out.forms = sheet.forms.duplicate()
	out.breath = sheet.breath if not sheet.breath.is_empty() else String(Heritage.BREATH_OF.get(sheet.heritage, "Heat"))
	out.con_value = sheet.value("CON")
	out.hit_die = int(sheet.calling().hit_die)  # HitDice
	out.luck_die = maxi(Rulebook.mod_value(sheet.score("WIS")) * 2, 0)  # Luck: the WIS modifier die, 0 for a flat 1
	out.dex_value = sheet.value("DEX")  # Raptor Pounce
	out.essence = sheet.essence  # Lingering Essence
	out.sworn = sheet.sworn
	out.charms = sheet.charms.duplicate()  # Warding Charm
	out.feet = int(sheet.people().speed)
	if "Compound Eyes" in out.traits:
		out.spot_traps *= Talents.DWELLER_SIGHT
	if not sheet.forms.is_empty() and sheet.forms[0] == "equine":
		out.look.scale = maxf(out.look.scale, 1.0) * 1.15  # Large
	return out


## The kit's main weapon and off-hand piece, as a pack would wear them: {main, off, worn}.
static func kit_hands(sheet: CharacterSheet) -> Dictionary:
	var pack := Backpack.new()
	pack.proficiency = sheet.proficiency()
	for name: String in sheet.gear():
		pack.wear_anywhere(Items.gear(name))
	return pack.hands()


## What's on a hero changes their duel: armour and shield turn blows, the weapon in the main hand
## sets how hard and fast they swing next to their kit's, and a shield gives its guard.
## hands: {main, off, worn} as kit_hands() gives them.
static func worn_numbers(sheet: CharacterSheet, hands: Dictionary) -> Dictionary:
	var kit_main := Catalog.entry(kit_hands(sheet).main, sheet.job)
	var main := Catalog.entry(hands.main, sheet.job)
	var off := Catalog.entry(hands.off, sheet.job)
	var hand := Catalog.hand(main, kit_main)
	var defense := sheet.defense_bonus(hands.worn)
	# Professional Soldier: the Superiority Die on ATK and Defense, in Fighter arms and armour.
	if sheet.calling_choice == "Professional Soldier" and Catalog.is_weapon(main) and Catalog.is_armour(sheet.armour(hands.worn)):
		var die := 2.5 if sheet.level < 5 else 3.5
		hand.damage *= 1.0 + die * SOLDIER_PER_POINT
		defense += die
	var style := style_numbers(sheet, main, off, hands.worn)
	if sheet.forge == "weapon" and Catalog.is_weapon(main):
		style.damage += HP_SCALE  # Blessing of the Forge
	defense += float(style.defense)
	var kensei := String(hands.main) in sheet.kensei
	if sheet.job == "Paladin" and sheet.calling_choice == "Aegis" and Catalog.is_shield(off):
		defense += 1.0  # Shield Bearer
	if sheet.job == "Cleric" and sheet.calling_choice == "Forge" and sheet.level >= 4 \
			and String(sheet.armour(hands.worn).get("armour", "")) == "Heavy":
		defense += 1.0  # Soul of the Forge
	if sheet.forge == "armour" and Catalog.is_armour(sheet.armour(hands.worn)):
		defense += 1.0  # Blessing of the Forge
	if kensei:
		defense += Feats.KENSEI_DEFENSE
	var weight := String(sheet.armour(hands.worn).get("armour", "None"))
	if sheet.has_talent("armor_expert") and weight in ["Medium", "Heavy"]:
		defense += 1.0  # Armor Expert
	var materials := Materials.working(hands.get("materials", {}), sheet.proficiency())
	defense += Materials.AR * materials.size()  # Masterwork: +1 AR, a shield +1 Defense
	var heirlooms: Dictionary = hands.get("heirlooms", {})
	for piece: String in heirlooms:  # Heirlooms: a weapon's blows +1 a step, armour +1 AR, a shield +1 Defense
		if piece == String(hands.main) and Catalog.is_weapon(main):
			style.damage += HP_SCALE * int(heirlooms[piece])
		elif not Catalog.is_weapon(Catalog.entry(piece, sheet.job)):
			defense += float(heirlooms[piece])
	var magic := Enchants.working(hands.get("magic", []), sheet.proficiency(), sheet.level, String(hands.main))
	var enchanted := Enchants.numbers(magic, main)  # enchantments and worn items
	defense += float(enchanted.defense)
	style.damage += float(enchanted.damage)
	hand.windup = float(hand.windup) * float(enchanted.windup)
	var shots: Variant = Thrown.shots(main) if sheet.job != "Wizard" else null
	if shots is Dictionary and not (shots as Dictionary).is_empty() and magic.enchants.has("far_flying"):
		shots.range = float(shots.range) * Enchants.FAR  # Far-Flying
	var disciplined := sheet.talents.count("weapon_discipline:%s" % String(hands.main))
	style.damage += Talents.DISCIPLINE * HeroKits.HP_SCALE * disciplined  # Weapon Discipline
	var guard := Catalog.shield_guard(off)
	if sheet.has_talent("shield_mastery") and not guard.is_empty():
		guard.capacity = float(guard.capacity) * Talents.SHIELD_HOLDS  # Shield Mastery
	var types: Array[String] = []
	for type: String in ["Slash", "Pierce", "Crush", "Rend"]:
		if String(main.get("damage", "")).contains(type):
			types.append(type)
	var group := String(main.get("group", ""))
	return {
		"armor": clampf(defense * ARMOUR_PER_DEFENSE, 0.0, 0.4),
		"hand": hand,
		"shield": guard,
		"ranged": shots,
		"bash": Catalog.is_shield(off) and Catalog.has_quality(off, "Bash"),
		"style_damage": style.damage,
		"protects": style.protects,
		"shot_mult": style.shot_mult,
		"twin_damage": style.twin_damage,
		"tags": {"types": types, "defensive": Catalog.has_quality(main, "Defensive"), "shield": Catalog.is_shield(off),
			"finesse": Catalog.has_quality(main, "Finesse") or group in ["Spear", "Flail"],
			"sneaky": Catalog.has_quality(main, "Finesse") or Catalog.has_quality(main, "Precision") or Catalog.has_quality(main, "Ranged"),
			"polearm": group in ["Polearm", "Spear"] or Catalog.has_quality(main, "Reach"), "dex": sheet.score("DEX"), "kensei": kensei,
			"armour": weight, "heavy_weapon": Catalog.has_quality(main, "Heavy") or Catalog.bulky(main),
			"main": String(hands.main), "light": Catalog.has_quality(main, "Light"), "materials": materials,
			"dice": String(main.get("damage", "")), "enchants": magic.enchants, "resist": magic.resist,
			"worn_items": magic.worn_items, "shot_bonus": float(enchanted.shot)},
	}


## The Paladin's Fighting Style with this in hand: {defense, damage, protects}.
static func style_numbers(sheet: CharacterSheet, main: Dictionary, off: Dictionary, worn: Array) -> Dictionary:
	var out := {"defense": 0.0, "damage": 0.0, "protects": false, "shot_mult": 1.0, "twin_damage": 0.0}
	match sheet.style:
		"Defence":
			if Catalog.is_armour(sheet.armour(worn)):
				out.defense = 1.0
		"Duelling":
			if Catalog.is_weapon(main) and not Catalog.bulky(main) and not Catalog.is_weapon(off):
				out.damage = 2.0 * HP_SCALE
		"Great Weapon Fighting":
			if Catalog.is_weapon(main) and Catalog.has_quality(main, "Heavy"):
				out.damage = rerolled_gain(String(main.get("damage", ""))) * HP_SCALE
		"Protection":
			out.protects = Catalog.is_shield(off)
		"Archery":
			out.shot_mult = Spells.ARCHERY
		"Two-Weapon Fighting":
			var light := func(e: Dictionary) -> bool: return Catalog.is_weapon(e) and Catalog.has_quality(e, "Light") and not Catalog.has_quality(e, "Ranged")
			if light.call(main) and light.call(off):
				var dex := sheet.value("DEX")
				out.twin_damage = maxf(dex + 0.5, 0.0) * HP_SCALE if dex > 0 else 0.0  # the DEX die's average
	return out


## Great Weapon Fighting: what rerolling 1s and 2s once adds to a weapon's dice, on average. "2d6 Slash".
static func rerolled_gain(damage: String) -> float:
	var found := RegEx.create_from_string("(\\d+)d(\\d+)").search(damage)
	if found == null:
		return 0.0
	var count := int(found.get_string(1))
	var sides := float(found.get_string(2))
	var average := (sides + 1.0) / 2.0
	var rerolled := (sides * (sides + 1.0) / 2.0 - 3.0 + 2.0 * average) / sides
	return count * (rerolled - average)


## worn_numbers() for a party member (Run.party), from what's on their figure now.
static func dressed(member: Dictionary) -> Dictionary:
	if not member.data.has("sheet"):
		return {}
	return worn_numbers(CharacterSheet.from_dict(member.data.sheet), (member.case as Backpack).hands())


static func companions() -> Array[CharacterSheet]:
	var out: Array[CharacterSheet] = []
	for entry in COMPANIONS:
		out.append(CharacterSheet.from_dict(entry))
	return out


## You, then companions until the party is full. Your own class goes last: you have that covered.
static func fill_party(lead: CharacterSheet) -> Array[CharacterSheet]:
	var chosen: Array[CharacterSheet] = [lead]
	return fill_party_with(chosen)


## The players' own heroes first, in seat order, then companions, other callings before repeats.
## size: how many heroes go down, 1 to PARTY_SIZE. The players' own always go, whatever it says.
static func fill_party_with(chosen: Array[CharacterSheet], size := PARTY_SIZE) -> Array[CharacterSheet]:
	size = clampi(maxi(size, chosen.size()), 1, PARTY_SIZE)
	var names := chosen.map(func(c: CharacterSheet) -> String: return c.name)
	var jobs := chosen.map(func(c: CharacterSheet) -> String: return c.job)
	var others := companions().filter(func(c: CharacterSheet) -> bool: return not c.name in names)
	var fresh := others.filter(func(c: CharacterSheet) -> bool: return not c.job in jobs)
	var same := others.filter(func(c: CharacterSheet) -> bool: return c.job in jobs)
	var out: Array[CharacterSheet] = chosen.slice(0, size)
	var joining: Array[CharacterSheet] = []
	joining.assign((fresh + same).slice(0, maxi(size - out.size(), 0)))
	# Companions keep pace: they come at the players' heroes' average level.
	var total := 0
	for sheet in out:
		total += sheet.level
	for sheet in joining:
		sheet.at_level(total / maxi(out.size(), 1))
	out.append_array(joining)
	return out


static func _one_to_five(sheet: CharacterSheet, attribute: String) -> int:
	return clampi(2 + roundi(sheet.value(attribute) / 2.0), 1, 5)
