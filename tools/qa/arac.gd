extends Node
# v467 QA (--headless): yoğun bölgede trafik betiğinin (vehicles._process) maliyet kırılımı: normal, ışıksız,
# ek engelsiz; yakın araç, kavşak ve engel sayıları.
var m
var _t: int = 0
var _px: Vector2 = Vector2.ZERO


func _ready() -> void:
	m = load("res://main.tscn").instantiate()
	add_child(m)


func _olc(n: int) -> float:
	var trf = m.traffic
	var a: int = Time.get_ticks_usec()
	for i in n:
		trf._process(0.016)
	return (Time.get_ticks_usec() - a) / 1000.0 / float(n)


func _process(_d: float) -> void:
	_t += 1
	if _t > 30:
		if m.dialogue.active:
			m.dialogue.active = false
			m.dialogue.hide()
		Game.paused = false
	if _t == 30:
		m.title.close()
		m.w3d.hayalet.toggle()
		_px = Vector2(38.2 / 100.0 * Game.world_size.x, 46.6 / 100.0 * Game.world_size.y)
	if _t >= 30 and _t < 400:
		m.w3d.hayalet.pos = Vector3(_px.x / 8.0, 3.0, _px.y / 8.0)
		m.player.position = _px
		return
	if _t != 400:
		return
	var trf = m.traffic
	print("ARAC arac=%d tam=%d yakin=%d kavsak=%d engel=%d ek_engel_anahtar=%d" % [trf.vehicles.size(), trf.tam.size(), trf.yakin.size(), trf.lights.junctions.size() if trf.lights != null else -1, trf.obstacles.size(), trf.ek_engel.size()])
	var ek_top: int = 0
	for k in trf.ek_engel:
		ek_top += (trf.ek_engel[k] as Array).size()
	print("ARAC ek_engel_nokta=%d" % ek_top)
	print("ARAC normal %.2f ms" % _olc(40))
	var l = trf.lights
	trf.lights = null
	print("ARAC isiksiz %.2f ms" % _olc(40))
	trf.lights = l
	var ee: Dictionary = trf.ek_engel
	trf.ek_engel = {}
	print("ARAC ek_engelsiz %.2f ms" % _olc(40))
	trf.ek_engel = ee
	var ob: Array = trf.obstacles
	trf.obstacles = []
	print("ARAC engelsiz %.2f ms" % _olc(40))
	trf.obstacles = ob
	get_tree().quit()
