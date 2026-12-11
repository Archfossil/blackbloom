class_name ParleyLines
## What denizens say, sorted by the mood behind it. Reading the mood IS the mini-game:
## each mood has approaches that land and approaches that insult.
## Any word you add here joins that tongue's vocabulary automatically.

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
	"orc": {
		"proud": [
			"This gate has held nine winters. Name yourself.",
			"I have buried better warriors than you.",
			"My blood kept this road before your kings had names.",
		],
		"greedy": [
			"The road has a price. Steel or coin.",
			"My warriors eat. Who pays for the meat?",
			"You carry much. The weak should carry less.",
		],
		"nervous": [
			"The flowers took my brother. Are you clean of it?",
			"We have wounded. Stay back from the fire.",
			"Quiet. The dark listens when blood falls.",
		],
		"curious": [
			"You did not strike first. Why?",
			"What do your dead become, above?",
			"Few come to talk. Speak, then.",
		],
	},
}

## How each approach lands on each mood, in disposition.
const REACTION := {
	"flatter": {"proud": 26, "greedy": 2, "nervous": -4, "curious": 10},
	"reassure": {"proud": -8, "greedy": -2, "nervous": 26, "curious": 8},
	"story": {"proud": 4, "greedy": -6, "nervous": 2, "curious": 26},
	"tribute": {"proud": 0, "greedy": 34, "nervous": 12, "curious": 8},
	"threaten": {"proud": -30, "greedy": -12, "nervous": -6, "curious": -18},
}

## What your hero says, shown before you commit.
const APPROACH := {
	"flatter": ["Honour them", "\"Few could hold a place like this.\""],
	"reassure": ["Calm them", "\"We mean no harm to you or yours.\""],
	"story": ["Share a tale", "\"Let me tell you what it's like up there.\""],
	"tribute": ["Offer tribute", "\"Take this, and think well of us.\""],
	"threaten": ["Threaten", "\"Walk away while you still have legs.\""],
	"passage": ["Ask for passage", "\"Let us by. We want nothing here.\""],
	"learn": ["Ask about a word", "\"That word. What does it mean?\""],
}
