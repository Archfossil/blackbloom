class_name SheetText
## What each attribute and skill does in the game, in one place: the creator and the party sheet both read
## it, so they can't drift apart. Update it when a skill gets a new use.

## What each attribute does, in the game and on the sheet.
const ATTRIBUTE := {
	"STR": "Strength. How much your pack holds (one slot a point), and how quickly you wrestle out of a grab.",
	"DEX": "Dexterity. Your Phase, how fast you move, and your Defense in light armour (some of it in medium).",
	"CON": "Constitution. Health at every level, your stamina, and your Defense in heavy armour (some of it in medium).",
	"INT": "Intelligence. Learning and know-how: crafting, the wild, medicine, beasts.",
	"PER": "Perception. How far off you notice traps and things lying in wait.",
	"CHA": "Charisma. Talking, haggling and carousing, how many followers you can lead, and how far your name carries (Limelight).",
	"ATT": "Attunement. The divine: a Paladin's and a Cleric's powers and spells grow with it.",
	"ESS": "Essence. The size of your mana dice for anyone who casts, how much Refocus brings back, and little tricks of magic.",
	"WIS": "Wisdom. Old lore and the arcane: a Ranger's and a Wizard's spellcasting.",
}
## Where the game rolls a skill so far. Anything else is a d20, your modifier die and your proficiency die.
const SKILL := {
	"CHA (Oration)": "Talks with goblins and bandits start friendlier, and asking for passage goes better. Haggling with the steward and the stalls, asking around in the tavern, trading ventures.",
	"CHA (Performance)": "A night's carousing in a Term.",
	"CHA (Poise)": "Threats land better in a talk, and those who surrender tell you more. Trained, Stern Word: friends shake off fear, and foes may break. Keeping your head in town talk.",
	"INT (Survival)": "Foraging and scouting at camp, finding the trail when lost or in the Wolfswood, surveying for a contract, and treats for beasts.",
	"INT (Crafting)": "Mending the wagon and the rutted road, making gear in a Term of Crafting, and enchanting by hand.",
	"INT (Knowledge)": "Trained, Flashback: leave room in your pack at an outfitter, once a tier, and decide later what you packed. Also waystones, old things on the road, and research in a library.",
	"INT (Dungeoneering)": "Trained, Read the Room: once a room, chalk the way on and any crawlway, and on a great roll show hidden doors and name the traps near. Also some Faction Work.",
	"INT (Use Magic Device)": "Faction Work, for guilds that handle strange devices.",
	"INT (Medicine)": "Tending wounds.",
	"INT (Alchemy)": "Brewing potions at a camp's fire, and in a Term of Alchemy at the stills or the Estate's Lab.",
	"PER (Awareness)": "Trained, you spot traps and hidden doors from further off, in passing or when you crouch to search. Also ambushes, and searching things out by the road.",
	"PER (Harvesting)": "Taking materials from a beast's body once the fight is over.",
	"PER (Insight)": "In a talk, working out what they want. Trained, you see the odds; Adept, what suits their mood. Reading people, when you serve or skulk in a Term.",
	"DEX (Stealth)": "Going unseen: lifting things in town, slipping past on the road, skulking in a Term.",
	"DEX (Sleight of Hand)": "Loading the dice in the back room.",
	"DEX (Agility)": "Trained, traps hurt a quarter less and hold you for less time; more at each tier. Also running when the Caravan breaks rank, and throwing yourself clear when a slope comes down.",
	"STR (Athletics)": "Each tier, 2 more pack room. Also heaving a deadfall off the road, working an ore vein, and digging out trapped miners.",
	"CON (Endurance)": "Trained, it adds 2 health and a d6 Hit Die. It also fights off sickness.",
	"CON (Concentration)": "Trained, a heavy blow doesn't break your spell.",
	"ATT (Divinity)": "Praying at a crossroads shrine, and some Rituals.",
	"ATT (Occultism)": "Some Rituals.",
	"WIS (Arcana)": "Enchanting a focus by hand, banishing a Bloom seep on the road, and some Rituals.",
	"WIS (Ancient Customs)": "Soothing a beast pack with a treat, beasts met on the road, and some Rituals. Trained, you ride without a penalty.",
	"ESS (Manipulation)": "Trained, tricks at a distance with the Trick button: lighting a torch, working loose a spotted trap, a clatter to draw foes away. It also hides that a trick was yours.",
	"ESS (Refresh)": "Trained, Refocus never brings back fewer than the skill's dice, and Steady Ally gives a casting friend dice back.",
}


const TABLETOP_ONLY := "The game doesn't roll it yet; it's on your sheet for the tabletop rules."


## What a skill does here, or that it's tabletop only.
static func skill(id: String) -> String:
	return String(SKILL.get(id, TABLETOP_ONLY))


## Does the game use this skill yet?
static func in_game(id: String) -> bool:
	return SKILL.has(id)
