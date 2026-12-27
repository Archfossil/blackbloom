class_name MineWork
## Shared bits for the Deep Workings' set pieces (OreVein, TrappedMiners, MineCart, LiftCage, RottenTimbers).


## Is this hero Trained in the skill? Followers and beasts have no sheet, and aren't.
static func trained(hero: Fighter, skill: String) -> bool:
	if hero == null or not hero.data.has("sheet"):
		return false
	return CharacterSheet.from_dict(hero.data.sheet).trained(skill)
