extends RefCounted
# v48 H10: Semt kimlikleri. data/semtler.json'daki semt dikdörtgenleri (karo) için bina tipi karışımı, apartman kat
# sayısı, plaza olasılığı ve apartman duvar paleti verir; buildings3d.gd bunları tiles.png'nin kaba stilinin önüne koyar.
# Böylece Balat renkli cumbalı ve alçak, Aksaray yüksek otel apartmanı, İstiklal taş cepheli, Moda pastel, Bahariye
# yüksek site, Tarlabaşı yorgun taş ev + kaçak kat olur. Tablo olmayan bölge/yer: eski davranış.
# KAPATMA: ENABLED = false → v47 bina dağılımı.

const ENABLED: bool = true
const KIND: Dictionary = {"apartman": 0, "eski": 1, "tas": 2, "kacak": 3, "plaza": 4}   # buildings3d APT/OLD/STONE/KACAK/PLAZA

static var _region: String = "?"
static var _list: Array = []                 # [Rect2i, {"mix": Array, "kat": Array, "plaza": float, "palet": Array}]
static var _all: Dictionary = {}


static func _load() -> void:
	if _region == Game.region:
		return
	_region = Game.region
	_list = []
	if _all.is_empty():
		var f: FileAccess = FileAccess.open("res://data/semtler.json", FileAccess.READ)
		if f == null:
			return
		var d = JSON.parse_string(f.get_as_text())
		if d is Dictionary:
			_all = d
	var reg = _all.get(String(Game.regions.get(Game.region, {}).get("semt", Game.region)), null)   # v441: bölge semt anahtarı (istanbul → istanbul_gercek)
	if not (reg is Dictionary):
		return
	var pals: Dictionary = _all.get("paletler", {})
	for key in reg:
		var e: Dictionary = reg[key]
		var r: Array = e.get("rect", [])
		if r.size() < 4:
			continue
		var mix: Array = []
		for m in e.get("mix", []):
			var ma: Array = m
			mix.append([int(KIND.get(String(ma[0]), 0)), float(ma[1])])
		var pal: Array = []
		for c in pals.get(String(e.get("palet", "")), []):
			var ca: Array = c
			pal.append(Color(float(ca[0]), float(ca[1]), float(ca[2])))
		var kat: Array = e.get("kat", [])
		_list.append([Rect2i(int(r[0]), int(r[1]), int(r[2]) - int(r[0]), int(r[3]) - int(r[1])),
			{"mix": mix, "kat": kat, "plaza": float(e.get("plaza", -1.0)), "palet": pal, "ad": String(e.get("ad", "")), "not": String(e.get("not", "")), "tabela": float(e.get("tabela", 1.0)), "yipranma": float(e.get("yipranma", 0.0)), "moda_cephe": float(e.get("moda_cephe", 0.0)), "kapali_balkon": float(e.get("kapali_balkon", 0.25)), "ahsap_ev": float(e.get("ahsap_ev", 0.0)), "carsi": float(e.get("carsi", 0.0)), "kavisli_kose": float(e.get("kavisli_kose", 0.0)), "cinar": float(e.get("cinar", 0.0)), "branda": float(e.get("branda", 0.0)), "plaza_kat": e.get("plaza_kat", [])}])   # v113 plaza_kat: gökdelen kat sayısı


# Karonun semt kaydı ({} = tablo yok).
static func at(tx: int, ty: int) -> Dictionary:
	if not ENABLED:
		return {}
	_load()
	var p: Vector2i = Vector2i(tx, ty)
	for e in _list:
		var ea: Array = e
		if (ea[0] as Rect2i).has_point(p):
			return ea[1]
	return {}
