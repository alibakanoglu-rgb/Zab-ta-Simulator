extends Node2D
# Dünya içi konuşma balonları (esnafın tepkisi vb.). Birkaç saniye yükselip kaybolur.

var _items: Array = []   # {p, t, life}


func say(p: Vector2, text: String) -> void:
	_items.append({"p": p + Vector2(0, -40), "t": text, "life": 3.5})


func _process(delta: float) -> void:
	for it in _items:
		it["life"] -= delta
		it["p"] += Vector2(0, -12) * delta
	_items = _items.filter(func(it: Dictionary) -> bool: return float(it["life"]) > 0.0)
	queue_redraw()


func _draw() -> void:
	var font = ThemeDB.fallback_font
	for it in _items:
		var text = String(it["t"])
		var p: Vector2 = it["p"]
		var a = clampf(float(it["life"]), 0.0, 1.0)
		var sz = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 22)
		var r = Rect2(p - Vector2(sz.x / 2.0 + 10, sz.y + 6), sz + Vector2(20, 14))
		draw_rect(r, Color(1, 1, 1, 0.92 * a))
		draw_rect(r, Color(0, 0, 0, a), false, 2.0)
		draw_string(font, r.position + Vector2(10, sz.y + 2), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(0, 0, 0, a))
