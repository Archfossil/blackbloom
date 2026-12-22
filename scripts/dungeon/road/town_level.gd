class_name TownLevel
extends JourneyLevel
## A town to walk about in: Harrow's Ford, so far. Every place is a RoadMark that asks main.gd
## through landmark_requested, as on the road: "steward" at the inn, "outfitter", "healer",
## "market", "hall:<faction>", "tavern", and "leave" at the road out.
## The dead aren't here: they lie in the healer's back room until they're raised.

const TOWN_TILES := "res://scenes/tiles/town/"
## Faction halls, by the tile's spot names.
const HALLS := {"Hearthroot": "hearthroot_granges", "Saltway": "saltway_company"}
const TILE := {"Harrow's Ford": "harrows_ford", "Thornwick": "thornwick"}

## Where the town is: "Harrow's Ford".
var town := ""


static func open_town(p_town: String) -> TownLevel:
	var level := TownLevel.new()
	level.town = p_town
	level.setup({"id": 0, "kind": "town", "name": p_town, "seed": hash([Run.seed_value, p_town]), "chain": 1, "threat": 0,
		"race": "", "shrine": false, "omens": [], "boons": []})
	return level


func hour() -> Journey.Hour:
	return Journey.Hour.DAY


func _tiles_path() -> String:
	return TOWN_TILES


func _tile() -> String:
	return TILE[town]


func _spawn_props() -> void:
	var spot := func(id: String) -> Transform3D: return tiles[0].node.spot(id)
	var wagon := CaravanWagon.new()
	add_child(wagon)
	wagon.global_transform = spot.call("Wagon")
	_mark("Wagon", "leave", "Hold to set out, %s" % Run.CONTRACTS[Run.contract].way)
	_mark("Inn", "steward", "Hold to see %s at the inn" % Run.CONTRACTS[Run.contract].client_name)
	_mark("Inn", "train", "Hold to train in the inn's back yard", false, Vector3(2.4, 0, 0.6))
	_mark("Outfitter", "outfitter", "Hold to buy light, supplies and gear")
	_mark("Healer", "healer", "Hold to see the healer")
	_mark("Market", "market", "Hold to sell at the market stall")
	for id: String in HALLS:
		_mark(id, "hall:" + HALLS[id], "Hold to visit %s" % Factions.display_name(HALLS[id]))
	_mark("Tavern", "tavern", "Hold to go into the tavern")
	if tiles[0].node.has_node("Workshops"):
		_mark("Workshops", "workshops", "Hold to look in at the Workshops")
	_folk(spot.call("Folk"), [Color("7a5a3a"), Color("5a6a4a"), Color("8a7a9a")])
	_folk(spot.call("Market") * Transform3D(Basis.IDENTITY, Vector3(0, 0, -1.6)), [Color("a06a3a")])
	_folk(spot.call("Inn") * Transform3D(Basis.IDENTITY, Vector3(0, 0, 1.0)), [Color("3a4a6a")])


func _announce() -> void:
	Events.say(town, Color("d9cfc0"))


func banner() -> String:
	return town


func objective() -> String:
	match Run.job:
		"":
			return "See %s at the inn about %s." % [Run.CONTRACTS[Run.contract].client_name, Run.CONTRACTS[Run.contract].place]
		"taken":
			return "Buy light and supplies, then set out from the wagon."
		"banished", "unfinished":
			return "Report to %s at the inn." % Run.CONTRACTS[Run.contract].client_name
	if not Run.finds.is_empty():
		return "Sell your Treasure at the halls or the market."
	return "Your business here is done. Go to the wagon to end the run."


func _check_secured() -> void:
	pass


func exp_key(_at: Vector3) -> String:
	return ""


## The road north. main.gd decides whether you're ready.
func travel_on() -> void:
	landmark_requested.emit("leave", player.fighter if player else null)
