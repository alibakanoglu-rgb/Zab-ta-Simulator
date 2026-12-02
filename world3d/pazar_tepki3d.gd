extends Node3D
# v131 F3b: Pazarın denetime tepkisi ve pazar itibarı.
#  - Tutanak yazılan tezgâhın esnafı tezgâhı toplar: ~12 sn kasa toplar (tente yavaşça iner), sonra elinde kasa
#    koridordan çıkıp gider; o tezgâhın önündeki müşteri dağılır. O gün tezgâh toplanmış (alçak) kalır.
#  - Her pazarın kendi esnaf itibarı var (Game.flags "pazar_itibar", kayda girer): doğru "uygun" +1, uyarı +1,
#    hileliye tutanak −1, haksız tutanak −3, hileliye "uygun" 0. İtibar ±8 ile sınırlı.
#  - Pazara girince itibara göre karşılama; tezgâh önünden geçerken esnaf laf atar (güler yüzlü / soğuk /
#    düşmanca); itibar yüksekse günde bir kez çay ikramı (enerji +3). Düşükken esnaf el sallamaz, sırtını döner.
# Bağlantı: pazar_esnaf3d._on_inspected → karar(); pazar3d._update_people → kisi(); main HUD → pazar_esnaf ipucu → ton().
# KAPATMA: ENABLED = false → tezgâh toplanmaz, itibar değişmez, pazar eskisi gibi.

const ENABLED: bool = true
const TR = preload("res://world3d/terrain3d.gd")
const TOPLA_SN: float = 12.0                 # tezgâhı toplama süresi
const GIT_SN: float = 30.0                   # kasa elde yürüyüp gitme süresi
const DAGIL_SN: float = 14.0                 # müşterinin uzaklaşma süresi
const LAF_SN: float = 14.0                   # iki laf arası en az süre
const SINIR: int = 8
const KARSILA: Dictionary = {
	"iyi": ["Pazarcılar el sallıyor: \"Hoş geldin amirim, buyur bir çay!\"", "\"Bizim zabıta geldi!\" diye bağırdı biri. Bu sefer iyi anlamda."],
	"orta": ["Pazar her zamanki gibi gürültülü. Kimse seni fark etmemiş gibi yapıyor.", "Pazarda domates kokusu, bağırış, bir de seni görünce kısılan iki ses."],
	"kotu": ["Fısıltı tezgâhtan tezgâha yayıldı: \"Zabıta geldi, etiketleri asın!\"", "Sen girer girmez üç tezgâhın radyosu aynı anda kısıldı."],
}
const LAF: Dictionary = {
	"iyi": ["Amirim, domatesler bugün bal gibi, bir tane al!", "Hayırlı işler amirim!", "Bak etiket burada, kocaman yazdık!", "Geçen sefer adil davrandın, unutmadık."],
	"orta": ["Buyur abla, buyur abi... ha, zabıta. Buyur yine de.", "Tartı ayarlı, merak etme.", "Bugün bereket yok be amirim."],
	"kotu": ["Geldi yine kâğıt kalem...", "Bizi batırmaya mı geldin amirim?", "Fotoğraf çekme, izin vermedim!", "Remzi'nin tezgâhı gitti, sıra kimde?"],
}
const TOPLARKEN: Array = ["Toplanın, toplanın... Bugün bize pazar yok.", "Hayırlı olsun amirim, ekmeğimizle oynadın.", "Tamam, tamam, gidiyorum. Kasayı da götürüyorum, ona da tutanak yaz!"]

var w                                        # world3d.gd
var _saat: float = 0.0
var _olay: Dictionary = {}                   # "gün|vid|si" → {"k": karar, "t0": _saat}
var _laf_t: float = 0.0
var _son_cur: int = -1
var _t: float = 0.0


func setup(world) -> void:
	w = world


func _vid() -> int:
	var pz = w.pazar3d if w != null else null
	if pz == null or int(pz._cur) < 0:
		return -1
	return int(Game.venues[int(pz._cur)].get("id", 0))


func _key(vid: int, si: int) -> String:
	return "%d|%d|%d" % [Game.day, vid, si]


# ---------------- itibar ----------------

func itibar(vid: int) -> int:
	var d = Game.flags.get("pazar_itibar", {})
	if not (d is Dictionary):
		return 0
	return int((d as Dictionary).get(str(vid), 0))


func _itibar_ekle(vid: int, n: int) -> void:
	var d = Game.flags.get("pazar_itibar", {})
	if not (d is Dictionary):
		d = {}
	var v: int = clampi(int((d as Dictionary).get(str(vid), 0)) + n, -SINIR, SINIR)
	(d as Dictionary)[str(vid)] = v
	Game.flags["pazar_itibar"] = d


func ton(vid: int = -2) -> String:
	if vid == -2:
		vid = _vid()
	var it: int = itibar(vid)
	if it >= 3:
		return "iyi"
	if it <= -3:
		return "kotu"
	return "orta"


static func ton_adi(t: String) -> String:
	match t:
		"iyi":
			return "güler yüzlü"
		"kotu":
			return "düşmanca"
	return "temkinli"


# pazar_esnaf3d denetim kararı (anahtar "gün|vid|si", karar, tezgâh kaydı) bildirir.
func karar(key: String, k: String, rec: Dictionary) -> void:
	if not ENABLED or key == "":
		return
	var parca: PackedStringArray = key.split("|")
	if parca.size() < 3:
		return
	var vid: int = int(parca[1])
	var hile: bool = bool(rec.get("hile", false))
	var once: String = ton(vid)
	match k:
		"uygun":
			_itibar_ekle(vid, 0 if hile else 1)
		"uyari":
			_itibar_ekle(vid, 1)
		"tutanak":
			_itibar_ekle(vid, -1 if hile else -3)
			for eski in _olay.keys():
				if int(String(eski).split("|")[0]) != Game.day:
					_olay.erase(eski)
			_olay[key] = {"k": k, "t0": _saat}
			_laf_t = 3.0
	var sonra: String = ton(vid)
	if sonra != once and w != null and w.main != null:
		w.main._on_toast("Pazarın havası değişti: esnaf artık sana %s bakıyor." % ton_adi(sonra))


# ---------------- pazar3d kişi kancası ----------------

# Tezgâh si'ye tutanak yazılalı geçen sn (tutanak yoksa -1).
func _oran(si: int) -> float:
	if not ENABLED or si < 0:
		return -1.0
	var o: Dictionary = _olay.get(_key(_vid(), si), {})
	if o.is_empty():
		return -1.0
	return _saat - float(o["t0"])


# Pazar kişisinin bu karedeki hâli. Boş sözlük = değişiklik yok. Aksi halde {"pos", "yaw", "yuru", "gizli", "kip"}.
func kisi(si: int, kind: int, pos: Vector3, yaw: float) -> Dictionary:
	if not ENABLED:
		return {}
	if w != null and w.pazar_itibar != null and si >= 0:
		var ov0: Dictionary = w.pazar_itibar.kisi(_key(_vid(), si), kind, pos, yaw)   # v135 F3c: kaçan / etiket yazan esnaf
		if not ov0.is_empty():
			return ov0
	var t: float = _oran(si)
	if t < 0.0:
		if kind == 0 and ton() == "kotu":
			return {"pos": pos, "yaw": yaw + 2.4, "yuru": false, "gizli": false, "kip": "dur"}   # el sallamaz, yarı sırtını döner
		return {}
	var geri: Vector3 = Vector3(0.0, 0.0, 1.0).rotated(Vector3.UP, yaw)   # yüz -Z: arkası +Z
	if kind == 0:
		if t < TOPLA_SN:
			return {"pos": pos, "yaw": yaw + PI, "yuru": false, "gizli": false, "kip": "kasa"}
		var g: float = t - TOPLA_SN
		if g > GIT_SN:
			return {"gizli": true}
		# önce arkaya 1.5 m, sonra yan yana koridor boyunca uzaklaş
		var yan: Vector3 = Vector3(1.0, 0.0, 0.0).rotated(Vector3.UP, yaw)
		var p: Vector3 = pos + geri * minf(g * 0.8, 1.5)
		var yy: float = atan2(-geri.x, -geri.z)          # yüz yürüdüğü yöne (-Z kuralı)
		if g * 0.8 > 1.5:
			p += yan * (g * 0.8 - 1.5)
			yy = atan2(-yan.x, -yan.z)
		return {"pos": p, "yaw": yy, "yuru": true, "gizli": false, "kip": "tasi"}
	if kind == 1:
		if t > DAGIL_SN:
			return {"gizli": true}
		var p2: Vector3 = pos + geri * (t * 0.9)
		return {"pos": p2, "yaw": yaw + PI, "yuru": true, "gizli": false, "kip": "yuru"}
	return {}


# Tezgâh mesh'i için y ölçeği (1 = açık, 0.35 = toplanmış).
func tezgah_y(si: int) -> float:
	var t: float = _oran(si)
	if t < 0.0:
		return 1.0
	return lerpf(1.0, 0.35, clampf((t - 3.0) / (TOPLA_SN - 3.0), 0.0, 1.0))


# ---------------- her kare ----------------

func _process(delta: float) -> void:
	if not ENABLED or w == null or w.main == null or Game.paused:
		return
	_saat += delta
	_laf_t -= delta
	var pz = w.pazar3d
	if pz == null:
		return
	var cur: int = int(pz._cur)
	if cur != _son_cur:
		_son_cur = cur
		if cur >= 0:
			var tn: String = ton()
			var ks: Array = KARSILA[tn]
			w.main._on_toast(String(ks[(Game.day + cur) % ks.size()]))
	if cur < 0 or not pz._layouts.has(cur):
		return
	var st: Array = (pz._layouts[cur] as Dictionary)["stalls"]
	# toplanan tezgâhların tentesi iner
	var mm: MultiMesh = pz._stall_mm.multimesh
	var vid: int = _vid()
	for key in _olay:
		var parca: PackedStringArray = String(key).split("|")
		if int(parca[0]) != Game.day or int(parca[1]) != vid:
			continue
		var si: int = int(parca[2])
		if si < 0 or si >= st.size() or si >= mm.instance_count:
			continue
		var s: Array = st[si]
		var sp: Vector3 = s[0]
		var b: Basis = Basis(Vector3.UP, float(s[1])).scaled(Vector3(1.0, tezgah_y(si), 1.0))
		mm.set_instance_transform(si, Transform3D(b, Vector3(sp.x, sp.y + TR.at(sp.x, sp.z), sp.z)))
	_t -= delta
	if _t > 0.0:
		return
	_t = 0.5
	if bool(w.main.car.driving) or _laf_t > 0.0:
		return
	# en yakın tezgâh esnafı laf atar; toplanan tezgâh varsa önce o söylenir
	var me: Vector2 = w.main.player.position / 8.0
	var bd: float = 3.2
	var bi: int = -1
	for si2 in st.size():
		var p0: Vector3 = (st[si2] as Array)[0]
		var d: float = Vector2(p0.x, p0.z).distance_to(me)
		if d < bd:
			bd = d
			bi = si2
	if bi < 0:
		return
	var p1: Vector3 = (st[bi] as Array)[0]
	var px: Vector2 = Vector2(p1.x, p1.z) * 8.0
	var tt: float = _oran(bi)
	_laf_t = LAF_SN
	if tt >= 0.0 and tt < TOPLA_SN + 6.0:
		w.main.bubbles.say(px, String(TOPLARKEN[int(_saat) % TOPLARKEN.size()]))
		return
	if tt >= 0.0:
		return
	var tn2: String = ton()
	var ls: Array = LAF[tn2]
	w.main.bubbles.say(px, String(ls[(int(_saat * 7.0) + bi) % ls.size()]))
	if tn2 == "iyi":
		var cd = Game.flags.get("pazar_cay", {})        # pazar → son çay günü
		if not (cd is Dictionary):
			cd = {}
		if int((cd as Dictionary).get(str(vid), 0)) != Game.day:
			(cd as Dictionary)[str(vid)] = Game.day
			Game.flags["pazar_cay"] = cd
			Game.energy = mini(100, Game.energy + 3)
			w.main._on_toast("Esnaf ince belli bardakta bir çay uzattı. Bu sefer kabul ettin. (+3 enerji)")
