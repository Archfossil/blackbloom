class_name Campfire
extends Interactable
## Camp once per camp room. Ends wounds and exhaustion, but not dread; the hours feed Tension.
## With a crew, the place becomes a Checkpoint first: a patrol that breaks through is fought before the rest.

var level: NodeLevel


func _build() -> void:
	hold_seconds = 1.5
	for i in 5:
		var log_mesh := block(Vector3(0.12, 0.12, 0.8), Vector3(0, 0.08, 0), Color("3a2818"))
		log_mesh.rotation = Vector3(0.25, TAU * i / 5.0, 0)
	block(Vector3(0.25, 0.3, 0.25), Vector3(0, 0.25, 0), Color("ff8a30"), 3.0)
	Graphics.embers(self, Vector3(0, 0.4, 0), 18, 0.2)
	var light := OmniLight3D.new()
	light.light_color = Color("ff9a4a")
	light.light_energy = 2.0
	light.omni_range = 8.0
	light.shadow_enabled = true
	light.position.y = 1.0
	Graphics.dress_light(light)
	add_child(light)


func can_use(_hero: Fighter) -> bool:
	return enabled and not Tension.fighting


func prompt_for(_hero: Fighter) -> String:
	if not level.camp_problem().is_empty():
		return level.camp_problem()
	var settle := Run.rest_tension()
	return "Hold to camp (ends wounds and exhaustion, Tension %s%d)" % ["+" if settle > 0.0 else "", int(settle)]


func use(_hero: Fighter) -> void:
	if not level.camp_problem().is_empty():
		return
	if not level.hold_checkpoint():
		return  # the patrol is through: deal with it, then camp
	enabled = false
	level.checkpoint_rested(global_position)  # the Chirurgeon mends Injuries before the rest counts them
	for i in level.heroes.size():
		var hero: Fighter = level.heroes[i]
		if hero.escaped:
			continue
		if hero.state == Fighter.State.DOWNED:
			hero.revive()
		hero.win_back()
		hero.corroded = 0  # time to scour the blades
		hero.heal(hero.max_hp)
		var ill := false
		if not hero.disease.is_empty() and hero.state != Fighter.State.DEAD and i < Run.party.size():
			Run.party[i]["disease"] = hero.disease
			ill = not Disease.shake_off(Run.party[i], i, hero.rng)  # a CON (Endurance) check each rest
			hero.disease = Run.party[i].disease
		hero.exhaustion = Disease.after_rest(ill, hero.exhaustion, hero.lasting())
		hero.dread_meter = 0.0
		hero.stood = false
		hero.spent = {}
		hero.mana_tapped = 0
	Talents.camped(level.heroes)  # Inspiring Leader
	for line in Heritage.rested(level.heroes):  # a Wasteland Goblin's mutation
		Events.say(line, Color("9fc08a"))
	level.rest_beasts()
	level.forage_treats()
	for line in Ammo.fletch_party(Run.party):  # arrows whittled by the fire
		Events.say(line, Ammo.GREY)
	for line in Rituals.study(Run.party):  # a Ritualist's book, mastered
		Events.say(line, Rituals.COLOR)
	Run.rests += 1
	var settle := Run.rest_tension()
	Tension.add(settle, "Hours pass" if settle > 0.0 else "Your Followers keep the camp; the Bloom settles")
	Events.say("The party rests a while", Color("e0913a"))
	level.camped.emit()
