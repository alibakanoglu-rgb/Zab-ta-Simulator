shader_type spatial;
// v438 gerçekçilik turu: iç mekânların ortak malzemesi (world3d/ic_malzeme.gd). Renk köşe renginden gelir (eski
// StandardMaterial3D ile aynı), üstüne:
//  * her yüzde düşük frekanslı leke (±5%) ve ince pürüz (±3%): düz boyalı kutular "plastik" görünmesin;
//  * döşeme (taban kotunda, yukarı bakan yüz): cilalı karo/parke — pürüzlülük 0.3-0.75 arası lekeli, lamba yansıması
//    yer yer parlar; yürüme yollarında hafif kir izi;
//  * dikey yüzler: döşemeye değdiği yerde temas gölgesi (35 cm'de söner) ve 8 cm süpürgelik kiri — eşya ve duvar
//    döşemeye "oturur", havada durmuyormuş gibi görünür;
//  * tavan: dolaylı ışık az, %6 koyu.
// taban = -1000 → temas gölgesi ve döşeme kipi kapalı (açık hava çay bahçesi).
uniform float taban = -1000.0;
varying vec3 wp;
varying vec3 wn;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

float h21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), f.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec3 c = COLOR.rgb;
	vec3 n = normalize(wn);
	vec2 uv;
	if (abs(n.y) > 0.7) {
		uv = wp.xz;
	} else {
		vec2 t = normalize(vec2(-n.z, n.x) + vec2(0.0001, 0.0));
		uv = vec2(dot(wp.xz, t), wp.y);
	}
	float lo = vn(uv * 1.3) * 0.6 + vn(uv * 4.1) * 0.4;
	float hi = vn(uv * 37.0);
	c *= 0.95 + 0.1 * lo;
	c *= 0.97 + 0.06 * hi;
	float rough = 0.78 + 0.14 * lo;
	float h = wp.y - taban;
	if (n.y > 0.7 && abs(h) < 0.008) {      // yalnız döşemenin kendisi (2 cm'lik halı/kilim üstü mat kalır)
		rough = 0.3 + 0.3 * lo + 0.15 * hi;
		c *= 1.0 - 0.07 * smoothstep(0.55, 0.85, vn(uv * 0.7 + vec2(3.7, 1.3)));
	} else if (abs(n.y) < 0.3 && h > -0.05 && h < 0.4) {
		float ao = mix(0.68, 1.0, smoothstep(0.0, 0.35, h));
		float kir = mix(0.88 + 0.06 * hi, 1.0, smoothstep(0.04, 0.09, h));
		c *= ao * kir;
	} else if (n.y < -0.7) {
		c *= 0.94;
	}
	ALBEDO = c;
	ROUGHNESS = clamp(rough, 0.05, 1.0);
}
