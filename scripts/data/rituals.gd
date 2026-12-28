class_name Rituals
## Rituals (the wiki's Rituals page): long ceremonies that cost no mana, only time and coin, performed
## from the fire's menu at a camp. Who knows which is worked out from a party member's data: their
## class's Rituals Known, what the Ritualist bought, Grove Rites, Moonlit Rite, and the Nemesis
## rituals every Cleric and Wizard knows. Anyone can perform one from a scroll, which crumbles after.
##
## where: "road" only at a road camp, "dungeon" only at a dungeon camp, "any" at either.
## coin: the components, from the purse. market: what a scroll costs, and what the Ritualist pays.
## minutes: on the clock (a dungeon turn is ten). check: the Key Skill is rolled for its result.
## nemesis: the Nemesis shape (Nemeses.SHAPES) it raises.

const DATA := {
	"alarm_ward": {"name": "Alarm Ward", "level": 1, "sources": ["Arcane", "Primordial", "Divine", "Wyrd"],
		"skills": ["WIS (Arcana)", "WIS (Ancient Customs)", "ATT (Divinity)", "ATT (Occultism)"], "coin": 10, "market": 50, "minutes": 10, "where": "road",
		"text": "A boundary of salt round the camp cries out at intruders: tonight counts as watched, though nobody keeps watch."},
	"moonlit_vigil": {"name": "Moonlit Vigil", "level": 1, "sources": ["Primordial"],
		"skills": ["WIS (Ancient Customs)"], "coin": 10, "market": 60, "minutes": 10, "where": "road",
		"text": "A circle of silver-dusted earth: no beast finds the camp tonight, and on a hungry night everyone gets 1 Hit Die back."},
	"lunar_augury": {"name": "Lunar Augury", "level": 1, "sources": ["Wyrd"], "check": true,
		"skills": ["ATT (Occultism)"], "coin": 15, "market": 75, "minutes": 10, "where": "road",
		"text": "Smoke against the moon reads the next card on the road: weal or woe. 20 or more names it. Once a night."},
	"tongues_of_ink": {"name": "Tongues of Ink", "level": 1, "sources": ["Arcane", "Divine"],
		"skills": ["WIS (Arcana)", "ATT (Divinity)"], "coin": 10, "market": 50, "minutes": 10, "where": "any",
		"text": "Ink on the tongue and eyelids: for an hour, you understand every tongue you hear in a parley."},
	"preserve_the_fallen": {"name": "Preserve the Fallen", "level": 1, "sources": ["Primordial", "Divine", "Wyrd"],
		"skills": ["INT (Medicine)"], "coin": 15, "market": 75, "minutes": 10, "where": "any",
		"text": "Oils and wrappings, made ready for the whole party: for 10 days, a hero who dies doesn't rise in the Hollow King's court."},
	"beast_messenger": {"name": "Beast Messenger", "level": 1, "sources": ["Primordial"],
		"skills": ["WIS (Ancient Customs)"], "coin": 10, "market": 50, "minutes": 10, "where": "road",
		"text": "A sparrow carries word to the client that you're on your way: the job's deadline gains a day. Once a job."},
	"skyreading": {"name": "Skyreading", "level": 1, "sources": ["Primordial"], "check": true,
		"skills": ["WIS (Ancient Customs)"], "coin": 5, "market": 50, "minutes": 10, "where": "road",
		"text": "Clouds, wind and birds: you know north, so you can't get Lost tomorrow. 15 or more tells how many cards of road are left; 20 or more, whether a Threat waits in the next three."},
	"disenchant_magic_item": {"name": "Disenchant Magic Item", "level": 2, "sources": ["Arcane", "Wyrd"],
		"skills": ["WIS (Arcana)", "ATT (Occultism)"], "coin": 0, "market": 250, "minutes": 60, "where": "any",
		"text": "A magic item loses its magic, thread by thread: an ordinary piece now, and Aether Crystals worth a fifth of its price, which pay any ritual's components."},
	"grove_sanctuary": {"name": "Grove Sanctuary", "level": 2, "sources": ["Primordial", "Divine"],
		"skills": ["WIS (Ancient Customs)", "ATT (Divinity)"], "coin": 50, "market": 200, "minutes": 60, "where": "road",
		"text": "Roots and holy marks ring the camp, and the land keeps watch: nothing finds you tonight."},
	"speak_with_the_departed": {"name": "Speak with the Departed", "level": 2, "sources": ["Divine", "Wyrd"], "check": true,
		"skills": ["ATT (Divinity)", "ATT (Occultism)"], "coin": 50, "market": 250, "minutes": 10, "where": "dungeon",
		"text": "One of the dead answers a question for every 5 of your check: each tells you of a room on the chart you haven't been to. Its traps and hidden doors show when you go in."},
	"call_back_the_fallen": {"name": "Call Back the Fallen", "level": 3, "sources": ["Primordial", "Divine"], "check": true, "dc": 15,
		"skills": ["INT (Medicine)"], "coin": 500, "market": 1000, "minutes": 480, "where": "road",
		"text": "The night's task: 5 Hit Dice from the party and a DC 15 check, and a dead hero comes back with 1 health and 3 Exhaustion. A failure spends it all, and you try again after a full rest."},
	"leyline_passage": {"name": "Leyline Passage", "level": 3, "sources": ["Arcane", "Primordial"],
		"skills": ["WIS (Arcana)", "WIS (Ancient Customs)"], "coin": 135, "market": 750, "minutes": 10, "where": "road",
		"text": "The whole Caravan steps into the land's currents and out at a town you've been to: the road there is done. From a road camp, or from town."},
	"call_the_hound_below": {"name": "Call the Hound Below", "level": 1, "sources": ["Primordial"], "nemesis": "hound",
		"skills": ["WIS (Ancient Customs)"], "coin": 0, "market": 100, "minutes": 10, "where": "dungeon",
		"text": "Pour the dungeon's Tension into the Hound Below: the fastest Nemesis to find you."},
	"feed_the_lantern_eater": {"name": "Feed the Lantern-Eater", "level": 1, "sources": ["Arcane", "Wyrd"], "nemesis": "eater",
		"skills": ["WIS (Arcana)", "ATT (Occultism)"], "coin": 0, "market": 100, "minutes": 10, "where": "dungeon",
		"text": "Pour the dungeon's Tension into the Lantern-Eater. Bring spare light."},
	"name_the_fallen_saint": {"name": "Name the Fallen Saint", "level": 1, "sources": ["Divine"], "nemesis": "saint",
		"skills": ["ATT (Divinity)"], "coin": 0, "market": 100, "minutes": 10, "where": "dungeon",
		"text": "Pour the dungeon's Tension into the Fallen Saint. It swears itself against the one who named it."},
	"raise_the_hollow_king": {"name": "Raise the Hollow King", "level": 1, "sources": ["Wyrd"], "nemesis": "king",
		"skills": ["ATT (Occultism)"], "coin": 0, "market": 100, "minutes": 10, "where": "dungeon",
		"text": "Pour the dungeon's Tension into the Hollow King. He never comes alone."},
	"wake_the_stone_warden": {"name": "Wake the Stone Warden", "level": 1, "sources": ["Arcane"], "nemesis": "warden",
		"skills": ["WIS (Arcana)"], "coin": 0, "market": 100, "minutes": 10, "where": "dungeon",
		"text": "Pour the dungeon's Tension into the Stone Warden. It's slow, but walls don't stop it."},
}

## The class tables' Rituals Known, levels 1 to 5, and the Source they're of.
const KNOWN := {"Cleric": [1, 1, 2, 2, 3], "Wizard": [0, 1, 2, 2, 3]}
const CLASS_SOURCE := {"Cleric": "Divine", "Wizard": "Arcane"}
## Clerics and Wizards know every Nemesis ritual, without counting them (the Nemesis rulings).
const NEMESIS_KNOWERS: Array[String] = ["Cleric", "Wizard"]
const GROVE_SOURCES: Array[String] = ["Primordial", "Divine"]
const MOONLIT: Array[String] = ["moonlit_vigil", "lunar_augury"]
const RITUALIST := "ritualist"
const PRESERVED_DAYS := 10
const CALL_BACK_DICE := 5
const CALL_BACK_HEALTH := 8.0          ## 1 HP, x8
const CALL_BACK_EXHAUSTION := 3.0
const TONGUES_SECONDS := 600.0         ## an hour on the clock: ten real minutes in a dungeon
const AUGURY_NAMES := 20
const DEPARTED_PER := 5
const WOE: Array[String] = ["Threat", "Hazard"]
const COLOR := Color("b98ad9")
const BOOK_PRICE := 50                 ## a ritual book, on top of the ritual's Market Price
const SPELLBOOK_EXTRA := 10            ## minutes more to perform a ritual read from a Wizard's spellbook
const SPELLBOOK_FROM := 2              ## a Wizard's Ritual Caster
const SKY_WHERE := 15
const SKY_THREATS := 20
const SKY_CARDS := 3


static func ritual_name(id: String) -> String:
	return String(DATA[id].name)


static func is_nemesis(id: String) -> bool:
	return DATA[id].has("nemesis")


## The ritual that raises this Nemesis shape.
static func of_shape(shape: String) -> String:
	for id: String in DATA:
		if DATA[id].get("nemesis", "") == shape:
			return id
	return ""


## The highest ritual level a class can master at a level: the highest spell level it casts.
static func highest(job: String, level: int) -> int:
	return Spells.table(job, "level", clampi(level, 1, 5)) if Spells.casts_spells(job) else 0


## How many rituals the class table lets a hero choose, capped by how many there are to choose.
static func known_count(job: String, level: int) -> int:
	if not KNOWN.has(job):
		return 0
	return mini(int(KNOWN[job][clampi(level, 1, 5) - 1]), choosable(job, level).size())


## What a hero of this class and level could choose as their class rituals: of the class's Source,
## no higher than they cast, and not a Nemesis ritual (those they know already).
static func choosable(job: String, level: int) -> Array[String]:
	var out: Array[String] = []
	if not CLASS_SOURCE.has(job):
		return out
	for id: String in DATA:
		if CLASS_SOURCE[job] in DATA[id].sources and int(DATA[id].level) <= highest(job, level) and not is_nemesis(id):
			out.append(id)
	return out


## What the Ritualist can buy: any ritual of the Source their class casts, no higher than they cast.
static func for_sale(sheet: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var job := String(sheet.get("job", ""))
	var source := String(Spells.SOURCES.get(job, ""))
	if source.is_empty() or not RITUALIST in sheet.get("talents", []):
		return out
	for id: String in DATA:
		if source in DATA[id].sources and int(DATA[id].level) <= highest(job, int(sheet.get("level", 1))):
			out.append(id)
	return out


## Every ritual this party member's data knows, in the catalogue's order.
static func known(data: Dictionary) -> Array[String]:
	var sheet: Dictionary = data.get("sheet", {})
	var have: Array = []
	have.append_array(sheet.get("rituals", []))
	have.append_array(sheet.get("mastered", []))
	have.append_array(sheet.get("ritual_book", []))  # a Wizard's spellbook: Ritual Caster
	var job := String(sheet.get("job", data.get("job", "")))
	if job in NEMESIS_KNOWERS:
		for id: String in DATA:
			if is_nemesis(id):
				have.append(id)
	var grove := String(sheet.get("grove", ""))
	if not grove.is_empty() and Heritage.trait_in(data, "Grove Rites"):
		for id: String in DATA:
			if grove in DATA[id].sources and int(DATA[id].level) == 1:
				have.append(id)
	if Heritage.trait_in(data, "Moonlit Rite"):
		have.append_array(MOONLIT)
	var out: Array[String] = []
	for id: String in DATA:
		if id in have:
			out.append(id)
	return out


## Whether it can be performed in this kind of camp: "road" or "dungeon".
static func fits(id: String, place: String) -> bool:
	var where := String(DATA[id].where)
	return where == "any" or where == place


## The Key Skill this hero rolls: the best of the ritual's, by their bonus.
static func best_skill(id: String, data: Dictionary) -> String:
	var best := String(DATA[id].skills[0])
	if not data.has("sheet"):
		return best
	var sheet := CharacterSheet.from_dict(data.sheet)
	var top := -100
	for skill: String in DATA[id].skills:
		var tier := sheet.skill_tier(skill)
		if tier > top:
			top = tier
			best = skill
	return best


## Another living hero trained in this skill: the check has advantage (the Help action).
static func helped(who: int, skill: String) -> bool:
	for i in Run.party.size():
		if i == who or not Run.party[i].alive or not Run.party[i].data.has("sheet"):
			continue
		if CharacterSheet.from_dict(Run.party[i].data.sheet).trained(skill):
			return true
	return false


## Read from a Wizard's spellbook rather than known: it takes SPELLBOOK_EXTRA minutes more.
static func from_spellbook(data: Dictionary, id: String) -> bool:
	var sheet: Dictionary = data.get("sheet", {})
	if not id in sheet.get("ritual_book", []):
		return false
	var plain := data.duplicate(true)
	plain.sheet.erase("ritual_book")
	return not id in known(plain)


## What a Wizard could copy into their spellbook: Arcane, of a level they cast, not a Nemesis ritual, not
## one they have. Ritual Caster comes at level 2.
static func for_spellbook(data: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var sheet: Dictionary = data.get("sheet", {})
	var level := int(sheet.get("level", 1))
	if String(sheet.get("job", "")) != "Wizard" or level < SPELLBOOK_FROM:
		return out
	var have := known(data)
	for id: String in DATA:
		if "Arcane" in DATA[id].sources and int(DATA[id].level) <= highest("Wizard", level) and not is_nemesis(id) and not id in have:
			out.append(id)
	return out


## A ritual book, for the pack: two squares. The Ritualist studies it at the next camp.
static func book(id: String) -> Dictionary:
	return {"kind": "ritual_book", "name": "Ritual book: %s" % ritual_name(id), "ritual": id}


## What a ritual book sells for: half its Market Price.
static func book_resale(item: Dictionary) -> int:
	return (int(DATA[item.ritual].market) + BOOK_PRICE) / 2


## A camp: what each Ritualist was studying is mastered. The lines to say.
static func study(party: Array) -> Array[String]:
	var out: Array[String] = []
	for member: Dictionary in party:
		var sheet: Dictionary = member.get("data", {}).get("sheet", {})
		var studying: Array = sheet.get("studying", [])
		if not member.get("alive", true) or studying.is_empty():
			continue
		var mastered: Array = sheet.get("mastered", [])
		for id: String in studying:
			if not id in mastered:
				mastered.append(id)
			out.append("%s studies the book by the fire and masters %s." % [member.data.name, ritual_name(id)])
		sheet["mastered"] = mastered
		sheet["studying"] = []
	return out


## A scroll, for the backpack: one square, and gone once it's read.
static func scroll(id: String) -> Dictionary:
	return {"kind": "scroll", "name": "Scroll: %s" % ritual_name(id), "ritual": id}


## The scrolls in the packs of the living: [[member index, item]].
static func scrolls() -> Array:
	var out: Array = []
	for i in Run.party.size():
		if not Run.party[i].alive:
			continue
		for item: Dictionary in (Run.party[i].case as Backpack).items():
			if item.kind == "scroll":
				out.append([i, item])
	return out


## Weal or woe: what Lunar Augury reads in the next road card.
static func omen_of(card: String) -> String:
	return "woe" if String(JourneyCards.DATA[card].suit) in WOE else "weal"


## Preserve the Fallen: this party member's body won't rise for the Hollow King.
static func preserved(member: Dictionary) -> bool:
	return int(member.get("preserved", -1)) >= Run.day()


# --- In a level ---

## Tongues of Ink carries from node to node on the party member, in seconds still to run.
static func carry_in(hero: Fighter, member: Dictionary) -> void:
	var left := float(member.get("tongues", 0.0))
	if left > 0.0:
		hero.effects["tongues"] = maxf(float(hero.effects.get("tongues", 0.0)), left)


static func carry_out(hero: Fighter, member: Dictionary) -> void:
	member["tongues"] = maxf(float(hero.effects.get("tongues", 0.0)), 0.0) if hero.state != Fighter.State.DEAD else 0.0
