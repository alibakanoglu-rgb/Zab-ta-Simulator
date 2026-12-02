extends RefCounted
# v148 İ3 (kısmi): Mekân yaşamını derinleştirme — mekan_ici3d.gd (ve alt sınıfı cay_bahcesi3d.gd) bunu `yasam` olarak tutar.
#  * El kaldıran müşteri: 18-35 sn'de bir oturan bir müşteri sağ elini kaldırıp "Çaycı, bakar mısın!" der; garson önce
#    masaya gider (siparişi alır), tezgâha döner, tepsiyle masaya getirir. Oyuncunun siparişi her zaman önce gelir.
#  * Tavla (3 el, zar) ve okey (4 tur, taş seç) menü mini-oyunları: kahvehanede okey/tavla, çay bahçesinde tavla.
#  * Müdavimlik: mekâna farklı günlerde her gelişte +1 (Game.flags "mudavim_<id>"); 3+ → %10, 7+ → %20 indirim ve
#    "Her zamankinden mi?" karşılaması.
#  * Kapanış: kapanmaya 20 dk kala garson "son siparişler" der; kapanış saatinde nazikçe dışarı çıkarılırsın.
#  * Ocakbaşında ızgaradan davlumbaza duman, çay bahçesinde semaverden buhar (CPUParticles3D).
#  * Ek replikler data/mekan_lafi.json'dan (laf / sohbet / cagri / garson / servis), sabitlerdeki satırlara eklenir.
# KAPATMA: ENABLED = false → mekânlar v146/v147 davranışına döner (eski okey/tavla tek satır sonuçları, indirim yok).

const ENABLED: bool = true
const KR = preload("res://world3d/karakter3d.gd")
const ZAR: Array = ["", "yek", "dü", "se", "çahar", "penç", "şeş"]
const RENK: Array = ["Sarı", "Mavi", "Siyah", "Kırmızı"]

var _veri: Dictionary = {}
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
# garson iş akışı
var cagiran: int = -1                        # _npc indeksi
var asama: int = 0                           # 0 yok, 1 siparişi almaya, 2 tezgâha, 3 servise
var _cagri_t: float = 12.0
var _hedef: Vector2 = Vector2.ZERO
var _uyari: bool = false
# tavla / okey
var _tv: Dictionary = {}
var _ok: Dictionary = {}


func _init() -> void:
	_rng.randomize()
	var f: FileAccess = FileAccess.open("res://data/mekan_lafi.json", FileAccess.READ)
	if f != null:
		var d: Variant = JSON.parse_string(f.get_as_text())
		if d is Dictionary:
			_veri = d


func satirlar(tur: String, tip: String, yedek: Array) -> Array:
	var bl: Dictionary = _veri.get(tur, {})
	var ek: Array = bl.get(tip, [])
	if ek.is_empty():
		return yedek
	var r: Array = yedek.duplicate()
	r.append_array(ek)
	return r


func _sec(tur: String, tip: String, yedek: Array) -> String:
	var l: Array = satirlar(tur, tip, yedek)
	if l.is_empty():
		return ""
	return String(l[_rng.randi() % l.size()])


# ---------- kurulum / ziyaret ----------
func basla(mk) -> void:
	cagiran = -1
	asama = 0
	_cagri_t = _rng.randf_range(8.0, 16.0)
	_uyari = false
	if mk._root == null:
		return
	if mk.tip == "ocakbasi":
		mk._root.add_child(_duman(Vector3(0.0, 1.0, 7.9), Vector3(1.3, 0.05, 0.35), 48, 2.2, Color(0.7, 0.7, 0.72, 0.32), 0.55))
	elif mk.tip == "bahce":
		mk._root.add_child(_duman(Vector3(7.15, 1.95, 11.4), Vector3(0.05, 0.02, 0.05), 10, 1.6, Color(0.95, 0.95, 0.95, 0.35), 0.18))
	elif mk.tip == "kahvehane":
		mk._root.add_child(_duman(Vector3(-5.37, 1.8, 5.62), Vector3(0.04, 0.02, 0.04), 8, 1.4, Color(0.95, 0.95, 0.95, 0.3), 0.15))


func _duman(p: Vector3, ext: Vector3, n: int, omur: float, c: Color, boy: float) -> CPUParticles3D:
	var pt: CPUParticles3D = CPUParticles3D.new()
	pt.position = p
	pt.amount = n
	pt.lifetime = omur
	pt.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	pt.emission_box_extents = ext
	pt.direction = Vector3(0.0, 1.0, 0.0)
	pt.spread = 14.0
	pt.initial_velocity_min = 0.45
	pt.initial_velocity_max = 0.85
	pt.gravity = Vector3(0.05, 0.12, 0.0)
	pt.scale_amount_min = 0.7
	pt.scale_amount_max = 1.4
	var g: Gradient = Gradient.new()
	g.set_color(0, Color(c.r, c.g, c.b, 0.0))
	g.set_color(1, Color(c.r, c.g, c.b, 0.0))
	g.add_point(0.2, c)
	g.add_point(0.7, Color(c.r, c.g, c.b, c.a * 0.5))
	pt.color_ramp = g
	var q: QuadMesh = QuadMesh.new()
	q.size = Vector2(boy, boy)
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.albedo_color = Color(1, 1, 1, 1)
	q.material = m
	pt.mesh = q
	pt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return pt


func _mud_key(mk) -> String:
	return "mudavim_%d" % int(mk._v.get("id", 0))


func ziyaret(mk) -> void:
	var k: String = _mud_key(mk)
	var gk: String = k + "_gun"
	if int(Game.flags.get(gk, -1)) == Game.day:
		return
	Game.flags[gk] = Game.day
	var n: int = int(Game.flags.get(k, 0)) + 1
	Game.flags[k] = n
	if n == 3:
		Game.toast.emit("Patron seni tanıdı: \"Zabıta bey, her zamankinden mi?\" Artık müdavimsin: hesaplarda %10 indirim.")
	elif n == 7:
		Game.toast.emit("Yedinci gelişin. Ocakçı bardağını ayırmış, adını bile yazmış. Müdavim indirimi %20 oldu.")
	elif n > 3 and n % 5 == 0:
		Game.toast.emit("\"Her zamankinden\" diye seslendi çaycı, sen daha oturmadan. (%d. ziyaret)" % n)


func indirim(mk) -> float:
	var n: int = int(Game.flags.get(_mud_key(mk), 0))
	if n >= 7:
		return 0.8
	if n >= 3:
		return 0.9
	return 1.0


# ---------- kare başı ----------
# Döner: true = mekândan çıkarıldı (kapanış), çağıran _process hemen dönmeli.
func adim(mk, delta: float) -> bool:
	var kalan: float = _kalan_saat(mk)
	if kalan <= 0.0:
		mk._cik()
		Game.toast.emit(_sec("kapanis", "cikis", ["Kapanış saati. Garson sandalyeleri masalara çevirirken seni kapıya kadar geçirdi: \"Yarın yine bekleriz.\""]))
		return true
	if kalan < 0.34 and not _uyari:
		_uyari = true
		var s: String = _sec("kapanis", "uyari", ["Son siparişler! Yirmi dakikaya kapatıyoruz."])
		if not mk._garson.is_empty():
			mk._balon({"p": mk._garson["p"], "ayakta": true}, s)
		Game.toast.emit("Garson: \"%s\"" % s)
	if mk._garson.is_empty() or mk._npc.is_empty():
		return false
	if asama == 0:
		_cagri_t -= delta
		if _cagri_t <= 0.0:
			_cagri_t = _rng.randf_range(18.0, 35.0)
			_cagir(mk)
	return false


func _kalan_saat(mk) -> float:
	if not mk._acik(mk.tip):
		return 0.0
	var kap: float = float(mk.kapanis_saati())
	var h: float = Game.hour()
	if kap > 24.0 and h < 12.0:
		h += 24.0
	return kap - h


func _cagir(mk) -> void:
	var aday: Array = []
	for i in range(mk._npc.size()):
		var e: Dictionary = mk._npc[i]
		if bool(e.get("ayakta", false)):
			continue
		aday.append(i)
	if aday.is_empty():
		return
	cagiran = int(aday[_rng.randi() % aday.size()])
	var e2: Dictionary = mk._npc[cagiran]
	var p: Vector2 = e2["p"]
	var gp: Vector2 = mk._garson["p"]
	var yon: Vector2 = gp - p
	_hedef = p + (yon.normalized() if yon.length() > 0.01 else Vector2(0, -1)) * 0.75
	asama = 1
	mk._balon(e2, _sec("cagri", mk.tip, ["Çaycı, bakar mısın!", "Abi bir çay daha!", "Garson bey, hesap!"]))


# Kalkık el: KR.poz'dan sonra çağrılır.
func el_poz(mk, i: int, e: Dictionary) -> void:
	if i != cagiran or asama != 1:
		return
	var d: Dictionary = e["d"]
	var s: float = sin(float(mk._t) * 5.0) * 0.12
	KR._r(d, "upperarm_R", 2.6, 0.25 + s)
	KR._r(d, "forearm_R", 0.25)


func garson_mesgul() -> bool:
	return asama > 0 and cagiran >= 0


func garson_hedefi(mk) -> Vector2:
	if asama == 2:
		return mk._tezgah + Vector2(0.0, -0.3)
	return _hedef


# Garson hedefe vardı (siparişi aldı / tezgâhta hazırladı / servis etti).
func garson_vardi(mk) -> void:
	var g: Dictionary = mk._garson
	if cagiran < 0 or cagiran >= mk._npc.size():
		asama = 0
		cagiran = -1
		return
	var e: Dictionary = mk._npc[cagiran]
	match asama:
		1:
			g["bekle"] = 1.6
			asama = 2
			mk._balon({"p": g["p"], "ayakta": true}, _sec("garson", mk.tip, ["Hemen abi!", "Geliyor, geliyor!", "Bir çay, bir açık, tamam!"]))
		2:
			g["bekle"] = 2.0
			asama = 3
		_:
			g["bekle"] = 1.5
			asama = 0
			mk._balon({"p": g["p"], "ayakta": true}, _sec("servis", mk.tip, ["Buyur abi, afiyet olsun.", "Taze demlendi, sıcak sıcak."]))
			var d: Dictionary = e["d"]
			if String(e.get("kip", "")) == "koltuk":
				d["el"] = "cay"
			cagiran = -1


# ---------- tavla ----------
func tavla(mk) -> void:
	_tv = {"mk": mk, "el": 1, "ben": 0, "o": 0}
	_tavla_menu("Tavla: üç elden iki alan kazanır. Kaybeden çayları ısmarlar.")


func _tavla_menu(onceki: String) -> void:
	var mk = _tv["mk"]
	var opts: Array = [{"t": "Zarları at", "cb": _tavla_at.bind(false)}, {"t": "Zarları avucunda üfle, sonra at", "cb": _tavla_at.bind(true)},
		{"t": "Pes et (çaylar senden)", "cb": _tavla_bitir.bind(false)}]
	mk._wd.main.menu.open("%s\n\nTavla — %d. el   Sen %d : %d Rakip" % [onceki, int(_tv["el"]), int(_tv["ben"]), int(_tv["o"])], opts)


func _zar_ad(a: int, b: int) -> String:
	if a == b:
		var cift: Dictionary = {1: "hep yek", 2: "dubara", 3: "dü se", 4: "dört cihar", 5: "dü beş", 6: "düşeş"}
		return String(cift.get(a, "çift"))
	var hi: int = maxi(a, b)
	var lo: int = mini(a, b)
	return "%s %s" % [String(ZAR[hi]), String(ZAR[lo])]


func _tavla_at(ufle: bool) -> void:
	Game.advance_minutes(10)
	var a: int = _rng.randi_range(1, 6)
	var b: int = _rng.randi_range(1, 6)
	var c: int = _rng.randi_range(1, 6)
	var d: int = _rng.randi_range(1, 6)
	var ben: int = (a + b) * (2 if a == b else 1) + (2 if ufle else 0)
	var o: int = (c + d) * (2 if c == d else 1)
	var s: String = "Sen: %s (%d)   Rakip: %s (%d). " % [_zar_ad(a, b), ben, _zar_ad(c, d), o]
	if ufle:
		s += "Rakip: \"Üflemek yasak değil ama ayıp.\" "
	if ben > o:
		_tv["ben"] = int(_tv["ben"]) + 1
		s += String(["Pulları topladın, kapıyı kapattın!", "Rakibin pulu kırıldı, bekletiyorsun.", "Masadakiler \"zar tutuyor\" diye fısıldaştı."][_rng.randi() % 3])
	elif o > ben:
		_tv["o"] = int(_tv["o"]) + 1
		s += String(["Rakip zarları masaya vurdu: \"Gördün mü?\"", "Pulun kırıldı, kapı kapalı. Bekle bakalım.", "Rakip çayını yudumladı, hiçbir şey demedi. Bu daha kötü."][_rng.randi() % 3])
	else:
		s += "Berabere: el tekrar oynanacak."
		_tavla_menu(s)
		return
	_tv["el"] = int(_tv["el"]) + 1
	if int(_tv["ben"]) >= 2 or int(_tv["o"]) >= 2:
		Game.toast.emit(s)
		_tavla_bitir(int(_tv["ben"]) >= 2)
		return
	_tavla_menu(s)


func _tavla_bitir(kazandi: bool) -> void:
	if kazandi:
		Game.energy = mini(100, Game.energy + 4)
		Game.stats_changed.emit()
		Game.stat("tavla_galibiyet")
		Game.toast.emit("Tavlayı aldın! Rakip \"bir el daha\" diye yalvardı, çaylar ondan. (enerji +4)")
	else:
		Game.eat(30, 2)
		Game.toast.emit("Tavlayı verdin. Çaylar senden: 30 ₺. Rakip zarları cebine koydu: \"Rövanşa her zaman varım.\"")
	_tv = {}


# ---------- okey ----------
func okey(mk) -> void:
	var n: int = _rng.randi_range(2, 12)
	var r0: int = _rng.randi_range(0, 3)
	var r1: int = (r0 + 1 + _rng.randi_range(0, 2)) % 4
	_ok = {"mk": mk, "tur": 1, "sayi": n, "renk": [r0, r1], "per": 0}
	_okey_menu("Elinde %s %d ve %s %d var: aynı sayının dört rengini toplarsan (per) eli bitirirsin. 4 turun var." % [String(RENK[r0]), n, String(RENK[r1]), n])


func _okey_menu(onceki: String) -> void:
	var mk = _ok["mk"]
	var n: int = int(_ok["sayi"])
	var eldeki: Array = _ok["renk"]
	var eksik: Array = []
	for i in range(4):
		if not eldeki.has(i):
			eksik.append(i)
	var opts: Array = []
	var iyi_var: bool = _rng.randf() < 0.55 and not eksik.is_empty()
	var iyi_yer: int = _rng.randi_range(0, 1) if iyi_var else -1
	for k in range(2):
		var renk: int
		var sayi: int
		var iyi: bool = k == iyi_yer
		if iyi:
			renk = int(eksik[_rng.randi() % eksik.size()])
			sayi = n
		else:
			renk = _rng.randi_range(0, 3)
			sayi = n + (_rng.randi_range(1, 4) * (1 if _rng.randf() < 0.5 else -1))
			sayi = clampi(sayi, 1, 13)
			if sayi == n:
				sayi = n + 1 if n < 13 else n - 1
		var kim: String = "Soldakinin attığı" if k == 0 else "Ortadaki yığının tepesi"
		opts.append({"t": "%s: %s %d — al" % [kim, String(RENK[renk]), sayi], "cb": _okey_sec.bind(renk, sayi)})
	opts.append({"t": "Yerden kapalı taş çek (şans)", "cb": _okey_sec.bind(-1, 0)})
	opts.append({"t": "Masadan kalk (çaylar senden)", "cb": _okey_bitir.bind(false)})
	mk._wd.main.menu.open("%s\n\nOkey — %d. tur   Per: %d/4 renk" % [onceki, int(_ok["tur"]), (_ok["renk"] as Array).size()], opts)


func _okey_sec(renk: int, sayi: int) -> void:
	Game.advance_minutes(15)
	var n: int = int(_ok["sayi"])
	var eldeki: Array = _ok["renk"]
	var r: int = renk
	var sy: int = sayi
	if r < 0:
		if _rng.randf() < 0.35:
			var eksik: Array = []
			for i in range(4):
				if not eldeki.has(i):
					eksik.append(i)
			r = int(eksik[_rng.randi() % eksik.size()])
			sy = n
		else:
			r = _rng.randi_range(0, 3)
			sy = clampi(n + _rng.randi_range(2, 5), 1, 13)
	var s: String = ""
	if sy == n and not eldeki.has(r):
		eldeki.append(r)
		s = "%s %d geldi, tam aradığın! " % [String(RENK[r]), sy]
		if _rng.randf() < 0.3:
			s = "Sahte okey çıktı, onu da %s %d yerine kullandın! " % [String(RENK[r]), sy]
	else:
		s = "%s %d işine yaramadı, geri attın. " % [String(RENK[r]), sy]
	var laf: Array = ["Hüsnü amca: \"Çabuk at, çay soğudu!\"", "Sağdaki: \"Bu taşı bekliyordum, sen aldın!\"", "Karşıdaki ıstakayı tıklattı: \"Bitiriyor musun, bitiremiyor musun?\"",
		"Ocakçı uzaktan: \"Masa 3, dört çay daha!\""]
	s += String(laf[_rng.randi() % laf.size()])
	if eldeki.size() >= 4:
		Game.toast.emit(s)
		_okey_bitir(true)
		return
	_ok["tur"] = int(_ok["tur"]) + 1
	if int(_ok["tur"]) > 4:
		Game.toast.emit(s)
		_okey_bitir(false)
		return
	_okey_menu(s)


func _okey_bitir(kazandi: bool) -> void:
	if kazandi:
		Game.energy = mini(100, Game.energy + 6)
		Game.stats_changed.emit()
		Game.stat("okey_galibiyet")
		Game.toast.emit("Per tamam, elini yere vurdun: \"Okey!\" Masadakiler \"zabıta bey taş saklıyor\" diye söylendi, çaylar onlardan. (enerji +6)")
	else:
		Game.eat(60, 4)
		Game.toast.emit("El başkasında bitti. Kaybeden çayları ısmarlar: 60 ₺. Hüsnü amca \"Okeyi yanında tuttun, biz de gördük\" dedi.")
	_ok = {}
