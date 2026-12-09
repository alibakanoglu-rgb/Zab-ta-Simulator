extends Control
# v120 Ö6: GTA tarzı harita modu (M / Tab). Eski tam harita (mapview + ui/map_pins.gd) korunur; bu katman onun
# görünümünü yönetir ve üstüne çizer:
#  - fare tekerleği: imlecin altındaki nokta sabit kalarak yakınlaş/uzaklaş (1×–12×); +/- tuşları da olur
#  - sağ tık basılı sürükle ya da WASD/oklar: kaydır;  Boşluk: oyuncuya dön
#  - sol tık: hedef (waypoint) koy → minimapte yürüme yolu (ui/route_line.gd) ve 3D'de hedef işareti; mekânın
#    üstüne tıklarsan o mekân, mevcut hedefin üstüne tıklarsan hedef kalkar; 0: hedefi kaldır
#  - 1-6: katmanlar (mekânlar, toplu taşıma, caddeler, scooter, görev/ihbar, semt adları), sol kenarda liste
#  - uzaktan semt adları büyük; yakınlaşınca cadde ve mekân adları
#  - oyuncu yön oku, kuzey işareti, ölçek çubuğu, imleç altındaki mekânın adı
#  - F ya da /: mekân ara (yaz → ↑↓ seç → Enter hedef yap, Esc çık)
# Bağlantı: main.gd (_toggle_map → open(), _on_key → handle_key(), fare yakalama map_open iken kapalı).
# KAPATMA: ENABLED = false → v119'daki sabit tam harita (1-2-3 detay seviyesi).

const ENABLED: bool = true
const Cats = preload("res://cats.gd")
const SEMT = preload("res://world3d/semt3d.gd")
const HAS = preload("res://ui/harita_ara_sokak.gd")   # v274
const Z_MIN: float = 1.0
const Z_MAX: float = 12.0
const LAYERS: Array = [["mekan", "Mekânlar"], ["toplu", "Toplu taşıma"], ["cadde", "Caddeler"], ["scooter", "Scooter"],
	["gorev", "Görev / ihbar / hedef"], ["semt", "Semt adları"]]
const TR_FROM: Array = ["ç", "ğ", "ı", "ö", "ş", "ü", "â", "î", "û", "Ç", "Ğ", "İ", "I", "Ö", "Ş", "Ü"]
const TR_TO: Array = ["c", "g", "i", "o", "s", "u", "a", "i", "u", "c", "g", "i", "i", "o", "s", "u"]
const GOLD: Color = Color("ffd54a")

var main = null
var zoom: float = 1.0
var center: Vector2 = Vector2.ZERO          # harita pikseli (karo) cinsinden ekran ortası
var layers: Dictionary = {"mekan": true, "toplu": true, "cadde": true, "scooter": true, "gorev": true, "semt": true}
var searching: bool = false
var query: String = ""
var results: Array = []                      # venue sözlükleri
var _sel: int = 0
var _drag: bool = false
var _mouse: Vector2 = Vector2.ZERO
var _hover: Dictionary = {}
var _rect: Rect2 = Rect2()
var _s: float = 1.0                          # ekran pikseli / karo


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_NONE


func open() -> void:
	var vp: Vector2 = get_viewport().get_visible_rect().size
	center = main.player.position / Game.WORLD_SCALE
	var hy = _hayalet()
	if hy != null:
		center = hy.focus_px() / Game.WORLD_SCALE      # v367: hayalette harita kameranın üstünde açılır
	zoom = 2.5
	searching = false
	_hover = {}
	_mouse = vp / 2.0
	layout()


func _base_scale() -> float:
	var vp: Vector2 = get_viewport().get_visible_rect().size
	return minf(vp.x / Game.map_size.x, vp.y / Game.map_size.y) * 0.94


func _clamp_center() -> void:
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var half: Vector2 = vp / 2.0 / _s
	var ms: Vector2 = Game.map_size
	center.x = clampf(center.x, minf(half.x, ms.x / 2.0), maxf(ms.x - half.x, ms.x / 2.0))
	center.y = clampf(center.y, minf(half.y, ms.y / 2.0), maxf(ms.y - half.y, ms.y / 2.0))


func layout() -> void:
	if main == null:
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	position = Vector2.ZERO
	size = vp
	_s = _base_scale() * zoom
	_clamp_center()
	_rect = Rect2(vp / 2.0 - center * _s, Game.map_size * _s)
	main.map_bg.size = vp
	main.map_tex.position = _rect.position
	main.map_tex.size = _rect.size
	var mp = main.map_pins
	mp.size = vp
	mp.map_rect = _rect
	mp.level = 1 if zoom < 1.8 else (2 if zoom < 3.5 else 3)
	mp.player_pct = main.player.position / Game.world_size * 100.0
	mp.target = main.nav_target() if bool(layers["gorev"]) else null
	mp.scooters = main.scooter_agi.list() if main.scooter_agi.ENABLED and bool(layers["scooter"]) else []
	mp.show_venues = bool(layers["mekan"])
	mp.show_transit = bool(layers["toplu"])
	mp.show_roads = bool(layers["cadde"])
	mp.show_task = bool(layers["gorev"])
	mp.queue_redraw()
	queue_redraw()


func _to_screen(m: Vector2) -> Vector2:
	return _rect.position + m * _s


func _to_map(sp: Vector2) -> Vector2:
	return (sp - _rect.position) / _s


func _venue_map(v: Dictionary) -> Vector2:
	return Vector2(float(v["x"]) / 100.0 * Game.map_size.x, float(v["y"]) / 100.0 * Game.map_size.y)


func _zoom_at(sp: Vector2, f: float) -> void:
	var before: Vector2 = _to_map(sp)
	zoom = clampf(zoom * f, Z_MIN, Z_MAX)
	_s = _base_scale() * zoom
	var vp: Vector2 = get_viewport().get_visible_rect().size
	center = before - (sp - vp / 2.0) / _s
	layout()


func _venue_under(sp: Vector2, rad: float) -> Dictionary:
	if not bool(layers["mekan"]):
		return {}
	var lvl: int = int(main.map_pins.level)
	var best: float = rad
	var out: Dictionary = {}
	for v in Game.venues:
		if int(v["t"]) > lvl:
			continue
		var d: float = _to_screen(_venue_map(v)).distance_to(sp)
		if d < best:
			best = d
			out = v
	return out


# v185+ D4b: bugünün nöbetçi eczaneleri (gün + bölge başına önbellek). Kaynak: world3d/ic_sablon/eczane_ici3d.gd nobetci().
const NOBET_ENABLED: bool = true
const ECZ = preload("res://world3d/ic_sablon/eczane_ici3d.gd")
var _nb_key: String = ""
var _nb: Array = []


func _nobetciler() -> Array:
	var key: String = "%s|%d|%d" % [Game.region, Game.day, Game.venues.size()]
	if key == _nb_key:
		return _nb
	_nb_key = key
	_nb = []
	if main == null or main.w3d == null or main.w3d.mekan == null or not main.w3d.mekan.has_method("ic_tur_of"):
		return _nb
	for v in Game.venues:
		if String(main.w3d.mekan.ic_tur_of(v)) == "eczane" and ECZ.nobetci(v):
			_nb.append(v)
	return _nb


func _set_wp(world: Vector2, nm: String) -> void:
	main.phone.waypoint = world
	main.phone.waypoint_name = nm
	Sfx.play("tik", -6.0)
	layout()


func _clear_wp() -> void:
	if main.phone.waypoint != null:
		main.phone.waypoint = null
		main.phone.waypoint_name = ""
		Sfx.play("tik", -10.0, 0.8)
	layout()


func _gui_input(event: InputEvent) -> void:
	if not ENABLED or main == null:
		return
	var mb = event as InputEventMouseButton
	if mb != null:
		_mouse = mb.position
		if mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			_zoom_at(mb.position, 1.2)
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_zoom_at(mb.position, 1.0 / 1.2)
		elif mb.button_index == MOUSE_BUTTON_RIGHT:
			_drag = mb.pressed
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			_click(mb.position)
		accept_event()
		return
	var mm = event as InputEventMouseMotion
	if mm != null:
		_mouse = mm.position
		if _drag:
			center -= mm.relative / _s
			layout()
		else:
			var hv: Dictionary = _venue_under(mm.position, 12.0)
			if hv != _hover:
				_hover = hv
				queue_redraw()
		accept_event()


# v367: hayalet modu açıksa (ve HARITA_ON) hayalet düğümü, değilse null.
func _hayalet():
	if main == null or main.w3d == null or main.w3d.hayalet == null:
		return null
	var hy = main.w3d.hayalet
	if hy.on and hy.HARITA_ON:
		return hy
	return null


func _click(sp: Vector2) -> void:
	var hy = _hayalet()
	if hy != null:
		var hm: Vector2 = _to_map(sp)
		if hm.x < 0.0 or hm.y < 0.0 or hm.x >= Game.map_size.x or hm.y >= Game.map_size.y:
			return
		hy.uc(hm * Game.WORLD_SCALE)                 # v367: hayalette sol tık = oraya uç, harita kapanır
		Sfx.play("tik", -8.0)
		main._toggle_map()
		return
	var wp = main.phone.waypoint
	if wp != null and _to_screen(Vector2(wp) / Game.WORLD_SCALE).distance_to(sp) < 14.0:
		_clear_wp()
		return
	var v: Dictionary = _venue_under(sp, 12.0)
	if not v.is_empty():
		_set_wp(Game.venue_pos(v), String(v["n"]))
		return
	var m: Vector2 = _to_map(sp)
	if m.x < 0.0 or m.y < 0.0 or m.x >= Game.map_size.x or m.y >= Game.map_size.y:
		return
	_set_wp(m * Game.WORLD_SCALE, "İşaretli nokta")


static func fold(s: String) -> String:
	var o: String = s
	for i in TR_FROM.size():
		o = o.replace(String(TR_FROM[i]), String(TR_TO[i]))
	return o.to_lower()


func _search() -> void:
	results = []
	_sel = 0
	var q: String = fold(query.strip_edges())
	if q.length() < 2:
		queue_redraw()
		return
	var pp: Vector2 = main.player.position
	var hits: Array = []
	for v in Game.venues:
		var f: String = fold(String(v["n"]))
		var at: int = f.find(q)
		if at < 0:
			continue
		var score: float = Game.venue_pos(v).distance_to(pp) / 8.0 + (0.0 if at == 0 else 400.0)
		hits.append([score, v])
	hits.sort_custom(func(a, b) -> bool: return float(a[0]) < float(b[0]))
	for h in hits.slice(0, 8):
		results.append(h[1])
	queue_redraw()


# true: tuş harita modunda kullanıldı (main başka bir şey yapmasın).
func handle_key(k: int) -> bool:
	if not ENABLED or main == null:
		return false
	if searching:
		if k == KEY_ESCAPE:
			searching = false
		elif k == KEY_ENTER or k == KEY_KP_ENTER:
			if _sel < results.size():
				var v: Dictionary = results[_sel]
				center = _venue_map(v)
				zoom = maxf(zoom, 4.0)
				_set_wp(Game.venue_pos(v), String(v["n"]))
				searching = false
		elif k == KEY_BACKSPACE:
			query = query.substr(0, maxi(0, query.length() - 1))
			_search()
		elif k == KEY_DOWN:
			_sel = mini(_sel + 1, maxi(0, results.size() - 1))
		elif k == KEY_UP:
			_sel = maxi(_sel - 1, 0)
		elif k >= KEY_A and k <= KEY_Z:
			query += String.chr(k).to_lower()
			_search()
		elif k == KEY_SPACE:
			query += " "
			_search()
		elif k >= KEY_0 and k <= KEY_9:
			query += String.chr(k)
			_search()
		queue_redraw()
		return true
	var pan: float = 90.0 / _s
	match k:
		KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6:
			var key: String = String(LAYERS[k - KEY_1][0])
			layers[key] = not bool(layers[key])
			Sfx.play("tik", -10.0)
			layout()
			return true
		KEY_0:
			_clear_wp()
			return true
		KEY_F, KEY_SLASH:
			searching = true
			query = ""
			results = []
			queue_redraw()
			return true
		KEY_SPACE:
			center = main.player.position / Game.WORLD_SCALE
			var hy = _hayalet()
			if hy != null:
				center = hy.focus_px() / Game.WORLD_SCALE
			layout()
			return true
		KEY_EQUAL, KEY_PLUS, KEY_KP_ADD, KEY_E:
			_zoom_at(get_viewport().get_visible_rect().size / 2.0, 1.25)
			return true
		KEY_MINUS, KEY_KP_SUBTRACT, KEY_Q:
			_zoom_at(get_viewport().get_visible_rect().size / 2.0, 0.8)
			return true
		KEY_W, KEY_UP:
			center.y -= pan
		KEY_S, KEY_DOWN:
			center.y += pan
		KEY_A, KEY_LEFT:
			center.x -= pan
		KEY_D, KEY_RIGHT:
			center.x += pan
		_:
			return false
	layout()
	return true


func _draw() -> void:
	if main == null:
		return
	var font: Font = ThemeDB.fallback_font
	var vp: Vector2 = size
	# semt adları: uzakta büyük ve belirgin, yakında küçük ve soluk
	if bool(layers["semt"]):
		SEMT._load()
		var fs: int = int(clampf(26.0 - zoom * 1.4, 13.0, 24.0))
		var al: float = clampf(1.15 - zoom * 0.07, 0.35, 0.9)
		for e in SEMT._list:
			var ea: Array = e
			var r: Rect2i = ea[0]
			var nm: String = String((ea[1] as Dictionary).get("ad", ""))
			if nm == "":
				continue
			var c: Vector2 = _to_screen(Vector2(r.position) + Vector2(r.size) / 2.0)
			if c.x < -200 or c.y < -50 or c.x > vp.x + 200 or c.y > vp.y + 50:
				continue
			var tw: float = font.get_string_size(nm.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			draw_string_outline(font, c - Vector2(tw / 2.0, 0), nm.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5, Color(0, 0, 0, al * 0.8))
			draw_string(font, c - Vector2(tw / 2.0, 0), nm.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1.0, 0.97, 0.88, al))
	# yakınlaşınca: cadde adları ve 2.-3. kademe mekân adları
	if zoom >= 3.0:
		var dolu: Array = []                    # v274: yazı kutuları (ara sokak adı çakışmasın)
		for r2 in Game.routes:
			var k2: String = String(r2["k"])
			if (k2 == "yol" or k2 == "kopru") and not bool(layers["cadde"]):
				continue
			if (k2 == "ray" or k2 == "vapur" or k2 == "metrobus") and not bool(layers["toplu"]):
				continue
			if k2 == "dis":
				continue
			var pts: Array = r2["pts"]
			if pts.size() < 2:
				continue
			var mid: Array = pts[pts.size() / 2]
			var prv: Array = pts[maxi(0, pts.size() / 2 - 1)]
			var a: Vector2 = _to_screen(Vector2(float(prv[0]), float(prv[1])))
			var b: Vector2 = _to_screen(Vector2(float(mid[0]), float(mid[1])))
			if b.x < 0 or b.y < 0 or b.x > vp.x or b.y > vp.y:
				continue
			var ang: float = (b - a).angle()
			if ang > PI / 2.0:
				ang -= PI
			elif ang < -PI / 2.0:
				ang += PI
			var nm2: String = String(r2["n"]).get_slice(" (", 0)
			draw_set_transform(b, ang, Vector2.ONE)
			var tw2: float = font.get_string_size(nm2, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
			draw_string_outline(font, Vector2(-tw2 / 2.0, -6), nm2, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 4, Color(0, 0, 0, 0.85))
			draw_string(font, Vector2(-tw2 / 2.0, -6), nm2, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(String(r2["c"])).lightened(0.3))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			var hx: float = tw2 / 2.0 * absf(cos(ang)) + 12.0 * absf(sin(ang))
			var hy: float = tw2 / 2.0 * absf(sin(ang)) + 12.0 * absf(cos(ang))
			dolu.append(Rect2(b - Vector2(hx, hy), Vector2(hx, hy) * 2.0))
		if bool(layers["cadde"]):
			HAS.ciz(self, main, zoom, _s, _rect, vp, dolu)   # v274 ara sokak adları (ui/harita_ara_sokak.gd ENABLED)
		if bool(layers["mekan"]) and zoom >= 4.5:
			for v in Game.venues:
				var t: int = int(v["t"])
				if t == 1 or t > int(main.map_pins.level):
					continue
				var vp2: Vector2 = _to_screen(_venue_map(v))
				if vp2.x < 0 or vp2.y < 0 or vp2.x > vp.x or vp2.y > vp.y:
					continue
				draw_string_outline(font, vp2 + Vector2(8, 4), String(v["n"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, 4, Color(0, 0, 0, 0.8))
				draw_string(font, vp2 + Vector2(8, 4), String(v["n"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.92, 0.92, 0.92))
	# v185+ D4b: bugünün nöbetçi eczaneleri (yeşil artı); mekân katmanıyla açılır
	if bool(layers["mekan"]) and NOBET_ENABLED:
		for nv in _nobetciler():
			var np: Vector2 = _to_screen(_venue_map(nv))
			if np.x < -20 or np.y < -20 or np.x > vp.x + 20 or np.y > vp.y + 20:
				continue
			draw_circle(np, 9.0, Color(0, 0, 0, 0.6))
			draw_circle(np, 7.5, Color(0.12, 0.7, 0.35))
			draw_rect(Rect2(np - Vector2(1.5, 5.0), Vector2(3.0, 10.0)), Color.WHITE)
			draw_rect(Rect2(np - Vector2(5.0, 1.5), Vector2(10.0, 3.0)), Color.WHITE)
			if zoom >= 2.5:
				var nn: String = "Nöbetçi: " + String(nv["n"])
				draw_string_outline(font, np + Vector2(11, -6), nn, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, 4, Color(0, 0, 0, 0.85))
				draw_string(font, np + Vector2(11, -6), nn, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.55, 1.0, 0.65))
	# oyuncu yön oku
	var pp: Vector2 = _to_screen(main.player.position / Game.WORLD_SCALE)
	var hd: Vector2 = main.heading
	if hd.length() < 0.01:
		hd = Vector2.UP
	hd = hd.normalized()
	var sd: Vector2 = Vector2(-hd.y, hd.x)
	var tri: PackedVector2Array = PackedVector2Array([pp + hd * 16.0, pp - hd * 9.0 + sd * 10.0, pp - hd * 4.0, pp - hd * 9.0 - sd * 10.0])
	draw_colored_polygon(tri, Color(0.1, 0.1, 0.1))
	var tri2: PackedVector2Array = PackedVector2Array([pp + hd * 12.0, pp - hd * 6.5 + sd * 7.5, pp - hd * 2.5, pp - hd * 6.5 - sd * 7.5])
	draw_colored_polygon(tri2, Color(0.35, 0.75, 1.0))
	# v367: hayalet kamera işareti (turkuaz halka + bakış yönü)
	var hyk = _hayalet()
	if hyk != null:
		var gp: Vector2 = _to_screen(hyk.focus_px() / Game.WORLD_SCALE)
		var gd: Vector2 = main.w3d.forward_px()
		draw_circle(gp, 13.0, Color(0, 0, 0, 0.7))
		draw_arc(gp, 11.0, 0.0, TAU, 28, Color(0.3, 1.0, 0.95), 3.0)
		draw_line(gp, gp + gd * 24.0, Color(0, 0, 0, 0.8), 5.0)
		draw_line(gp, gp + gd * 24.0, Color(0.3, 1.0, 0.95), 3.0)
		draw_string_outline(font, gp + Vector2(15, -10), "Kamera", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 4, Color(0, 0, 0, 0.85))
		draw_string(font, gp + Vector2(15, -10), "Kamera", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.3, 1.0, 0.95))
	# kuzey işareti
	var nc: Vector2 = Vector2(vp.x - 60.0, vp.y - 120.0)
	draw_circle(nc, 22.0, Color(0, 0, 0, 0.6))
	draw_colored_polygon(PackedVector2Array([nc + Vector2(0, -16), nc + Vector2(7, 4), nc + Vector2(-7, 4)]), Color(0.9, 0.2, 0.2))
	draw_string(font, nc + Vector2(-5, 17), "K", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.WHITE)
	# ölçek çubuğu (1 karo = 6 m)
	var mpp: float = 6.0 / _s
	var nice: float = 50.0
	for cand in [50.0, 100.0, 200.0, 250.0, 500.0, 1000.0, 2000.0]:
		nice = float(cand)
		if nice / mpp >= 90.0:
			break
	var bl: float = nice / mpp
	var bo: Vector2 = Vector2(vp.x - 40.0 - bl, vp.y - 60.0)
	draw_rect(Rect2(bo - Vector2(8, 22), Vector2(bl + 16, 34)), Color(0, 0, 0, 0.55))
	draw_line(bo, bo + Vector2(bl, 0), Color.WHITE, 3.0)
	draw_line(bo, bo + Vector2(0, -6), Color.WHITE, 2.0)
	draw_line(bo + Vector2(bl, 0), bo + Vector2(bl, -6), Color.WHITE, 2.0)
	var stx: String = "%d m" % int(nice) if nice < 1000.0 else "%.0f km" % (nice / 1000.0)
	draw_string(font, bo + Vector2(bl / 2.0 - 16, -8), stx, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.WHITE)
	# katman listesi (sol kenar)
	var ly: float = 60.0
	draw_rect(Rect2(10, ly - 26, 230, 34 + LAYERS.size() * 24), Color(0, 0, 0, 0.6))
	draw_string(font, Vector2(20, ly - 4), "KATMANLAR", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, GOLD)
	for i in LAYERS.size():
		var on: bool = bool(layers[String(LAYERS[i][0])])
		var yy: float = ly + 22.0 + float(i) * 24.0
		draw_rect(Rect2(20, yy - 13, 16, 16), Color(0.35, 0.8, 0.45) if on else Color(0.3, 0.3, 0.3))
		draw_string(font, Vector2(44, yy), "%d  %s" % [i + 1, String(LAYERS[i][1])], HORIZONTAL_ALIGNMENT_LEFT, -1, 15,
			Color.WHITE if on else Color(0.6, 0.6, 0.6))
	# hedef bilgisi
	if main.phone.waypoint != null:
		var wd: float = Vector2(main.phone.waypoint).distance_to(main.player.position) / 8.0
		var wt: String = "HEDEF: %s · %s  (0: kaldır)" % [String(main.phone.waypoint_name), "%d m" % int(wd) if wd < 1000.0 else "%.1f km" % (wd / 1000.0)]
		draw_rect(Rect2(10, ly + 30 + LAYERS.size() * 24, 380, 30), Color(0, 0, 0, 0.6))
		draw_string(font, Vector2(20, ly + 51 + LAYERS.size() * 24), wt, HORIZONTAL_ALIGNMENT_LEFT, 360, 14, GOLD)
	# imleç altındaki mekân
	if not _hover.is_empty() and not searching:
		var ht: String = "%s  ·  %s" % [String(_hover["n"]), String(_hover.get("z", String(_hover["c"])))]
		var hw: float = font.get_string_size(ht, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
		var hp: Vector2 = _mouse + Vector2(16, -12)
		draw_rect(Rect2(hp - Vector2(6, 18), Vector2(hw + 12, 26)), Color(0, 0, 0, 0.8))
		draw_string(font, hp, ht, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Cats.color_of(String(_hover["c"])).lightened(0.4))
	# arama kutusu
	if searching:
		var bw: float = 460.0
		var bx: float = (vp.x - bw) / 2.0
		draw_rect(Rect2(bx, 40, bw, 44 + results.size() * 26), Color(0.02, 0.03, 0.05, 0.92))
		draw_string(font, Vector2(bx + 14, 68), "Ara: " + query + "_", HORIZONTAL_ALIGNMENT_LEFT, bw - 28, 18, GOLD)
		for i2 in results.size():
			var rv: Dictionary = results[i2]
			var ry: float = 98.0 + float(i2) * 26.0
			if i2 == _sel:
				draw_rect(Rect2(bx + 6, ry - 19, bw - 12, 25), Color(1.0, 0.84, 0.29, 0.25))
			var rd: float = Game.venue_pos(rv).distance_to(main.player.position) / 8.0
			draw_string(font, Vector2(bx + 14, ry), String(rv["n"]), HORIZONTAL_ALIGNMENT_LEFT, bw - 110, 15, Color.WHITE)
			draw_string(font, Vector2(bx + bw - 90, ry), "%d m" % int(rd) if rd < 1000.0 else "%.1f km" % (rd / 1000.0), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.7, 0.7, 0.7))
		if query.length() >= 2 and results.is_empty():
			draw_string(font, Vector2(bx + 14, 98), "Bulunamadı.", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.7, 0.7, 0.7))
	# alt ipucu
	var hint: String = "Tekerlek/+−: yakınlaş  ·  Sağ tık sürükle / WASD: kaydır  ·  Sol tık: hedef koy  ·  1-6 katman  ·  F: ara  ·  Boşluk: bana dön  ·  M: kapat"
	if searching:
		hint = "Yaz: mekân adı  ·  ↑↓ seç  ·  Enter: hedef yap  ·  Esc: aramayı kapat"
	elif _hayalet() != null:
		hint = "HAYALET  ·  Sol tık: oraya uç  ·  Tekerlek: yakınlaş  ·  Sağ tık sürükle / WASD: kaydır  ·  F: ara  ·  Boşluk: kameraya dön  ·  M: kapat"
	var hw2: float = font.get_string_size(hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
	draw_rect(Rect2((vp.x - hw2) / 2.0 - 10, vp.y - 34, hw2 + 20, 26), Color(0, 0, 0, 0.6))
	draw_string(font, Vector2((vp.x - hw2) / 2.0, vp.y - 15), hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(0.92, 0.92, 0.92))
