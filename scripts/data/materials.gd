class_name Materials
## Masterwork: armour or a shield rebuilt from a better material. It's the same piece, one step
## tougher (+1 AR, a shield +1 Defense), with the material's trick. It's Elite: without Expert in
## the piece's catalogue it works as the plain piece. A masterwork item is the plain one's gear
## dict with "material" added, so everything that looks a piece up by name still finds it.

## fits: the armour weights it can be made from ("Any" for all). A shield takes any material that
## fits Medium. price: on top of the piece's own. resists: damage types halved. text: for the screen.
const DATA := {
	"Shadowsilk": {"fits": ["Light"], "price": 300, "resists": [],
		"text": "It makes no sound: everything you do is quieter"},
	"Windweave": {"fits": ["Light"], "price": 300, "resists": [],
		"text": "A little quicker on your feet, and a fall through the floor doesn't hurt you"},
	"Spirit-Thread": {"fits": ["Light"], "price": 300, "resists": ["Soul"],
		"text": "Resistance to Soul damage"},
	"Drakescale": {"fits": ["Light", "Medium"], "price": 500, "resists": ["Heat"],
		"text": "Resistance to Heat damage"},
	"Frostlace": {"fits": ["Light", "Medium"], "price": 500, "resists": ["Cold"],
		"text": "Resistance to Cold damage"},
	"Stormglass": {"fits": ["Medium"], "price": 500, "resists": ["Shock"],
		"text": "Resistance to Shock damage, and whoever hits you in melee takes a jolt of Shock"},
	"Wyrmbone": {"fits": ["Medium", "Heavy"], "price": 600, "resists": [],
		"text": "Blows can't knock you back"},
	"Deep-Iron": {"fits": ["Heavy"], "price": 800, "resists": [],
		"text": "Takes 1 off every Crush, Pierce, Slash and Rend blow (DR 1)"},
	"Moonsilver": {"fits": ["Medium", "Heavy"], "price": 800, "resists": ["Curse"],
		"text": "Resistance to Curse damage"},
	"Bloom-Forged": {"fits": ["Any"], "price": 800, "resists": ["Eldritch"],
		"text": "Resistance to Eldritch damage, and Bulky armour packs smaller"},
	"Living Bark": {"fits": ["Any"], "price": 500, "resists": [],
		"text": "It heals: when a place is made safe, you get back HP equal to your level"},
}
const QUIET := 0.7                 ## Shadowsilk: noise you make
const SWIFT := 1.05                ## Windweave: +5 ft
const JOLT := 2.5                  ## Stormglass: 1d4 Shock, before HP_SCALE
const DEEP_IRON := 1.0             ## DR, before HP_SCALE
const PHYSICAL: Array[String] = ["Crush", "Pierce", "Slash", "Rend"]
const AR := 1                      ## what masterwork adds: AR on armour, Defense on a shield
const DAYS := 3                    ## a commission at the Workshops
const HOARD_CHANCE := 0.2          ## a contract dungeon's last hoard holds a masterwork piece


## The materials this piece can be made from: by its armour weight, or Medium's for a shield.
## Empty if it isn't armour or a shield.
static func fitting(name: String) -> Array[String]:
	var e := Catalog.entry(name)
	var weight := "Medium" if Catalog.is_shield(e) else String(e.get("armour", ""))
	var out: Array[String] = []
	if weight.is_empty() or weight == "None":
		return out
	for material: String in DATA:
		var fits: Array = DATA[material].fits
		if "Any" in fits or weight in fits:
			out.append(material)
	return out


static func make(name: String, material: String) -> Dictionary:
	return {"kind": "gear", "name": name, "material": material}


static func material_of(item: Dictionary) -> String:
	return String(item.get("material", ""))


## "Drakescale Leather Armor".
static func title(item: Dictionary) -> String:
	var material := material_of(item)
	var plain := "%s %s" % [material, item.name] if material else String(item.name)
	if item.has("heirloom"):  # Legacy: "the Holt Arming Sword +1"
		return "the %s %s%s" % [item.heirloom, plain, " +%d" % int(item.step) if int(item.get("step", 0)) > 0 else ""]
	return plain


## What it costs new: the piece, and the material on top.
static func price(item: Dictionary) -> int:
	var base := int(Catalog.entry(String(item.get("name", ""))).get("price", 0))
	var material := material_of(item)
	return base + (int(DATA[material].price) if DATA.has(material) else 0)


## Does this hero get the masterwork from it? Expert in the catalogue the piece is from.
static func works_for(name: String, proficiency: Dictionary) -> bool:
	var e := Catalog.entry(name, String(proficiency.get("job", "")))
	return int(proficiency.get(Catalog.catalogue_of(e), 1)) >= 3


## The worn materials that work for this hero: armour and shield, by Backpack slot.
static func working(materials: Dictionary, proficiency: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for name: String in materials:
		if DATA.has(materials[name]) and works_for(name, proficiency):
			out.append(String(materials[name]))
	return out


## Something worn by this fighter, and working.
static func has(f: Fighter, material: String) -> bool:
	return material in f.gear_tags.get("materials", [])


static func resists(f: Fighter) -> Array[String]:
	var out: Array[String] = []
	for material: String in f.gear_tags.get("materials", []):
		for type: String in DATA[material].resists:
			out.append(type)
	return out


# --- Hooks ---

static func noise(f: Fighter) -> float:
	return QUIET if has(f, "Shadowsilk") else 1.0


static func speed(f: Fighter) -> float:
	return SWIFT if has(f, "Windweave") else 1.0


## Windweave: a fall through the floor doesn't hurt.
static func falls(f: Fighter, amount: float) -> float:
	return 0.0 if has(f, "Windweave") else amount


static func steady(f: Fighter) -> bool:
	return has(f, "Wyrmbone")


## Deep-Iron: DR 1 against blows.
static func soak(f: Fighter, amount: float, type: String) -> float:
	if has(f, "Deep-Iron") and type in PHYSICAL:
		return maxf(amount - DEEP_IRON * HeroKits.HP_SCALE, 0.0)
	return amount


## Stormglass: whoever hit them in melee takes a jolt.
static func struck(f: Fighter, source: Fighter, swing: Attack) -> void:
	if not has(f, "Stormglass") or source == null or source == f or not source.is_up() or not swing.shot.is_empty():
		return
	source.take_damage(JOLT * HeroKits.HP_SCALE, f, "Shock")
	Events.feature_used.emit(f, source, "STORMGLASS", Color("8fb8e8"))


## Living Bark: the place is safe, and the bark knits.
static func secured(heroes: Array) -> void:
	for f: Fighter in heroes:
		if is_instance_valid(f) and f.is_up() and has(f, "Living Bark"):
			f.heal(float(f.data.get("level", 1)) * HeroKits.HP_SCALE)


## A last hoard's find, or {}: a rare masterwork piece of armour or a shield one of these classes
## wears, Simple or Advanced, in a material that fits it.
static func hoard_find(rng: RandomNumberGenerator, jobs: Array) -> Dictionary:
	if rng.randf() >= HOARD_CHANCE:
		return {}
	var pieces: Array[String] = []
	for job: String in jobs:
		for name: String in Rulebook.classes().get(job, {}).get("gear", {}):
			var e: Dictionary = Rulebook.classes()[job].gear[name]
			if (Catalog.is_armour(e) or Catalog.is_shield(e)) and Catalog.tier(e) <= 2 and not name in pieces and not fitting(name).is_empty():
				pieces.append(name)
	if pieces.is_empty():
		return {}
	pieces.sort()
	var name := pieces[rng.randi_range(0, pieces.size() - 1)]
	var materials := fitting(name)
	return make(name, materials[rng.randi_range(0, materials.size() - 1)])
