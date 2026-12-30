class_name Fighter
extends CharacterBody3D
## One body in the world: hero or denizen. Reads an Intent, runs the combat state machine,
## and never asks who is driving it.

signal died(fighter: Fighter)
signal attacked_by(source: Fighter)
## A Bloom Ooze has been cut in two. The level brings the other half.
signal split(fighter: Fighter)

enum State { FREE, WINDUP, RECOVER, PARRY, CAST, DODGE, STAGGER, DOWNED, DEAD }
enum Result { MISS, HIT, BLOCKED, PARRIED, DODGED, GUARD_BROKEN }
enum Faction { PARTY, DENIZEN }

# --- Tuning: the feel of combat lives here ---
const WALK_SPEED := 3.4
const SPRINT_SPEED := 5.7
const CROUCH_SPEED := 1.9
const STANCE_SPEED := 2.7
const PARRY_WINDOW := 0.24        ## press heavy this late before impact, guard matching
const PARRY_STAGGER := 1.25
const DODGE_TIME := 0.42
const DODGE_SPEED := 8.2
const DODGE_COST := 18.0
const IFRAMES := Vector2(0.04, 0.32)
const BLOCK_ARC := 150.0
const FRONT_ARC := 90.0           ## for heroes, a foe outside this who isn't the target is on a flank
const HEAVY_CHIP := 0.15
const STAMINA_REGEN := 20.0
const REGEN_DELAY := 0.8
const EXHAUSTED_UNTIL := 0.35     ## once empty, stays exhausted until this share refills
const AMBUSH_MULT := 2.5
const BUFFER_TIME := 0.35
const CHAIN_AT := 0.45            ## share of recovery after which the next swing may start
const MAX_CHAIN := 3
const BLEED_OUT := 40.0            ## seconds a downed hero lasts until someone stabilizes them
const CRAWL_SPEED := 0.9
const CARRY_SPEED := 0.7           ## share of walking pace with someone over your shoulder
const TEND_TIME := 2.5             ## seconds to stabilize someone
const MIN_HEALTH := 0.25          ## share of a hero's full health that draining can't touch
const SHIELD_SPEED := 0.55         ## share of walking pace behind a raised shield
const SHIELD_REST := 1.0           ## seconds after lowering it before the guard starts coming back
const SHIELD_MENDS := 3.0          ## seconds a broken guard takes before it starts coming back
const SHIELD_HEAVY := 1.3          ## a heavy chips this much more off it
const SHIELD_ARC := 200.0          ## a raised shield faces forward, a little round the sides
const FALL_EXHAUSTION := 2.0       ## what going down costs
const MAX_STRAIN := 10.0           ## exhaustion and dread together count up to this
const STRAIN_COST := 0.025         ## per point: less damage dealt, more taken, weaker skills
const SPLITS_ABOVE := 80.0        ## health an ooze must have left to come apart
const TORCH_REACH := 14.0         ## metres a held torch lights
const TORCH_HELPS := 8.0          ## how near the bearer you see traps as well as they do
const HALF_LIGHT := 0.4           ## brighter than this eases dread, darker feeds it
const MINION_HURT := 6.0           ## any blow worth this much kills a minion outright

var id := ""
var data := {}
var weapon := {}
var faction := Faction.DENIZEN
var display_name := ""

var hp := 100.0
var max_hp := 100.0
var stamina := 100.0
var max_stamina := 100.0
var exhausted := false
var damage_mult := 1.0
var swung := false
var pinned_by: Fighter             ## Hard to Pin: the foe that last hit this Hunter                ## has swung at someone: no longer open to the Assassin's Assassinate
var hurt_mult := 1.0             ## share of incoming damage that gets through, before armour

var state := State.FREE
var state_time := 0.0
var intent := Intent.new()
var guard := Dir.TOP
var target: Fighter              ## locked opponent. Having one puts you in combat stance.
var attack: Attack
## Seconds left frozen on a blow's contact: see Feel. Everything waits, timers too.
var hitstop := 0.0
## A denizen's footing against light blows (Grit). 0 max: none, every blow staggers as ever.
var max_poise := 0.0
var poise := 0.0
var poise_quiet := 0.0
var ranged_mode := false         ## bow drawn or staff channelling: shoots, but can't block
var crouched := false
var brain: Node                  ## set by whichever brain drives this body, may be null
var specials: Array = []
var abilities: Array = []
var cooldowns := {}              ## ability id -> seconds left
var effects := {}                ## effect name -> seconds left
var escaped := false             ## ran for the entrance: safe, and out of this level for good
var pacified := false            ## resolved without killing: no longer a threat or a target
var bleed_out := BLEED_OUT
var tended := 0.0                ## 0-1, how far along someone is with stabilizing this hero
var stable := false              ## downed, but no longer dying. Needs carrying out.
var carrying: Fighter            ## a stable friend over your shoulder
var carried_by: Fighter
## Riding on the wagon: its seat, while they're aboard (JourneyLevel.climb_aboard).
var aboard: CaravanWagon
var seat_index := 0
## Held fast (MonsterMoves.hold): by whom (null for a web or chains), and how. holding: who this one holds.
var held_by: Fighter
var holding: Fighter
var hold_kind := ""
var hold_burn := 0.0
## A monster's move being wound up (MonsterMoves.MOVES), and at whom.
var move_target: Fighter
var stood := false               ## has used their last stand. Camping gives it back.
var spent := {}                  ## {class ability: how much of it is used}. Camping gives it back.
var luck_box := {}               ## where this hero's Luck is kept: their party member, handed over by the level (Luck)
var singled_out: Fighter         ## this hero's quarry, or the foe they challenged
var challenger: Fighter          ## the paladin who called this one out
var challenge_wait := 0.0        ## seconds before breaking the challenge burns again
var sneak_wait := 0.0
var war_waits := {}               ## the Fighter subclasses' every-few-seconds clocks: WarPaths.ready
var rival: Fighter               ## in a duel of honour: the only one this fighter will strike or be struck by
var master: Fighter              ## a bonded beast's Ranger (Beasts)
var beast: Fighter               ## a Master of Hounds' beast, walking with them
var horse: Fighter               ## a hero's own horse on the road (Mounts)
var mount: Fighter               ## the horse they're riding now
var ridden_by: Fighter           ## a horse's rider now
var galloping := false
var charge_run := 0.0            ## metres ridden straight on: the Lance
var charge_dir := Vector3.ZERO
var moved_recent := 0.0          ## metres in about the last second: Mounted Raider
var disease := ""               ## a disease caught (Disease.DATA), carried for the run in the party member
var oil := {}                    ## a Weapon Oil on the weapon in hand (Alchemy): {affinity, quality}, until the next hit
var elixir := {}                 ## the Elixir working (Alchemy): {id, strength, spent}, until a place is made safe
var coats := {}                  ## brewed oils and tinctures: {"main" or "body": enchantment id}, until a place is made safe
var reagent := {}                ## a Reagent at the belt (Alchemy), for the next spell that counts
var _in_swing := false           ## taking a weapon blow's own damage: no Reagent comes of it
var _magic := false              ## taking damage from magic (take_magic): past a resistance to ordinary weapons
## A Follower who fights (Followers): their entry in Run.crew.followers, shared, so Loyalty lands there. {} for anyone else.
var follower := {}
var lurking := false             ## looks like a stain on the floor. Nobody can see it, so nobody can aim at it.
var drained := 0.0               ## health a hero can't win back until they camp
var corroded := 0                ## an Elite ooze's acid on their weapon (MonsterMoves.corrode). An outfitter or a rest mends it.
var last_type := ""              ## damage type of the last thing that hurt them
var exhaustion := 0.0            ## conditions, 0-10. Camping ends exhaustion.
var dread := 0.0                 ## only leaving the dungeon ends this
var dread_meter := 0.0           ## 0-1. Fills in the dark, empties in the light; full, it adds a point of dread.
var blessing := 0                ## Devotion: Dread that still passes this hero by, in this dungeon
var holds_torch := false:        ## the torch is in this hero's off hand
	set(value):
		holds_torch = value
		if value:
			ranged_mode = false
var sprinting := false
## The weapon in hand next to the kit's: {damage, windup, block} multipliers. Catalog.hand().
var hand := {"damage": 1.0, "windup": 1.0, "block": 1.0}
## The shield on the arm: {size, capacity, recovery}, or empty. Catalog.shield_guard().
var shield := {}
var shield_guard := 0.0            ## what the raised shield can still soak
## A caster's cantrips share Y: the one loaded is cantrips[cantrip_at].
var cantrips: Array = []
var cantrip_at := 0
## A shield with the Bash quality puts a bash on X for those whose specials don't have one.
var bash := false
## What's in hand, for the Fighter's Feats: HeroKits.worn_numbers().tags.
var gear_tags := {}
var menaced: Fighter               ## Villain's Menace: the foe whose weakness this fighter found
var armor_lost := 0.0              ## Armor-Piercing Thrusts taken
var temp_hp := 0.0                 ## Unstoppable: health over your own
## The Paladin's Fighting Style: a flat bonus on melee blows, and whether they protect friends.
var style_damage := 0.0
var protects := false
var protect_wait := 0.0
## Mana: the pool's dice, and how many are spent. Corrupt and Burned dice are in `spent`. See Spells.
var mana_dice := 0
var mana_sides := 4
var mana_tapped := 0
var calm := 0.0                    ## seconds no foe has been aware of this hero
var calm_check := 0.0
var rng := RandomNumberGenerator.new()
var concentrating := ""            ## the Concentration spell held
var focus_effect := ""
var focus_on: Array[Fighter] = []
var seared := 0                    ## Searing Smite's Mana Roll, for the hit it waits for
var bonded_to: Fighter             ## Warding Bond: who takes what this hero takes
var commanded_by: Fighter          ## Command, Flee: who it runs from
var sacred_wait := 0.0             ## Sacred Strike: seconds until it can burn again
var spirit_roll := 0               ## Guardian Spirits: its Mana Roll
var spirit_waits := {}             ## Guardian Spirits: foe -> seconds before it burns them again
## The Rogue: the pack its kit buttons come out of, and what an Exploit left behind. See Exploits.
var pack: Backpack
var thrown_daggers := 0            ## Throw Dagger: found again once the node is secured
var thrown_items: Array[Dictionary] = []  ## Throw: weapons out of hand, found again once the node is secured
var body_weapon := {}              ## the body's own weapon: a Ranged weapon in hand changes its shots
var feint_die := 0                 ## Feint: the die waiting for the next blow
var weakness := 0.0                ## Expose Weakness: what the next friend's hit adds
var weakness_from: Fighter
var uncanny_wait := 0.0            ## Uncanny Dodge: seconds until it can halve a blow again
## The Ranger: Archery on shots, Two-Weapon Fighting's off-hand die on every second light blow.
var shot_mult := 1.0
var twin_damage := 0.0
var _quarry_touch := 0.0           ## Supernatural Defense: just hurt by this hero's quarry
## The Wizard: Ward's Mana Roll, Mirror Self's copies left, and whether Quickening was on.
var ward_roll := 0
var mirrors := 0
var _was_quick := false
var _pure := false                 ## the damage being taken ignores armour and resistance
var _blasted := false              ## the damage being taken is a burst
var _landed := false               ## the last swing hit someone
var _rain_struck := {}             ## Rain of Steel: foe -> seconds until it can be struck again
var _shield_rest := 0.0

var rig: Rig
## Online, on a guest's machine: a copy of the host's fighter, showing only what the host sends.
var puppet := false
var net_id := -1
var net_to := Vector3.INF
var net_yaw := 0.0
## A puppet has no brain: how wary the host's brain was, for the HUD.
var net_mood := 0
var net_awareness := 0.0
var lantern: OmniLight3D
## A faint, cold glow round every hero, so the ground at their feet can be made out with no light at all.
## Only for the players' eyes: it isn't light in the rules, so brightness() and stealth ignore it.
var glow: OmniLight3D
const GLOW_REACH := 5.0
const GLOW_ENERGY := 0.9
## Whether this hero owns a lantern: set from their pack by the level.
var carries_lantern := true

var _stagger_length := 0.0
var _casting := ""
var _dodge_dir := Vector3.ZERO
var _regen_wait := 0.0
var _buffer := ""
var _buffer_time := 0.0
var _buffer_index := 0
var _chain := 0
var _plain_blow := -1.0  ## a blow's own damage, when a rule has it drop the foe outright: for the number shown
var _step_distance := 0.0
var wish_dir := Vector3.ZERO     ## where they meant to go this tick, before anything stopped them
var _fall_top := NAN            ## the highest point of the fall now under way
var _airborne := 0.0
var _wound_tick := 0.0
var _solid_blow := false         ## the damage being taken is from a heavy, or an ambush
var _prey: Fighter               ## the fallen hero this blow is meant to finish


static func spawn(p_id: String, p_data: Dictionary, p_faction: Faction) -> Fighter:
	var f := Fighter.new()
	f.id = p_id
	f.name = p_id.to_pascal_case()
	f.data = p_data
	f.faction = p_faction
	f.display_name = p_data.name
	f.weapon = Weapons.DATA[p_data.weapon]
	if p_data.has("attack_type"):
		f.weapon = f.weapon.merged({"type": p_data.attack_type})
	f.body_weapon = f.weapon
	f.max_hp = p_data.hp
	f.hp = f.max_hp
	f.max_stamina = p_data.stamina
	f.stamina = f.max_stamina
	f.damage_mult = p_data.get("damage", 1.0)
	f.put_on({"hand": p_data.get("hand", f.hand), "shield": p_data.get("shield", {}), "bash": p_data.get("bash", false),
		"tags": p_data.get("tags", {}), "style_damage": p_data.get("style_damage", 0.0), "protects": p_data.get("protects", false),
		"shot_mult": p_data.get("shot_mult", 1.0), "twin_damage": p_data.get("twin_damage", 0.0)})  # armor is read from data
	var mana: Array = p_data.get("mana", [])
	if not mana.is_empty():
		f.mana_dice = int(mana[0])
		f.mana_sides = int(mana[1])
	f.rng.randomize()
	f.specials = p_data.get("specials", [])
	f.abilities = p_data.get("abilities", [])
	f.cantrips = p_data.get("cantrips", [])
	Grit.ready(f)
	return f


func _ready() -> void:
	add_to_group("fighters")
	Net.register_fighter(self)
	collision_layer = 4
	collision_mask = 1
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.34
	capsule.height = 1.7
	shape.shape = capsule
	shape.position.y = 0.86
	add_child(shape)
	rig = CreatureRig.new() if data.look.has("form") else Rig.new()
	rig.setup(data.look, data.weapon)
	add_child(rig)
	if faction == Faction.PARTY:
		lantern = OmniLight3D.new()
		lantern.light_color = Color("ffb469")
		lantern.omni_range = 9.0
		lantern.light_energy = 1.5
		lantern.shadow_enabled = true
		lantern.position = Vector3(-0.35, 2.1, -0.7)
		Graphics.dress_light(lantern)
		add_child(lantern)
		glow = OmniLight3D.new()
		glow.light_color = Color("9fb0c8")
		glow.omni_range = GLOW_REACH
		glow.omni_attenuation = 1.2
		glow.light_energy = GLOW_ENERGY
		glow.light_specular = 0.0
		glow.shadow_enabled = false
		glow.position = Vector3(0, 1.2, 0)
		add_child(glow)


func _physics_process(delta: float) -> void:
	if puppet:
		_follow_the_host(delta)
		return
	if hitstop > 0.0:
		hitstop -= delta
		return
	if is_instance_valid(ridden_by):
		Mounts.carry(self)  # under its rider
		_tick_timers(delta)
		rig.pose(self, delta)
		return
	_tick_timers(delta)
	MonsterMoves.tick_hold(self, delta)
	Heritage.tick(self, delta)  # Regeneration, Horn Charge
	Luck.tick(self)  # the Fortitudes' Luck
	Grapple.tick(self, delta)  # dragging what they hold, Hand-to-Hand's grip
	state_time += delta
	if is_up():
		_read_intent()
	match state:
		State.WINDUP:
			if state_time >= attack.windup:
				_resolve_attack()
		State.RECOVER:
			if state_time >= attack.recover:
				_chain = 0
				_enter(State.FREE)
		State.PARRY:
			if state_time >= 0.34:
				_enter(State.FREE)
		State.CAST:
			if state_time >= _cast_time():
				_enter(State.FREE)
				if MonsterMoves.MOVES.has(_casting):
					MonsterMoves.fire(self, _casting, move_target)
				else:
					AbilityRunner.fire(self, _casting)
		State.DODGE:
			if state_time >= DODGE_TIME:
				_enter(State.FREE)
		State.STAGGER:
			if state_time >= _stagger_length:
				_enter(State.FREE)
		State.DOWNED:
			if not stable:
				bleed_out -= delta * RoguePaths.tended(self) * Talents.bleed(self)  # Vivisection, Durable
			if bleed_out <= 0.0:
				_die()
	_consume_buffer()
	_move(delta)
	_update_lantern(delta)
	rig.pose(self, delta)
	intent.clear()


## A puppet glides to where the host last had it. Everything else arrives as it is.
func _follow_the_host(delta: float) -> void:
	state_time += delta
	if net_to != Vector3.INF:
		var k := 1.0 - exp(-14.0 * delta)
		global_position = net_to if global_position.distance_to(net_to) > 4.0 else global_position.lerp(net_to, k)
		rotation.y = lerp_angle(rotation.y, net_yaw, k)
	_update_lantern(delta)
	rig.pose(self, delta)
	intent.clear()


# --- Queries ---

func is_up() -> bool:
	return not escaped and state != State.DOWNED and state != State.DEAD


## Exhaustion from Injuries: rest can't take a hero below it. Only Recovery in town clears it.
func lasting() -> float:
	return Run.lasting(data)


## How worn down this fighter is, 0 to MAX_STRAIN.
func strain() -> float:
	return minf(maxf(exhaustion - Talents.shrugged_exhaustion(self), 0.0) + dread, MAX_STRAIN)  # Horizon Walker


## 1 when fresh. Damage dealt and every skill scale with it.
func vigour() -> float:
	return 1.0 - strain() * STRAIN_COST


## Downed, still in this level, and not on somebody's shoulder.
## A Ranger's bonded beast, not a hero: it has no seat, no pack, no Dread, and nobody carries it.
func is_beast() -> bool:
	return master != null


## A Follower walking with the party or holding the Checkpoint: on its side, carried like a hero, but no
## seat, no pack and no Dread.
func is_follower() -> bool:
	return not follower.is_empty()


func needs_help() -> bool:
	return state == State.DOWNED and not escaped and carried_by == null


## A dead hero lying where they fell. Carried out, the healer in town can raise them; left, they're lost.
func body_left() -> bool:
	return state == State.DEAD and faction == Faction.PARTY and visible and not escaped and carried_by == null and not is_beast() and not is_follower()


## Someone can be lifted onto a shoulder: the stable fallen, and the dead.
func carriable() -> bool:
	return not is_beast() and ((needs_help() and stable) or body_left())


func in_stance() -> bool:
	return is_up() and is_instance_valid(target) and target.is_up()


func is_hostile_to(other: Fighter) -> bool:
	if lurking or other.lurking or (rival and rival != other) or (other.rival and other.rival != self):
		return false
	return other.faction != faction and not pacified and not other.pacified


func has_effect(effect: String) -> bool:
	return effects.get(effect, 0.0) > 0.0


func is_unaware() -> bool:
	return has_effect("sleep") or (brain != null and brain.has_method("is_unaware") and brain.is_unaware())


func forward() -> Vector3:
	return -global_transform.basis.z


func chest() -> Vector3:
	return global_position + Vector3.UP * minf(0.75 if crouched else 1.25, 1.45 * float(data.look.scale))


## Feet to head, for anything that flies.
func body_line() -> Array[Vector3]:
	return [global_position + Vector3.UP * 0.3,
		global_position + Vector3.UP * (1.1 if crouched else 1.7) * float(data.look.scale)]


func _cast_time() -> float:
	if MonsterMoves.MOVES.has(_casting):
		return float(MonsterMoves.MOVES[_casting].cast)
	var quick := _casting == "second_wind" and feature("battle_stamina") > 0.0
	var medic := _casting == "first_aid" and (feature("field_medic") > 0.0 or Talents.has(self, "field_medic"))  # Field Medic
	if has_effect("song_casting") and Spells.known(_casting):
		return 0.05  # the Bladesinger's Extra Attack
	if _casting == "drink":
		return Alchemy.next_use(self)  # a vial's two seconds, a troche's one, a syringe's moment
	return float(Abilities.DATA[_casting].get("cast", 0.3)) * (ClassFeatures.QUICK_WIND if quick else 1.0) * (RoguePaths.MEDIC_CAST if medic else 1.0)


func casting() -> String:
	return _casting


## A monster winds up one of its moves (MonsterMoves): you can see it coming, and a stagger spoils it.
func monster_cast(id: String, at: Fighter) -> void:
	if Grapple.grappled(self):
		return  # held by a hero: only struggling
	_casting = id
	move_target = at
	cooldowns[id] = float(MonsterMoves.MOVES[id].cooldown)
	if at:
		intent.face = at.global_position - global_position
	_enter(State.CAST)
	if id in ["quake", "penance", "snuff"]:
		Events.say("%s: %s" % [display_name, MonsterMoves.MOVES[id].name], Lexicon.COLOR.nemesis)


## Slips back out of reach after swinging: a free dodge (the goblins' Slippery).
func slip_away(from: Vector3) -> void:
	if state != State.FREE or has_effect("grabbed") or has_effect("rooted"):
		return
	var away := global_position - from
	away.y = 0.0
	_dodge_dir = away.normalized() if away.length() > 0.05 else -forward()
	_enter(State.DODGE)


## Falls where it stands, past getting up: the Hollow King's court when he's put down.
func collapse() -> void:
	if state != State.DEAD:
		_die()


func time_to_impact() -> float:
	return attack.windup - state_time if state == State.WINDUP else INF


func flat_distance(other: Fighter) -> float:
	var d := other.global_position - global_position
	d.y = 0.0
	return d.length()


func can_see(point: Vector3) -> bool:
	var query := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 1.5, point, 1)
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()


## 0 = a shadow, 1 = standing under a torch or holding one. Denizens use this to spot you.
func visibility() -> float:
	if Nemeses.in_halo(self):
		return 1.0  # the Fallen Saint's Halo: nobody in it can hide
	if has_effect("vanish") or has_effect("smoked"):
		return 0.0
	var hidden := 0.45 if has_effect("camouflage") else 1.0
	if holds_torch or has_effect("daylight"):
		return clampf(hidden, 0.08, 1.0)  # a torch can't be hooded: no hiding with one, nor with daylight
	if Spells.shrouded(self):
		return 0.08  # Starless Shroud
	var light := maxf(0.3, _other_light())
	if lit_lantern() and not crouched:
		light = maxf(light, 0.75)
	if Enchants.glow(self) > 0.0:
		light = maxf(light, 0.75)  # a Sunlit blade, unhooded
	light *= Enchants.shade(self, light)  # Shadow-Woven, the Cloak of Shadows
	if crouched:
		light *= 0.5 * (feature("supreme_sneak") if feature("supreme_sneak") > 0.0 else 1.0)  # the Thief's Supreme Sneak
	return clampf(light * hidden, 0.08, 1.0)


## How well lit this hero is, 0 to 1, whether or not anyone could see them. Dread follows this.
func brightness() -> float:
	if holds_torch or has_effect("daylight"):
		return 1.0
	var own := 0.0
	if lit_lantern():
		own = (0.2 if crouched else 0.55) * Nemeses.light_share(self)  # the Lantern-Eater
	own = maxf(own, Enchants.glow(self))  # a Sunlit blade
	return maxf(own, _other_light())


## Wall torches, and one in a friend's hand.
func _other_light() -> float:
	var light := 0.0
	var here := global_position + Vector3.UP
	for torch: Torch in get_tree().get_nodes_in_group("torches"):
		if torch.lit:
			light = maxf(light, 1.0 - torch.global_position.distance_to(here) / 8.0)
	for other: Fighter in get_tree().get_nodes_in_group("fighters"):
		if other.holds_torch and other != self:
			light = maxf(light, 1.0 - flat_distance(other) / (TORCH_REACH * Nemeses.light_share(other)))
		if other.data.get("halo", false) and other.is_up():
			light = maxf(light, 1.0 - flat_distance(other) / Nemeses.HALO_REACH)  # the Fallen Saint's Halo
		if other != self and Enchants.glow(other) > 0.0:
			light = maxf(light, 1.0 - flat_distance(other) / Enchants.SUNLIT_REACH)  # a friend's Sunlit blade
		if other.has_effect("daylight") and other != self:
			light = maxf(light, 1.0 - flat_distance(other) / Spells.DIVINE.searing_daylight.range * 0.6)
	return light


## What this hero has to see by.
func sees_by() -> Run.Light:
	if Run.light != Run.Light.TORCH or holds_torch:
		return Run.light
	var near := get_tree().get_nodes_in_group("fighters").any(func(f: Fighter) -> bool:
		return f.holds_torch and flat_distance(f) < TORCH_HELPS)
	return Run.Light.TORCH if near else Run.Light.DARK


## fill: what a second of pitch darkness adds to the meter. ease: what a second of full light takes off.
func add_dread_meter(amount: float) -> void:
	if is_beast() or is_follower():
		return
	if amount > 0.0 and Spells.hearthguarded(self):
		amount *= Spells.HEARTH_DREAD  # Hearthguard
	if amount > 0.0 and feature("steel_will") > 0.0:
		amount *= RangerPaths.STEEL_WILL  # Steel Will
	if amount > 0.0:
		amount *= Talents.resilient(self, "dread")  # Resilience of the mind
	dread_meter += amount
	while dread_meter >= 1.0:
		dread_meter -= 1.0
		if blessing > 0:
			blessing -= 1
			Events.say("The Temple's blessing holds: the dark passes %s by%s" % [display_name, "" if blessing > 0 else ", and the blessing is spent"], Color("e8d9a0"))
			continue
		dread = minf(dread + 1.0, MAX_STRAIN)
		Events.say("The dark gets to %s. Dread %d" % [display_name, int(dread)], Color("b98ad9"))


func feel_the_dark(delta: float, fill: float, ease_off: float) -> void:
	var light := maxf(brightness(), HALF_LIGHT if feature("lantern_star") > 0.0 else 0.0)  # the Lantern
	light = Heritage.light_for_dread(self, light)  # Heightened Senses
	if light >= HALF_LIGHT:
		dread_meter = maxf(dread_meter - ease_off * delta * (light - HALF_LIGHT) / (1.0 - HALF_LIGHT), 0.0)
		return
	add_dread_meter(fill * delta * (HALF_LIGHT - light) / HALF_LIGHT * Heritage.dark_fill(self))  # Darkvision


func can_shoot() -> bool:
	return weapon.has("ranged") and not hand_on_torch() and Ammo.has_shot(self)


## The torch fills a hand, unless a Prehensile Tail holds it.
func hand_on_torch() -> bool:
	return holds_torch and not Heritage.tail_holds_torch(self)


## How strong this class feature is, 0 without it.
func feature(id: String) -> float:
	return float(data.get("features", {}).get(id, 0.0))


func use_up(id: String, amount: float) -> void:
	spent[id] = float(spent.get(id, 0.0)) + amount


## Some things take two hands, and a torch fills one.
func hands_free_for(ability: String) -> bool:
	return not hand_on_torch() or not ability in weapon.one_handed.lost


## Where a shot or throw goes: the locked target, else the crosshair, else straight ahead.
func aim_direction() -> Vector3:
	if is_instance_valid(target):
		return chest().direction_to(target.chest())
	if intent.aim != Vector3.INF:
		return chest().direction_to(intent.aim)
	return forward()


func make_noise(radius: float) -> void:
	Events.noise.emit(global_position, radius * (0.35 if has_effect("hushed") else 1.0) * Materials.noise(self) * Enchants.noise(self), self)


func cooldown_left(ability: String) -> float:
	return cooldowns.get(ability, 0.0)


# --- Driving ---

func _read_intent() -> void:
	if carrying and (intent.light or intent.heavy or intent.dodge or intent.special >= 0 or intent.ability >= 0):
		put_down()  # you need your hands
	# In a crawlway (Terrain.crawl) there's no standing up.
	var crawling := has_effect("crawling")
	crouched = (intent.crouch or crawling) and state in [State.FREE, State.CAST] and (crawling or (not in_stance() and not intent.sprint))
	if intent.guard >= 0 and state != State.STAGGER and state != State.WINDUP:
		guard = intent.guard
	if intent.shield and can_raise_shield():
		add_effect("shield_up", 0.12)
	elif not intent.shield and has_effect("shield_up"):
		lower_shield(SHIELD_REST)
	if intent.dodge:
		_buffer_action("dodge")
	if intent.heavy:
		if not _try_parry():
			_buffer_action("heavy")
	elif intent.light:
		_buffer_action("light")
	if intent.cantrip >= 0 and not cantrips.is_empty():
		cantrip_at = intent.cantrip % cantrips.size()
	if intent.special >= 0:
		_buffer_action("special", intent.special)
	if intent.ability >= 0:
		_buffer_action("ability", intent.ability)


func _buffer_action(action: String, index := 0) -> void:
	_buffer = action
	_buffer_index = index
	_buffer_time = BUFFER_TIME


func _consume_buffer() -> void:
	if _buffer.is_empty() or not is_up() or has_effect("sleep"):
		return
	var chaining := state == State.RECOVER and state_time >= attack.recover * CHAIN_AT
	if state != State.FREE and not chaining:
		return
	var action := _buffer
	if chaining and _chain >= _longest_chain() and action in ["light", "heavy"]:
		return
	if action in ["light", "heavy"] and not is_on_floor() and not ranged_mode:
		if _airborne > Falls.AIRBORNE:
			_buffer = ""
			add_effect("plunging", 3.0)  # swung in the air: it lands as a plunge
		return  # a moment off a step: wait and see if it's a fall
	_buffer = ""
	if has_effect("shield_up"):
		lower_shield(SHIELD_REST)
	match action:
		"light", "heavy":
			begin_attack(action == "heavy")
		"dodge":
			_begin_dodge()
		"special":
			var list := special_list()
			if _buffer_index < list.size():
				use_ability(list[_buffer_index])
		"ability":
			if _buffer_index < abilities.size():
				use_ability(abilities[_buffer_index])


func begin_attack(heavy: bool) -> void:
	if has_effect("shell"):
		return  # pulled in: no swinging
	if Grapple.grappled(self) or Grapple.hands_full(self):
		return  # held, it can only struggle; holding, no two-handed swing
	_prey = null
	if ranged_mode and not in_stance():
		guard = Dir.TOP
	elif not in_stance() and faction == Faction.PARTY:
		# Unlocked flurries alternate sides so mashing still looks like swordplay.
		guard = Dir.RIGHT if _chain % 2 == 0 else Dir.LEFT
	# Exhausted fighters can only manage slow, weak lights.
	var really_heavy := heavy and not exhausted
	var next := Attack.from_shot(weapon, guard, really_heavy) if ranged_mode else Attack.from_weapon(weapon, guard, really_heavy, hand)
	var numbers: Dictionary = weapon.ranged if ranged_mode else weapon
	if really_heavy:
		next.stagger = maxf(next.stagger, float(data.get("heavy_stagger", 0.0)))
	if exhausted:
		next.windup *= 1.35
		next.damage *= 0.7
	_spend((numbers.heavy if really_heavy else numbers.light).stamina)
	_chain += 1
	if _chain > 1 and not really_heavy:
		next.windup *= 0.88
	if twin_damage > 0.0 and not really_heavy and not ranged_mode and _chain % 2 == 0:
		next.damage += twin_damage * Talents.twin(self)  # Two-Weapon Fighting: the off hand's blow; Dual Wielder
	if _chain > MAX_CHAIN:
		next.windup *= 0.9  # Multi-Attack, Rain of Blows: the extra swings come quicker...
		if _chain > MAX_CHAIN + int(feature("multi_attack")):
			next.damage *= pow(Feats.RAIN_FALLS, _chain - MAX_CHAIN - int(feature("multi_attack")))  # ...and Rain of Blows tires
	if really_heavy and has_feat("tide_of_iron"):
		next.knockback = maxf(next.knockback, Feats.TIDE_PUSH)
	next.knockback = maxf(next.knockback, float(data.get("push", 0.0)))  # the Stone Warden's Slam
	next.damage *= MonsterMoves.led(self)  # a leader standing: ATK +1
	next.damage = Mounts.blow(self, next.damage, ranged_mode)  # from the saddle; the Lance
	if has_effect("follow_through") and not ranged_mode:
		effects.erase("follow_through")
		next.windup *= Talents.FOLLOW_THROUGH  # Heavy Weapon Mastery, after a critical
	if not ranged_mode:
		next.damage *= MonsterMoves.corroded_share(self)
	if data.get("vow", false) and brain is EnemyBrain and target != null and target == (brain as EnemyBrain).sworn:
		next.windup *= Nemeses.VOW_QUICK  # the Fallen Saint, on the one it's sworn against
	if has_effect("riposte") and not ranged_mode:
		effects.erase("riposte")
		next.damage += feature("superiority")
		next.windup *= Feats.RIPOSTE_QUICK
	_start(next)


## Light chains: three swings, one more with Multi-Attack, and on while they land with Rain of Blows.
func _longest_chain() -> int:
	var longest := MAX_CHAIN + int(feature("multi_attack"))
	if _landed and has_feat("rain_of_blows"):
		longest = Feats.RAIN_LONGEST
	return longest


## Knows this Feat, and has the gear in hand for it.
func has_feat(id: String) -> bool:
	return id in data.get("feats", []) and Feats.ready(id, gear_tags)


## What X and Y do: the specials, after a shield's bash if it has one and they don't, with the
## loaded cantrip on Y.
func special_list() -> Array:
	var out: Array = specials
	if bash and not "shield_bash" in specials and not "shield_bash" in abilities:
		out = ["shield_bash"] + (specials.slice(1) if not specials.is_empty() and String(specials[0]).is_empty() else specials)
	if not cantrips.is_empty():
		out = out.slice(0, 1) + [loaded_cantrip()] + out.slice(1)
	return out


## The cantrip on Y, or "" for a hero with none.
func loaded_cantrip() -> String:
	return "" if cantrips.is_empty() else String(cantrips[cantrip_at % cantrips.size()])


## Has this on X, Y or the bar, or among the cantrips Y cycles through.
func has_move(id: String) -> bool:
	if id in Spells.CHANNELS and "channel_divinity" in abilities:
		return id == "destroy_the_profane" or id in data.get("channels", [])
	return not id.is_empty() and (id in abilities or id in special_list() or id in cantrips)


## An overhead blow at someone lying down. It takes a moment, so they may yet crawl out of reach.
func finish_off(victim: Fighter) -> void:
	guard = Dir.TOP
	begin_attack(true)
	_prey = victim


func use_ability(ability: String) -> bool:
	if ability.is_empty():
		return false  # a button left empty
	if has_effect("shell") and ability != "shell":
		return false  # pulled in: only coming out
	if Grapple.grappled(self):
		return false  # held by a hero: only struggling
	if ability in Thrown.READY and not can_shoot():
		if brain is AllyBrain and not brain.active:
			Events.say("Nothing in hand to shoot with")
		return false
	if not hands_free_for(ability):
		if brain is AllyBrain and not brain.active:
			Events.say("That takes both hands. Hold [%s] to douse the torch" % Controls.label("light_swap"))
		return false
	var spec: Dictionary = Abilities.DATA[ability]
	var quick := ArcanePaths.quick_cantrip(self, ability)  # the Bladesinger's Extra Attack
	if cooldown_left(ability) > 0.0 and not quick:
		return false
	if Feats.known(ability) and not Feats.ready(ability, gear_tags):
		if brain is AllyBrain and not brain.active:
			Events.say(Feats.refusal(ability))
		return false
	if not ClassFeatures.has_left(self, ability):
		if brain is AllyBrain and not brain.active:
			Events.say("%s is spent until you camp" % spec.name)
		return false
	if ability == "aegis_bash" and not gear_tags.get("shield", false):
		if brain is AllyBrain and not brain.active:
			Events.say("Shield Bash needs a shield")
		return false
	if not Spells.affordable(self, ability):
		if brain is AllyBrain and not brain.active:
			Events.say("Not enough mana for %s" % spec.name)
		return false
	if spec.stamina > 0.0 and (exhausted or stamina < spec.stamina * 0.5):
		return false
	_spend(spec.stamina)
	cooldowns[ability] = spec.cooldown / vigour()
	if ability == "second_wind" and feature("battle_stamina") > 0.0:
		cooldowns[ability] *= 0.75  # Battle Stamina
	if spec.has("attack"):
		var block: Dictionary = spec.attack.duplicate()
		block["name"] = spec.name
		var move := Attack.from_special(block, guard)
		move.feat = ability
		move.damage += feature("superiority") * float(block.get("sup", 0.0))
		if move.type.is_empty():
			move.type = Weapons.type_for(weapon, move.dir)
		_start(move)
	else:
		_casting = ability
		_enter(State.CAST)
	return true


func _start(next: Attack) -> void:
	attack = next
	swung = true
	Heritage.swung(self)  # Infernal Wrath, Patient Hunter
	if hand_on_torch() and not Heritage.one_hands_heavy(self):  # Giant Stock
		attack.damage *= float(weapon.one_handed.damage)
	if not attack.ranged:
		attack.reach += Heritage.reach(self)  # Long Limbs
	attack.damage *= damage_mult * vigour() * (Omens.FRENZY_DAMAGE if has_effect("frenzied") else 1.0)
	if has_effect("blessed"):
		attack.damage *= Spells.BLESS_DAMAGE
	if String(data.get("race", "")) in Spells.UNHOLY and Spells.in_daylight(self):
		attack.damage *= Spells.SOFTER  # Searing Daylight
	if has_effect("dropped"):
		attack.damage *= Spells.DROPPED
	if has_effect("blinded"):
		attack.damage *= 0.5  # Throw Grit
	if has_effect("poison"):
		attack.damage *= Alchemy.POISONED  # Poisoned: disadvantage on everything
	if has_effect("cheap_shot"):
		effects.erase("cheap_shot")
		attack.damage *= 0.5  # Cheap Shot: the next blow
	if has_effect("muddled"):
		attack.windup *= Spells.MUDDLED  # Hushing Word
		attack.recover *= Spells.MUDDLED
	if has_effect("quickened"):
		attack.windup *= Spells.QUICK
		attack.recover *= Spells.QUICK
	attack.damage *= Weapons.roll(rng)  # every blow lands somewhere about its usual weight
	if attack.ranged:
		attack.damage *= shot_mult  # the Ranger's Archery
		attack.damage += float(gear_tags.get("shot_bonus", 0.0)) * vigour()  # Balanced, the Bracers of the Archer
	else:
		attack.damage *= float(hand.damage)
		attack.windup *= float(hand.windup)
		attack.damage += style_damage * vigour()  # the Paladin's Duelling or Great Weapon Fighting
	effects.erase("sanctuary")
	if has_effect("surging"):
		attack.windup *= Feats.SURGE_QUICK
	effects.erase("vanish")
	_enter(State.WINDUP)
	Sfx.play("swing_heavy" if attack.heavy else "swing", self, -16.0)


func _begin_dodge() -> void:
	Grapple.let_go(self)  # a dodge lets go of whatever this hero holds
	if has_effect("grabbed"):
		MonsterMoves.struggle(self)  # held: a dodge is a wriggle
		return
	if has_effect("hobbled") or has_effect("rooted"):
		return
	var free := exhausted and Heritage.quick_escape(self)  # Quick Escape: a dodge with no breath left
	if exhausted and not free:
		return
	add_effect("dodged", MonsterMoves.DODGE_GRACE)
	Sfx.play("dodge", self, -14.0)
	_dodge_dir = intent.move.normalized() if intent.move.length() > 0.2 else -forward()
	if RangerPaths.escapes_horde(self):
		add_effect("escaping", DODGE_TIME)  # Escape the Horde
	if RoguePaths.skirmish(self, _dodge_dir):
		add_effect("skirmishing", DODGE_TIME)  # Skirmisher: free, and further
	elif not free:
		_spend(DODGE_COST)
	_chain = 0
	if has_effect("glowing"):
		add_effect("slipped", Spells.GLOW)
	if feature("pursuing") > 0.0 and ClassFeatures.has_mark(self) \
			and _dodge_dir.dot(global_position.direction_to(singled_out.global_position)) > 0.6:
		add_effect("pursuing", DODGE_TIME)  # Pursuing Step
	_enter(State.DODGE)


func _try_parry() -> bool:
	if has_effect("blinded") or has_effect("unparrying") or ranged_mode or not in_stance() or not (state == State.FREE or state == State.RECOVER):
		return false
	for other: Fighter in get_tree().get_nodes_in_group("fighters"):
		if not other.is_hostile_to(self) or other.state != State.WINDUP or other.attack.unblockable:
			continue
		if other.time_to_impact() <= PARRY_WINDOW * Talents.parry_window(self) and guards_against(other, other.attack.dir) \
				and flat_distance(other) <= other.attack.reach + 0.8:
			_enter(State.PARRY)
			return true
	return false


# --- Hitting and being hit ---

func _resolve_attack() -> void:
	var aimed_at: Fighter = target if is_instance_valid(target) else null
	_land_attack()
	ClassFeatures.answer_for(self, aimed_at)


func _land_attack() -> void:
	var swing := attack
	_enter(State.RECOVER)
	if swing.ranged:
		make_noise(swing.shot.noise)
		Projectile.loose(self, swing)
		if not swing.shot.get("magic", false):
			Ammo.spend(self)  # an arrow, a bolt, a bullet gone from the case
		return
	make_noise(7.0)
	if _prey:
		if is_instance_valid(_prey) and _prey.needs_help() and flat_distance(_prey) <= swing.reach:
			Sfx.play("hit", _prey)
			_prey.rig.flash()
			_prey._die()
		_prey = null
		return
	if swing.wide and _clangs_on_wall(swing):
		swing.damage *= 0.4
		swing.recover += 0.45
		swing.max_targets = 1
		Sfx.play("block", self)
	_landed = false
	for victim in victims_of(swing):
		var result := victim.receive_attack(self, swing)
		Events.hit_resolved.emit(self, victim, result, victim.chest())
		Luck.blow_result(self, result)  # turned aside: Luck
		if result == Result.HIT:
			_landed = true
			if swing.feat:
				Feats.on_hit(self, victim, swing)
			WarPaths.landed(self, victim)
			Domains.landed(self, victim, swing)  # War Priest
			ArcanePaths.landed(self, swing)  # Extra Attack
			Spells.on_hit(self, victim, swing)
			Exploits.on_hit(self, victim, swing)
			effects.erase("guidance")
		if result == Result.PARRIED:
			stagger(PARRY_STAGGER)
			return
		if result == Result.BLOCKED:
			swing.recover += 0.12
			return  # a solid block stops the whole sweep


## Who a melee swing would hit from here, in order. `extra` reaches further, for looking ahead.
func victims_of(swing: Attack, extra := 0.0) -> Array[Fighter]:
	var out: Array[Fighter] = []
	for other: Fighter in get_tree().get_nodes_in_group("fighters"):
		if other == self or not other.is_up():
			continue
		if other.faction == faction and not FriendlyFire.between(self, other):
			continue
		if other.pacified and other != target or other.lurking or rival and rival != other:
			continue
		var friend := other.faction == faction
		var reach := swing.reach + extra + (0.0 if friend else 0.3)
		var arc := swing.arc * (FriendlyFire.FRIEND_ARC if friend else 1.0)
		if flat_distance(other) <= reach and (swing.arc >= 360.0 or _faces(other, arc)) \
				and can_see(other.chest()):
			out.append(other)
	# A friend standing in the way first, then the target, then whoever is nearest.
	var rank := func(other: Fighter) -> float:
		return -2.0 if _in_the_way(other) else (-1.0 if other == target else flat_distance(other))
	out.sort_custom(func(a: Fighter, b: Fighter) -> bool: return rank.call(a) < rank.call(b))
	return out.slice(0, swing.max_targets)


## A friend squarely between you and your target takes the blow meant for them.
func _in_the_way(friend: Fighter) -> bool:
	if not FriendlyFire.between(self, friend) or not is_instance_valid(target):
		return false
	var line := target.global_position - global_position
	line.y = 0.0
	var to := friend.global_position - global_position
	to.y = 0.0
	var along := to.dot(line.normalized())
	return along > 0.0 and along < line.length() and (to - line.normalized() * along).length() < 0.4


func _clangs_on_wall(swing: Attack) -> bool:
	if swing.arc >= 360.0:
		return false
	var side := global_transform.basis.x * (-1.0 if swing.dir == Dir.LEFT else 1.0)
	var query := PhysicsRayQueryParameters3D.create(chest(), chest() + side * float(weapon.side_space), 1)
	return not get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func receive_attack(source: Fighter, swing: Attack) -> Result:
	_plain_blow = -1.0
	if not is_up():
		return Result.MISS
	var true_strike := Domains.true_strike(source, self, swing)  # Guided Strike: past every defence
	if state == State.DODGE and (state_time >= IFRAMES.x and state_time <= IFRAMES.y or has_effect("escaping") or Alchemy.untouchable(self)) and not swing.seeking \
			and not true_strike and not (swing.ranged and has_effect("sought")):
		return Result.DODGED
	if state == State.DODGE and is_hostile_to(source) and not true_strike and Exploits.slips(self):
		return Result.DODGED  # Slip Away
	var under := Mounts.takes_blow(self, source)
	if under:
		return under.receive_attack(source, swing)  # from in front or behind, the horse is in the way
	var guard := WarPaths.interposer(self, source)
	if guard:
		WarPaths.interpose(guard, source, swing)  # the Guardian steps in
		return Result.BLOCKED
	var caught_unaware := is_unaware() and not Enchants.watchful(self)  # the Helm of the Watch
	var blind := has_effect("blinded")  # Throw Grit: no parrying, no blocking
	attacked_by.emit(source)
	var part := FriendlyFire.share(source, self)
	var matches := guards_against(source, swing.dir)
	var guided := has_effect("guided") and is_hostile_to(source)  # Guiding Bolt: the next blow can't be parried
	if guided:
		effects.erase("guided")
	if state == State.PARRY and matches and not swing.unblockable and not swing.sure and not guided and not blind and not true_strike and not has_effect("unparrying") \
			and not source.has_effect("feinting") and not source.has_effect("guidance") and is_hostile_to(source):
		stamina = minf(stamina + 20.0, max_stamina)
		if has_feat("riposte") or Oaths.riposte(self):
			add_effect("riposte", Feats.RIPOSTE_FOR)
		if feature("agile_parry") > 0.0 and gear_tags.get("kensei", false):
			add_effect("agile_parry", Spells.TURN)
		Sfx.play("parry", self, -4.0)
		make_noise(13.0)
		return Result.PARRIED
	if not caught_unaware and not blind and not true_strike and shield_covers(source, swing):
		_reaped(source, swing, part)
		WarPaths.through_guard(source, self, swing, part)
		return _shield_takes(source, swing, part)
	if not caught_unaware and not blind and not true_strike and _can_block(source, swing, matches):
		_spend(swing.damage * part * 0.8 * float(weapon.block_cost) * float(hand.block) * (float(weapon.one_handed.block_cost) if hand_on_torch() else 1.0))
		Sfx.play("block_steel", self)
		make_noise(12.0)
		if exhausted:
			take_damage(swing.damage * part * 0.5, source, swing.type)
			stagger(1.0)
			if not Talents.keeps_focus(self):
				Spells.lose_focus(self)  # War Caster keeps it
			return Result.GUARD_BROKEN
		if swing.heavy:
			take_damage(swing.damage * part * HEAVY_CHIP, source, swing.type)
		_reaped(source, swing, part)
		WarPaths.through_guard(source, self, swing, part)
		return Result.BLOCKED
	if mirrors > 0 and has_effect("mirrored") and is_hostile_to(source) and not true_strike and rng.randf() < 0.5:
		mirrors -= 1
		Events.feature_used.emit(self, self, "A COPY SHATTERS", Spells.BLUE)
		return Result.DODGED  # Mirror Self
	var damage := swing.damage * part
	if caught_unaware:
		if swing.ambush and not data.get("elite", false):
			_plain_blow = damage  # the number shown is the blow's, not the kill's
			damage = max_hp * 5.0
		else:
			damage *= 4.0 if swing.ambush else AMBUSH_MULT
	elif swing.ambush and state == State.STAGGER:
		damage *= 2.5
	damage *= WarPaths.blow_mult(source, self)
	if is_hostile_to(source):
		damage *= Oaths.blow_mult(source)  # Sacred Weapon
		damage *= Domains.flare(self, source, swing)  # Warding Flare
	damage += ClassFeatures.extra_damage(source, self, swing.heavy, caught_unaware or guided) * source.vigour()
	damage += RangerPaths.imbued_hit(source, self, swing)  # Imbued Arrows
	damage += Beasts.bite(source, self, swing.heavy)  # a bonded beast on its Ranger's quarry
	damage = Talents.extra(source, self, swing, damage)  # Impaler, Furious Charge
	damage = Heritage.extra(source, self, swing, damage)  # Pack Tactics, Passionate Strength, Horn Charge
	damage = Heritage.foiled(source, self, swing, damage)  # Dazzle, Shield-Frill, Loyal Beyond Doubt
	damage *= ClassFeatures.enmity(source, self)
	damage = Spells.protect(source, self, damage)
	if is_hostile_to(source):
		damage *= Exploits.uncanny(self)
	effects.erase("sleep")
	damage = Enchants.bracer(self, swing, damage)  # the Shield-Bracer
	var before := hp
	_solid_blow = swing.heavy or caught_unaware
	_in_swing = true
	take_damage(damage, source, swing.type)
	_in_swing = false
	_solid_blow = false
	RangerPaths.was_hit(self, source)  # Hard to Pin
	Materials.struck(self, source, swing)  # Stormglass
	if before > 0.0 and not is_up():
		Enchants.felled(source, self, swing, before)  # Vampiric
	Enchants.struck(source, self, swing)  # Flaming and the rest; Thorned, the Ring of the Ram
	Talents.landed(source, self, swing)  # Slasher, Bludgeoner
	Heritage.landed(source, self, swing, before - hp)  # knockdowns, Venom, bites; Crystal Flash, Infernal Wrath
	Alchemy.oiled(source, self, swing)  # a Weapon Oil
	Disease.bitten(source, self, before - hp)  # a Rat King's bite
	Beasts.coordinated(source, self)  # Coordinated Hunt
	if source.data.has("drains") and faction == Faction.PARTY:
		_drain(source, swing, before - hp)
	if data.get("corrodes", false) and source.faction == Faction.PARTY and not swing.ranged and not Heritage.has(source, "Living Metal"):
		MonsterMoves.corrode(source)
	Sfx.play(Sfx.hit_for(swing.type), self, -4.0 if swing.heavy else -8.0)
	ClassFeatures.wronged(source, self)
	if swing.heavy and not data.get("steady", false) and not has_effect("bladesong"):
		Spells.lose_focus(self)  # trained in CON (Concentration), only a broken guard or going down ends it
	if is_up() and not (state == State.WINDUP and attack.armored) and not Grit.withstands(self, swing, before - hp):
		stagger(swing.stagger * part)
	if swing.knockback > 0.0 and not WarPaths.steadfast(self) and not Materials.steady(self) and not Alchemy.unmoved(self):
		velocity += source.global_position.direction_to(global_position) * swing.knockback * part * Talents.knockback(self)
		if swing.knockback * part >= Mounts.HARD_PUSH:
			Mounts.shaken(self)  # a hard shove may unseat a rider
	return Result.HIT


## Anyone who comes within reach is struck: half a light blow and the Superiority Die.
func _rain_of_steel(delta: float) -> void:
	for foe: Fighter in _rain_struck.keys():
		_rain_struck[foe] -= delta
		if _rain_struck[foe] <= 0.0 or not is_instance_valid(foe):
			_rain_struck.erase(foe)
	for foe in AbilityRunner.foes_within(self, Feats.STEEL_REACH):
		if not _rain_struck.has(foe) and not foe.pacified:
			_rain_struck[foe] = Feats.STEEL_EVERY
			foe.take_damage((float(weapon.light.damage) * damage_mult * 0.5 + feature("superiority")) * vigour(), self, Weapons.type_for(weapon, Dir.RIGHT))
			Sfx.play("hit", foe)


# --- Gear and the shield ---

## What's worn: numbers from HeroKits.worn_numbers() (armor, hand, shield). Missing ones stay as they are.
func put_on(numbers: Dictionary) -> void:
	if numbers.has("armor"):
		data.armor = numbers.armor
	if numbers.has("hand"):
		hand = numbers.hand
	if numbers.has("bash"):
		bash = numbers.bash
	if numbers.has("tags"):
		gear_tags = numbers.tags
	if numbers.has("style_damage"):
		style_damage = numbers.style_damage
	if numbers.has("protects"):
		protects = numbers.protects
	if numbers.has("shot_mult"):
		shot_mult = numbers.shot_mult
	if numbers.has("twin_damage"):
		twin_damage = numbers.twin_damage
	if numbers.get("ranged") is Dictionary:
		weapon = body_weapon.duplicate()  # a Ranged weapon in hand shoots; anything else doesn't
		if numbers.ranged.is_empty():
			weapon.erase("ranged")
			ranged_mode = false
		else:
			weapon.ranged = numbers.ranged
	if numbers.has("shield"):
		var had := shield.duplicate()
		shield = numbers.shield
		if shield.is_empty():
			effects.erase("shield_up")
			shield_guard = 0.0
		elif had.is_empty() or had.size != shield.size:
			shield_guard = float(shield.capacity)
		else:
			shield_guard = minf(shield_guard, float(shield.capacity))


func can_raise_shield() -> bool:
	return not shield.is_empty() and not hand_on_torch() and not ranged_mode and carrying == null \
		and state in [State.FREE, State.PARRY] and shield_guard > 0.0


func lower_shield(rest: float) -> void:
	effects.erase("shield_up")
	_shield_rest = maxf(_shield_rest, rest)


## The directions the raised shield holds, in this fighter's own frame (as `guard` is).
## Large: all four. Medium: all but the one across from the guard, and never Low (a High guard
## drops the right). Small: Low and wherever the guard is.
func shield_sides() -> Array[int]:
	var out: Array[int] = []
	if shield.is_empty():
		return out
	match String(shield.size):
		"Large":
			out.assign(Dir.ALL)
		"Medium":
			var dropped := (guard + 2) % 4
			if dropped == Dir.LOW:
				dropped = Dir.RIGHT
			out.assign(Dir.ALL.filter(func(d: int) -> bool: return d != dropped))
		_:
			out = [Dir.LOW]
			if guard != Dir.LOW:
				out.append(guard)
	return out


func shield_covers(source: Fighter, swing: Attack) -> bool:
	if not has_effect("shield_up") or swing.unblockable or not (state == State.FREE or state == State.PARRY):
		return false
	var side := flank_side(source)
	var from := side if side >= 0 else Dir.mirror(swing.dir)
	return from in shield_sides() and (side >= 0 or _faces(source, SHIELD_ARC))


## The blow is chipped off the shield's guard. Emptied, the guard breaks and the arm is jarred,
## as hard as being parried.
func _shield_takes(source: Fighter, swing: Attack, part: float) -> Result:
	shield_guard -= swing.damage * part * (SHIELD_HEAVY if swing.heavy else 1.0)
	Sfx.play("block_shield", self)
	make_noise(12.0)
	if shield_guard > 0.0:
		Talents.shield_shove(self, source)  # Shield Mastery
		return Result.BLOCKED
	shield_guard = 0.0
	lower_shield(SHIELD_MENDS)
	if not Talents.keeps_focus(self):
		Spells.lose_focus(self)  # War Caster keeps it
	Sfx.play("parry", self, -4.0)
	stagger(PARRY_STAGGER)
	return Result.GUARD_BROKEN


## Reaping Strike: the attacker's blocked blow still cuts through for half, with the Superiority Die.
func _reaped(source: Fighter, swing: Attack, part: float) -> void:
	if is_instance_valid(source) and not swing.ranged and source.has_feat("reaping_strike"):
		take_damage((swing.damage + source.feature("superiority")) * Feats.REAPED * part, source, swing.type)


## Is the guard in the right place for this blow? In front, it has to match the direction.
func guards_against(source: Fighter, dir: int) -> bool:
	var side := flank_side(source)
	if side >= 0:
		return guard == side
	return Dir.mirror(dir) == guard and _faces(source, BLOCK_ARC)


## Dir.LEFT or Dir.RIGHT if they are beside or behind a hero busy with someone else, else -1.
## A side guard covers that whole side, whatever the swing. Denizens don't get this: surrounding
## one has to be worth doing.
func flank_side(source: Fighter) -> int:
	if faction != Faction.PARTY or source == target or _faces(source, FRONT_ARC):
		return -1
	return Dir.RIGHT if global_basis.x.dot(source.global_position - global_position) > 0.0 else Dir.LEFT


func _can_block(source: Fighter, swing: Attack, matches: bool) -> bool:
	if swing.unblockable or not (state == State.FREE or state == State.PARRY):
		return false
	if has_effect("brace"):
		return _faces(source, 220.0)
	return matches and in_stance() and not ranged_mode


## type: one of the fourteen damage types. Vulnerable doubles it, resistant halves it.
func take_damage(amount: float, source: Fighter = null, type := "") -> void:
	if not is_up() or Wings.aloft(self):
		_plain_blow = -1.0
		return  # a griffon circling high is out of everyone's reach
	if source and not _in_swing and amount > 0.0 and source.has_effect("reagent_lit"):
		Alchemy.empowers(source, self)  # a spell's damage, with a Reagent lit
		if not is_up():
			return
	last_type = type
	Heritage.hurt(self, type, source)  # Heat stops a troll's Regeneration; a calmed foe comes on
	if source and has_effect("frightened"):
		effects.erase("frightened")  # Destroy the Profane ends when it's hurt
	if source and source == singled_out and feature("supernatural_defense") > 0.0:
		_quarry_touch = 0.3
	if source:
		MonsterMoves.struck(self, source)  # a friend's blow frees whoever this one holds
	if source and data.has("kind") and Mounts.KINDS.has(String(data.kind)):
		Mounts.hurt(self)  # a Riding Horse panics
	if _pure:
		_pure = false
	else:
		amount = _soaked(amount, source, type)
	if source and brain is EnemyBrain:
		(brain as EnemyBrain).hurt_by[source] = float((brain as EnemyBrain).hurt_by.get(source, 0.0)) + amount  # the Fallen Saint's Vow
	if faction == Faction.PARTY:
		amount = ArcanePaths.ward(self, amount)  # Arcane Ward, Projected Ward
		amount = Beasts.shielded(self, amount)  # Coordinated Hunt
		amount = Followers.shield_wall(self, amount)  # a Sellsword beside you
		if hp + temp_hp - amount <= 0.0:
			amount = Followers.devoted(self, amount)  # a Devoted Follower takes it instead
	if source and amount > 0.0:
		# A blow that drops a minion or an unaware foe outright counts as all its health; the number
		# shown is still the blow's own, through the same armour.
		var shown := _plain_blow * amount / (max_hp * 5.0) if _plain_blow >= 0.0 else amount
		Events.damage_dealt.emit(source, self, shown, source.attack != null and source.attack.heavy)
	_plain_blow = -1.0
	if temp_hp > 0.0:
		var soaked := minf(temp_hp, amount)
		temp_hp -= soaked
		amount -= soaked
	var was_hp := hp
	hp -= amount
	if was_hp > max_hp * 0.5 and hp <= max_hp * 0.5 and hp > 0.0:
		Enchants.bloodied(self)  # Mending, the Torc of Vigour
	if faction == Faction.PARTY and source:
		Oaths.rebuke(self, source, amount)
	rig.flash()
	if amount > 0.0:
		Sfx.cry(self, "hurt")
	if hp > 0.0:
		if type in data.get("splits", []) and hp >= SPLITS_ABOVE:
			hp *= 0.5
			split.emit(self)
		return
	if data.get("wont_stay_down", false) and not stood and type != "Radiant" and not _solid_blow:
		# Once each. It takes a heavy blow, an ambush or holy light to end it.
		stood = true
		hp = 1.0
		stagger(1.0)
		Events.feature_used.emit(source, self, "WON'T STAY DOWN", Color("9fc08a"))
	elif faction != Faction.PARTY:
		hp = 0.0
		if RangerPaths.takes_alive(source, self):
			return  # Bring Them In
		if source:
			WarPaths.on_kill(source, self)
			Oaths.on_kill(source, self)
			Talents.on_kill(source, self)  # Weapon Discipline
		_die()
		RangerPaths.fallen(self)  # Hunter's Eye
	elif has_effect("last_stand"):
		hp = 1.0
	elif feature("rally") > 0.0 and ClassFeatures.has_left(self, "rally"):
		# The Fighter's Last Stand: a Hit Die's worth back, and on your feet.
		use_up("rally", 1.0)
		hp = minf(feature("rally"), max_hp)
		Events.feature_used.emit(self, self, "LAST STAND", Color("e0913a"))
	elif float(data.get("last_stand", 0.0)) > 0.0 and not stood:
		# A few last seconds on your feet. Healing in that time saves you; otherwise you go down.
		stood = true
		hp = 1.0
		add_effect("last_stand", data.last_stand)
		Events.say("%s won't go down yet!" % display_name, Color("e0913a"))
	elif Heritage.spared(self):
		pass  # Hard to Kill, Winter Sleep, Last Vigil
	elif Enchants.last_breath(self):
		hp = 1.0  # the Amulet of the Last Breath
	elif Alchemy.phoenix(self):
		pass  # the Elixir of the Phoenix
	else:
		_fall()


## Damage past the body's armour, resistances, spells and wards.
func _soaked(amount: float, source: Fighter, type: String) -> float:
	if source and amount >= MINION_HURT and data.get("minion", false):
		if _plain_blow < 0.0:
			_plain_blow = amount  # the number shown is the blow's, not the kill's
		amount = max_hp * 5.0
	var armour := maxf(float(data.get("armor", 0.0)) - armor_lost + Spells.armour_bonus(self) + RangerPaths.pinned(self, source) + MonsterMoves.shield_wall(self) + Heritage.armour(self) - Mounts.armour_lost(self) + Alchemy.armour(self), 0.0)
	amount *= hurt_mult * (1.0 - armour) * (1.0 + strain() * STRAIN_COST) * Heritage.shelled(self)
	if source and feature("dr") > 0.0:
		amount = maxf(amount - feature("dr"), amount * 0.25)  # Ironclad Protector
	if has_effect("stalwart"):
		amount *= 0.67
	if has_effect("exposed"):
		amount *= 1.25
	if has_effect("glowmoss"):
		amount *= Spells.GLOWMOSS
	if has_effect("warding") and source:
		amount *= 1.0 - minf(ward_roll * Spells.WARD_PER, Spells.WARD_MOST)  # Ward
	if has_effect("resilient") and source and type in ["Crush", "Pierce", "Slash"]:
		amount = maxf(amount - Spells.RESILIENT * HeroKits.HP_SCALE, 0.0)  # Nature's Resilience
	if source and Heritage.dr(self, type) > 0.0:
		amount = maxf(amount - Heritage.dr(self, type) * HeroKits.HP_SCALE, 0.0)  # Thickened Skin
	type = Talents.savant(self, amount, type, source)  # Elemental Savant: a friend's mana makes it something you resist
	amount *= _taken_from(type, source)
	amount = Materials.soak(self, amount, type)  # Deep-Iron
	amount = Enchants.soak(self, amount, type)  # Bulwark
	amount = Alchemy.soak(self, amount, type)  # the Elixir of Stoneskin
	amount = Domains.soak(self, amount, type)  # Soul of the Forge, Elemental Protection
	if source and source.data.get("pack_leader", false) and state == State.STAGGER:
		amount *= Nemeses.PACK_LEADER  # the Hound goes for whoever is off their feet
	if source:
		amount *= MonsterMoves.blow(source, self)  # Pack Hunter, a zombie's Slam on whoever it holds
		if source.faction == Faction.PARTY and MonsterMoves.in_shadow(self):
			amount *= Nemeses.SHADOW_SHARE  # the Lantern-Eater's Shadow Body
	if (source == null or _blasted) and faction == Faction.PARTY:
		amount *= 1.0 - Spells.aura(self)  # the Aura of Protection: bursts and traps
		amount *= Talents.behind_shield(self)  # Shield Mastery
		if feature("evasion") > 0.0:
			amount *= 0.0 if state == State.DODGE else 0.5  # Evasion
	if has_effect("warded") and is_instance_valid(bonded_to) and bonded_to.is_up() and bonded_to != self:
		amount *= 0.5  # Warding Bond: resistance, and the Paladin takes the same
		bonded_to.take_pure(amount)
	return amount


## Damage past everything: armour, resistance, wards. Mana Burn, Warding Bond.
func take_pure(amount: float) -> void:
	_pure = true
	take_damage(amount)
	_pure = false


func _taken_from(type: String, source: Fighter) -> float:
	var share := type_share(type, source)
	if silver_burns(source):
		Events.feature_used.emit(source, self, "SILVER BURNS", Color("dfe6f0"))
		return share * SILVER_BURN
	var word := ""
	if share == 0.0:
		word = "UNHARMED BY %s"
	elif share > 1.0:
		word = "WEAK TO %s"
	elif share < 1.0:
		word = "RESISTS %s"
	if source and not word.is_empty():
		Events.feature_used.emit(source, self, word % type.to_upper(), Color("ffd070") if share > 1.0 else Color("8d8a80"))
	return share


## A silvered edge on a hero, against the Bloom-taken of the Deep Workings: half again.
const SILVER_BURN := 1.5


func silver_burns(source: Fighter) -> bool:
	return source != null and _in_swing and not _magic and data.get("silver_burns", false) \
		and bool(source.data.get("sheet", {}).get("silvered", false))


## Damage that magic does: spells, a Weapon Oil or Reagent, heritage magic. It gets past `resists_mundane`.
func take_magic(amount: float, source: Fighter = null, type := "") -> void:
	var was := _magic
	_magic = true
	take_damage(amount, source, type)
	_magic = was


## Is this damage magical? Only Crush, Pierce, Slash and Rend ask. Spells and heritage magic come through
## take_magic; a weapon is magical while Sacred Weapon or Searing Smite is on it, or it carries an oil; a
## Silvered arrow is magic too.
func _magical(source: Fighter) -> bool:
	if _magic or has_effect("silvered"):
		return true
	return source != null and (source.has_effect("sacred_weapon") or source.has_effect("searing") or not source.oil.is_empty() or Enchants.magical(source))


## How much of a blow of this type gets through: 0 immune, 0.5 resisted, 2 vulnerable. Says nothing.
func type_share(type: String, source: Fighter) -> float:
	if type in data.get("immune", []):
		return 0.0
	if type in data.get("vulnerable", []):
		return 2.0
	if Alchemy.warded(self, type):
		return 0.5  # Spirit Ward
	if (type in data.get("resists", []) or type in Materials.resists(self) or type in Enchants.resists(self) or type in Heritage.resists(self)) and not has_effect("silvered") and not Talents.pierces(source, type) and not (source and source.singled_out == self and ClassFeatures.slays(source, self)):
		return 0.5  # the Monster Slayer's mark ignores it
	if type in data.get("resists_mundane", []) and not _magical(source) and not Talents.pierces(source, type) \
			and not (source and source.singled_out == self and ClassFeatures.slays(source, self)):
		return 0.5  # ordinary weapons: a ghost, a wraith, an elemental
	return 1.0


## Some wounds take the room for health with them, until the hero camps.
## data.drains: {how much, or 1.0 for as much as the blow did, only for this direction}
func _drain(source: Fighter, swing: Attack, lost: float) -> void:
	var how: Dictionary = source.data.drains
	if how.has("dir") and how.dir != swing.dir:
		return
	if how.get("word", "") == "BLIGHTED" and Talents.shrugs(self, "blighted"):
		return  # Spiritual Fortitude
	var share := Heritage.blight(self) if how.get("word", "") == "BLIGHTED" else 1.0  # Mud-Born
	drain((lost if how.amount == 1.0 else float(how.amount)) * share)
	Events.feature_used.emit(source, self, how.word, Color("b98ad9"))


func drain(amount: float) -> void:
	drained = minf(drained + maxf(amount, 0.0), float(data.hp) * (1.0 - MIN_HEALTH))
	max_hp = float(data.hp) - drained
	hp = minf(hp, max_hp)


## Camping undoes it.
func win_back() -> void:
	if drained > 0.0:
		drained = 0.0
		max_hp = float(data.hp)


## Down, but crawling. Bleeds out unless stabilized, then has to be carried out.
func _fall() -> void:
	hp = 0.0
	bleed_out = BLEED_OUT
	tended = 0.0
	stable = false
	crouched = false
	if feature("challenge") > 0.0:
		ClassFeatures.forget(self)
	Spells.lose_focus(self)
	if not is_beast() and not is_follower():
		exhaustion = minf(exhaustion + FALL_EXHAUSTION, MAX_STRAIN)
	target = null
	_buffer = ""
	put_down()
	_enter(State.DOWNED)
	Sfx.play("knockdown", self, -6.0)
	Events.fighter_downed.emit(self)
	Heritage.fallen(self)  # Warrior Caste


## Someone works on this hero for a moment. True once they're stable.
func tend(delta: float, by: Fighter = null) -> bool:
	if not stable:
		tended += delta / TEND_TIME * Talents.tending(by)  # Field Medic
		if tended >= 1.0:
			stabilize()
			Heritage.stabilized(self, by)  # Snake Doctor
	return stable


func stabilize() -> void:
	stable = true
	if is_follower():
		Run.crew.saved(follower)  # you saved their life
	Events.say("%s is stable. Carry them to the entrance." % display_name, Color("9fc08a"))


func pick_up(friend: Fighter) -> void:
	if Mounts.riding(self):
		Mounts.dismount(self)  # nobody carries a body from the saddle
	if carrying or not friend.carriable():
		return
	carrying = friend
	friend.carried_by = self
	target = null


func put_down() -> void:
	if carrying == null:
		return
	carrying.global_position = global_position
	carrying.carried_by = null
	carrying = null


func stagger(seconds: float) -> void:
	seconds *= Heritage.stagger_share(self, seconds)  # Moon-Leap, Shell
	if Alchemy.sure_footed(self):
		seconds = minf(seconds, Heritage.KNOCKDOWN * 0.5)  # the Hollow, the Tide: rocked, never floored
	if not is_up() or seconds <= 0.0:
		return
	put_down()
	if seconds >= Heritage.KNOCKDOWN * 0.75:
		Mounts.shaken(self)  # knocked down: a rider may be thrown
	_stagger_length = seconds
	_chain = 0
	_buffer = ""
	_enter(State.STAGGER)


func revive(share := 0.35) -> void:
	if carried_by:
		carried_by.put_down()
	stable = false
	hp = max_hp * share
	stamina = max_stamina * 0.5
	exhausted = false
	_enter(State.FREE)


## Healing a fallen hero gets them back on their feet, with what it healed.
func heal(amount: float) -> void:
	if has_effect("festering"):
		return  # Void Lash
	if is_up():
		hp = minf(hp + amount, max_hp)
	elif state == State.DOWNED and not escaped and amount > 0.0:
		revive(0.0)
		hp = minf(maxf(amount, 1.0), max_hp)
		Events.say("%s is back on their feet" % display_name, Color("9fc08a"))


func add_effect(effect: String, seconds: float) -> void:
	if Heritage.immune(self, effect) or Alchemy.blocks(self, effect):
		return  # Fey Ancestry's sleep, a mutation's; an Antidote
	seconds *= Heritage.shorter(self, effect)  # advantage on saves against it
	seconds *= Enchants.shorter(self, effect)  # Warded; the Circlet of Clear Thought
	if seconds <= 0.0:
		return
	if effect != "grabbed":  # holds: MonsterMoves.hold
		if not has_effect(effect) and Talents.shrugs(self, effect):
			return  # Physical or Spiritual Fortitude
		seconds *= Talents.resilient(self, effect)  # Resilience
	if _quarry_touch > 0.0 and effect in Spells.HARMFUL:
		seconds *= 0.5  # Supernatural Defense: the quarry's doing
	if effect in ["root", "rooted", "held", "grabbed"] and not has_effect(effect) and Exploits.escapes(self):
		return  # Sudden Escape
	if effect in Spells.HARMFUL and Nemeses.crowned(self):
		seconds *= Nemeses.CROWN_SHARE  # Crown of the Dead
	seconds = Luck.save_failed(self, effect, seconds)  # a failed save: Luck halves a hold, and comes of it
	effects[effect] = maxf(effects.get(effect, 0.0), seconds)


func _die() -> void:
	put_down()
	if carried_by:
		carried_by.put_down()
	hp = 0.0
	target = null
	_enter(State.DEAD)
	Sfx.play("death", self, -8.0)
	collision_layer = 0
	if lantern:
		lantern.visible = false
	if glow:
		glow.visible = false
	died.emit(self)
	Events.fighter_died.emit(self)


## The dead who won't stay dead.
func rise(health: float) -> void:
	hp = health
	collision_layer = 4
	effects.clear()
	_enter(State.FREE)


## Whatever kept it moving is gone. Nobody killed it, so nothing is said of a kill.
func crumble() -> void:
	if state == State.DEAD:
		return
	hp = 0.0
	target = null
	rival = null
	lurking = false
	collision_layer = 0
	_enter(State.DEAD)


## Leave play without dying. Never freed mid-level, so nobody is left holding a dead reference.
func retire() -> void:
	put_down()
	if feature("challenge") > 0.0:
		ClassFeatures.forget(self)
	visible = false
	remove_from_group("fighters")
	set_deferred("process_mode", Node.PROCESS_MODE_DISABLED)
	collision_layer = 0


func _spend(amount: float) -> void:
	if amount <= 0.0:
		return
	stamina -= amount
	_regen_wait = REGEN_DELAY
	temp_hp = maxf(temp_hp - amount * 0.5, 0.0)  # Unstoppable wears down as you spend yourself
	if stamina <= 0.0:
		stamina = 0.0
		exhausted = true


func _enter(next: State) -> void:
	state = next
	state_time = 0.0


func _faces(other: Fighter, arc: float) -> bool:
	var to := other.global_position - global_position
	to.y = 0.0
	if to.length() < 0.35:
		return true
	return forward().dot(to.normalized()) >= cos(deg_to_rad(arc * 0.5))


# --- Bodies in motion ---

func _tick_timers(delta: float) -> void:
	var standing := has_effect("last_stand")
	var ease := Spells.easing(self) if faction == Faction.PARTY or has_effect("blessed") else 1.0
	for bag: Dictionary in [effects, cooldowns]:
		for key: String in bag.keys():
			bag[key] -= delta * (ease if bag == effects and key in Spells.HARMFUL else 1.0)
			if bag[key] <= 0.0:
				bag.erase(key)
	if concentrating and not has_effect("concentrating"):
		Spells.lose_focus(self)
	if has_effect("warded") and (not is_instance_valid(bonded_to) or not bonded_to.is_up() or flat_distance(bonded_to) > Spells.BOND_REACH):
		effects.erase("warded")
		bonded_to = null
	Grit.tick(self, delta)
	protect_wait -= delta
	sacred_wait -= delta
	uncanny_wait -= delta
	_quarry_touch -= delta
	if _was_quick and not has_effect("quickened") and is_up():
		stagger(1.0)  # Quickening ends
	_was_quick = has_effect("quickened")
	if mirrors > 0 and not has_effect("mirrored"):
		mirrors = 0
	if has_effect("guardian_spirits") and is_up():
		Spells.tend_spirits(self, delta)
	if mana_tapped > 0:
		Spells.settle(self, delta)
	WarPaths.tick(self, delta)
	RangerPaths.tick(self, delta)
	Alchemy.tick(self, delta)
	ArcanePaths.tick(self)
	if standing and not has_effect("last_stand") and is_up() and hp <= 1.0:
		_fall()
	sneak_wait -= delta
	challenge_wait -= delta
	_buffer_time -= delta
	if _buffer_time <= 0.0:
		_buffer = ""
	_shield_rest -= delta
	if has_effect("rain_of_steel") and is_up():
		_rain_of_steel(delta)
	if not shield.is_empty() and not has_effect("shield_up") and _shield_rest <= 0.0:
		shield_guard = minf(shield_guard + float(shield.recovery) * delta, float(shield.capacity))
	_regen_wait -= delta
	if _regen_wait <= 0.0 and is_up():
		stamina = minf(stamina + STAMINA_REGEN * delta, max_stamina)
	if exhausted and stamina >= max_stamina * EXHAUSTED_UNTIL:
		exhausted = false
	if (has_effect("burn") or has_effect("bleed") or has_effect("venom")) and is_up() and not pacified:
		_wound_tick -= delta
		if _wound_tick <= 0.0:
			_wound_tick = 0.5
			take_damage(2.0)
	if target != null and (not is_instance_valid(target) or not target.is_up()):
		target = null


func _move(delta: float) -> void:
	sprinting = false
	if is_instance_valid(aboard):  # sitting on the back of the wagon, going where it goes
		global_transform = aboard.seat(seat_index)
		velocity = Vector3.ZERO
		return
	if carried_by:
		# Across their shoulders. The body lies along its own forward, so set it back by half its length.
		rotation.y = carried_by.rotation.y + PI / 2.0
		global_position = carried_by.global_position + Vector3.UP * 1.25 - forward() * 0.85
		velocity = Vector3.ZERO
		return
	var wish := Vector3.ZERO
	match state:
		State.FREE, State.PARRY:
			var speed := WALK_SPEED
			if crouched:
				speed = CROUCH_SPEED
			elif in_stance():
				speed = STANCE_SPEED
			if intent.sprint and carrying == null and not exhausted and intent.move.length() > 0.5 and not has_effect("crawling"):
				speed = SPRINT_SPEED
				sprinting = true
			if has_effect("rushing"):
				speed *= 1.5
			if has_effect("shield_up"):
				speed = minf(speed, WALK_SPEED * SHIELD_SPEED)
				sprinting = false
			if carrying:
				speed *= Heritage.carry_share(self, CARRY_SPEED)  # Rescuer
			galloping = false
			if Mounts.riding(self):
				var steer := intent.move.limit_length() if not Mounts.bolting(self) else forward()  # a bolting horse goes where it likes
				wish = steer * Mounts.pace(self, SPRINT_SPEED if intent.sprint else WALK_SPEED, intent.sprint, delta)
			else:
				wish = intent.move.limit_length() * speed * float(data.speed)
				if has_effect("hobbled"):
					wish *= Feats.HOBBLED
				if has_effect("quickened"):
					wish *= Spells.QUICK_STEPS
				wish *= Oaths.alacrity(self) * RoguePaths.speed(self) * ArcanePaths.speed(self) * Talents.speed(self) * Materials.speed(self) * Enchants.speed(self) * Alchemy.speed(self) * Heritage.speed(self) * Grapple.speed(self)
			Talents.tick(self)  # Furious Charge
			if has_effect("rooted") or has_effect("grabbed"):
				wish = Vector3.ZERO
		State.WINDUP:
			wish = intent.move.limit_length() * 0.9
			if attack.ranged:
				wish *= 1.3  # shooting on the move, slowly
			elif is_instance_valid(target):
				if flat_distance(target) > attack.reach * 0.75 and state_time > attack.windup * 0.35:
					wish = global_position.direction_to(target.global_position) * attack.drive
			elif state_time > attack.windup * 0.5:
				wish = forward() * attack.drive * 0.5
		State.DODGE:
			wish = _dodge_dir * DODGE_SPEED * Alchemy.dodge(self) * (1.0 - 0.7 * state_time / DODGE_TIME) * (2.0 if has_effect("pursuing") else 1.0) \
				* (RoguePaths.SKIRMISH_FAR if has_effect("skirmishing") else 1.0)
		State.CAST, State.RECOVER:
			wish = intent.move.limit_length() * 0.8
		State.DOWNED:
			wish = intent.move.limit_length() * CRAWL_SPEED
	if has_effect("slowed"):
		wish *= 0.5
	if has_effect("wading") and not Heritage.wades_freely(self):  # Rooted in Mud
		wish *= Terrain.WADE  # shallow water: Difficult Terrain
	if has_effect("slashed"):
		wish *= Talents.SLASHED  # Slasher
	if has_effect("root") or has_effect("sleep") or has_effect("shell"):
		wish = Vector3.ZERO
	if is_up():
		wish += _separation()
	var accel := 60.0 if state == State.DODGE else 20.0
	wish_dir = wish
	velocity.x = move_toward(velocity.x, wish.x, accel * delta)
	velocity.z = move_toward(velocity.z, wish.z, accel * delta)
	velocity.y = -0.5 if is_on_floor() else velocity.y - 20.0 * delta
	move_and_slide()
	if Mounts.riding(self):
		Mounts.track(self, delta)
		Mounts.trample(self)
	_mind_the_drop(delta)
	if is_up():
		_turn(delta)
		_footsteps(delta)
	elif state == State.DOWNED and wish.length() > 0.1:
		rotation.y = rotate_toward(rotation.y, atan2(-wish.x, -wish.z), 2.5 * delta)


## Falling: a swing in the air becomes a plunge, and a long drop hurts when you land.
func _mind_the_drop(delta: float) -> void:
	if not is_on_floor():
		_airborne += delta
		_fall_top = global_position.y if is_nan(_fall_top) else maxf(_fall_top, global_position.y)
		return
	if is_nan(_fall_top):
		return
	var drop := _fall_top - global_position.y
	_fall_top = NAN
	_airborne = 0.0
	if has_effect("plunging"):
		effects.erase("plunging")
		if drop >= Falls.PLUNGE_DROP and is_up():
			Falls.plunge(self, drop)
	if Falls.dice(drop) > 0 and is_up():
		Sfx.play("fall", self, -4.0)
		if Heritage.fall_share(self, drop) > 0.0:  # Glassy Wings, the Avian form, Branch Runner
			take_damage(Falls.damage(drop) * Heritage.fall_share(self, drop), null, "Crush")


func _turn(delta: float) -> void:
	if state == State.STAGGER or has_effect("sleep"):
		return
	var look := Vector3.ZERO
	var rate := 9.0
	if is_instance_valid(target) and not intent.sprint:
		look = target.global_position - global_position
		rate = 4.0 if state == State.WINDUP else 12.0
	elif intent.face.length() > 0.1:
		look = intent.face
	elif state == State.FREE and intent.move.length() > 0.1:
		look = intent.move
	look.y = 0.0
	if look.length() < 0.05:
		return
	rotation.y = rotate_toward(rotation.y, atan2(-look.x, -look.z), rate * delta)


## Soft shoving instead of body collision, so nobody gets wedged in a corridor.
func _separation() -> Vector3:
	var push := Vector3.ZERO
	for other: Fighter in get_tree().get_nodes_in_group("fighters"):
		if other == self or not other.is_up():
			continue
		var away := global_position - other.global_position
		away.y = 0.0
		var d := away.length()
		if d < 0.95:
			var dir := away / d if d > 0.01 else Vector3.RIGHT.rotated(Vector3.UP, float(get_index()))
			push += dir * (0.95 - d) * 6.0
	push = push.limit_length(2.5)
	# Crowding never walks anyone off a ledge: that takes a real shove.
	if push.length() > 0.05 and is_on_floor():
		var ahead := global_position + push.normalized() * 0.6 + Vector3.UP * 0.3
		var ray := PhysicsRayQueryParameters3D.create(ahead, ahead + Vector3.DOWN * 1.0, 1)
		if get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
			return Vector3.ZERO
	return push


func _footsteps(delta: float) -> void:
	_step_distance += Vector2(velocity.x, velocity.z).length() * delta
	if _step_distance < 1.7:
		return
	_step_distance = 0.0
	if faction == Faction.PARTY:
		var radius := 1.0 if crouched else (9.0 if sprinting else 4.5)
		make_noise(radius * float(data.noise))


## A lantern on the belt, and the party has lanterns lit.
func lit_lantern() -> bool:
	return lantern != null and (has_effect("glimmer") or has_effect("ascendant") or has_effect("sacred_weapon") or carries_lantern and Run.light == Run.Light.LANTERN)


func _update_lantern(delta: float) -> void:
	if lantern == null or state == State.DEAD:
		return
	# A lantern is a poor light, and crouching hoods it: harder to see with, harder to be seen by.
	var hooded := crouched or has_effect("vanish")
	var k := 1.0 - exp(-6.0 * delta)
	var energy := 0.3 if hooded else 1.0
	var reach := 3.5 if hooded else 6.5
	if holds_torch:
		energy = 2.8
		reach = 16.0
	if has_effect("daylight"):
		energy = 4.0
		reach = 20.0
	elif not lit_lantern():
		energy = 0.0
	energy *= 1.0 - Tension.value * 0.004
	reach *= Nemeses.light_share(self)  # the Lantern-Eater
	lantern.light_energy = lerpf(lantern.light_energy, energy, k)
	lantern.omni_range = lerpf(lantern.omni_range, reach, k)
	lantern.visible = lantern.light_energy > 0.02
