extends Node
## Dungeon Tension: how awake The Black Bloom is, 0-100, shared by the whole run.
## Noise, traps, corpses and time raise it. Parley, intimidation and ghosting lower it.
## High Tension ends diplomacy and strengthens denizens, but makes the loot better.

signal changed(value: float, delta: float, reason: String)
signal tier_changed(tier: int, previous: int)

enum Tier { DORMANT, STIRRING, BLOODTHIRSTY, IN_BLOOM }

const TIER_FLOOR: Array[float] = [0.0, 25.0, 50.0, 75.0]
const TIER_NAME: Array[String] = ["Dormant", "Stirring", "Bloodthirsty", "In Bloom"]
const TIER_COLOR: Array[Color] = [Color("7d8f86"), Color("c9a24b"), Color("c2452d"), Color("a24bd6")]

## Tuning: the size of each push on the meter.
const PER_MINUTE := 1.6
const PER_MINUTE_FIGHTING := 6.0
const KILL := 2.0
const TRAP := 7.0
const ALARM := 6.0
const PARLEY := -9.0
const INTIMIDATE := -5.0
const GHOSTED := -7.0
const SECURED := -4.0
const RETREAT := 10.0
const REST := 8.0
const TRAVEL := 1.5
## A quiet hour (the wiki's six Dungeon Turns), adapted: this long with nothing raising Tension
## lowers it a step. The passive climb runs only for SETTLE seconds after the last noise.
const QUIET_AFTER := 180.0
const QUIET_STEP := 8.0
const SETTLE := 60.0

var value := 0.0
## The level turns this on while a node is being played.
var ticking := false
## Out of the Bloom's reach (the road, the towns): nothing moves the meter until the next reset.
var held := false
var fighting := false
## Fighting only the Nemesis: it is the dungeon's anger already, so the fight doesn't add to it.
var only_the_nemesis := false
## Seconds since anything last raised Tension.
var quiet := 0.0


func _process(delta: float) -> void:
	if ticking and not get_tree().paused:
		tick(delta)


## Time passing in a place: fighting and fresh noise feed the Bloom; a long quiet lets it settle.
func tick(delta: float) -> void:
	if fighting and not only_the_nemesis:
		quiet = 0.0
		_raise(PER_MINUTE_FIGHTING * delta / 60.0)
		return
	if quiet < SETTLE:
		_raise(PER_MINUTE * delta / 60.0)
	quiet += delta
	if quiet >= QUIET_AFTER:
		quiet = 0.0
		if value > 0.0:
			add(-QUIET_STEP, "A quiet hour passes")


## The most the Bloom can wake here: a board job's die caps it (the wiki's Tension Die).
func ceiling() -> float:
	return Run.tension_cap()


func reset(start := 8.0) -> void:
	value = minf(start, ceiling())
	quiet = 0.0
	ticking = false
	held = false
	fighting = false
	only_the_nemesis = false
	changed.emit(value, 0.0, "")


func add(amount: float, reason := "") -> void:
	if amount > 0.0:
		quiet = 0.0
	_raise(amount, reason)


## A change that doesn't break the quiet: the passive climb.
func _raise(amount: float, reason := "") -> void:
	if held:
		return
	var before := tier()
	var old := value
	value = clampf(value + amount, 0.0, maxf(ceiling(), minf(old, 100.0)))
	changed.emit(value, value - old, reason)
	if tier() != before:
		tier_changed.emit(tier(), before)


func tier() -> int:
	for i in range(TIER_FLOOR.size() - 1, -1, -1):
		if value >= TIER_FLOOR[i]:
			return i
	return 0


func tier_name() -> String:
	return TIER_NAME[tier()]


func color() -> Color:
	return TIER_COLOR[tier()]


# --- What Tension does to the rest of the game ---

func enemy_damage_mult() -> float:
	return 1.0 + value * 0.003


func enemy_health_mult() -> float:
	return 1.0 + value * 0.002


func extra_enemies() -> int:
	return tier() / 2


func trap_chance() -> float:
	return 0.45 + value * 0.004


func loot_mult() -> float:
	return 1.0 + value * 0.015


## How many denizens may swing at one target at the same time.
func attackers_per_target() -> int:
	return 1 if tier() < Tier.BLOODTHIRSTY else 2


func parley_possible() -> bool:
	return tier() < Tier.IN_BLOOM


func disposition_penalty() -> float:
	return value * 0.35
