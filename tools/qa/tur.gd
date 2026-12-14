extends Node
const HTR = preload("res://world3d/terrain3d.gd")
# QA aracı (v447): main sahnesini açıp hayalet kamerayla /tmp/qa/noktalar.json noktalarından ekran görüntüsü alır.
# Kullanım: xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --resolution 1280x720 res://tools/qa/tur.tscn
# noktalar.json: [{"ad","x","y" (yüzde, venues gibi),"h" (mutlak m) ya da "yer" (zeminden m),"yaw","pitch","kare"}]; çıktı /tmp/qa/<ad>.png
# QA turu: main sahnesini açar, hayalet kamerayla verilen noktalardan ekran görüntüsü alır (/tmp/qa).
var m
var _t: int = 0
var _i: int = -1
var _bekle: int = 0
var noktalar: Array = []

func _ready() -> void:
	var f = FileAccess.open("/tmp/qa/noktalar.json", FileAccess.READ)
	noktalar = JSON.parse_string(f.get_as_text())
	m = load("res://main.tscn").instantiate()
	add_child(m)

func _process(_d: float) -> void:
	_t += 1
	if _t == 30:
		m.title.close()
		m.weather.raining = false
		Game.minute = 13 * 60
		for a in OS.get_cmdline_user_args():
			if String(a).begins_with("kalite="):
				m.settings.quality = int(String(a).substr(7))   # v465: kalite seçimi (kaydetmez)
				m.settings.apply()
		print("QA toggle: ", m.w3d.hayalet.toggle())
		_i = 0
		_kur()
		return
	if _i < 0:
		return
	_bekle -= 1
	if _bekle > 0:
		return
	var img: Image = get_viewport().get_texture().get_image()
	img.save_png("/tmp/qa/%s.png" % String(noktalar[_i]["ad"]))
	print("QA kaydedildi ", noktalar[_i]["ad"])
	_i += 1
	if _i >= noktalar.size():
		get_tree().quit()
		return
	_kur()

func _kur() -> void:
	var n: Dictionary = noktalar[_i]
	var px: Vector2 = Vector2(float(n["x"]) / 100.0 * Game.world_size.x, float(n["y"]) / 100.0 * Game.world_size.y)
	var h = m.w3d.hayalet
	h.pos = Vector3(px.x / 8.0, float(n.get("h", 120.0)), px.y / 8.0)
	if n.has("yer"):
		h.pos.y = (HTR.at(h.pos.x, h.pos.z) if HTR.active() else 0.0) + float(n["yer"])   # zeminden yükseklik
	m.w3d.yaw = float(n.get("yaw", 0.0))
	m.w3d.pitch = float(n.get("pitch", 0.6))
	m.player.position = px
	_bekle = int(n.get("kare", 25))
	# v465: v463'ten beri parçalar karelere bölünerek kuruluyor; lavapipe'ta (~1 kare/sn) bekleme yetmez → eşzamanlı kur
	var c = m.w3d.city
	c.focus_px = px
	var ch: int = int(c.CHUNK)
	var cx: int = int(floor(px.x / 48.0)) / ch
	var cy: int = int(floor(px.y / 48.0)) / ch
	for dy in range(-int(c.view), int(c.view) + 1):
		for dx in range(-int(c.view), int(c.view) + 1):
			var k2: Vector2i = Vector2i(cx + dx, cy + dy)
			if k2.x < 0 or k2.y < 0 or k2.x * ch >= int(c._w) or k2.y * ch >= int(c._h) or (c._chunks as Dictionary).has(k2):
				continue
			c._build_chunk(k2)
