extends Node3D
# v374 (E7a-4, gerçekçilik): Girilebilir yeme-içme mekânlarının cephesine gerçek vitrin camı.
#  - Tabelanın altına alüminyum doğramalı cam vitrin + cam kapı (kapı 1.0 m x 2.15 m, vasistas kaydı,
#    doğrama görüş genişliği ~5 cm, alt dolu pano yüksekliğin ~%15'i; referans: vitrin/kapı standartları).
#  - Camın ardında "iç mekân eşleme" (interior mapping): oda kutusu ışınla izlenir; zemin, tavan, yan duvar,
#    arka tezgâh ve iki sıra masa/sandalye/müşteri silüeti açıdan açıya doğru paralaksla görünür (oda gerçekte yok).
#  - Türe göre ışık: kahvehane/lokanta/börekçi soğuk floresan çubuk, kafe sarkıt sıcak lamba,
#    meyhane loş sarı ışık + beyaz örtü, ocakbaşı közlü kırmızımsı. Lokantada vitrin dibinde çelik benmari.
#  - Gündüz cam koyu ve yansıtıcı (iç loş), gece iç ışık dışarı vurur; kapanış/elektrik kesintisinde söner (TS.sonuk).
# v381: ayaklı tabelalı tek katlı binalarda (yüksekliği >= 3.2 m) cam, tabelanın 1 m gerisindeki cepheye konur.
# KAPATMA: ENABLED = false → cephede eski boyalı vitrin deseni kalır.

const ENABLED: bool = true
const POOL: int = 10
const NEAR_M: float = 60.0
const TR = preload("res://world3d/terrain3d.gd")
const TS = preload("res://world3d/tabela_saat3d.gd")
const MI = preload("res://world3d/mekan_ici3d.gd")
const SIGN_Y: float = 3.35                     # shop_signs3d tabela ortası (cephe tabanından)
const STAND_Y: float = 1.15                    # shop_signs3d ayaklı tabela levha ortası (v381)
const ALT: float = 0.30                        # camın kaldırımdan yüksekliği (eşik + alt kayıt)
const CAM_H: float = 2.60                      # cam/doğrama yüksekliği (tabelanın altına kadar)
const TIPLER: Array = ["kahvehane", "lokanta", "ocakbasi", "borekci", "kafe", "meyhane", "nargile"]

var w                                          # world3d.gd
var _mm: MultiMesh
var _mmi: MultiMeshInstance3D
var _mat: ShaderMaterial
var _tip: Dictionary = {}                      # ad → tür indeksi (-1: yeme-içme değil)
var _t: float = 0.0


func setup(wd) -> void:
	w = wd
	if not ENABLED:
		return
	var sh: Shader = Shader.new()
	sh.code = SHADER
	_mat = ShaderMaterial.new()
	_mat.shader = sh
	var q: QuadMesh = QuadMesh.new()
	q.size = Vector2(1.0, 1.0)
	q.center_offset = Vector3(0.0, 0.5, 0.0)    # alt kenar y=0, yüz +z (dışarı)
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_custom_data = true
	_mm.mesh = q
	_mm.instance_count = POOL
	_mm.visible_instance_count = 0
	_mmi = MultiMeshInstance3D.new()
	_mmi.multimesh = _mm
	_mmi.material_override = _mat
	_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mmi.visibility_range_end = NEAR_M + 10.0
	add_child(_mmi)


func _tur(n: String, c: String) -> int:
	if not _tip.has(n):
		var t: String = MI.tip_of({"n": n, "c": c})
		_tip[n] = TIPLER.find(t)
	return int(_tip[n])


func _process(delta: float) -> void:
	if not ENABLED or w == null or _mm == null:
		return
	_mat.set_shader_parameter("gece", clampf((float(w.night_k) - 0.2) / 0.5, 0.0, 1.0))
	_t -= delta
	if _t > 0.0:
		return
	_t = 0.5
	var ss = w.shop_signs
	if ss == null or w.main == null:
		_mm.visible_instance_count = 0
		return
	var me: Vector2 = w.main.player.position / 8.0
	var n: int = 0
	for i in ss._slots.size():
		if n >= POOL:
			break
		var slot: Array = ss._slots[i]
		var root: Node3D = slot[0]
		if not root.visible or not root.has_meta("vn"):
			continue
		var l2: Label3D = slot[3]
		var ayakli: bool = l2 != null and l2.visible    # v381: ayaklı tabela = tek katlı bina, cephe 1 m geride
		var ti: int = _tur(String(root.get_meta("vn", "")), String(root.get_meta("vc", "")))
		if ti < 0:
			continue
		if Vector2(root.position.x, root.position.z).distance_to(me) > NEAR_M:
			continue
		var mi: MeshInstance3D = slot[1]
		var gen: float = clampf(mi.scale.x, 2.6, 4.4)
		var yaw: float = root.rotation.y
		var out: Vector3 = Vector3(sin(yaw), 0.0, cos(yaw))
		var taban: float = root.position.y - SIGN_Y
		var geri: float = 0.06
		if ayakli:
			taban = root.position.y - STAND_Y
			geri = 0.96
			gen = 3.0
			var ic: Vector3 = root.position - out * 3.0           # binanın içindeki karo
			if float(w.city.height_at(int(floor(ic.x / 6.0)), int(floor(ic.z / 6.0)))) < ALT + CAM_H + 0.3:
				continue                                  # çok alçak yapı (büfe, kulübe): cam sığmaz
		var p: Vector3 = Vector3(root.position.x, taban + ALT, root.position.z) - out * geri
		var b: Basis = Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3(gen, CAM_H, 1.0))
		_mm.set_instance_transform(n, Transform3D(b, p))
		var tohum: float = float(absi(hash(String(root.get_meta("vn", "")))) % 97) / 97.0
		var yanik: float = 0.0 if TS.sonuk(root) else 1.0
		_mm.set_instance_custom_data(n, Color(tohum, (float(ti) + 0.5) / 8.0, yanik, gen))
		n += 1
	_mm.visible_instance_count = n


const SHADER: String = """shader_type spatial;
render_mode cull_back, shadows_disabled;
uniform float gece = 0.0;
varying vec3 v_p;      // camdaki nokta, metre (x: cephe boyu, y: cam altından yukarı, z: dışarı)
varying vec3 v_c;      // kamera, aynı uzayda
varying vec4 v_k;      // tohum, tür, yanık, genişlik

void vertex() {
	v_k = INSTANCE_CUSTOM;
	float W = v_k.w;
	v_p = vec3(VERTEX.x * W, VERTEX.y * 2.6, 0.0);
	vec3 cl = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
	v_c = vec3(cl.x * W, cl.y * 2.6, cl.z);
}

float hs(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

// ön plan düzlemi (masa sırası): ışın z=-zf'de bu noktaya çarpınca dolu mu? 1 masa, 2 sandalye, 3 insan, 4 benmari
float mobilya(vec2 q, float sd, float typ, float sira) {
	float y = q.y + 0.3;                         // zeminden yükseklik
	if (typ == 1.0 && sira == 0.0) {             // lokanta: vitrin dibinde çelik benmari tezgâhı
		return (y < 1.05 && y > 0.0) ? 4.0 : 0.0;
	}
	if (typ == 3.0 && sira == 0.0) {             // börekçi: camlı tezgâh
		return (y < 1.0 && y > 0.0) ? 4.0 : 0.0;
	}
	float per = (typ == 5.0) ? 1.5 : 1.75;
	float x = q.x + sd * 3.0 + sira * 0.8;
	float c = floor(x / per);
	float u = x - c * per - per * 0.5;           // hücre ortasından
	float r = hs(vec2(c, sira + sd * 7.0));
	if (y > 0.71 && y < 0.76 && abs(u) < 0.38) return 1.0;       // masa tablası (75 cm)
	if (y < 0.72 && abs(u) < 0.035) return 1.0;                  // masa ayağı
	float su = abs(u) - 0.55;                                    // sandalyeler masanın iki yanında
	if (y > 0.43 && y < 0.47 && abs(su) < 0.2) return 2.0;       // oturak (45 cm)
	if (y < 0.45 && abs(abs(su) - 0.17) < 0.02) return 2.0;      // ayaklar
	if (y > 0.45 && y < 0.92 && abs(su - 0.17) < 0.025) return 2.0;  // arkalık
	if (r > 0.45) {                                              // oturan müşteri
		float sx = abs(u) - 0.55;
		if (y > 0.45 && y < 1.05 && abs(sx) < 0.17) return 3.0;  // gövde
		if (length(vec2(sx, y - 1.2)) < 0.11) return 3.0;        // baş
	}
	return 0.0;
}

void fragment() {
	float W = v_k.w;
	float typ = floor(v_k.y * 8.0);
	float yanik = v_k.z;
	float sd = v_k.x;
	vec3 p = v_p;
	vec3 d = normalize(p - v_c);
	// --- doğrama: kasa, kapı kaydı, vasistas, alt pano, kapı kolu
	float dx = W * 0.5 - 1.0 - 0.05 * sd;        // kapı sağda, ~1.0 m
	bool kapi = p.x > dx;
	float f = 0.0;
	if (W * 0.5 - abs(p.x) < 0.05 || p.y < 0.05 || 2.6 - p.y < 0.06) f = 1.0;
	if (abs(p.x - dx) < 0.03) f = 1.0;
	if (abs(p.y - 1.85) < 0.03) f = 1.0;                         // vasistas kaydı (kapı üstü 2.15 m)
	if (kapi && (abs(p.x - W * 0.5 + 0.05) < 0.04 || p.y < 0.12)) f = 1.0;  // kapı kanadı kayıtları
	if (!kapi && p.y < 0.28) f = 2.0;                            // alt dolu pano (yüksekliğin ~%10'u)
	if (!kapi && W > 3.4 && abs(p.x - (dx - W * 0.5) * 0.5) < 0.025) f = 1.0;   // geniş vitrinde orta dikme
	if (kapi && abs(p.y - 0.75) < 0.4 && abs(p.x - dx - 0.12) < 0.018) f = 3.0;  // dikey çekme kolu
	if (f > 0.5) {
		ALBEDO = (f == 3.0) ? vec3(0.75, 0.75, 0.72) : ((f == 2.0) ? vec3(0.22, 0.2, 0.18) : vec3(0.14, 0.14, 0.15));
		METALLIC = (f == 2.0) ? 0.2 : 0.7;
		ROUGHNESS = (f == 3.0) ? 0.25 : 0.45;
	} else if (d.z >= -0.001) {
		ALBEDO = vec3(0.02);
		ROUGHNESS = 0.05;
	} else {
		// --- oda kutusu (cam alt kenarı y=0; döşeme -0.3, tavan 2.95)
		float Wr = W + 2.4;
		float D = 5.0 + sd * 2.5;
		float tx = abs(d.x) < 1e-4 ? 1e6 : (d.x > 0.0 ? (Wr * 0.5 - p.x) : (-Wr * 0.5 - p.x)) / d.x;
		float ty = abs(d.y) < 1e-4 ? 1e6 : (d.y > 0.0 ? (2.95 - p.y) : (-0.3 - p.y)) / d.y;
		float tz = -D / d.z;
		float t = min(tx, min(ty, tz));
		vec3 h = p + d * t;
		vec3 c;
		float lamba = 0.0;                        // doğrudan lamba görüntüsü (yanar)
		bool sicak = (typ == 2.0 || typ == 4.0 || typ == 5.0);
		if (t == ty && d.y < 0.0) {               // döşeme
			if (sicak) {
				float pl = floor(h.x / 0.18);
				c = vec3(0.32, 0.2, 0.12) * (0.8 + 0.3 * hs(vec2(pl, floor(h.z / 1.2 + pl * 0.37))));
			} else {
				vec2 g = floor(vec2(h.x, h.z) / 0.4);
				c = (mod(g.x + g.y, 2.0) < 1.0) ? vec3(0.62, 0.6, 0.55) : vec3(0.5, 0.48, 0.45);
			}
			c *= 0.7 + 0.3 * clamp(1.0 + h.z / D, 0.0, 1.0);
		} else if (t == ty) {                     // tavan + lambalar
			c = vec3(0.72, 0.7, 0.66);
			if (sicak) {
				vec2 g = vec2(h.x, h.z) / 1.6;
				float r = length(fract(g) - 0.5);
				lamba = smoothstep(0.12, 0.05, r);
			} else {
				float zz = fract(h.z / 1.8) - 0.5;
				lamba = (abs(zz) < 0.05 && abs(fract(h.x / 2.4) - 0.5) < 0.25) ? 1.0 : 0.0;   // floresan çubuk
			}
		} else if (t == tx) {                     // yan duvar
			float y = h.y + 0.3;
			if (typ == 0.0) c = (y < 1.1) ? vec3(0.36, 0.24, 0.14) : vec3(0.72, 0.74, 0.6);          // kahvehane: ahşap lambri + açık yeşil
			else if (typ == 1.0 || typ == 3.0) {                                                        // lokanta/börekçi: beyaz fayans
				vec2 g = fract(vec2(h.z, h.y) / 0.2);
				c = (min(g.x, g.y) < 0.06) ? vec3(0.6) : vec3(0.86, 0.86, 0.83);
			} else if (typ == 4.0) {                                                                    // kafe: tuğla
				float row = floor(y / 0.075);
				vec2 g = fract(vec2(h.z / 0.24 + row * 0.5, y / 0.075));
				c = (g.x < 0.05 || g.y < 0.1) ? vec3(0.62, 0.58, 0.52) : vec3(0.52, 0.27, 0.18) * (0.85 + 0.3 * hs(floor(vec2(h.z / 0.24 + row * 0.5, row))));
			} else {                                                                                     // meyhane/ocakbaşı: koyu ahşap + çerçeveler
				c = vec3(0.3, 0.18, 0.1);
				vec2 g = fract(vec2(h.z / 1.3, (y - 1.4) / 0.6));
				if (y > 1.4 && y < 2.0 && g.x > 0.25 && g.x < 0.75) c = vec3(0.55, 0.5, 0.42) * (0.6 + 0.5 * hs(floor(vec2(h.z / 1.3, 3.0))));
			}
		} else {                                  // arka duvar: tezgâh + raf
			float y = h.y + 0.3;
			c = (typ == 1.0 || typ == 3.0) ? vec3(0.84, 0.84, 0.8) : ((typ == 4.0) ? vec3(0.55, 0.5, 0.44) : vec3(0.4, 0.3, 0.22));
			if (y < 1.0) c = (typ == 1.0 || typ == 3.0) ? vec3(0.6, 0.62, 0.64) : vec3(0.25, 0.15, 0.09);   // tezgâh
			else if (y > 1.4 && y < 2.2) {
				float sh = fract((y - 1.4) / 0.4);
				if (sh < 0.08) c = vec3(0.2, 0.13, 0.08);                                   // raf tahtası
				else if (sh < 0.7) {                                                          // şişe/kavanoz/bardak sırası
					float k = floor(h.x / 0.12);
					float r = hs(vec2(k, floor((y - 1.4) / 0.4)));
					if (fract(h.x / 0.12) > 0.3 && r > 0.25) c = (typ == 5.0) ? vec3(0.8, 0.82, 0.78) : vec3(0.4 + 0.5 * r, 0.3 + 0.3 * hs(vec2(k, 2.0)), 0.2);
				}
			}
			if (typ == 0.0 && y > 1.6 && y < 2.2 && abs(h.x - sd * 1.5) < 0.5) {                // kahvehane: duvarda televizyon
				c = vec3(0.25, 0.4, 0.6) * (0.8 + 0.2 * sin(TIME * 3.0 + h.x * 4.0));
				lamba = 0.4;
			}
			if (typ == 2.0 && y > 0.9 && y < 1.2 && abs(h.x) < 1.2) { c = vec3(1.0, 0.35, 0.1); lamba = 0.8; }   // ocakbaşı: köz
		}
		// --- iki masa sırası (önde ve ortada); ışın oda yüzeyinden önce çarparsa o görünür
		for (int s = 0; s < 2; s++) {
			float zf = (s == 0) ? 1.0 + 0.3 * sd : 2.6 + 0.6 * sd;
			if (zf >= D - 0.5) continue;
			float tf = -zf / d.z;
			if (tf < t) {
				vec3 hf = p + d * tf;
				float m = mobilya(hf.xy, sd, typ, float(s));
				if (m > 0.5) {
					if (m == 1.0) c = (typ == 5.0) ? vec3(0.9, 0.9, 0.88) : ((typ == 0.0) ? vec3(0.2, 0.36, 0.22) : vec3(0.36, 0.22, 0.12));  // meyhane beyaz örtü, kahvehane yeşil çuha
					else if (m == 2.0) c = vec3(0.22, 0.14, 0.08);
					else if (m == 3.0) c = vec3(0.12 + 0.3 * hs(floor(hf.xx / 1.7)), 0.1 + 0.15 * sd, 0.12);
					else {
						c = vec3(0.7, 0.72, 0.74);                       // çelik / cam tezgâh
						if (hf.y + 0.3 > 0.8) c = (typ == 1.0) ? vec3(0.75, 0.45, 0.2) : vec3(0.85, 0.65, 0.35);   // tepsideki yemek / börek
					}
					lamba = 0.0;
					t = tf;
					break;
				}
			}
		}
		// --- ışık
		vec3 isik = (typ == 0.0 || typ == 1.0 || typ == 3.0) ? vec3(0.92, 0.97, 1.0) : ((typ == 5.0) ? vec3(1.0, 0.7, 0.4) : vec3(1.0, 0.78, 0.52));
		float guc = (typ == 5.0) ? 0.75 : 1.0;
		float gun = (1.0 - gece) * 0.3 * exp(-t * 0.12);          // gündüz dışarıdan gelen ışık, derine gittikçe söner
		vec3 ic = c * (gun + yanik * isik * guc * mix(0.35, 1.15, gece)) + isik * lamba * yanik * 3.0;
		ic *= 1.0 - 0.04 * t;                                    // derinlik sisi
		float fr = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
		ALBEDO = vec3(0.015);
		EMISSION = ic * (1.0 - 0.7 * fr);
		ROUGHNESS = 0.04;
		SPECULAR = 0.6;
		// cam üstünde hafif toz ve köşe yansıması
		EMISSION *= 0.92 + 0.08 * hs(floor(p.xy * 9.0));
	}
}
"""
