extends RefCounted
# v411 gerçekçilik işi (L1 cami avlusu): avlu zemini mermer/kesme taş döşeme.
#  * Avlunun içi şehir meydanı karosu yerine bir terasa oturur: 1,4 × 0,9 m dikdörtgen taş plakalar, sıra sıra
#    şaşırtmalı; plakadan plakaya ton farkı (beyaz Marmara mermeri - gri küfeki), ince koyu derz, kenarları hafif
#    yuvarlak (kabartma), ayak trafiğinin geçtiği orta aks ve şadırvan çevresi daha parlak/aşınmış, köşelerde kir.
#  * Döşeme arazinin eğimini izler (şehir zemini gibi tepe verisiyle yükselir); kaideli camide düz terasta kalır.
# Bağlar: cami3d._avlu başı. Çarpışma yok (keep: landmarks._merge ve yapi_carpisma dokunmaz).
# KAPATMA: ENABLED = false.

const ENABLED: bool = true
const SHADER: String = """
shader_type spatial;
// v411 avlu taş döşemesi (avlu_zemin3d.gd); lp: avlunun yerel düzlemi (m), ön kapıdan harime doğru +z
uniform vec3 tas = vec3(0.86, 0.85, 0.81);
uniform vec2 boyut = vec2(40.0, 40.0);
uniform sampler2D arazi_tex : filter_linear, repeat_disable;   // terrain3d.apply (city.gdshader ile aynı tepe verisi)
uniform float arazi_on = 0.0;
uniform vec2 arazi_boyut = vec2(1.0, 1.0);
uniform float duz = 0.0;                 // 1: kaideli cami — avlu terası düz kalır
varying vec3 lp;
varying vec3 ln;
float h21(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), f.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), f.x), f.y);
}
void vertex() {
	lp = VERTEX;
	ln = NORMAL;
	if (arazi_on > 0.5 && duz < 0.5) {
		vec3 wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
		float ty = textureLod(arazi_tex, wpos.xz / arazi_boyut, 0.0).r;
		VERTEX.y += ty + 0.04 - wpos.y;             // döşeme yamacı izler (oyuncu ve şehir zemini ile aynı kot)
	}
}
void fragment() {
	if (ln.y < 0.5) {
		float sira = fract(lp.y / 0.52);
		ALBEDO = tas * 0.9 * (sira < 0.04 ? 0.7 : 1.0);
		ROUGHNESS = 0.9;
	} else {
		vec2 q = lp.xz;
		float row = floor(q.y / 0.9);
		float x = q.x + h21(vec2(row, 3.1)) * 1.4;
		vec2 cell = vec2(floor(x / 1.4), row);
		vec2 f = vec2(fract(x / 1.4) * 1.4, fract(q.y / 0.9) * 0.9);
		float kenar = min(min(f.x, 1.4 - f.x), min(f.y, 0.9 - f.y));
		float derz = 1.0 - smoothstep(0.006, 0.014, kenar);
		float r = h21(cell);
		vec3 c = mix(tas, tas * vec3(0.86, 0.87, 0.88), step(0.62, r));      // küfeki plakalar
		c *= 0.92 + 0.12 * h21(cell + 7.7);
		float damar = vn(q * vec2(1.3, 4.0) + r * 9.0);
		c *= 0.97 + 0.05 * smoothstep(0.55, 0.75, damar);                      // mermer damarı
		float yol = 1.0 - smoothstep(1.5, 4.5, abs(q.x));                       // orta aks: ayak izi parlatmış
		float merkez = 1.0 - smoothstep(4.0, 7.0, length(q));
		float asin = max(yol, merkez);
		float kir = smoothstep(0.55, 0.85, vn(q * 0.35)) * 0.12;
		float kose = smoothstep(boyut.x * 0.5 - 3.0, boyut.x * 0.5, abs(q.x)) + smoothstep(boyut.y * 0.5 - 3.0, boyut.y * 0.5, abs(q.y));
		c *= 1.0 - kir - min(kose, 1.0) * 0.1;
		c = mix(c, c * 0.42, derz);
		ALBEDO = c;
		ROUGHNESS = mix(mix(0.62, 0.38, asin), 0.95, derz);
		SPECULAR = 0.35 + asin * 0.15;
		float bev = smoothstep(0.0, 0.05, kenar);
		vec2 g = vec2(f.x < 0.7 ? 1.0 : -1.0, f.y < 0.45 ? 1.0 : -1.0) * (1.0 - bev) * 0.25;
		NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(-g.x, 0.0, -g.y, 0.0)).xyz * (1.0 - derz));
	}
}
"""

const TR = preload("res://world3d/terrain3d.gd")

static var _sh: Shader = null


# L: landmarks (cami gövdesinin yerel koordinatı); c: avlu merkezi (y = kaide kotu); aw/ad: avlu iç ölçüsü; t: duvar kalınlığı.
static func kur(L: Node3D, c: Vector3, aw: float, ad: float, t: float, col: Color) -> void:
	if not ENABLED:
		return
	if _sh == null:
		_sh = Shader.new()
		_sh.code = SHADER
	var w: float = aw - 2.0 * t
	var d: float = ad - 2.0 * t
	var b: PlaneMesh = PlaneMesh.new()
	b.size = Vector2(w, d)
	b.subdivide_width = clampi(int(w / 2.0), 1, 40)
	b.subdivide_depth = clampi(int(d / 2.0), 1, 40)
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = _sh
	var tc: Color = col.lerp(Color(0.9, 0.89, 0.86), 0.55)
	m.set_shader_parameter("tas", Vector3(tc.r, tc.g, tc.b))
	m.set_shader_parameter("boyut", Vector2(w, d))
	m.set_shader_parameter("duz", 1.0 if c.y > 0.1 else 0.0)
	TR.apply(m, int(Game.map_size.x), int(Game.map_size.y))
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = b
	mi.material_override = m
	mi.position = c + Vector3(0.0, 0.04, 0.0)
	TR.cull(mi)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.set_meta("keep", true)
	L.add_child(mi)
