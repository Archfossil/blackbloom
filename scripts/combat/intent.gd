class_name Intent
extends RefCounted
## What a fighter WANTS to do this tick. Players, partner AI and denizens all drive
## fighters through this and nothing else. For co-op, this is what goes over the network.

var move := Vector3.ZERO   ## world space, length 0-1
var face := Vector3.ZERO   ## world direction to look at when not locked on
var aim := Vector3.INF     ## world point under the crosshair when not locked on
var guard := -1            ## Dir, or -1 for no change
var light := false
var heavy := false
var special := -1          ## 0 = X, 1 = Y
var ability := -1          ## 0-7
var cantrip := -1          ## load this cantrip (its index in Fighter.cantrips) onto Y
var dodge := false
var sprint := false
var crouch := false
var shield := false        ## held: the shield is up. A stance, like crouch: set it every tick


func clear() -> void:
	move = Vector3.ZERO
	face = Vector3.ZERO
	aim = Vector3.INF
	guard = -1
	light = false
	heavy = false
	special = -1
	ability = -1
	cantrip = -1
	dodge = false
	sprint = false
	# crouch is a stance, not a press: whoever drives the fighter sets it explicitly.
