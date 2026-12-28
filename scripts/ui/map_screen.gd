class_name MapScreen
extends Control
## The node chart between fights: pick an adjacent node, choose how to enter, rest, or get out.

signal travel(id: int)
## The player wants out; main asks if they're sure.
signal leave
signal descend
## Camp where you stand: main makes it a Checkpoint if there's a crew.
signal rest
## Who walks first.
signal marching

const KIND_MARK := {"surface": "^", "den": "D", "crossing": "X", "cache": "C", "camp": "R", "gate": "G", "barrow": "B", "cellar": "F", "breach": "!", "heart": "!"}

var _selected := -1
var _back_ways := {}             ## node id: has a crawlway in (worked out once)
## Online, on a guest's screen: the host picks the way. This only shows it.
var watching := false
var _t := 0.0
var _stick_ready := true


func _ready() -> void:
	# set_anchors_preset alone keeps the old 0x0 size; the offsets must be set too.
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_select_default()


func _process(delta: float) -> void:
	_t += delta
	if watching:
		queue_redraw()
		return
	_navigate()
	if Input.is_action_just_pressed("interact"):
		_confirm()
	elif Input.is_action_just_pressed("special_1") and Run.contract.is_empty():
		next_approach()
		Sfx.play("tick")
	elif Input.is_action_just_pressed("special_2") and can_rest():
		rest.emit()
		return
	elif Input.is_action_just_pressed("open_case") or Input.is_action_just_pressed("swap_hero") and Input.is_action_pressed("modifier"):
		marching.emit()
		return
	elif Input.is_action_just_pressed("swap_hero"):
		_swap_lead()
	elif (Input.is_action_just_pressed("back") or Input.is_action_just_pressed("ui_cancel")) and can_extract():
		leave.emit()
		return
	queue_redraw()


func selected() -> int:
	return _selected


func show_selected(id: int) -> void:
	if id >= 0 and id < Run.map.nodes.size():
		_selected = id


func _unhandled_input(event: InputEvent) -> void:
	if watching:
		return
	if event is InputEventMouseMotion or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		for id: int in Run.current().links:
			if _at(id).distance_to(event.position) < 44.0:
				_selected = id
				if event is InputEventMouseButton:
					_confirm()
				return


func can_rest() -> bool:
	return Run.current().status == DungeonMap.Status.SECURED


## You can walk out from the surface, or from the gate once it is yours.
func can_extract() -> bool:
	return Run.current_id == 0 and Run.map.nodes.any(func(n: Dictionary) -> bool: return n.id != 0 and (n.status != DungeonMap.Status.UNKNOWN or n.has("memory"))) \
		or at_the_gate()


func at_the_gate() -> bool:
	return Run.contract.is_empty() and Run.current_id == Run.map.last_id()


func _select_default() -> void:
	var links: Array = Run.current().links
	_selected = links[0]
	for id: int in links:
		if Run.map.nodes[id].layer > Run.map.nodes[_selected].layer:
			_selected = id


func _confirm() -> void:
	if at_the_gate() and _selected == Run.map.last_id():
		descend.emit()
	elif _selected in Run.current().links:
		if Run.map.held(Run.current_id, _selected):
			Events.say("The stair down is still held. Clear %s first." % Run.current().name, Ui.BLOOD.lightened(0.3))
			Sfx.play("tick")
			return
		travel.emit(_selected)


func _swap_lead() -> void:
	for step in range(1, Run.party.size()):
		var i := (Run.lead + step) % Run.party.size()
		if Run.party[i].alive:
			Run.lead = i
			Sfx.play("tick")
			return


func _navigate() -> void:
	var v := Controls.move_vector()
	if v.length() < 0.5:
		v = Vector2(Input.get_axis("ability_left", "ability_right"), Input.get_axis("ability_up", "ability_down"))
	if v.length() < 0.5:
		v = Controls.aim_vector()
	if v.length() < 0.5:
		_stick_ready = true
		return
	if not _stick_ready:
		return
	_stick_ready = false
	var options: Array = Run.current().links.duplicate()
	if at_the_gate():
		options.append(Run.map.last_id())
	# Whichever option lies most nearly that way from where you stand.
	var best := _selected
	var best_score := 0.25
	for id: int in options:
		var from := _at(_selected)
		var to := _at(id) - from
		if id == _selected or to.length() < 1.0:
			continue
		var score := v.normalized().dot(to.normalized())
		if score > best_score:
			best_score = score
			best = id
	if best != _selected:
		_selected = best
		Sfx.play("tick")


func _at(id: int) -> Vector2:
	var n := Run.map.nodes[id]
	var layers: int = Run.map.nodes[-1].layer
	var x := lerpf(size.x * 0.12, size.x * 0.66, float(n.layer) / maxf(layers, 1.0))
	var y := size.y * 0.5 + (float(n.lane) - (float(n.lanes) - 1.0) * 0.5) * 210.0
	return Vector2(x, y + sin(float(n.id) * 2.4) * 22.0)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("0a090c"))
	# The Bloom creeps in from the deep end as Tension climbs.
	for i in 40:
		var p := Vector2(size.x * (1.0 - fmod(i * 0.0371, 0.5) * (0.3 + Tension.value * 0.012)), size.y * fmod(i * 0.618, 1.0))
		draw_circle(p, 30.0 + fmod(i * 37.0, 60.0) + sin(_t * 0.6 + i) * 6.0, Color(0.33, 0.12, 0.45, 0.035 + Tension.value * 0.0006))
	Ui.text(self, Vector2(60, 80), Run.job_info().name if Run.contract else "The Black Bloom", 44, Ui.BONE)
	var hard := "   %s. %s" % [Board.difficulty(int(Run.board_job.die)), Board.tension_line(int(Run.board_job.die))] if not Run.board_job.is_empty() else ""
	if not Run.contract or Run.job_kind() == "banish":
		Ui.text(self, Vector2(60, 112), "Banish the Bloom. Pay: %d%s" % [Run.job_info().pay, hard] if Run.contract else "Depth %d   Seed %d" % [Run.depth, Run.seed_value], 18, Color(Ui.BONE, 0.5))
	else:
		Ui.text(self, Vector2(60, 112), "%s. Pay: %d%s" % [_cap(String(Run.job_info().job_text)), Run.job_info().pay, hard], 18, Color(Ui.BONE, 0.5))
		Ui.text(self, Vector2(60, 138), Run.job_progress_line() + " The heart can wait, or not.", 18, Color("d8b65a"))
	_draw_status()
	_draw_crew()
	for n in Run.map.nodes:
		for other: int in n.links:
			if other > n.id:
				var open: bool = Run.current_id in [n.id, other]
				draw_line(_at(n.id), _at(other), Color(Ui.BONE, 0.55 if open else 0.16), 3.0 if open else 2.0, true)
	for n in Run.map.nodes:
		_draw_node(n)
	_draw_panel()


func _draw_status() -> void:
	var most := " of %d" % roundi(Tension.ceiling()) if Tension.ceiling() < 100.0 else ""
	Ui.text(self, Vector2(60, size.y - 150), "Tension %d%s   %s" % [roundi(Tension.value), most, Tension.tier_name()], 22, Tension.color())
	Ui.bar(self, Rect2(60, size.y - 138, 380, 10), Tension.value / 100.0, Tension.color())
	var bargain := ""
	if not Run.boons.is_empty():
		bargain = "On the next new node: %s.  " % ", ".join(Run.boons.map(func(id: String) -> String: return Boons.DATA[id].name))
	if Run.omen > 0:
		bargain += "The dungeon holds %d Omen to spend against you%s." % [Run.omen, ", and after a Reckoning it can spend it all on the next new node" if Run.reckoning else ""]
	Ui.text(self, Vector2(60, size.y - 182), bargain, 18, Color("b98ad9"))
	for i in Run.party.size():
		var member := Run.party[i]
		var at := Vector2(60 + 260 * i, size.y - 85)
		var name_text: String = member.data.name + (" (you)" if i == Run.lead else "")
		Ui.text(self, at, name_text if member.alive else name_text + " - dead", 19, Color("d8b65a") if i == Run.lead else Ui.BONE)
		Ui.bar(self, Rect2(at + Vector2(0, 9), Vector2(190, 9)), float(member.hp) / float(member.data.hp) if member.alive else 0.0, Ui.BLOOD)
		var worn := PackedStringArray()
		for condition: String in ["exhaustion", "dread"]:
			if member.alive and member[condition] >= 1.0:
				worn.append("%s %d" % [condition.capitalize(), int(member[condition])])
		if member.alive and int(member.get("corroded", 0)) > 0:
			worn.append("Corroded -%d%%" % roundi(100.0 * MonsterMoves.CORRODE * int(member.corroded)))
		Ui.text(self, at + Vector2(0, 34), "   ".join(worn), 14, Color("b98ad9"))
	Ui.text(self, Vector2(60, size.y - 32), "%d coin   Treasure worth %d" % [Run.coins, Run.finds_value()] if Run.contract else "%d coin   Treasure worth %d   %s %d%%" % [Run.coins, Run.finds_value(),
		Lexicon.TONGUE.goblin, roundi(Run.lexicon.fluency("goblin") * 100)], 18, Color(Ui.BONE, 0.7))


## Cleared ground is only crossed, never walked again, so a shrine left there is out of reach.
## The crew under the title, and a banner on each place it holds.
func _draw_crew() -> void:
	var y := 150.0
	for line in Run.crew.summary():
		Ui.text(self, Vector2(60, y), line, 18, Color("c8b88a") if not Run.crew.cut else Color("e0913a"))
		y += 26
	var held := Run.crew.checkpoints
	for i in held.size():
		var id := int(held[i].node)
		if id < 0 or id >= Run.map.nodes.size():
			continue
		var at := _at(id) + Vector2(-30, -30)
		var count := Run.crew.at_hand() if i == held.size() - 1 else int(held[i].held)
		var colour := Color("c8b88a") if count > 0 else Color("c2452d")
		draw_line(at, at + Vector2(0, -26), colour, 2.0)
		draw_colored_polygon(PackedVector2Array([at + Vector2(0, -26), at + Vector2(16, -21), at + Vector2(0, -16)]), colour)
		Ui.text(self, at + Vector2(4, 14), str(count), 15, colour)


## What the client said about this place, for a board job.
func _job_note(n: Dictionary) -> String:
	if Run.board_job.is_empty():
		return ""
	var job: Dictionary = Run.board_job
	var parts: Array[String] = []
	match String(n.get("job", "")):
		"lair":
			parts.append("%s lairs here." % _cap(String(job.quarry.name)) if not n.get("quarry_dead", false) else "%s lies dead here." % _cap(String(job.quarry.name)))
		"hold":
			if job.has("relic"):
				parts.append("%s was last seen here." % _cap(String(job.relic.name)))
		"depth":
			parts.append("The depth the client wants mapped.")
	if n.get("captive_here", false) and job.has("captive"):
		parts.append("%s is somewhere in here." % job.captive.name)
	if n.get("survey_mark", false):
		parts.append("Surveyed." if n.get("surveyed", false) else "Not surveyed yet.")
	return " ".join(parts)


static func _cap(text: String) -> String:
	return text.left(1).to_upper() + text.substr(1)


func _offers_shrine(n: Dictionary) -> bool:
	return n.shrine and not n.has("shrine_used") and n.status != DungeonMap.Status.SECURED


func _draw_node(n: Dictionary) -> void:
	var at := _at(n.id)
	var here: bool = n.id == Run.current_id
	var reachable: bool = n.id in Run.current().links and not Run.map.held(Run.current_id, n.id)
	var fill := Color("1a181d")
	if n.status == DungeonMap.Status.SECURED:
		fill = Color("2c3a2a")
	elif n.status == DungeonMap.Status.BYPASSED:
		fill = Color("3b3222")
	var edge := Color(Ui.BONE, 0.95 if reachable or here else 0.3)
	draw_circle(at, 32, fill)
	draw_arc(at, 32, 0, TAU, 40, edge, 2.5, true)
	if here:
		draw_arc(at, 41 + sin(_t * 3.0) * 2.0, 0, TAU, 40, Color("d8b65a"), 3.0, true)
	if n.id == _selected:
		draw_arc(at, 48, _t, _t + PI * 1.5, 40, Ui.BONE, 3.0, true)
	Ui.text(self, at + Vector2(0, 9), KIND_MARK[n.kind], 26, edge, Ui.CENTER)
	if n.has("job") or n.get("captive_here", false):
		var star := at + Vector2(-27, -27)
		draw_colored_polygon(PackedVector2Array([star + Vector2(0, -12), star + Vector2(4, -4), star + Vector2(12, 0), star + Vector2(4, 4),
			star + Vector2(0, 12), star + Vector2(-4, 4), star + Vector2(-12, 0), star + Vector2(-4, -4)]), Color(Color("d8b65a"), edge.a))
	if n.get("surveyed", false):
		draw_arc(at, 26, 0, TAU, 24, Color("eeeae0", 0.7), 2.0, true)
	if _offers_shrine(n):
		var d := at + Vector2(27, -27)
		draw_colored_polygon(PackedVector2Array([d + Vector2(0, -11), d + Vector2(8, 0), d + Vector2(0, 11), d + Vector2(-8, 0)]), Color(Color("b98ad9"), edge.a))
	var wide := Ui.width(str(n.name), 17) + 12.0
	draw_rect(Rect2(at + Vector2(-wide / 2, 51), Vector2(wide, 24)), Color("0a090c"))  # paths stop at the name
	Ui.text(self, at + Vector2(0, 68), str(n.name), 17, edge, Ui.CENTER)


func _draw_panel() -> void:
	var x := size.x * 0.75
	draw_rect(Rect2(x, 0, size.x - x, size.y), Color(0, 0, 0, 0.55))
	x += 34
	var y := 90.0
	if at_the_gate():
		Ui.text(self, Vector2(x, y), "The gate is behind you", 26, Ui.BONE)
		y += 40
		for line in ["Walk out with %d worth of haul," % Run.haul_value(), "or go down while the Bloom is %s." % Tension.tier_name().to_lower()]:
			Ui.text(self, Vector2(x, y), line, 19, Color(Ui.BONE, 0.8))
			y += 27
	elif _selected >= 0:
		var n := Run.map.nodes[_selected]
		Ui.text(self, Vector2(x, y), str(n.name), 28, Ui.BONE)
		y += 34
		var about: String = DungeonMap.MINE_INFO.get(n.kind, DungeonMap.KIND_INFO[n.kind]) if n.get("mine", false) else DungeonMap.KIND_INFO[n.kind]
		for line in _wrap(about, 38):
			Ui.text(self, Vector2(x, y), line, 18, Color(Ui.BONE, 0.8))
			y += 25
		if n.get("deep", false):
			Ui.text(self, Vector2(x, y), "Something older than the Bloom woke down here.", 18, Color("c8b090"))
			y += 25
		if Run.map.held(Run.current_id, n.id):
			Ui.text(self, Vector2(x, y), "The stair is still held. Clear it to go down.", 18, Ui.BLOOD.lightened(0.3))
			y += 25
		elif n.get("lower", false):
			Ui.text(self, Vector2(x, y), "Below the stair: older, darker, longer.", 18, Color("8a9ab0"))
			y += 25
		if int(n.get("trapped", 0)) > int(n.get("freed", 0)):
			Ui.text(self, Vector2(x, y), "Tapping, from behind a fall of rock.", 18, Color("9fc0d8"))
			y += 25
		if _offers_shrine(n):
			Ui.text(self, Vector2(x, y), "A shrine stands here.", 18, Color("b98ad9"))
			y += 25
		for line in _wrap(_job_note(n), 38):
			Ui.text(self, Vector2(x, y), line, 18, Color("d8b65a"))
			y += 25
		if n.get("told", false) and n.status == DungeonMap.Status.UNKNOWN:
			Ui.text(self, Vector2(x, y), "The dead told you of it: traps and hidden doors.", 18, Rituals.COLOR)
			y += 25
		if n.status == DungeonMap.Status.SECURED:
			Ui.text(self, Vector2(x, y + 8), "Secured. Safe to cross and rest.", 18, Color("9fc08a"))
		else:
			if n.status == DungeonMap.Status.BYPASSED:
				Ui.text(self, Vector2(x, y + 8), "Bypassed. They're still in there.", 18, Color("e0913a"))
				y += 28
			elif n.has("memory"):
				Ui.text(self, Vector2(x, y + 8), "You fled this one. The dead stay dead.", 18, Color("e0913a"))
				y += 28
			Ui.text(self, Vector2(x, y + 8), "Threat %s" % "I".repeat(n.threat), 18, Ui.BLOOD.lightened(0.25))
			Ui.text(self, Vector2(x, y + 36), "Mostly %s" % Enemies.PEOPLE[n.race], 18, Lexicon.COLOR[n.race])
	if Run.contract.is_empty():
		_draw_approach(x)
	y = size.y - 220
	var actions: Array = [["interact", "Descend deeper" if at_the_gate() and _selected == Run.map.last_id() else "Enter"],
		["swap_hero", "Change hero"], ["open_case", "Marching order: %s first" % Run.party[Run.march()[0]].data.name]]
	if Run.contract.is_empty():
		actions.insert(1, ["special_1", "Change approach"])
	if can_rest():
		var settle := "%s%d" % ["+" if Run.rest_tension() > 0.0 else "", int(Run.rest_tension())]
		actions.append(["special_2", ("Make a Checkpoint and camp (Tension %s)" if Run.crew.any() and Run.current_id != 0 else "Camp here (Tension %s)") % settle])
	if can_extract():
		actions.append(["back", "Leave the dungeon"])
	for a: Array in actions:
		Ui.text(self, Vector2(x, y), "[%s]" % Controls.label(a[0]), 19, Color("d8b65a"))
		Ui.text(self, Vector2(x + 78, y), a[1], 19, Ui.BONE)
		y += 32


## Case it, Breach, and the back way where the place you're looking at has a crawlway in.
func next_approach() -> void:
	match Run.approach:
		Run.Approach.CASE:
			Run.approach = Run.Approach.BREACH
		Run.Approach.BREACH:
			Run.approach = Run.Approach.BACK_WAY if back_way_here() else Run.Approach.CASE
		_:
			Run.approach = Run.Approach.CASE


func back_way_here() -> bool:
	if _selected < 0:
		return false
	if not _back_ways.has(_selected):
		_back_ways[_selected] = CrawlTunnel.has_back_way(Run.map.nodes[_selected])
	return _back_ways[_selected]


func _draw_approach(x: float) -> void:
	var y := size.y * 0.52
	var shown := Run.approach
	if shown == Run.Approach.BACK_WAY and not back_way_here():
		shown = Run.Approach.CASE  # no way in round the back here: you case it from the door
	var title: String = ["Case it", "Breach", "The back way"][shown]
	var tint: Color = [Color("7fa8c9"), Color("e0913a"), Color("9fc08a")][shown]
	Ui.text(self, Vector2(x, y), "Approach: %s" % title, 23, tint)
	var about: String = ["You slip in alone. The others wait at the door until you call, or the alarm does.",
		"Straight in together. Foes reel for %d seconds, but Tension jumps." % int(NodeLevel.SURPRISE_TIME),
		"You crawl in alone by a tunnel, deep inside and unseen. The others wait at the front door."][shown]
	for line in _wrap(about, 38):
		y += 25
		Ui.text(self, Vector2(x, y), line, 17, Color(Ui.BONE, 0.75))


func _wrap(text: String, columns: int) -> Array[String]:
	var out: Array[String] = [""]
	for word in text.split(" "):
		if out[-1].length() + word.length() + 1 > columns:
			out.append("")
		out[-1] = (out[-1] + " " + word).strip_edges()
	return out
