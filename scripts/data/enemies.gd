class_name Enemies
## Denizens. Health, defence and damage come from the wiki's Monster Index (data/rules/monsters.json);
## this file adds what a tabletop stat block can't say: how they move, read you and fight.
## Always take one from data(), which has both halves. DATA alone has no health.
##
## monster, attack = the wiki entry, and which of its attacks the weapon stands for.
## elite_stats = what changes for the entry's leader (its Elite section).
## block/parry = chance to answer a swing it sees coming. react = seconds to read it.
## yields = once badly hurt it may give up, as long as no leader is watching.
## drains = its clean hits take room for health until the hero camps: see Fighter._drain().
## heavy_stagger, splits, wont_stay_down = see Fighter. swarm = one more of them may attack at once.
## mute = never the one to talk. dormant = stands still until disturbed; lurks = and can't be seen.
## omen_move = what it does with a point of the dungeon's Omen, once per pack: `brings` more (`roll`: 1 to that many of
## the first, `delay`: seconds till they come), `raises` its dead, `scatter`, `form_up`, `frenzy`, or `drops` (at_start: as
## the fight begins, not after a while).
## slippery, pack_hunter, shield_wall, raises_atk (a leader's), grabs, engulfs, webs = see MonsterMoves.
## cost = how much of a pack's threat budget it uses. band = how many bodies that buys.
## upgrade = the wiki's Elite section for any of its kind, met while Tension is at least `at` (the tabletop's Tension N+
## at N x 10): `hp` more tabletop health and `adds` to the entry. See data(). Not the `elite` of a pack's leader.
## hurls = rocks at anyone out of reach (EnemyBrain._hurl), the club close up.
## lightshy = hangs back at the edge of a lit lantern or torch a few seconds before it rushes in (EnemyBrain._balks).
## silver_burns = a silvered edge (CharacterSheet.silvered) cuts it for half again (Fighter._taken_from).
## blunted = a share of its tabletop damage: a level 5 or 6 monster on the road would take a hero from full in one
## heavy, and a heavy is a single blow here, not a round's worth (balance).
## reassembles, corrodes, keeps_distance, volley = see NodeLevel._reassemble, MonsterMoves.corrode, EnemyBrain._keep_distance,
## Pack._volley. raises_only = a leader's +1 ATK goes only to these.

const HP_SCALE := HeroKits.HP_SCALE
const ARMOUR_PER_DEF := 0.02      ## each point of DEF over 10 turns this share of a hit

const DATA := {
	"goblin_cutter": {
		"monster": "Goblin Raider", "attack": "Jagged Knife", "race": "goblin", "stamina": 70.0, "speed": 1.08, "weapon": "rusty_cleaver",
		"block": 0.25, "parry": 0.0, "react": 0.3, "heavy": 0.25, "rest": [1.1, 2.2], "cost": 1, "band": 3, "noise": 0.7,
		"dirs": [1.0, 1.4, 0.4, 1.4], "courage": 0.35, "slippery": true,
		"omen_move": {"text": "The goblins scatter", "scatter": true},
		"look": {"body": Color("4a4327"), "trim": Color("6d3f22"), "skin": Color("5f7a3a"), "scale": 0.78, "bulk": 0.85, "helm": false, "eyes": Color("e8c93c"), "people": "goblin"},
	},
	"goblin_spear": {
		"monster": "Goblin Raider", "attack": "Jagged Knife", "race": "goblin", "stamina": 70.0, "speed": 1.0, "weapon": "gutting_spear",
		"block": 0.2, "parry": 0.0, "react": 0.32, "heavy": 0.3, "rest": [1.3, 2.4], "cost": 1, "band": 3, "noise": 0.7,
		"dirs": [0.5, 0.4, 3.0, 0.4], "courage": 0.4, "slippery": true,
		"omen_move": {"text": "The goblins scatter", "scatter": true},
		"look": {"body": Color("3b3a30"), "trim": Color("7c6a3d"), "skin": Color("6f8443"), "scale": 0.8, "bulk": 0.8, "helm": true, "eyes": Color("e8c93c"), "people": "goblin"},
	},
	"goblin_boss": {
		"name": "Goblin Boss", "elite_stats": {"hp": 10, "def": 13, "damage": 4.5, "role": "Standard"},
		"monster": "Goblin Raider", "attack": "Jagged Knife", "race": "goblin", "stamina": 95.0, "speed": 1.05, "weapon": "rusty_cleaver",
		"block": 0.4, "parry": 0.12, "react": 0.25, "heavy": 0.35, "rest": [0.8, 1.7], "cost": 2, "noise": 0.8,
		"dirs": [1.0, 1.3, 0.7, 1.3], "courage": 0.6, "elite": true, "slippery": true, "raises_atk": true,
		"look": {"body": Color("5b2f2a"), "trim": Color("9b7a35"), "skin": Color("5f7a3a"), "scale": 0.92, "bulk": 1.05, "helm": true, "eyes": Color("ffb02a"), "people": "goblin", "pauldrons": true},
	},
	"hobgoblin": {
		"monster": "Hobgoblin", "attack": "Longsword", "race": "goblin", "stamina": 100.0, "speed": 0.98, "weapon": "hob_sword",
		"block": 0.5, "parry": 0.08, "react": 0.26, "heavy": 0.3, "rest": [1.0, 2.0], "cost": 2, "noise": 1.1,
		"dirs": [1.0, 1.1, 0.9, 1.1], "courage": 0.85, "shield_wall": true, "volley": true,
		"omen_move": {"text": "The hobgoblins form up", "form_up": true},
		"look": {"body": Color("4c4a4d"), "trim": Color("7a2c26"), "skin": Color("8a6a3a"), "scale": 1.02, "bulk": 1.1, "helm": true, "eyes": Color("e8c93c"), "people": "hobgoblin", "pauldrons": true},
	},
	# Leads a warband with hobgoblins in it from Tension 70 (the wiki's Profile 7+), instead of the Goblin Boss.
	"hobgoblin_warlord": {
		"name": "Hobgoblin Warlord", "elite_stats": {"level": 4, "hp": 40, "def": 16, "atk": 17, "damage": 11.0},
		"monster": "Hobgoblin", "attack": "Longsword", "race": "goblin", "stamina": 130.0, "speed": 0.98, "weapon": "hob_sword",
		"block": 0.6, "parry": 0.18, "react": 0.22, "heavy": 0.45, "rest": [0.7, 1.5], "cost": 4, "noise": 1.3,
		"dirs": [1.2, 1.0, 1.0, 1.0], "courage": 1.0, "elite": true, "shield_wall": true, "volley": true,
		"raises_atk": true, "raises_only": ["hobgoblin"],
		"look": {"body": Color("2e2c30"), "trim": Color("9b7a35"), "skin": Color("7a5a30"), "scale": 1.14, "bulk": 1.25, "helm": true, "eyes": Color("ffb02a"), "people": "hobgoblin", "pauldrons": true, "cloak": 0.9},
	},
	"bandit": {
		"monster": "Bandit", "attack": "Short Sword", "race": "bandit", "stamina": 90.0, "speed": 1.03, "weapon": "rusty_cleaver",
		"block": 0.35, "parry": 0.05, "react": 0.28, "heavy": 0.3, "rest": [1.0, 2.1], "cost": 1, "noise": 0.9,
		"dirs": [1.0, 1.2, 0.9, 1.2], "courage": 0.5, "yields": true,
		"omen_move": {"text": "More bandits step out of hiding", "brings": ["bandit"], "roll": 4},
		"look": {"body": Color("4b3d33"), "trim": Color("6e2f2a"), "skin": Color("b08767"), "scale": 1.0, "bulk": 1.0, "helm": false, "eyes": Color(0, 0, 0), "hood": true, "mask": true},
	},
	"pit_fighter": {
		"name": "Pit Fighter", "monster": "House Soldier", "attack": "Spear", "race": "arena", "stamina": 120.0, "speed": 1.05,
		"weapon": "soldier_sword", "block": 0.45, "parry": 0.15, "react": 0.24, "heavy": 0.4, "rest": [0.8, 1.6], "cost": 1,
		"noise": 1.0, "dirs": [1.0, 1.1, 1.0, 1.1], "courage": 1.0, "spares": true,
		"look": {"body": Color("6a2a22"), "trim": Color("e8c45a"), "skin": Color("b08767"), "scale": 1.0, "bulk": 1.1, "helm": true, "eyes": Color(0, 0, 0)},
	},
	"watchman": {
		"name": "Watchman", "monster": "House Soldier", "attack": "Spear", "race": "watch", "stamina": 110.0, "speed": 1.0,
		"weapon": "soldier_sword", "block": 0.5, "parry": 0.1, "react": 0.25, "heavy": 0.35, "rest": [0.9, 1.8], "cost": 1,
		"noise": 1.0, "dirs": [1.0, 1.0, 1.0, 1.0], "courage": 1.0, "spares": true, "surrenders": true,
		"look": {"body": Color("3e4a5c"), "trim": Color("b89a4a"), "skin": Color("b08767"), "scale": 1.0, "bulk": 1.05, "helm": true, "eyes": Color(0, 0, 0), "tabard": true},
	},
	"bandit_captain": {
		"name": "Bandit Captain", "elite_stats": {"hp": 28, "def": 15, "atk": 16, "damage": 9.0},
		"monster": "Bandit", "attack": "Short Sword", "race": "bandit", "stamina": 115.0, "speed": 1.03, "weapon": "soldier_sword",
		"block": 0.55, "parry": 0.15, "react": 0.23, "heavy": 0.4, "rest": [0.8, 1.6], "cost": 3, "noise": 1.0,
		"dirs": [1.0, 1.1, 1.0, 1.1], "courage": 0.9, "elite": true,
		"look": {"body": Color("2f3542"), "trim": Color("9b7a35"), "skin": Color("a57c5c"), "scale": 1.05, "bulk": 1.12, "helm": true, "eyes": Color(0, 0, 0), "pauldrons": true, "cloak": 0.8},
	},
	"orc_raider": {
		"name": "Orc Raider", "monster": "Orc", "attack": "Greataxe", "race": "orc", "stamina": 100.0, "speed": 0.95, "weapon": "orc_axe",
		"block": 0.45, "parry": 0.08, "react": 0.26, "heavy": 0.4, "rest": [0.9, 1.9], "cost": 2, "noise": 1.1,
		"dirs": [1.3, 1.0, 0.7, 1.0], "courage": 0.85,
		"omen_move": {"text": "The orcs' blood is up: whoever sees one fall swings at once", "frenzy": true},
		"look": {"body": Color("3d3230"), "trim": Color("5c5c60"), "skin": Color("53644f"), "scale": 1.12, "bulk": 1.3, "helm": false, "eyes": Color("e2552f"), "people": "orc"},
	},
	"orc_captain": {
		"name": "Orc Warchief", "elite_stats": {"hp": 28, "atk": 16},
		"monster": "Orc", "attack": "Greataxe", "race": "orc", "stamina": 130.0, "speed": 0.92, "weapon": "war_maul",
		"block": 0.55, "parry": 0.18, "react": 0.22, "heavy": 0.5, "rest": [0.7, 1.5], "cost": 4, "noise": 1.3,
		"dirs": [1.4, 1.0, 1.0, 1.0], "courage": 1.0, "elite": true, "raises_atk": true,
		"look": {"body": Color("2b2427"), "trim": Color("9b7a35"), "skin": Color("47584a"), "scale": 1.25, "bulk": 1.45, "helm": true, "eyes": Color("ff5a2a"), "people": "orc", "pauldrons": true},
	},
	# --- The Harrow Barrow ---
	"giant_rat": {
		"monster": "Giant Rat", "attack": "Bite", "race": "rat", "stamina": 60.0, "speed": 1.15, "weapon": "rat_teeth",
		"block": 0.0, "parry": 0.0, "react": 0.3, "heavy": 0.2, "rest": [0.8, 1.8], "cost": 1, "noise": 0.4,
		"dirs": [1.0, 1.0, 1.6, 1.0], "courage": 0.2, "swarm": true,
		"omen_move": {"text": "More rats pour out of the walls", "brings": ["giant_rat"], "roll": 6},
		"look": {"form": "rat", "body": Color("4a4038"), "skin": Color("a07a70"), "scale": 0.8, "eyes": Color("e0503a")},
	},
	"rat_king": {
		"name": "Rat King", "elite_stats": {"hp": 10, "def": 13, "damage": 4.5, "role": "Standard"},
		"monster": "Giant Rat", "attack": "Bite", "race": "rat", "stamina": 90.0, "speed": 1.1, "weapon": "rat_teeth",
		"block": 0.0, "parry": 0.0, "react": 0.3, "heavy": 0.35, "rest": [0.7, 1.4], "cost": 2, "noise": 0.6,
		"dirs": [1.0, 1.0, 1.6, 1.0], "courage": 0.6, "swarm": true, "elite": true, "disease": "rat_fever",
		"look": {"form": "rat", "body": Color("2f2a2c"), "skin": Color("a07a70"), "scale": 1.25, "crown": true, "eyes": Color("ffb02a")},
	},
	# --- The Wolfswood ---
	"wolf": {
		"monster": "Wolf", "attack": "Bite", "race": "wolf", "stamina": 75.0, "speed": 1.25, "weapon": "wolf_teeth",
		"block": 0.0, "parry": 0.0, "react": 0.28, "heavy": 0.3, "rest": [0.7, 1.5], "cost": 2, "noise": 0.5,
		"dirs": [1.0, 1.3, 1.3, 1.3], "courage": 0.5, "swarm": true, "pack_hunter": true,
		"omen_move": {"text": "A howl, and more wolves answer it", "brings": ["wolf"], "roll": 4, "delay": 6.0},
		"look": {"form": "wolf", "body": Color("5a5650"), "skin": Color("3a3632"), "scale": 0.85, "eyes": Color("e8c040")},
	},
	# A hero's horse, on the road (Mounts). Never met as a foe. A Warhorse is the wiki's level 2.
	"horse": {
		"name": "Riding Horse", "monster": "Horse", "attack": "Hooves", "race": "horse", "stamina": 220.0, "speed": 1.0, "weapon": "horse_hooves",
		"block": 0.0, "parry": 0.0, "react": 0.3, "heavy": 0.3, "rest": [0.8, 1.6], "cost": 1, "noise": 0.6,
		"dirs": [1.0, 1.0, 1.0, 1.0], "courage": 0.2,
		"look": {"form": "horse", "model": "horse", "body": Color("6b4a30"), "skin": Color("2a1e18"), "scale": 1.0, "eyes": Color("1a1410")},
	},
	"warhorse": {
		"name": "Warhorse", "monster": "Horse", "attack": "Hooves", "race": "horse", "stamina": 260.0, "speed": 1.0, "weapon": "horse_hooves",
		"block": 0.0, "parry": 0.0, "react": 0.3, "heavy": 0.3, "rest": [0.8, 1.6], "cost": 1, "noise": 0.6,
		"dirs": [1.0, 1.0, 1.0, 1.0], "courage": 0.6, "elite_stats": {"hp": 20, "def": 13, "atk": 15},
		"look": {"form": "horse", "model": "horse", "body": Color("3a2a20"), "skin": Color("1a1410"), "scale": 1.06, "eyes": Color("1a1410")},
	},
	# A Master of Hounds' hound (Beasts). Never met as a foe.
	"hound": {
		"monster": "Hound", "attack": "Bite", "race": "hound", "stamina": 80.0, "speed": 1.2, "weapon": "wolf_teeth",
		"block": 0.0, "parry": 0.0, "react": 0.26, "heavy": 0.3, "rest": [0.6, 1.3], "cost": 1, "noise": 0.5,
		"dirs": [1.0, 1.3, 1.3, 1.3], "courage": 0.8,
		"look": {"form": "wolf", "body": Color("6a4a32"), "skin": Color("3a2a1e"), "scale": 0.8, "eyes": Color("d8b070")},
	},
	# --- The Grasslands and the Wolfswood, batch 2 ---
	"house_soldier": {
		"name": "House Soldier", "monster": "House Soldier", "attack": "Spear", "race": "house", "stamina": 110.0, "speed": 0.95,
		"weapon": "gutting_spear", "block": 0.5, "parry": 0.1, "react": 0.25, "heavy": 0.35, "rest": [0.9, 1.8], "cost": 2,
		"noise": 1.0, "dirs": [1.2, 1.0, 1.0, 1.0], "courage": 0.9, "shield_wall": true,
		"look": {"body": Color("3a4a3a"), "trim": Color("c8b070"), "skin": Color("b08767"), "scale": 1.0, "bulk": 1.08, "helm": true, "eyes": Color(0, 0, 0), "tabard": true},
	},
	"lion": {
		"monster": "Lion", "attack": "Claws", "race": "lion", "stamina": 100.0, "speed": 1.2, "weapon": "hound_jaws",
		"block": 0.0, "parry": 0.0, "react": 0.26, "heavy": 0.35, "rest": [0.7, 1.5], "cost": 2, "noise": 0.4,
		"dirs": [1.0, 1.3, 1.3, 1.3], "courage": 0.7, "pack_hunter": true, "pounces": true,
		"look": {"form": "beast", "model": "lion", "body": Color("b08a50"), "skin": Color("6a4a28"), "scale": 1.0, "eyes": Color("e8c040")},
	},
	"centaur": {
		"monster": "Centaur", "attack": "Lance", "race": "centaur", "stamina": 160.0, "speed": 1.15, "weapon": "gutting_spear",
		"block": 0.2, "parry": 0.1, "react": 0.25, "heavy": 0.45, "rest": [0.8, 1.6], "cost": 3, "noise": 0.9,
		"dirs": [1.3, 1.0, 1.0, 1.0], "courage": 0.8, "pounces": true,
		"look": {"form": "horse", "model": "centaur", "body": Color("7a5a3a"), "skin": Color("3a2a1e"), "scale": 1.0, "eyes": Color("1a1410")},
	},
	"griffon": {
		"monster": "Griffon", "attack": "Talons", "race": "griffon", "stamina": 180.0, "speed": 1.1, "weapon": "hound_jaws",
		"block": 0.0, "parry": 0.0, "react": 0.24, "heavy": 0.5, "rest": [0.8, 1.6], "cost": 4, "noise": 0.8,
		"dirs": [1.2, 1.1, 1.1, 1.1], "courage": 0.9, "flies": true,
		"look": {"form": "beast", "model": "griffon", "body": Color("8a6a40"), "skin": Color("e8e0d0"), "scale": 1.0, "eyes": Color("e8a030")},
	},
	"werewolf": {
		"name": "The Thing in the Wolfswood", "monster": "Werewolf", "attack": "Claws", "race": "werewolf", "stamina": 180.0, "speed": 1.2,
		"weapon": "ghoul_claws", "block": 0.0, "parry": 0.0, "react": 0.22, "heavy": 0.45, "rest": [0.6, 1.3], "cost": 4, "noise": 0.6,
		"dirs": [1.2, 1.2, 1.2, 1.2], "courage": 1.0, "pounces": true, "disease": "lycanthropy", "howls": true, "howl_word": "howls, and the woods go quiet",
		"look": {"form": "beast", "model": "werewolf", "body": Color("3a3430"), "skin": Color("5a4a40"), "scale": 1.0, "eyes": Color("e8d040")},
	},
	"unicorn": {
		"monster": "Unicorn", "attack": "Horn", "race": "unicorn", "stamina": 200.0, "speed": 1.2, "weapon": "horse_hooves",
		"block": 0.0, "parry": 0.0, "react": 0.25, "heavy": 0.4, "rest": [0.8, 1.6], "cost": 4, "noise": 0.3,
		"dirs": [1.0, 1.0, 1.0, 1.0], "courage": 1.0,
		"look": {"form": "horse", "model": "unicorn", "body": Color("eeeae2"), "skin": Color("c8c8d8"), "scale": 1.0, "eyes": Color("4a5a8a")},
	},
	# --- The Goathorns ---
	"ogre": {
		"monster": "Ogre", "attack": "Greatclub", "race": "ogre", "stamina": 150.0, "speed": 0.9, "weapon": "ogre_club",
		"block": 0.15, "parry": 0.0, "react": 0.32, "heavy": 0.5, "rest": [1.0, 2.0], "cost": 4, "noise": 1.2,
		"dirs": [1.4, 1.0, 0.8, 1.0], "courage": 1.0, "heavy_stagger": 1.0, "hurls": true,
		"look": {"body": Color("5a4630"), "trim": Color("7a5a3e"), "skin": Color("8a7a62"), "scale": 1.7, "bulk": 1.8, "helm": false, "eyes": Color("e0a040")},
	},
	"troll": {
		"monster": "Troll", "attack": "Claws", "race": "troll", "stamina": 170.0, "speed": 1.0, "weapon": "ghoul_claws",
		"block": 0.0, "parry": 0.0, "react": 0.28, "heavy": 0.45, "rest": [0.8, 1.6], "cost": 5, "noise": 1.0,
		"dirs": [1.2, 1.2, 1.0, 1.2], "courage": 1.0, "heavy_stagger": 0.8, "blunted": 0.6,
		"look": {"body": Color("3a4a38"), "trim": Color("4a3a2a"), "skin": Color("5a7058"), "scale": 1.8, "bulk": 1.35, "helm": false, "eyes": Color("d8e040")},
	},
	"giant": {
		"name": "Giant", "monster": "Giant", "attack": "Greatclub", "race": "giant", "stamina": 220.0, "speed": 0.85, "weapon": "giant_club",
		"block": 0.25, "parry": 0.05, "react": 0.3, "heavy": 0.5, "rest": [1.1, 2.0], "cost": 6, "noise": 1.5,
		"dirs": [1.4, 1.0, 1.0, 1.0], "courage": 1.0, "heavy_stagger": 1.4, "hurls": true, "blunted": 0.52,
		"look": {"body": Color("6a4a32"), "trim": Color("a8322c"), "skin": Color("b0805e"), "scale": 2.3, "bulk": 1.5, "helm": false, "eyes": Color("2a1e18")},
	},
	"wyvern": {
		"monster": "Wyvern", "attack": "Stinger", "race": "wyvern", "stamina": 180.0, "speed": 1.1, "weapon": "wyvern_sting",
		"block": 0.0, "parry": 0.0, "react": 0.24, "heavy": 0.5, "rest": [0.8, 1.6], "cost": 5, "noise": 0.9,
		"dirs": [1.3, 1.0, 1.0, 1.0], "courage": 1.0, "flies": true, "blunted": 0.8,
		"look": {"form": "beast", "model": "wyvern", "body": Color("5a4a3a"), "skin": Color("8a3a2a"), "scale": 1.0, "eyes": Color("e8c040")},
	},
	# --- The Deep Workings: the night shift, taken by the Bloom, and what woke under them ---
	"taken_miner": {
		"name": "Taken Miner", "monster": "Zombie", "attack": "Slam", "race": "workings", "stamina": 110.0, "speed": 0.7, "weapon": "miner_pick",
		"block": 0.05, "parry": 0.0, "react": 0.38, "heavy": 0.45, "rest": [1.0, 2.0], "cost": 2, "noise": 1.0,
		"dirs": [1.4, 1.0, 0.6, 1.0], "courage": 9.0, "mute": true, "wont_stay_down": true, "lightshy": true, "silver_burns": true,
		"omen_move": {"text": "More of the night shift come up out of the dark", "brings": ["taken_miner"], "roll": 4},
		"look": {"body": Color("4a4238"), "trim": Color("6a5030"), "skin": Color("7a7a64"), "scale": 1.0, "bulk": 1.08, "helm": true, "eyes": Color("b98ad9"),
			"people": "dead", "hunch": 0.3},
	},
	"deep_ghoul": {
		"name": "Ghoul of the Deeps", "monster": "Ghoul", "attack": "Claws", "race": "workings", "stamina": 120.0, "speed": 1.12, "weapon": "ghoul_claws",
		"block": 0.15, "parry": 0.0, "react": 0.24, "heavy": 0.3, "rest": [0.6, 1.4], "cost": 3, "noise": 0.5,
		"dirs": [1.0, 1.3, 0.8, 1.3], "courage": 9.0, "heavy_stagger": 1.4, "lightshy": true, "silver_burns": true,
		"look": {"body": Color("3a3236"), "trim": Color("5a4a40"), "skin": Color("9a9a8c"), "scale": 1.02, "bulk": 0.88, "helm": false, "eyes": Color("b98ad9"),
			"people": "dead", "hunch": 0.45, "arms": 1.25},
	},
	"earth_elemental": {
		"name": "Earth Elemental", "monster": "Earth Elemental", "attack": "Slam", "race": "workings", "stamina": 240.0, "speed": 0.75, "weapon": "stone_fists",
		"block": 0.3, "parry": 0.0, "react": 0.34, "heavy": 0.5, "rest": [1.0, 1.9], "cost": 5, "noise": 1.4,
		"dirs": [1.4, 1.0, 0.8, 1.0], "courage": 9.0, "heavy_stagger": 1.4, "push": 6.0, "blunted": 0.8,
		"look": {"body": Color("5a4a3e"), "trim": Color("3d342c"), "skin": Color("6e5e4e"), "scale": 1.4, "bulk": 1.7, "helm": true, "eyes": Color("c8d0e0"),
			"stone": true, "hunch": 0.1, "arms": 1.2, "model": "elemental"},
	},
	# The Breach: the foreman who went in to pick the black flower, and is the Bloom's now.
	"foreman": {
		"name": "The Foreman", "elite_stats": {"hp": 34, "def": 15, "atk": 16, "damage": 9.0, "role": "Standard"},
		"monster": "Ghoul", "attack": "Claws", "race": "workings", "stamina": 160.0, "speed": 0.95, "weapon": "miner_pick",
		"block": 0.35, "parry": 0.1, "react": 0.24, "heavy": 0.45, "rest": [0.8, 1.6], "cost": 4, "noise": 1.1,
		"dirs": [1.3, 1.0, 1.0, 1.0], "courage": 9.0, "elite": true, "raises_atk": true, "silver_burns": true, "mute": true,
		"omen_move": {"text": "The foreman calls the shift, and the shift comes", "brings": ["taken_miner", "taken_miner"], "delay": 4.0},
		"look": {"body": Color("3e3a34"), "trim": Color("a08a50"), "skin": Color("8a8a78"), "scale": 1.12, "bulk": 1.25, "helm": true, "eyes": Color("c890f0"),
			"people": "dead", "hunch": 0.2, "pauldrons": true},
	},
	# A Pegasus: met wild at the Aerie, and won over there, a hero's mount (Mounts). Never a foe.
	"pegasus": {
		"name": "Pegasus", "monster": "Pegasus", "attack": "Hooves", "race": "horse", "stamina": 240.0, "speed": 1.15, "weapon": "horse_hooves",
		"block": 0.0, "parry": 0.0, "react": 0.25, "heavy": 0.3, "rest": [0.8, 1.6], "cost": 2, "noise": 0.4,
		"dirs": [1.0, 1.0, 1.0, 1.0], "courage": 0.5,
		"look": {"form": "horse", "model": "pegasus", "body": Color("eeeae4"), "skin": Color("c8c4bc"), "scale": 1.0, "eyes": Color("2a3a5a")},
	},
	"giant_spider": {
		"monster": "Giant Spider", "attack": "Bite", "race": "spider", "stamina": 100.0, "speed": 1.0, "weapon": "spider_fangs",
		"block": 0.0, "parry": 0.0, "react": 0.3, "heavy": 0.4, "rest": [0.9, 1.8], "cost": 2, "noise": 0.3,
		"dirs": [1.2, 1.0, 1.0, 1.0], "courage": 9.0, "webs": true,
		"upgrade": {"at": 60.0, "hp": 6, "adds": {"drains": {"amount": 24.0, "word": "BLIGHTED"}}},
		"omen_move": {"text": "A spider drops from the ceiling", "drops": true, "at_start": true},
		"look": {"form": "spider", "body": Color("2e2a2c"), "skin": Color("8a8478"), "scale": 1.0, "eyes": Color("c84a4a")},
	},
	"skeleton": {
		"monster": "Skeleton", "attack": "Rusted Blade", "race": "undead", "stamina": 100.0, "speed": 0.95, "weapon": "grave_blade",
		"block": 0.35, "parry": 0.05, "react": 0.28, "heavy": 0.35, "rest": [1.0, 2.0], "cost": 1, "noise": 1.0,
		"dirs": [1.1, 1.0, 0.9, 1.0], "courage": 9.0,
		"omen_move": {"text": "A fallen skeleton gathers itself and stands", "raises": 40.0},
		"upgrade": {"at": 50.0, "adds": {"reassembles": true}},
		"look": {"body": Color("8f8671"), "trim": Color("5e4a36"), "skin": Color("cfc6ae"), "scale": 1.0, "bulk": 0.68, "helm": false, "eyes": Color("7fb8e8"), "people": "dead", "bones": true},
	},
	"skeleton_archer": {
		"monster": "Skeleton Archer", "attack": "Longbow", "race": "undead", "stamina": 90.0, "speed": 0.95, "weapon": "grave_bow",
		"block": 0.2, "parry": 0.0, "react": 0.3, "heavy": 0.35, "rest": [1.0, 2.0], "cost": 1, "noise": 1.0,
		"dirs": [1.0, 1.0, 1.0, 1.0], "courage": 9.0, "keeps_distance": true,
		"omen_move": {"text": "A fallen skeleton gathers itself and stands", "raises": 40.0},
		"upgrade": {"at": 50.0, "adds": {"dirs": [1.0, 1.0, 3.0, 1.0]}},  # Pinning Shot (Low) twice as often
		"look": {"body": Color("7d7560"), "trim": Color("4a3a2a"), "skin": Color("cfc6ae"), "scale": 0.98, "bulk": 0.64, "helm": false, "eyes": Color("7fb8e8"), "people": "dead", "bones": true, "hood": true},
	},
	"zombie": {
		"monster": "Zombie", "attack": "Slam", "race": "undead", "stamina": 120.0, "speed": 0.62, "weapon": "dead_hands",
		"block": 0.05, "parry": 0.0, "react": 0.4, "heavy": 0.45, "rest": [1.0, 2.2], "cost": 2, "noise": 1.2,
		"dirs": [1.4, 1.0, 0.5, 1.0], "courage": 9.0, "mute": true, "wont_stay_down": true, "grabs": true,
		"upgrade": {"at": 60.0, "hp": 5, "adds": {"drains": {"amount": 24.0, "word": "BLIGHTED"}}},
		"omen_move": {"text": "More of the dead shamble in", "brings": ["zombie"], "roll": 4},
		"look": {"body": Color("4c4535"), "trim": Color("3a2f24"), "skin": Color("6f7a5c"), "scale": 1.03, "bulk": 1.1, "helm": false, "eyes": Color("b7c98a"), "people": "dead", "hunch": 0.35},
	},
	"ghoul": {
		"monster": "Ghoul", "attack": "Claws", "race": "undead", "stamina": 120.0, "speed": 1.12, "weapon": "ghoul_claws",
		"block": 0.15, "parry": 0.0, "react": 0.24, "heavy": 0.3, "rest": [0.6, 1.4], "cost": 3, "noise": 0.5,
		"dirs": [1.0, 1.3, 0.8, 1.3], "courage": 9.0, "heavy_stagger": 1.4,
		"omen_move": {"text": "A call goes out, and another ghoul answers", "brings": ["ghoul"]},
		"look": {"body": Color("4a3f3c"), "trim": Color("6a5a4c"), "skin": Color("a7a596"), "scale": 1.02, "bulk": 0.88, "helm": false, "eyes": Color("e9d25a"), "people": "dead", "hunch": 0.45, "arms": 1.25},
	},
	"bloom_ooze": {
		"monster": "Bloom Ooze", "attack": "Pseudopod", "race": "ooze", "stamina": 140.0, "speed": 0.6, "weapon": "pseudopod",
		"block": 0.0, "parry": 0.0, "react": 0.5, "heavy": 0.35, "rest": [1.0, 2.0], "cost": 3, "noise": 0.2,
		"dirs": [1.0, 1.0, 1.0, 1.0], "courage": 9.0, "splits": ["Slash", "Shock"], "dormant": true, "lurks": true, "engulfs": true,
		"drains": {"amount": 24.0, "word": "BLIGHTED"},
		"upgrade": {"at": 60.0, "hp": 7, "adds": {"corrodes": true}},
		"omen_move": {"text": "A second ooze drips from the ceiling", "brings": ["bloom_ooze"]},
		"look": {"form": "ooze", "body": Color("3a2850"), "trim": Color("a35ad8"), "skin": Color("3a2850"), "scale": 1.05},
	},
	# --- Fernhollow ---
	"wenna": {
		"name": "Old Wenna, the seed-keeper",
		"monster": "Ghoul", "attack": "Claws", "race": "keeper", "stamina": 130.0, "speed": 1.08, "weapon": "ghoul_claws",
		"block": 0.2, "parry": 0.0, "react": 0.24, "heavy": 0.35, "rest": [0.6, 1.3], "cost": 3, "noise": 0.5,
		"dirs": [1.0, 1.3, 0.8, 1.3], "courage": 9.0, "heavy_stagger": 1.4, "elite": true,
		"omen_move": {"text": "Wenna calls, and another farmhand shambles in", "brings": ["zombie"]},
		"look": {"body": Color("5a4a3a"), "trim": Color("a89a7a"), "skin": Color("a7a596"), "scale": 0.94, "bulk": 0.85, "helm": false, "eyes": Color("e9d25a")},
	},
	"barrow_king": {
		"name": "Harrowmund, the barrow-king",
		"monster": "Wight", "attack": "Longsword", "race": "wight", "stamina": 150.0, "speed": 0.98, "weapon": "barrow_sword",
		"block": 0.6, "parry": 0.2, "react": 0.2, "heavy": 0.4, "rest": [0.7, 1.5], "cost": 5, "noise": 1.2,
		"dirs": [1.2, 1.0, 0.9, 1.0], "courage": 9.0, "elite": true,
		"drains": {"amount": 1.0, "dir": Dir.LOW, "word": "LIFE DRAINED"},
		"omen_move": {"text": "Skeletons climb out of the barrow walls", "brings": ["skeleton", "skeleton"]},
		"look": {"body": Color("3b3f3a"), "trim": Color("8a6a33"), "skin": Color("8a6a33"), "scale": 1.14, "bulk": 1.2, "helm": true, "eyes": Color("9fe3ff"), "cloak": 1.0},
	},
}

const BY_RACE := {"goblin": ["goblin_cutter", "goblin_spear", "hobgoblin"], "bandit": ["bandit"], "orc": ["orc_raider"],
	"workings": ["taken_miner", "taken_miner", "deep_ghoul", "giant_spider", "bloom_ooze"],
	"crypt": ["skeleton", "skeleton_archer", "zombie", "giant_rat", "giant_rat", "giant_rat", "ghoul"],
	"wildwood": ["wolf", "wolf", "giant_spider", "goblin_cutter", "goblin_cutter", "bloom_ooze"]}
const LEADER := {"goblin": "goblin_boss", "bandit": "bandit_captain", "orc": "orc_captain", "workings": "earth_elemental",
	"crypt": "ghoul", "wildwood": "werewolf"}
## The least board-job die each of a region's people turns up at (the wiki: the worst only when it's
## dangerous enough). Anyone not here comes from a d4. The leaders stand from d8.
const LEAST_DIE := {"ghoul": 6, "bloom_ooze": 6, "giant_spider": 6, "deep_ghoul": 6}


## Who of this people turns up at a job of this die (12 anywhere else).
static func pool(race: String, die := 12) -> Array:
	var all: Array = BY_RACE[race]
	var fit := all.filter(func(id: String) -> bool: return int(LEAST_DIE.get(id, 4)) <= die)
	return fit if not fit.is_empty() else all


## The peoples who wander into anyone's ground: a crossing's second people comes from these.
const WANDERERS: Array[String] = ["goblin", "bandit", "orc"]
## What a group of them is called.
const PEOPLE := {"goblin": "goblins", "bandit": "bandits", "orc": "orcs",
	"rat": "rats", "undead": "dead", "ooze": "Bloom ooze", "wight": "barrow-king", "nemesis": "Nemesis",
	"wolf": "wolves", "hound": "hounds", "horse": "horses", "spider": "giant spiders", "keeper": "seed-keeper's household", "watch": "the watch",
	"house": "House soldiers", "lion": "lions", "centaur": "centaurs", "griffon": "griffon", "werewolf": "wolves of the Wolfswood", "unicorn": "unicorn",
	"ogre": "ogre", "troll": "troll", "giant": "giant", "wyvern": "wyvern", "workings": "Bloom-taken",
	"crypt": "the crypt's dead", "wildwood": "Bloom-grown things of the wood"}
## The Bloom made these orcs. They can't speak, so they can't be talked to. (Free orcs are a playable people.)
## Nor can beasts, slime or most of the dead. A wight keeps his wits.
## The watch speaks, but not to bargain: you pay, serve or fight, at the moment they come for you.
const SPEECHLESS := ["orc", "rat", "undead", "ooze", "nemesis", "wolf", "spider", "watch", "house", "lion", "griffon", "werewolf", "unicorn", "ogre", "troll", "wyvern", "workings", "crypt", "wildwood"]

static var _built := {}


## Tension at or past this and a goblin warband with hobgoblins in it has a Warlord at its head.
const WARLORD_AT := 70.0
## An Elite of its kind (`upgrade`) is tinted toward the Bloom.
const ELITE_TINT := Color("7a3fa6")
const ELITE_TINT_SHARE := 0.25
const ELITE_EYES := Color("c27ae8")


## The dictionary Fighter.spawn() takes. elite: with its kind's `upgrade`, if it has one.
static func data(id: String, elite := false) -> Dictionary:
	elite = elite and DATA[id].has("upgrade")
	var key := id + ("+" if elite else "")
	if not _built.has(key):
		var entry: Dictionary = DATA[id]
		if elite:
			entry = entry.duplicate(true)
			entry.merge(entry.upgrade.get("adds", {}), true)
			entry["upgraded"] = true
		_built[key] = _build(entry)
	return _built[key]


## As data(), Elite if Tension is high enough as it appears. Checked then, never mid-fight.
static func data_now(id: String) -> Dictionary:
	return data(id, upgraded(id))


static func upgraded(id: String) -> bool:
	return DATA.has(id) and DATA[id].has("upgrade") and Tension.value >= float(DATA[id].upgrade.at)


## Nothing is rolled. A heavy that lands deals the attack's average, scaled by how often its ATK
## would have hit, and a light deals the weapon's usual share of that.
static func _build(entry: Dictionary) -> Dictionary:
	var out := entry.duplicate(true)
	var stats: Dictionary = Rulebook.monsters()[entry.monster].duplicate(true)
	for attack: Dictionary in stats.attacks:
		if attack.name == entry.attack:
			stats["damage"] = attack.damage
			out["attack_type"] = attack.type
	stats.merge(entry.get("elite_stats", {}), true)
	if entry.get("upgraded", false):
		stats.hp = int(stats.hp) + int(entry.upgrade.get("hp", 0))
	out["name"] = entry.get("name", entry.monster)
	out["hp"] = float(stats.hp) * HP_SCALE * Grit.health_mult(entry, str(stats.role))
	out["armor"] = (float(stats.def) - 10.0) * ARMOUR_PER_DEF
	out["damage"] = float(stats.damage) * HP_SCALE * float(stats.atk) / 20.0 / float(Weapons.DATA[entry.weapon].heavy.damage) * Grit.damage_mult(entry, str(stats.role)) \
		* float(entry.get("blunted", 1.0))
	out["minion"] = stats.role == "Minion"
	if entry.get("elite", false):
		out.look.crest = true  # a leader stands out at a glance
	if entry.get("upgraded", false):
		for part: String in ["body", "trim", "skin"]:
			if out.look.has(part):
				out.look[part] = (out.look[part] as Color).lerp(ELITE_TINT, ELITE_TINT_SHARE)
		out.look.eyes = ELITE_EYES
	out["level"] = float(stats.level)
	out["atk"] = int(stats.atk)
	for reaction: String in ["vulnerable", "resists", "immune", "resists_mundane"]:
		out[reaction] = stats.get(reaction, [])
	out["silver_bites"] = stats.get("silver_bites", false)  # a silvered weapon gets past resists_mundane too
	out["harvest"] = stats.get("harvest", [])  # its Spoils: Affinity Materials (Alchemy)
	out["harvest_best"] = stats.get("harvest_best", "Junk")
	return out


## Spend a threat budget on one race. Returns enemy ids, leader first.
static func compose(race: String, budget: int, leader: bool, rng: RandomNumberGenerator, die := 12) -> Array[String]:
	var out: Array[String] = []
	if leader:
		out.append(LEADER[race])
		budget -= DATA[LEADER[race]].cost
	var pool: Array = pool(race, die)
	while budget > 0:
		var id: String = pool[rng.randi_range(0, pool.size() - 1)]
		if DATA[id].cost > budget:
			# Goblins have small fry for the last point. Orcs don't: it goes unspent, unless nobody has come yet.
			if race == "goblin":
				id = "goblin_cutter"
			elif not out.is_empty():
				break
		for body in int(DATA[id].get("band", 1)):
			out.append(id)
		budget -= DATA[id].cost
	if leader and race == "goblin" and "hobgoblin" in out and Tension.value >= WARLORD_AT:
		out[0] = "hobgoblin_warlord"
	return out
