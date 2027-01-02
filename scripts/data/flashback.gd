class_name Flashback
## INT (Knowledge), Flashback: you thought of this. In town a hero Trained in Knowledge leaves room in
## their pack, once for each tier. Out of a fight, they can turn out to have packed something into it:
## any Simple piece of their class's gear, a treat for beasts or spare light, at its full listed price.

const SKILL := "INT (Knowledge)"


## The room, as a thing in the pack: two squares, and worth nothing.
static func room() -> Dictionary:
	return {"kind": "flashback", "name": "Room for a Flashback"}


static func allowed(sheet: CharacterSheet) -> int:
	return sheet.skill_tier(SKILL)


static func kept(pack: Backpack) -> int:
	return pack.items().filter(func(i: Dictionary) -> bool: return i.kind == "flashback").size()


## What they might have packed: [{name, item, price}], cheapest first.
static func goods(sheet: CharacterSheet) -> Array[Dictionary]:
	var out: Array[Dictionary] = [
		{"name": "Torch", "item": {"kind": "torch"}, "price": 2},
		{"name": "Flask of oil", "item": {"kind": "oil"}, "price": 5},
	]
	for treat: String in Beasts.TREAT_TEXT:
		out.append({"name": treat, "item": Items.gear(treat), "price": Beasts.TREAT_PRICE})
	for piece: Dictionary in Catalog.for_sale([sheet.job], 1):
		if sheet.can_use(piece.name):
			out.append({"name": piece.name, "item": Items.gear(piece.name), "price": int(piece.entry.price)})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.price < b.price)
	return out


## Pack it, in the room left for it. "" if it's done (the coin is the caller's to take), or why not.
static func pack_it(pack: Backpack, item: Dictionary) -> String:
	for p in pack.placed:
		if p.item.kind == "flashback":
			var left: Dictionary = p.item
			var at: Vector2i = p.at
			var turns: int = p.turns
			pack.remove(left)
			if pack.stow(item):
				return ""
			pack.place(left, at, turns)
			return "There isn't the room for that, even so."
	return "No room was left for anything."
