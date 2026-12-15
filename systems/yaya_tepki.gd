extends Node
# v431 E4: Yayalar oyuncunun hareketine tepki verir (yürürken, araç dışında, mekân dışında).
#  * Çarpma: 1 m'ye girip yürürsen yaya durur, sana döner, söylenir ("Hop! Önüne baksana amirim!"); koşarken çarparsan
#    "Yangın mı var?" gibi.
#  * Koşarak yanından geçme (Shift, 2.7 m): yaya irkilir, durup arkandan bakar, bazen laf atar.
#  * Dik dik bakma: kamera bir yayaya (8 m içinde) 3 sn sabit bakarsa "Ne bakıyon?"; bakmaya devam edersen
#    "Tamam ya, gidiyorum" deyip uzaklaşır.
#  * Meraklı kalabalık: esnafla ya da biriyle konuşurken (diyalog açık) 15 m içindeki birkaç yaya durup izler, biri
#    yorum yapar ("Zabıta yine birini yakaladı."). Diyalog bitince dağılırlar.
# Korna ve siren tepkisi zaten var (main._honk, world/siren.gd PEDS_REACT). Yakın yayalar karakter modeliyle çizildiği
# için duruş kipi ("konus") görünür: world3d.gd yaya çiziminde ped["dk"] okunur.
# Metinler data/yaya_tepki.json. Bağlantı: main.gd üç satır. KAPATMA: ENABLED = false.

const ENABLED: bool = true
const MENZIL: float = 160.0        # px (20 m): bu kutunun dışındaki yayalara bakılmaz
const CARP: float = 9.0            # px (1.1 m)
const IRKIL: float = 22.0          # px (2.7 m)
const KOS_HIZ: float = 45.0        # px/sn (5.6 m/s): koşuyor sayılır (yürüme 26, koşu 64)
const BAK_MESAFE: float = 64.0     # px (8 m)
const BAK_ACI: float = 0.975       # kamera ekseniyle açı kosinüsü (~13°)
const BAK_SURE: float = 3.0
const MERAK_MESAFE: float = 120.0  # px (15 m)
const MERAK_MAX: int = 6
const ADIM: float = 0.1            # tarama aralığı (sn)

var main = null
var _d: Dictionary = {}
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _son: Vector2 = Vector2.INF
var _hiz: float = 0.0
var _aktif: Dictionary = {}        # yaya sırası → kalan tepki süresi
var _bekle: Dictionary = {}        # yaya sırası → tekrar tepki verebileceği an (_saat)
var _saat: float = 0.0
var _tarama: float = 0.0
var _balon_cd: float = 0.0
var _merak_cd: float = 0.0
var _merakli: int = 0
var _bak_i: int = -1
var _bak_t: float = 0.0
var _bak_asama: int = 0


func setup(m) -> void:
	main = m
	_rng.randomize()
	if ENABLED:
		_d = Game.load_dict("res://data/yaya_tepki.json")


func _process(delta: float) -> void:
	if not ENABLED or main == null or Game.paused or _d.is_empty():
		return
	var np = main.npcs
	if np == null or main.player == null:
		return
	var me: Vector2 = main.player.position
	if _son != Vector2.INF and delta > 0.0:
		var h: float = minf(me.distance_to(_son) / delta, 200.0)
		_hiz = lerpf(_hiz, h, clampf(delta * 8.0, 0.0, 1.0))
	_son = me
	_tarama += delta
	if _tarama < ADIM:
		return
	var dt: float = _tarama
	_tarama = 0.0
	_saat += dt
	_balon_cd -= dt
	_merak_cd -= dt
	var peds: Array = np.peds
	var disarida: bool = not main.car.driving and not main._icerde()
	var merak: bool = disarida and main.dialogue.active
	_sure_dus(peds, dt, merak)
	if not disarida:
		_bak_i = -1
		return
	var fwd: Vector2 = _bakis()
	var en_bak: int = -1
	var en_bak_d: float = BAK_MESAFE
	for i in peds.size():
		var ped: Dictionary = peds[i]
		if ped.has("cross") or ped.has("wait"):
			continue
		var pp: Vector2 = ped["p"]
		var dv: Vector2 = pp - me
		if absf(dv.x) > MENZIL or absf(dv.y) > MENZIL:
			continue
		var dd: float = dv.length()
		var serbest: bool = float(_bekle.get(i, -1.0)) <= _saat
		# dik dik bakma adayı (kameranın tam baktığı en yakın yaya)
		if fwd != Vector2.ZERO and dd > 6.0 and dd < en_bak_d and _hiz < 4.0 and (serbest or i == _bak_i):
			if fwd.dot(dv / dd) > BAK_ACI:
				en_bak = i
				en_bak_d = dd
		if _aktif.has(i) or not serbest:
			continue
		if dd < CARP and _hiz > 10.0:
			_tepki(peds, i, me, 2.5, "konus")
			_soyle(pp, "kos_carp" if _hiz > KOS_HIZ else "carp", true)
			_bekle[i] = _saat + 12.0
		elif dd < IRKIL and _hiz > KOS_HIZ:
			_tepki(peds, i, me, 1.6, "dur")
			if _rng.randf() < 0.35:
				_soyle(pp, "irkil", false)
			_bekle[i] = _saat + 8.0
		elif merak and dd < MERAK_MESAFE and _merakli < MERAK_MAX and _rng.randf() < 0.08:
			_tepki(peds, i, me, 4.0, "dur")
			ped["mk"] = true
			_merakli += 1
			if _merak_cd <= 0.0:
				_soyle(pp, "merak", false)
				_merak_cd = 6.0
			_bekle[i] = _saat + 20.0
	_bakma(peds, en_bak, me, dt)


func _bakma(peds: Array, en_bak: int, me: Vector2, dt: float) -> void:
	if en_bak != _bak_i:
		_bak_i = en_bak
		_bak_t = 0.0
		_bak_asama = 0
	if _bak_i < 0 or _bak_i >= peds.size():
		return
	_bak_t += dt
	var ped: Dictionary = peds[_bak_i]
	var pp: Vector2 = ped["p"]
	if _bak_asama == 0 and _bak_t > BAK_SURE:
		_tepki(peds, _bak_i, me, 4.5, "konus")
		_soyle(pp, "bak1", true)
		_bekle[_bak_i] = _saat + 30.0
		_bak_asama = 1
		_bak_t = 0.0
	elif _bak_asama == 1 and _bak_t > 3.5:
		_soyle(pp, "bak2", true)
		_aktif.erase(_bak_i)
		ped.erase("dk")
		var uz: Vector2 = pp - me
		ped["v"] = (uz.normalized() if uz.length() > 0.1 else Vector2.RIGHT) * 12.0 * 1.4
		ped["t"] = 4.0
		_bak_asama = 2


func _sure_dus(peds: Array, dt: float, merak: bool) -> void:
	if _aktif.is_empty():
		return
	for i in _aktif.keys():
		var k: int = int(i)
		if k >= peds.size():
			_aktif.erase(i)
			continue
		var ped: Dictionary = peds[k]
		var t: float = float(_aktif[i]) - dt
		if merak and ped.has("mk"):
			t = maxf(t, 1.0)
			ped["t"] = 1.5
		if t <= 0.0:
			_aktif.erase(i)
			if ped.has("mk"):
				ped.erase("mk")
				_merakli = maxi(0, _merakli - 1)
			ped.erase("dk")
			ped["t"] = 0.0                  # npc_layer bir sonraki karede yeni yön seçer
		else:
			_aktif[i] = t


func _tepki(peds: Array, i: int, me: Vector2, sure: float, kip: String) -> void:
	var ped: Dictionary = peds[i]
	var pp: Vector2 = ped["p"]
	var yon: Vector2 = me - pp
	ped["v"] = Vector2.ZERO
	ped["t"] = sure + 0.3
	if yon.length() > 0.01:
		ped["yaw"] = atan2(-yon.x, -yon.y)  # world3d.yaw_of ile aynı: oyuncuya döner
	ped["dk"] = kip
	_aktif[i] = sure


func _soyle(p: Vector2, anahtar: String, zorla: bool) -> void:
	if not zorla and _balon_cd > 0.0:
		return
	var a: Array = _d.get(anahtar, [])
	if a.is_empty() or main.bubbles == null:
		return
	main.bubbles.say(p, String(a[_rng.randi() % a.size()]))
	_balon_cd = 2.5


# v473 E4: esnafla konuşmanın sonucuna çevredekiler tepki verir (diyalog_secim._bitti çağırır).
# tur: kibar/kural → "takdir", saka → "gul", sert → "homur", rusvet → "fisilti". 15 m içinde en çok 3 yaya
# konuşma yerine döner, biri balonla söyler.
func cevre(at: Vector2, tur: String) -> void:
	if not ENABLED or main == null or main.get("npcs") == null:
		return
	var anahtar: String = {"kibar": "takdir", "kural": "takdir", "saka": "gul", "sert": "homur", "rusvet": "fisilti"}.get(tur, "")
	if anahtar == "":
		return
	var peds: Array = main.npcs.peds
	var secilen: Array = []
	for i in peds.size():
		var pp: Vector2 = (peds[i] as Dictionary)["p"]
		if pp.distance_to(at) < MERAK_MESAFE:
			secilen.append(i)
			if secilen.size() >= 3:
				break
	if secilen.is_empty():
		return
	for j in secilen:
		var i: int = int(j)
		_tepki(peds, i, at, 2.5 + _rng.randf() * 1.5, "konus" if i == int(secilen[0]) else "dur")
		_bekle[i] = _saat + 8.0
	_soyle((peds[int(secilen[0])] as Dictionary)["p"], anahtar, true)


# Kameranın yatay bakış yönü (2D px düzleminde: x → x, z → y).
func _bakis() -> Vector2:
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null:
		return Vector2.ZERO
	var f: Vector3 = -cam.global_transform.basis.z
	var v: Vector2 = Vector2(f.x, f.z)
	if v.length() < 0.2:
		return Vector2.ZERO
	return v.normalized()
