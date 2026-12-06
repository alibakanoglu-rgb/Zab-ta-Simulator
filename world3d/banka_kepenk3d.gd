extends Node3D
# v309 D1b kalan "kapalı saatte inik kepenk görseli": banka şubelerinin kapısında metal kepenk.
#  * Her banka kapısında (ic_temel3d._cerceve: a = kapı önü, f = bina içine) cephenin dibinde kepenk kutusu + iki yan ray
#    her zaman durur; şube kapalıyken (hafta sonu, 09.00 öncesi, 17.00 sonrası; ic_temel3d._acik_v) oluklu kepenk iner.
#  * Kepenk üstünde bantlı A4 kâğıt: "Mesai saatlerimiz hafta içi 09.00-17.00 — Paramatik 7/24 →" ve küçük asma kilitler.
#  * Saat değişince kepenk 3,5 sn'de iner/kalkar; oyuncu 18 m içindeyse güvenlik görevlisinin lafı (toast).
#  * ATM (banka_ici3d.dis, kapının sağında r = 1,9-2,7 m) açık kalır; kepenk r = ±1,4 m.
#  * Oyuncunun 80 m çevresindeki bankalar kurulur, uzaklaşınca silinir.
# Bağlar: world3d.setup (mekan = ic_temel3d hazır olduktan sonra). KAPATMA: ENABLED = false.

const ENABLED: bool = true
const PX: float = 8.0
const TR3 = preload("res://world3d/terrain3d.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const R_KUR: float = 80.0
const DUVAR: float = 2.86          # kapı önünden cepheye uzaklık (m), ATM'nin arkası
const EN: float = 1.4              # kepenk yarı genişliği (m)
const BOY: float = 2.55            # kepenk yüksekliği (m)
const LAMEL: int = 17
const INIS_S: float = 3.5
const LAF_IN: Array = [
	"Güvenlik kepengi indirdi, kilide vurdu: \"Yarın dokuzda abi! Paramatik yanda, o hiç kapanmaz.\"",
	"Kepenk gürültüyle indi. İçeriden son çıkan memur: \"Bir dakika geç kaldınız, sistem kapandı.\"",
	"Şubenin kepengi indi. Kapıda biri dosyasıyla kaldı: \"Ama sıra numaram vardı!\" — numara 247, ekranda 198.",
]
const LAF_KALK: Array = [
	"Kepenk kalktı; kapıda bekleyen beş emekli aynı anda içeri yöneldi. Numaratör ilk sabah ding'ini attı.",
	"Güvenlik kepengi kaldırdı, kapıyı açtı: \"Buyurun, sıra numarası alın; teyzem önce, o yedide geldi.\"",
]

var w = null
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _t: float = 0.0
var _bkey: String = ""
var _bankalar: Array = []          # [venue, a (m), f, r]
var _kur: Dictionary = {}          # id → {"n": Node3D, "perde": Node3D, "k": float (0 açık, 1 inik), "hedef": float, "v"}
var _mat: Dictionary = {}


func setup(wd) -> void:
	w = wd
	_rng.randomize()


func _listele() -> void:
	var k: String = "%s|%d" % [Game.region, Game.venues.size()]
	if k == _bkey:
		return
	_bkey = k
	_bankalar.clear()
	for id in _kur.keys():
		_sil(id)
	if w.mekan == null or not w.mekan.has_method("ic_tur_of") or not w.mekan.has_method("_cerceve"):
		return
	for v in Game.venues:
		if String(w.mekan.ic_tur_of(v)) != "banka":
			continue
		var c: Dictionary = w.mekan._cerceve(v)
		var a: Vector2 = c["a"]
		var f: Vector2 = c["f"]
		if Game.tile_type((a + f * 6.0) * PX) != 3:      # banka_ici3d.dis / atm_kuyruk3d ile aynı koşul: cephe var
			continue
		_bankalar.append([v, a, f, c["r"]])


func _kapali(v: Dictionary) -> bool:
	if w.mekan == null or not w.mekan.has_method("_acik_v"):
		return false
	return not bool(w.mekan._acik_v("banka", v))


func _process(delta: float) -> void:
	if not ENABLED or w == null or w.main == null:
		return
	# kepenk animasyonu
	for id in _kur.keys():
		var e: Dictionary = _kur[id]
		var k: float = float(e["k"])
		var h: float = float(e["hedef"])
		if absf(k - h) > 0.001:
			k = move_toward(k, h, delta / INIS_S)
			e["k"] = k
			_perde_ayarla(e)
	_t -= delta
	if _t > 0.0:
		return
	_t = 1.0
	_listele()
	var pm: Vector2 = w.main.player.position / PX
	var gorulen: Dictionary = {}
	for b in _bankalar:
		var ba: Array = b
		var v: Dictionary = ba[0]
		var a: Vector2 = ba[1]
		var id: int = int(v.get("id", 0))
		var L: float = pm.distance_to(a)
		if L > R_KUR:
			continue
		gorulen[id] = true
		var kap: bool = _kapali(v)
		if not _kur.has(id):
			_kur[id] = _yap(v, a, ba[2], ba[3], kap)
			continue
		var e: Dictionary = _kur[id]
		var hd: float = 1.0 if kap else 0.0
		if absf(float(e["hedef"]) - hd) > 0.5:
			e["hedef"] = hd
			if L < 18.0 and not bool(w.main.car.driving):
				var l: Array = LAF_IN if kap else LAF_KALK
				Game.toast.emit(String(l[_rng.randi() % l.size()]))
	for id in _kur.keys():
		if not gorulen.has(id):
			_sil(id)


func _sil(id) -> void:
	var e: Dictionary = _kur.get(id, {})
	_kur.erase(id)
	var n = e.get("n")
	if n != null and is_instance_valid(n):
		(n as Node3D).queue_free()


func _m(c: Color, metal: float = 0.0) -> StandardMaterial3D:
	var key: String = c.to_html() + str(metal)
	if _mat.has(key):
		return _mat[key]
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = c
	m.metallic = metal
	m.roughness = 0.5 if metal > 0.0 else 0.85
	_mat[key] = m
	return m


func _kutu(ust: Node3D, boy: Vector3, poz: Vector3, mat: Material) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = boy
	mi.mesh = bm
	mi.material_override = mat
	mi.position = poz
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 90.0
	ust.add_child(mi)
	return mi


# Yerel eksen: x = r (sağ), z = f (bina içine), y yukarı; köken kapı önü, zemin yüksekliğinde.
func _yap(v: Dictionary, a: Vector2, f: Vector2, r: Vector2, kap: bool) -> Dictionary:
	var n: Node3D = Node3D.new()
	n.name = "BankaKepenk"
	add_child(n)
	var c: Vector2 = a + f * DUVAR
	var y0: float = TR3.at(c.x, c.y)
	n.transform = Transform3D(Basis(Vector3(r.x, 0.0, r.y), Vector3.UP, Vector3(f.x, 0.0, f.y)), Vector3(a.x, y0, a.y))
	var z: float = DUVAR - 0.05
	var gri: StandardMaterial3D = _m(Color(0.58, 0.6, 0.62), 0.55)
	var koyu: StandardMaterial3D = _m(Color(0.38, 0.4, 0.42), 0.55)
	# kepenk kutusu (sarma) + yan raylar: her zaman görünür
	_kutu(n, Vector3(EN * 2.0 + 0.2, 0.3, 0.3), Vector3(0.0, BOY + 0.15, DUVAR - 0.15), koyu)
	for sx in [-1.0, 1.0]:
		_kutu(n, Vector3(0.07, BOY, 0.08), Vector3((EN + 0.04) * sx, BOY * 0.5, z), koyu)
	# perde: lameller kutunun altından aşağı sarkar (ölçek y ile iner/kalkar)
	var perde: Node3D = Node3D.new()
	perde.position = Vector3(0.0, BOY, 0.0)
	n.add_child(perde)
	var lh: float = BOY / float(LAMEL)
	for i in LAMEL:
		var mt: StandardMaterial3D = gri if i % 2 == 0 else _m(Color(0.52, 0.54, 0.56), 0.55)
		_kutu(perde, Vector3(EN * 2.0, lh * 0.96, 0.035), Vector3(0.0, -(float(i) + 0.5) * lh, z), mt)
	# alt kol + iki asma kilit
	_kutu(perde, Vector3(EN * 2.0, 0.07, 0.06), Vector3(0.0, -BOY + 0.04, z - 0.02), koyu)
	for sx in [-0.9, 0.9]:
		_kutu(perde, Vector3(0.06, 0.08, 0.03), Vector3(sx, -BOY + 0.02, z - 0.06), _m(Color(0.75, 0.6, 0.2), 0.7))
	# bantlı A4 kâğıt + yazı (sokaktan okunur: −z yönüne bakar)
	_kutu(perde, Vector3(0.3, 0.42, 0.004), Vector3(0.35, -1.15, z - 0.02), _m(Color(0.96, 0.96, 0.93)))
	for sx in [0.22, 0.48]:
		_kutu(perde, Vector3(0.07, 0.025, 0.005), Vector3(sx, -0.95, z - 0.024), _m(Color(0.85, 0.78, 0.55)))
	var lb: Label3D = Label3D.new()
	lb.text = "MESAİ SAATLERİMİZ\nHafta içi\n09.00 - 17.00\n\nParamatik 7/24 →"
	lb.font = FONT
	lb.font_size = 22
	lb.pixel_size = 0.0022
	lb.outline_size = 0
	lb.modulate = Color(0.1, 0.1, 0.12)
	lb.position = Vector3(0.35, -1.15, z - 0.026)
	lb.rotation.y = PI
	lb.double_sided = false
	lb.visibility_range_end = 25.0
	perde.add_child(lb)
	var e: Dictionary = {"n": n, "perde": perde, "k": 1.0 if kap else 0.0, "hedef": 1.0 if kap else 0.0, "v": v}
	_perde_ayarla(e)
	return e


func _perde_ayarla(e: Dictionary) -> void:
	var p = e.get("perde")
	if p == null or not is_instance_valid(p):
		return
	var k: float = clampf(float(e["k"]), 0.0, 1.0)
	var pn: Node3D = p
	pn.visible = k > 0.02
	pn.scale = Vector3(1.0, maxf(k, 0.02), 1.0)
