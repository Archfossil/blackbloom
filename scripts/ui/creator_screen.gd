class_name CreatorScreen
extends MenuScreen
## Character creation on one screen: choices on the left, attributes in the middle, and the
## finished sheet on the right, live. Up/down picks a row, left/right changes it.

signal created(sheet: CharacterSheet)

const COLUMN_TOP := 150.0
const COLUMN_WIDTH := 560.0

var sheet := CharacterSheet.new()

var _rng := RandomNumberGenerator.new()
var _choices := VBoxContainer.new()
var _skills := VBoxContainer.new()
var _numbers := VBoxContainer.new()
var _name := LineEdit.new()
var _summary := RichTextLabel.new()
var _about := ""
var _shop: MenuScreen                ## buying gear, over the sheet, once it's otherwise done
var _rows: Array[OptionRow] = []


## A button whose value steps left and right.
class OptionRow extends Button:
	signal stepped(by: int)
	var label := ""
	var read := Callable()        ## () -> String, the value to show

	func refresh() -> void:
		text = "%s    <  %s  >" % [label, read.call()]

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			grab_focus()
			stepped.emit(-1 if event.position.x < size.x * 0.5 else 1)
			accept_event()
			return
		for action: Array in [["ui_left", -1], ["ui_right", 1], ["ui_accept", 1]]:
			if event.is_action_pressed(action[0], action[0] != "ui_accept"):
				stepped.emit(action[1])
				accept_event()
				return


static func open(p_back: Callable) -> CreatorScreen:
	var screen := CreatorScreen.new()
	screen.heading = "Who are you?"
	screen.back = p_back
	return screen


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	_stale_press = _back_pressed()
	_rng.randomize()
	sheet.tidy()
	var left := VBoxContainer.new()
	left.position = Vector2(70, COLUMN_TOP)
	add_child(left)
	left.add_child(_choices)
	left.add_child(_skills)
	_numbers.position = Vector2(70 + COLUMN_WIDTH + 30, COLUMN_TOP)
	add_child(_numbers)
	for box: VBoxContainer in [left, _choices, _skills, _numbers]:
		box.add_theme_constant_override("separation", 5)
	_build_choices()
	_build_numbers()
	_summary.bbcode_enabled = true
	_summary.focus_mode = Control.FOCUS_NONE
	_summary.add_theme_font_override("normal_font", Ui.font())
	_summary.add_theme_font_size_override("normal_font_size", 19)
	_summary.add_theme_color_override("default_color", Ui.BONE)
	add_child(_summary)
	_refresh()
	_name.grab_focus()


func _process(_delta: float) -> void:
	if is_instance_valid(_shop):
		return  # the shop has the controls
	var x := 70 + COLUMN_WIDTH * 2 + 70
	_summary.position = Vector2(x, COLUMN_TOP)
	_summary.size = Vector2(size.x - x - 50, size.y - COLUMN_TOP - 60)
	queue_redraw()
	_check_back()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.035, 0.03, 0.045))
	Ui.text(self, Vector2(70, 80), heading, 50, Ui.BONE)
	Ui.text(self, Vector2(70, 120), "Up and down to choose a row, left and right to change it.", 18, Color(Ui.BONE, 0.6))
	var left := sheet.points_left()
	Ui.text(self, Vector2(100 + COLUMN_WIDTH, 120), "%d Build Point%s left" % [left, "" if left == 1 else "s"], 22, Color("d8b65a") if left else Color("9fc08a"))
	Ui.text(self, Vector2(70, size.y - 24), "[%s]  Back" % ("B" if Controls.using_pad else "Esc"), 19, Color(Ui.BONE, 0.6))


# --- Building ---

func _build_choices() -> void:
	_name.placeholder_text = "Name"
	_name.max_length = 24
	_name.custom_minimum_size = Vector2(COLUMN_WIDTH, 42)
	_name.add_theme_font_override("font", Ui.font())
	_name.add_theme_font_size_override("font_size", 22)
	_name.text_changed.connect(func(text: String) -> void:
		sheet.name = text
		_refresh())
	_choices.add_child(_name)
	_build_people()
	_choice("Origin", "origin", Rulebook.origins().keys(), _about_origin)
	_choice("Class", "job", HeroKits.KITS.keys(), _about_class)
	var gear := _row("Gear", func() -> String: return "Buy your own" if sheet.shopped else "The class kit")
	gear.stepped.connect(func(_by: int) -> void:
		sheet.shopped = not sheet.shopped
		_about = _ABOUT_GEAR
		Sfx.play("tick")
		_refresh())
	gear.focus_entered.connect(func() -> void:
		_about = _ABOUT_GEAR
		_write_summary())
	_choices.add_child(gear)
	_choice("Homeland speaks", "language", Rulebook.languages())
	_choice("Values most", "primary", Rulebook.colours())
	_choice("Pursues it with", "secondary", Rulebook.colours())
	_choice("Has worked for", "faction", Rulebook.faction_names(), _about_faction)


## 25 lineages, 89 heritages: pick the lineage, then a heritage within it.
func _build_people() -> void:
	var lineages: Array = []
	for heritage: String in Rulebook.heritages():
		if not Rulebook.heritages()[heritage].lineage in lineages:
			lineages.append(Rulebook.heritages()[heritage].lineage)
	lineages.sort()
	var kin := func(lineage: String) -> Array:
		return Rulebook.heritages().keys().filter(func(h: String) -> bool: return Rulebook.heritages()[h].lineage == lineage)
	var change := func(heritage: String) -> void:
		sheet.heritage = heritage
		sheet.settle_language()
		sheet.tidy()
		_about = _about_heritage()
		Sfx.play("tick")
		_refresh()
	var lineage_row := _row("Lineage", func() -> String: return sheet.people().lineage)
	lineage_row.stepped.connect(func(by: int) -> void:
		change.call(kin.call(lineages[wrapi(lineages.find(sheet.people().lineage) + by, 0, lineages.size())])[0]))
	var heritage_row := _row("Heritage", func() -> String: return sheet.heritage)
	heritage_row.stepped.connect(func(by: int) -> void:
		var options: Array = kin.call(sheet.people().lineage)
		change.call(options[wrapi(options.find(sheet.heritage) + by, 0, options.size())]))
	for row: OptionRow in [lineage_row, heritage_row]:
		row.focus_entered.connect(func() -> void:
			_about = _about_heritage()
			_write_summary())
		_choices.add_child(row)


func _build_numbers() -> void:
	for attribute in Rulebook.ATTRIBUTES:
		var row := _row(attribute, func() -> String:
			return "%d   %s" % [sheet.score(attribute), Rulebook.mod_text(sheet.score(attribute))])
		row.stepped.connect(func(by: int) -> void:
			Sfx.play("tick" if sheet.spend(attribute, by) else "block", null, -12.0)
			_refresh())
		_numbers.add_child(row)
	for entry: Array in [["Random", randomise], ["Enter the Bloom", finish], ["Back", func() -> void: back.call()]]:
		var button := Ui.menu_button(entry[0], entry[1])
		button.custom_minimum_size = Vector2(COLUMN_WIDTH, 46)
		_numbers.add_child(button)


func _row(label: String, read: Callable) -> OptionRow:
	var row := OptionRow.new()
	Ui.style_button(row, 20)
	row.custom_minimum_size = Vector2(COLUMN_WIDTH, 42)
	row.label = label
	row.read = read
	_rows.append(row)
	return row


## A row that walks through a list and writes the result to one property of the sheet.
## `about` returns the explanation shown while the row is selected.
func _choice(label: String, property: String, options: Array, about := Callable()) -> void:
	var row := _row(label, func() -> String: return sheet.get(property))
	row.stepped.connect(func(by: int) -> void:
		sheet.set(property, options[wrapi(options.find(sheet.get(property)) + by, 0, options.size())])
		sheet.tidy()
		if about.is_valid():
			_about = about.call()
		Sfx.play("tick")
		_refresh())
	if about.is_valid():
		row.focus_entered.connect(func() -> void:
			_about = about.call()
			_write_summary())
	_choices.add_child(row)


func _build_skills() -> void:
	for old: OptionRow in _skills.get_children():
		_rows.erase(old)
		_skills.remove_child(old)
		old.queue_free()
	var slots := sheet.skill_slots()
	for i in slots.size():
		var row := _row("Skill (%s)" % slots[i].from, func() -> String: return sheet.picks[i])
		row.stepped.connect(func(by: int) -> void:
			var options := sheet.options_for(i)
			sheet.picks[i] = options[wrapi(options.find(sheet.picks[i]) + by, 0, options.size())]
			Sfx.play("tick")
			_refresh())
		_skills.add_child(row)
	_build_feats()


## A Fighter's Calling and Feats, a Paladin's Oath, or a Cleric's Domain and spells, after the skills.
func _build_feats() -> void:
	if sheet.job == "Rogue":
		_build_specialties()
		return
	if not sheet.job == "Fighter" and not Spells.casts_spells(sheet.job):
		return
	var callings: Array = (Feats.CALLINGS if sheet.job == "Fighter" else Spells.CALLINGS[sheet.job]).keys()
	var calling_row := _row(_calling_label(), func() -> String: return sheet.calling_choice)
	calling_row.stepped.connect(func(by: int) -> void:
		sheet.calling_choice = callings[wrapi(callings.find(sheet.calling_choice) + by, 0, callings.size())]
		sheet.tidy_feats()  # the spells and Channel Divinity follow the Oath or Domain
		_about = _about_calling()
		Sfx.play("tick")
		_refresh())
	calling_row.focus_entered.connect(func() -> void:
		_about = _about_calling()
		_write_summary())
	_skills.add_child(calling_row)
	if sheet.job == "Wizard":
		var colour_row := _row("Colour", func() -> String: return sheet.colour)
		colour_row.stepped.connect(func(by: int) -> void:
			var colours := Spells.WIZARD_COLOURS
			sheet.colour = colours[wrapi(colours.find(sheet.colour) + by, 0, colours.size())]
			sheet.tidy_spells()  # the spellbook follows the colour
			_about = _ABOUT_COLOUR
			Sfx.play("tick")
			_refresh())
		colour_row.focus_entered.connect(func() -> void:
			_about = _ABOUT_COLOUR
			_write_summary())
		_skills.add_child(colour_row)
	for row in _spell_rows():
		_skills.add_child(row)
	for i in sheet.feats.size():
		var row := _row("Feat %d" % (i + 1), func() -> String: return Feats.feat_name(sheet.feats[i]))
		row.stepped.connect(func(by: int) -> void:
			var options: Array = Feats.open_at(sheet.level).filter(func(id: String) -> bool: return id == sheet.feats[i] or not id in sheet.feats)
			sheet.feats[i] = options[wrapi(options.find(sheet.feats[i]) + by, 0, options.size())]
			_about = _about_feat(sheet.feats[i])
			Sfx.play("tick")
			_refresh())
		row.focus_entered.connect(func() -> void:
			_about = _about_feat(sheet.feats[i])
			_write_summary())
		_skills.add_child(row)


## A Rogue's Specialist skills, from those trained.
func _build_specialties() -> void:
	for i in sheet.specialties.size():
		var row := _row("Specialty %d" % (i + 1), func() -> String: return sheet.specialties[i] if i < sheet.specialties.size() else "")
		row.stepped.connect(func(by: int) -> void:
			var options: Array = sheet.skills().filter(func(skill: String) -> bool: return skill == sheet.specialties[i] or not skill in sheet.specialties)
			sheet.specialties[i] = options[wrapi(options.find(sheet.specialties[i]) + by, 0, options.size())]
			_about = _ABOUT_SPECIALIST
			Sfx.play("tick")
			_refresh())
		row.focus_entered.connect(func() -> void:
			_about = _ABOUT_SPECIALIST
			_write_summary())
		_skills.add_child(row)


const _ABOUT_COLOUR := "[color=#d8b65a]Colour[/color]\nEvery Wizard is Blue. Red is fire, thunder and force; Black is shadow, sleep and unmaking. Your spellbook holds the spells of both your colours."
const _ABOUT_GEAR := "[color=#d8b65a]Gear[/color]\nTake the class kit, or spend 100 gp on Simple gear from your own class's catalogues, after Finish. What you don't spend is your coin. Buy carefully: a Rogue without Thieves' Tools has none."
const _ABOUT_SPECIALIST := "[color=#d8b65a]Specialist[/color]\nA d4 more on checks with this skill, and Stealth or Sleight of Hand go further still. A third at level 5."


func _calling_label() -> String:
	return {"Paladin": "Oath", "Cleric": "Domain", "Ranger": "Subclass", "Wizard": "Subclass"}.get(sheet.job, "Calling")


## A caster's chosen spells at creation, one row each: "Cantrip 1", "Spell 1".
func _spell_rows() -> Array[OptionRow]:
	var out: Array[OptionRow] = []
	for cantrips: bool in [true, false]:
		var chosen := sheet.chosen_spells(cantrips)
		for i in chosen.size():
			var label := "%s %d" % ["Cantrip" if cantrips else "Spell", i + 1]
			var row := _row(label, func() -> String:
				var now := sheet.chosen_spells(cantrips)
				return Spells.spell_name(now[i]) if i < now.size() else "")
			row.stepped.connect(func(by: int) -> void:
				var now := sheet.chosen_spells(cantrips)
				var options: Array = Spells.open_to(sheet.job, sheet.calling_choice, sheet.level, cantrips, sheet.spell_colours()).filter(func(id: String) -> bool:
					return id == now[i] or not id in sheet.spells)
				var next: String = options[wrapi(options.find(now[i]) + by, 0, options.size())]
				sheet.spells[sheet.spells.find(now[i])] = next
				_about = _about_spell(next)
				Sfx.play("tick")
				_refresh())
			row.focus_entered.connect(func() -> void:
				_about = _about_spell(sheet.chosen_spells(cantrips)[i])
				_write_summary())
			out.append(row)
	return out


func _about_spell(id: String) -> String:
	var spell: Dictionary = Spells.DIVINE[id]
	return "[color=#d8b65a]%s[/color]  (%s, %s)\n%s" % [spell.name, "cantrip" if int(spell.level) == 0 else "level %d" % spell.level, spell.colour, spell.text]


func _spell_labels() -> Array[String]:
	var out: Array[String] = []
	for cantrips: bool in [true, false]:
		for i in sheet.chosen_spells(cantrips).size():
			out.append("%s %d" % ["Cantrip" if cantrips else "Spell", i + 1])
	return out


func _about_calling() -> String:
	if sheet.job == "Cleric":
		var domain: Dictionary = Spells.DOMAINS[sheet.calling_choice]
		return "[color=#d8b65a]%s Domain[/color]  (%s)\n%s\nGives: %s.\nChosen for good. More Domains come later." % [sheet.calling_choice, domain.colour, domain.text,
			", ".join(Spells.granted("Cleric", sheet.calling_choice, 5).map(Spells.spell_name))]
	if sheet.job == "Ranger":
		return "[color=#d8b65a]%s[/color]\n%s\nMore subclasses come later." % [sheet.calling_choice, Spells.HUNTS[sheet.calling_choice].text]
	if sheet.job == "Wizard":
		return "[color=#d8b65a]%s[/color]\n%s\nMore subclasses come later." % [sheet.calling_choice, Spells.SCHOOLS[sheet.calling_choice].text]
	if sheet.job == "Paladin":
		var oath: Dictionary = Spells.OATHS[sheet.calling_choice]
		return "[color=#d8b65a]%s[/color]  (%s)\n%s\nChosen for good. More Oaths come later." % [Oaths.title(sheet.calling_choice), oath.colour, oath.text]
	return "[color=#d8b65a]%s[/color]\n%s" % [sheet.calling_choice, Feats.CALLINGS[sheet.calling_choice]]


func _about_feat(id: String) -> String:
	var feat: Dictionary = Feats.FIGHTER[id]
	var kind: String = {"passive": "Passive: always on", "strike": "A strike, on X or Y", "ability": "On the ability bar"}[feat.kind]
	return "[color=#d8b65a]%s[/color]  (%s)\n%s" % [feat.name, kind, feat.text]


## Left and right change values, so up and down must reach everything in one loop.
func _link_focus() -> void:
	var chain: Array[Control] = []
	for box: VBoxContainer in [_choices, _skills, _numbers]:
		for child: Control in box.get_children():
			chain.append(child)
	for i in chain.size():
		chain[i].focus_neighbor_top = chain[i - 1].get_path()
		chain[i].focus_neighbor_bottom = chain[(i + 1) % chain.size()].get_path()
		chain[i].focus_neighbor_left = chain[i].get_path()
		chain[i].focus_neighbor_right = chain[i].get_path()


# --- Actions ---

func randomise() -> void:
	sheet = CharacterSheet.random(_rng)
	_name.text = sheet.name
	_about = ""
	_refresh()


func finish() -> void:
	var wrong := sheet.problems()
	if wrong.is_empty():
		if sheet.shopped:
			open_shop()
			return
		_done()
		return
	_about = "[color=#e0913a]Not ready yet[/color]\n" + "\n".join(wrong)
	Sfx.play("block", null, -8.0)
	_write_summary()


func _done() -> void:
	if is_instance_valid(_shop):
		_shop.queue_free()
	sheet.name = sheet.name.strip_edges()
	created.emit(sheet)


# --- Buying gear ---

## The shop: Simple pieces from the class's own catalogues, cheapest first, from the 100 gp.
func open_shop(note := "") -> void:
	var at := 0
	if is_instance_valid(_shop):
		at = maxi(_shop.focused(), 0)
		_shop.queue_free()
	var stock: Dictionary = sheet.calling().get("simple_gear", {})
	var names: Array = stock.keys()
	names.sort_custom(func(a: String, b: String) -> bool: return sheet.price(a) < sheet.price(b) or sheet.price(a) == sheet.price(b) and a < b)
	var lines: Array[String] = ["100 gp on Simple gear from the %s's catalogues. What's left is your coin: %d gp now." % [sheet.job, sheet.wealth()]]
	lines.append("Bought: %s." % (", ".join(sheet.bought) if not sheet.bought.is_empty() else "nothing yet"))
	if note:
		lines.append(note)
	var entries: Array = []
	for item: String in names:
		if sheet.price(item) <= sheet.wealth():
			entries.append(["Buy %s (%d gp)%s" % [item, sheet.price(item), _gear_note(stock[item])], _buy.bind(item)])
	for k in sheet.bought.size():
		entries.append(["Put back %s (%d gp back)" % [sheet.bought[k], sheet.price(sheet.bought[k])], _put_back.bind(k)])
	entries.append(["Done: start with %d gp" % sheet.wealth(), _done])
	_shop = MenuScreen.create("Buy your gear", lines, entries, _close_shop)
	_shop.focus = mini(at, entries.size() - 1)
	add_child(_shop)


func _gear_note(e: Dictionary) -> String:
	if e.has("damage"):
		return ": %s" % e.damage
	return ""


func _buy(item: String) -> void:
	sheet.bought.append(item)
	Sfx.play("coin")
	open_shop.call_deferred("Bought %s." % item)


func _put_back(k: int) -> void:
	var item := sheet.bought[k]
	sheet.bought.remove_at(k)
	open_shop.call_deferred("Put back %s." % item)


## Back to the sheet, with what's bought so far kept.
func _close_shop() -> void:
	if is_instance_valid(_shop):
		_shop.queue_free()
	_shop = null
	_refresh()
	_link_focus()
	_name.grab_focus()


# --- Showing ---

func _refresh() -> void:
	var wanted: Array = sheet.skill_slots().map(func(s: Dictionary) -> String: return "Skill (%s)" % s.from)
	if Spells.casts_spells(sheet.job):
		wanted.append(_calling_label())
		if sheet.job == "Wizard":
			wanted.append("Colour")
		wanted.append_array(_spell_labels())
	if sheet.job == "Fighter":
		wanted.append("Calling")
		for i in sheet.feats.size():
			wanted.append("Feat %d" % (i + 1))
	if sheet.job == "Rogue":
		sheet.tidy_rogue()  # a skill changed: specialties come from what's trained
		for i in sheet.specialties.size():
			wanted.append("Specialty %d" % (i + 1))
	var shown: Array = _skills.get_children().map(func(r: OptionRow) -> String: return r.label)
	if wanted != shown:
		_build_skills()
		_link_focus()
	for row in _rows:
		row.refresh()
	_write_summary()


func _write_summary() -> void:
	var gold := "[color=#d8b65a]%s[/color] %s"
	var title := sheet.name.replace("[", "[lb]") if not sheet.name.is_empty() else "Nameless"
	var lines: Array[String] = [
		"[font_size=30]%s[/font_size]" % title,
		"%s %s. Origin: %s" % [sheet.heritage, sheet.job, sheet.origin],
		"",
		gold % ["HP", sheet.max_hp()] + "    " + gold % ["Armor", "%d%%" % roundi(HeroKits.fighter_data(sheet).armor * 100.0)],
		gold % ["Phase", sheet.phase()] + "    " + gold % ["Perception", sheet.score("PER")] + "    " + gold % ["Slots", sheet.inventory_slots()],
	]
	var mana := sheet.mana_pool()
	if not mana.is_empty():
		var line := gold % ["Mana", "%dd%d" % [mana[0], mana[1]]]
		if sheet.casts():
			line += "    " + gold % ["Spell DC", sheet.spell_dc()]
		lines.append(line)
	lines.append(gold % ["Wealth", "%d gp, and Low %s" % [sheet.wealth(), sheet.past().treasure]])
	lines.append(gold % ["Trained", ", ".join(sheet.skills())])
	lines.append(gold % ["Carries", ", ".join(sheet.gear()) if not sheet.gear().is_empty() else "nothing yet: shop when you finish"])
	if not _about.is_empty():
		lines.append("")
		lines.append(_about)
	_summary.text = "\n".join(lines)


func _about_heritage() -> String:
	return _entries("%s (%s)" % [sheet.heritage, sheet.people().lineage], sheet.people().traits)


func _about_origin() -> String:
	return _entries(sheet.origin, [sheet.past().feature])


func _about_class() -> String:
	return "[color=#d8b65a]%s[/color]\n%s\n\n%s" % [sheet.job, sheet.calling().pitch, _entries("At level 1", HeroKits.FEATURE_TEXT[sheet.job])]


func _about_faction() -> String:
	for f: Dictionary in Rulebook.factions():
		if f.faction == sheet.faction:
			return "[color=#d8b65a]%s[/color] (%s)\nPays double for %s, half for %s. Won't touch %s." % [f.faction, f.colour, f.favours, f.reduced, f.rejects]
	return ""


func _entries(title: String, entries: Array) -> String:
	var out := "[color=#d8b65a]%s[/color]" % title
	for entry: Array in entries:
		out += "\n[color=#9ec3dd]%s.[/color] %s" % [entry[0], entry[1]]
	return out
