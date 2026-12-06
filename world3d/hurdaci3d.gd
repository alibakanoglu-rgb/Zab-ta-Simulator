extends Node3D
# v351 D6b kalan: eskicinin oğlunun megafonlu hurdacı kamyoneti trafik şeridinde.
#  * Pazar hariç 10.00-18.00 arası, oyuncu bir caddeye 40 m yakınken 3-6 dakikada bir şansla (günde en çok 2 kez) trafik
#    sistemine (world/vehicles.gd) tek bir panel kamyonet eklenir: paslı mavi gövde, tavanda bağlı hurda yığını (eski
#    buzdolabı, çamaşır makinesi, soba boruları, ters sandalye, kalorifer peteği), kabin üstünde gri megafon borusu, iki
#    yanında elle boyanmış "HURDACI — ESKİ EŞYA ALINIR" yazısı. Konvoy temposundan da yavaş gider; arkasında trafik birikir.
#  * Yakındayken 6-10 sn'de bir megafon anonsu balonu ("Hurdacııı! Eski buzdolabı, çamaşır makinesi, kombi alıyoruuuz!").
#    Ara sıra arkasındaki sürücünün kornası ve balonu. (Gerçek megafon sesi yok: ses kaydı gerekir — BEKLEYEN.)
#  * E (kamyonetin yanında, ~7 m): sohbet (eskici Hüsnü Amca'nın oğlu Cengiz; babası el arabasıyla, o kamyonetle),
#    "Megafonu kıs" (öğle 13-14 ya da okul/hastane yakını şikâyeti: anons seyrekleşir, Amir +1), belge denetimi
#    (atık toplama izin belgesi + tavandaki yükün bağı: bağ gevşekse uyar, Vicdan +1).
#  * Oyuncudan ~90 m uzaklaşınca ya da 5 dk sonra trafikten çıkar. world3d._vehicle_kind "tur3d" anahtarını okur.
# KAPATMA: ENABLED = false.

const ENABLED: bool = true
const VEH = preload("res://world/vehicles.gd")
const TR3 = preload("res://world3d/terrain3d.gd")
const VM = preload("res://world3d/vehicle_mesh.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const PX: float = 8.0
const HIZ: float = 34.0                      # px/s (~15 km/sa: hurdacı temposu)
const GOVDE: Color = Color(0.22, 0.36, 0.52)
const ANONS: Array = ["Hurdacııı! Eski buzdolabı, çamaşır makinesi, kombi alıyoruuuz!",
	"Bozuk, çalışmayan, eskimiş... ne varsa alıyoruuuz!", "Hurda demir, bakır, alüminyum, akü alıyoruuuz!",
	"Eski soba, kalorifer peteği, karyola, kanepe alıyoruuuz!", "Hurdacı geldiii! Evde ne fazlalık varsa!",
	"Tüplü televizyon da alıyoruz abla, çalışmasın, olur!"]
const KORNA_BALON: Array = ["Çek şunu kenara kardeşim!", "Sağa yanaş da geçelim!", "Abi buzdolabı düşecek, bağla şunu!",
	"Megafonu kapat bari!"]
const SOHBET: Array = ["Cengiz camdan kolunu sarkıttı: \"Babam Hüsnü Amca'yı tanırsın, el arabasıyla sokak sokak gezer. Ben kamyonetle cadde cadde. Babam 'sen tembelsin' der, ben 'sen yavaşsın' derim. İkimiz de haklıyız.\"",
	"\"Bu megafonun kaydı on iki yıllık. Sesi değişti, ben değiştim, cümle aynı. Bir ara yeniden okutacaktım, babam 'bozma, mahalle bu sese alışık' dedi.\"",
	"\"Hurdanın da borsası var memur bey. Bakır çıkınca herkes kablo arar, demir düşünce kimse kapıdan bakmaz. Ben her gün geçerim, borsa ne derse desin.\""]

var w = null
var _v: Dictionary = {}
var _sus: Node3D = null
var _bitis_s: float = 0.0
var _sure: float = 0.0
var _anons_t: float = 0.0
var _korna_t: float = 0.0
var _t: float = 20.0
var _kisik: bool = false
var _denetlendi: bool = false
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _mat: StandardMaterial3D = null


func setup(world) -> void:
	w = world
	if not ENABLED:
		set_process(false)
		return
	_rng.randomize()
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.8


func _tr():
	if w == null or w.main == null:
		return null
	return w.main.get("traffic")


func _process(delta: float) -> void:
	if w == null or w.main == null or Game.paused:
		return
	if not _v.is_empty():
		_adim(delta)
		return
	_t -= delta
	if _t > 0.0:
		return
	_t = _rng.randf_range(180.0, 360.0)
	var h: float = Game.hour()
	if Game.weekday() == 6 or h < 10.0 or h >= 18.0:
		return
	var k: String = "hurdaci_%d" % Game.day
	if int(Game.flags.get(k, 0)) >= 2 or _rng.randf() > 0.6:
		return
	if w.mekan != null and bool(w.mekan.inside):
		return
	if _baslat(w.main.player.position):
		Game.flags[k] = int(Game.flags.get(k, 0)) + 1
	else:
		_t = 30.0


func _baslat(me: Vector2) -> bool:
	var tr = _tr()
	if tr == null or not ("paths" in tr):
		return false
	var bpi: int = -1
	var bs: float = 0.0
	var bd: float = 320.0
	for pi in tr.paths.size():
		var p: Dictionary = tr.paths[pi]
		if String(p.get("kind", "")) != "yol" or bool(p.get("mb", false)):
			continue
		var pts: PackedVector2Array = p["pts"]
		var cum: PackedFloat32Array = p["cum"]
		for i in range(1, pts.size()):
			var a: Vector2 = pts[i - 1]
			var b: Vector2 = pts[i]
			var ab: Vector2 = b - a
			var L2: float = ab.length_squared()
			if L2 < 1.0:
				continue
			var tt: float = clampf((me - a).dot(ab) / L2, 0.0, 1.0)
			var d: float = me.distance_to(a + ab * tt)
			if d < bd:
				bd = d
				bpi = pi
				bs = cum[i - 1] + sqrt(L2) * tt
	if bpi < 0:
		return false
	var pp: Dictionary = tr.paths[bpi]
	var uz: float = float(pp["len"])
	var yonler: Array = [1.0] if bool(pp.get("tek", false)) else ([1.0, -1.0] if _rng.randf() < 0.5 else [-1.0, 1.0])
	for yv in yonler:
		var dir: float = float(yv)
		var s0: float = bs - dir * 480.0          # oyuncudan ~60 m geride
		if s0 < 0.0 or s0 > uz:
			continue
		_v = {"path": bpi, "s": s0, "dir": dir, "speed": HIZ, "src": VEH.CAR_SRC[0], "lane": 14.0, "wait": 0.0,
			"honk_cd": 9999.0, "renk3d": GOVDE, "tur3d": "kamyonet"}
		tr.vehicles.append(_v)
		_sus_kur()
		_bitis_s = bs + dir * 600.0
		_sure = 0.0
		_anons_t = 1.5
		_korna_t = _rng.randf_range(10.0, 16.0)
		_kisik = false
		_denetlendi = false
		Game.toast.emit("Caddenin başından cızırtılı bir megafon: \"Hurdacııı!\" Tavanı buzdolabıyla dolu bir kamyonet ağır ağır geliyor, arkasında kuyruk.")
		return true
	return false


# Kamyonetin üstüne hurda yığını, megafon ve yan yazı (arac_cesit.kamyonet: tavan y≈2.25, en 1.96, boy -2.56..2.62).
func _sus_kur() -> void:
	_sus = Node3D.new()
	add_child(_sus)
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var demir: Color = Color(0.3, 0.3, 0.32)
	var pas: Color = Color(0.5, 0.3, 0.18)
	# tavan bagajı: iki uzun lata + dört ayak
	for sx in [-0.85, 0.85]:
		VM.box(st, Vector3(sx, 2.32, 0.4), Vector3(0.06, 0.06, 3.9), demir)
		for sz in [-1.4, 2.2]:
			VM.box(st, Vector3(sx, 2.27, sz), Vector3(0.08, 0.06, 0.08), demir)
	# yatırılmış eski buzdolabı (krem, kapı kolu)
	VM.box(st, Vector3(-0.3, 2.66, 0.9), Vector3(0.66, 0.62, 1.5), Color(0.9, 0.88, 0.8))
	VM.box(st, Vector3(-0.3, 2.98, 0.55), Vector3(0.2, 0.03, 0.06), Color(0.6, 0.6, 0.62))
	# çamaşır makinesi (beyaz küp, yuvarlak kapak)
	VM.box(st, Vector3(0.45, 2.65, -0.6), Vector3(0.6, 0.6, 0.6), Color(0.93, 0.93, 0.92))
	VM.box(st, Vector3(0.45, 2.65, -0.91), Vector3(0.36, 0.36, 0.02), Color(0.35, 0.38, 0.42))
	# soba boruları (paslı, çapraz)
	VM.box(st, Vector3(0.5, 2.48, 1.3), Vector3(0.14, 0.14, 1.9), pas)
	VM.box(st, Vector3(0.68, 2.62, 1.0), Vector3(0.12, 0.12, 1.4), pas)
	# kalorifer peteği (dilimli)
	for i in 6:
		VM.box(st, Vector3(-0.35 + float(i) * 0.1, 3.12, 1.0), Vector3(0.06, 0.4, 0.5), Color(0.82, 0.8, 0.74))
	# ters çevrilmiş sandalye (oturak + dört ayak yukarı)
	VM.box(st, Vector3(0.4, 3.02, -0.6), Vector3(0.42, 0.05, 0.42), Color(0.45, 0.3, 0.18))
	for ax in [-0.17, 0.17]:
		for az in [-0.17, 0.17]:
			VM.box(st, Vector3(0.4 + ax, 3.25, -0.6 + az), Vector3(0.04, 0.42, 0.04), Color(0.45, 0.3, 0.18))
	# bağlama halatı (sarı)
	for sz2 in [-0.6, 0.9]:
		VM.box(st, Vector3(0.0, 2.98, sz2), Vector3(1.8, 0.03, 0.03), Color(0.95, 0.8, 0.15))
	# megafon: kabin üstünde direk + gri koni (öne bakar)
	VM.box(st, Vector3(0.0, 2.45, -1.75), Vector3(0.05, 0.4, 0.05), demir)
	VM.box(st, Vector3(0.0, 2.7, -1.85), Vector3(0.22, 0.22, 0.2), Color(0.75, 0.76, 0.78))
	VM.box(st, Vector3(0.0, 2.7, -2.02), Vector3(0.4, 0.4, 0.14), Color(0.8, 0.81, 0.83))
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 140.0
	_sus.add_child(mi)
	for sx2 in [-1.0, 1.0]:
		var lb: Label3D = Label3D.new()
		lb.font = FONT
		lb.text = "HURDACI\nESKİ EŞYA ALINIR"
		lb.font_size = 40
		lb.pixel_size = 0.006
		lb.modulate = Color(0.98, 0.95, 0.85)
		lb.outline_size = 0
		lb.double_sided = false
		lb.position = Vector3(sx2 * 0.995, 1.75, 0.6)
		lb.rotation.y = PI * 0.5 * sx2
		lb.visibility_range_end = 45.0
		_sus.add_child(lb)
	_sus.visible = false


func _adim(delta: float) -> void:
	var tr = _tr()
	if tr == null or not _icinde(tr):
		_bitir()
		return
	_sure += delta
	var me: Vector2 = w.main.player.position
	var pose: Array = tr.pose_of(_v)
	var pp: Vector2 = pose[0]
	var dr: Vector2 = pose[1]
	if _sus != null and is_instance_valid(_sus):
		var x: float = pp.x / PX
		var z: float = pp.y / PX
		_sus.transform = Transform3D(Basis(Vector3.UP, atan2(-dr.x, -dr.y)), Vector3(x, TR3.at(x, z), z))
		_sus.visible = not (w.mekan != null and bool(w.mekan.inside))
	var dl: float = pp.distance_to(me)
	_anons_t -= delta
	if _anons_t <= 0.0:
		_anons_t = _rng.randf_range(6.0, 10.0) * (2.5 if _kisik else 1.0)
		if dl < (240.0 if _kisik else 420.0) and w.main.get("bubbles") != null:
			w.main.bubbles.say(pp, ("(kısık) " if _kisik else "") + String(ANONS[_rng.randi() % ANONS.size()]))
	_korna_t -= delta
	if _korna_t <= 0.0:
		_korna_t = _rng.randf_range(14.0, 24.0)
		if dl < 360.0:
			Sfx.play("korna", -8.0 - dl / 360.0 * 10.0, 1.05)
			if w.main.get("bubbles") != null:
				var arka: Vector2 = pp - dr.normalized() * 60.0
				w.main.bubbles.say(arka, String(KORNA_BALON[_rng.randi() % KORNA_BALON.size()]))
	var ls: float = float(_v["s"])
	var dir: float = float(_v["dir"])
	var gecti: bool = (ls - _bitis_s) * dir > 0.0
	if (gecti and dl > 720.0) or (_sure > 300.0 and dl > 400.0) or _sure > 480.0:
		_bitir()


func _icinde(tr) -> bool:
	for v in tr.vehicles:
		if is_same(v, _v):
			return true
	return false


func _bitir() -> void:
	var tr = _tr()
	if tr != null and not _v.is_empty():
		tr.vehicles.erase(_v)
	_v = {}
	if _sus != null and is_instance_valid(_sus):
		_sus.queue_free()
	_sus = null


# ---------- etkileşim ----------
func _yakin() -> bool:
	var tr = _tr()
	if _v.is_empty() or tr == null or bool(w.main.car.driving):
		return false
	return tr.position_of(_v).distance_to(w.main.player.position) < 7.0 * PX


func hud_prompt() -> Dictionary:
	if not _yakin():
		return {}
	return {"prompt": "Hurdacı kamyoneti (Cengiz)", "prompt_sub": "E: sohbet · megafonu kıs · belge ve yük denetimi", "prompt_key": "E"}


func key_e() -> bool:
	if not _yakin():
		return false
	var ops: Array = [{"t": "Sohbet et", "cb": _sohbet}]
	if not _kisik:
		ops.append({"t": "\"Megafonu kıs, ilerde okul/hastane var\"", "cb": _kis})
	if not _denetlendi:
		ops.append({"t": "Belge ve tavandaki yükü denetle", "cb": _denetle})
	w.main.menu.open("Kamyonet yavaşladı, camdan bir kol sarktı: \"Buyur amirim, bir şey mi satacaksın?\"", ops)
	return true


func _sohbet() -> void:
	Game.advance_minutes(3)
	Game.toast.emit(String(SOHBET[_rng.randi() % SOHBET.size()]))


func _kis() -> void:
	_kisik = true
	_anons_t = 12.0
	Game.amir += 1
	Game.stat("uyari")
	Game.stats_changed.emit()
	Game.toast.emit("\"Kısarım amirim.\" Cengiz düğmeyi çevirdi; megafon artık fısıltıyla \"hurdacııı\" diyor. \"Kısınca kimse duymuyor ama, babam gibi bağırarak mı gezeyim?\" (Amir +1)")


func _denetle() -> void:
	_denetlendi = true
	Game.advance_minutes(4)
	if _rng.randf() < 0.5:
		Game.vicdan += 1
		Game.stats_changed.emit()
		Game.toast.emit("İzin belgesi torpidoda, laminasyonlu, tarihi geçerli. Ama tavandaki buzdolabının halatı gevşek: birlikte yeniden bağladınız. Cengiz: \"Geçen ay bir kombi düştü, kombi sağlam çıktı, ben şaşırdım.\" (Vicdan +1)")
	else:
		Game.toast.emit("Belge tamam, halat sıkı, plaka temiz. Cengiz gururla: \"Babamdan öğrendim: yük bağı namustur.\" Denetimden alnının akıyla çıktı; sen de bir şey bulamadın, o da bir şey satamadı.")
