extends Node3D
# v247 D1b kalan "dışarıda ATM kuyruğu" + detay defteri olayı "ATM kuyruğunda tartışma": Paramatik önünde hayat.
#  * Banka kapısının yanındaki sokak ATM'si (banka_ici3d.dis ile aynı yer: a + f*2.6 + r*2.3) önünde, kaldırım
#    boyunca (cepheye paralel) kuyruk. Kişi sayısı saate ve takvime göre: gece 0-1, gündüz 1-2, öğle arası +1,
#    ayın 1-3'ü (maaş) +2, ayın 17'si emekli maaş günü 4-6 (teyze-amca ağırlıklı), Cuma 16-19 arası +1.
#  * Kuyruk başındaki makineye eğilmiş tuşlara basar; geri kalanlar telefonla, bekler, söylenir.
#  * Olay (banka + gün + saat karmasıyla, kuyruk ≥3 iken): "tartışma" — öndeki 20 dakikadır fatura ödüyor, ikinci
#    sıradaki bağırıyor (havada replik); "yuttu" — Paramatik kartı yuttu, öndeki makineye vuruyor.
#  * E (kuyruğun yanında): tartışmada araya gir (Vicdan +1) / ikisine de uyarı (Amir +1); kart yutulunca teselli et ya da
#    bankayı çağır (açıksa güvenlik çıkar); her zaman kuyruğu dinle (laf).
#  * Oyuncunun 70 m çevresinde en çok 2 banka; Düşük kalitede en çok 3 kişi.
#  * v316 (D1b kalan): oyuncu da sıraya girer: kuyruğun yanında E → "Sıraya gir" (kişi başı ~2 dk, tartışma/kart yutma
#    süreyi uzatır, olaya göre laf), sıra gelince Paramatik menüsü (banka_ici3d._atm_menu: bakiye, para çek, asgari
#    ödeme). Kuyruk yoksa ATM'nin önünde doğrudan E: Paramatik. Kapatma: SIRA_ON = false.
#  * v327 (D1b kalan, KISALMA_ON): sıra sana gelince kuyruk görsel olarak da kısalır: önündekiler işini bitirip gitmiş olur,
#    sen makinenin önüne geçersin (kuyruk başı yeri), o yarım saatlik dilimde arkanda yalnız sonradan gelen 0-1 kişi
#    bekler; tartışma/kart yutma olayı bitmiştir. Bu sırada E: doğrudan Paramatik ("sıra sende", arkadakinin sabırsız lafıyla).
# KAPATMA: ENABLED = false → ATM önleri boş.

const ENABLED: bool = true
const KR = preload("res://world3d/karakter3d.gd")
const TR3 = preload("res://world3d/terrain3d.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const PX: float = 8.0
const R_KUR: float = 70.0
const SIRA_ON: bool = true
const KISALMA_ON: bool = true                # v327
const ARKA_LAF: Array = ["Arkandaki teyze omzunun üstünden ekrana bakıyor: \"Bakiyeye bakacaksan çabuk bak oğlum, ben emekli maaşı çekeceğim.\"",
	"Arkandaki genç telefonundan başını kaldırıp iç geçirdi. Ekrandaki \"İşleminiz yapılıyor\" yazısı ona söylenmiş gibi."]
const BK = preload("res://world3d/ic_sablon/banka_ici3d.gd")
const YENILE_M: float = 20.0
const GENEL: Array = ["yaya_genc_1", "beyaz_yaka_kadin", "yaya_amca_2", "yaya_teyze_1", "yaya_asosyal_1", "yaya_esnaf_1", "yaya_amca_1", "yaya_teyze_3"]
const YASLI: Array = ["yaya_teyze_1", "yaya_amca_1", "yaya_teyze_2", "yaya_amca_2", "yaya_teyze_3", "yaya_amca_3", "teyze"]

const TARTISMA: Array = [
	["Arkadan: Abla yirmi dakikadır ne yapıyorsun?!", "Önden: Faturaları ödüyorum! Su, elektrik, doğalgaz, telefon...", "Arkadan: Bütün apartmanın mı?", "Önden: Evet! Yönetici benim!"],
	["Arkadan: Abi bakiye sorgulamayı dördüncü kez yaptın, değişmiyor!", "Önden: Belki yatmıştır diye bakıyorum!", "Arkadan: Bir dakikada mı yatacak?"],
	["Arkadan: Kardeşim bu ATM'den para çekilir, sohbet edilmez!", "Önden: Annemle konuşuyorum, şifreyi o biliyor!", "Arkadan: Annen de mi sırada?"],
]
const YUTTU: Array = ["Paramatik kartımı yuttu!", "Makine: \"İşleminiz yapılamıyor.\" Kart: yok.", "Ver kartımı! Ver! Ver diyorum!"]
const LAF: Array = [
	"Kuyruktan: \"Bu makine 200'lük vermiyor, hep 50'lik veriyor; cüzdan kapanmıyor.\"",
	"Kuyruktan: \"Öbür bankanın ATM'si komisyon alıyor, ben bunun için üç sokak yürüdüm.\" — \"Ben de.\" — \"Ben de.\"",
	"Kuyruktan: \"Kartı ters takıyorsun teyze, çipli tarafı içeri.\" — \"Kırk yıldır böyle takarım!\" Kart nihayet girdi.",
	"Kuyruktan: \"Para çekmeye geldim ama komisyonu görünce vazgeçtim, bari bakiyeye bakayım dedim.\"",
	"Kuyruktan: \"Bu kuyruk bankanın içindekinden uzun. İçerisi boş ama kimse girmiyor; içerisi korkutucu.\"",
]
const EMEKLI_LAF: Array = [
	"Kuyruktan: \"Yattı mı?\" — \"Yattı.\" — \"Ne kadar?\" — \"Geçen aydan biraz fazla.\" — \"Kira da fazla.\" Sessizlik.",
	"Bir teyze: \"Maaş gününde ATM'ye erken gelen kazanır oğlum. Ben sabah yedide geldim, sekizde bank açılmadan.\" Makine 24 saat açık.",
	"Bir amca kuyruktakilere tek tek sordu: \"Sende yattı mı?\" Herkesinki yatmış. Amca yine de kendisininkine iki kez baktı.",
]
const ARA_GIR: Array = [
	"\"Arkadaşlar sakin!\" Öndekine: \"Abla iki fatura sonra bir sıra ver, sonra devam.\" Abla kabul etti; arka sırada alkış koptu. (Vicdan +1)",
	"Araya girdin, ikisini de dinledin. Sonunda arkadaki öne geçti, öndeki faturaları bitirmek için bankanın içine girdi. İçerisi boşmuş. (Vicdan +1)",
]
const UYARI: String = "\"Kamusal alanda bağırış çağırış yasak, ikinize de uyarı!\" İkisi de sustu. Öndeki kalan altı faturayı sessizce ödedi; arkadaki sessizce söylendi. (Amir +1)"
const TESELLI: Array = [
	"\"Teyze, kartı banka içeriden çıkarır, merak etme.\" — \"Ama kart benim!\" — \"Evet, senin.\" — \"Makine de bankanın!\" Mantık kazandı, teyze sakinleşti.",
	"Omzuna dokundun: \"Bankaya söyleriz.\" Amca makineye son bir yumruk attı: \"Bu da benden.\" Ekranda \"Hoş geldiniz\" yazıyordu.",
]

var w = null
var _root: Node3D = null
var _merkez: Vector2 = Vector2(1e9, 1e9)
var _durum: String = ""
var _bankalar: Array = []                    # [venue, c (ATM merkezi), f, r]
var _bkey: String = ""
var _kisiler: Array = []                     # [d, kip, sd]
var _kuyruklar: Array = []                   # {"p": kuyruk ortası, "olay": "", "v": venue, "ac": bool, "lbl", "satir"}
var _t: float = 0.37   # v467: denetim evresi dağıtıldı (12 sistem aynı karede yeniden kurulmasın)
var _an: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _atmler: Array = []                      # v316 {"c": ATM merkezi, "f", "v", "q": kuyruk (boş olabilir)}
var _bk = null                               # banka_ici3d örneği (yalnız _atm_menu için)
var _ad = null
var _sira_bitti: Dictionary = {}             # v327 banka id → "gün|yarım saat dilimi" (o dilimde kuyruk başı oyuncu)


# banka_ici3d._atm_menu "t" olarak mekân örneği bekler; yalnız _wd ve _rng alanlarını kullanır.
class AtmAdaptor:
	extends RefCounted
	@warning_ignore("unused_private_class_variable")
	var _wd = null
	@warning_ignore("unused_private_class_variable")
	var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func setup(world) -> void:
	w = world
	if not ENABLED:
		set_process(false)
		return
	_rng.seed = 6151


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.inside)


func _kalite() -> int:
	if w.atmo != null and w.atmo.get("quality") != null:
		return clampi(int(w.atmo.quality), 0, 2)
	return 1


func _yagmur() -> bool:
	return w.main.get("weather") != null and bool(w.main.weather.raining)


func _listele() -> void:
	var k: String = "%s|%d" % [Game.region, Game.venues.size()]
	if k == _bkey:
		return
	_bkey = k
	_bankalar.clear()
	if w.mekan == null or not w.mekan.has_method("ic_tur_of") or not w.mekan.has_method("_cerceve"):
		return
	for v in Game.venues:
		if String(w.mekan.ic_tur_of(v)) != "banka":
			continue
		var c: Dictionary = w.mekan._cerceve(v)
		var a: Vector2 = c["a"]
		var f: Vector2 = c["f"]
		if Game.tile_type((a + f * 6.0) * PX) != 3:      # banka_ici3d.dis ile aynı koşul: ATM ancak o zaman var
			continue
		var r: Vector2 = c["r"]
		_bankalar.append([v, a + f * 2.6 + r * 2.3, f, r])


func _process(delta: float) -> void:
	if w == null or w.main == null:
		return
	_an += delta
	for k in _kisiler:
		KR.poz(k[0], String(k[1]), _an, float(k[2]))
	for q in _kuyruklar:
		var qd: Dictionary = q
		if qd.has("lbl"):
			var lb: Label3D = qd["lbl"]
			var sat: Array = qd["satir"]
			if is_instance_valid(lb):
				var tx: String = String(sat[int(_an / 3.2) % sat.size()])
				if lb.text != tx:
					lb.text = tx
	_t -= delta
	if _t > 0.0:
		return
	_t = 1.0
	if _icerde():
		return
	_listele()
	var pm: Vector2 = w.main.player.position / PX
	var durum: String = "%s|%d|%d|%s|%d" % [Game.region, Game.day, int(Game.hour() * 2.0), str(_yagmur()), _kalite()]
	if pm.distance_to(_merkez) > YENILE_M or durum != _durum:
		_durum = durum
		_kur(pm)


func _adet(rr: RandomNumberGenerator) -> int:
	var h: float = Game.hour()
	if h < 7.0:
		return 0
	if h >= 23.0:
		return rr.randi() % 2
	var n: int = 1 + rr.randi() % 2
	if h >= 12.0 and h < 13.5:
		n += 1
	var gun: int = Game.day_of_month()
	if gun <= 3:
		n += 2
	if Game.weekday() == 4 and h >= 16.0 and h < 19.0:
		n += 1
	if gun == 17 and h >= 8.0 and h < 18.0:
		n = 4 + rr.randi() % 3
	if _yagmur():
		n = maxi(0, n - 1)
	return n


func _kur(pm: Vector2) -> void:
	_merkez = pm
	if _root != null and is_instance_valid(_root):
		_root.queue_free()
	_root = Node3D.new()
	_root.name = "AtmKuyruk"
	add_child(_root)
	_kisiler.clear()
	_kuyruklar.clear()
	_atmler.clear()
	var aday: Array = []
	for b in _bankalar:
		var c: Vector2 = b[1]
		var d: float = c.distance_to(pm)
		if d < R_KUR:
			aday.append([d, b])
	aday.sort_custom(func(x, y) -> bool: return float(x[0]) < float(y[0]))
	for i in mini(2, aday.size()):
		var b: Array = aday[i][1]
		var q: Dictionary = _kuyruk_kur(b)
		_atmler.append({"c": b[1], "f": b[2], "v": b[0], "q": q})


func _kuyruk_kur(b: Array) -> Dictionary:
	var v: Dictionary = b[0]
	var c: Vector2 = b[1]
	var f: Vector2 = b[2]
	var r: Vector2 = b[3]
	var rr: RandomNumberGenerator = RandomNumberGenerator.new()
	rr.seed = int(v.get("id", 0)) * 4447 + Game.day * 97 + int(Game.hour() * 2.0)
	var n: int = _adet(rr)
	var sende: bool = KISALMA_ON and SIRA_ON and String(_sira_bitti.get(int(v.get("id", 0)), "")) == "%d|%d" % [Game.day, int(Game.hour() * 2.0)]
	if sende:
		n = rr.randi() % 2                       # sıra beklerken arkana gelenler (önündekiler gitti)
	if _kalite() == 0:
		n = mini(n, 3)
	if n <= 0:
		return {}
	var maas: bool = Game.day_of_month() == 17
	var havuz: Array = YASLI if maas else GENEL
	var olay: String = ""
	var oz: float = rr.randf()
	if sende:
		oz = 0.5
	if n >= 3 and oz < 0.28:
		olay = "tartisma"
	elif n >= 2 and oz > 0.9:
		olay = "yuttu"
	var h: float = Game.hour()
	var acik: bool = Game.weekday() < 5 and h >= 9.0 and h < 17.0
	var bas_p: Vector2 = Vector2.ZERO
	for i0 in n:
		var i: int = i0 + (1 if sende else 0)
		var p: Vector2
		var bak: Vector2
		var kip: String = "dur"
		if i == 0:
			p = c - f * 0.75
			bak = f
			kip = "it"
			bas_p = p
		else:
			p = c - f * 1.05 + r * (0.55 + 0.72 * float(i)) + f * rr.randf_range(-0.08, 0.12)
			bak = (c - p).normalized().lerp(-r, 0.5)
			kip = "tel" if rr.randf() < 0.4 else "dur"
		if olay == "tartisma" and i <= 1:
			kip = "konus"
			if i == 1:
				bak = (bas_p - p).normalized()
		if olay == "yuttu" and i == 0:
			kip = "it"
		_kisi(String(havuz[(i + int(v.get("id", 0)) + Game.day) % havuz.size()]), p, bak, kip, float(i) * 1.1 + rr.randf())
	var q: Dictionary = {"p": c - f * 1.0 + r * (0.36 * float(n)), "olay": olay, "v": v, "ac": acik, "maas": maas, "n": n,
		"c": c, "f": f, "sende": sende}
	if olay != "":
		var lb: Label3D = Label3D.new()
		lb.font = FONT
		lb.font_size = 40
		lb.pixel_size = 0.006
		lb.outline_size = 10
		lb.modulate = Color(1.0, 0.95, 0.8)
		lb.outline_modulate = Color(0.1, 0.05, 0.05, 0.9)
		lb.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		lb.width = 480.0
		lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lb.visibility_range_end = 30.0
		var lp: Vector2 = c - f * 1.0 + r * 0.6
		lb.position = Vector3(lp.x, TR3.at(lp.x, lp.y) + 2.35, lp.y)
		_root.add_child(lb)
		q["lbl"] = lb
		q["satir"] = TARTISMA[rr.randi() % TARTISMA.size()] if olay == "tartisma" else YUTTU
	_kuyruklar.append(q)
	return q


func _kisi(ad: String, p: Vector2, bak: Vector2, kip: String, sd: float) -> void:
	var nd: Node3D = KR.yukle(ad)
	if nd == null:
		return
	_root.add_child(nd)
	var d: Dictionary = KR.hazirla(nd)
	if d.get("sk") == null:
		nd.queue_free()
		return
	nd.position = Vector3(p.x, TR3.at(p.x, p.y), p.y)
	var b: Vector2 = bak.normalized() if bak.length() > 0.01 else Vector2(0, 1)
	nd.rotation.y = atan2(-b.x, -b.y)
	_kisiler.append([d, kip, sd])


# ---------- etkileşim ----------
func _yakin() -> Dictionary:
	if not ENABLED or w == null or w.main == null or bool(w.main.car.driving) or _icerde():
		return {}
	var pm: Vector2 = w.main.player.position / PX
	for q in _kuyruklar:
		var qd: Dictionary = q
		if (qd["p"] as Vector2).distance_to(pm) < 2.6:
			return qd
	return {}


# v316: kuyruksuz ATM'nin önü (1,3 m).
func _yakin_atm() -> Dictionary:
	if not SIRA_ON or not ENABLED or w == null or w.main == null or bool(w.main.car.driving) or _icerde():
		return {}
	var pm: Vector2 = w.main.player.position / PX
	for a in _atmler:
		var ad: Dictionary = a
		if not (ad["q"] as Dictionary).is_empty():
			continue
		var on: Vector2 = Vector2(ad["c"]) - Vector2(ad["f"]) * 0.9
		if on.distance_to(pm) < 1.3:
			return ad
	return {}


func hud_prompt() -> Dictionary:
	var q: Dictionary = _yakin()
	if q.is_empty():
		if not _yakin_atm().is_empty():
			return {"prompt": "Paramatik (7/24)", "prompt_sub": "E: bakiye · para çek · asgari ödeme", "prompt_key": "E"}
		return {}
	if bool(q.get("sende", false)):
		return {"prompt": "Paramatik — sıra sende", "prompt_sub": "E: bakiye · para çek · asgari ödeme (arkanda %d kişi)" % int(q.get("n", 1)), "prompt_key": "E"}
	match String(q["olay"]):
		"tartisma":
			return {"prompt": "ATM kuyruğunda tartışma", "prompt_sub": "E: araya gir · uyar · dinle", "prompt_key": "E"}
		"yuttu":
			return {"prompt": "Paramatik kartı yuttu!", "prompt_sub": "E: teselli et · bankayı çağır", "prompt_key": "E"}
	return {"prompt": "Paramatik kuyruğu (%d kişi)" % int(q.get("n", 1)), "prompt_sub": "E: sıraya gir · kuyruğu dinle" if SIRA_ON else "E: kuyruğu dinle", "prompt_key": "E"}


func key_e() -> bool:
	var q: Dictionary = _yakin()
	if q.is_empty():
		var a: Dictionary = _yakin_atm()
		if a.is_empty():
			return false
		_atm_ac(a["v"], "")
		return true
	if bool(q.get("sende", false)):
		_atm_ac(q["v"], String(ARKA_LAF[_rng.randi() % ARKA_LAF.size()]))
		return true
	var ops: Array = []
	if SIRA_ON:
		ops.append({"t": "Sıraya gir (≈%d dk)" % _bekleme(q), "cb": _siraya_gir.bind(q)})
	var bas: String = "%s önündeki Paramatik'te kuyruk; makinenin ekranı \"İşleminiz yapılıyor\" diyor, kuyruk buna inanmıyor." % String((q["v"] as Dictionary).get("n", "Banka"))
	var anah: String = "atm_%d" % int((q["v"] as Dictionary).get("id", 0))
	var bugun: bool = int(Game.flags.get(anah, -1)) == Game.day
	match String(q["olay"]):
		"tartisma":
			bas = "Paramatik önünde iki kişi birbirine giriyor; kuyruğun geri kalanı taraf tutmadan telefonlarına gömülmüş ama kulakları burada."
			if not bugun:
				ops.append({"t": "Araya gir, sırayı düzenle (5 dk)", "cb": _ara_gir.bind(anah)})
				ops.append({"t": "İkisine de uyarı ver", "cb": _uyar.bind(anah)})
		"yuttu":
			bas = "Kuyruğun başındaki makineye vuruyor: Paramatik kartı yutmuş. Ekranda \"Bankanızla iletişime geçiniz\" yazıyor."
			if not bugun:
				ops.append({"t": "Teselli et", "cb": _teselli.bind(anah)})
				ops.append({"t": "Bankayı çağır", "cb": _banka_cagir.bind(anah, bool(q["ac"]))})
	ops.append({"t": "Kuyruğu dinle (1 dk)", "cb": _dinle.bind(bool(q["maas"]))})
	w.main.menu.open(bas, ops)
	return true


# ---------- v316 sıraya girme ----------
func _bekleme(q: Dictionary) -> int:
	var dk: int = int(q.get("n", 1)) * 2
	match String(q["olay"]):
		"tartisma":
			dk += 6
		"yuttu":
			dk += 4
	if bool(q.get("maas", false)):
		dk += 4                                      # emekli günü: her işlem fatura + bakiye + çekim
	return dk


func _atm_ac(v: Dictionary, on_not: String) -> void:
	if _bk == null:
		_bk = BK.new()
		_ad = AtmAdaptor.new()
		_ad._wd = w
		_ad._rng.randomize()
	var bas: String = "%s — Cüzdan: %s ₺   Kart borcu: %s ₺" % [String(v.get("n", "")), Game.fmt(Game.money), Game.fmt(Game.debt)]
	if on_not != "":
		Game.toast.emit(on_not)
	_bk._atm_menu(_ad, bas)


func _siraya_gir(q: Dictionary) -> void:
	var dk: int = _bekleme(q)
	Game.advance_minutes(dk)
	Game.stat("atm_sira")
	if KISALMA_ON:
		var vid: int = int((q["v"] as Dictionary).get("id", 0))
		_sira_bitti[vid] = "%d|%d" % [Game.day, int(Game.hour() * 2.0)]
		_durum = ""                                  # sonraki tikte kuyruk yeniden kurulur (önündekiler gitmiş)
		if q.has("c") and w != null and w.main != null and w.main.player != null:
			var on: Vector2 = Vector2(q["c"]) - Vector2(q["f"]) * 0.75
			var pm: Vector2 = w.main.player.position / PX
			if on.distance_to(pm) < 5.0:
				w.main.player.position = on * PX
		_t = 0.0
	var not_: String = "Kuyruğun sonuna geçtin. %d dakika sonra sıra sana geldi; öndeki \"Kolay gelsin\" deyip makineyi sana bıraktı." % dk
	match String(q["olay"]):
		"tartisma":
			not_ = "Sıraya girdin. Öndeki faturaların sonuncusunu öderken arkadaki \"Bir de doğalgazı mı ödeyeceksin?\" diye bağırdı; ödedi. %d dakika sonra makine senin." % dk
		"yuttu":
			not_ = "Sıraya girdin. Kartı yutulan amca makineye son bir kez vurup çekildi: \"Sen dene, belki seni sever.\" %d dakika sonra sıra sende." % dk
	if bool(q.get("maas", false)):
		not_ += " Emekli günü: önündeki teyze bakiyeyi üç kez sorguladı, \"belki değişmiştir\" diye."
	_atm_ac(q["v"], not_)


func _ara_gir(anah: String) -> void:
	Game.flags[anah] = Game.day
	Game.advance_minutes(5)
	Game.vicdan += 1
	Game.stats_changed.emit()
	Game.toast.emit(String(ARA_GIR[_rng.randi() % ARA_GIR.size()]))


func _uyar(anah: String) -> void:
	Game.flags[anah] = Game.day
	Game.advance_minutes(2)
	Game.amir += 1
	Game.stats_changed.emit()
	Game.toast.emit(UYARI)


func _teselli(anah: String) -> void:
	Game.flags[anah] = Game.day
	Game.advance_minutes(3)
	Game.toast.emit(String(TESELLI[_rng.randi() % TESELLI.size()]))


func _banka_cagir(anah: String, acik: bool) -> void:
	Game.flags[anah] = Game.day
	Game.advance_minutes(6)
	if acik:
		Game.vicdan += 1
		Game.stats_changed.emit()
		Game.toast.emit("Bankanın içine seslendin. Güvenlik elinde anahtarla çıktı, ATM'nin arkasını açtı, kartı çıkardı, kimliğe baktı, teslim etti. Kuyruk alkışladı; güvenlik ilk kez alkış aldı, ne yapacağını bilemedi. (Vicdan +1)")
	else:
		Game.toast.emit("Banka kapalı. Kapıdaki numarayı aradın: \"Kartınız güvenlik nedeniyle imha edilecektir, yenisi beş iş günü içinde adresinize.\" Amca: \"Beş iş günü mü? Ben beş gün sonra emekli maaşımı nasıl çekeceğim?\" Haklı soru.")


func _dinle(maas: bool) -> void:
	Game.advance_minutes(1)
	if maas:
		Game.toast.emit(String(EMEKLI_LAF[_rng.randi() % EMEKLI_LAF.size()]))
	else:
		Game.toast.emit(String(LAF[_rng.randi() % LAF.size()]))
