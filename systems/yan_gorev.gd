extends Node
# v150 G1a: Yan görevler (GTA 4 tarzı, ana görev zincirinden bağımsız) — data/yan_gorevler.json.
#  * İş teklifi mekân içinden gelir: kahvehane / lokanta / ocakbaşı / börekçide tezgâhta (ya da v149 ile masada
#    otururken) E menüsünde "► İş: ..." seçeneği. Görev başlayınca ekranın ortasında "YAN GÖREV" bandı.
#  * Adımlar: talk (ara sahne konuşması, seçimli), goto (mekâna git), mekan (bir mekâna gir, menüde görev eylemini
#    seç; "saat" penceresi dışında olmaz), reward. Her adımda isteğe bağlı "sure" (oyun dakikası): dolarsa
#    "GÖREV BAŞARISIZ" bandı, görev ertesi güne kadar yeniden alınamaz.
#  * Aktif yan görev varken HUD hedef satırı ve harita/3D hedef işareti yan görevi gösterir (main.nav_target).
#  * Durum Game.flags'te (kayda girer): yan_aktif, yan_adim, yan_t0, yan_bas, yan_bitti_<id>, yan_red_<id>.
# v151 G1c/d: "bas": "telefon" olan görevler telefondan ihbar olarak gelir (Beyaz Hat uygulaması, ~2 oyun saatinde
#  bir, 08-22 arası). Yeni adım türü "yer": isimle bulunan açık hava yerine git (ad: ["Çay Bahçesi"], haric: [...],
#  ayni_yer: önceki "yer" adımının aynı noktası), varınca konuşma oynar; "saat" penceresi destekler.
#  Beyaz Hat ayrıca mekân görevlerine ipucu verir (seçince en yakın uygun mekân haritada işaretlenir).
#  Ek bayraklar: yan_teklif (bekleyen ihbar id), yan_teklif_okundu, yan_tel_son, yan_son_yer.
#  KAPATMA (yalnız telefon ihbarı): TELEFON_ENABLED = false.
# KAPATMA: ENABLED = false → menüde iş teklifi çıkmaz, HUD/hedef ana göreve döner (v149 davranışı).

const ENABLED: bool = true
const MI = preload("res://world3d/mekan_ici3d.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const GOTO_RADIUS: float = 130.0
const TELEFON_ENABLED: bool = true
const TEKLIF_ARA_DK: int = 120              # iki ihbar arası en az oyun dakikası
const TIP_ADI: Dictionary = {"kahvehane": "kahvehane", "lokanta": "esnaf lokantası", "ocakbasi": "ocakbaşı", "borekci": "börekçi / fırın"}

var main = null
var liste: Array = []
var _hedef_id: int = -1
var _girildi: bool = false
var _bekliyor: bool = false
var _bant: Label = null
var _bant_alt: Label = null
var _bant_t: float = 0.0
var _saat_uyarildi: bool = false
var _bas_t: float = 0.0                 # v385: başarısızlıktan sonra HUD kartı birkaç saniye kırmızı kalır
var _bas_metin: String = ""


func _init() -> void:
	var cl: CanvasLayer = CanvasLayer.new()
	cl.layer = 40
	add_child(cl)
	var kutu: VBoxContainer = VBoxContainer.new()
	kutu.set_anchors_preset(Control.PRESET_TOP_WIDE)
	kutu.offset_top = 150.0
	kutu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cl.add_child(kutu)
	_bant = _etiket(52)
	kutu.add_child(_bant)
	_bant_alt = _etiket(26)
	kutu.add_child(_bant_alt)
	kutu.modulate.a = 0.0


func _etiket(fs: int) -> Label:
	var l: Label = Label.new()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", FONT)
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_constant_override("outline_size", 12)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func setup(m) -> void:
	main = m
	if not ENABLED:
		return
	var d: Dictionary = Game.load_dict("res://data/yan_gorevler.json")
	liste = d.get("gorevler", [])
	m.dialogue.finished.connect(_konusma_bitti)


# ---------- durum ----------
func aktif_mi() -> bool:
	return ENABLED and String(Game.flags.get("yan_aktif", "")) != "" and not gorev().is_empty()


func gorev() -> Dictionary:
	var id: String = String(Game.flags.get("yan_aktif", ""))
	if id == "":
		return {}
	for g in liste:
		if String(g.get("id", "")) == id:
			return g
	return {}


func adim() -> Dictionary:
	var g: Dictionary = gorev()
	if g.is_empty():
		return {}
	var st: Array = g.get("steps", [])
	var i: int = int(Game.flags.get("yan_adim", 0))
	if i < st.size():
		return st[i]
	return {}


func _simdi() -> int:
	return Game.day * 1440 + int(Game.minute)


func _kalan_dk(s: Dictionary) -> int:
	if not s.has("sure"):
		return -1
	return int(s["sure"]) - (_simdi() - int(Game.flags.get("yan_t0", _simdi())))


func _saat_uygun(s: Dictionary) -> bool:
	if not s.has("saat"):
		return true
	var a: Array = s["saat"]
	var h: float = Game.hour()
	return (h >= float(a[0]) and h < float(a[1])) or (h + 24.0 >= float(a[0]) and h + 24.0 < float(a[1]))


# ---------- HUD / hedef ----------
# v385: HUD hedef kartı tek yerden (main._update_hud): aktif yan görev > yeni başarısızlık > ana görev
func hud_hedef(mis) -> String:
	if aktif_mi():
		return objective_text()
	if _bas_t > 0.0:
		return _bas_metin
	return mis.objective_text()


func objective_text() -> String:
	var g: Dictionary = gorev()
	var s: Dictionary = adim()
	var t: String = String(s.get("obj", "..."))
	var k: int = _kalan_dk(s)
	if k >= 0:
		t += "  [%d dk kaldı]" % k
	return "Yan görev — %s: %s" % [String(g.get("title", "")), t]


func target_pos() -> Variant:
	var s: Dictionary = adim()
	match String(s.get("type", "")):
		"goto":
			if Game.by_id.has(int(s["id"])):
				return Game.pos_of(int(s["id"]))
		"mekan", "yer":
			if _hedef_id < 0:
				_hedef_bul(s)
			if _hedef_id >= 0 and Game.by_id.has(_hedef_id):
				return Game.pos_of(_hedef_id)
	return null


func _hedef_bul(s: Dictionary) -> void:
	_hedef_id = -1
	var bas: int = int(Game.flags.get("yan_bas", -1))
	if bool(s.get("ayni", false)):
		_hedef_id = bas
		return
	if bool(s.get("ayni_yer", false)):
		_hedef_id = int(Game.flags.get("yan_son_yer", -1))
		return
	if s.has("ad"):
		var adlar: Array = s["ad"] if s["ad"] is Array else [String(s["ad"])]
		var haric: Array = s.get("haric", [])
		var vy: Dictionary = Game.nearest_venue(main.player.position, 1.0e12, func(x: Dictionary) -> bool: return _ad_uyar(String(x.get("n", "")), adlar, haric))
		if not vy.is_empty():
			_hedef_id = int(vy["id"])
		return
	var tip: String = String(s.get("tip", ""))
	var baska: bool = bool(s.get("baska", false))
	var v: Dictionary = Game.nearest_venue(main.player.position, 1.0e12, func(x: Dictionary) -> bool: return MI.tip_of(x) == tip and not (baska and int(x.get("id", -1)) == bas))
	if not v.is_empty():
		_hedef_id = int(v["id"])


static func _ad_uyar(n: String, adlar: Array, haric: Array) -> bool:
	for h in haric:
		if n.contains(String(h)):
			return false
	for a in adlar:
		if n.contains(String(a)):
			return true
	return false


# ---------- kare başı (main._process, missions.update'ten sonra) ----------
func _process(delta: float) -> void:
	if _bas_t > 0.0:
		_bas_t -= delta
	if _bant_t > 0.0:
		_bant_t -= delta
		(_bant.get_parent() as Control).modulate.a = clampf(_bant_t / 0.8, 0.0, 1.0)


func update(player_pos: Vector2) -> void:
	if not ENABLED or main == null:
		return
	if not aktif_mi():
		_teklif_kontrol()
		return
	if main.dialogue.active or _bekliyor:
		return
	if Game.region != "istanbul":
		return                                   # yan görevler İstanbul'da; dönene kadar bekler
	var s: Dictionary = adim()
	if s.is_empty():
		_bitir()
		return
	if not _girildi:
		_girildi = true
		_hedef_id = -1
		Game.flags["yan_t0"] = _simdi()
	var k: int = _kalan_dk(s)
	if k < 0 and s.has("sure"):
		_basarisiz("Süre doldu. %s" % String(s.get("obj", "")))
		return
	match String(s.get("type", "")):
		"talk":
			_bekliyor = true
			main.dialogue.play(s.get("lines", []))
		"goto":
			if player_pos.distance_to(Game.pos_of(int(s["id"]))) < GOTO_RADIUS:
				_ilerle()
		"reward":
			Game.apply_fx(s.get("fx", {}))
			if s.has("msg"):
				Game.toast.emit(String(s["msg"]))
			_ilerle()
		"mekan":
			pass                                 # mekân menüsündeki eylemle ilerler (_eylem)
		"yer":
			if _hedef_id < 0:
				_hedef_bul(s)
			if _hedef_id < 0 or not Game.by_id.has(_hedef_id):
				Game.toast.emit("Yan görev: gidilecek yer bu bölgede yok, görev iptal.")
				_basarisiz("Yer bulunamadı.")
				return
			var d: float = player_pos.distance_to(Game.pos_of(_hedef_id))
			if d > GOTO_RADIUS * 2.0:
				_saat_uyarildi = false
			elif d < GOTO_RADIUS:
				if not _saat_uygun(s):
					if not _saat_uyarildi:
						_saat_uyarildi = true
						Game.toast.emit(String(s.get("saat_msg", "Şimdi kimse yok; daha sonra gel.")))
				else:
					Game.flags["yan_son_yer"] = _hedef_id
					_bekliyor = true
					main.dialogue.play(s.get("lines", []))


func _ilerle() -> void:
	_girildi = false
	_saat_uyarildi = false
	_hedef_id = -1
	Game.flags["yan_adim"] = int(Game.flags.get("yan_adim", 0)) + 1
	if adim().is_empty():
		_bitir()


func _bitir() -> void:
	var g: Dictionary = gorev()
	var id: String = String(g.get("id", ""))
	Game.flags["yan_bitti_" + id] = true
	Game.flags["yan_aktif"] = ""
	_girildi = false
	_hedef_id = -1
	Sfx.play("para", -4.0, 0.9)
	bant("YAN GÖREV TAMAMLANDI", String(g.get("title", "")), Color(1.0, 0.82, 0.3))


func _basarisiz(neden: String) -> void:
	var g: Dictionary = gorev()
	Game.flags["yan_red_" + String(g.get("id", ""))] = Game.day
	Game.flags["yan_aktif"] = ""
	_girildi = false
	_hedef_id = -1
	bant("GÖREV BAŞARISIZ", neden, Color(0.95, 0.25, 0.2))
	_bas_t = 10.0
	_bas_metin = "!Yan görev — %s: %s  —  yarın aynı yerden yeniden alabilirsin" % [String(g.get("title", "")), neden]
	Game.toast.emit("Yan görev başarısız: %s. Yarın aynı mekândan yeniden isteyebilirsin." % String(g.get("title", "")))


func bant(ust: String, alt: String, renk: Color) -> void:
	_bant.text = ust
	_bant.add_theme_color_override("font_color", renk)
	_bant_alt.text = alt
	_bant_alt.add_theme_color_override("font_color", Color(1, 1, 1))
	_bant_t = 4.0
	(_bant.get_parent() as Control).modulate.a = 1.0


func _konusma_bitti(_secim: String) -> void:
	if not _bekliyor:
		return
	_bekliyor = false
	_ilerle()


# ---------- mekân menüsü kancası (mekan_ici3d._menu) ----------
func mekan_secenekleri(mk, opts: Array) -> Array:
	if not ENABLED or Game.region != "istanbul":
		return opts
	var vid: int = int(mk._v.get("id", -1))
	if aktif_mi():
		var s: Dictionary = adim()
		if String(s.get("type", "")) != "mekan":
			return opts
		var bas: int = int(Game.flags.get("yan_bas", -1))
		var uygun: bool = false
		if bool(s.get("ayni", false)):
			uygun = vid == bas
		else:
			uygun = mk.tip == String(s.get("tip", "")) and not (bool(s.get("baska", false)) and vid == bas)
		if uygun:
			var r: Array = [{"t": "► %s (yan görev)" % String(s.get("eylem", "Görev")), "cb": _eylem}]
			r.append_array(opts)
			return r
		return opts
	for g in liste:
		var id: String = String(g.get("id", ""))
		if String(g.get("bas", "")) != mk.tip or Game.flags.has("yan_bitti_" + id):
			continue
		if int(Game.flags.get("yan_red_" + id, -1)) == Game.day:
			continue
		var r2: Array = [{"t": "► İş: %s (yan görev)" % String(g.get("title", "")), "cb": _baslat.bind(id, vid, String(g.get("teklif", "")))}]
		r2.append_array(opts)
		return r2
	return opts


func _baslat(id: String, vid: int, teklif: String) -> void:
	Game.flags["yan_aktif"] = id
	Game.flags["yan_adim"] = 0
	Game.flags["yan_bas"] = vid
	_girildi = false
	_hedef_id = -1
	var g: Dictionary = gorev()
	bant("YAN GÖREV", String(g.get("title", "")), Color(0.55, 0.85, 1.0))
	if teklif != "":
		Game.toast.emit(teklif)


func _eylem() -> void:
	var s: Dictionary = adim()
	if String(s.get("type", "")) != "mekan":
		return
	if not _saat_uygun(s):
		Game.toast.emit(String(s.get("saat_msg", "Şimdi olmaz; daha sonra gel.")))
		return
	_bekliyor = true
	main.dialogue.play(s.get("lines", []))


# ---------- v151 G1d: telefon ihbarı (Beyaz Hat) ----------
func _uygun_mu(g: Dictionary) -> bool:
	var id: String = String(g.get("id", ""))
	return not Game.flags.has("yan_bitti_" + id) and int(Game.flags.get("yan_red_" + id, -1)) != Game.day


func _gorev_bul(id: String) -> Dictionary:
	for g in liste:
		if String(g.get("id", "")) == id:
			return g
	return {}


func _teklif_kontrol() -> void:
	if not TELEFON_ENABLED or Game.region != "istanbul":
		return
	if String(Game.flags.get("yan_teklif", "")) != "":
		return
	var now: int = _simdi()
	if not Game.flags.has("yan_tel_son"):
		Game.flags["yan_tel_son"] = now - 60   # ilk ihbar oyunun ~1. saatinde
		return
	if now - int(Game.flags["yan_tel_son"]) < TEKLIF_ARA_DK:
		return
	Game.flags["yan_tel_son"] = now
	var h: float = Game.hour()
	if h < 8.0 or h >= 22.0:
		return
	for g in liste:
		if String(g.get("bas", "")) == "telefon" and _uygun_mu(g):
			Game.flags["yan_teklif"] = String(g["id"])
			Game.flags["yan_teklif_okundu"] = false
			Sfx.play("bildirim", -4.0)
			Game.toast.emit("📱 Beyaz Hat: yeni ihbar — %s. Telefonu aç (P), Beyaz Hat uygulaması." % String(g.get("title", "")))
			return


func yeni_teklif() -> bool:
	return ENABLED and TELEFON_ENABLED and String(Game.flags.get("yan_teklif", "")) != "" and not bool(Game.flags.get("yan_teklif_okundu", false))


func teklif_goruldu() -> void:
	if String(Game.flags.get("yan_teklif", "")) != "":
		Game.flags["yan_teklif_okundu"] = true


# Telefon ekranı: üst bilgi metni
func telefon_ust() -> String:
	if not ENABLED:
		return "Beyaz Hat şu an bakımda. Hat meşgul müziği: Vivaldi, Dört Mevsim, sadece kış."
	if aktif_mi():
		return "Süren iş: %s\n%s" % [String(gorev().get("title", "")), objective_text()]
	var tid: String = String(Game.flags.get("yan_teklif", ""))
	if tid != "":
		var g: Dictionary = _gorev_bul(tid)
		return "YENİ İHBAR: %s\n%s" % [String(g.get("title", "")), String(g.get("teklif", ""))]
	return "Şu an bekleyen ihbar yok. Vatandaş çay içiyor; birazdan biri bir şey görür, merak etme."


# Telefon ekranı: [tuş (1-9), başlık, alt yazı]
func telefon_satirlar() -> Array:
	var r: Array = []
	if not ENABLED:
		return r
	if aktif_mi():
		r.append([9, "İşi bırak", "Görev başarısız sayılır; yarın yeniden alınabilir"])
		return r
	if String(Game.flags.get("yan_teklif", "")) != "":
		r.append([1, "Kabul et", "Hedef haritada ve HUD'da görünür"])
		r.append([2, "Reddet", "\"Başka ekip baksın\" (bugünlük)"])
	var k: int = 3
	for g in liste:
		var bas: String = String(g.get("bas", ""))
		if not TIP_ADI.has(bas) or not _uygun_mu(g) or k > 7:
			continue
		r.append([k, "İpucu: %s" % String(g.get("title", "")), "En yakın %s haritada işaretlensin, içeride E" % String(TIP_ADI[bas])])
		k += 1
	return r


# Telefonda tuşa basıldı (n: 1..9). Dönen metin telefonda mesaj olarak görünür.
func telefon_tus(n: int, ph) -> String:
	if not ENABLED:
		return ""
	if aktif_mi():
		if n == 9:
			_basarisiz("İşi bıraktın.")
			return "İş bırakıldı. Beyaz Hat: \"Not aldık. Not defterimiz kalın.\""
		return ""
	var tid: String = String(Game.flags.get("yan_teklif", ""))
	if tid != "" and n == 1:
		var g: Dictionary = _gorev_bul(tid)
		Game.flags["yan_teklif"] = ""
		if g.is_empty():
			return ""
		_baslat(tid, -1, "")
		return "Kabul edildi: %s. Hedef haritada." % String(g.get("title", ""))
	if tid != "" and n == 2:
		Game.flags["yan_red_" + tid] = Game.day
		Game.flags["yan_teklif"] = ""
		return "Reddedildi. Beyaz Hat: \"Tamam, Murat'a verelim. Murat izinde. Neyse.\""
	for row in telefon_satirlar():
		if int(row[0]) != n or n < 3:
			continue
		var idx: int = 3
		for g in liste:
			var bas: String = String(g.get("bas", ""))
			if not TIP_ADI.has(bas) or not _uygun_mu(g):
				continue
			if idx == n:
				var v: Dictionary = Game.nearest_venue(main.player.position, 1.0e12, func(x: Dictionary) -> bool: return MI.tip_of(x) == bas)
				if v.is_empty():
					return "Bu bölgede uygun %s yok." % String(TIP_ADI[bas])
				ph.waypoint = Game.venue_pos(v)
				ph.waypoint_name = String(v.get("n", ""))
				return "İşaretlendi: %s. İçeri gir, tezgâhta E → \"► İş\"." % ph.waypoint_name
			idx += 1
	return ""
