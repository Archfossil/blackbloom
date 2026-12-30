class_name Tricks
## ESS (Manipulation): one Trick button that does what suits whatever you're looking at, within REACH.
##
## - A lit wall torch: snuffed. Prestidigitation: anyone, no roll.
## - A dark torch: lit, a Greater Trick (Trained, DC 15).
## - A trap you've spotted: worked loose from afar, a Greater Trick (Trained, DC 25).
## - Anywhere else: something small knocked over there, a Greater Trick (Trained, DC 10). Its clatter
##   draws foes to that spot rather than to you.
## A failed Greater Trick can't be tried on that thing again until a short rest. Foes who can see you
## when you do one notice you unless a Manipulation check beats SUBTLE_DC (Subtle Trick).
## Still to come: flipping levers and bolts (the levels have none yet), muffling a sound, a thrown
## shout, and a mark on a wall for the chart.

const SKILL := "ESS (Manipulation)"
const REACH := 9.0           ## 30 ft
const PICK := 1.6            ## how near the spot you're looking at a thing must be to be the one meant
const LIGHT_DC := 15
const DISARM_DC := 25
const KNOCK_DC := 10
const KNOCK_NOISE := 10.0    ## how far the clatter carries
const SUBTLE_DC := 12
const SUBTLE_SEEN := 20.0    ## foes this close who can see you might notice
const LOCK := "trick_lock:"  ## spent keys for a failed Greater Trick, cleared by a short rest


static func trained(f: Fighter) -> bool:
	return f.data.has("sheet") and CharacterSheet.from_dict(f.data.sheet).skill_tier(SKILL) > 0


## A Manipulation check: d20, the ESS modifier die and the skill's die.
static func roll(f: Fighter) -> int:
	var total := f.rng.randi_range(1, 20)
	for sides: int in Journey.bonus_dice(f.data, SKILL):
		total += signi(sides) * f.rng.randi_range(1, absi(sides))
	return total


static func trick(f: Fighter) -> String:
	var spot := AbilityRunner._aim_spot(f, REACH)
	var torch := _near(f, "torches", spot) as Torch
	if torch and not torch.enabled:
		torch = null
	if torch and torch.lit:
		torch.use(f)  # Prestidigitation: no roll
		_seen(f)
		Events.feature_used.emit(f, f, "SNUFFED", Spells.MANA)
		return ""
	if not trained(f):
		return "Only a hand Trained in Manipulation can push a trick that far" if torch == null else "Lighting it from here takes a hand Trained in Manipulation"
	if torch:
		return _greater(f, torch, LIGHT_DC, func() -> void: torch.use(f), "LIT")
	var trap := _near(f, "traps", spot) as Trap
	if trap and trap.armed and trap.spotted:
		return _greater(f, trap, DISARM_DC, func() -> void: trap.disable(), "DISARMED")
	return _greater(f, null, KNOCK_DC, func() -> void: Events.noise.emit(spot, KNOCK_NOISE, null), "CLATTER")


static func _near(f: Fighter, group: String, spot: Vector3) -> Node3D:
	var best: Node3D = null
	var best_d := PICK
	for node: Node3D in f.get_tree().get_nodes_in_group(group):
		var d := node.global_position.distance_to(spot)
		if d < best_d and f.global_position.distance_to(node.global_position) <= REACH + PICK:
			best = node
			best_d = d
	return best


static func _greater(f: Fighter, on: Node3D, dc: int, works: Callable, said: String) -> String:
	var key := LOCK + (str(on.get_instance_id()) if on else "floor")
	if f.spent.has(key):
		return "That trick won't take on it again until a short rest"
	_seen(f)
	var total := roll(f)
	if total < dc:
		f.spent[key] = 1
		Events.feature_used.emit(f, f, "TRICK FAILS (%d of %d)" % [total, dc], Spells.MANA)
		return ""
	works.call()
	Events.feature_used.emit(f, f, "%s (%d of %d)" % [said, total, dc], Spells.MANA)
	return ""


## Subtle Trick: foes who can see you notice where it came from unless you hide it.
static func _seen(f: Fighter) -> void:
	var watching := false
	for other: Fighter in f.get_tree().get_nodes_in_group("fighters"):
		if other.is_up() and f.is_hostile_to(other) and other.flat_distance(f) < SUBTLE_SEEN and other.can_see(f.chest()):
			watching = true
			break
	if watching and roll(f) < SUBTLE_DC:
		Events.noise.emit(f.global_position, 6.0, f)


## A short rest: failed tricks may be tried again.
static func rest(f: Fighter) -> void:
	for key: String in f.spent.keys():
		if key.begins_with(LOCK):
			f.spent.erase(key)
