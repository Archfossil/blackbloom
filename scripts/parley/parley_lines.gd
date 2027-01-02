class_name ParleyLines
## What denizens say, sorted by the mood behind it. Reading the mood IS the mini-game:
## each mood has approaches that land and approaches that insult.
## Any word you add to the goblins' lines joins Skritt automatically.

const LINES := {
	"goblin": {
		"proud": [
			"We dug this hall. We keep this hall. You see our work?",
			"Big folk always forget who lights the dark.",
			"My blade has nine names. You have heard them?",
		],
		"greedy": [
			"Your purse sings. I hear coin in there.",
			"Nothing walks past free. What do you carry?",
			"Shiny steel. Shiny rings. We like shiny.",
		],
		"nervous": [
			"Keep your blade down. Down! The young ones are near.",
			"Something walks in the flowers at night. Did you bring it?",
			"Not closer. We run from enough already.",
		],
		"curious": [
			"What does the sun look like now?",
			"You talk strange. Say more strange words.",
			"Why do big folk come down here to die?",
		],
	},
	"bandit": {
		"proud": [
			"This road is ours. Name yourself.",
			"I've put better swords than yours in the ground.",
			"I held a wall for a lord once. Now I hold this.",
		],
		"greedy": [
			"The road has a price. Steel or coin.",
			"My people have to eat. Who's paying?",
			"You carry a lot. We could lighten it.",
		],
		"nervous": [
			"The flowers took two of ours. Are you clean of it?",
			"We've got wounded back there. Not a step closer.",
			"Quiet. It hears you when blood falls.",
		],
		"curious": [
			"You didn't swing first. Why?",
			"Is there still a price on us, up top?",
			"Nobody comes down here to talk. Go on, then.",
		],
	},
	"wight": {
		"proud": [
			"I ploughed this valley before it had a name. Kneel, or be buried in it.",
			"Men sang of me. Do they sing still?",
			"A king keeps his own door. Who are you to open it?",
		],
		"greedy": [
			"They laid me down with gold and took the gold away. What did you bring?",
			"Every guest at this hearth once brought a gift.",
		],
		"nervous": [
			"Something flowers in my grave. I did not plant it.",
			"I was asleep. I was asleep a thousand years. Why am I standing?",
		],
		"curious": [
			"Is there still a ford? Does the river still run brown in spring?",
			"You carry fire. I had forgotten the colour of it.",
		],
	},
	"keeper": {
		"proud": [
			"Forty sowings I kept this chest. Forty. Who are you to lift the lid?",
			"Every seed in here, I counted. Every one.",
		],
		"greedy": [
			"You want the silver. They all want the silver. The seed is worth more.",
			"What will you give the grange, for what you take out of it?",
		],
		"nervous": [
			"It grew up through the seed. I couldn't stop it. I tried.",
			"The dogs ran. Good dogs. Did they get home?",
		],
		"curious": [
			"Is it spring yet? I can't tell, down here.",
			"Who sent you? Odile? Odile Marsh's girl?",
		],
	},
}

## Talk whatever the Tension: they keep their wits, Bloom or no Bloom.
const ALWAYS_TALK := ["wight", "keeper"]

## Orcs of the Bloom can't speak, only repeat what its victims said last. Heard before you see them.
const LAST_WORDS: Array[String] = [
	"Tell my sister I...", "Wait. Wait, please.", "Who's there? Aldo?", "The lamp's going out.",
	"I can still walk. Don't leave me.", "Hold the door!", "It's only a flower.",
]

## Peoples who understand you perfectly and are still hard to move: share of a good answer that counts.
const STUBBORN := {"bandit": 0.45, "wight": 0.7, "keeper": 0.6}

## How each approach lands on each mood, in disposition.
const REACTION := {
	"flatter": {"proud": 26, "greedy": 2, "nervous": -4, "curious": 10},
	"reassure": {"proud": -8, "greedy": -2, "nervous": 26, "curious": 8},
	"story": {"proud": 4, "greedy": -6, "nervous": 2, "curious": 26},
	"tribute": {"proud": 0, "greedy": 34, "nervous": 12, "curious": 8},
	"threaten": {"proud": -30, "greedy": -12, "nervous": -6, "curious": -18},
}

## What a people hears instead of the usual. A king can't be talked out of his barrow, but he can be challenged.
const APPROACH_TO := {
	"keeper": {
		"passage": ["Strike a bargain", "\"The seed goes home and gets sown. You kept it. Let us finish it.\""],
		"reassure": ["Calm her", "\"The dogs got home, Wenna. Thornwick sent us.\""],
		"flatter": ["Honour her", "\"Forty sowings, and not a seed lost.\""],
		"story": ["Share a tale", "\"Let me tell you how the valley's waiting on you.\""],
		"threaten": ["Threaten", "\"Stand aside, or be put down.\""],
	},
	"wight": {
		"passage": ["Offer a duel", "\"One of us, against you alone.\""],
		"reassure": ["Calm him", "\"We came for the flower, not for you.\""],
		"flatter": ["Honour him", "\"They named the ford for you, Harrowmund.\""],
		"story": ["Share a tale", "\"Let me tell you what became of your valley.\""],
		"threaten": ["Threaten", "\"Lie down, dead man, or be laid down.\""],
	},
}
const KNOWS_HIS_NAME := 30.0      ## what it's worth with the barrow-king to have read his walls, or Wenna to be called by hers

## What your hero says, shown before you commit.
const APPROACH := {
	"flatter": ["Honour them", "\"Few could hold a place like this.\""],
	"reassure": ["Calm them", "\"We mean no harm to you or yours.\""],
	"story": ["Share a tale", "\"Let me tell you what it's like up there.\""],
	"tribute": ["Offer tribute", "\"Take this, and think well of us.\""],
	"threaten": ["Threaten", "\"Walk away while you still have legs.\""],
	"passage": ["Ask for passage", "\"Let us by. We want nothing here.\""],
	"learn": ["Ask about a word", "\"That word. What does it mean?\""],
	"read": ["Work out what they want", "Watch their hands, and where they keep looking."],
	"grant": ["Give them what they want", "\"I think I know what this is about.\""],
	"release": ["Let them go", "\"Go on. Don't let us find you here again.\""],
	"rob": ["Turn out their pockets", "\"Everything. On the floor.\""],
	"question": ["Ask what's ahead", "\"Tell us what's in there, and you can walk.\""],
}


static func approach(race: String, kind: String) -> Array:
	return APPROACH_TO.get(race, {}).get(kind, APPROACH[kind])
