class_name Attack
extends RefCounted
## One swing in progress.

var dir := Dir.TOP
var heavy := false
var damage := 10.0
var windup := 0.5
var recover := 0.4
var reach := 2.0
var arc := 60.0          ## full cone width in degrees
var max_targets := 1
var wide := false        ## can clang off nearby walls
var unblockable := false
var stagger := 0.35
var armored := false     ## hits don't interrupt the wind-up
var drive := 2.6         ## how fast the attacker steps in
var ambush := false      ## extra damage to unaware or staggered victims
var knockback := 0.0
var special_name := ""
var sure := false        ## can't be parried (Sure Strike)
var seeking := false     ## seeks its mark: no dodging it (Arcane Darts)
var feat := ""           ## the Fighter Feat this blow is, for what it does on a hit
var type := ""            ## damage type, from the tabletop's fourteen. "" is nothing in particular.
## Ranged attacks release a projectile instead of swinging. See Projectile for the keys.
var ranged := false
var shot := {}


## hand: Fighter.hand, whose profile (when a catalogue weapon is held) sets each direction's weight and type.
static func from_weapon(weapon: Dictionary, p_dir: int, p_heavy: bool, hand := {}) -> Attack:
	var a := Attack.new()
	var base: Dictionary = weapon.heavy if p_heavy else weapon.light
	var mod := Weapons.mod_for(weapon, p_dir)
	var blow := Weapons.swing(weapon, hand, p_dir, p_heavy)
	a.dir = p_dir
	a.heavy = p_heavy
	a.damage = blow.damage
	a.windup = base.windup * mod.windup
	a.recover = base.recover
	a.reach = weapon.reach * mod.reach
	a.arc = mod.arc
	a.max_targets = mod.targets
	a.wide = mod.wide
	a.type = blow.type
	a.stagger = 0.7 if p_heavy else 0.38
	if p_heavy and p_dir == Dir.LOW and not a.wide:
		a.max_targets = 2  # a full thrust runs through the first body
	return a


static func from_shot(weapon: Dictionary, p_dir: int, p_heavy: bool) -> Attack:
	var a := Attack.new()
	var mode: Dictionary = weapon.ranged
	var base: Dictionary = mode.heavy if p_heavy else mode.light
	var kind: Dictionary = mode.dirs[p_dir]
	a.ranged = true
	a.dir = p_dir
	a.heavy = p_heavy
	a.damage = base.damage * float(kind.get("damage", 1.0))
	a.windup = base.windup * float(kind.get("windup", 1.0))
	a.recover = base.recover
	a.reach = mode.range
	a.unblockable = not mode.blockable
	a.type = kind.get("type", "Pierce")
	a.stagger = (0.5 if p_heavy else 0.25) + float(kind.get("stagger", 0.0))
	a.shot = {"speed": mode.speed, "range": mode.range, "noise": mode.noise, "color": kind.color,
		"effects": kind.get("effects", {}), "chain": kind.get("chain", 0)}
	return a


static func from_special(spec: Dictionary, dir_now: int) -> Attack:
	var a := Attack.new()
	a.heavy = true
	a.dir = spec.get("dir", dir_now)
	a.special_name = spec.get("name", "")
	for key: String in ["damage", "windup", "recover", "reach", "arc", "max_targets", "unblockable", "stagger", "armored", "drive", "ambush", "knockback", "ranged", "shot", "type", "sure"]:
		if spec.has(key):
			a.set(key, spec[key])
	return a
