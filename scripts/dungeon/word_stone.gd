class_name WordStone
extends Interactable
## A carved stone in one of the denizens' tongues. Reading it teaches words for good.

var race := "goblin"


func _build() -> void:
	hold_seconds = 1.5
	block(Vector3(0.7, 1.5, 0.25), Vector3(0, 0.75, 0), Color("4b4f57"))
	for i in 4:
		block(Vector3(0.42 - 0.06 * (i % 2), 0.05, 0.02), Vector3(0, 0.6 + 0.2 * i, 0.135), Color("6fa7a0"), 0.8)


func prompt_for(_hero: Fighter) -> String:
	return "Hold to study the %s carving" % Lexicon.TONGUE[race]


func use(hero: Fighter) -> void:
	enabled = false
	var words := Run.lexicon.learn(race, 3 + int(hero.data.wits), rng)
	if words.is_empty():
		Events.say("Nothing here you don't already know")
		return
	Events.words_learned.emit(race, words)
	Sfx.play("learn")
	Run.save_lexicon()
