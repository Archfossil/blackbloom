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
var special_name := ""


static func from_weapon(weapon: Dictionary, p_dir: int, p_heavy: bool) -> Attack:
	var a := Attack.new()
	var base: Dictionary = weapon.heavy if p_heavy else weapon.light
	var mod := Weapons.mod_for(weapon, p_dir)
	a.dir = p_dir
	a.heavy = p_heavy
	a.damage = base.damage * mod.damage
	a.windup = base.windup * mod.windup
	a.recover = base.recover
	a.reach = weapon.reach * mod.reach
	a.arc = mod.arc
	a.max_targets = mod.targets
	a.wide = mod.wide
	a.stagger = 0.7 if p_heavy else 0.38
	if p_heavy and p_dir == Dir.LOW and not a.wide:
		a.max_targets = 2  # a full thrust runs through the first body
	return a


static func from_special(spec: Dictionary, dir_now: int) -> Attack:
	var a := Attack.new()
	a.heavy = true
	a.dir = spec.get("dir", dir_now)
	a.special_name = spec.get("name", "")
	for key: String in ["damage", "windup", "recover", "reach", "arc", "max_targets", "unblockable", "stagger", "armored", "drive", "ambush"]:
		if spec.has(key):
			a.set(key, spec[key])
	return a
