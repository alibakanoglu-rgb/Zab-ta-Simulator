extends Node3D
# v185 D-REKLAM: Kent reklamı ve kaçak afiş (tarif: YAPILACAKLAR "D-REKLAM", docs/detay-gecesi.md §6).
#  * (b) Cadde kenarı reklam panoları: geniş caddelerde (yol karosu, bir yanı bina, karşısı yol/sokak) ~96 m'lik hücre başına
#    en fazla bir pano: %70 CLP (kaldırım kenarında 1.2 × 1.8 m, iki yüzlü) ya da %30 megalight (3.2 × 2.4 m, iki ayak üstünde).
#    Yüzler arkadan ışıklı (gölgesiz, ışıklı malzeme), parodi markalar data/duvar_reklamlari.json'dan. Pano yola paralel,
#    bordür çizgisinde; mekân kapısına 10 m'den yakın, lamba karosu ve kavşak karosu (iki yanı yol) aday değil.
#  * (f) Kaçak afiş/ilan: binaların sokak cephesinde ~36 m'lik hücrelerin bir kısmında 3-6 kâğıtlık ilan kümesi (kayıp kedi,
#    nakliyat, özel ders...). E: sök (3 gün temiz kalır) ya da tutanak (ilan sahibine ceza). Panolarda E: ruhsat/ölçü denetimi
#    (bazıları ruhsatsız).
#  * Yalnız oyuncunun 240 m (pano) / 110 m (afiş) çevresi kurulur; oyuncu 70 m yürüyünce yeniden kurulur. Çarpışma: Game "reklam".
# KAPATMA: ENABLED = false.

const ENABLED: bool = true
const VM = preload("res://world3d/vehicle_mesh.gd")
const TR3 = preload("res://world3d/terrain3d.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const PX: float = 8.0
const T_STREET: int = 1
const T_BUILD: int = 3
const T_ROAD: int = 5
const T_LOCKED: int = 9
const NB: Array = [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]
const HUCRE: int = 16
const AF_HUCRE: int = 6
const R_PANO: float = 240.0
const R_AFIS: float = 110.0
const YENILE_M: float = 70.0
const WALK_Y: float = 0.15
static var PANOLAR: Array = []               # v264: [Vector3 yüz merkezi (dünya), yükseklik (yerden), Color fon, Vector2 p] (islak_yansima3d okur)
const ILAN: Array = [
	["KAYIP KEDİ", "Adı Pamuk. Beyaz, bir gözü mavi. Bulana ödül: sonsuz minnet."],
	["EVDEN EVE NAKLİYAT", "Asansörlü, sigortalı, sabırlı. 5. kat ve piyano: ek ücret."],
	["ÖZEL DERS", "Matematik, fizik, hayat. İlk ders ücretsiz, ikinci ders de pazarlıkla."],
	["ARABESK GECESİ", "Cuma 21.00, Kumkapı. Giriş serbest, çıkış duygusal."],
	["KİRALIK 1+1", "Metroya yürüme mesafesi (koşarak 5 dk). Depozito 3 kira."],
	["ESKİ EŞYA ALINIR", "Hurda, bakır, eski radyo, anılar. Peşin para."],
	["TAMİRCİ", "Çamaşır makinesi, buzdolabı, kombi. Kalp kırıkları için başka numara."],
	["SU KESİNTİSİ DUYURUSU", "Tarih: 2019. Kimse sökmemiş, herkes okumuş."],
	["KURS: GİTAR", "3 ayda gitar. 6 ayda komşularla barışma."],
	["İŞ İLANI", "Garson aranıyor. Tecrübe şart değil, tepsi taşıma yeteneği şart."]]

var w = null                                 # world3d.gd
var _mat: StandardMaterial3D
var _isik: StandardMaterial3D
var _root: Node3D = null
var _merkez: Vector2 = Vector2(1e9, 1e9)     # son kurulum merkezi (m)
var _bolge: String = ""
var _t: float = 0.04   # v467: denetim evresi dağıtıldı (12 sistem aynı karede yeniden kurulmasın)
var _hucre: Dictionary = {}                  # Vector2i → aday Dictionary (boş = yok)
var _afh: Dictionary = {}                    # afiş hücreleri
var _reklam: Array = []
var _nokta: Array = []                       # {"p": Vector2 m, "tur": "pano"/"afis", "k": String, "i": int, "ruhsat": bool, "mega": bool}


func setup(world) -> void:
	w = world
	if not ENABLED:
		return
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.75
	_isik = StandardMaterial3D.new()
	_isik.vertex_color_use_as_albedo = true
	_isik.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var d: Dictionary = Game.load_dict("res://data/duvar_reklamlari.json")
	var rl = d.get("reklamlar", [])
	if rl is Array:
		_reklam = rl
	if _reklam.is_empty():
		_reklam = [{"marka": "TURKCEL", "slogan": "Çekmeyen yer kalmadı", "renk": "#1f4e9c", "yazi_renk": "#ffd23f"}]


func _process(delta: float) -> void:
	if not ENABLED or w == null or w.main == null or w.city == null:
		return
	_t -= delta
	if _t > 0.0:
		return
	_t = 1.0
	if Game.region != _bolge:
		_bolge = Game.region
		_hucre.clear()
		_afh.clear()
		_merkez = Vector2(1e9, 1e9)
	var pm: Vector2 = w.main.player.position / PX
	if w.mekan != null and bool(w.mekan.inside):
		return
	if pm.distance_to(_merkez) > YENILE_M:
		_kur(pm)


func _ruhsatli(tx: int, ty: int) -> bool:
	return float(w.city._hash(tx * 3 + 11, ty * 7 + 5)) > 0.28


# ---------- aday seçimi ----------
func _pano_aday(cx: int, cy: int) -> Dictionary:
	var key: Vector2i = Vector2i(cx, cy)
	if _hucre.has(key):
		return _hucre[key]
	var c = w.city
	var best: Dictionary = {}
	var bh: float = -1.0
	for ty in range(cy * HUCRE, cy * HUCRE + HUCRE):
		for tx in range(cx * HUCRE, cx * HUCRE + HUCRE):
			if int(c.t_at(tx, ty)) != T_ROAD or (tx * 7 + ty * 3) % 4 == 0:
				continue
			for s in 4:
				var nv: Vector2i = NB[s]
				var bt: int = int(c.t_at(tx + nv.x, ty + nv.y))
				if bt != T_BUILD and bt != T_LOCKED:
					continue
				var ka: int = int(c.t_at(tx - nv.x, ty - nv.y))
				if ka != T_ROAD and ka != T_STREET:
					continue
				var yan1: Vector2i = Vector2i(-nv.y, nv.x)
				if int(c.t_at(tx + yan1.x, ty + yan1.y)) != T_ROAD or int(c.t_at(tx - yan1.x, ty - yan1.y)) != T_ROAD:
					continue                   # kaldırım iki yanda sürsün (kavşak/köşe değil)
				var h: float = float(c._hash(tx * 13 + s, ty * 17 + 3))
				if h > bh:
					var p: Vector2 = Vector2(float(tx) * 6.0 + 3.0, float(ty) * 6.0 + 3.0)
					var vv: Dictionary = Game.nearest_venue(p * PX, 10.0 * PX)
					if not vv.is_empty():
						continue
					bh = h
					best = {"tx": tx, "ty": ty, "s": s, "h": h}
	_hucre[key] = best
	return best


func _afis_aday(cx: int, cy: int) -> Dictionary:
	var key: Vector2i = Vector2i(cx, cy)
	if _afh.has(key):
		return _afh[key]
	var c = w.city
	var best: Dictionary = {}
	if float(c._hash(cx * 31 + 7, cy * 17 + 1)) < 0.4:
		var bh: float = -1.0
		for ty in range(cy * AF_HUCRE, cy * AF_HUCRE + AF_HUCRE):
			for tx in range(cx * AF_HUCRE, cx * AF_HUCRE + AF_HUCRE):
				var t: int = int(c.t_at(tx, ty))
				if t != T_STREET and t != T_ROAD:
					continue
				for s in 4:
					var nv: Vector2i = NB[s]
					if int(c.t_at(tx + nv.x, ty + nv.y)) != T_BUILD:
						continue
					var h: float = float(c._hash(tx * 5 + s * 3, ty * 11 + 9))
					if h > bh:
						bh = h
						best = {"tx": tx, "ty": ty, "s": s, "h": h}
	_afh[key] = best
	return best


# ---------- kurulum ----------
func _kur(pm: Vector2) -> void:
	_merkez = pm
	if _root != null and is_instance_valid(_root):
		_root.queue_free()
	_root = Node3D.new()
	_root.name = "Reklam"
	add_child(_root)
	_nokta.clear()
	PANOLAR.clear()
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var gl: SurfaceTool = SurfaceTool.new()
	gl.begin(Mesh.PRIMITIVE_TRIANGLES)
	var af: SurfaceTool = SurfaceTool.new()
	af.begin(Mesh.PRIMITIVE_TRIANGLES)
	var caps: Array = []
	var hm: float = float(HUCRE) * 6.0
	var c0: Vector2i = Vector2i(int(floor((pm.x - R_PANO) / hm)), int(floor((pm.y - R_PANO) / hm)))
	var c1: Vector2i = Vector2i(int(floor((pm.x + R_PANO) / hm)), int(floor((pm.y + R_PANO) / hm)))
	for cy in range(c0.y, c1.y + 1):
		for cx in range(c0.x, c1.x + 1):
			var a: Dictionary = _pano_aday(cx, cy)
			if a.is_empty():
				continue
			_pano(st, gl, a, caps)
	var am: float = float(AF_HUCRE) * 6.0
	var a0: Vector2i = Vector2i(int(floor((pm.x - R_AFIS) / am)), int(floor((pm.y - R_AFIS) / am)))
	var a1: Vector2i = Vector2i(int(floor((pm.x + R_AFIS) / am)), int(floor((pm.y + R_AFIS) / am)))
	for cy2 in range(a0.y, a1.y + 1):
		for cx2 in range(a0.x, a1.x + 1):
			var b: Dictionary = _afis_aday(cx2, cy2)
			if b.is_empty():
				continue
			var k: String = "afis_%d_%d" % [int(b["tx"]), int(b["ty"])]
			if int(Game.flags.get(k, -99)) + 3 > Game.day:
				continue                       # sökülmüş: 3 gün temiz
			_afis(af, b, k)
	Game.set_solids("reklam", caps)
	for pair in [[st, _mat, 260.0, true], [gl, _isik, 260.0, false], [af, _mat, 90.0, false]]:
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.mesh = (pair[0] as SurfaceTool).commit()
		mi.material_override = pair[1]
		mi.visibility_range_end = float(pair[2])
		if not bool(pair[3]):
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_root.add_child(mi)


func _kutu(st: SurfaceTool, p: Vector2, a: Vector2, n: Vector2, ha: float, hn: float, y0: float, y1: float, col: Color) -> void:
	var q0: Vector2 = p - a * ha - n * hn
	var q1: Vector2 = p + a * ha + n * hn
	var mn: Vector2 = Vector2(minf(q0.x, q1.x), minf(q0.y, q1.y))
	var mx: Vector2 = Vector2(maxf(q0.x, q1.x), maxf(q0.y, q1.y))
	VM.box(st, Vector3((mn.x + mx.x) * 0.5, (y0 + y1) * 0.5, (mn.y + mx.y) * 0.5), Vector3(mx.x - mn.x, y1 - y0, mx.y - mn.y), col)


func _yazi(s: String, p: Vector2, y: float, yon: Vector2, fs: int, col: Color, gen: float) -> void:
	var lb: Label3D = Label3D.new()
	lb.text = s
	lb.font = FONT
	lb.font_size = fs
	lb.pixel_size = 0.004
	lb.outline_size = 0
	lb.shaded = false
	lb.modulate = col
	lb.width = gen / 0.004
	lb.autowrap_mode = TextServer.AUTOWRAP_WORD
	lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lb.position = Vector3(p.x, y, p.y)
	lb.rotation.y = atan2(yon.x, yon.y)
	lb.double_sided = false
	lb.visibility_range_end = 120.0
	_root.add_child(lb)


func _pano(st: SurfaceTool, gl: SurfaceTool, a: Dictionary, caps: Array) -> void:
	var tx: int = int(a["tx"])
	var ty: int = int(a["ty"])
	var n: Vector2 = Vector2(NB[int(a["s"])])                  # binaya doğru
	var al: Vector2 = Vector2(-n.y, n.x)                       # yol boyunca
	var h: float = float(a["h"])
	var mega: bool = fposmod(h * 7.3, 1.0) < 0.3
	var c: Vector2 = Vector2(float(tx) * 6.0 + 3.0, float(ty) * 6.0 + 3.0)
	var p: Vector2 = c + n * (3.0 - (0.95 if mega else 1.25)) + al * ((fposmod(h * 13.1, 1.0) - 0.5) * 2.0)
	var y0: float = TR3.at(p.x, p.y) + WALK_Y
	var rk: Dictionary = _reklam[int(fposmod(h * 97.0 + floorf(float(Game.day) / 7.0), float(_reklam.size())))]
	var fon: Color = Color.html(String(rk.get("renk", "#1f4e9c")))
	var yc: Color = Color.html(String(rk.get("yazi_renk", "#ffffff")))
	var cer: Color = Color(0.22, 0.23, 0.25)
	var ruhsat: bool = _ruhsatli(tx, ty)
	var ha: float = 1.6 if mega else 0.62
	var alt: float = 2.2 if mega else 0.45
	var ust: float = 4.6 if mega else 2.35
	if mega:
		for sx in [-1.0, 1.0]:
			_kutu(st, p + al * 1.0 * float(sx), al, n, 0.07, 0.07, y0, y0 + alt, cer)
			var q: Vector2 = p + al * 1.0 * float(sx)
			caps.append([(q - al * 0.01) * PX, (q + al * 0.01) * PX, 0.25 * PX])
	else:
		_kutu(st, p, al, n, 0.12, 0.05, y0, y0 + alt, cer)
		caps.append([(p - al * 0.55) * PX, (p + al * 0.55) * PX, 0.2 * PX])
	_kutu(st, p, al, n, ha, 0.11 if mega else 0.07, y0 + alt, y0 + ust, cer)                # çerçeve kasası
	_kutu(st, p, al, n, ha + 0.03, (0.13 if mega else 0.09), y0 + ust, y0 + ust + 0.06, cer.darkened(0.2))
	for sy in [-1.0, 1.0]:
		var yuz: Vector2 = p + n * float(sy) * (0.115 if mega else 0.075)
		_kutu(gl, yuz, al, n, ha - 0.08, 0.004, y0 + alt + 0.08, y0 + ust - 0.08, fon)
		var bant: float = (ust - alt) * 0.28
		_kutu(gl, yuz + n * float(sy) * 0.002, al, n, ha - 0.08, 0.004, y0 + alt + 0.08, y0 + alt + 0.08 + bant, fon.lightened(0.55))
		var dis: Vector2 = yuz + n * float(sy) * 0.01
		var g: float = (ha - 0.12) * 2.0
		_yazi(String(rk.get("marka", "")), dis, y0 + alt + (ust - alt) * 0.62, n * float(sy), 64 if mega else 40, yc, g)
		_yazi(String(rk.get("slogan", "")), dis, y0 + alt + 0.08 + bant * 0.5, n * float(sy), 22 if mega else 16, fon.darkened(0.5), g)
		if ruhsat:
			_kutu(st, yuz + n * float(sy) * 0.006 + al * (ha - 0.2), al, n, 0.06, 0.004, y0 + alt + 0.02, y0 + alt + 0.07, Color(0.85, 0.85, 0.2))
	var ym: float = (alt + ust) * 0.5 + WALK_Y
	PANOLAR.append([Vector3(p.x, y0 + ym - WALK_Y, p.y), ym, fon, p])
	_nokta.append({"p": p - n * 0.6, "tur": "pano", "k": "pano_%d_%d" % [tx, ty], "i": 0, "ruhsat": ruhsat, "mega": mega,
		"marka": String(rk.get("marka", ""))})


func _afis(af: SurfaceTool, b: Dictionary, k: String) -> void:
	var tx: int = int(b["tx"])
	var ty: int = int(b["ty"])
	var n: Vector2 = Vector2(NB[int(b["s"])])
	var al: Vector2 = Vector2(-n.y, n.x)
	var h: float = float(b["h"])
	var c: Vector2 = Vector2(float(tx) * 6.0 + 3.0, float(ty) * 6.0 + 3.0)
	var p: Vector2 = c + n * 2.93 + al * ((fposmod(h * 17.0, 1.0) - 0.5) * 3.0)
	var y0: float = TR3.at(p.x, p.y) + WALK_Y
	var renk: Array = [Color(0.96, 0.96, 0.92), Color(0.98, 0.92, 0.45), Color(0.95, 0.7, 0.75), Color(0.75, 0.88, 0.98), Color(0.96, 0.96, 0.92)]
	var adet: int = 3 + int(fposmod(h * 41.0, 4.0))
	for i in range(adet):
		var u: float = (float(i) - float(adet - 1) * 0.5) * 0.36 + (fposmod(h * float(i + 3) * 7.7, 1.0) - 0.5) * 0.08
		var yy: float = 1.15 + fposmod(h * float(i + 1) * 3.3, 1.0) * 0.6
		var ww: float = 0.15 + fposmod(h * float(i + 2) * 5.1, 1.0) * 0.06
		var hh: float = ww * 1.4
		var col: Color = renk[(i + int(h * 10.0)) % renk.size()]
		var q: Vector2 = p + al * u - n * (0.005 + float(i) * 0.002)
		_kutu(af, q, al, n, ww, 0.004, y0 + yy, y0 + yy + hh * 2.0, col)
		_kutu(af, q - n * 0.006, al, n, ww * 0.8, 0.002, y0 + yy + hh * 1.55, y0 + yy + hh * 1.75, Color(0.15, 0.15, 0.18))
		if i % 2 == 0:
			for j in range(4):
				_kutu(af, q - n * 0.006 + al * (-ww + 0.03 + float(j) * ww * 0.5), al, n, 0.012, 0.002, y0 + yy, y0 + yy + hh * 0.35, Color(0.2, 0.2, 0.22))
	_nokta.append({"p": p - n * 0.9, "tur": "afis", "k": k, "i": int(h * 1000.0) % ILAN.size(), "ruhsat": false, "mega": false, "marka": ""})


# ---------- etkileşim ----------
func _yakin() -> Dictionary:
	if not ENABLED or w == null or w.main == null or bool(w.main.car.driving):
		return {}
	if w.mekan != null and bool(w.mekan.inside):
		return {}
	var pm: Vector2 = w.main.player.position / PX
	var en: Dictionary = {}
	var bd: float = 1.8
	for e in _nokta:
		var d: float = pm.distance_to(e["p"])
		if d < bd:
			bd = d
			en = e
	return en


func hud_prompt() -> Dictionary:
	var e: Dictionary = _yakin()
	if e.is_empty():
		return {}
	if String(e["tur"]) == "afis":
		var il: Array = ILAN[int(e["i"])]
		return {"prompt": "Kaçak ilan: " + String(il[0]), "prompt_sub": "E: sök · tutanak", "prompt_key": "E"}
	if Game.flags.has(String(e["k"])):
		return {}
	return {"prompt": "Reklam panosu (%s)" % String(e["marka"]), "prompt_sub": "E: ruhsat ve ölçü denetimi", "prompt_key": "E"}


func key_e() -> bool:
	var e: Dictionary = _yakin()
	if e.is_empty():
		return false
	if String(e["tur"]) == "afis":
		var il: Array = ILAN[int(e["i"])]
		w.main.menu.open("Duvarda kaçak ilan: \"%s — %s\"" % [String(il[0]), String(il[1])], [
			{"t": "Afişleri sök (duvar temizlenir)", "cb": _sok.bind(String(e["k"]), false)},
			{"t": "Tutanak: ilan sahibine ceza (numara afişte), sonra sök", "cb": _sok.bind(String(e["k"]), true)}])
		return true
	if Game.flags.has(String(e["k"])):
		return false
	Game.flags[String(e["k"])] = true
	Game.stat("denetim")
	Game.advance_minutes(5)
	var olcu: String = "3,2 × 2,4 m" if bool(e["mega"]) else "1,2 × 1,8 m"
	if bool(e["ruhsat"]):
		Game.toast.emit("Panonun köşesinde sarı ruhsat etiketi var. Şerit metreyle ölçtün: %s, ruhsattaki ölçüyle aynı. Yoldan geçen biri \"Reklamı mı beğendin?\" dedi." % olcu)
	else:
		Game.stat("ceza")
		Game.amir += 1
		Game.stats_changed.emit()
		Game.toast.emit("Ruhsat etiketi yok. Ölçtün: %s; üstelik kaldırımın yarısını kaplıyor. Reklam şirketine tutanak, söküm için 15 gün süre. (Amir +1)" % olcu)
	return true


func _sok(k: String, ceza: bool) -> void:
	Game.flags[k] = Game.day
	Game.advance_minutes(5)
	Game.stat("denetim")
	if ceza:
		Game.stat("ceza")
		Game.amir += 1
		Game.esnaf -= 1
		Game.stats_changed.emit()
		Game.toast.emit("İlandaki numarayı aradın: \"Alo? Zabıta mı? Ben o ilanı... komşum asmıştı.\" Tutanak tuttun, ilanları söktün. Duvarda yapıştırıcı izi kaldı. (Amir +1)")
	else:
		Game.vicdan += 1
		Game.stats_changed.emit()
		Game.toast.emit("İlanları tek tek söktün. Kayıp kedi ilanını katlayıp cebine koydun; belki görürsün. Duvar üç gün temiz kalır, sonra yenileri gelir.")
	_merkez = Vector2(1e9, 1e9)
	_t = 0.0
