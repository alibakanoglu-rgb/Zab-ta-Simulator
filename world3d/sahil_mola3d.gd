extends Node3D
# v298 D10b kalan "sahil bankında simit-çay molası": rıhtımdaki BOŞ banklara (shore_life3d → water3d.bspots) saate göre
# simit-çay molası verenler oturur.
#  - Saatler: hafta sonu 08.00-12.30 (bankların ~%70'i), hafta içi 07.00-09.30 ve 16.30-19.30 (~%30), her akşam
#    20.00-22.30 çekirdek-çay (~%25). Yağmurda kimse oturmaz. Hangi bankın dolu olduğu güne göre sabit (hash).
#  - Bank başına 1-2 kişi (karakter3d "koltuk" kipi; biri "cay" yudumlar, öbürü "simit" koparır), bankın ortasında
#    kâğıt üstünde simit + iki ince belli bardak (akşam çekirdek külahı).
#  - Bankın önünde bir martı bekler: başını sallar, ara ara cıyaklar; oturanlardan biri 25-50 sn'de bir simit parçası
#    atar, parça kavisle düşer, martı zıplayıp kapar ("Al bakalım, sen de ye.").
#  - E (bankın 2.6 m yakını): afiyet olsun deyip sohbet, "martıya simit atmayın" uyarısı (o gün o bank atmaz, martı
#    havalanıp gider; bazen itiraz), yanlarına oturup bir çay iç (günde bir kez).
# Bağlar: world3d.setup → ek_etkilesim (hud_prompt / key_e). Boş bank kaydı shore_life3d._bench.
# v301 kalan "tepsiyle dolaşan çaycı": en az iki bank doluyken (oyuncu yakınsa) çaycı tepsiyle bankların önünde sırayla
#  dolaşır, her bankta durup bardak bırakır (oturanların elinde çay), boşları toplar. Yakınındayken E: bir çay al
#  (10 ₺), sohbet. Bank menüsünden önce gelir. KAPATMA: CAYCI_ON = false.
# v306 kalan "martının simidi elden kapması": gündüz, oyuncu yakınken ve o bankta uyarı yapılmamışsa bankın martısı
#  günde en çok bir kez simit koparan kişinin kucağına süzülür, simidi gagalayıp denize doğru uçar; kişi şaşırır, yanındaki
#  güler. O bankın menüsünde "Bir simit de benden" (15 ₺, Vicdan +1) seçeneği açılır. KAPATMA: KAP_ON = false.
# v310 kalan "çaycının semaverli tezgâhı": çaycı ilk banka yanında katlanır masa + semaver (buharlı) + tüp + bardaklar +
#  tabure + "ÇAY 10 ₺" kartonu kurar; her tur bitince tezgâha dönüp demliği tazeler (6-8 sn), sonra yeni tura çıkar.
#  Çaycı turdayken tezgâhın yanında E: "semaverden kendin doldur, parayı tabağa bırak" (10 ₺) ya da bırakmadan iç
#  (Vicdan −1, ara ara biri görür). KAPATMA: TEZGAH_ON = false.
# KAPATMA: ENABLED = false (banklar eskisi gibi boş kalır).

const ENABLED: bool = true
const PX: float = 8.0
const KR = preload("res://world3d/karakter3d.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const YAKIN_M: float = 45.0
const BIRAK_M: float = 58.0
const EN_COK: int = 4
const E_M: float = 2.6
const OTURAN: Array = ["yaya_amca_1", "yaya_amca_2", "yaya_amca_3", "yaya_teyze_1", "yaya_teyze_2", "yaya_teyze_3",
	"yaya_genc_1", "yaya_genc_2", "yaya_turist_1", "yaya_esnaf_1", "teyze"]
const SOHBET: Array = [
	"\"Buyur memur bey, bir simit koparsana. Susamı bol, fırından yeni çıkmış.\"",
	"\"Hafta boyu bu anı bekliyoruz: deniz, simit, çay. Başka bir şey istemez.\"",
	"\"Çayı vapurda içmek ayrı, bankta içmek ayrı. Vapurda sallanıyor, burada martı var.\"",
	"\"Eskiden simit bir liraydı... dur, bunu söylemeyeyim, moralimiz bozulmasın.\"",
	"\"Biz her Pazar buradayız. Bank bizim sayılır, tapusu yok ama gönlümüzde var.\"",
	"\"Kaşarlı simit mi, sade mi? Sade. Simidin hakkı sade yenir, bak yazın bunu.\"",
	"\"Şu karşı kıyıya bak, evler küçücük. Oradakiler de bize bakıp aynısını söylüyor.\"",
]
const SOHBET_AKSAM: Array = [
	"\"Çekirdek, çay, deniz... Akşamın en ucuz terapisi. Kabukları poşete koyuyoruz, merak etme.\"",
	"\"Gün bitti mi bitmedi mi anlamak için buraya geliyoruz. Işıklar yanınca bitti.\"",
	"\"Memur bey, siz de mesaiden mi? Otur, otur; çekirdek uzatayım.\"",
]
const MARTI_ITIRAZ: Array = [
	"\"Ama bakıyor işte, insanın içi gidiyor! ...Peki, tamam, atmıyoruz.\"",
	"\"Haklısın evladım, geçen hafta şapkamı kaptı. Simide alışınca insanı da simit sanıyor.\"",
	"\"Bu martı bizim mahalleli ama... Tamam, tamam. Kendi yemeğini bulsun.\"",
]
const ATIS: Array = ["Al bakalım, sen de ye.", "Kavga etmeyin, herkese var!", "Hop! Yakaladı!", "Susamlısından ver ona."]
const CAYCI_ON: bool = true                 # v301
const CAYCI_HIZ: float = 1.05
const CAY_FIYAT: int = 10
const CAYCI_SES: Array = ["Çaylar taze, çaylar!", "Çay isteyen? Demli, açık!", "Simidin yanına çay şart abla!", "Tavşan kanı, tavşan kanı!"]
const CAYCI_SOHBET: Array = [
	"Çaycı: \"Sabah altıda semaveri yaktım abi. Pazar günü bu sahil benim; vapur iskelesinden şu ağaca kadar.\"",
	"Çaycı: \"Kimisi açık ister, kimisi tavşan kanı, kimisi 'bardak sıcak olmasın'. Ben hepsini ezbere bilirim.\"",
	"Çaycı: \"Martılar beni tanır, tepsiye konmazlar. Bir kere kondu, o da Kadıköylüydü, yabancı.\"",
]
const MARTI_SES: Array = ["Kiyaaa!", "Kyak kyak!", "Kiiii-yah!"]
const TEZGAH_ON: bool = true                # v310 çaycının semaverli tezgâhı
const TZ: String = "#tezgah"
const TEZGAH_SES: Array = ["Demlik tazeleniyor, iki dakika!", "Su kaynadı, çay geliyor!", "Semaver bugün nazlı..."]
const KAP_ON: bool = true                   # v306 martı simidi elden kapar
const KAP_OLASI: float = 0.45               # zamanlayıcı dolunca kapma olasılığı (yoksa yeniden kurulur)
const KAP_FIYAT: int = 15
const KAP_SOK: Array = ["Hooop! Simidimi aldı!", "Yaa! Elimden kaptı!", "Vay terbiyesiz! Bütün simit gitti!", "Aaa! Gözümün önünde!"]
const KAP_GUL: Array = ["Ha ha ha! Martı senden hızlı!", "Söylemiştim, alışıyor diye!", "Al benimkinden, ağlama.", "Haktır, sen de çok atıyordun!"]
const KAP_CEVRE: Array = ["(çevreden kahkaha)", "(biri telefonla çekti bile)", "(yandaki bankta alkış)"]
const KAP_ISMARLA: Array = [
	"Simitçiden sıcak bir simit aldın, banka bıraktın. Amca: \"Allah razı olsun evladım, martıdan korumayı da sen yaparsın artık.\"",
	"\"Bir simit de benden\" dedin. Teyze gülümsedi: \"Zabıtadan simit, ben bunu da gördüm ya!\" Martı uzaktan izliyor.",
]
var _kapti: Dictionary = {}          # v306 "gün|anahtar" → true (o gün martı simit kaptı)

var w = null
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _tara: float = 1.0
var _an: float = 0.0
var _ler: Dictionary = {}            # bank anahtarı → durum
var _havuz: Dictionary = {}          # model adı → [hazırlanmış karakter sözlüğü]
var _bozuk: Dictionary = {}
var _mat_cache: Dictionary = {}
var _soz: Label3D = null
var _soz_t: float = 0.0
var _atmaz: Dictionary = {}          # "gün|anahtar" → true (uyarı sonrası o gün atmaz)
var _aktif: String = ""
var _cayci: Dictionary = {}          # v301 {d, n, tepsi, p: Vector3, i, bekle, ses_t}


func setup(wd) -> void:
	w = wd
	if not ENABLED:
		set_process(false)
		return
	_rng.randomize()


func _wt():
	if w == null or w.city == null:
		return null
	return w.city.get("_wt")


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.get("inside"))


func _yagmur() -> bool:
	return w.main.get("weather") != null and bool(w.main.weather.raining)


# Saate göre doluluk oranı (0 = mola yok) ve akşam mı (çekirdek).
func _oran() -> float:
	if _yagmur():
		return 0.0
	var h: float = Game.hour()
	if Game.weekday() >= 5 and h >= 8.0 and h < 12.5:
		return 0.7
	if Game.weekday() < 5 and ((h >= 7.0 and h < 9.5) or (h >= 16.5 and h < 19.5)):
		return 0.3
	if h >= 20.0 and h < 22.5:
		return 0.25
	return 0.0


func _aksam() -> bool:
	return Game.hour() >= 19.9


func _gun_hash(key: String) -> float:
	return float(absi(hash(key + "|" + str(Game.day))) % 1000) / 1000.0


func _process(delta: float) -> void:
	if w == null or w.main == null or Game.paused:
		return
	_an += delta
	if _soz != null and _soz_t > 0.0:
		_soz_t -= delta
		_soz.visible = _soz_t > 0.0
	for k in _ler.keys():
		_canlandir(_ler[k], delta)
	if not _cayci.is_empty():
		_cayci_adim(delta)
	_tara -= delta
	if _tara > 0.0:
		return
	_tara = 2.0
	_tarama()


func _tarama() -> void:
	var wt = _wt()
	var oran: float = _oran()
	var pm: Vector2 = w.main.player.position / PX
	var kapali: bool = wt == null or _icerde() or oran <= 0.0
	# uzaklaşan / saati biten bankları boşalt (oyuncu dibindeyken saat bitse de kalkmasınlar, 12 m'den uzaksa kalkar)
	for k in _ler.keys():
		var e: Dictionary = _ler[k]
		var o: Vector3 = e["orta"]
		var L: float = pm.distance_to(Vector2(o.x, o.z))
		if L > BIRAK_M or (kapali and L > 12.0) or wt == null or not wt.bspots.has(k):
			_kaldir(String(k))
	if kapali:
		_cayci_denetle(pm)
		return
	var adaylar: Array = []
	for k in wt.bspots.keys():
		if _ler.has(k):
			continue
		var b: Dictionary = wt.bspots[k]
		var o2: Vector3 = b["orta"]
		var L2: float = pm.distance_to(Vector2(o2.x, o2.z))
		if L2 > YAKIN_M or L2 < 6.0:          # oyuncunun gözü önünde birden belirmesin
			continue
		if _gun_hash(String(k)) >= oran:
			continue
		adaylar.append([L2, String(k)])
	adaylar.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	for a in adaylar:
		if _ler.size() >= EN_COK:
			break
		_kur(String(a[1]), wt.bspots[String(a[1])])
	_cayci_denetle(pm)


# ---------- kurulum ----------
func _model(ad: String) -> Dictionary:
	if _bozuk.has(ad):
		return {}
	var hv: Array = _havuz.get(ad, [])
	if not hv.is_empty():
		var d0: Dictionary = hv.pop_back()
		(d0["n"] as Node3D).visible = true
		return d0
	var n: Node3D = KR.yukle(ad)
	if n == null:
		_bozuk[ad] = true
		return {}
	add_child(n)
	var d: Dictionary = KR.hazirla(n)
	if d.get("sk") == null:
		n.queue_free()
		_bozuk[ad] = true
		return {}
	d["ad"] = ad
	return d


func _kur(key: String, b: Dictionary) -> void:
	var face: Vector3 = b["face"]
	var yaw: float = atan2(-face.x, -face.z)
	var bas: Basis = Basis(Vector3.UP, yaw)
	var h: float = float(b.get("h", 0.5))
	var iki: bool = _gun_hash(key + "iki") < 0.65
	var aksam: bool = _aksam()
	var kisiler: Array = []
	var yerler: Array = [b["p1"], b["p2"]] if iki else [b["p1"] if h < 0.5 else b["p2"]]
	var i0: int = int(h * 97.0) + Game.day
	for j in yerler.size():
		var d: Dictionary = _model(String(OTURAN[(i0 + j * 5) % OTURAN.size()]))
		if d.is_empty():
			continue
		var p: Vector3 = yerler[j]
		var h1: Vector3 = d["hips0"]
		(d["n"] as Node3D).transform = Transform3D(bas, p - bas * h1)
		d["el"] = ("cay" if j == 0 else "simit") if not aksam else ("cay" if j == 0 else "")
		d["sd"] = h * 31.0 + float(j) * 4.7
		kisiler.append(d)
	if kisiler.is_empty():
		return
	var e: Dictionary = {"key": key, "orta": b["orta"], "on": b["on"], "face": face, "yaw": yaw, "kisi": kisiler,
		"aksam": aksam, "prop": _ikram(b["orta"], yaw, aksam), "marti": null, "m_t": 0.0, "m_hop": 0.0,
		"at_t": _rng.randf_range(10.0, 30.0), "parca": null, "parca_t": -1.0, "ses_t": _rng.randf_range(6.0, 16.0),
		"gidis": -1.0, "kap": -1.0, "kap_t": _rng.randf_range(35.0, 90.0), "kap_i": -1, "kap_simit": null}
	if not aksam:
		e["marti"] = _marti(b["on"], yaw)
	_ler[key] = e


func _kaldir(key: String) -> void:
	if not _ler.has(key):
		return
	var e: Dictionary = _ler[key]
	_ler.erase(key)
	for d in e["kisi"]:
		var dd: Dictionary = d
		(dd["n"] as Node3D).visible = false
		var ad: String = String(dd.get("ad", ""))
		if not _havuz.has(ad):
			_havuz[ad] = []
		(_havuz[ad] as Array).append(dd)
	for nm in ["prop", "marti", "parca", "kap_simit"]:
		var n = e.get(nm)
		if n != null and is_instance_valid(n):
			(n as Node3D).queue_free()
	if _aktif == key:
		_aktif = ""


func _mat(c: Color) -> StandardMaterial3D:
	var k: String = c.to_html()
	if _mat_cache.has(k):
		return _mat_cache[k]
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.75
	_mat_cache[k] = m
	return m


func _kutu(ust: Node3D, boy: Vector3, poz: Vector3, c: Color, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = boy
	mi.mesh = bm
	mi.material_override = _mat(c)
	mi.position = poz
	mi.rotation = rot
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 55.0
	ust.add_child(mi)
	return mi


func _simit_halka(ust: Node3D, poz: Vector3, r: float) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var tm: TorusMesh = TorusMesh.new()
	tm.inner_radius = r * 0.55
	tm.outer_radius = r
	tm.rings = 14
	tm.ring_segments = 6
	mi.mesh = tm
	mi.material_override = _mat(Color(0.7, 0.4, 0.17))
	mi.position = poz
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 45.0
	ust.add_child(mi)
	return mi


# Bankın ortasındaki ikram: kâğıt + simit + iki çay (akşam: çekirdek külahı + kabuk poşeti).
func _ikram(o: Vector3, yaw: float, aksam: bool) -> Node3D:
	var r: Node3D = Node3D.new()
	add_child(r)
	r.position = o
	r.rotation.y = yaw
	_kutu(r, Vector3(0.32, 0.005, 0.26), Vector3(0.0, 0.003, 0.0), Color(0.93, 0.9, 0.82))
	if aksam:
		_kutu(r, Vector3(0.09, 0.14, 0.09), Vector3(-0.06, 0.07, 0.02), Color(0.92, 0.88, 0.7), Vector3(0.0, 0.0, 0.12))
		_kutu(r, Vector3(0.12, 0.08, 0.1), Vector3(0.09, 0.04, -0.02), Color(0.95, 0.95, 0.95))
	else:
		_simit_halka(r, Vector3(-0.03, 0.02, 0.02), 0.085)
		var s2: MeshInstance3D = _simit_halka(r, Vector3(0.06, 0.035, -0.05), 0.08)
		s2.rotation = Vector3(0.0, 0.0, 0.25)
	for g in 2:
		var gx: float = 0.12 if g == 0 else -0.13
		_kutu(r, Vector3(0.045, 0.075, 0.045), Vector3(gx, 0.04, 0.09), Color(0.62, 0.22, 0.1, 1.0))
		_kutu(r, Vector3(0.06, 0.006, 0.06), Vector3(gx, 0.004, 0.09), Color(0.9, 0.9, 0.92))
	return r


# Bankın önünde bekleyen martı (kutu gövde; ileri yönü −Z = suya, sonra banka döner).
func _marti(on: Vector3, yaw: float) -> Node3D:
	var r: Node3D = Node3D.new()
	add_child(r)
	r.position = on
	r.rotation.y = yaw + PI           # yüzü banka
	var beyaz: Color = Color(0.95, 0.95, 0.93)
	var gri: Color = Color(0.62, 0.65, 0.68)
	_kutu(r, Vector3(0.16, 0.15, 0.36), Vector3(0.0, 0.2, 0.0), beyaz)
	var bas: MeshInstance3D = _kutu(r, Vector3(0.1, 0.1, 0.11), Vector3(0.0, 0.31, -0.17), beyaz)
	bas.name = "bas"
	_kutu(bas, Vector3(0.025, 0.025, 0.08), Vector3(0.0, -0.01, -0.09), Color(0.95, 0.75, 0.15))
	for sx in [-1.0, 1.0]:
		_kutu(r, Vector3(0.03, 0.1, 0.3), Vector3(0.09 * sx, 0.23, 0.03), gri)
		_kutu(r, Vector3(0.02, 0.12, 0.02), Vector3(0.04 * sx, 0.06, 0.0), Color(0.9, 0.6, 0.35))
	_kutu(r, Vector3(0.1, 0.04, 0.12), Vector3(0.0, 0.2, 0.22), Color(0.12, 0.12, 0.12))
	return r


# ---------- canlandırma ----------
func _canlandir(e: Dictionary, delta: float) -> void:
	for d in e["kisi"]:
		var dd: Dictionary = d
		if (dd["n"] as Node3D).visible:
			KR.poz(dd, "koltuk", _an, float(dd["sd"]))
	var m = e.get("marti")
	if m == null or not is_instance_valid(m):
		return
	var mn: Node3D = m
	var on: Vector3 = e["on"]
	var face: Vector3 = e["face"]
	# uyarıdan sonra havalanıp suya doğru uçar
	if float(e["gidis"]) >= 0.0:
		e["gidis"] = float(e["gidis"]) + delta
		var g: float = float(e["gidis"])
		mn.position = on + face * (g * 4.5) + Vector3(0.0, g * g * 1.2 + g * 1.5, 0.0)
		if g > 4.0:
			mn.queue_free()
			e["marti"] = null
		return
	if float(e["kap"]) >= 0.0:
		_kap_adim(e, mn, delta)
		return
	var bas = mn.get_node_or_null("bas")
	if bas != null:
		(bas as Node3D).rotation.x = sin(_an * 2.3 + float(e["yaw"])) * 0.25
	# atılan parça
	var pc = e.get("parca")
	if float(e["parca_t"]) >= 0.0 and pc != null and is_instance_valid(pc):
		e["parca_t"] = float(e["parca_t"]) + delta
		var t: float = float(e["parca_t"])
		var o: Vector3 = e["orta"]
		var a0: Vector3 = o + Vector3(0.0, 0.5, 0.0) - face * 0.2
		var hedef: Vector3 = on + Vector3(0.0, 0.05, 0.0)
		var k: float = clampf(t / 0.8, 0.0, 1.0)
		var pp: Vector3 = a0.lerp(hedef, k)
		pp.y += sin(k * PI) * 0.9
		(pc as Node3D).position = pp
		if k >= 1.0:
			(pc as Node3D).queue_free()
			e["parca"] = null
			e["parca_t"] = -1.0
			e["m_hop"] = 0.45
			if _rng.randf() < 0.6:
				_balon(String(MARTI_SES[_rng.randi() % MARTI_SES.size()]), mn.position + Vector3(0.0, 0.7, 0.0), Color(1, 1, 1))
	# zıplama
	if float(e["m_hop"]) > 0.0:
		e["m_hop"] = maxf(0.0, float(e["m_hop"]) - delta)
		var hk: float = float(e["m_hop"]) / 0.45
		mn.position = on + Vector3(0.0, sin(hk * PI) * 0.22, 0.0)
	else:
		mn.position = on
	# ses ve atış zamanlayıcıları (yalnız oyuncu yakındayken anlamlı)
	var pm: Vector2 = w.main.player.position / PX
	var yakin: bool = pm.distance_to(Vector2(on.x, on.z)) < 22.0
	e["ses_t"] = float(e["ses_t"]) - delta
	if float(e["ses_t"]) <= 0.0:
		e["ses_t"] = _rng.randf_range(9.0, 20.0)
		if yakin:
			_balon(String(MARTI_SES[_rng.randi() % MARTI_SES.size()]), mn.position + Vector3(0.0, 0.7, 0.0), Color(1, 1, 1))
	if _atmaz.has(str(Game.day) + "|" + String(e["key"])):
		return
	if KAP_ON and yakin and float(e["parca_t"]) < 0.0 and float(e["m_hop"]) <= 0.0 \
			and not _kapti.has(str(Game.day) + "|" + String(e["key"])):
		e["kap_t"] = float(e["kap_t"]) - delta
		if float(e["kap_t"]) <= 0.0:
			e["kap_t"] = _rng.randf_range(40.0, 80.0)
			if _rng.randf() < KAP_OLASI:
				_kap_basla(e)
				return
	e["at_t"] = float(e["at_t"]) - delta
	if float(e["at_t"]) <= 0.0 and float(e["parca_t"]) < 0.0:
		e["at_t"] = _rng.randf_range(25.0, 50.0)
		if yakin:
			var r: Node3D = Node3D.new()
			add_child(r)
			_kutu(r, Vector3(0.06, 0.03, 0.04), Vector3.ZERO, Color(0.72, 0.42, 0.18))
			e["parca"] = r
			e["parca_t"] = 0.0
			var o2: Vector3 = e["orta"]
			_balon(String(ATIS[_rng.randi() % ATIS.size()]), o2 + Vector3(0.0, 1.3, 0.0), Color(1.0, 0.95, 0.8))


# ---------- v306 martı simidi elden kapar ----------
# Simit tutan kişiyi seç; martı kucağa süzülür (0-0.9 sn), gagalar (0.9-1.3), simitle denize uçar (1.3-5.0).
func _kap_basla(e: Dictionary) -> void:
	var ks: Array = e["kisi"]
	var sec: int = -1
	for j in ks.size():
		if String((ks[j] as Dictionary).get("el", "")) == "simit":
			sec = j
	if sec < 0:
		return
	e["kap"] = 0.0
	e["kap_i"] = sec
	_kapti[str(Game.day) + "|" + String(e["key"])] = true


func _kucak(e: Dictionary) -> Vector3:
	var ks: Array = e["kisi"]
	var i: int = int(e["kap_i"])
	if i < 0 or i >= ks.size():
		return e["orta"]
	var n: Node3D = (ks[i] as Dictionary)["n"]
	var hp: Vector3 = (ks[i] as Dictionary)["hips0"]
	var kalca: Vector3 = n.transform * hp
	var face: Vector3 = e["face"]
	return kalca + face * 0.28 + Vector3(0.0, 0.12, 0.0)


func _kap_adim(e: Dictionary, mn: Node3D, delta: float) -> void:
	var t0: float = float(e["kap"])
	e["kap"] = t0 + delta
	var t: float = float(e["kap"])
	var on: Vector3 = e["on"]
	var face: Vector3 = e["face"]
	var kucak: Vector3 = _kucak(e)
	if t < 0.9:
		var k: float = t / 0.9
		var pp: Vector3 = on.lerp(kucak, k)
		pp.y += sin(k * PI) * 0.6
		mn.position = pp
		var bak: Vector3 = kucak - on
		mn.rotation.y = atan2(-bak.x, -bak.z)
		mn.rotation.z = sin(t * 30.0) * 0.25
		return
	if t < 1.3:
		mn.position = kucak + Vector3(0.0, sin(t * 25.0) * 0.04, 0.0)
		var bas = mn.get_node_or_null("bas")
		if bas != null:
			(bas as Node3D).rotation.x = -0.5 + sin(t * 40.0) * 0.2
		if t0 < 0.9:
			_kap_kaptir(e, mn)
		return
	# simitle denize kaçış (gövde ileri yönü −Z = suya)
	var g: float = t - 1.3
	mn.rotation.y = float(e["yaw"])
	mn.rotation.z = sin(t * 18.0) * 0.3
	mn.position = kucak + face * (g * 5.0) + Vector3(0.0, g * g * 0.9 + g * 1.4, 0.0)
	if t0 < 2.0 and t >= 2.0:
		var ks: Array = e["kisi"]
		var o: int = 1 - int(e["kap_i"])
		if o >= 0 and o < ks.size():
			var on2: Node3D = (ks[o] as Dictionary)["n"]
			var hp2: Vector3 = (ks[o] as Dictionary)["hips0"]
			_balon(String(KAP_GUL[_rng.randi() % KAP_GUL.size()]), on2.transform * hp2 + Vector3(0.0, 1.0, 0.0), Color(1.0, 0.95, 0.8))
		else:
			_balon(String(KAP_CEVRE[_rng.randi() % KAP_CEVRE.size()]), kucak + Vector3(0.0, 1.3, 0.0), Color(0.9, 0.9, 0.9))
	if t > 5.0:
		mn.queue_free()
		e["marti"] = null
		var sm = e.get("kap_simit")
		if sm != null and is_instance_valid(sm):
			(sm as Node3D).queue_free()
		e["kap_simit"] = null
		e["kap"] = -1.0


func _kap_kaptir(e: Dictionary, mn: Node3D) -> void:
	var ks: Array = e["kisi"]
	var i: int = int(e["kap_i"])
	if i >= 0 and i < ks.size():
		(ks[i] as Dictionary)["el"] = ""
	var bas = mn.get_node_or_null("bas")
	var ust: Node3D = bas if bas != null else mn
	var sm: MeshInstance3D = _simit_halka(ust, Vector3(0.0, -0.04, -0.15), 0.07)
	sm.rotation = Vector3(PI * 0.5, 0.0, 0.0)
	e["kap_simit"] = sm
	_balon(String(KAP_SOK[_rng.randi() % KAP_SOK.size()]), _kucak(e) + Vector3(0.0, 1.2, 0.0), Color(1.0, 0.85, 0.7))
	Game.stat("marti_simit_kapti")


func _balon(s: String, p: Vector3, c: Color) -> void:
	if _soz == null:
		_soz = Label3D.new()
		_soz.font = FONT
		_soz.font_size = 40
		_soz.pixel_size = 0.0045
		_soz.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_soz.outline_size = 10
		add_child(_soz)
	_soz.modulate = c
	_soz.text = s
	_soz.position = p
	_soz_t = 2.8
	_soz.visible = true


# ---------- etkileşim ----------
func _yakindaki() -> String:
	if not ENABLED or w == null or w.main == null or bool(w.main.car.driving) or _icerde():
		return ""
	var pm: Vector2 = w.main.player.position / PX
	var en: float = E_M
	var r: String = ""
	for k in _ler.keys():
		var o: Vector3 = (_ler[k] as Dictionary)["orta"]
		var L: float = pm.distance_to(Vector2(o.x, o.z))
		if L < en:
			en = L
			r = String(k)
	return r


func hud_prompt() -> Dictionary:
	if _cayci_yakin():
		return {"prompt": "Sahil çaycısı", "prompt_sub": "E: bir çay al (%d ₺) · sohbet" % CAY_FIYAT, "prompt_key": "E"}
	if _tezgah_yakin() and int(Game.flags.get("sahil_tezgah", -1)) != Game.day:
		return {"prompt": "Çaycının tezgâhı (çaycı turda)", "prompt_sub": "E: semaverden kendin doldur", "prompt_key": "E"}
	var k: String = _yakindaki()
	if k == "":
		return {}
	var e: Dictionary = _ler[k]
	var ne: String = "çekirdek-çay" if bool(e["aksam"]) else "simit-çay"
	return {"prompt": "Bankta %s molası" % ne, "prompt_sub": "E: afiyet olsun · martı uyarısı · bir çay iç", "prompt_key": "E"}


func key_e() -> bool:
	if _cayci_yakin():
		_cayci["bekle"] = maxf(float(_cayci["bekle"]), 6.0)
		w.main.menu.open("Çaycı tepsiyi dengeledi: \"Buyur amirim, demli mi olsun açık mı?\"", [
			{"t": "Bir çay al (%d ₺)" % CAY_FIYAT, "cb": _cay_al},
			{"t": "Sohbet et", "cb": func() -> void: Game.toast.emit(String(CAYCI_SOHBET[_rng.randi() % CAYCI_SOHBET.size()]))},
			{"t": "Kolay gelsin", "cb": func() -> void: pass},
		])
		return true
	if _tezgah_yakin() and int(Game.flags.get("sahil_tezgah", -1)) != Game.day:
		w.main.menu.open("Semaver fokurduyor, bardaklar sıralı, tabakta birkaç bozuk para. Çaycı ileride bankların önünde.", [
			{"t": "Kendin doldur, parayı tabağa bırak (%d ₺)" % CAY_FIYAT, "cb": _kendin_doldur.bind(true)},
			{"t": "Doldur, iç... parayı sonra (Vicdan −1)", "cb": _kendin_doldur.bind(false)},
			{"t": "Dokunma, çaycıyı bekle", "cb": func() -> void: pass},
		])
		return true
	var k: String = _yakindaki()
	if k == "":
		return false
	_aktif = k
	var e: Dictionary = _ler[k]
	var bas: String = "Bankta oturanlar kenara kaydı: \"Buyur memur bey, yer var.\""
	if (e["kisi"] as Array).size() == 1:
		bas = "Bankta tek başına oturan, çay bardağını tabağa koydu: \"Buyur evladım?\""
	var ops: Array = [{"t": "\"Afiyet olsun!\" de, iki laf et", "cb": _sohbet}]
	if e.get("marti") != null and not _atmaz.has(str(Game.day) + "|" + k):
		ops.append({"t": "\"Martıya simit atmayın, alışıyor.\"", "cb": _marti_uyar})
	if _kapti.has(str(Game.day) + "|" + k) and int(Game.flags.get("sahil_kap_simit", -1)) != Game.day:
		ops.push_front({"t": "Martı simidi kaptı — \"Bir simit de benden\" (%d ₺)" % KAP_FIYAT, "cb": _kap_ismarla})
	if int(Game.flags.get("sahil_mola_cay", -1)) != Game.day:
		ops.append({"t": "Yanlarına otur, bir çay iç", "cb": _cay_ic})
	ops.append({"t": "Kolay gelsin", "cb": func() -> void: pass})
	w.main.menu.open(bas, ops)
	return true


func _sohbet() -> void:
	if not _ler.has(_aktif):
		return
	var e: Dictionary = _ler[_aktif]
	var l: Array = SOHBET_AKSAM if bool(e["aksam"]) else SOHBET
	Game.toast.emit(String(l[_rng.randi() % l.size()]))
	Game.stat("sahil_mola_sohbet")


func _marti_uyar() -> void:
	if not _ler.has(_aktif):
		return
	var e: Dictionary = _ler[_aktif]
	_atmaz[str(Game.day) + "|" + _aktif] = true
	Game.toast.emit(String(MARTI_ITIRAZ[_rng.randi() % MARTI_ITIRAZ.size()]))
	if e.get("marti") != null and float(e["gidis"]) < 0.0:
		e["gidis"] = 0.0
		var m: Node3D = e["marti"]
		_balon("Kiyaaa! (küs)", m.position + Vector3(0.0, 0.7, 0.0), Color(1, 1, 1))
	Game.stat("marti_uyari")


func _kap_ismarla() -> void:
	if int(Game.money) < KAP_FIYAT:
		Game.toast.emit("Cebini yokladın, bozuk yok. Amca: \"Boş ver evladım, martı da bir canlı; nasibiymiş.\"")
		return
	Game.flags["sahil_kap_simit"] = Game.day
	Game.apply_fx({"para": -KAP_FIYAT, "vicdan": 1})
	Game.toast.emit(String(KAP_ISMARLA[_rng.randi() % KAP_ISMARLA.size()]))
	var e: Dictionary = _ler.get(_aktif, {})
	for d in e.get("kisi", []):
		var dd: Dictionary = d
		if String(dd.get("el", "")) == "":
			dd["el"] = "simit"
			break
	Game.stat("sahil_simit_ismarla")


func _cay_ic() -> void:
	Game.flags["sahil_mola_cay"] = Game.day
	var e: Dictionary = _ler.get(_aktif, {})
	var aksam: bool = bool(e.get("aksam", false))
	Game.toast.emit(("Bir bardak çay, bir avuç çekirdek, karşıda yanan ışıklar. Beş dakika kimse telsizden aramadı; mucize." if aksam
		else "Bankın ucuna iliştin; biri çay uzattı, öbürü simidinden kopardı. Deniz kokusu, vapur düdüğü... Beş dakikalık tatil."))
	Game.stat("sahil_mola_cay")


# ---------- v301 tepsiyle dolaşan çaycı ----------
func _cayci_denetle(pm: Vector2) -> void:
	var gerek: bool = CAYCI_ON and _ler.size() >= 2 and not _icerde()
	if not _cayci.is_empty():
		var cp: Vector3 = _cayci["p"]
		if not gerek or pm.distance_to(Vector2(cp.x, cp.z)) > BIRAK_M:
			_cayci_kaldir()
		return
	if not gerek:
		return
	var nd: Node3D = KR.yukle("cayci")
	if nd == null:
		return
	add_child(nd)
	var d: Dictionary = KR.hazirla(nd)
	if d.get("sk") == null:
		nd.queue_free()
		return
	# en uzaktaki dolu bankın önünden başlar (oyuncunun gözü önünde belirmesin)
	var en_k: String = ""
	var en_L: float = -1.0
	for k in _ler.keys():
		var o: Vector3 = (_ler[k] as Dictionary)["on"]
		var L: float = pm.distance_to(Vector2(o.x, o.z))
		if L > en_L:
			en_L = L
			en_k = String(k)
	var bas: Vector3 = (_ler[en_k] as Dictionary)["on"]
	var tr0: Node3D = Node3D.new()
	add_child(tr0)
	_kutu(tr0, Vector3(0.32, 0.015, 0.32), Vector3.ZERO, Color(0.78, 0.62, 0.28))
	_kutu(tr0, Vector3(0.012, 0.32, 0.012), Vector3(0.0, 0.17, 0.0), Color(0.7, 0.56, 0.25))
	_kutu(tr0, Vector3(0.09, 0.012, 0.012), Vector3(0.0, 0.33, 0.0), Color(0.7, 0.56, 0.25))
	for k2 in 4:
		_kutu(tr0, Vector3(0.04, 0.075, 0.04), Vector3(-0.1 + float(k2 % 2) * 0.2, 0.045, -0.08 + floor(float(k2) / 2.0) * 0.16), Color(0.62, 0.16, 0.06))
	_cayci = {"d": d, "n": nd, "tepsi": tr0, "p": bas, "hedef": en_k, "bekle": 1.0, "ses_t": _rng.randf_range(4.0, 10.0), "gecti": [en_k]}
	if TEZGAH_ON:
		var eb: Dictionary = _ler[en_k]
		var fc: Vector3 = eb["face"]
		var yan: Vector3 = Vector3(fc.z, 0.0, -fc.x).normalized()
		var tp: Vector3 = Vector3(eb["on"]) + yan * 2.4 - fc * 0.35
		_cayci["tezgah"] = _tezgah_kur(tp, float(eb["yaw"]))
		_cayci["tz_p"] = tp
		_cayci["tz_on"] = tp + fc * 0.75


func _cayci_kaldir() -> void:
	for nm in ["n", "tepsi", "tezgah"]:
		var n = _cayci.get(nm)
		if n != null and is_instance_valid(n):
			(n as Node3D).queue_free()
	_cayci = {}


func _cayci_sonraki() -> String:
	var gecti: Array = _cayci["gecti"]
	var cp: Vector3 = _cayci["p"]
	var en: float = 1e9
	var r: String = ""
	for k in _ler.keys():
		if gecti.has(k):
			continue
		var o: Vector3 = (_ler[k] as Dictionary)["on"]
		var L: float = Vector2(o.x - cp.x, o.z - cp.z).length()
		if L < en and L < 40.0:
			en = L
			r = String(k)
	if r == "":
		gecti.clear()                           # tur bitti, baştan
	return r


func _cayci_adim(delta: float) -> void:
	var c: Dictionary = _cayci
	var nd: Node3D = c["n"]
	var tr0: Node3D = c["tepsi"]
	if not is_instance_valid(nd) or not is_instance_valid(tr0):
		_cayci = {}
		return
	var d: Dictionary = c["d"]
	var p: Vector3 = c["p"]
	var hk: String = String(c["hedef"])
	if float(c["bekle"]) > 0.0:
		c["bekle"] = float(c["bekle"]) - delta
		d["yuru"] = false
		if float(c["bekle"]) <= 0.0:
			c["hedef"] = _cayci_sonraki()
			if String(c["hedef"]) == "":
				c["bekle"] = 4.0
				if c.has("tz_on") and hk != TZ:
					c["hedef"] = TZ
					c["bekle"] = 0.0
	elif hk == TZ:
		var th: Vector3 = c["tz_on"]
		var tv: Vector3 = th - p
		tv.y = 0.0
		if tv.length() < 0.15:
			c["bekle"] = _rng.randf_range(6.0, 8.0)
			var tzp: Vector3 = c["tz_p"]
			var bk: Vector3 = tzp - p
			nd.rotation.y = atan2(-bk.x, -bk.z)
			if w.main.player.position.distance_to(Vector2(p.x, p.z) * PX) < 16.0 * PX:
				_balon(String(TEZGAH_SES[_rng.randi() % TEZGAH_SES.size()]), p + Vector3(0.0, 2.0, 0.0), Color(1.0, 0.95, 0.8))
		else:
			var st2: float = minf(tv.length(), CAYCI_HIZ * delta)
			p += tv.normalized() * st2
			p.y = lerpf(p.y, th.y, clampf(delta * 3.0, 0.0, 1.0))
			c["p"] = p
			d["yuru"] = true
			nd.rotation.y = lerp_angle(nd.rotation.y, atan2(-tv.x, -tv.z), clampf(delta * 8.0, 0.0, 1.0))
	elif not _ler.has(hk):
		c["hedef"] = _cayci_sonraki()
		if String(c["hedef"]) == "":
			c["bekle"] = 4.0
	else:
		var e: Dictionary = _ler[hk]
		var hedef: Vector3 = Vector3(e["on"]) - Vector3(e["face"]) * 0.25
		var dv: Vector3 = hedef - p
		dv.y = 0.0
		if dv.length() < 0.15:
			c["bekle"] = _rng.randf_range(4.0, 7.0)
			(c["gecti"] as Array).append(hk)
			nd.rotation.y = float(e["yaw"]) + PI       # banka döner
			for kd in e["kisi"]:
				var kdd: Dictionary = kd
				if String(kdd.get("el", "")) == "":
					kdd["el"] = "cay"
			if w.main.player.position.distance_to(Vector2(p.x, p.z) * PX) < 14.0 * PX and _rng.randf() < 0.5:
				_balon("Buyrun, taze demledim!", p + Vector3(0.0, 2.0, 0.0), Color(1.0, 0.95, 0.8))
		else:
			var st: float = minf(dv.length(), CAYCI_HIZ * delta)
			p += dv.normalized() * st
			p.y = lerpf(p.y, hedef.y, clampf(delta * 3.0, 0.0, 1.0))
			c["p"] = p
			d["yuru"] = true
			nd.rotation.y = lerp_angle(nd.rotation.y, atan2(-dv.x, -dv.z), clampf(delta * 8.0, 0.0, 1.0))
	nd.position = p
	KR.poz(d, "tepsi", _an, 0.7)
	var yb: Basis = Basis(Vector3.UP, nd.rotation.y)
	tr0.position = p + yb * Vector3(0.16, 1.02, -0.36)
	tr0.rotation.y = nd.rotation.y
	c["ses_t"] = float(c["ses_t"]) - delta
	if float(c["ses_t"]) <= 0.0:
		c["ses_t"] = _rng.randf_range(14.0, 26.0)
		if w.main.player.position.distance_to(Vector2(p.x, p.z) * PX) < 20.0 * PX:
			_balon(String(CAYCI_SES[_rng.randi() % CAYCI_SES.size()]), p + Vector3(0.0, 2.0, 0.0), Color(1.0, 0.95, 0.8))


# v310 katlanır masa + semaver + tüp + bardaklar + tabure + karton. Yerel −Z = suya (bank yönü).
func _tezgah_kur(p: Vector3, yaw: float) -> Node3D:
	var r: Node3D = Node3D.new()
	add_child(r)
	r.position = p
	r.rotation.y = yaw
	var ahsap: Color = Color(0.55, 0.38, 0.22)
	var krom: Color = Color(0.8, 0.8, 0.82)
	_kutu(r, Vector3(0.8, 0.035, 0.5), Vector3(0.0, 0.72, 0.0), ahsap)
	for sx in [-0.36, 0.36]:
		for sz in [-0.2, 0.2]:
			_kutu(r, Vector3(0.03, 0.7, 0.03), Vector3(sx, 0.35, sz), Color(0.3, 0.3, 0.32))
	# semaver: gövde + bel + baca + üstte demlik
	var gov: MeshInstance3D = MeshInstance3D.new()
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = 0.11
	cm.bottom_radius = 0.13
	cm.height = 0.34
	cm.radial_segments = 12
	gov.mesh = cm
	var km: StandardMaterial3D = _mat(krom)
	km.metallic = 0.7
	gov.material_override = km
	gov.position = Vector3(-0.18, 0.92, 0.0)
	gov.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gov.visibility_range_end = 55.0
	r.add_child(gov)
	_kutu(r, Vector3(0.2, 0.05, 0.2), Vector3(-0.18, 0.765, 0.0), krom)
	_kutu(r, Vector3(0.12, 0.06, 0.12), Vector3(-0.18, 1.12, 0.0), krom)
	_kutu(r, Vector3(0.13, 0.11, 0.13), Vector3(-0.18, 1.2, 0.0), Color(0.86, 0.86, 0.9))
	_kutu(r, Vector3(0.05, 0.03, 0.03), Vector3(-0.18, 0.86, -0.13), Color(0.75, 0.6, 0.25))   # musluk
	# buhar
	var bh: CPUParticles3D = CPUParticles3D.new()
	bh.amount = 10
	bh.lifetime = 1.6
	bh.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	bh.emission_sphere_radius = 0.03
	bh.direction = Vector3.UP
	bh.spread = 12.0
	bh.gravity = Vector3(0.0, 0.25, 0.0)
	bh.initial_velocity_min = 0.15
	bh.initial_velocity_max = 0.3
	bh.scale_amount_min = 0.5
	bh.scale_amount_max = 1.2
	var qm: QuadMesh = QuadMesh.new()
	qm.size = Vector2(0.08, 0.08)
	var bm: StandardMaterial3D = StandardMaterial3D.new()
	bm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	bm.albedo_color = Color(1.0, 1.0, 1.0, 0.35)
	qm.material = bm
	bh.mesh = qm
	bh.position = Vector3(-0.18, 1.28, 0.0)
	bh.visibility_range_end = 35.0
	r.add_child(bh)
	# bardak sırası + şeker kutusu + bozuk para tabağı
	for i in 5:
		_kutu(r, Vector3(0.04, 0.07, 0.04), Vector3(0.05 + float(i % 3) * 0.07, 0.775, -0.08 + floor(float(i) / 3.0) * 0.09), Color(0.85, 0.88, 0.9, 1.0))
	_kutu(r, Vector3(0.1, 0.06, 0.07), Vector3(0.28, 0.77, 0.1), Color(0.9, 0.85, 0.3))
	_kutu(r, Vector3(0.12, 0.012, 0.12), Vector3(0.28, 0.745, -0.12), Color(0.92, 0.92, 0.95))
	# tüp (masanın altında) + tabure + karton
	var tup: MeshInstance3D = _kutu(r, Vector3(0.2, 0.42, 0.2), Vector3(-0.15, 0.21, 0.05), Color(0.75, 0.15, 0.12))
	tup.name = "tup"
	_kutu(r, Vector3(0.3, 0.03, 0.3), Vector3(0.0, 0.42, 0.6), Color(0.2, 0.35, 0.6))
	for sx in [-0.12, 0.12]:
		_kutu(r, Vector3(0.025, 0.42, 0.025), Vector3(sx, 0.21, 0.6), Color(0.2, 0.35, 0.6))
	_kutu(r, Vector3(0.34, 0.22, 0.01), Vector3(0.18, 0.6, -0.26), Color(0.72, 0.58, 0.4), Vector3(0.12, 0.0, 0.0))
	var lb: Label3D = Label3D.new()
	lb.text = "ÇAY %d ₺" % CAY_FIYAT
	lb.font = FONT
	lb.font_size = 32
	lb.pixel_size = 0.0035
	lb.outline_size = 0
	lb.modulate = Color(0.12, 0.1, 0.1)
	lb.position = Vector3(0.18, 0.6, -0.27)
	lb.rotation = Vector3(-0.12, PI, 0.0)
	lb.visibility_range_end = 25.0
	r.add_child(lb)
	return r


func _tezgah_yakin() -> bool:
	if _cayci.is_empty() or not _cayci.has("tz_p") or w == null or w.main == null or bool(w.main.car.driving) or _icerde():
		return false
	var p: Vector3 = _cayci["tz_p"]
	return Vector2(p.x, p.z).distance_to(w.main.player.position / PX) < 1.9


func _kendin_doldur(oder: bool) -> void:
	Game.flags["sahil_tezgah"] = Game.day
	if oder:
		if int(Game.money) < CAY_FIYAT:
			Game.toast.emit("Bardağı doldurdun, cebine uzandın: bozuk yok. Bardağı geri koydun; semaver sana kırgın kırgın fokurdadı.")
			return
		Game.apply_fx({"para": -CAY_FIYAT})
		Game.toast.emit("Semaverin musluğunu açtın, bardağı doldurdun, on lirayı tabağa bıraktın. Uzaktan çaycı el salladı: \"Helal olsun amirim, kimse bırakmaz!\"")
		Game.stat("sahil_tezgah_durust")
	else:
		Game.apply_fx({"vicdan": -1})
		if _rng.randf() < 0.5:
			Game.toast.emit("Çayı doldurup içtin, para bırakmadın. Banktaki teyze gözlüğünün üstünden baktı: \"Zabıta da olsa çayın parası verilir evladım.\" (Vicdan −1)")
		else:
			Game.toast.emit("Çay sıcaktı, tabak boş kaldı. Kimse görmedi... ama martı gördü. (Vicdan −1)")
		Game.stat("sahil_tezgah_bedava")


func _cayci_yakin() -> bool:
	if _cayci.is_empty() or w == null or w.main == null or bool(w.main.car.driving) or _icerde():
		return false
	var p: Vector3 = _cayci["p"]
	return Vector2(p.x, p.z).distance_to(w.main.player.position / PX) < 2.2


func _cay_al() -> void:
	if int(Game.money) < CAY_FIYAT:
		Game.toast.emit("Çaycı: \"Bozuk yok mu? Olsun abi, sonra verirsin. Sahil kaçmıyor.\"")
	else:
		Game.apply_fx({"para": -CAY_FIYAT})
		Game.toast.emit(["Tepsiden ince belli bardağı aldın; çaycı tabağa iki şeker bıraktı, \"karıştırmadan iç, tadı kaçmasın\" dedi.",
			"Çayın buharı denize karıştı. Çaycı gözünü kırptı: \"Zabıtaya çay her zaman var, ama pazarlık yok.\""][_rng.randi() % 2])
	Game.stat("sahil_cayci")
