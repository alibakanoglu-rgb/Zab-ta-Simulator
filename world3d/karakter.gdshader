shader_type spatial;
// v432 karakter malzemesi (world3d/karakter_malzeme.gd). Fabrika modelleri yalnız köşe rengi taşır; renk ailesine göre
// malzeme ayrılır: ten (karakterler.json "ten" aralığı) hafif yarı saydam (kulak/el kenarında kırmızımsı ışık geçirgenliği),
// daha pürüzsüz; kumaş mat ve kenarda yumuşak tüy parlaması (sheen); koyu renkler (saç, deri ayakkabı, kemer) yarı parlak.
// Ayak dibine doğru hafif ortam gölgesi (diz altı kararır), modeller yere "oturur".
render_mode diffuse_burley, specular_schlick_ggx;
varying float yy;

void vertex() {
	yy = VERTEX.y;
}

void fragment() {
	vec3 c = COLOR.rgb;
	float r = max(c.r, 0.001);
	float gr = c.g / r;
	float br = c.b / r;
	float ten = step(0.6, c.r) * step(c.r, 0.92) * step(0.66, gr) * step(gr, 0.82) * step(0.48, br) * step(br, 0.68);
	float mx = max(c.r, max(c.g, c.b));
	float koyu = (1.0 - ten) * (1.0 - smoothstep(0.18, 0.32, mx));
	float ao = mix(0.78, 1.0, smoothstep(0.0, 0.9, yy));
	vec3 alb = c * ao;
	alb = mix(alb, alb * vec3(1.03, 0.97, 0.95), ten);
	ALBEDO = alb;
	ROUGHNESS = mix(mix(0.92, 0.58, koyu), 0.5, ten);
	SPECULAR = mix(0.35, 0.5, ten);
	BACKLIGHT = c * vec3(0.9, 0.35, 0.25) * 0.35 * ten;
	RIM = 0.25 * (1.0 - ten) * (1.0 - koyu);
	RIM_TINT = 0.6;
}
