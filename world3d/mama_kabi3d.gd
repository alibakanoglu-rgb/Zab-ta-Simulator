extends Node3D
# v302 D7c kalan "mama kabı boşsa oyuncu doldurabilsin": sokak kedisi köşelerindeki mavi mama kaplarının bir kısmı
#  (kap + gün + sabah/akşam yarısı karması, ~%35) boş: kabın dibi görünür, yanında bir kedi oturmuş kaba bakıyor,
#  oyuncu yaklaşınca "Miyav?" der.
#  E (boş kabın 1,6 m yakını):
#   - çantada mama varsa "mamadan doldur" (1 porsiyon),
#   - yoksa 150 m içinde market/bakkal varsa "koşup bir paket mama al ve doldur" (60 ₺, 6 dk; paket 5 porsiyon,
#     biri hemen kaba, 4'ü çantada — Game.flags.mama_porsiyon),
#   - "sonra bakarım".
#  Dolunca kap dolu çizilir, kedi başını eğip yer; günün ilk doldurması Vicdan +1. Doldurulan kap o yarım gün dolu kalır.
# v305: kedi teyzesi Saadet Hanım (kedi_hayat3d) bir köşede mama döktüğünde o köşenin kabı da dolar (teyze_doldur).
# v312 kalan "köpek mama kabı": sokak köpeklerinin (kulağı sarı küpeli, uyuyan) metal kabının da bir kısmı boş; boş kabın
#  dibi görünür, köpek "Hav?" der. Aynı E menüsü (çantadaki mama ortak; marketten "köpek maması"); dolunca "Hav! Hav!".
#  Kayıt: street_furniture3d._dog → furniture_life.add_dog_bowl. KAPATMA: KOPEK_ON = false.
# Bağlar: street_furniture3d._cats → furniture_life.add_bowl; world3d.setup → ek_etkilesim. KAPATMA: ENABLED = false.

const ENABLED: bool = true
const PX: float = 8.0
const TR = preload("res://world3d/terrain3d.gd")
const VM = preload("res://world3d/vehicle_mesh.gd")
const FLIFE = preload("res://world/furniture_life.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const WALK_Y: float = 0.15
const YAKIN_M: float = 35.0
const E_M: float = 1.6
const BOS_P: float = 0.35
const PAKET: int = 60
const PAKET_PORSIYON: int = 5
const KOPEK_ON: bool = true          # v312
const KOPEK_DOLDUR: Array = [
	"Mamayı metal kaba döktün; tıkırtıyı duyan köpek gözünü açtı, kulağındaki sarı küpe parladı. Kalktı, kuyruğunu iki kez salladı, gömüldü.",
	"Kap doldu. Köpek önce elini kokladı, sonra mamayı. Mama kazandı ama sen de ikinci oldun; fena değil.",
	"Köpeğe kedi maması verdin. Burun kıvırmadı: sokakta seçici olan yaşamaz. Kuyruk sallaması pervane gibi.",
]
const KEDI_RENK: Array = [
	[Color(0.85, 0.52, 0.22), Color(0.95, 0.85, 0.7)],
	[Color(0.45, 0.45, 0.47), Color(0.85, 0.85, 0.85)],
	[Color(0.1, 0.09, 0.09), Color(0.95, 0.95, 0.92)],
	[Color(0.9, 0.75, 0.55), Color(0.98, 0.96, 0.92)],
]
const DOLDUR: Array = [
	"Mamayı kaba döktün; tıkırtıyı duyan kedi bir saniyede başını gömdü. Teşekkür etmedi ama kuyruğu dik. Bu, kedi dilinde \"tutanak yok\" demek.",
	"Kap doldu. Kedi önce sana, sonra mamaya, sonra yine sana baktı. Sonunda mamayı seçti; anlaşılır.",
	"Kabı doldurdun; köşeden iki kedi daha çıktı. Mahallede haber hızlı yayılıyor: \"Zabıta mama dağıtıyor.\"",
]
const MARKET: Array = [
	"Köşedeki bakkala koştun: \"Bir paket kedi maması!\" Bakkal göz kırptı: \"Saadet Hanım'ın kedileri mi? Onlar marka seçer, en iyisinden vereyim.\"",
	"Markette mama rafını buldun, kasada sıra vardı. Önündeki teyze paketine bakıp \"Hangi sokağın kedileri?\" diye sordu. Sohbet uzadı.",
]

var w = null
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _mat: StandardMaterial3D = null
var _bos_mesh: ArrayMesh = null
var _kopek_bos: ArrayMesh = null     # v312
var _ye_mesh: Array = []             # renk başına başı eğik kedi
var _otur_m: Array = []              # renk başına oturan kedi
var _root: Node3D = null
var _anah: String = ""
var _tara: float = 0.5
var _an: float = 0.0
var _kaplar: Array = []              # {key, mama: Vector2, su: Vector2, kedi: MeshInstance3D, ort: MeshInstance3D, dolu: bool, renk}
var _dolu: Dictionary = {}           # "yarım gün|key" → true
var _aktif: int = -1
var _soz: Label3D = null
var _soz_t: float = 0.0
var _miyav_t: float = 3.0


func setup(wd) -> void:
	w = wd
	if not ENABLED:
		set_process(false)
		return
	_rng.randomize()
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.85
	for rc in KEDI_RENK:
		var k1: Color = (rc as Array)[0]
		var k2: Color = (rc as Array)[1]
		# oturan, kaba bakan kedi (ileri −Z)
		var st: SurfaceTool = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		VM.box(st, Vector3(0.0, 0.14, 0.04), Vector3(0.17, 0.26, 0.22), k1)
		VM.box(st, Vector3(0.0, 0.16, -0.05), Vector3(0.12, 0.16, 0.04), k2)          # göğüs
		VM.box(st, Vector3(0.0, 0.33, -0.04), Vector3(0.15, 0.13, 0.13), k1)          # baş
		VM.box(st, Vector3(-0.045, 0.42, -0.04), Vector3(0.04, 0.05, 0.03), k1)
		VM.box(st, Vector3(0.045, 0.42, -0.04), Vector3(0.04, 0.05, 0.03), k1)
		VM.box(st, Vector3(-0.035, 0.03, -0.08), Vector3(0.04, 0.06, 0.05), k2)       # ön patiler
		VM.box(st, Vector3(0.035, 0.03, -0.08), Vector3(0.04, 0.06, 0.05), k2)
		VM.box(st, Vector3(0.09, 0.02, 0.14), Vector3(0.18, 0.035, 0.035), k1)        # kuyruk yerde
		_otur_m.append(st.commit())
		# başı kaba eğik, yiyen kedi
		var sk: SurfaceTool = SurfaceTool.new()
		sk.begin(Mesh.PRIMITIVE_TRIANGLES)
		VM.box(sk, Vector3(0, 0.2, 0.08), Vector3(0.17, 0.15, 0.4), k1)
		VM.box(sk, Vector3(0, 0.21, 0.13), Vector3(0.175, 0.08, 0.16), k2)
		VM.box(sk, Vector3(0, 0.12, -0.17), Vector3(0.15, 0.12, 0.13), k1)
		VM.box(sk, Vector3(-0.045, 0.195, -0.17), Vector3(0.04, 0.05, 0.03), k1)
		VM.box(sk, Vector3(0.045, 0.195, -0.17), Vector3(0.04, 0.05, 0.03), k1)
		for o in [Vector2(-0.06, -0.06), Vector2(0.06, -0.06), Vector2(-0.06, 0.22), Vector2(0.06, 0.22)]:
			var ov: Vector2 = o
			VM.box(sk, Vector3(ov.x, 0.065, ov.y), Vector3(0.04, 0.13, 0.04), k1)
		VM.box(sk, Vector3(0, 0.33, 0.38), Vector3(0.035, 0.035, 0.22), k2)
		_ye_mesh.append(sk.commit())
	var so: SurfaceTool = SurfaceTool.new()
	so.begin(Mesh.PRIMITIVE_TRIANGLES)
	VM.box(so, Vector3(0.0, 0.0, 0.0), Vector3(0.145, 0.004, 0.145), Color(0.17, 0.33, 0.72))   # boş kabın dibi
	VM.box(so, Vector3(0.03, 0.003, -0.02), Vector3(0.018, 0.004, 0.012), Color(0.42, 0.27, 0.14))  # tek kırıntı
	_bos_mesh = so.commit()
	var sk2: SurfaceTool = SurfaceTool.new()
	sk2.begin(Mesh.PRIMITIVE_TRIANGLES)
	VM.box(sk2, Vector3(0.0, 0.0, 0.0), Vector3(0.185, 0.004, 0.185), Color(0.5, 0.5, 0.52))       # boş metal kabın dibi
	VM.box(sk2, Vector3(-0.04, 0.003, 0.03), Vector3(0.02, 0.004, 0.015), Color(0.42, 0.28, 0.15))
	_kopek_bos = sk2.commit()


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.get("inside"))


func _yarim() -> String:
	return "%d%s" % [Game.day, "s" if Game.hour() < 14.0 else "a"]


func _anahtar(m: Vector2) -> String:
	return "%d,%d" % [int(round(m.x * 4.0)), int(round(m.y * 4.0))]


func _h(k: String) -> float:
	return float(absi(hash(k)) % 1000) / 1000.0


func _process(delta: float) -> void:
	if w == null or w.main == null or Game.paused:
		return
	_an += delta
	if _soz != null and _soz_t > 0.0:
		_soz_t -= delta
		_soz.visible = _soz_t > 0.0
	_animasyon(delta)
	_tara -= delta
	if _tara > 0.0:
		return
	_tara = 2.0
	var pm: Vector2 = w.main.player.position / PX
	var h: float = Game.hour()
	var acik: bool = h >= 6.5 and h < 22.5 and not _icerde()
	var anah: String = "%s|%d|%d|%d|%s" % [_yarim(), FLIFE.bowls.size() + FLIFE.dog_bowls.size() * 1000, int(floor(pm.x / 15.0)), int(floor(pm.y / 15.0)), str(acik)]
	if anah == _anah:
		return
	_anah = anah
	_kur(pm, acik)


func _temizle() -> void:
	_kaplar.clear()
	_aktif = -1
	if _root != null and is_instance_valid(_root):
		_root.queue_free()
	_root = null


func _kur(pm: Vector2, acik: bool) -> void:
	_temizle()
	if not acik:
		return
	_root = Node3D.new()
	_root.name = "MamaKabi"
	add_child(_root)
	var y: String = _yarim()
	for b in FLIFE.bowls:
		var ba: Array = b
		var mm: Vector2 = ba[0]
		if mm.distance_to(pm) > YAKIN_M:
			continue
		var key: String = _anahtar(mm)
		if _h(key + "|" + y) >= BOS_P:
			continue
		var su: Vector2 = ba[1]
		var dolu: bool = _dolu.has(y + "|" + key)
		var e: Dictionary = {"key": key, "mama": mm, "su": su, "dolu": dolu, "renk": int(_h(key) * 997.0) % KEDI_RENK.size(),
			"kedi": null, "ort": null}
		# kedi kabın öbür yanında (su kabının karşısı), yüzü kaba
		var yon: Vector2 = (mm - su).normalized()
		var kp: Vector2 = mm + yon * 0.3
		var kn: MeshInstance3D = MeshInstance3D.new()
		kn.material_override = _mat
		kn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		kn.visibility_range_end = 40.0
		kn.position = Vector3(kp.x, TR.at(kp.x, kp.y) + WALK_Y, kp.y)
		var ic: Vector2 = mm - kp
		kn.rotation.y = atan2(-ic.x, -ic.y)
		_root.add_child(kn)
		e["kedi"] = kn
		if not dolu:
			var ort: MeshInstance3D = MeshInstance3D.new()
			ort.mesh = _bos_mesh
			ort.material_override = _mat
			ort.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			ort.visibility_range_end = 30.0
			ort.position = Vector3(mm.x, TR.at(mm.x, mm.y) + WALK_Y + 0.067, mm.y)
			_root.add_child(ort)
			e["ort"] = ort
		_kaplar.append(e)
		_kedi_mesh(e)
	if KOPEK_ON:
		for b in FLIFE.dog_bowls:
			var ba2: Array = b
			var km: Vector2 = ba2[0]
			if km.distance_to(pm) > YAKIN_M:
				continue
			var key2: String = "k" + _anahtar(km)
			if _h(key2 + "|" + y) >= BOS_P:
				continue
			var kb: Vector2 = ba2[1]
			var dolu2: bool = _dolu.has(y + "|" + key2)
			var e2: Dictionary = {"key": key2, "mama": km, "su": kb, "dolu": dolu2, "renk": 0, "kedi": null, "ort": null, "kopek": true}
			var bn: Node3D = Node3D.new()            # köpek başı noktası (köpek street_furniture'da sabit çizili)
			bn.position = Vector3(kb.x, TR.at(kb.x, kb.y) + WALK_Y + 0.2, kb.y)
			_root.add_child(bn)
			e2["kedi"] = bn
			if not dolu2:
				var ort2: MeshInstance3D = MeshInstance3D.new()
				ort2.mesh = _kopek_bos
				ort2.material_override = _mat
				ort2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				ort2.visibility_range_end = 30.0
				ort2.position = Vector3(km.x, TR.at(km.x, km.y) + WALK_Y + 0.0765, km.y)
				_root.add_child(ort2)
				e2["ort"] = ort2
			_kaplar.append(e2)


func _kedi_mesh(e: Dictionary) -> void:
	if bool(e.get("kopek", false)):
		return
	var kn: MeshInstance3D = e["kedi"]
	var r: int = int(e["renk"])
	kn.mesh = _ye_mesh[r] if bool(e["dolu"]) else _otur_m[r]


func _animasyon(delta: float) -> void:
	if _kaplar.is_empty():
		return
	var pm: Vector2 = w.main.player.position / PX
	_miyav_t -= delta
	var en: float = 5.0
	var en_e: Dictionary = {}
	for e in _kaplar:
		var ed: Dictionary = e
		var kn: Node3D = ed["kedi"]
		if not is_instance_valid(kn):
			continue
		if bool(ed.get("kopek", false)):
			if not bool(ed["dolu"]):
				var L2: float = pm.distance_to(Vector2(kn.position.x, kn.position.z))
				if L2 < en:
					en = L2
					en_e = ed
			continue
		var sd: float = _h(String(ed["key"])) * 10.0
		if bool(ed["dolu"]):
			# yerken başı hafif iner kalkar
			kn.rotation.x = -0.05 + 0.05 * sin(_an * 5.0 + sd)
		else:
			kn.rotation.x = 0.0
			kn.rotation.z = 0.04 * sin(_an * 0.8 + sd)
			var L: float = pm.distance_to(Vector2(kn.position.x, kn.position.z))
			if L < en:
				en = L
				en_e = ed
	if not en_e.is_empty() and _miyav_t <= 0.0:
		_miyav_t = _rng.randf_range(7.0, 14.0)
		var kp: Vector3 = (en_e["kedi"] as Node3D).position
		if bool(en_e.get("kopek", false)):
			_balon(["Hav?", "Hıhh... (gözünü açıp kaba bakar)", "Hav! (kuyruk yere vurur)"][_rng.randi() % 3], kp + Vector3(0.0, 0.6, 0.0))
		else:
			_balon(["Miyav?", "Mrrav...", "Miyaaav! (kaba bakar)"][_rng.randi() % 3], kp + Vector3(0.0, 0.7, 0.0))
			Sfx.play("miyav", -8.0, _rng.randf_range(0.95, 1.2))


func _balon(s: String, p: Vector3) -> void:
	if _soz == null:
		_soz = Label3D.new()
		_soz.font = FONT
		_soz.font_size = 36
		_soz.pixel_size = 0.004
		_soz.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_soz.outline_size = 10
		add_child(_soz)
	_soz.modulate = Color(1, 1, 1)
	_soz.text = s
	_soz.position = p
	_soz_t = 2.4
	_soz.visible = true


# ---------- etkileşim ----------
func _yakindaki() -> int:
	if not ENABLED or w == null or w.main == null or bool(w.main.car.driving) or _icerde():
		return -1
	var pm: Vector2 = w.main.player.position / PX
	var en: float = E_M
	var r: int = -1
	for i in _kaplar.size():
		var e: Dictionary = _kaplar[i]
		if bool(e["dolu"]):
			continue
		var L: float = pm.distance_to(Vector2(e["mama"]))
		if L < en:
			en = L
			r = i
	return r


func _porsiyon() -> int:
	return int(Game.flags.get("mama_porsiyon", 0))


func _market_var() -> bool:
	var v: Dictionary = Game.nearest_venue(w.main.player.position, 150.0 * PX, func(x) -> bool: return String(x.get("c", "")) == "market")
	return not v.is_empty()


func hud_prompt() -> Dictionary:
	var i: int = _yakindaki()
	if i < 0:
		return {}
	var alt: String = "E: mamadan doldur (çantada %d)" % _porsiyon() if _porsiyon() > 0 else "E: mama al, kabı doldur"
	var ad: String = "Köpeğin mama kabı boş" if bool((_kaplar[i] as Dictionary).get("kopek", false)) else "Boş mama kabı"
	return {"prompt": ad, "prompt_sub": alt, "prompt_key": "E"}


func key_e() -> bool:
	var i: int = _yakindaki()
	if i < 0:
		return false
	_aktif = i
	var ops: Array = []
	var bas: String = "Mama kabı boş; dibinde tek bir kırıntı. Yanındaki kedi sana bakıyor, sonra kaba, sonra yine sana."
	if bool((_kaplar[i] as Dictionary).get("kopek", false)):
		bas = "Metal kap boş, yalanmış parlıyor. Kulağı sarı küpeli köpek bir gözünü açtı: önce kaba, sonra sana baktı. Kuyruk yere bir kez vurdu."
	if _porsiyon() > 0:
		ops.append({"t": "Çantadaki mamadan doldur (%d porsiyon kaldı)" % _porsiyon(), "cb": _doldur.bind(false)})
	elif _market_var():
		ops.append({"t": "Yakındaki bakkaldan mama al, doldur (%d ₺, 6 dk; paket %d porsiyon)" % [PAKET, PAKET_PORSIYON], "cb": _doldur.bind(true)})
	else:
		bas += " Yakında mama satan bir bakkal görünmüyor."
	ops.append({"t": "Sonra bakarım", "cb": func() -> void: pass})
	w.main.menu.open(bas, ops)
	return true


func _doldur(satin: bool) -> void:
	if _aktif < 0 or _aktif >= _kaplar.size():
		return
	var e: Dictionary = _kaplar[_aktif]
	if satin:
		if int(Game.money) < PAKET:
			Game.toast.emit("Cüzdana baktın: %d ₺ yok. Kedi anlayışla göz kırptı; ya da uykusu geldi." % PAKET)
			return
		Game.apply_fx({"para": -PAKET})
		Game.advance_minutes(6)
		Game.flags["mama_porsiyon"] = PAKET_PORSIYON - 1
		Game.toast.emit(String(MARKET[_rng.randi() % MARKET.size()]))
	else:
		Game.flags["mama_porsiyon"] = maxi(0, _porsiyon() - 1)
	e["dolu"] = true
	_dolu[_yarim() + "|" + String(e["key"])] = true
	var ort = e.get("ort")
	if ort != null and is_instance_valid(ort):
		(ort as Node3D).queue_free()
	e["ort"] = null
	_kedi_mesh(e)
	var kn: Node3D = e["kedi"]
	kn.rotation.z = 0.0
	var kop: bool = bool(e.get("kopek", false))
	var l: Array = KOPEK_DOLDUR if kop else DOLDUR
	if int(Game.flags.get("mama_vicdan_gun", -1)) != Game.day:
		Game.flags["mama_vicdan_gun"] = Game.day
		Game.apply_fx({"vicdan": 1})
		Game.toast.emit(String(l[_rng.randi() % l.size()]) + " (Vicdan +1)")
	else:
		Game.toast.emit(String(l[_rng.randi() % l.size()]))
	if kop:
		_balon("Hav! Hav!", kn.position + Vector3(0.0, 0.6, 0.0))
	else:
		Sfx.play("miyav", -5.0, 1.1)
	Game.stat("mama_doldur")


# v305: kedi_hayat3d teyzesi bir kedi köşesine varınca çağırır (p: metre). 2,5 m içindeki kaplar o yarım gün dolu.
func teyze_doldur(p: Vector2) -> void:
	if not ENABLED:
		return
	var y: String = _yarim()
	for b in FLIFE.bowls:
		var mm: Vector2 = (b as Array)[0]
		if mm.distance_to(p) < 2.5:
			_dolu[y + "|" + _anahtar(mm)] = true
	for e in _kaplar:
		var ed: Dictionary = e
		if bool(ed["dolu"]) or Vector2(ed["mama"]).distance_to(p) >= 2.5:
			continue
		ed["dolu"] = true
		var ort = ed.get("ort")
		if ort != null and is_instance_valid(ort):
			(ort as Node3D).queue_free()
		ed["ort"] = null
		_kedi_mesh(ed)
		var kn = ed.get("kedi")
		if kn != null and is_instance_valid(kn):
			(kn as Node3D).rotation.z = 0.0
