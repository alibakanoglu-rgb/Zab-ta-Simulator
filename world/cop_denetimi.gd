extends Node
# v44 H5c: Konteyner çevresi denetimi.
# street_furniture3d her çöp konteynerini world/furniture_life.gd'ye kaydeder (FLIFE.containers). Bu düğüm her gün
# konteynerlerin bir kısmına "ihlal" verir ve oyuncunun çevresindekileri 3D çizer:
#   - tasan : saatsiz çıkarılmış, konteynerin dibine ve kaldırıma taşmış poşetler, karton koli
#   - moloz : tadilat molozu çuvalları, kırık fayans yığını, duvara dayalı eski kapı
#   - esya  : eski koltuk ya da buzdolabı, dayalı yatak (büyük hacimli atık)
# Oyuncu yanına gidip E'ye basınca menü: tutanak / ekip çağır / kendin topla ... Çözülen yığın o gün kaybolur.
# KAPATMA: ENABLED = false → konteynerler v43'teki gibi, yığın ve denetim yok.

const ENABLED: bool = true
const FLIFE = preload("res://world/furniture_life.gd")
const PX: float = 8.0
const SHOW_R: float = 720.0                 # 90 m içindeki yığınlar çizilir
const NEAR_R: float = 22.0                  # 2.75 m: E ile denetim
const MAX_PILES: int = 14
const KINDS: Array = ["tasan", "moloz", "esya"]
const TITLE: Dictionary = {
	"tasan": "Konteyner taşmış — saatsiz çöp",
	"moloz": "Konteyner dibine moloz dökülmüş",
	"esya": "Büyük hacimli atık (eski eşya)",
}
const SUB: Dictionary = {
	"tasan": "E ile çöp denetimi · çöp saati 19:00-23:00",
	"moloz": "E ile hafriyat denetimi · moloz konteynere atılmaz",
	"esya": "E ile denetim · eski eşya için ücretsiz alım hattı var",
}

var main
var _root: Node3D
var _mat: StandardMaterial3D
var _piles: Dictionary = {}                 # anahtar (Vector2i) → {"n": Node3D, "k": tür, "p": Vector2, "lbl": Label3D}
var _done: Dictionary = {}                  # Vector2i → true (bugün çözüldü)
var _done_day: int = -1
var _tick: float = 0.0
var _count_today: int = 0


func setup(m) -> void:
	main = m
	if not ENABLED:
		return
	_root = Node3D.new()
	_root.name = "CopDenetimi"
	m.w3d.add_child(_root)
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.9
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED


func _key(p: Vector2) -> Vector2i:
	return Vector2i(int(roundf(p.x)), int(roundf(p.y)))


# Bu konteynerin bugünkü ihlali ("" = temiz). Konuma ve güne bağlı, her kurulumda aynı sonucu verir.
func kind_at(p: Vector2) -> String:
	var k: Vector2i = _key(p)
	if _done.has(k):
		return ""
	var h: int = absi(hash(Vector3i(k.x, k.y, Game.day * 31 + 7)))
	var r: int = h % 100
	if r < 13:
		return "tasan"
	if r < 19:
		return "moloz"
	if r < 24:
		return "esya"
	return ""


func _process(delta: float) -> void:
	if not ENABLED or main == null or _root == null:
		return
	if _done_day != Game.day:
		_done_day = Game.day
		_done = {}
		_count_today = 0
		_clear_all()
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = 0.8
	_refresh()


func _clear_all() -> void:
	for k in _piles:
		var e: Dictionary = _piles[k]
		(e["n"] as Node3D).queue_free()
	_piles = {}


func _refresh() -> void:
	var me: Vector2 = main.player.position
	var want: Dictionary = {}
	for c in FLIFE.containers:
		var ca: Array = c
		var p: Vector2 = ca[0]
		if absf(p.x - me.x) > SHOW_R or absf(p.y - me.y) > SHOW_R:
			continue
		var kd: String = kind_at(p)
		if kd == "":
			continue
		want[_key(p)] = ca
		if want.size() >= MAX_PILES:
			break
	for k in _piles.keys():
		if not want.has(k):
			var e: Dictionary = _piles[k]
			(e["n"] as Node3D).queue_free()
			_piles.erase(k)
	for k in want:
		var ca: Array = want[k]
		var p: Vector2 = ca[0]
		var kd: String = kind_at(p)
		if not _piles.has(k):
			_piles[k] = _build(ca, kd)
		var e: Dictionary = _piles[k]
		var lbl: Label3D = e["lbl"]
		var d: float = p.distance_to(me)
		lbl.visible = d < 240.0 and d > NEAR_R      # 30 m içinde turuncu "!" işareti (yanındayken HUD yazısı yeter)


# --- 3D yığın ---
func _box(st: SurfaceTool, o: Vector3, ax: Vector3, az: Vector3, c: Vector3, s: Vector3, col: Color, tilt: float) -> void:
	# o: yığın merkezi (dünya, metre); ax/az: yatay eksenler (birim); c: yerel merkez; s: boyut; tilt: x eksenine eğim (dayama)
	var h: Vector3 = s * 0.5
	var corners: Array = []
	for i in 8:
		var lx: float = h.x * (1.0 if (i & 1) else -1.0)
		var ly: float = h.y * (1.0 if (i & 2) else -1.0)
		var lz: float = h.z * (1.0 if (i & 4) else -1.0)
		var yy: float = ly * cos(tilt) - lz * sin(tilt)
		var zz: float = ly * sin(tilt) + lz * cos(tilt)
		var lp: Vector3 = Vector3(c.x + lx, c.y + yy, c.z + zz)
		corners.append(o + ax * lp.x + Vector3.UP * lp.y + az * lp.z)
	var center: Vector3 = o + ax * c.x + Vector3.UP * c.y + az * c.z
	var faces: Array = [[0, 2, 3, 1], [4, 5, 7, 6], [0, 4, 6, 2], [1, 3, 7, 5], [2, 6, 7, 3], [0, 1, 5, 4]]
	for fi in faces.size():
		var f: Array = faces[fi]
		var a: Vector3 = corners[f[0]]
		var b: Vector3 = corners[f[1]]
		var cc: Vector3 = corners[f[2]]
		var d: Vector3 = corners[f[3]]
		var n: Vector3 = (b - a).cross(d - a).normalized()
		if n.dot((a + cc) * 0.5 - center) < 0.0:
			n = -n                                          # eksen takımı sol elli olabilir: normal dışa baksın
		var shade: Color = col.darkened(0.12) if fi < 4 else (col.lightened(0.05) if fi == 4 else col.darkened(0.3))
		for v in [a, b, cc, a, cc, d]:
			st.set_color(shade)
			st.set_normal(n)
			st.add_vertex(v)


func _build(ca: Array, kd: String) -> Dictionary:
	var p: Vector2 = ca[0]
	var out2: Vector2 = ca[1]
	var al2: Vector2 = ca[2]
	var o: Vector3 = Vector3(p.x / PX, 0.0, p.y / PX)
	var az: Vector3 = Vector3(out2.x, 0.0, out2.y).normalized()        # yerel z: yola doğru
	var ax: Vector3 = Vector3(al2.x, 0.0, al2.y).normalized()          # yerel x: kaldırım boyunca
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash(Vector3i(int(p.x), int(p.y), Game.day))
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# konteyner 1.3 m (x) × 0.8 m (z); yerel x ±0.65 dışı yanları, z -0.4 gerisi kaldırım (bordür ~ -0.45, y 0.15)
	match kd:
		"tasan":
			for i in 9 + rng.randi() % 6:
				var side: float = -1.0 if rng.randf() < 0.5 else 1.0
				var onwalk: bool = rng.randf() < 0.35
				var lx: float = side * (0.75 + rng.randf() * 0.9) if not onwalk else rng.randf_range(-1.2, 1.2)
				var lz: float = rng.randf_range(-0.35, 0.4) if not onwalk else rng.randf_range(-1.3, -0.6)
				var y0: float = 0.15 if onwalk else 0.0
				var sz: float = rng.randf_range(0.28, 0.48)
				var bc: Color = Color(0.07, 0.07, 0.08) if rng.randf() < 0.55 else (Color(0.14, 0.24, 0.52) if rng.randf() < 0.6 else Color(0.85, 0.85, 0.82))
				_box(st, o, ax, az, Vector3(lx, y0 + sz * 0.42, lz), Vector3(sz, sz * 0.85, sz * 0.9), bc, rng.randf_range(-0.2, 0.2))
			for i in 3:                                              # kapağın üstünde taşan poşetler
				var sz2: float = rng.randf_range(0.3, 0.42)
				_box(st, o, ax, az, Vector3(rng.randf_range(-0.45, 0.45), 1.18 + sz2 * 0.4, rng.randf_range(-0.2, 0.2)), Vector3(sz2, sz2 * 0.8, sz2), Color(0.08, 0.08, 0.09), 0.0)
			var cb: Color = Color(0.62, 0.48, 0.3)                    # ezilmiş karton koli
			_box(st, o, ax, az, Vector3(-0.9, 0.12, -0.9), Vector3(0.7, 0.22, 0.55), cb, 0.15)
			_box(st, o, ax, az, Vector3(0.95, 0.31, -0.95), Vector3(0.45, 0.32, 0.4), cb.darkened(0.1), 0.0)
			_box(st, o, ax, az, Vector3(rng.randf_range(-0.6, 0.6), 0.012, 0.75), Vector3(0.9, 0.02, 0.5), Color(0.25, 0.22, 0.12), 0.0)   # sızıntı lekesi
		"moloz":
			var sack: Color = Color(0.9, 0.88, 0.8)
			for i in 4 + rng.randi() % 4:                            # beyaz moloz çuvalları
				var lx2: float = rng.randf_range(0.8, 2.2) * (1.0 if i % 2 == 0 else -1.0)
				var lz2: float = rng.randf_range(-0.3, 0.45)
				var sc: Color = sack if rng.randf() < 0.7 else Color(0.35, 0.5, 0.3)
				_box(st, o, ax, az, Vector3(lx2, 0.27, lz2), Vector3(0.55, 0.5, 0.42), sc, rng.randf_range(-0.12, 0.12))
				_box(st, o, ax, az, Vector3(lx2, 0.55, lz2), Vector3(0.3, 0.1, 0.25), sc.darkened(0.15), 0.0)
			for i in 10:                                             # kırık fayans + tuğla yığını
				var t: Color = Color(0.72, 0.32, 0.2) if i % 3 == 0 else (Color(0.85, 0.85, 0.82) if i % 3 == 1 else Color(0.55, 0.55, 0.52))
				var hgt: float = 0.06 + float(i % 4) * 0.07
				_box(st, o, ax, az, Vector3(-1.4 + rng.randf_range(-0.4, 0.4), hgt, -0.05 + rng.randf_range(-0.3, 0.3)), Vector3(0.32, 0.1, 0.22), t, rng.randf_range(-0.3, 0.3))
			_box(st, o, ax, az, Vector3(-1.4, 0.12, 0.0), Vector3(0.9, 0.24, 0.7), Color(0.6, 0.58, 0.54), 0.0)   # toz/kum tabanı
			_box(st, o, ax, az, Vector3(1.0, 1.0, -0.62), Vector3(0.85, 2.0, 0.05), Color(0.62, 0.45, 0.28), -0.18)   # eski ahşap kapı, konteynere dayalı
			_box(st, o, ax, az, Vector3(1.0, 1.0, -0.6), Vector3(0.06, 0.06, 0.08), Color(0.8, 0.7, 0.3), -0.18)
		"esya":
			if rng.randf() < 0.55:                                    # eski kanepe
				var sf: Color = [Color(0.45, 0.28, 0.2), Color(0.35, 0.4, 0.3), Color(0.6, 0.5, 0.35)][rng.randi() % 3]
				var cx: float = 1.55
				_box(st, o, ax, az, Vector3(cx, 0.3, -0.85), Vector3(1.9, 0.3, 0.85), sf, 0.0)
				_box(st, o, ax, az, Vector3(cx, 0.15 + 0.0, -0.85), Vector3(1.8, 0.04, 0.75), Color(0.1, 0.1, 0.1), 0.0)
				_box(st, o, ax, az, Vector3(cx, 0.72, -1.22), Vector3(1.9, 0.6, 0.18), sf.darkened(0.08), 0.0)
				_box(st, o, ax, az, Vector3(cx - 0.9, 0.58, -0.85), Vector3(0.16, 0.3, 0.85), sf.darkened(0.1), 0.0)
				_box(st, o, ax, az, Vector3(cx + 0.9, 0.58, -0.85), Vector3(0.16, 0.3, 0.85), sf.darkened(0.1), 0.0)
				_box(st, o, ax, az, Vector3(cx + 0.3, 0.5, -0.8), Vector3(0.5, 0.1, 0.45), Color(0.85, 0.8, 0.6), 0.0)    # yırtık sünger
			else:                                                     # eski buzdolabı (yan yatmamış, kapısı bantlı)
				_box(st, o, ax, az, Vector3(1.2, 0.15 + 0.85, -0.85), Vector3(0.62, 1.7, 0.6), Color(0.9, 0.9, 0.86), 0.0)
				_box(st, o, ax, az, Vector3(1.2, 1.25, -0.54), Vector3(0.64, 0.03, 0.03), Color(0.3, 0.3, 0.3), 0.0)
				_box(st, o, ax, az, Vector3(1.47, 0.9, -0.54), Vector3(0.04, 0.35, 0.03), Color(0.5, 0.5, 0.5), 0.0)
				_box(st, o, ax, az, Vector3(1.2, 1.0, -0.54), Vector3(0.66, 0.06, 0.02), Color(0.85, 0.7, 0.2), 0.0)    # koli bandı
			_box(st, o, ax, az, Vector3(-0.95, 0.95, -0.15), Vector3(0.25, 1.9, 1.4), Color(0.8, 0.78, 0.7), -0.25)   # konteynere dayalı yatak
			for i in 4:
				_box(st, o, ax, az, Vector3(-0.83, 0.95 - 0.6 + float(i) * 0.4, -0.15), Vector3(0.02, 0.04, 1.3), Color(0.6, 0.6, 0.7), -0.25)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF          # v22 LOD kuralı: küçük parça gölgeye girmez
	mi.visibility_range_end = 95.0
	_root.add_child(mi)
	var lbl: Label3D = Label3D.new()
	lbl.text = "!"
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.font_size = 64
	lbl.font = preload("res://fonts/Inter-Bold.otf")
	lbl.pixel_size = 0.012
	lbl.outline_size = 16
	lbl.modulate = Color(1.0, 0.62, 0.15)
	lbl.outline_modulate = Color(0, 0, 0, 0.8)
	lbl.position = o + Vector3(0.0, 2.3, 0.0)
	lbl.visible = false
	mi.add_child(lbl)
	return {"n": mi, "k": kd, "p": p, "lbl": lbl}


# --- etkileşim ---
func _near(pos: Vector2) -> Vector2i:
	var best: float = NEAR_R
	var hit: Vector2i = Vector2i(-99999, -99999)
	for k in _piles:
		var e: Dictionary = _piles[k]
		var p: Vector2 = e["p"]
		var d: float = p.distance_to(pos)
		if d < best:
			best = d
			hit = k
	return hit


func hud_prompt(pos: Vector2) -> Dictionary:
	if not ENABLED or _piles.is_empty():
		return {}
	var k: Vector2i = _near(pos)
	if not _piles.has(k):
		return {}
	var kd: String = String((_piles[k] as Dictionary)["k"])
	return {"prompt": String(TITLE[kd]), "prompt_sub": String(SUB[kd]), "prompt_key": "E"}


func interact(pos: Vector2) -> bool:
	if not ENABLED or _piles.is_empty():
		return false
	var k: Vector2i = _near(pos)
	if not _piles.has(k):
		return false
	var kd: String = String((_piles[k] as Dictionary)["k"])
	var opts: Array = []
	match kd:
		"tasan":
			opts.append({"t": "Apartman yönetimine tutanak (saatsiz çöp, 1.032 ₺)", "cb": _resolve.bind(k, {"amir": 1}, [
				"Yönetici Nurten Hanım: \"Ben her ay toplantıda söylüyorum, dinleyen yok!\" Tutanağı imzalarken 4. kattakine baktı.",
				"Tutanak tuttun. Karşı balkondan bir teyze alkışladı, bir amca \"bir de bizim sokağa gel\" dedi.",
				"Kapıcı Ahmet Efendi tutanağı okuyup iç çekti: \"Abi saat 7'yi bekleyen kalmadı ki.\""], 0)})
			opts.append({"t": "Temizlik İşleri'ni telsizle çağır", "cb": _resolve.bind(k, {"vicdan": 1}, [
				"Telsiz: \"Ekip 20 dakikaya orada.\" Kırk dakika sonra geldiler. Yine de rekor.",
				"Çöp kamyonu geldi, işçi abi poşetleri havada yakaladı. Kedi sevindi, sen sevindin."], 0)})
			opts.append({"t": "Kendin konteynere at (-6 enerji)", "cb": _resolve.bind(k, {"vicdan": 2}, [
				"Eldiven yoktu, mendil vardı. Mahallede \"poşet taşıyan zabıta\" efsanesi başladı.",
				"Poşetleri attın. Bir tanesi patladı. Anlatılmayacak kadar karpuz kabuğu vardı."], 6)})
		"moloz":
			opts.append({"t": "Hafriyat tutanağı tut (ceza 4.850 ₺)", "cb": _resolve.bind(k, {"amir": 2}, [
				"Tadilatçı usta koşarak geldi: \"Abi kamyon yolda, alacaktık!\" Kamyon hep yolda, moloz hep burada.",
				"Çuvaldaki fatura fişinden 3 numaradaki tadilatı buldun. Usta \"zabıta dedektif olmuş\" dedi."], 0)})
			opts.append({"t": "Kapı kapı dolaşıp sahibini bul (-4 enerji)", "cb": _owner.bind(k)})
			opts.append({"t": "Görmezden gel", "cb": _ignore.bind("Moloz da sana baktı. Yarın bir çuval daha eklenmiş olacak.")})
		"esya":
			opts.append({"t": "Ücretsiz büyük eşya alım hattını ara", "cb": _resolve.bind(k, {"vicdan": 1, "amir": 1}, [
				"Alo Belediye: \"Yarın sabah alınır.\" Bu arada üç kişi koltuğa oturup çay içti.",
				"Eşya kaydedildi. Hat görevlisi: \"Buzdolabı mı? Çalışıyor mu? Sorma diyorlar ama merak ettim.\""], 0)})
			opts.append({"t": "Sahibine tutanak tut", "cb": _resolve.bind(k, {"amir": 1}, [
				"Sahibi: \"Atmadım ki, ihtiyacı olan alsın diye bıraktım!\" Felsefi bir savunma, ama tutanak tutanaktır."], 0)})
			opts.append({"t": "Bir dakika oturup dinlen (+3 enerji)", "cb": _rest})
	main.menu.open(String(TITLE[kd]), opts)
	return true


func _resolve(k: Vector2i, fx: Dictionary, lines: Array, cost: int) -> void:
	_done[k] = true
	_count_today += 1
	if cost > 0:
		Game.energy = maxi(0, Game.energy - cost)
	Game.stat("cop_denetimi")
	Game.apply_fx(fx)
	Sfx.play("topla", -6.0, randf_range(0.95, 1.05))
	var txt: String = String(lines[randi() % lines.size()])
	if _count_today == 5:
		txt += "  (Bugün 5. konteyner. Mahalle grubunda adın \"Çöp Şerifi\" oldu.)"
	main._on_toast(txt)
	if _piles.has(k):
		var e: Dictionary = _piles[k]
		(e["n"] as Node3D).queue_free()
		_piles.erase(k)


func _owner(k: Vector2i) -> void:
	Game.energy = maxi(0, Game.energy - 4)
	if randf() < 0.55:
		_resolve(k, {"amir": 2, "vicdan": 1}, [
			"Beşinci kapıda buldun: \"Damadın işi abi, ben karışmam.\" Damat çuvalları sırtladı, kayınvalide izledi."], 0)
	else:
		main._on_toast("Herkes \"bizim değil\" dedi. Moloz kendi kendine gelmiş. Belki de yeraltından fışkırdı.")
		Game.stats_changed.emit()


func _ignore(txt: String) -> void:
	main._on_toast(txt)


func _rest() -> void:
	Game.energy = mini(100, Game.energy + 3)
	Game.stats_changed.emit()
	main._on_toast("Yay sırtına battı ama manzara güzel. Geçen teyze: \"Evladım alacaksan çabuk ol, akşam toplanıyor.\"")
