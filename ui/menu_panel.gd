extends CanvasLayer
# Genel seçenek menüsü (yemek, ulaşım, ev, şehirlerarası...). Her seçenek: {"t": metin, "cb": Callable}.
# 1-9 seç, N sonraki sayfa, Esc / Geri Sil kapat.
const S = preload("res://ui/style.gd")
const PER_PAGE: int = 9

var active: bool = false
var _opts: Array = []
var _title: String = ""
var _page: int = 0
var _panel: PanelContainer
var _box: VBoxContainer


func _init() -> void:   # düğümler oluşturulur oluşturulmaz hazır (sahneye eklenmeden çağrılsa da)
	layer = 17
	_panel = PanelContainer.new()
	var sb: StyleBoxFlat = S.box(Color(0.06, 0.07, 0.09, 0.95), 18, 20)
	sb.border_color = Color(1, 1, 1, 0.08)
	sb.set_border_width_all(1)
	_panel.add_theme_stylebox_override("panel", sb)
	add_child(_panel)
	_box = S.vbox(8)
	_panel.add_child(_box)
	_panel.visible = false


func open(title: String, opts: Array) -> void:
	_title = title
	_opts = opts
	_page = 0
	active = true
	_panel.visible = true
	_render()


func close() -> void:
	active = false
	_panel.visible = false


func _render() -> void:
	S.clear(_box)
	_box.add_child(S.wrap(S.label(_title, 20, S.ACCENT, "Bold"), 560))
	var start: int = _page * PER_PAGE
	for i in range(start, mini(start + PER_PAGE, _opts.size())):
		var row: PanelContainer = S.panel(S.CARD2, 10, 10)
		var h: HBoxContainer = S.hbox(12)
		row.add_child(h)
		var kc: PanelContainer = S.keycap(str(i - start + 1))
		kc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(kc)
		h.add_child(S.wrap(S.label(String(_opts[i]["t"]), 17, S.TEXT, "SemiBold"), 500))
		_box.add_child(row)
		S.clickable(row, handle_key.bind(KEY_1 + i - start))   # v121 Ö7: fareyle seç
	var hint: String = "1-9 ya da tıkla  ·  Esc / sağ tık kapat"
	if _opts.size() > PER_PAGE:
		hint = "N sonraki sayfa  ·  " + hint
	_box.add_child(S.label(hint, 13, S.MUTED, "SemiBold"))
	_panel.reset_size()
	var vp: Vector2 = get_viewport().get_visible_rect().size
	_panel.position = Vector2((vp.x - _panel.size.x) / 2.0, maxf(20.0, (vp.y - _panel.size.y) / 2.0))


func handle_key(k: int) -> void:
	if k == KEY_ESCAPE or k == KEY_BACKSPACE:
		close()
		return
	if k == KEY_N and _opts.size() > PER_PAGE:
		_page = (_page + 1) % int(ceil(_opts.size() / float(PER_PAGE)))
		_render()
		return
	var i: int = _page * PER_PAGE + (k - KEY_1)
	if k >= KEY_1 and k <= KEY_9 and i < _opts.size():
		var cb: Callable = _opts[i]["cb"]
		close()
		cb.call()
