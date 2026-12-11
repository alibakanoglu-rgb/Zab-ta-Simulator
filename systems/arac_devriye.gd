extends Node
# v401 A1-b: Araçla devriye. Zabıta aracındayken J (telsiz) = amirlikten devriye hattı iste.
# Hat 4 noktadan oluşur ve her nokta bir öncekinden 200-500 m uzakta, araç girebilen yolda seçilir:
#  * kontrol: noktadan araçla geç (20 m),
#  * işgal:   noktada kaldırım işgali var; camdan uyar (Q) ya da in, topla/uyar (E/Q),
#  * acil:    telsiz ihbarı; süre kısa, siren (G) açık varırsan amir ayrıca memnun.
# Her ayağın süresi mesafeye göre verilir; süre biterse ya da 3 sert çarpışma olursa devriye başarısız olur
# ve HUD kartı 6 sn kırmızı kalıp kapanır. Günde en çok 3 devriye. Hedef, mini harita/3D ışık sütunu ve
# HUD görev kartı main.nav_target / _update_hud üzerinden gösterilir.
# KAPATMA: aşağıdaki ENABLED = false (J araçta eskisi gibi bir şey yapmaz).

const ENABLED: bool = true
const NOKTA_SAYI: int = 4
const RMIN: float = 1600.0          # 200 m
const RMAX: float = 4000.0          # 500 m
const VARIS: float = 160.0          # 20 m
const GUNLUK: int = 3
const KONTROL_SOZ: Array = [
	"Telsiz: \"Burası temiz amirim, devam.\"",
	"Telsiz: \"Simitçi yerinde, çaycı yerinde, dünya yerinde. Devam.\"",
	"Telsiz: \"Kaldırımda yalnız güvercin var, onlara ceza yok.\"",
	"Telsiz: \"Bakkal Remzi el salladı, sen de salla. Devam.\"",
	"Telsiz: \"Kontrol tamam. Bu arada köşede kestane kokusu var, bilgin olsun.\"",
]
const ISGAL_SOZ: Array = [
	"Telsiz: \"Vatandaş ihbarı: kaldırıma yine bir şeyler taşmış. Bir göz at.\"",
	"Telsiz: \"Oradaki esnaf tezgâhı yola uzatmış diyorlar. Camdan bir seslen.\"",
	"Telsiz: \"Kaldırımda yürünmüyormuş, bisiklet bile geçmiyormuş. Bak bakalım.\"",
]
const ACIL_SOZ: Array = [
	"Telsiz: \"ACİL! Pazar yerinde domates fiyatı yüzünden arbede. Sireni aç, çabuk!\"",
	"Telsiz: \"ACİL! Seyyar kokoreççi trafiği kilitlemiş, kornalar susmuyor!\"",
	"Telsiz: \"ACİL! İki esnaf aynı kaldırım için kavgada. Biri tabure fırlatmış!\"",
	"Telsiz: \"ACİL! Düğün konvoyu ara sokakta sıkıştı, davulcu yolda!\"",
]
const ACIL_VARIS: Array = [
	"Siren duyulunca kalabalık dağıldı. Domatesler kurtarıldı.",
	"Kokoreççi tezgâhı kaldırdı: \"Tamam abi, gidiyorum, bir yarım ekmek de sana.\"",
	"Esnaflar el sıkıştı. Tabure sahibine teslim edildi.",
	"Davulcu yol verdi. Gelin arabası korna çalarak teşekkür etti.",
]

var main = null
var aktif: bool = false
var noktalar: Array = []            # {pos, tur, ad, item, sure}
var sira: int = 0
var kalan: float = 0.0
var sert: int = 0
var siren_tam: int = 0
var _vardi: bool = false
var _iptal_t: float = 0.0
var _bas_t: float = 0.0
var _bas_metin: String = ""
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func setup(m) -> void:
	main = m
	_rng.randomize()


# ---------- dış arayüz ----------
func aktif_mi() -> bool:
	return ENABLED and aktif and sira < noktalar.size()


func target_pos() -> Variant:
	if not aktif_mi():
		return null
	return noktalar[sira]["pos"]


# Boş dize = devriye HUD'a karışmıyor. "!" ile başlarsa hud.gd kırmızı başarısız kartı çizer.
func hud_text() -> String:
	if aktif_mi():
		var n: Dictionary = noktalar[sira]
		var tp: Vector2 = n["pos"]
		var m: int = int(main.player.position.distance_to(tp) / 8.0)
		var t: String = ""
		match String(n["tur"]):
			"isgal":
				t = "%s yakınında işgal — Q ile camdan uyar (%d m)" % [String(n["ad"]), m] if _vardi else "%s yakınında işgal ihbarı (%d m)" % [String(n["ad"]), m]
			"acil":
				t = "ACİL — %s (%d m)%s" % [String(n["ad"]), m, "" if main.siren.on else " · G: siren"]
			_:
				t = "Kontrol noktası: %s (%d m)" % [String(n["ad"]), m]
		return "Araç devriyesi %d/%d: %s  [%d sn]" % [sira + 1, noktalar.size(), t, int(ceilf(kalan))]
	if _bas_t > 0.0:
		return _bas_metin
	return ""


func carpti(hard: bool) -> void:
	if not aktif_mi() or not hard:
		return
	sert += 1
	if sert >= 3:
		_basarisiz("Üç sert çarpışma. Amir Rıza: \"Devriye değil çarpışan araba oynuyorsun.\"")
	else:
		Game.toast.emit("Devriyede sert çarpışma (%d/3). Üçüncüde devriye iptal." % sert)


# J araçtayken: devriye yoksa başlat; varsa durum + 3 sn içinde ikinci J ile bırak.
func telsiz() -> void:
	if not ENABLED:
		return
	var simdi: float = Time.get_ticks_msec() / 1000.0
	if aktif_mi():
		if simdi < _iptal_t:
			aktif = false
			Game.apply_fx({"amir": -1})
			main.yan_gorev.bant("DEVRİYE BIRAKILDI", "Amir Rıza: \"Peki, çay molası mı? Not aldım.\" (Amir -1)", Color(0.95, 0.6, 0.2))
			return
		_iptal_t = simdi + 3.0
		Game.toast.emit("Devriye sürüyor (%d/%d). Bırakmak için 3 sn içinde yine J." % [sira + 1, noktalar.size()])
		return
	var sayi: int = int(Game.flags.get("ad_n", 0)) if int(Game.flags.get("ad_gun", -1)) == Game.day else 0
	if sayi >= GUNLUK:
		Game.toast.emit("Telsiz: \"Bugünlük %d devriye yeter amirim, yakıt ödeneği bitti.\"" % GUNLUK)
		return
	if not _hat_kur(main.car.position):
		Game.toast.emit("Telsiz: \"Buralarda araçla devriye hattı çıkmadı, ana yola çık.\"")
		return
	Game.flags["ad_gun"] = Game.day
	Game.flags["ad_n"] = sayi + 1
	aktif = true
	sira = 0
	sert = 0
	siren_tam = 0
	_bas_t = 0.0
	_ayak_baslat()
	Sfx.play("bildirim", -6.0)
	main.yan_gorev.bant("ARAÇ DEVRİYESİ", "%d nokta. Mini haritadaki sarı hedefi izle." % noktalar.size(), Color(0.98, 0.78, 0.25))


func iptal_sessiz() -> void:
	aktif = false


# ---------- hat kurma ----------
func _yol_mu(q: Vector2) -> bool:
	var tt: int = Game.tile_type(q)
	return (tt == 5 or tt == 1) and main.car._fits_at(q, 0.0)


# Noktanın 64 px çevresinde araç girebilen yol karosu (yoksa INF).
func _yakin_yol(p: Vector2) -> Vector2:
	if _yol_mu(p):
		return p
	for r in [24.0, 40.0, 56.0, 72.0]:
		for a in 12:
			var q: Vector2 = p + Vector2.from_angle(a * TAU / 12.0) * r
			if _yol_mu(q):
				return q
	return Vector2.INF


func _ad(p: Vector2) -> String:
	var best: float = 2400.0
	var ad: String = ""
	for v in Game.venues:
		var d: float = p.distance_to(Game.venue_pos(v))
		if d < best:
			best = d
			ad = String(v["n"])
	return ad if ad != "" else "ara sokak"


func _hat_kur(bas: Vector2) -> bool:
	noktalar.clear()
	var onceki: Vector2 = bas
	var acil_sira: int = _rng.randi_range(1, NOKTA_SAYI - 1) if main.siren.ENABLED else -1
	for i in NOKTA_SAYI:
		var n: Dictionary = {}
		if i != acil_sira and _rng.randf() < 0.6:
			n = _isgal_noktasi(onceki)
		if n.is_empty():
			n = _yol_noktasi(onceki)
		if n.is_empty():
			return false
		if i == acil_sira:
			n["tur"] = "acil"
			n["item"] = -1
		noktalar.append(n)
		onceki = n["pos"]
	return true


func _uzak_mi(q: Vector2) -> bool:
	for n in noktalar:
		if q.distance_to(n["pos"]) < RMIN * 0.6:
			return false
	return true


func _isgal_noktasi(o: Vector2) -> Dictionary:
	var adaylar: Array = []
	var its: Array = main.patrol.items
	for i in its.size():
		if int(its[i]["state"]) != 0:
			continue
		var ip: Vector2 = its[i]["pos"]
		var d: float = ip.distance_to(o)
		if d >= RMIN and d <= RMAX and _uzak_mi(ip):
			adaylar.append(i)
	adaylar.shuffle()
	for k in mini(adaylar.size(), 12):
		var idx: int = int(adaylar[k])
		var ip: Vector2 = its[idx]["pos"]
		var q: Vector2 = _yakin_yol(ip)
		if q != Vector2.INF:
			return {"pos": q, "tur": "isgal", "ad": _ad(ip), "item": idx, "ipos": ip}
	return {}


func _yol_noktasi(o: Vector2) -> Dictionary:
	for _k in 160:
		var q: Vector2 = o + Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(RMIN, RMAX)
		if _yol_mu(q) and _uzak_mi(q) and main.car._fits_at(q + Vector2(0, 40), 0.0):
			return {"pos": q, "tur": "kontrol", "ad": _ad(q), "item": -1}
	return {}


func _ayak_baslat() -> void:
	_vardi = false
	var n: Dictionary = noktalar[sira]
	var nerden: Vector2 = main.car.position if main.car.driving else main.player.position
	var d: float = nerden.distance_to(n["pos"])
	match String(n["tur"]):
		"acil":
			kalan = d / 105.0 + 25.0
			Game.toast.emit(String(ACIL_SOZ[_rng.randi() % ACIL_SOZ.size()]))
			Sfx.play("saygi_siren", -14.0, 1.2)
		"isgal":
			kalan = d / 70.0 + 70.0
			Game.toast.emit(String(ISGAL_SOZ[_rng.randi() % ISGAL_SOZ.size()]))
		_:
			kalan = d / 70.0 + 45.0
			Game.toast.emit("Telsiz: \"Sıradaki kontrol noktası %s.\"" % String(n["ad"]))


# ---------- akış ----------
func _process(delta: float) -> void:
	if _bas_t > 0.0:
		_bas_t -= delta
	if not aktif_mi():
		return
	kalan -= delta
	if kalan <= 0.0:
		_basarisiz("Süre doldu. Telsiz: \"Amirim, vatandaş bizi bekledi, biz gelmedik.\"")
		return
	var n: Dictionary = noktalar[sira]
	var tp: Vector2 = n["pos"]
	var arac: bool = main.car.driving
	var yer: Vector2 = main.car.position if arac else main.player.position
	match String(n["tur"]):
		"isgal":
			var idx: int = int(n["item"])
			var its: Array = main.patrol.items
			var ok: bool = idx < 0 or idx >= its.size() or (its[idx]["pos"] as Vector2).distance_to(n["ipos"]) > 1.0
			if not ok and int(its[idx]["state"]) != 0:
				ok = _vardi or yer.distance_to(n["ipos"]) < VARIS * 1.5
			if not _vardi and yer.distance_to(tp) < VARIS:
				_vardi = true
				Game.toast.emit("İşgal burada. Yavaşla, Q ile camdan uyar; ya da F ile inip E ile topla.")
			if ok:
				_nokta_tamam("İşgale müdahale edildi.")
		"acil":
			if arac and yer.distance_to(tp) < VARIS:
				var s: String = String(ACIL_VARIS[_rng.randi() % ACIL_VARIS.size()])
				if main.siren.on:
					siren_tam += 1
				else:
					s += " (Sirensiz geldin; amir görmezden geldi.)"
				_nokta_tamam(s)
		_:
			if arac and yer.distance_to(tp) < VARIS:
				_nokta_tamam(String(KONTROL_SOZ[_rng.randi() % KONTROL_SOZ.size()]))


func _nokta_tamam(metin: String) -> void:
	Game.apply_fx({"para": 60})
	Sfx.play("tik", -4.0)
	Game.toast.emit("%s (+60 ₺)" % metin)
	sira += 1
	if sira >= noktalar.size():
		_bitir()
	else:
		_ayak_baslat()


func _bitir() -> void:
	aktif = false
	var fx: Dictionary = {"amir": 1}
	var alt: String = "Amir +1"
	if sert == 0:
		fx["para"] = 100
		alt += " · Kazasız devriye primi +100 ₺"
	if siren_tam > 0:
		fx["amir"] = 2
		alt = alt.replace("Amir +1", "Amir +2 (acile sirenle yetiştin)")
	Game.apply_fx(fx)
	Sfx.play("para", -4.0)
	main.yan_gorev.bant("DEVRİYE TAMAM", alt, Color(0.4, 0.9, 0.45))


func _basarisiz(neden: String) -> void:
	aktif = false
	Game.apply_fx({"amir": -1})
	main.yan_gorev.bant("DEVRİYE BAŞARISIZ", neden, Color(0.95, 0.25, 0.2))
	_bas_t = 6.0
	_bas_metin = "!Araç devriyesi: %s  (Amir -1 · araçta J ile yeni devriye)" % neden
