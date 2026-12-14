extends Node3D
# v240 D6 kalan "cam silen / halı silkeleyen balkon tipleri" + D8c tabanı: Balkonlarda insanlar.
#  * Kayıt: buildings3d açık balkon çizerken (facade_life3d.balcony) balkonu BALKON'a yazar (karo → {anahtar: [merkez m,
#    kenar, döşeme y (yerel), genişlik, taban y, bölge, ipli]}). Sepetli teyze gibi sistemler de `BH.yakin_balkon()` ile okuyabilir.
#  * Saat ve gün karmasıyla, oyuncunun 45 m çevresindeki (çamaşır ipi olmayan) balkonlarda:
#    - 09.00-12.30 halı silkeleyen teyze: korkuluktan sarkan kilim, kısa hamlelerle silkelenir, toz bulutu aşağı süzülür.
#      Altından geçersen tozu yersin (üniforma kirlenir: çamaşırhane bayrağı silinir; günde bir).
#    - 07-10, 13-14, 18-24 sigara + çay amca (ince duman, korkulukta ince belli bardak).
#    - 10-21 telefonla konuşan (yürür gibi sallanır, "tel" kipi).
#    Orta kalitede en çok 4 kişi; yağmurda kimse çıkmaz.
#  * E (balkonun altında, kaldırımda): halı → uyar (Amir +1, günde bir) / tutanak (balkondan toz atma: Amir +1, Vicdan −1) /
#    seslen; amca → selam, izmarit uyarısı; telefon → kulak misafiri ol.
#  * v244 (EK_TIPLER): cam silen teyze (10-13, taburenin üstünde, elinde gazete kâğıdı; E: dikkat uyarısı),
#    hafta sonu balkon kahvaltısı (Cmt-Paz 08.30-11.30, iki kişi masada; E: afiyet olsun → sepetle simit inebilir),
#    üst-alt kat balkon kavgası (17-20.30, üst üste iki balkonda iki komşu, kafalarının üstünde bağırılan replik;
#    E: arabulucu ol / gürültü tutanağı / dinle).
# v361 (D6b/D8c kalan): balkon rezervasyonu (REZERVE_ON). Sepetli teyze (sepet3d) ve hurdacıya seslenen teyze
#  (hurdaci3d) bir balkona çıkınca orayı `BH.rezerve()` ile tutar; balkon hayatı o balkona ikinci kişi koymaz, onlar da
#  balkon hayatının dolu tuttuğu balkonu seçmez (`BH.dolu()`). Böylece iki kişi aynı balkonda iç içe durmaz.
# KAPATMA: ENABLED = false → kayıt tutulmaz, balkonlar boş. Yalnız v244 tipleri: EK_TIPLER = false. Yalnız v361: REZERVE_ON = false.

const ENABLED: bool = true
const EK_TIPLER: bool = true                 # v244 cam silen / hafta sonu kahvaltı / üst-alt kat kavgası
const KR = preload("res://world3d/karakter3d.gd")
const VM = preload("res://world3d/vehicle_mesh.gd")
const TR3 = preload("res://world3d/terrain3d.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const BHZ = preload("res://world3d/balkon_hafiza3d.gd")   # v318 kavgada seçtiğin yolu komşular hatırlar
const PX: float = 8.0
const R_KUR: float = 45.0
const YENILE_M: float = 22.0
const EN_COK: int = 4
const DIS: Array = [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1)]
const BOY: Array = [Vector2(0, 1), Vector2(0, 1), Vector2(1, 0), Vector2(1, 0)]
const MODEL: Dictionary = {"hali": ["teyze", "yaya_teyze_1", "yaya_teyze_2", "yaya_teyze_3"],
	"sigara": ["yaya_amca_1", "yaya_amca_2", "yaya_amca_3", "yaya_esnaf_1"],
	"tel": ["yaya_genc_1", "beyaz_yaka_kadin", "yaya_asosyal_1", "yaya_teyze_2"],
	"cam": ["yaya_teyze_1", "yaya_teyze_3", "teyze", "yaya_teyze_2"],
	"kahvalti": ["yaya_amca_2", "yaya_teyze_1", "yaya_genc_1", "beyaz_yaka_kadin", "yaya_amca_1", "yaya_teyze_3"],
	"kavga": ["yaya_amca_1", "yaya_teyze_2", "yaya_amca_3", "yaya_teyze_3", "yaya_esnaf_1"]}
const KILIM: Array = [[Color(0.62, 0.12, 0.12), Color(0.12, 0.2, 0.45), Color(0.9, 0.8, 0.55)],
	[Color(0.2, 0.35, 0.55), Color(0.85, 0.75, 0.5), Color(0.55, 0.15, 0.2)],
	[Color(0.45, 0.25, 0.15), Color(0.85, 0.55, 0.2), Color(0.25, 0.3, 0.2)]]

const REZERVE_ON: bool = true                # v361 balkon paylaşımı önleme
static var REZERVE: Dictionary = {}          # v361 anahtar ("x,z,y" yarım metre) → sahip ("bh" / "sepet" / "hurdaci")
static var BALKON: Dictionary = {}           # Vector2i karo → {Vector2i(s, y*10): [merkez Vector2, s, yb, genişlik, taban, bölge, ipli]}

const HALI_UYAR: Array = [
	"\"Balkondan halı silkelemek yasak teyzeciğim!\" Teyze durdu, seni süzdü: \"Oğlum ben bu halıyı kırk yıldır silkelerim. Yönetmelik dün çıktı.\" Halıyı içeri aldı, iki dakika sonra arka balkondan toz yükseldi.",
	"\"Teyze, aşağıda insanlar yürüyor!\" — \"Ben de bakıyorum kimse yokken silkeleyeyim diye, sen çıktın!\" Haklı mı haksız mı, bilemedin. Halı içeri girdi.",
	"Uyardın. Teyze: \"Peki oğlum, peki.\" Komşu balkondan başka bir teyze: \"Zabıta mı? Benimkini de görmesin!\" Halı hızla toplandı. Bütün apartman bir anda tozsuzlaştı.",
]
const HALI_SESLEN: Array = [
	"Yukarı seslendin. Teyze: \"Annen nerede oturuyor senin? Evlendin mi?\" Halı konusu hiç açılmadı.",
	"\"Kızım mısın?\" diye bağırdı teyze. Değilsin. \"Gel bir çay iç, halıyı da silkelemeye yardım et.\"",
]
const SIGARA: Array = [
	"Amca bardağını kaldırdı: \"Zabıta bey, çay? Atayım mı bir paket şeker?\" Atmadı, iyi ki.",
	"Amca: \"Hanım içeride içirmiyor. Balkon benim ofisim. Kira da ödemiyorum.\"",
	"Amca dumanı sokağa üfledi, sonra özür diler gibi el salladı. \"Her akşam şu saatte buradayım. Mahallenin kamerası benim.\"",
]
const IZMARIT: String = "\"İzmariti aşağı atmayın amca, ceza var.\" Amca korkuluğa bağlı ton balığı konservesini gösterdi: \"Küllüğüm var oğlum. On beş yıldır. Belediyeden önce ben düşündüm.\""
const TEL: Array = [
	"Yukarıdan: \"...yok abla, ben ona söyledim, o da kızına söylemiş, kızı da gelinine... Ne? Ben söylemedim tabii.\"",
	"Yukarıdan: \"Anne, yedim. Yedim diyorum. Evet sıcak. Hayır üşümüyorum. Balkondayım çünkü içerisi çekmiyor.\"",
	"Yukarıdan: \"Abi o daire 18 bin değil, 25 bin. Neden? Balkonu var abi! Ben şu an balkondan konuşuyorum seninle!\"",
	"Yukarıdan: \"Toplantıya giremiyorum, internet gitti.\" Sesin geldiği balkonda internet modemi pencerede yanıp sönüyor.",
]
const CAM: Array = [
	"\"Teyzeciğim, taburenin üstünde dördüncü kattan sarkmayın!\" — \"Oğlum bayram geliyor, cam kirli mi kalsın? Gazete kâğıdı plus sirke, Avrupa'da yok bu teknoloji.\" Bir ayağını içeri aldı. Diğeri hâlâ dışarıda.",
	"Uyardın. Teyze: \"Tamam oğlum, iniyorum.\" İndi. Taburenin yerine sandalye koydu, daha yüksek. Bazı uyarılar ters teper.",
	"\"Dikkat edin, düşersiniz!\" — \"Kırk yıldır silerim, bir kere düşmedim. Bir kere! O da başka balkondu.\" Gazeteyi buruşturup sana el salladı.",
]
const CAM_SESLEN: Array = [
	"Yukarıdan: \"Zabıta oğlum, şu cama bir bak, iz kaldı mı aşağıdan?\" Baktın. Kalmamış. Teyze yine de bir tur daha sildi.",
	"\"Kolay gelsin!\" dedin. \"Sağ ol yavrum! Annene söyle, sirkeyi suyla yarı yarıya yapsın!\" Annen bunu zaten biliyor.",
]
const KAHVALTI: Array = [
	"\"Afiyet olsun!\" dedin. Yukarıdan: \"Buyur oğlum, gel otur! Menemen soğanlı mı soğansız mı sen söyle!\" Sokağın yarısı balkonlara çıktı; tartışma yeniden alevlendi.",
	"\"Afiyet olsun!\" — \"Sağ ol! Bak bu peynir köyden geldi, bu zeytin köyden geldi, bu çay... marketten geldi ama köy çayı gibi.\"",
	"\"Afiyet olsun!\" Amca semaveri gösterdi: \"Hafta sonu kahvaltısı ikiye kadar sürer, sonra öğle yemeği başlar. Arada çay.\"",
]
const KAVGA: Array = [
	["Alt kat: Çamaşırın suyu yine benim çamaşırıma damlıyor!", "Üst kat: Sıkıp astım! Hava nemli, suç havanın!", "Alt kat: Hava da mı senin balkonda oturuyor?"],
	["Üst kat: Sigara dumanı odama giriyor, perdeler sarardı!", "Alt kat: Balkon benim, dumanın gideceği yeri ben mi seçiyorum?", "Üst kat: Rüzgâra söyle o zaman!"],
	["Alt kat: Saksı sulayınca bütün çamur benim minderime!", "Üst kat: Sardunyalar susuz mu kalsın, sen söyle!", "Alt kat: Sardunyaya su, bana çamur, ne güzel adalet!"],
	["Üst kat: Akşam akşam mangal kokusu! Yönetim planında yasak!", "Alt kat: Yönetim planını sen hiç okudun mu ki?", "Üst kat: Okudum, aidatı da ben ödüyorum!"],
	["Alt kat: Halıyı sabahın köründe silkeledin, bütün toz bende!", "Üst kat: Sabah dokuz köründe mi oldu şimdi?", "Alt kat: Benim için öyle!"],
]
const KAVGA_ARA: Array = [
	"\"Komşular, bir dakika!\" Arada durdun, iki balkonu da dinledin. Sonunda alt kat mandal, üst kat da çamaşırı sıkacak. Üst kat ekledi: \"Ama önce o özür dilesin.\" Kimse dilemedi, ama ses kesildi. (Vicdan +1)",
	"Aradan sesini yükselttin: \"Ayıptır, bütün sokak dinliyor!\" İki balkon aynı anda sokağa baktı; gerçekten bütün sokak dinliyordu. Herkes içeri girdi. Yarın devam edecekleri belli. (Vicdan +1)",
	"İkisine de çay ısmarlamayı önerdin, aşağıda, kıraathanede. Üst kat: \"Ben onunla aynı masaya oturmam.\" Alt kat: \"Ben de.\" İkisi de geldi. Konu futbola döndü, barıştılar. (Vicdan +1)",
]
const KAVGA_DINLE: Array = [
	"Bir dakika dinledin. Konu çamaşırdan başladı, 2014'teki asansör aidatına, oradan da kimin oğlunun kimin kızını düğüne çağırmadığına geldi. Karşı apartmanda biri çekirdek çıkardı.",
	"Dinledin. Üçüncü kattan biri araya girdi: \"İkiniz de haklısınız, ben de uyumak istiyorum!\" Kavga üç kişilik oldu.",
]

var w = null
var _mat: StandardMaterial3D = null
var _toz_mat: StandardMaterial3D = null
var _root: Node3D = null
var _merkez: Vector2 = Vector2(1e9, 1e9)
var _bolge: String = "?"
var _t: float = 0.62   # v467: denetim evresi dağıtıldı (12 sistem aynı karede yeniden kurulmasın)
var _an: float = 0.0
var _durum: String = ""
var _kisiler: Array = []                     # {"tur", "d", "kip", "sd", "alt": Vector2 (kaldırımdaki E noktası), "hali": Node3D, "toz": CPUParticles3D, "id": String}
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


# facade_life3d.balcony → (b = buildings3d). ipli = balkonda çamaşır ipi var (kişi konmaz).
static func kaydet(b, s: int, u0: float, u1: float, yb: float, ipli: bool) -> void:
	if not ENABLED:
		return
	var p: Vector3 = b._p(s, (u0 + u1) * 0.5, 0.0, 0.0)
	var tk: Vector2i = Vector2i(int(floor(b._x0 / 6.0)), int(floor(b._z0 / 6.0)))
	if not BALKON.has(tk):
		BALKON[tk] = {}
	(BALKON[tk] as Dictionary)[Vector2i(s, int(round(yb * 10.0)))] = [Vector2(p.x, p.z), s, yb, u1 - u0, float(b._kb), String(Game.region), ipli]


# v361: balkon rezervasyonu. y = döşeme dünya yüksekliği (taban + yb + 0.15; yakin_balkon "y" ile aynı).
static func anahtar(p: Vector2, y: float) -> String:
	return "%d,%d,%d" % [int(round(p.x * 2.0)), int(round(p.y * 2.0)), int(round(y * 2.0))]


static func rezerve(p: Vector2, y: float, sahip: String) -> void:
	if REZERVE_ON:
		REZERVE[anahtar(p, y)] = sahip


static func birak(sahip: String) -> void:
	for k in REZERVE.keys():
		if String(REZERVE[k]) == sahip:
			REZERVE.erase(k)


static func dolu(p: Vector2, y: float, sahip: String) -> bool:
	if not REZERVE_ON:
		return false
	var k: String = anahtar(p, y)
	return REZERVE.has(k) and String(REZERVE[k]) != sahip


# En yakın kayıtlı balkon (yatay uzaklık). Dönüş: {"p": merkez, "dis", "y": döşeme dünya y, "gen", "ipli"} ya da {}.
static func yakin_balkon(p: Vector2, r: float, sahip: String = "") -> Dictionary:
	if not ENABLED:
		return {}
	var en: float = r
	var sonuc: Dictionary = {}
	for ty in range(int(floor((p.y - r) / 6.0)), int(floor((p.y + r) / 6.0)) + 1):
		for tx in range(int(floor((p.x - r) / 6.0)), int(floor((p.x + r) / 6.0)) + 1):
			var k: Vector2i = Vector2i(tx, ty)
			if not BALKON.has(k):
				continue
			for e in (BALKON[k] as Dictionary).values():
				var a: Array = e
				if String(a[5]) != String(Game.region):
					continue
				var d: float = (a[0] as Vector2).distance_to(p)
				if sahip != "" and dolu(a[0], float(a[4]) + float(a[2]) + 0.15, sahip):
					continue                                 # v361: başkası çıkmış
				if d < en:
					en = d
					sonuc = {"p": a[0], "dis": DIS[int(a[1])], "y": float(a[4]) + float(a[2]) + 0.15, "gen": float(a[3]), "ipli": bool(a[6])}
	return sonuc


func setup(world) -> void:
	w = world
	if not ENABLED:
		set_process(false)
		return
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.9
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_toz_mat = StandardMaterial3D.new()
	_toz_mat.vertex_color_use_as_albedo = true
	_toz_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_toz_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_toz_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	_toz_mat.albedo_color = Color(1, 1, 1, 1)
	_rng.seed = 4113


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.inside)


func _kalite() -> int:
	if w.atmo != null and w.atmo.get("quality") != null:
		return clampi(int(w.atmo.quality), 0, 2)
	return 1


func _yagmur() -> bool:
	return w.main.get("weather") != null and bool(w.main.weather.raining)


func _process(delta: float) -> void:
	if w == null or w.main == null or w.city == null:
		return
	_an += delta
	var pm: Vector2 = w.main.player.position / PX
	for k in _kisiler:
		var kd: Dictionary = k
		KR.poz(kd["d"], String(kd["kip"]), _an, float(kd["sd"]))
		if kd.has("hali"):
			_hali_adim(kd, pm)
		for e in kd.get("ekler", []):
			KR.poz(e[0], String(e[1]), _an, float(e[2]))
		if kd.has("bez"):
			var bz: Node3D = kd["bez"]
			if is_instance_valid(bz):
				bz.position = Vector3(kd["bez0"]) + Vector3(kd["bezyon"]) * sin(_an * 3.6 + float(kd["sd"])) * 0.32 + Vector3(0.0, cos(_an * 7.2) * 0.06, 0.0)
		if kd.has("lbl"):
			var lb: Label3D = kd["lbl"]
			var sat: Array = kd["satir"]
			if is_instance_valid(lb):
				var tx: String = String(sat[int((_an + float(kd["sd"])) / 3.4) % sat.size()])
				if lb.text != tx:
					lb.text = tx
	_t -= delta
	if _t > 0.0:
		return
	_t = 1.0
	if Game.region != _bolge:
		_bolge = Game.region
		_merkez = Vector2(1e9, 1e9)
	if _icerde():
		return
	var h: int = int(Game.hour() * 2.0)
	var durum: String = "%d|%d|%s|%d" % [Game.day, h, str(_yagmur()), BALKON.size() / 40]
	if pm.distance_to(_merkez) > YENILE_M or durum != _durum:
		_durum = durum
		_kur(pm)


func _tur_sec(hs: float) -> String:
	var h: float = Game.hour()
	if h >= 9.0 and h < 12.5 and hs < 0.07:
		return "hali"
	var sig: bool = (h >= 7.0 and h < 10.0) or (h >= 13.0 and h < 14.0) or h >= 18.0
	if sig and hs > 0.93:
		return "sigara"
	if h >= 10.0 and h < 21.0 and hs > 0.5 and hs < 0.54:
		return "tel"
	if not EK_TIPLER:
		return ""
	if h >= 10.0 and h < 13.0 and hs >= 0.07 and hs < 0.11:
		return "cam"
	if Game.weekday() >= 5 and h >= 8.5 and h < 11.5 and hs >= 0.11 and hs < 0.19:
		return "kahvalti"
	if h >= 17.0 and h < 20.5 and hs >= 0.2 and hs < 0.24:
		return "kavga"
	return ""


# Üst üste (aynı cephe, aynı sütun) bir kat yukarı/aşağıdaki balkon. Yoksa [].
func _komsu_balkon(tb: Dictionary, ski: Vector2i, a: Array) -> Array:
	for sk2 in tb.keys():
		var k2: Vector2i = sk2
		if k2 == ski or k2.x != ski.x:
			continue
		var a2: Array = tb[sk2]
		var dy: float = absf(float(a2[2]) - float(a[2]))
		if dy < 2.4 or dy > 3.9:
			continue
		if (a2[0] as Vector2).distance_to(a[0] as Vector2) < 1.2:
			return a2
	return []


func _kur(pm: Vector2) -> void:
	_merkez = pm
	if _root != null:
		_root.queue_free()
	_root = Node3D.new()
	_root.name = "BalkonHayat"
	add_child(_root)
	_kisiler.clear()
	birak("bh")
	if _yagmur() or _kalite() == 0:
		return
	var aday: Array = []
	for ty in range(int(floor((pm.y - R_KUR) / 6.0)), int(floor((pm.y + R_KUR) / 6.0)) + 1):
		for tx in range(int(floor((pm.x - R_KUR) / 6.0)), int(floor((pm.x + R_KUR) / 6.0)) + 1):
			var k: Vector2i = Vector2i(tx, ty)
			if not BALKON.has(k):
				continue
			var tb: Dictionary = BALKON[k]
			for sk in tb.keys():
				var a: Array = tb[sk]
				if String(a[5]) != String(Game.region) or bool(a[6]) or float(a[3]) < 1.6:
					continue
				var c: Vector2 = a[0]
				var dd: float = c.distance_to(pm)
				if dd > R_KUR:
					continue
				if dolu(c, float(a[4]) + float(a[2]) + 0.15, "bh"):
					continue                                 # v361: sepetli teyze / hurdacı teyzesi orada
				var ski: Vector2i = sk
				var hs: float = float(w.city._hash(tx * 31 + ski.x * 7 + Game.day * 13, ty * 17 + ski.y * 3 + Game.day))
				var tur: String = _tur_sec(hs)
				if tur == "":
					continue
				var es: Array = []
				if tur == "kavga":
					es = _komsu_balkon(tb, ski, a)
					if es.is_empty():
						continue
				aday.append([dd, a, tur, "%d,%d,%d,%d" % [tx, ty, ski.x, ski.y], es])
	aday.sort_custom(func(x, y) -> bool: return float(x[0]) < float(y[0]))
	var en_cok: int = EN_COK if _kalite() == 1 else EN_COK + 2
	var hali_n: int = 0
	var ek_n: Dictionary = {}
	var dolu_k: Dictionary = {}                  # kavga eşinin balkonu başka kişiye verilmesin
	for e in aday:
		if _kisiler.size() >= en_cok:
			break
		var tur: String = String(e[2])
		if tur == "hali":
			if hali_n >= 2:
				continue
			hali_n += 1
		elif tur == "cam" or tur == "kahvalti" or tur == "kavga":
			if int(ek_n.get(tur, 0)) >= 1:
				continue
			ek_n[tur] = int(ek_n.get(tur, 0)) + 1
		var ab: Array = e[1]
		var anah: String = "%d,%d,%d" % [int((ab[0] as Vector2).x * 4.0), int((ab[0] as Vector2).y * 4.0), int(float(ab[2]) * 10.0)]
		if dolu_k.has(anah):
			continue
		dolu_k[anah] = true
		var es: Array = e[4]
		if not es.is_empty():
			var anah2: String = "%d,%d,%d" % [int((es[0] as Vector2).x * 4.0), int((es[0] as Vector2).y * 4.0), int(float(es[2]) * 10.0)]
			if dolu_k.has(anah2):
				continue
			dolu_k[anah2] = true
			if dolu(es[0], float(es[4]) + float(es[2]) + 0.15, "bh"):
				continue
			rezerve(es[0], float(es[4]) + float(es[2]) + 0.15, "bh")
		rezerve(ab[0], float(ab[4]) + float(ab[2]) + 0.15, "bh")
		_kisi_kur(e[1], tur, String(e[3]), es)


func _kisi_kur(a: Array, tur: String, id: String, es: Array = []) -> void:
	var s: int = int(a[1])
	var di: Vector2 = DIS[s]
	var bo: Vector2 = BOY[s]
	var c: Vector2 = a[0]
	var yb: float = float(a[4]) + float(a[2]) + 0.15
	var modeller: Array = MODEL[tur]
	var hm: int = int(absf(float(hash(id))))
	if tur == "kahvalti":
		_kahvalti_kur(c, di, bo, yb, hm, id)
		return
	var nd: Node3D = KR.yukle(String(modeller[hm % modeller.size()]))
	if nd == null:
		return
	_root.add_child(nd)
	var d: Dictionary = KR.hazirla(nd)
	if d.get("sk") == null:
		nd.queue_free()
		return
	var yan: float = (float(hm % 7) / 7.0 - 0.5) * minf(float(a[3]) - 1.0, 1.2)
	var pp: Vector2 = c + di * (0.62 if tur == "hali" else 0.5) + bo * yan
	nd.position = Vector3(pp.x, yb, pp.y)
	nd.rotation.y = atan2(-di.x, -di.y) + (0.0 if tur == "hali" else (float(hm % 5) - 2.0) * 0.25)
	var alt: Vector2 = c + di * 1.9
	var kip0: String = "tasi" if tur == "hali" else ("tel" if tur == "tel" else "dur")
	if tur == "kavga":
		kip0 = "konus"
	var k: Dictionary = {"tur": tur, "d": d, "kip": kip0,
		"sd": float(hm % 11) * 0.6, "alt": alt, "id": id}
	var di3: Vector3 = Vector3(di.x, 0.0, di.y)
	var x3: Vector3 = Vector3.UP.cross(di3)
	if tur == "cam":
		_cam_kur(nd, k, c, di, bo, yb, hm)
		_kisiler.append(k)
		return
	if tur == "kavga":
		_kavga_kur(k, a, es, di, yb, hm)
		_kisiler.append(k)
		return
	var rail: Vector3 = Vector3(pp.x, yb + 1.0, pp.y) + di3 * 0.42
	if tur == "hali":
		var hn: Node3D = Node3D.new()
		hn.transform = Transform3D(Basis(x3, Vector3.UP, di3), rail)
		var pv: Node3D = Node3D.new()                # salınım ekseni (korkuluk üstü, yerel x)
		hn.add_child(pv)
		pv.add_child(_kilim_mesh(hm))
		_root.add_child(hn)
		k["hali"] = pv
		var tz: CPUParticles3D = _toz(hm)
		tz.position = rail + di3 * 0.15 + Vector3(0.0, -0.6, 0.0)
		_root.add_child(tz)
		k["toz"] = tz
		k["ph"] = float(hm % 13) * 0.4
	elif tur == "sigara":
		var st: SurfaceTool = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var bc: Vector3 = rail + x3 * 0.35 + Vector3(0.0, 0.12, 0.0)
		_kutu(st, bc, Vector3(0.05, 0.08, 0.05), Color(0.55, 0.15, 0.08))          # ince belli bardakta çay
		_kutu(st, bc + Vector3(0.0, -0.05, 0.0), Vector3(0.09, 0.01, 0.09), Color(0.9, 0.9, 0.88))   # tabak
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.mesh = st.commit()
		mi.material_override = _mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = 40.0
		_root.add_child(mi)
		var dm: CPUParticles3D = _duman()
		dm.position = Vector3(pp.x, yb + 1.45, pp.y) + di3 * 0.25 - x3 * 0.2
		_root.add_child(dm)
	_kisiler.append(k)


func _mesh_ekle(st: SurfaceTool, menzil: float) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = menzil
	_root.add_child(mi)
	return mi


# Oturan kişi: kalça noktası `hip`, bakış yönü f (yatay).
func _oturt(ad: String, hip: Vector3, f: Vector2) -> Dictionary:
	var nd: Node3D = KR.yukle(ad)
	if nd == null:
		return {}
	_root.add_child(nd)
	var d: Dictionary = KR.hazirla(nd)
	if d.get("sk") == null:
		nd.queue_free()
		return {}
	var b: Basis = Basis(Vector3.UP, atan2(-f.x, -f.y))
	nd.transform = Transform3D(b, hip - b * Vector3(d["hips0"]))
	return d


# v244 cam silen teyze: taburenin üstünde, cepheye dönük; elindeki gazete kâğıdı camda yana gidip gelir.
func _cam_kur(nd: Node3D, k: Dictionary, c: Vector2, di: Vector2, bo: Vector2, yb: float, hm: int) -> void:
	var pp: Vector2 = c + di * 0.45 + bo * ((float(hm % 5) / 5.0 - 0.4) * 0.5)
	nd.position = Vector3(pp.x, yb + 0.36, pp.y)
	nd.rotation.y = atan2(di.x, di.y)
	k["kip"] = "selam"
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tb: Vector3 = Vector3(pp.x, yb, pp.y)
	_kutu(st, tb + Vector3(0.0, 0.34, 0.0), Vector3(0.36, 0.04, 0.36), Color(0.75, 0.2, 0.15))       # plastik tabure oturağı
	for ix in [-1.0, 1.0]:
		for iz in [-1.0, 1.0]:
			_kutu(st, tb + Vector3(ix * 0.14, 0.16, iz * 0.14), Vector3(0.035, 0.32, 0.035), Color(0.7, 0.18, 0.13))
	_kutu(st, tb + Vector3(bo.x * 0.4, 0.13, bo.y * 0.4), Vector3(0.24, 0.26, 0.24), Color(0.25, 0.45, 0.75))   # kova
	_kutu(st, tb + Vector3(bo.x * 0.4, 0.27, bo.y * 0.4), Vector3(0.2, 0.02, 0.2), Color(0.75, 0.82, 0.85))    # su
	_mesh_ekle(st, 45.0)
	var bst: SurfaceTool = SurfaceTool.new()
	bst.begin(Mesh.PRIMITIVE_TRIANGLES)
	_kutu(bst, Vector3.ZERO, Vector3(0.28, 0.32, 0.015), Color(0.88, 0.87, 0.82))        # gazete kâğıdı
	_kutu(bst, Vector3(0.0, 0.06, 0.009), Vector3(0.22, 0.03, 0.002), Color(0.25, 0.25, 0.25))   # manşet
	var bz: MeshInstance3D = _mesh_ekle(bst, 45.0)
	bz.rotation.y = atan2(di.x, di.y)
	var b0: Vector3 = Vector3(c.x, yb + 2.1, c.y) + Vector3(di.x, 0.0, di.y) * 0.1
	bz.position = b0
	k["bez"] = bz
	k["bez0"] = b0
	k["bezyon"] = Vector3(bo.x, 0.0, bo.y)


# v244 hafta sonu kahvaltısı: balkonda küçük masa, iki kişi karşılıklı; semaver/çaydanlık, peynir-zeytin-domates tabakları.
func _kahvalti_kur(c: Vector2, di: Vector2, bo: Vector2, yb: float, hm: int, id: String) -> void:
	var mk: Vector2 = c + di * 0.55
	var modeller: Array = MODEL["kahvalti"]
	var ekler: Array = []
	var ilk: Dictionary = {}
	for i in 2:
		var sg: float = -1.0 if i == 0 else 1.0
		var sp: Vector2 = mk + bo * (0.58 * sg)
		var d: Dictionary = _oturt(String(modeller[(hm + i * 3) % modeller.size()]), Vector3(sp.x, yb + 0.47, sp.y), -bo * sg)
		if d.is_empty():
			continue
		if ilk.is_empty():
			ilk = d
		else:
			ekler.append([d, "masa", float(i) * 1.7 + 0.5])
	if ilk.is_empty():
		return
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var m3: Vector3 = Vector3(mk.x, yb, mk.y)
	var b3: Vector3 = Vector3(bo.x, 0.0, bo.y)
	var d3: Vector3 = Vector3(di.x, 0.0, di.y)
	var ust: float = 0.7
	var ol: Vector3 = (b3 * 0.5 + d3 * 0.38).abs() + Vector3(0.0, 0.03, 0.0)
	_kutu(st, m3 + Vector3(0.0, ust, 0.0), ol, Color(0.92, 0.92, 0.9))                  # masa örtüsü
	_kutu(st, m3 + Vector3(0.0, ust * 0.5, 0.0), Vector3(0.05, ust, 0.05), Color(0.35, 0.3, 0.25))
	for sg in [-1.0, 1.0]:
		var sp3: Vector3 = m3 + b3 * (0.58 * sg)
		_kutu(st, sp3 + Vector3(0.0, 0.44, 0.0), Vector3(0.38, 0.04, 0.38), Color(0.95, 0.95, 0.95))   # plastik sandalye
		_kutu(st, sp3 + b3 * (0.17 * sg) + Vector3(0.0, 0.66, 0.0), (b3 * 0.04 + d3 * 0.38).abs() + Vector3(0.0, 0.44, 0.0), Color(0.93, 0.93, 0.93))
	var ut: Vector3 = m3 + Vector3(0.0, ust + 0.02, 0.0)
	_kutu(st, ut + d3 * 0.08 + Vector3(0.0, 0.1, 0.0), Vector3(0.13, 0.16, 0.13), Color(0.75, 0.75, 0.78))    # çaydanlık alt
	_kutu(st, ut + d3 * 0.08 + Vector3(0.0, 0.23, 0.0), Vector3(0.09, 0.1, 0.09), Color(0.8, 0.3, 0.2))      # demlik
	var tabak: Array = [Color(0.97, 0.95, 0.85), Color(0.15, 0.15, 0.1), Color(0.85, 0.2, 0.15), Color(0.95, 0.75, 0.2), Color(0.55, 0.3, 0.12)]
	for i in tabak.size():
		var o: Vector3 = b3 * ((float(i) - 2.0) * 0.17) - d3 * 0.12
		_kutu(st, ut + o + Vector3(0.0, 0.01, 0.0), Vector3(0.13, 0.02, 0.13), Color(0.96, 0.96, 0.96))
		_kutu(st, ut + o + Vector3(0.0, 0.035, 0.0), Vector3(0.08, 0.03, 0.08), tabak[i])
	for sg in [-1.0, 1.0]:
		_kutu(st, ut + b3 * (0.32 * sg) + d3 * 0.1 + Vector3(0.0, 0.04, 0.0), Vector3(0.04, 0.07, 0.04), Color(0.6, 0.12, 0.05))   # ince belli
	_mesh_ekle(st, 45.0)
	var k: Dictionary = {"tur": "kahvalti", "d": ilk, "kip": "masa", "sd": float(hm % 11) * 0.6, "alt": c + di * 1.9, "id": id, "ekler": ekler}
	_kisiler.append(k)


# v244 üst-alt kat kavgası: A bu balkonda, B üst üste komşu balkonda; ortada bağrışılan replik (Label3D).
func _kavga_kur(k: Dictionary, a: Array, es: Array, di: Vector2, yb: float, hm: int) -> void:
	var yb2: float = float(es[4]) + float(es[2]) + 0.15
	var c2: Vector2 = es[0]
	var modeller: Array = MODEL["kavga"]
	var nd2: Node3D = KR.yukle(String(modeller[(hm + 2) % modeller.size()]))
	if nd2 != null:
		_root.add_child(nd2)
		var d2: Dictionary = KR.hazirla(nd2)
		if d2.get("sk") == null:
			nd2.queue_free()
		else:
			var p2: Vector2 = c2 + di * 0.62
			nd2.position = Vector3(p2.x, yb2, p2.y)
			nd2.rotation.y = atan2(-di.x, -di.y)
			k["ekler"] = [[d2, "konus", float(hm % 7) + 1.3]]
	var lb: Label3D = Label3D.new()
	lb.font = FONT
	lb.font_size = 44
	lb.pixel_size = 0.006
	lb.outline_size = 10
	lb.modulate = Color(1.0, 0.95, 0.8)
	lb.outline_modulate = Color(0.1, 0.05, 0.05, 0.9)
	lb.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lb.no_depth_test = false
	lb.width = 520.0
	lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lb.visibility_range_end = 42.0
	var ca: Vector2 = a[0]
	var orta: Vector2 = (ca + c2) * 0.5 + di * 1.5
	lb.position = Vector3(orta.x, maxf(yb, yb2) + 2.1, orta.y)
	_root.add_child(lb)
	k["lbl"] = lb
	k["satir"] = KAVGA[hm % KAVGA.size()]


func _kutu(st: SurfaceTool, c: Vector3, s: Vector3, col: Color) -> void:
	VM.box(st, c, s, col)


# Kilim: korkuluk üstünden (y 0) aşağı sarkan 1.0 × 1.3 m, üç renk bant + saçak; yerel x boyunca, -y aşağı, +z dışarı.
func _kilim_mesh(hm: int) -> MeshInstance3D:
	var pal: Array = KILIM[hm % KILIM.size()]
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var bant: Array = [[0.0, 0.18, 2], [0.18, 0.3, 1], [0.3, 1.0, 0], [1.0, 1.12, 1], [1.12, 1.3, 2]]
	for bb in bant:
		var y0: float = -float(bb[0])
		var y1: float = -float(bb[1])
		_q(st, Vector3(-0.5, y0, 0.0), Vector3(0.5, y0, 0.0), Vector3(0.5, y1, 0.0), Vector3(-0.5, y1, 0.0), pal[int(bb[2])])
	# ortada göbek (baklava)
	var g: Color = pal[1]
	_q(st, Vector3(0.0, -0.4, 0.005), Vector3(0.22, -0.65, 0.005), Vector3(0.0, -0.9, 0.005), Vector3(-0.22, -0.65, 0.005), g)
	# saçak
	for i in 9:
		var x: float = -0.44 + float(i) * 0.11
		_q(st, Vector3(x - 0.012, -1.3, 0.0), Vector3(x + 0.012, -1.3, 0.0), Vector3(x + 0.012, -1.4, 0.0), Vector3(x - 0.012, -1.4, 0.0), Color(0.92, 0.88, 0.78))
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = Vector3(0.0, 0.0, 0.06)
	return mi


func _q(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color) -> void:
	for v in [a, b, c, a, c, d]:
		st.set_color(col)
		st.set_normal(Vector3(0, 0, 1))
		st.add_vertex(v)


func _parcacik(adet: int, omur: float, boy: float, renk: Color) -> CPUParticles3D:
	var p: CPUParticles3D = CPUParticles3D.new()
	p.amount = adet
	p.lifetime = omur
	var qm: QuadMesh = QuadMesh.new()
	qm.size = Vector2(boy, boy)
	qm.material = _toz_mat
	p.mesh = qm
	p.color = renk
	var cr: Curve = Curve.new()
	cr.add_point(Vector2(0.0, 0.4))
	cr.add_point(Vector2(1.0, 1.6))
	p.scale_amount_curve = cr
	var gr: Gradient = Gradient.new()
	gr.set_color(0, Color(1, 1, 1, 0.9))
	gr.set_color(1, Color(1, 1, 1, 0.0))
	p.color_ramp = gr
	p.local_coords = false
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.visibility_range_end = 60.0
	return p


func _toz(hm: int) -> CPUParticles3D:
	var p: CPUParticles3D = _parcacik(18, 2.6, 0.45, Color(0.78, 0.72, 0.6, 0.55))
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(0.45, 0.5, 0.1)
	p.direction = Vector3(0.0, -0.3, 0.0)
	p.spread = 60.0
	p.initial_velocity_min = 0.2
	p.initial_velocity_max = 0.6
	p.gravity = Vector3(0.0, -0.35, 0.0)
	p.emitting = false
	p.randomness = 0.5 + float(hm % 3) * 0.1
	return p


func _duman() -> CPUParticles3D:
	var p: CPUParticles3D = _parcacik(10, 3.0, 0.18, Color(0.82, 0.82, 0.82, 0.35))
	p.direction = Vector3(0.0, 1.0, 0.0)
	p.spread = 12.0
	p.initial_velocity_min = 0.12
	p.initial_velocity_max = 0.25
	p.gravity = Vector3(0.05, 0.04, 0.0)
	return p


# Halı silkeleme: ~3.2 sn'lik döngünün ilk 1.1 sn'sinde üç hızlı hamle; hamlede toz çıkar.
func _hali_adim(k: Dictionary, pm: Vector2) -> void:
	var hn: Node3D = k["hali"]
	if not is_instance_valid(hn):
		return
	var tt: float = fmod(_an + float(k["ph"]), 3.2)
	var hamle: bool = tt < 1.1
	var a: float = 0.15
	if hamle:
		a = 0.25 + 0.45 * absf(sin(tt * 8.5))
	hn.rotation.x = -a                               # alt kenar dışarı savrulur
	var tz: CPUParticles3D = k["toz"]
	if is_instance_valid(tz) and tz.emitting != hamle:
		tz.emitting = hamle
	k["kip"] = "it" if hamle else "tasi"
	if hamle and pm.distance_to(Vector2(k["alt"])) < 1.6 and int(Game.flags.get("balkon_toz", -1)) != Game.day:
		Game.flags["balkon_toz"] = Game.day
		Game.flags.erase("uniforma_temiz")
		var ul = w.get("uniforma_leke")      # v307 omuzlarda görünür gri toz
		if ul != null:
			ul.lekele("toz")
		Game.toast.emit("Tepene halı tozu yağdı! Üniformanın omuzları gri; yukarıdan \"Aaa, kusura bakma yavrum!\" sesi. Teyze haklı olarak kusura bakılmasını istemiyor. (Üniforma kirlendi)")


# ---------- etkileşim ----------
func _yakin() -> Dictionary:
	if not ENABLED or w == null or w.main == null or bool(w.main.car.driving) or _icerde():
		return {}
	var pm: Vector2 = w.main.player.position / PX
	for k in _kisiler:
		var kd: Dictionary = k
		if (kd["alt"] as Vector2).distance_to(pm) < 2.2:
			return kd
	return {}


func hud_prompt() -> Dictionary:
	var k: Dictionary = _yakin()
	if k.is_empty():
		return {}
	var ad: Dictionary = {"hali": ["Balkonda halı silkeleyen teyze", "E: uyar · tutanak · seslen"],
		"sigara": ["Balkonda çay-sigara molası", "E: selam ver · izmarit uyarısı"],
		"tel": ["Balkonda telefonla konuşan", "E: kulak misafiri ol"],
		"cam": ["Taburenin üstünde cam silen teyze", "E: dikkat uyarısı · seslen"],
		"kahvalti": ["Balkonda hafta sonu kahvaltısı", "E: afiyet olsun"],
		"kavga": ["Üst-alt kat balkon kavgası", "E: arabulucu ol · gürültü tutanağı · dinle"]}
	var e: Array = ad[String(k["tur"])]
	return {"prompt": String(e[0]), "prompt_sub": String(e[1]), "prompt_key": "E"}


func key_e() -> bool:
	var k: Dictionary = _yakin()
	if k.is_empty():
		return false
	var tur: String = String(k["tur"])
	var ops: Array = []
	var bas: String = ""
	match tur:
		"hali":
			bas = "Üçüncü katta bir kilim havada dans ediyor; her hamlede aşağıya ince bir toz bulutu iniyor."
			if int(Game.flags.get("balkon_uyar", -1)) != Game.day:
				ops.append({"t": "Uyar: \"Balkondan halı silkelemek yasak!\"", "cb": _hali_uyar})
				ops.append({"t": "Tutanak (balkondan toz/çöp atma)", "cb": _hali_tutanak})
			ops.append({"t": "Yukarı seslen (selam)", "cb": _hali_seslen})
		"sigara":
			bas = "Balkonda bir amca, elinde ince belli bardak, ağzında sigara; sokağı yukarıdan denetliyor."
			ops.append({"t": "Selam ver", "cb": _sigara})
			ops.append({"t": "İzmarit uyarısı yap", "cb": _izmarit})
		"cam":
			bas = "Balkonda, kırmızı plastik taburenin üstünde bir teyze; elinde buruşuk gazete, cama sirkeli su sıkıyor. Bir ayağı parmak ucunda."
			if int(Game.flags.get("balkon_cam", -1)) != Game.day:
				ops.append({"t": "Uyar: \"Teyze, dikkat edin, düşeceksiniz!\"", "cb": _cam_uyar})
			ops.append({"t": "Seslen: \"Kolay gelsin!\"", "cb": _cam_seslen})
		"kahvalti":
			bas = "Hafta sonu kahvaltısı balkona taşınmış: semaver tütüyor, tabaklar masaya sığmamış, biri sandalyeye taşmış."
			ops.append({"t": "\"Afiyet olsun!\"", "cb": _kahvalti})
		"kavga":
			bas = "Üst ve alt kat balkonlarından iki komşu birbirine bağırıyor. Karşı apartmanlardan perdeler aralanmış."
			if int(Game.flags.get("balkon_kavga", -1)) != Game.day:
				ops.append({"t": "Arabulucu ol (10 dk)", "cb": _kavga_ara.bind(k)})
				if BHZ.ENABLED:
					ops.append({"t": "Alt katın tarafını tut", "cb": _kavga_taraf.bind(k, "alt")})
					ops.append({"t": "Üst katın tarafını tut", "cb": _kavga_taraf.bind(k, "ust")})
				ops.append({"t": "Gürültü tutanağı tut", "cb": _kavga_tutanak.bind(k)})
			ops.append({"t": "Dinle (1 dk)", "cb": _kavga_dinle})
		_:
			bas = "Yukarıdan, bütün sokağın duyacağı sesle bir telefon konuşması geliyor."
			ops.append({"t": "Kulak misafiri ol (1 dk)", "cb": _tel})
	w.main.menu.open(bas, ops)
	return true


func _hali_uyar() -> void:
	Game.flags["balkon_uyar"] = Game.day
	Game.advance_minutes(3)
	Game.amir += 1
	Game.stats_changed.emit()
	Game.toast.emit(String(HALI_UYAR[_rng.randi() % HALI_UYAR.size()]) + " (Amir +1)")


func _hali_tutanak() -> void:
	Game.flags["balkon_uyar"] = Game.day
	Game.advance_minutes(8)
	Game.stat("denetim")
	Game.stat("ceza")
	Game.amir += 1
	Game.vicdan -= 1
	Game.stats_changed.emit()
	Game.toast.emit("Kapıcıyı çağırttın, teyze aşağı indi, kimlik getirdi, tutanak imzalandı. Teyze imzanın altına \"Kırk yıllık halı\" yazdı. Apartman bir hafta seninle konuşmayacak. (Amir +1, Vicdan −1)")


func _hali_seslen() -> void:
	Game.advance_minutes(2)
	Game.toast.emit(String(HALI_SESLEN[_rng.randi() % HALI_SESLEN.size()]))


func _sigara() -> void:
	Game.advance_minutes(2)
	Game.toast.emit(String(SIGARA[_rng.randi() % SIGARA.size()]))


func _izmarit() -> void:
	Game.advance_minutes(2)
	Game.toast.emit(IZMARIT)


func _tel() -> void:
	Game.advance_minutes(1)
	Game.toast.emit(String(TEL[_rng.randi() % TEL.size()]))


func _cam_uyar() -> void:
	Game.flags["balkon_cam"] = Game.day
	Game.advance_minutes(2)
	Game.vicdan += 1
	Game.stats_changed.emit()
	Game.toast.emit(String(CAM[_rng.randi() % CAM.size()]) + " (Vicdan +1)")


func _cam_seslen() -> void:
	Game.advance_minutes(1)
	Game.toast.emit(String(CAM_SESLEN[_rng.randi() % CAM_SESLEN.size()]))


func _kahvalti() -> void:
	Game.advance_minutes(2)
	var tx: String = String(KAHVALTI[_rng.randi() % KAHVALTI.size()])
	if int(Game.flags.get("balkon_simit", -1)) != Game.day:
		Game.flags["balkon_simit"] = Game.day
		Game.eat(0, 8)
		tx += " İpe bağlı bir sepet indi: içinde sıcak bir simit ve peynir. Reddetmek ayıp olurdu. (Enerji +8)"
	Game.toast.emit(tx)


func _kavga_konu(k: Dictionary) -> int:
	return maxi(0, KAVGA.find(k.get("satir", [])))


func _kavga_ara(k: Dictionary) -> void:
	BHZ.kaydet(k["alt"], "ara", _kavga_konu(k))
	Game.flags["balkon_kavga"] = Game.day
	Game.advance_minutes(10)
	Game.vicdan += 1
	Game.stats_changed.emit()
	Game.toast.emit(String(KAVGA_ARA[_rng.randi() % KAVGA_ARA.size()]))


# v318: taraf tut — kazanan kat sevinir, öbürü küser; sonraki günlerde balkon_hafiza3d hatırlatır.
func _kavga_taraf(k: Dictionary, taraf: String) -> void:
	BHZ.kaydet(k["alt"], taraf, _kavga_konu(k))
	Game.flags["balkon_kavga"] = Game.day
	Game.advance_minutes(3)
	Game.stat("balkon_taraf")
	var kaz: String = "Alt kat" if taraf == "alt" else "Üst kat"
	var kay: String = "Üst kat" if taraf == "alt" else "Alt kat"
	Game.toast.emit("\"%s haklı!\" dedin, kaldırımdan. %s zafer edasıyla kollarını kavuşturdu; %s \"Sen kimin zabıtasısın?\" diye bağırıp kapıyı çarptı. Karşı apartmanda biri not aldı. Mahalle bunu unutmaz." % [kaz, kaz, kay])


func _kavga_tutanak(k: Dictionary) -> void:
	BHZ.kaydet(k["alt"], "tutanak", _kavga_konu(k))
	Game.flags["balkon_kavga"] = Game.day
	Game.advance_minutes(6)
	Game.stat("denetim")
	Game.amir += 1
	Game.vicdan -= 1
	Game.stats_changed.emit()
	Game.toast.emit("\"Gürültü kirliliği, tutanak tutuyorum!\" İki balkon birden sustu, sonra ikisi birden sana döndü: \"Sana ne?\" Kavga artık üç kişilik ve sen kaybediyorsun. Yine de tutanak imzalandı. (Amir +1, Vicdan −1)")


func _kavga_dinle() -> void:
	Game.advance_minutes(1)
	Game.toast.emit(String(KAVGA_DINLE[_rng.randi() % KAVGA_DINLE.size()]))
