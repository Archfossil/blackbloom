class_name CreatorScreen
extends MenuScreen
## Character creation, a page at a time: People, Origin, Class, Attributes, Skills, Calling, Beliefs and
## Name. Each page is a list of choices on the left. A choice opens like a dropdown, and whatever is
## highlighted is explained in the middle before you take it. The finished sheet stays on the right, live.
## LB / RB (Q / E, or Tab) turn the page; left and right on a closed choice step through it.

signal created(sheet: CharacterSheet)

const TABS: Array[String] = ["People", "Origin", "Class", "Attributes", "Skills", "Calling", "Beliefs", "Name"]
const TOP := 175.0
const PAGE_WIDTH := 500.0
const GOLD := "#d8b65a"
const BLUE := "#9ec3dd"

## What each attribute does, in the game and on the sheet.
const ATTRIBUTE_TEXT := {
	"STR": "Strength. How much your pack holds (one slot a point), and how quickly you wrestle out of a grab.",
	"DEX": "Dexterity. Your Phase, how fast you move, and your Defense in light armour (some of it in medium).",
	"CON": "Constitution. Health at every level, your stamina, and your Defense in heavy armour (some of it in medium).",
	"INT": "Intelligence. Learning and know-how: crafting, the wild, medicine, beasts.",
	"PER": "Perception. How far off you notice traps and things lying in wait.",
	"CHA": "Charisma. Talking, haggling and carousing, how many followers you can lead, and how far your name carries (Limelight).",
	"ATT": "Attunement. The divine: a Paladin's and a Cleric's powers and spells grow with it.",
	"ESS": "Essence. The size of your mana dice, for anyone who casts.",
	"WIS": "Wisdom. Old lore and the arcane: a Ranger's and a Wizard's spellcasting.",
}
## Where the game rolls a skill so far. Anything else is a d20, your modifier die and your proficiency die.
const SKILL_TEXT := {
	"CHA (Oration)": "Haggling with the steward and the stalls, asking around in the tavern, trading ventures.",
	"CHA (Performance)": "A night's carousing in a Term.",
	"CHA (Poise)": "Keeping your head in town talk.",
	"INT (Survival)": "Foraging and scouting at camp, finding the trail when lost or in the Wolfswood, surveying for a contract, and treats for beasts.",
	"INT (Crafting)": "Mending the wagon and the rutted road, making gear in a Term of Crafting, and enchanting by hand.",
	"INT (Knowledge)": "Reading a waystone, and old things on the road.",
	"INT (Animal Handling)": "Soothing a beast pack with a treat, and beasts met on the road.",
	"INT (Medicine)": "Tending wounds.",
	"INT (Alchemy)": "Brewing potions at a camp's fire, and in a Term of Alchemy at the stills or the Estate's Lab.",
	"PER (Awareness)": "Spotting what's coming: ambushes, webbed hollows, hidden doors and things by the road.",
	"PER (Harvesting)": "Taking materials from a beast's body once the fight is over.",
	"PER (Insight)": "Reading people, when you serve or skulk in a Term.",
	"PER (Investigation)": "Searching things out: hidden doors, and what lies by the road.",
	"DEX (Stealth)": "Going unseen: lifting things in town, slipping past on the road, skulking in a Term.",
	"DEX (Sleight of Hand)": "Loading the dice in the back room.",
	"DEX (Agility)": "Quick feet and balance.",
	"STR (Athletics)": "Heaving a deadfall off the road, working an ore vein, and digging out trapped miners.",
	"CON (Endurance)": "Trained, it adds 2 health and a d6 Hit Die. It also fights off sickness.",
	"CON (Concentration)": "Trained, a heavy blow doesn't break your spell.",
	"ATT (Divinity)": "Praying at a crossroads shrine, and some Rituals.",
	"ATT (Occultism)": "Some Rituals.",
	"WIS (Arcana)": "The workings of spells, and some Rituals.",
	"WIS (Ancient Customs)": "Some Rituals.",
	"WIS (Lore)": "Enchanting a focus by hand.",
}
const COLOUR_TEXT := "Your Alignment: two of the ten colours, the one you value most and the one you pursue it with. They must differ."

var sheet := CharacterSheet.new()
var tab := 0

var _rng := RandomNumberGenerator.new()
var _tabs := HBoxContainer.new()
var _list := VBoxContainer.new()
var _list_scroll := ScrollContainer.new()
var _info := RichTextLabel.new()
var _summary := RichTextLabel.new()
var _name := LineEdit.new()
var _about := ""                     ## what the highlighted choice means
var _open := ""                      ## the choice opened like a dropdown, by title
var _shop: MenuScreen                ## buying gear, over the sheet, once it's otherwise done
var _rows: Array[OptionRow] = []
var _built_for := ""                 ## what the page was built from: rebuilt when it changes


## A button whose value steps left and right; accept opens it, or does what `pressed` does.
class OptionRow extends Button:
	signal stepped(by: int)
	var label := ""
	var read := Callable()        ## () -> String, the value to show

	func refresh() -> void:
		text = "%s    <  %s  >" % [label, read.call()]

	func _gui_input(event: InputEvent) -> void:
		for action: Array in [["ui_left", -1], ["ui_right", 1]]:
			if event.is_action_pressed(action[0], true):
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
	_tabs.add_theme_constant_override("separation", 6)
	add_child(_tabs)
	for i in TABS.size():
		var b := Button.new()
		b.text = TABS[i]
		b.focus_mode = Control.FOCUS_NONE
		Ui.style_button(b, 19)
		b.pressed.connect(show_tab.bind(i))
		_tabs.add_child(b)
	_list.add_theme_constant_override("separation", 4)
	_list_scroll.follow_focus = true
	_list_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_list_scroll)
	_list_scroll.add_child(_list)
	for label: RichTextLabel in [_info, _summary]:
		label.bbcode_enabled = true
		label.focus_mode = Control.FOCUS_NONE
		label.scroll_active = true
		label.add_theme_font_override("normal_font", Ui.font())
		label.add_theme_font_size_override("normal_font_size", 19)
		label.add_theme_color_override("default_color", Ui.BONE)
		add_child(label)
	_name.placeholder_text = "Name"
	_name.text = sheet.name  # an heir comes named
	_name.max_length = 24
	_name.custom_minimum_size = Vector2(PAGE_WIDTH, 46)
	_name.add_theme_font_override("font", Ui.font())
	_name.add_theme_font_size_override("font_size", 22)
	_name.text_changed.connect(func(text: String) -> void:
		sheet.name = text
		_write_summary())
	_name.focus_entered.connect(func() -> void: _tell(_ABOUT_NAME))
	show_tab(0)


func _process(_delta: float) -> void:
	if is_instance_valid(_shop):
		return  # the shop has the controls
	_tabs.position = Vector2(60, 108)
	_list_scroll.position = Vector2(60, TOP)
	_list_scroll.size = Vector2(PAGE_WIDTH + 20, size.y - TOP - 60)
	_list.custom_minimum_size.x = PAGE_WIDTH
	var middle := 60 + PAGE_WIDTH + 50
	var right := maxf(size.x * 0.66, middle + 420)
	_info.position = Vector2(middle, TOP)
	_info.size = Vector2(right - middle - 30, size.y - TOP - 60)
	_summary.position = Vector2(right, TOP)
	_summary.size = Vector2(size.x - right - 40, size.y - TOP - 60)
	for i in _tabs.get_child_count():
		var b := _tabs.get_child(i) as Button
		b.add_theme_color_override("font_color", Color(GOLD) if i == tab else Color(Ui.BONE, 0.7))
	queue_redraw()
	_check_back()


func _input(event: InputEvent) -> void:
	if is_instance_valid(_shop) or not is_visible_in_tree() or _name.has_focus() and event is InputEventKey:
		return
	var by := 0
	if event is InputEventJoypadButton and event.pressed:
		by = {JOY_BUTTON_LEFT_SHOULDER: -1, JOY_BUTTON_RIGHT_SHOULDER: 1}.get(event.button_index, 0)
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_TAB:
			by = -1 if event.shift_pressed else 1
		else:
			by = {KEY_Q: -1, KEY_E: 1}.get(event.keycode, 0)
	if by != 0:
		show_tab(wrapi(tab + by, 0, TABS.size()))
		Sfx.play("tick")
		get_viewport().set_input_as_handled()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.035, 0.03, 0.045))
	Ui.text(self, Vector2(60, 76), heading, 50, Ui.BONE)
	var pad := Controls.using_pad
	Ui.text(self, Vector2(60 + Ui.width(heading, 50) + 30, 76), "[%s] [%s] turn the page    Up and down to choose, [%s] to open    [%s] Back" % [
		"LB" if pad else "Q", "RB" if pad else "E", "A" if pad else "Enter", "B" if pad else "Esc"], 18, Color(Ui.BONE, 0.6))
	var left := sheet.points_left()
	if TABS[tab] == "Attributes":
		Ui.text(self, Vector2(60, TOP - 12), "%d Build Point%s left" % [left, "" if left == 1 else "s"], 20, Color(GOLD) if left else Color("9fc08a"))
	Ui.text(self, Vector2(_info.position.x, TOP - 12), _page_title(), 20, Color(GOLD))
	Ui.text(self, Vector2(_summary.position.x, TOP - 12), "Your character", 20, Color(GOLD))


func _page_title() -> String:
	return {"People": "Who your people are", "Origin": "What you did before", "Class": "What you fight as",
		"Attributes": "What you're made of", "Skills": "What you've learned", "Calling": "What your class makes of you",
		"Beliefs": "What you hold to", "Name": "Who you are"}[TABS[tab]]


# --- The pages ---

## Turn to a page, and build its list.
func show_tab(i: int) -> void:
	tab = clampi(i, 0, TABS.size() - 1)
	_open = ""
	_build()
	_focus_first()


## Every choice the sheet asks for on a page: {title, options, get, set, about, name}.
## name: (value) -> String for the button, if not the value itself.
func choices_on(page: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	match page:
		"People":
			out.append({"title": "Lineage", "options": _lineages(), "get": func() -> String: return String(sheet.people().lineage),
				"set": func(v: String) -> void: _set_heritage(_kin(v)[0]), "about": _about_lineage})
			out.append({"title": "Heritage", "options": _kin(String(sheet.people().lineage)), "get": func() -> String: return sheet.heritage,
				"set": _set_heritage, "about": _about_heritage_of})
			out.append_array(_heritage_choices())
		"Origin":
			out.append({"title": "Origin", "options": Rulebook.origins().keys(), "get": func() -> String: return sheet.origin,
				"set": func(v: String) -> void: _put("origin", v), "about": _about_origin_of})
		"Class":
			out.append({"title": "Class", "options": HeroKits.KITS.keys(), "get": func() -> String: return sheet.job,
				"set": func(v: String) -> void: _put("job", v), "about": _about_class_of})
			out.append({"title": "Gear", "options": ["The class kit", "Buy your own"], "get": func() -> String: return "Buy your own" if sheet.shopped else "The class kit",
				"set": func(v: String) -> void: sheet.shopped = v == "Buy your own", "about": func(_v: String) -> String: return _ABOUT_GEAR})
		"Skills":
			var slots := sheet.skill_slots()
			for k in slots.size():
				out.append({"title": "Skill from %s" % slots[k].from, "options": sheet.options_for(k), "get": func() -> String: return sheet.picks[k],
					"set": func(v: String) -> void: sheet.picks[k] = v, "about": _about_skill})
			if sheet.job == "Rogue":
				sheet.tidy_rogue()
				for k in sheet.specialties.size():
					out.append({"title": "Specialty %d" % (k + 1), "get": func() -> String: return sheet.specialties[k] if k < sheet.specialties.size() else "",
						"options": sheet.skills().filter(func(s: String) -> bool: return s == sheet.specialties[k] or not s in sheet.specialties),
						"set": func(v: String) -> void: sheet.specialties[k] = v, "about": func(v: String) -> String: return _ABOUT_SPECIALIST + "\n\n" + _about_skill(v)})
		"Calling":
			out.append_array(_calling_choices())
		"Beliefs":
			out.append({"title": "Homeland speaks", "options": Rulebook.languages(), "get": func() -> String: return sheet.language,
				"set": func(v: String) -> void: _put("language", v), "about": _about_language})
			out.append({"title": "Values most", "options": Rulebook.colours(), "get": func() -> String: return sheet.primary,
				"set": func(v: String) -> void: _put("primary", v), "about": _about_colour})
			out.append({"title": "Pursues it with", "options": Rulebook.colours(), "get": func() -> String: return sheet.secondary,
				"set": func(v: String) -> void: _put("secondary", v), "about": _about_colour})
			out.append({"title": "Has worked for", "options": Rulebook.faction_names(), "get": func() -> String: return sheet.faction,
				"set": func(v: String) -> void: _put("faction", v), "about": _about_faction_of})
	return out


## The choices inside heritage traits: a mutation, a form, a breath, an Ambitious Talent.
func _heritage_choices() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not sheet.heritage in Heritage.RECESSIVE:
		var others: Array = ["None"]
		others.append_array(_lineages().filter(func(l: String) -> bool: return l != String(sheet.people().lineage)))
		out.append({"title": "Hybrid", "options": others, "get": func() -> String: return sheet.hybrid if not sheet.hybrid.is_empty() else "None",
			"set": func(v: String) -> void:
				sheet.hybrid = "" if v == "None" else v
				sheet.tidy(),
			"name": func(v: String) -> String: return "No, one people" if v == "None" else "%s parent" % v,
			"about": _about_hybrid})
	var traits := sheet.traits()
	if "Beneficial Mutation" in traits:
		out.append({"title": "Mutation", "options": Heritage.MUTATIONS.keys(), "get": func() -> String: return sheet.mutation,
			"set": func(v: String) -> void: sheet.mutation = v, "name": func(v: String) -> String: return String(Heritage.MUTATIONS[v].name),
			"about": func(v: String) -> String: return "[color=%s]%s[/color]\n%s\n\n%s" % [GOLD, Heritage.MUTATIONS[v].name, Heritage.MUTATIONS[v].text, _ABOUT_MUTATION]})
	if "Natural Adaptation" in traits:
		out.append({"title": "Form", "options": Heritage.FORMS.keys(), "get": func() -> String: return sheet.forms[0] if not sheet.forms.is_empty() else "",
			"set": func(v: String) -> void: sheet.forms.assign([v]), "name": func(v: String) -> String: return String(Heritage.FORMS[v].name),
			"about": func(v: String) -> String: return "[color=%s]%s[/color]\n%s\n\n%s" % [GOLD, Heritage.FORMS[v].name, Heritage.FORMS[v].text, _ABOUT_FORM]})
	if "Draconic Line" in traits:
		out.append({"title": "Breath", "options": Heritage.BREATHS, "get": func() -> String: return sheet.breath,
			"set": func(v: String) -> void: sheet.breath = v,
			"about": func(v: String) -> String: return "[color=%s]%s breath[/color]\nDraconic Breath deals %s damage, and you resist it." % [GOLD, v, v]})
	if "Many Masks" in traits:
		out.append({"title": "Mask", "options": Heritage.MASKS.keys(), "get": func() -> String: return sheet.mask,
			"set": func(v: String) -> void: sheet.mask = v, "name": func(v: String) -> String: return String(Heritage.MASKS[v][0]),
			"about": func(v: String) -> String: return "[color=%s]%s[/color]\nWhile you wear it you're Trained in %s, or Adept if you already are. You can change masks at each camp." % [GOLD, Heritage.MASKS[v][0], Heritage.MASKS[v][1]]})
	if "Lingering Essence" in traits:
		out.append({"title": "Essence", "options": Heritage.ESSENCES.keys(), "get": func() -> String: return sheet.essence,
			"set": func(v: String) -> void: sheet.essence = v, "name": func(v: String) -> String: return String(Heritage.ESSENCES[v][0]),
			"about": func(v: String) -> String: return "[color=%s]%s[/color]\n%s\n\nIt changes your Mirage. You can choose another at each camp." % [GOLD, Heritage.ESSENCES[v][0], Heritage.ESSENCES[v][1]]})
	if "Ambitious" in traits:
		out.append({"title": "Ambitious Talent", "options": sheet.ambition_options(), "get": func() -> String: return sheet.ambition,
			"set": func(v: String) -> void: sheet.take_ambition(v), "name": Talents.label,
			"about": func(v: String) -> String: return "[color=%s]%s[/color]\n%s\n\n%s" % [GOLD, Talents.label(v), Talents.DATA[Talents.id_of(v)].get("text", ""), _ABOUT_AMBITION]})
	return out


## A Fighter's Calling and Feats, a caster's Oath, Domain or subclass and spells, a Wizard's colour.
func _calling_choices() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if sheet.job == "Fighter" or Spells.casts_spells(sheet.job):
		var callings: Array = (Feats.CALLINGS if sheet.job == "Fighter" else Spells.CALLINGS[sheet.job]).keys()
		out.append({"title": _calling_label(), "options": callings, "get": func() -> String: return sheet.calling_choice,
			"set": func(v: String) -> void:
				sheet.calling_choice = v
				sheet.tidy_feats(), "about": _about_calling_of,
			"name": func(v: String) -> String: return Oaths.title(v) if sheet.job == "Paladin" else v})
	if sheet.job == "Wizard":
		out.append({"title": "Colour", "options": Spells.WIZARD_COLOURS, "get": func() -> String: return sheet.colour,
			"set": func(v: String) -> void:
				sheet.colour = v
				sheet.tidy_spells(), "about": func(_v: String) -> String: return _ABOUT_COLOUR})
	for cantrips: bool in [true, false]:
		var chosen := sheet.chosen_spells(cantrips)
		for k in chosen.size():
			out.append({"title": "%s %d" % ["Cantrip" if cantrips else "Spell", k + 1],
				"get": func() -> String:
					var now := sheet.chosen_spells(cantrips)
					return now[k] if k < now.size() else "",
				"options": Spells.open_to(sheet.job, sheet.calling_choice, sheet.level, cantrips, sheet.spell_colours()).filter(func(id: String) -> bool:
					return id == chosen[k] or not id in sheet.spells),
				"set": func(v: String) -> void:
					var now := sheet.chosen_spells(cantrips)
					sheet.spells[sheet.spells.find(now[k])] = v,
				"about": _about_spell, "name": Spells.spell_name})
	for k in sheet.rituals.size():
		out.append({"title": "Ritual %d" % (k + 1), "get": func() -> String: return sheet.rituals[k] if k < sheet.rituals.size() else "",
			"options": Rituals.choosable(sheet.job, sheet.level).filter(func(id: String) -> bool: return id == sheet.rituals[k] or not id in sheet.rituals),
			"set": func(v: String) -> void: sheet.rituals[k] = v, "about": _about_ritual, "name": Rituals.ritual_name})
	if sheet.job == "Fighter":
		for k in sheet.feats.size():
			out.append({"title": "Feat %d" % (k + 1), "get": func() -> String: return sheet.feats[k],
				"options": Feats.open_at(sheet.level).filter(func(id: String) -> bool: return id == sheet.feats[k] or not id in sheet.feats),
				"set": func(v: String) -> void: sheet.feats[k] = v, "about": _about_feat, "name": Feats.feat_name})
	return out


## The choice titles on every page, in order: what the sheet asks for now.
func titles() -> Array[String]:
	var out: Array[String] = []
	for page in TABS:
		for c in choices_on(page):
			out.append(String(c.title))
	return out


## A choice by title, from any page. {} if the sheet doesn't ask it.
func choice(title: String) -> Dictionary:
	for page in TABS:
		for c in choices_on(page):
			if c.title == title:
				return c
	return {}


## Take an option, as pressing it would.
func pick(title: String, value: String) -> void:
	var c := choice(title)
	if c.is_empty() or not value in c.options:
		return
	c.set.call(value)
	sheet.tidy()
	_about = c.about.call(value)
	_refresh()


func _build() -> void:
	for child in _list.get_children():
		_list.remove_child(child)
		if child != _name:
			child.queue_free()
	_rows.clear()
	var page := TABS[tab]
	_built_for = _shape()
	if page == "Attributes":
		_build_attributes()
	elif page == "Name":
		_list.add_child(_name)
		_name.text = sheet.name
	else:
		var choices := choices_on(page)
		if choices.is_empty():
			_list.add_child(_note("A %s has nothing more to choose at level 1." % sheet.job))
		for c in choices:
			_add_choice(c, choices.size() == 1)
	_add_actions()
	_link_focus()
	_write_summary()


## A choice's row, and its options under it when it's open (always, when it's the page's only choice).
func _add_choice(c: Dictionary, always_open: bool) -> void:
	var named: Callable = c.get("name", func(v: String) -> String: return v)
	var row := _row(String(c.title), func() -> String: return named.call(c.get.call()))
	var opened: bool = always_open or _open == c.title
	row.stepped.connect(func(by: int) -> void:
		var options: Array = c.options
		if options.is_empty():
			return
		var next: String = options[wrapi(options.find(c.get.call()) + by, 0, options.size())]
		_take(c, next, false))
	row.pressed.connect(func() -> void:
		if always_open:
			return
		_open = "" if _open == c.title else String(c.title)
		_build()
		_focus_title(String(c.title)))
	row.focus_entered.connect(func() -> void: _tell(c.about.call(c.get.call())))
	_list.add_child(row)
	row.refresh()
	if not opened:
		return
	for option: String in c.options:
		var b := Button.new()
		var mine: bool = option == c.get.call()
		b.text = "      %s  %s" % ["●" if mine else "○", named.call(option)]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(PAGE_WIDTH, 38)
		Ui.style_button(b, 19)
		if mine:
			b.add_theme_color_override("font_color", Color(GOLD))
		b.set_meta("option", option)
		b.set_meta("title", c.title)
		b.focus_entered.connect(func() -> void: _tell(c.about.call(option)))
		b.pressed.connect(func() -> void: _take(c, option, not always_open))
		_list.add_child(b)


## An option taken: the sheet follows, and an open dropdown shuts on its row.
func _take(c: Dictionary, option: String, shut: bool) -> void:
	c.set.call(option)
	sheet.tidy()
	_about = c.about.call(option)
	Sfx.play("tick")
	var title := String(c.title)
	var at := _focused_option()
	if shut:
		_open = ""
	_built_for = ""  # the marks move
	_refresh()
	if shut:
		_focus_title(title)
	elif not at.is_empty():
		_focus_option(title, at)


func _build_attributes() -> void:
	for attribute in Rulebook.ATTRIBUTES:
		var row := _row(attribute, func() -> String:
			var base := int(sheet.people().array[attribute])
			return "%d   %s%s" % [sheet.score(attribute), Rulebook.mod_text(sheet.score(attribute)),
				"   (+%d)" % (sheet.score(attribute) - base) if sheet.score(attribute) > base else ""])
		row.stepped.connect(func(by: int) -> void:
			Sfx.play("tick" if sheet.spend(attribute, by) else "block", null, -12.0)
			_refresh())
		row.pressed.connect(func() -> void:
			Sfx.play("tick" if sheet.spend(attribute, 1) else "block", null, -12.0)
			_refresh())
		row.focus_entered.connect(func() -> void: _tell(_about_attribute(attribute)))
		_list.add_child(row)
		row.refresh()


## Under every page: the next page, a random character, and the way in.
func _add_actions() -> void:
	_list.add_child(_note(""))
	var entries: Array = []
	if tab < TABS.size() - 1:
		entries.append(["Next: %s  >" % TABS[tab + 1], func() -> void: show_tab(tab + 1)])
	entries.append(["Random character", randomise])
	entries.append(["Enter the Bloom", finish])
	for entry: Array in entries:
		var b := Ui.menu_button(entry[0], entry[1])
		b.custom_minimum_size = Vector2(PAGE_WIDTH, 46)
		b.focus_entered.connect(func() -> void: _tell(_ABOUT_DONE if entry[0] == "Enter the Bloom" else _about))
		_list.add_child(b)


func _note(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(PAGE_WIDTH, 10)
	l.add_theme_font_override("font", Ui.font())
	l.add_theme_font_size_override("font_size", 18)
	l.add_theme_color_override("font_color", Color(Ui.BONE, 0.7))
	return l


func _row(label: String, read: Callable) -> OptionRow:
	var row := OptionRow.new()
	Ui.style_button(row, 20)
	row.alignment = HORIZONTAL_ALIGNMENT_LEFT
	row.custom_minimum_size = Vector2(PAGE_WIDTH, 44)
	row.label = label
	row.read = read
	_rows.append(row)
	return row


## What up and down run through, in order.
func _chain() -> Array[Control]:
	var chain: Array[Control] = []
	for child in _list.get_children():
		if child is Control and not child is Label and (child as Control).focus_mode != Control.FOCUS_NONE:
			chain.append(child)
	return chain


## Up and down run through the list and wrap; left and right stay put (they step a choice).
func _link_focus() -> void:
	var chain := _chain()
	for i in chain.size():
		chain[i].focus_neighbor_top = chain[i - 1].get_path()
		chain[i].focus_neighbor_bottom = chain[(i + 1) % chain.size()].get_path()
		chain[i].focus_neighbor_left = chain[i].get_path()
		chain[i].focus_neighbor_right = chain[i].get_path()


func _focus_first() -> void:
	var chain := _chain()
	if not chain.is_empty() and is_inside_tree():
		chain[0].grab_focus()


func _focus_title(title: String) -> void:
	for row in _rows:
		if row.label == title and row.is_inside_tree():
			row.grab_focus()
			return


func _focus_option(title: String, option: String) -> void:
	for child in _list.get_children():
		if child.get_meta("title", "") == title and child.get_meta("option", "") == option:
			(child as Control).grab_focus()
			return
	_focus_title(title)


func _focused_option() -> String:
	var owner := get_viewport().gui_get_focus_owner() if is_inside_tree() else null
	return String(owner.get_meta("option", "")) if owner else ""


## The things that change a page's rows: rebuilt when one of them does.
func _shape() -> String:
	return "%d|%s|%s|%s|%s|%s" % [tab, _open, sheet.job, sheet.heritage, sheet.origin, ",".join(titles())]


# --- Setting things ---

func _put(property: String, value: String) -> void:
	sheet.set(property, value)
	sheet.tidy()


func _set_heritage(heritage: String) -> void:
	sheet.heritage = heritage
	sheet.settle_language()
	sheet.tidy()


func _lineages() -> Array:
	var out: Array = []
	for heritage: String in Rulebook.heritages():
		if not Rulebook.heritages()[heritage].lineage in out:
			out.append(Rulebook.heritages()[heritage].lineage)
	out.sort()
	return out


func _kin(lineage: String) -> Array:
	return Rulebook.heritages().keys().filter(func(h: String) -> bool: return Rulebook.heritages()[h].lineage == lineage)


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
	_tell("[color=#e0913a]Not ready yet[/color]\n" + "\n".join(wrong))
	Sfx.play("block", null, -8.0)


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
			entries.append(["Buy %s (%d gp)" % [item, sheet.price(item)], _buy.bind(item), _gear_text(item, stock[item])])
	for k in sheet.bought.size():
		entries.append(["Put back %s (%d gp back)" % [sheet.bought[k], sheet.price(sheet.bought[k])], _put_back.bind(k)])
	entries.append(["Done: start with %d gp" % sheet.wealth(), _done])
	_shop = MenuScreen.create("Buy your gear", lines, entries, _close_shop)
	_shop.focus = mini(at, entries.size() - 1)
	add_child(_shop)


## What a piece is, for the shop's side panel.
func _gear_text(item: String, e: Dictionary) -> String:
	var out := "[color=%s]%s[/color]  (%d gp)" % [GOLD, item, sheet.price(item)]
	for key: String in ["damage", "defense", "qualities", "tier", "group", "text"]:
		if e.has(key) and str(e[key]) != "":
			out += "\n[color=%s]%s.[/color] %s" % [BLUE, key.capitalize(), e[key]]
	return out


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
	_focus_first()


# --- Showing ---

## The sheet changed: the page follows if its rows did, the values always.
func _refresh() -> void:
	if _shape() != _built_for:
		var title := ""
		var owner := get_viewport().gui_get_focus_owner() if is_inside_tree() else null
		if owner is OptionRow:
			title = (owner as OptionRow).label
		_build()
		if title:
			_focus_title(title)
	for row in _rows:
		if is_instance_valid(row):
			row.refresh()
	_write_summary()


func _tell(text: String) -> void:
	_about = text
	_info.text = text


func _write_summary() -> void:
	_info.text = _about
	var gold := "[color=" + GOLD + "]%s[/color] %s"
	var title := sheet.name.replace("[", "[lb]") if not sheet.name.is_empty() else "Nameless"
	var lines: Array[String] = [
		"[font_size=30]%s[/font_size]" % title,
		"%s %s%s. Origin: %s" % [sheet.heritage, sheet.job, " (%s)" % sheet.calling_choice if sheet.calling_choice else "", sheet.origin],
		"",
		gold % ["HP", sheet.max_hp()] + "    " + gold % ["Armor", "%d%%" % roundi(HeroKits.fighter_data(sheet).armor * 100.0)],
		gold % ["Phase", sheet.phase()] + "    " + gold % ["Perception", sheet.score("PER")] + "    " + gold % ["Slots", sheet.inventory_slots()],
		gold % ["Followers", sheet.follower_capacity()],
	]
	var mana := sheet.mana_pool()
	if not mana.is_empty():
		var line := gold % ["Mana", "%dd%d" % [mana[0], mana[1]]]
		if sheet.casts():
			line += "    " + gold % ["Spell DC", sheet.spell_dc()]
		lines.append(line)
	var scores: Array[String] = []
	for attribute in Rulebook.ATTRIBUTES:
		scores.append("%s %d" % [attribute, sheet.score(attribute)])
	lines.append(gold % ["Scores", "  ".join(scores)])
	lines.append(gold % ["Wealth", "%d gp, and Low %s" % [sheet.wealth(), sheet.past().treasure]])
	lines.append(gold % ["Trained", ", ".join(sheet.skills())])
	lines.append(gold % ["Speaks", sheet.language] + "    " + gold % ["Alignment", "%s and %s" % [sheet.primary, sheet.secondary]])
	lines.append(gold % ["Carries", ", ".join(sheet.gear()) if not sheet.gear().is_empty() else "nothing yet: shop when you finish"])
	var wrong := sheet.problems()
	lines.append("")
	if wrong.is_empty():
		lines.append("[color=#9fc08a]Ready. Enter the Bloom when you like.[/color]")
	else:
		lines.append("[color=#e0913a]Still to do[/color]")
		for w in wrong:
			lines.append("  " + w)
	_summary.text = "\n".join(lines)


# --- What things mean ---

const _ABOUT_COLOUR := "[color=#d8b65a]Colour[/color]\nEvery Wizard is Blue. Red is fire, thunder and force; Black is shadow, sleep and unmaking. Your spellbook holds the spells of both your colours."
const _ABOUT_GEAR := "[color=#d8b65a]Gear[/color]\nTake the class kit, or spend 100 gp on Simple gear from your own class's catalogues, after you finish. What you don't spend is your coin. Buy carefully: a Rogue without Thieves' Tools has none."
const _ABOUT_SPECIALIST := "[color=#d8b65a]Specialist[/color]\nA d4 more on checks with this skill, and Stealth or Sleight of Hand go further still. A third at level 5."
const _ABOUT_NAME := "[color=#d8b65a]Name[/color]\nWhat the party, the towns and the dead will call you. Up to 24 letters."
const _ABOUT_MUTATION := "Your first mutation is yours to choose. At each camp it changes: rolled after one you chose, chosen at the fire after one that was rolled."
const _ABOUT_FORM := "A Shifter lives in one form, and learns a second at level 5. Shift (a button) changes between them."
const _ABOUT_AMBITION := "Ambitious: a Talent now, of any whose prerequisites you meet. The Attribute Score Increase isn't offered: your Build Points do that here."
const _ABOUT_DONE := "[color=#d8b65a]Enter the Bloom[/color]\nSave this character and start a run, with three companions. Anything still to do is listed under your character."


func _calling_label() -> String:
	return {"Paladin": "Oath", "Cleric": "Domain", "Ranger": "Subclass", "Wizard": "Subclass"}.get(sheet.job, "Calling")


func _about_attribute(attribute: String) -> String:
	var base := int(sheet.people().array[attribute])
	var skills: Array = Rulebook.skills().filter(func(s: String) -> bool: return s.begins_with(attribute + " "))
	var out := "[color=%s]%s %d[/color]  (modifier die %s)\n%s" % [GOLD, attribute, sheet.score(attribute), Rulebook.mod_text(sheet.score(attribute)), ATTRIBUTE_TEXT[attribute]]
	out += "\n\nYour %s gives %d; each Build Point adds one, to %d at most. Left and right, or press to add." % [sheet.heritage, base, Rulebook.MAX_SCORE]
	out += "\nScores of 12 and up give a modifier die on checks; 9 and below take one away."
	var more := CharacterSheet.from_dict(sheet.to_dict())
	out += "\n\n[color=%s]Now:[/color] %s" % [BLUE, attribute_numbers(sheet, attribute)]
	if more.spend(attribute, 1):
		out += "\n[color=%s]One more point:[/color] %s" % [BLUE, attribute_numbers(more, attribute)]
	if Spells.casts_spells(sheet.job) and sheet.casting_attribute() == attribute:
		out += "\n\n[color=%s]Your class casts with %s.[/color]" % [BLUE, attribute]
	var kit: Dictionary = HeroKits.KITS.get(sheet.job, {})
	if String(kit.get("attack", "")) == attribute:
		out += "\n\n[color=%s]Your class attacks with %s.[/color]" % [BLUE, attribute]
	elif attribute in Array(kit.get("wants", [])):
		out += "\n\n[color=%s]Your class leans on %s.[/color]" % [BLUE, attribute]
	if not skills.is_empty():
		out += "\n\n[color=%s]Its skills:[/color] %s" % [BLUE, ", ".join(skills.map(func(s: String) -> String: return s.get_slice("(", 1).trim_suffix(")")))]
	return out


## What a score gives on this sheet, in the game's own numbers.
static func attribute_numbers(on: CharacterSheet, attribute: String) -> String:
	var parts: Array[String] = ["modifier %s" % Rulebook.mod_text(on.score(attribute))]
	match attribute:
		"STR":
			parts.append("pack room %d (%d wide)" % [on.inventory_slots(), Backpack.cols_for(on.score("STR"))])
		"DEX":
			parts.append("Phase %d" % on.phase())
			parts.append("armour %d%% in your kit (DEX counts in light and medium)" % roundi(HeroKits.fighter_data(on).armor * 100.0))
		"CON":
			parts.append("health %d" % on.max_hp())
		"CHA":
			parts.append("followers %d" % on.follower_capacity())
		"ESS":
			var pool := on.mana_pool()
			parts.append("mana %dd%d" % [pool[0], pool[1]] if pool.size() == 2 else "mana die d%d, if you cast" % maxi(on.value("ESS") * 2, 4))
	return ", ".join(parts)


func _about_skill(skill: String) -> String:
	var attribute := skill.get_slice(" ", 0)
	var out := "[color=%s]%s[/color]\nA d20, your %s modifier die (%s), and a d4 while Trained (bigger as you advance)." % [GOLD, skill, attribute, Rulebook.mod_text(sheet.score(attribute))]
	out += "\n\n" + String(SKILL_TEXT.get(skill, "The game doesn't roll it yet; it's on your sheet for the tabletop rules."))
	if skill in sheet.given_skills():
		out += "\n\nYour heritage, origin or class already gives it."
	return out


## A hybrid: the other parent's lineage gives the body and its lineage traits; the heritage gives
## the rest.
func _about_hybrid(lineage: String) -> String:
	var own := String(sheet.people().lineage)
	if lineage == "None":
		return "[color=%s]One people[/color]\nBoth parents were %s. You have the %s lineage's traits and body." % [GOLD, own, own]
	var shared := Heritage.lineage_traits(lineage)
	return "[color=%s]Half %s[/color]\nOne parent was %s. Your body takes after that side (%s), and you have the %s lineage's traits in place of the %s ones: %s. Your %s heritage still gives your attributes, Build Points and its own traits.\n\nRecessive heritages can't be hybrids: %s." % [
		GOLD, lineage, lineage, Heritage.usual_size(lineage).to_lower(), lineage, own,
		", ".join(shared) if not shared.is_empty() else "none", sheet.heritage, ", ".join(Heritage.RECESSIVE)]


func _about_lineage(lineage: String) -> String:
	var kin := _kin(lineage)
	var first: Dictionary = Rulebook.heritages()[kin[0]]
	return "[color=%s]%s[/color]\n%d heritage%s: %s.\n\nOpen Heritage below to see each one's traits. %s are %s, with a speed of %s." % [GOLD, lineage,
		kin.size(), "" if kin.size() == 1 else "s", ", ".join(kin), lineage, String(first.get("size", "Medium")).to_lower(), first.get("speed", 15)]


func _about_heritage_of(heritage: String) -> String:
	var h: Dictionary = Rulebook.heritages()[heritage]
	var array: Array[String] = []
	for attribute in Rulebook.ATTRIBUTES:
		array.append("%s %d" % [attribute, int(h.array[attribute])])
	var tagged: Array = []
	for t: Array in h.traits:
		tagged.append(["%s[/color] [color=#8d8a80](%s)[/color][color=%s]" % [t[0], Heritage.tag(String(t[0])), BLUE], t[1]])
	var out := _entries("%s (%s)" % [heritage, h.lineage], tagged)
	out += "\n\n[color=%s]Scores.[/color] %s, and %d Build Points." % [BLUE, "  ".join(array), int(h.get("bp", 0))]
	out += "\n[color=%s]Size and speed.[/color] %s, %s." % [BLUE, h.get("size", "Medium"), h.get("speed", 15)]
	if not Array(h.get("skills", [])).is_empty():
		out += "\n[color=%s]Trained in.[/color] %s." % [BLUE, ", ".join(h.skills)]
	out += "\n[color=%s]Speaks.[/color] %s." % [BLUE, h.get("language", "Tiriandi")]
	return out


func _about_origin_of(origin: String) -> String:
	var o: Dictionary = Rulebook.origins()[origin]
	return _entries(origin, [o.feature]) + "\n\n[color=%s]Trained in.[/color] %s.\n[color=%s]Treasure.[/color] You start with a Low %s." % [BLUE, ", ".join(o.skills), BLUE, o.treasure]


func _about_class_of(job: String) -> String:
	var c: Dictionary = Rulebook.classes()[job]
	var out := "[color=%s]%s[/color]  (%s)\n%s\n\n%s" % [GOLD, job, c.get("role", ""), c.get("pitch", ""), _entries("At level 1", HeroKits.FEATURE_TEXT[job])]
	out += "\n\n[color=%s]Hit Die.[/color] d%d.  [color=%s]Skills.[/color] %d from %s." % [BLUE, int(c.hit_die), BLUE, int(c.skill_count),
		", ".join(c.skills) if not Array(c.skills).is_empty() else "any"]
	return out


func _about_language(language: String) -> String:
	return "[color=%s]%s[/color]\nThe tongue of your homeland. Your heritage suggests %s. Madaic, the tongue of the dungeon's folk, you learn as you go." % [GOLD, language,
		Rulebook.heritages()[sheet.heritage].get("language", "Tiriandi")]


func _about_colour(colour: String) -> String:
	var hall: Array = Rulebook.factions().filter(func(f: Dictionary) -> bool: return f.colour == colour).map(func(f: Dictionary) -> String: return f.faction)
	return "[color=%s]%s[/color]\n%s\n\nFactions of this colour: %s." % [GOLD, colour, COLOUR_TEXT, ", ".join(hall)]


func _about_faction_of(faction: String) -> String:
	for f: Dictionary in Rulebook.factions():
		if f.faction == faction:
			return "[color=%s]%s[/color] (%s)\nPays double for %s, half for %s. Won't touch %s.\nYou start as its Associate (Standing 1): it offers you contracts, and its Faction Work can raise you further." % [GOLD, f.faction, f.colour, f.favours, f.reduced, f.rejects]
	return ""


func _about_ritual(id: String) -> String:
	var r: Dictionary = Rituals.DATA[id]
	return "[color=%s]%s[/color]  (ritual, level %d, %s)\n%s\n%d coin of components, %d minutes, at a camp's fire." % [GOLD, r.name, r.level, ", ".join(r.sources), r.text, r.coin, r.minutes]


func _about_spell(id: String) -> String:
	var spell: Dictionary = Spells.DIVINE[id]
	return "[color=%s]%s[/color]  (%s, %s)\n%s" % [GOLD, spell.name, "cantrip" if int(spell.level) == 0 else "level %d" % spell.level, spell.colour, spell.text]


## For the calling the sheet has now.
func _about_calling() -> String:
	return _about_calling_of(sheet.calling_choice)


func _about_calling_of(calling: String) -> String:
	if sheet.job == "Cleric":
		var domain: Dictionary = Spells.DOMAINS[calling]
		return "[color=%s]%s Domain[/color]  (%s)\n%s\nGives: %s.\nChosen for good. More Domains come later." % [GOLD, calling, domain.colour, domain.text,
			", ".join(Spells.granted("Cleric", calling, 5).map(Spells.spell_name))]
	if sheet.job == "Ranger":
		return "[color=%s]%s[/color]\n%s\nMore subclasses come later." % [GOLD, calling, Spells.HUNTS[calling].text]
	if sheet.job == "Wizard":
		return "[color=%s]%s[/color]\n%s\nMore subclasses come later." % [GOLD, calling, Spells.SCHOOLS[calling].text]
	if sheet.job == "Paladin":
		var oath: Dictionary = Spells.OATHS[calling]
		return "[color=%s]%s[/color]  (%s)\n%s\nChosen for good. More Oaths come later." % [GOLD, Oaths.title(calling), oath.colour, oath.text]
	return "[color=%s]%s[/color]\n%s" % [GOLD, calling, Feats.CALLINGS.get(calling, "")]


func _about_feat(id: String) -> String:
	var feat: Dictionary = Feats.FIGHTER[id]
	var kind: String = {"passive": "Passive: always on", "strike": "A strike, on X or Y", "ability": "On the ability bar"}[feat.kind]
	return "[color=%s]%s[/color]  (%s)\n%s" % [GOLD, feat.name, kind, feat.text]


func _entries(title: String, entries: Array) -> String:
	var out := "[color=%s]%s[/color]" % [GOLD, title]
	for entry: Array in entries:
		out += "\n[color=%s]%s.[/color] %s" % [BLUE, entry[0], entry[1]]
	return out
