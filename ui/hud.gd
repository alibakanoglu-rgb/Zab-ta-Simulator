extends CanvasLayer
# Oyun içi gösterge: sol üst durum kartı, üst orta görev kartı, alt orta etkileşim ipucu.
const S = preload("res://ui/style.gd")

var _time: Label
var _day: Label
var _money: Label
var _energy: ProgressBar
var _stats: Label
var _phone: Label
var _obj_card: PanelContainer
var _obj_title: Label
var _obj_text: Label
var _prompt: PanelContainer
var _prompt_key: PanelContainer
var _prompt_text: Label
var _prompt_sub: Label
var _status: PanelContainer
var _fps: Label   # F3 ile açılan FPS / çizim çağrısı sayacı
var _fps_t: float = 0.0


func _init() -> void:   # düğümler oluşturulur oluşturulmaz hazır (sahneye eklenmeden çağrılsa da)
	layer = 5
	# --- durum kartı
	_status = S.panel(S.CARD, 16, 14)
	_status.position = Vector2(18, 18)
	_status.custom_minimum_size = Vector2(260, 0)
	add_child(_status)
	var v: VBoxContainer = S.vbox(4)
	_status.add_child(v)
	var top: HBoxContainer = S.hbox(10)
	v.add_child(top)
	_time = S.label("08:00", 30, S.TEXT, "Bold")
	top.add_child(_time)
	_day = S.label("", 13, S.MUTED, "Medium")
	_day.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(_day)
	_money = S.label("", 20, S.GOOD, "Bold")
	v.add_child(_money)
	var eh: HBoxContainer = S.hbox(8)
	v.add_child(eh)
	eh.add_child(S.label("Enerji", 12, S.MUTED, "SemiBold"))
	_energy = ProgressBar.new()
	_energy.show_percentage = false
	_energy.custom_minimum_size = Vector2(170, 10)
	_energy.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_energy.add_theme_stylebox_override("background", S.box(Color(0.2, 0.21, 0.25), 5, 0))
	_energy.add_theme_stylebox_override("fill", S.box(Color(1.0, 0.77, 0.26), 5, 0))
	eh.add_child(_energy)
	_stats = S.label("", 13, S.MUTED, "Medium")
	v.add_child(_stats)
	_phone = S.label("", 13, Color(0.45, 0.72, 1.0), "SemiBold")
	v.add_child(_phone)
	# --- görev kartı
	_obj_card = S.panel(S.CARD, 14, 12)
	add_child(_obj_card)
	var ov: VBoxContainer = S.vbox(2)
	_obj_card.add_child(ov)
	_obj_title = S.label("GÖREV", 12, S.ACCENT, "Bold")
	ov.add_child(_obj_title)
	_obj_text = S.wrap(S.label("", 17, S.TEXT, "SemiBold"), 520)
	ov.add_child(_obj_text)
	# --- etkileşim ipucu
	_prompt = S.panel(Color(0.08, 0.09, 0.11, 0.88), 12, 10)
	add_child(_prompt)
	var ph: HBoxContainer = S.hbox(10)
	_prompt.add_child(ph)
	_prompt_key = S.keycap("E")
	_prompt_key.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ph.add_child(_prompt_key)
	var pv: VBoxContainer = S.vbox(0)
	ph.add_child(pv)
	_prompt_text = S.label("", 17, S.TEXT, "SemiBold")
	pv.add_child(_prompt_text)
	_prompt_sub = S.wrap(S.label("", 13, S.MUTED, "Medium"), 420)
	pv.add_child(_prompt_sub)
	# --- FPS sayacı (F3), varsayılan kapalı
	_fps = S.label("", 13, S.GOOD, "SemiBold")
	_fps.visible = false
	add_child(_fps)


# state: time, day, money, energy, stats, unread, objective, prompt, prompt_sub, prompt_key
func toggle_fps() -> void:
	_fps.visible = not _fps.visible
	_fps_t = 0.0


func _process(delta: float) -> void:
	if not _fps.visible:
		return
	_fps_t -= delta
	if _fps_t > 0.0:
		return
	_fps_t = 0.25   # saniyede 4 kez güncelle, titremesin
	var fps: float = Engine.get_frames_per_second()
	var calls: int = int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	var ms: float = 1000.0 / maxf(fps, 1.0)
	_fps.text = "FPS %d  ·  %.1f ms  ·  %d çizim" % [int(fps), ms, calls]
	if fps >= 50.0:
		_fps.add_theme_color_override("font_color", S.GOOD)
	elif fps >= 30.0:
		_fps.add_theme_color_override("font_color", Color(1.0, 0.77, 0.26))
	else:
		_fps.add_theme_color_override("font_color", Color(1.0, 0.4, 0.35))
	var vp: Vector2 = get_viewport().get_visible_rect().size
	_fps.reset_size()
	_fps.position = Vector2(vp.x - _fps.size.x - 18, vp.y - _fps.size.y - 10)


func update_state(st: Dictionary) -> void:
	_time.text = String(st.get("time", ""))
	_day.text = String(st.get("day", ""))
	_money.text = String(st.get("money", ""))
	_energy.value = float(st.get("energy", 0))
	_stats.text = String(st.get("stats", ""))
	var unread: int = int(st.get("unread", 0))
	_phone.text = ("%d okunmamış sohbet  ·  P" % unread) if unread > 0 else ""
	_phone.visible = unread > 0
	var obj: String = String(st.get("objective", ""))
	var bas: bool = obj.begins_with("!")          # v385: başarısız görev kartı (kırmızı başlık)
	if bas:
		obj = obj.substr(1)
	_obj_title.add_theme_color_override("font_color", S.BAD if bas else S.ACCENT)
	var parts: PackedStringArray = obj.split(": ", false, 1)
	if parts.size() == 2:
		_obj_title.text = ("GÖREV BAŞARISIZ  ·  " if bas else "GÖREV  ·  ") + parts[0].to_upper()
		_obj_text.text = parts[1]
	else:
		_obj_title.text = "SERBEST DOLAŞIM"
		_obj_text.text = obj
	var vp: Vector2 = get_viewport().get_visible_rect().size
	_obj_card.reset_size()
	_obj_card.position = Vector2((vp.x - _obj_card.size.x) / 2.0, 18)
	var pt: String = String(st.get("prompt", ""))
	_prompt.visible = pt != ""
	if pt != "":
		_prompt_text.text = pt
		_prompt_sub.text = String(st.get("prompt_sub", ""))
		_prompt_sub.visible = _prompt_sub.text != ""
		var kl: Label = _prompt_key.get_child(0)
		kl.text = String(st.get("prompt_key", "E"))
		_prompt.reset_size()
		_prompt.position = Vector2((vp.x - _prompt.size.x) / 2.0, vp.y - _prompt.size.y - 34)
