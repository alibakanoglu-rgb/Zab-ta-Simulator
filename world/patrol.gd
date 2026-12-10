extends Node2D
# Devriye: data/devriye.json'daki noktaların çevresine işgal nesneleri dağıtır.
# E = topla, Q = sözlü uyarı. Her nokta için müdahale sayısı tutulur (görevler bunu sayar).

var items: Array = []        # {pos, kind, color, spot, state}  state: 0 normal, 1 uyarıldı, 2 toplandı
var kinds: Array = []
var actions_at: Dictionary = {}   # spot id -> müdahale sayısı
var collected := 0
const REACH := 52.0
var _rng := RandomNumberGenerator.new()
var tex: Texture2D = preload("res://art/items.png")   # 5 ikon, devriye.json kinds sırasıyla


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	reload()


# Bölge değişince işgal noktalarını o bölgenin devriye.json'undan yeniden kur.
func reload() -> void:
	items.clear()
	actions_at.clear()
	_rng.seed = 42
	var d: Dictionary = Game.load_dict(Game.rpath("devriye.json"))
	kinds = d.get("kinds", [])
	_camiler.clear()
	for v in Game.venues:
		if (v as Dictionary).has("_cami"):
			_camiler.append(v["_cami"])
	for s in d.get("spots", []):
		_spawn_spot(int(s["id"]), int(s["n"]), float(s["r"]))
	queue_redraw()


func _spawn_spot(id: int, n: int, r: float) -> void:
	if not Game.by_id.has(id) or kinds.is_empty():
		return
	var c = Game.pos_of(id)
	var placed = 0
	var tries = 0
	while placed < n and tries < n * 15:
		tries += 1
		var p = c + Vector2(_rng.randf_range(-r, r), _rng.randf_range(-r, r)) * Game.WORLD_SCALE
		if uygun_yer(p):
			var ki = _rng.randi() % kinds.size()
			var k: Dictionary = kinds[ki]
			items.append({"pos": p, "kind": String(k["n"]), "icon": int(k.get("icon", mini(ki, 4))), "color": Color(String(k["c"])),
				"lines": k.get("lines", []), "spot": id, "state": 0})
			placed += 1


# v388 (kullanıcı 10.12 "yan görevler saçma yerlerde çıkmasın, cami içinde kaldırım işgali"): işgal yalnız
# kaldırım/sokak (1), meydan (2) ve rıhtımda (8) çıkar; cadde (araç yolu), park, ray, köprü, kum olmaz. Cami ve anıt
# (LANDMARK 11) karosuna 9 m'den yakın olmaz (avlu ve cami içi), bir engelin (direk, bank, duvar) içine düşmez.
# Kapatma: SINIF = false (eski: yürünür her yer).
const SINIF: bool = true
const IZINLI: Array = [1, 2, 8]
const CP = preload("res://world3d/cami_plan.gd")
var _camiler: Array = []     # cami_plan planları (harim+avlu karoları meydana çevrildiği için karo türü yetmez)


func uygun_yer(p: Vector2) -> bool:
	if not Game.is_land(p):
		return false
	if not SINIF:
		return true
	if not IZINLI.has(Game.tile_type(p)):
		return false
	for a in 8:
		if Game.tile_type(p + Vector2.from_angle(a * TAU / 8.0) * 72.0) == 11:
			return false
	if Game.solid_at(p, 5.0):
		return false
	for pl in _camiler:
		if CP.alanda(pl, p, 3.0):
			return false
	return true


# Gün değişince toplanan eşyaların bir kısmı geri gelir (esnaf inatçıdır).
func respawn_some(rain: bool = false) -> void:
	for it in items:
		if it["state"] != 0 and _rng.randf() < (0.3 if rain else 0.6):
			it["state"] = 0
	queue_redraw()


func nearest(p: Vector2, menzil: float = REACH) -> int:
	var best = menzil
	var idx = -1
	for i in items.size():
		if items[i]["state"] == 2:
			continue
		var ip: Vector2 = items[i]["pos"]
		var d = ip.distance_to(p)
		if d < best:
			best = d
			idx = i
	return idx


func count_at(spot: int) -> int:
	return int(actions_at.get(spot, 0))


func act(p: Vector2, collect: bool, menzil: float = REACH) -> String:
	var i = nearest(p, menzil)
	if i < 0:
		return ""
	var it: Dictionary = items[i]
	var spot: int = it["spot"]
	var lines: Array = it["lines"]
	var esnaf_laf = String(lines[_rng.randi() % lines.size()]) if not lines.is_empty() else "..."
	if collect:
		it["state"] = 2
		collected += 1
		Game.stat("topla")
		actions_at[spot] = count_at(spot) + 1
		Game.apply_fx({"amir": 2, "esnaf": -2})
		queue_redraw()
		return "%s toplandı. Esnaf: \"%s\"" % [it["kind"], esnaf_laf]
	if it["state"] == 1:
		return "Zaten uyardın. Hâlâ duruyor... E ile topla ya da geç."
	it["state"] = 1
	Game.stat("uyari")
	actions_at[spot] = count_at(spot) + 1
	Game.apply_fx({"esnaf": 1})
	queue_redraw()
	return "Sözlü uyarı: \"Kaldırımı açalım lütfen.\" Esnaf: \"Tamam amirim, hemen.\""


func _draw() -> void:
	for it in items:
		if it["state"] == 2:
			continue
		var p: Vector2 = it["pos"]
		var src = Rect2(int(it["icon"]) * 16, 0, 16, 16)
		draw_texture_rect_region(tex, Rect2(p - Vector2(16, 16), Vector2(32, 32)), src)
		if it["state"] == 1:   # uyarıldı: yeşil çerçeve
			draw_rect(Rect2(p - Vector2(19, 19), Vector2(38, 38)), Color("8fb04a"), false, 2.0)
		else:                  # işgal: sarı ünlem
			draw_rect(Rect2(p + Vector2(12, -24), Vector2(6, 10)), Color("ffd54a"))
			draw_rect(Rect2(p + Vector2(12, -12), Vector2(6, 4)), Color("ffd54a"))
