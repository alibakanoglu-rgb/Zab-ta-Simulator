extends Node
# v419 E3: Oturulabilir mobilya. Park bankı (city3d park karoları) ve cami çevresi bankları (cami_cevre3d kayıt eder)
# yanında E → otur: karakter bankın ortasına, sırtı arkalığa dönük oturur (karakter3d "bank" kipi, kalça 48 cm).
# Otururken: oyun saati 3 kat hızlı akar, enerji yavaşça dolar (dakikada +0.15), ara sıra yoldan geçenden/martıdan
# bir laf; W/A/S/D, E ya da F ile kalkılır (kalkınca bankın önüne çıkar). İç mekân, araç ve toplu taşımada çalışmaz.
# v428: çay bahçesi sandalye/tabureleri (cay_bahcesi_dis3d) ve otobüs durağı bankları (street_furniture3d) da kayıtlı.
# Bağlantı: main._interact başında + _physics yürüme dalında + world3d._update_player (kip + yükseklik).
# v475 E3: otururken Q = çay söyle. Çay bahçesinde garson 12-20 sn'de getirir (20 ₺, enerji +3); park/cami/durak
# bankında seyyar çaycıya seslenirsin (gündüz, %60 duyar, 15 ₺). Üçüncü çaydan sonra laf değişir. CAY = false kapatır.
# KAPATMA: ENABLED = false.

const ENABLED: bool = true
const ARA: float = 16.0               # 2 m: E ile oturma menzili (px)
const OTURAK_Y: float = 0.5           # kalça yüksekliği (m)
const CAY: bool = true               # v475 Q ile çay söyleme
const LAF: Array = [
	"Banka oturdun. Bir martı yanına kondu, simit yok diye anlayınca küsüp gitti.",
	"Yan banktaki amca: \"Zabıta bey, siz de mi mola? Hak ettiniz valla.\"",
	"Bir teyze geçerken: \"Oğlum kalk da biraz yürü, oturmak kalbe zararlı.\" Sonra kendisi oturdu.",
	"Çaycı uzaktan el etti: \"Amirim çay getireyim mi?\" Gelmedi ama niyet güzel.",
	"Karşıdan iki üniversiteli geçti; biri arkadaşına \"Bak zabıta oturuyor, demek ki saat beş\" dedi.",
	"Bir kedi gelip bacağına süründü, sonra bankın altına yattı. Artık ortaksınız.",
]

static var kayit: Array = []          # [bolge, konum px, bakış yönü (px birim), etiket]
static var _izgara: Dictionary = {}   # v428: Vector2i(64 px hücre) → kayit kayıtları (çay bahçesi/durak çok sayıda)
const HUCRE: float = 64.0

var main = null
var oturuyor: bool = false
var _yer: Vector2 = Vector2.ZERO
var _yon: Vector2 = Vector2.UP
var _laf_t: float = 0.0
var _dk: float = 0.0
var _en: float = 0.0
var _ad: String = ""
var _cay_t: float = -1.0        # v475: söylenen çayın gelmesine kalan süre (sn); < 0 sipariş yok
var _cay_n: int = 0             # bu oturuşta içilen çay


static func kaydet(p: Vector2, yon: Vector2, etiket: String) -> void:
	if not ENABLED:
		return
	var b: String = String(Game.region)
	var h: Vector2i = Vector2i(int(floorf(p.x / HUCRE)), int(floorf(p.y / HUCRE)))
	var lst: Array = _izgara.get(h, [])
	for k in lst:
		if String(k[0]) == b and (k[1] as Vector2).distance_to(p) < 4.0:
			return
	var e: Array = [b, p, yon.normalized(), etiket]
	kayit.append(e)
	lst.append(e)
	_izgara[h] = lst


func setup(m) -> void:
	main = m


# Yakındaki oturak: {p, yon, ad}; yoksa boş.
func yakin(at: Vector2) -> Dictionary:
	var en: float = ARA
	var out: Dictionary = {}
	var b: String = String(Game.region)
	var h0: Vector2i = Vector2i(int(floorf(at.x / HUCRE)), int(floorf(at.y / HUCRE)))
	for hy in [-1, 0, 1]:
		for hx in [-1, 0, 1]:
			for k in _izgara.get(h0 + Vector2i(int(hx), int(hy)), []):
				if String(k[0]) != b:
					continue
				var d: float = (k[1] as Vector2).distance_to(at)
				if d < en:
					en = d
					out = {"p": k[1], "yon": k[2], "ad": k[3]}
	var city = main.w3d.city if main.w3d != null else null
	if city != null:
		var tx: int = int(floorf(at.x / 48.0))
		var ty: int = int(floorf(at.y / 48.0))
		for dy in [-1, 0, 1]:
			for dx in [-1, 0, 1]:
				var x: int = tx + int(dx)
				var y: int = ty + int(dy)
				if city.t_at(x, y) != city.PARK or city._hash(x, y) <= 0.3 or city._hash(x + 2, y + 2) <= 0.6:
					continue
				var sp: Vector2 = Vector2(float(x) * 48.0 + 1.7 * 8.0, float(y) * 48.0 + 4.62 * 8.0)   # city3d park bankı
				var d2: float = sp.distance_to(at)
				if d2 < en:
					en = d2
					out = {"p": sp, "yon": Vector2(0, -1), "ad": "Park bankı"}
	return out


func otur_mumkun() -> bool:
	if not ENABLED or oturuyor or main.car.driving or main.on_scooter or main._icerde():
		return false
	if main.w3d == null or main.w3d._kahraman.kalca_y() < 0.0:
		return false
	if not Game.nearest_venue(main.player.position, 32.0).is_empty():
		return false                         # mekân kapısında E mekâna gider
	return not yakin(main.player.position).is_empty()


# E: oturmaya çalış; true = oturdu (çağıran başka etkileşime geçmesin).
func otur() -> bool:
	if not otur_mumkun():
		return false
	var o: Dictionary = yakin(main.player.position)
	_yer = o["p"]
	_ad = String(o["ad"])
	_cay_t = -1.0
	_cay_n = 0
	_yon = o["yon"]
	oturuyor = true
	_dk = 0.0
	_laf_t = 3.0
	main.player.position = _yer + _yon * 0.8        # 10 cm öne: kalça oturak üstünde, arkalığa girmez
	main.heading = _yon
	main.w3d._kahraman.kip = "bank"
	main._on_toast("%s: oturdun. Saat hızlı akar, enerji yavaşça dolar. Kalkmak için W/A/S/D ya da E." % String(o["ad"]))
	return true


func kalk() -> void:
	if not oturuyor:
		return
	oturuyor = false
	main.w3d._kahraman.kip = ""
	for r in [16.0, 24.0, 32.0]:
		var q: Vector2 = _yer + _yon * float(r)
		if main._fits(q):
			main.player.position = q
			return


# main yürüme dalında çağrılır: true = oturuyor (yürüme yok).
func adim(delta: float) -> bool:
	if not oturuyor:
		return false
	var tus: bool = Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_D)
	if tus or main.car.driving or main._icerde():
		kalk()
		return false
	main.last_move = Vector2.ZERO
	main.heading = _yon
	# saat 3 kat: oyunun kendi dakikasına ek olarak gerçek saniye başına 2 dakika daha
	_dk += delta * 2.0
	while _dk >= 1.0:
		_dk -= 1.0
		Game._tick()
		_en += 0.15
		if _en >= 1.0:
			_en -= 1.0
			Game.energy = mini(100, Game.energy + 1)
	if _cay_t >= 0.0:
		_cay_t -= delta
		if _cay_t < 0.0:
			_cay_geldi()
	_laf_t -= delta
	if _laf_t <= 0.0:
		_laf_t = 40.0
		main._on_toast(String(LAF[randi() % LAF.size()]))
	return true


func cay_bahcesi() -> bool:
	return _ad.begins_with("Çay bahçesi")


# v475: otururken Q. true = tuş kullanıldı.
func cay_tus(k: int) -> bool:
	if not ENABLED or not CAY or not oturuyor or k != KEY_Q:
		return false
	if _cay_t >= 0.0:
		main._on_toast("Çay yolda. Garson \"Geliyooor!\" diye bağırdı; bu üçüncü \"geliyor\".")
		return true
	var fiyat: int = 20 if cay_bahcesi() else 15
	if Game.money < fiyat:
		main._on_toast("Cüzdanda %d ₺ bile yok. Çayı gözünle içtin." % fiyat)
		return true
	if cay_bahcesi():
		_cay_t = randf_range(12.0, 20.0)
		main._on_toast("\"Bir çay, açık olsun!\" Garson başını salladı; tepsiyi görünce umutlandın.")
		return true
	var h: float = Game.hour()
	if h < 7.0 or h > 22.0 or randf() > 0.6:
		main._on_toast("\"Çaycıııı!\" diye seslendin. Kimse duymadı, bir güvercin dönüp baktı.")
		return true
	_cay_t = randf_range(15.0, 25.0)
	main._on_toast("Uzaktan askılı tepsiyle seyyar çaycı el etti: \"Geliyorum amirim!\"")
	return true


func _cay_geldi() -> void:
	var fiyat: int = 20 if cay_bahcesi() else 15
	if Game.money < fiyat:
		main._on_toast("Çay geldi ama para yetmedi. Çaycı: \"Sonra verirsin amirim.\" Vicdanın biraz sızladı.")
		Game.apply_fx({"vicdan": -1})
		return
	Game.money -= fiyat
	Game.stat("harcama", fiyat)
	Game.energy = mini(100, Game.energy + 3)
	_cay_n += 1
	var laf: Array = ["İnce belli bardakta tavşan kanı çay geldi. İki şeker attın, kaşığı şıngırdattın.",
		"Çay geldi. Bardak o kadar sıcak ki kulpsuz tutmanın sanatını yeniden öğrendin.",
		"Çay geldi, yanında bir de kesme şeker fazladan. Garson göz kırptı: \"Zabıtaya özel.\""]
	if _cay_n >= 3:
		laf = ["Bu %d. çay. Garson: \"Amirim sizin için demlik ayıralım mı?\"" % _cay_n]
	main._on_toast("%s (-%d ₺, enerji +3)" % [String(laf[randi() % laf.size()]), fiyat])


# world3d: oturan karakterin kökü ne kadar inmeli (m, negatif).
func y_fark() -> float:
	if not oturuyor or main.w3d == null:
		return 0.0
	var h: float = main.w3d._kahraman.kalca_y()
	return OTURAK_Y - h if h > 0.0 else 0.0
