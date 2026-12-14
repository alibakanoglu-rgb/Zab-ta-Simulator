extends Node3D
# v232 D-ÇEŞİT: Sokak kimliği — aynı kareyi iki caddeden alınca hangisi olduğu anlaşılsın.
#  * Kimlik kartı: data/sokak_kimlik.json (varsayılan < semt < sokak). Her ana cadde (routes.json k = "yol", adlı) kendi
#    ağaç türünü (çınar, ıhlamur, akasya, palmiye) ve sıklığını, klasik fener, belediye saksısı ve bank oranını, levha
#    rengini taşır: Vatan Bulvarı çınar tüneli, Kennedy Cd. palmiye + bank, Meşrutiyet Cd. fener + saksı, Tarlabaşı çıplak.
#  * Mavi sokak levhaları: her caddede ~70 m'de bir kaldırımda direkli emaye levha ("KENNEDY CD.", üstte semt adı);
#    tarihi alanlarda (Sultanahmet, Süleymaniye, Beyazıt) kahverengi levha. İki yüzlü, gece de okunur (yakında).
#  * Ağaçların dibinde ızgaralı ağaç çukuru; saksılarda kış süsü: süs lahanası + menekşe. Klasik fenerin camı gece yanar.
#  * Oyuncu adlı bir caddeye girince sağ altta küçük cadde adı ve kartın notu (25 sn'de bir; semt adının altında).
#  * Yalnız oyuncunun 120 m çevresi kurulur; 50 m yürüyünce yeniden. Yerleşim: cadde ekseninden dik tarayıp ilk bina
#    yüzünü bulur, düz duvar önündeki kaldırıma (köşe/kavşak değil) oturur; dükkân kapısı önüne ağaç/bank/saksı koymaz.
#  * Yuva: yüz başına tek eşya; ağaç/fener u = 5.2, levha/saksı/bank u = 1.9 (lamba u = 3, sokak eşyası 0.7/3.5).
#  * Çarpışma: Game "sokak_kimlik" (gövde, direk, saksı, bank).
#  * v236: adsız ara sokaklarda da levha ("Kuyulu Sk.", "Hacı Ahmet Sk."): ~42 m hücrelerin yarısında, düz duvar önünde;
#    ad sokak eksenine bağlı, aynı sokak boyunca değişmez.
# KAPATMA: ENABLED = false. Yalnız HUD: HUD_ON = false. Yalnız levha: LEVHA_ON = false.

const AR = preload("res://world3d/agac_ruzgar3d.gd")
const ENABLED: bool = true
const HUD_ON: bool = true
const LEVHA_ON: bool = true
const TR3 = preload("res://world3d/terrain3d.gd")
const SEMT = preload("res://world3d/semt3d.gd")
const S = preload("res://ui/style.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const PX: float = 8.0
const T_STREET: int = 1
const T_BUILD: int = 3
const T_ROAD: int = 5
const NB: Array = [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]
const R_KUR: float = 120.0
const YENILE_M: float = 50.0
const ADIM: float = 6.0
const LEVHA_ARA: int = 12                    # 12 örnek × 6 m ≈ 72 m
const WALK_Y: float = 0.15
const HUD_SURE: float = 3.8
# v236: adsız ara sokaklara da levha (sokak hattı boyunca aynı ad: sütun/satır karması). KAPATMA: ARA_LEVHA = false.
const ARA_LEVHA: bool = true
const ARA_HUD: bool = true                  # v272: adsız ara sokağa girince HUD'da levhadaki adı (aynı karma) gösterilir
const ARA_NOT: Array = ["ara sokak · çıkmaz olabilir", "ara sokak · kapı önünde saksılar", "ara sokak · araç girmez (girer)",
	"ara sokak · çocuklar top oynuyor", "ara sokak · kediler yerli", "ara sokak · çamaşır ipi sokak üstünden"]
const ARA_R: float = 90.0
const ARA_HUCRE: int = 7
const ARA_P: float = 0.5
const ARA_AD: Array = ["Gül", "Lale", "Menekşe", "Karanfil", "Sümbül", "Nergis", "Papatya", "Fesleğen", "Kiraz", "Ayva",
	"Nar", "Dut", "İncir", "Ihlamur", "Çınar", "Servi", "Asma", "Kuyulu", "Çeşme", "Hamam", "Fırın", "Değirmen",
	"Bostan", "Bahçe", "Yokuş", "Mektep", "Kemer", "Su Terazisi", "Kumbaracı", "Sakalar", "Hattat", "Mimar Kemal",
	"Hacı Ahmet", "İmam Efendi", "Molla Şeref", "Kadı Çeşmesi", "Tavukhane", "Uzun Yusuf", "Kahveci", "Saraçhane",
	"Simkeş", "Mumhane", "Çömlekçi", "Kalaycı", "Mısırlı", "Tiryaki", "Güvercin", "Martı", "Sarmaşık", "Yasemin"]
const LACIVERT: Color = Color(0.08, 0.17, 0.42)
const KAHVE: Color = Color(0.36, 0.21, 0.11)
const KREM: Color = Color(0.98, 0.93, 0.78)

var w = null
static var AGACLAR: Array = []              # v246: kurulan cadde ağaçları [p, y0, yola, boy, tür] (yaprak3d.gd okur)
static var AGAC_SURUM: int = 0
var _mat: StandardMaterial3D = null
var _cam_mat: StandardMaterial3D = null
var _root: Node3D = null
var _merkez: Vector2 = Vector2(1e9, 1e9)
var _bolge: String = "?"
var _t: float = 0.46   # v467: denetim evresi dağıtıldı (12 sistem aynı karede yeniden kurulmasın)
var _veri: Dictionary = {}
var _yol: Array = []                         # {"ad": String, "kisa": String, "pts": Array[Vector2 m], "cum": Array[float]}
var _seg: Array = []                         # [Vector2 a, Vector2 b, int yol]
# HUD
var _hud: CanvasLayer = null
var _box: VBoxContainer = null
var _lbl: Label = null
var _alt: Label = null
var _hud_t: float = 0.0
var _hud_goster: float = 0.0
var _cur: String = ""
var _seen: Dictionary = {}
var _saat: float = 0.0


func setup(world) -> void:
	w = world
	if not ENABLED:
		set_process(false)
		return
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.85
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_cam_mat = StandardMaterial3D.new()
	_cam_mat.vertex_color_use_as_albedo = true
	_cam_mat.roughness = 0.2
	_cam_mat.emission_enabled = true
	_cam_mat.emission = Color(1.0, 0.82, 0.5)
	_cam_mat.emission_energy_multiplier = 0.0
	_cam_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var f: FileAccess = FileAccess.open("res://data/sokak_kimlik.json", FileAccess.READ)
	if f != null:
		var d = JSON.parse_string(f.get_as_text())
		if d is Dictionary:
			_veri = d
	if HUD_ON:
		_hud_kur()


# ---------------------------------------------------------------- veri
func _yollari_yukle() -> void:
	_yol.clear()
	_seg.clear()
	var atla: Array = _veri.get("atla", [])
	for r in Game.routes:
		if not (r is Dictionary):
			continue
		var rd: Dictionary = r
		if String(rd.get("k", "")) != "yol":
			continue
		var ad: String = String(rd.get("n", "")).strip_edges()
		if ad == "":
			continue
		var gec: bool = false
		for a in atla:
			if ad.findn(String(a)) >= 0:
				gec = true
				break
		if gec:
			continue
		var pts: Array = []
		var cum: Array = []
		var top: float = 0.0
		for q in rd.get("pts", []):
			var qa: Array = q
			if qa.size() < 2:
				continue
			var p: Vector2 = Vector2(float(qa[0]), float(qa[1])) * 6.0
			if not pts.is_empty():
				top += (pts[pts.size() - 1] as Vector2).distance_to(p)
			pts.append(p)
			cum.append(top)
		if pts.size() < 2:
			continue
		var yi: int = _yol.size()
		var kutu: Rect2 = Rect2(pts[0], Vector2.ZERO)
		for q2 in pts:
			kutu = kutu.expand(q2)
		_yol.append({"ad": ad, "kisa": _kisalt(ad), "pts": pts, "cum": cum, "kutu": kutu})   # v465: kutu = hızlı eleme
		for i in range(1, pts.size()):
			_seg.append([pts[i - 1], pts[i], yi])


func _kisalt(ad: String) -> String:
	var kis: Dictionary = _veri.get("kisaltma", {})
	var parca: PackedStringArray = ad.split(" ", false)
	var out: Array = []
	for p in parca:
		var ps: String = String(p)
		out.append(String(kis.get(ps, ps)))
	return " ".join(PackedStringArray(out))


static func buyuk(s: String) -> String:
	return s.replace("i", "İ").replace("ı", "I").to_upper()


# Varsayılan < semt < sokak.
func _kart(ad: String, pm: Vector2) -> Dictionary:
	var k: Dictionary = (_veri.get("varsayilan", {}) as Dictionary).duplicate()
	var sm: Dictionary = SEMT.at(int(floor(pm.x / 6.0)), int(floor(pm.y / 6.0)))
	if not sm.is_empty():
		var sk = (_veri.get("semt", {}) as Dictionary).get(String(sm.get("ad", "")), null)
		if sk is Dictionary:
			k.merge(sk, true)
	var yk = (_veri.get("sokak", {}) as Dictionary).get(ad, null)
	if yk is Dictionary:
		k.merge(yk, true)
	return k


# ---------------------------------------------------------------- döngü
func _process(delta: float) -> void:
	if w == null or w.main == null or w.city == null:
		return
	_saat += delta
	if _hud != null:
		_hud_adim(delta)
	_t -= delta
	if _t > 0.0:
		return
	_t = 1.0
	if Game.region != _bolge:
		_bolge = Game.region
		_yollari_yukle()
		_merkez = Vector2(1e9, 1e9)
	if _cam_mat != null:
		_cam_mat.emission_energy_multiplier = clampf((float(w.night_k) - 0.2) / 0.5, 0.0, 1.0) * 2.2
	if w.mekan != null and bool(w.mekan.inside):
		return
	var pm: Vector2 = w.main.player.position / PX
	if pm.distance_to(_merkez) > YENILE_M:
		_kur(pm)


# Cadde ekseninden n yönünde ilerleyip ilk bina yüzünü bulur: {tx, ty, s} (s: NB içinde binaya bakan yön) ya da {}.
func _yuz_bul(c: Vector2, n: Vector2) -> Dictionary:
	var city = w.city
	var onceki: Vector2i = Vector2i(int(floor(c.x / 6.0)), int(floor(c.y / 6.0)))
	var dd: float = 1.0
	while dd < 27.0:
		var q: Vector2 = c + n * dd
		dd += 0.75
		var tk: Vector2i = Vector2i(int(floor(q.x / 6.0)), int(floor(q.y / 6.0)))
		if tk == onceki:
			continue
		var t: int = int(city.t_at(tk.x, tk.y))
		if t == T_BUILD:
			var to: int = int(city.t_at(onceki.x, onceki.y))
			if to != T_ROAD and to != T_STREET:
				return {}
			var df: Vector2i = tk - onceki
			var s: int = NB.find(df)
			if s < 0:
				return {}
			# düz duvar: yanlardaki karolar da aynı türde ve arkalarında bina (köşe/kavşak değil)
			var yan: Vector2i = Vector2i(-df.y, df.x)
			if int(city.t_at(onceki.x + yan.x, onceki.y + yan.y)) != to or int(city.t_at(onceki.x - yan.x, onceki.y - yan.y)) != to:
				return {}
			if int(city.t_at(tk.x + yan.x, tk.y + yan.y)) != T_BUILD or int(city.t_at(tk.x - yan.x, tk.y - yan.y)) != T_BUILD:
				return {}
			return {"tx": onceki.x, "ty": onceki.y, "s": s, "t": to}
		if t != T_ROAD and t != T_STREET:
			return {}
		onceki = tk
	return {}


# Karo yüzünde (u: yüz boyunca, c: duvardan uzaklık) dünya noktası (m, xz) + yön vektörleri.
func _yer(tx: int, ty: int, s: int, u: float, c: float) -> Array:
	var p: Vector2 = Vector2.ZERO
	match s:
		0:
			p = Vector2(float(tx) * 6.0 + c, float(ty) * 6.0 + u)
		1:
			p = Vector2(float(tx) * 6.0 + 6.0 - c, float(ty) * 6.0 + u)
		2:
			p = Vector2(float(tx) * 6.0 + u, float(ty) * 6.0 + c)
		_:
			p = Vector2(float(tx) * 6.0 + u, float(ty) * 6.0 + 6.0 - c)
	var nv: Vector2i = NB[s]
	var yola: Vector3 = Vector3(-float(nv.x), 0.0, -float(nv.y))      # duvardan yola
	var boy: Vector3 = Vector3(0.0, 0.0, 1.0) if s < 2 else Vector3(1.0, 0.0, 0.0)
	return [p, yola, boy]


func _kur(pm: Vector2) -> void:
	_merkez = pm
	if _root != null:
		_root.queue_free()
	_root = Node3D.new()
	_root.name = "SokakKimlik"
	add_child(_root)
	AGACLAR = []
	AGAC_SURUM += 1
	var caps: Array = []
	if _yol.is_empty():
		Game.set_solids("sokak_kimlik", caps)
		return
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sc: SurfaceTool = SurfaceTool.new()
	sc.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sg: SurfaceTool = SurfaceTool.new()
	sg.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n_tac: int = 0
	var n_cam: int = 0
	var dolu: Dictionary = {}
	var city = w.city
	var ara: Rect2 = Rect2(pm - Vector2(R_KUR, R_KUR), Vector2(R_KUR, R_KUR) * 2.0)
	for yi in _yol.size():
		var y: Dictionary = _yol[yi]
		if y.has("kutu") and not (y["kutu"] as Rect2).grow(1.0).intersects(ara):
			continue                           # v465 akıcılık: yarıçapa hiç girmeyen cadde (eskiden bütün haritanın caddeleri adım adım geziliyordu)
		var pts: Array = y["pts"]
		var cum: Array = y["cum"]
		var toplam: float = float(cum[cum.size() - 1])
		var k: int = 0
		var seg_i: int = 1
		while float(k) * ADIM <= toplam:
			var d: float = float(k) * ADIM
			k += 1
			while seg_i < pts.size() - 1 and float(cum[seg_i]) < d:
				seg_i += 1
			var a: Vector2 = pts[seg_i - 1]
			var b: Vector2 = pts[seg_i]
			var sl: float = maxf(float(cum[seg_i]) - float(cum[seg_i - 1]), 0.001)
			var c: Vector2 = a.lerp(b, clampf((d - float(cum[seg_i - 1])) / sl, 0.0, 1.0))
			if c.distance_to(pm) > R_KUR:
				continue
			var yon: Vector2 = (b - a).normalized()
			var nrm: Vector2 = Vector2(-yon.y, yon.x)
			var kart: Dictionary = {}
			for taraf in 2:
				var sg_n: Vector2 = nrm if taraf == 0 else -nrm
				var yz: Dictionary = _yuz_bul(c, sg_n)
				if yz.is_empty():
					continue
				var tx: int = int(yz["tx"])
				var ty: int = int(yz["ty"])
				var s: int = int(yz["s"])
				var anahtar: Vector3i = Vector3i(tx, ty, s)
				if dolu.has(anahtar):
					continue
				dolu[anahtar] = true
				if kart.is_empty():
					kart = _kart(String(y["ad"]), c)
				var h: float = float(city._hash(tx * 37 + s * 11 + 5, ty * 19 + 23))
				var levha: bool = LEVHA_ON and (k + yi * 5) % LEVHA_ARA == 0 and taraf == (k / LEVHA_ARA + yi) % 2
				if levha:
					var r0: Array = _yer(tx, ty, s, 1.9, 1.15)
					_levha(st, r0, y, kart, c, caps)
					continue
				var yol_karo: bool = int(yz["t"]) == T_ROAD
				if not yol_karo:
					continue
				var tur: String = ""
				var agac: String = String(kart.get("agac", "yok"))
				var p_ag: float = float(kart.get("agac_sik", 0.0)) if agac != "yok" else 0.0
				var p_fe: float = float(kart.get("fener", 0.0))
				var p_sa: float = float(kart.get("saksi", 0.0))
				var p_ba: float = float(kart.get("bank", 0.0))
				if h < p_ag:
					tur = "agac"
				else:
					var h2: float = float(city._hash(tx * 13 + s * 3, ty * 41 + 7))
					if h2 < p_fe:
						tur = "fener"
					elif h2 < p_fe + p_sa:
						tur = "saksi"
					elif h2 < p_fe + p_sa + p_ba:
						tur = "bank"
				if tur == "":
					continue
				var u: float = 5.2 if tur == "agac" or tur == "fener" else 1.9
				var cc: float = {"agac": 1.0, "fener": 1.15, "saksi": 1.05, "bank": 0.45}[tur]
				var r1: Array = _yer(tx, ty, s, u, cc)
				var p1: Vector2 = r1[0]
				if tur != "fener" and not Game.nearest_venue(p1 * PX, 3.5 * PX).is_empty():
					continue                                 # dükkân kapısının önü boş kalsın
				match tur:
					"agac":
						_agac(st, sc, r1, agac, tx * 7 + ty * 3 + s, caps)
						n_tac += 1
					"fener":
						_fener(st, sg, r1, caps)
						n_cam += 1
					"saksi":
						_saksi(st, r1, tx * 5 + ty * 11 + s, caps)
					"bank":
						_bank(st, r1, caps)
	if ARA_LEVHA and LEVHA_ON:
		_ara_levhalar(st, pm, dolu, caps)
	Game.set_solids("sokak_kimlik", caps)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat
	mi.visibility_range_end = 150.0
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_root.add_child(mi)
	if n_tac > 0:
		var mt: MeshInstance3D = MeshInstance3D.new()
		mt.mesh = sc.commit()
		mt.material_override = AR.malzeme(_mat)          # v238: rüzgârda salınım + mevsim (agac_ruzgar3d.gd ENABLED)
		mt.visibility_range_end = 170.0
		mt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		_root.add_child(mt)
	if n_cam > 0:
		var mg: MeshInstance3D = MeshInstance3D.new()
		mg.mesh = sg.commit()
		mg.material_override = _cam_mat
		mg.visibility_range_end = 150.0
		mg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_root.add_child(mg)


# ---------------------------------------------------------------- mesh yardımcıları
func _y(p: Vector2) -> float:
	return TR3.at(p.x, p.y) + WALK_Y


func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, col: Color) -> void:
	for v in [a, b, c, a, c, d]:
		st.set_color(col)
		st.set_normal(n)
		st.add_vertex(v)


# Yönlü kutu: merkez c, boy ekseni bx (yatay birim), ölçü (boy, yükseklik, en).
func _kutu(st: SurfaceTool, c: Vector3, bx: Vector3, olcu: Vector3, col: Color) -> void:
	var ex: Vector3 = bx.normalized() * olcu.x * 0.5
	var ey: Vector3 = Vector3.UP * olcu.y * 0.5
	var ez: Vector3 = Vector3(-bx.z, 0.0, bx.x).normalized() * olcu.z * 0.5
	var eksen: Array = [[ex, ey, ez], [-ex, ey, -ez], [ez, ey, -ex], [-ez, ey, ex], [ey, ez, ex], [-ey, ez, -ex]]
	for e in eksen:
		var f: Vector3 = e[0]
		var u: Vector3 = e[1]
		var v: Vector3 = e[2]
		var m: Vector3 = c + f
		var sh: float = 0.82 + 0.18 * (f.normalized().y * 0.5 + 0.5)
		_quad(st, m - u - v, m - u + v, m + u + v, m + u - v, f.normalized(), Color(col.r * sh, col.g * sh, col.b * sh, col.a))


func _silindir(st: SurfaceTool, alt: Vector3, r0: float, r1: float, h: float, col: Color, n: int = 6) -> void:
	for i in n:
		var a0: float = TAU * float(i) / float(n)
		var a1: float = TAU * float(i + 1) / float(n)
		var d0: Vector3 = Vector3(cos(a0), 0.0, sin(a0))
		var d1: Vector3 = Vector3(cos(a1), 0.0, sin(a1))
		var nr: Vector3 = (d0 + d1).normalized()
		var sh: float = 0.8 + 0.2 * (nr.x * 0.5 + 0.5)
		_quad(st, alt + d0 * r0, alt + d1 * r0, alt + d1 * r1 + Vector3.UP * h, alt + d0 * r1 + Vector3.UP * h, nr, Color(col.r * sh, col.g * sh, col.b * sh))


func _topak(st: SurfaceTool, c: Vector3, rx: float, ry: float, col: Color, hs: int) -> void:
	var segs: int = 8
	var lats: Array = [-PI * 0.5, -0.6, 0.0, 0.6, PI * 0.5]
	var rows: Array = []
	for j in lats.size():
		var row: Array = []
		var la: float = lats[j]
		for i in segs:
			var an: float = TAU * float(i) / float(segs) + float(hs % 7) * 0.3
			var jit: float = 1.0
			if j > 0 and j < lats.size() - 1:
				jit = 0.8 + 0.35 * float(w.city._hash(hs * 7 + i, j * 13 + hs))
			row.append(c + Vector3(cos(an) * rx * cos(la) * jit, sin(la) * ry, sin(an) * rx * cos(la) * jit))
		rows.append(row)
	for j in lats.size() - 1:
		var ra: Array = rows[j]
		var rb: Array = rows[j + 1]
		for i in segs:
			var i2: int = (i + 1) % segs
			var p00: Vector3 = ra[i]
			var p01: Vector3 = ra[i2]
			var p10: Vector3 = rb[i]
			var p11: Vector3 = rb[i2]
			var nr: Vector3 = ((p00 + p01 + p10 + p11) * 0.25 - c).normalized()
			var sh: float = 0.68 + 0.32 * (nr.y * 0.5 + 0.5) + 0.07 * float(w.city._hash(hs + i, j + 3))
			_quad(st, p00, p01, p11, p10, nr, Color(col.r * sh, col.g * sh, col.b * sh))


# ---------------------------------------------------------------- eşyalar
func _agac(st: SurfaceTool, sc: SurfaceTool, r: Array, tur: String, hs: int, caps: Array) -> void:
	var p: Vector2 = r[0]
	var boy: Vector3 = r[2]
	var y0: float = _y(p)
	var b: Vector3 = Vector3(p.x, y0, p.y)
	AGACLAR.append([p, y0, r[1], boy, tur])
	# ızgaralı ağaç çukuru
	_kutu(st, b + Vector3(0, 0.005, 0), boy, Vector3(1.05, 0.02, 1.05), Color(0.36, 0.36, 0.37))
	_kutu(st, b + Vector3(0, 0.012, 0), boy, Vector3(0.85, 0.02, 0.85), Color(0.17, 0.14, 0.11))
	var oy: float = float(w.city._hash(hs, 71))
	match tur:
		"cinar":
			_silindir(st, b, 0.2, 0.15, 2.9, Color(0.6, 0.58, 0.48), 7)
			_topak(sc, b + Vector3(0.0, 4.9, 0.0), 2.3 + oy * 0.5, 1.6, Color(0.3, 0.45, 0.19), hs)
			_topak(sc, b + Vector3(0.7, 5.8, -0.4), 1.5, 1.1, Color(0.34, 0.5, 0.21), hs + 3)
		"ihlamur":
			_silindir(st, b, 0.16, 0.12, 2.3, Color(0.3, 0.25, 0.2), 6)
			_topak(sc, b + Vector3(0.0, 4.4, 0.0), 1.55 + oy * 0.3, 2.2, Color(0.22, 0.38, 0.17), hs)
		"akasya":
			_silindir(st, b, 0.12, 0.08, 2.6, Color(0.36, 0.31, 0.25), 6)
			_topak(sc, b + Vector3(0.0, 3.9, 0.0), 1.9 + oy * 0.4, 0.85, Color(0.43, 0.54, 0.24), hs)
			_topak(sc, b + Vector3(-0.5, 4.4, 0.3), 1.2, 0.6, Color(0.47, 0.57, 0.27), hs + 5)
		_:
			# palmiye: boğumlu gövde + sarkık yapraklar
			var h: float = 5.2 + oy * 1.2
			for i in 6:
				var col: Color = Color(0.45, 0.36, 0.26) if i % 2 == 0 else Color(0.4, 0.32, 0.23)
				_silindir(st, b + Vector3(0, h * float(i) / 6.0, 0), 0.24 - float(i) * 0.015, 0.22 - float(i) * 0.015, h / 6.0, col, 7)
			var tepe: Vector3 = b + Vector3(0, h, 0)
			for i in 9:
				var an: float = TAU * float(i) / 9.0 + oy
				var dir: Vector3 = Vector3(cos(an), 0.0, sin(an))
				var yan: Vector3 = Vector3(-dir.z, 0.0, dir.x) * 0.28
				var orta: Vector3 = tepe + dir * 1.3 + Vector3(0, 0.35, 0)
				var uc: Vector3 = tepe + dir * 2.5 + Vector3(0, -0.6, 0)
				var yc: Color = Color(0.26, 0.42, 0.18, 0.5) if i % 2 == 0 else Color(0.3, 0.47, 0.2, 0.5)   # a 0.5: palmiye işareti (v238)
				_quad(sc, tepe, orta + yan, uc, orta - yan, Vector3.UP, yc)
	caps.append([Vector2(p.x, p.y - 0.01) * PX, Vector2(p.x, p.y + 0.01) * PX, 0.24 * PX])


func _fener(st: SurfaceTool, sg: SurfaceTool, r: Array, caps: Array) -> void:
	var p: Vector2 = r[0]
	var boy: Vector3 = r[2]
	var b: Vector3 = Vector3(p.x, _y(p), p.y)
	var kara: Color = Color(0.09, 0.1, 0.1)
	_kutu(st, b + Vector3(0, 0.25, 0), boy, Vector3(0.34, 0.5, 0.34), kara)
	_silindir(st, b + Vector3(0, 0.5, 0), 0.07, 0.05, 2.9, kara, 6)
	_kutu(st, b + Vector3(0, 3.42, 0), boy, Vector3(0.26, 0.06, 0.26), kara)
	_kutu(sg, b + Vector3(0, 3.67, 0), boy, Vector3(0.28, 0.42, 0.28), Color(0.95, 0.88, 0.62))
	_kutu(st, b + Vector3(0, 3.92, 0), boy, Vector3(0.4, 0.07, 0.4), kara)
	_kutu(st, b + Vector3(0, 4.02, 0), boy, Vector3(0.18, 0.14, 0.18), kara)
	caps.append([Vector2(p.x, p.y - 0.01) * PX, Vector2(p.x, p.y + 0.01) * PX, 0.18 * PX])


func _saksi(st: SurfaceTool, r: Array, hs: int, caps: Array) -> void:
	var p: Vector2 = r[0]
	var boy: Vector3 = r[2]
	var b: Vector3 = Vector3(p.x, _y(p), p.y)
	_kutu(st, b + Vector3(0, 0.25, 0), boy, Vector3(1.2, 0.5, 0.55), Color(0.72, 0.7, 0.66))
	_kutu(st, b + Vector3(0, 0.51, 0), boy, Vector3(1.08, 0.03, 0.45), Color(0.24, 0.17, 0.11))
	# kış süsü: süs lahanası (mor/beyaz) + menekşe
	var renk: Array = [Color(0.56, 0.3, 0.58), Color(0.9, 0.88, 0.9), Color(0.33, 0.52, 0.28), Color(0.95, 0.8, 0.2), Color(0.5, 0.26, 0.62)]
	for i in 5:
		var off: float = -0.42 + float(i) * 0.21
		var col: Color = renk[(i + hs) % renk.size()]
		var rr: float = 0.14 if i % 2 == 0 else 0.1
		_topak(st, b + boy * off + Vector3(0, 0.58, 0), rr, rr * 0.7, col, hs + i)
	caps.append([(p - Vector2(boy.x, boy.z) * 0.45) * PX, (p + Vector2(boy.x, boy.z) * 0.45) * PX, 0.3 * PX])


func _bank(st: SurfaceTool, r: Array, caps: Array) -> void:
	var p: Vector2 = r[0]
	var yola: Vector3 = r[1]
	var boy: Vector3 = r[2]
	var b: Vector3 = Vector3(p.x, _y(p), p.y)
	var demir: Color = Color(0.12, 0.13, 0.12)
	var tahta: Color = Color(0.55, 0.36, 0.2)
	for s in [-0.7, 0.7]:
		_kutu(st, b + boy * float(s) + Vector3(0, 0.22, 0), boy, Vector3(0.06, 0.44, 0.45), demir)
		_kutu(st, b + boy * float(s) - yola * 0.2 + Vector3(0, 0.66, 0), boy, Vector3(0.05, 0.48, 0.05), demir)
	for i in 3:
		_kutu(st, b + yola * (-0.13 + float(i) * 0.13) + Vector3(0, 0.46, 0), boy, Vector3(1.7, 0.04, 0.1), tahta)
	for i in 2:
		_kutu(st, b - yola * 0.21 + Vector3(0, 0.66 + float(i) * 0.17, 0), boy, Vector3(1.7, 0.1, 0.035), tahta)
	caps.append([(p - Vector2(boy.x, boy.z) * 0.75) * PX, (p + Vector2(boy.x, boy.z) * 0.75) * PX, 0.25 * PX])


func _levha(st: SurfaceTool, r: Array, y: Dictionary, kart: Dictionary, c: Vector2, caps: Array) -> void:
	var p: Vector2 = r[0]
	var yola: Vector3 = r[1]
	var boy: Vector3 = r[2]
	var b: Vector3 = Vector3(p.x, _y(p), p.y)
	var kahve: bool = String(kart.get("levha", "lacivert")) == "kahve"
	var zemin: Color = KAHVE if kahve else LACIVERT
	var yazi: Color = KREM if kahve else Color(1, 1, 1)
	_silindir(st, b, 0.045, 0.04, 2.95, Color(0.62, 0.64, 0.66), 6)
	var m: Vector3 = b + Vector3(0, 2.62, 0)
	_kutu(st, m, boy, Vector3(1.12, 0.36, 0.025), yazi)                # kenar çerçevesi
	_kutu(st, m, boy, Vector3(1.06, 0.3, 0.04), zemin)
	_kutu(st, m + Vector3(0, 0.08, 0), boy, Vector3(1.0, 0.008, 0.045), yazi)   # üst bant çizgisi
	caps.append([Vector2(p.x, p.y - 0.01) * PX, Vector2(p.x, p.y + 0.01) * PX, 0.12 * PX])
	var ad: String = buyuk(String(y["kisa"]))
	var sm: Dictionary = SEMT.at(int(floor(c.x / 6.0)), int(floor(c.y / 6.0)))
	var ust: String = buyuk(String(sm.get("ad", ""))) if not sm.is_empty() else ""
	var px_b: float = minf(0.0042, 0.96 / (maxf(float(ad.length()), 1.0) * 64.0 * 0.62))
	for yuz in 2:
		var nr: Vector3 = yola if yuz == 0 else -yola
		_yazi(ad, m + nr * 0.025 + Vector3(0, -0.035, 0), nr, 64, px_b, yazi)
		if ust != "":
			_yazi(ust, m + nr * 0.025 + Vector3(0, 0.115, 0), nr, 32, 0.0016, yazi)


# Adsız ara sokaklar (STREET karosu): hücre başına en çok bir levha; ad sokak eksenine göre (dikey sokakta sütun, yatayda
# satır) karmadan, böylece aynı sokak boyunca hep aynı ad okunur.
func _ara_levhalar(st: SurfaceTool, pm: Vector2, dolu: Dictionary, caps: Array) -> void:
	var city = w.city
	var hm: float = float(ARA_HUCRE) * 6.0
	var c0: Vector2i = Vector2i(int(floor((pm.x - ARA_R) / hm)), int(floor((pm.y - ARA_R) / hm)))
	var c1: Vector2i = Vector2i(int(floor((pm.x + ARA_R) / hm)), int(floor((pm.y + ARA_R) / hm)))
	for cy in range(c0.y, c1.y + 1):
		for cx in range(c0.x, c1.x + 1):
			if float(city._hash(cx * 43 + 7, cy * 59 + 13)) > ARA_P:
				continue
			var bul: Dictionary = {}
			var en: float = -1.0
			for ty in range(cy * ARA_HUCRE, cy * ARA_HUCRE + ARA_HUCRE):
				for tx in range(cx * ARA_HUCRE, cx * ARA_HUCRE + ARA_HUCRE):
					if int(city.t_at(tx, ty)) != T_STREET:
						continue
					for s in 4:
						var nv: Vector2i = NB[s]
						if int(city.t_at(tx + nv.x, ty + nv.y)) != T_BUILD:
							continue
						var yan: Vector2i = Vector2i(-nv.y, nv.x)
						if int(city.t_at(tx + yan.x, ty + yan.y)) != T_STREET or int(city.t_at(tx - yan.x, ty - yan.y)) != T_STREET:
							continue
						if int(city.t_at(tx + nv.x + yan.x, ty + nv.y + yan.y)) != T_BUILD or int(city.t_at(tx + nv.x - yan.x, ty + nv.y - yan.y)) != T_BUILD:
							continue
						var hh: float = float(city._hash(tx * 29 + s, ty * 31 + 5))
						if hh > en:
							en = hh
							bul = {"tx": tx, "ty": ty, "s": s}
			if bul.is_empty():
				continue
			var anahtar: Vector3i = Vector3i(int(bul["tx"]), int(bul["ty"]), int(bul["s"]))
			if dolu.has(anahtar):
				continue
			dolu[anahtar] = true
			var sb: int = int(bul["s"])
			var eksen: int = int(bul["tx"]) * 2 if sb < 2 else int(bul["ty"]) * 2 + 1
			var ai: int = int(float(city._hash(eksen * 7 + 3, eksen * 13 + 101)) * 9973.0) % ARA_AD.size()
			var r0: Array = _yer(int(bul["tx"]), int(bul["ty"]), sb, 1.9, 1.15)
			var p0: Vector2 = r0[0]
			if p0.distance_to(pm) > ARA_R:
				continue
			_levha(st, r0, {"kisa": "%s Sk." % String(ARA_AD[ai])}, _kart("", p0), p0, caps)


func _yazi(t: String, p: Vector3, nr: Vector3, fs: int, px: float, col: Color) -> void:
	var lb: Label3D = Label3D.new()
	lb.font = FONT
	lb.font_size = fs
	lb.pixel_size = px
	lb.outline_size = 0
	lb.modulate = col
	lb.double_sided = false
	lb.shaded = false
	lb.text = t
	lb.visibility_range_end = 45.0
	lb.position = p
	lb.basis = Basis.looking_at(-nr, Vector3.UP)
	_root.add_child(lb)


# ---------------------------------------------------------------- HUD: cadde adı
func _hud_kur() -> void:
	_hud = CanvasLayer.new()
	_hud.layer = 5
	add_child(_hud)
	_box = VBoxContainer.new()
	_box.alignment = BoxContainer.ALIGNMENT_END
	_box.modulate.a = 0.0
	_hud.add_child(_box)
	_lbl = S.label("", 24, S.TEXT, "Bold")
	_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_lbl.add_theme_constant_override("outline_size", 7)
	_lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	_box.add_child(_lbl)
	_alt = S.label("", 14, Color(0.8, 0.86, 1.0), "SemiBold")
	_alt.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_alt.add_theme_constant_override("outline_size", 5)
	_alt.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	_box.add_child(_alt)


func _hud_adim(delta: float) -> void:
	if _hud_goster > 0.0:
		_hud_goster -= delta
		_box.modulate.a = clampf(minf((HUD_SURE - _hud_goster) * 3.0, _hud_goster * 1.2), 0.0, 1.0)
		var vp: Vector2 = get_viewport().get_visible_rect().size
		_box.reset_size()
		_box.position = Vector2(vp.x - _box.size.x - 36.0, vp.y - _box.size.y - 96.0)
	elif _box.modulate.a > 0.0:
		_box.modulate.a = 0.0
	_hud_t -= delta
	if _hud_t > 0.0:
		return
	_hud_t = 0.5
	if Game.paused or (_seg.is_empty() and not (ARA_LEVHA and ARA_HUD)):
		return
	if w.mekan != null and bool(w.mekan.inside):
		return
	var pm: Vector2 = w.main.player.position / PX
	var en: float = 10.0
	var bul: int = -1
	for sgm in _seg:
		var a: Vector2 = sgm[0]
		var b: Vector2 = sgm[1]
		if absf(a.x - pm.x) > 300.0 and absf(b.x - pm.x) > 300.0:
			continue
		var q: Vector2 = Geometry2D.get_closest_point_to_segment(pm, a, b)
		var dd: float = q.distance_to(pm)
		if dd < en:
			en = dd
			bul = int(sgm[2])
	if bul < 0:
		if ARA_LEVHA and ARA_HUD:
			_ara_hud(pm)
		else:
			_cur = ""
		return
	var ad: String = String((_yol[bul] as Dictionary)["ad"])
	if ad == _cur:
		return
	_cur = ad
	if _seen.has(ad) and _saat - float(_seen[ad]) < 25.0:
		return
	_seen[ad] = _saat
	_lbl.text = String((_yol[bul] as Dictionary)["kisa"])
	_alt.text = String(_kart(ad, pm).get("not", ""))
	_hud_goster = HUD_SURE


# v272: oyuncu adsız bir ara sokaktaysa (sokak karosu, en az 3 karo süren hat) levhadaki adı HUD'da göster.
# Ad, _ara_levhalar ile aynı karmadan çıkar: sokak z boyunca uzanıyorsa sütun (tx), x boyunca uzanıyorsa satır (ty).
func _ara_hud(pm: Vector2) -> void:
	var city = w.city
	if city == null:
		_cur = ""
		return
	var tx: int = int(floor(pm.x / 6.0))
	var ty: int = int(floor(pm.y / 6.0))
	if int(city.t_at(tx, ty)) != T_STREET:
		_cur = ""
		return
	var zb: int = 0
	var xb: int = 0
	for k in [-2, -1, 1, 2]:
		var kk: int = k
		if int(city.t_at(tx, ty + kk)) == T_STREET:
			zb += 1
		if int(city.t_at(tx + kk, ty)) == T_STREET:
			xb += 1
	if maxi(zb, xb) < 2 or zb == xb:
		return                                     # kavşak ya da kısa parça: önceki adı koru
	var eksen: int = tx * 2 if zb > xb else ty * 2 + 1
	var ai: int = int(float(city._hash(eksen * 7 + 3, eksen * 13 + 101)) * 9973.0) % ARA_AD.size()
	var kisa: String = "%s Sk." % String(ARA_AD[ai])
	var ad: String = "ara:" + kisa
	if ad == _cur:
		return
	_cur = ad
	if _seen.has(ad) and _saat - float(_seen[ad]) < 25.0:
		return
	_seen[ad] = _saat
	_lbl.text = kisa
	_alt.text = String(ARA_NOT[absi(eksen) % ARA_NOT.size()])
	_hud_goster = HUD_SURE
