class_name JobPrize
extends Interactable
## What a board job sends you down for (Board): a Hunt's trophy, waiting where its quarry falls, or a
## Retrieve's relic. Taken, it's the job item (Run.job_progress.item): it rides home with the party,
## and it can't be sold or left behind.

## The job item's name, as the report will show it.
var what := ""
## A trophy: nothing to see until the quarry is dead (NodeLevel.quarry_fell).
var trophy := false


func _build() -> void:
	radius = 2.0
	hold_seconds = 1.0
	if trophy:
		block(Vector3(0.5, 0.3, 0.4), Vector3(0, 0.15, 0), Color("cfc4a8"))
		block(Vector3(0.7, 0.05, 0.5), Vector3(0, 0.02, 0), Color("4a3226"))
	else:
		block(Vector3(0.7, 0.45, 0.45), Vector3(0, 0.22, 0), Color("6a4a2a"))
		block(Vector3(0.3, 0.25, 0.3), Vector3(0, 0.6, 0), Color("d8b65a"), 0.8)
	if trophy:
		_hide()


func _hide() -> void:
	enabled = false
	visible = false


## The quarry is dead: its trophy lies here for the taking.
func reveal(at: Vector3) -> void:
	global_position = at
	visible = true
	enabled = true


func prompt_for(_hero: Fighter) -> String:
	return "Hold to take %s" % what.to_lower() if trophy else "Hold to take %s" % what


func use(hero: Fighter) -> void:
	_hide()
	Run.job_progress.item = what
	Events.say("%s takes %s. Now get it home." % [hero.display_name, what if not trophy else what.to_lower()], Color("d8b65a"))
	Sfx.play("coin", self)


func restore_used() -> void:
	_hide()
