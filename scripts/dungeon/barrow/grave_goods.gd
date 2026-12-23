class_name GraveGoods
extends Interactable
## A place with named Treasure in it.

## [[name, type, quality]]
var treasures: Array = []
## Gear lying with it: Items.gear() dicts, a masterwork piece now and then.
var gear: Array[Dictionary] = []
var words := "Hold to search"
## Called when somebody starts taking things. Not everyone here is as dead as they look.
var disturbed := Callable()
var sealed := false              ## behind something: there, but out of reach

var _pile: Array[MeshInstance3D] = []


func _build() -> void:
	hold_seconds = 2.0
	for i in 5:
		_pile.append(block(Vector3(0.14, 0.05, 0.14), Vector3(0.16 * (i - 2), 0.03 + 0.05 * (i % 2), 0.1 * (i % 3)), Color("b08d3e"), 0.15))


func can_use(hero: Fighter) -> bool:
	return not sealed and super(hero)


func prompt_for(_hero: Fighter) -> String:
	return words


func use(hero: Fighter) -> void:
	restore_used()
	for treasure: Array in treasures:
		Events.item_found.emit(Items.treasure(treasure), hero, global_position)
	for item: Dictionary in gear:
		Events.item_found.emit(item, hero, global_position)
	Events.noise.emit(global_position, 5.0, null)
	if disturbed.is_valid():
		disturbed.call()


func restore_used() -> void:
	enabled = false
	for coin in _pile:
		coin.visible = false
