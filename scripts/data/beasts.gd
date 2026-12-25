class_name Beasts
## Beasts don't talk, so they get their own way in: treats. Any Ranger can kneel and offer one to a beast
## pack that hasn't come to blows (INT (Animal Handling)), and anyone can throw one to keep beasts busy.
## A Master of Hounds keeps a beast: a hound to start with, or one bonded from a soothed pack, which walks
## with them across nodes, towns and runs until it dies. The rest wait at the stable in town.
## The hooks are in Pack, EnemyBrain, PlayerController, NodeLevel, Fighter and main; BeastBrain drives it.

## Who eats what. A pack of these can be soothed or distracted with its treat.
const TREATS := {"wolf": "Raw Meat", "hound": "Raw Meat", "rat": "Grain Cake", "spider": "Live Grubs", "ooze": "Bloom-Sap"}
const TREAT_TEXT := {"Raw Meat": "wolves and hounds", "Grain Cake": "rats", "Live Grubs": "giant spiders", "Bloom-Sap": "Bloom ooze"}
const TREAT_PRICE := 2
const TREAT_COLOR := {"Raw Meat": Color("a0463a"), "Grain Cake": Color("c9a86a"), "Live Grubs": Color("d8d0b0"), "Bloom-Sap": Color("a35ad8")}
## What can walk with a Master of Hounds. Leaders and elites can be soothed with their pack, not kept.
const BONDABLE: Array[String] = ["hound", "wolf", "giant_rat", "giant_spider", "bloom_ooze"]

const SKILL := "INT (Animal Handling)"
const SUBCLASS := "Master of Hounds"
const WARY_TIME := 6.0              ## a beast pack that makes you out waits this long before it comes
const SOOTHE_TIME := 2.0            ## kneeling with the treat held out
const SOOTHE_RANGE := 8.0
const DC_BASE := 10
const DC_PER_LEVEL := 2
const BLOOM_DC := 2                 ## Bloomspawn are harder to reach
const FAIL_BADLY := 5               ## failing by this much is as loud as an alarm
const BOND_REACH := 2.5
const TOSS_RANGE := 8.0
const EATING_FOR := 6.0
const EATING_REACH := 5.0           ## beasts this near where it lands stop to eat
const FORAGE_DC := 12               ## a Ranger at camp, INT (Survival), once a night

# A companion's numbers: the Master of Hounds' hound, for every kind.
const HP_BASE := 5.0
const HP_PER_LEVEL := 5.0
const DEF_BASE := 11.0
const BITE := 3.5                   ## 1d6, + WIS
const ATK_BASE := 13                ## its ATK roll is the Ranger's: 14 at level 1, a point a level
const PACK_TACTICS := 1.15          ## the Ranger and their beast on the same foe
const PACK_REACH := 1.8
const PRONE_FOR := 1.0              ## a bitten quarry, Medium or smaller, goes down this long
const SMALL := ["Tiny", "Small", "Medium"]
const COORDINATED_EVERY := 4.0      ## Coordinated Hunt (level 4): the free bite, and the halved blow
const COORDINATED_REACH := 9.0
const NAMES: Array[String] = ["Ash", "Bramble", "Burr", "Cinder", "Fen", "Moss", "Rook", "Sorrel", "Thistle", "Wren", "Sedge", "Flint"]
const CALM := Color("9fc08a")


# --- Who ---

static func kind_of(f: Fighter) -> String:
	return String(f.data.get("race", ""))


## A pack that could take a treat: beasts and Bloomspawn, not Bloom-mad, not led by a boss or a person.
static func soothable(pack: Pack) -> bool:
	if pack.bloodthirsty or not TREATS.has(pack.race) or pack.race == "hound":
		return false
	var head := pack.leader()
	return head != null and not head.data.has("nemesis") and not head.data.get("boss", false)


## The pack sees you: beasts that could be soothed stop and watch for a moment, as people challenge.
static func wary(pack: Pack) -> bool:
	return soothable(pack) and pack.state == Pack.State.CALM


static func treat_for(race: String) -> String:
	return String(TREATS.get(race, ""))


static func has_treat(f: Fighter, race: String) -> bool:
	if f.pack == null or not TREATS.has(race):
		return false
	return f.pack.items().any(func(item: Dictionary) -> bool: return item.get("name", "") == TREATS[race])


static func is_ranger(f: Fighter) -> bool:
	return String(f.data.get("job", "")) == "Ranger" and not f.is_beast()


static func is_master(data: Dictionary) -> bool:
	return String(data.get("job", "")) == "Ranger" and String(data.get("sheet", {}).get("calling", "")) == SUBCLASS \
		and int(data.get("sheet", {}).get("level", 1)) >= RangerPaths.SUBCLASS_AT


## The test's DC: 10, 2 a level, and harder for Bloomspawn.
static func dc(pack: Pack) -> int:
	var head := pack.leader()
	var stats: Dictionary = Rulebook.monsters().get(String(head.data.get("monster", "")), {}) if head else {}
	return DC_BASE + DC_PER_LEVEL * int(stats.get("level", 1)) + (BLOOM_DC if stats.get("type", "") == "Bloomspawn" else 0)


## d20, the INT modifier die and the skill's proficiency die, rolled on the hero's own dice.
static func roll(data: Dictionary, skill: String, rng: RandomNumberGenerator) -> int:
	var total := rng.randi_range(1, 20)
	for sides: int in Journey.bonus_dice(data, skill):
		total += signi(sides) * rng.randi_range(1, absi(sides))
	return total


# --- Soothing ---

## The hold is done: the treat is eaten, and the test decides. "" when it was tried, or why it wasn't.
static func soothe(level: NodeLevel, pack: Pack, hero: Fighter) -> String:
	if not soothable(pack) or pack.parley_spent or not pack.state in [Pack.State.CALM, Pack.State.WARY]:
		return "They won't take it now"
	if not Exploits._use_up(hero, treat_for(pack.race)):
		return "No %s left" % treat_for(pack.race)
	pack.parley_spent = true  # one try a pack
	var need := dc(pack)
	var got := roll(hero.data, SKILL, hero.rng)
	if Heritage.trait_in(hero.data, "Friend to All Creatures"):
		got = maxi(got, roll(hero.data, SKILL, hero.rng))  # beasts take to them
	got = Luck.push(hero, got, need)
	var people: String = Enemies.PEOPLE[pack.race]
	if got >= need:
		Events.say("%s offers the %s (%d against %d). The %s settle." % [hero.display_name, treat_for(pack.race).to_lower(), got, need, people], CALM)
		Tension.add(Tension.PARLEY, "The beasts settle")
		for member in pack.active_members():
			mark_calm(member)
		pack.soothe()
		return ""
	Events.say("%s offers the %s (%d against %d). The %s take it, and come for you." % [hero.display_name, treat_for(pack.race).to_lower(), got, need, people], Color("c2452d"))
	if got <= need - FAIL_BADLY:
		Tension.add(Tension.ALARM, "The beasts are roused")
	pack.turn_hostile(hero)
	return ""


## A small sign over a soothed beast.
static func mark_calm(f: Fighter) -> void:
	if f.has_node("Calm"):
		return
	var sign := Label3D.new()
	sign.name = "Calm"
	sign.text = "calm"
	sign.modulate = CALM
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sign.pixel_size = 0.004
	sign.no_depth_test = true
	sign.position = Vector3.UP * 1.5
	f.add_child(sign)


# --- Distracting ---

## Thrown at the nearest beast of the pack: those near where it lands stop to eat. False if it wasn't.
static func toss(level: NodeLevel, pack: Pack, hero: Fighter) -> bool:
	var nearest: Fighter = null
	for member in pack.active_members():
		if nearest == null or hero.flat_distance(member) < hero.flat_distance(nearest):
			nearest = member
	if nearest == null or not Exploits._use_up(hero, treat_for(pack.race)):
		return false
	var at := level._ground(nearest.global_position + nearest.global_position.direction_to(hero.global_position) * 1.0)
	var bait := MeshInstance3D.new()
	var lump := BoxMesh.new()
	lump.size = Vector3(0.22, 0.12, 0.18)
	var look := StandardMaterial3D.new()
	look.albedo_color = TREAT_COLOR.get(treat_for(pack.race), Color.WHITE)
	lump.material = look
	bait.mesh = lump
	level.add_child(bait)
	bait.global_position = at + Vector3.UP * 0.06
	level.get_tree().create_timer(EATING_FOR).timeout.connect(bait.queue_free)
	var eaters := 0
	for member in pack.active_members():
		if member.flat_distance(nearest) <= EATING_REACH:
			member.set_meta("treat_at", at)
			member.add_effect("eating", EATING_FOR)
			member.target = null
			eaters += 1
	Events.say("%s throws the %s. %d of the %s stop to eat." % [hero.display_name, treat_for(pack.race).to_lower(), eaters, Enemies.PEOPLE[pack.race]], CALM)
	return true


# --- The companion ---

## The first hound, when someone becomes a Master of Hounds.
static func first_hound(sheet: CharacterSheet) -> void:
	sheet.beast = {"kind": "hound", "name": NAMES[absi(hash(sheet.name)) % NAMES.size()]}


static func name_for(seed_text: String, taken: Array) -> String:
	var start := absi(hash(seed_text)) % NAMES.size()
	for k in NAMES.size():
		var name := NAMES[(start + k) % NAMES.size()]
		if not name in taken:
			return name
	return NAMES[start]


## The dictionary Fighter.spawn takes, for a bonded beast at its Ranger's level: the hound's numbers on
## its own kind's body, moves and traits.
static func companion(bond: Dictionary, ranger: Dictionary) -> Dictionary:
	var kind := String(bond.get("kind", "hound"))
	var out: Dictionary = Enemies.data(kind).duplicate(true)
	var sheet := CharacterSheet.from_dict(ranger.sheet) if ranger.has("sheet") else null
	var level: int = sheet.level if sheet else 1
	var wis: float = float(sheet.value("WIS")) if sheet else 0.0
	out.name = String(bond.get("name", out.name))
	out.kind = kind
	out.hp = (HP_BASE + HP_PER_LEVEL * level) * HeroKits.HP_SCALE
	out.armor = maxf(DEF_BASE + wis - 10.0, 0.0) * Enemies.ARMOUR_PER_DEF
	out.atk = ATK_BASE + level
	out.damage = maxf(BITE + wis, 1.0) * HeroKits.HP_SCALE * float(out.atk) / 20.0 / float(Weapons.DATA[out.weapon].heavy.damage)
	out.speed = maxf(float(out.get("speed", 1.0)), 1.0)  # it keeps up
	out.minion = false
	out.block = 0.2
	for key: String in ["omen_move", "dormant", "lurks", "splits", "drains", "swarm", "elite", "elite_stats", "wont_stay_down", "cost", "band", "yields", "upgrade"]:
		out.erase(key)
	out.look = out.look.duplicate()
	out.look.collar = Color(ranger.get("look", {}).get("trim", CALM))
	return out


## Bonding one from a soothed pack: the beast walking with them now goes to the stable.
static func bond(sheet: CharacterSheet, kind: String) -> String:
	var taken: Array = sheet.kennel.map(func(b: Dictionary) -> String: return String(b.get("name", "")))
	if not sheet.beast.is_empty():
		taken.append(String(sheet.beast.get("name", "")))
		sheet.kennel.append(sheet.beast)
	var name := name_for(sheet.name + kind + str(sheet.kennel.size()), taken)
	sheet.beast = {"kind": kind, "name": name}
	return name


static func bondable(f: Fighter) -> bool:
	return f.id in BONDABLE and not f.data.get("elite", false) and not f.data.has("nemesis")


## On a blow landing from a beast: the Quarry Die on its Ranger's quarry, and a Medium one knocked down.
static func bite(source: Fighter, victim: Fighter, heavy: bool) -> float:
	if source == null or not source.is_beast() or not is_instance_valid(source.master) or source.master.singled_out != victim:
		return 0.0
	var size := String(Rulebook.monsters().get(String(victim.data.get("monster", "")), {}).get("size", "Medium"))
	if size in SMALL and victim.is_up():
		victim.stagger(PRONE_FOR)
	return ClassFeatures.quarry_die(source.master, victim) * (1.0 if heavy else ClassFeatures.LIGHT_SHARE)


## Pack Tactics: the Ranger and their beast both beside the same foe.
static func pack_tactics(source: Fighter, victim: Fighter) -> float:
	var partner: Fighter = null
	if source.is_beast():
		partner = source.master
	elif is_instance_valid(source.beast):
		partner = source.beast
	if partner and is_instance_valid(partner) and partner.is_up() and partner.flat_distance(victim) <= PACK_REACH and source.flat_distance(victim) <= PACK_REACH + 0.6:
		return PACK_TACTICS
	return 1.0


## Coordinated Hunt: the Ranger hits their quarry, and the beast beside it bites for free.
static func coordinated(ranger: Fighter, victim: Fighter) -> void:
	var beast := ranger.beast
	if ranger.feature("coordinated") <= 0.0 or not is_instance_valid(beast) or not beast.is_up() or ranger.singled_out != victim \
			or beast.flat_distance(victim) > PACK_REACH or beast.cooldown_left("coordinated") > 0.0 or not victim.is_up():
		return
	beast.cooldowns["coordinated"] = COORDINATED_EVERY
	victim.take_damage(float(beast.weapon.heavy.damage) * beast.damage_mult + ClassFeatures.quarry_die(ranger, victim), beast, String(beast.weapon.get("type", "Pierce")))
	Events.feature_used.emit(beast, victim, "COORDINATED", RangerPaths.HUNT)


## Coordinated Hunt: a blow on the beast, with its Ranger near, lands for half. Once every few seconds.
static func shielded(f: Fighter, amount: float) -> float:
	if not f.is_beast() or not is_instance_valid(f.master) or f.master.feature("coordinated") <= 0.0 or not f.master.is_up() \
			or f.master.flat_distance(f) > COORDINATED_REACH or f.master.cooldown_left("coordinated_guard") > 0.0:
		return amount
	f.master.cooldowns["coordinated_guard"] = COORDINATED_EVERY
	return amount * 0.5


## A Ranger at camp looks for a treat: their own beast's, or meat. The item's name, or "".
static func forage(data: Dictionary, rng: RandomNumberGenerator) -> String:
	if String(data.get("job", "")) != "Ranger" or roll(data, "INT (Survival)", rng) < FORAGE_DC:
		return ""
	var bond: Dictionary = data.get("sheet", {}).get("beast", {})
	return treat_for(String(Enemies.DATA.get(String(bond.get("kind", "")), {}).get("race", "wolf")))
