extends CanvasLayer
# Telefon (P): gerçekçi akıllı telefon görünümü. Uygulamalar: Dedikodu, Cıvıl, Karelik, Abisor, Skorkolik,
# Bankam, Doyurgan, Trendoş, Başarımlar. İçerik data/phone.json ve data/shop.json'dan gelir.
# Kontrol: 1-9 seç, ↑↓ kaydır, Geri Sil geri, P/Esc kapat.
const S = preload("res://ui/style.gd")

var active: bool = false
var data: Dictionary = {}
var shop: Dictionary = {}
var screen: String = "home"
var chat_key: String = ""
var abisor_answer: String = ""
var shop_msg: String = ""
const MapApp = preload("res://ui/phone_map_app.gd")
const SA = preload("res://world/scooter_agi.gd")   # v119 Ö5e Martaş uygulaması (SA.ENABLED)
const YG = preload("res://systems/yan_gorev.gd")    # v151 G1d Beyaz Hat (YG.ENABLED)
var yan = null                       # v151: main bağlar (systems/yan_gorev.gd örneği)
var apps: Array = []                 # APPS + (varsa) Harita
var player_pos: Vector2 = Vector2.ZERO   # main her kare yazar
var waypoint = null                  # Harita'da işaretlenen hedef (Vector2) ya da null
var waypoint_name: String = ""
var taxi_cb: Callable                # v69: main bağlar (world/taksi.gd call_taxi); Harita'da T
var taxi_info: Callable              # v86 U5c: main bağlar (world/taksi.gd app_info) — BiTaksim uygulaması
var home_page: int = 0               # v86: ana ekran 9'arlı sayfalar, 0 tuşu sayfa çevirir
const PAGE: int = 9
const BITAKSIM_LAF: Array = [
	"Şoför: \"Geliyorum abi, 2 dakika.\" (Bu cümle 1987'den beri 2 dakikadır.)",
	"Şoför: \"Köşedeyim.\" Hangi köşe olduğu belirtilmedi.",
	"Şoför: \"Trafik var abi.\" Haritada trafik yok. Şoför ısrarlı.",
	"Şoför sesli mesaj attı: 47 saniye boyunca korna ve bir türkü.",
	"Şoför: \"Siz mi beni göreceksiniz ben mi sizi?\" Felsefi bir soru.",
]
const APPS: Array = [
	["dedikodu", "Dedikodu", "D", Color(0.13, 0.68, 0.38)],
	["civil", "Cıvıl", "C", Color(0.2, 0.6, 0.95)],
	["karelik", "Karelik", "K", Color(0.85, 0.27, 0.55)],
	["abisor", "Abisor", "A", Color(0.12, 0.45, 0.45)],
	["skor", "Skorkolik", "S", Color(0.18, 0.42, 0.22)],
	["banka", "Bankam", "B", Color(0.16, 0.25, 0.55)],
	["doyurgan", "Doyurgan", "Y", Color(0.88, 0.25, 0.22)],
	["trendos", "Trendoş", "T", Color(0.98, 0.5, 0.12)],
	["basarim", "Başarımlar", "★", Color(0.85, 0.65, 0.15)]]
const AVATAR_COLORS: Array = [Color(0.85, 0.4, 0.3), Color(0.3, 0.55, 0.85), Color(0.35, 0.7, 0.45), Color(0.7, 0.4, 0.8),
	Color(0.9, 0.65, 0.2), Color(0.3, 0.7, 0.75)]

var _frame: PanelContainer
var _screen: PanelContainer
var _status_time: Label
var _header: PanelContainer
var _header_title: Label
var _scroll: ScrollContainer
var _content: VBoxContainer
var _foot: Label


func _init() -> void:   # düğümler oluşturulur oluşturulmaz hazır (sahneye eklenmeden çağrılsa da)
	layer = 15
	data = Game.load_dict("res://data/phone.json")
	shop = Game.load_dict("res://data/shop.json")
	apps = APPS.duplicate()
	if MapApp.ENABLED:
		apps.append(["harita", "Harita", "H", Color(0.18, 0.55, 0.42)])
	apps.append(["bitaksim", "BiTaksim", "Bi", Color(0.98, 0.78, 0.1)])   # v86 U5c
	if SA.ENABLED:
		apps.append(["martas", "Martaş", "Ma", Color(0.15, 0.68, 0.38)])   # v119 Ö5e scooter bul + rezerve et
	if YG.ENABLED:
		apps.insert(0, ["isler", "Beyaz Hat", "İ", Color(0.85, 0.22, 0.2)])   # v151 G1d: ihbar → yan görev
	_frame = PanelContainer.new()
	var fsb: StyleBoxFlat = S.box(Color(0.03, 0.03, 0.04), 46, 12, Color(0.25, 0.26, 0.3), 3)
	fsb.shadow_size = 18
	fsb.shadow_color = Color(0, 0, 0, 0.5)
	_frame.add_theme_stylebox_override("panel", fsb)
	_frame.custom_minimum_size = Vector2(380, 740)
	add_child(_frame)
	_screen = PanelContainer.new()
	_screen.add_theme_stylebox_override("panel", S.box(Color(0.07, 0.08, 0.1), 36, 0))
	_frame.add_child(_screen)
	var col: VBoxContainer = S.vbox(0)
	_screen.add_child(col)
	# durum çubuğu
	var bar: MarginContainer = MarginContainer.new()
	bar.add_theme_constant_override("margin_left", 26)
	bar.add_theme_constant_override("margin_right", 26)
	bar.add_theme_constant_override("margin_top", 14)
	bar.add_theme_constant_override("margin_bottom", 6)
	col.add_child(bar)
	var bh: HBoxContainer = S.hbox(6)
	bar.add_child(bh)
	_status_time = S.label("08:00", 14, S.TEXT, "Bold")
	_status_time.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bh.add_child(_status_time)
	bh.add_child(S.label("Turkcel  LTE  ▮▮▮▯  87%", 12, S.TEXT, "SemiBold"))
	# başlık şeridi
	_header = PanelContainer.new()
	col.add_child(_header)
	_header_title = S.label("", 20, Color.WHITE, "Bold")
	_header.add_child(_header_title)
	# içerik
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(_scroll)
	var pad: MarginContainer = MarginContainer.new()
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for side in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		pad.add_theme_constant_override(side, 14)
	_scroll.add_child(pad)
	_content = S.vbox(10)
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.add_child(_content)
	_foot = S.label("", 11, S.MUTED, "Medium")
	_foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var fm: MarginContainer = MarginContainer.new()
	fm.add_theme_constant_override("margin_bottom", 14)
	fm.add_theme_constant_override("margin_top", 6)
	fm.add_child(_foot)
	col.add_child(fm)
	_frame.visible = false


func toggle() -> void:
	active = not active
	_frame.visible = active
	screen = "home"
	if active:
		_render()


func _process(_d: float) -> void:
	if not active:
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	_frame.position = Vector2(vp.x - 420.0, maxf(10.0, (vp.y - 740.0) / 2.0))
	_status_time.text = Game.clock_text()


# Mesaj görünür mü: baştan açık, görev "msg" adımıyla açılmış ya da bir olay bayrağıyla tetiklenmiş.
func _visible_msg(m: Dictionary) -> bool:
	if bool(m.get("always", false)):
		return true
	if m.has("flag") and Game.flags.has(String(m["flag"])):
		return true
	return m.has("id") and Game.flags.has("msg_" + String(m["id"]))


func _visible_count(k: String) -> int:
	var n = 0
	for m in data["chats"][k]["msgs"]:
		if _visible_msg(m):
			n += 1
	return n


# Okunduğunda görünen mesaj sayısı saklanır; sonra yeni mesaj gelirse sohbet yine "yeni" olur.
func _is_unread(k: String) -> bool:
	return _visible_count(k) > int(Game.flags.get("read_" + k, 0))


func unread_count() -> int:
	var n = 0
	for k in data.get("chats", {}):
		if _is_unread(String(k)):
			n += 1
	if yan != null and yan.yeni_teklif():
		n += 1
	return n


func _chat_keys() -> Array:
	var out: Array = []
	for k in data.get("chats", {}):
		for m in data["chats"][k]["msgs"]:
			if _visible_msg(m):
				out.append(k)
				break
	return out


func handle_key(k: int) -> void:
	if k == KEY_P or k == KEY_ESCAPE:
		toggle()
		return
	if k == KEY_BACKSPACE:
		screen = "home" if screen != "chat" else "dedikodu"
		_render()
		return
	if k == KEY_DOWN or k == KEY_UP:
		_scroll.scroll_vertical += 140 if k == KEY_DOWN else -140
		return
	var n: int = k - KEY_1
	if k == KEY_0:
		n = 9                            # 10. uygulama
	match screen:
		"home":
			var pages: int = (apps.size() + PAGE - 1) / PAGE
			if k == KEY_0:
				home_page = (home_page + 1) % maxi(1, pages)      # v86: sayfa çevir
				Sfx.play("tik", -10.0)
			else:
				var ai: int = home_page * PAGE + n
				if n >= 0 and n < PAGE and ai < apps.size():
					screen = String(apps[ai][0])
					abisor_answer = ""
					shop_msg = ""
		"martas":
			_martas_key(k, n)
		"isler":
			if yan != null and n >= 0 and n < 9:
				shop_msg = yan.telefon_tus(n + 1, self)
		"bitaksim":
			_bitaksim_key(n)
			if screen == "__kapat":
				screen = "home"
				toggle()
				return
		"dedikodu":
			var keys: Array = _chat_keys()
			if n >= 0 and n < keys.size():
				chat_key = String(keys[n])
				Game.flags["read_" + chat_key] = _visible_count(chat_key)
				screen = "chat"
		"doyurgan":
			var fl: Array = shop.get("doyurgan", [])
			if n >= 0 and n < fl.size():
				var it: Dictionary = fl[n]
				var txt: String = "%s geldi. %s" % [it["n"], it["kurye"]]
				if Game.order(int(it["f"]), int(it["dk"]), txt, int(it["e"]), ""):
					shop_msg = "Sipariş alındı: %s (~%d dk)" % [it["n"], int(it["dk"])]
					Sfx.play("para", -6.0)
				else:
					shop_msg = "Bakiye yetersiz. Kurye 'kapıda ödeme var mı' diye sordu, yok."
		"trendos":
			var pl: Array = shop.get("trendos", [])
			if n >= 0 and n < pl.size():
				var pr: Dictionary = pl[n]
				var fid: String = "has_" + String(pr["id"])
				if Game.flags.has(fid):
					shop_msg = "Bu zaten sende var."
				elif Game.order(int(pr["f"]), Game.next_day_10_wait(), "Kargo geldi: %s." % pr["n"], 0, fid):
					shop_msg = "%s sipariş edildi. Yarın 10:00'da kapında." % pr["n"]
					Sfx.play("para", -6.0)
				else:
					shop_msg = "Bakiye yetersiz. Sepette bekletiliyor (sonsuza dek)."
		"harita":
			if k == KEY_T and taxi_cb.is_valid():
				var had: bool = waypoint != null
				taxi_cb.call()
				if had:
					toggle()                    # taksi çağrıldı: telefonu kapat, caddeye bak
				return
			if k == KEY_0:
				if waypoint != null:
					shop_msg = "İşaret kaldırıldı."
				waypoint = null
				waypoint_name = ""
			elif n >= 0 and n < 9:
				var near: Array = MapApp.nearest(player_pos, 9)
				if n < near.size():
					var hv: Dictionary = near[n][1]
					waypoint = Game.venue_pos(hv)
					waypoint_name = String(hv["n"])
					shop_msg = "Hedef işaretlendi: " + waypoint_name
					Sfx.play("tik", -6.0)
		"abisor":
			var qs: Array = data.get("abisor", [])
			if n >= 0 and n < qs.size():
				abisor_answer = String(qs[n]["q"]) + "\n" + String(qs[n]["a"])
	_render()


# ---------- görünüm yardımcıları ----------
func _app(id: String) -> Array:
	for a in apps:
		if String(a[0]) == id:
			return a
	return apps[0]


func _set_header(title: String, c: Color) -> void:
	var sb: StyleBoxFlat = S.box(c, 0, 14)
	sb.shadow_size = 0
	sb.content_margin_left = 22
	_header.add_theme_stylebox_override("panel", sb)
	_header_title.text = title
	_header.visible = title != ""


func _avatar(letter: String, key_s: String) -> PanelContainer:
	var c: Color = AVATAR_COLORS[absi(key_s.hash()) % AVATAR_COLORS.size()]
	var p: PanelContainer = PanelContainer.new()
	var sb: StyleBoxFlat = S.box(c, 22, 0)
	sb.shadow_size = 0
	p.add_theme_stylebox_override("panel", sb)
	p.custom_minimum_size = Vector2(44, 44)
	var l: Label = S.label(letter.substr(0, 1).to_upper(), 18, Color.WHITE, "Bold")
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	p.add_child(l)
	return p


func _card(bg: Color = Color(0.15, 0.16, 0.20, 0.96), radius: int = 14) -> VBoxContainer:
	var p: PanelContainer = PanelContainer.new()
	var sb: StyleBoxFlat = S.box(bg, radius, 12)
	sb.shadow_size = 0
	p.add_theme_stylebox_override("panel", sb)
	_content.add_child(p)
	var v: VBoxContainer = S.vbox(4)
	p.add_child(v)
	return v


func _row(key: int, title: String, sub: String, right: String = "", avatar: String = "") -> void:
	var p: PanelContainer = PanelContainer.new()
	var sb: StyleBoxFlat = S.box(S.CARD2, 14, 10)
	sb.shadow_size = 0
	p.add_theme_stylebox_override("panel", sb)
	_content.add_child(p)
	var h: HBoxContainer = S.hbox(10)
	p.add_child(h)
	if avatar != "":
		h.add_child(_avatar(avatar, title))
	var v: VBoxContainer = S.vbox(1)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(v)
	v.add_child(S.wrap(S.label(title, 15, S.TEXT, "SemiBold"), 190))
	if sub != "":
		v.add_child(S.wrap(S.label(sub, 12, S.MUTED, "Medium"), 190))
	if right != "":
		var r: Label = S.label(right, 13, S.ACCENT, "Bold")
		r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(r)
	if key > 0:
		var kc: PanelContainer = S.keycap(str(key))
		kc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(kc)
	if key >= 1 and key <= 10:
		S.clickable(p, handle_key.bind(KEY_1 + key - 1 if key < 10 else KEY_0))   # v121 Ö7: fareyle seç


func _bubble(who: String, text: String, mine: bool = false) -> void:
	var h: HBoxContainer = S.hbox(0)
	_content.add_child(h)
	var p: PanelContainer = PanelContainer.new()
	var sb: StyleBoxFlat = S.box(Color(0.12, 0.45, 0.3) if mine else Color(0.18, 0.2, 0.24), 16, 10)
	sb.shadow_size = 0
	if mine:
		sb.corner_radius_bottom_right = 4
	else:
		sb.corner_radius_bottom_left = 4
	p.add_theme_stylebox_override("panel", sb)
	var v: VBoxContainer = S.vbox(2)
	p.add_child(v)
	if who != "":
		v.add_child(S.label(who, 12, S.ACCENT, "Bold"))
	v.add_child(S.wrap(S.label(text, 15, S.TEXT, "Medium"), 250))
	if mine:
		var sp: Control = Control.new()
		sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(sp)
	h.add_child(p)


func _render() -> void:
	S.clear(_content)
	_scroll.scroll_vertical = 0
	_foot.text = "1-9 seç  ·  ↑↓ kaydır  ·  Geri Sil geri  ·  P kapat"
	match screen:
		"home":
			_render_home()
		"martas":
			_render_martas()
		"isler":
			_render_isler()
		"bitaksim":
			_render_bitaksim()
		"harita":
			_set_header("Harita", _app("harita")[3])
			if shop_msg != "":
				var ml: Label = S.wrap(S.label(shop_msg, 13, S.ACCENT, "SemiBold"), 300)
				_content.add_child(ml)
			MapApp.render(_content, player_pos, waypoint, _row)
			if taxi_cb.is_valid():
				var tl: String = "T: BiTaksim ile taksi çağır → %s" % waypoint_name if waypoint != null else "T: BiTaksim (önce 1-9 ile hedef işaretle)"
				_content.add_child(S.wrap(S.label(tl, 13, Color(0.98, 0.78, 0.1), "SemiBold"), 300))
		"dedikodu":
			_set_header("Dedikodu", _app("dedikodu")[3])
			var keys: Array = _chat_keys()
			for i in keys.size():
				var ck: String = String(keys[i])
				var c: Dictionary = data["chats"][ck]
				var last: String = ""
				for m in c["msgs"]:
					if _visible_msg(m):
						last = String(m["t"])
				if last.length() > 60:
					last = last.substr(0, 58) + "…"
				_row(i + 1, String(c["n"]) + ("  ●" if _is_unread(ck) else ""), last, "", String(c["n"]))
		"chat":
			var c2: Dictionary = data["chats"][chat_key]
			_set_header(String(c2["n"]), _app("dedikodu")[3])
			for m in c2["msgs"]:
				if _visible_msg(m):
					_bubble(String(m["from"]), String(m["t"]), String(m["from"]) == Game.hero)
		"civil":
			_set_header("Cıvıl", _app("civil")[3])
			var gd: Array = data.get("gundem", [])
			if not gd.is_empty():
				var tv: VBoxContainer = _card(Color(0.12, 0.2, 0.3))
				tv.add_child(S.label("GÜNDEM  ·  %d. gün" % Game.day, 12, Color(0.5, 0.8, 1.0), "Bold"))
				for i in mini(3, gd.size()):
					var g: Dictionary = gd[(Game.day * 3 + i) % gd.size()]
					tv.add_child(S.label(String(g["u"]), 13, Color(0.6, 0.85, 1.0), "Bold"))
					tv.add_child(S.wrap(S.label(String(g["t"]), 14, S.TEXT, "Medium"), 300))
			for p in data.get("civil", []):
				if _visible_msg(p):
					var cv: VBoxContainer = _card()
					var hh: HBoxContainer = S.hbox(8)
					cv.add_child(hh)
					hh.add_child(_avatar(String(p["u"]).substr(1, 1), String(p["u"])))
					hh.add_child(S.label(String(p["u"]), 14, S.TEXT, "Bold"))
					cv.add_child(S.wrap(S.label(String(p["t"]), 15, S.TEXT, "Medium"), 300))
		"karelik":
			_set_header("Karelik", _app("karelik")[3])
			for p in data.get("karelik", []):
				if _visible_msg(p):
					var kv: VBoxContainer = _card(S.CARD2, 16)
					kv.add_child(S.label(String(p["u"]), 14, S.TEXT, "Bold"))
					var ph: PanelContainer = PanelContainer.new()
					var h: int = absi(String(p["t"]).hash())
					var pc: Color = Color.from_hsv(float(h % 360) / 360.0, 0.45, 0.65)
					ph.add_theme_stylebox_override("panel", S.box(pc, 10, 0))
					ph.custom_minimum_size = Vector2(300, 150)
					kv.add_child(ph)
					kv.add_child(S.label("♥ %d beğeni" % ((String(p["t"]).length() * 7) % 900 + 12), 13, Color(1.0, 0.45, 0.55), "Bold"))
					kv.add_child(S.wrap(S.label(String(p["t"]), 14, S.TEXT, "Medium"), 300))
		"abisor":
			_set_header("Abisor  ·  yapay zekâ (galiba)", _app("abisor")[3])
			if abisor_answer != "":
				var qa: PackedStringArray = abisor_answer.split("\n", false, 1)
				_bubble(Game.hero, qa[0], true)
				if qa.size() > 1:
					_bubble("Abisor", qa[1], false)
			var qs: Array = data.get("abisor", [])
			for i in qs.size():
				_row(i + 1, String(qs[i]["q"]), "")
		"skor":
			_set_header("Skorkolik", _app("skor")[3])
			var sv: VBoxContainer = _card()
			sv.add_child(S.wrap(S.label(_skor_text(), 13, S.TEXT, "Medium"), 300))
			_foot.text = "Kurgusal lig, gerçek bahis yok  ·  Geri Sil geri"
		"banka":
			_set_header("Bankam", _app("banka")[3])
			var bc: VBoxContainer = _card(Color(0.16, 0.28, 0.62), 18)
			bc.add_child(S.label("Vadesiz hesap", 13, Color(0.8, 0.86, 1.0), "SemiBold"))
			bc.add_child(S.label("%s ₺" % Game.fmt(Game.money), 30, Color.WHITE, "Bold"))
			bc.add_child(S.label("Kredi kartı borcu: %s ₺" % Game.fmt(Game.debt), 13, Color(1.0, 0.8, 0.8), "SemiBold"))
			_row(0, "Maaş", "Ayın 15'i", "+%s ₺" % Game.fmt(Game.SALARY))
			_row(0, "Kira", "Ayın 1'i", "-%s ₺" % Game.fmt(Game.rent))
			_row(0, "Kart asgari ödeme", "Ayın 20'si", "%20")
			if Game.rent_due > 0:
				_row(0, "Ödenmemiş kira", "Kapı kilitli olabilir", "-%s ₺" % Game.fmt(Game.rent_due))
			elif Game.money < Game.rent:
				_row(0, "Uyarı", "Kira için para yetmiyor. Ev sahibi bunu hissediyor.", "")
		"doyurgan":
			_set_header("Doyurgan  ·  %s ₺" % Game.fmt(Game.money), _app("doyurgan")[3])
			if shop_msg != "":
				_card(Color(0.2, 0.3, 0.22)).add_child(S.wrap(S.label(shop_msg, 14, S.TEXT, "SemiBold"), 300))
			var fl: Array = shop.get("doyurgan", [])
			for i in fl.size():
				_row(i + 1, String(fl[i]["n"]), "~%d dk  ·  enerji +%d" % [int(fl[i]["dk"]), int(fl[i]["e"])], "%d ₺" % int(fl[i]["f"]))
			if not Game.orders.is_empty():
				_row(0, "Yolda", "%d sipariş geliyor" % Game.orders.size(), "")
		"trendos":
			_set_header("Trendoş  ·  %s ₺" % Game.fmt(Game.money), _app("trendos")[3])
			if shop_msg != "":
				_card(Color(0.3, 0.22, 0.12)).add_child(S.wrap(S.label(shop_msg, 14, S.TEXT, "SemiBold"), 300))
			var pl: Array = shop.get("trendos", [])
			for i in pl.size():
				var owned: String = "  (sende)" if Game.flags.has("has_" + String(pl[i]["id"])) else ""
				_row(i + 1, String(pl[i]["n"]) + owned, String(pl[i]["etki"]), "%d ₺" % int(pl[i]["f"]))
		"basarim":
			var acik: int = 0
			for a in Game.achievements:
				if Game.flags.has("ach_" + String(a["id"])):
					acik += 1
			_set_header("Başarımlar  %d/%d" % [acik, Game.achievements.size()], _app("basarim")[3])
			for a in Game.achievements:
				var on: bool = Game.flags.has("ach_" + String(a["id"]))
				_row(0, ("🏆 " if on else "🔒 ") + String(a["ad"]), String(a["acik"]))


# v86 U5c BiTaksim: 1 çağır, 2 hedef seç (Harita), 3 şoföre yaz, 4 iptal bilgisi.
func _bitaksim_key(n: int) -> void:
	match n:
		0:
			if not taxi_cb.is_valid():
				shop_msg = "BiTaksim bu bölgede hizmet vermiyor."
				return
			var had: bool = waypoint != null
			var st0: int = _taxi_state()
			taxi_cb.call()
			if had and st0 == 0:
				screen = "__kapat"             # taksi çağrıldı: telefonu kapat, caddeye bak
		1:
			screen = "harita"
			shop_msg = "Hedefi seç (1-9), sonra Geri Sil ile BiTaksim'e dön ya da burada T'ye bas."
		2:
			if _taxi_state() == 1 or _taxi_state() == 2:
				shop_msg = String(BITAKSIM_LAF[randi() % BITAKSIM_LAF.size()])
			else:
				shop_msg = "Yolda bir taksin yok. Şoförler seni özlemedi."
		3:
			shop_msg = "İptal etmek için taksiye hiç binme; 90 saniye sonra şoför iptal eder. İptal ücreti: kırık kalp."


func _taxi_state() -> int:
	if not taxi_info.is_valid():
		return 0
	var inf: Dictionary = taxi_info.call(waypoint)
	return int(inf.get("state", 0))


func _render_bitaksim() -> void:
	_set_header("BiTaksim", _app("bitaksim")[3])
	var inf: Dictionary = {}
	if taxi_info.is_valid():
		inf = taxi_info.call(waypoint)
	var stt: int = int(inf.get("state", 0))
	var durum: Array = ["Taksi yok — çağırabilirsin.", "Taksin yolda, köşeyi dönüyor.", "Taksin kapıda, dörtlüler yanıyor. Yanına git, E.",
		"Yolculuktasın.", "Taksi gitti."]
	var v: VBoxContainer = _card(Color(0.3, 0.26, 0.08))
	v.add_child(S.wrap(S.label(String(durum[clampi(stt, 0, 4)]), 15, Color(0.98, 0.85, 0.3), "Bold"), 300))
	var hedef: String = waypoint_name if waypoint != null else "seçilmedi"
	v.add_child(S.wrap(S.label("Hedef: " + hedef, 13, S.TEXT, "SemiBold"), 300))
	if inf.has("price") and int(inf["price"]) > 0:
		v.add_child(S.wrap(S.label("Tahmini ücret: %d ₺  ·  ~%d dk" % [int(inf["price"]), int(inf.get("mins", 0))], 13, S.TEXT, "SemiBold"), 300))
	v.add_child(S.wrap(S.label("Şoför: Recep (4.2 ★)  ·  Plaka 34 TKS 34", 12, S.MUTED, "Medium"), 300))
	if shop_msg != "":
		_content.add_child(S.wrap(S.label(shop_msg, 13, S.ACCENT, "SemiBold"), 300))
	_row(1, "Taksi çağır", "İşaretli hedefe, en yakın caddeye gelir", "")
	_row(2, "Hedef seç", "Harita'yı açar (yakındaki yerler)", "")
	_row(3, "Şoföre yaz", "\"Neredesiniz?\"", "")
	_row(4, "İptal nasıl olur?", "Merak edenler için", "")


func _render_isler() -> void:
	_set_header("Beyaz Hat — Zabıta İhbar", _app("isler")[3])
	if yan == null:
		return
	yan.teklif_goruldu()
	var v: VBoxContainer = _card(Color(0.32, 0.1, 0.1))
	v.add_child(S.wrap(S.label(yan.telefon_ust(), 14, Color(1.0, 0.86, 0.8), "SemiBold"), 300))
	if shop_msg != "":
		_content.add_child(S.wrap(S.label(shop_msg, 13, S.ACCENT, "SemiBold"), 300))
	for r in yan.telefon_satirlar():
		_row(int(r[0]), String(r[1]), String(r[2]), "")


func _render_home() -> void:
	_set_header("", Color.BLACK)
	var clock: Label = S.label(Game.clock_text(), 54, Color.WHITE, "Bold")
	clock.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_content.add_child(clock)
	var date: Label = S.label("%s  ·  %d. gün" % [Game.weekday_name(), Game.day], 14, S.MUTED, "SemiBold")
	date.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_content.add_child(date)
	var grid: GridContainer = GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_theme_constant_override("v_separation", 16)
	var center: CenterContainer = CenterContainer.new()
	center.add_child(grid)
	_content.add_child(center)
	var unread: int = unread_count()
	var pages: int = (apps.size() + PAGE - 1) / PAGE
	home_page = clampi(home_page, 0, maxi(0, pages - 1))
	for i in range(home_page * PAGE, mini(apps.size(), home_page * PAGE + PAGE)):
		var a: Array = apps[i]
		var cell: VBoxContainer = S.vbox(4)
		var icon: PanelContainer = PanelContainer.new()
		var sb: StyleBoxFlat = S.box(a[3], 18, 0)
		sb.shadow_size = 4
		icon.add_theme_stylebox_override("panel", sb)
		icon.custom_minimum_size = Vector2(70, 70)
		var il: Label = S.label(String(a[2]), 30, Color.WHITE, "ExtraBold")
		il.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		il.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		icon.add_child(il)
		cell.add_child(icon)
		var name_l: Label = S.label("%d  %s" % [i - home_page * PAGE + 1, a[1]], 12, S.TEXT, "SemiBold")
		name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cell.add_child(name_l)
		if String(a[0]) == "dedikodu" and unread > 0:
			name_l.text += "  (%d)" % unread
			name_l.add_theme_color_override("font_color", Color(0.45, 0.9, 0.55))
		grid.add_child(cell)
		var hk: int = i - home_page * PAGE + 1
		S.clickable(cell, handle_key.bind(KEY_1 + hk - 1))   # v121 Ö7: uygulamaya tıkla
	if pages > 1:
		var pl: Label = S.label("0  diğer sayfa  (%d/%d)" % [home_page + 1, pages], 13, S.MUTED, "SemiBold")
		pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_content.add_child(pl)


# Haftalık fikstür: hafta numarasına göre sabit tohumla üretilir (her oynayışta aynı).
# Dönüş: [[ev, deplasman, ev golü, dep golü], ...]
func _week_results(w: int, clubs: Array) -> Array:
	var rng = RandomNumberGenerator.new()
	rng.seed = 1000 + w
	var order = clubs.duplicate()
	for i in range(order.size() - 1, 0, -1):
		var j = rng.randi_range(0, i)
		var tmp = order[i]
		order[i] = order[j]
		order[j] = tmp
	var out: Array = []
	for i in range(0, order.size() - 1, 2):
		out.append([order[i], order[i + 1], rng.randi_range(0, 4), rng.randi_range(0, 3)])
	return out


func _skor_text() -> String:
	var clubs: Array = data.get("kulupler", [])
	var week = (Game.day - 1) / 7
	var t = ""
	# puan durumu: oynanmış tüm haftalar
	var pts: Dictionary = {}
	var played_weeks = week + (1 if Game.is_match_night() else 0)
	for c in clubs:
		pts[c] = 0
	for w in played_weeks:
		for m in _week_results(w, clubs):
			if int(m[2]) > int(m[3]):
				pts[m[0]] += 3
			elif int(m[2]) < int(m[3]):
				pts[m[1]] += 3
			else:
				pts[m[0]] += 1
				pts[m[1]] += 1
	var table = clubs.duplicate()
	table.sort_custom(func(a, b) -> bool: return int(pts[a]) > int(pts[b]))
	t += "— Puan durumu (%d hafta) —\n" % played_weeks
	for i in table.size():
		t += "%d. %s  %d\n" % [i + 1, table[i], int(pts[table[i]])]
	t += "\n"
	for w in [week - 1, week]:
		if w < 0:
			continue
		var played: bool = w < week or Game.is_match_night()
		t += ("— %d. hafta (sonuçlar) —\n" if played else "— %d. hafta (Pazar 19:00) —\n") % (w + 1)
		for m in _week_results(w, clubs):
			if played:
				t += "%s %d - %d %s\n" % [m[0], int(m[2]), int(m[3]), m[1]]
			else:
				t += "%s - %s\n" % [m[0], m[1]]
		t += "\n"
	return t


# ---------- v119 Ö5e: Martaş (kiralık scooter) ----------
const YON8: Array = ["doğu", "kuzeydoğu", "kuzey", "kuzeybatı", "batı", "güneybatı", "güney", "güneydoğu"]


func _martas_key(k: int, n: int) -> void:
	if k == KEY_0:
		if not SA.rez.is_empty():
			SA.unreserve()
			if waypoint_name.begins_with("Martaş"):
				waypoint = null
				waypoint_name = ""
			shop_msg = "Rezervasyon iptal edildi. Scooter rahatladı."
		return
	var free: Array = SA.nearest_free(player_pos, 6)
	if n < 0 or n >= free.size():
		return
	var c: Dictionary = free[n][1]
	SA.reserve(c)
	waypoint = Vector2(c["p"])
	waypoint_name = "Martaş scooter'ı (rezerve)" if int(c["brand"]) == 0 else "BinBen scooter'ı (rezerve)"
	shop_msg = "%s %d dakika senin. Haritada ve minimapte yol çizildi; halka ve yazı başında." % [String(SA.BRAND[int(c["brand"])]), SA.REZ_MIN]
	Sfx.play("tik", -6.0)


func _render_martas() -> void:
	_set_header("Martaş", _app("martas")[3])
	_foot.text = "1-6 rezerve et + yol çiz  ·  0 iptal  ·  Geri Sil geri"
	if shop_msg != "":
		_content.add_child(S.wrap(S.label(shop_msg, 13, S.ACCENT, "SemiBold"), 300))
	if not SA.rez.is_empty():
		var rp2: Vector2 = SA.rez["p"]
		var rl: String = "REZERVE: %s · %d m · %d dk kaldı (0: iptal)" % [String(SA.BRAND[int(SA.rez["brand"])]),
			int(rp2.distance_to(player_pos) / 8.0), SA.rez_left()]
		_content.add_child(S.wrap(S.label(rl, 14, Color(0.55, 0.95, 0.65), "Bold"), 300))
	var free: Array = SA.nearest_free(player_pos, 6)
	if free.is_empty():
		_content.add_child(S.wrap(S.label("Çevrede kiralık scooter görünmüyor. Biraz yürü, uygulama \"Bölgeye scooter dağıtılıyor\" diyor.", 14, S.MUTED, "Medium"), 300))
		return
	for i in free.size():
		var c: Dictionary = free[i][1]
		var d: float = float(free[i][0])
		var away: Vector2 = Vector2(c["p"]) - player_pos
		var oi: int = int(round(fposmod(atan2(-away.y, away.x), TAU) / (TAU / 8.0))) % 8
		var nm: String = String(SA.BRAND[int(c["brand"])])
		if is_same(c, SA.rez):
			nm += "  · REZERVE"
		var sub: String = "Şarj %%%d  ·  %s yönünde  ·  açılış %d ₺, dk %d ₺" % [int(c["charge"]), String(YON8[oi]), SA.OPEN_FEE, SA.MIN_FEE]
		_row(i + 1, nm, sub, "%d m" % int(d / 8.0), nm)
	_content.add_child(S.wrap(S.label("İpucu: scooter'a binince W gaz, S fren; hızlıyken kaldırımda yayalara dikkat.", 12, S.MUTED, "Medium"), 300))
