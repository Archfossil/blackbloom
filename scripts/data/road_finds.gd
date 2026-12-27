class_name RoadFinds
## Small things off the road: one on each piece of a card's side ground, picked from the card's seed. Each
## has a lure, something tall enough to see over the hedges from the road (the weenie that draws you off
## it), and what you find when you get there. Rewards stay small: worth the walk, never the dungeon's worth.

## forest/field/mountain: how often each turns up in that look of country.
const DATA := {
	"herbs": {"name": "Herb patch", "lure": "a lone white tree", "words": "Hold to look over the herbs", "forest": 3, "field": 1, "mountain": 1,
		"text": "Under a pale tree, a patch of herbs worth taking: Affinity Materials, if someone knows what to pick (INT (Survival), DC 10)."},
	"traveller": {"name": "Dead traveller", "lure": "crows circling", "words": "Hold to search the body", "forest": 2, "field": 2, "mountain": 2,
		"text": "Crows rise off a body in the grass: a traveller who never got where they were going, and their pack."},
	"shrine": {"name": "Wayside shrine", "lure": "a standing stone", "words": "Hold to kneel at the stone", "forest": 1, "field": 3, "mountain": 2,
		"text": "An old stone with a niche worn into it, and a spring at its foot. A moment's rest here does everyone good."},
	"den": {"name": "Beast den", "lure": "a dead tree", "words": "Hold to look into the den", "forest": 3, "field": 1, "mountain": 3,
		"text": "Bones under a dead tree, and a hole beneath its roots. Something lives in there."},
	"hermit": {"name": "Hermit", "lure": "a curl of smoke", "words": "Hold to talk to the hermit", "forest": 1, "field": 2, "mountain": 2,
		"text": "Someone lives out here by a small fire. They'll trade a little, or tell you what's down the road."},
	"vantage": {"name": "Vantage rock", "lure": "a tall rock", "words": "Hold to climb the rock", "forest": 1, "field": 3, "mountain": 3,
		"text": "A rock high enough to see over the country from (STR (Athletics), DC 10). Up there, you'd see what's ahead."},
	"camp": {"name": "Abandoned camp", "lure": "a torn flag on a pole", "words": "Hold to search the camp", "forest": 2, "field": 2, "mountain": 2,
		"text": "Someone left in a hurry: a cold fire, a fallen tent, sacks. Maybe something worth having, maybe a snare."},
	"ruin": {"name": "Ruin cache", "lure": "a broken tower", "words": "Hold to search the stones", "forest": 1, "field": 2, "mountain": 2,
		"text": "Old stones, and a gap where something was hidden. Hidden things are often trapped (PER (Awareness), DC 13)."},
	# Encounters: something alive out there, about three draws in ten.
	"prowlers": {"name": "Carcass", "lure": "an overturned cart", "words": "Hold to search the carcass", "forest": 3, "field": 2, "mountain": 2,
		"text": "A cart on its side, and what's left of the mule that pulled it. Whatever ate it is close."},
	"wayfarers": {"name": "Wayfarers", "lure": "a banner on a pole", "words": "Hold to hail the wayfarers", "forest": 1, "field": 2, "mountain": 1,
		"text": "Travellers resting off the road under a banner. They watch you come."},
	"bandits": {"name": "Bandit camp", "lure": "a lookout platform", "words": "Hold to search the bandits' camp", "forest": 2, "field": 1, "mountain": 2,
		"text": "A platform on poles, a fire pit and bedrolls: someone watches the road from here."},
	"mound": {"name": "Grave mound", "lure": "a crooked stone", "words": "Hold to search the mound", "forest": 0, "field": 2, "mountain": 1,
		"text": "A long low mound with a stone leaning on it. Old dead, and old dead are buried with things (PER (Investigation), DC 13)."},
}
## The kinds with something alive at them, fought or talked to before they're found.
const ENCOUNTERS: Array[String] = ["prowlers", "wayfarers", "bandits"]
const HERB_AFFINITIES: Array[String] = ["Body", "Toxic", "Earth", "Air"]
const HERB_DC := 10
const CLIMB_DC := 10
const SNARE_DC := 12
const RUIN_DC := 13
const SNARE_CHANCE := 0.35
const CAMP_SUPPLIES := Vector2i(10, 20)
const TRAVELLER_COIN := Vector2i(2, 12)
const HERMIT_PRICE := 5           ## coin for HERMIT_SUPPLIES Camp Supplies
const HERMIT_SUPPLIES := 10
const SHRINE_HEAL := 0.25         ## a share of everyone's health
const HURT := 0.12                ## a share of health a snare, a trap or a fall takes
const TREASURE_TENSION := 15.0    ## finds off the road are from the low end of the Treasure table
const DEN_BEAST := {"forest": "wolf", "field": "giant_rat", "mountain": "wolf"}
const PROWLERS_NIGHT := 2         ## one prowler at the carcass by day, a pair at night
const CARCASS_COIN := Vector2i(3, 15)
const BANDITS := Vector2i(2, 3)   ## at the camp
const BANDIT_COIN := Vector2i(10, 30)
const BANDIT_SCOUTS := 2          ## wayfarers who turn out to be bandits' scouts
const MOUND_DC := 13
const MOUND_COIN := Vector2i(5, 20)
const MOUND_DEAD := Vector2i(2, 5)  ## skeletons out of a mound searched at night
const WAYFARER_READ := 5          ## friendly wayfarers in a Lost area read one way out, with this much more
const WAYFARER_PRICE := 5         ## coin for WAYFARER_SUPPLIES Camp Supplies
const WAYFARER_SUPPLIES := 10
const WANDERER_CHANCE := 0.25     ## a card's road has someone on it ahead of the wagon
## Who the wayfarers are: [name, coats]. The last coat is a child's.
const WAYFARER_KINDS := [["Pilgrims", ["c8c0a8", "a89c80", "8a8070"]], ["A pedlar", ["6a3a5a", "8a6a3a"]],
	["A family", ["5a6a8a", "8a5a4a", "a08060"]]]


## Off the road and Lost, what turns up: high ground to see from, others who lost their way, beasts' places.
const LOST_WEIGHTS := {"vantage": 3, "traveller": 3, "camp": 2, "den": 2, "herbs": 2, "hermit": 1, "shrine": 1, "ruin": 1,
	"prowlers": 2, "wayfarers": 2, "bandits": 1}
## The signs at a Lost area's ways out: what each is, as the reading names it.
const SIGN_NAME := {"cairn": "the cairn", "blazed_tree": "the blazed tree", "stream": "the stream", "smoke": "the smoke",
	"birds": "the birds", "antlers": "the antlered post"}
const SIGN_TEXT := {"cairn": "Stones stacked by someone, a rag tied to a stick on top.", "blazed_tree": "A tall pine with an old axe blaze, white in the bark.",
	"stream": "Water running somewhere: streams go downhill, and roads follow them.", "smoke": "Smoke above the trees, far off. A fire means people.",
	"birds": "Birds wheeling over something past the trees.", "antlers": "A post with antlers nailed to it: a hunter's mark, or a warning."}


## A kind of find for a Lost area.
static func pick_lost(rng: RandomNumberGenerator, _look: String) -> String:
	var total := 0
	for kind: String in LOST_WEIGHTS:
		total += int(LOST_WEIGHTS[kind])
	var roll := rng.randi_range(1, total)
	for kind: String in LOST_WEIGHTS:
		roll -= int(LOST_WEIGHTS[kind])
		if roll <= 0:
			return kind
	return "vantage"


## A sign at a way out of a Lost area: greybox, no collision, tall enough to see from across the trees.
## Turning parts (smoke, birds, a rag) as meta "spin". At night each has a faint light, so it's still there to walk to.
static func way_sign(kind: String, night: bool) -> Node3D:
	var root := Node3D.new()
	root.name = "Sign"
	var spin := Node3D.new()
	root.add_child(spin)
	root.set_meta("spin", spin)
	match kind:
		"cairn":
			for i in 5:
				_box(root, Vector3(1.6 - 0.25 * i, 0.7, 1.4 - 0.22 * i), Vector3(0.05 * i, 0.35 + 0.7 * i, 0), Color("8a867c").darkened(0.05 * i)).rotation.y = i * 0.7
			_box(root, Vector3(0.12, 3.0, 0.12), Vector3(0, 4.9, 0), Color("6b4a2b"))
			_box(spin, Vector3(0.9, 0.5, 0.04), Vector3(0.45, 6.1, 0), Color("c8b070"))
		"blazed_tree":
			_box(root, Vector3(0.7, 11.0, 0.7), Vector3(0, 5.5, 0), Color("4a3a2a"))
			_box(root, Vector3(0.5, 0.9, 0.05), Vector3(0, 1.8, 0.36), Color("e8e0d0"))
			for i in 4:
				_box(root, Vector3(3.6 - 0.7 * i, 1.4, 3.6 - 0.7 * i), Vector3(0, 7.0 + 1.3 * i, 0), Color("2f4a2a"))
		"stream":
			_box(root, Vector3(1.6, 0.06, 4.0), Vector3(0, 0.03, -0.5), Color("3a6a8a"))
			for s: float in [-1.0, 1.0]:
				var trunk := _box(root, Vector3(0.45, 7.0, 0.45), Vector3(1.8 * s, 3.3, -0.6), Color("5a4a3a"))
				trunk.rotation.z = -0.18 * s
				_box(root, Vector3(3.0, 2.4, 3.0), Vector3(2.9 * s, 7.0, -0.6), Color("8aa070"))
		"smoke":
			_box(root, Vector3(1.0, 0.25, 1.0), Vector3(0, 0.12, 0), Color("2a2420"))  # the fire under it
			for i in 8:
				var puff := _box(spin, Vector3(0.8 + 0.35 * i, 0.9, 0.8 + 0.35 * i), Vector3(0.3 * sin(i * 1.3), 1.0 + 1.9 * i, 0), Color(0.72, 0.72, 0.74, 0.5 - 0.05 * i))
				puff.rotation.y = i * 0.5
		"birds":
			_box(root, Vector3(0.5, 4.0, 0.5), Vector3(0, 2.0, 0), Color("3a3028"))
			for i in 6:
				var bird := _box(spin, Vector3(0.6, 0.12, 0.25), Vector3(cos(TAU * i / 6.0) * 3.0, 10.0 + 0.8 * (i % 3), sin(TAU * i / 6.0) * 3.0), Color("15151a"))
				bird.rotation.y = -TAU * i / 6.0
		"antlers":
			_box(root, Vector3(0.3, 5.0, 0.3), Vector3(0, 2.5, 0), Color("5a4a3a"))
			for s: float in [-1.0, 1.0]:
				_box(root, Vector3(1.6, 0.14, 0.14), Vector3(0.7 * s, 5.2, 0), Color("e0d8c4")).rotation.z = 0.6 * s
				_box(root, Vector3(0.9, 0.12, 0.12), Vector3(1.2 * s, 5.9, 0), Color("e0d8c4")).rotation.z = 1.1 * s
	if night:
		var glow := OmniLight3D.new()
		glow.light_color = Color("9fb0d8") if kind != "smoke" else Color("ff9a4a")
		glow.light_energy = 0.9
		glow.omni_range = 7.0
		glow.position = Vector3(0, 2.5, 0)
		root.add_child(glow)
	return root


## A kind of find for a piece of side ground in this look of country.
static func pick(rng: RandomNumberGenerator, look: String) -> String:
	var total := 0
	for kind: String in DATA:
		total += int(DATA[kind][look])
	var roll := rng.randi_range(1, total)
	for kind: String in DATA:
		roll -= int(DATA[kind][look])
		if roll <= 0:
			return kind
	return "herbs"


## The lure: greybox, no collision (the ground is already baked), tall enough to see over a hedge.
## Returns the node, and anything in it that turns (crows, smoke) as meta "spin".
static func lure(kind: String, night: bool) -> Node3D:
	var root := Node3D.new()
	root.name = "Lure"
	var spin := Node3D.new()
	root.add_child(spin)
	root.set_meta("spin", spin)
	match kind:
		"herbs":
			_box(root, Vector3(0.4, 6.0, 0.4), Vector3(0, 3.0, 0), Color("d8d4c8"))
			_box(root, Vector3(3.2, 2.6, 3.2), Vector3(0, 6.4, 0), Color("9fbf7a"))
			_box(root, Vector3(2.4, 0.15, 2.0), Vector3(1.2, 0.08, 1.4), Color("4f7a3a"))
		"traveller":
			_box(root, Vector3(1.6, 0.35, 0.5), Vector3(0, 0.18, 0), Color("6a5a48"))
			for i in 4:
				var crow := _box(spin, Vector3(0.5, 0.12, 0.25), Vector3(cos(TAU * i / 4.0) * 2.4, 8.0 + 0.6 * (i % 2), sin(TAU * i / 4.0) * 2.4), Color("15151a"))
				crow.rotation.y = -TAU * i / 4.0
		"shrine":
			_box(root, Vector3(1.0, 4.6, 0.55), Vector3(0, 2.3, 0), Color("8a8a84"))
			_box(root, Vector3(0.45, 0.6, 0.2), Vector3(0, 1.5, 0.3), Color("4a4a48"))
			_box(root, Vector3(1.4, 0.06, 1.0), Vector3(0, 0.03, 1.0), Color("2f4a5e"))
		"den":
			_box(root, Vector3(0.6, 7.0, 0.6), Vector3(0, 3.5, 0), Color("3a3028"))
			_box(root, Vector3(2.6, 0.25, 0.25), Vector3(1.0, 5.6, 0), Color("3a3028")).rotation.z = 0.5
			_box(root, Vector3(2.0, 0.22, 0.22), Vector3(-0.8, 4.4, 0), Color("3a3028")).rotation.z = -0.6
			_box(root, Vector3(1.4, 0.7, 0.2), Vector3(0, 0.35, 0.45), Color("120e0c"))
			for i in 3:
				_box(root, Vector3(0.5, 0.08, 0.1), Vector3(-0.8 + 0.6 * i, 0.04, 1.2), Color("d8d0c0")).rotation.y = i
		"hermit":
			_box(root, Vector3(1.8, 1.6, 1.6), Vector3(0, 0.8, -1.4), Color("6b4a2b"))
			_box(root, Vector3(0.4, 0.25, 0.4), Vector3(0, 0.12, 0.6), Color("ff8a30"))
			for i in 5:
				var puff := _box(spin, Vector3(0.7 + 0.25 * i, 0.6, 0.7 + 0.25 * i), Vector3(0.15 * sin(i * 1.7), 1.2 + 1.5 * i, 0.6), Color(0.75, 0.75, 0.75, 0.45 - 0.07 * i))
				puff.rotation.y = i * 0.6
			var fire := OmniLight3D.new()
			fire.light_color = Color("ff9a4a")
			fire.light_energy = 1.6 if night else 0.6
			fire.omni_range = 8.0
			fire.position = Vector3(0, 1.0, 0.6)
			root.add_child(fire)
		"vantage":
			_box(root, Vector3(3.0, 5.5, 3.0), Vector3(0, 2.75, -1.0), Color("6a6660"))
			_box(root, Vector3(2.0, 1.2, 2.0), Vector3(0.4, 6.1, -1.2), Color("7a766e"))
		"camp":
			_box(root, Vector3(0.15, 5.0, 0.15), Vector3(0, 2.5, 0), Color("6b4a2b"))
			_box(spin, Vector3(1.3, 0.75, 0.05), Vector3(0.7, 4.5, 0), Color("a3262a"))
			_box(root, Vector3(2.2, 0.5, 1.6), Vector3(1.4, 0.25, 1.0), Color("b8b0a0")).rotation.z = 0.25
		"ruin":
			_box(root, Vector3(2.4, 6.0, 2.4), Vector3(0, 3.0, -1.2), Color("7a7468"))
			_box(root, Vector3(1.2, 1.4, 1.2), Vector3(0.6, 6.7, -0.6), Color("7a7468"))
			_box(root, Vector3(0.8, 0.5, 0.8), Vector3(1.6, 0.25, 0.4), Color("7a7468"))
		"prowlers":
			var bed := _box(root, Vector3(1.8, 0.9, 3.0), Vector3(0, 1.0, -1.2), Color("6b4a2b"))
			bed.rotation.z = 1.35
			for s: float in [-1.0, 1.0]:
				var wheel := _box(root, Vector3(0.15, 1.4, 1.4), Vector3(1.0, 2.0, -1.2 + 1.1 * s), Color("4a3828"))
				wheel.rotation.x = 0.785
			_box(root, Vector3(0.6, 2.6, 0.12), Vector3(0, 1.4, 0.6), Color("4a3828")).rotation.x = 0.3  # the shaft, up in the air
			_box(root, Vector3(1.5, 0.45, 0.7), Vector3(-1.2, 0.22, 1.2), Color("6a4a3a"))  # the mule
			for i in 4:
				_box(root, Vector3(0.08, 0.4, 0.08), Vector3(-1.6 + 0.25 * i, 0.5, 1.2), Color("d8d0c0")).rotation.z = 0.3
		"wayfarers":
			_box(root, Vector3(0.14, 6.0, 0.14), Vector3(0, 3.0, 0), Color("6b4a2b"))
			_box(root, Vector3(1.5, 0.1, 0.1), Vector3(0.0, 5.8, 0), Color("6b4a2b"))
			_box(spin, Vector3(1.3, 2.0, 0.05), Vector3(0, 4.7, 0), Color("2f5a8a"))
			_box(spin, Vector3(0.5, 0.5, 0.06), Vector3(0, 4.9, 0), Color("e8d070"))
			_box(root, Vector3(1.6, 0.5, 1.0), Vector3(1.6, 0.25, 0.4), Color("8a7a5a"))  # their bundles
		"bandits":
			for x: float in [-1.0, 1.0]:
				for z: float in [-1.0, 1.0]:
					_box(root, Vector3(0.2, 4.4, 0.2), Vector3(1.0 * x, 2.2, -1.5 + 1.0 * z), Color("5a4030"))
			_box(root, Vector3(2.6, 0.15, 2.6), Vector3(0, 4.4, -1.5), Color("6b4a2b"))
			_box(root, Vector3(2.6, 0.7, 0.1), Vector3(0, 4.85, -0.25), Color("6b4a2b"))
			_box(root, Vector3(0.1, 3.0, 0.4), Vector3(1.3, 1.9, -0.2), Color("6b4a2b")).rotation.x = -0.3  # the ladder
			_box(root, Vector3(0.9, 0.2, 0.9), Vector3(0.0, 0.1, 1.4), Color("2a2420"))  # a fire pit
			_box(root, Vector3(0.7, 0.12, 1.8), Vector3(-1.8, 0.06, 1.0), Color("7a6a50"))
		"mound":
			_box(root, Vector3(3.2, 0.9, 6.0), Vector3(0, 0.3, -1.6), Color("5a6a3a"))
			_box(root, Vector3(2.2, 0.6, 4.6), Vector3(0, 0.8, -1.6), Color("62723f"))
			var stone := _box(root, Vector3(0.9, 3.8, 0.4), Vector3(0.3, 2.0, 1.2), Color("8a867c"))
			stone.rotation.z = -0.28
	if night and kind == "shrine":
		var glow := OmniLight3D.new()
		glow.light_color = Color("c8d0ff")
		glow.light_energy = 0.8
		glow.omni_range = 6.0
		glow.position = Vector3(0, 1.6, 0.5)
		root.add_child(glow)
	return root


static func _box(parent: Node3D, size: Vector3, at: Vector3, color: Color) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.position = at
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.95
	if color.a < 1.0:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.material_override = mat
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if color.a < 1.0 else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	parent.add_child(mesh)
	return mesh
