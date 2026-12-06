shader_type spatial;
render_mode cull_disabled, diffuse_burley;
// v326 D-GRAFİK "rüzgârda sallanan bayrak": Türk bayrağı, gönderde dalgalanır (bayrak3d.gd).
// Mesh yerel: x 0..1.5 (gönderden serbest uca), y -0.5..0.5, normal +z. UV.x = x/1.5, UV.y = y + 0.5.
// Hilal/yıldız ölçüleri bayrak kanunundaki oranlarla (G = en = 1): dış çember merkezi 0.5G, yarıçap 0.25G;
// iç çember 1/16 G içeride, yarıçap 0.2G; yıldız çevrel yarıçapı 0.125G, bir ucu gönder tarafına bakar.

uniform float ruzgar = 0.6;          // agac_ruzgar3d ile aynı (0..1.2)

float yildiz5(vec2 p, float r, float rf) {
	const vec2 k1 = vec2(0.809016994375, -0.587785252292);
	const vec2 k2 = vec2(-0.809016994375, -0.587785252292);
	p.x = abs(p.x);
	p -= 2.0 * max(dot(k1, p), 0.0) * k1;
	p -= 2.0 * max(dot(k2, p), 0.0) * k2;
	p.x = abs(p.x);
	p.y -= r;
	vec2 ba = rf * vec2(-k1.y, k1.x) - vec2(0.0, 1.0);
	float h = clamp(dot(p, ba) / dot(ba, ba), 0.0, r);
	return length(p - ba * h) * sign(p.y * ba.x - p.x * ba.y);
}

void vertex() {
	float u = UV.x;
	float faz = NODE_POSITION_WORLD.x * 1.3 + NODE_POSITION_WORLD.z * 0.7;
	float r = clamp(ruzgar, 0.0, 1.2);
	float hiz = 4.0 + r * 5.0;
	float k = 6.0;
	float ph = TIME * hiz - u * k + faz;
	float a0 = 0.04 + 0.12 * r;
	float gen = a0 * u;
	VERTEX.z += sin(ph) * gen + sin(ph * 1.9 + UV.y * 4.0) * gen * 0.25;
	float egim = (-cos(ph) * k * gen + sin(ph) * a0) / 1.5;
	// zayıf rüzgârda serbest uç aşağı sarkar
	float sark = (1.0 - min(r, 1.0)) * 0.45;
	VERTEX.y -= sark * u * u;
	VERTEX.x -= sark * u * u * 0.3;
	NORMAL = normalize(vec3(-egim, 0.0, 1.0));
}

void fragment() {
	vec2 p = vec2(UV.x * 1.5, UV.y - 0.5);
	vec3 kirmizi = vec3(0.78, 0.03, 0.07);
	vec3 beyaz = vec3(0.95, 0.95, 0.93);
	float aa = fwidth(p.x) + 0.002;
	float hilal = smoothstep(aa, -aa, length(p - vec2(0.5, 0.0)) - 0.25) * smoothstep(-aa, aa, length(p - vec2(0.5625, 0.0)) - 0.2);
	vec2 q = p - vec2(1.02, 0.0);
	float yil = smoothstep(aa, -aa, yildiz5(vec2(q.y, -q.x), 0.125, 0.382));
	float kol = 1.0 - step(0.033, p.x);   // gönder kılıfı (beyaz şerit)
	float m = max(max(hilal, yil), kol);
	vec3 c = mix(kirmizi, beyaz, m);
	if (!FRONT_FACING) {
		c *= 0.88;
	}
	ALBEDO = c;
	ROUGHNESS = 0.85;
	SPECULAR = 0.25;
}
