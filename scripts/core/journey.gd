class_name Journey
extends RefCounted
## The road between places: a deck of Overworld cards, the Caravan, the Profile Die and the time
## of day. See docs/DESIGN.md, "The Journey". Rolls are hidden but real: there are no dice in a
## fight, but the road is out of the fight.
##
## Profile is kept as the tabletop die's face (1 to DIE), and shown as pips. It meets Tension on
## arrival and on leaving: tension_for() and face_for().

enum Hour { DAY, TWILIGHT, NIGHT }

const TIME_NAME: Array[String] = ["Day", "Twilight", "Night"]
const SUPPLIES_EACH := 10            ## Camp Supplies a person eats each camp
const QUARTERMASTER_EATS := 5        ## ... with a Quartermaster sharing it out
const FEED_EACH := 10                ## Camp Supplies thrown to each wolf
const WOLVES := [3, 3, 5]            ## a Wolf Pack by time of day
const SUPPLIES_PER_HERO := 50        ## what a contract's wagon is loaded with
const HEAVY_WAGON := 250             ## Treasure at Base Price that leaves deep ruts: Profile +1

var contract := ""
## On the road between towns: the contract whose town is at the end of it. "" on a job's road.
var to := ""
## Still to come, top first.
var deck: Array[String] = []
## Passed, in the order passed: the way home is this backwards.
var behind: Array[String] = []
var home := false
var time := Hour.DAY
## The time on the card or camp you're in: time is already the next one.
var now := Hour.DAY
## The day on the card or camp you're in.
var now_day := 1
## Legs since the last camp. The second costs a point of Exhaustion, the third two more, and so on.
var legs := 0
var sunlit := false                  ## a leg by day since camp: Photosynthesis
var stone_day := -1                  ## the day a Cragmaw last asked the stones
## Skyreading: the party knows north until the rest after this many (Run.rests). Can't get Lost.
var north_rests := -1
var die := 4
var profile := 3
## The Caravan's Profile: the lowest the die goes by camping.
var low := 3
var armor := 5
var mobility := 5
var crew := 3
var supplies := 0
## Climbing Gear on the wagon: advantage on the Narrow Pass.
var climbing := false
## The wagon on this road: the party's own ({upgrades, nest}, a copy), or {} for a lent cart.
var kit := {}
var own := false
var max_armor := 5
var flared := false                  ## Signal Flares went up this road
var flares_left := 0                 ## cards still to go that nobody gets Lost on
var tea_used := ""                   ## the card the Tea Service was poured on
var in_camp := false
## post: party index. guide, warden, wainwright, quartermaster: each filled by a hero, working at level_of().
var posts := {}
## The next card's tests have advantage: friendly travellers sharing the road.
var helped := false
## What's been done on the card in hand: "read", "talked", "crossed", "camped", "raided".
var done: Array[String] = []
## How many cards on top of the deck you know: the Waystone and scouting show them.
var known := 0
## Hazards crossed on the way out: on the way home they're passed with no test.
var cleared: Array[String] = []
## Threats killed or fed: they leave you be for the whole trip, there and back.
var settled: Array[String] = []
## A side path being chosen: the two side cards on offer. Empty when there's none.
var side_offer: Array[String] = []
## Friendly travellers share the road: the card after theirs has advantage.
var share_road := false
## Each card's country, by card: the seed its ground (Wilds) was stitched from, so the way home is the same.
var grounds := {}
## Where the road runs from and to, for the chart: a town, a dungeon. Swapped on the way home.
var start := ""
var goal := ""
## What became of each card walked, by card: "crossed", "settled", "fought off", "passed".
var notes := {}
## The trip so far, a line a card.
var log: Array[String] = []
## The party made camp at the end of the card they're on, in the same place.
var camp_here := false
## The wagon's Hold: blows it can take before it's torn up. -1: whole (Armor x HOLD_EACH).
var hold := -1
## Torn up: a crewman and a horse lost, and it limps on at half pace until a camp mends it.
var limping := false
## The Caravan's orders, given at the wagon. guide: the party index of the companion who walks with it
## and keeps it rolling, or -1. held: it waits where it is. double: Double Time, twice the pace.
var guide := -1
var held := false
var double := false
## The wagon went at Double Time on this card: everyone walking pays for it at the card's end.
var hurried := false
## What's been taken off the road, by card: the side pieces' finds already found.
var taken := {}
## Encounters off the road dealt with, by card: the side pieces whose beasts or bandits are dead or gone.
var beaten := {}
## Lost: how many Lost areas in a row the Caravan has wandered through (0: on the road).
var lost := 0
## Where the Caravan wandered off the road, for the chart: [[cards walked by then, Lost areas]].
var strays: Array = []
## Break Rank (see the section): where the Caravan broke and hasn't been back to yet, the wagon's fate
## rolled then and learned on returning, and who is still out in the trees.
var broke_at := ""
var fate := ""
## Where it broke, for the chart: cards walked by then, like strays.
var breaks: Array = []
## Companions scattered: [{who: [party index], since: Lost areas since, home: making their own way}].
var missing: Array = []
## The wagon is gone: overrun and left. Nothing rolls with you until another is found.
var wrecked := false
## Nights at a signal fire by the wreck so far; 0: none lit.
var signal_nights := 0
## The wagon you have now was lent by whoever answered the signal fire: owed for at settling.
var lent := false
## The card the wreck lies on, to show it there ("camp" by a signal fire).
var wreck_card := ""
## Side paths taken: [{cards: [the side card, the face-down one after it], skipped}], for the way home.
var detours: Array = []
var rng := RandomNumberGenerator.new()

## Checks made since the dice tray last showed them, for it to show: [{label, dice: [[sides, value, kept]],
## flat, total, dc}]. Negative sides subtract. dc 0: no pass or fail, just a number.
static var pending: Array = []
var _roll := {}


## Online: everything but the dice, to send to guests, and back.
func to_net() -> Dictionary:
	var out := {}
	for prop in get_property_list():
		if prop.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and prop.name != "rng":
			out[prop.name] = get(prop.name)
	return out


static func from_net(d: Dictionary) -> Journey:
	var j := Journey.new()
	for key: String in d:
		var here: Variant = j.get(key)
		if here is Array:
			(here as Array).assign(d[key])
		else:
			j.set(key, d[key])
	return j


## The way out to a contract's dungeon, as the steward loads it.
static func out_to(p_contract: String, seed_value: int) -> Journey:
	var j := Journey.new()
	j.contract = p_contract
	j.rng.seed = hash([seed_value, "road", Run.watch])
	var cards := int(Run.job_info().get("cards", -1)) if p_contract == Run.contract else -1
	j.deck.assign(JourneyCards.deal(p_contract, j.rng, cards))
	j.time = Run.hour()
	j.now = j.time
	j.now_day = Run.day()
	j.start = str(Run.CONTRACTS[p_contract].get("town", "Town"))
	j.goal = str(Run.job_info().name if p_contract == Run.contract else Run.CONTRACTS[p_contract].name)
	j.supplies = Run.extra_supplies + (SUPPLIES_PER_HERO * Run.party.size() if "supplies" in Run.terms else 0)
	j.crew += Run.extra_crew + Run.crew.people()  # Soldiers and Followers ride with the wagon too
	j.load_wagon()
	j.low = j.caravan_profile()
	j.profile = j.low
	j.add_collectors()
	return j


## A debt unpaid: the Collectors are somewhere on every road you take.
func add_collectors() -> void:
	if Run.debt_total() > 0 and not "collectors" in deck:
		deck.insert(rng.randi_range(0, deck.size() - 1), "collectors")


## The road from one town to another: the party's own supplies, and no job at the end of it.
static func between(from_contract: String, to_contract: String, seed_value: int) -> Journey:
	var j := Journey.new()
	j.contract = "climb" if "workings" in [from_contract, to_contract] else "between"  # up into the Goathorns
	j.to = to_contract
	j.rng.seed = hash([seed_value, "between", Run.watch])
	j.deck.assign(JourneyCards.deal(j.contract, j.rng))
	j.start = str(Run.CONTRACTS[from_contract].get("town", "Town"))
	j.goal = str(Run.CONTRACTS[to_contract].get("town", "Town"))
	j.time = Run.hour()
	j.now = j.time
	j.now_day = Run.day()
	j.supplies = Run.extra_supplies
	j.crew += Run.extra_crew + Run.crew.people()  # Soldiers and Followers ride with the wagon too
	j.load_wagon()
	j.low = j.caravan_profile()
	j.profile = j.low
	j.add_collectors()
	return j


## The same deck backwards. The die starts at the dungeon's Tension as you left it.
func way_home(tension: float) -> void:
	home = true
	time = Run.hour()  # the dungeon took its time
	now = time
	now_day = Run.day()
	deck.assign(behind.duplicate())
	deck.reverse()
	behind.clear()
	known = 0
	legs = 0
	camp_here = false
	var held := start
	start = goal
	goal = held
	low = caravan_profile()
	profile = clampi(maxi(face_for(tension), low), 1, die)
	done.clear()
	helped = false


## The party's own wagon if it can roll (Run.wagon_rolls), or the client's cart: its Armor, Mobility and
## what's fitted. Damage on your own wagon carries from road to road.
func load_wagon() -> void:
	own = Run.wagon_rolls()
	kit = Run.own_wagon.duplicate(true) if own else {}
	max_armor = Caravan.max_armor(kit)
	armor = max_armor - int(kit.get("damage", 0))
	mobility = Caravan.mobility(kit)
	climbing = Run.climbing_gear or "climbing" in Caravan.fitted(kit)


## Is this upgrade on the wagon, and working (its crew station filled)?
func has(id: String) -> bool:
	return id in Caravan.working(kit, crew)


## Off the road: what the wagon came back as. Your own keeps its damage; a lent cart's goes on the bill.
func return_wagon() -> void:
	if own and not Run.own_wagon.is_empty():
		Run.own_wagon.damage = clampi(max_armor - armor, 0, max_armor)
		if not has("flares") and flared:
			Run.own_wagon.upgrades = Caravan.fitted(Run.own_wagon).filter(func(id: String) -> bool: return id != "flares")
	else:
		Run.wagon_damage += maxi(Run.WAGON_ARMOR - armor, 0)  # charged when it goes back


## 1 for the wagon, +1 for every 3 people, +1 for a heavy load, and what the upgrades add or take
## (Caravan). Never below 1 nor above the die.
func caravan_profile() -> int:
	var people := crew + Run.party.filter(func(m: Dictionary) -> bool: return m.alive).size() + (1 if Run.job_progress.get("captive", {}).get("with", false) else 0)
	# The job's own thing rides home first, at the job's pay (Quest Contracts: the job comes first)
	var heavy := 1 if Run.finds_value() + (int(Run.job_info().pay) if Run.job_item() else 0) >= HEAVY_WAGON else 0
	var floor_at := 1 + people / 3 + heavy
	for id: String in Caravan.working(kit, crew):
		floor_at += int(Caravan.PROFILE_ADD.get(id, 0))
	var land: String = JourneyCards.biome_of(current(), contract) if not behind.is_empty() else JourneyCards.BIOME.get(contract, "")
	if has("camouflage") and land in Caravan.CAMO_LANDS:
		floor_at -= Caravan.CAMO
	if has("false_flag") and (behind.size() <= Caravan.FLAG_CARDS or deck.size() < Caravan.FLAG_CARDS):
		floor_at -= Caravan.FALSE_FLAG
	if flared:
		floor_at += Caravan.FLARES_PROFILE
	return clampi(floor_at, 1, die)


## Signal Flares, the first time you'd get Lost: up they go, and nobody gets Lost for three cards. True if they went.
func fire_flares() -> bool:
	if flared or not has("flares"):
		return false
	flared = true
	flares_left = Caravan.FLARES_CARDS
	kit.upgrades = Caravan.fitted(kit).filter(func(id: String) -> bool: return id != "flares")
	low = caravan_profile()
	profile = maxi(profile, low)
	return true


## The dungeon wakes as loud as the road was: Profile 3 is Tension 40, 4 is 50.
static func tension_for(face: int) -> float:
	return 10.0 + 10.0 * face


static func face_for(tension: float) -> int:
	return clampi(roundi((tension - 10.0) / 10.0), 1, 4)


func raise(by: int) -> void:
	profile = clampi(profile + by, 1, die)


## The level a post is held at: the hero's own, and two more for a Ranger as Guide, Quartermaster
## or Warden (Wilderness Explorer). 0 if nobody holds it.
func level_of(post: String) -> int:
	if not posts.has(post) or not Run.party[posts[post]].alive:
		return 0
	var data: Dictionary = Run.party[posts[post]].data
	return int(data.get("level", 1)) + (EXPLORER if data.get("job", "") == "Ranger" and post in EXPLORER_POSTS else 0) \
		+ (EXPLORER if post == "guide" and RoguePaths.scout(data) else 0) \
		+ (Caravan.NEST_LEVELS * (1 + int(kit.get("nest", 0))) if post == "warden" and has("crows_nest") else 0) \
		+ (Estate.ATLAS if post in Estate.ATLAS_ROAD_POSTS and Estate.has(Run.estate, "atlas_guild") else 0)  # Survivalist, a Crow's Nest, the Atlas Guild


const EXPLORER := 2
const EXPLORER_POSTS: Array[String] = ["guide", "quartermaster", "warden"]
## Primeval Awareness on the road: the day it was used, and the card it read.
var land_read_on := -1
var land_read := ""
## Lunar Augury: the card it read, and whether the omens named it.
var augury := ""
## The Outrider's ride ahead: the day they last did it.
var outrider_day := -1
var augury_named := false


## Is this hero a Ranger? They forage and scout ahead with advantage.
static func explorer(i: int) -> bool:
	return Run.party[i].data.get("job", "") == "Ranger"


## Is this hero a Wizard of level 2 or more? Scholar: they use magic devices with advantage.
static func scholar(i: int) -> bool:
	return Run.party[i].data.get("job", "") == "Wizard" and int(Run.party[i].data.get("level", 1)) >= 2


## Does this hero carry a Snare Kit? Their foraging finds more.
static func has_snares(i: int) -> bool:
	return (Run.party[i].case as Backpack).items().any(func(item: Dictionary) -> bool: return item.name == "Snare Kit")


## Camp Supplies each person eats at a camp.
const WELCOME_EATS := 5


func eats() -> int:
	return QUARTERMASTER_EATS if level_of("quartermaster") > 0 else SUPPLIES_EACH


## What everyone eats tonight at `each` a head: the crew's, and each hero's own (Heritage.eats).
func needed(each: int) -> int:
	var total := crew * (maxi(each - Caravan.STEW, 0) if has("stew_pot") else each)  # the Stew Pot feeds the crew on less
	var heroes := Run.party.filter(func(m: Dictionary) -> bool: return m.alive)
	for member: Dictionary in heroes:
		total += Heritage.eats(member.data, each, sunlit)
	if heroes.size() > 1 and heroes.any(func(m: Dictionary) -> bool: return Heritage.trait_in(m.data, "Harvest Hands")):
		total -= 1  # one ally eats one less
	total += Mounts.eats(JourneyCards.biome_of(current(), contract))  # the heroes' horses, where they can't graze
	return maxi(total, 0)


func mouths() -> int:
	return crew + Run.party.filter(func(m: Dictionary) -> bool: return m.alive).size()


## How many wolves a Wolf Pack is at this hour.
func wolves() -> int:
	return WOLVES[now]


## Whether a card is passed with no test: a Hazard crossed on the way out, or a Threat settled.
## The cards whose event you've met or learned of: until then a card goes by its land's plain name
## (JourneyCards.cover), and its suit, rank and trouble stay hidden.
var uncovered: Array[String] = []


func uncover(id: String) -> bool:
	if not JourneyCards.DATA.has(id) or id in uncovered:
		return false
	uncovered.append(id)
	return true


func is_uncovered(id: String) -> bool:
	return not JourneyCards.DATA.has(id) or id in uncovered or passed_free(id) or (augury_named and augury == id) \
		or deck.slice(0, mini(known, deck.size())).has(id)


## The card's name as you know it now.
func shown_name(id: String) -> String:
	if id == "camp":
		return JourneyCards.CAMP.name
	if not JourneyCards.DATA.has(id):
		return id.capitalize()
	return String(JourneyCards.DATA[id].name) if is_uncovered(id) else JourneyCards.cover(id)


func passed_free(id: String) -> bool:
	return (home and cleared.has(id)) or settled.has(id)


# --- Side paths ---

## The side cards: the biome's cards that aren't in the deck (not Road Cards: you've left the road).
func side_paths() -> Array[String]:
	var out: Array[String] = []
	for id in JourneyCards.biome(String(JourneyCards.BIOME.get(contract, ""))):
		if not id in deck:
			out.append(id)
	return out


func can_take_side_path() -> bool:
	return not side_paths().is_empty() and not deck.is_empty()


## Set the next card aside, and offer two of the side paths. Returns them.
func offer_side_path() -> Array[String]:
	var pool := side_paths()
	side_offer.clear()
	while side_offer.size() < 2 and not pool.is_empty():
		side_offer.append(pool.pop_at(rng.randi_range(0, pool.size() - 1)))
	return side_offer.duplicate()


## The chosen side card goes on top, and a third card face down under it: two legs where there was one.
## The skipped card is gone for good. Returns the face-down card.
func take_side_path(chosen: String) -> String:
	var skipped: String = deck.pop_front()
	var biome := side_paths()
	biome.erase(chosen)
	biome.erase(skipped)
	if biome.is_empty():
		biome = JourneyCards.biome(JourneyCards.biome_of(chosen, contract))
		biome.erase(chosen)
	var hidden: String = biome[rng.randi_range(0, biome.size() - 1)]
	deck.push_front(hidden)
	deck.push_front(chosen)
	known = 1
	side_offer.clear()
	detours.append({"cards": [chosen, hidden], "skipped": skipped})
	return hidden


## Whether this card has a side road: any card of a road with side paths. The same both ways.
func forks() -> bool:
	return JourneyCards.BIOME.has(contract) and JourneyCards.biome(String(JourneyCards.BIOME[contract])).size() > JourneyCards.LENGTH.get(contract, 0)


## On the way home, the detour whose two cards are next (in the order you meet them now), or -1.
func old_road() -> int:
	if not home or deck.size() < 2:
		return -1
	for k in detours.size():
		var cards: Array = detours[k].cards
		if deck[0] == cards[1] and deck[1] == cards[0]:
			return k
	return -1


## Home by the road you left: the side path's two cards are passed, and the card it skipped is next.
func take_old_road(k: int) -> String:
	var skipped: String = detours[k].skipped
	deck.pop_front()
	deck.pop_front()
	deck.push_front(skipped)
	detours.remove_at(k)
	known = 1
	side_offer.clear()
	return skipped


## The side road can be taken now: a side path to take, or the old road home.
func side_road_open() -> bool:
	return can_take_side_path() or old_road() >= 0


## Lost: the leg is spent, and the card goes back into the deck somewhere. Nobody knows what's next now.
func lose_way() -> void:
	var id: String = behind.pop_back()
	deck.insert(rng.randi_range(0, deck.size()), id)
	known = 0


# --- Lost ---

const LOST_DC: Array[int] = [0, 10, 15]   ## finding the way to the next card, by hour: by day there's no getting lost
const LOST_HOME := 5             ## the way home is a road you've walked: the DC is this much lower
const LOST_ODDS := Vector2(0.10, 0.80)  ## a Lost area's way out: its true chance of reaching the road
const LOST_STREAK := 0.15        ## added to every way out for each Lost area in a row after the first
const LOST_CAP := 0.95
## A reading's window by the roll's total: [total, width]. In between, it's in between.
const WINDOWS := [[5, 1.0], [10, 0.8], [15, 0.6], [20, 0.3], [25, 0.0]]


## The DC to find the way to the next card, or 0 when there's no getting lost: by day, with a Guide, or
## knowing north. A Star Navigator makes a clear night no worse than twilight.
func lost_dc() -> int:
	if level_of("guide") > 0 or knows_north() or flares_left > 0:
		return 0
	var hour := time
	if hour == Hour.NIGHT and Heritage.party_has("Star Navigator"):
		hour = Hour.TWILIGHT
	var dc: int = LOST_DC[hour]
	return maxi(dc - LOST_HOME, 1) if dc > 0 and home else dc


## Off the road into a Lost area: a leg spent, like a card's, and nobody knows what's ahead now.
func wander() -> void:
	if lost == 0:
		strays.append([behind.size(), 0])
	lost += 1
	strays[-1][1] = lost
	known = 0
	now = time
	now_day = Run.day()
	done.clear()
	camp_here = false
	hurried = false
	var cost := maxf(_leg() - Talents.road_spared(Run.party), 0.0)
	for member in Run.party:
		if member.alive:
			member.exhaustion = minf(float(member.exhaustion) + cost, Fighter.MAX_STRAIN)


## Back on the road.
func found_way() -> void:
	lost = 0


## A way out's true chance, this many Lost areas in.
func way_odds(base: float) -> float:
	return minf(base + LOST_STREAK * maxi(lost - 1, 0), LOST_CAP)


## A reading of a way out: [low, high], holding the truth but not centred on it, in steps of 5%.
static func window(total: int, truth: float, roll_rng: RandomNumberGenerator) -> Vector2:
	var width := 1.0
	for k in WINDOWS.size():
		if total >= int(WINDOWS[k][0]):
			width = float(WINDOWS[k][1])
			if k + 1 < WINDOWS.size() and total < int(WINDOWS[k + 1][0]):
				var t := float(total - int(WINDOWS[k][0])) / float(int(WINDOWS[k + 1][0]) - int(WINDOWS[k][0]))
				width = lerpf(float(WINDOWS[k][1]), float(WINDOWS[k + 1][1]), t)
	if width <= 0.0:
		return Vector2(truth, truth)
	width = snappedf(width, 0.05)
	var low := clampf(truth - roll_rng.randf() * width, 0.0, 1.0 - width)
	low = floorf(low * 20.0) / 20.0
	var high := minf(low + width, 1.0)
	if high < truth:  # rounding never leaves the truth outside
		high = ceilf(truth * 20.0) / 20.0
	return Vector2(low, high)


# --- Break Rank ---
## The Caravan scatters from a fight it can't win. Each hero runs (DEX (Agility) against the card's DC),
## the wagon is left to its fate, companions end up Lost in ones and twos, and the players' heroes stay together.

const BREAK_SKILL := "DEX (Agility)"
const BREAK_STRAIN := 1.0          ## Exhaustion each, for the running
const FOUND_ODDS := 0.40           ## a missing group found in a Lost area...
const FOUND_MORE := 0.20           ## ...and this much likelier for each Lost area since they scattered
const SALVAGE_LOSS := 0.5         ## each piece of Treasure on a salvageable wagon is gone this often
const CARRY_EACH := 10             ## Camp Supplies each of you can gather from an overrun wagon's scattered cargo
const HIRE_WAGON := 30             ## another wagon, in town...
const HIRE_EACH := 10              ## ...and this a hero
const RESCUE_ODDS: Array[float] = [1.0 / 3.0, 2.0 / 3.0, 1.0]  ## a signal fire answered, by the morning
const RESCUE_SUPPLIES := 20        ## Camp Supplies a head the rescuers bring
const RESCUE_FEE := 40             ## what the lent wagon costs, taken at settling


## The wagon, left behind: d20 + Armor + a quarter of its Hold left, against the card's DC. Rolled where nobody
## sees it: you learn which when you get back. "salvage" or "overrun".
func roll_fate(dc: int) -> String:
	var total := rng.randi_range(1, 20) + armor + wagon_hold() / 4
	fate = "salvage" if total >= dc else "overrun"
	return fate


## How many Lost areas count for the odds: breaking rank starts the streak one in.
func streak() -> int:
	return lost + int(broke_at != "")


## Companions in ones and twos, in no order.
func scatter(companions: Array) -> void:
	var left := companions.duplicate()
	for k in range(left.size() - 1, 0, -1):
		var swap := rng.randi_range(0, k)
		var held: Variant = left[k]
		left[k] = left[swap]
		left[swap] = held
	while not left.is_empty():
		var size := mini(rng.randi_range(1, 2), left.size())
		missing.append({"who": left.slice(0, size), "since": 0, "home": false})
		left = left.slice(size)


func is_missing(i: int) -> bool:
	return missing.any(func(g: Dictionary) -> bool: return i in g.who)


## A Lost area's search: which missing groups (by index) are here. The rest are a little likelier next time.
func search() -> Array[int]:
	var found: Array[int] = []
	for k in missing.size():
		var group: Dictionary = missing[k]
		if group.home:
			continue
		if rng.randf() < FOUND_ODDS + FOUND_MORE * int(group.since):
			found.append(k)
		else:
			group.since = int(group.since) + 1
	return found


## These heroes are back with you.
func rejoin(who: Array) -> void:
	missing = missing.filter(func(g: Dictionary) -> bool: return not (g.who as Array).any(func(i: int) -> bool: return i in who))


## Back on the road: anyone still out there makes their own way to the road's end.
func send_home() -> Array[int]:
	var out: Array[int] = []
	for group: Dictionary in missing:
		if not group.home:
			group.home = true
			out.append_array(group.who)
	return out


## A town hires you another wagon for this much.
func hire_cost() -> int:
	return HIRE_WAGON + HIRE_EACH * Run.party.filter(func(m: Dictionary) -> bool: return m.alive).size()


## A signal fire's morning: is anyone coming? The chance climbs each night, and the third is certain.
func answered() -> bool:
	return rng.randf() < RESCUE_ODDS[clampi(signal_nights - 1, 0, RESCUE_ODDS.size() - 1)]


## Someone answered: a lent wagon, sound, and something in its sacks.
func rescued() -> void:
	signal_nights = 0
	wrecked = false
	lent = true
	armor = Run.WAGON_ARMOR
	hold = -1
	limping = false
	mobility += 1  # fresh horses in the traces
	supplies += RESCUE_SUPPLIES * Run.party.filter(func(m: Dictionary) -> bool: return m.alive).size()
	Run.rescue_owed += RESCUE_FEE


# --- Legs ---

## The seed of a card's ground: made the first time you walk it, kept after.
func ground(id: String) -> int:
	if not grounds.has(id):
		grounds[id] = rng.randi()
	return int(grounds[id])


const HOLD_EACH := 4             ## the wagon's Hold for each point of Armor


## Blows the wagon can still take.
func wagon_hold() -> int:
	return armor * HOLD_EACH if hold < 0 else hold


func current() -> String:
	return behind[-1] if not behind.is_empty() else ""


## Draw the top card and set off. Costs Exhaustion past the first leg since camp.
func draw() -> String:
	var id: String = deck.pop_front()
	wreck_card = ""
	now = time
	now_day = Run.day()
	behind.append(id)
	done.clear()
	camp_here = false
	hurried = false
	known = maxi(known - 1, 0)
	helped = share_road
	share_road = false
	var cost := maxf(_leg() - Talents.road_spared(Run.party), 0.0)  # Horizon Walker
	var forest := JourneyCards.biome_of(id, contract) == "Forest"
	if now == Hour.DAY:
		sunlit = true  # Photosynthesis
	for member in Run.party:
		if member.alive and not (forest and Heritage.trait_in(member.data, "Forest Walker")):
			member.exhaustion = minf(float(member.exhaustion) + cost, Fighter.MAX_STRAIN)
	in_camp = false
	flares_left = maxi(flares_left - 1, 0)
	if now == Hour.NIGHT and has("ornate_torch"):
		now = Hour.TWILIGHT  # the Ornate Torch: night met as twilight
	low = caravan_profile()
	profile = maxi(profile, low)
	if Heritage.party_has("Stone Speaker") and stone_day != Run.day() and not deck.is_empty():
		stone_day = Run.day()  # once a day, a stone remembers what lies ahead
		known = mini(known + 1, deck.size())
		Events.say("A stone by the road remembers what's ahead.", Color("c8c0a8"))
	return id


## Eight hours without moving: still a leg for Exhaustion and the clock. Returns the Exhaustion
## each hero takes: the level puts it on them.
func stuck() -> float:
	return _leg()


func _leg() -> float:
	legs += 1
	Run.pass_watch()
	time = Run.hour()
	return maxf(legs - 1, 0)


func arrived() -> bool:
	return deck.is_empty()


## What a leg will cost before it's drawn, for the card screen.
func next_cost() -> int:
	return legs


# --- Camp ---

## Eat, lower the die, and see if the camp is found. {found, hungry, roll}
## grove: a rest in the Grove: the Profile drops by 3 whatever the Caravan's, and nothing finds you.
## keeper: a Hearth Cleric's camp, the Profile 1 lower again, past the Caravan's floor.
## welcome: Hearth's Welcome, 5 Camp Supplies each, nothing gets in, and the Profile 1 lower again.
## warded: Moonlit Vigil or Grove Sanctuary, so nothing finds the camp.
func camp(grove := false, keeper := false, welcome := false, warded := false) -> Dictionary:
	var each := mini(eats(), WELCOME_EATS) if welcome else eats()
	var need := needed(each)
	var hungry := supplies < need
	supplies = maxi(supplies - need, 0)
	profile = maxi(profile - 3, 1) if grove else maxi(profile - 1, low)
	profile = maxi(profile - int(keeper) - int(welcome), 1)
	now = time
	now_day = Run.day()
	var roll := rng.randi_range(1, die)
	var found := not grove and not welcome and not warded and roll < profile - level_of("warden") - (Caravan.TARPS if has("tarps") else 0)
	in_camp = true
	Run.pass_watch()
	time = Run.hour()
	return {"found": found, "hungry": hungry, "roll": roll, "hour": rng.randi_range(1, 8), "need": need, "each": each}


## A broken night's supplies: all back if it broke in the first half, half of each share if later.
## Nothing back on a hungry night: there was nothing to save. Returns what came back.
func refund(night: Dictionary) -> int:
	if night.get("hungry", false):
		return 0
	var back := int(night.need) if int(night.hour) <= BROKEN_EARLY else int(night.need) - needed(int(night.each) / 2)
	supplies += back
	return back


## Lingering in camp: another 8 hours, the night's supplies again and the Profile 1 lower. Returns whether
## everyone ate.
func linger() -> bool:
	var need := needed(eats())
	var fed := supplies >= need
	supplies = maxi(supplies - need, 0)
	profile = maxi(profile - 1, 1)
	Run.pass_watch()
	time = Run.hour()
	return fed


const BROKEN_EARLY := 4            ## a night broken in this hour or before: supplies back, a short rest


## After the night the legs start counting again, and the Wainwright mends the wagon.
## The heroes' own rest is the level's (JourneyLevel.rest_party).
## Skyreading's north: no getting Lost until the next proper rest.
func knows_north() -> bool:
	return Run.rests <= north_rests


func rest() -> void:
	legs = 0
	sunlit = false
	hold = -1  # a night's work mends the wagon
	limping = false
	if level_of("wainwright") > 0 and armor < max_armor:
		armor = mini(armor + level_of("wainwright"), max_armor)


# --- Tests ---

## The wagon: d20 + Mobility (+ the Guide's level). [passed, total]
func mobility_test(dc: int, adv := false) -> Array:
	_open("The wagon: Mobility")
	var sail := Caravan.SAIL if has("sail") and JourneyCards.biome_of(current(), contract) in Caravan.SAIL_LANDS else 0  # the Enchanted Sail
	var total := _d20(adv or helped) + _flat(mobility + level_of("guide") + sail)
	return _shut(total, dc)


## The wagon holding out against an attack: d20 + Armor. [passed, total]
func defend_test(dc: int) -> Array:
	_open("The wagon: Armor")
	var total := _d20(helped) + _flat(defence())
	return _shut(total, dc)


## The wagon's Armor against an attack: a Spiked Ram adds to it.
func defence() -> int:
	return armor + (Caravan.RAM if has("ram") else 0)


## One hero's test: d20, the attribute's modifier die and the skill's proficiency die.
## skill is a wiki skill such as "INT (Knowledge)". dis: disadvantage, which advantage cancels. bonus: added to the
## total, as from work done by hand at a bench (CraftStation). [passed, total]
func hero_test(who: int, skill: String, dc: int, adv := false, dis := false, bonus := 0) -> Array:
	var with_adv := _with_adv(who, skill, adv, dis)
	_open("%s: %s" % [Run.party[who].data.name, skill])
	var nat := _d20_low() if dis and not with_adv else _d20(with_adv and not dis)
	var result := _shut(await _lucky(who, skill, nat, nat + roll_bonus(Run.party[who].data, skill) + _flat(bonus), dc), dc)
	if not result[0] and dc > 0 and Heritage.seize_the_day(who):
		_open("%s: %s, Seize the Day" % [Run.party[who].data.name, skill])
		nat = _d20(false)
		result = _shut(await _lucky(who, skill, nat, nat + roll_bonus(Run.party[who].data, skill) + _flat(bonus), dc), dc)
		if not result[0]:
			Luck.gain(Run.party[who], Run.party[who].data, 1, rng, "Seize the Day")
	if not result[0] and dc > 0 and String(Run.party[who].get("favour_live", "")) != "":
		var god := String(Run.party[who].favour_live)
		Run.party[who].erase("favour_live")
		_open("%s: %s, by the favour of %s" % [Run.party[who].data.name, skill, god])
		nat = _d20(false)
		result = _shut(await _lucky(who, skill, nat, nat + roll_bonus(Run.party[who].data, skill) + _flat(bonus), dc), dc)
	if not result[0] and dc > 0 and nat != 1:
		result = await _omen(who, skill, int(result[1]), dc)
	if not result[0] and dc > 0 and Heritage.trait_in(Run.party[who].data, "Lucky Break") and not Run.party[who].has("lucky_break"):
		Run.party[who]["lucky_break"] = true
		Luck.gain(Run.party[who], Run.party[who].data, 1, rng, "Lucky Break")
	last_test = result
	return result


## Whether a check has advantage: asked for, or from the tinkers, the lamps, a Scholar, an Oath, a Sagax's Counsel.
## peek: for the odds shown before it, so a Sagax's Counsel isn't spent by looking.
func _with_adv(who: int, skill: String, adv: bool, dis: bool, peek := false) -> bool:
	return adv or not _adv_reasons(who, skill).is_empty() \
		or not dis and (Heritage.counsellor(who, skill) >= 0 if peek else Heritage.counsel(who, skill))


## What gives this hero's check advantage from the journey and their gifts (not the choice itself).
func _adv_reasons(who: int, skill: String) -> Array[String]:
	var out: Array[String] = []
	if helped:
		out.append("the tinkers share the road")
	if in_camp and skill.begins_with("PER") and has("lamps"):
		out.append("the wagon's lamps")
	if skill == "INT (Use Magic Device)" and scholar(who):
		out.append("a Scholar's learning")
	if Oaths.advantage(Run.party[who].data, skill):
		out.append("their Oath")
	return out


# --- Odds before a check ---

## Every total a hero's check can come to, and its chance: d20 (kept high with advantage, low with
## disadvantage, both cancel) plus their bonus dice and a flat bonus. Before Luck, Omen and second chances.
static func spread(data: Dictionary, skill: String, adv := false, dis := false, flat := 0) -> Dictionary:
	var out := {}
	for k in range(1, 21):
		var p := 1.0 / 20.0
		if adv and not dis:
			p = float(k * k - (k - 1) * (k - 1)) / 400.0
		elif dis and not adv:
			p = float((21 - k) * (21 - k) - (20 - k) * (20 - k)) / 400.0
		out[k + flat] = p
	for sides: int in bonus_dice(data, skill):
		var next := {}
		for total: int in out:
			for face in range(1, absi(sides) + 1):
				var at: int = total + signi(sides) * face
				next[at] = float(next.get(at, 0.0)) + float(out[total]) / absi(sides)
		out = next
	return out


## The chance a hero's check meets dc, 0 to 1.
static func chance(data: Dictionary, skill: String, dc: int, adv := false, dis := false, flat := 0) -> float:
	var p := 0.0
	var all := spread(data, skill, adv, dis, flat)
	for total: int in all:
		if total >= dc:
			p += float(all[total])
	return p


## A chance as players read it: whole percents, never 0 or 100 unless it truly is.
static func percent(p: float) -> String:
	if p <= 0.0:
		return "no chance"
	if p >= 0.9999:
		return "certain"
	return "%d%%" % clampi(roundi(p * 100.0), 1, 99)


## For a choice with one DC: the hero's dice, the DC and their chance, with any advantage this journey gives.
## "+d8 +d4, 65% against DC 13" (no ": ", which a long menu label splits at)
func odds(who: int, skill: String, dc: int, adv := false, dis := false, flat := 0) -> String:
	if who < 0 or who >= Run.party.size():
		return ""
	var data: Dictionary = Run.party[who].data
	var up := _with_adv(who, skill, adv, dis, true)
	var dice := bonus_text(data, skill) + (" %+d" % flat if flat != 0 else "")
	return "%s%s, %s against DC %d" % [dice, " with advantage" if up and not dis else " at disadvantage" if dis and not up else "",
		percent(chance(data, skill, dc, up, dis, flat)), dc]


const TIER_WORD: Array[String] = ["", "Trained", "Adept", "Expert", "Master"]


## Where a hero's dice on a skill come from, a line each, as bonus_dice finds them: their attribute's
## modifier die, their training, and any gift that adds one.
static func dice_sources(data: Dictionary, skill: String) -> Array[String]:
	var out: Array[String] = ["d20"]
	if not data.has("sheet"):
		out.append("nothing more: a ready-made hero has no sheet")
		return out
	var sheet := CharacterSheet.from_dict(data.sheet)
	var attr := skill.get_slice(" ", 0)
	var score := sheet.score(attr)
	var value := Rulebook.mod_value(score)
	var attr_name := String(SheetText.ATTRIBUTE.get(attr, attr)).get_slice(".", 0)
	if value != 0:
		out.append("%sd%d  %s %d" % ["+" if value > 0 else "-", absi(value) * 2, attr_name, score])
	else:
		out.append("no die from %s %d: it's middling" % [attr_name, score])
	var tier := sheet.skill_tier(skill)
	var skill_name := skill.get_slice("(", 1).trim_suffix(")") if skill.contains("(") else skill
	if tier > 0:
		out.append("+d%d  %s, %s" % [[4, 6, 8, 10][mini(tier, 4) - 1], skill_name, TIER_WORD[mini(tier, 4)]])
	else:
		out.append("no die from %s: untrained" % skill_name)
	if skill in sheet.all_specialties():
		out.append("+d4  %s" % ("Specialist" if skill in sheet.specialties else "Survivalist (Scout)"))
	if sheet.subclass == "Champion" and tier == 0 and attr in ["STR", "DEX", "CON"]:
		out.append("+d4  Remarkable Athlete (Champion)")
	var exploit := Exploits.town_die(data, skill)
	if exploit > 0:
		var names: Array[String] = []
		for id: String in data.sheet.get("exploits", []):
			if skill in Exploits.TOWN_SKILLS.get(id, []):
				names.append(String(Exploits.ROGUE.get(id, {}).get("name", id)))
		out.append("+d%d  %s, while its uses last today" % [exploit, ", ".join(names)])
	return out


## The panel beside a check with one DC: where the dice come from, advantage and why, and the chance.
## why_adv / why_dis: what the choice itself brings (a negotiator, the dark).
func odds_detail(who: int, skill: String, dc: int, adv := false, dis := false, flat := 0, why_adv := "", why_dis := "") -> String:
	if who < 0 or who >= Run.party.size():
		return ""
	var data: Dictionary = Run.party[who].data
	var lines: Array[String] = ["[color=#d8b65a]%s: %s[/color]" % [data.name, skill]]
	lines.append_array(dice_sources(data, skill))
	if flat != 0:
		lines.append("%+d  flat" % flat)
	var ups := _adv_reasons(who, skill)
	if adv:
		ups.push_front(why_adv if why_adv else "the way it's done")
	var giver := Heritage.counsellor(who, skill)
	if giver >= 0 and not dis:
		ups.append("%s's Counsel (spent on the roll)" % Run.party[giver].data.name)
	var up := not ups.is_empty()
	if up and dis:
		lines.append("Advantage (%s) and disadvantage (%s) cancel out." % [", ".join(ups), why_dis if why_dis else "this check"])
	elif up:
		lines.append("Advantage: roll two d20 and keep the higher (%s)." % ", ".join(ups))
	elif dis:
		lines.append("Disadvantage: roll two d20 and keep the lower (%s)." % (why_dis if why_dis else "this check"))
	var p := chance(data, skill, dc, up, dis, flat)
	if p >= 0.9999:
		lines.append("Certain to meet DC %d." % dc)
	elif p <= 0.0:
		lines.append("No chance against DC %d, whatever the dice do." % dc)
	else:
		lines.append("%s against DC %d. Luck and Omen can still save a miss." % [percent(p), dc])
	return "\n".join(lines)


## The panel beside a graded check: where the dice come from, and where rolls land.
static func range_detail(data: Dictionary, skill: String) -> String:
	var lines: Array[String] = ["[color=#d8b65a]%s: %s[/color]" % [data.get("name", ""), skill]]
	lines.append_array(dice_sources(data, skill))
	var all := spread(data, skill)
	var mean := 0.0
	for total: int in all:
		mean += total * float(all[total])
	var middle := _middle(all)
	lines.append("Most rolls land from %d to %d; on average %d." % [middle.x, middle.y, roundi(mean)])
	return "\n".join(lines)


## For a check with graded results (a Term's work, a trade): the hero's dice and where most rolls land.
## "+d6 +d4, most rolls 9 to 20"
static func range_text(data: Dictionary, skill: String, flat := 0) -> String:
	var middle := _middle(spread(data, skill, false, false, flat))
	return "%s, most rolls %d to %d" % [bonus_text(data, skill), middle.x, middle.y]


## The middle 80% of a spread: from the 10th to the 90th percentile.
static func _middle(all: Dictionary) -> Vector2i:
	var totals: Array = all.keys()
	totals.sort()
	var out := Vector2i(totals[0], totals[-1])
	var run := 0.0
	var low_found := false
	for total: int in totals:
		run += float(all[total])
		if not low_found and run >= 0.1 - 0.0001:
			out.x = total
			low_found = true
		if run >= 0.9 - 0.0001:
			out.y = total
			break
	return out


## The last hero_test's [passed, total].
var last_test: Array = [false, 0]


## hero_test where nothing can stop for a question (a rest, deep in a level): Luck and Omen are
## decided as with nobody to ask.
func hero_test_now(who: int, skill: String, dc: int, adv := false, dis := false) -> Array:
	var was := chooser
	chooser = Callable()
	hero_test(who, skill, dc, adv, dis)  # with nobody to ask it never waits
	chooser = was
	return last_test


## Omen dice on a failed check, after Luck and Seize the Day: a d6 each, rolled only while the dice
## left could still save it. The player chooses how many (up to Run.OMEN_MOST), or none; unasked
## (tests, or nobody to ask), Run.omen_call decides. Each die rolled goes to the dungeon (Run.omen). A 1 is a
## Reckoning: the check fails whatever the total, the dungeon gains 3 more, and its next spend isn't capped.
func _omen(who: int, skill: String, total: int, dc: int) -> Array:
	var name: String = Run.party[who].data.name
	if total + Run.OMEN_MOST * Run.OMEN_DIE < dc:
		return [false, total]
	var call := Run.omen_call
	if asking():
		call = 0
		if Run.ask_omen:
			var need := ceili(float(dc - total) / Run.OMEN_DIE)
			var choices: Array = []
			for n in range(need, Run.OMEN_MOST + 1):
				choices.append(["Call on Omen: up to %d di%s" % [n, "e" if n == 1 else "ce"],
					"Roll up to %d d6, stopping once it's enough. Short by %d: %s." % [n, dc - total,
						"one die could do it" if need == 1 else "it needs at least %d" % need]])
			choices.append(["Take the failure", "The dungeon gets nothing."])
			var picked: int = await choose(who, "%s's %s failed" % [name, skill], [
				"%d against %d: short by %d." % [total, dc, dc - total], OMEN_ASK] as Array[String], choices)
			if picked >= 0 and picked < choices.size() - 1:
				call = need + picked
	if call <= 0 or total + call * Run.OMEN_DIE < dc:
		return [false, total]
	_open("%s: %s, Omen" % [name, skill])
	_flat(total)
	var rolled := 0
	var reckoned := false
	while total < dc and rolled < call and total + (call - rolled) * Run.OMEN_DIE >= dc:
		var die := _die(Run.OMEN_DIE)
		rolled += 1
		Run.omen += 1
		if die == 1:
			reckoned = true
			break
		total += die
	var result := _shut(total, dc)
	if reckoned:
		Run.omen += Run.RECKONING_OMEN
		Run.reckoning = true
		Events.say("%s calls on Omen, and the die shows a 1: a Reckoning. It fails, and the dark takes note." % name, RECKONING)
		return [false, total]
	Events.say("%s calls on %d Omen di%s%s." % [name, rolled, "e" if rolled == 1 else "ce", ", and it's enough" if result[0] else ", and it isn't enough"], OMEN)
	return result


const OMEN_ASK := "Each Omen die you roll goes to the dungeon, to spend against you. A 1 on any of them is a Reckoning: the check fails anyway, the dungeon takes 3 more, and its next spend isn't held back."


# --- Asking the player ---

## Who answers a failed check's question: main sets it for a real game. (who, heading, lines, choices)
## -> the index picked, or -1. choices: [label, detail]. Unset (tests, screenshots, playthroughs), the
## dice decide as they always did.
static var chooser := Callable()


func asking() -> bool:
	return chooser.is_valid()


## Shows the roll so far in the tray (it rolls out under the question), and carries its total on.
func _show_so_far(total: int, dc: int, more: String) -> void:
	if _roll.is_empty():
		return
	var label: String = _roll.label
	_shut(total, dc)
	_open("%s, %s" % [label, more])
	_flat(total)
	_roll["carried"] = total  # shown only if something was added to it


func choose(who: int, heading: String, lines: Array[String], choices: Array) -> int:
	if not asking():
		return -1
	return await chooser.call(who, heading, lines, choices)


const OMEN := Color("d8b65a")
const RECKONING := Color("c2452d")


## Luck on a check, spent only when it could save it: each point adds the WIS modifier die (a flat 1
## without one); 3 buy a reroll of the d20. Not on a natural 1. The player chooses whether to spend it,
## and a friend with Bountiful Luck chooses whether to spend theirs; unasked, or with Run.ask_luck off, it's
## spent as soon as it could save the check, and the reroll only when the dice can't close the gap.
## A natural 20 of a Bountiful Luck hero's gives the friend with least Luck a point. Returns the new
## total, with the dice in the tray.
func _lucky(who: int, skill: String, nat: int, total: int, dc: int) -> int:
	if nat == 20 and Luck.talent(Run.party[who].data, "bountiful_luck"):
		var poorest := -1
		for i in Run.party.size():
			if i != who and Run.party[i].get("alive", true) and (poorest < 0 or int(Run.party[i].get("luck", 0)) < int(Run.party[poorest].get("luck", 0))):
				poorest = i
		if poorest >= 0:
			Luck.gain(Run.party[poorest], Run.party[poorest].data, 1, rng, "Bountiful Luck")
	if dc <= 0 or total >= dc or nat == 1:
		return total
	var spenders: Array[int] = [who]
	for i in Run.party.size():
		if i != who and Run.party[i].get("alive", true) and Luck.talent(Run.party[i].data, "bountiful_luck"):
			spenders.append(i)
	var ask := asking() and Run.ask_luck
	var name: String = Run.party[who].data.name
	for i in spenders:
		var box: Dictionary = Run.party[i]
		var per := Luck.most_per(box.data)
		var rerolled := false
		while total < dc and nat != 1:
			var luck := int(box.get("luck", 0))
			var can_spend := luck > 0 and luck * per >= dc - total
			var can_reroll := i == who and not rerolled and luck >= Luck.REROLL and 20 + total - nat + (luck - Luck.REROLL) * per >= dc
			if not can_spend and not can_reroll:
				break
			var pick := "spend" if can_spend else "reroll"
			if ask:
				var die := int(box.data.get("luck_die", 0))
				var each := ("a d%d" % die) if die > 0 else "1"
				var choices: Array = []
				var picks: Array[String] = []
				if can_spend:
					choices.append(["Spend Luck%s" % ("" if i == who else ": %s's, on %s's roll" % [box.data.name, name]),
						"%s has %d Luck. Each point adds %s, spent only until it's enough." % [box.data.name, luck, each]])
					picks.append("spend")
				if can_reroll:
					choices.append(["Roll the d20 again for %d Luck" % Luck.REROLL, "%s has %d Luck. The %d is thrown out and a new d20 rolled%s." % [
						box.data.name, luck, nat, ", twice, keeping the better" if Luck.talent(box.data, "bountiful_luck") else ""]])
					picks.append("reroll")
				choices.append(["Keep the roll", "Luck stays for another day."])
				picks.append("keep")
				_show_so_far(total, dc, "with Luck")
				var picked: int = await choose(who, "%s's %s failed" % [name, skill], [
					"%d against %d: short by %d." % [total, dc, dc - total], LUCK_ASK] as Array[String], choices)
				pick = picks[picked] if picked >= 0 and picked < picks.size() else "keep"
			if pick == "keep":
				break
			if pick == "reroll":
				luck -= Luck.REROLL
				box["luck"] = luck
				rerolled = true
				if not _drop_last_d20():
					_flat(-nat)  # the d20 is in the roll already shown: take it back out of the total
				var again := _d20(Luck.talent(box.data, "bountiful_luck"))
				total += again - nat
				nat = again
				Events.say("%s spends %d Luck on a reroll." % [box.data.name, Luck.REROLL], Luck.COLOR)
				continue
			var spent := 0
			while total < dc and luck > 0:
				var die := int(box.data.get("luck_die", 0))
				total += _die(die) if die > 0 else _flat(1)
				luck -= 1
				spent += 1
			box["luck"] = luck
			Events.say("%s spends %d Luck%s." % [box.data.name, spent, "" if i == who else " on %s's roll" % name], Luck.COLOR)
		if total >= dc or nat == 1:
			break
	return total


const LUCK_ASK := "Spend Luck now and it isn't there for the next one. Or let it fail: Omen dice may still save it."


## A reroll: the d20 just rolled isn't kept. False if it isn't in the open roll.
func _drop_last_d20() -> bool:
	if _roll.is_empty():
		return false
	for k in range(_roll.dice.size() - 1, -1, -1):
		if int(_roll.dice[k][0]) == 20 and _roll.dice[k][2]:
			_roll.dice[k][2] = false
			return true
	return false


## A plain roll for the tray: count dice of `sides`, and `flat` on top.
func roll_dice(label: String, sides: int, count := 1, flat := 0) -> int:
	_open(label)
	var total := _flat(flat)
	for i in count:
		total += _die(sides)
	_shut(total, 0)
	return total


## Fame from a job: its Limelight, and the hero's CHA modifier die on top (or off it, for a penalty).
func limelight_roll(who: int, base: int) -> int:
	var data: Dictionary = Run.party[who].data
	_open("%s: Limelight" % data.name)
	var total := _flat(base)
	if data.has("sheet"):
		var value := Rulebook.mod_value(CharacterSheet.from_dict(data.sheet).score("CHA"))
		if value != 0:
			total += signi(value) * _keep(signi(value) * absi(value) * 2, rng.randi_range(1, absi(value) * 2))
	total = maxi(total, 0)
	_shut(total, 0)
	return total


## Bones: the house's 2d6, then yours against it (the house takes ties). loaded: a cheat set your
## lower die to a six. {house, you, won}
func bones(loaded: bool) -> Dictionary:
	_open("The house")
	var house := _die(6) + _die(6)
	_shut(house, 0)
	_open("Your bones" + (", one of them helped" if loaded else ""))
	var a := rng.randi_range(1, 6)
	var b := rng.randi_range(1, 6)
	var you := a + b
	if loaded:
		_keep(6, maxi(a, b))
		_keep(6, mini(a, b), false)  # the die that was turned over
		_keep(6, 6)
		you = maxi(a, b) + 6
	else:
		_keep(6, a)
		_keep(6, b)
	_shut(you, house + 1)
	return {"house": house, "you": you, "won": you > house}


## Wayfarers: their die plus the Profile. 5 or less is friendly, 6-9 wary, 10-13 shady, 14+ hostile.
func disposition(sides: int) -> int:
	_open("Their mood: 5 or less friendly, 14 or more hostile")
	var total := _die(sides) + _flat(profile)
	_shut(total, 0)
	if total >= 14 and 1 + profile < 14 and has("tea") and tea_used != current():  # the Tea Service, once a card
		tea_used = current()
		_open("Tea is poured: their mood again")
		total = _die(sides) + _flat(profile)
		_shut(total, 0)
	return total


static func disposition_name(total: int) -> String:
	if total <= 5:
		return "friendly"
	if total <= 9:
		return "wary"
	return "shady" if total <= 13 else "hostile"


func _d20(adv: bool) -> int:
	var a := rng.randi_range(1, 20)
	if not adv:
		return _keep(20, a)
	var b := rng.randi_range(1, 20)
	_keep(20, mini(a, b), false)
	return _keep(20, maxi(a, b))


func _d20_low() -> int:
	var a := rng.randi_range(1, 20)
	var b := rng.randi_range(1, 20)
	_keep(20, maxi(a, b), false)
	return _keep(20, mini(a, b))


func _die(sides: int) -> int:
	return _keep(sides, rng.randi_range(1, sides))


# --- What the dice tray shows ---

func _open(label: String) -> void:
	_roll = {"label": label, "dice": [], "flat": 0}


func _keep(sides: int, value: int, kept := true) -> int:
	if not _roll.is_empty():
		_roll.dice.append([sides, value, kept])
	return value


func _flat(amount: int) -> int:
	if not _roll.is_empty():
		_roll.flat += amount
	return amount


func _shut(total: int, dc: int) -> Array:
	if not _roll.is_empty() and _roll.has("carried") and _roll.dice.is_empty() and int(_roll.flat) == int(_roll.carried):
		_roll = {}
	if not _roll.is_empty():
		_roll.total = total
		_roll.dc = dc
		pending.append(_roll)
		_roll = {}
	return [total >= dc, total]


func roll_bonus(data: Dictionary, skill: String) -> int:
	var dice := bonus_dice(data, skill)
	var total := 0
	for sides: int in dice:
		total += signi(sides) * _keep(sides, rng.randi_range(1, absi(sides)))
	Exploits.town_die(data, skill, true)  # Patter, Practised Hands: one of the day's dice used
	return total


## [modifier die, proficiency die]: negative sides subtract. A hero with no sheet rolls nothing extra.
static func bonus_dice(data: Dictionary, skill: String) -> Array[int]:
	var out: Array[int] = []
	if not data.has("sheet"):
		return out
	var sheet := CharacterSheet.from_dict(data.sheet)
	var value := Rulebook.mod_value(sheet.score(skill.get_slice(" ", 0)))
	if value != 0:
		out.append(signi(value) * absi(value) * 2)
	var tier := sheet.skill_tier(skill)
	if tier > 0:
		out.append([4, 6, 8, 10][mini(tier, 4) - 1])  # Trained d4, Adept d6, Expert d8
	if skill in sheet.all_specialties():
		out.append(4)  # the Rogue's Specialist, and the Scout's Survivalist
	if sheet.subclass == "Champion" and tier == 0 and skill.get_slice(" ", 0) in ["STR", "DEX", "CON"]:
		out.append(4)  # Remarkable Athlete
	var exploit := Exploits.town_die(data, skill)
	if exploit > 0:
		out.append(exploit)
	return out


static func bonus_text(data: Dictionary, skill: String) -> String:
	var dice := bonus_dice(data, skill)
	if dice.is_empty():
		return "+0"
	return " ".join(dice.map(func(s: int) -> String: return "%sd%d" % ["+" if s > 0 else "-", absi(s)]))


## The living hero with the best odds at a skill.
func best_for(skill: String) -> int:
	var best := -1
	var best_mean := -INF
	for i in Run.party.size():
		if not Run.party[i].alive:
			continue
		var mean := 0.0
		for sides: int in bonus_dice(Run.party[i].data, skill):
			mean += signf(sides) * (absi(sides) + 1) / 2.0
		if mean > best_mean:
			best_mean = mean
			best = i
	return best
