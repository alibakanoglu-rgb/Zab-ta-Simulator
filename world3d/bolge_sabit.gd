extends RefCounted
# v441: Bölgeye özel sabit konumlar (simge modüllerinin eksen/merkez değerleri). Gerçek ölçekli İstanbul'da
# tools/harita/oyun.py bunları OSM koordinatlarından <bölge>/sabit.json'a yazar; dosya yoksa (eski şematik
# harita, öteki bölgeler) modül kendi sabitini kullanır. Ortak data/ klasörüne düşülmez.
# Kullanım: BS.al("hipodrom", "merkez", Vector2(670.5, 536.5))

static var _dir: String = ""
static var _d: Dictionary = {}


static func _yukle() -> void:
	if _dir == Game.region_dir:
		return
	_dir = Game.region_dir
	_d = {}
	var p: String = Game.region_dir + "/sabit.json"
	if not FileAccess.file_exists(p):
		return
	var j = JSON.parse_string(FileAccess.get_file_as_string(p))
	if j is Dictionary:
		_d = j


static func al(grup: String, anahtar: String, varsayilan):
	_yukle()
	var g = _d.get(grup, null)
	if not (g is Dictionary) or not g.has(anahtar):
		return varsayilan
	var v = g[anahtar]
	if varsayilan is Vector2 and v is Array and v.size() >= 2:
		return Vector2(float(v[0]), float(v[1]))
	if varsayilan is float:
		return float(v)
	if varsayilan is Array and v is Array:
		return v
	return varsayilan
