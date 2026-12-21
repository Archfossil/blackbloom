class_name Boons
## What shrines offer. A boon lasts for the next node you haven't seen yet, and taking it
## gives the dungeon `omen` to spend on that same node (see Omens).

const DATA := {
	"gilded_road": {"name": "Gilded Road", "omen": 1, "text": "Two more chests to find."},
	"soft_tread": {"name": "Soft Tread", "omen": 1, "text": "Your steps carry a third as far."},
	"red_edge": {"name": "Red Edge", "omen": 2, "text": "The whole party's attacks deal 25% more damage."},
	"stone_skin": {"name": "Stone Skin", "omen": 2, "text": "The whole party takes 20% less damage."},
	"mending": {"name": "Mending", "omen": 2, "text": "Start at full health. Each hero who falls gets up again, once."},
}

const CHESTS := 2
const DAMAGE := 1.25
const TOUGHNESS := 0.8
const RISE_AFTER := 2.0           ## seconds a mended hero lies there first
