class_name EstateLevel
extends TownLevel
## The party's Estate (scripts/data/estate.gd), a short ride from its town: the house, bigger with each
## size, and a building on each plot that's been built, in plain shapes with their names over the door.
## Marks, through landmark_requested as in town: "estate_hall" (the Steward and the Treasury),
## "estate_terms" (a Term at home), "estate_leave" (back to town), and at the buildings that do
## something you walk up to: "estate_vault", "estate_granary", "estate_herbs", "wainwright" and
## "wagons" at the Stables & Yard, "train" at the Training Yard or the Library.

## The house by size: [width, depth, height].
const HOUSE := [[6.0, 4.0, 3.2], [8.0, 5.0, 4.2], [10.0, 5.5, 5.4], [11.0, 6.0, 7.0], [12.0, 6.0, 8.5]]
const PLOTS := 10
## A building's [width (along the lane), depth, height, wall colour, roof colour].
const LOOK := {
	"granary": [3.4, 3.4, 3.6, Color("8a6a44"), Color("6a5030")],
	"herb_garden": [3.6, 4.0, 0.5, Color("4f7a3a"), Color("4f7a3a")],
	"watchtower": [2.2, 2.2, 7.0, Color("8a8478"), Color("4a3a2a")],
	"vault": [2.8, 2.8, 2.4, Color("5a5e62"), Color("3a3e42")],
	"stables": [3.6, 5.0, 3.0, Color("7a5a3a"), Color("8a7444")],
	"training_yard": [3.8, 4.6, 1.1, Color("7a5a3a"), Color("7a5a3a")],
	"barracks": [3.6, 5.6, 3.2, Color("7a7468"), Color("4a3a2a")],
	"bank": [3.2, 3.6, 3.6, Color("c9c2b4"), Color("26262a")],
	"market_hall": [3.8, 6.0, 3.8, Color("a8977a"), Color("8a4a3a")],
	"forge": [3.2, 3.8, 3.0, Color("5a5048"), Color("26262a")],
	"library": [3.4, 4.6, 4.2, Color("d8d0c0"), Color("4f6a8a")],
	"abbey": [3.6, 5.6, 4.6, Color("d8d0c0"), Color("8a7444")],
	"atlas_guild": [3.4, 4.4, 4.0, Color("a8977a"), Color("4f8a6a")],
}
## The marks a working building puts at its door: [what, words].
const DOORS := {
	"vault": [["estate_vault", "Hold to open the Vault"]],
	"granary": [["estate_granary", "Hold to see what the Granary has put by"]],
	"herb_garden": [["estate_herbs", "Hold to see what's grown in the Herb Garden"]],
	"stables": [["wainwright", "Hold to see your own wainwright"], ["wagons", "Hold to look over the yard's wagons"]],
	"training_yard": [["train", "Hold to train in the yard"]],
	"library": [["train", "Hold to study and train in the Library"]],
}


static func open_estate() -> EstateLevel:
	var level := EstateLevel.new()
	level.town = String(Run.estate.town)
	level.setup({"id": 0, "kind": "town", "name": Estate.title(Run.estate), "seed": hash([Run.seed_value, "estate"]), "chain": 1,
		"threat": 0, "race": "", "shrine": false, "omens": [], "boons": []})
	return level


func _tile() -> String:
	return "estate"


func _spawn_props() -> void:
	var node: MapTile = tiles[0].node
	var e := Run.estate
	var size: Array = HOUSE[int(e.tier)]
	_building(node.spot("Hall"), size[0], size[1], size[2], Color("a8977a"), Color("6a5030"), Estate.size(e).name)
	_mark("Hall", "estate_hall", "Hold to see the Steward about the Estate")
	_mark("Hall", "estate_terms", "Hold to spend a Term at home (%d days)" % Lifestyles.DAYS, false, Vector3(3.0, 0, 0.4))
	_mark("Gate", "estate_leave", "Hold to ride back into %s" % town)
	var work := Estate.working(e)
	var marked: Array[String] = []
	var ids := Estate.built(e)
	for i in mini(ids.size(), PLOTS):
		var id := ids[i]
		var look: Array = LOOK[id]
		var plot := "Plot%d" % (i + 1)
		var name: String = Estate.BUILDINGS[id].name + ("" if id in work else " (too few hands)")
		_building(node.spot(plot), look[0], look[1], look[2], look[3], look[4], name)
		if not id in work:
			continue
		var shift := 0.0
		for door: Array in DOORS.get(id, []):
			if door[0] in marked:
				continue  # one training mark is enough
			marked.append(door[0])
			_mark(plot, door[0], door[1], false, Vector3(shift, 0, 0))
			shift += 2.4
	# Retainers about the yard: a figure for every few of them.
	var coats: Array = []
	for i in clampi(int(e.retainers) / 3 + 1, 1, 5):
		coats.append([Color("7a5a3a"), Color("5a6a4a"), Color("8a7a9a"), Color("6a5a48"), Color("a06a3a")][i])
	_folk(node.spot("Folk"), coats)


## A plain building on a spot: it stands along the spot's +Z, its door at the spot. A flat one (the
## garden, the yard) is a fenced bed instead. Its name hangs over the door.
func _building(at: Transform3D, width: float, depth: float, height: float, walls: Color, roof: Color, label: String) -> void:
	var holder := Node3D.new()
	add_child(holder)
	holder.global_transform = at
	var body := CSGBox3D.new()
	body.use_collision = height > 1.5
	body.size = Vector3(width, height, depth)
	body.position = Vector3(0, height * 0.5, 0.8 + depth * 0.5)
	body.material = _plain(walls)
	holder.add_child(body)
	if height > 1.5:
		var top := CSGBox3D.new()
		top.size = Vector3(width + 0.5, 0.35, depth + 0.5)
		top.position = Vector3(0, height + 0.17, 0.8 + depth * 0.5)
		top.material = _plain(roof)
		holder.add_child(top)
		var door := CSGBox3D.new()
		door.size = Vector3(1.2, 2.1, 0.08)
		door.position = Vector3(0, 1.05, 0.78)
		door.material = _plain(Color("4a3226"))
		holder.add_child(door)
	var sign := Label3D.new()
	sign.text = label
	sign.font_size = 56
	sign.pixel_size = 0.004
	sign.outline_size = 10
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sign.position = Vector3(0, minf(height, 3.0) + 0.6, 0.7)
	holder.add_child(sign)


## The blueprint changed: what stands on the land is put up again (the 3D land comes with the grid's next step).
func redraw_land() -> void:
	pass


func _plain(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	return m


func _announce() -> void:
	var named := Estate.title(Run.estate)
	Events.say(named.left(1).to_upper() + named.substr(1), Color("d9cfc0"))


func banner() -> String:
	return "Your Estate"


func objective() -> String:
	return "Your land. The Steward is at the house; the gate goes back to %s." % town


func air() -> String:
	return "town"


## Back to town, not out on the road.
func travel_on() -> void:
	landmark_requested.emit("estate_leave", player.fighter if player else null)


## A rival's champion: a duel in the lane, as in the Arena's ring (TownLevel.start_bout), the others
## watching from further down. It ends in landmark "bout_won" or "bout_lost".
func start_bout(hero: Fighter) -> Pack:
	var node: MapTile = tiles[0].node
	var at := func(local: Vector3) -> Vector3: return _ground(node.global_transform * local)
	hero.global_position = at.call(Vector3(0, 0, 8.0))
	for other in heroes:
		if other != hero and other.is_up():
			other.global_position = at.call(Vector3(_rng.randf_range(-1.2, 1.2), 0, _rng.randf_range(12.0, 13.5)))
	var ids: Array[String] = ["pit_fighter"]
	bout = _make_pack("arena", ids, [at.call(Vector3(0, 0, 3.0))])
	bout.bout = true
	bout_hero = hero
	bout.begin_duel(hero)
	Events.say("The neighbour's champion steps into the lane. %s draws." % hero.display_name, Color("d8b65a"))
	return bout
