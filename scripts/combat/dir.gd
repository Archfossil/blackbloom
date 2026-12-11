class_name Dir
## The four combat directions, always named from the fighter's OWN point of view.
## LEFT means "my weapon is on my left". The person facing me blocks that on THEIR right.

enum { TOP, RIGHT, LOW, LEFT }

const ALL: Array[int] = [TOP, RIGHT, LOW, LEFT]
const NAME: Array[String] = ["High", "Right", "Low", "Left"]


## The guard a facing opponent needs to stop an attack from `dir`.
static func mirror(dir: int) -> int:
	match dir:
		LEFT: return RIGHT
		RIGHT: return LEFT
		_: return dir


## Stick or mouse vector (y down) to a direction, or -1 if too small.
static func from_vector(v: Vector2, deadzone := 0.45) -> int:
	if v.length() < deadzone:
		return -1
	if absf(v.x) > absf(v.y):
		return RIGHT if v.x > 0.0 else LEFT
	return LOW if v.y > 0.0 else TOP


## Unit vector on screen (y down) for drawing indicators.
static func to_screen(dir: int) -> Vector2:
	match dir:
		TOP: return Vector2.UP
		RIGHT: return Vector2.RIGHT
		LOW: return Vector2.DOWN
		_: return Vector2.LEFT
