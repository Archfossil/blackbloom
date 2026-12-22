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
const SUPPLIES_PER_HERO := 50        ## what a contract's wagon is loaded with
const HEAVY_WAGON := 250             ## Treasure at Base Price that leaves deep ruts: Profile +1

var contract := ""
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
var die := 4
var profile := 3
## The Caravan's Profile: the lowest the die goes by camping.
var low := 3
var armor := 5
var mobility := 5
var crew := 3
var supplies := 0
## post: party index. guide, warden, wainwright: each filled by a hero at their level (1).
var posts := {}
## The next card's tests have advantage: friendly travellers sharing the road.
var helped := false
## What's been done on the card in hand: "read", "talked", "crossed", "camped", "raided".
var done: Array[String] = []
## How many cards on top of the deck you know: the Waystone and scouting show them.
var known := 0
## Hazards crossed on the way out: on the way home they're passed with no test.
var cleared: Array[String] = []
## Friendly travellers share the road: the card after theirs has advantage.
var share_road := false
var rng := RandomNumberGenerator.new()


## The way out to a contract's dungeon, as the steward loads it.
static func out_to(p_contract: String, seed_value: int) -> Journey:
	var j := Journey.new()
	j.contract = p_contract
	j.deck.assign(JourneyCards.DECKS[p_contract])
	j.rng.seed = hash([seed_value, "road", Run.watch])
	j.time = Run.hour()
	j.now = j.time
	j.now_day = Run.day()
	j.supplies = Run.extra_supplies + (SUPPLIES_PER_HERO * Run.party.size() if "supplies" in Run.terms else 0)
	j.crew += Run.extra_crew
	j.low = j.caravan_profile()
	j.profile = j.low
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
	legs = 0
	low = caravan_profile()
	profile = clampi(maxi(face_for(tension), low), 1, die)
	done.clear()
	helped = false


## 1 for the wagon, +1 for every 3 people, +1 for a heavy load. Never above the die.
func caravan_profile() -> int:
	var people := crew + Run.party.filter(func(m: Dictionary) -> bool: return m.alive).size()
	var heavy := 1 if Run.finds_value() >= HEAVY_WAGON else 0
	return mini(1 + people / 3 + heavy, die)


## The dungeon wakes as loud as the road was: Profile 3 is Tension 40, 4 is 50.
static func tension_for(face: int) -> float:
	return 10.0 + 10.0 * face


static func face_for(tension: float) -> int:
	return clampi(roundi((tension - 10.0) / 10.0), 1, 4)


func raise(by: int) -> void:
	profile = clampi(profile + by, 1, die)


func level_of(post: String) -> int:
	return 1 if posts.has(post) and Run.party[posts[post]].alive else 0


# --- Legs ---

func current() -> String:
	return behind[-1] if not behind.is_empty() else ""


## Draw the top card and set off. Costs Exhaustion past the first leg since camp.
func draw() -> String:
	var id: String = deck.pop_front()
	now = time
	now_day = Run.day()
	behind.append(id)
	done.clear()
	known = maxi(known - 1, 0)
	helped = share_road
	share_road = false
	var cost := _leg()
	for member in Run.party:
		if member.alive:
			member.exhaustion = minf(float(member.exhaustion) + cost, Fighter.MAX_STRAIN)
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
func camp() -> Dictionary:
	var mouths := crew + Run.party.filter(func(m: Dictionary) -> bool: return m.alive).size()
	var hungry := supplies < mouths * SUPPLIES_EACH
	supplies = maxi(supplies - mouths * SUPPLIES_EACH, 0)
	profile = maxi(profile - 1, low)
	now = time
	now_day = Run.day()
	var roll := rng.randi_range(1, die)
	var found := roll < profile - level_of("warden")
	Run.pass_watch()
	time = Run.hour()
	return {"found": found, "hungry": hungry, "roll": roll, "hour": rng.randi_range(1, 8)}


## After the night the legs start counting again, and the Wainwright mends the wagon.
## The heroes' own rest is the level's (JourneyLevel.rest_party).
func rest() -> void:
	legs = 0
	if level_of("wainwright") > 0 and armor < 5:
		armor += 1


# --- Tests ---

## The wagon: d20 + Mobility (+ the Guide's level). [passed, total]
func mobility_test(dc: int, adv := false) -> Array:
	var total := _d20(adv or helped) + mobility + level_of("guide")
	return [total >= dc, total]


## One hero's test: d20, the attribute's modifier die and the skill's proficiency die.
## skill is a wiki skill such as "INT (Knowledge)". [passed, total]
func hero_test(who: int, skill: String, dc: int, adv := false) -> Array:
	var total := _d20(adv or helped) + roll_bonus(Run.party[who].data, skill)
	return [total >= dc, total]


## Wayfarers: their die plus the Profile. 5 or less is friendly, 6-9 wary, 10-13 shady, 14+ hostile.
func disposition(sides: int) -> int:
	return rng.randi_range(1, sides) + profile


static func disposition_name(total: int) -> String:
	if total <= 5:
		return "friendly"
	if total <= 9:
		return "wary"
	return "shady" if total <= 13 else "hostile"


func _d20(adv: bool) -> int:
	var a := rng.randi_range(1, 20)
	return maxi(a, rng.randi_range(1, 20)) if adv else a


func roll_bonus(data: Dictionary, skill: String) -> int:
	var dice := bonus_dice(data, skill)
	var total := 0
	for sides: int in dice:
		total += signi(sides) * rng.randi_range(1, absi(sides))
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
	if sheet.trained(skill):
		out.append(4)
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
