extends Node
## Global signal bus. Systems talk through here so UI never reaches into gameplay code.

@warning_ignore_start("unused_signal")
signal toast(text: String, color: Color)
## Anything audible. Denizens listen to this.
signal noise(position: Vector3, radius: float, source: Node3D)
signal hit_resolved(attacker: Node3D, victim: Node3D, result: int, position: Vector3)
## Health a blow took off, after armour and wards: the numbers a hero sees rise off their own hits.
signal damage_dealt(attacker: Node3D, victim: Node3D, amount: float, heavy: bool)
## A class feature did something worth a word over the victim's head.
signal feature_used(user: Node3D, victim: Node3D, text: String, color: Color)
signal fighter_downed(fighter: Node3D)
signal fighter_died(fighter: Node3D)
signal pack_challenged(pack: RefCounted)
signal pack_alerted(pack: RefCounted)
signal pack_resolved(pack: RefCounted, how: String)
signal words_learned(race: String, words: Array)
## Mana dice rolled for a cast (Spells.spend), or burned. roll: {what, rolls, sides, total, soured,
## corrupt, ready, burns}: the faces, how many turned Corrupt, Corrupt and Ready after, and what each
## Mana Burn did (tabletop points).
signal mana_rolled(caster: Node3D, roll: Dictionary)
signal hit_dice_rolled(hero: Node3D, roll: Dictionary)  ## HitDice.short_rest: the dice at the top of the screen
## item: see Items. The level finds it a pack, or leaves it on the floor.
signal item_found(item: Dictionary, finder: Node3D, at: Vector3)
@warning_ignore_restore("unused_signal")


func _ready() -> void:
	hit_resolved.connect(Feel.on_hit)  # how every blow lands, wherever it's fought


func say(text: String, color := Color("d9cfc0")) -> void:
	toast.emit(text, color)
