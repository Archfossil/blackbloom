class_name MonsterMoves
## What denizens and Nemeses do beyond swinging: moves with a wind-up you can see coming, being
## held, and the traits that change a blow. A wiki save is a move you can dodge: a hero who dodged
## in the last DODGE_GRACE seconds when it goes off is clear of it, and the matching attribute
## weakens it if it lands.
##
## A move is cast like a spell (Fighter.monster_cast): the fighter stands in CAST for `cast`
## seconds, and a blow that staggers it then spoils the move.

const DODGE_GRACE := 0.6
const MOVES := {
	"quake": {"name": "Quake", "cast": 1.0, "cooldown": 10.0, "range": [0.0, 4.0]},
	"penance": {"name": "Penance", "cast": 0.8, "cooldown": 12.0, "range": [2.5, 18.0]},
	"snuff": {"name": "Snuff", "cast": 0.8, "cooldown": 9999.0, "range": [0.0, 18.0]},
	"grab": {"name": "Grab", "cast": 0.5, "cooldown": 7.0, "range": [0.0, 1.8]},
	"engulf": {"name": "Engulf", "cast": 1.0, "cooldown": 9.0, "range": [0.0, 1.8]},
	"web": {"name": "Web", "cast": 0.6, "cooldown": 10.0, "range": [3.0, 9.0]},
}
## Which flag on a fighter's data gives it which move.
const FLAGS := {"quakes": "quake", "penance": "penance", "snuffs": "snuff", "grabs": "grab", "engulfs": "engulf", "webs": "web"}
const CHANCE := 0.35               ## a second, once a move is ready and in range

# --- Held: Grab, Engulf, Web, Penance ---
const HOLD_MOST := 3.0             ## seconds
const STRUGGLE := 0.4              ## a dodge press takes this off it...
const STRUGGLE_PER_MIGHT := 0.1    ## ...and this more a point of Might
const GRABBED_HIT := 1.45          ## a zombie's Slam on someone it holds: the wiki's extra 1d6
const ENGULF_HIT := 24.0           ## Toxic, each second inside the ooze
const WEB_CUT_REACH := 1.8         ## a friend this near is cutting the web...
const WEB_CUT_RATE := 4.0          ## ...and it goes this many times as fast
const PENANCE_HOLD := 2.0          ## less 0.2 a point of Attunement past 2

# --- The Stone Warden ---
const QUAKE_REACH := 4.5
const QUAKE_DOWN := 1.2            ## seconds on the ground
const BURST_AFTER := 2.5           ## out of sight or far off this long, it comes through the wall
const BURST_FAR := 10.0
const BURST_NEAR := 3.5

# --- Traits ---
const PACK_HUNTER := 1.15          ## ATK +2, on a hero another of the pack is on
const PACK_REACH := 2.5
const SHIELD_WALL := 0.02          ## armour for each hobgoblin beside it (DEF +1)...
const SHIELD_WALL_MOST := 2        ## ...up to this many
const SHIELD_WALL_REACH := 1.8
const DROP_DAZE := 1.5             ## a spider dropping on you: caught off guard
const CORRODE := 0.05              ## an Elite ooze's acid: a hero's weapon does this much less a hit it lands on one...
const CORRODE_MOST := 3            ## ...up to this many times, until an outfitter or a rest sees to it
const REASSEMBLE_CHANCE := 1.0 / 3.0   ## an Elite skeleton that falls, to anything but Crush or Radiant...
const REASSEMBLE_AFTER := 3.0      ## ...gets up again after this many seconds...
const REASSEMBLE_HEALTH := 0.25    ## ...with this share of its health
const SCATTER_TIME := 0.9
const FORM_UP_TIME := 2.5


static func evades(hero: Fighter) -> bool:
	return hero.has_effect("dodged") or hero.state == Fighter.State.DODGE


## A move that's ready, in range and worth trying now. "" for none.
static func pick(f: Fighter, foe: Fighter, rng: RandomNumberGenerator, delta: float) -> String:
	if f.state != Fighter.State.FREE or foe == null:
		return ""
	var gap := f.flat_distance(foe)
	for flag: String in FLAGS:
		if not f.data.get(flag, false):
			continue
		var id: String = FLAGS[flag]
		var range: Array = MOVES[id].range
		if f.cooldown_left(id) > 0.0 or gap < float(range[0]) or gap > float(range[1]):
			continue
		if id == "snuff" and Run.light == Run.Light.DARK:
			continue
		if id in ["grab", "engulf"] and foe.has_effect("grabbed"):
			continue
		if id == "quake" and AbilityRunner.foes_within(f, QUAKE_REACH).is_empty():
			continue
		if rng.randf() < CHANCE * delta * 4.0:
			return id
	return ""


## Wound up and gone off. target: who it was aimed at.
static func fire(f: Fighter, id: String, target: Fighter) -> void:
	match id:
		"quake":
			for hero in AbilityRunner.foes_within(f, QUAKE_REACH):
				if evades(hero):
					continue
				hero.take_damage(float(f.weapon.heavy.damage) * f.damage_mult, f, "Crush")
				if hero.is_up():
					hero.stagger(QUAKE_DOWN)
			Events.noise.emit(f.global_position, 14.0, f)
			Sfx.play("block", f, -2.0)
		"penance":
			if _in_reach(f, target, id) and not evades(target):
				var att := float(target.data.get("attunement", 2))
				hold(target, null, clampf(PENANCE_HOLD - 0.2 * (att - 2.0), 0.8, 2.6), "chained")
				Events.say("Chains of light hold %s" % target.display_name, Color("fff6c8"))
		"snuff":
			if Run.light != Run.Light.DARK:
				Run.light_left[Run.light] = 0.0
				Events.say("%s swallows your light" % f.display_name, Lexicon.COLOR.nemesis)
				Run.burn(0.0)
		"grab":
			if _in_reach(f, target, id) and not evades(target):
				hold(target, f, HOLD_MOST, "grabbed")
				Events.say("%s has hold of %s" % [f.display_name, target.display_name], Color("c2452d"))
		"engulf":
			if _in_reach(f, target, id) and not evades(target):
				hold(target, f, HOLD_MOST, "engulfed")
				Events.say("The ooze swallows %s" % target.display_name, Lexicon.COLOR.ooze)
		"web":
			if _in_reach(f, target, id) and not evades(target):
				hold(target, null, HOLD_MOST, "webbed")
				Events.say("%s is caught in a web" % target.display_name, Color("c9c2b0"))


static func _in_reach(f: Fighter, target: Fighter, id: String) -> bool:
	return is_instance_valid(target) and target.is_up() and f.flat_distance(target) <= float(MOVES[id].range[1]) + 0.6


## Held fast: no moving, no dodging. holder: what holds them, or null for a web or chains.
static func hold(victim: Fighter, holder: Fighter, seconds: float, kind: String) -> void:
	if victim.has_effect("grabbed"):
		release(victim)
	var felt := "chained" if kind == "chained" else ("webbed" if kind == "webbed" else "grabbed")
	if Talents.shrugs(victim, felt):
		return  # Physical or Spiritual Fortitude
	victim.add_effect("grabbed", seconds * Talents.resilient(victim, felt))
	if not victim.has_effect("grabbed"):
		return  # Sudden Escape
	victim.held_by = holder
	victim.hold_kind = kind
	if holder:
		holder.holding = victim


static func release(victim: Fighter) -> void:
	victim.effects.erase("grabbed")
	if is_instance_valid(victim.held_by) and victim.held_by.holding == victim:
		victim.held_by.holding = null
	victim.held_by = null
	victim.hold_kind = ""


## A dodge press while held: wriggling. Strong arms get out sooner.
static func struggle(victim: Fighter) -> void:
	victim.effects["grabbed"] = float(victim.effects.get("grabbed", 0.0)) - (STRUGGLE + STRUGGLE_PER_MIGHT * float(victim.data.get("might", 0))) * Talents.wriggle(victim)
	if float(victim.effects.grabbed) <= 0.0:
		release(victim)


## Each frame on someone held: the ooze burns, friends cut webs, a fallen or staggered holder lets go.
static func tick_hold(victim: Fighter, delta: float) -> void:
	if victim.hold_kind.is_empty():
		return
	if not victim.has_effect("grabbed") or not victim.is_up():
		if victim.hold_kind == "grappled" and victim.is_up():
			Events.say("%s breaks free" % victim.display_name, Color("c8c0a8"))
		release(victim)
		return
	if victim.held_by != null:
		var holder := victim.held_by
		if not is_instance_valid(holder) or not holder.is_up() or holder.state == Fighter.State.STAGGER or victim.flat_distance(holder) > 3.0:
			release(victim)
			return
		Talents.tick_held(victim, delta)  # Hand-to-Hand
	match victim.hold_kind:
		"engulfed":
			victim.hold_burn += delta
			if victim.hold_burn >= 1.0:
				victim.hold_burn -= 1.0
				victim.take_damage(ENGULF_HIT, victim.held_by, "Toxic")
		"webbed":
			for friend in AbilityRunner.friends_within(victim, WEB_CUT_REACH):
				if friend != victim and friend.is_up():
					victim.effects["grabbed"] = float(victim.effects.grabbed) - delta * (WEB_CUT_RATE - 1.0)
					break


## Someone else's blow on whatever is holding a friend: it lets go.
static func struck(holder: Fighter, source: Fighter) -> void:
	if holder.faction == Fighter.Faction.PARTY:
		return  # a hero's grapple: only a stagger shakes it loose (tick_hold)
	if is_instance_valid(holder.holding) and source and source != holder.holding and not source.is_hostile_to(holder.holding):
		var freed := holder.holding
		release(freed)
		Events.say("%s is free" % freed.display_name, Color("9fc08a"))


# --- What changes a blow ---

## On a blow landing on `victim` from `source`: Pack Hunter, and a zombie's Slam on someone it holds.
static func blow(source: Fighter, victim: Fighter) -> float:
	var mult := 1.0
	if source.holding == victim:
		mult *= GRABBED_HIT
	if source.data.get("pack_hunter", false):
		for other: Fighter in victim.get_tree().get_nodes_in_group("fighters"):
			if other != source and other.is_up() and other.faction == source.faction and other.data.get("race", "") == source.data.get("race", "") and other.flat_distance(victim) <= PACK_REACH:
				mult *= PACK_HUNTER
				break
	return mult * Beasts.pack_tactics(source, victim)


## Shield Wall: armour for each hobgoblin beside this one.
static func shield_wall(f: Fighter) -> float:
	if not f.data.get("shield_wall", false) or not f.is_inside_tree():
		return 0.0
	var beside := 0
	for other: Fighter in f.get_tree().get_nodes_in_group("fighters"):
		if other != f and other.is_up() and other.data.get("shield_wall", false) and other.flat_distance(f) <= SHIELD_WALL_REACH:
			beside += 1
	return SHIELD_WALL * mini(beside, SHIELD_WALL_MOST)


## A leader standing raises its followers' ATK by 1: ATK is a share of the damage (Enemies._build).
static func led(f: Fighter) -> float:
	if f.faction != Fighter.Faction.DENIZEN or not f.brain is EnemyBrain or f.data.get("raises_atk", false):
		return 1.0
	var atk := float(f.data.get("atk", 0))
	if atk <= 0.0:
		return 1.0
	for other: Fighter in (f.brain as EnemyBrain).pack.members:
		if other != f and other.is_up() and other.data.get("raises_atk", false) \
				and (not other.data.has("raises_only") or f.id in other.data.raises_only):
			return (atk + 1.0) / atk
	return 1.0


## An Elite Bloom Ooze eats at the weapon that hits it. Fighter.corroded takes off a share of each blow.
static func corrode(hero: Fighter) -> void:
	if hero.corroded >= CORRODE_MOST:
		return
	hero.corroded += 1
	Events.feature_used.emit(hero, hero, "CORRODED", Lexicon.COLOR.ooze)


## A blow's damage after corrosion. Only weapons corrode: shots and spells don't.
static func corroded_share(f: Fighter) -> float:
	return 1.0 - CORRODE * float(f.corroded)


## Shadow Body: out of the light, a hero's blows do half.
static func in_shadow(f: Fighter) -> bool:
	if not f.data.get("shadow_body", false):
		return false
	if f.brightness() >= Nemeses.SHADOW_LIT:
		return false
	for other: Fighter in f.get_tree().get_nodes_in_group("fighters"):
		if other.faction == Fighter.Faction.PARTY and other.is_up() and other.lit_lantern() and other.flat_distance(f) <= 3.0 * Nemeses.EATS_SHARE:
			return false
	return true


# --- Omen moves that move a whole pack ---

## Scatter, Form Up: steering for a member who has one going. True while it does.
static func steer(f: Fighter, brain: EnemyBrain) -> bool:
	if f.has_effect("scattering"):
		var hero: Fighter = brain.level.nearest_hero(f.global_position)
		var away := f.global_position - (hero.global_position if hero else f.global_position + f.forward())
		away.y = 0.0
		f.intent.move = away.normalized()
		f.intent.sprint = true
		return true
	if f.has_effect("forming"):
		var nearest: Fighter = null
		for other in brain.pack.active_members():
			if other != f and other.data.get("shield_wall", false) and (nearest == null or other.flat_distance(f) < nearest.flat_distance(f)):
				nearest = other
		if nearest == null or f.flat_distance(nearest) <= SHIELD_WALL_REACH * 0.8:
			f.effects.erase("forming")
			return false
		brain.steer_to(nearest.global_position, SHIELD_WALL_REACH * 0.7, true)
		return true
	return false


## Blood Frenzy: an orc that sees a friend fall swings a heavy at once.
static func frenzy(pack: Pack, body: Fighter) -> void:
	for orc in pack.active_members():
		if orc.state != Fighter.State.FREE or orc.flat_distance(body) > 12.0 or not orc.can_see(body.global_position + Vector3.UP * 0.5):
			continue
		var hero: Fighter = orc.brain.level.nearest_hero(orc.global_position) if orc.brain else null
		if hero == null:
			continue
		orc.target = hero
		orc.intent.face = hero.global_position - orc.global_position
		orc.begin_attack(true)
