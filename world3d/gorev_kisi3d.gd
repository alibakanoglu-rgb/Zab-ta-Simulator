extends Node3D
# v153 G1e: Yan görev sokak sahnesi — "yer" adımında görev kişileri (Rukiye teyze, pazarcı Necmi, midyeci Rıza,
# çorapçı Kemal...) hedef noktanın yakınındaki kaldırımda iskeletli karakter modeli olarak durur, başlarının üstünde
# adları yazar; oyuncu yaklaşınca konuşma (yan_gorev "yer") oynar. Kişiler data/yan_gorevler.json'da adımın
# "kisiler" alanından gelir: [{"m": model adı (art/models/karakterler), "ad": görünen ad, "kip": karakter3d kipi}].
#  * Yalnız oyuncu 70 m içindeyken kurulur (model yükü yok denecek kadar az), adım değişince / uzaklaşınca kalkar.
#  * Yer seçimi: hedefin çevresinde spiral arama, main._fits ile yürünebilir ilk nokta (bina içine gömülmez).
# v154: ana görev (missions) ve yan görev "goto" adımları da "kisiler" taşıyabilir; ardından gelen talk/event
#  adımında da kişiler yerinde kalır.
# v155 G1e3: kişiler canlı — oyuncu 7 m'ye gelince el sallar ve ona döner, yakındayken başıyla izler; konuşma
#  kutusunda adı geçen kişi ("s" alanı, ad eşleşmesi gevşek: ortak kelime) oyuncuya dönüp el kol hareketiyle
#  konuşur, diğerleri oyuncuya bakar. Oturan/iş yapan kipler (OTURAN) gövdesini çevirmez, yalnız başını.
#  KAPATMA (yalnız bu canlılık): CANLI = false.
# v160 G2: sahne kamerası — kişilerin yanında (14 m) konuşma açılınca kamera GTA ara sahnesi gibi omuz üstü
#  çekime geçer: kişi konuşurken oyuncunun omzunun üstünden kişiye, oyuncu konuşurken kişinin omzundan oyuncuya;
#  konuşmacı değişince kesme (cut). Oyuncu konuşana döner. Bağ: world3d._update_camera (cam_on/camera).
#  KAPATMA (yalnız kamera): SAHNE = false.
# Bağ: world3d.setup → gorev_kisi (tek satır). KAPATMA: ENABLED = false → kişiler görünmez, görev yine çalışır.

const ENABLED: bool = true
const CANLI: bool = true
const SAHNE: bool = true
const SAHNE_M: float = 14.0
const SELAM_M: float = 7.0
const OTURAN: Array = ["otur", "koltuk", "masa", "olta", "okey", "izgara", "sur", "tepsi", "it", "tasi", "yuru", "tutun", "simit"]
const BOS_SOZ: Array = ["teyze", "hanım", "amca", "abi", "usta", "genç", "turist", "komşu", "bey", "abla"]
const KR = preload("res://world3d/karakter3d.gd")
const PX_PER_M: float = 8.0
const KUR_M: float = 70.0
const KALDIR_M: float = 90.0
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const YA = preload("res://world/yaya_ayrik.gd")   # v389: yayalar görev kişilerinin içine girmez
const ARA_PX: float = 14.0                         # v389: iki görev kişisi arası 1.75 m (eski 1.1 m, sığmazsa üst üste)

var w3d = null
var _anahtar: String = ""
var _kisiler: Array = []        # [{d (KR.hazirla), lbl, kip, sd}]
var _clock: float = 0.0
var _sahne_on: bool = false
var _sahne_k: int = -1          # çekimdeki kişi (_kisiler indeksi)
var _sahne_ters: bool = false   # true: oyuncu konuşuyor → kişinin omzundan oyuncuya
var _sahne_anahtar: String = ""
var _son_k: int = -1            # en son konuşan kişi (oyuncu konuşurken karşısındaki)
var _kes: bool = true
var _cp: Vector3 = Vector3.ZERO
var _cl: Vector3 = Vector3.ZERO


func setup(w) -> void:
	w3d = w


func _temizle() -> void:
	for k in _kisiler:
		var n: Node3D = (k["d"] as Dictionary).get("n")
		if n != null:
			n.queue_free()
		var l: Label3D = k.get("lbl")
		if l != null:
			l.queue_free()
	_kisiler.clear()
	YA.engeller.clear()
	_anahtar = ""


func _process(delta: float) -> void:
	if not ENABLED or w3d == null or w3d.main == null:
		return
	_clock += delta
	_sahne_on = false
	var m = w3d.main
	var yg = m.get("yan_gorev")
	var key: String = ""
	var s: Dictionary = {}
	var hp: Variant = null
	if yg != null and yg.aktif_mi():
		var gy: Dictionary = yg.gorev()
		var iy: int = int(Game.flags.get("yan_adim", 0))
		var ay: int = _capa(gy.get("steps", []), iy)
		if ay >= 0:
			s = (gy["steps"] as Array)[ay]
			if ay == iy:
				hp = yg.target_pos()
			elif s.has("id"):
				hp = Game.pos_of(int(s["id"]))
			else:
				hp = null
			if hp != null:
				key = "%s_%d" % [String(Game.flags.get("yan_aktif", "")), ay]
	var ms = m.get("missions")
	if key == "" and ms != null:
		var mm: Dictionary = ms.current_mission()
		var am: int = _capa(mm.get("steps", []), Game.mission_step)
		if am >= 0 and ms.mission_region(mm) == Game.region:
			s = (mm["steps"] as Array)[am]
			if s.has("id") and Game.by_id.has(int(s["id"])):
				hp = Game.pos_of(int(s["id"]))
				key = "ana_%s_%d" % [String(mm.get("id", "")), am]
	var ic: bool = w3d.get("mekan") != null and w3d.mekan.inside
	if key == "" or ic:
		if _anahtar != "":
			_temizle()
		return
	var pp: Vector2 = m.player.position
	var uzak: float = pp.distance_to(hp) / PX_PER_M
	if key != _anahtar:
		if _anahtar != "":
			_temizle()
		if uzak < KUR_M:
			_kur(key, s, hp)
	elif uzak > KALDIR_M:
		_temizle()
	if not CANLI:
		for k in _kisiler:
			var d: Dictionary = k["d"]
			if d.get("sk") != null:
				KR.poz(d, String(k["kip"]), _clock, float(k["sd"]))
		return
	var konusan: String = ""
	var diy: bool = false
	var dl = m.get("dialogue")
	if dl != null and dl.active:
		diy = true
		konusan = dl.konusan()
	for k in _kisiler:
		_canlandir(k, pp, diy, konusan, delta)
	if SAHNE and diy:
		_sahne_hesapla(m, pp, konusan)
	elif not diy:
		_son_k = -1
		_sahne_anahtar = ""


static func _yon_th(v: Vector2) -> float:
	return atan2(-v.x, -v.y)


# Konuşma satırındaki ad ile kişinin adı aynı kişi mi? Tam eşleşme ya da ortak (4+ harfli, genel olmayan) kelime.
static func _eslesir(a: String, b: String) -> bool:
	if a == "" or b == "":
		return false
	var x: String = a.to_lower().replace("'", "")
	var y: String = b.to_lower().replace("'", "")
	if x == y:
		return true
	for w in x.split(" ", false):
		if w.length() >= 4 and not BOS_SOZ.has(w) and y.split(" ", false).has(w):
			return true
	return false


func _canlandir(k: Dictionary, pp: Vector2, diy: bool, konusan: String, delta: float) -> void:
	var d: Dictionary = k["d"]
	var n: Node3D = d.get("n")
	if n == null or not is_instance_valid(n):
		return
	var kp: Vector2 = k["p"]
	var ara: float = kp.distance_to(pp) / PX_PER_M
	var kip: String = String(k["kip"])
	var don: bool = not OTURAN.has(kip)
	var oyuncuya: float = _yon_th(pp - kp)
	var hedef: float = float(k["th0"])
	var bak: bool = ara < 12.0
	if diy and ara < 30.0:
		hedef = oyuncuya
		bak = true
		if don and _eslesir(String(k["ad"]), konusan):
			kip = "konus"
	elif ara < SELAM_M:
		if not bool(k["selam"]):
			k["selam"] = true
			k["selam_t"] = _clock
		hedef = oyuncuya
		if don and _clock - float(k["selam_t"]) < 2.4:
			kip = "selam"
	elif ara > SELAM_M + 8.0:
		k["selam"] = false
	if not don:
		hedef = float(k["th0"])
	var th: float = lerp_angle(float(k["th"]), hedef, clampf(delta * 4.0, 0.0, 1.0))
	k["th"] = th
	n.basis = Basis(Vector3.UP, th)
	var bas: float = 0.0
	if bak:
		bas = clampf(wrapf(oyuncuya - th, -PI, PI), -1.0, 1.0)
	d["bas_y"] = lerpf(float(d.get("bas_y", 0.0)), bas, clampf(delta * 5.0, 0.0, 1.0))
	if d.get("sk") != null:
		KR.poz(d, kip, _clock, float(k["sd"]))


# Kişilerin bağlı olduğu adım: şimdiki adım "kisiler" taşıyorsa o; şimdiki adım talk/event ise ve bir önceki
# goto/yer adımı "kisiler" taşıyorsa o (v153b: goto bitince konuşma sırasında kişiler yerinde kalsın).
static func _capa(st: Array, i: int) -> int:
	if i < 0 or i >= st.size():
		return -1
	var s: Dictionary = st[i]
	var t: String = String(s.get("type", ""))
	if s.has("kisiler") and (t == "yer" or t == "goto"):
		return i
	if (t == "talk" or t == "event") and i > 0:
		var o: Dictionary = st[i - 1]
		if o.has("kisiler") and String(o.get("type", "")) == "goto":
			return i - 1
	return -1


func _yer_bul(hp: Vector2) -> Vector2:
	var m = w3d.main
	for r in [0.0, 10.0, 18.0, 26.0, 36.0, 48.0, 62.0, 80.0]:
		var adim: int = 1 if r == 0.0 else 12
		for i in adim:
			var a: float = TAU * float(i) / float(adim)
			var p: Vector2 = hp + Vector2(cos(a), sin(a)) * r
			if m._fits(p):
				return p
	return hp


# v389: kişiyi ortanın çevresine, önceki kişilerden en az ARA_PX uzağa ve yürünür yere koy; yoksa halkayı büyüt.
func _yer_ayir(orta: Vector2, konan: Array, i: int, n_k: int) -> Vector2:
	if n_k <= 1:
		return orta
	for r in [ARA_PX * 0.6, ARA_PX, ARA_PX * 1.5, ARA_PX * 2.2]:
		for j in 12:
			var a: float = TAU * float(i) / float(n_k) + 0.6 + float(j) * TAU / 12.0
			var p: Vector2 = orta + Vector2(cos(a), sin(a)) * float(r)
			if not w3d.main._fits(p):
				continue
			var bos: bool = true
			for q in konan:
				if p.distance_to(q) < ARA_PX:
					bos = false
					break
			if bos:
				return p
	return orta + Vector2(cos(float(i) * 2.4), sin(float(i) * 2.4)) * ARA_PX


func _kur(key: String, s: Dictionary, hp: Vector2) -> void:
	_anahtar = key
	var orta: Vector2 = _yer_bul(hp)
	var ks: Array = s.get("kisiler", [])
	var n_k: int = ks.size()
	var konan: Array = []
	for i in n_k:
		var k: Dictionary = ks[i]
		var p: Vector2 = _yer_ayir(orta, konan, i, n_k)
		konan.append(p)
		var n: Node3D = KR.yukle(String(k.get("m", "yaya_amca_1")))
		if n == null:
			continue
		add_child(n)
		var d: Dictionary = KR.hazirla(n)
		var p3: Vector3 = w3d.p3(p, 0.0)
		var yon: Vector2 = (orta - p)
		if yon.length() < 0.5:
			yon = (w3d.main.player.position - p)
		var th: float = atan2(-yon.x, -yon.y)
		n.transform = Transform3D(Basis(Vector3.UP, th), p3)
		var l: Label3D = Label3D.new()
		l.text = String(k.get("ad", ""))
		l.font = FONT
		l.font_size = 40
		l.pixel_size = 0.006
		l.outline_size = 10
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.modulate = Color(1.0, 0.9, 0.55)
		l.position = p3 + Vector3(0, 2.15 + 0.32 * float(i % 2), 0)   # v389: yan yana adlar üst üste binmesin
		l.visibility_range_end = 25.0
		add_child(l)
		YA.engeller.append(p)
		_kisiler.append({"d": d, "lbl": l, "kip": String(k.get("kip", "dur")), "sd": float(i) * 7.3 + 1.0,
			"p": p, "th0": th, "th": th, "ad": String(k.get("ad", "")), "selam": false, "selam_t": -10.0})


# ---------- v160 G2: sahne kamerası ----------
func _sahne_hesapla(m, pp: Vector2, konusan: String) -> void:
	if _kisiler.is_empty() or bool(m.car.driving) or bool(m.on_scooter):
		return
	var en_i: int = -1
	var en_d: float = 1e9
	var ks: int = -1
	for i in _kisiler.size():
		var k: Dictionary = _kisiler[i]
		var dd: float = (k["p"] as Vector2).distance_to(pp) / PX_PER_M
		if dd < en_d:
			en_d = dd
			en_i = i
		if ks < 0 and _eslesir(String(k["ad"]), konusan):
			ks = i
	if en_d > SAHNE_M:
		return
	var ters: bool = ks < 0
	if ks >= 0:
		_son_k = ks
	var hedef: int = ks if ks >= 0 else (_son_k if _son_k >= 0 and _son_k < _kisiler.size() else en_i)
	var n: Node3D = ((_kisiler[hedef] as Dictionary)["d"] as Dictionary).get("n")
	if n == null or not is_instance_valid(n) or not n.is_inside_tree():
		return
	var anahtar: String = "%d_%s" % [hedef, str(ters)]
	if anahtar != _sahne_anahtar:
		_sahne_anahtar = anahtar
		_kes = true
	_sahne_k = hedef
	_sahne_ters = ters
	_sahne_on = true


func cam_on() -> bool:
	return ENABLED and SAHNE and _sahne_on and _sahne_k >= 0 and _sahne_k < _kisiler.size()


func camera(cam: Camera3D, delta: float) -> void:
	var pr: Node3D = w3d.player_root
	var n: Node3D = ((_kisiler[_sahne_k] as Dictionary)["d"] as Dictionary).get("n")
	if pr == null or n == null or not is_instance_valid(n):
		return
	var ph: Vector3 = pr.global_position + Vector3(0.0, 1.55, 0.0)
	var kh: Vector3 = n.global_position + Vector3(0.0, 1.5, 0.0)
	var yon: Vector3 = kh - ph
	yon.y = 0.0
	if yon.length() > 0.2:
		pr.rotation.y = atan2(-yon.x, -yon.z)          # oyuncu konuşana dönsün (gövde -Z'ye bakar)
	var a: Vector3 = kh if _sahne_ters else ph
	var b: Vector3 = ph if _sahne_ters else kh
	var fl: Vector3 = b - a
	fl.y = 0.0
	if fl.length() < 0.3:
		fl = Vector3(0.0, 0.0, -1.0)
	fl = fl.normalized()
	var sag: Vector3 = fl.cross(Vector3.UP)
	var pos: Vector3 = a - fl * 1.5 + sag * 0.6 + Vector3(0.0, 0.2, 0.0)
	var bak: Vector3 = b + Vector3(0.0, -0.05, 0.0)
	if _kes:
		_kes = false
		_cp = pos
		_cl = bak
	else:
		var k: float = clampf(delta * 5.0, 0.0, 1.0)
		_cp = _cp.lerp(pos, k)
		_cl = _cl.lerp(bak, k)
	cam.fov = lerpf(cam.fov, 50.0, clampf(delta * 6.0, 0.0, 1.0))
	cam.global_position = _cp
	if _cp.distance_to(_cl) > 0.1:
		cam.look_at(_cl, Vector3.UP)
