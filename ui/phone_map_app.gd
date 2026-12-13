extends RefCounted
# Telefon "Harita" uygulaması (v86'dan beri ana ekranın 2. sayfasında: 0 sayfa çevirir, 1 Harita):
# üstte oyuncunun çevresini gösteren küçük harita (kuzey yukarıda), altta en yakın 9 mekân.
# 1-9 ile seçilen mekân "işaret" olur: minimap rota çizgisi, sarı ışık sütunu ve büyük harita onu gösterir
# (görev hedefinin önüne geçer). 0 işareti kaldırır; hedefe 8 m yaklaşınca işaret kendiliğinden kalkar.
# Kapatmak için: ENABLED = false (uygulama ana ekrandan kalkar).

const ENABLED: bool = true
const S = preload("res://ui/style.gd")
const Cats = preload("res://cats.gd")
const SA = preload("res://world/scooter_agi.gd")   # v93: kiralık scooter noktaları
const SPAN_TILES: Vector2 = Vector2(60.0, 40.0)
const MAP_SIZE: Vector2 = Vector2(300.0, 200.0)
const CAT_NAMES: Dictionary = {"yemek": "Yemek", "kahve": "Kahve/Çay", "market": "Market", "avm": "AVM",
	"ulasim": "Ulaşım", "scooter": "Scooter", "kamu": "Kamu", "saglik": "Sağlık", "park": "Park", "ev": "Ev",
	"eglence": "Eğlence", "olay": "Olay yeri", "landmark": "Simge yapı", "esnaf": "Esnaf"}


static func nearest(p: Vector2, n: int) -> Array:
	var all: Array = []
	for v in Game.venues:
		all.append([Game.venue_pos(v).distance_to(p), v])
	all.sort_custom(func(a, b) -> bool: return float(a[0]) < float(b[0]))
	return all.slice(0, mini(n, all.size()))


static func _dot(parent: Control, at: Vector2, r: float, col: Color) -> void:
	var o: Panel = Panel.new()
	var sb: StyleBoxFlat = S.box(col, int(r), 0, Color(0, 0, 0, 0.85), 2)
	sb.shadow_size = 0
	o.add_theme_stylebox_override("panel", sb)
	o.position = at - Vector2(r, r)
	o.size = Vector2(r * 2.0, r * 2.0)
	o.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(o)


# Telefon içeriğine harita kartı + liste ekler. waypoint: Vector2 ya da null.
static func render(content: VBoxContainer, player_pos: Vector2, waypoint, row_fn: Callable) -> void:
	var tex: Texture2D = load(Game.rpath("mapview.png"))
	var holder: Control = Control.new()
	holder.custom_minimum_size = MAP_SIZE
	holder.clip_contents = true
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var cc: CenterContainer = CenterContainer.new()
	cc.add_child(holder)
	content.add_child(cc)
	var c_tile: Vector2 = player_pos / Game.WORLD_SCALE
	var origin: Vector2 = c_tile - SPAN_TILES / 2.0
	origin.x = clampf(origin.x, 0.0, maxf(0.0, Game.map_size.x - SPAN_TILES.x))
	origin.y = clampf(origin.y, 0.0, maxf(0.0, Game.map_size.y - SPAN_TILES.y))
	var k: Vector2 = MAP_SIZE / SPAN_TILES                 # telefon pikseli / karo
	if tex != null:
		var tk: float = float(tex.get_width()) / Game.map_size.x
		var at: AtlasTexture = AtlasTexture.new()
		at.atlas = tex
		at.region = Rect2(origin * tk, SPAN_TILES * tk)
		var tr0: TextureRect = TextureRect.new()
		tr0.texture = at
		tr0.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr0.stretch_mode = TextureRect.STRETCH_SCALE
		tr0.size = MAP_SIZE
		tr0.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(tr0)
	var near: Array = nearest(player_pos, 9)
	for i in near.size():
		var v: Dictionary = near[i][1]
		var vp: Vector2 = (Game.venue_pos(v) / Game.WORLD_SCALE - origin) * k
		_dot(holder, vp, 5.0, Cats.color_of(String(v["c"])))
		var num: Label = S.label(str(i + 1), 11, Color.WHITE, "Bold")
		num.add_theme_color_override("font_outline_color", Color.BLACK)
		num.add_theme_constant_override("outline_size", 4)
		num.position = vp + Vector2(5, -16)
		holder.add_child(num)
	var sc_txt: String = ""
	if SA.ENABLED:
		var free: Array = SA.nearest_free(player_pos, 12)
		for e in free:
			var sc: Dictionary = e[1]
			var sp: Vector2 = (Vector2(sc["p"]) / Game.WORLD_SCALE - origin) * k
			if sp.x < 3.0 or sp.y < 3.0 or sp.x > MAP_SIZE.x - 3.0 or sp.y > MAP_SIZE.y - 3.0:
				continue
			_dot(holder, sp, 3.0, SA.BRAND_COL[int(sc["brand"])])
		if not free.is_empty():
			var e0: Dictionary = free[0][1]
			sc_txt = " · en yakını %d m (%s)" % [int(float(free[0][0]) / 8.0), String(SA.BRAND[int(e0["brand"])])]
	if waypoint != null:
		var wp: Vector2 = waypoint
		var wpm: Vector2 = ((wp / Game.WORLD_SCALE - origin) * k).clamp(Vector2(6, 6), MAP_SIZE - Vector2(6, 6))
		_dot(holder, wpm, 8.0, S.ACCENT)
	_dot(holder, (c_tile - origin) * k, 6.0, Color.WHITE)
	var hint: String = "1-9 hedef işaretle  ·  0 işareti kaldır" if waypoint != null else "1-9 hedef işaretle"
	var hl: Label = S.label(hint, 12, S.MUTED, "SemiBold")
	hl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(hl)
	if sc_txt != "":
		var sl: Label = S.label("Yeşil/turuncu nokta: kiralık scooter" + sc_txt, 11, Color(0.55, 0.85, 0.6), "SemiBold")
		sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		content.add_child(sl)
	for i2 in near.size():
		var v2: Dictionary = near[i2][1]
		var dm: int = int(float(near[i2][0]) / 8.0)
		var dist: String = "%d m" % dm if dm < 1000 else "%.1f km" % (float(dm) / 1000.0)
		var sub: String = String(CAT_NAMES.get(String(v2["c"]), "Mekân"))
		if v2.has("z"):
			sub += "  ·  " + String(v2["z"])
		row_fn.call(i2 + 1, String(v2["n"]), sub, dist, String(v2["n"]))
