shader_type spatial;
// Dressed stone in world space, so tiles need no UVs and blocks line up across joins.
// Walls get courses of blocks in a running bond; floors and other flat tops get flagstones.
// Each block has its own shade, worn edges and a little grime; mortar sits back in the joints.
// A hidden door, once found, glows through it (glow, glow_energy).

uniform vec3 base_color : source_color = vec3(0.30, 0.29, 0.29);
uniform vec3 mortar_color : source_color = vec3(0.10, 0.095, 0.09);
uniform vec2 block = vec2(0.95, 0.42);       // a wall block: length and course height, metres
uniform vec2 flag = vec2(1.1, 0.8);          // a flagstone
uniform float mortar = 0.03;                 // half the joint's width, metres
uniform float variation = 0.35;              // how much one block's shade differs from the next
uniform float grime = 0.35;
uniform float bump = 0.6;
uniform vec3 glow : source_color = vec3(0.0);
uniform float glow_energy = 0.0;
uniform bool object_space = false;           // blocks fixed to the mesh, for a thing of stone that moves

varying vec3 world_pos;
varying vec3 world_normal;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), u.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), u.x), u.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		v += a * noise(p);
		p *= 2.03;
		a *= 0.5;
	}
	return v;
}

// Distance to the nearest joint, in metres, and which block this is.
float joints(vec2 p, vec2 size, out vec2 cell) {
	vec2 q = p / size;
	float row = floor(q.y);
	q.x += mod(row, 2.0) * 0.5 + hash(vec2(row, 7.0)) * 0.3;
	cell = floor(q);
	vec2 f = fract(q);
	vec2 d = min(f, 1.0 - f) * size;
	// Rough-hewn: the joint wanders a little.
	return min(d.x, d.y) + (noise(p * 9.0) - 0.5) * 0.02;
}

// How far the face stands out: 0 in the joint, 1 on the block, worn round the edges.
float height(vec2 p, vec2 size) {
	vec2 cell;
	float e = joints(p, size, cell);
	return smoothstep(mortar, mortar + 0.03, e) * (0.85 + 0.15 * fbm(p * 3.0 + cell));
}

void vertex() {
	world_pos = object_space ? VERTEX : (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = object_space ? NORMAL : normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 n = abs(world_normal);
	vec2 p;
	vec2 size;
	vec3 tu;
	vec3 tv;
	if (n.y > 0.6) {
		p = world_pos.xz;
		size = flag;
		tu = vec3(1, 0, 0);
		tv = vec3(0, 0, 1);
	} else if (n.x > n.z) {
		p = world_pos.zy;
		size = block;
		tu = vec3(0, 0, 1);
		tv = vec3(0, 1, 0);
	} else {
		p = world_pos.xy;
		size = block;
		tu = vec3(1, 0, 0);
		tv = vec3(0, 1, 0);
	}
	vec2 cell;
	float e = joints(p, size, cell);
	float face = smoothstep(mortar, mortar + 0.02, e);
	float shade = 1.0 + (hash(cell) - 0.5) * variation;
	// Grime runs down walls in streaks, and lies in patches on floors.
	vec2 g = n.y > 0.6 ? p * 0.8 : vec2(p.x * 1.6, p.y * 0.35);
	float dirt = mix(1.0, 0.55 + 0.6 * fbm(g + cell * 0.37), grime);
	float worn = mix(0.85, 1.0, smoothstep(0.0, 0.08, e));
	// Broad soot and damp across a whole wall, so no two stretches look alike.
	float patch = mix(0.62, 1.12, fbm(world_pos.xz * 0.12 + vec2(world_pos.y * 0.09, 0.0)));
	vec3 stone = base_color * shade * dirt * worn * patch;
	ALBEDO = mix(mortar_color * dirt * patch, stone, face);
	ROUGHNESS = mix(1.0, 0.86 + 0.1 * fbm(p * 5.0), face);
	// Light catches the blocks' edges: bend the normal along the height's slope.
	float eps = 0.012;
	float h0 = height(p, size);
	float hu = height(p + vec2(eps, 0.0), size) - h0;
	float hv = height(p + vec2(0.0, eps), size) - h0;
	if (object_space) {
		tu = normalize((MODEL_MATRIX * vec4(tu, 0.0)).xyz);
		tv = normalize((MODEL_MATRIX * vec4(tv, 0.0)).xyz);
	}
	vec3 du = (VIEW_MATRIX * vec4(tu, 0.0)).xyz;
	vec3 dv = (VIEW_MATRIX * vec4(tv, 0.0)).xyz;
	NORMAL = normalize(NORMAL - (du * hu + dv * hv) / eps * bump * 0.05);
	EMISSION = glow * glow_energy;
}
