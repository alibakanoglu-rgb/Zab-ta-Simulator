extends Node
# Profil: main'i açar, oyuncuyu verilen noktaya koyar, her düğümün _process/_physics_process süresini ölçer.
var m
var _t: int = 0
var nodes: Array = []
var toplam: Dictionary = {}
var kare_us: Array = []
var son: int = 0
var fn: Dictionary = {}

func _olc(ad: String, f: Callable) -> void:
	var a: int = Time.get_ticks_usec()
	f.call()
	fn[ad] = fn.get(ad, 0) + Time.get_ticks_usec() - a
const OLC: int = 300

func _ready() -> void:
	m = load("res://main.tscn").instantiate()
	add_child(m)

func _yol(n: Node) -> String:
	var s = n.get_script()
	var ad: String = s.resource_path.get_file() if s != null else n.get_class()
	return ad

func _process(_d: float) -> void:
	_t += 1
	var now: int = Time.get_ticks_usec()
	if son > 0 and _t > 60 and _t < 360:
		kare_us.append(now - son)
	son = now
	if _t > 30:
		if m.dialogue.active:
			m.dialogue.active = false
			m.dialogue.hide()
		Game.paused = false
	if _t == 30:
		m.title.close()
		m.weather.raining = false
		Game.minute = 13 * 60
		var px: Vector2 = Vector2(31.2 / 100.0 * Game.world_size.x, 47.3 / 100.0 * Game.world_size.y)
		m.player.position = px
	if _t == 360:
		# tüm işleyen düğümleri topla, otomatik işlemeyi kapat, elle ölç
		var st: Array = [m]
		while not st.is_empty():
			var n: Node = st.pop_back()
			for c in n.get_children():
				st.append(c)
			if n.get_script() != null and (n.is_processing() or n.is_physics_processing()):
				nodes.append(n)
		print("PROFIL dugum ", nodes.size(), " arac ", m.traffic.vehicles.size(), " yaya ", m.npcs.peds.size())
	if _t > 400 and _t <= 400 + OLC:
		for n in nodes:
			if not is_instance_valid(n):
				continue
			var a: int = Time.get_ticks_usec()
			# yalnız süre ölçümü: düğüm zaten kendi _process'ini çalıştırıyor, biz ikinciyi ölçüyoruz
			if n.is_processing() and n.has_method("_process"):
				n._process(0.016)
			if n.is_physics_processing() and n.has_method("_physics_process"):
				n._physics_process(0.016)
			var k: String = _yol(n)
			toplam[k] = toplam.get(k, 0) + Time.get_ticks_usec() - a
	if _t > 400 and _t <= 400 + OLC:
		var w = m.w3d
		var pp: Vector2 = m.player.position
		_olc("w3d._update_daylight", func(): w._update_daylight())
		_olc("w3d._update_player", func(): w._update_player(0.016))
		_olc("w3d._update_car", func(): w._update_car())
		_olc("w3d._update_camera", func(): w._update_camera(0.016))
		_olc("w3d._update_npcs", func(): w._update_npcs())
		_olc("w3d._update_vehicles", func(): w._update_vehicles())
		_olc("w3d._update_items", func(): w._update_items())
		_olc("w3d._update_signs", func(): w._update_signs())
		_olc("w3d._update_bubbles", func(): w._update_bubbles())
		_olc("w3d._update_beams", func(): w._update_beams())
		_olc("main._update_daylight", func(): m._update_daylight())
		_olc("main._mb_sec", func(): m._mb_sec())
		_olc("main._ambient_gulls", func(): m._ambient_gulls(0.016))
		_olc("main.missions.update", func(): m.missions.update(pp))
		_olc("main.yan_gorev.update", func(): m.yan_gorev.update(pp))
		_olc("main.nav_target", func(): m.nav_target())
		_olc("main._update_hud", func(): m._update_hud())
		_olc("traffic._process", func(): m.traffic._process(0.016))
		_olc("npcs._process", func(): m.npcs._process(0.016))
		_olc("hud.phone.unread", func(): m.phone.unread_count())
		_olc("hud.yan_gorev.hud_hedef", func(): m.yan_gorev.hud_hedef(m.missions))
		_olc("hud.arac_devriye", func(): m.arac_devriye.hud_text())
		_olc("hud.patrol.nearest", func(): m.patrol.nearest(pp))
		_olc("hud.oturma", func(): m.oturma.otur_mumkun())
		_olc("hud.nearest_venue", func(): Game.nearest_venue(pp, m.NEAR_DIST))
		_olc("hud.npcs.find_near", func(): m.npcs.find_near(pp, 40.0))
		_olc("hud.scooter_agi", func(): m.scooter_agi.hud_prompt())
		_olc("hud.copd", func(): m.copd.hud_prompt(pp))
		_olc("hud.street", func(): m.street.hud_prompt(pp))
		_olc("hud.tram", func(): m.tram.hud_prompt())
		_olc("hud.vapur", func(): m.vapur.hud_prompt())
		_olc("hud.taksi", func(): m.taksi.hud_prompt())
		_olc("hud.otobus", func(): m.otobus.hud_prompt())
		_olc("hud.metrobus", func(): m.metrobus.hud_prompt())
		_olc("hud.pazar_esnaf", func(): _hp(w.pazar_esnaf))
		_olc("hud.pazar_sikayet", func(): m.pazar_sikayet.hud_prompt())
		_olc("hud.kopru_insan", func(): _hp(w.kopru_insan))
		_olc("hud.reklam", func(): _hp(w.reklam))
		_olc("hud.sokak_tipleri", func(): _hp(w.sokak_tipleri))
		_olc("hud.okul", func(): _hp(w.okul_cikisi))
		_olc("hud.kurye", func(): _hp(w.kurye_motor))
		_olc("hud.ek_prompt", func(): w.ek_prompt())
		_olc("hud.kaldirim", func(): _hp(w.kaldirim))
		_olc("hud.pamuk", func(): _hp(w.pamuk))
		_olc("hud.kedi", func(): _hp(w.kedi_hayat))
		_olc("hud.ust_gecit", func(): m.ust_gecit.hud_prompt())
		_olc("hud.simit", func(): m.simit.hud_prompt())
		_olc("hud.kuruyemis", func(): m.kuruyemis.hud_prompt())
		_olc("hud.icerde", func(): m._icerde())
		_olc("hud.carsi", func(): _hp(w.carsi))
		_olc("hud.mekan", func(): _hp(w.mekan))
		_olc("hud.eminonu", func(): _hp(w.eminonu))
		_olc("hud.guvercin", func(): _hp(w.guvercin))
		_olc("hud.dolmus", func(): m.dolmus.hud_prompt())
		_olc("hud.update_state", func(): m.hud.update_state({"time": "13:00"}))
	if _t == 400 + OLC + 1:
		var fk: Array = fn.keys()
		fk.sort_custom(func(x, y): return fn[x] > fn[y])
		for k in fk:
			print("PROFIL fn ", k, " ", snappedf(float(fn[k]) / OLC / 1000.0, 0.001), " ms")
		var ks: Array = toplam.keys()
		ks.sort_custom(func(x, y): return toplam[x] > toplam[y])
		var sum: int = 0
		for k in ks:
			sum += toplam[k]
		print("PROFIL toplam betik ms/kare ", float(sum) / OLC / 1000.0)
		for i in mini(40, ks.size()):
			print("PROFIL ", ks[i], " ", snappedf(float(toplam[ks[i]]) / OLC / 1000.0, 0.001), " ms")
		kare_us.sort()
		print("PROFIL kare medyan ms ", kare_us[kare_us.size() / 2] / 1000.0, " p95 ", kare_us[int(kare_us.size() * 0.95)] / 1000.0, " max ", kare_us[-1] / 1000.0)
		var c = m.w3d.city
		var cx: int = int(floor(c.focus_px.x / 48.0)) / 16
		var cy: int = int(floor(c.focus_px.y / 48.0)) / 16
		for i in 8:
			var k: Vector2i = Vector2i(cx + 8 + i, cy + 9)
			var a2: int = Time.get_ticks_usec()
			c._build_chunk(k)
			print("PROFIL parca ", k, " ", (Time.get_ticks_usec() - a2) / 1000.0, " ms")
		get_tree().quit()


func _hp(o) -> void:
	if o != null:
		o.hud_prompt()
