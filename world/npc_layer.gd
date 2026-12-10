extends Node2D
# Yayalar: mekânların çevresinde doğar, rastgele yürür, suya girmez.
# Basit "kalabalık hissi" için; ileride rutinli NPC'lere (ev-iş-kahve) dönüşecek.

const COUNT := 700
const CULL := 1400.0      # sadece kameraya yakın yayalar güncellenir/çizilir
var focus: Node2D
const SPEED := 12.0
const ROAD := 5                # tiles.png R kanalı: araç yolu
var peds: Array = []   # {p, v, t, row, ph}
var tex: Texture2D = preload("res://art/peds.png")
var _clock := 0.0
var _rng := RandomNumberGenerator.new()
const CW = preload("res://world/crosswalks.gd")
const YC = preload("res://world3d/yapi_carpisma.gd")   # v167 P1b
const YA = preload("res://world/yaya_ayrik.gd")         # v389 yayalar iç içe geçmez (YA.ENABLED)
var koridor                    # v368 E1 world/tram_koridor.gd (main bağlar): yayalar tramvay yatağında yürümez
var _jay_keep: float = 0.996 if CW.ENABLED else 0.985    # geçit varken yayalar yoldan rastgele daha az geçer


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	respawn()


func respawn() -> void:
	peds.clear()
	_rng.seed = 7
	var vs: Array = Game.venues
	if vs.is_empty():
		return
	var tries = 0
	while peds.size() < COUNT and tries < COUNT * 10:
		tries += 1
		var v: Dictionary = vs[_rng.randi() % vs.size()]
		var p = Game.venue_pos(v) + Vector2(_rng.randf_range(-5, 5), _rng.randf_range(-5, 5)) * Game.WORLD_SCALE
		if Game.is_land(p) and not YC.blocks(p):
			peds.append({"p": p, "v": _rand_dir(), "t": _rng.randf_range(1.0, 5.0),
				"row": _rng.randi() % 8, "ph": _rng.randf() * 10.0})


func _rand_dir() -> Vector2:
	return Vector2.from_angle(_rng.randf() * TAU) * SPEED * _rng.randf_range(0.6, 1.2)


func _process(delta: float) -> void:
	if Game.paused:
		return
	_clock += delta
	var fp = focus.position if focus else Vector2.ZERO
	for ped in peds:
		var pp: Vector2 = ped["p"]
		if focus and (absf(pp.x - fp.x) > CULL or absf(pp.y - fp.y) > CULL):
			continue
		if ped.has("cross") or ped.has("wait"):
			continue                           # v42 "wait": durakta bekliyor (furniture_life.gd yürütür); yaya geçidinden karşıya geçiyor (crosswalks.gd yürütür)
		ped["t"] -= delta
		if ped["t"] <= 0.0:
			ped["t"] = _rng.randf_range(2.0, 6.0)
			ped["v"] = _rand_dir() if _rng.randf() > 0.2 else Vector2.ZERO
		if koridor != null and koridor.steer_out(ped, delta):
			continue                           # v368: rayın üstündeydi, en yakın kenara çekiliyor
		var np: Vector2 = ped["p"] + ped["v"] * delta
		if koridor != null and koridor.blocks_step(pp, np):
			var kv: Vector2 = ped["v"]
			ped["v"] = -kv                     # v368: tramvay yatağına adım atmaz (karşıya geçit yoluyla geçer)
			continue
		var into_road: bool = Game.tile_type(np) == ROAD and Game.tile_type(pp) != ROAD
		if into_road and _rng.randf() < _jay_keep:
			var rv: Vector2 = ped["v"]
			ped["v"] = -rv                     # kaldırımda kal (çok azı kırmızıda geçer)
		elif Game.is_land(np) and (not YC.blocks(np) or YC.blocks(pp)) and YA.adim_serbest(pp, np):
			ped["p"] = np                          # v167: simge yapı duvarından geçmez (içinde doğduysa çıkabilir)
		else:
			var pv: Vector2 = ped["v"]
			ped["v"] = -pv
	if focus:
		YA.uygula(peds, fp, CULL, fp)
	if visible:
		queue_redraw()


func _draw() -> void:
	var fp = focus.position if focus else Vector2.ZERO
	for ped in peds:
		var p: Vector2 = ped["p"]
		if focus and (absf(p.x - fp.x) > CULL or absf(p.y - fp.y) > CULL):
			continue
		var v: Vector2 = ped["v"]
		var frame = 0 if v == Vector2.ZERO else 1 + int((_clock + float(ped["ph"])) * 7.0) % 2
		var src = Rect2(frame * 24, int(ped["row"]) * 24, 24, 24)
		draw_texture_rect_region(tex, Rect2(p - Vector2(17, 17), Vector2(34, 34)), src)


# En yakın yaya (konuşma için). Bulursa durdurur ve indeksini döner.
func nearest(p: Vector2, max_d: float) -> int:
	var idx: int = find_near(p, max_d)
	if idx >= 0:
		peds[idx]["v"] = Vector2.ZERO
		peds[idx]["t"] = 3.0
	return idx


# Yalnızca arar, yayayı durdurmaz (her kare çağrılan HUD/itme kontrolleri için).
func find_near(p: Vector2, max_d: float) -> int:
	var best = max_d
	var idx = -1
	for i in peds.size():
		var pp: Vector2 = peds[i]["p"]
		var d = pp.distance_to(p)
		if d < best:
			best = d
			idx = i
	return idx
