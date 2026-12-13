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
# v353 D6b kalan: balkondan seslenilince kamyonet sağa çekip durur (SESLEN_ON). Yolculuğun ~20. sn'sinden sonra yolun
#    yakınında (≤16 m) gerçek bir balkon varsa (balkon_hayat3d kaydı) bir teyze balkona çıkıp el sallar: "Hurdacııı, dur!"
#    Kamyonet kaldırıma yanaşır (vehicles kerb + hold; arkasında kuyruk, korna), Cengiz inip binanın önüne yürür, balkonla
#    yukarı-aşağı pazarlık eder, apartmana girer, sırtında eski eşyayla (çamaşır makinesi/tüplü TV/soba) döner; eşya tavana
#    eklenir, kamyonet yoluna devam eder. Bu sırada E: "Pazarlığa aracı ol" (Vicdan +1) ya da "Şeridi kapattın, çabuk ol"
#    (Amir +1, Cengiz koşar). Oyuncu uzaklaşırsa (≥150 m) ya da iç mekâna girerse sahne hemen kapanır.
# v358: Cengiz yolda yürürken (balkon yolun karşısındaysa) bulunduğu noktada araçlar durur (vehicles ek_engel
#    "hurdaci_cengiz"); kaldırıma çıkınca ya da sahne bitince engel kalkar. KAPATMA: YAYA_ENGEL = false.
# v361: seslenen teyzenin balkonu balkon_hayat3d'de rezerve edilir (aynı balkonda iki kişi olmaz; BH.REZERVE_ON).
# KAPATMA: ENABLED = false (hepsi) · SESLEN_ON = false (yalnız balkondan seslenme).

const ENABLED: bool = true
const SESLEN_ON: bool = true
const YAYA_ENGEL: bool = true                # v358
const VEH = preload("res://world/vehicles.gd")
const BH = preload("res://world3d/balkon_hayat3d.gd")
const KR = preload("res://world3d/karakter3d.gd")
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

const PAZARLIK: Array = [
	["Abla ne var elinde?", "Eski çamaşır makinesi! Sıkmıyor ama yıkıyor!"],
	["Kaçıncı kat?", "Dördüncü! Asansör yok, kusura bakma!"],
	["Yüz elli veririm abla.", "Yüz elli mi? Ben onu yirmi yıl önce maaşımla aldım!"],
	["İki yüz, son!", "İki yüz elli, dua da ederim!"],
	["Tamam, iki yüz yirmi, çay da içerim.", "Çay demlendi zaten, gel hadi!"]]
const ESYA: Array = [["çamaşır makinesi", Color(0.93, 0.93, 0.92), Vector3(0.6, 0.62, 0.6)],
	["tüplü televizyon", Color(0.2, 0.2, 0.22), Vector3(0.62, 0.5, 0.5)],
	["eski soba", Color(0.25, 0.22, 0.2), Vector3(0.45, 0.6, 0.45)],
	["ütü masası ile mikser kutusu", Color(0.75, 0.6, 0.4), Vector3(0.55, 0.4, 0.4)]]

var w = null
var _v: Dictionary = {}
var _seslendi: bool = false                 # bu yolculukta seslenme denendi mi
var _sahne: Dictionary = {}                 # {"t", "faz", "c": balkon m, "di", "y", "alt": kaldırım m, "teyze": {d,n}, "cengiz": {d,n}, "yuk": Node3D, "esya": int, "pi", "hiz"}
var _an: float = 0.0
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
	var tr0 = _tr()
	if tr0 == null or not ("paths" in tr0):
		return false
	var bpi: int = -1
	var bs: float = 0.0
	var bd: float = 320.0
	for pi in tr0.paths.size():
		var p: Dictionary = tr0.paths[pi]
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
	var pp: Dictionary = tr0.paths[bpi]
	var uz: float = float(pp["len"])
	var yonler: Array = [1.0] if bool(pp.get("tek", false)) else ([1.0, -1.0] if _rng.randf() < 0.5 else [-1.0, 1.0])
	for yv in yonler:
		var dir: float = float(yv)
		var s0: float = bs - dir * 480.0          # oyuncudan ~60 m geride
		if s0 < 0.0 or s0 > uz:
			continue
		_v = {"path": bpi, "s": s0, "dir": dir, "speed": HIZ, "src": VEH.CAR_SRC[0], "lane": 14.0, "wait": 0.0,
			"honk_cd": 9999.0, "renk3d": GOVDE, "tur3d": "kamyonet"}
		tr0.vehicles.append(_v)
		_sus_kur()
		_bitis_s = bs + dir * 600.0
		_sure = 0.0
		_anons_t = 1.5
		_korna_t = _rng.randf_range(10.0, 16.0)
		_kisik = false
		_denetlendi = false
		_seslendi = false
		_sahne = {}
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
	var tr0 = _tr()
	if tr0 == null or not _icinde(tr0):
		_bitir()
		return
	_sure += delta
	var me: Vector2 = w.main.player.position
	var pose: Array = tr0.pose_of(_v)
	var pp: Vector2 = pose[0]
	var dr: Vector2 = pose[1]
	if _sus != null and is_instance_valid(_sus):
		var x: float = pp.x / PX
		var z: float = pp.y / PX
		_sus.transform = Transform3D(Basis(Vector3.UP, atan2(-dr.x, -dr.y)), Vector3(x, TR3.at(x, z), z))
		_sus.visible = not (w.mekan != null and bool(w.mekan.inside))
	var dl: float = pp.distance_to(me)
	_an += delta
	if SESLEN_ON:
		if not _sahne.is_empty():
			_sahne_adim(delta, pp, dr, dl)
		elif not _seslendi and _sure > 20.0 and dl < 480.0:
			_seslen_dene(pp)
	_anons_t -= delta
	if _anons_t <= 0.0 and _sahne.is_empty():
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
	if not _sahne.is_empty() and _sure < 470.0:
		return
	if (gecti and dl > 720.0) or (_sure > 300.0 and dl > 400.0) or _sure > 480.0:
		_bitir()


func _icinde(tr0) -> bool:
	for v in tr0.vehicles:
		if is_same(v, _v):
			return true
	return false


func _bitir() -> void:
	_sahne_bitir()
	var tr0 = _tr()
	if tr0 != null and not _v.is_empty():
		tr0.vehicles.erase(_v)
	_v = {}
	if _sus != null and is_instance_valid(_sus):
		_sus.queue_free()
	_sus = null


# ---------- v353: balkondan seslenme ----------
func _seslen_dene(pp: Vector2) -> void:
	_seslendi = true
	if _rng.randf() > 0.6 or (w.mekan != null and bool(w.mekan.inside)):
		return
	var pm: Vector2 = pp / PX
	var b: Dictionary = BH.yakin_balkon(pm, 16.0, "hurdaci")     # v361: dolu balkonu atla
	if b.is_empty() or bool(b.get("ipli", false)):
		return
	var c: Vector2 = b["p"]
	var di: Vector2 = b["dis"]
	var yb: float = float(b["y"])
	if yb - TR3.at(c.x, c.y) > 22.0:
		return                                    # çok yüksek kat: aşağıdan duyulmaz
	var teyze: Dictionary = _kisi_yukle(String(["teyze", "yaya_teyze_1", "yaya_teyze_3"][_rng.randi() % 3]), "yaya_teyze_2")
	if teyze.is_empty():
		return
	var tp: Vector2 = c + di * 0.5
	(teyze["n"] as Node3D).transform = Transform3D(Basis(Vector3.UP, atan2(-di.x, -di.y)), Vector3(tp.x, yb, tp.y))
	_sahne = {"t": 0.0, "faz": "durdur", "c": c, "di": di, "y": yb, "alt": c + di * 1.9, "teyze": teyze, "cengiz": {},
		"yuk": null, "esya": _rng.randi() % ESYA.size(), "pi": 0, "pt": 0.0, "hiz": 1.0, "aracilik": false}
	BH.rezerve(c, yb, "hurdaci")                  # v361: balkon hayatı buraya ikinci kişi koymasın
	_v["kerb"] = true
	_v["hold"] = 9999.0
	if w.main.get("bubbles") != null:
		w.main.bubbles.say(tp * PX, "Hurdacııı! Dur oğlum dur! Bizde eski %s var!" % String(ESYA[int(_sahne["esya"])][0]))
	Game.toast.emit("Bir balkondan teyze el sallıyor: \"Hurdacııı!\" Kamyonet dörtlüleri yakmadan kaldırıma yanaştı, arkasındaki araçlar sıkıştı.")


func _kisi_yukle(ad: String, yedek: String) -> Dictionary:
	var n: Node3D = KR.yukle(ad)
	if n == null:
		n = KR.yukle(yedek)
	if n == null:
		return {}
	add_child(n)
	var d: Dictionary = KR.hazirla(n)
	if d.get("sk") == null:
		n.queue_free()
		return {}
	return {"d": d, "n": n}


func _yuru(k: Dictionary, hedef: Vector2, hiz: float, delta: float) -> bool:
	var n: Node3D = k["n"]
	var p: Vector2 = Vector2(n.position.x, n.position.z)
	var f: Vector2 = hedef - p
	var adim: float = hiz * delta
	if f.length() <= adim:
		n.position = Vector3(hedef.x, TR3.at(hedef.x, hedef.y), hedef.y)
		return true
	p += f.normalized() * adim
	n.transform = Transform3D(Basis(Vector3.UP, atan2(-f.x, -f.y)), Vector3(p.x, TR3.at(p.x, p.y), p.y))
	return false


func _sahne_adim(delta: float, pp: Vector2, dr: Vector2, dl: float) -> void:
	if dl > 1200.0 or (w.mekan != null and bool(w.mekan.inside)):
		_sahne_bitir()
		return
	var hz: float = float(_sahne["hiz"])
	_sahne["t"] = float(_sahne["t"]) + delta * hz
	var t: float = float(_sahne["t"])
	var faz: String = String(_sahne["faz"])
	var ty: Dictionary = _sahne["teyze"]
	var cz: Dictionary = _sahne["cengiz"]
	var alt: Vector2 = _sahne["alt"]
	var di: Vector2 = _sahne["di"]
	var tp: Vector2 = (_sahne["c"] as Vector2) + di * 0.5
	var bub = w.main.get("bubbles")
	var vm: Vector2 = pp / PX
	var yan: Vector2 = Vector2(-dr.y, dr.x).normalized()   # şerit kaydırmasıyla aynı taraf: kaldırım tarafı = -yan
	var kapi: Vector2 = vm - yan * 1.3 + dr.normalized() * -0.4
	if not ty.is_empty() and is_instance_valid(ty["n"]):
		KR.poz(ty["d"], "selam" if faz == "durdur" or faz == "pazarlik" else "dur", _an, 0.7)
	if YAYA_ENGEL:
		var eng: Array = []
		if (faz == "git" or faz == "don") and not cz.is_empty() and is_instance_valid(cz["n"]):
			var c3: Vector3 = (cz["n"] as Node3D).position
			eng.append(Vector2(c3.x, c3.z) * PX)
		_yaya_engel(eng)
	match faz:
		"durdur":
			if t > 3.0:
				cz = _kisi_yukle("hamal", "yaya_esnaf_1")
				if cz.is_empty():
					_sahne_bitir()
					return
				_sahne["cengiz"] = cz
				(cz["n"] as Node3D).position = Vector3(kapi.x, TR3.at(kapi.x, kapi.y), kapi.y)
				_sahne["faz"] = "git"
		"git":
			if _yuru(cz, alt, 1.4 * hz, delta):
				(cz["n"] as Node3D).rotation.y = atan2(di.x, di.y)          # balkona (binaya) bakar
				KR.poz(cz["d"], "konus", _an, 1.3)
				_sahne["faz"] = "pazarlik"
				_sahne["pt"] = 0.0
			else:
				KR.poz(cz["d"], "yuru", _an * hz, 1.3)
		"pazarlik":
			KR.poz(cz["d"], "konus", _an, 1.3)
			_sahne["pt"] = float(_sahne["pt"]) - delta * hz
			if float(_sahne["pt"]) <= 0.0:
				var i: int = int(_sahne["pi"])
				if i >= PAZARLIK.size():
					_sahne["faz"] = "icerde"
					_sahne["t"] = 0.0
					(cz["n"] as Node3D).visible = false          # apartmana girdi
					return
				var satir: Array = PAZARLIK[i]
				if bub != null:
					bub.say(alt * PX, String(satir[0]))
					bub.say(tp * PX + Vector2(0, -24), String(satir[1]))
				_sahne["pi"] = i + 1
				_sahne["pt"] = 4.0
		"icerde":
			if t > 9.0:
				(cz["n"] as Node3D).visible = true
				var e: Array = ESYA[int(_sahne["esya"])]
				var yuk: MeshInstance3D = MeshInstance3D.new()
				var bm: BoxMesh = BoxMesh.new()
				bm.size = e[2]
				yuk.mesh = bm
				var m: StandardMaterial3D = StandardMaterial3D.new()
				m.albedo_color = e[1]
				m.roughness = 0.7
				yuk.material_override = m
				yuk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				(cz["n"] as Node3D).add_child(yuk)
				yuk.position = Vector3(0.0, 1.25, 0.25)          # sırtında
				_sahne["yuk"] = yuk
				_sahne["yuk_y"] = (e[2] as Vector3).y
				_sahne["faz"] = "don"
				if bub != null:
					bub.say(tp * PX + Vector2(0, -24), "Güle güle kullan oğlum! Kapıyı çekmeyi unutma!")
		"don":
			KR.poz(cz["d"], "tasi", _an * hz, 1.3)
			if _yuru(cz, kapi, 1.1 * hz, delta):
				_yuk_tavana()
				_sahne["faz"] = "bin"
				_sahne["t"] = 0.0
				(cz["n"] as Node3D).visible = false
		"bin":
			if t > 2.0:
				var esya: String = String(ESYA[int(_sahne["esya"])][0])
				if bub != null:
					bub.say(pp, "Hurdacııı! %s da aldık, yer daha var!" % esya.capitalize())
				_sahne_bitir()
				_anons_t = 5.0


# Taşınan eşya tavandaki yığına eklenir (o yolculuk boyunca görünür).
func _yuk_tavana() -> void:
	var yuk = _sahne.get("yuk")
	if yuk == null or not is_instance_valid(yuk) or _sus == null or not is_instance_valid(_sus):
		return
	(yuk as Node3D).get_parent().remove_child(yuk)
	_sus.add_child(yuk)
	(yuk as Node3D).position = Vector3(0.05, 3.3 + float(_sahne.get("yuk_y", 0.5)) * 0.5, 1.85)
	(yuk as Node3D).rotation = Vector3(0.0, 0.3, 0.12)
	_sahne["yuk"] = null


# v358: yürüyen Cengiz'in önünde araçlar durur (world/vehicles.gd ek_engel; px nokta, boş liste kaldırır).
func _yaya_engel(px: Array) -> void:
	if w == null or w.main == null or w.main.get("traffic") == null or not ("ek_engel" in w.main.traffic):
		return
	if px.is_empty():
		w.main.traffic.ek_engel.erase("hurdaci_cengiz")
	else:
		w.main.traffic.ek_engel["hurdaci_cengiz"] = px


func _sahne_bitir() -> void:
	_yaya_engel([])
	BH.birak("hurdaci")
	if _sahne.is_empty():
		return
	for a in ["teyze", "cengiz"]:
		var k: Dictionary = _sahne[a]
		if not k.is_empty() and is_instance_valid(k["n"]):
			(k["n"] as Node).queue_free()
	_sahne = {}
	if not _v.is_empty():
		_v["kerb"] = false
		_v["hold"] = 0.0


# ---------- etkileşim ----------
func _yakin() -> bool:
	var tr0 = _tr()
	if _v.is_empty() or tr0 == null or bool(w.main.car.driving):
		return false
	var me: Vector2 = w.main.player.position
	if not _sahne.is_empty():
		var cz: Dictionary = _sahne["cengiz"]
		if not cz.is_empty() and is_instance_valid(cz["n"]) and (cz["n"] as Node3D).visible:
			var cp: Vector3 = (cz["n"] as Node3D).position
			if Vector2(cp.x, cp.z).distance_to(me / PX) < 5.0:
				return true
	return tr0.position_of(_v).distance_to(me) < 7.0 * PX


func hud_prompt() -> Dictionary:
	if not _yakin():
		return {}
	if not _sahne.is_empty():
		return {"prompt": "Hurdacı balkonla pazarlıkta", "prompt_sub": "E: aracı ol · acele ettir · sohbet", "prompt_key": "E"}
	return {"prompt": "Hurdacı kamyoneti (Cengiz)", "prompt_sub": "E: sohbet · megafonu kıs · belge ve yük denetimi", "prompt_key": "E"}


func key_e() -> bool:
	if not _yakin():
		return false
	if not _sahne.is_empty():
		var ops2: Array = []
		if String(_sahne["faz"]) == "pazarlik" and not bool(_sahne["aracilik"]):
			ops2.append({"t": "Pazarlığa aracı ol (\"İkiniz de haklısınız, iki yüz yirmi beş\")", "cb": _aracilik})
		if float(_sahne["hiz"]) < 1.5:
			ops2.append({"t": "\"Şeridi kapattın, çabuk ol!\"", "cb": _acele})
		ops2.append({"t": "Sohbet et", "cb": _sohbet})
		w.main.menu.open("Kamyonet kaldırıma yanaşmış, arkada korna konseri. Cengiz bir balkona bir sana bakıyor.", ops2)
		return true
	var ops: Array = [{"t": "Sohbet et", "cb": _sohbet}]
	if not _kisik:
		ops.append({"t": "\"Megafonu kıs, ilerde okul/hastane var\"", "cb": _kis})
	if not _denetlendi:
		ops.append({"t": "Belge ve tavandaki yükü denetle", "cb": _denetle})
	w.main.menu.open("Kamyonet yavaşladı, camdan bir kol sarktı: \"Buyur amirim, bir şey mi satacaksın?\"", ops)
	return true


func _aracilik() -> void:
	if _sahne.is_empty():
		return
	_sahne["aracilik"] = true
	_sahne["pi"] = PAZARLIK.size() - 1
	_sahne["pt"] = 0.0
	Game.vicdan += 1
	Game.stats_changed.emit()
	Game.toast.emit("Aşağıdan Cengiz'e, yukarıdan teyzeye baktın: \"İki yüz yirmi beş, kimse küsmesin.\" Teyze: \"Zabıta bey de dedi, tamam!\" Cengiz: \"Zabıtayla pazarlık mı olur, tamam.\" (Vicdan +1)")


func _acele() -> void:
	if _sahne.is_empty():
		return
	_sahne["hiz"] = 2.0
	Game.amir += 1
	Game.stat("uyari")
	Game.stats_changed.emit()
	Game.toast.emit("\"Arkada on araba bekliyor Cengiz, koş!\" Cengiz koşar adım apartmana daldı. Teyze balkondan: \"Merdivende koşma, düşersin!\" (Amir +1)")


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
