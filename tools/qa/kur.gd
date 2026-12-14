extends Node
# v465 QA (--headless): YENILE_M desenli 3D sistemlerin _kur() süresi: soğuk (yeni yer), ılık (aynı yer), 60 m ötesi.
var m
var _t: int = 0
const ADLAR: Array = ["reklam3d.gd", "sokak_kimlik3d.gd", "cesme3d.gd", "santiye3d.gd", "kaldirim3d.gd", "led_ekran3d.gd",
	"posta_kutusu3d.gd", "bayrak3d.gd", "atm_kuyruk3d.gd", "yaprak3d.gd", "apartman_kapi3d.gd", "balkon_hayat3d.gd"]


func _ready() -> void:
	m = load("res://main.tscn").instantiate()
	add_child(m)


func _process(_d: float) -> void:
	_t += 1
	if _t > 30:
		if m.dialogue.active:
			m.dialogue.active = false
			m.dialogue.hide()
		Game.paused = false
	if _t == 30:
		m.title.close()
	if _t != 90:
		return
	var sis: Dictionary = {}
	for ch in m.w3d.get_children():
		if ch.get_script() != null:
			var ad: String = String(ch.get_script().resource_path).get_file()
			if ad in ADLAR and ch.has_method("_kur") and ch.get_method_argument_count("_kur") == 1:
				sis[ad] = ch
	var p0: Vector2 = Vector2(31.35 / 100.0 * Game.world_size.x, 47.07 / 100.0 * Game.world_size.y) / 8.0
	for ad in ADLAR:
		if not sis.has(ad):
			print("KUR ", ad, " yok")
			continue
		var n = sis[ad]
		var s: PackedStringArray = PackedStringArray()
		for p in [p0, p0, p0 + Vector2(60, 0), p0 + Vector2(600, 300)]:
			var a: int = Time.get_ticks_usec()
			n._kur(p)
			s.append("%.1f" % ((Time.get_ticks_usec() - a) / 1000.0))
		print("KUR %s soguk/ilik/60m/uzak = %s ms" % [ad, " / ".join(s)])
	_tutarlilik()
	get_tree().quit()


# v465: artımlı engel ızgarası (Game.set_solids) kaba kuvvetle aynı sonucu veriyor mu?
func _tutarlilik() -> void:
	var hepsi: Array = []
	for k in Game.solid_sets:
		hepsi.append_array(Game.solid_sets[k])
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 7
	var fark: int = 0
	var dolu: int = 0
	for i in 400:
		if hepsi.is_empty():
			break
		var c: Array = hepsi[rng.randi() % hepsi.size()]
		var p: Vector2 = (c[0] as Vector2).lerp(c[1], rng.randf()) + Vector2(rng.randf_range(-30, 30), rng.randf_range(-30, 30))
		var pad: float = 8.0
		var kaba: bool = false
		for e in hepsi:
			var a: Vector2 = e[0]
			var b: Vector2 = e[1]
			var rr: float = float(e[2]) + pad
			var gx: int = int(floor((maxf(a.x, b.x) + float(e[2])) / Game.SOLID_CELL)) - int(floor((minf(a.x, b.x) - float(e[2])) / Game.SOLID_CELL)) + 1
			var gy: int = int(floor((maxf(a.y, b.y) + float(e[2])) / Game.SOLID_CELL)) - int(floor((minf(a.y, b.y) - float(e[2])) / Game.SOLID_CELL)) + 1
			if gx * gy > 400:
				continue
			var ab: Vector2 = b - a
			var l2: float = ab.length_squared()
			var t: float = clampf((p - a).dot(ab) / l2, 0.0, 1.0) if l2 > 0.0001 else 0.0
			if p.distance_squared_to(a + ab * t) < rr * rr:
				kaba = true
				break
		if kaba:
			dolu += 1
		if kaba != Game.solid_at(p, pad):
			fark += 1
	print("KUR tutarlilik kume=%d kapsul=%d nokta=400 dolu=%d fark=%d" % [Game.solid_sets.size(), hepsi.size(), dolu, fark])
