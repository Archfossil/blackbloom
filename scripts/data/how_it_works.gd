class_name HowItWorks
## The "How it works" page (pause menu and title): one topic a button, its text in the panel beside it.
## Any number a balance change could move is read from the game's own constants, never typed in, so the
## page can't drift from the rules. No spoilers: the Nemesis, hidden cards and hidden doors are hinted at.
## Update a topic when its system changes.

const TOPICS := {
	"fighting": "Fighting",
	"hurt": "Getting hurt",
	"checks": "Checks and dice",
	"luck": "Luck and Omen",
	"tension": "The dungeon's Tension",
	"light": "Light and stealth",
	"resting": "Resting",
	"journey": "The Journey",
	"towns": "Towns",
	"party": "The party",
}
const INTRO := "Highlight a topic to read it. The buttons are listed under Controls."


## The topics in order, the one for where you are first. level: null on the title.
static func order(level: Node = null) -> Array[String]:
	var out: Array[String] = []
	out.assign(TOPICS.keys())
	var here := "fighting"
	if level is TownLevel:  # a TownLevel is a JourneyLevel too
		here = "towns"
	elif level is JourneyLevel:
		here = "journey"
	out.erase(here)
	out.push_front(here)
	return out


static func text(id: String) -> String:
	var body := ""
	match id:
		"fighting": body = _fighting()
		"hurt": body = _hurt()
		"checks": body = _checks()
		"luck": body = _luck()
		"tension": body = _tension()
		"light": body = _light()
		"resting": body = _resting()
		"journey": body = _journey()
		"towns": body = _towns()
		"party": body = _party()
	return body


## One point: a gold name, then what it means.
static func _points(points: Array) -> String:
	var out: Array[String] = []
	for p: Array in points:
		out.append("[color=#d8b65a]%s.[/color] %s" % p)
	return "\n\n".join(out)


static func _share(x: float) -> String:
	return "%d%%" % roundi(x * 100.0)


static func _mins(seconds: float) -> String:
	return "%d minutes" % roundi(seconds / 60.0)


static func _fighting() -> String:
	return _points([
		["Four directions", "Every blow comes from High, Left, Right or Low. Lock on, then set your guard with the right stick or the mouse: you strike from that side, and you block that side."],
		["Light and heavy", "A light blow is quick. A heavy is slower and hits harder, and some of it gets through a block (%s). Once a swing starts, it's committed." % _share(Fighter.HEAVY_CHIP)],
		["Your weapon", "Most blades cut from above and the sides. Spears are best from Low, maces from High. The backpack's card shows what each way does. A blow lands up to %s above or below its usual weight." % _share(Weapons.SPREAD)],
		["Block and parry", "Match your guard to the blow and you block it, for stamina. Press heavy just before it lands, guard matching, and you parry: they stagger, open to you."],
		["Stamina", "Swings, blocks and dodges spend it. Run dry and your blows are slow and weak, and you can't dodge, until %s is back." % _share(Fighter.EXHAUSTED_UNTIL)],
		["Catch them unaware", "A blow they don't see coming does %s times the damage." % String.num(Fighter.AMBUSH_MULT, 1)],
		["Breaking them", "Lose a friend, a leader or half their number, and most foes may run, or kneel. Those who kneel are yours to free, rob or question. The dead and the Bloom's own fight to the last."],
		["Damage types", "Some foes take double from a type, some take half, some none at all. A word over their head says so when it happens."],
	])


static func _hurt() -> String:
	return _points([
		["Health and armour", "Armour takes a share off most blows. At no health, you go down."],
		["Down, not dead", "You can still crawl, but you bleed out in %d seconds. Going down also costs %d Exhaustion." % [roundi(Fighter.BLEED_OUT), roundi(Fighter.FALL_EXHAUSTION)]],
		["Stabilize", "Hold interact beside the fallen for %s seconds and they stop dying. Any healing puts them back on their feet." % String.num(Fighter.TEND_TIME, 1)],
		["Carry", "Lift someone stable and take them to the way out. You walk slower, and a stagger makes you drop them."],
		["Death", "Bring the body out and a healer in town can raise them, for %d coin for each time they've died. At %d deaths nobody can. Anyone left behind in a place still awake is lost for good." % [Run.RAISE_STEP, Run.RAISE_LIMIT]],
		["Exhaustion and Dread", "Each point of either makes you deal %s less damage, take that much more, and recover your abilities slower, up to %d points between them. Rest clears Exhaustion. Only leaving the dungeon clears Dread." % [
			String.num(Fighter.STRAIN_COST * 100.0, 1) + "%", roundi(Fighter.MAX_STRAIN)]],
	])


static func _checks() -> String:
	var tiers: Array[String] = []
	for i in Journey.TIER_DIE.size():
		tiers.append("%s d%d" % [Journey.TIER_WORD[i + 1], Journey.TIER_DIE[i]])
	return _points([
		["The roll", "Anything risky outside a fight is a check: a d20, plus a die for your attribute, plus a die for your skill. Reach the difficulty (the DC) and it works."],
		["The attribute's die", "The higher the score, the bigger the die: a 12 gives a d%d, an 18 a d%d. A middling score gives none, and a poor one takes its die away." % [
			Rulebook.mod_value(12) * 2, Rulebook.mod_value(18) * 2]],
		["The skill's die", "It grows with your training: %s. Untrained, there isn't one." % ", ".join(tiers)],
		["Advantage", "Roll the d20 twice and keep the better. Disadvantage keeps the worse. With both, they cancel out."],
		["The odds on a button", "A chance (\"65%\") means there's one DC to beat. A range (\"most rolls 9 to 20\") means the better you roll, the more you get. Highlight the button to see every die and where it comes from. The odds leave out Luck and Omen."],
	])


static func _luck() -> String:
	return _points([
		["Getting Luck", "When a blow of yours is turned aside, or a condition takes hold of you, you gain a point, once a round. You can hold %d. Past that, it drops back to a d4's worth." % Luck.MOST],
		["Spending Luck", "When a check fails and Luck could save it, you're asked. Each point adds a die for your Wisdom (or 1 without one), and %d points roll the d20 again. In a fight it spends itself: a point halves something that would stop you acting." % Luck.REROLL],
		["Omen dice", "Still failing? You can call on up to %d Omen dice, a d%d each. They can save the check, but every one you roll goes to the dungeon." % [Run.OMEN_MOST, Run.OMEN_DIE]],
		["A Reckoning", "A 1 on any Omen die: the check fails anyway, the dungeon takes %d more, and nothing holds back its next spend." % Run.RECKONING_OMEN],
		["What it buys", "As you enter a new place, the dungeon spends up to %d Omen against you: more foes, more traps, angrier packs, a champion. In a fight, a pack may spend one too. A shrine's boon also pays it Omen." % Omens.LIMIT],
		["Rather not be asked?", "Turn the questions off under Luck and Omen in the pause menu."],
	])


static func _tension() -> String:
	return _points([
		["How awake it is", "Tension runs from 0 to 100. The higher it is, the harder everything hits, the more traps there are, and the better the treasure."],
		["What raises it", "Time, noise, fights, kills, sprung traps, alarms and running away."],
		["What lowers it", "Talking a pack round, scaring one off, slipping past unseen, securing a place, and quiet: %s with nothing raising it." % _mins(Tension.QUIET_AFTER)],
		["Its four moods", "%s from 0. %s from %d: talk gets harder. %s from %d: two can attack you at once, more foes come, and hunters with them. %s from %d: nobody will talk." % [
			Tension.TIER_NAME[0], Tension.TIER_NAME[1], int(Tension.TIER_FLOOR[1]), Tension.TIER_NAME[2], int(Tension.TIER_FLOOR[2]),
			Tension.TIER_NAME[3], int(Tension.TIER_FLOOR[3])]],
		["Patrols", "Every %s, something may walk through a place you haven't secured." % _mins(Run.PATROL_EVERY)],
		["Dread", "The violet bar under your stamina fills in the dark, and faster as Tension rises. Full, it costs you a point of Dread. Torchlight empties it quickly, a lantern slowly."],
		["A darker bargain", "Some shrines offer more than boons. Take it, and something may start hunting you."],
	])


static func _light() -> String:
	return _points([
		["Torch", "Bright, and the best for spotting traps. It lasts %s, takes a hand, and everyone can see you holding it." % _mins(Run.BURN[Run.Light.TORCH])],
		["Lantern", "Dimmer, but it leaves your hands free. A filling lasts %s. Crouch to hood it." % _mins(Run.BURN[Run.Light.LANTERN])],
		["No light", "You're hard to see, and so are the traps. Dread starts to fill."],
		["Being seen", "Foes spot you by the light on you. Stay low, keep off the wall torches, or snuff them."],
		["Who's next door", "The room before a pack gives a sign of it. Creep, and bring someone with sharp Awareness, to learn more. They may be asleep, eating or squabbling when you find them."],
		["Being heard", "Sprinting is loud, walking less so, crouching nearly silent. Fighting carries. Walls muffle it."],
		["Traps", "Sprint and you'll miss most of them. Once one is spotted, hold interact to disarm it."],
		["Searching", "Crouch and keep still, out of a fight, to search. Not every wall is only a wall. Someone Trained in Dungeoneering can also Read the Room, once a room."],
		["Tricks", "With the Trick move anyone can snuff a torch from %d m away. Trained in Manipulation, you can also light one, work a spotted trap loose, or make a clatter that draws foes to the wrong place." % roundi(Tricks.REACH)],
	])


static func _resting() -> String:
	return _points([
		["A short rest", "Securing a place gives you one by itself. You spend Hit Dice to heal, and many class powers come back."],
		["Hit Dice", "You have one a level. Each heals its roll plus your Constitution. They're spent for you when you're hurt enough to need them, and a full rest gives them all back."],
		["Mana", "Casting spends dice, and they come back about %d seconds after the last foe stops noticing you. A die that rolls a 1 turns Corrupt: a short rest cleans it, but cast while you hold one and it may burn. Burned dice wait for a full rest." % roundi(Spells.CALM_AFTER)],
		["A full rest", "Camp, on the road or in a place you've secured. Wounds, ordinary Exhaustion, Hit Dice, mana and powers all come back. Dread's points stay until you leave the dungeon."],
		["What it costs", "On the road, %d Camp Supplies each. In the dungeon, resting with nobody to guard the camp raises Tension by %d." % [Journey.SUPPLIES_EACH, roundi(Tension.REST)]],
		["A bad night", "If you go hungry, or something finds the camp with nobody on watch, you don't get the full rest."],
		["Saving", "The trip is saved at every rest."],
	])


static func _journey() -> String:
	return _points([
		["The cards", "The road is dealt as a deck, one card for every 8 hours. Each is a stretch of country with something in it. You may not know what until you're near, unless someone scouts ahead."],
		["The wagon", "It rolls while someone stays close and stops for trouble. Stand beside it to give it orders, or ride."],
		["The road chart", "Open it anywhere on the road to take the road on, camp or look at side paths. Taking the road on rushes you to the card's end, but not past trouble that blocks the way."],
		["Pace", "The first card after a camp is free. The second costs everyone 1 Exhaustion, the third 2 more, and so on."],
		["Profile", "How easily you're noticed out here. At camp the dungeon's die is rolled: under your Profile, something finds you. The Profile you arrive with sets the dungeon's first Tension."],
		["Camp work", "Each hero takes a task: keep watch, forage, scout ahead, repair the wagon or tend the hurt."],
		["Getting lost", "By day you can't. Setting out at Twilight or Night takes a Survival check (DC %d or %d). Fail and you must find a way back to the road. A Guide on the wagon never loses it." % [Journey.LOST_DC[1], Journey.LOST_DC[2]]],
		["Break Rank", "If a fight at the wagon is lost, you can abandon it and run. You save your people, and risk the wagon and everything on it."],
	])


static func _towns() -> String:
	return _points([
		["The job", "Your client is at the inn. One hero can haggle for better terms. Mind the deadline: late, there's no pay."],
		["A Term", "%d days in town. Each hero picks a Lifestyle for it: work, rest, trade, make something, and more, depending on the town's districts." % Lifestyles.DAYS],
		["Limelight", "What people say when you come home with the job done or treasure to show. Leaving town, every %d Limelight become 1 Influence, and some of the rest fades." % Towns.LIMELIGHT_PER_INFLUENCE],
		["Influence", "How a town feels about you. It lowers prices and buys favours. At %d, the halls shut their doors to you." % Towns.SHUNNED],
		["Factions", "Each buys its own kinds of treasure. Faction Work can earn a Promotion, and higher Standing gets better prices."],
		["The law", "Get caught stealing and you're wanted: pay the fine, sit in the cells, call in a favour, or fight the watch. Kill a watchman and the town is closed to you."],
		["Don't linger", "After %d Terms in one town, the Bloom starts calling, and you carry Dread into the next dungeon." % Lifestyles.CALLS_AFTER],
	])


static func _party() -> String:
	var orders: Array[String] = []
	for o: Squad.Order in Squad.MENU:
		orders.append("%s, then %s" % [Squad.TEXT[o][0][0].trim_suffix("!"), Squad.TEXT[o][1][0].trim_suffix("!")])
	return _points([
		["Companions", "Heroes without a player think for themselves. They fight, heal, and see to the fallen. You can swap to any of them."],
		["Orders", "Give one to everyone, or pick one hero first. Give the same order again to mean it: %s." % "; ".join(orders)],
		["Marching order", "Who walks first when it's quiet. You walk as whoever is in front, so their eyes find the traps. When a fight starts, you're your own hero again."],
		["Soldiers", "%d coin each at a tavern. They guard the places you camp, and keep the line open behind you, so the fallen and the treasure can be carried out." % Followers.SOLDIER],
		["Followers", "Named people, %d coin to hire, with wages every Term. Each can hold a post, and up to %d can walk at your side and fight. Charisma decides how many you can lead." % [Followers.RECRUIT, Followers.SIDE_MOST]],
		["Loyalty", "From 0 to %d. Pay them, finish the job, and mind what each one likes and hates. At 0 they leave." % Followers.MOST_LOYALTY],
		["Everyone's sheet", "The Party, in the pause menu, shows what each of them can do."],
	])
