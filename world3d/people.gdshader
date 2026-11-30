shader_type spatial;
render_mode cull_disabled;
// Yayalar: tek MultiMesh, her yaya için INSTANCE_CUSTOM = (gömlek, pantolon, ten/saç, yürüme).
// Mesh köşe rengi: COLOR.r = parça malzemesi, COLOR.g = hareketli uzuv (bacak/kol), shader ile sallanır.
// Böylece 700 yaya tek çizim çağrısıyla, iskeletsiz ama yürüyerek çizilir.

const vec3 SHIRTS[10] = vec3[10](vec3(0.78,0.22,0.18), vec3(0.18,0.36,0.70), vec3(0.20,0.52,0.30), vec3(0.85,0.85,0.82),
	vec3(0.16,0.16,0.18), vec3(0.55,0.32,0.72), vec3(0.88,0.70,0.20), vec3(0.45,0.30,0.22), vec3(0.60,0.62,0.66), vec3(0.85,0.45,0.55));
const vec3 PANTS[6] = vec3[6](vec3(0.12,0.14,0.22), vec3(0.20,0.28,0.45), vec3(0.30,0.30,0.32), vec3(0.42,0.36,0.26),
	vec3(0.08,0.08,0.09), vec3(0.55,0.50,0.40));
const vec3 SKIN[4] = vec3[4](vec3(0.93,0.76,0.62), vec3(0.85,0.64,0.48), vec3(0.72,0.52,0.38), vec3(0.58,0.40,0.28));
const vec3 HAIR[5] = vec3[5](vec3(0.08,0.06,0.05), vec3(0.22,0.14,0.08), vec3(0.45,0.30,0.16), vec3(0.55,0.55,0.55), vec3(0.12,0.10,0.09));

varying vec3 base_col;

void vertex() {
	vec4 c = INSTANCE_CUSTOM;
	int si = int(c.r * 255.0 + 0.5);
	int part = int(COLOR.r * 10.0 + 0.5);       // 0 ten, 1 gömlek, 2 pantolon, 3 saç, 4 ayakkabı, 5 göz, 6-9 aksesuar
	int limb = int(COLOR.g * 10.0 + 0.5);       // 0 yok, 1 sol bacak, 2 sağ bacak, 3 sol kol, 4 sağ kol
	float walk = step(0.5, c.a);                // a >= 0.5: yürüyor
	float phase = fract(c.a * 2.0) * 6.2831;
	float sw = sin(TIME * 9.0 + phase) * 0.55 * walk;
	if (limb > 0) {
		float pivot = limb <= 2 ? 0.86 : 1.40;
		float ang = (limb == 1 || limb == 4) ? sw : -sw;
		if (limb >= 3) ang *= 0.8;
		vec3 v = VERTEX - vec3(0.0, pivot, 0.0);
		float cs = cos(ang);
		float sn = sin(ang);
		v = vec3(v.x, v.y * cs - v.z * sn, v.y * sn + v.z * cs);
		VERTEX = v + vec3(0.0, pivot, 0.0);
		vec3 n = NORMAL;
		NORMAL = vec3(n.x, n.y * cs - n.z * sn, n.y * sn + n.z * cs);
	}
	VERTEX.y += abs(sw) * 0.04;                 // adımda hafif yukarı-aşağı
	if (part == 0) base_col = SKIN[int(c.b * 255.0 + 0.5) % 4];
	else if (part == 1) base_col = SHIRTS[si % 10];
	else if (part == 2) base_col = PANTS[int(c.g * 255.0 + 0.5) % 6];
	else if (part == 3) base_col = HAIR[(int(c.b * 255.0 + 0.5) / 4) % 5];
	else if (part == 4) base_col = vec3(0.07, 0.06, 0.06);
	else if (part == 6) base_col = vec3(0.10, 0.10, 0.11);           // aksesuar: koyu (kasket, kulaklık, fotoğraf makinesi)
	else if (part == 7) base_col = vec3(0.92, 0.90, 0.85);           // aksesuar: beyaz (önlük, poşet, şapka)
	else if (part == 8) base_col = vec3(0.62, 0.40, 0.18);           // aksesuar: kahve (simit, baston, yelek)
	else if (part == 9) base_col = SHIRTS[(si + 4) % 10];            // aksesuar: kişiye göre renk (başörtüsü, çanta)
	else base_col = vec3(0.05, 0.05, 0.06);
}

void fragment() {
	ALBEDO = base_col;
	ROUGHNESS = 0.85;
	SPECULAR = 0.2;
}
