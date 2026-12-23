class_name Feats
## The Fighter's Feats, as duel moves. Passive feats work on their own; strikes are directional
## attacks (Abilities.DATA, with an "attack" block); the rest are abilities AbilityRunner fires.
## needs: what the weapon or shield in hand must be. The Superiority Die is a flat bonus,
## HeroKits.features().superiority, added where a feat adds it.

## kind: passive, strike or ability. level: the Fighter level it can be learned at.
const FIGHTER := {
	"reaping_strike": {"name": "Reaping Strike", "level": 1, "kind": "passive",
		"text": "Your blocked blows still cut through: half of the blow and your Superiority Die."},
	"riposte": {"name": "Riposte", "level": 1, "kind": "passive", "needs": "defensive",
		"text": "A parry opens a quick counter-strike that adds your Superiority Die. Needs a Defensive weapon in hand."},
	"sure_strike": {"name": "Sure Strike", "level": 1, "kind": "strike",
		"text": "A fast thrust that can't be parried, at a little less than a light blow."},
	"tide_of_iron": {"name": "Tide of Iron", "level": 1, "kind": "passive", "needs": "shield",
		"text": "Your heavy blows drive the foe back with your shield. Needs a shield."},
	"covering_attack": {"name": "Covering Attack", "level": 1, "kind": "strike",
		"text": "A barrage that turns the foe on you for 5 seconds, so a friend can get away."},
	"brute_strike": {"name": "Brute Strike", "level": 2, "kind": "strike",
		"text": "A slow, ringing blow that hits very hard, adding twice your Superiority Die."},
	"steel_serpent": {"name": "Steel Serpent Strike", "level": 2, "kind": "strike",
		"text": "A low stab at the leg: the foe is slowed and can't dodge for 4 seconds."},
	"unstoppable": {"name": "Unstoppable", "level": 2, "kind": "ability",
		"text": "Adrenaline: a buffer of health over your own, worn down as you spend stamina."},
	"villains_menace": {"name": "Villain's Menace", "level": 2, "kind": "strike",
		"text": "Find a weakness: for the rest of the fight, you deal your Superiority Die more to that foe."},
	"get_over_here": {"name": "Get Over Here", "level": 3, "kind": "ability",
		"text": "Pull the friend in most trouble to your side."},
	"rain_of_blows": {"name": "Rain of Blows", "level": 3, "kind": "passive", "needs": "finesse",
		"text": "Light chains don't stop while they keep landing, each swing a little weaker. Needs a Finesse weapon, spear or flail, and DEX 15."},
	"armor_piercing": {"name": "Armor-Piercing Thrust", "level": 4, "kind": "strike", "needs": "Pierce",
		"text": "A thrust through a weak point: the foe's armour turns less for the rest of the day. Stacks. Needs a Pierce weapon."},
	"crushing_blow": {"name": "Crushing Blow", "level": 4, "kind": "ability", "needs": "Crush",
		"text": "For 6 seconds your blows add your CON die and Superiority Die. Needs a Crush weapon."},
	"dance_of_steel": {"name": "Dance of Steel", "level": 4, "kind": "strike", "needs": "Slash",
		"text": "A quick figure-eight cut that slows the foe for 3 seconds. Needs a Slash weapon or a polearm."},
	"sweeping_blow": {"name": "Sweeping Blow", "level": 4, "kind": "strike", "needs": "Sweep",
		"text": "One full-circle cleave through everyone around you. Needs a Slash or Rend weapon."},
	"crack_the_shell": {"name": "Crack the Shell", "level": 5, "kind": "strike",
		"text": "A blow through the armour that leaves the foe bleeding."},
	"dizzying_blow": {"name": "Dizzying Blow", "level": 5, "kind": "strike",
		"text": "A crack on the head: little damage, but the foe can't move for 2 seconds."},
	"rain_of_steel": {"name": "Rain of Steel", "level": 5, "kind": "ability",
		"text": "For 4 seconds, anyone who comes within reach is struck: half a light blow and your Superiority Die."},
}
## What an AI Fighter learns first, and a new Fighter starts with.
const PREFERRED: Array[String] = ["sure_strike", "tide_of_iron", "reaping_strike", "covering_attack", "brute_strike",
	"villains_menace", "unstoppable", "steel_serpent", "get_over_here", "sweeping_blow", "crushing_blow",
	"armor_piercing", "dance_of_steel", "crack_the_shell", "rain_of_steel", "dizzying_blow", "riposte", "rain_of_blows"]
const CALLINGS := {
	"Professional Soldier": "In Fighter gear, your blows land harder and your armour turns more, by the Superiority Die. A d6 at level 5.",
	"Ironclad Protector": "Advanced armour from level 1, and every hit you take is 8 health less (24 at level 5), never below a quarter of it.",
}
## The Fighter's subclasses, from level 3 (CharacterSheet.subclass). What they do is in war_paths.gd.
const SUBCLASSES := {
	"Warmonger": "Student of War: three more Feats. War Dice (3, 4 at level 5, back when a node is secured): a feat strike that lands spends one to add the Superiority Die again and frighten the foe; Second Wind spends one to heal it more; with Action Surge spent, 2 use it again, once a node. Combat Supremacy (level 5): feats add the Superiority Die twice. Turn the Tide (level 5): a kill gives a War Die back, and friends near you hit harder for a moment.",
	"Champion": "Improved Critical: 1 in 10 of your blows that land is a critical, for double. Remarkable Athlete: a d4 on STR, DEX and CON tests on the road and in town. Survivor (level 5): at half health or less, you heal every few seconds.",
	"Guardian": "With a shield in hand. Shield Wall: friends beside you are harder to hurt. Interpose: shield raised, a blow at a friend beside you strikes you instead, the Superiority Die less. Hold the Line: a foe you hit as it moves away is rooted a moment. Unbroken (level 5): you and friends beside you can't be pushed, and once a node an interposed blow does half.",
	"Exalted": "Exalted Strike: every few seconds, a hit adds the Superiority Die in holy light, twice on the undead and demons. Herald's Presence: friends near you fill with dread slower; trained in ATT (Divinity). Ascendant (level 5): Action Surge makes you blaze for 30 seconds: you light the way, every hit is exalted, and friends near you heal.",
	"Kensei": "Two Kensei weapons from the Fighter Arsenal. With one in hand: +1 Defense, and every few seconds a hit adds the Superiority Die. Agile Parry: a parry gives +2 Defense for 4 seconds. One with the Blade (level 5): every few seconds, a blocked blow still lands for half.",
}
const SUBCLASS_AT := 3
const STUDENT := 3                 ## Student of War: Feats on top
const WAR_DICE := [0, 0, 3, 3, 4]
const WAR_FEAR := 2.0              ## Break Their Will: seconds frightened
const TIDE_FOR := 4.0
const TIDE := 1.1                  ## Turn the Tide: a friend's next blow
const CRIT_CHANCE := 0.1           ## Improved Critical
const GUARD_REACH := 2.0           ## Shield Wall, Interpose, Unbroken
const WALL_DEFENSE := 1.0
const HOLD_ROOT := 1.0
const HERALD_REACH := 3.0
const ASCENDANT_FOR := 30.0
const ASCENDANT_REACH := 3.0
const ASCENDANT_HEAL := 2.5        ## 1d4 every few seconds
const KENSEI_DEFENSE := 1.0
const AGILE_DEFENSE := 2.0
const REAPED := 0.5                ## of a blocked blow, with the Superiority Die
const RIPOSTE_FOR := 1.5           ## seconds a parry leaves the counter open
const RIPOSTE_QUICK := 0.7
const TIDE_PUSH := 7.0
const COVERED_FOR := 5.0
const HOBBLED := 0.6               ## share of their pace a hobbled fighter keeps
const RAIN_FALLS := 0.85           ## each swing past the usual chain keeps this much of the last
const RAIN_LONGEST := 8
const PIERCED := 0.04              ## armour lost to each Armor-Piercing Thrust
const SURGE_QUICK := 0.67          ## Action Surge: windups take this share
const SURGE_FOR := 6.0
const STEEL_REACH := 2.3
const STEEL_EVERY := 0.6           ## seconds before Rain of Steel strikes the same foe again
const PULL_REACH := 15.0


static func known(id: String) -> bool:
	return FIGHTER.has(id)


static func feat_name(id: String) -> String:
	return FIGHTER[id].name


## How many a Fighter knows at a level: 2, then one more a level; three more for a Warmonger.
static func count(level: int, subclass := "") -> int:
	return level + 1 + (STUDENT if subclass == "Warmonger" and level >= SUBCLASS_AT else 0)


## Learnable at this level, best first.
static func open_at(level: int) -> Array[String]:
	var out: Array[String] = []
	for id in PREFERRED:
		if int(FIGHTER[id].level) <= level:
			out.append(id)
	return out


## Does the gear in hand let this feat work? tags: from HeroKits.worn_numbers().
static func ready(id: String, tags: Dictionary) -> bool:
	match String(FIGHTER.get(id, {}).get("needs", "")):
		"":
			return true
		"defensive":
			return tags.get("defensive", false)
		"shield":
			return tags.get("shield", false)
		"finesse":
			return tags.get("finesse", false) and tags.get("dex", 0) >= 15
		"Sweep":
			return "Slash" in tags.get("types", []) or "Rend" in tags.get("types", [])
		"Slash":
			return "Slash" in tags.get("types", []) or tags.get("polearm", false)
		var type:
			return type in tags.get("types", [])


static func refusal(id: String) -> String:
	match String(FIGHTER[id].get("needs", "")):
		"defensive": return "%s needs a Defensive weapon in hand" % feat_name(id)
		"shield": return "%s needs a shield" % feat_name(id)
		"finesse": return "%s needs a Finesse weapon, spear or flail, and DEX 15" % feat_name(id)
		"Sweep": return "%s needs a Slash or Rend weapon" % feat_name(id)
		var type: return "%s needs a %s weapon" % [feat_name(id), type]


## A feat strike landed.
static func on_hit(f: Fighter, victim: Fighter, swing: Attack) -> void:
	match swing.feat:
		"covering_attack":
			if victim.brain and victim.brain.has_method("taunt"):
				victim.brain.taunt(f, COVERED_FOR)
		"steel_serpent":
			victim.add_effect("hobbled", 4.0)
		"villains_menace":
			f.menaced = victim
			Events.feature_used.emit(f, victim, "WEAKNESS", Color("e0913a"))
		"armor_piercing":
			victim.armor_lost += PIERCED
		"dance_of_steel":
			victim.add_effect("hobbled", 3.0)
		"crack_the_shell":
			victim.add_effect("bleed", 6.0)
		"dizzying_blow":
			victim.add_effect("rooted", 2.0)
	WarPaths.feat_landed(f, victim, swing)
