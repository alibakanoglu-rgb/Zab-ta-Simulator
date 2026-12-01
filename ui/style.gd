extends RefCounted
# Ortak arayüz stili: renkler, fontlar, kart kutuları, tuş ikonları. Tüm paneller buradan beslenir.

const BG: Color = Color(0.06, 0.07, 0.09, 0.90)
const CARD: Color = Color(0.10, 0.11, 0.14, 0.94)
const CARD2: Color = Color(0.15, 0.16, 0.20, 0.96)
const ACCENT: Color = Color(1.0, 0.77, 0.26)
const TEXT: Color = Color(0.95, 0.96, 0.98)
const MUTED: Color = Color(0.62, 0.66, 0.72)
const GOOD: Color = Color(0.35, 0.85, 0.5)
const BAD: Color = Color(0.95, 0.38, 0.35)

static var _fonts: Dictionary = {}


static func font(weight: String) -> Font:
	if not _fonts.has(weight):
		_fonts[weight] = load("res://fonts/Inter-%s.otf" % weight)
	return _fonts[weight]


static func box(bg: Color, radius: int = 14, pad: int = 14, border: Color = Color(0, 0, 0, 0), bw: int = 0) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(pad)
	if bw > 0:
		sb.border_color = border
		sb.set_border_width_all(bw)
	sb.shadow_color = Color(0, 0, 0, 0.35)
	sb.shadow_size = 6
	sb.anti_aliasing = true
	return sb


static func label(text: String, size: int, color: Color = TEXT, weight: String = "Medium") -> Label:
	var l: Label = Label.new()
	l.text = text
	l.add_theme_font_override("font", font(weight))
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


static func wrap(l: Label, width: float) -> Label:
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(width, 0)
	return l


static func panel(bg: Color, radius: int = 14, pad: int = 14) -> PanelContainer:
	var p: PanelContainer = PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(bg, radius, pad))
	return p


# Klavye tuşu görünümünde küçük kutu (ör. "E", "1").
static func keycap(k: String) -> PanelContainer:
	var p: PanelContainer = PanelContainer.new()
	var sb: StyleBoxFlat = box(Color(0.93, 0.94, 0.96), 6, 6)
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	sb.shadow_size = 0
	sb.border_color = Color(0.6, 0.62, 0.66)
	sb.border_width_bottom = 3
	p.add_theme_stylebox_override("panel", sb)
	var l: Label = label(k, 14, Color(0.1, 0.11, 0.14), "Bold")
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.custom_minimum_size = Vector2(14, 0)
	p.add_child(l)
	return p


static func hbox(sep: int = 10) -> HBoxContainer:
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	return h


static func vbox(sep: int = 6) -> VBoxContainer:
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	return v


static func clear(n: Node) -> void:
	for c in n.get_children():
		n.remove_child(c)
		c.queue_free()


# v121 Ö7: bir satırı fareyle tıklanabilir yapar. Satır tıklanınca cb (ertelenmiş) çağrılır; üstüne gelince hafif
# parlar. Çocuklar fareyi yutmasın diye IGNORE olur. KAPATMA: CLICK_ROWS = false.
const CLICK_ROWS: bool = true


static func clickable(row: Control, cb: Callable) -> void:
	if not CLICK_ROWS:
		return
	_ignore_children(row)
	row.mouse_filter = Control.MOUSE_FILTER_STOP
	row.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	row.mouse_entered.connect(func() -> void: row.modulate = Color(1.18, 1.18, 1.1))
	row.mouse_exited.connect(func() -> void: row.modulate = Color.WHITE)
	var on_in: Callable = func(ev: InputEvent) -> void:
		var mb = ev as InputEventMouseButton
		if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			row.accept_event()
			cb.call_deferred()
	row.gui_input.connect(on_in)


static func _ignore_children(n: Node) -> void:
	for c in n.get_children():
		if c is Control:
			(c as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
		_ignore_children(c)
