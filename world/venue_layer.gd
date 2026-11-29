extends Node2D
# Dünya üzerindeki mekân tabelaları: kategori ikonu (art/icons.png).
# Tier 1 isimleri hep görünür; diğerlerinin ismi oyuncu yaklaşınca çıkar.
const Cats = preload("res://cats.gd")
const CULL := 1500.0
const NAME_DIST := 260.0
var venues: Array = []
var world_size := Vector2.ZERO
var focus: Node2D
var tex: Texture2D = preload("res://art/icons.png")


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _process(_d: float) -> void:
	queue_redraw()


func _draw() -> void:
	var font = ThemeDB.fallback_font
	var fp = focus.position if focus else Vector2.ZERO
	for v in venues:
		var p = Vector2(float(v["x"]) / 100.0 * world_size.x, float(v["y"]) / 100.0 * world_size.y)
		if focus and (absf(p.x - fp.x) > CULL or absf(p.y - fp.y) > CULL):
			continue
		var tier = int(v["t"])
		var sz = 30.0 if tier == 1 else 22.0
		var idx = Cats.index_of(String(v["c"]))
		draw_rect(Rect2(p - Vector2(sz / 2.0 + 2, sz / 2.0 + 2), Vector2(sz + 4, sz + 4)), Color(0, 0, 0, 0.35))
		draw_texture_rect_region(tex, Rect2(p - Vector2(sz, sz) / 2.0, Vector2(sz, sz)), Rect2(idx * 16, 0, 16, 16))
		if tier == 1 or (focus and p.distance_to(fp) < NAME_DIST):
			var name_text = String(v["n"])
			var fs = 18 if tier == 1 else 15
			var w = font.get_string_size(name_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			var tp = p + Vector2(-w / 2.0, -sz / 2.0 - 8.0)
			draw_rect(Rect2(tp + Vector2(-4, -fs), Vector2(w + 8, fs + 6)), Color(0, 0, 0, 0.6))
			draw_string(font, tp, name_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)
