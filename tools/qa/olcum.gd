extends Node
# v461 performans ölçümü (gerçek ekran kartında). Kullanım (Windows, konsol sürümü):
#   Godot_v4.7.2-stable_win64_console.exe --path <proje> --fullscreen res://tools/qa/olcum.tscn -- kalite=2 olcek=0
# Ayar dosyasına yazmaz. V-Sync kapatılır (gerçek kare süresi). Çıktı: "OLCUM ..." satırları + user://olcum_k<kalite>.txt
#  0) Yükleme bitene kadar bekler (yükleme süresi yazılır)
#  1) Galatasaray'da yerden 1,8 m, 8 sn durgun: kare süresi (medyan/p95/p99/en kötü), GPU/CPU çizim ms, çizim çağrısı, üçgen, VRAM
#  2) Galatasaray → Taksim 40 m/sn uçuş, 12 sn: parça yükleme takılmaları (33 ms üstü kare sayısı)
#  3) Dört görüntü (İstiklal, Ayasofya, Karaköy havadan, Kadıköy): user://olcum_k<kalite>_<ad>.png (1280x720)
#  4) Betik profili 120 kare: en pahalı 15 betik (ms/kare)
var m
var _t: int = 0
var _faz: String = "yukle"
var _faz_t: float = 0.0
var _son: int = 0
var _kare: Array = []
var _gpu: Array = []
var _cpu: Array = []
var _cagri: Array = []
var _ucgen: Array = []
var _sonuc: PackedStringArray = PackedStringArray()
var _kalite: int = -1
var _olcek: int = -1
var _a: Vector2 = Vector2.ZERO
var _b: Vector2 = Vector2.ZERO
var _dugum: Array = []
var _top: Dictionary = {}
var _pk: int = 0
var _fi: int = 0
var _proc: Array = []
var _fiz: Array = []
var _yuk_t: float = 0.0
var _son_parca: int = -1
var _sabit_t: float = 0.0
var _far = null
# görüntüler: [ad, x %, y %, yerden m, ileri yön, eğim]
const FOTO: Array = [
	["istiklal", 31.35, 47.07, 1.8, Vector2(0.81, -0.59), 0.02],
	["ayasofya", 32.70, 62.45, 1.8, Vector2(0.0, -1.0), -0.12],
	["karakoy_hava", 30.59, 55.2, 70.0, Vector2(-0.3, -1.0), 0.35],
	["kadikoy", 53.88, 71.57, 1.8, Vector2(-1.0, 0.0), 0.02]]


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		var s: String = String(a)
		if s.begins_with("kalite="):
			_kalite = int(s.substr(7))
		elif s.begins_with("olcek="):
			_olcek = int(s.substr(6))
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	m = load("res://main.tscn").instantiate()
	add_child(m)


func _yaz(s: String) -> void:
	print("OLCUM ", s)
	_sonuc.append(s)


func _yuzde(p: Vector2) -> Vector2:
	return Vector2(p.x / 100.0 * Game.world_size.x, p.y / 100.0 * Game.world_size.y)


func _yerlestir(px: Vector2, yer: float, ileri: Vector2, egim: float = 0.04) -> void:
	var h = m.w3d.hayalet
	var HTR = preload("res://world3d/terrain3d.gd")
	h.pos = Vector3(px.x / 8.0, (HTR.at(px.x / 8.0, px.y / 8.0) if HTR.active() else 0.0) + yer, px.y / 8.0)
	m.w3d.yaw = atan2(-ileri.x, -ileri.y)
	m.w3d.pitch = egim
	m.player.position = px


func _istatistik(ad: String) -> void:
	var k: Array = _kare.duplicate()
	k.sort()
	if k.is_empty():
		_yaz(ad + " veri yok")
		return
	var n: int = k.size()
	var top: float = 0.0
	var agir: int = 0
	for x in k:
		top += float(x)
		if float(x) > 33.3:
			agir += 1
	_yaz("%s kare=%d ort=%.2f ms (%.0f FPS) medyan=%.2f p95=%.2f p99=%.2f enkotu=%.1f ms 33ms_ustu=%d" % [ad, n, top / n, 1000.0 / (top / n), k[n / 2], k[int(n * 0.95)], k[mini(n - 1, int(n * 0.99))], k[n - 1], agir])
	_yaz("%s gpu_ort=%.2f ms cpu_cizim_ort=%.2f ms cagri_ort=%d ucgen_ort=%d vram=%d MB" % [ad, _ort(_gpu), _ort(_cpu), int(_ort(_cagri)), int(_ort(_ucgen)), int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0)])
	_yaz("%s islem_ort=%.2f ms fizik_ort=%.2f ms (Godot ölçümü: tüm _process / _physics_process)" % [ad, _ort(_proc), _ort(_fiz)])
	_proc.clear()
	_fiz.clear()
	_kare.clear()
	_gpu.clear()
	_cpu.clear()
	_cagri.clear()
	_ucgen.clear()


func _ort(a: Array) -> float:
	if a.is_empty():
		return 0.0
	var t: float = 0.0
	for x in a:
		t += float(x)
	return t / a.size()


func _topla() -> void:
	var now: int = Time.get_ticks_usec()
	if _son > 0:
		_kare.append((now - _son) / 1000.0)
	_son = now
	var rid: RID = get_viewport().get_viewport_rid()
	_gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(rid))
	_cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(rid))
	_cagri.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	_proc.append(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0)
	_fiz.append(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0)
	_ucgen.append(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))


func _process(delta: float) -> void:
	_t += 1
	if _t > 30:
		if m.dialogue.active:
			m.dialogue.active = false
			m.dialogue.hide()
		Game.paused = false
	if _t == 30:
		m.title.close()
		m.weather.raining = false
		Game.minute = 13 * 60
		if _kalite >= 0:
			m.settings.quality = _kalite
		if _olcek >= 0:
			m.settings.olcek = _olcek
		m.settings.apply()                        # kaydetmez (save() çağrılmıyor)
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
		m.w3d.hayalet.toggle()
		_a = _yuzde(Vector2(31.35, 47.07))        # Galatasaray
		_b = _yuzde(Vector2(35.13, 44.32))        # Taksim
		_yerlestir(_a, 1.8, (_b - _a).normalized())
		_yaz("basla kalite=%d olcek=%d ekran=%s gpu=%s" % [int(m.settings.quality), int(m.settings.olcek), str(get_viewport().get_visible_rect().size), RenderingServer.get_video_adapter_name()])
		_faz = "otur"
		_faz_t = 0.0
		return
	if _t < 30:
		return
	_faz_t += delta
	match _faz:
		"otur":
			# v463: yükleme bitene kadar bekle (parça sayısı 1,5 sn sabit + uzak siluet kuyruğu boş), en çok 90 sn
			_yuk_t += delta
			if _far == null:
				for ch in m.w3d.get_children():
					if ch.get_script() != null and String(ch.get_script().resource_path).ends_with("far_city3d.gd"):
						_far = ch
			var np: int = (m.w3d.city._chunks as Dictionary).size()
			if np != _son_parca:
				_son_parca = np
				_sabit_t = 0.0
			else:
				_sabit_t += delta
			var fk: int = (_far._queue as Array).size() if _far != null else 0
			if (_sabit_t > 1.5 and fk == 0) or _yuk_t > 90.0:
				_yaz("yukleme %.1f sn parca=%d uzak_kuyruk=%d" % [_yuk_t, np, fk])
				_faz = "durgun"
				_faz_t = 0.0
				_son = 0
		"durgun":
			_topla()
			if _faz_t > 8.0:
				_istatistik("durgun")
				_faz = "ucus"
				_faz_t = 0.0
				_son = 0
		"ucus":
			_topla()
			var yon: Vector2 = (_b - _a).normalized()
			_yerlestir(_a + yon * minf(_faz_t * 40.0 * 8.0, _a.distance_to(_b)), 3.0, yon)
			if _faz_t > 12.0:
				_istatistik("ucus")
				_faz = "foto"
				_faz_t = 0.0
				_fi = 0
				_foto_kur()
		"foto":
			if _faz_t > 5.0:
				var img: Image = get_viewport().get_texture().get_image()
				img.resize(1280, 720, Image.INTERPOLATE_LANCZOS)
				var yol: String = "user://olcum_k%d_%s.png" % [int(m.settings.quality), String(FOTO[_fi][0])]
				img.save_png(yol)
				_yaz("foto " + ProjectSettings.globalize_path(yol))
				_fi += 1
				_faz_t = 0.0
				if _fi < FOTO.size():
					_foto_kur()
				else:
					_faz = "betik"
		"betik":
			if _dugum.is_empty():
				var st: Array = [m]
				while not st.is_empty():
					var nd: Node = st.pop_back()
					for c in nd.get_children():
						st.append(c)
					if nd.get_script() != null and (nd.is_processing() or nd.is_physics_processing()):
						_dugum.append(nd)
			_pk += 1
			for n in _dugum:
				if not is_instance_valid(n):
					continue
				var a: int = Time.get_ticks_usec()
				if n.is_processing() and n.has_method("_process"):
					n._process(0.016)
				if n.is_physics_processing() and n.has_method("_physics_process"):
					n._physics_process(0.016)
				var s = n.get_script()
				var ad: String = s.resource_path.get_file()
				_top[ad] = _top.get(ad, 0) + Time.get_ticks_usec() - a
			if _pk >= 120:
				var ks: Array = _top.keys()
				ks.sort_custom(func(x, y): return _top[x] > _top[y])
				var toplam: int = 0
				for k in ks:
					toplam += int(_top[k])
				_yaz("betik toplam %.2f ms/kare (%d düğüm)" % [float(toplam) / _pk / 1000.0, _dugum.size()])
				for i in mini(15, ks.size()):
					_yaz("betik %s %.3f ms" % [ks[i], float(_top[ks[i]]) / _pk / 1000.0])
				var f = FileAccess.open("user://olcum_k%d.txt" % int(m.settings.quality), FileAccess.WRITE)
				if f != null:
					f.store_string("\n".join(_sonuc))
				get_tree().quit()


func _foto_kur() -> void:
	var f: Array = FOTO[_fi]
	_yerlestir(_yuzde(Vector2(float(f[1]), float(f[2]))), float(f[3]), (f[4] as Vector2).normalized(), float(f[5]))
