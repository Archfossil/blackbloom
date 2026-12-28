class_name Board
## The contract board in every town: jobs put up by the town's Factions, the town itself or its Great
## House, each with a rank die (d4 to d12) that sets its pay, its Limelight, how far away it is and how
## deep its dungeon goes. See the wiki's Quest Contracts, and docs/DESIGN.md, "The contract board".
##
## A job is a dictionary that lays itself over the town's own contract (Run.job_info): the same keys
## (name, place, pay, die, client, client_name, he/him/his, days, way, trip, job_text, done, done_line,
## still, intro, tension, cut) and its own: board, kind, region, cards, limelight, seed, opening.

const RANKS: Array[int] = [4, 6, 8, 10, 12]
## The wiki's offer table: pay for the party, and the Limelight bonus once the job is known.
const PAY := {4: 100, 6: 200, 8: 350, 10: 550, 12: 800}
const LIMELIGHT := {4: 1, 6: 1, 8: 2, 10: 2, 12: 3}
## Days out to the place, one way: two road cards a day.
const TRAVEL := {4: 1, 6: 1, 8: 2, 10: 2, 12: 3}
const CARDS_A_DAY := 2
## How awake the place is before the road has its say.
const TENSION := {4: 25.0, 6: 35.0, 8: 45.0, 10: 50.0, 12: 55.0}
## The wiki's Tension Die: the most a job's place can wake. A d4 never gets past Stirring.
const CAP := {4: 45.0, 6: 55.0, 8: 70.0, 10: 85.0, 12: 100.0}
## The wiki's Serenity, while the party is away: the mindless dead forget them overnight; the cunning
## calm a step a day.
const SERENITY := {"crypt": "mindless", "wildwood": "cunning", "deep": "cunning"}
## How the board names each die, so nobody needs to know the dice to read it.
const DIFFICULTY := {4: "Easy", 6: "Challenging", 8: "Difficult", 10: "Dangerous", 12: "Extreme"}
## Said once at the foot of the board.
const TENSION_TEXT := "At higher Tension, monsters gain new abilities, are harder to negotiate with and more difficult to fight, and new traps and deadly events may spring up around you. A place with a higher most Tension can grow more hostile than one with a lower cap. There is a trade-off: higher Tension also brings more lucrative treasure. How much risk is worth the reward?"


static func difficulty(die: int) -> String:
	return DIFFICULTY.get(die, "Easy")


## "Most Tension 45 (Stirring)": how hostile the place can grow.
static func tension_line(die: int) -> String:
	var cap: float = CAP.get(die, 100.0)
	var tier := 0
	for i in Tension.TIER_FLOOR.size():
		if cap >= Tension.TIER_FLOOR[i]:
			tier = i
	return "Most Tension %d (%s)" % [roundi(cap), Tension.TIER_NAME[tier]]


## A Nemesis already hunting the place when you arrive: the chance at each die, its Charge, and the
## shape that suits the region.
const NEMESIS_CHANCE := {10: 1.0 / 3.0, 12: 1.0}
const NEMESIS_CHARGE := {10: 4, 12: 6}
const NEMESIS_SHAPE := {"crypt": "king", "wildwood": "hound", "deep": "eater"}
## The place's own are tougher and hit harder from Difficult up: heroes stop at level 5, so Difficult
## leans on its foes. Dangerous and Extreme lean on their depth (two levels, a Nemesis, Tension up
## to In Bloom), so their foes get less on top. Tuned with level 5 playthroughs.
const FOE_HP := {4: 1.0, 6: 1.0, 8: 1.4, 10: 1.15, 12: 1.1}
const FOE_DAMAGE := {4: 1.0, 6: 1.0, 8: 1.3, 10: 1.1, 12: 1.05}
## Hoard and chest quality: a step better from d8, and another at d12.
const LOOT_STEP := {4: 0, 6: 0, 8: 1, 10: 1, 12: 2}
## Jobs on the board at once.
const OFFERS := 3
## Influence term: 2 Influence here for each hero, and this much less pay.
const INFLUENCE_PAY := 100
const INFLUENCE_GAIN := 2
## The terms a board client may open with.
## Terms only the board's jobs can be talked into.
const BOARD_TERMS: Array[String] = ["fame", "standing", "influence", "good_word"]
const OPENINGS: Array[String] = ["supplies", "advance", "time", "salvage"]

## Each town's look, by its contract key: which tiles its jobs are built from, and who's in them.
const REGION := {"barrow": "crypt", "fernhollow": "wildwood", "workings": "deep"}
## The people in each region's dungeons (Enemies.BY_RACE).
const REGION_NAME := {"crypt": "crypts along the river", "wildwood": "ruins in the Wolfswood", "deep": "old workings in the Goathorns"}
const RACE := {"crypt": "crypt", "wildwood": "wildwood", "deep": "workings"}

const PLACE := {
	"crypt": [["Sallow", "Mourner's", "Grey Reed", "Lantern", "Weirside", "Hollow Oak", "Saint Ebba's", "Cold Ford", "Low Abbey", "Ashen"],
		["Crypt", "Catacombs", "Undercroft", "Charnel", "Tombs", "Vaults"]],
	"wildwood": [["Briar", "Old Stag", "Mossgate", "Thornback", "Owlcall", "Greenmantle", "Rookwood", "Hagstone", "Fallowmere", "Ivyhold"],
		["Ruin", "Keep", "Tower", "Hall", "Priory", "Lodge"]],
	"deep": [["Redvein", "Kestrel", "Old Tallow", "Goatback", "Copperwell", "Crowfoot", "Saltmoor", "Lanthorn", "Scarp", "Blindwater"],
		["Delve", "Pits", "Adit", "Diggings", "Seam", "Workings"]],
}
const WAY := {"crypt": "downriver, off the river road", "wildwood": "east, into the Wolfswood", "deep": "up into the Goathorns"}
const ROAD := {"crypt": "The River Road", "wildwood": "The Wolfswood", "deep": "The High Road"}
const DONE_LINE := {
	"crypt": "The black flower withers in its tomb, and the dead there lie still.",
	"wildwood": "The black flower rots on its tree, and the ruin is only a ruin again.",
	"deep": "The black flower curls up in the dark, and the tunnels are only tunnels again.",
}
const TROUBLE := {
	"crypt": ["The dead have been seen on the towpath at night.", "A gravedigger went down to see to the bones, and didn't come up.",
		"Something purple grows out of the walls, and the bells won't ring.", "The sexton's lantern was found at the door, still lit.",
		"Fresh earth on the old graves, and every one of them empty."],
	"wildwood": ["Charcoal burners won't go near it any more.", "The deer have gone, and something else hunts there now.",
		"A forester followed the black flowers in. His dog came back alone.", "The ivy there has started to move when nobody's looking.",
		"Travellers hear a bell ring in the trees where no chapel stands."],
	"deep": ["The prospectors who opened it came down raving.", "Lamps go out in there, and the dark comes up the shaft.",
		"The ore that came out last was veined with something purple.", "Picks ring down there at night, and nobody's working it.",
		"The pit ponies won't go past the first timbers."],
}

## The kinds of job on the board. Escort and Deliver are road jobs, for later.
const KINDS: Array[String] = ["banish", "hunt", "retrieve", "survey"]
const KIND_NAME := {"banish": "Banish", "hunt": "Hunt", "retrieve": "Retrieve", "survey": "Survey"}
## Hunt: the region's quarries. [enemy id, name, what it is, the trophy that proves it's dead, the least die]
const QUARRY := {
	"crypt": [["ghoul", "Old Gristle", "a ghoul that won't stay in its tomb", "its skull", 4],
		["ghoul", "the Sexton", "a ghoul in a gravedigger's rags", "its grave-ring", 4]],
	"wildwood": [["werewolf", "Greymantle", "a wolf of the Wolfswood, the size of a pony", "its pelt", 8],
		["giant_spider", "the Weaving Widow", "a spider as old as the ruin", "its fangs", 4]],
	"deep": [["earth_elemental", "the Rockfather", "a thing of living stone", "its heartstone", 8],
		["deep_ghoul", "Hollowjaw", "a ghoul grown pale and huge in the dark", "its claws", 4]],
}
## How much harder a quarry is than its kind, at a d4 and for each step of the die after.
const QUARRY_HP := 1.6
const QUARRY_HP_STEP := 0.3
const QUARRY_DAMAGE := 1.2
## Retrieve: things lost down there. [name, Treasure type]
const RELIC := {
	"crypt": [["the Abbot's Reliquary", "Memento Mori"], ["Saint Ebba's bell", "Vestiges"], ["the Weirside parish book", "Heirlooms"]],
	"wildwood": [["the Rookwood signet", "Heirlooms"], ["the forester's horn", "Ornaments"], ["a lord's hunting bow", "Heirlooms"]],
	"deep": [["the assay ledger", "Heirlooms"], ["the guild's silver lamp", "Ornaments"], ["a sample case of ore", "Stones"]],
}
## Retrieve: who went down and didn't come back.
const LOST := ["apprentice", "scout", "novice", "nephew", "niece", "clerk"]
## Survey: marks to set, one a step of the die.
const SURVEY_TOOL := "Hold to take bearings and chalk a survey mark"

const GIVEN := ["Aldo", "Brenna", "Cass", "Dunstan", "Edda", "Fenn", "Garet", "Hilde", "Ivo", "Jessamy", "Kell", "Linnet",
	"Maud", "Nye", "Osric", "Perrin", "Quill", "Rosalind", "Sabine", "Tobin", "Ulla", "Wystan"]
const FAMILY := ["Ashby", "Brightwater", "Coldharbour", "Dunmore", "Elsworth", "Fairweather", "Greaves", "Hallam", "Inchley",
	"Kettering", "Larkspur", "Merriman", "Northcott", "Penhallow", "Quarrell", "Redmayne", "Stannard", "Thistlewood", "Wainfleet"]
## How a client is known, by who they speak for.
const TITLE := {"faction": ["Factor", "Agent", "Warden", "Steward"], "town": ["Reeve", "Alderman", "Bailiff"],
	"house": ["Castellan", "Seneschal", "Marshal"]}


## The rank die for a party of this average level: d4 at 1-2, d6 at 3-4, up to d12 at 9 and over.
static func rank_for(level: float) -> int:
	return RANKS[clampi(int(ceilf(level / 2.0)) - 1, 0, RANKS.size() - 1)]


## Above the party's rank: the board says so.
static func beyond(job_data: Dictionary, level: float) -> bool:
	return int(job_data.die) > rank_for(level)


## The least level a die's job is meant for: d4 1, d6 3, d8 5, d10 7, d12 9.
static func level_for(die: int) -> int:
	return step(die) * 2 - 1


## d4 is step 1, d12 step 5.
static func step(die: int) -> int:
	return maxi(RANKS.find(die), 0) + 1


## The wiki's deadlines: the shortest is there and back plus a day for each step; the usual is twice
## that, never more than a month.
static func deadline(die: int) -> int:
	return mini((TRAVEL[die] * 2 + step(die)) * 2, Run.LONGEST_DEADLINE)


## A board of jobs for this town: one at the party's rank, one below and one above (clamped).
static func offers(town_key: String, level: float, rng: RandomNumberGenerator) -> Array[Dictionary]:
	var at := RANKS.find(rank_for(level))
	var out: Array[Dictionary] = []
	# One Banish, at any of the three dice; the other two any kind.
	var banish_at := rng.randi_range(0, 2)
	for i in 3:
		var kind := "banish" if i == banish_at else KINDS[rng.randi_range(1, KINDS.size() - 1)]
		out.append(vary(job(town_key, RANKS[clampi(at + i - 1, 0, RANKS.size() - 1)], rng, kind), out, rng))
	return out


## The kind of a job put up later: a Banish as often as not.
static func any_kind(rng: RandomNumberGenerator) -> String:
	return "banish" if rng.randf() < 0.4 else KINDS[rng.randi_range(1, KINDS.size() - 1)]


## A new job, told apart from the others on the board: no two with the same place or the same trouble.
static func vary(job_data: Dictionary, others: Array, rng: RandomNumberGenerator) -> Dictionary:
	var trouble: Array = TROUBLE[job_data.region]
	var said := others.map(func(o: Dictionary) -> String: return String(o.intro[1]))
	var names := others.map(func(o: Dictionary) -> String: return String(o.name))
	var unsaid := trouble.filter(func(t: String) -> bool: return not t in said)
	if job_data.intro[1] in said and not unsaid.is_empty():
		job_data.intro[1] = unsaid[rng.randi_range(0, unsaid.size() - 1)]
	if job_data.name in names:
		var parts: Array = PLACE[job_data.region]
		for i in 20:
			var other := "The %s %s" % [parts[0][rng.randi_range(0, parts[0].size() - 1)], parts[1][rng.randi_range(0, parts[1].size() - 1)]]
			if not other in names:
				var old: String = job_data.name
				var old_place: String = job_data.place
				job_data.name = other
				job_data.place = "the " + other.substr(4)
				for key: String in job_data:
					if job_data[key] is String:
						job_data[key] = String(job_data[key]).replace(old, other).replace(old_place, job_data.place).replace(_cap(old_place), _cap(job_data.place))
				for j in (job_data.intro as Array).size():
					job_data.intro[j] = String(job_data.intro[j]).replace(old, other).replace(old_place, job_data.place)
				break
	return job_data


## One Banish job from this town at this die.
static func job(town_key: String, die: int, rng: RandomNumberGenerator, kind := "banish") -> Dictionary:
	var region: String = REGION.get(town_key, "crypt")
	var town: Dictionary = Run.CONTRACTS[town_key]
	var parts: Array = PLACE[region]
	var name := "The %s %s" % [parts[0][rng.randi_range(0, parts[0].size() - 1)], parts[1][rng.randi_range(0, parts[1].size() - 1)]]
	var place := "the " + name.substr(4)
	# Who's paying: one of the town's Factions most often, else the town, else its Great House.
	var factions: Array = town.buyers.filter(func(f: String) -> bool: return Factions.DATA.has(f))
	var roll := rng.randf()
	var house := Legacy.house_of(String(town.town))
	var payer := "faction" if roll < 0.6 and not factions.is_empty() else ("town" if roll < 0.85 or house == "" else "house")
	var client := String(factions[rng.randi_range(0, factions.size() - 1)]) if payer == "faction" else ""
	var titles: Array = TITLE[payer]
	var person := "%s %s %s" % [titles[rng.randi_range(0, titles.size() - 1)], GIVEN[rng.randi_range(0, GIVEN.size() - 1)],
		FAMILY[rng.randi_range(0, FAMILY.size() - 1)]]
	var speaks_for := Factions.display_name(client) if payer == "faction" else (String(town.town) if payer == "town" else "House %s" % house)
	var pronouns: Array = [["he", "him", "his"], ["she", "her", "her"], ["they", "them", "their"]][rng.randi_range(0, 2)]
	var days := deadline(die)
	var trip := "%s is %s out" % [name, "a day" if TRAVEL[die] == 1 else "%d days" % TRAVEL[die]]
	var trouble: Array = TROUBLE[region]
	var out := {
		"board": true, "kind": "banish", "region": region, "die": die, "pay": PAY[die], "limelight": LIMELIGHT[die],
		"tension": TENSION[die], "cut": 0.5, "days": days, "cards": TRAVEL[die] * CARDS_A_DAY, "seed": rng.randi(),
		"name": name, "place": place, "client": client, "client_kind": payer, "client_name": "%s of %s" % [person, speaks_for],
		"he": pronouns[0], "him": pronouns[1], "his": pronouns[2],
		"job_text": "banish the Bloom from %s" % place, "way": WAY[region], "road": ROAD[region], "trip": trip,
		"done": "%s is banished" % name, "done_line": DONE_LINE[region], "still": "is still awake",
		"opening": OPENINGS[rng.randi_range(0, OPENINGS.size() - 1)],
		"intro": ["%s of %s pays %d to banish the Bloom from %s." % [person, speaks_for, PAY[die], place],
			String(trouble[rng.randi_range(0, trouble.size() - 1)]), "%s." % trip],
	}
	if kind != "banish":
		_as_kind(out, kind, person, speaks_for, rng)
	return out


## A Hunt, a Retrieve or a Survey: what's wanted, and the words for it.
static func _as_kind(out: Dictionary, kind: String, person: String, speaks_for: String, rng: RandomNumberGenerator) -> void:
	var region: String = out.region
	var place: String = out.place
	out.kind = kind
	match kind:
		"hunt":
			var fit: Array = QUARRY[region].filter(func(q: Array) -> bool: return int(q[4]) <= int(out.die))
			var pick: Array = fit[rng.randi_range(0, fit.size() - 1)]
			out.quarry = {"id": pick[0], "name": pick[1], "what": pick[2], "trophy": pick[3]}
			out.job_text = "hunt down %s in %s and bring back %s" % [pick[1], place, pick[3]]
			out.done = "%s is dead" % _cap(pick[1])
			out.done_line = "You lay %s on the table. Nobody touches it." % pick[3].replace("its ", "the quarry's ")
			out.still = "still has %s in it" % pick[1]
			out.item = "%s's %s" % [_cap(pick[1]), pick[3].trim_prefix("its ")]
		"retrieve":
			if rng.randf() < 0.5:
				var relic: Array = RELIC[region][rng.randi_range(0, RELIC[region].size() - 1)]
				out.relic = {"name": relic[0], "type": relic[1]}
				out.job_text = "bring back %s from %s" % [relic[0], place]
				out.done = "%s is back" % _cap(relic[0])
				out.done_line = "You set %s down in front of the client, who lets out a long breath." % relic[0]
				out.still = "still has %s in it" % relic[0]
				out.item = _cap(relic[0])
			else:
				var lost := "%s %s" % [GIVEN[rng.randi_range(0, GIVEN.size() - 1)], FAMILY[rng.randi_range(0, FAMILY.size() - 1)]]
				var whose: String = LOST[rng.randi_range(0, LOST.size() - 1)]
				out.captive = {"name": lost, "whose": whose}
				out.job_text = "find %s, the client's %s, in %s and bring them home" % [lost, whose, place]
				out.done = "%s is home" % lost
				out.done_line = "%s is wrapped in a blanket by the fire before anyone thinks to count the pay." % lost
				out.still = "still has %s somewhere in it" % lost
		"survey":
			out.marks = step(int(out.die))
			out.job_text = "map %s down to its deepest galleries, with %d survey mark%s" % [place, out.marks, "" if out.marks == 1 else "s"]
			out.done = "%s is mapped" % _cap(place)
			out.done_line = "The client spreads your map across the table and weighs the corners down with coin."
			out.still = "is still unmapped"
			out.item = "The survey of %s" % place
	out.intro[0] = "%s of %s pays %d to %s." % [person, speaks_for, out.pay, out.job_text]


static func _cap(text: String) -> String:
	return text.left(1).to_upper() + text.substr(1)


## How the board shows a job: "Challenging Hunt, 200 coin". Its place and days go in the detail beside it.
static func label(job_data: Dictionary) -> String:
	return "%s %s, %d coin" % [difficulty(int(job_data.die)), KIND_NAME[job_data.get("kind", "banish")], job_data.pay]


## The terms this client will hear of. Standing is a Faction's to give, Good Word a town's or a House's.
static func terms_for(job_data: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for term: String in Run.TERMS:
		if term == "standing" and String(job_data.get("client", "")) == "":
			continue
		if term == "good_word" and String(job_data.get("client", "")) != "":
			continue
		out.append(term)
	return out
