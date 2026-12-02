extends CanvasLayer
const S = preload("res://ui/style.gd")
# Ek iş: hafta sonu pazar tezgâhı (bazaar sim tadında). Müşteri teklif verir:
# 1 kabul, 2 pazarlık (%15 fazlası, başarı şansı teklife ve esnaf sevgisine bağlı), 3 ret.

var active := false
var cfg: Dictionary = {}
var _queue: Array = []
var _cur: Dictionary = {}
var _income := 0
var _log := ""
var _step := 0
var _done := false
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
	cfg = Game.load_dict("res://data/esnaf_modu.json")
	var sb: StyleBoxFlat = S.box(Color(0.06, 0.07, 0.09, 0.95), 18, 22, Color(1, 0.77, 0.26, 0.5), 1)
	_panel.add_theme_stylebox_override("panel", sb)
	_panel.position = Vector2(290, 100)
	_panel.custom_minimum_size = Vector2(700, 440)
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


func open() -> bool:
	var cost = int(cfg.get("maliyet", 400))
	if Game.money < cost:
		Game.toast.emit("Malzeme için %d ₺ lazım. Pazar sermayesiz olmaz." % cost)
		return false
	Game.money -= cost
	Game.stat("harcama", cost)
	_income = 0
	_step = 0
	_done = false
	_log = "Malzeme alındı: -%d ₺\n" % cost
	_queue.clear()
	var prods: Array = cfg.get("urunler", {}).get(Game.region, cfg.get("urunler", {}).get("istanbul", []))
	var cust: Array = cfg.get("musteriler", [])
	for i in int(cfg.get("musteri_sayisi", 6)):
		var pr: Dictionary = prods[randi() % prods.size()]
		var c: Dictionary = cust[randi() % cust.size()]
		var offer = int(round(float(pr["f"]) * randf_range(0.6, 1.1)))
		_queue.append({"s": c["s"], "t": String(c["t"]).replace("{u}", String(pr["n"])).replace("{o}", str(offer)), "f": int(pr["f"]), "o": offer})
	active = true
	_panel.visible = true
	Game.paused = true
	_next()
	return true


func _next() -> void:
	if _step == 3:
		var sp: Array = cfg.get("surprizler", [])
		if not sp.is_empty():
			var z: Dictionary = sp[randi() % sp.size()]
			_income += int(z["para"])
			Game.apply_fx({"esnaf": int(z["esnaf"])})
			_log += "Sürpriz: %s\n" % z["t"]
	if _queue.is_empty():
		_finish()
		return
	_cur = _queue.pop_front()
	_step += 1
	_render()


func _render() -> void:
	var t = "PAZAR TEZGÂHI (ek iş) — Kasa: %d ₺\n\n" % _income
	var o: Array = []
	if _done:
		t += _log
		o.append([KEY_E, "Kapat"])
	else:
		t += "%s: \"%s\"\n(Ürünün piyasa fiyatı: %d ₺)\n\n" % [_cur["s"], _cur["t"], int(_cur["f"])]
		t += _log
		o.append([KEY_1, "Kabul et (%d ₺)" % int(_cur["o"])])
		o.append([KEY_2, "Pazarlık: %d ₺ iste" % int(round(float(_cur["f"]) * 1.15))])
		o.append([KEY_3, "Reddet"])
	_text.text = t.strip_edges()
	_set_opts(o)


func handle_key(k: int) -> void:
	if _done:
		if k == KEY_E or k == KEY_SPACE or k == KEY_ENTER or k == KEY_ESCAPE:
			active = false
			_panel.visible = false
			Game.paused = false
		return
	match k:
		KEY_1:
			_income += int(_cur["o"])
			_log += "✔ %s: %d ₺\n" % [_cur["s"], int(_cur["o"])]
			_next()
		KEY_2:
			var ask = int(round(float(_cur["f"]) * 1.15))
			# teklif piyasaya yakınsa ve esnaf sevgin yüksekse pazarlık tutar
			var chance = clampf(float(_cur["o"]) / float(_cur["f"]) - 0.35 + Game.esnaf * 0.01, 0.1, 0.9)
			if randf() < chance:
				_income += ask
				_log += "🤝 %s pazarlığa razı: %d ₺\n" % [_cur["s"], ask]
				Sfx.play("para", -8.0)
			else:
				_log += "✖ %s 'pahalı' deyip gitti.\n" % _cur["s"]
			_next()
		KEY_3:
			_log += "– %s gönderildi.\n" % _cur["s"]
			_next()


func _finish() -> void:
	_done = true
	var cost = int(cfg.get("maliyet", 400))
	Game.money += _income
	Game.advance_minutes(int(cfg.get("sure_dk", 90)))
	Game.energy = maxi(0, Game.energy - 10)
	Game.stat("tezgah")
	var net = _income - cost
	_log += "\nGün sonu: kasa %d ₺, net %s%d ₺. %s" % [_income, "+" if net >= 0 else "", net, "Ay sonuna katkı!" if net > 0 else "Pazar bazen böyle."]
	Game.apply_fx({"esnaf": 1})
	_render()
