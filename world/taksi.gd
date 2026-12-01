extends Node
# v69 U5: BiTaksim — telefondan taksi çağırma.
#  - Telefon → Harita'da hedef işaretle (1-9) → T: "BiTaksim ile taksi çağır". En yakın caddede (≤45 m) sarı taksi
#    yol boyunca yavaşlayarak gelir, durur, dörtlülerini yakar.
#  - Taksiye yaklaşıp E → pazarlık menüsü: taksimetre, pazarlık, "kısa yol", vazgeç. Fiyat mesafeye göre
#    (açılış OPEN ₺ + PER_KM ₺/km); şoför mizahı. Yolculuk: kararan ekranda taksi içi, taksimetre sayar, şoför laf
#    atar; hedefin yanında inersin, saat ilerler.
#  - v79 U5b: sokaktaki sarı taksilere el kaldırma → world/taksi_el.gd (kendi ENABLED'ı).
#  - v108 Ö2c: yolculuk artık gerçek: taksi yol ağında hedefe sürer, oyuncu arka koltukta (state 5) →
#    world/taksi_surus.gd (ENABLED; kapalıysa eski kararan ekran) + world3d/taksi_ici3d.gd (iç mekân, V).
# KAPATMA: ENABLED = false → telefonda T seçeneği çıkmaz, taksi gelmez.

const ENABLED: bool = true
const VM = preload("res://world3d/vehicle_mesh.gd")
const TRota = preload("res://world/taksi_rota.gd")   # v86 U5c yol ağında köşe dönerek geliş (ENABLED)
const PX: float = 8.0
const ROAD: int = 5
const OPEN: int = 40
const PER_KM: float = 28.0
const SEARCH_M: float = 45.0
const SOFOR: Array = [
	"Şoför: \"Bu saatte köprü kilit abi, ben sana sahilden çekeyim.\" Sahil de kilitti.",
	"Şoför: \"Ben 30 yıllık şoförüm, navigasyon bana yol mu öğretecek?\" Navigasyon sustu.",
	"Şoför radyoyu açtı; spor programında üç kişi aynı anda bağırıyor. Şoför dördüncü oldu.",
	"Şoför dikiz aynasından: \"Zabıta mısın? Benim kayınço da zabıta. Tanırsın belki, Remzi.\"",
	"Şoför: \"Bozuk var mı abi? Yok mu? Ben de yok.\" Bir süre ikiniz de yola baktınız.",
	"Şoför trafikte kalınca ön camdan dışarı eğildi: \"Kardeşim ne oluyor orada?\" Kimse bilmiyordu.",
	"Şoför: \"Ben aslında mühendisim.\" Sonraki on dakika hayat hikâyesi.",
]
const BOZUK: Array = [
	"Şoför taksimetreye vurdu: \"Bu bazen hızlı sayıyor, kafasına göre.\"",
	"Taksimetre açıldığı an 40 ₺ gösterdi. Sen daha kapıyı kapatmadın.",
]

var main
var state: int = 0                          # 0 yok, 1 geliyor, 2 bekliyor, 3 yolculuk ekranı, 4 gidiyor, 5 yolculuk (sürüş)
var riding: bool = false                    # v108: oyuncu taksinin içinde (state 5)
var surus = null                            # v108: world/taksi_surus.gd
var dest: Vector2 = Vector2.ZERO
var dest_name: String = ""
var taxi_cb: Callable                       # phone.gd çağırır
var _node: Node3D
var _mat: ShaderMaterial
var _lamp: MeshInstance3D
var _b: Vector2 = Vector2.ZERO              # durma noktası (px)
var _d: Vector2 = Vector2.ZERO              # gidiş yönü
var _s: float = 0.0                         # durma noktasına göre (m)
var _v: float = 0.0
var _wait_t: float = 0.0
var _t: float = 0.0
var _price: int = 0
var _mins: int = 0
var _route: PackedVector2Array = PackedVector2Array()   # v86: geliş yolu (px), boşsa düz geliş
var _rlen: float = 0.0
var _rs: float = 0.0                         # yolda alınan (m)
var el = null                               # v79 U5b: world/taksi_el.gd (sokakta el kaldırma)


func setup(m) -> void:
	main = m
	taxi_cb = call_taxi
	el = preload("res://world/taksi_el.gd").new()       # v79 U5b: sokakta el kaldırma (el.ENABLED)
	add_child(el)
	el.setup(self)
	surus = preload("res://world/taksi_surus.gd").new()   # v108 Ö2c: gerçek yolculuk (surus.ENABLED)
	surus.taksi = self
	add_child(surus)


# v79: mesafeye göre [ücret ₺, süre dk]
func quote(from: Vector2, to: Vector2) -> Array:
	var km: float = from.distance_to(to) / PX / 1000.0 * 1.35        # sokaklar dolambaçlı
	return [OPEN + int(round(km * PER_KM)), maxi(4, int(round(km / 22.0 * 60.0)) + 3)]


# v86 U5c: telefondaki BiTaksim uygulaması için durum ve fiyat tahmini (wp: işaretli hedef ya da null).
func app_info(wp) -> Dictionary:
	var out: Dictionary = {"state": (3 if state == 5 else state) if ENABLED else 0}   # v108: 5 = yolculuk (telefonda "Yolculuktasın")
	if not ENABLED or main == null:
		return out
	if state == 1 or state == 2:
		out["price"] = _price
		out["mins"] = _mins
	elif wp != null:
		var q: Array = quote(main.player.position, wp)
		out["price"] = int(q[0])
		out["mins"] = int(q[1])
	return out


# v79 U5b: sokakta durdurulan taksi (taksi_el.gd) hedefi seçince aynı pazarlık menüsü. false = BiTaksim meşgul.
func street_offer(to: Vector2, nm: String) -> bool:
	if not ENABLED or state != 0:
		return false
	_make_node()
	dest = to
	dest_name = nm
	var q: Array = quote(main.player.position, to)
	_price = int(q[0])
	_mins = int(q[1])
	_offer_menu()
	return true


func _make_node() -> void:
	if _node != null or main.w3d == null:
		return
	_node = Node3D.new()
	_node.name = "BiTaksim"
	_node.visible = false
	main.w3d.add_child(_node)
	var body: MeshInstance3D = MeshInstance3D.new()
	body.mesh = VM.sedan(true)
	_mat = (main.w3d.veh_mat as ShaderMaterial).duplicate() as ShaderMaterial
	_mat.set_shader_parameter("body_fallback", Vector3(0.98, 0.78, 0.1))
	body.material_override = _mat
	_node.add_child(body)
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	VM.box(st, Vector3(0, 1.66, 0.1), Vector3(0.7, 0.2, 0.26), Color(0.95, 0.95, 0.9, 1.0))    # TAKSİ tepe lambası
	_lamp = MeshInstance3D.new()
	_lamp.mesh = st.commit()
	_lamp.material_override = _mat
	_node.add_child(_lamp)
	var lab: Label3D = Label3D.new()
	lab.text = "BiTaksim"
	lab.font_size = 28
	lab.pixel_size = 0.004
	lab.modulate = Color(0.1, 0.1, 0.1)
	lab.outline_size = 0
	lab.position = Vector3(0, 1.66, 0.235)
	_node.add_child(lab)
	var lab2: Label3D = Label3D.new()
	lab2.text = "BiTaksim"
	lab2.font_size = 28
	lab2.pixel_size = 0.004
	lab2.modulate = Color(0.1, 0.1, 0.1)
	lab2.outline_size = 0
	lab2.position = Vector3(0, 1.66, -0.035)
	lab2.rotation.y = PI
	_node.add_child(lab2)


func _road_run(b: Vector2, d: Vector2, maxm: float) -> float:
	var m: float = 0.0
	while m < maxm:
		if Game.tile_type(b + d * (m + 6.0) * PX) != ROAD:
			break
		m += 6.0
	return m


# Telefon (Harita, T): işaretli hedefe taksi çağır.
func call_taxi() -> void:
	if not ENABLED or main == null:
		return
	if main.phone.waypoint == null:
		main._on_toast("BiTaksim: \"Nereye gideceğinizi seçin.\" Önce Harita'da bir hedef işaretle (1-9).")
		return
	if state != 0:
		main._on_toast("BiTaksim: \"Taksiniz zaten yolda. Şoför trafikte, el sallıyor.\"")
		return
	if main.car.driving or main.tram.riding or main.vapur.riding or main.dolmus.riding or main.otobus.riding:
		main._on_toast("BiTaksim: \"Şu an zaten bir araçtasınız. Taksi taksiye binmez.\"")
		return
	_make_node()
	var me: Vector2 = main.player.position
	var best: Vector2 = Vector2.INF
	var bd: float = 1e18
	var r: float = 2.0
	while r <= SEARCH_M and best == Vector2.INF:
		for a in 16:
			var q: Vector2 = me + Vector2.from_angle(float(a) * TAU / 16.0) * r * PX
			if Game.tile_type(q) == ROAD:
				var dq: float = q.distance_to(me)
				if dq < bd:
					bd = dq
					best = q
		r += 3.0
	if best == Vector2.INF:
		main._on_toast("BiTaksim: \"Bulunduğunuz yere araç giremiyor.\" Bir caddeye çık ve yeniden çağır.")
		return
	# en uzun yol koşusu olan eksen boyunca gelir
	var dirs: Array = [Vector2.RIGHT, Vector2.LEFT, Vector2.DOWN, Vector2.UP]
	var bestd: Vector2 = Vector2.RIGHT
	var run: float = -1.0
	for dv in dirs:
		var back: float = _road_run(best, -(dv as Vector2), 60.0)
		if back > run:
			run = back
			bestd = dv
	_b = best
	_d = bestd
	_s = -maxf(run, 12.0)
	_v = 11.0
	_route = TRota.route(best)
	_rlen = TRota.length(_route) / PX
	_rs = 0.0
	if _route.size() >= 2 and _rlen > 20.0:
		var ld: Vector2 = _route[_route.size() - 1] - _route[_route.size() - 2]
		_d = Vector2(signf(ld.x), 0.0) if absf(ld.x) >= absf(ld.y) else Vector2(0.0, signf(ld.y))   # eksene oturt (kalkış düz)
		_s = 0.0
	else:
		_route = PackedVector2Array()
	dest = main.phone.waypoint
	dest_name = String(main.phone.waypoint_name)
	var qt: Array = quote(me, dest)
	_price = int(qt[0])
	_mins = int(qt[1])
	state = 1
	_wait_t = 0.0
	_node.visible = true
	if not _route.is_empty():
		_node.rotation = Vector3(0.0, main.w3d.yaw_of(_route[1] - _route[0]), 0.0)
	_place()
	Sfx.play("tik", -6.0)
	main._on_toast("BiTaksim: \"Taksiniz yola çıktı. Şoför: Recep (4.2 ★). Plaka: 34 TKS 34. Tahmini ücret: %d ₺.\"" % _price)


func _place() -> void:
	if _node == null:
		return
	var p: Vector2 = _b + _d * _s * PX
	var W3 = main.w3d
	if state == 1 and not _route.is_empty():
		var sm: Array = TRota.sample(_route, _rs * PX)
		p = sm[0]
		var ty: float = W3.yaw_of(sm[1])
		_node.position = W3.p3(p, 0.0)
		_node.rotation = Vector3(0.0, lerp_angle(_node.rotation.y, ty, 0.18), 0.0)   # köşede yumuşak dönüş
		return
	_node.position = W3.p3(p, 0.0)
	_node.rotation = Vector3(0.0, W3.yaw_of(_d), 0.0)


func _process(delta: float) -> void:
	if not ENABLED or main == null or state == 0 or Game.paused:
		return
	if _mat != null:
		_mat.set_shader_parameter("night", float(main.w3d.night_k))
	_t += delta
	match state:
		1:
			var arrived: bool = false
			if not _route.is_empty():
				var rem2: float = _rlen - _rs
				_v = minf(8.5, sqrt(2.0 * 2.0 * maxf(rem2, 0.0)) + 0.5)
				_rs = minf(_rlen, _rs + _v * delta)
				arrived = _rlen - _rs <= 0.02
			else:
				var rem: float = -_s
				_v = minf(11.0, sqrt(2.0 * 2.0 * maxf(rem, 0.0)) + 0.5)
				_s = minf(0.0, _s + _v * delta)
				arrived = _s >= -0.02
			if arrived:
				_route = PackedVector2Array()
				_s = 0.0
				state = 2
				_wait_t = 0.0
				Sfx.play("korna", -8.0, 1.2)
				main._on_toast("Taksin geldi: sarı, dörtlüleri yanıyor, şoför camı indirdi. Yanına git, E ile bin.")
		2:
			_wait_t += delta
			if _wait_t > 90.0:
				main._on_toast("BiTaksim: \"Şoför 90 saniye bekledi ve iptal etti. İptal ücreti: kalbin kırıldı.\"")
				_drive_off()
		5:
			surus.tick(delta)                  # v108: konum ve yönü sürüş verir
		4:
			_v = minf(12.0, _v + 2.0 * delta)
			_s += _v * delta
			if _s > 70.0 or Game.tile_type(_b + _d * _s * PX) != ROAD:
				state = 0
				_node.visible = false
	if _lamp != null:
		_lamp.visible = state != 5 and (state != 4 or int(_t * 2.0) % 2 == 0)   # v108: müşteri varken tepe lambası söner
	if state != 0 and state != 5:
		_place()


func _drive_off() -> void:
	state = 4
	_v = 2.0


func _near() -> bool:
	return state == 2 and main.player.position.distance_to(_b) < 7.0 * PX


func key_e() -> bool:
	if ENABLED and main != null and state == 5:
		surus.menu()                            # v108: yolculukta E = şoföre seslen
		return true
	if ENABLED and main != null and state == 0 and el != null:
		return el.key_e()
	if not ENABLED or main == null or not _near():
		return false
	_offer_menu()
	return true


func _offer_menu() -> void:
	var meter: int = _price
	var offer: int = int(round(float(meter) * 0.7 / 5.0)) * 5
	main.menu.open("BiTaksim — %s (tahmini %d ₺, ~%d dk)" % [dest_name, meter, _mins], [
		{"t": "Taksimetre açılsın (~%d ₺)" % meter, "cb": _go.bind(0)},
		{"t": "Pazarlık: \"Abi %d olur mu?\"" % offer, "cb": _go.bind(1)},
		{"t": "\"Kısa yoldan gidelim, navigasyon bende\"", "cb": _go.bind(2)},
		{"t": "Vazgeç (şoför bir şey demeyecek ama yüzü diyecek)", "cb": _cancel},
	])


func _cancel() -> void:
	main._on_toast("Şoför camı kapattı: \"Hayırlı işler.\" Ses tonu hiç hayırlı değildi.")
	_drive_off()


func _go(mode: int) -> void:
	var price: int = _price
	var mins: int = _mins
	var pre: String = ""
	var fx: int = -1                            # v108: pazarlıkta anlaşılan sabit fiyat
	var mk: float = 1.0                         # v108: taksimetre katsayısı
	match mode:
		0:
			if randf() < 0.3:
				price = int(round(float(price) * 1.2))
				mk = 1.2
				pre = String(BOZUK[randi() % BOZUK.size()]) + " "
		1:
			if randf() < 0.5:
				price = int(round(float(price) * 0.7 / 5.0)) * 5
				fx = price
				pre = "Şoför iç çekti: \"Hadi bismillah, siftah.\" "
			else:
				price = int(round(float(price) * 1.1))
				mk = 1.1
				pre = "Şoför: \"Abi o fiyata köprüye bile çıkmam. Taksimetre açıyorum, kısa yoldan götürürüm.\" Götürmedi. "
		2:
			if randf() < 0.5:
				price = int(round(float(price) * 0.9))
				mk = 0.9
				mins = maxi(3, int(float(mins) * 0.8))
				pre = "Navigasyonu dinledi! Ara sokaklardan uçtu, bir pazar tezgâhının dibinden geçti. "
			else:
				price = int(round(float(price) * 1.25))
				mk = 1.25
				mins = int(float(mins) * 1.4)
				pre = "Şoför: \"Ben bu şehri bilirim.\" Navigasyon üç kez \"rota yeniden hesaplanıyor\" dedi. "
	if Game.money < price:
		main._on_toast("Cüzdanda %d ₺ var, yol %d ₺. Şoför: \"POS cihazı da bozuk abi, kusura bakma.\" Taksi gitti." % [Game.money, price])
		_drive_off()
		return
	if surus != null and surus.start(price, mins, pre, fx, mk):
		return                                  # v108: taksi gerçekten gidiyor (state 5)
	_ride_screen(price, mins, pre)


# Eski (v69) kararan yolculuk ekranı: ışınlanır. surus kapalıyken ya da yol bulunamayınca.
func _ride_screen(price: int, mins: int, pre: String) -> void:
	state = 3
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 60
	add_child(layer)
	var scr: RideScreen = RideScreen.new()
	scr.set_anchors_preset(Control.PRESET_FULL_RECT)
	scr.mouse_filter = Control.MOUSE_FILTER_STOP
	scr.dest_name = dest_name
	scr.price = price
	scr.line = String(SOFOR[randi() % SOFOR.size()])
	scr.cb = _arrive.bind(price, mins, pre)
	scr.done = func() -> void:
		layer.queue_free()
	layer.add_child(scr)


func _arrive(price: int, mins: int, pre: String) -> void:
	Game.money -= price
	Game.stat("harcama", price)
	Game.stat("yolculuk")
	Game.advance_minutes(mins)
	if main.on_scooter:
		main._toggle_scooter()
	# hedefin yanında, taksinin durabileceği bir cadde kenarı
	var placed: bool = false
	for r in range(0, 480, 12):
		for a in 12:
			var q: Vector2 = dest + Vector2.from_angle(float(a) * TAU / 12.0) * float(r)
			if not placed and main._fits(q):
				main.player.position = q
				placed = true
		if placed:
			break
	# taksi varış noktasında belirip uzaklaşsın
	var me: Vector2 = main.player.position
	var road: Vector2 = Vector2.INF
	for r2 in range(16, 200, 12):
		for a2 in 12:
			var q2: Vector2 = me + Vector2.from_angle(float(a2) * TAU / 12.0) * float(r2)
			if road == Vector2.INF and Game.tile_type(q2) == ROAD:
				road = q2
	if road != Vector2.INF:
		_b = road
		_s = 0.0
		var run: float = -1.0
		for dv in [Vector2.RIGHT, Vector2.LEFT, Vector2.DOWN, Vector2.UP]:
			var fw: float = _road_run(road, dv, 60.0)
			if fw > run:
				run = fw
				_d = dv
		if _node != null:
			_node.visible = true                    # v79: sokaktan binilen taksi de varışta görünüp uzaklaşsın
		_drive_off()
	else:
		state = 0
		_node.visible = false
	main._on_toast("%s%s'e vardın (%d dk, %d ₺). Şoför: \"Fiş ister misin?\" Fiş yazıcısı da bozuktu." % [pre, dest_name, mins, price])


# v108: sokakta durdurulan taksi, yolculuk boyunca kalkış yerinde bekletiliyor (taksi_el); 3D'de gizle.
func hidden_vehicle() -> Dictionary:
	if ENABLED and state == 5 and el != null and int(el.state) == 3:
		return el._v
	return {}


func hud_prompt() -> Dictionary:
	if ENABLED and main != null and state == 0 and el != null:
		return el.hud_prompt()
	if not ENABLED or main == null or state == 0:
		return {}
	if state == 5:
		return surus.hud()
	if state == 1:
		var d: float = main.player.position.distance_to(_b + _d * _s * PX) / PX
		return {"prompt": "BiTaksim geliyor", "prompt_sub": "%d m · cadde kenarında bekle" % int(d)}
	if state == 2:
		if _near():
			return {"prompt": "BiTaksim — %s" % dest_name, "prompt_sub": "E: bin ve pazarlık et (~%d ₺)" % _price, "prompt_key": "E"}
		return {"prompt": "Taksin bekliyor", "prompt_sub": "%d m ötede, dörtlüler yanıyor" % int(main.player.position.distance_to(_b) / PX)}
	return {}


# Yolculuk ekranı: taksi içi, taksimetre sayar, şoför konuşur.
class RideScreen extends Control:
	var dest_name: String = ""
	var price: int = 0
	var line: String = ""
	var cb: Callable
	var done: Callable
	var t: float = 0.0
	var _fired: bool = false
	const DUR: float = 4.2

	func _process(delta: float) -> void:
		t += delta
		if not _fired and t >= DUR - 0.5:
			_fired = true
			if cb.is_valid():
				cb.call()
		if t >= DUR:
			if done.is_valid():
				done.call()
			set_process(false)
			return
		queue_redraw()

	func _draw() -> void:
		var sz: Vector2 = size
		var a: float = clampf(t / 0.35, 0.0, 1.0) * clampf((DUR - t) / 0.4, 0.0, 1.0)
		draw_rect(Rect2(Vector2.ZERO, sz), Color(0.03, 0.03, 0.05, a))
		# ön camdan akan şehir ışıkları
		for k in 14:
			var ph: float = fmod(t * 0.9 + float(k) * 0.137, 1.0)
			var side: float = -1.0 if k % 2 == 0 else 1.0
			var x: float = sz.x * 0.5 + side * sz.x * (0.05 + 0.5 * ph * ph)
			var y: float = sz.y * (0.42 - 0.08 * ph)
			draw_circle(Vector2(x, y), 2.0 + 9.0 * ph, Color(1.0, 0.82 if k % 3 else 0.3, 0.45, a * ph))
		# torpido ve taksimetre
		draw_rect(Rect2(0.0, sz.y * 0.62, sz.x, sz.y * 0.38), Color(0.08, 0.08, 0.09, a))
		var mr: Rect2 = Rect2(sz.x * 0.62, sz.y * 0.66, sz.x * 0.22, sz.y * 0.1)
		draw_rect(mr, Color(0.02, 0.02, 0.02, a))
		draw_rect(mr, Color(0.6, 0.6, 0.6, a), false, 3.0)
		var font: Font = ThemeDB.fallback_font
		var shown: int = int(float(price) * clampf(t / (DUR - 0.6), 0.0, 1.0))
		draw_string(font, mr.position + Vector2(12.0, mr.size.y * 0.72), "%d TL" % shown, HORIZONTAL_ALIGNMENT_RIGHT, mr.size.x - 24.0, 34, Color(1.0, 0.25, 0.2, a))
		draw_string(font, Vector2(sz.x * 0.08, sz.y * 0.08), "BiTaksim → " + dest_name, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 26, Color(1.0, 0.8, 0.2, a))
		draw_string(font, Vector2(sz.x * 0.06, sz.y * 0.86), line, HORIZONTAL_ALIGNMENT_LEFT, sz.x * 0.88, 20, Color(0.9, 0.9, 0.9, a))
		# dikiz aynası ve tespih
		draw_rect(Rect2(sz.x * 0.42, sz.y * 0.04, sz.x * 0.16, sz.y * 0.05), Color(0.15, 0.15, 0.17, a))
		var sw: float = sin(t * 3.0) * 0.25
		var top: Vector2 = Vector2(sz.x * 0.5, sz.y * 0.09)
		for b in 9:
			draw_circle(top + Vector2(sin(sw) * float(b) * 9.0, float(b) * 9.0), 4.0, Color(0.55, 0.15, 0.1, a))
