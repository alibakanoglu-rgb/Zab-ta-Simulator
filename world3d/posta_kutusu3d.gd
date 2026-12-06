extends Node3D
# v315 D8b kalan "posta kutusu": bina duvarına vidalı sarı POSTAŞ posta kutuları.
#  * Konum: ~48 m'lik hücrelerde (cesme3d ile aynı hücre ızgarası) düz bina duvarının önündeki kaldırım/cadde karosu;
#    karo yüzünün 1,0-1,55 m'lik kenar diliminde (çeşme yüzün ortasını kullanır), dükkân kapısının 4 m yakınına konmaz,
#    aynı hücrede çeşme 2 karodan yakınsa konmaz. Çarşı/merkez semtlerde sık, diğerlerinde seyrek.
#  * Görünüm: sarı gövde, mavi şerit, eğimli yağmurluk, mektup ağzı, "POSTAŞ" + "MEKTUP" yazısı, toplama saati levhası.
#  * Günlük durum (kutu + gün karması): kaçak ilan yapıştırılmış (beyaz kâğıt), ağzı çekirdek/simit poşetiyle tıkanmış,
#    ya da temiz. 17.00 sonrası levhada "BUGÜN TOPLANDI".
#  * E (1,6 m): ilanı sök (günde bir, Amir +1), ağzını temizle (günde bir, Vicdan +1), kartpostal at (pul 15 TL,
#    iki gün sonra annenden telefon gelir), toplama saatine bak.
#  * Yalnız oyuncunun 110 m çevresi kurulur; 60 m yürüyünce, gün ya da 17.00 eşiği değişince yeniden.
# Bağlar: world3d.setup → ek_etkilesim. KAPATMA: ENABLED = false.

const ENABLED: bool = true
const VM = preload("res://world3d/vehicle_mesh.gd")
const TR3 = preload("res://world3d/terrain3d.gd")
const SEMT = preload("res://world3d/semt3d.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const PX: float = 8.0
const T_STREET: int = 1
const T_BUILD: int = 3
const T_ROAD: int = 5
const NB: Array = [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]
const HUCRE: int = 8
const R_KUR: float = 110.0
const YENILE_M: float = 60.0
const WALK_Y: float = 0.15
const U0: float = 1.0
const U1: float = 1.55
const PUL: int = 15
const SIK: Dictionary = {"Eminönü": 0.6, "Sirkeci": 0.6, "Beyazıt": 0.5, "Karaköy-Galata": 0.5, "Aksaray-Laleli": 0.5, "Kadıköy Çarşı": 0.55,
	"Beşiktaş": 0.5, "Üsküdar": 0.45, "Taksim": 0.5, "İstiklal-Tünel": 0.55, "Mecidiyeköy": 0.45, "Sultanahmet": 0.35, "Kumkapı-Yenikapı": 0.35}
const DIGER_P: float = 0.25
const ILANLAR: Array = ["ÖZEL DERS\nMATEMATİK", "TESİSATÇI\n7/24", "EVDEN EVE\nNAKLİYAT", "KİRALIK\n2+1", "ALTIN\nALINIR"]
const SOK_LAF: Array = [
	"İlanı tırnağınla kenarından kaldırıp söktün; altından bir önceki ilan çıktı (\"KİRALIK 1+1, 1998\"). Onu da söktün. Kutu on yıl gençleşti. (Amir +1)",
	"\"Özel ders matematik\" ilanını söktün. Arkasında telefon numarası yerine bir çözülmüş denklem var: x = 3. En azından hoca kendini kanıtlamış. (Amir +1)",
	"İlanı söküp katlayıp cebine koydun. Köşedeki esnaf: \"Yarın yine yapıştırırlar, ama sen de yine sökersin; denge budur.\" (Amir +1)",
]
const TEMIZ_LAF: Array = [
	"Mektup ağzına tıkıştırılmış simit poşetini ve bir avuç çekirdek kabuğunu çıkardın. İçeriden bir zarf göründü: biri yine de mektup atmayı başarmış. (Vicdan +1)",
	"Ağızda bir dondurma çubuğu, iki otobüs bileti ve bir \"çok yaşa\" kartı vardı. Kartı içeri ittin, gerisini çöpe attın. (Vicdan +1)",
]
const BAK_LAF: Array = [
	"Kutunun yan yüzünde çıkartmalar: bir futbol takımı, bir lise, bir de \"Buraya pul yapıştırılmaz\" yazısının üstüne yapıştırılmış bir pul.",
	"Geçen bir amca kutuyu gösterdi: \"Bunu hâlâ kullanan var mı?\" Arkadan bir teyze: \"Ben her bayram atıyorum, oğlum Almanya'da; mesaj okumuyor, mektup okuyor.\"",
	"Toplama levhasında \"10.00 - 17.00\" yazıyor. Altına keçeli kalemle biri eklemiş: \"Postacı Cemil Abi'ye selam.\"",
]
const KART_LAF: Array = [
	"Köşedeki kırtasiyeden Galata manzaralı bir kartpostal aldın, pulunu yapıştırdın. Arkasına \"Anneciğim, iyiyim, yemek yiyorum. Zabıta oğlun\" yazıp kutuya attın. (-%d TL)",
	"Kartpostala \"Buralar güzel, insanlar ilginç, maaş az\" yazdın, adresi iki kez kontrol edip attın. Kutu \"tok\" diye bir ses çıkardı. (-%d TL)",
]
const ANNE_LAF: String = "Telefon çaldı, annen: \"Oğlum kartın geldi! Komşulara gösterdim, Hatice teyze ağladı. Yemek yiyor musun gerçekten? Bir de şu zabıta işi... neyse, gel bu hafta.\" (Vicdan +1)"

var w = null
var cesme = null
var _mat: StandardMaterial3D = null
var _root: Node3D = null
var _merkez: Vector2 = Vector2(1e9, 1e9)
var _bolge: String = "?"
var _t: float = 0.0
var _hucre: Dictionary = {}
var _kutular: Array = []                     # {"on": Vector2 m, "id": int, "durum": int}
var _son_durum: String = ""
var _aktif: Dictionary = {}
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func setup(world, cs = null) -> void:
	w = world
	cesme = cs
	if not ENABLED:
		set_process(false)
		return
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.45
	_rng.randomize()


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.inside)


func _toplandi() -> bool:
	return Game.hour() >= 17.0


func _process(delta: float) -> void:
	if w == null or w.main == null or w.city == null:
		return
	_t -= delta
	if _t > 0.0:
		return
	_t = 1.5
	_anne_kontrol()
	if Game.region != _bolge:
		_bolge = Game.region
		_hucre.clear()
		_merkez = Vector2(1e9, 1e9)
	if _icerde():
		return
	var pm: Vector2 = w.main.player.position / PX
	var durum: String = "%d|%s" % [Game.day, str(_toplandi())]
	if pm.distance_to(_merkez) > YENILE_M or durum != _son_durum:
		_son_durum = durum
		_kur(pm)


# Kartpostal atıldıktan iki gün sonra annen arar (gün değişiminde, içerideyken de olur).
func _anne_kontrol() -> void:
	var g: int = int(Game.flags.get("kartpostal_gun", -1))
	if g < 0 or Game.day < g + 2 or Game.hour() < 10.0:
		return
	Game.flags.erase("kartpostal_gun")
	Game.vicdan += 1
	Game.stats_changed.emit()
	Game.toast.emit(ANNE_LAF)
	Game.stat("kartpostal_anne")


func _h(x: int, y: int) -> float:
	return float(w.city._hash(x, y))


# Bugünkü durum: 0 temiz, 1 kaçak ilan, 2 ağzı tıkalı.
func _gunluk(id: int) -> int:
	var v: float = fposmod(sin(float(Game.day * 53 + id % 9973) * 12.9898) * 43758.5453, 1.0)
	if v < 0.28:
		return 1
	if v < 0.45:
		return 2
	return 0


# ---------- hücre adayı ----------
func _aday(cx: int, cy: int) -> Dictionary:
	var key: Vector2i = Vector2i(cx, cy)
	if _hucre.has(key):
		return _hucre[key]
	var c = w.city
	var r: Dictionary = {}
	var en: float = -1.0
	for ty in range(cy * HUCRE, cy * HUCRE + HUCRE):
		for tx in range(cx * HUCRE, cx * HUCRE + HUCRE):
			var t: int = int(c.t_at(tx, ty))
			if t != T_ROAD and t != T_STREET:
				continue
			for s in 4:
				var nv: Vector2i = NB[s]
				if int(c.t_at(tx + nv.x, ty + nv.y)) != T_BUILD:
					continue
				var yan: Vector2i = Vector2i(-nv.y, nv.x)
				if int(c.t_at(tx + yan.x, ty + yan.y)) != t or int(c.t_at(tx - yan.x, ty - yan.y)) != t:
					continue
				var hh: float = _h(tx * 41 + s * 13 + 5, ty * 7 + 97)
				if hh > en:
					en = hh
					r = {"tx": tx, "ty": ty, "s": s}
	if not r.is_empty():
		var sm: Dictionary = SEMT.at(int(r["tx"]), int(r["ty"]))
		var ad: String = String(sm.get("ad", "")) if not sm.is_empty() else ""
		var p: float = float(SIK.get(ad, DIGER_P))
		var mp: Vector2 = _yer(int(r["tx"]), int(r["ty"]), int(r["s"]), (U0 + U1) * 0.5, 0.5)
		if _h(cx * 19 + 3, cy * 37 + 11) > p:
			r = {}
		elif not Game.nearest_venue(mp * PX, 4.0 * PX).is_empty():
			r = {}                                   # dükkân kapısının önü değil
		elif cesme != null and cesme.has_method("_aday"):
			var cr: Dictionary = cesme._aday(cx, cy)
			if not cr.is_empty() and absi(int(cr["tx"]) - int(r["tx"])) + absi(int(cr["ty"]) - int(r["ty"])) <= 2:
				r = {}                               # çeşmenin dibine kutu yok
	_hucre[key] = r
	return r


# Karo yüzünde (u: yüz boyunca 0..6, c: duvardan) dünya noktası (m). cesme3d ile aynı çerçeve.
func _yer(tx: int, ty: int, s: int, u: float, c: float) -> Vector2:
	match s:
		0:
			return Vector2(float(tx) * 6.0 + c, float(ty) * 6.0 + u)
		1:
			return Vector2(float(tx) * 6.0 + 6.0 - c, float(ty) * 6.0 + u)
		2:
			return Vector2(float(tx) * 6.0 + u, float(ty) * 6.0 + c)
	return Vector2(float(tx) * 6.0 + u, float(ty) * 6.0 + 6.0 - c)


func _k(st: SurfaceTool, f: Array, u0: float, u1: float, c0: float, c1: float, y0: float, y1: float, col: Color) -> void:
	var a: Vector2 = _yer(int(f[0]), int(f[1]), int(f[2]), u0, c0)
	var b: Vector2 = _yer(int(f[0]), int(f[1]), int(f[2]), u1, c1)
	var tb: float = float(f[3])
	VM.box(st, Vector3((a.x + b.x) * 0.5, tb + (y0 + y1) * 0.5, (a.y + b.y) * 0.5), Vector3(absf(b.x - a.x), y1 - y0, absf(b.y - a.y)), col)


# ---------- kurulum ----------
func _kur(pm: Vector2) -> void:
	_merkez = pm
	if _root != null:
		_root.queue_free()
	_root = Node3D.new()
	_root.name = "PostaKutulari"
	add_child(_root)
	_kutular.clear()
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hm: float = float(HUCRE) * 6.0
	var c0: Vector2i = Vector2i(int(floor((pm.x - R_KUR) / hm)), int(floor((pm.y - R_KUR) / hm)))
	var c1: Vector2i = Vector2i(int(floor((pm.x + R_KUR) / hm)), int(floor((pm.y + R_KUR) / hm)))
	for cy in range(c0.y, c1.y + 1):
		for cx in range(c0.x, c1.x + 1):
			var r: Dictionary = _aday(cx, cy)
			if r.is_empty():
				continue
			_kutular.append(_kutu(st, r))
	if _kutular.is_empty():
		return
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat
	mi.visibility_range_end = 120.0
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_root.add_child(mi)


func _yazi(s: String, p: Vector2, y: float, out: Vector2, boy: int, c: Color) -> Label3D:
	var lb: Label3D = Label3D.new()
	lb.text = s
	lb.font = FONT
	lb.font_size = boy
	lb.pixel_size = 0.0025
	lb.outline_size = 0
	lb.modulate = c
	lb.double_sided = false
	lb.visibility_range_end = 25.0
	lb.position = Vector3(p.x, y, p.y)
	lb.rotation.y = atan2(out.x, out.y)
	_root.add_child(lb)
	return lb


func _kutu(st: SurfaceTool, r: Dictionary) -> Dictionary:
	var tx: int = int(r["tx"])
	var ty: int = int(r["ty"])
	var s: int = int(r["s"])
	var nv: Vector2i = NB[s]
	var out: Vector2 = Vector2(-nv.x, -nv.y)
	var orta: Vector2 = _yer(tx, ty, s, (U0 + U1) * 0.5, 0.15)
	var tb: float = TR3.at(orta.x, orta.y) + WALK_Y
	var f: Array = [tx, ty, s, tb]
	var id: int = tx * 7919 + ty * 104729 + s
	var durum: int = _gunluk(id)
	if durum != 0 and int((Game.flags.get("posta_el", {}) as Dictionary).get(str(id), -1)) == Game.day:
		durum = 0                                    # bugün oyuncu söktü/temizledi
	var sari: Color = Color(0.96, 0.78, 0.12)
	var sari2: Color = Color(0.86, 0.66, 0.08)
	var mavi: Color = Color(0.1, 0.24, 0.55)
	var koyu: Color = Color(0.12, 0.12, 0.13)
	var gri: Color = Color(0.55, 0.56, 0.58)
	_k(st, f, U0 + 0.1, U1 - 0.1, 0.0, 0.03, 0.95, 1.55, gri)                 # duvar plakası
	_k(st, f, U0, U1, 0.03, 0.3, 0.9, 1.5, sari)                              # gövde
	_k(st, f, U0 - 0.02, U1 + 0.02, 0.03, 0.34, 1.5, 1.54, sari2)            # yağmurluk (alt)
	_k(st, f, U0 + 0.02, U1 - 0.02, 0.03, 0.26, 1.54, 1.58, sari2)           # yağmurluk (üst basamak)
	_k(st, f, U0, U1, 0.3, 0.305, 1.08, 1.14, mavi)                           # mavi şerit
	_k(st, f, U0 + 0.12, U1 - 0.12, 0.3, 0.31, 1.38, 1.41, koyu)              # mektup ağzı
	_k(st, f, U0 + 0.1, U1 - 0.1, 0.3, 0.32, 1.42, 1.44, sari2)               # ağız kapağı
	_k(st, f, U0 + 0.2, U1 - 0.2, 0.3, 0.315, 0.96, 1.0, gri)                 # kilit
	# toplama saati levhası (beyaz, gövdenin altında)
	_k(st, f, U0 + 0.06, U1 - 0.06, 0.3, 0.304, 0.92, 1.06, Color(0.95, 0.95, 0.93))
	var on: Vector2 = _yer(tx, ty, s, (U0 + U1) * 0.5, 0.31)
	var on2: Vector2 = _yer(tx, ty, s, (U0 + U1) * 0.5, 0.322)
	_yazi("POSTAŞ", on2, tb + 1.25, out, 26, mavi)
	_yazi("MEKTUP", on2, tb + 1.17, out, 14, koyu)
	_yazi("BUGÜN TOPLANDI" if _toplandi() else "TOPLAMA 10.00 - 17.00", _yer(tx, ty, s, (U0 + U1) * 0.5, 0.31), tb + 0.99, out, 10, Color(0.2, 0.2, 0.22))
	if durum == 1:
		var ilan: String = String(ILANLAR[absi(id + Game.day) % ILANLAR.size()])
		_k(st, f, U0 + 0.08, U1 - 0.05, 0.3, 0.312, 1.16, 1.36, Color(0.97, 0.97, 0.95))
		_yazi(ilan, _yer(tx, ty, s, (U0 + U1) * 0.5 + 0.015, 0.33), tb + 1.26, out, 12, Color(0.75, 0.1, 0.1))
	elif durum == 2:
		_k(st, f, U0 + 0.15, U0 + 0.27, 0.3, 0.34, 1.36, 1.44, Color(0.92, 0.9, 0.86))    # sarkan poşet
		_k(st, f, U0 + 0.3, U1 - 0.15, 0.3, 0.33, 1.38, 1.42, Color(0.35, 0.3, 0.25))      # çekirdek kabuğu
	return {"on": _yer(tx, ty, s, (U0 + U1) * 0.5, 0.8), "id": id, "durum": durum}


# ---------- etkileşim ----------
func _yakin() -> Dictionary:
	if not ENABLED or w == null or w.main == null or bool(w.main.car.driving) or _icerde():
		return {}
	var pm: Vector2 = w.main.player.position / PX
	for e in _kutular:
		var ed: Dictionary = e
		if (ed["on"] as Vector2).distance_to(pm) < 1.6:
			return ed
	return {}


func hud_prompt() -> Dictionary:
	var e: Dictionary = _yakin()
	if e.is_empty():
		return {}
	var alt: String = "E: kartpostal at · toplama saatine bak"
	match int(e["durum"]):
		1:
			alt = "Üstüne kaçak ilan yapıştırılmış · E: sök"
		2:
			alt = "Ağzı çöple tıkanmış · E: temizle"
	return {"prompt": "POSTAŞ posta kutusu", "prompt_sub": alt, "prompt_key": "E"}


func key_e() -> bool:
	var e: Dictionary = _yakin()
	if e.is_empty():
		return false
	_aktif = e
	var ops: Array = []
	var bas: String = "Sarı POSTAŞ kutusu; boyası yer yer kalkmış, yağmurluğunda bir güvercin tüyü. " + ("Bugünkü toplama yapılmış." if _toplandi() else "Toplama 17.00'de.")
	var d: int = int(e["durum"])
	if d == 1:
		ops.append({"t": "Kaçak ilanı sök", "cb": _sok})
	elif d == 2:
		ops.append({"t": "Mektup ağzını temizle", "cb": _temizle})
	if int(Game.flags.get("kartpostal_gun", -1)) < 0:
		ops.append({"t": "Annene kartpostal at (pul %d TL)" % PUL, "cb": _kart})
	ops.append({"t": "Kutuyu incele", "cb": _bak})
	ops.append({"t": "Geç", "cb": func() -> void: pass})
	w.main.menu.open(bas, ops)
	return true


# Oyuncunun bugün elden geçirdiği kutu: kâğıt/çöp kalkar (kutular yeniden kurulur). Eski günlerin kaydı silinir.
func _elden_gecti() -> void:
	var el: Dictionary = {}
	var eski = Game.flags.get("posta_el", {})
	if eski is Dictionary:
		for k in (eski as Dictionary).keys():
			if int(eski[k]) == Game.day:
				el[k] = Game.day
	el[str(int(_aktif.get("id", 0)))] = Game.day
	Game.flags["posta_el"] = el
	_aktif["durum"] = 0
	_merkez = Vector2(1e9, 1e9)
	_t = 0.0


func _sok() -> void:
	Game.advance_minutes(2)
	_elden_gecti()
	Game.stat("posta_ilan_sok")
	if int(Game.flags.get("posta_ilan", -1)) != Game.day:
		Game.flags["posta_ilan"] = Game.day
		Game.apply_fx({"amir": 1})
		Game.toast.emit(String(SOK_LAF[_rng.randi() % SOK_LAF.size()]))
	else:
		Game.toast.emit("Bir ilan daha söktün. Mahallede özel ders veren matematikçi sayısı, öğrenci sayısını geçmiş olabilir.")


func _temizle() -> void:
	Game.advance_minutes(2)
	_elden_gecti()
	Game.stat("posta_temizle")
	if int(Game.flags.get("posta_temiz", -1)) != Game.day:
		Game.flags["posta_temiz"] = Game.day
		Game.vicdan += 1
		Game.stats_changed.emit()
		Game.toast.emit(String(TEMIZ_LAF[_rng.randi() % TEMIZ_LAF.size()]))
	else:
		Game.toast.emit("Bu kutunun ağzından da çekirdek kabuğu çıktı. Mahallenin çekirdek tüketimi posta trafiğini geçmiş.")


func _kart() -> void:
	if Game.money < PUL:
		Game.toast.emit("Cebinde pul parası bile yok. Kartpostal bekleyebilir; annen beklemez ama.")
		return
	Game.money -= PUL
	Game.flags["kartpostal_gun"] = Game.day
	Game.advance_minutes(5)
	Game.stats_changed.emit()
	Game.stat("kartpostal")
	Game.toast.emit(String(KART_LAF[_rng.randi() % KART_LAF.size()]) % PUL)


func _bak() -> void:
	Game.advance_minutes(1)
	Game.toast.emit(String(BAK_LAF[_rng.randi() % BAK_LAF.size()]))
