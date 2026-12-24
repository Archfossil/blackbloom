class_name Grit
## How long denizens last: more health than the tabletop's ×8, poise that shrugs off light blows,
## and swarms of Minions that break and run once half of them are down. See docs/DESIGN.md (Tougher fights).

## Health on top of the ×8 every body has, by monster role. An elite (a pack's leader, a boss) takes ELITE.
const HEALTH := {"Minion": 1.0, "Standard": 1.5, "Brute": 1.5}
const ELITE := 2.0
## Longer fights would mean more blows taken, so the tougher ones hit a little softer (balance).
const DAMAGE := {"Minion": 1.0, "Standard": 0.8, "Brute": 0.8}
const ELITE_DAMAGE := 0.75

## A denizen's poise is this share of its health. Light blows wear it down, and it breaks into a stagger.
const POISE := 0.06
const ELITE_POISE := 0.1
const HEAVY_POISE := 2.0          ## a heavy wears poise this much faster, where it doesn't stagger outright
const POISE_BACK := 3.0           ## seconds without a blow and it's whole again

## Swarms: this many Minions or more in one pack.
const SWARM := 4
const HOWL := 1.6                 ## seconds a swarm howls and bangs its blades before it rushes you
const BREAK_AT := 0.5             ## the share of a swarm down when the rest may run
const MOST_MINIONS := 9           ## a swarm's cap: three budget points' worth


static func health_mult(entry: Dictionary, role: String) -> float:
	return ELITE if entry.get("elite", false) else float(HEALTH.get(role, 1.5))


static func damage_mult(entry: Dictionary, role: String) -> float:
	return ELITE_DAMAGE if entry.get("elite", false) else float(DAMAGE.get(role, 0.8))


## Fills a fresh denizen's poise. Heroes, Minions and Nemeses have none, and stagger as ever.
static func ready(f: Fighter) -> void:
	f.max_poise = 0.0
	if f.faction != Fighter.Faction.DENIZEN or f.data.get("minion", false) or f.data.has("nemesis"):
		return
	f.max_poise = f.max_hp * (ELITE_POISE if f.data.get("elite", false) else POISE)
	f.poise = f.max_poise


## A blow landed for `dealt`. True if the denizen keeps its feet. A heavy staggers any but an elite.
static func withstands(f: Fighter, swing: Attack, dealt: float) -> bool:
	if f.max_poise <= 0.0:
		return false
	f.poise_quiet = 0.0
	if swing.heavy and not f.data.get("elite", false):
		f.poise = f.max_poise
		return false
	f.poise -= dealt * (HEAVY_POISE if swing.heavy else 1.0)
	if f.poise > 0.0:
		return true
	f.poise = f.max_poise
	return false


static func tick(f: Fighter, delta: float) -> void:
	if f.max_poise <= 0.0 or f.poise >= f.max_poise:
		return
	f.poise_quiet += delta
	if f.poise_quiet >= POISE_BACK:
		f.poise = f.max_poise


## A pack's ids with Minions past the cap left out.
static func thin(ids: Array[String]) -> Array[String]:
	var out: Array[String] = []
	var minions_in := 0
	for id in ids:
		if Enemies.DATA[id].get("band", 1) > 1:
			minions_in += 1
			if minions_in > MOST_MINIONS:
				continue
		out.append(id)
	return out


static func minions(pack: Pack) -> Array[Fighter]:
	return pack.members.filter(func(m: Fighter) -> bool: return m.data.get("minion", false))


static func is_swarm(pack: Pack) -> bool:
	return minions(pack).size() >= SWARM


## A swarm turns on you: it howls first, which is the moment to back off or shut a door.
static func howl(pack: Pack) -> void:
	if not is_swarm(pack):
		return
	for member in pack.active_members():
		member.add_effect("howling", HOWL)
	Events.say("The %s howl and bang their blades" % Enemies.PEOPLE.get(pack.race, "pack").to_lower(), Color("e0913a"))


## One of a swarm fell. Once half are down, each still standing may lose its nerve and run.
static func fell(pack: Pack, rng: RandomNumberGenerator) -> void:
	if pack.broken or not is_swarm(pack):
		return
	var all := minions(pack)
	var down := all.filter(func(m: Fighter) -> bool: return not m.is_up())
	if float(down.size()) < float(all.size()) * BREAK_AT:
		return
	pack.broken = true
	var ran := 0
	for member in pack.active_members():
		if member.data.get("minion", false) and rng.randf() > float(member.data.get("courage", 0.5)):
			member.brain.flee()
			ran += 1
	if ran:
		Events.say("The rest of the %s break and run" % Enemies.PEOPLE.get(pack.race, "pack").to_lower(), Color("9fc08a"))
