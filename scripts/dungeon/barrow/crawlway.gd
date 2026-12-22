class_name Crawlway
extends Interactable
## A rat tunnel between the warren and the Bloom Well. Only Small heroes fit.

var other_end: Crawlway


func _build() -> void:
	radius = 1.8
	hold_seconds = 1.5
	block(Vector3(1.0, 0.75, 0.5), Vector3(0, 0.37, -0.1), Color("2a2724"))
	block(Vector3(0.7, 0.55, 0.1), Vector3(0, 0.28, 0.16), Color("050505"))


func prompt_for(hero: Fighter) -> String:
	return "Hold to crawl through, alone" if fits(hero) else "A rat tunnel. Only someone Small would fit"


func fits(hero: Fighter) -> bool:
	return hero.data.get("small", false) and hero.carrying == null


func use(hero: Fighter) -> void:
	if fits(hero):
		hero.global_position = other_end.global_transform * Vector3(0, 0.05, 1.1)
		hero.velocity = Vector3.ZERO
		Events.say("%s wriggles through the rat tunnel" % hero.display_name, Color("9fc08a"))
