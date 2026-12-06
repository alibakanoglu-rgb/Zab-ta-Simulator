extends Node3D
# v348 D6b: Kapıcının sabah ekmek turu (görünür).
#  * Her gün 06.00-07.00 arası, oyuncu dışarıdayken 15-40 m ötede bir kaldırım hattında kapıcı Remzi Efendi doğar:
#    elinde ekmek dolu file, kapı kapı yürür. Yalnız o sabah ekmek "sipariş eden" apartmanlara (apartman_kapi3d ile
#    AYNI karma: o kapılarda 07.00'den sonra poşet asılı durur) sapar, kapı koluna 1-3 poşet asar (3 sn), file hafifler.
#  * Astığı poşetler 07.00'ye kadar bu dosyanın ağında kalır; 07.00'de apartman_kapi3d aynı yere aynı poşetleri çizer
#    (AK.EKMEK_BAS), bu dosyanınkiler silinir: dikiş görünmez. Ziyaret edilen kapılar gün boyu hatırlanır.
#  * Arada balkondan seslenen komşu ("Remzi Efendi, bugün bir tane fazla!") ve kapıcının cevabı; kapıda zil şakası.
#  * Yanında E: günaydın/sohbet, "poşetleri ben asayım" (günde bir: hattaki kalan kapılara hemen asılır, 8 dk, Vicdan +1),
#    "Bana da bir ekmek kaldı mı?" (12 TL, enerji +6; file boşsa kalmadı).
# KAPATMA: ENABLED = false (apartman_kapi3d'deki EKMEK_BAS'ı 6.5'e geri almak da istenirse oradan).

const ENABLED: bool = true
const PX: float = 8.0
const KR = preload("res://world3d/karakter3d.gd")
const TR3 = preload("res://world3d/terrain3d.gd")
const VM = preload("res://world3d/vehicle_mesh.gd")
const AK = preload("res://world3d/apartman_kapi3d.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const T_STREET: int = 1
const T_BUILD: int = 3
const T_ROAD: int = 5
const NB: Array = [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]
const WALK_Y: float = 0.15
const HIZ: float = 1.15
const BAS: float = 6.0
const SES: Array = ["Ekmeeek! Sıcak sıcak!", "Dört numara iki, beş numara bir... altı numara yine unuttu.",
	"Fırın bugün geç açtı, kusura bakmayın!", "Kim yarım istemişti? Yarım ekmek olmaz, bütün aldım.",
	"Hayırlı sabahlar!", "Bu poşet kimin, yazmamışlar..."]
const KAPI_SES: Array = ["*kapı koluna asar* İki ekmek, bir kepekli.", "Bunlar Nermin Hanım'ın, poğaça da istemiş, unutmuşum!",
	"*zırrr* Ekmek kapıda, yukarı çıkamam, dizim!", "Yine poşeti kedi açmasın, yükseğe astım.",
	"Bir ekmek. Hep bir ekmek. Yalnız yaşıyor herhal.", "Kepekli istemiş, normal aldım, fark etmez."]
const BALKON: Array = [["Remzi Efendiii! Bugün bir tane fazla, misafir var!", "Kaldı mı bilmem abla, bakarım!"],
	["Remzi! Dün bayatı getirmişsin!", "Fırının suçu Hacı Bey, ben taşıyorum sadece!"],
	["Remzi Efendi, bizimkini merdivene bırak, kedi yiyor!", "Kedi merdivende de yiyor teyze!"],
	["Poğaça da var mı?", "Poğaça sipariş defterde yok!"]]
const SOHBET: Array = ["\"Kırk daire, kırk ayrı ekmek. Biri kepekli, biri tam buğday, biri 'ince olsun', biri 'iyi pişmiş olsun'. Bir de 'ne bulursan' diyen var, onu severim.\"",
	"\"Beşte kalkarım. Fırın altıda açılır, altıda ben kapıdayım. Yönetici sekizde kalkar, 'Remzi, merdivenler?' der.\"",
	"\"Eskiden sütü de ben getirirdim, şişeyle. Şimdi herkes marketten kutu alıyor, kutunun hatırı yok.\"",
	"\"Bayramda her kapıdan bir şey çıkar: kimi çikolata, kimi harçlık, kimi 'sağ ol Remzi'. Hepsini kabul ederim.\""]

var w = null
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _bekle: float = 8.0
var _e: Dictionary = {}
var _an: float = 0.0
var _soz: Label3D = null
var _soz_t: float = 0.0
var _mat: StandardMaterial3D = null
var _asili: Dictionary = {}          # kapı karo → MeshInstance3D (07.00'ye kadar)
var _ziyaret: Dictionary = {}        # kapı karo → true (gün içinde)
var _gun: int = -1


func setup(wd) -> void:
	w = wd
	if not ENABLED or not AK.ENABLED:
		set_process(false)
		return
	_rng.randomize()
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.75


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.get("inside"))


func _saat() -> bool:
	var h: float = Game.hour()
	return h >= BAS and h < AK.EKMEK_BAS


func _process(delta: float) -> void:
	if w == null or w.main == null or w.city == null or Game.paused:
		return
	_an += delta
	if _soz != null:
		_soz_t -= delta
		_soz.visible = _soz_t > 0.0
	if Game.day != _gun:
		_gun = Game.day
		_ziyaret.clear()
		_asili_sil()
	if not _saat():
		if not _asili.is_empty():
			_asili_sil()
		if not _e.is_empty():
			_kaldir()
		return
	if not _e.is_empty():
		_adim(delta)
		return
	_bekle -= delta
	if _bekle > 0.0:
		return
	_bekle = _rng.randf_range(40.0, 80.0)
	if _icerde() or bool(w.main.car.driving):
		return
	var pm: Vector2 = w.main.player.position / PX
	for _k in range(4):
		var hat: Dictionary = _hat_bul(pm, 15.0, 40.0)
		if hat.is_empty():
			continue
		var dur: Array = _duraklar(hat["a"], hat["b"])
		if dur.is_empty():
			continue
		_kur(hat, dur)
		return
	_bekle = 15.0


func _asili_sil() -> void:
	for k in _asili.keys():
		var mi: MeshInstance3D = _asili[k]
		if is_instance_valid(mi):
			mi.queue_free()
	_asili.clear()


func _h(x: int, y: int) -> float:
	return float(w.city._hash(x, y))


# apartman_kapi3d._kur ile aynı karar: o sabah bu kapıya ekmek asılacak mı?
func _ekmekli(k: Vector2i, merkez: Vector2, s: int) -> bool:
	if _h(k.x * 13 + Game.day * 7, k.y * 37 + Game.day) <= 0.45:
		return false
	var on: Vector2 = merkez + (AK.DIS[s] as Vector2) * 0.9
	return Game.nearest_venue(on * PX, 4.0 * PX).is_empty()


# Hatta bakan, ekmekli ve henüz ziyaret edilmemiş kapılar: [[sa, kapı önü, dışa, karo], ...] sıralı.
func _duraklar(a: Vector2, b: Vector2) -> Array:
	var out: Array = []
	var L: float = a.distance_to(b)
	if L < 0.5:
		return out
	var r: float = 2.6
	var yon: Vector2 = (b - a) / L
	var t0: Vector2i = Vector2i(int(floor((minf(a.x, b.x) - r) / 6.0)), int(floor((minf(a.y, b.y) - r) / 6.0)))
	var t1: Vector2i = Vector2i(int(floor((maxf(a.x, b.x) + r) / 6.0)), int(floor((maxf(a.y, b.y) + r) / 6.0)))
	for ty in range(t0.y, t1.y + 1):
		for tx in range(t0.x, t1.x + 1):
			var k: Vector2i = Vector2i(tx, ty)
			if not AK.KAPILAR.has(k) or _ziyaret.has(k):
				continue
			var e: Array = AK.KAPILAR[k]
			if String(e[4]) != String(Game.region):
				continue
			var dis: Vector2 = AK.DIS[int(e[1])]
			if absf(dis.dot(yon)) > 0.3:
				continue
			var on: Vector2 = (e[0] as Vector2) + dis * 0.6
			var sa: float = (on - a).dot(yon)
			var dik: float = absf((on - a).dot(Vector2(-yon.y, yon.x)))
			if sa < 1.0 or sa > L - 1.0 or dik > r:
				continue
			if not _ekmekli(k, e[0], int(e[1])):
				continue
			out.append([sa, on, dis, k])
	out.sort_custom(func(x, y) -> bool: return float(x[0]) < float(y[0]))
	return out


# Kaldırım hattı (postaci3d ile aynı yöntem): binaya bakan düz cephe boyunca, cepheye 0.9 m.
func _hat_bul(pm: Vector2, r0: float, r1: float) -> Dictionary:
	var c = w.city
	for _i in range(40):
		var aci: float = _rng.randf() * TAU
		var r: float = _rng.randf_range(r0, r1)
		var q: Vector2 = pm + Vector2(cos(aci), sin(aci)) * r
		var tx: int = int(floor(q.x / 6.0))
		var ty: int = int(floor(q.y / 6.0))
		var t: int = int(c.t_at(tx, ty))
		if t != T_ROAD and t != T_STREET:
			continue
		var s0: int = _rng.randi() % 4
		for k in range(4):
			var s: int = (s0 + k) % 4
			var nv: Vector2i = NB[s]
			if int(c.t_at(tx + nv.x, ty + nv.y)) != T_BUILD:
				continue
			var yan: Vector2i = Vector2i(-nv.y, nv.x)
			var lo: int = 0
			var hi: int = 0
			while lo > -7 and int(c.t_at(tx + yan.x * (lo - 1), ty + yan.y * (lo - 1))) == t and int(c.t_at(tx + yan.x * (lo - 1) + nv.x, ty + yan.y * (lo - 1) + nv.y)) == T_BUILD:
				lo -= 1
			while hi < 7 and int(c.t_at(tx + yan.x * (hi + 1), ty + yan.y * (hi + 1))) == t and int(c.t_at(tx + yan.x * (hi + 1) + nv.x, ty + yan.y * (hi + 1) + nv.y)) == T_BUILD:
				hi += 1
			if hi - lo < 2:
				continue
			var n: Vector2 = Vector2(nv)
			var al: Vector2 = Vector2(yan)
			var c0: Vector2 = Vector2(float(tx) * 6.0 + 3.0, float(ty) * 6.0 + 3.0) + n * 2.15
			var a: Vector2 = c0 + al * (float(lo) * 6.0 - 2.0)
			var b: Vector2 = c0 + al * (float(hi) * 6.0 + 2.0)
			if _rng.randf() < 0.5:
				var tmp: Vector2 = a
				a = b
				b = tmp
			return {"a": a, "b": b, "n": n}
	return {}


func _zemin(p: Vector2) -> float:
	return TR3.at(p.x, p.y) + WALK_Y


func _kur(hat: Dictionary, dur: Array) -> void:
	var nd: Node3D = KR.yukle("kapici")
	if nd == null:
		return
	add_child(nd)
	var d: Dictionary = KR.hazirla(nd)
	if d.get("sk") == null:
		nd.queue_free()
		return
	var file: Node3D = Node3D.new()                     # elde ekmek dolu file: poşet + taşan ekmek uçları
	file.position = Vector3(0.3, 0.62, -0.05)
	nd.add_child(file)
	var pm: StandardMaterial3D = StandardMaterial3D.new()
	pm.albedo_color = Color(0.93, 0.92, 0.87)
	var em: StandardMaterial3D = StandardMaterial3D.new()
	em.albedo_color = Color(0.8, 0.56, 0.27)
	var gov: MeshInstance3D = MeshInstance3D.new()
	var gb: BoxMesh = BoxMesh.new()
	gb.size = Vector3(0.22, 0.34, 0.3)
	gov.mesh = gb
	gov.material_override = pm
	file.add_child(gov)
	for i in 3:
		var uc: MeshInstance3D = MeshInstance3D.new()
		var ub: BoxMesh = BoxMesh.new()
		ub.size = Vector3(0.07, 0.16, 0.07)
		uc.mesh = ub
		uc.material_override = em
		uc.position = Vector3(-0.05 + float(i) * 0.05, 0.2, -0.08 + float(i) * 0.08)
		file.add_child(uc)
	var top: int = 0
	for x in dur:
		top += _adet(x[3])
	_e = {"kok": nd, "d": d, "file": file, "a": hat["a"], "b": hat["b"], "n": hat["n"], "s": 0.0, "hal": "yuru",
		"dur_t": 0.0, "ses_t": _rng.randf_range(2.0, 5.0), "hat_n": 0, "duraklar": dur, "donus": Vector2.ZERO,
		"hedef": Vector2.ZERO, "kdis": Vector2.ZERO, "kk": Vector2i.ZERO, "kalan": top + 2 + _rng.randi() % 3,
		"ilk": top + 2, "balkon": _rng.randf() < 0.6}
	_yerles(hat["a"], Vector2(hat["b"]) - Vector2(hat["a"]))


func _adet(k: Vector2i) -> int:
	return 1 + int(_h(k.x * 5 + Game.day, k.y * 3) * 3.0)


func _yerles(p: Vector2, yon: Vector2) -> void:
	var kok: Node3D = _e["kok"]
	kok.position = Vector3(p.x, _zemin(p), p.y)
	if yon.length_squared() > 0.0001:
		kok.rotation.y = atan2(-yon.x, -yon.y)


func _kaldir() -> void:
	if not _e.is_empty():
		var kok: Node3D = _e["kok"]
		if is_instance_valid(kok):
			kok.queue_free()
	_e = {}


func _file_guncelle() -> void:
	var f: Node3D = _e["file"]
	if not is_instance_valid(f):
		return
	var o: float = clampf(float(_e["kalan"]) / maxf(float(_e["ilk"]), 1.0), 0.0, 1.0)
	f.scale = Vector3(1.0, 0.35 + 0.65 * o, 1.0)
	f.visible = int(_e["kalan"]) > 0


# Kapı koluna poşetler (apartman_kapi3d._esya ile aynı ölçü ve konum: 07.00'de dikişsiz devralınır).
func _as(k: Vector2i) -> void:
	_ziyaret[k] = true
	if _asili.has(k) or not AK.KAPILAR.has(k):
		return
	var a: Array = AK.KAPILAR[k]
	var c: Vector2 = a[0]
	var s: int = int(a[1])
	var y0: float = float(a[3])
	var bo: Vector2 = AK.BOY[s]
	var di: Vector2 = AK.DIS[s]
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n: int = _adet(k)
	for i in n:
		var u: float = 0.3 - float(i) * 0.17
		_kutu(st, c, bo, di, s, y0, u, 0.11, 0.86, 0.15, 0.07, 0.3, Color(0.94, 0.93, 0.88))
		_kutu(st, c, bo, di, s, y0, u, 0.11, 1.08, 0.08, 0.05, 0.14, Color(0.8, 0.56, 0.27))
		_kutu(st, c, bo, di, s, y0, u, 0.08, 1.07, 0.02, 0.02, 0.06, Color(0.85, 0.85, 0.82))
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat
	mi.visibility_range_end = 70.0
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	_asili[k] = mi
	if not _e.is_empty():
		_e["kalan"] = maxi(int(_e["kalan"]) - n, 0)
		_file_guncelle()


func _kutu(st: SurfaceTool, c: Vector2, bo: Vector2, di: Vector2, s: int, y0: float, u: float, d: float, y: float, gu: float, gd: float, gy: float, col: Color) -> void:
	var q: Vector2 = c + bo * u + di * d
	var sz: Vector3 = Vector3(gu, gy, gd) if s >= 2 else Vector3(gd, gy, gu)
	VM.box(st, Vector3(q.x, y0 + y, q.y), sz, col)


func _adim(delta: float) -> void:
	var kok: Node3D = _e["kok"]
	if not is_instance_valid(kok):
		_e = {}
		return
	var d: Dictionary = _e["d"]
	var pm: Vector2 = w.main.player.position / PX
	var p0: Vector2 = Vector2(kok.position.x, kok.position.z)
	kok.visible = not _icerde()
	if p0.distance_to(pm) > 95.0:
		_kaldir()
		return
	var yakin: bool = p0.distance_to(pm) < 40.0
	var hal: String = String(_e["hal"])
	if hal == "as" or hal == "konus" or hal == "cevap":
		KR.poz(d, "sat" if hal == "as" else "konus", _an, 0.9)
		_e["dur_t"] = float(_e["dur_t"]) - delta
		if float(_e["dur_t"]) <= 0.0:
			if hal == "as":
				_as(_e["kk"])
				if bool(_e["balkon"]) and yakin and _rng.randf() < 0.45:
					_e["balkon"] = false                 # balkondan seslenen komşu + cevap
					var bk: Array = BALKON[_rng.randi() % BALKON.size()]
					var dis: Vector2 = _e["kdis"]
					var bp: Vector2 = p0 - dis * 0.4
					_balon(String(bk[0]), Vector3(bp.x, kok.position.y + 6.5, bp.y), Color(0.75, 0.9, 1.0))
					_e["cevap_s"] = String(bk[1])
					_e["hal"] = "cevap"
					_e["dur_t"] = 2.6
					kok.rotation.y += PI
					return
			if hal == "cevap" and _e.has("cevap_s"):
				_balon(String(_e["cevap_s"]), kok.position + Vector3(0.0, 2.2, 0.0), Color(1.0, 0.95, 0.6))
				_e.erase("cevap_s")
			_e["hal"] = "don"
			_e["hedef"] = _e["donus"]
		return
	if hal == "kapiya" or hal == "don":
		KR.poz(d, "yuru", _an * 0.9, 0.9)
		var hd: Vector2 = _e["hedef"]
		var fk: Vector2 = hd - p0
		var adim: float = HIZ * delta
		if fk.length() <= adim:
			if hal == "kapiya":
				_e["hal"] = "as"
				_e["dur_t"] = 3.0
				_yerles(hd, -Vector2(_e["kdis"]))
				if yakin and _rng.randf() < 0.55:
					_balon(String(KAPI_SES[_rng.randi() % KAPI_SES.size()]), kok.position + Vector3(0.0, 2.2, 0.0), Color(1.0, 0.95, 0.6))
			else:
				_e["hal"] = "yuru"
				_yerles(hd, Vector2(_e["b"]) - Vector2(_e["a"]))
		else:
			_yerles(p0 + fk.normalized() * adim, fk)
		return
	KR.poz(d, "yuru", _an * 0.9, 0.9)
	var a: Vector2 = _e["a"]
	var b: Vector2 = _e["b"]
	var L: float = maxf(a.distance_to(b), 0.01)
	var s: float = float(_e["s"]) + HIZ * delta
	_e["s"] = s
	var p: Vector2 = a.lerp(b, minf(s / L, 1.0))
	_yerles(p, b - a)
	var st: float = float(_e["ses_t"]) - delta
	_e["ses_t"] = st
	if st <= 0.0:
		_e["ses_t"] = _rng.randf_range(10.0, 18.0)
		if yakin:
			_balon(String(SES[_rng.randi() % SES.size()]), kok.position + Vector3(0.0, 2.2, 0.0), Color(1.0, 0.95, 0.6))
	var dur: Array = _e["duraklar"]
	while not dur.is_empty() and _ziyaret.has((dur[0] as Array)[3]):
		dur.pop_front()                               # oyuncu yardım edip asmışsa atla
	if not dur.is_empty() and s >= float((dur[0] as Array)[0]):
		var kd: Array = dur.pop_front()
		_e["hal"] = "kapiya"
		_e["hedef"] = kd[1]
		_e["kdis"] = kd[2]
		_e["kk"] = kd[3]
		_e["donus"] = p
		return
	if s >= L:
		_e["hat_n"] = int(_e["hat_n"]) + 1
		if int(_e["hat_n"]) >= 3 or int(_e["kalan"]) <= 0:
			_kaldir()
			return
		var hat: Dictionary = _hat_bul(p, 4.0, 14.0)
		if hat.is_empty():
			_kaldir()
			return
		var ha: Vector2 = hat["a"]
		var hb: Vector2 = hat["b"]
		if hb.distance_to(p) < ha.distance_to(p):
			var tmp: Vector2 = ha
			ha = hb
			hb = tmp
		if ha.distance_to(p) > 9.0:
			_kaldir()
			return
		_e["a"] = ha
		_e["b"] = hb
		_e["n"] = hat["n"]
		_e["s"] = 0.0
		_e["duraklar"] = _duraklar(ha, hb)
		_yerles(ha, hb - ha)


func _balon(s: String, p: Vector3, col: Color) -> void:
	if _soz == null:
		_soz = Label3D.new()
		_soz.font = FONT
		_soz.font_size = 40
		_soz.pixel_size = 0.0045
		_soz.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_soz.outline_size = 10
		add_child(_soz)
	_soz.modulate = col
	_soz.text = s
	_soz.position = p
	_soz_t = 3.2
	_soz.visible = true


# ---------- etkileşim ----------
func _yakin() -> bool:
	if not ENABLED or _e.is_empty() or w == null or w.main == null or bool(w.main.car.driving) or _icerde():
		return false
	var kok: Node3D = _e["kok"]
	if not is_instance_valid(kok):
		return false
	var pm: Vector2 = w.main.player.position / PX
	return pm.distance_to(Vector2(kok.position.x, kok.position.z)) < 2.4


func hud_prompt() -> Dictionary:
	if not _yakin():
		return {}
	return {"prompt": "Kapıcı Remzi Efendi (ekmek turu)", "prompt_sub": "E: günaydın · poşetleri sen as · ekmek iste", "prompt_key": "E"}


func key_e() -> bool:
	if not _yakin():
		return false
	var kok: Node3D = _e["kok"]
	var dm: Vector2 = w.main.player.position / PX - Vector2(kok.position.x, kok.position.z)
	if String(_e["hal"]) == "as":
		_as(_e["kk"])                                  # yarım kalan asma işini bitir
	if String(_e["hal"]) == "yuru":
		_e["donus"] = Vector2(kok.position.x, kok.position.z)
	_e["hal"] = "konus"
	_e["dur_t"] = 9.0
	kok.rotation.y = atan2(-dm.x, -dm.y)
	var ops: Array = [{"t": "\"Günaydın Remzi Efendi\" (sohbet)", "cb": _sohbet}]
	if int(Game.flags.get("kapici_yardim", -1)) != Game.day and not (_e["duraklar"] as Array).is_empty():
		ops.append({"t": "\"Ver bakayım, bu sıradakileri ben asayım\"", "cb": _yardim})
	ops.append({"t": "\"Bana da bir ekmek kaldı mı?\" (12 TL)", "cb": _ekmek})
	w.main.menu.open("Remzi Efendi fileyi öbür eline aldı: \"Günaydın memur bey! Erkencisiniz. Ekmek saati bu saat, sonra herkes 'ekmek nerde' diye zile basar.\"", ops)
	return true


func _sohbet() -> void:
	Game.advance_minutes(3)
	Game.toast.emit(String(SOHBET[_rng.randi() % SOHBET.size()]))


func _yardim() -> void:
	if _e.is_empty():
		return
	Game.flags["kapici_yardim"] = Game.day
	var dur: Array = _e["duraklar"]
	var n: int = 0
	for kd in dur:
		_as(kd[3])
		n += 1
	dur.clear()
	Game.advance_minutes(8)
	Game.vicdan += 1
	Game.stats_changed.emit()
	Game.toast.emit("Fileyi aldın, %d kapının koluna poşet astın. Remzi Efendi arkandan sayıp onayladı: \"Kepekliyi doğru kapıya astın, bu işi bilirsin.\" (Vicdan +1)" % n)


func _ekmek() -> void:
	if _e.is_empty():
		return
	if int(_e["kalan"]) <= 0:
		Game.toast.emit("Remzi Efendi fileyi ters çevirdi: kırıntı. \"Bitti memur bey, fırın açık, iki sokak aşağı.\"")
		return
	if Game.money < 12:
		Game.toast.emit("Cebin boş. Remzi Efendi: \"Sonra verirsin, deftere yazarım.\" Yazdı da.")
	else:
		Game.money -= 12
	Game.energy = mini(Game.energy + 6, 100)
	_e["kalan"] = int(_e["kalan"]) - 1
	_file_guncelle()
	Game.stats_changed.emit()
	Game.toast.emit("Sıcak ekmeğin ucunu daha yolda kopardın. Remzi Efendi: \"Altı numara bugün bir eksik alır, söylemeyiz.\" (Enerji +6)")
