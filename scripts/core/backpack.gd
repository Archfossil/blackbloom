class_name Backpack
extends RefCounted
## One hero's backpack: a grid of squares, the figure they wear things on, a row of torch tubes
## and a lantern that holds oil. The stronger the hero, the wider the grid.
## A grid on its own (the ground beside an open pack) is a Backpack nobody wears.

const ROWS := 5
const MIN_COLS := 3
const TORCH_ROOM := 3
const OIL_ROOM := 2

var cols := 4
var rows := ROWS
## [{item, at: Vector2i, turns}]
var placed: Array[Dictionary] = []
## slot: item
var worn := {}
var torches := 0
var oil := 0
## The lantern on its hook under the pack. Bought in town: oil goes in nothing without one.
var lantern := false
## Whose class and tiers decide what goes on the figure (CharacterSheet.proficiency()). Empty: anything.
var proficiency := {}
## The floor beside an open pack takes anything, torches too.
var ground := false


## The width a STR score buys: half of it, never below 3 (the wiki's least pack is STR 5).
static func cols_for(strength: int) -> int:
	return maxi(MIN_COLS, ceili(maxi(strength, 5) / 2.0))


## data: a hero's numbers. Packs the kit: worn where it can be, in the grid where it can't.
static func for_hero(data: Dictionary) -> Backpack:
	var pack := Backpack.new()
	pack.cols = int(data.get("case_cols", 4))
	pack.proficiency = data.get("proficiency", {})
	for name: String in data.get("gear", []):
		var item := Items.gear(name)
		if not pack.wear_anywhere(item):
			pack.stow(item)
	return pack


## A bare grid.
static func grid(p_cols: int, p_rows: int) -> Backpack:
	var pack := Backpack.new()
	pack.cols = p_cols
	pack.rows = p_rows
	pack.ground = true
	return pack


## Online: plain data to send, and back.
func to_net() -> Dictionary:
	return {"cols": cols, "rows": rows, "placed": placed, "worn": worn, "torches": torches, "oil": oil,
		"lantern": lantern, "proficiency": proficiency, "ground": ground}


static func from_net(d: Dictionary) -> Backpack:
	var pack := Backpack.new()
	pack.cols = d.cols
	pack.rows = d.rows
	pack.placed.assign(d.placed)
	pack.worn = d.worn
	pack.torches = d.torches
	pack.oil = d.oil
	pack.lantern = d.lantern
	pack.proficiency = d.get("proficiency", {})
	pack.ground = d.ground
	return pack


# --- The grid ---

func occupant(cell: Vector2i) -> Dictionary:
	for p in placed:
		for c in Items.cells(p.item, p.turns):
			if p.at + c == cell:
				return p
	return {}


func fits(item: Dictionary, at: Vector2i, turns: int) -> bool:
	for c in Items.cells(item, turns):
		var cell := at + c
		if cell.x < 0 or cell.y < 0 or cell.x >= cols or cell.y >= rows:
			return false
		var there := occupant(cell)
		if not there.is_empty() and not is_same(there.item, item):
			return false
	return true


func place(item: Dictionary, at: Vector2i, turns: int) -> bool:
	if item.kind in ["torch", "oil"] and not ground:
		return false  # they have their own compartments
	if not fits(item, at, turns):
		return false
	remove(item)
	placed.append({"item": item, "at": at, "turns": posmod(turns, 4)})
	return true


## The first place it fits, upright before turned, top rows first.
func stow_grid(item: Dictionary) -> bool:
	for turns in 4:
		for y in rows:
			for x in cols:
				if place(item, Vector2i(x, y), turns):
					return true
	return false


## Anywhere it belongs: light to its compartment, everything else to the grid.
func stow(item: Dictionary) -> bool:
	match item.kind:
		"torch":
			if torches >= TORCH_ROOM:
				return false
			torches += 1
			return true
		"oil":
			if oil >= OIL_ROOM or not lantern:
				return false
			oil += 1
			return true
		"lantern":
			if lantern:
				return false
			lantern = true
			return true
	return stow_grid(item)


## Out of the grid or off the figure. False if it wasn't there.
func remove(item: Dictionary) -> bool:
	for i in placed.size():
		if is_same(placed[i].item, item):
			placed.remove_at(i)
			return true
	for slot: String in worn.keys():
		if is_same(worn[slot], item):
			worn.erase(slot)
			return true
	return false


func holds(item: Dictionary) -> bool:
	return placed.any(func(p: Dictionary) -> bool: return is_same(p.item, item)) \
		or worn.values().any(func(w: Dictionary) -> bool: return is_same(w, item))


func items() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for p in placed:
		out.append(p.item)
	return out


func treasure() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	out.assign(items().filter(func(i: Dictionary) -> bool: return i.kind == "treasure"))
	return out


func used() -> int:
	var total := 0
	for p in placed:
		total += Items.shape(p.item).size()
	return total


func size() -> int:
	return cols * rows


## Biggest first, packed tight. If it can't all go back in, nothing moves.
func organise() -> bool:
	var before := placed.duplicate()
	var order := items()
	order.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Items.shape(a).size() > Items.shape(b).size())
	placed.clear()
	for item in order:
		if not stow_grid(item):
			placed = before
			return false
	return true


## Treasure out, for the wagon or the dark. The rest stays.
func take_treasure() -> Array[Dictionary]:
	var out := treasure()
	for item in out:
		remove(item)
	return out


# --- The figure ---

## Puts it on, and hands back what was there before (or {}). Not if it doesn't go there.
func wear(item: Dictionary, slot: String) -> Dictionary:
	if not Items.fits_slot(item, slot) or not trained_for(item):
		return item
	var before: Dictionary = worn.get(slot, {})
	remove(item)
	worn[slot] = item
	return before


## Into the first free place it can be worn.
func wear_anywhere(item: Dictionary) -> bool:
	if item.kind != "gear":
		return false
	if not trained_for(item):
		return false
	for kind: String in Items.info(item.name).slots:
		for slot: String in Items.SLOTS:
			if slot.trim_suffix("_1").trim_suffix("_2") == kind and not worn.has(slot):
				wear(item, slot)
				return true
	return false


## Only gear from the wearer's own catalogues, at tiers they've reached.
func trained_for(item: Dictionary) -> bool:
	return item.kind != "gear" or Catalog.usable(item.name, proficiency) and Enchants.wearable(item.name, int(proficiency.get("level", 99)))


## The names of everything on the figure.
func worn_names() -> Array:
	return worn.values().map(func(w: Dictionary) -> String: return w.get("name", ""))


## What's in hand and worn, for HeroKits.worn_numbers(): {main, off, worn, materials}, materials
## naming each worn masterwork piece's material.
func hands() -> Dictionary:
	var materials := {}
	var heirlooms := {}  # Legacy: each worn Heirloom's step, by name
	var magic: Array[Dictionary] = []  # enchanted pieces and worn items, by slot; a focus may be carried
	for slot: String in worn:
		if Enchants.of(worn[slot]) or Enchants.is_worn_item(String(worn[slot].get("name", ""))):
			magic.append({"slot": slot, "item": worn[slot]})
	for item: Dictionary in items():
		if Enchants.FOCUS.has(Enchants.of(item)):
			magic.append({"slot": "pack", "item": item})
	for item: Dictionary in worn.values():
		if Materials.material_of(item):
			materials[item.name] = item.material
		if int(item.get("step", 0)) > 0:
			heirlooms[item.name] = int(item.step)
	return {"main": in_slot("main"), "off": in_slot("off"), "worn": worn_names(), "materials": materials, "heirlooms": heirlooms, "magic": magic}


## What's in a slot, by name, or "".
func in_slot(slot: String) -> String:
	return String(worn.get(slot, {}).get("name", ""))
