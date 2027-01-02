class_name CharacterSheet
extends RefCounted
## One character, built by the eight steps of the wiki's Character Builder, and what they've
## become since: they're kept between runs until they die (see Roster).
## Holds the player's choices; every number is worked out from them and the Rulebook.
## Knows nothing about real-time combat: HeroKits turns a sheet into a fighter.

var name := ""
var heritage := "Tiriande Human"
var origin := "Acolyte"
var job := "Paladin"              ## the class. "class" is a keyword
var spent := {}                   ## attribute -> Build Points put into it
var picks: Array[String] = []     ## one skill per entry in skill_slots()
var language := "Tiriandi"
var primary := "White"
var secondary := "Gold"
var faction := "The Hearthroot Granges"

## Kept between runs: who they are to the save file, and how far they've come.
var id := ""
var level := 1
## Legacy: the Line they belong to ("" until it earns its first LP), the level an heir trains to free,
## the deeds the Line has had LP for already ("top_level", "officer:<faction>"), and retiring at the run's end.
var line := ""
var free_to := 0
var legacy: Array[String] = []
var retiring := false
var exp := 0
## The HP each level after the first added, as rolled.
var hp_gained: Array[int] = []
## Attribute points from Improvements: attribute -> points.
var bonus := {}
## Skills raised a tier by Skill Advances or Improvements.
var advances: Array[String] = []
## Folding the wiki's skills together (Rulebook.FOLDS) can leave an older hero with the same skill twice.
## freed: picks that may now be any skill. owed_picks: those of them the player hasn't chosen yet (one
## is filled in meanwhile). owed_advances: Skill Advances to spend again.
var freed: Array[int] = []
var owed_picks: Array[int] = []
var owed_advances := 0
## How many times they've died. Raising them costs more each time, and the tenth is the last.
var deaths := 0
## Their backpack as the last run left it (var_to_str of Backpack.to_net), or empty for a fresh kit.
var kit := ""
## Fighters: their Calling (Feats.CALLINGS) and the Feats they know (Feats.FIGHTER), best first.
## Paladins: their Oath (Spells.OATHS) in calling_choice; Clerics their Domain (Spells.DOMAINS).
var calling_choice := ""
var feats: Array[String] = []
## Paladins and Clerics: Divine spells known or prepared, with what the Oath or Domain gives, in
## the order they sit on the buttons. Paladins: Fighting Style.
var spells: Array[String] = []
var style := ""
## Fighters: their subclass from level 3 (Feats.SUBCLASSES), and a Kensei's two Kensei weapons.
var subclass := ""
var kensei: Array[String] = []
## Clerics: which Channel Divinity their button calls on, Destroy the Profane or the Domain's own (channels()).
var channel := ""
## Blessing of the Forge on this hero until the next camp: "", "weapon" or "armour".
var forge := ""
## Rangers: the choices their subclass makes, changed at camp (RangerPaths.CHOICES).
var prey := ""
var tactic := ""
var constellation := ""
var imbue := ""
## A Bladesinger's chosen weapon, from any class's Arsenal.
var blade := ""
## Wizards: their second colour (Spells.WIZARD_COLOURS), beside Blue. Their School is calling_choice.
var colour := ""
## Rogues: the Exploits they know (Exploits.ROGUE), best first, and their Specialist skills.
## Their Thief subclass, from level 2, is calling_choice.
var exploits: Array[String] = []
var specialties: Array[String] = []
## Bought at creation instead of taking the class kit: Simple pieces from the class's own catalogues.
var shopped := false
var bought: Array[String] = []
## Gear sent on after them (a commission finished once they'd left town): in the pack next time.
var waiting: Array[Dictionary] = []
## Debts to clients, by contract: an Advance not paid back. Shared by the party that failed the job.
var debts := {}
## Injuries: each point is a point off max HP and a point of Exhaustion that only Recovery clears.
var injuries := 0
var shut_out := false        ## caught robbing the Amber Inquisition: it won't have them serve (Dead Drops)
## A piece being made in Terms of Crafting: {name, price, progress}. Empty: nothing on the bench.
var crafting := {}
## A Master of Hounds' beast, walking with them: {kind, name} (Beasts). Empty: none, or it died.
var beast := {}
## The beasts they've bonded that wait at the stable in town: [{kind, name}].
var kennel: Array = []
## Talents (Talents.DATA), each "id" or "id:choice".
var talents: Array[String] = []
## Gear proficiency steps from Improvements: "arsenal", "armory" or "equipment", one entry a step.
var gear_steps: Array[String] = []
## What each pick of the level 4 Improvement was: "talent", "skill" or "gear". Empty until it's made.
var improved: Array[String] = []
## Which move is on which button, set at a rest (HeroKits.lay_out): {x, y, bar (eight ids, "" for
## none), seen (every move known when it was set)}. Empty: the class's own layout.
var layout := {}
## {town: Influence there}: what that settlement owes this hero. Towns.LEAST to the town's limit.
var influence := {}
## {Faction id: Standing 0 to 4} (Factions.RANKS), counting wherever it has a hall. Empty: Associate of `faction` only.
var standing := {}
## {Faction id: Promotions won in its work}: each makes the next harder.
var promotions := {}
## Fame from the last job, fading by the town's drain whenever the party leaves.
var limelight := 0
## {town: the fine owed}: the watch there is looking for this hero until it's paid.
var wanted := {}
## Towns whose counters are shut to this hero for good: they killed a watchman there.
var banned: Array[String] = []
## Heritage choices (Heritage): the Wasteland Goblin's mutation now, whether it was rolled, and
## whether the next is theirs to choose at the fire; the Shifter's forms (one, two from level 5);
## the Dragonborn's breath; the Tiriande's Ambitious Talent, as its entry in `talents`.
var mutation := ""
var mutation_rolled := false
var mutation_owed := false
var forms: Array[String] = []
var breath := ""
var ambition := ""
var hybrid := ""                     ## a hybrid's other lineage: the body and the lineage traits. "" for none
var mask := ""                       ## Many Masks: the one worn (Heritage.MASKS)
var essence := ""                    ## Lingering Essence: how Mirage works (Heritage.ESSENCES)
var sworn := ""                      ## Sworn: the friend's name, "" for the first other hero
var charms: Array[String] = []       ## Warding Charm: who carries one
var luck := 0                        ## Luck (0 to 5), carried between runs
## Rituals (Rituals.DATA): a Cleric's or Wizard's class rituals, chosen up to Rituals Known; those the
## Ritualist bought; and the Source a Grove Rites Elf chose at their first fire ("" until then).
var rituals: Array[String] = []
var mastered: Array[String] = []
## A Ritualist's books bought and not yet studied: mastered at the next camp (Rituals.study).
var studying: Array[String] = []
## A Wizard's spellbook rituals: Ritual Caster performs them without knowing them.
var ritual_book: Array[String] = []
var grove := ""
## Their horse (Mounts), ridden on the road: {kind, name}. Empty: none, or it died.
var mount := {}
## Their weapon's edge was silvered at the Silver City's outfitter: the Workings' Bloom-taken burn at it.
var silvered := false


# --- Choices ---

func people() -> Dictionary:
	return Rulebook.heritages()[heritage]


## The lineage that shapes the body: a hybrid's chosen one, or the heritage's own.
func lineage() -> String:
	return hybrid if not hybrid.is_empty() else String(people().lineage)


## The heritage's traits, with a hybrid's lineage traits in place of the heritage's lineage's.
func traits() -> Array[String]:
	return Heritage.names_of(heritage, hybrid)


func size() -> String:
	return Heritage.usual_size(hybrid) if not hybrid.is_empty() else String(people().size)


func past() -> Dictionary:
	return Rulebook.origins()[origin]


func calling() -> Dictionary:
	return Rulebook.classes()[job]


func score(attribute: String) -> int:
	return int(people().array[attribute]) + int(spent.get(attribute, 0)) + int(bonus.get(attribute, 0))


func value(attribute: String) -> int:
	return Rulebook.mod_value(score(attribute))


func points_left() -> int:
	var left := int(people().bp)
	for attribute: String in spent:
		left -= int(spent[attribute])
	return left


## Put a point in, or take one of yours back. Heritage points can't be sold.
func spend(attribute: String, amount: int) -> bool:
	var after := int(spent.get(attribute, 0)) + amount
	if after < 0 or amount > points_left() or (amount > 0 and score(attribute) + amount > Rulebook.MAX_SCORE):
		return false
	spent[attribute] = after
	return true


## Skills you get without choosing.
func given_skills() -> Array[String]:
	var out: Array[String] = []
	for skill: String in people().skills + past().skills:
		if skill not in out:
			out.append(skill)
	if subclass == "Exalted" and not "ATT (Divinity)" in out:
		out.append("ATT (Divinity)")  # Herald's Presence
	if job == "Cleric" and calling_choice == "Forge" and not "INT (Knowledge)" in out:
		out.append("INT (Knowledge)")  # Smith's Faith
	var rogue: Array = {"Assassin": ["INT (Alchemy)"], "Saboteur": ["INT (Alchemy)"], "Chirurgeon": ["INT (Medicine)"],
		"Scout": ["INT (Survival)", "PER (Awareness)"]}.get(calling_choice, []) if job == "Rogue" else []
	for skill: String in rogue:
		if not skill in out:
			out.append(skill)  # Tools of the Trade, Demolitionist, Field Medic, Survivalist
	return out


## A Kensei keeps two Kensei weapons from the Fighter Arsenal, the kit's own first; nobody else has any.
func tidy_kensei() -> void:
	if subclass != "Kensei":
		kensei.clear()
		return
	var arsenal := WarPaths.arsenal()
	var kept: Array[String] = []
	for name in kensei:
		if name in arsenal and not name in kept:
			kept.append(name)
	var main := String(HeroKits.kit_hands(self).main)
	for name: String in [main] + arsenal:
		if kept.size() >= 2:
			break
		if name in arsenal and not name in kept:
			kept.append(name)
	kensei = kept.slice(0, 2)


## The choices still to make: [{from, options}]. When heritage and origin give the same
## skill, the second one becomes a free pick.
func skill_slots() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for options: Variant in people().choices:
		out.append({"from": heritage, "options": Rulebook.skills() if options is String else options})
	var both := {}
	for skill: String in people().skills + past().skills:
		both[skill] = true
	for i in int(people().skills.size() + past().skills.size()) - both.size():
		out.append({"from": origin, "options": Rulebook.skills()})
	for i in int(calling().skill_count):
		out.append({"from": job, "options": calling().skills if not calling().skills.is_empty() else Rulebook.skills()})
	for i in freed:
		if i < out.size():
			out[i].options = Rulebook.skills()
	return out


## A hero saved under the wiki's 33 skills, under the game's: the higher tier of any two that became
## one, and a skill or a Skill Advance to choose again for what that leaves over.
func _fold_skills() -> void:
	var slots := skill_slots()
	var old: Array[String] = []
	old.assign(picks + advances + specialties)
	if picks.is_empty() or (picks.size() == slots.size() and not old.any(func(s: String) -> bool: return Rulebook.FOLDS.has(s))):
		return
	var had: Array[String] = Rulebook.skills_as_written(heritage, origin)
	var written := had.map(Rulebook.fold)
	for skill in given_skills():
		if not skill in written:
			had.append(skill)  # from a subclass
	had.append_array(picks)
	var tiers := {}
	for skill: String in had + advances:
		if not skill.is_empty():
			var name := Rulebook.fold(skill)
			tiers[name] = maxi(int(tiers.get(name, 0)), int(skill in had) + advances.count(skill))
	# The heritage's choices are first and the class's last; what a repeated origin skill frees is between.
	var first: int = people().choices.size()
	var last := int(calling().skill_count)
	var wanted: Array[String] = []
	wanted.resize(slots.size())
	for i in picks.size():
		var to := i if i < picks.size() - last or i < first else slots.size() - (picks.size() - i)
		if to >= 0 and to < wanted.size():
			wanted[to] = Rulebook.fold(picks[i])
	picks.clear()
	var taken := given_skills()
	for i in wanted.size():
		if wanted[i] in taken:
			wanted[i] = ""
		picks.append(wanted[i])
		taken.append(wanted[i])
	for i in picks.size():
		if not picks[i].is_empty():
			continue
		if not i in freed:
			freed.append(i)
		owed_picks.append(i)
		var any := options_for(i)
		var fitting := any.filter(func(s: String) -> bool: return s in calling().skills)
		picks[i] = (fitting if not fitting.is_empty() else any)[0]
	var before := advances.size()
	advances.clear()
	for skill: String in tiers:
		for n in int(tiers[skill]) - int(skill in given_skills() or skill in wanted):
			advances.append(skill)
	owed_advances += before - advances.size()
	var deft: Array[String] = []
	for skill in specialties:
		if not Rulebook.fold(skill) in deft:
			deft.append(Rulebook.fold(skill))
	specialties = deft
	if job == "Rogue":
		tidy_rogue()


## What slot `index` may hold, given everything else on the sheet.
func options_for(index: int) -> Array[String]:
	var taken := given_skills()
	for i in picks.size():
		if i != index:
			taken.append(picks[i])
	var out: Array[String] = []
	for skill: String in skill_slots()[index].options:
		if skill not in taken:
			out.append(skill)
	return out


## Keep the sheet legal after a change of heritage, origin or class.
func tidy() -> void:
	for attribute: String in spent.keys():
		spent[attribute] = clampi(spent[attribute], 0, maxi(0, Rulebook.MAX_SCORE - int(people().array[attribute])))
	for attribute: String in spent.keys():
		if points_left() < 0:
			spent[attribute] = maxi(0, int(spent[attribute]) + points_left())
	var wanted := picks.duplicate()
	picks.clear()
	for i in skill_slots().size():
		picks.append("")
	for i in picks.size():
		var options := options_for(i)
		picks[i] = wanted[i] if i < wanted.size() and wanted[i] in options else options[0]
	var shop: Dictionary = calling().get("simple_gear", {})
	bought.assign(bought.filter(func(item: String) -> bool: return shop.has(item)))  # another class's are gone
	tidy_feats()
	tidy_heritage()


## The choices inside heritage traits: none for a heritage without them, a sensible one if missing.
func tidy_heritage() -> void:
	if not Heritage.can_cross(heritage, hybrid):
		hybrid = ""
	var traits := traits()
	if "Beneficial Mutation" in traits:
		if not mutation in Heritage.MUTATIONS:
			mutation = Heritage.FIRST_MUTATION
			mutation_rolled = false
	else:
		mutation = ""
		mutation_rolled = false
		mutation_owed = false
	if "Natural Adaptation" in traits:
		var kept: Array[String] = []
		for id in forms:
			if id in Heritage.FORMS and not id in kept:
				kept.append(id)
		if kept.is_empty():
			kept.append("sturdy")
		forms.assign(kept.slice(0, Heritage.forms_allowed(level)))
	else:
		forms.clear()
	breath = (breath if breath in Heritage.BREATHS else "Heat") if "Draconic Line" in traits else ""
	mask = (mask if mask in Heritage.MASKS else "iron") if "Many Masks" in traits else ""
	essence = (essence if essence in Heritage.ESSENCES else "desert") if "Lingering Essence" in traits else ""
	if not "Sworn" in traits:
		sworn = ""
	if not "Warding Charm" in traits:
		charms.clear()
	var k := talents.find(ambition) if not ambition.is_empty() else -1
	if "Ambitious" in traits:
		if k < 0:
			ambition = ""
			var pick := _ambition_default()
			if not pick.is_empty():
				take_talent(Talents.id_of(pick), Talents.choice_of(pick))
				ambition = talents[-1]
	else:
		if k >= 0:
			drop_talent(k)
		ambition = ""


## What the Tiriande's Ambitious Talent can be: "id" or "id:choice", whatever they could take now.
## The Attribute Score Increase is left out: the Build Points do that job at creation.
func ambition_options() -> Array[String]:
	var trial := self
	var k := talents.find(ambition) if not ambition.is_empty() else -1
	if k >= 0:
		trial = CharacterSheet.from_dict(to_dict())
		trial.drop_talent(k)
		trial.ambition = ""
	var out: Array[String] = []
	for id in Talents.open_for(trial):
		if id == "attribute_increase":
			continue
		if Talents.DATA[id].has("choice"):
			for choice in Talents.choices(trial, id):
				out.append("%s:%s" % [id, choice])
		else:
			out.append(id)
	return out


## Take this Talent as the Tiriande's Ambitious one, in place of the last.
func take_ambition(entry: String) -> void:
	var k := talents.find(ambition) if not ambition.is_empty() else -1
	if k >= 0:
		drop_talent(k)
	take_talent(Talents.id_of(entry), Talents.choice_of(entry))
	ambition = talents[-1]


func _ambition_default() -> String:
	var wanted: Array = Talents.DEFAULTS.get(job, []).duplicate()
	wanted.append_array(["toughness", "durable"])
	var options := ambition_options()
	for id: String in wanted:
		for entry in options:
			if Talents.id_of(entry) == id:
				return entry
	return options[0] if not options.is_empty() else ""


## A Fighter has a Calling and as many Feats as their level allows; a Paladin an Oath, a Fighting
## Style from level 2, and spells. Nobody else has any of these.
func tidy_feats() -> void:
	if not Spells.casts_spells(job):
		spells.clear()
		rituals.clear()
	if Spells.styles(job).is_empty():
		style = ""
	if job != "Wizard":
		colour = ""
	elif not colour in Spells.WIZARD_COLOURS:
		colour = Spells.WIZARD_COLOURS[0]
	if job != "Cleric":
		channel = ""
	elif not channel in channels():
		channel = channels()[0]
	tidy_ranger()
	if job != "Wizard" or calling_choice != "Bladesinger" or not blade in Catalog.blades():
		blade = ""
	if Spells.casts_spells(job):
		feats.clear()
		tidy_spells()
		return
	if job != "Rogue":
		exploits.clear()
		specialties.clear()
	else:
		feats.clear()
		tidy_rogue()
		return
	if job != "Fighter":
		calling_choice = ""
		subclass = ""
		kensei.clear()
		feats.clear()
		return
	if not calling_choice in Feats.CALLINGS:
		calling_choice = Feats.CALLINGS.keys()[0]
	if level < Feats.SUBCLASS_AT:
		subclass = ""
	elif not subclass in Feats.SUBCLASSES:
		subclass = "Warmonger"  # training asks; anyone not asked fights as the class page's own
	tidy_kensei()
	var open := Feats.open_at(level)
	var kept: Array[String] = []
	for id in feats:
		if id in open and not id in kept:
			kept.append(id)
	for id in open:
		if kept.size() >= Feats.count(level, subclass):
			break
		if not id in kept:
			kept.append(id)
	feats = kept.slice(0, Feats.count(level, subclass))


## A Ranger's subclass choices: kept if still theirs, else the first; nobody else has any.
func tidy_ranger() -> void:
	var mine: Array = RangerPaths.CHOICES.get(calling_choice, []) if job == "Ranger" else []
	for key: String in ["prey", "tactic", "constellation", "imbue"]:
		var options: Array = []
		for choice: Array in mine:
			if choice[0] == key and level >= int(choice[3]):
				options = choice[1]
		var now := String(get(key))
		set(key, now if now in options else (String(options[0]) if not options.is_empty() else ""))


## The Oath or Domain, Style, and spells up to the class table, keeping what was chosen.
func tidy_spells() -> void:
	var callings: Dictionary = Spells.CALLINGS[job]
	if not calling_choice in callings:
		calling_choice = callings.keys()[0]
	if Spells.styles(job).is_empty() or level < 2:
		style = ""
	elif not style in Spells.styles(job):
		style = Spells.styles(job).keys()[0]
	var kept: Array[String] = []
	for cantrips: bool in [true, false]:
		var open := Spells.open_to(job, calling_choice, level, cantrips, spell_colours())
		var limit := spell_choices(cantrips)
		var mine: Array[String] = []
		for id in spells:
			if id in open and not id in mine and mine.size() < limit:
				mine.append(id)
		for id in open:
			if mine.size() >= limit:
				break
			if not id in mine:
				mine.append(id)
		kept.append_array(mine)
	kept.append_array(Spells.granted(job, calling_choice, level))
	# Keep the order they had: the bar follows it.
	var ordered: Array[String] = []
	for id in spells:
		if id in kept and not id in ordered:
			ordered.append(id)
	for id in kept:
		if not id in ordered:
			ordered.append(id)
	spells = ordered
	tidy_rituals()


## Class rituals up to the table's Rituals Known, keeping what was chosen.
func tidy_rituals() -> void:
	var open := Rituals.choosable(job, level)
	var kept: Array[String] = []
	for id in rituals:
		if id in open and not id in kept and kept.size() < Rituals.known_count(job, level):
			kept.append(id)
	for id in open:
		if kept.size() >= Rituals.known_count(job, level):
			break
		if not id in kept:
			kept.append(id)
	rituals = kept


## The colours a caster draws on beyond their class's own: the Wizard's second, and from level 3
## an Evoker's other one of Red and Black.
func spell_colours() -> Array[String]:
	var out: Array[String] = []
	if casts():
		for c in talent_choices("mana_specialization"):
			out.append(c)  # Mana Specialization
	if job != "Wizard" or colour.is_empty():
		return out
	out.append(colour)
	if calling_choice == "Evoker" and level >= 3:
		out.append("Black" if colour == "Red" else "Red")
	if calling_choice == "Abjurer" and level >= 3:
		out.append("Green" if colour == "White" else "White")
	return out


## Spells chosen (not given by the Oath or Domain), cantrips or not.
func chosen_spells(cantrips: bool) -> Array[String]:
	var gifts := Spells.granted(job, calling_choice, MAX_LEVEL)
	return spells.filter(func(id: String) -> bool:
		return not id in gifts and (int(Spells.DIVINE[id].level) == 0) == cantrips)


## What a Cleric's Channel Divinity button can call on: Destroy the Profane, and the Domain's own.
func channels() -> Array[String]:
	var out: Array[String] = ["destroy_the_profane"]
	var own: String = {"Hearth": "warmth_of_home", "Life": "preserve_life", "War": "guided_strike", "Solar": "radiance_of_the_dawn"}.get(calling_choice, "")
	if not own.is_empty():
		out.append(own)
	return out


## How many cantrips or spells the hero picks: the class table, less what the Oath or Domain gives,
## which counts toward it (so every caster fits their buttons). Camp spells take no button and don't.
func spell_choices(cantrips: bool) -> int:
	var given := Spells.granted(job, calling_choice, level).filter(func(id: String) -> bool:
		return (int(Spells.DIVINE[id].level) == 0) == cantrips and not Spells.DIVINE[id].get("camp", false))
	return maxi(spell_limit(cantrips) - given.size(), 0)


## How many cantrips, or spells known or prepared, the class table allows now.
func spell_limit(cantrips: bool) -> int:
	return Spells.table(job, "cantrips" if cantrips else "spells", level)


func problems() -> Array[String]:
	var out: Array[String] = []
	if name.strip_edges().is_empty():
		out.append("Give your character a name.")
	if points_left() > 0:
		out.append("Spend %d more Build Point%s." % [points_left(), "" if points_left() == 1 else "s"])
	if primary == secondary:
		out.append("Choose two different Alignment colours.")
	return out


## The Thief from level 2, Exploits up to the class table, and Specialist skills from those trained.
func tidy_rogue() -> void:
	if level < RoguePaths.SUBCLASS_AT:
		calling_choice = ""
	elif not calling_choice in Exploits.CALLINGS:
		calling_choice = "Thief"
	var given := String(Exploits.GIVEN.get(calling_choice, ""))
	var open := Exploits.open_at(level)
	var kept: Array[String] = []
	for id in exploits:
		if id in open and not id in kept and id != given:
			kept.append(id)
	for id in open:
		if kept.size() >= Exploits.known_count(level):
			break
		if not id in kept and id != given:
			kept.append(id)
	exploits = kept.slice(0, Exploits.known_count(level))
	if not given.is_empty():
		exploits.append(given)  # Field Medic, Sabotage: known free
	var mine := skills()
	var chosen: Array[String] = []
	for skill in specialties:
		if skill in mine and not skill in chosen:
			chosen.append(skill)
	for skill: String in Exploits.SPECIALTIES + mine:
		if chosen.size() >= Exploits.specialty_count(level):
			break
		if skill in mine and not skill in chosen:
			chosen.append(skill)
	specialties = chosen.slice(0, Exploits.specialty_count(level))


# --- Worked out ---

## The Exploits a Rogue chose: all they know, less what their subclass gives.
func chosen_exploits() -> Array[String]:
	var given := String(Exploits.GIVEN.get(calling_choice, ""))
	return exploits.filter(func(id: String) -> bool: return id != given)


## The Rogue's Specialist skills, and a Scout's Survival and Awareness besides.
func all_specialties() -> Array[String]:
	var out := specialties.duplicate()
	if job == "Rogue" and calling_choice == "Scout":
		for skill: String in ["INT (Survival)", "PER (Awareness)"]:
			if not skill in out:
				out.append(skill)
	return out


func skills() -> Array[String]:
	return given_skills() + picks


func trained(skill: String) -> bool:
	return skill_tier(skill) >= 1


## 0 untrained, 1 Trained, 2 Adept, 3 Expert: Skill Advances step a skill up from wherever it was.
func skill_tier(skill: String) -> int:
	return (1 if skill in skills() else 0) + advances.count(skill) + int(skill.begins_with("PER") and has_talent("scrutinous")) \
		+ int(not mask.is_empty() and String(Heritage.MASKS.get(mask, ["", ""])[1]) == skill)  # Many Masks


## The highest tier a skill can reach at this level.
func tier_cap() -> int:
	return 2 if level < 5 else 3


## Can a Skill Advance go on this skill now?
func can_advance(skill: String) -> bool:
	return skill_tier(skill) < tier_cap()


# --- Levels ---

const MAX_LEVEL := 5
const CARRY := 2                   ## inventory slots a tier of STR (Athletics) adds
const TRAINING_PER_LEVEL := 20     ## coin, times the new level

## The Experience it takes to reach a level, all told: each level costs Milestones (100 EXP) equal to the one before.
static func exp_for(p_level: int) -> int:
	return 50 * p_level * (p_level - 1)


## The level this hero's Experience would take them to, with training.
func ready_level() -> int:
	var to := level
	while to < MAX_LEVEL and exp >= exp_for(to + 1):
		to += 1
	return to


func training_cost() -> int:
	var cost := 0
	for next in range(level + 1, ready_level() + 1):
		if next > free_to:  # an heir's first training, to the level they came in at, is free
			cost += TRAINING_PER_LEVEL * next
	return cost


## The Experience still wanted for the next level, or 0 at the top.
func exp_to_next() -> int:
	return 0 if level >= MAX_LEVEL else maxi(exp_for(level + 1) - exp, 0)


## Up a level: a roll of the Hit Die and the CON Mod Value, never less than 1. Hands back the HP gained.
func gain_level(roll: int) -> int:
	var gained := maxi(roll + value("CON"), 1)
	hp_gained.append(gained)
	level += 1
	return gained


## A companion at another hero's level, with the average of every Hit Die (half its size + 1).
func at_level(p_level: int) -> void:
	while level < mini(p_level, MAX_LEVEL):
		gain_level(int(calling().hit_die) / 2 + 1)
	tidy_feats()
	tidy_talents()


# --- Talents ---

func has_talent(id: String) -> bool:
	return talents.any(func(entry: String) -> bool: return Talents.id_of(entry) == id)


## What was chosen with each time this Talent was taken.
func talent_choices(id: String) -> Array[String]:
	var out: Array[String] = []
	for entry in talents:
		if Talents.id_of(entry) == id and entry.contains(":"):
			out.append(Talents.choice_of(entry))
	return out


## Take a Talent. choice: a weapon, colour, damage type or class, if it asks for one. raise: the
## attribute it raises, if it offers a few. The Attribute Score Increase's choice reads "STR+2,DEX+1".
## The entry keeps what it really gave (none past 20), so a swap can take exactly that off:
## "slasher:DEX", "war_caster:CON+1,WIS+1", "attribute_increase:STR+1,DEX+1"; "none" for nothing.
func take_talent(id: String, choice := "", raise := "") -> void:
	var t: Dictionary = Talents.DATA[id]
	var ups := {}
	if id == "attribute_increase":
		for part in choice.split(","):
			ups[part.get_slice("+", 0)] = int(part.get_slice("+", 1))
	elif t.get("both", false):
		for attribute in Talents.raises(self, id):
			ups[attribute] = 1
	elif t.has("raise"):
		raise = raise if raise else Talents.raises(self, id)[0]
		ups[raise] = 1
	var given: Array[String] = []
	for attribute: String in ups:
		var gain := mini(int(ups[attribute]), maxi(Talents.MOST - score(attribute), 0))
		if gain > 0:
			bonus[attribute] = int(bonus.get(attribute, 0)) + gain
			given.append("%s+%d" % [attribute, gain])
	if id == "attribute_increase" or t.get("both", false):
		choice = ",".join(given) if not given.is_empty() else "none"
	elif t.has("raise"):
		choice = raise if not given.is_empty() else ""
	talents.append(id + (":" + choice if choice else ""))


## What a Talent entry gave: attribute -> points. Ones taken before entries kept it gave it all.
func talent_gains(entry: String) -> Dictionary:
	var id := Talents.id_of(entry)
	var choice := Talents.choice_of(entry)
	var out := {}
	if choice.contains("+"):
		for part in choice.split(","):
			out[part.get_slice("+", 0)] = int(part.get_slice("+", 1))
	elif id == "war_caster" and choice.is_empty():
		for attribute in Talents.raises(self, id):
			out[attribute] = 1  # from before War Caster kept what it gave
	elif Talents.DATA[id].has("raise") and choice in Rulebook.ATTRIBUTES:
		out[choice] = 1
	return out


## Put the k-th Talent aside: what it raised comes off.
func drop_talent(k: int) -> void:
	var gains := talent_gains(talents[k])
	for attribute: String in gains:
		var left := maxi(int(bonus.get(attribute, 0)) - int(gains[attribute]), 0)
		if left > 0:
			bonus[attribute] = left
		else:
			bonus.erase(attribute)
	talents.remove_at(k)


## Why the k-th Talent can't be swapped for this one, or "".
func swap_problem(k: int, id: String, choice := "", raise := "") -> String:
	var trial := CharacterSheet.from_dict(to_dict())
	trial.drop_talent(k)
	var why := Talents.refusal(trial, id)
	if not why.is_empty():
		return "%s %s" % [Talents.title(id), why]
	if Talents.DATA[id].has("choice") and not choice in Talents.choices(trial, id):
		return "%s can't be taken for %s" % [Talents.title(id), choice]
	trial.take_talent(id, choice, raise)
	for entry in trial.talents:
		var unmet := Talents.unmet(trial, Talents.id_of(entry))
		if not unmet.is_empty():
			return "%s %s" % [Talents.title(Talents.id_of(entry)), unmet]
	return ""


## The k-th Talent for another. Check swap_problem first.
func swap_talent(k: int, id: String, choice := "", raise := "") -> void:
	var was_ambition := talents[k] == ambition
	drop_talent(k)
	take_talent(id, choice, raise)
	if was_ambition:
		ambition = talents[-1]  # the Tiriande's Ambitious Talent, swapped


## A companion past level 4 who never chose: Talents.DEFAULTS, or Toughness and Durable.
func tidy_talents() -> void:
	if level < 4 or not improved.is_empty():
		return
	var wanted: Array = Talents.DEFAULTS.get(job, []).duplicate()
	wanted.append_array(["toughness", "durable"])
	for id: String in wanted:
		if improved.size() >= 2:
			break
		if not Talents.refusal(self, id).is_empty():
			continue
		var options := Talents.choices(self, id)
		if id == "weapon_discipline":
			var main := String(HeroKits.kit_hands(self).main)
			if main in options:
				options.assign([main])
		take_talent(id, options[0] if not options.is_empty() else "")
		improved.append("talent")


## 1 Simple, 2 Advanced, 3 Elite: what this hero can use from the class's Arsenal (weapons and shields)
## or Armory (armour).
func gear_tier(catalog: String) -> int:
	var tier := 1
	if catalog == "armory" and calling_choice == "Ironclad Protector":
		return mini(2 + gear_steps.count(catalog), 3)  # starts Adept in the Fighter Armory
	var adept: Dictionary = HeroKits.ADEPT_AT.get(job, {})
	if adept.has(catalog) and level >= int(adept[catalog]):
		tier += 1
	if catalog == "arsenal" and job == "Cleric" and calling_choice == "War":
		tier += 1  # War Priest
	return mini(tier + gear_steps.count(catalog), 3)  # the Improvement's gear steps


## What Catalog.usable() needs to know about this hero.
func proficiency() -> Dictionary:
	return {"job": job, "level": level, "arsenal": gear_tier("arsenal"), "armory": gear_tier("armory"), "equipment": gear_tier("equipment"),
		"magpie": calling_choice == "Thief" and level >= 4,
		"blade": blade if job == "Wizard" and calling_choice == "Bladesinger" and level >= ArcanePaths.SUBCLASS_AT else "",
		"light_armour": job == "Wizard" and calling_choice == "Bladesinger" and level >= ArcanePaths.SUBCLASS_AT,
		"also": quartermaster()}


## Quartermaster: another class -> the tier of its Arsenal and Armory this hero can use.
func quartermaster() -> Dictionary:
	var out := {}
	for job_name in talent_choices("quartermaster"):
		out[job_name] = int(out.get(job_name, 0)) + 1
	return out


func can_use(item_name: String) -> bool:
	return Catalog.usable(item_name, proficiency())


func gear() -> Array:
	if shopped:
		return bought.duplicate()
	return HeroKits.KITS[job].gear if HeroKits.KITS.has(job) else []


## What a piece costs from the class's Simple gear.
func price(item: String) -> int:
	return int(calling().get("simple_gear", {}).get(item, {}).get("price", 0))


func max_hp() -> int:
	var hp := int(calling().hit_die) + value("CON")
	if lineage() == "Dwarf":
		hp += 2 if heritage == "Cragmaw" else 1
	if trained("CON (Endurance)"):
		hp += 2
	for gained in hp_gained:
		hp += gained
	if has_talent("toughness"):
		hp += Talents.TOUGH * level
	return maxi(hp - injuries, 1)


func hit_dice() -> Array[int]:
	var out: Array[int] = [int(calling().hit_die)]
	if trained("CON (Endurance)"):
		out.append(6)
	if mutation == "thickened_skin":
		out.append(6)  # while it lasts
	if lineage() == "Dwarf":
		out.append(6 if heritage == "Cragmaw" else 4)
	if has_talent("toughness"):
		out.append(12)
		if level >= 5:
			out.append(12)
	return out


func phase() -> int:
	return Rulebook.phase(score("DEX"))


## How much they can carry: STR, and more for each tier of Athletics. What's worn takes no room.
func inventory_slots() -> int:
	var slots := score("STR") + (Talents.DRILL_STR if has_talent("drill_routine") else 0)  # Drill Routine
	slots *= 2 if "equine" in forms else 1  # the Shifter's Equine form
	if heritage == "Pixie":
		slots = maxi(floori(slots / 2.0), 1)  # Pixie Wings
	return slots + CARRY * skill_tier("STR (Athletics)")


func follower_capacity() -> int:
	return ceili(score("CHA") / 2.0)


func casts() -> bool:
	var at := int(calling().source_level)
	return at > 0 and level >= at


## Class mana dice: the class table's, which for a Paladin grows with level.
func class_mana_dice() -> int:
	if Spells.casts_spells(job):
		return Spells.table(job, "mana", level)
	return int(calling().mana_dice)


## [how many, how many sides]. Empty if this character has no mana at level 1.
func mana_pool() -> Array[int]:
	var bonus := (1 if lineage() in ["Elf", "Sliverkin"] else 0) + (1 if heritage == "Ash Elf" else 0) + (1 if has_talent("arcanist") else 0)  # Magic Ancestry, Living Mana
	var sides := maxi(value("ESS") * 2, 4)
	if heritage == "Gempalm":
		sides = mini(sides + 2, 12)  # Palm Stones
	var out: Array[int] = []
	if casts():
		out = [maxi(value("ESS") + class_mana_dice() + bonus, 1), sides]
	elif heritage == "Ash Elf":
		out = [1, sides]
	return out


func casting_attribute() -> String:
	return "WIS" if calling().source in ["Arcane", "Primordial"] else "ATT"


func spell_dc() -> int:
	return score(casting_attribute()) + Rulebook.TRAINED if casts() else 0


func wealth() -> int:
	var gold := Rulebook.STARTING_GOLD
	for item: String in gear():
		gold -= price(item)
	return gold + (50 if heritage == "Amber Elf" else 0)


## worn: the names of what's on; null for the starting kit.
func armour(worn: Variant = null) -> Dictionary:
	for item: String in (gear() if worn == null else worn):
		var e := Catalog.entry(item, job)
		if Catalog.is_armour(e):
			return e
	return {"armour": "None", "ar": 0}


## Everything added to the d20: {dice: [signed sides], flat}. worn as for armour().
func defense(on: Variant = null) -> Dictionary:
	var worn := armour(on)
	var dice: Array[int] = []
	match worn.armour:
		"Heavy":
			dice = [value("CON") * 2]
		"Medium":
			dice = [mini(value("DEX") * 2, 6), mini(value("CON") * 2, 6)]
		_:
			dice = [value("CON" if heritage == "Lithos" and worn.armour == "None" else "DEX") * 2]  # Stone Body: as Heavy armour does
	if heritage == "Ironheart" and worn.armour in ["Medium", "Heavy"]:
		dice.append(4)
	var flat := int(worn.ar) + (1 if lineage() == "Raask" else 0)  # Scales
	if (lineage() == "Vifaru" or heritage == "Scarab") and not worn.armour in ["Medium", "Heavy"]:
		flat += 1  # Thick Hide, Shell Wings
	if heritage == "Magnis":
		flat += 1  # Self-Tempering, each camp
	for item: String in (gear() if on == null else on):
		flat += int(Catalog.entry(item, job).get("shield", 0))
	return {"dice": dice.filter(func(d: int) -> bool: return d != 0), "flat": flat}


func defense_text() -> String:
	var out := "d20"
	for sides: int in defense().dice:
		out += " %s d%d" % ["+" if sides > 0 else "-", absi(sides)]
	return out + (" + %d" % defense().flat if defense().flat > 0 else "")


## The average of what defense() adds to the d20.
func defense_bonus(worn: Variant = null) -> float:
	var d := defense(worn)
	var total := float(d.flat)
	for sides: int in d.dice:
		total += signf(sides) * (absi(sides) + 1) / 2.0
	return total


# --- Saving, random ---

func to_dict() -> Dictionary:
	return {"name": name, "heritage": heritage, "origin": origin, "job": job, "spent": spent, "picks": picks,
		"language": language, "primary": primary, "secondary": secondary, "faction": faction,
		"id": id, "level": level, "exp": exp, "hp_gained": hp_gained, "bonus": bonus, "advances": advances, "freed": freed, "owed_picks": owed_picks, "owed_advances": owed_advances, "deaths": deaths, "kit": kit, "influence": influence, "standing": standing, "promotions": promotions, "limelight": limelight, "wanted": wanted, "banned": banned, "calling": calling_choice, "feats": feats, "spells": spells, "style": style, "colour": colour, "channel": channel, "forge": forge, "prey": prey, "tactic": tactic, "constellation": constellation, "imbue": imbue, "blade": blade, "subclass": subclass, "kensei": kensei, "exploits": exploits, "specialties": specialties, "talents": talents, "gear_steps": gear_steps, "improved": improved, "layout": layout, "shopped": shopped, "bought": bought, "waiting": waiting, "debts": debts, "injuries": injuries, "shut_out": shut_out, "crafting": crafting, "beast": beast, "kennel": kennel,
		"mutation": mutation, "mutation_rolled": mutation_rolled, "mutation_owed": mutation_owed, "forms": forms, "breath": breath, "ambition": ambition, "hybrid": hybrid,
		"mask": mask, "essence": essence, "sworn": sworn, "charms": charms, "luck": luck, "rituals": rituals, "mastered": mastered, "studying": studying, "ritual_book": ritual_book, "grove": grove, "mount": mount, "silvered": silvered,
		"line": line, "free_to": free_to, "legacy": legacy, "retiring": retiring}


static func from_dict(from: Dictionary) -> CharacterSheet:
	var sheet := CharacterSheet.new()
	for key: String in ["name", "heritage", "origin", "job", "language", "primary", "secondary", "faction"]:
		sheet.set(key, from.get(key, sheet.get(key)))
	for attribute: String in from.get("spent", {}):
		sheet.spent[attribute] = int(from.spent[attribute])  # JSON turns ints into floats
	sheet.picks.assign(from.get("picks", []))
	sheet.id = str(from.get("id", ""))
	sheet.line = str(from.get("line", ""))
	sheet.free_to = int(from.get("free_to", 0))
	sheet.legacy.assign(from.get("legacy", []))
	sheet.retiring = bool(from.get("retiring", false))
	sheet.level = int(from.get("level", 1))
	sheet.exp = int(from.get("exp", 0))
	for gained: Variant in from.get("hp_gained", []):
		sheet.hp_gained.append(int(gained))
	for attribute: String in from.get("bonus", {}):
		sheet.bonus[attribute] = int(from.bonus[attribute])
	sheet.advances.assign(from.get("advances", []))
	for i: Variant in from.get("freed", []):
		sheet.freed.append(int(i))
	for i: Variant in from.get("owed_picks", []):
		sheet.owed_picks.append(int(i))
	sheet.owed_advances = int(from.get("owed_advances", 0))
	sheet.deaths = int(from.get("deaths", 0))
	sheet.kit = str(from.get("kit", ""))
	for town: String in from.get("influence", {}):
		sheet.influence[town] = int(from.influence[town])
	for id: String in from.get("standing", {}):
		sheet.standing[id] = int(from.standing[id])
	for id: String in from.get("promotions", {}):
		sheet.promotions[id] = int(from.promotions[id])
	sheet.limelight = int(from.get("limelight", 0))
	for town: String in from.get("wanted", {}):
		sheet.wanted[town] = int(from.wanted[town])
	sheet.banned.assign(from.get("banned", []))
	sheet.calling_choice = str(from.get("calling", ""))
	sheet.feats.assign(from.get("feats", []))
	sheet.spells.assign(from.get("spells", []))
	sheet.style = str(from.get("style", ""))
	sheet.colour = str(from.get("colour", ""))
	sheet.channel = str(from.get("channel", ""))
	sheet.forge = str(from.get("forge", ""))
	sheet.prey = str(from.get("prey", ""))
	sheet.tactic = str(from.get("tactic", ""))
	sheet.constellation = str(from.get("constellation", ""))
	sheet.imbue = str(from.get("imbue", ""))
	sheet.blade = str(from.get("blade", ""))
	sheet.subclass = str(from.get("subclass", ""))
	sheet.kensei.assign(from.get("kensei", []))
	sheet.exploits.assign(from.get("exploits", []))
	sheet.specialties.assign(from.get("specialties", []))
	sheet.talents.assign(from.get("talents", []))
	sheet.gear_steps.assign(from.get("gear_steps", []))
	sheet.improved.assign(from.get("improved", []))
	sheet.layout = (from.get("layout", {}) as Dictionary).duplicate(true)
	sheet.shopped = bool(from.get("shopped", false))
	sheet.bought.assign(from.get("bought", []))
	sheet.waiting.assign(from.get("waiting", []))
	for key: String in from.get("debts", {}):
		sheet.debts[key] = int(from.debts[key])  # JSON turns ints into floats
	sheet.injuries = int(from.get("injuries", 0))
	sheet.shut_out = bool(from.get("shut_out", false))
	sheet.mutation = str(from.get("mutation", ""))
	sheet.mutation_rolled = bool(from.get("mutation_rolled", false))
	sheet.mutation_owed = bool(from.get("mutation_owed", false))
	sheet.forms.assign(from.get("forms", []))
	sheet.breath = str(from.get("breath", ""))
	sheet.ambition = str(from.get("ambition", ""))
	sheet.hybrid = str(from.get("hybrid", ""))
	sheet.mask = str(from.get("mask", ""))
	sheet.essence = str(from.get("essence", ""))
	sheet.sworn = str(from.get("sworn", ""))
	sheet.luck = clampi(int(from.get("luck", 0)), 0, Luck.MOST)
	sheet.rituals.assign(from.get("rituals", []))
	sheet.mastered.assign(from.get("mastered", []))
	sheet.studying.assign(from.get("studying", []))
	sheet.ritual_book.assign(from.get("ritual_book", []))
	sheet.grove = String(from.get("grove", ""))
	sheet.silvered = bool(from.get("silvered", false))
	var horse: Dictionary = from.get("mount", {})
	if not horse.is_empty() and Mounts.KINDS.has(String(horse.get("kind", ""))):
		sheet.mount = {"kind": String(horse.kind), "name": String(horse.get("name", "Bramble"))}
	sheet.charms.assign(Array(from.get("charms", [])).map(func(n: Variant) -> String: return str(n)))
	var bench: Dictionary = from.get("crafting", {})
	if not bench.is_empty():
		sheet.crafting = {"name": str(bench.name), "price": int(bench.price), "progress": int(bench.progress)}
	var walking: Dictionary = from.get("beast", {})
	if not walking.is_empty():
		sheet.beast = {"kind": str(walking.kind), "name": str(walking.name)}
	for kept: Dictionary in from.get("kennel", []):
		sheet.kennel.append({"kind": str(kept.kind), "name": str(kept.name)})
	sheet._fold_skills()
	if sheet.level >= 4 and not from.has("improved"):
		sheet.improved.assign(["earlier"])  # improved before there were Talents
	if sheet.job == "Fighter" and (sheet.feats.is_empty() or sheet.level >= Feats.SUBCLASS_AT and sheet.subclass.is_empty()) or Spells.casts_spells(sheet.job) and sheet.calling_choice.is_empty() \
			or sheet.job == "Wizard" and sheet.colour.is_empty() or sheet.job == "Cleric" and sheet.channel.is_empty() \
			or sheet.job == "Rogue" and sheet.specialties.is_empty():
		sheet.tidy_feats()  # saved before Fighters had Feats, casters an Oath or Domain, or Rogues Specialist
	sheet.tidy_heritage()  # saved before heritage traits were in
	if not from.has("rituals"):
		sheet.tidy_rituals()  # saved before rituals were in
	return sheet


static func random(rng: RandomNumberGenerator) -> CharacterSheet:
	var any := func(options: Array) -> Variant: return options[rng.randi_range(0, options.size() - 1)]
	var sheet := CharacterSheet.new()
	sheet.name = any.call(HeroKits.NAMES)
	sheet.heritage = any.call(Rulebook.heritages().keys())
	sheet.origin = any.call(Rulebook.origins().keys())
	sheet.job = any.call(HeroKits.KITS.keys())
	sheet.settle_language(any.call(Rulebook.languages()))
	sheet.primary = any.call(Rulebook.colours())
	sheet.secondary = any.call(Rulebook.colours().filter(func(c: String) -> bool: return c != sheet.primary))
	sheet.faction = any.call(Rulebook.faction_names())
	sheet.tidy()
	for i in sheet.picks.size():
		sheet.picks[i] = any.call(sheet.options_for(i))
	# Random, but not foolish: most points go where the class needs them.
	while sheet.points_left() > 0:
		var wants: Array = HeroKits.KITS[sheet.job].wants if rng.randf() < 0.8 else Rulebook.ATTRIBUTES
		sheet.spend(any.call(wants), 1)
	return sheet


## Most heritages have a usual homeland. Where the wiki leaves it open, use `fallback`.
func settle_language(fallback := "Tiriandi") -> void:
	language = people().language if people().language in Rulebook.languages() else fallback
