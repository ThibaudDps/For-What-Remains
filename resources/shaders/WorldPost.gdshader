shader_type canvas_item;
// Post-traitement du monde : bascule (tilt-shift) puis tramage ancré au monde.
//
// Le point clé : le motif de tramage est indexé sur les coordonnées du MONDE, pas sur
// celles de l'écran. Un motif en espace écran glisse sur le décor dès que la caméra
// bouge ; pour masquer ce glissement il faut l'animer, et l'animation scintille.
// Ancré au monde, le motif est solidaire du sol : il reste parfaitement fixe, comme
// une gravure sur le terrain. Aucune animation n'est nécessaire.

uniform sampler2D screen_tex : hint_screen_texture, filter_linear;

// --- Bascule ---
uniform float focus_center : hint_range(0.0, 1.0) = 0.55;
uniform float focus_height : hint_range(0.05, 1.0) = 0.36;
uniform float blur_strength : hint_range(0.0, 24.0) = 7.0;

// --- Tramage ---
uniform int levels : hint_range(2, 32) = 10;
uniform float dither_amount : hint_range(0.0, 2.0) = 1.0;
// Repères du monde, fournis chaque image par le script : sans eux le motif
// retomberait en espace écran.
uniform vec2 world_origin = vec2(0.0);
uniform vec2 world_scale = vec2(1.0);
uniform vec2 screen_size = vec2(960.0, 540.0);
// Taille d'une cellule de trame, en unités de monde.
uniform float world_cell : hint_range(0.5, 16.0) = 3.0;

// --- Corruption : la strate ronge l'image ---
uniform float corruption : hint_range(0.0, 1.0) = 0.0;
uniform bool enabled = true;

const float BAYER[16] = float[16](
	0.0, 8.0, 2.0, 10.0,
	12.0, 4.0, 14.0, 6.0,
	3.0, 11.0, 1.0, 9.0,
	15.0, 7.0, 13.0, 5.0);

vec3 blur_screen(vec2 uv, float radius, vec2 pixel_size) {
	vec3 total = texture(screen_tex, uv).rgb;
	float weight = 1.0;
	if (radius <= 0.01) {
		return total;
	}
	for (int ring = 1; ring <= 2; ring++) {
		float ring_radius = radius * float(ring) / 2.0;
		float ring_weight = 1.0 / float(ring + 1);
		for (int step = 0; step < 6; step++) {
			float angle = (float(step) + float(ring) * 0.5) * 1.0471976;
			vec2 offset = vec2(cos(angle), sin(angle)) * ring_radius * pixel_size;
			total += texture(screen_tex, uv + offset).rgb * ring_weight;
			weight += ring_weight;
		}
	}
	return total / weight;
}

void fragment() {
	if (!enabled) {
		COLOR = texture(screen_tex, SCREEN_UV);
	} else {
		float edge = max(focus_height * 0.5, 0.001);
		float distance_to_focus = max(abs(SCREEN_UV.y - focus_center) - edge, 0.0);
		float falloff = clamp(distance_to_focus / max(0.5 - edge, 0.001), 0.0, 1.0);
		vec3 color = blur_screen(SCREEN_UV, falloff * falloff * blur_strength, SCREEN_PIXEL_SIZE);

		float lum = dot(color, vec3(0.299, 0.587, 0.114));

		// La corruption assombrit et resserre le contraste : le lieu s'enfonce dans l'ombre.
		lum = mix(lum, lum * (1.0 - 0.55 * corruption), 1.0);
		float vignette = 1.0 - 0.75 * corruption * smoothstep(0.25, 0.95, length(SCREEN_UV - vec2(0.5)) * 1.6);
		lum *= vignette;

		// Position monde du pixel, reconstruite depuis la caméra.
		vec2 world_xy = world_origin + (FRAGCOORD.xy - screen_size * 0.5) / max(world_scale, vec2(0.0001));
		vec2 cell = floor(world_xy / max(world_cell, 0.001));
		int bx = int(mod(cell.x, 4.0));
		int by = int(mod(cell.y, 4.0));
		float threshold = (BAYER[by * 4 + bx] + 0.5) / 16.0 - 0.5;

		float steps = float(levels - 1);
		lum = clamp(round((lum + threshold * dither_amount / steps) * steps) / steps, 0.0, 1.0);
		COLOR = vec4(vec3(lum), 1.0);
	}
}
