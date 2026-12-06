extends Node
# v363 D8b/D9c/D11+ kalan "lekenin / temiz üniformanın amir-esnaf tepkisine bağlanması":
#  Üniformanın o günkü hâli artık ölçüleri etkiler. Kaynak bayraklar (hepsi "o gün" değeri taşır):
#    uniforma_leke (uniforma_leke3d: güvercin pisliği / halı tozu), uniforma_temiz (çamaşırhane yıkat-ütület),
#    uniforma_paca (terzide paça), hamam_temiz (hamamda kese), kina_el (kına gecesi; ertesi gün de).
#  * Görev anı: o gün bir denetim / uyarı / ceza / tutanak yaptığında (Game.day_stats artınca) ~2,5 sn sonra muhatabın
#    lafı gelir (her tür günde bir kez):
#      - lekeliysen: "Önce omzunu sil, sonra bana ceza yaz!" → Esnaf −1. Lekeyle ikinci kez iş yaparsan biri fotoğraf
#        çekip mahalle grubuna atar, Amir Rıza telsizden söylenir → Amir −1.
#      - temiz/ütülü, paçalı ya da hamamdan çıkmışsan (en az biri): esnaf saygıyla karşılar → Esnaf +1; üçü birden
#        ("takım elbise") ise ek olarak Amir telsizden övgü → Amir +1.
#      - kınalı elle (lekesiz) iş yaparsan: esnaf gülüp yumuşar, ölçü değişmez, yalnız laf.
#  * Gün sonu 17.00: hâlâ lekeliysen Amir telsizden "akşam toplantısına öyle gelme" (Amir −1); üçü birden temizse
#    "yarın başkan yardımcısıyla fotoğraf, seni öne koyuyorum" (Amir +1). Günde bir.
# Bağlar: world3d.gd (uniforma_leke'nin hemen ardından tek satır). Görsel yok; yalnız toast + ölçü.
# KAPATMA: ENABLED = false. Yalnız gün sonu telsizi: GUN_SONU = false.

const ENABLED: bool = true
const GUN_SONU: bool = true
const GECIKME: float = 2.5
const IS_ANAHTAR: Array = ["denetim", "uyari", "ceza", "tutanak"]

const LEKE_ESNAF: Array = [
	"Esnaf cezayı aldı, sonra omzunu gösterdi: \"Önce omzunu sil abi, sonra bana ceza yaz. Kuş bile seni denetlemiş.\" Kahvedekiler güldü. (Esnaf −1)",
	"\"Tutanağı yazarken bir de aynaya bak zabıta bey!\" Arkadan biri: \"Kısmet açılır diyorlar, cezayı da kısmetten öde!\" (Esnaf −1)",
	"Tezgâhın sahibi kâğıdı imzaladı, sonra peçete uzattı: \"Al, omzuna. Biz kurallara uyuyoruz, sen de temizliğe uy.\" (Esnaf −1)",
]
const LEKE_TOZ_ESNAF: Array = [
	"Esnaf kaşını kaldırdı: \"Üstün başın toz içinde, benim tezgâhıma pis diyorsun. Halı mı silkeledin abi?\" (Esnaf −1)",
	"\"Kaldırım işgali diyorsun, omzunda da kaldırım var!\" Gri tozu gösterip güldü. (Esnaf −1)",
]
const LEKE_AMIR: Array = [
	"Telsiz cızırdadı. Amir Rıza: \"Mahalle grubuna fotoğrafın düşmüş: 'Lekeli zabıta ceza yazıyor.' Altına kırk tane gülen surat. Çeşmeye uğra evladım.\" (Amir −1)",
	"Telsiz — Amir Rıza: \"Belediyenin sayfasına yorum gelmiş: 'Önce kendi üniformanızı temizleyin.' Hangi üniforma, tahmin et. Temizlen, öyle dolaş.\" (Amir −1)",
]
const TEMIZ_ESNAF: Array = [
	"Esnaf seni baştan aşağı süzdü: \"Ütü çizgisine bak... Tamam abi, tamam, kaldırıyorum tezgâhı. Bu kadar düzgün adamla tartışılmaz.\" (Esnaf +1)",
	"\"Maşallah, bugün başkan mı geliyor? Pırıl pırılsın.\" Tezgâh kendiliğinden yarım metre geri çekildi. (Esnaf +1)",
	"Esnaf: \"Bak bu zabıta adam gibi giyinmiş. Kızma ama haklısın.\" Yan dükkândan biri onayladı. (Esnaf +1)",
]
const HAMAM_ESNAF: Array = [
	"Esnaf burnunu çekti: \"Hamamdan mı geldin abi? Mis gibi kokuyorsun. Sana itiraz edemem, sabun kokan adama itiraz edilmez.\" (Esnaf +1)",
]
const TAKIM_AMIR: Array = [
	"Telsiz — Amir Rıza: \"Esnaftan telefon geldi, 'bu zabıta takım elbise gibi' diyorlar. Şikâyet değil, övgü. İlk defa. Devam.\" (Amir +1)",
]
const KINA_ESNAF: Array = [
	"Esnaf avucundaki kınayı görünce kahkahayı bastı: \"Kınalı elle ceza mı yazılır abi! Hayırlı olsun, kimin düğünüydü?\" Kâğıdı gülerek imzaladı.",
	"\"Abi elin turuncu... Gelin sen misin?\" Kahve ahalisi bir dakika denetimi unuttu, düğün konuştu.",
]
const AKSAM_LEKE: Array = [
	"Telsiz — Amir Rıza: \"Akşam toplantısına o omuzla gelme. Müdür bey 'kurum imajı' diye yarım saat konuşur, ben dinlemek zorunda kalırım.\" (Amir −1)",
	"Telsiz — Amir Rıza: \"Bütün gün omzunda o lekeyle dolaşmışsın, üç kişi aradı. Yarın temiz gel.\" (Amir −1)",
]
const AKSAM_TAKIM: Array = [
	"Telsiz — Amir Rıza: \"Yarın başkan yardımcısıyla fotoğraf çekilecek. Seni öne koyuyorum; ütülü, paçalı, hamam kokulu tek personel sensin.\" (Amir +1)",
]

var w = null
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _gun: int = -1
var _son_n: int = 0
var _t: float = 0.0
var _bekleyen: Array = []          # [[kalan sn, metin, esnaf farkı, amir farkı], ...]
var _leke_is: int = 0              # bugün lekeyle yapılan iş sayısı


func setup(world) -> void:
	w = world
	_rng.randomize()
	set_process(ENABLED)


func _bugun(anahtar: String) -> bool:
	return int(Game.flags.get(anahtar, -99)) == int(Game.day)


func _is_sayisi() -> int:
	var n: int = 0
	for k in IS_ANAHTAR:
		n += int(Game.day_stats.get(String(k), 0))
	return n


# Bir tepki türü bugün kullanıldı mı? Kullanılmadıysa işaretler ve true döner.
func _bir_kez(tur: String) -> bool:
	var k: String = "uni_tepki_" + tur
	if int(Game.flags.get(k, -99)) == int(Game.day):
		return false
	Game.flags[k] = int(Game.day)
	return true


func _sec(l: Array) -> String:
	return String(l[_rng.randi() % l.size()])


func _process(delta: float) -> void:
	if not ENABLED or w == null:
		return
	# bekleyen laflar (görev toastının üstüne binmesin diye gecikmeli)
	var i: int = _bekleyen.size() - 1
	while i >= 0:
		var b: Array = _bekleyen[i]
		b[0] = float(b[0]) - delta
		if float(b[0]) <= 0.0:
			_bekleyen.remove_at(i)
			_uygula(String(b[1]), int(b[2]), int(b[3]))
		i -= 1
	_t -= delta
	if _t > 0.0:
		return
	_t = 1.0
	var n: int = _is_sayisi()
	if _gun != int(Game.day):
		_gun = int(Game.day)
		_son_n = n
		_leke_is = 0
		return
	if n > _son_n:
		_son_n = n
		_is_yapildi()
	elif n < _son_n:
		_son_n = n
	if GUN_SONU and Game.hour() >= 17.0 and Game.hour() < 17.5:
		_gun_sonu()


func _is_yapildi() -> void:
	var lekeli: bool = w.uniforma_leke != null and bool(w.uniforma_leke.lekeli())
	if lekeli:
		_leke_is += 1
		if _leke_is == 1 and _bir_kez("leke"):
			var toz: bool = String(w.uniforma_leke.tur()) == "toz"
			_ekle(_sec(LEKE_TOZ_ESNAF if toz else LEKE_ESNAF), -1, 0, GECIKME)
		elif _leke_is == 2 and _bir_kez("leke_amir"):
			_ekle(_sec(LEKE_AMIR), 0, -1, GECIKME + 6.0)
		return
	var temiz: bool = _bugun("uniforma_temiz")
	var paca: bool = _bugun("uniforma_paca")
	var hamam: bool = _bugun("hamam_temiz")
	var puan: int = int(temiz) + int(paca) + int(hamam)
	if puan > 0 and _bir_kez("temiz"):
		var l: Array = HAMAM_ESNAF if (hamam and not temiz and not paca) else TEMIZ_ESNAF
		_ekle(_sec(l), 1, 0, GECIKME)
		if puan >= 3 and _bir_kez("takim"):
			_ekle(_sec(TAKIM_AMIR), 0, 1, GECIKME + 8.0)
		return
	var kinali: bool = int(Game.flags.get("kina_el", -99)) >= int(Game.day) - 1
	if kinali and _bir_kez("kina"):
		_ekle(_sec(KINA_ESNAF), 0, 0, GECIKME)


func _gun_sonu() -> void:
	var lekeli: bool = w.uniforma_leke != null and bool(w.uniforma_leke.lekeli())
	if lekeli:
		if _bir_kez("aksam"):
			_ekle(_sec(AKSAM_LEKE), 0, -1, 0.5)
		return
	if _bugun("uniforma_temiz") and _bugun("uniforma_paca") and _bugun("hamam_temiz") and _bir_kez("aksam"):
		_ekle(_sec(AKSAM_TAKIM), 0, 1, 0.5)


func _ekle(metin: String, esnaf_f: int, amir_f: int, sn: float) -> void:
	_bekleyen.append([sn, metin, esnaf_f, amir_f])


func _uygula(metin: String, esnaf_f: int, amir_f: int) -> void:
	if esnaf_f != 0:
		Game.esnaf += esnaf_f
	if amir_f != 0:
		Game.amir += amir_f
	if esnaf_f != 0 or amir_f != 0:
		Game.stats_changed.emit()
	Game.toast.emit(metin)
