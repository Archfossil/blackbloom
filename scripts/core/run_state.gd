extends Node
## Everything that survives between nodes: the map, the party, the haul, and what you know.

enum Approach { CASE, BREACH, BACK_WAY }

enum Light { DARK, LANTERN, TORCH }

const LEXICON_FILE := "lexicon.json"  ## in the save slot being played (Saves)
const START_STANDING := {"goblin": 0.0, "bandit": -10.0, "orc": -100.0}

## A lantern is a poor light, but it hangs from a belt, lasts and can be hooded. A torch is far brighter,
## takes up a hand, and there is no hiding with one.
const LIGHT_NAME: Array[String] = ["Darkness", "Lantern", "Torch"]
const BURN: Array[float] = [0.0, 1800.0, 600.0]        ## seconds a filling or a torch lasts
const TRAP_SIGHT: Array[float] = [0.3, 0.85, 1.6]       ## times a hero's own eye for traps
const STARTING_SPARES: Array[int] = [0, 1, 3]
const PATROL_EVERY := 300.0
const BIG_PAYDAY := 100              ## coin from one sale that a Ruthless Scoundrel calls a payday
## Who carries a piece of Treasure that's safe outside: the porters' wagon.
const WAGON := -1

## Jobs with a dungeon of their own. tension: how awake it is if you skip the road (tests, AI runs).
## Played properly, the journey's Profile sets it on arrival. client: the Faction paying, or "" for the
## town itself (First Refusal then takes anything). he/him/his: the client's pronouns. The rest is what
## the town and the road say about the job.
const CONTRACTS := {
	"barrow": {"name": "The Harrow Barrow", "pay": 100, "tension": 40.0, "cut": 0.5, "die": 4,
		"buyers": ["hearthroot_granges", "saltway_company"], "town": "Harrow's Ford",
		"client": "hearthroot_granges", "client_name": "Steward Venn", "he": "he", "him": "him", "his": "his", "days": 8,
		"job_text": "have the barrow banished", "place": "the barrow", "way": "north, up the river road", "road": "The River Road",
		"trip": "The barrow is a day and a half upriver", "done": "The barrow is banished",
		"done_line": "The miasma has sunk into the hill, and the dead lie down.", "still": "is still awake",
		"intro": ["Steward Venn of Harrow's Ford pays 100 to have the barrow banished.",
			"The dead walk his fields at night. Two farmers went up to look, and never came home.",
			"The town is named for the king who lies there. Three companions go with you."]},
	"fernhollow": {"name": "Fernhollow", "pay": 100, "tension": 40.0, "cut": 0.5, "die": 4,
		"buyers": ["hearthroot_granges", "saltway_company"], "town": "Thornwick",
		"client": "", "client_name": "Reeve Odile Marsh", "he": "she", "him": "her", "his": "her", "days": 15,
		"job_text": "bring the valley's seed chest home from Fernhollow", "place": "Fernhollow", "way": "east, into the Wolfswood",
		"road": "The Wolfswood", "trip": "Fernhollow is two days into the woods", "done": "The seed chest is home",
		"done_line": "The seed chest goes into Thornwick's granary. There'll be a sowing this spring.", "still": "is still silent",
		"intro": ["Reeve Odile Marsh of Thornwick pays 100 to have the valley's seed chest brought home before the sowing.",
			"Fernhollow, a grange two days into the Wolfswood, has gone silent. Its dogs ran into town a week ago and won't go back.",
			"Three companions go with you."]},
	"workings": {"name": "The Deep Workings", "pay": 150, "tension": 45.0, "cut": 0.5, "die": 4,
		"buyers": ["quarrymasters", "red_vigil", "vendetta", "scarlet_salon", "counting_house", "honest_scriveners"], "town": "The Silver City",
		"client": "quarrymasters", "client_name": "Forewoman Idra Stane", "he": "she", "him": "her", "his": "her", "days": 12,
		"job_text": "clear the Bloom out of the Deep Workings", "place": "the Deep Workings", "way": "up into the Goathorns",
		"road": "The High Road", "trip": "The Deep Workings are a day's climb above the city", "done": "The Workings are clear",
		"done_line": "The miners go back down with their lamps lit. The silver will come up again.", "still": "is still dark",
		"intro": ["Forewoman Idra Stane of the Quarrymasters' Compact pays 150 to have the Bloom cleared out of the Deep Workings.",
			"The silver mine above the Silver City broke into something old a month ago. The night shift didn't come up.",
			"House Carmesi wants its silver. Three companions go with you."]},
}
## What a steward can be talked into, as the town has them so far. The client opens with Supplies.
const TERMS := {
	"supplies": "Supplies: 50 Camp Supplies each, loaded on the wagon",
	"advance": "Advance: half the pay now. If you fail, you owe it back",
	"salvage": "Salvage: the client takes no cut of the Treasure",
	"first_refusal": "First Refusal: the client buys any piece it doesn't reject at the Favoured Price",
	"time": "Time: the deadline doubles, up to 30 days",
	"fame": "Fame: the client announces the job, and its Limelight bonus doubles",
	"standing": "Standing: the job done, each of you rises one more with the client's Faction",
	"influence": "Influence: the job done, 2 Influence here for each of you instead of 100 of the pay",
	"good_word": "Good Word: the job done, notes of merit go ahead of you: each of you rises one with a Faction here",
}
const LONGEST_DEADLINE := 30
## The clock runs in eight-hour watches: Day, Twilight, Night. A road card or a night's camp is one.
## In a dungeon a real minute is six on the clock (a torch's ten minutes is the tabletop's hour).
const WATCHES_A_DAY := 3
const DUNGEON_PACE := 6.0
const WATCH_SECONDS := 8.0 * 3600.0
## A buyer that's the client under First Refusal.
const CLIENT := "client"
## The healer raises the dead for this much more every time a hero dies, and they come back with a point
## of Exhaustion for each death: a countdown to RAISE_LIMIT, when they're beyond it. Only a body can be raised.
const RAISE_STEP := 50
## Experience: a place gives at most EXP_CAP, however often it's fought over, so nothing respawning can be
## farmed. Walking in is worth EXP_ENTER, and each deed (a kill, a disarmed trap, a talk won, a shrine) EXP_DEED.
const EXP_CAP := 20
const EXP_ENTER := 10
const EXP_DEED := 2
## A day on the road is worth this, given at camp.
const EXP_DAY := 10
const RAISE_LIMIT := 10

var seed_value := 0
var depth := 1
var map: DungeonMap
var current_id := 0
var coins := 0
var at_estate := false             ## the party is on its own land: a Raid is fought there, not rolled
var aether := 0                    ## Aether Crystals' worth, from Disenchant Magic Item: they pay ritual components
## Treasure the porters hold outside. Only a contract has a wagon.
var wagon: Array[Dictionary] = []
## Every piece of Treasure the party has, on the wagon and in the packs: Items of kind "treasure".
## Read only. Change it with give, remove_find and sell_to.
var finds: Array[Dictionary]:
	get:
		var out: Array[Dictionary] = wagon.duplicate()
		for member in party:
			out.append_array(member.case.treasure())
		return out
## A key of CONTRACTS, or "" for the endless dungeon. With a town, it's the town too.
var contract := ""
## A job from the contract board, once taken: it lays itself over the town's own contract (job_info).
## {} while the job in hand is the town's own. See scripts/data/board.gd.
var board_job := {}
## The town's own job as it stood when a board job was taken: [job, terms, deadline]. Put back when it's settled.
var board_stash: Array = []
## The jobs up on each town's board, by contract key.
var boards := {}
## How a board job's going: "item" (the trophy, relic or survey, once you have it), "captive" ({name, with,
## dead, health} for a Retrieve of a person), "heart" (cut, on a job that didn't need it).
var job_progress := {}
## The Factions in town who buy Treasure, besides the market.
var buyers: Array[String] = []
## The dungeon's Nemesis, if one walks: {shape, charge, downs, checks, health (share of full)}. Empty if none.
var nemesis := {}
## Experience given so far this run, by place (NodeLevel.exp_key).
var exp_earned := {}
## The road to and from a contract, while you're on it. null in the endless dungeon.
var journey: Journey = null
## The contract's terms, keys of TERMS, once agreed. Empty until you take the job.
var terms: Array[String] = []
## "" not yet taken, "taken", then home "banished" or "unfinished", then reported: "done" (paid) or "failed".
var job := ""
## The last day the job can be done on, or 0 before it's taken.
var deadline := 0
## Watches since the run began: day 1 starts at watch 0, in the morning.
var watch := 0
var _clock := 0.0
## The run began in the contract's town, and comes back to it.
var from_town := false
## Bought in town for the wagon: Camp Supplies on top of the terms', and crew on top of the three lent.
var extra_supplies := 0
var extra_crew := 0
## Climbing Gear, bought once at an outfitter: every wagon after has it (advantage on the Narrow Pass).
var climbing_gear := false
## Holdings (Caravan): unspent ones, who put in what (by hero name, for Legacy), and the party's own wagon.
var holdings := 0
var holding_paid := {}
var own_wagon := {}
## Terms spent at home with a debt unpaid: from the second, the client's backers repossess Holdings.
var debt_terms := 0
## The party's land (Estate): {} until it's founded. See scripts/data/estate.gd.
var estate := {}
## Miners dug out of the Deep Workings since the last report: the Quarrymasters pay for each.
var rescued := 0
const RESCUE_PAY := 20
## Rumours heard in town, as indexes into Rumours.DATA[contract].
var rumours: Array[int] = []
var hunt_in := PATROL_EVERY      ## seconds to its next chance to find you
var approach := Approach.CASE
## [{id, data, case, hp, alive, deaths, lost, exhaustion, dread, dread_meter, stood, spent, drained, corroded, exp}] in party order.
## exp: Experience, all of it, carried in from the roster and out again.
## case: their Backpack. deaths: how many times they've died. lost: left in the dark, with no body to raise.
## stood, spent: the last stand and class abilities used since camping.
## id = the body in Characters, data = this hero's numbers.
var party: Array[Dictionary] = []
## Index of the hero the player drives.
var lead := 0
## The marching order, as party indices, first to last. Empty: the hero you drive walks first, as ever.
var marching: Array[int] = []
## How each people feels about you, -100 to 100. Feeds every pack's disposition.
var standing := START_STANDING.duplicate()
var lexicon := Lexicon.new()
## Boons taken at shrines, waiting for the next node you haven't seen.
var boons: Array[String] = []
## What the dungeon was paid for them and hasn't spent yet, and the Omen dice heroes rolled on their checks.
var omen := 0
## A Reckoning (an Omen die showing a 1): the dungeon's next spend on a node isn't held to Omens.LIMIT.
var reckoning := false
## On a failed check the player is asked whether to spend Luck, and whether to call on Omen dice:
## these turn the questions off (Luck spent for them, Omen never). Pause menu, "Luck and Omen".
var ask_luck := true
var ask_omen := true
## With nobody to ask (tests, playthroughs), how many Omen dice the party calls on (0 to OMEN_MOST).
var omen_call := 1
const OMEN_MOST := 3
const OMEN_DIE := 6
const RECKONING_OMEN := 3
## One light for the whole party, and the seconds left in the one in use of each kind.
## Spares are in the packs: torches in their tubes, oil in the lanterns.
var light := Light.LANTERN
var light_left: Array[float] = BURN.duplicate()
## Who holds the torch, as an index into the party. Everyone has a lantern on their belt.
var bearer := 0
## Dark on purpose: what was doused, so a hold of the light button lights it again, and finding a light doesn't.
var doused := Light.DARK
## Counts down only while the party is somewhere dangerous.
var patrol_in := PATROL_EVERY
## Soldiers and Followers: the support crew behind the party.
var crew := Crew.new()
## Legacy (docs/DESIGN.md): the household's Lines, by name: {lp, earned, talents, heirlooms}.
var bloodlines := {}
## Heroes who've retired: their sheets, kept in the household (a Follower entry stands for each).
var retired: Array = []
## Scions who'll take up a fallen or retired hero's place, waiting for the creator: {name, line, level,
## influence {town: n}, holdings, from, hero}.
var heirs: Array = []
## Heroes whose Amber Elf Inheritance is in the household already, by id or name: it comes once.
var inherited: Array = []
## Heirlooms with no heir to take them, by Line: they come with the next hero of it.
var heirlooms_waiting := {}
## This run has a household: it began in town, and isn't a guest's.
var household_on := false
## LP earned and not told yet: see legacy_news().
var legacy_said: Array[String] = []


## Two ready-made heroes, for tests and AI runs.
func start(lead_hero: String, forced_seed := 0, partner := "") -> void:
	if partner.is_empty():
		partner = "warrior" if lead_hero == "scout" else "scout"
	_begin([[lead_hero, Characters.DATA[lead_hero]], [partner, Characters.DATA[partner]]], forced_seed)


## Created characters. The first is the one you drive. in_town: a contract with a town starts there, with what
## the kits left of everyone's starting gold and no light: that's bought in town.
func start_party(sheets: Array[CharacterSheet], forced_seed := 0, p_contract := "", in_town := false) -> void:
	var purse := -1
	if in_town and has_town(p_contract):
		purse = 0
		for sheet in sheets:
			purse += sheet.wealth()
	_begin(sheets.map(func(s: CharacterSheet) -> Array: return [HeroKits.KITS[s.job].body, HeroKits.fighter_data(s)]), forced_seed, p_contract, purse)
	if purse >= 0 and not Net.is_guest():
		_load_household()
		_join_lines()
	for sheet in sheets:
		var key := sheet.id if sheet.id else sheet.name
		if sheet.heritage == "Amber Elf" and purse >= 0 and not key in inherited:  # Inheritance: a Holding for the Caravan or the Estate
			add_holdings(1, sheet.name)
			if household_on:
				inherited.append(key)


static func has_town(p_contract: String) -> bool:
	return CONTRACTS.get(p_contract, {}).has("town")


## heroes: [[body id, numbers]]. purse: the coin you start in town with, or -1 to be outfitted and
## sent straight out (the endless dungeon, tests and AI runs).
func _begin(heroes: Array, forced_seed: int, p_contract := "", purse := -1) -> void:
	contract = p_contract
	seed_value = forced_seed if forced_seed != 0 else randi_range(1, 999999999)
	depth = 1
	coins = 30 if purse < 0 else purse
	aether = 0
	terms.clear()
	deadline = 0
	watch = 0
	_clock = 0.0
	from_town = purse >= 0
	job = ""
	board_job = {}
	board_stash = []
	boards = {}
	job_progress = {}
	if purse < 0 and contract:  # sent straight out on the client's opening term
		job = "taken"
		terms.append("supplies")
	extra_supplies = 0
	extra_crew = 0
	climbing_gear = false
	rescued = 0
	holdings = 0
	estate = {}
	holding_paid = {}
	own_wagon = {}
	bloodlines = {}
	retired = []
	heirs = []
	inherited = []
	heirlooms_waiting = {}
	household_on = false
	legacy_said.clear()
	debt_terms = 0
	rumours.clear()
	wagon.clear()
	commissions.clear()
	settled.clear()
	grudges.clear()
	secrets.clear()
	visited.clear()
	word_sent = ""
	wagon_damage = 0
	rescue_owed = 0
	terms_spent = 0
	called = 0.0
	approach = Approach.CASE
	standing = START_STANDING.duplicate()
	party.clear()
	for hero: Array in heroes:
		var sheet: Dictionary = hero[1].get("sheet", {})
		party.append({"id": hero[0], "data": hero[1], "case": _kit(hero[1], sheet), "hp": float(hero[1].hp), "alive": true,
			"deaths": int(sheet.get("deaths", 0)), "lost": false, "exhaustion": lasting(hero[1]), "dread": 0.0, "dread_meter": 0.0, "stood": false,
			"spent": {}, "drained": 0.0, "corroded": 0, "exp": int(sheet.get("exp", 0)), "luck": int(sheet.get("luck", 0))})
		_sent_on(party.size() - 1)
	lead = 0
	marching.clear()
	lexicon.load_from(Saves.file(LEXICON_FILE))
	boons.clear()
	omen = 0
	reckoning = false
	doused = Light.DARK
	light = Light.LANTERN if purse < 0 else Light.DARK
	bearer = 0
	light_left = BURN.duplicate()
	if purse >= 0:
		light_left.fill(0.0)
	if purse < 0:
		for member in party:
			member.case.lantern = true
		for kind in [Light.TORCH, Light.LANTERN]:
			for i in STARTING_SPARES[kind]:
				party[i % party.size()].case.stow({"kind": "torch" if kind == Light.TORCH else "oil"})
	patrol_in = PATROL_EVERY
	hunt_in = PATROL_EVERY
	crew.start(seed_value, contract.is_empty())
	nemesis = {}
	exp_earned = {}
	limelight_due = 0
	Journey.pending.clear()
	journey = null
	buyers.assign(CONTRACTS[contract].buyers if contract else _two_buyers())
	if contract.is_empty():
		Tension.reset()
	else:
		Tension.reset(CONTRACTS[contract].tension)
	_new_map()


## The job in hand: the town's own contract, with a board job laid over it if one is taken.
func job_info() -> Dictionary:
	var base: Dictionary = CONTRACTS.get(contract, {})
	if board_job.is_empty():
		return base
	var out := base.duplicate()
	out.merge(board_job, true)
	return out


## The jobs up on this town's board, put up the first time anyone looks.
func board_here() -> Array:
	if not boards.has(contract):
		var rng := RandomNumberGenerator.new()
		rng.seed = hash([seed_value, "board", contract, watch])
		boards[contract] = Board.offers(contract, party_level(), rng)
	return boards[contract]


## The most Tension can reach: a board job's die caps it, anywhere else it's the whole scale.
func tension_cap() -> float:
	if board_job.is_empty():
		return 100.0
	return float(Board.CAP.get(int(board_job.get("die", 12)), 100.0))


## Steps of Treasure quality on top in a hard board job's place: one from d8, two at d12.
func loot_step() -> int:
	return int(Board.LOOT_STEP.get(int(board_job.get("die", 4)), 0)) if not board_job.is_empty() else 0


## What a rest does to Tension: hours pass and the Bloom stirs, unless Followers keep the camp
## (the wiki's Long Rest at the Followers' camp).
func rest_tension() -> float:
	if crew.coming().is_empty() and crew.on_post().is_empty():
		return Tension.REST
	return -Tension.QUIET_STEP


## Back at a board job's place after going home: what's left of the Tension you left it at, after
## the Serenity of the days away. 0 on a first visit.
func serenity_left() -> float:
	var left: Dictionary = job_progress.get("left", {})
	if left.is_empty() or board_job.is_empty():
		return 0.0
	var away := day() - int(left.day)
	if Board.SERENITY.get(String(board_job.region), "cunning") == "mindless":
		return 0.0 if away >= 1 else float(left.tension)
	return maxf(float(left.tension) - Tension.QUIET_STEP * away, 0.0)


## The living heroes' average level (1 for anyone without a sheet).
func party_level() -> float:
	var total := 0
	var count := 0
	for member in party:
		if member.alive and not member.get("lost", false):
			total += int(member.data.get("sheet", {}).get("level", 1))
			count += 1
	return float(total) / maxi(count, 1)


## Why the board's jobs can't be taken now, or "" if they can.
func board_shut() -> String:
	if not board_job.is_empty():
		return "You have a job from the board already."
	if not job in ["", "done", "failed"]:
		return "You have a job in hand already. Finish it first."
	if debt(contract) > 0:
		return "Nobody here will put work your way while you owe %d." % debt(contract)
	return ""


## Talk terms for a board job: the town's own job is set aside until it's settled.
func take_board(index: int) -> void:
	board_stash = [job, terms.duplicate(), deadline]
	board_job = (board_here()[index] as Dictionary).duplicate(true)
	job_progress = {}
	if board_job.has("captive"):
		job_progress.captive = {"name": board_job.captive.name, "with": false, "dead": false, "health": 1.0}
	job = ""
	terms.clear()
	deadline = 0
	Tension.reset(float(board_job.tension))
	_new_map()
	nemesis = job_nemesis(board_job)


## A d10 or d12 place may have a Nemesis in it already, woken by whatever the client is paying to end.
static func job_nemesis(job_data: Dictionary) -> Dictionary:
	var die := int(job_data.get("die", 4))
	var roll := RandomNumberGenerator.new()
	roll.seed = hash([int(job_data.get("seed", 0)), "nemesis"])
	if roll.randf() >= float(Board.NEMESIS_CHANCE.get(die, 0.0)):
		return {}
	return {"shape": Board.NEMESIS_SHAPE.get(String(job_data.region), "hound"), "charge": Board.NEMESIS_CHARGE[die],
		"downs": 0, "checks": 0, "health": 1.0, "sworn": -1}


## Walked away before shaking on it: the town's own job as it was.
func drop_board() -> void:
	if board_job.is_empty():
		return
	job = board_stash[0]
	terms.assign(board_stash[1])
	deadline = board_stash[2]
	board_job = {}
	board_stash = []
	job_progress = {}
	nemesis = {}
	Tension.reset(CONTRACTS[contract].tension)
	_new_map()


## A board job paid or failed: it comes down off the board, a fresh one goes up, and the town's own job
## is back as it was. True if one was settled.
func settle_board() -> bool:
	if board_job.is_empty() or not job in ["done", "failed"]:
		return false
	var up: Array = board_here()
	var taken := up.filter(func(o: Dictionary) -> bool: return o.seed == board_job.seed)
	if not taken.is_empty():
		up.erase(taken[0])
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([seed_value, "board", contract, watch, board_job.seed])
	up.append(Board.vary(Board.job(contract, Board.rank_for(party_level()), rng, Board.any_kind(rng)), up, rng))
	drop_board()
	return true


## A Term in town: the oldest job on the board is gone, and a new one is up.
func board_term() -> void:
	if not boards.has(contract) or (boards[contract] as Array).is_empty():
		return
	var up: Array = boards[contract]
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([seed_value, "board term", contract, watch])
	var oldest: Dictionary = up[0]
	if board_job.is_empty() or oldest.seed != board_job.seed:
		up.remove_at(0)
	var ranks: Array = Board.RANKS.slice(maxi(Board.RANKS.find(Board.rank_for(party_level())) - 1, 0))
	up.append(Board.vary(Board.job(contract, ranks[mini(rng.randi_range(0, 2), ranks.size() - 1)], rng, Board.any_kind(rng)), up, rng))
	var i := 0
	while up.size() > Board.OFFERS and i < up.size():
		if not board_job.is_empty() and (up[i] as Dictionary).seed == board_job.seed:
			i += 1  # the job in hand stays up until it's settled
		else:
			up.remove_at(i)


## The terms that can be talked over for the job in hand: the board's own four only on its jobs.
func terms_open() -> Array[String]:
	if not board_job.is_empty():
		return Board.terms_for(job_info())
	var out: Array[String] = []
	for term: String in TERMS:
		if not term in Board.BOARD_TERMS:
			out.append(term)
	return out


## What kind of job is in hand: "banish" for the towns' own.
func job_kind() -> String:
	return String(board_job.get("kind", "banish"))


## A board job's thing to bring home, in hand: the quarry's trophy, the relic or the survey.
func job_item() -> String:
	return String(job_progress.get("item", ""))


## The survey marks set so far, and whether one of them is at the depth the client wants.
func survey_marks() -> int:
	return map.nodes.filter(func(n: Dictionary) -> bool: return n.get("surveyed", false)).size() if map else 0


func survey_deep() -> bool:
	return map != null and map.nodes.any(func(n: Dictionary) -> bool: return n.get("surveyed", false) and n.get("job", "") == "depth")


## Whether the job is done, as far as getting home goes. A Banish is done by cutting the heart.
func job_ready() -> bool:
	match job_kind():
		"hunt":
			return job_item() != ""
		"retrieve":
			if board_job.has("captive"):
				var c: Dictionary = job_progress.get("captive", {})
				return c.get("with", false) and not c.get("dead", false)
			return job_item() != ""
		"survey":
			return survey_marks() >= int(board_job.get("marks", 1)) and survey_deep()
	return false


## Where the job stands, in a line: for the chart and the level.
func job_progress_line() -> String:
	match job_kind():
		"hunt":
			return "You have %s. Get it home." % board_job.quarry.trophy.replace("its ", "the quarry's ") if job_item() else \
				"Hunt %s, %s. It lairs where the chart marks it." % [board_job.quarry.name, board_job.quarry.what]
		"retrieve":
			if board_job.has("captive"):
				var c: Dictionary = job_progress.get("captive", {})
				if c.get("dead", false):
					return "%s is dead. There's nothing to bring home." % c.name
				return "%s is with you. Get them home." % c.name if c.get("with", false) else "Find %s where the chart marks it, and bring them home." % c.name
			return "You have %s. Get it home." % board_job.relic.name if job_item() else "Find %s where the chart marks it." % board_job.relic.name
		"survey":
			var need := int(board_job.get("marks", 1))
			return "Survey marks: %d of %d%s." % [mini(survey_marks(), need), need, "" if survey_deep() else ", one at the marked depth"]
	return ""


## A board job's Limelight bonus once it's known, doubled for Fame. The towns' own jobs have none.
func job_limelight() -> int:
	if board_job.is_empty():
		return 0
	var bonus := int(board_job.get("limelight", 1))
	return bonus * (2 if "fame" in terms else 1)


## Experience for everyone still with the party, as far as this place's cap allows. Hands back how much.
func earn(amount: int, place: String) -> int:
	if place.is_empty():
		return 0
	var give := mini(amount, EXP_CAP - int(exp_earned.get(place, 0)))
	if give <= 0:
		return 0
	exp_earned[place] = int(exp_earned.get(place, 0)) + give
	for member in party:
		if member.alive and not member.lost:
			member.exp += give
	return give


## What the Workshops sent on after a hero: in their pack now, or the wagon if it's full.
func _sent_on(who: int) -> void:
	var sheet: Dictionary = party[who].data.get("sheet", {})
	for item: Dictionary in sheet.get("waiting", []):
		if not party[who].case.stow(item):
			wagon.append(item)
	if sheet.has("waiting"):
		sheet.waiting = []


## Commissions ready by today, handed over: into the hero's pack, or the wagon. Lines to tell.
func collect_commissions() -> Array[String]:
	var lines: Array[String] = []
	for job: Dictionary in commissions.duplicate():
		if day() < int(job.ready):
			continue
		commissions.erase(job)
		var who: int = job.who
		var name: String = party[who].data.name
		if party[who].alive and party[who].case.stow(job.item):
			lines.append("The Workshops send word: %s's %s is ready, and in their pack" % [name, Enchants.title(job.item)])
		else:
			wagon.append(job.item)
			lines.append("The Workshops send word: %s's %s is ready. It's in the wagon" % [name, Enchants.title(job.item)])
	return lines


## A hero back for another run brings the pack they left with. Someone new gets their kit.
static func _kit(data: Dictionary, sheet: Dictionary) -> Backpack:
	var saved: Variant = str_to_var(str(sheet.get("kit", ""))) if not str(sheet.get("kit", "")).is_empty() else null
	if saved is Dictionary:
		var pack := Backpack.from_net(saved)
		pack.cols = maxi(pack.cols, int(data.get("case_cols", 4)))  # stronger since
		pack.proficiency = data.get("proficiency", {})  # trained since
		return pack
	return Backpack.for_hero(data)


## The run is over. Heroes from the roster go back to it as they are now; the dead and the lost are gone
## for good. Companions and other players' heroes aren't on this roster, and are left alone.
func settle_roster() -> void:
	var news: Array = []   # online, every guest hears how the heroes came back, and keeps what's theirs
	var gone: Array = []
	for who in party.size():
		var member := party[who]
		var saved: Dictionary = member.data.get("sheet", {})
		var hero_id := str(saved.get("id", ""))
		if hero_id.is_empty():
			continue
		if not member.alive or member.lost:
			Roster.remove(hero_id)
			gone.append(hero_id)
			_succeed(who, CharacterSheet.from_dict(saved))
			continue
		var sheet := CharacterSheet.from_dict(saved)
		sheet.exp = member.exp
		sheet.deaths = member.deaths
		sheet.luck = int(member.get("luck", 0))
		for job: Dictionary in commissions:  # not ready when they left: sent on after them
			if job.who == who and not member.case.stow(job.item):
				sheet.waiting.append(job.item)
		sheet.waiting.append_array(wagon)  # what was in the wagon waits in town for the next run
		wagon.clear()
		sheet.kit = var_to_str((member.case as Backpack).to_net())
		if sheet.retiring:
			_retire(who, sheet)
			gone.append(hero_id)
			continue
		Roster.update(sheet)
		news.append(sheet.to_dict())
	commissions.clear()
	Net.roster_news(news, gone)
	save_household()


# --- Legacy: the household and its Lines ---

## The household this run starts with: the Estate, Holdings, the wagon, Followers and the Lines.
## Time stands still at home while you're away: the calendar starts again each run, and so do its clocks.
func _load_household() -> void:
	household_on = true
	var d: Dictionary = Household.ints(Household.load_saved())
	estate = d.get("estate", {})
	if not estate.is_empty():
		estate.term = term_now()
		estate.month = month_now()
		estate.blight = -1
		estate.harvest = -1
	holdings = int(d.get("holdings", 0))
	holding_paid = d.get("holding_paid", {})
	own_wagon = d.get("own_wagon", {})
	crew.followers.assign(d.get("followers", []))
	bloodlines = d.get("lines", {})
	retired = d.get("retired", [])
	heirs = d.get("heirs", [])
	inherited = d.get("inherited", [])
	heirlooms_waiting = d.get("heirlooms_waiting", {})


## A hero of an existing Line's family name belongs to it from the start (Family Talents, Heirlooms), and
## Heirlooms waiting for the Line come with them.
func _join_lines() -> void:
	for i in party.size():
		if not has_line(i):
			continue
		var sheet: Dictionary = party[i].data.sheet
		if str(sheet.get("line", "")).is_empty() and bloodlines.has(Legacy.surname(str(sheet.name))):
			sheet.line = Legacy.surname(str(sheet.name))
		var key := line_of(i)
		for item: Dictionary in heirlooms_waiting.get(key, []):
			if not party[i].case.stow(item):
				wagon.append(item)
			legacy_said.append("%s brings home %s." % [sheet.name, Materials.title(item)])
		heirlooms_waiting.erase(key)


func save_household() -> void:
	if not household_on or Net.is_guest():
		return
	Household.save({"estate": estate, "holdings": holdings, "holding_paid": holding_paid, "own_wagon": own_wagon,
		"followers": crew.followers, "lines": bloodlines, "retired": retired, "heirs": heirs, "inherited": inherited,
		"heirlooms_waiting": heirlooms_waiting})


## Make a piece an Heirloom of the hero's Line. "" if done, or why not.
func make_heirloom(who: int, item: Dictionary) -> String:
	var key := line_of(who)
	if not has_line(who) or key.is_empty():
		return "%s has no Line yet." % party[who].data.name
	if not Legacy.can_heirloom(item):
		return "Only a weapon, armour or a shield can be an Heirloom."
	if heirloom_count(key) >= Legacy.HEIRLOOMS_MOST:
		return "%s has %d Heirlooms already." % [Legacy.title(key, bloodlines[key]).capitalize(), Legacy.HEIRLOOMS_MOST]
	if not spend_lp(key, Legacy.HEIRLOOM_LP):
		return "An Heirloom takes %d Legacy." % Legacy.HEIRLOOM_LP
	item.heirloom = key
	item.step = 0
	var line: Dictionary = bloodlines[key]
	line.heirlooms = Array(line.get("heirlooms", [])) + [String(item.name)]
	return ""


## A Line's Heirlooms, wherever they are: carried, or waiting at home.
func heirloom_count(key: String) -> int:
	return Array(bloodlines.get(key, {}).get("heirlooms", [])).size()


## Every Heirloom a hero carries, packed or worn.
func heirlooms_on(who: int) -> Array[Dictionary]:
	var pack := party[who].case as Backpack
	var out: Array[Dictionary] = []
	for item: Dictionary in pack.items() + pack.worn.values():
		if item.has("heirloom"):
			out.append(item)
	return out


## An Heirloom always comes home: off a hero gone for good or retired, for their heir, a step stronger,
## or to wait for the next of the Line.
func _take_heirlooms(who: int, heir: bool) -> Array:
	var out: Array = []
	for item in heirlooms_on(who):
		(party[who].case as Backpack).remove(item)
		out.append(Legacy.grown(item) if heir else item)
	return out


## A Sworn House's welcome: Influence the first time each hero of it comes to a town its House rules.
func sworn_welcome() -> Array[String]:
	var out: Array[String] = []
	var house := Legacy.house_of(town())
	if house.is_empty():
		return out
	for i in party.size():
		if not has_line(i) or not _here(party[i]) or str(bloodlines.get(line_of(i), {}).get("sworn", "")) != house:
			continue
		var sheet: Dictionary = party[i].data.sheet
		var done: Array = sheet.get("legacy", [])
		if "welcome:" + town() in done:
			continue
		sheet.legacy = done + ["welcome:" + town()]
		add_influence(i, Legacy.SWORN_WELCOME)
		out.append("%s of %s, sworn to House %s, is welcome in %s: Influence +%d." % [sheet.name, Legacy.title(line_of(i), bloodlines[line_of(i)]),
			house, town(), Legacy.SWORN_WELCOME])
	return out


## Patronage's Limelight for a hero here: less in a town of their Sworn House, where they count as nobility.
func patron_cost(who: int) -> int:
	var house := Legacy.house_of(town())
	var sworn := has_line(who) and house != "" and str(bloodlines.get(line_of(who), {}).get("sworn", "")) == house
	return Lifestyles.PATRON_COST - (Legacy.SWORN_PATRONAGE if sworn else 0)


## Why a Line can't swear to a House yet, or "".
func cant_swear(key: String, house: String) -> String:
	var line: Dictionary = bloodlines.get(key, {})
	if line.is_empty():
		return "no Line"
	if str(line.get("sworn", "")) != "":
		return "sworn to House %s already" % line.sworn
	if int(line.earned) < Legacy.SWORN_EARNED:
		return "%d Legacy earned, of %d" % [int(line.earned), Legacy.SWORN_EARNED]
	if estate.is_empty() or int(estate.tier) < Legacy.SWORN_TIER:
		return "an Estate of %s size or bigger" % Estate.SIZES[Legacy.SWORN_TIER].name
	var known := false
	for i in party.size():
		if has_line(i) and line_of(i) == key:
			for t: String in party[i].data.sheet.get("influence", {}):
				if Legacy.house_of(t) == house and influence_of(i, t) >= Legacy.SWORN_INFLUENCE:
					known = true
	if not known:
		return "%d Influence in a town of House %s, held by one of the Line" % [Legacy.SWORN_INFLUENCE, house]
	if int(line.lp) < Legacy.SWORN_LP:
		return "%d Legacy to spend" % Legacy.SWORN_LP
	return ""


## A hero who can have a Line here: theirs is the household's (on this roster, not a guest's or a companion).
func has_line(who: int) -> bool:
	if not household_on or who < 0 or who >= party.size():
		return false
	var hero_id := str(party[who].data.get("sheet", {}).get("id", ""))
	return not hero_id.is_empty() and Roster.has(hero_id)


## The hero's Line, by its family name: "" if they've none yet.
func line_of(who: int) -> String:
	return str(party[who].data.get("sheet", {}).get("line", ""))


## LP for a deed. The hero's first makes their Line, named for their family. Hands back a line to tell, or "".
## once: a deed that earns LP only the first time ("top_level", "officer:<faction>").
func earn_lp(who: int, amount: int, why: String, once := "") -> String:
	if not has_line(who) or not _here(party[who]):
		return ""
	var sheet: Dictionary = party[who].data.sheet
	if once:
		var done: Array = sheet.get("legacy", [])
		if once in done:
			return ""
		sheet.legacy = done + [once]
	var key := line_of(who)
	var founded := key.is_empty()
	if founded:
		key = Legacy.surname(str(sheet.name))
		sheet.line = key
	var line: Dictionary = bloodlines.get(key, Legacy.new_line())
	line.lp = int(line.lp) + amount
	line.earned = int(line.earned) + amount
	bloodlines[key] = line
	return "%s: %d Legacy for %s, for %s.%s" % [sheet.name, amount, Legacy.title(key, line), why,
		" A Line begins." if founded and int(line.earned) == amount else ""]


## LP for a deed everyone here shares. Lines to tell.
func earn_lp_all(amount: int, why: String) -> Array[String]:
	var out: Array[String] = []
	for i in party.size():
		var said := earn_lp(i, amount, why)
		if said:
			out.append(said)
	return out


## Spend a Line's LP. false if it hasn't enough.
func spend_lp(key: String, amount: int) -> bool:
	var line: Dictionary = bloodlines.get(key, {})
	if line.is_empty() or int(line.lp) < amount:
		return false
	line.lp = int(line.lp) - amount
	return true


## A hero's level, by id: from the party, or the roster.
func hero_level(hero_id: String) -> int:
	for member in party:
		if str(member.data.get("sheet", {}).get("id", "")) == hero_id:
			return int(member.data.get("level", 1))
	for sheet in Roster.all():
		if sheet.id == hero_id:
			return sheet.level
	return 0


## The best of the household's retired heroes: a Scion can be raised to their level, as their mentor.
func mentor_level() -> int:
	var best := 0
	for f in crew.followers:
		if f.get("retired", false):
			best = maxi(best, int(f.level))
	return best


## The most a Scion can reach: a level under their hero, or a retired mentor's level.
func scion_cap(f: Dictionary) -> int:
	return scion_most(str(f.get("scion_of", "")))


func scion_most(hero_id: String) -> int:
	return maxi(hero_level(hero_id) - 1, mentor_level())


## Retiring, at the run's end: off the roster, into the household, where they can hold an Estate post
## and mentor the young. Their Scion takes up their place.
func _retire(who: int, sheet: CharacterSheet) -> void:
	sheet.retiring = false
	Roster.remove(sheet.id)
	if not household_on:
		return
	retired.append(sheet.to_dict())
	crew.followers.append({"name": sheet.name, "template": "wanderer", "archetype": 0, "level": sheet.level,
		"loyalty": Followers.MOST_LOYALTY, "post": "", "retired": true, "hero": sheet.id, "job": sheet.job})
	legacy_said.append("%s retires, and stays with the household." % sheet.name)
	_succeed(who, sheet)


## A hero gone for good, or retired: their Scion is their heir, with half their Influence in each town and
## their share of the Holdings. With no Scion, the Line and its LP wait for the next of the name.
func _succeed(who: int, sheet: CharacterSheet) -> void:
	if not household_on:
		return
	var scion := crew.scion_of(sheet.id)
	if scion.is_empty():
		if sheet.line:
			var kept := _take_heirlooms(who, false)
			if not kept.is_empty():
				heirlooms_waiting[sheet.line] = Array(heirlooms_waiting.get(sheet.line, [])) + kept
				legacy_said.append("%s's Heirlooms go home, to wait for the next of %s." % [sheet.name, Legacy.title(sheet.line, bloodlines.get(sheet.line, {}))])
		return
	crew.followers.erase(scion)
	var key := sheet.line if sheet.line else Legacy.surname(sheet.name)
	if not bloodlines.has(key):
		bloodlines[key] = Legacy.new_line()
	heirs.append({"name": scion.name, "line": key, "level": maxi(int(scion.level), 1), "from": sheet.name,
		"influence": Legacy.bequest(sheet.influence), "job": sheet.job, "heirlooms": _take_heirlooms(who, true)})
	legacy_said.append("%s, %s's Scion, will take up their place: choose them when you next set out." % [scion.name, sheet.name])


# --- Name in town: Towns ---

## Limelight earned on the way home, waiting to be rolled in town. 0: none.
var limelight_due := 0
## Rests taken: campfires, nights on the road, stays in town. A Talent swap is one a rest
## (party member's swapped_at).
var rests := 0
const COLLECTOR_PER := 100          ## owed for each Collector past one a hero
const CARTER := 5                    ## coin a head for a carter's wagon between towns
const WAGON_ARMOR := 5               ## a lent wagon's Armor, as it's handed over
const REPAIR_PER := 10               ## coin for each point of it lost, at settling
const LOST_CART := 50                ## the most that comes to: a lost cart
## Armor the lent wagon has lost on this job, charged when it goes back.
var wagon_damage := 0
## A wagon lent by whoever answered a signal fire on the road (Break Rank): owed at settling.
var rescue_owed := 0
## The campaign: how each town's job ended, by contract, for the towns already left behind.
var settled := {}
## Great Houses whose soldiers the party has fought, and how often: for the Quarters to remember.
var grudges := {}
## The towns the party has been in, by contract: Leyline Passage can take them back.
var visited: Array[String] = []
## Beast Messenger: the contract whose client has had word this job, or "".
var word_sent := ""
## Masterwork being made at the Workshops: {who, item, ready (the day)}.
var commissions: Array[Dictionary] = []
## Terms spent in town since the party last took the road (Lifestyles).
var terms_spent := 0
## Dread the Bloom's call has heaped on each hero, carried into the next dungeon.
var called := 0.0


## Days passing in town: a Term of Lifestyles (term), training or a night in the cells. Past
## Lifestyles.CALLS_AFTER Terms, every day of it is Dread for the next dungeon. Hands back the Dread added.
func town_days(days: int, term := false) -> float:
	var calling := terms_spent >= Lifestyles.CALLS_AFTER
	if term:
		terms_spent += 1
	if not calling:
		return 0.0
	called += Lifestyles.CALL_DREAD * days
	return Lifestyles.CALL_DREAD * days


## On the road again: the Terms start over. The call waits for the dungeon.
func left_town() -> void:
	terms_spent = 0


## Reaching the dungeon: what the Bloom's call heaped on, on everyone. Hands back how much.
func answer_call() -> float:
	var dread := called
	called = 0.0
	for member in party:
		if String(member.get("favour", "")) != "":
			member.favour_live = member.favour  # the Shrine's god goes in with them
			member.erase("favour")
	if dread > 0.0:
		for member in party:
			if member.alive and not member.lost:
				var turned := mini(int(member.get("blessed", 0)), int(dread))  # Devotion's blessing takes the first of it
				if turned > 0:
					member.blessed = int(member.blessed) - turned
					member.blessing_begun = true
				member.dread = minf(float(member.dread) + dread - turned, Fighter.MAX_STRAIN)
	return dread


func town() -> String:
	return str(CONTRACTS[contract].town) if contract else ""


func _here(member: Dictionary) -> bool:
	return member.alive and not member.lost and member.data.has("sheet")


## A member's Influence in a town, from their sheet.
func influence_of(who: int, where := "") -> int:
	return int(party[who].data.get("sheet", {}).get("influence", {}).get(where if where else town(), 0))


## The party's name in town: whoever there is best known speaks for you all.
func influence(where := "") -> int:
	var best := -1
	for i in party.size():
		if _here(party[i]) and (best < 0 or influence_of(i, where) > influence_of(best, where)):
			best = i
	return influence_of(best, where) if best >= 0 else 0


# --- Faction Standing: each hero's own ---

## A hero's Standing with a Faction. Without any recorded, they're an Associate of the one they worked for.
func standing_of(who: int, faction: String) -> int:
	var sheet: Dictionary = party[who].data.get("sheet", {})
	var held: Dictionary = sheet.get("standing", {})
	if held.is_empty():
		return Factions.STARTING if Factions.id_of(str(sheet.get("faction", ""))) == faction else 0
	return int(held.get(faction, 0))


## Standing changed, kept between 0 and Officer. Hands back the new Standing.
func add_standing(who: int, faction: String, amount: int) -> int:
	var sheet: Dictionary = party[who].data.sheet
	var held: Dictionary = sheet.get("standing", {}).duplicate()
	if held.is_empty():
		var first := Factions.id_of(str(sheet.get("faction", "")))
		if first:
			held[first] = Factions.STARTING
	held[faction] = clampi(int(held.get(faction, 0)) + amount, 0, Factions.TOP)
	sheet.standing = held
	if int(held[faction]) >= Legacy.OFFICER_STANDING:
		var said := earn_lp(who, Legacy.OFFICER, "rising to %s of %s" % [Factions.rank(int(held[faction])), Factions.display_name(faction)], "officer:" + faction)
		if said:
			legacy_said.append(said)
	return int(held[faction])


## LP earned where nothing else tells it (a Faction's Standing): handed over once, for telling.
func legacy_news() -> Array[String]:
	var out := legacy_said.duplicate()
	legacy_said.clear()
	return out


## The best Standing with a Faction among the heroes here: who speaks for you all at its hall.
func faction_standing(faction: String) -> int:
	var best := 0
	for i in party.size():
		if _here(party[i]):
			best = maxi(best, standing_of(i, faction))
	return best


## {buyer: Standing} for the town's buyers.
func standings() -> Dictionary:
	var out := {}
	for buyer in buyers:
		out[buyer] = faction_standing(buyer)
	return out


## Word of the Voidkissed travels ahead: a hero with no Standing of 1 or better with any Faction here gains
## Associate with one, the one sharing their colours if there is one. [[name, Faction]] for each.
func word_travels() -> Array:
	var out: Array = []
	for i in party.size():
		if not _here(party[i]) or buyers.is_empty() or buyers.any(func(b: String) -> bool: return standing_of(i, b) >= Factions.STARTING):
			continue
		var sheet: Dictionary = party[i].data.sheet
		var pick: String = buyers[0]
		for b in buyers:
			if Factions.DATA[b].colour in [sheet.get("primary", ""), sheet.get("secondary", "")]:
				pick = b
				break
		add_standing(i, pick, Factions.STARTING)
		out.append([str(party[i].data.name), pick])
	return out


## The client's Faction, after its job went well (+1) or badly (-1), for each hero here. [[name, new Standing]].
func client_standing(amount: int) -> Array:
	var client: String = job_info().client if contract else ""
	var out: Array = []
	if client.is_empty():
		return out
	for i in party.size():
		if _here(party[i]):
			var before := standing_of(i, client)
			var after := add_standing(i, client, amount)
			if after != before:
				out.append([str(party[i].data.name), after])
	return out


## A board job's Influence and Good Word terms, paid with the job: lines saying what each of you gets.
## (Standing comes through client_standing; Fame through job_limelight.)
func board_rewards() -> Array[String]:
	var lines: Array[String] = []
	if "influence" in terms:
		var named: Array[String] = []
		for i in party.size():
			if _here(party[i]):
				add_influence(i, Board.INFLUENCE_GAIN)
				named.append(str(party[i].data.name))
		if not named.is_empty():
			lines.append("Your names go up on the board as the ones who did it: %d Influence here for %s." % [Board.INFLUENCE_GAIN, ", ".join(named)])
	if "good_word" in terms:
		var here: Array = buyers.filter(func(f: String) -> bool: return Factions.DATA.has(f))
		for i in party.size():
			if not _here(party[i]) or here.is_empty():
				continue
			var lowest: String = here[0]
			for f: String in here:
				if standing_of(i, f) < standing_of(i, lowest):
					lowest = f
			var before := standing_of(i, lowest)
			var after := add_standing(i, lowest, 1)
			if after != before:
				lines.append("A note of merit reaches %s: %s is %s of it now." % [Factions.display_name(lowest), party[i].data.name,
					("an " if Factions.rank(after)[0] in "AEIOU" else "a ") + Factions.rank(after)])
	return lines


## The client is a Faction, and one of you is Trusted by it: its contracts open with two terms.
func trusted_client() -> bool:
	var client: String = job_info().client if contract else ""
	return not client.is_empty() and faction_standing(client) >= Factions.TRUSTED


## Secrets learned by Skulduggery: [{"town", "text"}]. Let slip in the Noble Quarter, or sold to the fence, in their own town.
var secrets: Array[Dictionary] = []


func secrets_here() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	out.assign(secrets.filter(func(s: Dictionary) -> bool: return s.town == town()))
	return out


## A Faction backs you as a town would for 5 Influence, once a visit: an Officer's due. Factions already asked.
var backed: Array[String] = []


## Who's best known here, or -1.
func best_known(where := "") -> int:
	var best := -1
	for i in party.size():
		if _here(party[i]) and (best < 0 or influence_of(i, where) > influence_of(best, where)):
			best = i
	return best


func add_influence(who: int, amount: int, where := "") -> void:
	var at := where if where else town()
	var sheet: Dictionary = party[who].data.sheet
	var held: Dictionary = sheet.get("influence", {}).duplicate()
	held[at] = clampi(int(held.get(at, 0)) + amount, Towns.LEAST, Towns.limit(at))
	sheet.influence = held


## Bad news sticks to everyone in the party.
func shame(amount: int, where := "") -> void:
	for i in party.size():
		if _here(party[i]):
			add_influence(i, -amount, where)


## A favour called in, from whoever is best known. false if nobody has that much.
func spend_influence(amount: int, where := "") -> bool:
	var who := best_known(where)
	if who < 0 or influence_of(who, where) < amount:
		return false
	add_influence(who, -amount, where)
	return true


func limelight_of(who: int) -> int:
	return int(party[who].data.get("sheet", {}).get("limelight", 0))


func set_limelight(who: int, amount: int) -> void:
	party[who].data.sheet.limelight = maxi(amount, 0)


## The fine the watch here wants from the party, or 0. Anyone present who's wanted makes it the party's.
func wanted(where := "") -> int:
	var at := where if where else town()
	var most := 0
	for member in party:
		if _here(member):
			most = maxi(most, int(member.data.sheet.get("wanted", {}).get(at, 0)))
	return most


func set_wanted(amount: int, where := "") -> void:
	var at := where if where else town()
	for member in party:
		if _here(member):
			var owed: Dictionary = member.data.sheet.get("wanted", {}).duplicate()
			if amount > 0:
				if amount > int(owed.get(at, 0)):
					crew.moved("wanted")
				owed[at] = amount
			else:
				owed.erase(at)
			member.data.sheet.wanted = owed


func banned(where := "") -> bool:
	var at := where if where else town()
	return party.any(func(m: Dictionary) -> bool: return _here(m) and at in m.data.sheet.get("banned", []))


## Blood on the street: everyone here is shut out for good, and their name is mud.
func ban(where := "") -> void:
	var at := where if where else town()
	for i in party.size():
		if _here(party[i]):
			var list: Array = party[i].data.sheet.get("banned", []).duplicate()
			if not at in list:
				list.append(at)
			party[i].data.sheet.banned = list
			add_influence(i, Towns.LEAST * 4, at)


## Home from the job: fame if there's proof, Treasure or the job done. Rolled in town.
func come_home(tension: float) -> void:
	crew.new_delve()
	if not board_job.is_empty() and job == "unfinished":
		job_progress.left = {"tension": tension, "day": day()}  # for the Serenity when you're back
	limelight_due = Towns.limelight(tension) + (job_limelight() if job == "banished" else 0) if job == "banished" or not finds.is_empty() else 0
	if limelight_due > 0 and job_progress.get("heart", false):
		limelight_due += 1  # the heart cut too, on a job that didn't ask for it


## Leaving town: two Limelight become one Influence here, then what's left fades by the town's drain.
## [[name, influence gained]] for those who gained any.
func invest_limelight() -> Array:
	var out: Array = []
	for i in party.size():
		if not _here(party[i]):
			continue
		var fame := limelight_of(i)
		var room := Towns.limit(town()) - influence_of(i)
		var gained := mini(fame / Towns.LIMELIGHT_PER_INFLUENCE, maxi(room, 0))
		if gained > 0:
			add_influence(i, gained)
			out.append([party[i].data.name, gained])
		var drain := 0 if party[i].get("undrained", false) else Towns.drain(town())  # a lucky night out
		party[i].erase("undrained")
		set_limelight(i, fame - gained * Towns.LIMELIGHT_PER_INFLUENCE - drain)
	return out


## Online: what a guest needs to build the same level as the host.
func net_snapshot() -> Dictionary:
	var members := party.map(func(m: Dictionary) -> Dictionary:
		var d := m.duplicate()
		d.case = (m.case as Backpack).to_net()
		return d)
	return {"contract": contract, "seed": seed_value, "depth": depth, "coins": coins, "aether": aether, "lead": lead, "light": light,
		"light_left": light_left, "bearer": bearer, "boons": boons, "omen": omen, "reckoning": reckoning, "standing": standing, "secrets": secrets, "climbing_gear": climbing_gear, "rescued": rescued, "holdings": holdings, "holding_paid": holding_paid, "own_wagon": own_wagon, "debt_terms": debt_terms, "estate": estate, "nemesis": nemesis,
		"approach": approach, "rumours": rumours, "job": job, "terms": terms, "board_job": board_job, "job_progress": job_progress, "party": members, "crew": crew.to_dict(), "bloodlines": bloodlines}


func load_net_snapshot(d: Dictionary) -> void:
	contract = d.contract
	seed_value = d.seed
	depth = d.depth
	coins = d.coins
	aether = int(d.get("aether", 0))
	lead = d.lead
	light = d.light
	light_left.assign(d.light_left)
	bearer = d.bearer
	boons.assign(d.boons)
	omen = d.omen
	reckoning = bool(d.get("reckoning", false))
	standing = d.standing
	secrets.assign(d.get("secrets", []))
	climbing_gear = bool(d.get("climbing_gear", false))
	rescued = int(d.get("rescued", 0))
	holdings = int(d.get("holdings", 0))
	holding_paid = d.get("holding_paid", {})
	own_wagon = d.get("own_wagon", {})
	debt_terms = int(d.get("debt_terms", 0))
	estate = d.get("estate", {})
	bloodlines = d.get("bloodlines", {})
	nemesis = d.nemesis
	approach = d.approach
	rumours.assign(d.rumours)
	job = d.job
	terms.assign(d.terms)
	board_job = d.get("board_job", {})
	job_progress = d.get("job_progress", {})
	crew.from_dict(d.get("crew", {}))
	party.clear()
	for m: Dictionary in d.party:
		var member := m.duplicate()
		member.case = Backpack.from_net(m.case)
		party.append(member)


## The other towns, by contract, that a road leads to from here.
func roads() -> Array[String]:
	var out: Array[String] = []
	for other: String in CONTRACTS:
		if has_town(other) and CONTRACTS[other].town != town():
			out.append(other)
	return out


## Into another town on the road between: its job as it was left (or a new one), its dungeon,
## its Factions. The party, its coin, finds and the calendar carry on.
func travel_to(next: String) -> void:
	settle_board()  # the town's own job back first: that's the one the town remembers
	if board_job.is_empty() and job in ["done", "failed"]:
		settled[contract] = job
	board_job = {}
	board_stash = []
	job_progress = {}
	contract = next
	crew.moved("descend")  # somewhere new
	job = str(settled.get(next, ""))
	terms.clear()
	deadline = 0
	from_town = true
	extra_supplies = 0
	extra_crew = 0
	rumours.clear()
	depth = 1
	nemesis = {}
	boons.clear()
	exp_earned = {}  # Omen waits for the next dungeon, wherever it is
	wagon_damage = 0
	rescue_owed = 0
	rescued = 0
	buyers.assign(CONTRACTS[next].buyers)
	Tension.reset(CONTRACTS[next].tension)
	_new_map()


# --- Debts ---

## What the party owes this contract's client. Every hero who was there carries the same debt.
func debt(p_contract: String) -> int:
	var most := 0
	for member in party:
		most = maxi(most, int(member.data.get("sheet", {}).get("debts", {}).get(p_contract, 0)))
	return most


func debts() -> Dictionary:
	var out := {}
	for member in party:
		for key: String in member.data.get("sheet", {}).get("debts", {}):
			out[key] = debt(key)
	return out


func debt_total() -> int:
	var total := 0
	for key: String in debts():
		total += int(debts()[key])
	return total


func add_debt(p_contract: String, amount: int) -> void:
	_set_debt(p_contract, debt(p_contract) + amount)


## Paid off, some or all of it. Hands back what's still owed.
func pay_debt(p_contract: String, amount: int) -> int:
	var left := maxi(debt(p_contract) - amount, 0)
	_set_debt(p_contract, left)
	return left


func _set_debt(p_contract: String, amount: int) -> void:
	for member in party:
		if not member.data.has("sheet"):
			continue
		var held: Dictionary = member.data.sheet.get("debts", {}).duplicate()
		if amount > 0:
			held[p_contract] = amount
		else:
			held.erase(p_contract)
		member.data.sheet.debts = held


## Blacklisted: the client's Faction won't buy from you or hire you, anywhere, until it's paid.
func blacklisted(faction: String) -> bool:
	for key: String in debts():
		if CONTRACTS.get(key, {}).get("client", "") == faction and faction != "":
			return true
	return false


## The Collectors on the road: one per hero, one more per 100 owed, a Captain at their head.
func collectors() -> Array[String]:
	var ids: Array[String] = ["bandit_captain"]
	var living := party.filter(func(m: Dictionary) -> bool: return m.alive and not m.lost).size()
	for i in maxi(living + debt_total() / COLLECTOR_PER - 1, 1):
		ids.append("bandit")
	return ids


## The Collectors got past the wagon: coin first, then Treasure from the wagon at Base Price, until
## the debts are covered. What they take pays them. Hands back [coin, pieces] taken.
func collected() -> Array:
	var took_coin := 0
	var pieces: Array[String] = []
	for key: String in debts():
		var start := debt(key)
		var owed := start
		var coin := mini(coins, owed)
		coins -= coin
		took_coin += coin
		owed -= coin
		while owed > 0:
			var piece := _wagon_treasure()
			if piece.is_empty():
				break
			wagon.erase(piece)
			pieces.append(str(piece.name))
			owed -= Treasure.base_price(piece.quality)
		pay_debt(key, start - maxi(owed, 0))
	return [took_coin, pieces]


func _wagon_treasure() -> Dictionary:
	for i in range(safe_in_wagon(), wagon.size()):  # what's in the Strongbox stays there
		if wagon[i].kind == "treasure":
			return wagon[i]
	return {}


func descend() -> void:
	depth += 1
	crew.moved("descend")
	nemesis = {}  # a new dungeon: it can't follow you
	_new_map()


func _new_map() -> void:
	crew.new_delve()
	if not board_job.is_empty():
		map = DungeonMap.job(hash([seed_value, board_job.seed]), int(board_job.die), String(board_job.region), job_kind(), board_job.has("captive"))
		current_id = 0
		return
	match contract:
		"barrow":
			map = DungeonMap.barrow(hash([seed_value, contract]))
		"fernhollow":
			map = DungeonMap.cellar(hash([seed_value, contract]))
		"workings":
			map = DungeonMap.mine(hash([seed_value, contract]))
		_:
			map = DungeonMap.generate(hash([seed_value, depth]), depth)
	current_id = 0


## The marching order, first to last: everyone in the party, the set order first.
func march() -> Array[int]:
	var out: Array[int] = []
	for i in marching:
		if i >= 0 and i < party.size() and not i in out:
			out.append(i)
	if out.is_empty():
		out.append(lead)
	for i in party.size():
		if not i in out:
			out.append(i)
	return out


## Put this hero first in line, or last.
func march_first(who: int) -> void:
	var order := march()
	order.erase(who)
	order.push_front(who)
	marching = order


func march_last(who: int) -> void:
	var order := march()
	order.erase(who)
	order.append(who)
	marching = order


func current() -> Dictionary:
	return map.nodes[current_id]


func shift_standing(race: String, amount: float) -> void:
	standing[race] = clampf(standing.get(race, 0.0) + amount, -100.0, 100.0)


func accept_boon(id: String) -> void:
	crew.moved("boon")
	boons.append(id)
	omen += int(Boons.DATA[id].omen)


## A new node takes the waiting boons, and the dungeon spends its Omen on the same ground.
func settle_omen(info: Dictionary) -> void:
	info.boons = boons.duplicate()
	boons.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([info.seed, "omen"])  # its own stream, so the layout stays what the seed says
	var bought := Omens.buy(omen, rng, omen if reckoning else Omens.LIMIT)
	reckoning = false
	info.omens = bought
	omen -= Omens.price(bought)


# --- Light ---

func burn(delta: float) -> void:
	if light == Light.DARK:
		return
	light_left[light] -= delta
	if light_left[light] > 0.0:
		return
	light_left[light] = 0.0
	if _refill(light):
		Events.say("You light another torch" if light == Light.TORCH else "You refill the lantern", Color("e0913a"))
		return
	var other := Light.LANTERN if light == Light.TORCH else Light.TORCH
	light = other if has_light(other) else Light.DARK
	bearer = lead
	if light != Light.DARK and light_left[light] <= 0.0:
		_refill(light)
	Events.say("Your last light goes out" if light == Light.DARK else "It burns out. You switch to the %s." % LIGHT_NAME[light].to_lower(), Color("e0913a"))


## A long while in one place: the light burns through torch after torch if it has to.
func pass_time(seconds: float) -> void:
	while seconds > 0.0 and light != Light.DARK:
		var step := minf(seconds, maxf(light_left[light], 0.01))
		burn(step)
		seconds -= step


## Lantern light needs someone living with a lantern on their pack.
func has_light(kind: Light) -> bool:
	if kind == Light.LANTERN and not party.any(func(m: Dictionary) -> bool: return m.alive and m.case.lantern):
		return false
	return light_left[kind] > 0.0 or spare(kind) > 0


## Spare torches, or flasks of oil, in the packs of the living.
func spare(kind: Light) -> int:
	var total := 0
	for member in party:
		if member.alive:
			total += member.case.torches if kind == Light.TORCH else member.case.oil
	return total


## A tap of the light button: torch to lantern and back. With nothing to swap to, it douses the light, or lights
## it again. What you put away keeps what it had left. who: takes the torch in hand.
func switch_light(who := lead) -> void:
	if light == Light.DARK:
		douse_or_relight(who)
		return
	var other := Light.TORCH if light == Light.LANTERN else Light.LANTERN
	if has_light(other):
		_take_up(other, who)
	else:
		douse()


## A hold of the light button: dark at once, or the light you doused back again (else the lantern, else a torch).
func douse_or_relight(who := lead) -> void:
	if light != Light.DARK:
		douse()
		return
	for kind: Light in [doused, Light.LANTERN, Light.TORCH]:
		if kind != Light.DARK and has_light(kind):
			_take_up(kind, who)
			return
	Events.say("You have no light left")


## Put the light out on purpose. It keeps what it had left.
func douse() -> void:
	if light == Light.DARK:
		return
	doused = light
	light = Light.DARK
	Events.say("You douse the torch" if doused == Light.TORCH else "You shutter the lanterns", Color("9a8a70"))


func _take_up(kind: Light, who: int) -> void:
	light = kind
	doused = Light.DARK
	bearer = who
	if light_left[light] <= 0.0:
		_refill(light)
	if light == Light.TORCH:
		var held: Dictionary = Weapons.DATA[party[who].data.weapon].one_handed
		Events.say("Torch in hand: %s" % held.text, Color("e0913a"))
	else:
		Events.say("Lanterns lit, both hands free", Color("e0913a"))


## Into who's compartment, if there's room. Lit at once if you were in the dark.
func find_light(kind: Light, who := lead) -> bool:
	if not give({"kind": "torch" if kind == Light.TORCH else "oil"}, who):
		return false
	if light == Light.DARK and doused == Light.DARK and has_light(kind):
		light = kind
		bearer = lead
		if light_left[kind] <= 0.0:
			_refill(kind)
	return true


## Out of the dark with whatever you've got: the lantern if you can, else a torch.
func light_up() -> void:
	if light != Light.DARK:
		return
	for kind in [Light.LANTERN, Light.TORCH]:
		if has_light(kind):
			light = kind
			bearer = lead
			if light_left[kind] <= 0.0:
				_refill(kind)
			return


## Room left for spare light in the living's packs: torch tubes, or oil in their lanterns.
func light_room(kind: Light) -> int:
	var room := 0
	for member in party:
		if member.alive:
			room += Backpack.TORCH_ROOM - member.case.torches if kind == Light.TORCH else \
				(Backpack.OIL_ROOM - member.case.oil if member.case.lantern else 0)
	return room


## The bearer's own spares first, then anyone's.
func _refill(kind: Light) -> bool:
	var order: Array = [bearer]
	order.append_array(range(party.size()).filter(func(i: int) -> bool: return i != bearer))
	for i: int in order:
		var case: Backpack = party[i].case
		if not party[i].alive:
			continue
		if kind == Light.TORCH and case.torches > 0:
			case.torches -= 1
		elif kind == Light.LANTERN and case.oil > 0:
			case.oil -= 1
		else:
			continue
		light_left[kind] = BURN[kind]
		return true
	return false


## Exhaustion from a hero's Injuries, which rest doesn't clear.
static func lasting(data: Dictionary) -> float:
	return minf(float(data.get("sheet", {}).get("injuries", 0)), Fighter.MAX_STRAIN)


## Camping: wounds and exhaustion go. Dread stays until you leave the dungeon.
func rest() -> void:
	for member in party:
		if member.alive:
			member.hp = float(member.data.hp)
			var ill := false
			if not String(member.get("disease", "")).is_empty():
				var dice := RandomNumberGenerator.new()
				dice.seed = hash([seed_value, rests, party.find(member), "disease"])
				ill = not Disease.shake_off(member, party.find(member), dice)
			member.exhaustion = Disease.after_rest(ill, float(member.exhaustion), lasting(member.data))
			member.dread_meter = 0.0
			member.stood = false
			member.spent = {}
			Luck.rested(member)
			member.drained = 0.0
			member.erase("beast_hp")  # a Master of Hounds' beast rests too
	var settle := rest_tension()
	for f in crew.followers:
		f.erase("health")  # and so do the Followers
		f.erase("mended")
	for line in Rituals.study(party):  # a Ritualist's book, mastered
		Events.say(line, Rituals.COLOR)
	for line in Ammo.fletch_party(party):  # arrows whittled by the fire
		Events.say(line, Ammo.GREY)
	for line in Heritage.rested([]):  # a Wasteland Goblin's mutation
		Events.say(line, Color("9fc08a"))
	Tension.add(settle, "Hours pass" if settle > 0.0 else "Your Followers keep the camp; the Bloom settles")


func anyone_alive() -> bool:
	return party.any(func(m: Dictionary) -> bool: return m.alive)


func haul_value() -> int:
	return coins + finds_value()


## At Base Price.
func finds_value() -> int:
	var total := 0
	for find in finds:
		total += Treasure.base_price(find.quality)
	return total


## The endless dungeon's town has two Factions buying, picked by the run's seed.
func _two_buyers() -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([seed_value, "buyers"])
	var all := Factions.DATA.keys()
	var first: String = all[rng.randi_range(0, all.size() - 1)]
	all.erase(first)
	return [first, all[rng.randi_range(0, all.size() - 1)]]


## What buyer pays for find. The client under First Refusal pays the Favoured Price for any type it takes.
func price(buyer: String, find: Dictionary) -> int:
	var paid := _price(buyer, find)
	return int(paid * Caravan.CABINET) if paid > 0 and find.get("restored", false) else paid  # it rode home in the Cabinet


func _price(buyer: String, find: Dictionary) -> int:
	if buyer != CLIENT:
		return Factions.price(buyer, find, faction_standing(buyer) if Factions.DATA.has(buyer) else 0)
	var client: String = job_info().client
	return -1 if client and Factions.price(client, find, faction_standing(client)) < 0 else int(Treasure.PRICES[find.quality][2])


## Who'll buy it here: the market, the town's Factions, and the client if you have First Refusal.
func offers(find: Dictionary) -> Array[String]:
	var out := Factions.offers(find, buyers, standings())
	if "first_refusal" in terms and price(CLIENT, find) >= 0:
		out.append(CLIENT)
	return out


## [buyer, price]: the best offer in town.
func best_offer(find: Dictionary) -> Array:
	var best: Array = [Factions.MARKET, price(Factions.MARKET, find)]
	for buyer in offers(find):
		if price(buyer, find) > best[1]:
			best = [buyer, price(buyer, find)]
	return best


func buyer_name(buyer: String) -> String:
	return "%s (First Refusal)" % job_info().client_name if buyer == CLIENT else Factions.display_name(buyer)


## Each piece to the buyer chosen for it, in the same order as finds. The coin is yours.
func sell_to(choice: Array) -> int:
	var total := 0
	var all := finds
	for i in all.size():
		total += maxi(price(choice[i], all[i]), 0)
	coins += total
	if total >= BIG_PAYDAY:
		crew.moved("payday")
	wagon.clear()
	for member in party:
		member.case.take_treasure()
	return total


func carried_by(who: int) -> Array[Dictionary]:
	return wagon.duplicate() if who == WAGON else party[who].case.treasure()


## Into who's pack wherever it fits, or onto the wagon. False, and not taken, if there's no room.
func give(item: Dictionary, who: int) -> bool:
	if who == WAGON:
		if cargo_left() <= 0:
			return false
		_load(item)
		return true
	return party[who].case.stow(item)


# --- Holdings and the wagon (Caravan) ---

## Holdings bought or given: `who` (a hero's name) is recorded as having put them in.
func add_holdings(count: int, who: String) -> void:
	holdings += count
	holding_paid[who] = int(holding_paid.get(who, 0)) + count


## Spend unspent Holdings on something (the wagon, an upgrade, a Warhorse). False if there aren't enough.
func spend_holdings(count: int) -> bool:
	if holdings < count:
		return false
	holdings -= count
	return true


## The wagon on the road: the party's own, or the standard cart a client lends ({} has nothing fitted).
func the_wagon() -> Dictionary:
	return own_wagon


## Whether the party's own wagon can roll: it has one, and it isn't wrecked.
func wagon_rolls() -> bool:
	return not own_wagon.is_empty() and Caravan.max_armor(own_wagon) - int(own_wagon.get("damage", 0)) > 0


## How many pieces the wagon can carry, and how many more fit.
func cargo() -> int:
	return Caravan.cargo(own_wagon if wagon_rolls() else {})


func cargo_left() -> int:
	return cargo() - wagon.size()


# --- The Estate ---

## Which Term of the calendar it is (5 days each), and which month.
func term_now() -> int:
	return (day() - 1) / Lifestyles.DAYS


func month_now() -> int:
	return (day() - 1) / Calendar.MONTH_DAYS


## The Estate is by the town you're in.
func estate_here() -> bool:
	return not estate.is_empty() and estate.town == town()


## The land granted, the house and first fields paid for: a Homestead with 1d4 Retainers. false if not.
func found_estate(first: int) -> bool:
	if not estate.is_empty() or holdings < Estate.FOUND_HOLDINGS or influence() < Estate.GRANT_INFLUENCE:
		return false
	spend_influence(Estate.GRANT_INFLUENCE)
	spend_holdings(Estate.FOUND_HOLDINGS)
	estate = Estate.found(town(), first, term_now(), month_now())
	estate["land"] = EstateLand.grant(hash([seed_value, town(), "land"]), EstateLand.region_of(town()))
	estate["works"] = []
	estate["plans"] = []
	estate["stock"] = 0
	return true


## Ground for an Estate from before the grid.
func estate_land() -> void:
	if estate.is_empty():
		return
	if not estate.has("land"):
		EstateLand.carry_over(estate, hash([seed_value, String(estate.town), "land"]), EstateLand.region_of(String(estate.town)))
		estate["plans"] = []
		estate["stock"] = 0
	if estate.get("walls", false) and not estate.has("walled"):
		EstateLand.wall_round(estate)  # walls from before the grid: round the land as it is
	for b: Dictionary in estate.buildings:
		if not b.has("at"):  # somewhere to stand, the first place it fits
			var spot := EstateLand.first_fit(estate, String(b.id))
			if spot.x >= 0:
				b["at"] = EstateLand.key(Vector2i(spot.x, spot.y))
				b["turn"] = spot.z


## Why this lot can't be bought, or "".
func cant_buy_lot() -> String:
	var land: Dictionary = estate.get("land", {})
	if int(estate.tier) >= EstateLand.TIER_AT.size() - 1 and (land.cells as Array).size() >= EstateLand.TIER_AT[-1] + 24:
		return "The neighbours won't sell any more."
	if coins < EstateLand.lot_price(land):
		return "The next lot is %d coin." % EstateLand.lot_price(land)
	return ""


## Another 2 x 2 lot of land. Past a Hall it buys out a neighbour: 1 Influence in the town, or without it,
## a sore neighbour (the Rival comes easier). The Estate grows with the land. Lines to tell.
func buy_lot(lot: Vector2i) -> Array[String]:
	var land: Dictionary = estate.land
	var lines: Array[String] = []
	coins -= EstateLand.lot_price(land)
	if EstateLand.buys_out(land):
		if spend_influence(EstateLand.NEIGHBOUR_INFLUENCE, String(estate.town)):
			lines.append("Buying out the neighbour costs %d Influence in %s too." % [EstateLand.NEIGHBOUR_INFLUENCE, estate.town])
		else:
			estate.sore = int(estate.get("sore", 0)) + 1
			lines.append("The neighbour sells, and won't forget it: a rival's claim comes easier now.")
	var before := (land.features as Array).size()
	EstateLand.buy_lot(land, lot, hash([seed_value, String(estate.town), "land"]), EstateLand.region_of(String(estate.town)))
	if (land.features as Array).size() > before:
		lines.append("The new ground holds %s." % EstateLand.FEATURES[land.features[-1].kind].name)
	var tier := EstateLand.tier_for(land)
	if tier == Estate.SIZES.size() - 1 and influence() < int(Estate.SIZES[tier].get("influence", 0)):
		tier -= 1  # a Demesne wants the House's Influence too
	if tier > int(estate.tier):
		estate.tier = tier
		lines.append("With that much land it's a %s now: room for %d Retainers." % [Estate.size(estate).name, Estate.most_retainers(estate)])
		var said := earn_lp(0, Legacy.ESTATE, "growing the Estate")
		if said:
			lines.append(said)
	return lines


## A planned building or work goes up: paid for (the stockpile first), working from the next Term.
func raise_planned(id: String) -> bool:
	var at: Array = []
	var turn := 0
	for p: Dictionary in estate.get("plans", []):
		if String(p.id) == id:
			at = p.at
			turn = int(p.get("turn", 0))
	if at.is_empty() or not Estate.cant_build(estate, id, holdings).is_empty():
		return false
	var cost := EstateLand.plan_cost(estate, id)
	var paid := EstateLand.stock_pays(estate, cost)
	estate.stock = int(estate.get("stock", 0)) - paid * EstateLand.LOADS_PER_HOLDING
	spend_holdings(cost - paid)
	var moved := EstateLand.moving(estate, id)
	EstateLand.unplan(estate, id)
	if moved:  # carried over: it keeps its improvements and stands idle the Term it moves
		for b: Dictionary in estate.buildings:
			if String(b.id) == id:
				b.at = at
				b.turn = turn
				b.ready = int(estate.term) + 1
	elif EstateLand.WORKS.has(id):
		estate.works.append({"id": id, "at": at, "ready": int(estate.term) + 1})
	else:
		estate.buildings.append({"id": id, "upgrades": 0, "at": at, "turn": turn, "ready": int(estate.term) + 1})
	return true


## An Officer's level at home, or -1 if nobody holds the post. The Atlas Guild counts 2 higher.
func officer_level(post: String) -> int:
	var at := crew.post_level(post)
	return at


## Retainers come to the land, up to what it holds. How many came.
func add_retainers(count: int) -> int:
	if estate.is_empty():
		return 0
	var came := clampi(count, 0, Estate.most_retainers(estate) - int(estate.retainers))
	estate.retainers = int(estate.retainers) + came
	return came


## The Estate runs while you're away: every Term the Steward's rent (less the House's share), the
## Herb Garden and the Bank; every month the Granary and the Abbey. Lines go to estate.news, for
## when you're next home. Each Term has its own dice, so it comes out the same however it's caught up.
func run_estate() -> void:
	if estate.is_empty():
		return
	estate_land()
	# In the calendar's order, a month's turn before the Term that starts on the same day.
	while int(estate.term) < term_now() or int(estate.month) < month_now():
		var term_day := (int(estate.term) + 1) * Lifestyles.DAYS
		var month_day := (int(estate.month) + 1) * Calendar.MONTH_DAYS
		if int(estate.month) < month_now() and (month_day <= term_day or int(estate.term) >= term_now()):
			estate.month = int(estate.month) + 1
			_estate_month(int(estate.month))
		else:
			estate.term = int(estate.term) + 1
			_estate_term(int(estate.term))


func _estate_term(term: int) -> void:
	var steward := officer_level("Steward")
	var gross := Estate.income(estate, steward)
	var month := term * Lifestyles.DAYS / Calendar.MONTH_DAYS
	var why := ""
	if month == int(estate.get("blight", -1)):
		gross = 0
		why = "the blight"
	elif month == int(estate.get("harvest", -1)):
		gross *= 2
		why = "a good harvest: double"
	if estate.get("rival", false) and gross > 0:
		gross /= 2
		why = "halved while a rival disputes the claim"
	if gross > 0:
		var share := Estate.house_share(gross, steward)
		var net := gross - share
		var owed := mini(int(estate.get("tax_owed", 0)), net)
		estate.tax_owed = int(estate.get("tax_owed", 0)) - owed
		estate.treasury = int(estate.treasury) + net - owed
		_estate_news("Term %d: the Steward collects %d coin of rent%s, and the House takes %d%s." % [term + 1, gross, " (%s)" % why if why else "",
			share, " and %d more of the tax still owed" % owed if owed > 0 else ""])
	elif why == "the blight" and steward >= 0:
		_estate_news("Term %d: the fields are blighted, and there's no rent." % (term + 1))
	if Estate.has(estate, "herb_garden"):
		estate.herbs = int(estate.get("herbs", 0)) + 1 + Estate.ups(estate, "herb_garden")
		estate.batches = int(estate.get("batches", 0)) + 1  # Cultivate Ingredients: a Batch of herbs besides
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([seed_value, "estate works", term])
	for line in EstateLand.work_term(estate, rng, Estate.works_running(estate)):
		_estate_news("Term %d: %s" % [term + 1, line])
	clocks_turn(1)


## Every running clock on the Estate, n segments on: the Bank's, and each project's.
func clocks_turn(n: int) -> void:
	bank_turns(n)
	var done: Array = []
	for p: Dictionary in estate.get("projects", []):
		p.filled = int(p.filled) + n
		if int(p.filled) >= Estate.project_segments(p.id):
			done.append(p)
	for p: Dictionary in done:
		estate.projects.erase(p)
		_project_done(p)


func bank_segments() -> int:
	return Estate.BANK_SEGMENTS - Estate.BANK_SHORTER * Estate.ups(estate, "bank")


## The Bank's clock: n segments. It pays when it fills, and starts again.
func bank_turns(n: int) -> void:
	if not Estate.has(estate, "bank"):
		return
	estate.bank = int(estate.bank) + n
	while int(estate.bank) >= bank_segments():
		estate.bank = int(estate.bank) - bank_segments()
		estate.treasury = int(estate.treasury) + Estate.BANK_PAYS
		_estate_news("The Bank's clock fills: %d coin to the Treasury." % Estate.BANK_PAYS)


## A project begun: its price paid, its Retainers used or tied up. arg: the map's road, the shrine's god.
func start_project(id: String, arg := "") -> void:
	var p: Dictionary = Estate.PROJECTS[id]
	spend_holdings(int(p.get("holdings", 0)))
	coins -= int(p.get("coin", 0))
	var hands := int(p.get("retainers", 0))
	if p.get("used", false):
		estate.retainers = int(estate.retainers) - hands
	else:
		estate.tied = int(estate.get("tied", 0)) + hands
	estate.projects.append({"id": id, "filled": 0, "arg": arg})


func _project_done(p: Dictionary) -> void:
	var name: String = Estate.PROJECTS[p.id].name
	match String(p.id):
		"clear_land":
			estate.extra_slots = int(estate.get("extra_slots", 0)) + 1
			_estate_news("%s is done: there's a new plot to build on." % name)
		"map":
			estate.maps.append(p.arg)
			_estate_news("The Cartographer's map of the road to %s is finished: you won't easily get Lost on it again." % CONTRACTS[p.arg].name)
		"shrine":
			estate.shrine = p.arg
			_estate_news("The Shrine to %s is raised. Pray there in a Term at home, and carry the god's favour into the next dungeon." % p.arg)
		"feast":
			for i in party.size():
				if party[i].alive and not party[i].lost and party[i].data.has("sheet"):
					add_influence(i, Estate.FEAST_INFLUENCE, estate.town)
			_estate_news("The Feast: half of %s comes, and talks about it for weeks. Influence +%d each there." % [estate.town, Estate.FEAST_INFLUENCE])
		"tournament":
			var fame := int(estate.tier) + 1 + Estate.TOURNEY_LIMELIGHT
			for i in party.size():
				if party[i].alive and not party[i].lost and party[i].data.has("sheet"):
					set_limelight(i, limelight_of(i) + fame)
			_estate_news("The Tournament: banners, jousts and a crowd. Limelight +%d each." % fame)
		"orchard":
			estate.orchard = true
			estate.tied = maxi(int(estate.get("tied", 0)) - int(Estate.PROJECTS.orchard.retainers), 0)
			_estate_news("The Orchard is grown, and its Retainers go back to the other work.")
		"spy":
			secrets.append({"town": estate.town, "text": _secret_text(Estate.GREAT_SECRETS, hash([seed_value, "spy", estate.term])), "great": true})
			_estate_news("The Spy comes home with a great secret. It's worth three of any other, or it ends a rival's claim.")
		"walls":
			EstateLand.wall_round(estate)
			_estate_news("The walls are up round all the land: Estate Defense +%d." % Estate.WALLS)


## A secret about a House or Faction of the Estate's town.
func _secret_text(pool: Array[String], seed_from: int) -> String:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_from
	var about: Array = []
	for key: String in CONTRACTS:
		if str(CONTRACTS[key].get("town", "")) == estate.town:
			for b: String in CONTRACTS[key].get("buyers", []):
				if not Factions.display_name(b) in about:
					about.append(Factions.display_name(b))
	var house := str(Towns.DATA.get(estate.town, {}).get("house", ""))
	if house:
		about.append("House " + house)
	if about.is_empty():
		about.append("The House that rules %s" % estate.town)
	var who: String = about[rng.randi_range(0, about.size() - 1)]
	return pool[rng.randi_range(0, pool.size() - 1)] % (who.left(1).to_upper() + who.substr(1))


func _estate_month(month: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([seed_value, "estate", month])
	var season := Estate.season(month)
	var month_name: String = Calendar.MONTHS[month % Calendar.MONTHS.size()]
	_settle_matters(month_name)
	_season_event(month, month_name, rng)
	if Estate.has(estate, "granary") and month != int(estate.get("blight", -1)):
		var put := Estate.GRANARY_SUPPLIES + Estate.GRANARY_MORE * Estate.ups(estate, "granary")
		estate.stores = int(estate.stores) + put
		_estate_news("%s: the Granary puts by %d Camp Supplies." % [month_name, put])
	var caught := Estate.works_running(estate).filter(func(id: String) -> bool: return id in ["weir", "lodge"]).size()
	if caught > 0:
		estate.stores = int(estate.stores) + EstateLand.SUPPLIES * caught
		_estate_news("%s: the weir and the lodge put by %d Camp Supplies." % [month_name, EstateLand.SUPPLIES * caught])
	for id: String in ["granary", "abbey"]:
		if Estate.has(estate, id) and season in (Estate.GRANARY_SEASONS if id == "granary" else Estate.ABBEY_SEASONS) \
				and not (id == "granary" and month == int(estate.get("blight", -1))):
			var came := add_retainers(rng.randi_range(1, Estate.RETAINER_GIFT) + Estate.ups(estate, id))
			if came > 0:
				_estate_news("%s: %d %s to the %s%s, and stay%s as Retainers." % [month_name, came, "people come" if came > 1 else "person comes",
					Estate.BUILDINGS[id].name, " for the surplus" if id == "granary" else " seeking refuge", "" if came > 1 else "s"])
	if estate.get("orchard", false):
		vault_or_stores(Items.treasure(["a basket of orchard fruit", "Flora", "High"]))
		_estate_news("%s: the Orchard gives a High quality Flora, kept for you." % month_name)
	var spy := officer_level("Spy")
	if month % 3 == 0 and spy > 0 and rng.randi_range(1, 6) <= spy:
		secrets.append({"town": estate.town, "text": _secret_text(Lifestyles.SECRETS, hash([seed_value, "spy season", month]))})
		_estate_news("%s: the Spy sends word of a secret, to use in %s." % [month_name, estate.town])


## Kept for you at the Estate: in the Vault, or with the stores if there isn't one.
func vault_or_stores(item: Dictionary) -> void:
	estate.vault.append(item)


## A matter left waiting through a whole month: the House takes its tax from the Treasury (and the
## rent, for what's left), and the Steward takes the refugees in.
func _settle_matters(month_name: String) -> void:
	for m: Dictionary in estate.get("matters", []).duplicate():
		match String(m.kind):
			"tax":
				var took := mini(int(estate.treasury), int(m.amount))
				estate.treasury = int(estate.treasury) - took
				estate.tax_owed = int(estate.get("tax_owed", 0)) + int(m.amount) - took
				_estate_news("%s: nobody paid the tax, so the House takes %d from the Treasury%s." % [month_name, took,
					", and will keep %d more out of the rent" % (int(m.amount) - took) if int(m.amount) > took else ""])
			"refugees":
				var came := add_retainers(int(m.count))
				_estate_news("%s: with nobody home to say otherwise, the Steward takes in %d of the refugees." % [month_name, came])
		estate.matters.erase(m)


## A d8 at the month's turn. The Sage turns aside Blight and Restless Spirits, and the Spy a Rival, on a d6
## equal to or under their level.
## kind: the d8's face, or 0 to roll it.
func _season_event(month: int, month_name: String, rng: RandomNumberGenerator, kind := 0) -> void:
	var sage := officer_level("Sage")
	var spy := officer_level("Spy")
	var event := kind if kind > 0 else rng.randi_range(1, 8)
	if kind == 0 and event == 8 and int(estate.get("sore", 0)) > 0:
		event = 6  # a neighbour bought out remembers: a quiet month becomes a rival's claim
	match event:
		1:
			if at_estate and not estate.has("raid"):
				# You're home: they come over the land from its most open side, and you meet them there.
				var side := EstateLand.open_side(estate)
				estate.raid = {"side": side, "count": Estate.RAID_BAND + int(estate.tier), "month": month}
				_estate_news("%s: raiders, coming over the fields from the %s! Meet them on the land." % [month_name, side])
				return
			var roll := rng.randi_range(1, 20)
			var total := roll + Estate.defense(estate)
			if total >= Estate.RAID_DC:
				_estate_news("%s: raiders come over the fields, and are seen off (%d + Defense %d)." % [month_name, roll, Estate.defense(estate)])
			else:
				_estate_news("%s: a raid (%d + Defense %d, against %d). %s" % [month_name, roll, Estate.defense(estate), Estate.RAID_DC, _raid_loss(rng)])
		2:
			if sage > 0 and rng.randi_range(1, 6) <= sage:
				_estate_news("%s: the Sage reads the signs and the fields are turned in time. No blight." % month_name)
			else:
				estate.blight = month
				_estate_news("%s: blight. The fields fail: no rent this month, and nothing from the Granary." % month_name)
		3:
			var due := Estate.TAX_PER_TIER * (int(estate.tier) + 1)
			estate.matters.append({"kind": "tax", "amount": due})
			_estate_news("%s: the House's tax collector wants %d coin, or %d Influence to forget it. Unpaid by next month, it comes out of the Treasury." % [
				month_name, due, Estate.TAX_INFLUENCE])
		4:
			var work := Estate.working(estate)
			work.erase("vault")
			if work.is_empty():
				_estate_news("%s: something old stirs on the land, finds nothing to haunt, and settles." % month_name)
			elif sage > 0 and rng.randi_range(1, 6) <= sage:
				_estate_news("%s: something old stirs on the land, and the Sage speaks it back to sleep." % month_name)
			else:
				estate.haunted = work[rng.randi_range(0, work.size() - 1)]
				_estate_news("%s: restless spirits. Nobody will work in the %s until they're laid to rest, with a Term of Estate Management." % [
					month_name, Estate.BUILDINGS[estate.haunted].name])
		5:
			var count := rng.randi_range(1, Estate.REFUGEES)
			estate.matters.append({"kind": "refugees", "count": count})
			_estate_news("%s: %d refugees arrive with nowhere else to go. Take them in or turn them away; if nobody's home, the Steward takes them in." % [month_name, count])
		6:
			if spy > 0 and rng.randi_range(1, 6) <= spy:
				_estate_news("%s: a neighbouring lord disputes your claim, and the Spy finds the leverage to make it go away." % month_name)
			elif not estate.get("rival", false):
				estate.rival = true
				_estate_news("%s: a neighbouring lord disputes your claim. Rent is halved until it's settled: 3 Influence, a great secret, or a duel with their champion." % month_name)
		7:
			estate.harvest = month
			_estate_news("%s: a good harvest. Double rent this month." % month_name)
		8:
			var came := add_retainers(rng.randi_range(1, Estate.FESTIVAL_RETAINERS))
			estate.festival = 1
			_estate_news("%s: a festival on the land. %d people stay on as Retainers, and there's Limelight for whoever's home." % [month_name, came])


## Raiders got what they came for: 1d4 Retainers, and half the Treasury unless there's a Vault.
func _raid_loss(rng: RandomNumberGenerator) -> String:
	var lost := mini(rng.randi_range(1, Estate.RAID_LOSS), int(estate.retainers))
	estate.retainers = int(estate.retainers) - lost
	var taken := 0 if Estate.has(estate, "vault") else int(estate.treasury) / 2
	estate.treasury = int(estate.treasury) - taken
	return "%d Retainer%s lost%s." % [lost, "" if lost == 1 else "s", ", and half the Treasury, %d coin" % taken if taken > 0 else ", but the Treasury's safe in the Vault"]


## An old ruin on the land, emptied: what was down there, and the ground clear to build on.
func ruin_emptied(rng: RandomNumberGenerator) -> Array[String]:
	var lines: Array[String] = []
	var squares := EstateLand.ruins(estate)
	if squares.is_empty():
		return lines
	estate.land.features.erase(EstateLand.feature_at(estate.land, squares[0]))
	var found := Items.treasure(["an old lord's grave goods", "Vestiges", "High"])
	vault_or_stores(found)
	lines.append("The old ruin's emptied: %s, kept for you at the house, and the ground is clear to build on." % Items.name_of(found))
	var magic := Enchants.hoard_find(rng, Enchants.party_jobs(), Enchants.HOARD_FROM + 2, roundi(party_level()))
	if not magic.is_empty() and give(magic, 0):
		lines.append("And in a niche: %s. It's in %s's pack." % [Enchants.title(magic), party[0].data.name])
	var arcana := Enchants.arcana_find(rng, Enchants.HOARD_ARCANA)
	if not arcana.is_empty() and give(arcana, 0):
		lines.append("And %s. It's in %s's pack." % [arcana.name, party[0].data.name])
	return lines


## A Raid fought on the land is over. Lines to tell.
func raid_over(won: bool) -> String:
	if not estate.has("raid"):
		return ""
	estate.erase("raid")
	if won:
		var came := add_retainers(1)
		return "The raiders are dead or fled, and the land is yours still.%s" % (" Word gets round: someone comes to work for you." if came > 0 else "")
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([seed_value, "raid lost", term_now()])
	return "The raiders carry off what they came for. %s" % _raid_loss(rng)


func _estate_news(line: String) -> void:
	var news: Array = estate.get("news", [])
	news.append(line)
	estate.news = news.slice(-12)  # the latest are enough


## A piece onto the wagon. In an Artifact Restoration Cabinet, Treasure comes home worth more.
func _load(item: Dictionary) -> void:
	if item.get("kind", "") == "treasure" and wagon_rolls() and "cabinet" in Caravan.working(own_wagon, extra_crew + Caravan.CREW + crew.people()):
		item["restored"] = true
	wagon.append(item)


## Pieces in a Strongbox (the first ones loaded): nobody steals them.
func safe_in_wagon() -> int:
	if not wagon_rolls():
		return 0
	var safe := 0
	for id in Caravan.fitted(own_wagon):
		if id in ["strongbox", "deep_strongbox"]:
			safe += int(Caravan.CARGO_ADD[id])
	return safe


## Two Terms with a debt unpaid: one Holding's worth is repossessed toward it, unspent Holdings first,
## then the wagon's upgrades, then the wagon. Hands back what was taken, or "".
func repossess() -> String:
	var taken := ""
	if holdings > 0:
		holdings -= 1
		taken = "an unspent Holding"
	elif not own_wagon.is_empty():
		taken = Caravan.strip(own_wagon)
		if taken.is_empty():
			own_wagon = {}
			taken = "your wagon"
	if taken.is_empty():
		return ""
	for key: String in debts():
		pay_debt(key, mini(debt(key), Caravan.HOLDING))
		break
	return taken


## Out of wherever it is: the wagon or a pack.
func remove_find(item: Dictionary) -> void:
	for i in wagon.size():
		if is_same(wagon[i], item):
			wagon.remove_at(i)
			return
	for member in party:
		if member.case.remove(item):
			return


## Out at the entrance, the porters load the Treasure you carried onto the wagon, as much as its Cargo
## takes. What doesn't fit stays in the packs.
func to_wagon() -> void:
	for member in party:
		for item: Dictionary in member.case.take_treasure():
			if cargo_left() > 0:
				_load(item)
			else:
				member.case.stow(item)


## Whatever the lost carried stays in the dark: Treasure and spare light. (The dead spilled theirs
## where they fell; their kit stays on the body.)
func lose_packs() -> int:
	var lost := 0
	for member in party:
		if member.lost:
			lost += member.case.take_treasure().size()
			member.case.torches = 0
			member.case.oil = 0
	return lost


## The client's share of the job's Treasure, at Base Price. Nothing with Salvage.
func cut_owed() -> int:
	if not contract or "salvage" in terms:
		return 0
	return ceili(finds_value() * float(job_info().get("cut", 0.0)))


# --- Town ---

## The negotiation's DC: 10 + the job's highest die face / 2.
func terms_dc() -> int:
	return 10 + int(job_info().get("die", 4)) / 2


## How many terms a CHA (Oration) total buys on top of the client's opening one. -1: a failure by 5 or more.
static func terms_won(total: int, dc: int) -> int:
	if total < dc:
		return -1 if total <= dc - 5 else 0
	return 1 + (total - dc) / 5


# --- The calendar ---

func day() -> int:
	return watch / WATCHES_A_DAY + 1


func hour() -> Journey.Hour:
	return (watch % WATCHES_A_DAY) as Journey.Hour


func pass_watch() -> void:
	watch += 1


## Real seconds spent in a dungeon move the clock too, more slowly.
func dungeon_time(seconds: float) -> void:
	_clock += seconds * DUNGEON_PACE
	while _clock >= WATCH_SECONDS:
		_clock -= WATCH_SECONDS
		watch += 1


## Too late: the deadline has passed.
func late() -> bool:
	return deadline > 0 and day() > deadline


func days_left() -> int:
	return deadline - day() + 1


## How long the client gives you: the contract's days, doubled with the Time term.
func deadline_days(with_terms: Array) -> int:
	var days := int(job_info().get("days", LONGEST_DEADLINE))
	return mini(days * 2, LONGEST_DEADLINE) if "time" in with_terms else days


## The job taken on these terms. The Advance is paid now, and the deadline set.
func take_job(agreed: Array[String]) -> void:
	terms = agreed.duplicate()
	job = "taken"
	deadline = day() + deadline_days(terms) - 1
	word_sent = ""
	if "advance" in terms:
		coins += advance()


func advance() -> int:
	return int(job_info().pay) / 2


## The pay owed on coming home with the job done: less the Advance already paid.
func pay_owed() -> int:
	return maxi(int(job_info().pay) - (advance() if "advance" in terms else 0) - (Board.INFLUENCE_PAY if "influence" in terms else 0), 0)


## Home without the job done: the Advance goes back, as much of it as you have. What you can't
## pay is a debt (CharacterSheet.debts), and the client blacklists you: all Influence in town goes.
func fail_job() -> int:
	job = "failed"
	crew.moved("job_failed")
	wagon_damage = 0  # no pay to take the mending out of
	if not "advance" in terms:
		return 0
	var back := mini(advance(), coins)
	coins -= back
	if back < advance():
		add_debt(contract, advance() - back)
		for i in party.size():
			if party[i].data.has("sheet") and influence_of(i) > 0:
				add_influence(i, -influence_of(i))
	return back


## What the healer asks to raise who, or -1 if they can't be: alive, lost, or past raising.
func raise_cost(who: int) -> int:
	var member := party[who]
	if member.alive or member.lost or member.deaths >= RAISE_LIMIT:
		return -1
	return Towns.price(RAISE_STEP * member.deaths, influence())


## Back on their feet, with a point of Exhaustion for every death. Rest clears it as usual.
func raise_dead(who: int) -> bool:
	var cost := raise_cost(who)
	if cost < 0 or coins < cost:
		return false
	coins -= cost
	var member := party[who]
	member.alive = true
	member.hp = float(member.data.hp)
	member.exhaustion = minf(float(member.deaths) + lasting(member.data), Fighter.MAX_STRAIN)
	member.dread = 0.0
	member.dread_meter = 0.0
	member.stood = false
	member.spent = {}
	member.drained = 0.0
	return true


## treasure: [name, type, quality]. Into who's pack if it fits, or straight to the wagon.
func take_find(treasure: Array, who := WAGON) -> bool:
	if not give(Items.treasure(treasure), who):
		return false
	Sfx.play("coin")
	Events.say("Found: %s (%s %s, %d)" % [treasure[0], treasure[2], treasure[1], Treasure.base_price(treasure[2])], Color("d8b65a"))
	return true


## A Nemesis ritual: Tension poured into one hunter. A second ritual feeds the one that walks.
## who: the party member who performs it (the Fallen Saint swears itself against them).
func call_nemesis(shape: String, charge: int, who := -1) -> void:
	coins -= charge * Nemeses.COIN_PER_CHARGE
	pass_time(Nemeses.RITUAL_TIME)
	Tension.add(-charge * Nemeses.PER_CHARGE, Nemeses.SHAPES[nemesis.get("shape", shape)].ritual)
	if nemesis.is_empty():
		nemesis = {"shape": shape, "charge": charge, "downs": 0, "checks": 0, "health": 1.0, "sworn": who}
		hunt_in = PATROL_EVERY
	else:
		nemesis.charge += charge


## The Charges a ritual could pour in now: it must leave the dungeon at least one point, and you must pay for it.
func nemesis_charges() -> Array[int]:
	var out: Array[int] = []
	for charge in Nemeses.CHARGES:
		if Tension.value - charge * Nemeses.PER_CHARGE >= Nemeses.PER_CHARGE and coins >= charge * Nemeses.COIN_PER_CHARGE:
			out.append(charge)
	return out


func save_lexicon() -> void:
	lexicon.save_to(Saves.file(LEXICON_FILE))
