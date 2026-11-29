extends CanvasLayer
# Bildirim kartları: sağ üstte üst üste dizilir, türüne göre renkli şerit ve etiket, 5 sn sonra solar.
const S = preload("res://ui/style.gd")
const LIFE: float = 5.0
const MAX_CARDS: int = 4
var _box: VBoxContainer
var _cards: Array = []     # {node, life}


# Düğümler _init'te kurulur: sahneye eklenmeden önce gelen bildirimler (ör. hava durumu) de güvenle eklenir.
func _init() -> void:
	layer = 25
	_box = S.vbox(8)
	add_child(_box)


# Metnin başındaki işarete/kelimeye göre tür, renk ve etiket seç.
func _kind(t: String) -> Array:
	if t.begins_with("📻"):
		return ["TELSİZ", Color(0.98, 0.55, 0.22), t.substr(1).strip_edges()]
	if t.begins_with("🏆"):
		return ["BAŞARIM", S.ACCENT, t.substr(1).strip_edges()]
	if t.begins_with("📦"):
		return ["KARGO", S.GOOD, t.substr(1).strip_edges()]
	if t.begins_with("📱"):
		return ["TELEFON", Color(0.35, 0.65, 1.0), t.substr(1).strip_edges()]
	if t.begins_with("BÖLÜM"):
		return ["YENİ BÖLÜM", S.ACCENT, t]
	if t.begins_with("Görev tamamlandı") or t.begins_with("Yeni görev"):
		return ["GÖREV", S.GOOD, t]
	if t.begins_with("[DEV]"):
		return ["TEST", S.MUTED, t.substr(5).strip_edges()]
	return ["BİLDİRİM", Color(0.35, 0.8, 0.85), t]


func push(t: String) -> void:
	if t == "":
		return
	var k: Array = _kind(t)
	var card: PanelContainer = PanelContainer.new()
	var sb: StyleBoxFlat = S.box(S.CARD, 12, 14)
	sb.border_color = k[1]
	sb.border_width_left = 5
	card.add_theme_stylebox_override("panel", sb)
	var v: VBoxContainer = S.vbox(3)
	card.add_child(v)
	v.add_child(S.label(String(k[0]), 12, k[1], "Bold"))
	v.add_child(S.wrap(S.label(String(k[2]), 16, S.TEXT, "Medium"), 340))
	card.modulate.a = 0.0
	_box.add_child(card)
	_cards.append({"node": card, "life": LIFE})
	while _cards.size() > MAX_CARDS:
		var old: Dictionary = _cards.pop_front()
		var on: Node = old["node"]
		on.queue_free()


func _process(delta: float) -> void:
	var vp: Vector2 = get_viewport().get_visible_rect().size
	_box.position = Vector2(vp.x - 392.0, 96.0)
	var keep: Array = []
	for c in _cards:
		var n: Control = c["node"]
		c["life"] = float(c["life"]) - delta
		var life: float = c["life"]
		if life <= 0.0:
			n.queue_free()
			continue
		n.modulate.a = clampf((LIFE - life) * 5.0, 0.0, 1.0) * clampf(life * 2.0, 0.0, 1.0)
		keep.append(c)
	_cards = keep
