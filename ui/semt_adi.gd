extends CanvasLayer
# v50 H10b: Semt adı. Oyuncu yeni bir semte girince (data/semtler.json, world3d/semt3d.gd) sağ altta GTA tarzı büyük
# semt adı ve altında kısa karakter notu belirir, birkaç saniyede solar. Aynı semte gidip gelince tekrar çıkmaz
# (30 sn bekleme). Bölge değişince şehir adı da yazılır.
# KAPATMA: ENABLED = false → semt adı gösterilmez.

const ENABLED: bool = true
const S = preload("res://ui/style.gd")
const SEMT = preload("res://world3d/semt3d.gd")
const SHOW: float = 4.5

var main
var _box: VBoxContainer
var _title: Label
var _sub: Label
var _cur: String = ""
var _t: float = 0.0
var _show: float = 0.0
var _seen: Dictionary = {}                  # ad → son gösterim (sn)
var _clock: float = 0.0


func _init() -> void:
	layer = 5
	_box = VBoxContainer.new()
	_box.alignment = BoxContainer.ALIGNMENT_END
	_box.modulate.a = 0.0
	add_child(_box)
	_title = S.label("", 40, S.TEXT, "Bold")
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_title.add_theme_constant_override("outline_size", 10)
	_title.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	_box.add_child(_title)
	_sub = S.label("", 16, S.ACCENT, "SemiBold")
	_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_sub.add_theme_constant_override("outline_size", 6)
	_sub.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	_box.add_child(_sub)


func _process(delta: float) -> void:
	if not ENABLED or main == null:
		return
	_clock += delta
	if _show > 0.0:
		_show -= delta
		var a: float = clampf(minf((SHOW - _show) * 3.0, _show * 1.2), 0.0, 1.0)
		_box.modulate.a = a
		var vp: Vector2 = get_viewport().get_visible_rect().size
		_box.reset_size()
		_box.position = Vector2(vp.x - _box.size.x - 36.0, vp.y - _box.size.y - 150.0)
	elif _box.modulate.a > 0.0:
		_box.modulate.a = 0.0
	_t -= delta
	if _t > 0.0:
		return
	_t = 1.0
	if Game.paused:
		return
	var p: Vector2 = main.player.position
	var sm: Dictionary = SEMT.at(int(floor(p.x / 48.0)), int(floor(p.y / 48.0)))
	var ad: String = String(sm.get("ad", "")) if not sm.is_empty() else ""
	if ad == _cur:
		return
	_cur = ad
	if ad == "":
		return
	if _seen.has(ad) and _clock - float(_seen[ad]) < 30.0:
		return
	_seen[ad] = _clock
	_title.text = ad
	_sub.text = String(sm.get("not", ""))
	_show = SHOW
