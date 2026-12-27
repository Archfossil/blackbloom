class_name Captive
extends Interactable
## A Retrieve's lost one (Board): alive, tied or cornered at the place the client named. Cut loose, they
## walk with the party as an unarmed Follower (NodeLevel.free_captive) until they're home.

var level: NodeLevel
var who := ""


func _build() -> void:
	radius = 2.0
	hold_seconds = 2.0
	var cloth := Color("7a6a54")
	block(Vector3(0.5, 0.5, 0.35), Vector3(0, 0.25, 0), cloth)                 # sat hunched
	block(Vector3(0.42, 0.45, 0.3), Vector3(0, 0.72, -0.05), cloth.darkened(0.1))
	block(Vector3(0.24, 0.26, 0.24), Vector3(0, 1.08, 0), Color("b08767"))       # head bowed
	block(Vector3(0.56, 0.06, 0.4), Vector3(0, 0.7, 0), Color("a08a5a"))         # rope
	post(0.06, 0.06, 1.6, Vector3(0, 0.8, -0.3), Color("4a3a2a"))               # the post they're tied to


func prompt_for(_hero: Fighter) -> String:
	return "Hold to cut %s loose" % who


func use(hero: Fighter) -> void:
	restore_used()
	Events.say("%s cuts %s loose. \"You came. You actually came.\"" % [hero.display_name, who], Color("d8b65a"))
	if level:
		level.free_captive(global_transform)


func restore_used() -> void:
	enabled = false
	visible = false
