class_name ItemCards
## What an item's card says when the cursor rests on it in the backpack: drawn by ItemCard.
## card() gives {grade: [word, colour], name, kind, stats: [[value, label]], badge: [word, colour] or [],
## text, tags: [words], uses: [lines]}. "proficiency" is the Backpack's (CharacterSheet.proficiency()),
## so the numbers and the warnings are this hero's. Given the hero too, a weapon's card has "blows":
## its damage each way, light and heavy, worked out with the same sums the swing itself uses.

const CHALK := Color("e8e2d6")
const FAINT := Color(0.91, 0.89, 0.84, 0.55)
const WARN := Color("e0603a")
const GOOD := Color("8fc07a")
## Treasure, materials: the five Qualities, dull to bright.
const QUALITY_COLOUR := {"Junk": Color("8a857c"), "Low": Color("b8b0a0"), "Good": Color("8fc07a"), "High": Color("7aa8e0"), "Amazing": Color("e0b850")}
## Enchantments by tier, and the rest.
const TIER_COLOUR := {1: Color("7ab8b0"), 2: Color("7aa0e0"), 3: Color("e0b050")}
const WORN_COLOUR := Color("b08ad8")
const MASTER_COLOUR := Color("d8c8a0")


static func card(item: Dictionary, proficiency := {}, hero: Fighter = null) -> Dictionary:
	var out := {"grade": ["", FAINT], "name": Items.name_of(item), "kind": "", "stats": [], "badge": [], "text": Items.describe(item),
		"tags": [], "uses": [], "blows": []}
	match item.kind:
		"gear":
			_gear(item, proficiency, out)
			if hero and Catalog.is_weapon(Catalog.entry(String(item.name))):
				out.blows = blows(item, hero)
		"treasure":
			out.grade = [String(item.quality).to_upper(), QUALITY_COLOUR.get(item.quality, FAINT)]
			out.kind = "Treasure · %s" % item.type
			out.stats.append([str(Treasure.base_price(item.quality)), "BASE PRICE"])
			var best := _best_offer(item)
			if not best.is_empty():
				out.stats.append([str(best[1]), "BEST HERE"])
				out.uses.append("Sells best to %s" % Factions.display_name(best[0]))
			out.stats.append([str(Treasure.QUALITIES.find(item.quality) + 1) + " of 5", "QUALITY"])
			out.text = "%s %s. Sold in town, at the Faction halls or the market." % [item.quality, String(item.type).to_lower()]
		"torch":
			out.grade = ["SUPPLIES", FAINT]
			out.kind = "Light · Torch"
			out.stats = [["10 min", "LASTS"], ["Bright", "LIGHT"]]
			out.text = "Ten minutes of bright light. It burns in the off hand."
			out.uses.append("Goes in the torch tubes")
		"oil":
			out.grade = ["SUPPLIES", FAINT]
			out.kind = "Light · Lantern oil"
			out.stats = [["30 min", "LASTS"]]
			out.text = "Half an hour of lantern light."
			out.uses.append("Goes in the lantern")
		"lantern":
			out.grade = ["SUPPLIES", FAINT]
			out.kind = "Light · Lantern"
			out.stats = [["Dim", "LIGHT"], ["Free", "HANDS"]]
			out.text = "A poor light that leaves your hands free. It burns the oil you put in it."
			out.uses.append("Hangs under the pack")
		"scroll":
			out.grade = ["SCROLL", TIER_COLOUR[1]]
			out.kind = "Ritual · Scroll"
			out.stats = [["Once", "USES"]]
			out.text = String(Rituals.DATA[item.ritual].text)
			out.tags.append("Magical")
			out.uses.append("Read at a camp's fire, by anyone. It crumbles after")
		"ritual_book":
			out.grade = ["RITUAL BOOK", TIER_COLOUR[2]]
			out.kind = "Ritual · Book"
			out.stats = [[str(Rituals.book_resale(item)), "SELLS FOR"]]
			out.text = String(Rituals.DATA[item.ritual].text)
			out.tags.append("Magical")
			out.uses.append("A Ritualist learns from it")
		"material":
			out.grade = [String(item.quality).to_upper(), QUALITY_COLOUR.get(item.quality, FAINT)]
			out.kind = "Affinity Material · %s" % item.affinity
			var a: Dictionary = Alchemy.AFFINITIES[item.affinity]
			out.stats.append([str(Treasure.base_price(item.quality)), "WORTH"])
			if item.quality != "Junk":
				out.stats.append(["+" + Alchemy.dice_text(item.quality), String(a.type).to_upper()])
				out.text = "As an oil on a blade: +%s %s, and it %s." % [Alchemy.dice_text(item.quality), a.type, a.does]
				out.uses.append("On the Main hand: oil the weapon (Alchemy)")
			else:
				out.text = "Too weak to oil a weapon, but an alchemist can still brew with it."
			out.uses.append("At the Waist: the Reagent for your next spell")
			out.tags.append(String(a.stuff).capitalize())
		"potion":
			var p: Dictionary = Alchemy.POTIONS[item.potion]
			out.grade = ["POTION", QUALITY_COLOUR.get(String(p.get("quality", "Low")), FAINT)]
			out.kind = "Alchemy · Potion"
			out.stats = [[str(Alchemy.doses_in(item)), "DOSES"], [str(int(p.get("level", 1))), "LEVEL"]]
			out.text = String(p.text)
			if Alchemy.spoiled(item):
				out.grade = ["SPOILED", WARN]
				out.stats = [[str(Alchemy.doses_in(item)), "DOSES"]]
				out.text = "Two draughts that wouldn't sit together. It does nothing now: tip it out, or into a cauldron."
			elif item.has("mix"):
				out.grade = ["MIXED BREW", QUALITY_COLOUR.get("Good", FAINT)]
				var parts: Array[String] = []
				for e: Array in Alchemy.effects(item):
					parts.append("%s at %s strength" % [Alchemy.short_name(String(e[0]), String(e[1])), "half" if is_equal_approx(float(e[2]), 0.5) else "a third"])
				out.text = "Each dose gives every draught in it: %s." % ", ".join(parts)
				out.uses.append("Drink it with the Drink button")
			elif p.has("enchant"):
				var worn := bool(p.get("worn", false))
				out.grade = ["TINCTURE" if worn else "BREWED OIL", QUALITY_COLOUR.get(String(p.get("quality", "Good")), FAINT)]
				out.kind = "Alchemy · %s" % ("Tincture" if worn else "Oil")
				var does := String(Enchants.data(String(p.enchant)).text)
				out.text = "%s: %s." % [String(p.text).trim_suffix("."), does.left(1).to_lower() + does.substr(1)]
				out.uses.append("On the Body: brush the armour worn (anyone)" if worn else "On the Main hand: oil the weapon (anyone)")
			elif p.get("coat", false):
				out.grade = ["BLADE POISON", QUALITY_COLOUR.get(String(p.get("quality", "Low")), FAINT)]
				out.uses.append("On the Main hand: coat the weapon (anyone)")
			elif Alchemy.elixir(item):
				out.grade = ["ELIXIR", QUALITY_COLOUR.get("Amazing", FAINT)]
				out.kind = "Alchemy · Elixir"
				out.uses.append("On the Head: drink it (the Drink button leaves Elixirs be)")
				out.uses.append("One Elixir works at a time: a new one ends the last")
			elif item.potion == "resistance":
				out.text = "Resist %s damage for ten minutes." % String(item.get("resists", "Heat"))
				out.uses.append("Drink it with the Drink button")
			else:
				out.uses.append("Drink it with the Drink button" + (", or pour it into a fallen friend" if p.has("heal") else ""))
			if not Alchemy.spoiled(item) and Alchemy.form(item) == "troche":
				out.grade = ["TROCHES", out.grade[1]]
				out.kind = "Alchemy · Troches"
				out.stats[0] = [str(Alchemy.doses_in(item)), "IN THE TIN"]
				out.text = "%s Each troche gives it at half strength, and takes a second." % String(p.text)
			elif not Alchemy.spoiled(item) and Alchemy.form(item) == "syringe":
				out.grade = ["SYRINGE", out.grade[1]]
				out.kind = "Alchemy · Syringe"
				out.stats[0] = [str(Alchemy.doses_in(item)), "SYRINGES"]
				out.text = "%s A dose each, taken in a moment: up to %d stack in a square." % [String(p.text), Alchemy.SYRINGE_STACK]
			if Alchemy.potent(item) and not Alchemy.spoiled(item):
				out.tags.append("Potent: half again as strong, or as long")
			if not Alchemy.spoiled(item) and Alchemy.drinkable(item) and not Alchemy.elixir(item):
				out.uses.append("Hold it over another vial to pour them together (Alchemy)" if Alchemy.form(item).is_empty() else
					"Hold it over more of the same to put them together")
				out.uses.append("On the Head: drink a dose of this one, out of a fight")
			out.uses.append("Pour it into the Alchemist's Lab's cauldron for %d base" % Alchemy.base_of(item))
			out.uses.append("No stall buys it")
		"kit":
			out.grade = ["TOOLS", FAINT]
			if item.name == Alchemy.HERB_TOOLS:
				out.kind = "Alchemy · Herbalist's Tools"
				out.text = "Trowel, shears and seed pouches: tend a bed of herbs at camp for a Batch, and hold the wagon's Herbalist post."
			else:
				out.kind = "Alchemy · Kit"
				out.text = "Alchemist's tools: brew potions at a road camp, and oil a weapon."
				out.tags.append("Trained in Alchemy")
		"batch":
			out.grade = ["CULTIVATED", QUALITY_COLOUR.get(Alchemy.BATCH_WORTH, FAINT)]
			out.kind = "Alchemy · Batch"
			out.text = "Herbs grown and dried with care. A potion's recipe takes it in place of any material up to Good, whatever its affinity."
			out.uses.append("Brewing, in place of a material (not oils or blade poison)")
			out.uses.append("No stall buys it")
		"salts":
			out.grade = ["BASE ENHANCER", QUALITY_COLOUR.get("Good", FAINT)]
			out.kind = "Alchemy · Salts"
			out.stats = [[str(int(item.get("base", 0))), "BASE"]]
			out.text = "Crystals some old alchemist left behind, sealed in wax. Poured into a cauldron, they make a strong base for troches, syringes, oils and Elixirs."
			out.uses.append("Pour them into the Alchemist's Lab's cauldron")
			out.uses.append("No stall buys them")
		"codex":
			out.grade = ["CODEX", Enchants.COLOR]
			out.kind = "Enchanting · Codex"
			var names: Array[String] = []
			for entry: String in item.get("known", []):
				names.append(Enchants.known_name(entry))
			out.stats = [[str(int(item.get("runes", 0))), "RUNES"], [str(names.size()), "KNOWN"]]
			out.text = ("Knows: %s." % ", ".join(names)) if not names.is_empty() else "Blank yet: lift an enchantment out of a piece into it, at an Enchanting Table or the Workshops' enchanter."
			out.uses.append("Enchanting by hand: lay what it knows for its runes (Simple %d, Advanced %d, Elite %d), no material" % [Enchants.RUNES[1], Enchants.RUNES[2], Enchants.RUNES[3]])
			out.uses.append("Put a Rune Scroll on it to read the scroll in")
		"rune_scroll":
			out.grade = ["RUNE SCROLL", Enchants.COLOR]
			out.kind = "Enchanting · Scroll"
			if item.has("teaches"):
				var e := Enchants.data(String(item.teaches))
				out.text = "Runes for one enchantment: %s. %s." % [e.name, e.text]
			else:
				out.stats = [[str(int(item.get("runes", 0))), "RUNES"]]
				out.text = "Runes worked into old vellum, waiting to be read into a Codex."
			out.uses.append("Put it on an Enchanter's Codex: it's read in, and crumbles")
			out.uses.append("No stall buys it")
	return out


static func _gear(item: Dictionary, proficiency: Dictionary, out: Dictionary) -> void:
	var name := String(item.name)
	var e := Catalog.entry(name)
	var info := Items.info(name)
	var enchant := Enchants.of(item)
	var material := Materials.material_of(item)
	# The grade line: worn magic, an enchantment's tier, Masterwork, or the catalogue's tier.
	if Enchants.is_worn_item(name):
		var w: Dictionary = Enchants.WORN[name]
		out.grade = ["WORN MAGIC · LEVEL %d" % int(w.level), WORN_COLOUR]
		out.kind = "Worn item · %s" % Items.SLOT_NAME.get(String(w.slot), String(w.slot).capitalize())
		out.stats.append([str(int(w.price)), "WORTH"])
		out.text = String(w.text) + "."
		out.tags.append("Magical")
	elif enchant:
		var tier := 0
		for id in Enchants.ids(item):
			tier = maxi(tier, int(Enchants.data(id).tier))
		out.grade = ["%s ENCHANTMENT" % ["", "SIMPLE", "ADVANCED", "ELITE"][tier], TIER_COLOUR[tier]]
		out.text = Enchants.text(item)
		out.tags.append("Magical")
	elif material:
		out.grade = ["MASTERWORK", MASTER_COLOUR]
		out.text = String(Materials.DATA[material].text)
	elif e.has("tier"):
		out.grade = [String(e.tier).to_upper(), FAINT]
	else:
		out.grade = ["GEAR", FAINT]
	if Enchants.affinity_made(item):
		out.tags.append("Affinity-made")
		if Enchants.room(item):
			out.uses.append("Room for %s enchantment" % ("an" if enchant.is_empty() else "a second"))
	# What it is, and its numbers.
	if Catalog.is_weapon(e):
		var ranged := Catalog.qualities(e).any(func(x: String) -> bool: return x.begins_with("Ranged"))
		out.kind = "Weapon · %s" % ("Ranged" if ranged else "Melee") + (" · %s" % e.group if e.get("group", "") else "")
		var shots := Thrown.shots(e)
		out.stats.append(["%d m" % roundi(float(shots.range)) if not shots.is_empty() else "Reach" if Catalog.has_quality(e, "Reach") else "Close", "RANGE"])
		out.stats.append([" or ".join(Weapons.profile_of(String(e.damage)).get("types", ["None"])), "DAMAGE TYPE"])
		if Catalog.bulky(e):
			out.tags.append("Two-handed")
	elif Catalog.is_shield(e):
		out.kind = "Shield · %s" % Catalog.shield_size(e)
		out.stats.append(["+%d" % int(e.shield), "DEFENSE"])
		out.stats.append([str(int(Catalog.SHIELD[Catalog.shield_size(e)].capacity)), "GUARD"])
	elif Catalog.is_armour(e):
		out.kind = "Armour · %s" % e.armour
		out.stats.append([str(int(e.ar)) + (" +1" if material else ""), "ARMOUR"])
		out.stats.append([String(e.armour), "WEIGHT"])
	elif Ammo.is_case(item):
		var c := Ammo.info(item)
		out.kind = "Ammunition · %s" % c.shots
		out.stats.append(["%d / %d" % [Ammo.shots_in(item), int(c.holds)], "SHOTS"])
		out.text = "Half of what's loosed is found again when a place is secured; a blade makes %d more at camp." % Ammo.FLETCH
	elif out.kind == "":
		out.kind = "Gear"
	if enchant or material:
		out.stats.append([str(Enchants.price(item) if enchant else Materials.price(item)), "WORTH"])
	if out.text == Items.describe(item):  # plain gear: its numbers say it, and the catalogue's extra line if it has one
		out.text = String(e.extra) + "." if e.get("extra", "") else ""
	elif e.get("extra", ""):
		out.text += " " + String(e.extra) + "."
	for q in Catalog.qualities(e):
		if not q.begins_with("Ranged"):
			out.tags.append(q)
	# Where it goes, and whether this hero can use it.
	var slots: Array = info.slots
	if not slots.is_empty():
		var places: Array[String] = []
		for s: String in slots:
			var place: String = Items.SLOT_NAME.get(s, Items.SLOT_NAME.get(s + "_1", s.capitalize()))
			if not place in places:
				places.append(place)
		out.uses.append("Worn: " + ", ".join(places))
	else:
		out.uses.append("Carried in the pack")
	if not proficiency.is_empty():
		var refusal := Catalog.refusal(name, proficiency)
		if refusal:
			out.badge = [refusal, WARN]
		elif not Enchants.wearable(name, int(proficiency.get("level", 99))):
			out.badge = ["Needs level %d" % int(Enchants.WORN[name].level), WARN]
		elif enchant and not Enchants.works_for(item, proficiency):
			var need := maxi(int(Enchants.data(enchant).tier), Catalog.tier(e))
			out.badge = ["Needs %s to work" % ["", "Simple", "Adept", "Expert"][mini(need, 3)], WARN]
		elif enchant or Enchants.is_worn_item(name):
			out.badge = ["Works for you", GOOD]


## What this hero would deal with the weapon in hand, each way, as Fighter.begin_attack and _start
## work it out: [{dir, name, type, light: [low, high], heavy: [low, high]}], top, side and down. A Ranged
## weapon gives its shots. Before the foe's armour, and leaving out what comes and goes in a fight
## (tiring, a chain's later blows, the saddle, blessings and curses).
static func blows(item: Dictionary, hero: Fighter) -> Array[Dictionary]:
	var name := String(item.name)
	var hands: Dictionary = hero.pack.hands() if hero.pack else {"main": "", "off": "", "worn": [], "materials": {}, "heirlooms": {}, "magic": []}
	if String(hands.main) != name:
		hands.main = name
		hands.materials = (hands.materials as Dictionary).duplicate()
		if Materials.material_of(item):
			hands.materials[name] = item.material
		hands.heirlooms = (hands.heirlooms as Dictionary).duplicate()
		if int(item.get("step", 0)) > 0:
			hands.heirlooms[name] = int(item.step)
		var magic: Array[Dictionary] = []
		for m: Dictionary in hands.get("magic", []):
			if m.slot != "main":
				magic.append(m)
		if Enchants.of(item):
			magic.append({"slot": "main", "item": item})
		hands.magic = magic
	var numbers := HeroKits.worn_numbers(CharacterSheet.from_dict(hero.data.sheet), hands)
	var body: Dictionary = hero.body_weapon if not hero.body_weapon.is_empty() else hero.weapon
	var vigour := hero.vigour()
	var each := hero.damage_mult * vigour
	if hero.hand_on_torch() and not Heritage.one_hands_heavy(hero):
		each *= float(body.one_handed.damage)
	var hand: Dictionary = numbers.hand
	var shots: Variant = numbers.ranged
	var out: Array[Dictionary] = []
	for dir: int in [Dir.TOP, Dir.RIGHT, Dir.LOW]:
		var row := {"dir": dir, "name": ["Top", "Side", "Down"][Weapons.profile_index(dir)]}
		for heavy: bool in [false, true]:
			var usual: float
			var added: float
			if shots is Dictionary and not (shots as Dictionary).is_empty():
				var kind: Dictionary = shots.dirs[dir]
				usual = float((shots.heavy if heavy else shots.light).damage) * float(kind.get("damage", 1.0)) * each * float(numbers.shot_mult)
				added = float(numbers.tags.get("shot_bonus", 0.0)) * vigour
				row.type = String(kind.get("type", "Pierce"))
				row.name = String(kind.name)
			else:
				var swing := Weapons.swing(body, hand, dir, heavy)
				usual = float(swing.damage) * each * float(hand.damage)
				added = float(numbers.style_damage) * vigour
				row.type = String(swing.type)
			row["heavy" if heavy else "light"] = [roundi(usual * (1.0 - Weapons.SPREAD) + added), roundi(usual * (1.0 + Weapons.SPREAD) + added)]
		out.append(row)
	return out


## The best price a Faction in this town would give, and who: [faction, price]. [] if nobody's buying.
static func _best_offer(item: Dictionary) -> Array:
	var best: Array = []
	for f: String in Run.buyers:
		var p := Factions.price(f, item)
		if best.is_empty() or p > int(best[1]):
			best = [f, p]
	return best


# --- Against what's worn ---

## Stats that say what a piece is worth, not how it serves: never set against the worn one.
const NOT_COMPARED: Array[String] = ["WORTH", "BASE PRICE", "BEST HERE", "QUALITY", "SHOTS"]


## What a piece would be set against on this figure: [slot, the piece worn there, or {} when the place is
## free]. Its own place, the first it's worn in (a weapon's main hand, not the holster it also fits): of two
## alike (rings), a free one first, then the first filled. Given a slot it fits (held over the figure), that
## one. [] when it isn't worn at all.
static func worn_against(item: Dictionary, worn: Dictionary, slot := "") -> Array:
	if item.get("kind", "") != "gear":
		return []
	var kinds: Array = Items.info(String(item.name)).slots
	if kinds.is_empty():
		return []
	if slot != "" and Items.fits_slot(item, slot):
		return [slot, worn.get(slot, {})]
	var full := ""
	for s: String in Items.SLOTS:
		if s.trim_suffix("_1").trim_suffix("_2") == String(kinds[0]):
			if not worn.has(s):
				return [s, {}]
			if full == "":
				full = s
	return [full, worn[full]] if full else []


## A stat's value as a number, for setting against another: "3", "+2", "3 +1" (Masterwork), "24 m". null if it isn't one.
static func number(value: String) -> Variant:
	var found := RegEx.create_from_string("^([+-]?\\d+)(?: \\+(\\d+))?(?: m)?$").search(value.strip_edges())
	if found == null:
		return null
	return int(found.get_string(1)) + (int(found.get_string(2)) if found.get_string(2) else 0)


## The middle of a damage range.
static func _mid(range: Array) -> float:
	return (float(range[0]) + float(range[1])) / 2.0


## Marks a card's numbers against the worn piece's card: a stat that changes gets a third and fourth
## element, "+2" or "-1" (or "was Light") and its colour; a blow row gets light_delta and heavy_delta,
## the change in the middle of each range. Higher is better for every number a card shows.
static func compare(card: Dictionary, worn_card: Dictionary) -> void:
	for stat: Array in card.stats:
		if String(stat[1]) in NOT_COMPARED:
			continue
		for old: Array in worn_card.stats:
			if String(old[1]) != String(stat[1]):
				continue
			var now: Variant = number(String(stat[0]))
			var was: Variant = number(String(old[0]))
			if now != null and was != null:
				if int(now) != int(was):
					stat.append_array(["%+d" % (int(now) - int(was)), GOOD if int(now) > int(was) else WARN])
			elif String(stat[0]) != String(old[0]):
				stat.append_array(["was %s" % old[0], FAINT])
	var rows: Array = card.get("blows", [])
	var olds: Array = worn_card.get("blows", [])
	if rows.size() == olds.size():
		for i in rows.size():
			rows[i].light_delta = roundi(_mid(rows[i].light) - _mid(olds[i].light))
			rows[i].heavy_delta = roundi(_mid(rows[i].heavy) - _mid(olds[i].heavy))


## For a shop's panel: what a piece would change on this hero, in words. "Against the Arming Sword on the
## Main hand: Armour 3 → 5 (+2). Heavy Top swing 8–12 against 6–9." Empty when it isn't worn.
static func against_text(item: Dictionary, worn: Dictionary, proficiency := {}, hero: Fighter = null) -> String:
	var place := worn_against(item, worn)
	if place.is_empty():
		return ""
	var where: String = Items.SLOT_NAME.get(String(place[0]), String(place[0]))
	var old: Dictionary = place[1]
	if old.is_empty():
		return "Nothing is worn on the %s now." % where
	var now_card := card(item, proficiency, hero)
	var old_card := card(old, proficiency, hero)
	var parts: Array[String] = []
	for stat: Array in now_card.stats:
		if String(stat[1]) in NOT_COMPARED:
			continue
		for was: Array in old_card.stats:
			if String(was[1]) == String(stat[1]) and String(was[0]) != String(stat[0]):
				var a: Variant = number(String(was[0]))
				var b: Variant = number(String(stat[0]))
				parts.append("%s %s → %s%s" % [String(stat[1]).to_lower(), was[0], stat[0], " (%+d)" % (int(b) - int(a)) if a != null and b != null else ""])
	if not now_card.blows.is_empty() and not old_card.blows.is_empty():
		var top: Dictionary = now_card.blows[0]
		var top_was: Dictionary = old_card.blows[0]
		parts.append("heavy %s swing %d–%d against %d–%d" % [String(top.name), top.heavy[0], top.heavy[1], top_was.heavy[0], top_was.heavy[1]])
	var text := "Against the %s on the %s" % [Items.name_of(old), where]
	if parts.is_empty():
		return text + ": nothing in the numbers changes."
	var said := ", ".join(parts)
	return "%s: %s%s." % [text, said.left(1).to_upper(), said.substr(1)]
