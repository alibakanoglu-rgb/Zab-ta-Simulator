extends Node3D
# v135 F3c: Pazar itibarının sonuçları (v131 pazar_tepki3d itibarının üstüne).
#  - İtibar DÜŞÜK ("kotu"): esnaf seni ~14 m'den görünce açığını kapatır (tezgâh başına günde bir kez, rastgele ama sabit):
#      etiketsiz tezgâh → %50 arkasını dönüp aceleyle etiket yazar ("asti": ipucu kaybolur, kart çıkar),
#                         %50 tezgâhı bırakıp kaçar ("kacti": tezgâh sahipsiz, E ile el koyma tutanağı);
#      tartısı eksik tezgâh → %40 tartıyı ayarlar ("duzeltti": kontrol tartısı artık tutar, hile kalmaz).
#  - İtibar YÜKSEK ("iyi"): pazara girdikten ~15 sn sonra yakındaki bir esnaf kulağına ihbar fısıldar (günde bir kez,
#    pazar başına): hileli bir tezgâhın adı + neden; tezgâhın üstünde kırmızı "!" işareti (2 dk ya da denetlenene dek).
# Bağlantı: pazar_esnaf3d._rec → rec_duzelt(); pazar_tepki3d.kisi → kisi() (kaçan esnaf); pazar_esnaf3d key_e/hud_prompt
# "kacti" kaydını tanır. Durum kayda girmez (gün değişince sıfırlanır).
# KAPATMA: ENABLED = false → esnaf itibara göre açık kapatmaz/kaçmaz, ihbar gelmez (v131 davranışı).

const ENABLED: bool = true
const TR = preload("res://world3d/terrain3d.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const GOR_M: float = 14.0                    # esnafın zabıtayı fark ettiği mesafe
const KAC_SN: float = 7.0                    # kaçan esnafın görünür kaldığı süre
const ASMA_SN: float = 3.5                   # etiket yazarken arkasını döndüğü süre
const IHBAR_SN: float = 15.0                 # pazara girdikten sonra ihbara kadar
const ISARET_SN: float = 120.0
const ASAR: Array = ["Dur dur, etiket burada bir yerdeydi...", "Oğlum çabuk kalemi ver, zabıta geliyor!", "Etiket hep oradaydı amirim, rüzgâr uçurmuştu!"]
const KACAR: Array = ["Zabıtaaa! Ben yokum!", "Tezgâha göz kulak ol, ben bir çay içip geliyorum!", "Kaçtım ben, kaçtım!"]
const AYAR: Array = ["Tartıyı bir ayarlayayım hele...", "Bu tartı sabah biraz yorgundu, şimdi düzeldi."]
const FISILTI: Array = ["Amirim, kulağına bir şey: %s %s. Benden duymuş olma.", "Amirim, bizi rezil eden biri var: %s, %s. Ben söylemedim!",
	"Abi, sen iyi adamsın, söyleyeyim: %s %s. Herkes biliyor ama kimse demiyor."]

var w                                        # world3d.gd
var _durum: Dictionary = {}                  # "gün|vid|si" → {"tip": asti/kacti/duzeltti/yok, "t0": _saat}
var _ihbar: Dictionary = {}                  # "gün|vid" → hedef si (−1 = yok/bitti)
var _isaret: Label3D
var _isaret_key: String = ""
var _isaret_si: int = -1
var _isaret_t: float = 0.0
var _giris_t: float = 0.0
var _son_cur: int = -1
var _uyardi: Dictionary = {}                 # "gün|vid" → düşman pazar toast'u gösterildi
var _saat: float = 0.0
var _t: float = 0.0


func setup(world) -> void:
	w = world
	_isaret = Label3D.new()
	_isaret.font = FONT
	_isaret.font_size = 120
	_isaret.pixel_size = 0.006
	_isaret.text = "!"
	_isaret.modulate = Color(0.95, 0.12, 0.08)
	_isaret.outline_size = 18
	_isaret.outline_modulate = Color(1.0, 0.95, 0.8)
	_isaret.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_isaret.no_depth_test = true
	_isaret.visible = false
	add_child(_isaret)


func _pz():
	return w.pazar3d if w != null else null


func _vid() -> int:
	var pz = _pz()
	if pz == null or int(pz._cur) < 0:
		return -1
	return int(Game.venues[int(pz._cur)].get("id", 0))


func _key(si: int) -> String:
	return "%d|%d|%d" % [Game.day, _vid(), si]


static func _tarti_hile(rec: Dictionary) -> bool:
	return float(rec.get("tarti", 0.0)) > 0.0 and float(rec.get("gercek", 0.0)) < float(rec.get("tarti", 0.0)) - 0.001


# pazar_esnaf3d._rec: tezgâh kaydını bugünkü tepkiye göre değiştirilmiş KOPYA olarak döndür (asıl veri bozulmaz).
func rec_duzelt(key: String, rec: Dictionary) -> Dictionary:
	if not ENABLED or rec.is_empty():
		return rec
	var o: Dictionary = _durum.get(key, {})
	if o.is_empty():
		return rec
	var tip: String = String(o["tip"])
	if tip == "yok":
		return rec
	var r: Dictionary = rec.duplicate()
	match tip:
		"asti":
			r["etiket_var"] = true
			r["etiket"] = "elle yazıldı, mürekkep ıslak"
			r["hile"] = _tarti_hile(rec)
			r["laf"] = "Etiket hep oradaydı amirim, rüzgâr uçurmuştu! Bak, yazısı bile taze... yani, temiz."
		"duzeltti":
			r["gercek"] = float(rec.get("tarti", 0.0))
			r["hile"] = not rec.get("etiket_var", true)
			r["laf"] = "Tartıyı sabah ayarlattım amirim, gönül rahatlığıyla tart!"
		"kacti":
			r["kacti"] = true
	return r


# pazar_tepki3d.kisi: kaçan / etiket yazan esnafın bu karedeki hâli (boş = değişiklik yok).
func kisi(key: String, kind: int, pos: Vector3, yaw: float) -> Dictionary:
	if not ENABLED or kind != 0:
		return {}
	var o: Dictionary = _durum.get(key, {})
	if o.is_empty():
		return {}
	var g: float = _saat - float(o["t0"])
	match String(o["tip"]):
		"kacti":
			if g > KAC_SN:
				return {"gizli": true}
			# arkaya 1.2 m, sonra yana koşar adım kalabalığa karışır
			var geri: Vector3 = Vector3(0.0, 0.0, 1.0).rotated(Vector3.UP, yaw)
			var yan: Vector3 = Vector3(-1.0, 0.0, 0.0).rotated(Vector3.UP, yaw)
			var p: Vector3 = pos + geri * minf(g * 1.6, 1.2)
			var yy: float = atan2(-geri.x, -geri.z)
			if g * 1.6 > 1.2:
				p += yan * (g * 1.6 - 1.2) * 1.3
				yy = atan2(-yan.x, -yan.z)
			return {"pos": p, "yaw": yy, "yuru": true, "gizli": false, "kip": "yuru"}
		"asti":
			if g < ASMA_SN:
				return {"pos": pos, "yaw": yaw + PI, "yuru": false, "gizli": false, "kip": "kasa"}   # arkasını dönmüş, etiket yazıyor
	return {}


# pazar_esnaf3d.key_e: sahipsiz (kaçılmış) tezgâha el koyma tutanağı (ödül + mesaj; karar kaydı pazar_esnaf3d'de).
func el_koy(key: String, rec: Dictionary) -> void:
	Game.apply_fx({"amir": 1})
	Sfx.play("duduk", -8.0)
	w.main._on_toast("%s tezgâhını sahipsiz bıraktı. El koyma tutanağı tuttun; mallar belediye deposuna. (Amir +1) Yarın gelip ağlayacak." % String(rec.get("esnaf", "Esnaf")))
	if _isaret_key == key:
		_isaret_si = -1


func _process(delta: float) -> void:
	if not ENABLED or w == null or w.main == null or Game.paused:
		return
	_saat += delta
	_isaret_t -= delta
	_isaret_guncelle()
	_t -= delta
	if _t > 0.0:
		return
	_t = 0.5
	var pz = _pz()
	var pe = w.pazar_esnaf
	var tk = w.pazar_tepki
	if pz == null or pe == null or tk == null:
		return
	var cur: int = int(pz._cur)
	if cur != _son_cur:
		_son_cur = cur
		_giris_t = _saat
		_isaret_si = -1
		for eski in _durum.keys():
			if int(String(eski).split("|")[0]) != Game.day:
				_durum.erase(eski)
	if cur < 0 or not pz._layouts.has(cur) or bool(w.main.car.driving):
		return
	var st: Array = (pz._layouts[cur] as Dictionary)["stalls"]
	var me: Vector2 = w.main.player.position / 8.0
	var ton: String = tk.ton()
	if ton == "kotu":
		_dusman(st, me, pe)
	elif ton == "iyi":
		_dost(st, me, pe)


# Düşük itibar: seni gören esnaf açığını kapatır.
func _dusman(st: Array, me: Vector2, pe) -> void:
	var bd: float = GOR_M
	var b_si: int = -1
	var b_tip: String = ""
	for si in st.size():
		var key: String = _key(si)
		if _durum.has(key) or pe._done.has(key):
			continue
		var p0: Vector3 = (st[si] as Array)[0]
		var d: float = Vector2(p0.x, p0.z).distance_to(me)
		if d > GOR_M:
			continue
		var rec: Dictionary = pe._rec(si)
		var h: int = absi(hash(key + "itibar")) % 100
		var tip: String = "yok"
		if not bool(rec.get("etiket_var", true)):
			tip = "asti" if h < 50 else "kacti"
		elif _tarti_hile(rec) and h < 40:
			tip = "duzeltti"
		_durum[key] = {"tip": tip, "t0": _saat}
		if tip != "yok" and d < bd:
			bd = d
			b_si = si
			b_tip = tip
	if b_si < 0:
		return
	var p1: Vector3 = (st[b_si] as Array)[0]
	var px: Vector2 = Vector2(p1.x, p1.z) * 8.0
	var n: int = int(_saat * 3.0) + b_si
	match b_tip:
		"asti":
			w.main.bubbles.say(px, String(ASAR[n % ASAR.size()]))
		"kacti":
			w.main.bubbles.say(px, String(KACAR[n % KACAR.size()]))
			var rec2: Dictionary = pe._rec(b_si)
			w.main._on_toast("%s seni görünce tezgâhı bırakıp kalabalığa karıştı. Tezgâh sahipsiz kaldı." % String(rec2.get("esnaf", "Esnaf")))
		"duzeltti":
			w.main.bubbles.say(px, String(AYAR[n % AYAR.size()]))
	var uk: String = "%d|%d" % [Game.day, _vid()]
	if not _uyardi.has(uk) and b_tip != "kacti":
		_uyardi[uk] = true
		w.main._on_toast("Pazar sana küs: seni gören esnaf açığını kapatıyor (etiket asıyor, tartı ayarlıyor, kaçıyor). Adil denetimle itibar geri gelir.")


# Yüksek itibar: bir esnaf hileli tezgâhı ihbar eder.
func _dost(st: Array, me: Vector2, pe) -> void:
	var ik: String = "%d|%d" % [Game.day, _vid()]
	if _ihbar.has(ik) or _saat - _giris_t < IHBAR_SN:
		return
	# fısıldayan: oyuncuya 6 m içindeki en yakın tezgâh
	var bd: float = 6.0
	var fi: int = -1
	for si in st.size():
		var p0: Vector3 = (st[si] as Array)[0]
		var d: float = Vector2(p0.x, p0.z).distance_to(me)
		if d < bd:
			bd = d
			fi = si
	if fi < 0:
		return
	var aday: Array = []
	for si2 in st.size():
		if si2 == fi:
			continue
		var key: String = _key(si2)
		if pe._done.has(key):
			continue
		var rec: Dictionary = pe._rec(si2)
		if bool(rec.get("hile", false)) and not bool(rec.get("kacti", false)):
			aday.append(si2)
	if aday.is_empty():
		_ihbar[ik] = -1
		return
	var hi: int = int(aday[absi(hash(ik)) % aday.size()])
	_ihbar[ik] = hi
	var hr: Dictionary = pe._rec(hi)
	var neden: String = "malında bir iş var"
	if not bool(hr.get("etiket_var", true)):
		neden = "etiket asmıyor, fiyatı müşterinin yüzüne bakıp söylüyor"
	elif _tarti_hile(hr):
		neden = "tartısı eksik tartıyor"
	var p1: Vector3 = (st[fi] as Array)[0]
	var fr: Dictionary = pe._rec(fi)
	var cumle: String = String(FISILTI[absi(hash(ik + "f")) % FISILTI.size()]) % [String(hr.get("esnaf", "biri")), neden]
	w.main.bubbles.say(Vector2(p1.x, p1.z) * 8.0, cumle)
	w.main._on_toast("İhbar (%s): %s — %s. Tezgâhın üstünde kırmızı işaret var." % [String(fr.get("esnaf", "esnaf")), String(hr.get("esnaf", "")), neden])
	_isaret_si = hi
	_isaret_key = _key(hi)
	_isaret_t = ISARET_SN


func _isaret_guncelle() -> void:
	var pz = _pz()
	var goster: bool = _isaret_si >= 0 and _isaret_t > 0.0 and pz != null and int(pz._cur) >= 0
	if goster and w.pazar_esnaf != null and w.pazar_esnaf._done.has(_isaret_key):
		goster = false
		_isaret_si = -1
	if goster and not pz._layouts.has(int(pz._cur)):
		goster = false
	if not goster:
		_isaret.visible = false
		return
	var st: Array = (pz._layouts[int(pz._cur)] as Dictionary)["stalls"]
	if _isaret_si >= st.size():
		_isaret.visible = false
		return
	var p0: Vector3 = (st[_isaret_si] as Array)[0]
	_isaret.position = Vector3(p0.x, p0.y + TR.at(p0.x, p0.z) + 2.7 + sin(_saat * 3.0) * 0.12, p0.z)
	_isaret.visible = true
