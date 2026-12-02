extends RefCounted
# v133 F1b-2c: Toplu taşıma içindeki şoför ve yolcular iskeletli karakter modeliyle (karakter fabrikası).
# Kullanan: world3d/dolmus_ici3d.gd, world3d/otobus_ici3d.gd, world3d/metrobus_ici3d.gd. Her iç mekân bir örnek tutar:
#   var ay = AY.new()            → _build içinde: ay.sofor(...), ay.oturt(...), ay.ayakta(...) (false/null dönerse eski kutu kişi çizilir)
#   ay.guncelle(_t)              → _process içinde, iç mekân görünürken her kare.
# Oturanlar "koltuk" kipinde (kucakta el, telefon, gazete, uyuklama, cama bakma), ayaktakiler "tutun" (kayışa uzanır),
# şoför "sur" (direksiyon, d["dir"]). Ayaktakilerin fren/viraj sallanması iç mekânın kendi tutucu düğümünde kalır.
# KAPATMA: ENABLED = false → araç içleri eskisi gibi kutu kişilerle çizilir.

const ENABLED: bool = true
const KR = preload("res://world3d/karakter3d.gd")
const EN_COK: int = 48                       # bir araç içinde en fazla model (gerisi kutu kişi)
const OTURAN: Array = ["yaya_teyze_1", "yaya_amca_1", "yaya_genc_2", "yaya_hoduk_2", "yaya_asosyal_1", "yaya_teyze_2",
	"ogrenci", "yaya_esnaf_1", "yaya_genc_3", "yaya_amca_3", "yaya_teyze_3", "yaya_hoduk_1", "yaya_asosyal_3", "yaya_genc_1",
	"bakkal", "yaya_amca_2", "yaya_esnaf_2", "teyze", "yaya_hoduk_3", "yaya_asosyal_2"]
const AYAKTA: Array = ["yaya_genc_1", "yaya_hoduk_1", "yaya_asosyal_2", "yaya_teyze_2", "yaya_esnaf_3", "yaya_genc_2",
	"ogrenci", "yaya_hoduk_3", "yaya_asosyal_1", "yaya_teyze_1", "yaya_genc_3", "yaya_esnaf_1", "yaya_amca_3", "yaya_afacan_3"]
const ELLER: Array = ["", "telefon", "cam", "uyu", "telefon", "", "gazete", "telefon", "uyu", "cam"]

var en_cok: int = EN_COK                     # v134: büyük salonlar (vapur) daha fazla model ister
var _liste: Array = []                       # [durum sözlüğü, kip, tohum]
var _bozuk: Dictionary = {}


static func acik() -> bool:
	return ENABLED and KR.ENABLED


func _yerlestir(parent: Node3D, ad: String) -> Dictionary:
	if not acik() or _liste.size() >= en_cok or _bozuk.has(ad) or parent == null:
		return {}
	var n: Node3D = KR.yukle(ad)
	if n == null:
		_bozuk[ad] = true
		return {}
	parent.add_child(n)
	var d: Dictionary = KR.hazirla(n)
	if d.get("sk") == null:
		n.queue_free()
		_bozuk[ad] = true
		return {}
	return d


# Kalça kemiği hips (parent uzayı) noktasına gelsin; yaw: 0 = −Z'ye (araç önüne) bakar.
func _kalca_yeri(d: Dictionary, hips: Vector3, yaw: float) -> void:
	var b: Basis = Basis(Vector3.UP, yaw)
	var h0: Vector3 = d["hips0"]
	(d["n"] as Node3D).transform = Transform3D(b, hips - b * h0)


# Şoför: direksiyonda. Dönen sözlüğe her kare d["dir"] (-1..1) ve d["bas_y"] yazılabilir. Boşsa kutu şoför çiz.
func sofor(parent: Node3D, ad: String, hips: Vector3, sd: float = 1.3) -> Dictionary:
	var d: Dictionary = _yerlestir(parent, ad)
	if d.is_empty():
		return {}
	_kalca_yeri(d, hips, 0.0)
	KR.poz(d, "sur", 0.0, sd)
	_liste.append([d, "sur", sd])
	return d


# Koltukta oturan yolcu. i: koltuk sırası (tarif ve el hareketi bundan seçilir), cam: pencere hangi yanda (+1 sağ, −1 sol).
# v134: ad_zorla / el_zorla boş değilse tarif ve el hareketi onlardan (vapurda çaylı amca, başörtülü teyze).
func oturt(parent: Node3D, i: int, hips: Vector3, yaw: float, cam: float = 1.0, ad_zorla: String = "", el_zorla: String = "") -> bool:
	var ad: String = ad_zorla if ad_zorla != "" else String(OTURAN[absi(i * 7 + 3) % OTURAN.size()])
	var d: Dictionary = _yerlestir(parent, ad)
	if d.is_empty():
		return false
	_kalca_yeri(d, hips, yaw)
	var el: String = el_zorla if el_zorla != "" else String(ELLER[absi(i * 5 + 1) % ELLER.size()])
	if el == "-":
		el = ""
	d["el"] = el
	if el == "cam":
		# pencere tarafına dön (arkaya bakan koltukta yön ters)
		d["bas_y"] = -0.75 * cam * (1.0 if absf(yaw) < 1.0 else -1.0)
	var sd: float = float(absi(i * 37 + 11) % 97) * 0.37
	KR.poz(d, "koltuk", 0.0, sd)
	_liste.append([d, "koltuk", sd])
	return true


# Ayakta tutunan yolcu: model ayak tabanı tutucunun kökünde, −Z'ye bakar. kol: üst kol açısı (tavan alçaksa küçük).
func ayakta(tutucu: Node3D, i: int, kol: float = 2.4) -> bool:
	var ad: String = String(AYAKTA[absi(i * 5 + 2) % AYAKTA.size()])
	var d: Dictionary = _yerlestir(tutucu, ad)
	if d.is_empty():
		return false
	(d["n"] as Node3D).transform = Transform3D.IDENTITY
	d["kol"] = kol
	var sd: float = float(absi(i * 53 + 7) % 97) * 0.37
	KR.poz(d, "tutun", 0.0, sd)
	_liste.append([d, "tutun", sd])
	return true


# v141 F1b-2g: son eklenen modelin kaydı [durum, kip, tohum] (kip sonradan değiştirilebilir: "tutun" ↔ "yuru").
func son_kayit() -> Array:
	return _liste.back() if not _liste.is_empty() else []


# v136: belirli tarif + kip ile ayakta kişi (vapur çaycısı "tepsi", ocakçı "dur"); ayak tabanı tutucunun kökünde.
func kisi(tutucu: Node3D, ad: String, kip: String, sd: float = 0.7) -> Dictionary:
	var d: Dictionary = _yerlestir(tutucu, ad)
	if d.is_empty():
		return {}
	(d["n"] as Node3D).transform = Transform3D.IDENTITY
	KR.poz(d, kip, 0.0, sd)
	_liste.append([d, kip, sd])
	return d


# Her kare (iç mekân görünürken). Görünmeyen tutucudaki modeller atlanır.
func guncelle(t: float) -> void:
	for e in _liste:
		var d: Dictionary = e[0]
		var n: Node3D = d["n"]
		if not n.is_visible_in_tree():
			continue
		KR.poz(d, String(e[1]), t, float(e[2]))
