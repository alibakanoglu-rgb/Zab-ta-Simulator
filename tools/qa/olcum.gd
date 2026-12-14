extends Node
# v461 performans ölçümü (gerçek ekran kartında). Kullanım (Windows, konsol sürümü):
#   Godot_v4.7.2-stable_win64_console.exe --path <proje> --fullscreen res://tools/qa/olcum.tscn -- kalite=2 olcek=0
# Ayar dosyasına yazmaz. V-Sync kapatılır (gerçek kare süresi). Çıktı: "OLCUM ..." satırları + user://olcum_k<kalite>.txt
#  0) Yükleme bitene kadar bekler (yükleme süresi yazılır)
#  1) Galatasaray'da yerden 1,8 m, 8 sn durgun: kare süresi (medyan/p95/p99/en kötü), GPU/CPU çizim ms, çizim çağrısı, üçgen, VRAM
#  2) Galatasaray → Taksim 40 m/sn uçuş, 12 sn: parça yükleme takılmaları (33 ms üstü kare sayısı)
#  3) Dört görüntü (İstiklal, Ayasofya, Karaköy havadan, Kadıköy): user://olcum_k<kalite>_<ad>.png (1280x720)
#  4) Betik profili 120 kare: en pahalı 15 betik (ms/kare)
#  5) v465 "ince": Taksim → Beşiktaş uçuşu, düğüm başı en kötü kare (takılmayı kim yapıyor)
#  Her fazda kare dökümü: sinyal (await devamları: parça dilimleri), islem (_process), fizik, kalan (çizim + eşitleme)
#  Seçenekler: foto=0 (görüntü alma; --headless için), ince=0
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
var _sabit_t: float = 0.0
var _far = null
var _foto_on: bool = true
var _ince_on: bool = true
# v465 kare dökümü sondaları
var _sa = null
var _sb = null
var _t_sinyal: int = 0
var _d_sinyal: float = 0.0
var _iz: Array = []          # [dt, sinyal, islem, fizik] ms
var _mx: Dictionary = {}
var _top2: Dictionary = {}
var _ince: Array = []
var _ik: int = 0
var _kotu: Array = []


class Sonda extends Node:
	var o = null
	var ilk: bool = true
	var t_p: int = 0
	var t_f: int = 0
	var fiz_us: int = 0
	func _process(_d: float) -> void:
		if ilk:
			o._sonda_bas(Time.get_ticks_usec())
		else:
			o._sonda_son(Time.get_ticks_usec())
	func _physics_process(_d: float) -> void:
		if ilk:
			o._fiz_bas(Time.get_ticks_usec())
		else:
			o._fiz_son(Time.get_ticks_usec())


var _t_fbas: int = 0
var _fiz_us: int = 0
var _t_pbas: int = 0
var _d_islem: float = 0.0
var _isaret: int = 0
var _isaret_tur: int = 0     # 1: fizik geri çağrıları bitti, 2: _process bitti
var _motor_us: int = 0       # fizik motoru adımı (+ ertelenmiş çağrılar)
var _son_us: int = 0         # _process sonrası: silme kuyruğu, zamanlayıcılar, çizim
var _t_cbas: int = 0
var _cizim_us: int = 0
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
		elif s == "foto=0":
			_foto_on = false
		elif s == "ince=0":
			_ince_on = false
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	m = load("res://main.tscn").instantiate()
	add_child(m)


func _bosluk(now: int) -> void:
	if _isaret_tur == 1:
		_motor_us += now - _isaret
	elif _isaret_tur == 2:
		_son_us += now - _isaret
	_isaret_tur = 0


func _fiz_bas(now: int) -> void:
	_t_fbas = now


func _fiz_son(now: int) -> void:
	_fiz_us += now - _t_fbas
	_isaret = now
	_isaret_tur = 1


func _fsinyal() -> void:
	_bosluk(Time.get_ticks_usec())


# Kare i'nin satırı kare i+1'in process_frame sinyalinde yazılır: dt = iki sinyal arası
#  = sinyal (await devamları) + islem (_process) + son (silme kuyruğu, zamanlayıcı, çizim) + fizik + motor (sonraki karenin fizik adımları)
func _sinyal() -> void:
	var now: int = Time.get_ticks_usec()
	_bosluk(now)
	if _t_sinyal > 0:
		_iz.append([(now - _t_sinyal) / 1000.0, _d_sinyal, _d_islem, _fiz_us / 1000.0, _motor_us / 1000.0, _son_us / 1000.0, _cizim_us / 1000.0])
	_fiz_us = 0
	_motor_us = 0
	_son_us = 0
	_cizim_us = 0
	_t_sinyal = now


func _cizim_bas() -> void:
	_t_cbas = Time.get_ticks_usec()


func _cizim_son() -> void:
	if _t_cbas > 0:
		_cizim_us += Time.get_ticks_usec() - _t_cbas


func _sonda_bas(now: int) -> void:
	_t_pbas = now
	_d_sinyal = (now - _t_sinyal) / 1000.0 if _t_sinyal > 0 else 0.0


func _sonda_son(now: int) -> void:
	_d_islem = (now - _t_pbas) / 1000.0
	_isaret = now
	_isaret_tur = 2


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
	_dokum(ad)
	_proc.clear()
	_fiz.clear()
	_kare.clear()
	_gpu.clear()
	_cpu.clear()
	_cagri.clear()
	_ucgen.clear()


# v465: sondalarla kare dökümü; ortalama + en kötü 6 kare (dt, sinyal = await devamları, islem = _process, fizik, kalan)
func _dokum(ad: String) -> void:
	if _iz.is_empty():
		return
	var top: Array = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
	for r in _iz:
		for j in 7:
			top[j] = float(top[j]) + float(r[j])
	var n: float = float(_iz.size())
	for j in 7:
		top[j] = float(top[j]) / n
	_yaz("%s dokum_ort %s" % [ad, _satir(top)])
	var k: Array = _iz.duplicate()
	k.sort_custom(func(x, y): return float(x[0]) > float(y[0]))
	for i in mini(6, k.size()):
		_yaz("%s dokum_kotu %s" % [ad, _satir(k[i])])
	if m.w3d.city.get("iz_dilim_us") != null:
		_yaz("%s parca_dilim_en=%.1f ms parca_bitir_en=%.1f ms" % [ad, m.w3d.city.iz_dilim_us / 1000.0, m.w3d.city.iz_bitir_us / 1000.0])
		m.w3d.city.iz_dilim_us = 0
		m.w3d.city.iz_bitir_us = 0
	_iz.clear()


# son = silme kuyruğu + zamanlayıcı + çizim (cizim ayrıca); kalan = ölçülemeyen
func _satir(r: Array) -> String:
	var kalan: float = float(r[0]) - float(r[1]) - float(r[2]) - float(r[3]) - float(r[4]) - float(r[5])
	return "dt=%.1f sinyal=%.1f islem=%.1f fizik=%.1f motor=%.1f son=%.1f (cizim=%.1f) kalan=%.1f ms" % [r[0], r[1], r[2], r[3], r[4], r[5], r[6], kalan]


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
		_sa = Sonda.new()
		_sa.o = self
		_sa.process_priority = -1000000
		_sa.process_physics_priority = -1000000
		add_child(_sa)
		_sb = Sonda.new()
		_sb.o = self
		_sb.ilk = false
		_sb.process_priority = 1000000
		_sb.process_physics_priority = 1000000
		add_child(_sb)
		get_tree().process_frame.connect(_sinyal)
		get_tree().physics_frame.connect(_fsinyal)
		RenderingServer.frame_pre_draw.connect(_cizim_bas)
		RenderingServer.frame_post_draw.connect(_cizim_son)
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
			var fk: int = (_far._queue as Array).size() if _far != null else 0
			if _eksik() > 0 or bool(m.w3d.city._kuruluyor) or fk > 0:
				_sabit_t = 0.0                    # v465: eksik parça / süren kurulum / uzak kuyruk varken bekle
			else:
				_sabit_t += delta
			if _sabit_t > 1.0 or _yuk_t > 180.0:
				_yaz("yukleme %.1f sn parca=%d uzak_kuyruk=%d" % [_yuk_t, np, fk])
				_faz = "durgun"
				_faz_t = 0.0
				_son = 0
				_iz.clear()
				if m.w3d.city.get("iz_dilim_us") != null:
					m.w3d.city.iz_dilim_us = 0
					m.w3d.city.iz_bitir_us = 0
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
				if _foto_on:
					_foto_kur()
				else:
					_faz = "betik"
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
				if _ince_on:
					_faz = "ince"
					_faz_t = 0.0
					_a = _yuzde(Vector2(35.13, 44.32))    # Taksim
					_b = _yuzde(Vector2(38.2, 46.6))      # Beşiktaş yönü
					_yerlestir(_a, 3.0, (_b - _a).normalized())
					_iz.clear()
				else:
					_bitir()
		"ince":
			# v465: bütün ağaçtaki betik düğümleri motorun yerine elle, ağaç sırasıyla çağrılır (set_process(false)),
			#  düğüm başı süre ölçülür; 30 karede bir yeni düğümler eklenir. Kalan takılma = betik dışı (Timer, parçacık...)
			var yon2: Vector2 = (_b - _a).normalized()
			_yerlestir(_a + yon2 * minf(_faz_t * 40.0 * 8.0, _a.distance_to(_b)), 3.0, yon2)
			_ik += 1
			if _ik % 30 == 1:
				_ince_tara()
			var bu: Array = []
			var kt: int = 0
			for n2 in _ince:
				if not is_instance_valid(n2):
					continue
				var a2: int = Time.get_ticks_usec()
				n2._process(delta)
				var us: int = Time.get_ticks_usec() - a2
				kt += us
				var ad2: String = n2.get_script().resource_path.get_file()
				_top2[ad2] = int(_top2.get(ad2, 0)) + us
				if us > int(_mx.get(ad2, 0)):
					_mx[ad2] = us
				if us > 3000:
					bu.append([us, ad2])
			bu.sort_custom(func(x, y): return int(x[0]) > int(y[0]))
			var ozet: String = ""
			for i3 in mini(3, bu.size()):
				ozet += " %s=%.1f" % [bu[i3][1], int(bu[i3][0]) / 1000.0]
			_kotu.append([kt / 1000.0, ozet])
			if _faz_t > 10.0:
				var ks2: Array = _mx.keys()
				ks2.sort_custom(func(x, y): return _mx[x] > _mx[y])
				for i2 in mini(12, ks2.size()):
					_yaz("ince %s en_kotu=%.1f ms ort=%.2f ms" % [ks2[i2], _mx[ks2[i2]] / 1000.0, float(_top2[ks2[i2]]) / _ik / 1000.0])
				_kotu.sort_custom(func(x, y): return float(x[0]) > float(y[0]))
				for i4 in mini(6, _kotu.size()):
					_yaz("ince kare betik=%.1f ms:%s" % [_kotu[i4][0], _kotu[i4][1]])
				_dokum("ince")
				_bitir()


# v465 ince: ağaçtaki _process'li betik düğümleri (bu düğüm ve sondalar hariç) motordan alınır, elle çağrılır
func _ince_tara() -> void:
	var st: Array = [get_tree().root]
	var yeni: Array = []
	while not st.is_empty():
		var nd: Node = st.pop_back()
		for i in range(nd.get_child_count() - 1, -1, -1):
			st.append(nd.get_child(i))
		if nd == self or nd == _sa or nd == _sb or nd.get_script() == null:
			continue
		if nd.is_processing() and nd.has_method("_process"):
			nd.set_process(false)
			yeni.append(nd)
	_ince.append_array(yeni)


# v465: görüş içindeki eksik parça sayısı (city3d._process ile aynı tarama)
func _eksik() -> int:
	var c = m.w3d.city
	if int(c._w) == 0:
		return 1
	var ch: int = int(c.CHUNK)
	var cx: int = int(floor(c.focus_px.x / 48.0)) / ch
	var cy: int = int(floor(c.focus_px.y / 48.0)) / ch
	var v: int = int(c.view)
	var n: int = 0
	for dy in range(-v, v + 1):
		for dx in range(-v, v + 1):
			var k2: Vector2i = Vector2i(cx + dx, cy + dy)
			if k2.x < 0 or k2.y < 0 or k2.x * ch >= int(c._w) or k2.y * ch >= int(c._h):
				continue
			if not (c._chunks as Dictionary).has(k2):
				n += 1
	return n


func _bitir() -> void:
	var f = FileAccess.open("user://olcum_k%d.txt" % int(m.settings.quality), FileAccess.WRITE)
	if f != null:
		f.store_string("\n".join(_sonuc))
	get_tree().quit()


func _foto_kur() -> void:
	var f: Array = FOTO[_fi]
	_yerlestir(_yuzde(Vector2(float(f[1]), float(f[2]))), float(f[3]), (f[4] as Vector2).normalized(), float(f[5]))
