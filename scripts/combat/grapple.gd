class_name Grapple
extends RefCounted
## Grappling: a hero seizes a foe (the Grapple button, every hero's, on the bar by default only for those
## with Bear Hug or Hand-to-Hand). Foes make no saves: it lands on any foe in reach that can be held, for
## HOLD seconds × `Spells.control_share`. A grappled foe can only struggle: no moving, swinging or casting.
## It's the same hold as a monster's grab (`MonsterMoves.hold`, kind "grappled"), with the hero holding it,
## so it ends when the time runs out or the hero is staggered, falls or lets go (Grapple again, or a dodge).

const HOLD := 3.0
const EVERY := 6.0                ## a hero grapples once in this long
const REACH := 2.2
const LONGER := 1.5               ## Bear Hug and Hand-to-Hand: half as long again
const SQUEEZE := 2.5              ## Bear Hug's squeeze: a light Crush blow, in points (a d4)
const DRAG := 0.5                 ## with Trained Athletics, a hero drags what they hold at this pace
const HELD_AHEAD := 0.9           ## where a dragged foe hangs in front of them
## Nothing to get hold of.
const SLIPPERY: Array[String] = ["ooze"]


## Bear Hug or Hand-to-Hand: the button goes on the bar by itself.
static func is_grappler(sheet: CharacterSheet) -> bool:
	return "Bear Hug" in sheet.traits() or sheet.has_talent("hand_to_hand")


## Can this foe be held? Not a Nemesis, nor anything with nothing to hold.
static func can_hold(foe: Fighter) -> bool:
	return foe.is_up() and not foe.data.has("nemesis") and not String(foe.data.get("race", "")) in SLIPPERY


## Held by someone on the other side: it can do nothing but struggle.
static func grappled(f: Fighter) -> bool:
	return f.hold_kind == "grappled" and is_instance_valid(f.held_by) and f.has_effect("grabbed")


## The button: seize the foe in front, or let go of the one held. Returns why not, or "".
static func press(f: Fighter) -> String:
	if is_instance_valid(f.holding) and f.holding.hold_kind == "grappled":
		let_go(f)
		return ""
	var foe := Heritage._foe_ahead(f, REACH)
	if foe == null:
		return "Nobody in reach to grapple"
	if not can_hold(foe):
		return "Nothing to get hold of" if foe.is_up() else "Nobody in reach to grapple"
	if not WarPaths.ready(f, "grapple", EVERY):
		return "Not yet"
	seize(f, foe, HOLD)
	if Heritage.has(f, "Bear Hug") and foe.is_up():
		foe.take_damage(SQUEEZE * Heritage.POINT * f.damage_mult * f.vigour(), f, "Crush")  # the squeeze
	return ""


## Hold this foe for `seconds`, as its standing allows. Bear Hug and Hand-to-Hand hold longer.
static func seize(f: Fighter, foe: Fighter, seconds: float) -> void:
	if not can_hold(foe):
		return
	if Heritage.has(f, "Bear Hug") or Talents.has(f, "hand_to_hand"):
		seconds *= LONGER
	MonsterMoves.hold(foe, f, seconds * Spells.control_share(foe), "grappled")
	if grappled(foe):
		Events.feature_used.emit(f, foe, "GRAPPLED", Color("d8b65a"))


static func let_go(f: Fighter) -> void:
	if is_instance_valid(f.holding) and f.holding.hold_kind == "grappled":
		MonsterMoves.release(f.holding)


## Holding a foe: still, or dragging it at half pace with Trained Athletics.
static func speed(f: Fighter) -> float:
	if not is_instance_valid(f.holding) or f.holding.hold_kind != "grappled":
		return 1.0
	return DRAG if int(f.data.get("athletics", 0)) > 0 else 0.0


## No two-handed weapon (nor a bow) while one hand holds a foe.
static func hands_full(f: Fighter) -> bool:
	return is_instance_valid(f.holding) and f.holding.hold_kind == "grappled" \
		and (f.gear_tags.get("heavy_weapon", false) or f.ranged_mode)


## Each frame, for the one holding: the foe comes along, and Hand-to-Hand crushes it.
static func tick(f: Fighter, delta: float) -> void:
	var foe := f.holding
	if not is_instance_valid(foe) or foe.hold_kind != "grappled":
		return
	if int(f.data.get("athletics", 0)) > 0:
		var spot := f.global_position + f.forward() * HELD_AHEAD
		spot.y = foe.global_position.y
		if foe.global_position.distance_to(spot) > 0.3:
			foe.global_position = foe.global_position.move_toward(spot, delta * 4.0)
	if Talents.has(f, "hand_to_hand"):
		var t := float(f.get_meta("grip", 0.0)) + delta
		if t >= 1.0:
			t -= 1.0
			foe.take_damage(maxf(float(f.data.get("str_value", 1)), 1.0) * HeroKits.HP_SCALE, f, "Crush")
		f.set_meta("grip", t)
