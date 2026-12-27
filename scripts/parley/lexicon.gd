class_name Lexicon
extends RefCounted
## What the party knows of each tongue. Saved between runs, so fluency is long-term progress.
## Every word has one fixed foreign form. Learn it once and it reads as English from then on.

## Skritt is goblin street slang. A people that isn't here speaks Madaic, like you, and is always understood.
const TONGUE := {"goblin": "Skritt"}
## Every people's colour in the UI, whatever they speak.
const COLOR := {"goblin": Color("a9b665"), "bandit": Color("d08a5c"), "orc": Color("a3463a"),
	"rat": Color("a08a78"), "undead": Color("9fb0b8"), "ooze": Color("9a6cc0"), "wight": Color("9fe3ff"), "nemesis": Color("d9472b"),
	"wolf": Color("8a8478"), "spider": Color("8a8478"), "keeper": Color("e9d25a"), "watch": Color("8fa3c0"),
	"workings": Color("b98ad9"), "crypt": Color("9fb0b8"), "wildwood": Color("7a9a5a")}

const _HEAD := {
	"goblin": ["sk", "kr", "gn", "zi", "ik", "ch", "sn", "pt", "gr", "ti"],
}
const _BODY := {
	"goblin": ["ee", "i", "a", "itt", "ik", "ek", "az", "ip"],
}
const _TAIL := {
	"goblin": ["k", "t", "x", "kit", "z", "ch", ""],
}
## Grammar glue everyone picks up from tone. Never needs learning.
const GLUE := ["a", "an", "the", "of", "to", "is", "in", "and", "or", "it", "at", "no", "oh", "ha"]

var known := {"goblin": {}}

static var _vocabulary := {}


static func has_tongue(race: String) -> bool:
	return TONGUE.has(race)


static func vocabulary(race: String) -> Array:
	if not _vocabulary.has(race):
		var words := {}
		for mood: String in ParleyLines.LINES[race]:
			for line: String in ParleyLines.LINES[race][mood]:
				for word in split(line):
					if not word in GLUE:
						words[word] = true
		_vocabulary[race] = words.keys()
	return _vocabulary[race]


static func split(line: String) -> Array[String]:
	var out: Array[String] = []
	for piece in line.to_lower().split(" ", false):
		var word := _bare(piece)
		if not word.is_empty():
			out.append(word)
	return out


## The foreign form of a word: stable forever, different per tongue.
static func foreign(race: String, word: String) -> String:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([race, word])
	var out := ""
	for i in clampi(int(word.length() / 3.0), 1, 3):
		out += str(_HEAD[race][rng.randi_range(0, 9)]) + str(_BODY[race][rng.randi_range(0, 7)])
	return out + str(_TAIL[race][rng.randi_range(0, 6)])


func knows(race: String, word: String) -> bool:
	return not has_tongue(race) or word in GLUE or known[race].has(word)


## 0-1 share of the tongue you understand.
func fluency(race: String) -> float:
	if not has_tongue(race):
		return 1.0
	return float(known[race].size()) / maxf(vocabulary(race).size(), 1.0)


## 0-1 share of one line you understand.
func grasp(race: String, line: String) -> float:
	var words := split(line)
	var count := 0
	for word in words:
		if knows(race, word):
			count += 1
	return float(count) / maxf(words.size(), 1.0)


## BBCode: known words in English, the rest in the denizen's tongue.
func render(race: String, line: String) -> String:
	var out := PackedStringArray()
	var tint: String = COLOR[race].to_html(false)
	for piece in line.split(" ", false):
		var word := _bare(piece)
		if word.is_empty() or knows(race, word):
			out.append(piece)
			continue
		var strange := foreign(race, word)
		if piece[0] != piece[0].to_lower():
			strange = strange.capitalize()
		out.append("[color=#%s][i]%s[/i][/color]" % [tint, piece.to_lower().replace(word, strange)])
	return " ".join(out)


## Learn up to `count` new words, taking them from `prefer` first. Returns what was learned.
func learn(race: String, count: int, rng: RandomNumberGenerator, prefer := "") -> Array[String]:
	var out: Array[String] = []
	var pool: Array = split(prefer).filter(func(w: String) -> bool: return not knows(race, w))
	var rest: Array = vocabulary(race).filter(func(w: String) -> bool: return not knows(race, w) and not w in pool)
	while out.size() < count and (not pool.is_empty() or not rest.is_empty()):
		var from := pool if not pool.is_empty() else rest
		var word: String = from.pop_at(rng.randi_range(0, from.size() - 1))
		if not known[race].has(word):
			known[race][word] = true
			out.append(word)
	return out


func save_to(path: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify({"goblin": known.goblin.keys()}))


func load_from(path: String) -> void:
	known = {"goblin": {}}
	if not FileAccess.file_exists(path):
		return
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if data is Dictionary:
		for race: String in known:
			for word: Variant in data.get(race, []):
				known[race][str(word)] = true


static func _bare(piece: String) -> String:
	var out := ""
	for c in piece.to_lower():
		if (c >= "a" and c <= "z") or c == "'":
			out += c
	return out
