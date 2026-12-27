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
const TENSION := {4: 40.0, 6: 45.0, 8: 50.0, 10: 55.0, 12: 60.0}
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
	for shift: int in [-1, 0, 1]:
		out.append(vary(job(town_key, RANKS[clampi(at + shift, 0, RANKS.size() - 1)], rng), out, rng))
	return out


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
				job_data.name = other
				job_data.place = "the " + other.substr(4)
				job_data.job_text = "banish the Bloom from %s" % job_data.place
				job_data.done = "%s is banished" % other
				job_data.trip = String(job_data.trip).replace(old, other)
				job_data.intro[0] = String(job_data.intro[0]).replace("the " + old.substr(4), job_data.place)
				job_data.intro[2] = "%s." % job_data.trip
				break
	return job_data


## One Banish job from this town at this die.
static func job(town_key: String, die: int, rng: RandomNumberGenerator) -> Dictionary:
	var region: String = REGION.get(town_key, "crypt")
	var town: Dictionary = Run.CONTRACTS[town_key]
	var parts: Array = PLACE[region]
	var name := "The %s %s" % [parts[0][rng.randi_range(0, parts[0].size() - 1)], parts[1][rng.randi_range(0, parts[1].size() - 1)]]
	var place := "the " + name.substr(4)
	# Who's paying: one of the town's Factions most often, else the town, else its Great House.
	var factions: Array = town.buyers.filter(func(f: String) -> bool: return Factions.DATA.has(f))
	var roll := rng.randf()
	var house := Legacy.house_of(String(town.town))
	var kind := "faction" if roll < 0.6 and not factions.is_empty() else ("town" if roll < 0.85 or house == "" else "house")
	var client := String(factions[rng.randi_range(0, factions.size() - 1)]) if kind == "faction" else ""
	var titles: Array = TITLE[kind]
	var person := "%s %s %s" % [titles[rng.randi_range(0, titles.size() - 1)], GIVEN[rng.randi_range(0, GIVEN.size() - 1)],
		FAMILY[rng.randi_range(0, FAMILY.size() - 1)]]
	var speaks_for := Factions.display_name(client) if kind == "faction" else (String(town.town) if kind == "town" else "House %s" % house)
	var pronouns: Array = [["he", "him", "his"], ["she", "her", "her"], ["they", "them", "their"]][rng.randi_range(0, 2)]
	var days := deadline(die)
	var trip := "%s is %s out" % [name, "a day" if TRAVEL[die] == 1 else "%d days" % TRAVEL[die]]
	var trouble: Array = TROUBLE[region]
	var out := {
		"board": true, "kind": "banish", "region": region, "die": die, "pay": PAY[die], "limelight": LIMELIGHT[die],
		"tension": TENSION[die], "cut": 0.5, "days": days, "cards": TRAVEL[die] * CARDS_A_DAY, "seed": rng.randi(),
		"name": name, "place": place, "client": client, "client_kind": kind, "client_name": "%s of %s" % [person, speaks_for],
		"he": pronouns[0], "him": pronouns[1], "his": pronouns[2],
		"job_text": "banish the Bloom from %s" % place, "way": WAY[region], "road": ROAD[region], "trip": trip,
		"done": "%s is banished" % name, "done_line": DONE_LINE[region], "still": "is still awake",
		"opening": OPENINGS[rng.randi_range(0, OPENINGS.size() - 1)],
		"intro": ["%s of %s pays %d to banish the Bloom from %s." % [person, speaks_for, PAY[die], place],
			String(trouble[rng.randi_range(0, trouble.size() - 1)]), "%s." % trip],
	}
	return out


## How the board shows a job: "d6 The Sallow Crypt, 200 coin". Its days go in the detail beside it.
static func label(job_data: Dictionary) -> String:
	return "d%d %s, %d coin" % [job_data.die, job_data.name, job_data.pay]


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
