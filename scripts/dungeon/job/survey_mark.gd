class_name SurveyMark
extends Interactable
## A Survey's mark (Board): a cairn at a place's far end, where bearings are taken and the way down is
## chalked on the stone. Slow and loud work: hammering in a peg, calling out measures. Set, the place
## is "surveyed" on the chart (Run.survey_marks).

const TAKE := 6.0                 ## seconds at the cairn
const TAKE_TRAINED := 3.5         ## with INT (Survival) Trained
const HEARD := 10.0               ## how far the hammering carries
const TENSION := 2.0

var level: NodeLevel
var _chalk: MeshInstance3D


func _build() -> void:
	radius = 2.0
	hold_seconds = TAKE
	for i in 3:
		block(Vector3(0.6 - 0.15 * i, 0.22, 0.5 - 0.12 * i), Vector3(0, 0.11 + 0.22 * i, 0), Color("6a665e").darkened(0.08 * i))
	post(0.03, 0.03, 1.1, Vector3(0.38, 0.55, 0), Color("8a6a44"))
	_chalk = block(Vector3(0.36, 0.12, 0.02), Vector3(0, 0.45, 0.26), Color("eeeae0"), 0.4)
	_chalk.visible = false


func seconds_for(hero: Fighter) -> float:
	return TAKE_TRAINED if MineWork.trained(hero, "INT (Survival)") else TAKE


func prompt_for(_hero: Fighter) -> String:
	return Board.SURVEY_TOOL


func use(hero: Fighter) -> void:
	restore_used()
	if level:
		level.info.surveyed = true
	Events.noise.emit(global_position, HEARD, hero)
	Tension.add(TENSION, "Hammering and calling out measures")
	Events.say("%s marks the way. %s" % [hero.display_name, Run.job_progress_line()], Color("d8b65a"))
	Sfx.play("block", self)


func restore_used() -> void:
	enabled = false
	if _chalk:
		_chalk.visible = true
