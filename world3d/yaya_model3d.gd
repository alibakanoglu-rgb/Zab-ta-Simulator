extends Node3D
# v129 F1b: Yakındaki yayalar iskeletli karakter modeliyle çizilir (karakter fabrikası, data/karakterler.json "yayalar").
# world3d._update_npcs her kare: basla() → yaya başına ciz(...) (true dönerse MultiMesh örneği gizlenir) → bitir().
# v130: aynı sınıf pazar kalabalığı (world3d/pazar3d.gd) ve simit arabası satıcısı (world/simit_arabasi.gd) için de örneklenir.
# Uzakta eski MultiMesh kutu gövde kalır. Modeller tarif başına havuzda tutulur; yeniden örneklenmez, gizlenip
# başka yayaya verilir. Yürüme adımı yayanın hızına göre (kişi başına biriken faz) ilerler.
# KAPATMA: ENABLED = false → hiçbir yaya modeli yüklenmez, yayalar eskisi gibi MultiMesh ile çizilir.

const ENABLED: bool = true
const KR = preload("res://world3d/karakter3d.gd")
const MESAFE: float = 30.0          # bu kadar yakındaki yayalar modelle
const BIRAK: float = 36.0           # model bu mesafeden sonra bırakılır (titreşmesin diye pay)
const EN_COK: int = 40
const PX_PER_M: float = 8.0
const YURU_HIZ: float = 1.45        # m/sn: karakter3d "yuru" döngüsünün doğal hızı
# people_types.gd varyant sırası → tarif adları
const TARIFLER: Array = [
	["yaya_hoduk_1", "yaya_hoduk_2", "yaya_hoduk_3"],
	["yaya_afacan_1", "yaya_afacan_2", "yaya_afacan_3"],
	["yaya_teyze_1", "yaya_teyze_2", "yaya_teyze_3"],
	["yaya_amca_1", "yaya_amca_2", "yaya_amca_3"],
	["yaya_genc_1", "yaya_genc_2", "yaya_genc_3"],
	["yaya_turist_1", "yaya_turist_2"],
	["yaya_asosyal_1", "yaya_asosyal_2", "yaya_asosyal_3"],
	["yaya_esnaf_1", "yaya_esnaf_2", "yaya_esnaf_3"],
	["simitci"],
	["simitci_araba"],                  # 9: simit arabası iten satıcı (world/simit_arabasi.gd)
]

var _atanan: Dictionary = {}        # yaya sırası → {"ad", "d" (karakter3d durumu), "k" (son kare), "t" (adım fazı), "sd"}
var _havuz: Dictionary = {}         # tarif adı → boşta duran durum sözlükleri
var _bozuk: Dictionary = {}         # yüklenemeyen tarifler (bir daha denenmez)
var _kare: int = 0
var _dt: float = 0.016


func basla(delta: float) -> void:
	_kare += 1
	_dt = minf(delta, 0.1)


# Yaya i modelle çizildiyse true. vt: people_types varyantı, w: dünya konumu (m), yaw: bakış, v: hız (px/sn).
# yuru_kip / dur_kip: karakter3d kipleri (pazar esnafı "sat", simitçi "it").
func ciz(i: int, vt: int, w: Vector3, yaw: float, v: Vector2, dist: float, yuru_kip: String = "yuru", dur_kip: String = "dur") -> bool:
	if not ENABLED or not KR.ENABLED:
		return false
	if vt < 0 or vt >= TARIFLER.size():
		return false
	var liste: Array = TARIFLER[vt]
	var ad: String = String(liste[absi(hash(i * 131 + 17)) % liste.size()])
	var a: Dictionary = _atanan.get(i, {})
	if not a.is_empty() and String(a["ad"]) != ad:
		_birak(i)
		a = {}
	if a.is_empty():
		if dist > MESAFE or _atanan.size() >= EN_COK or _bozuk.has(ad):
			return false
		var d: Dictionary = _al(ad)
		if d.is_empty():
			return false
		a = {"ad": ad, "d": d, "k": _kare, "t": 0.0, "sd": float(absi(hash(i)) % 97) * 0.37}
		_atanan[i] = a
	elif dist > BIRAK:
		_birak(i)
		return false
	a["k"] = _kare
	var d2: Dictionary = a["d"]
	var n: Node3D = d2["n"]
	n.visible = true
	n.transform = Transform3D(Basis(Vector3.UP, yaw), w)
	var hiz: float = v.length() / PX_PER_M
	var yuruyor: bool = hiz > 0.1 / PX_PER_M
	if yuruyor:
		a["t"] = float(a["t"]) + _dt * clampf(hiz / YURU_HIZ, 0.6, 1.4)
	else:
		a["t"] = float(a["t"]) + _dt
	KR.poz(d2, yuru_kip if yuruyor else dur_kip, float(a["t"]), float(a["sd"]))
	return true


# Bu karede çizilmeyen (uzaklaşan, gece evine giden, bölge değişen) yayaların modellerini havuza geri ver.
func bitir() -> void:
	if _atanan.is_empty():
		return
	var sil: Array = []
	for i in _atanan:
		if int((_atanan[i] as Dictionary)["k"]) != _kare:
			sil.append(i)
	for i in sil:
		_birak(int(i))


# Hepsini havuza geri ver (pazar kapanınca vb.).
func hepsini_birak() -> void:
	basla(0.0)
	bitir()


func _al(ad: String) -> Dictionary:
	var bos: Array = _havuz.get(ad, [])
	if not bos.is_empty():
		return bos.pop_back()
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
	return d


func _birak(i: int) -> void:
	if not _atanan.has(i):
		return
	var a: Dictionary = _atanan[i]
	_atanan.erase(i)
	var d: Dictionary = a["d"]
	(d["n"] as Node3D).visible = false
	var ad: String = String(a["ad"])
	if not _havuz.has(ad):
		_havuz[ad] = []
	(_havuz[ad] as Array).append(d)
