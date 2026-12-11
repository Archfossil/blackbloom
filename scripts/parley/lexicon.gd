class_name Lexicon
extends RefCounted
## What the party knows of each tongue. Saved between runs, so fluency is long-term progress.
## Every word has one fixed foreign form. Learn it once and it reads as English from then on.

const TONGUE := {"goblin": "Skritt", "orc": "Urghal"}
const COLOR := {"goblin": Color("a9b665"), "orc": Color("d08a5c")}

const _HEAD := {
	"goblin": ["sk", "kr", "gn", "zi", "ik", "ch", "sn", "pt", "gr", "ti"],
	"orc": ["gr", "ur", "dh", "kh", "mo", "gh", "br", "th", "az", "ro"],
}
const _BODY := {
	"goblin": ["ee", "i", "a", "itt", "ik", "ek", "az", "ip"],
	"orc": ["u", "o", "a", "og", "ur", "ash", "ukk", "um"],
}
const _TAIL := {
	"goblin": ["k", "t", "x", "kit", "z", "ch", ""],
	"orc": ["gh", "k", "nar", "m", "gash", "d", ""],
}
## Grammar glue everyone picks up from tone. Never needs learning.
const GLUE := ["a", "an", "the", "of", "to", "is", "in", "and", "or", "it", "at", "no", "oh", "ha"]

var known := {"goblin": {}, "orc": {}}

static var _vocabulary := {}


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
	return word in GLUE or known[race].has(word)


## 0-1 share of the tongue you understand.
func fluency(race: String) -> float:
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
		file.store_string(JSON.stringify({"goblin": known.goblin.keys(), "orc": known.orc.keys()}))


func load_from(path: String) -> void:
	known = {"goblin": {}, "orc": {}}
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
