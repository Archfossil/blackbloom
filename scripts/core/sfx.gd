extends Node
## Placeholder audio, synthesised at startup so the repo needs no sound files.
## To replace one: drop a file in and assign it in _ready, e.g. _streams["hit"] = load("res://...").

const RATE := 22050

var _streams := {}


func _ready() -> void:
	_streams["swing"] = _make(0.16, func(t: float, n: float) -> float: return n * sin(PI * t / 0.16) * 0.35)
	_streams["hit"] = _make(0.2, func(t: float, n: float) -> float: return (n * 0.5 + sin(TAU * 85.0 * t)) * exp(-t * 22.0))
	_streams["swing_heavy"] = _make(0.26, func(t: float, n: float) -> float: return n * sin(PI * t / 0.26) * 0.45 * (0.6 + 0.4 * sin(TAU * 9.0 * t)))
	_streams["heavy"] = _make(0.32, func(t: float, n: float) -> float: return (n * 0.55 * exp(-t * 30.0) + sin(TAU * 52.0 * t) * exp(-t * 11.0) + sin(TAU * 110.0 * t) * 0.4 * exp(-t * 18.0)) * 0.9)
	_streams["block"] = _make(0.35, func(t: float, n: float) -> float: return (sin(TAU * 1250.0 * t) + sin(TAU * 1873.0 * t) * 0.6 + n * 0.4) * exp(-t * 16.0) * 0.45)
	_streams["parry"] = _make(0.7, func(t: float, n: float) -> float: return (sin(TAU * 1760.0 * t) + sin(TAU * 2637.0 * t) * 0.7 + n * 0.2) * exp(-t * 7.0) * 0.5)
	_streams["alarm"] = _make(1.2, func(t: float, _n: float) -> float: return (sin(TAU * 146.0 * t) + sin(TAU * 220.0 * t) * 0.5) * exp(-t * 2.5) * 0.7)
	_streams["learn"] = _make(0.6, func(t: float, _n: float) -> float: return (sin(TAU * 523.0 * t) + sin(TAU * 784.0 * t)) * exp(-t * 5.0) * 0.3)
	_streams["coin"] = _make(0.25, func(t: float, _n: float) -> float: return sin(TAU * (1400.0 if t < 0.06 else 1900.0) * t) * exp(-t * 14.0) * 0.4)
	_streams["door"] = _make(0.9, func(t: float, n: float) -> float: return (n * 0.6 + sin(TAU * 55.0 * t) * 0.5) * minf(t * 8.0, 1.0) * exp(-t * 3.0) * 0.5)
	_streams["tick"] = _make(0.04, func(t: float, _n: float) -> float: return sin(TAU * 900.0 * t) * exp(-t * 90.0) * 0.3)


func play(id: String, at: Node3D = null, volume_db := -8.0) -> void:
	if Net.is_host():
		Net.sound(id, at, volume_db)
	if not _streams.has(id) or DisplayServer.get_name() == "headless":
		return
	var player: Node
	if at and at.is_inside_tree():
		var p := AudioStreamPlayer3D.new()
		p.unit_size = 6.0
		p.max_distance = 35.0
		player = p
		get_tree().current_scene.add_child(p)
		p.global_position = at.global_position + Vector3.UP
	else:
		player = AudioStreamPlayer.new()
		add_child(player)
	player.stream = _streams[id]
	player.volume_db = volume_db
	player.pitch_scale = randf_range(0.93, 1.07)
	player.finished.connect(player.queue_free)
	player.play()


func _make(seconds: float, wave: Callable) -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var bytes := PackedByteArray()
	var count := int(seconds * RATE)
	bytes.resize(count * 2)
	for i in count:
		var sample: float = wave.call(float(i) / RATE, rng.randf_range(-1.0, 1.0))
		bytes.encode_s16(i * 2, int(clampf(sample, -1.0, 1.0) * 32000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = bytes
	return stream
