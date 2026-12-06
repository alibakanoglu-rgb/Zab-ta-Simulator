extends Node3D
# v261 D-KAT2 (b): Ofis katlarının akşam ışığı türe göre (kat_tabela3d ofis katları).
#  * kat_tabela3d her ofis katının folyolu pencerelerini OFIS'e kaydeder (karo + kenar + kat → dünya dörtgenleri).
#  * Akşam (hava kararınca) mesai bitene kadar o pencereler türün ışığıyla yanar: etüt merkezi / diş kliniği / dil okulu /
#    fizik tedavi soğuk beyaz floresan (tavanda armatür çizgisi; dershanede bir tüp titrer), avukat / müşavir / tercüme /
#    yayınevi / mimar sıcak sarı masa lambası, kuaför pembemsi sıcak, ötekiler nötr. Folyo bandı arkadan aydınlanır.
#  * Bazı pencerelerde masa başında kişi silueti (baş + omuz).
#  * Kapanış: etüt 22.00, dil 21.30, kuaför 21.00, diş 20.30, fizik 20.00, öteki ofisler 19.30 (her ofiste ±, bazıları erken
#    kaçar). Elektrik kesintisi alanında yanmaz.
#  * Yalnız oyuncunun 110 m çevresi; değişince tek mesh yeniden kurulur (2 sn'de bir denetim).
# KAPATMA: ENABLED = false → kayıt tutulmaz, ofis pencereleri apartman pencereleri gibi (city.gdshader) yanar.
# v292 D-OLAY2 kalan "kat_tabela ofis kutularının gece sönmesi": ofis katının ışıklı kutu tabelası artık gerçekten ışıklı.
#  Hava kararınca yanar (ofis kapansa da), gece yarısına doğru zaman saatiyle söner (her tabela 22.45-00.00 arası kendi
#  saatinde; bazıları "unutulmuş", sabaha dek yanar), kesinti alanında hiç yanmaz. Kutunun yüzüne arkadan aydınlanan
#  zemin rengi + kenarlarda hafif koyu ışık düşüşü; bazı eski kutularda floresanın biri yanmaz (üst yarısı koyu).
#  KAPATMA: TABELA_ON = false.
const TABELA_ON: bool = true

const ENABLED: bool = true
const PX: float = 8.0
const R_M: float = 110.0
const EK = preload("res://world3d/elektrik_kesinti3d.gd")
const KAPANIS: Dictionary = {"ETÜT MERKEZİ": 22.0, "DİL OKULU": 21.5, "KUAFÖR": 21.0, "DİŞ KLİNİĞİ": 20.5, "FİZİK TEDAVİ": 20.0}
const SOGUK: Array = ["ETÜT MERKEZİ", "DİŞ KLİNİĞİ", "DİL OKULU", "FİZİK TEDAVİ", "DİYETİSYEN"]
const SICAK: Array = ["AVUKAT", "MALİ MÜŞAVİR", "TERCÜME", "YAYINEVİ", "MİMARLIK"]

# Vector3i(tx, ty, s*8+kat) → {"r": bölge, "ad": pano kısa adı, "c": tür rengi, "m": Vector2 merkez (m), "q": [[a,b,c,d]...] pencere, "f": [...] folyo}
static var OFIS: Dictionary = {}

var w = null
var _t: float = 0.0
var _an: float = 0.0
var _imza: String = ""
var _mi: MeshInstance3D = null
var _mi_tit: MeshInstance3D = null
var _mat_tit: StandardMaterial3D = null


static func kaydet(b, s: int, fl: int, ad: String, renk: Color, pencereler: Array, tabela: Array = []) -> void:
	if not ENABLED or (pencereler.is_empty() and (tabela.is_empty() or not TABELA_ON)):
		return
	var tx: int = int(floor(b._x0 / 6.0))
	var ty: int = int(floor(b._z0 / 6.0))
	var kb: float = float(b._kb)
	var q: Array = []
	var f: Array = []
	var mx: Vector3 = Vector3.ZERO
	for p in pencereler:
		var pa: Array = p                     # [u0, u1, folyo alt, folyo üst, pencere üst]
		var u0: float = float(pa[0])
		var u1: float = float(pa[1])
		var up: Vector3 = Vector3(0.0, kb, 0.0)
		q.append([b._p(s, u0, 0.034, float(pa[3])) + up, b._p(s, u1, 0.034, float(pa[3])) + up,
			b._p(s, u1, 0.034, float(pa[4])) + up, b._p(s, u0, 0.034, float(pa[4])) + up])
		f.append([b._p(s, u0, 0.032, float(pa[2])) + up, b._p(s, u1, 0.032, float(pa[2])) + up,
			b._p(s, u1, 0.032, float(pa[3]) - 0.05) + up, b._p(s, u0, 0.032, float(pa[3]) - 0.05) + up])
		mx += (q[q.size() - 1][0] as Vector3)
	var dis: Vector3 = (b._p(s, 0.0, 1.0, 0.0) - b._p(s, 0.0, 0.0, 0.0)).normalized()
	var tq: Array = []
	if TABELA_ON and tabela.size() == 5:
		var up2: Vector3 = Vector3(0.0, kb, 0.0)
		var tu0: float = float(tabela[0])
		var tu1: float = float(tabela[1])
		var td: float = float(tabela[2])
		var ty0: float = float(tabela[3])
		var ty1: float = float(tabela[4])
		tq = [b._p(s, tu0, td, ty0) + up2, b._p(s, tu1, td, ty0) + up2, b._p(s, tu1, td, ty1) + up2, b._p(s, tu0, td, ty1) + up2]
	if pencereler.is_empty():
		if tq.is_empty():
			return
		mx = ((tq[0] as Vector3) + (tq[2] as Vector3)) * 0.5
	else:
		mx /= float(pencereler.size())
	OFIS[Vector3i(tx, ty, s * 8 + fl)] = {"r": String(Game.region), "ad": ad, "c": renk, "m": Vector2(mx.x, mx.z), "q": q, "f": f, "n": dis,
		"h": float(hash(Vector3i(tx, ty, s * 8 + fl)) % 1000) / 1000.0, "t": tq}


func setup(world) -> void:
	w = world
	if not ENABLED:
		set_process(false)
		return
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mi = MeshInstance3D.new()
	_mi.material_override = m
	_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mi)
	_mat_tit = StandardMaterial3D.new()
	_mat_tit.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat_tit.vertex_color_use_as_albedo = true
	_mat_tit.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mi_tit = MeshInstance3D.new()
	_mi_tit.material_override = _mat_tit
	_mi_tit.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mi_tit)


func _isik_rengi(ad: String) -> Color:
	if SOGUK.has(ad):
		return Color(0.86, 0.93, 1.0)
	if SICAK.has(ad):
		return Color(1.0, 0.82, 0.52)
	if ad == "KUAFÖR":
		return Color(1.0, 0.8, 0.78)
	return Color(0.97, 0.94, 0.84)


func _process(delta: float) -> void:
	if w == null or w.main == null:
		return
	_an += delta
	if _mi_tit.visible:
		# dershanenin bozuk floresanı: ara ara söner, çıtırdar
		var k: float = 1.0
		var ph: float = fmod(_an, 5.3)
		if ph > 4.2:
			k = 0.35 + (0.65 if fmod(_an * 13.0, 1.0) >= 0.5 else 0.0)
		_mat_tit.albedo_color = Color(k, k, k)
	_t -= delta
	if _t > 0.0:
		return
	_t = 2.0
	var h: float = Game.hour()
	var gece: float = clampf(float(w.night_k), 0.0, 1.0)
	var icerde: bool = w.mekan != null and bool(w.mekan.inside)
	var liste: Array = []
	var tliste: Array = []
	if gece > 0.35 and (h >= 15.0 or (TABELA_ON and h < 7.0)) and not icerde:
		var pm: Vector2 = w.main.player.position / PX
		for k in OFIS:
			var e: Dictionary = OFIS[k]
			if String(e["r"]) != String(Game.region):
				continue
			var m: Vector2 = e["m"]
			if absf(m.x - pm.x) > R_M or absf(m.y - pm.y) > R_M:
				continue
			var hh: float = float(e["h"])
			if EK.karanlik(m):
				continue
			if TABELA_ON and not (e.get("t", []) as Array).is_empty():
				var t_kap: float = 22.75 + 1.25 * fposmod(hh * 3.7, 1.0)
				if hh > 0.9 or (h >= 15.0 and h < t_kap):
					tliste.append(k)                # hh > 0.9: zaman saati bozuk, sabaha dek yanar
			if (e["q"] as Array).is_empty() or h < 15.0:
				continue
			var kap: float = float(KAPANIS.get(String(e["ad"]), 19.5))
			kap += (hh - 0.5) * 1.0
			if hh < 0.2:
				kap -= 1.5                     # bu ofis erken kaçar
			if h >= kap:
				continue
			liste.append(k)
	liste.sort()
	tliste.sort()
	var imza: String = str(liste) + "|" + str(tliste)
	if imza == _imza:
		return
	_imza = imza
	_kur(liste, tliste)


func _dortgen(st: SurfaceTool, q: Array, alt: Color, ust: Color) -> void:
	var a: Vector3 = q[0]
	var b: Vector3 = q[1]
	var c: Vector3 = q[2]
	var d: Vector3 = q[3]
	st.set_color(alt)
	st.add_vertex(a)
	st.add_vertex(b)
	st.set_color(ust)
	st.add_vertex(c)
	st.set_color(alt)
	st.add_vertex(a)
	st.set_color(ust)
	st.add_vertex(c)
	st.add_vertex(d)


# q dörtgeninin (a alt-sol, b alt-sağ, c üst-sağ, d üst-sol) içinde oransal alt dörtgen
func _ic(q: Array, nd: Vector3, u0: float, u1: float, v0: float, v1: float) -> Array:
	var a: Vector3 = q[0]
	var b: Vector3 = q[1]
	var d: Vector3 = q[3]
	var ux: Vector3 = b - a
	var vy: Vector3 = d - a
	var n: Vector3 = nd * 0.004
	return [a + ux * u0 + vy * v0 + n, a + ux * u1 + vy * v0 + n, a + ux * u1 + vy * v1 + n, a + ux * u0 + vy * v1 + n]


func _kur(liste: Array, tliste: Array = []) -> void:
	if liste.is_empty() and tliste.is_empty():
		_mi.mesh = null
		_mi_tit.mesh = null
		_mi_tit.visible = false
		return
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st2: SurfaceTool = SurfaceTool.new()
	st2.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tit_var: bool = false
	for k in liste:
		var e: Dictionary = OFIS[k]
		var ad: String = String(e["ad"])
		var ik: Color = _isik_rengi(ad)
		var tc: Color = e["c"]
		var qs: Array = e["q"]
		var hh: float = float(e["h"])
		var nd: Vector3 = e["n"]
		for i in qs.size():
			var q: Array = qs[i]
			var tit: bool = ad == "ETÜT MERKEZİ" and i == 0 and not tit_var
			var hedef: SurfaceTool = st2 if tit else st
			if tit:
				tit_var = true
			_dortgen(hedef, q, ik * 0.72, ik * 0.95)
			# tavanda armatür / sıcak ofiste abajur ışığı
			if SICAK.has(ad):
				_dortgen(hedef, _ic(q, nd, 0.55, 0.8, 0.05, 0.3), Color(1.0, 0.92, 0.7), Color(1.0, 0.95, 0.8))
			else:
				_dortgen(hedef, _ic(q, nd, 0.1, 0.9, 0.86, 0.93), Color(1, 1, 1), Color(1, 1, 1))
			# masa başında siluet (pencerelerin bir kısmında)
			var sh: float = fposmod(hh * 7.3 + float(i) * 0.37, 1.0)
			if sh < 0.45:
				var cx: float = 0.3 + sh
				var gol: Color = Color(0.1, 0.1, 0.12)
				_dortgen(st, _ic(q, nd, cx - 0.16, cx + 0.16, 0.0, 0.22), gol, gol)
				_dortgen(st, _ic(q, nd, cx - 0.07, cx + 0.07, 0.22, 0.42), gol, gol)
		# folyo arkadan aydınlanır
		var fl: Color = tc.lerp(ik, 0.35)
		for fq in e["f"]:
			_dortgen(st, fq, fl * 0.75, fl * 0.9)
	# v292 ışıklı kutu tabelalar: zemin rengi arkadan aydınlanmış, kenarlara doğru hafif düşüş
	for k2 in tliste:
		var e2: Dictionary = OFIS[k2]
		var tq: Array = e2["t"]
		var nd2: Vector3 = e2["n"]
		var bg: Color = e2["c"]
		var ac: Color = bg.lerp(Color(1.0, 0.98, 0.92), 0.25) * 1.35
		var kenar: Color = ac * 0.82
		var yarim: bool = fposmod(float(e2["h"]) * 11.3, 1.0) < 0.15     # floresanın biri yanmıyor
		_dortgen(st, _ic(tq, nd2, 0.0, 1.0, 0.0, 0.5), kenar, ac)
		_dortgen(st, _ic(tq, nd2, 0.0, 1.0, 0.5, 1.0), (bg * 0.55) if yarim else ac, (bg * 0.45) if yarim else kenar)
	_mi.mesh = st.commit()
	if tit_var:
		_mi_tit.mesh = st2.commit()
		_mi_tit.visible = true
	else:
		_mi_tit.mesh = null
		_mi_tit.visible = false
