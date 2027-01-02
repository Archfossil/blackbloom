class_name Mounts
## Horses (the wiki's Horse and Mounted Combat pages), on the road alone: no horse walks into the Bloom, and
## in town they wait at the stable. A hero owns one (CharacterSheet.mount); JourneyLevel spawns it beside
## them, saddled, and they start each road area on its back. The horse is a fighter of the party that follows
## its rider exactly while ridden (it leaves the "fighters" group and takes no blows aimed at it), and keeps
## out of the way, with HorseBrain, while it isn't.

const KINDS := {
	"horse": {"name": "Riding Horse", "price": 50, "skittish": true,
		"text": "A saddled horse that will carry you on the road. It panics the first time it's hurt in a fight."},
	"warhorse": {"name": "Warhorse", "price": 0, "holding": true, "trample": true,
		"text": "War-trained: more health, it doesn't panic, and galloping through a foe knocks it down."},
	"pegasus": {"name": "Pegasus", "price": 0, "wild": true,
		"text": "Won over at an aerie in the Goathorns, never bought: faster than any horse, and it doesn't panic."},
}
## Pegasi only: names for the ones won at an aerie.
const WINGED_NAMES: Array[String] = ["Cloudmane", "Skylark", "Whitewind", "Gale", "Feather", "Snowcrest", "Zephyr", "Starling"]
const NAMES: Array[String] = ["Bramble", "Ashfoot", "Moss", "Tallow", "Rook", "Clover", "Ember", "Sorrel", "Hazel", "Nettle",
	"Barley", "Thistle", "Cinder", "Wren", "Juniper", "Flint"]

const GALLOP := 1.5               ## a gallop's pace: half again a hero's sprint...
const GALLOP_COST := 18.0         ## ...on the horse's stamina, a second
const RAIDER_PACE := 7.0 / 6.0    ## Born in the Saddle, Mounted Raider: +5 ft on 30
const UNTRAINED_BLOW := 0.85      ## riding untrained in Ancient Customs: the wiki's -3 ATK...
const UNTRAINED_DEF := 3.0        ## ...and -3 DEF, for rider and horse
const SADDLE := 0.62              ## how far the rider sits above the ground they'd stand on
const MOUNT_SECONDS := 1.0
const MOUNT_REACH := 2.4
const HARD_PUSH := 5.0            ## knockback past this, or a knockdown, may unseat the rider
const STAY_DC := 10               ## DEX against it to stay on
const BOLT := 2.0                 ## a Skittish horse's panic, in seconds
const RAIDER_MOVED := 3.0         ## Mounted Raider: metres the horse covered in the last second
const RAIDER_DIE := 4
const LANCE_RUN := 6.0            ## the Lance: metres straight at the foe
const LANCE_DIE := 12
const LANCE_CLOSE := 1.6          ## on foot, a foe this near: the Lance's disadvantage
const LANCE_ON_FOOT := 0.6
const TRAMPLE_SPEED := 6.0        ## a Warhorse this fast tramples what it runs through
const TRAMPLE_REACH := 1.2
const TRAMPLE_EVERY := 3.0
const EATS := 20                  ## Camp Supplies a horse eats at camp...
const GRAZING: Array[String] = ["Forest", "Grasslands", "Tropic"]   ## ...unless it can graze
const COLOR := Color("c9a46a")
const COATS: Array[Color] = [Color("6b4a30"), Color("3a2a20"), Color("8a6a48"), Color("c8b89a"), Color("4a4440"), Color("9a5a34")]


## The fighter data for a hero's horse, from the wiki's Horse (a Warhorse is its level 2 numbers).
static func data_for(mount: Dictionary) -> Dictionary:
	var kind := String(mount.get("kind", "horse"))
	var out: Dictionary = Enemies.data(kind).duplicate(true)
	out.name = String(mount.get("name", out.name))
	out.kind = kind
	out.look = out.look.duplicate()
	if not KINDS.get(kind, {}).get("wild", false):  # a pegasus is always white
		out.look.body = COATS[absi(hash(out.name)) % COATS.size()]
	return out


## The kinds a stable sells.
static func for_sale() -> Array[String]:
	var out: Array[String] = []
	for kind: String in KINDS:
		if not KINDS[kind].get("wild", false):
			out.append(kind)
	return out


static func price(kind: String) -> int:
	return int(KINDS[kind].price)


static func name_for(seed_text: String, taken: Array, winged := false) -> String:
	var names := WINGED_NAMES if winged else NAMES
	var at := absi(hash(seed_text)) % names.size()
	for i in names.size():
		var name := names[(at + i) % names.size()]
		if not name in taken:
			return name
	return names[at]


# --- Riding ---

static func riding(f: Fighter) -> bool:
	return is_instance_valid(f.mount)


## Up on its back: the horse leaves the fight's reckoning and follows the rider.
static func mount_up(rider: Fighter, horse: Fighter) -> void:
	if not is_instance_valid(horse) or not horse.is_up() or riding(rider) or is_instance_valid(horse.ridden_by):
		return
	rider.mount = horse
	horse.ridden_by = rider
	horse.add_collision_exception_with(rider)
	rider.add_collision_exception_with(horse)
	horse.set_meta("layer", horse.collision_layer)
	horse.collision_layer = 0
	horse.remove_from_group("fighters")
	horse.target = null
	rider.effects["riding"] = INF
	horse.effects["ridden"] = INF
	rider.global_position = horse.global_position
	rider.rotation.y = horse.rotation.y
	rider.charge_run = 0.0


## Down off it, on your feet beside it, or thrown (the rider is knocked down).
static func dismount(rider: Fighter, thrown := false) -> void:
	var horse := rider.mount
	rider.mount = null
	rider.effects.erase("riding")
	rider.charge_run = 0.0
	if not is_instance_valid(horse):
		return
	horse.ridden_by = null
	horse.effects.erase("ridden")
	horse.effects.erase("bolting")
	horse.collision_layer = int(horse.get_meta("layer", 4))
	if horse.state != Fighter.State.DEAD:
		horse.add_to_group("fighters")
	horse.remove_collision_exception_with(rider)
	rider.remove_collision_exception_with(horse)
	rider.global_position = horse.global_position + horse.global_basis.x * 0.9  # on its left
	if thrown and rider.is_up():
		rider.stagger(Heritage.KNOCKDOWN)
		Events.say("%s is thrown from the saddle" % rider.display_name, COLOR)


## Each frame of the horse's: under its rider, the same way round.
static func carry(horse: Fighter) -> void:
	var rider := horse.ridden_by
	if not horse.is_up():
		dismount(rider, true)  # it falls, and throws its rider
		return
	if not rider.is_up() or not rider.is_inside_tree():
		dismount(rider)
		return
	horse.global_position = rider.global_position
	horse.rotation.y = rider.rotation.y
	horse.velocity = rider.velocity


## The rider's pace on horseback, and whether they're galloping: the horse's own speed, a sixth more for
## Born in the Saddle or Mounted Raider, half again a sprint while it has the stamina to gallop.
static func pace(rider: Fighter, speed: float, sprint: bool, delta: float) -> float:
	var horse := rider.mount
	var out := speed * float(horse.data.get("speed", 1.0))
	if Heritage.trait_in(rider.data, "Born in the Saddle") or Heritage.trait_in(rider.data, "Mounted Raider"):
		out *= RAIDER_PACE
	if sprint and not horse.exhausted and horse.stamina > 0.0:
		horse._spend(GALLOP_COST * delta)
		out *= GALLOP
		rider.galloping = true
	return out


## A blow aimed at the rider lands on the horse when it comes from in front or behind, where the horse is;
## from the side it reaches the rider.
static func takes_blow(rider: Fighter, source: Fighter) -> Fighter:
	if not riding(rider) or source == null or not is_instance_valid(source):
		return null
	var to := source.global_position - rider.global_position
	to.y = 0.0
	if to.length() < 0.05:
		return null
	return rider.mount if absf(rider.forward().dot(to.normalized())) > 0.7 else null


## Untrained in Ancient Customs, rider and horse both defend worse (Fighter._soaked): 1.5% a point of Defense.
static func armour_lost(f: Fighter) -> float:
	var rider := f.ridden_by if is_instance_valid(f.ridden_by) else f
	if not riding(rider) or int(rider.data.get("riding", 0)) > 0:
		return 0.0
	return UNTRAINED_DEF * HeroKits.ARMOUR_PER_DEFENSE


## A swing from the saddle (or the Lance on foot): what it deals.
static func blow(f: Fighter, damage: float, ranged: bool) -> float:
	var lance := String(f.gear_tags.get("main", "")) == "Lance" and not ranged
	if not riding(f):
		if lance and is_instance_valid(f.target) and f.flat_distance(f.target) < LANCE_CLOSE:
			return damage * LANCE_ON_FOOT  # the Lance, against a foe close in, on foot
		return damage
	if int(f.data.get("riding", 0)) <= 0:
		damage *= UNTRAINED_BLOW
	if ranged:
		return damage
	if Heritage.trait_in(f.data, "Mounted Raider") and f.moved_recent >= RAIDER_MOVED:
		damage += f.rng.randi_range(1, RAIDER_DIE) * HeroKits.HP_SCALE
	if lance and f.charge_run >= LANCE_RUN:
		damage += f.rng.randi_range(1, LANCE_DIE) * HeroKits.HP_SCALE
		Events.feature_used.emit(f, f.target, "LANCE", COLOR)
	return damage


## A knockdown or a hard push: stay on with DEX against 10, or be thrown. Born in the Saddle never is.
static func shaken(rider: Fighter) -> void:
	if not riding(rider) or Heritage.trait_in(rider.data, "Born in the Saddle"):
		return
	if rider.rng.randi_range(1, 20) + int(rider.data.get("dex_value", 0)) >= STAY_DC:
		return
	dismount(rider, true)


## A Riding Horse panics the first time it's hurt in a fight: it bolts, and its rider can't steer. Born in the
## Saddle keeps it calm.
static func hurt(horse: Fighter) -> void:
	if not KINDS.get(String(horse.data.get("kind", "")), {}).get("skittish", false) or horse.has_meta("panicked"):
		return
	horse.set_meta("panicked", true)
	var rider := horse.ridden_by
	if is_instance_valid(rider) and Heritage.trait_in(rider.data, "Born in the Saddle"):
		return
	horse.add_effect("bolting", BOLT)
	Events.say("%s panics" % horse.display_name, COLOR)


## The rider's movement while the horse bolts: straight on, wherever it's facing.
static func bolting(rider: Fighter) -> bool:
	return riding(rider) and rider.mount.has_effect("bolting")


## A Warhorse at the gallop tramples a foe it runs through, unless the foe is dodging out of the way.
static func trample(rider: Fighter) -> void:
	var horse := rider.mount
	if not KINDS.get(String(horse.data.get("kind", "")), {}).get("trample", false):
		return
	if Vector2(rider.velocity.x, rider.velocity.z).length() < TRAMPLE_SPEED:
		return
	for foe: Fighter in rider.get_tree().get_nodes_in_group("fighters"):
		if not foe.is_up() or not foe.is_hostile_to(rider) or foe.flat_distance(rider) > TRAMPLE_REACH:
			continue
		if foe.state == Fighter.State.DODGE or float(foe.get_meta("trampled", -INF)) > Time.get_ticks_msec() / 1000.0 - TRAMPLE_EVERY:
			continue
		foe.set_meta("trampled", Time.get_ticks_msec() / 1000.0)
		foe.take_damage(float(horse.data.damage) * float(Weapons.DATA[horse.data.weapon].heavy.damage), horse, "Crush")
		Heritage.knock_down(horse, foe, "TRAMPLED")


## How far the rider has come straight on, for the Lance, and in the last second, for Mounted Raider.
static func track(rider: Fighter, delta: float) -> void:
	var flat := Vector3(rider.velocity.x, 0.0, rider.velocity.z)
	var step := flat.length() * delta
	rider.moved_recent = rider.moved_recent * exp(-delta) + step
	if flat.length() < 1.0:
		rider.charge_run = 0.0
		return
	var dir := flat.normalized()
	rider.charge_run = rider.charge_run + step if dir.dot(rider.charge_dir) > 0.97 else 0.0
	rider.charge_dir = dir


## Camp Supplies the party's horses eat at a camp in this biome.
static func eats(biome: String) -> int:
	if biome in GRAZING:
		return 0
	var out := 0
	for member: Dictionary in Run.party:
		if member.alive and not member.data.get("sheet", {}).get("mount", {}).is_empty():
			out += EATS
	return out
