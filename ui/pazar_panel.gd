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
var _result := ""
var _next_index := 0
var _panel := PanelContainer.new()
var _text := Label.new()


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
	_panel.add_child(_text)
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
	if _result != "":
		t += _result + "\n\n[E] devam"
	else:
		if float(c["tarti"]) > 0.0 and not _revealed:
			t += "1) Kontrol tartısında tart\n"
		t += "2) Uygun\n3) Sözlü uyarı\n4) Tutanak yaz"
	_text.text = t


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
			if hile:
				Game.apply_fx({"amir": -1, "vicdan": -1})
				_result = "Uygun dedin. Sonra müşteri şikâyeti geldi: \"Zabıta baktı, yine de eksik çıktı!\""
			else:
				Game.apply_fx({"esnaf": 1})
				_result = "Doğru karar. Esnaf rahatladı, sana bir avuç ikram uzattı (kabul etmedin, galiba)."
		KEY_3:
			Game.apply_fx({"esnaf": 1, "amir": 1 if hile else 0})
			_result = "Uyardın. Esnaf: \"Tamam abi, düzeltiyoruz.\" (Gerçekten düzeltecek mi? Belki.)"
		KEY_4:
			Sfx.play("duduk", -6.0)
			if hile:
				Game.apply_fx({"amir": 2, "esnaf": -1})
				_result = "Tutanak yerinde! Amir Rıza telsizden: \"Gördüm, aferin.\""
			else:
				Game.apply_fx({"esnaf": -3, "vicdan": -2})
				_result = "Haksız tutanak... Esnaf: \"Ben ne yaptım abi?\" Çarşıda hakkında dedikodu başladı."
	_render()
