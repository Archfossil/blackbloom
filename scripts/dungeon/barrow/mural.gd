class_name Mural
extends Interactable
## One picture from Harrowmund's life. Everyone who looks long enough learns something; sharp wits are quicker.
## The order they hang in is the order the faces want.

enum Scene { FARMER, WARRIOR, KING }

const TEXT: Array[String] = [
	"A farmer at his plough, with wheat to his waist. The first years of a life.",
	"The same man, older, on a hill of bodies. His spear is as tall as he is.",
	"The same man, old, on a throne. Cut under his feet, a name: HARROWMUND.",
]
const SHORT: Array[String] = ["the farmer", "the warrior", "the king"]

var picture := Scene.FARMER
var level: BarrowLevel


func _build() -> void:
	radius = 2.0
	hold_seconds = 3.0
	block(Vector3(2.6, 1.9, 0.03), Vector3(0, 1.6, 0.02), Color("6a5a48"))
	var ochre := Color("b5793c")
	var red := Color("8a3528")
	match picture:
		Scene.FARMER:
			for i in 7:
				block(Vector3(0.05, 0.5, 0.02), Vector3(-1.05 + 0.2 * i, 1.0, 0.05), Color("d0b050"))
			_person(Vector3(0.6, 1.0, 0.05), ochre)
			block(Vector3(0.7, 0.07, 0.02), Vector3(0.1, 1.25, 0.06), Color("4a3524")).rotation.z = 0.3
		Scene.WARRIOR:
			for i in 5:
				block(Vector3(0.7 - 0.1 * i, 0.12, 0.02), Vector3(0, 0.85 + 0.12 * i, 0.05), red)
			_person(Vector3(0, 1.45, 0.06), ochre)
			block(Vector3(0.05, 1.2, 0.02), Vector3(0.35, 1.85, 0.07), Color("c8c0b0"))
		Scene.KING:
			block(Vector3(0.7, 1.1, 0.02), Vector3(0, 1.4, 0.05), red)
			_person(Vector3(0, 1.1, 0.07), ochre)
			for x: float in [-0.1, 0.0, 0.1]:
				block(Vector3(0.05, 0.16, 0.02), Vector3(x, 1.95, 0.08), Color("e0c050"), 0.3)


func _person(at: Vector3, color: Color) -> void:
	block(Vector3(0.24, 0.55, 0.02), at + Vector3(0, 0.3, 0), color)
	block(Vector3(0.17, 0.17, 0.02), at + Vector3(0, 0.7, 0), color)


func prompt_for(_hero: Fighter) -> String:
	return "Hold to study the painting of %s" % SHORT[picture]


func seconds_for(hero: Fighter) -> float:
	return hold_seconds / (1.0 + 0.3 * float(hero.data.wits)) / hero.vigour()


func use(_hero: Fighter) -> void:
	Events.say(TEXT[picture], Color("d8b65a"))
	Sfx.play("learn", self)
	if picture == Scene.KING:
		level.learn_the_name()
