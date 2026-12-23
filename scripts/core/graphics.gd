class_name Graphics
extends RefCounted
## How the world is lit and graded. Plain is the light, quick look the game has always had.
## Atmospheric adds volumetric fog that torches glow through, bounced light, soft shadows, a cold
## filmic grade and a vignette. Cinematic adds real-time global illumination on top, so torchlight
## spills off the stone. The choice is the player's, kept between games.

enum Preset { PLAIN, ATMOSPHERIC, CINEMATIC }

const NAMES := ["Plain", "Atmospheric", "Cinematic"]
const TEXT := [
	"The quick look: plain fog and torches. Kindest to older machines.",
	"Fog the torches glow through, light bouncing off nearby stone, soft shadows and a cold, dim grade.",
	"Atmospheric, with light that spills across whole rooms. Needs a strong graphics card.",
]
const PATH := "user://graphics.json"

## Indoors and out, how thick the lit fog is.
const FOG_INDOORS := 0.045
const FOG_OUTDOORS := 0.012
## The Bloom's breath: the fog glows this colour as Tension climbs.
const BLOOM_GLOW := Color("3a1450")
## How soft a light's shadows are, by its size in metres.
const SOFT_LIGHT := 0.12

static var preset := Preset.PLAIN
static var _loaded := false


static func current() -> int:
	_load()
	return preset


static func fancy() -> bool:
	return current() != Preset.PLAIN


static func label() -> String:
	return NAMES[current()]


static func choose(to: int) -> void:
	preset = clampi(to, 0, NAMES.size() - 1) as Preset
	_loaded = true
	var file := FileAccess.open(PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify({"preset": NAMES[preset]}))


static func _load() -> void:
	if _loaded:
		return
	_loaded = true
	if not FileAccess.file_exists(PATH):
		return
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if data is Dictionary:
		preset = maxi(0, NAMES.find(str((data as Dictionary).get("preset", "Plain")))) as Preset


## Light and grade a level's air. Plain leaves what the level set; the others build on it.
static func dress(env: Environment, outdoors: bool) -> void:
	var on := fancy()
	env.volumetric_fog_enabled = on
	env.ssil_enabled = on
	env.adjustment_enabled = on
	env.sdfgi_enabled = current() == Preset.CINEMATIC and not outdoors
	env.tonemap_mode = Environment.TONE_MAPPER_ACES if on else Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.15 if on else 1.0
	env.tonemap_white = 6.0 if on else 1.0
	env.ssao_intensity = 2.6 if on else 2.0
	env.ssao_radius = 1.4 if on else 1.0
	env.glow_intensity = 0.8 if on else 0.5
	env.glow_bloom = 0.04 if on else 0.0
	env.glow_hdr_threshold = 0.9 if on else 1.0
	var soft := RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM if on else RenderingServer.SHADOW_QUALITY_SOFT_LOW
	RenderingServer.positional_soft_shadow_filter_set_quality(soft)
	RenderingServer.directional_soft_shadow_filter_set_quality(soft)
	if not on:
		return
	# Lit fog: torches wear halos, and the dark past them is a wall rather than a void.
	env.volumetric_fog_density = FOG_OUTDOORS if outdoors else FOG_INDOORS
	env.volumetric_fog_albedo = Color(0.78, 0.8, 0.86)
	env.volumetric_fog_anisotropy = 0.45
	env.volumetric_fog_length = 48.0 if outdoors else 32.0
	env.volumetric_fog_detail_spread = 2.0
	env.volumetric_fog_ambient_inject = 0.2
	env.volumetric_fog_sky_affect = 0.3 if outdoors else 0.0
	# The plain fog keeps the far dark, thinner, so the two together aren't soup.
	env.fog_density *= 0.6
	env.ssil_radius = 5.0
	env.ssil_intensity = 1.2
	if env.sdfgi_enabled:
		env.sdfgi_use_occlusion = true
		env.sdfgi_cascades = 4
		env.sdfgi_min_cell_size = 0.2
		env.sdfgi_energy = 1.0
		env.sdfgi_bounce_feedback = 0.4
	# Cold and drained: colour lives in the fire and the Bloom.
	env.adjustment_brightness = 1.0
	env.adjustment_contrast = 1.12
	env.adjustment_saturation = 0.78


## The Bloom thickens the air as Tension climbs; lit fog glows with it.
static func bloom_air(env: Environment, tension: float) -> void:
	env.fog_light_color = Color("0b0c0f").lerp(Color("2a1238"), tension / 100.0)
	env.fog_density = (0.035 + tension * 0.0004) * (0.6 if fancy() else 1.0)
	if env.volumetric_fog_enabled:
		env.volumetric_fog_emission = Color.BLACK.lerp(BLOOM_GLOW, tension / 100.0)
		env.volumetric_fog_emission_energy = 0.12 * tension / 100.0
		env.volumetric_fog_density = FOG_INDOORS * (1.0 + tension / 200.0)


## A fire or lantern: soft-edged shadows when the look allows it.
static func dress_light(light: Light3D) -> void:
	light.light_size = SOFT_LIGHT if fancy() else 0.0
	light.light_volumetric_fog_energy = 1.4 if fancy() else 1.0


## Sparks lifting off a fire. They only fly with the fancier looks; `restyle` turns them on and off.
static func embers(fire: Node3D, at: Vector3, amount := 10, spread := 0.08) -> GPUParticles3D:
	var sparks := GPUParticles3D.new()
	sparks.name = "Embers"
	sparks.add_to_group("embers")
	sparks.position = at
	sparks.amount = amount
	sparks.lifetime = 1.6
	sparks.randomness = 0.6
	sparks.visibility_aabb = AABB(Vector3(-1, -0.5, -1), Vector3(2, 3.5, 2))
	var process := ParticleProcessMaterial.new()
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	process.emission_sphere_radius = spread
	process.direction = Vector3.UP
	process.spread = 25.0
	process.initial_velocity_min = 0.4
	process.initial_velocity_max = 1.1
	process.gravity = Vector3(0, 0.25, 0)
	process.turbulence_enabled = true
	process.turbulence_noise_strength = 0.6
	process.scale_min = 0.5
	process.scale_max = 1.0
	var fade := Gradient.new()
	fade.colors = PackedColorArray([Color(1, 0.75, 0.35, 1), Color(1, 0.35, 0.08, 0)])
	var ramp := GradientTexture1D.new()
	ramp.gradient = fade
	process.color_ramp = ramp
	sparks.process_material = process
	var mote := QuadMesh.new()
	mote.size = Vector2(0.025, 0.025)
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	glow.vertex_color_use_as_albedo = true
	glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	glow.albedo_color = Color(2.5, 1.4, 0.6)
	mote.material = glow
	sparks.draw_pass_1 = mote
	sparks.emitting = fancy()
	sparks.visible = fancy()
	fire.add_child(sparks)
	return sparks


## Vignette and grain over the world, under the HUD and menus.
static func grade() -> CanvasLayer:
	var layer := CanvasLayer.new()
	layer.name = "Grade"
	layer.layer = 0
	var rect := ColorRect.new()
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shader := Shader.new()
	shader.code = GRADE_SHADER
	var material := ShaderMaterial.new()
	material.shader = shader
	rect.material = material
	layer.add_child(rect)
	return layer


const GRADE_SHADER := """
shader_type canvas_item;
uniform float vignette = 0.55;
uniform float grain = 0.035;

void fragment() {
	vec2 at = (SCREEN_UV - 0.5) * vec2(1.0, 0.82);
	float dark = vignette * smoothstep(0.32, 0.78, length(at));
	float noise = fract(sin(dot(FRAGCOORD.xy + fract(TIME * 7.0) * 113.0, vec2(12.9898, 78.233))) * 43758.5453);
	float a = clamp(dark + grain, 0.0, 1.0);
	COLOR = vec4(vec3(noise) * grain / max(a, 0.001), a);
}
"""
