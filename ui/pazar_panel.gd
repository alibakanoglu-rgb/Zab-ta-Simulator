extends CanvasLayer
const S = preload("res://ui/style.gd")
# Pazar/tezgâh denetimi (bazaar sim tadında). Her tezgâhta karar: uygun / uyar / tutanak.
# 1 = kontrol tartısı (gerçek ağırlığı gösterir), 2 = uygun, 3 = uyar, 4 = tutanak.

signal inspected(venue_id: int)

var active := false
var stalls: Array = []
var venue_id := 0
var _cur: Dictionary = {}
var _revealed := false
var last_karar: String = ""                # v126: "uygun" / "uyari" / "tutanak" (inspected sinyalinden önce yazılır)
var _result := ""
var _next_index := 0
var _panel := PanelContainer.new()
var _text := Label.new()
var _opts: VBoxContainer = null           # v122 Ö7: tıklanabilir seçenek satırları


# v122 Ö7: seçenekleri satır olarak yaz (tuş kapağı + metin, fareyle tıklanır). items: [[tuş, metin], ...]
func _set_opts(items: Array) -> void:
	S.clear(_opts)
	for it in items:
		var a: Array = it
		var k: int = int(a[0])
		var row: HBoxContainer = S.hbox(10)
		var cap: String = "E" if k == KEY_E else str(k - KEY_0)
		row.add_child(S.keycap(cap))
		row.add_child(S.wrap(S.label(String(a[1]), 18, S.TEXT, "SemiBold"), 600))
		_opts.add_child(row)
		S.clickable(row, handle_key.bind(k))


func wants_mouse() -> bool:
	return active


func _ready() -> void:
	layer = 18
	stalls = Game.load_dict("res://data/pazar.json").get("stalls", [])
	var sb: StyleBoxFlat = S.box(Color(0.06, 0.07, 0.09, 0.95), 18, 22, Color(1, 0.77, 0.26, 0.5), 1)
	_panel.add_theme_stylebox_override("panel", sb)
	_panel.position = Vector2(290, 120)
	_panel.custom_minimum_size = Vector2(700, 420)
	_text.add_theme_font_size_override("font_size", 19)
	_text.add_theme_font_override("font", S.font("Medium"))
	_text.add_theme_constant_override("line_spacing", 4)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size = Vector2(660, 0)
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vb: VBoxContainer = S.vbox(6)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(_text)
	_opts = S.vbox(4)
	_opts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(_opts)
	_panel.add_child(vb)
	add_child(_panel)
	_panel.visible = false


func open(vid: int) -> void:
	if stalls.is_empty():
		return
	venue_id = vid
	var here: Array = stalls.filter(func(x: Dictionary) -> bool: return String(x.get("bolge", "istanbul")) == Game.region)
	if here.is_empty():
		here = stalls
	_cur = here[_next_index % here.size()]
	_next_index += 1
	_begin()


# v126 F3: 3D'de yüz yüze gelinen tezgâhın kendi kaydıyla aç (world3d/pazar_esnaf3d.gd).
func open_rec(vid: int, rec: Dictionary) -> void:
	if rec.is_empty():
		open(vid)
		return
	venue_id = vid
	_cur = rec
	_begin()


func _begin() -> void:
	last_karar = ""
	_revealed = false
	_result = ""
	active = true
	_panel.visible = true
	Game.paused = true
	_render()


func _render() -> void:
	var c = _cur
	var t = "TEZGÂH DENETİMİ — %s\n\n" % String(c["esnaf"])
	t += "Ürün: %s\nEtiket: %s\n" % [c["urun"], c["etiket"] if bool(c["etiket_var"]) else "YOK"]
	if float(c["tarti"]) > 0.0:
		t += "Esnafın tartısı: %.2f kg\n" % float(c["tarti"])
		if _revealed:
			t += "Kontrol tartısı: %.2f kg\n" % float(c["gercek"])
	t += "\nEsnaf: \"%s\"\n\n" % String(c["laf"])
	var o: Array = []
	if _result != "":
		t += _result
		o.append([KEY_E, "Devam"])
	else:
		if float(c["tarti"]) > 0.0 and not _revealed:
			o.append([KEY_1, "Kontrol tartısında tart"])
		o.append([KEY_2, "Uygun"])
		o.append([KEY_3, "Sözlü uyarı"])
		o.append([KEY_4, "Tutanak yaz"])
	_text.text = t.strip_edges()
	_set_opts(o)


func handle_key(k: int) -> void:
	if _result != "":
		if k == KEY_E or k == KEY_SPACE or k == KEY_ENTER:
			active = false
			_panel.visible = false
			Game.paused = false
			Game.stat("denetim")
			inspected.emit(venue_id)
		return
	var hile = bool(_cur["hile"])
	match k:
		KEY_1:
			if float(_cur["tarti"]) > 0.0:
				_revealed = true
		KEY_2:
			last_karar = "uygun"
			if hile:
				Game.apply_fx({"amir": -1, "vicdan": -1})
				_result = "Uygun dedin. Sonra müşteri şikâyeti geldi: \"Zabıta baktı, yine de eksik çıktı!\""
			else:
				Game.apply_fx({"esnaf": 1})
				_result = "Doğru karar. Esnaf rahatladı, sana bir avuç ikram uzattı (kabul etmedin, galiba)."
		KEY_3:
			last_karar = "uyari"
			Game.apply_fx({"esnaf": 1, "amir": 1 if hile else 0})
			_result = "Uyardın. Esnaf: \"Tamam abi, düzeltiyoruz.\" (Gerçekten düzeltecek mi? Belki.)"
		KEY_4:
			last_karar = "tutanak"
			Sfx.play("duduk", -6.0)
			if hile:
				Game.apply_fx({"amir": 2, "esnaf": -1})
				_result = "Tutanak yerinde! Amir Rıza telsizden: \"Gördüm, aferin.\""
			else:
				Game.apply_fx({"esnaf": -3, "vicdan": -2})
				_result = "Haksız tutanak... Esnaf: \"Ben ne yaptım abi?\" Çarşıda hakkında dedikodu başladı."
	_render()
