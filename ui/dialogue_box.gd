extends CanvasLayer
# Diyalog kutusu (sinematik): konuşmacı etiketi, daktilo efektli metin, tuş ikonlu seçenekler.
# Girdi main.gd üzerinden handle_key ile gelir. Satırlarda "flag"/"noflag" bayrak filtresi uygulanır.
const S = preload("res://ui/style.gd")
const CPS: float = 55.0          # saniyede harf

signal finished(choice_id: String)

var active: bool = false
var _lines: Array = []
var _i: int = 0
var _last_choice: String = ""
var _panel: PanelContainer
var _speaker_box: PanelContainer
var _speaker: Label
var _text: Label
var _choices: VBoxContainer
var _hint: Label
var _shown: float = 0.0
var _full: int = 0


func _init() -> void:   # düğümler oluşturulur oluşturulmaz hazır (sahneye eklenmeden çağrılsa da)
	layer = 20
	_panel = PanelContainer.new()
	var sb: StyleBoxFlat = S.box(Color(0.05, 0.06, 0.08, 0.93), 18, 22)
	sb.border_color = Color(1, 1, 1, 0.08)
	sb.set_border_width_all(1)
	_panel.add_theme_stylebox_override("panel", sb)
	add_child(_panel)
	var v: VBoxContainer = S.vbox(10)
	_panel.add_child(v)
	_speaker_box = S.panel(S.ACCENT, 8, 6)
	_speaker_box.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	v.add_child(_speaker_box)
	_speaker = S.label("", 16, Color(0.08, 0.08, 0.1), "Bold")
	_speaker_box.add_child(_speaker)
	_text = S.wrap(S.label("", 21, S.TEXT, "Medium"), 900)
	v.add_child(_text)
	_choices = S.vbox(6)
	v.add_child(_choices)
	_hint = S.label("", 13, S.MUTED, "SemiBold")
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.add_child(_hint)
	_panel.visible = false


func _line_ok(l: Dictionary) -> bool:
	if l.has("flag") and not Game.flags.has(String(l["flag"])):
		return false
	if l.has("noflag") and Game.flags.has(String(l["noflag"])):
		return false
	return true


func play(lines: Array) -> void:
	_lines = lines.duplicate(true).filter(_line_ok)
	if _lines.is_empty():
		finished.emit("")
		return
	_i = 0
	_last_choice = ""
	active = true
	_panel.visible = true
	Game.paused = true
	_show()


func _show() -> void:
	var l: Dictionary = _lines[_i]
	var who: String = String(l.get("s", ""))
	_speaker_box.visible = who != ""
	_speaker.text = who
	_text.text = String(l.get("t", ""))
	_full = _text.text.length()
	_shown = 0.0
	_text.visible_characters = 0
	S.clear(_choices)
	var ch: Array = l.get("c", [])
	for k in ch.size():
		var row: HBoxContainer = S.hbox(10)
		row.add_child(S.keycap(str(k + 1)))
		row.add_child(S.wrap(S.label(String(ch[k]["t"]), 18, S.TEXT, "SemiBold"), 820))
		_choices.add_child(row)
		S.clickable(row, handle_key.bind(KEY_1 + k))   # v122 Ö7: seçeneğe tıkla
	_choices.visible = false
	_hint.text = "E / Boşluk  ▸" if ch.is_empty() else "1-%d ile seç" % ch.size()
	_layout()


func _layout() -> void:
	var vp: Vector2 = get_viewport().get_visible_rect().size
	_panel.custom_minimum_size = Vector2(minf(980.0, vp.x - 80.0), 0)
	_panel.reset_size()
	_panel.position = Vector2((vp.x - _panel.size.x) / 2.0, vp.y - _panel.size.y - 30.0)


func _process(delta: float) -> void:
	if not active:
		return
	if _shown < float(_full):
		_shown += CPS * delta
		_text.visible_characters = int(_shown)
		if _shown >= float(_full):
			_text.visible_characters = -1
			_choices.visible = true
			_layout()


# v155: şu an konuşan kişinin adı (görev kişileri 3D'de el kol hareketiyle konuşsun diye); kutu kapalıysa "".
func konusan() -> String:
	if not active or _i < 0 or _i >= _lines.size():
		return ""
	return String((_lines[_i] as Dictionary).get("s", ""))


# v122 Ö7: seçenekler görünürken fare serbest kalsın (main._physics_process).
func wants_mouse() -> bool:
	return active and _choices.visible and _choices.get_child_count() > 0


func handle_key(k: int) -> void:
	var l: Dictionary = _lines[_i]
	var ch: Array = l.get("c", [])
	# metin hâlâ yazılıyorsa önce tamamla
	if _shown < float(_full):
		if k == KEY_E or k == KEY_SPACE or k == KEY_ENTER:
			_shown = float(_full)
			_text.visible_characters = -1
			_choices.visible = true
			_layout()
		return
	if ch.is_empty():
		if k == KEY_E or k == KEY_SPACE or k == KEY_ENTER:
			_next()
		return
	var n: int = k - KEY_1
	if n >= 0 and n < ch.size():
		var c: Dictionary = ch[n]
		_last_choice = String(c.get("id", str(n)))
		Game.apply_fx(c.get("fx", {}))
		if c.has("r"):
			_lines.insert(_i + 1, {"s": String(l.get("s", "")), "t": String(c["r"])})
		_next()


func _next() -> void:
	Sfx.play("tik", -10.0)
	_i += 1
	if _i >= _lines.size():
		active = false
		_panel.visible = false
		Game.paused = false
		finished.emit(_last_choice)
	else:
		_show()
