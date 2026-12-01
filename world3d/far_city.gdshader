shader_type spatial;
render_mode cull_disabled;
// v45 H6a: uzak şehir silueti (far_city3d.gd). Ayrıntılı parçaların (city3d chunk) kapladığı dikdörtgenin içi atılır,
// böylece yakın binalarla üst üste binmez. Gündüz cephede hafif kat/pencere çizgisi, gece saate göre yanan pencereler.

uniform vec4 near_rect = vec4(0.0);      // x0, z0, x1, z1 (metre): bu alan ayrıntılı şehirde
uniform float night = 0.0;
uniform float lit = 0.4;                  // yanan pencere oranı (saate göre)
varying vec3 wpos;
varying vec3 wnrm;

float rnd(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	if (wpos.x > near_rect.x && wpos.x < near_rect.z && wpos.z > near_rect.y && wpos.z < near_rect.w) {
		discard;
	}
	vec3 c = COLOR.rgb;
	float em = 0.0;
	if (abs(wnrm.y) < 0.5 && wpos.y > 0.6) {
		float along = abs(wnrm.x) > 0.5 ? wpos.z : wpos.x;
		vec2 cell = vec2(floor(along / 3.0), floor((wpos.y - 0.4) / 3.2));
		vec2 f = vec2(fract(along / 3.0), fract((wpos.y - 0.4) / 3.2));
		bool win = f.x > 0.25 && f.x < 0.75 && f.y > 0.3 && f.y < 0.8;
		if (win) {
			c *= 0.72;                                        // gündüz: koyu cam
			float r = rnd(cell + floor(wpos.xz / 40.0) * 13.0);
			if (r < lit) {
				em = night * (0.55 + 0.45 * rnd(cell * 1.7));
			}
		}
	}
	ALBEDO = c;
	ROUGHNESS = 0.9;
	EMISSION = vec3(1.0, 0.78, 0.45) * em * 1.4;
}
