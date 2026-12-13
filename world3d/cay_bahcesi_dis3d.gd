extends Node3D
# v375 (E7a-2): Çay bahçelerinin DIŞ görünümü. Adında "Çay Bahçesi" geçen her mekânın (v375'te park, sahil ve
# meydan kenarlarına 23 yenisi eklendi: tools/cay_bahcesi_yay.py) kapı noktası çevresine, yalnız açık karolara
# (sokak, meydan, park, rıhtım, kum) kurulur; içine girince cay_bahcesi3d.gd'nin bahçesi açılır.
# v380 (gerçekçilik + E7a-2 kalan):
#  - Asma çardağı: 12 cm kare ahşap dikmeler (en çok 3 m arayla), 2.55 m'de kiriş, 50 cm arayla çıta; üstünde
#    yaprak örtüsü (gölgelendiriciyle oyulmuş yaprak kümeleri, güneşte benekli gölge düşürür) ve sarkan üzüm salkımları.
#  - Masa: 60x60 cm, 72 cm, kuşak + dört ayak; yarısında ekose örtü. Sandalye: katlanır ahşap (oturak 40x40 cm,
#    44 cm; arkalık 82 cm, iki çıta); bazı masalarda 42 cm'lik plastik tabure. İnce belli bardak (~10 cm) + tabak.
#  - En yakın bahçede (45 m) 07-24 arası çaycı tepsiyle kulübe ile masalar arasında dolaşır, 2-4 müşteri oturur.
#  - Çay ocağı kulübesi 2.4 x 1.8 m, 2.5 m; ampuller çardak kirişlerinden sarkar, gece yanar, kesintide söner.
#  - Yalnız oyuncuya 140 m içindekiler kurulur (en fazla 4 bahçe), 180 m ötede silinir.
# KAPATMA: ENABLED = false → çay bahçesi noktasında yalnız tabela/kapı kalır. NPC_ON = false → yalnız eşya.

const ENABLED: bool = true
const NPC_ON: bool = true
const TR = preload("res://world3d/terrain3d.gd")
const EKES = preload("res://world3d/elektrik_kesinti3d.gd")
const KR = preload("res://world3d/karakter3d.gd")
const OT = preload("res://systems/oturma.gd")   # v428 E3: sandalye ve tabureler oturulabilir
const YAKIN_M: float = 140.0
const UZAK_M: float = 180.0
const NPC_M: float = 45.0
const MAX_B: int = 4
const ARA: float = 2.3
const ACIK_KARO: Array = [1, 2, 4, 8, 13]
const MUSTERI: Array = ["yaya_amca_1", "yaya_teyze_1", "yaya_amca_3", "yaya_genc_2", "yaya_teyze_2", "ogrenci"]

var w                                          # world3d.gd
var _b: Dictionary = {}                        # anahtar → {"kok", "orta", "am", "seats", "kulube", "masalar"}
var _mat: StandardMaterial3D
var _yaprak: ShaderMaterial
var _t: float = 0.0
var _zaman: float = 0.0
var _npc_k: String = ""                        # NPC'lerin olduğu bahçe
var _npc: Array = []


func setup(wd) -> void:
	w = wd
	if not ENABLED:
		return
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.85
	var sh: Shader = Shader.new()
	sh.code = YAPRAK
	_yaprak = ShaderMaterial.new()
	_yaprak.shader = sh


func _process(delta: float) -> void:
	if not ENABLED or w == null or w.main == null or w.city == null:
		return
	_zaman += delta
	_npc_adim(delta)
	_t -= delta
	if _t > 0.0:
		_isik()
		return
	_t = 1.0
	var me: Vector2 = w.main.player.position / 8.0
	var gor: Dictionary = {}
	var en_k: String = ""
	var en_d: float = NPC_M
	for v in Game.venues:
		var n: String = String(v.get("n", ""))
		if String(v.get("c", "")) != "kahve" or not n.contains("Çay Bahçesi"):
			continue
		var p: Vector2 = Game.venue_pos(v) / 8.0
		var d: float = p.distance_to(me)
		var k: String = "%d|%s" % [int(v.get("id", 0)), n]
		if d < UZAK_M:
			gor[k] = true
		if d < YAKIN_M and not _b.has(k) and _b.size() < MAX_B:
			_b[k] = _kur(p, absi(hash(n)))
		if d < en_d and _b.has(k):
			en_d = d
			en_k = k
	for k in _b.keys():
		if not gor.has(k):
			if k == _npc_k:
				_npc_temizle()
			(_b[k]["kok"] as Node3D).queue_free()
			_b.erase(k)
	var h: float = Game.hour()
	if not NPC_ON or h < 7.0 or bool(w.main.car.driving):
		en_k = ""
	if en_k != _npc_k:
		_npc_temizle()
		if en_k != "":
			_npc_kur(en_k)
	_isik()


func _isik() -> void:
	var nk: float = clampf((float(w.night_k) - 0.3) / 0.4, 0.0, 1.0)
	for k in _b:
		var e: Dictionary = _b[k]
		var m: StandardMaterial3D = e["am"]
		var on: float = nk
		if EKES.karanlik(e["orta"] as Vector2):
			on = 0.0
		m.emission_energy_multiplier = 0.2 + 3.5 * on


func _acik(x: float, z: float) -> bool:
	var t: int = int(w.city.t_at(int(floor(x / 6.0)), int(floor(z / 6.0))))
	return ACIK_KARO.has(t)


func _kur(p: Vector2, h: int) -> Dictionary:
	var kok: Node3D = Node3D.new()
	add_child(kok)
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var am: SurfaceTool = SurfaceTool.new()
	am.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = h
	var yaw: float = float(h % 4) * PI * 0.5        # ızgara yönü (karo eksenine hizalı)
	var ex: Vector2 = Vector2(cos(yaw), sin(yaw))
	var ez: Vector2 = Vector2(-ex.y, ex.x)
	var masalar: Array = []
	for j in range(-1, 3):
		for i in range(-2, 3):
			if masalar.size() >= 10:
				break
			var q: Vector2 = p + ex * (float(i) * ARA) + ez * (float(j) * ARA + 1.5)
			if not _acik(q.x, q.y) or not _acik(q.x + 0.8, q.y + 0.8) or not _acik(q.x - 0.8, q.y - 0.8):
				continue
			masalar.append(q)
	var seats: Array = []
	for q in masalar:
		_masa(st, q, rng, ex, ez, seats)
	var kq: Vector2 = p + ez * (3.0 * ARA + 1.6)
	if not _acik(kq.x, kq.y):
		kq = p - ex * (3.0 * ARA)
	var kulube: Vector2 = p
	if _acik(kq.x, kq.y):
		_kulube(st, am, kq, yaw)
		kulube = kq - ez * 1.4
	var orta: Vector2 = p
	if masalar.size() >= 3:
		orta = _cardak(kok, st, am, p, ex, ez, masalar, rng)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat
	mi.visibility_range_end = UZAK_M
	kok.add_child(mi)
	var am_mat: StandardMaterial3D = StandardMaterial3D.new()
	am_mat.vertex_color_use_as_albedo = true
	am_mat.emission_enabled = true
	am_mat.emission = Color(1.0, 0.78, 0.45)
	am_mat.emission_energy_multiplier = 0.2
	var ai: MeshInstance3D = MeshInstance3D.new()
	ai.mesh = am.commit()
	ai.material_override = am_mat
	ai.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ai.visibility_range_end = UZAK_M
	kok.add_child(ai)
	return {"kok": kok, "orta": orta, "am": am_mat, "seats": seats, "kulube": kulube, "masalar": masalar}


# Asma çardağı: dikmeler, kirişler, çıtalar, yaprak örtüsü, üzüm salkımları, kirişten sarkan ampuller. Orta noktayı döndürür.
func _cardak(kok: Node3D, st: SurfaceTool, am: SurfaceTool, p: Vector2, ex: Vector2, ez: Vector2, masalar: Array, rng: RandomNumberGenerator) -> Vector2:
	var mn: Vector2 = Vector2(1e9, 1e9)
	var mx: Vector2 = Vector2(-1e9, -1e9)
	for q in masalar:
		var l: Vector2 = Vector2((q - p).dot(ex), (q - p).dot(ez))
		mn = Vector2(minf(mn.x, l.x), minf(mn.y, l.y))
		mx = Vector2(maxf(mx.x, l.x), maxf(mx.y, l.y))
	mn -= Vector2(1.2, 1.2)
	mx += Vector2(1.2, 1.2)
	var ahsap: Color = Color(0.4, 0.28, 0.17)
	var orta_l: Vector2 = (mn + mx) * 0.5
	var orta: Vector2 = p + ex * orta_l.x + ez * orta_l.y
	var y_ort: float = TR.at(orta.x, orta.y)
	var ust: float = 2.55
	var nx: int = maxi(1, int(ceil((mx.x - mn.x) / 3.0)))
	var nz: int = maxi(1, int(ceil((mx.y - mn.y) / 3.0)))
	var b: Basis = Basis(Vector3(ex.x, 0.0, ex.y), Vector3.UP, Vector3(ez.x, 0.0, ez.y))   # yerel x = ex, z = ez
	for i in range(nx + 1):
		for j in range(nz + 1):
			if i != 0 and i != nx and j != 0 and j != nz:
				continue
			var l: Vector2 = Vector2(lerpf(mn.x, mx.x, float(i) / float(nx)), lerpf(mn.y, mx.y, float(j) / float(nz)))
			var wq: Vector2 = p + ex * l.x + ez * l.y
			var y0: float = TR.at(wq.x, wq.y)
			_kutu(st, Vector3(wq.x, (y0 + y_ort + ust) * 0.5, wq.y), Vector3(0.12, y_ort + ust - y0, 0.12), ahsap)
	var o: Vector3 = Vector3(orta.x, y_ort, orta.y)
	var lx: float = mx.x - mn.x
	var lz: float = mx.y - mn.y
	for s in [-0.5, 0.5]:
		_kutu_b(st, o, b, Vector3(0.0, ust, float(s) * lz), Vector3(lx + 0.3, 0.16, 0.1), ahsap)
		_kutu_b(st, o, b, Vector3(float(s) * lx, ust, 0.0), Vector3(0.1, 0.16, lz + 0.3), ahsap)
	var nc: int = int(lx / 0.5)
	for k in range(nc + 1):
		var cx: float = -lx * 0.5 + lx * float(k) / float(nc)
		_kutu_b(st, o, b, Vector3(cx, ust + 0.11, 0.0), Vector3(0.05, 0.05, lz + 0.4), ahsap.lightened(0.1))
	# yaprak örtüsü (oyuk kümeler, gölge düşürür), iki kat
	var pm: PlaneMesh = PlaneMesh.new()
	pm.size = Vector2(lx + 1.0, lz + 1.0)
	for kat in range(2):
		var yi: MeshInstance3D = MeshInstance3D.new()
		yi.mesh = pm
		yi.material_override = _yaprak
		yi.transform = Transform3D(b, o + Vector3(0.15 * float(kat), ust + 0.2 + 0.14 * float(kat), -0.1 * float(kat)))
		yi.visibility_range_end = UZAK_M
		kok.add_child(yi)
	for k in range(10):
		var ul: Vector3 = Vector3(rng.randf_range(-lx * 0.45, lx * 0.45), ust - 0.05, rng.randf_range(-lz * 0.45, lz * 0.45))
		_kutu_b(st, o, b, ul, Vector3(0.12, 0.18, 0.1), Color(0.3, 0.12, 0.28))
		_kutu_b(st, o, b, ul + Vector3(0.0, -0.13, 0.0), Vector3(0.07, 0.1, 0.06), Color(0.32, 0.14, 0.3))
	for s in [-0.5, 0.5]:
		var n: int = maxi(2, int(lx / 0.7))
		for k in range(1, n):
			var ax: float = -lx * 0.5 + lx * float(k) / float(n)
			var sark: float = 0.12 + 0.18 * float(k % 2)
			_kutu_b(st, o, b, Vector3(ax, ust - 0.08 - sark * 0.5, float(s) * lz), Vector3(0.01, sark, 0.01), Color(0.1, 0.1, 0.1))
			_kutu_b(am, o, b, Vector3(ax, ust - 0.12 - sark, float(s) * lz), Vector3(0.07, 0.09, 0.07), Color(1.0, 0.85, 0.55))
	return orta


func _masa(st: SurfaceTool, q: Vector2, rng: RandomNumberGenerator, ex: Vector2, ez: Vector2, seats: Array) -> void:
	var y0: float = TR.at(q.x, q.y)
	var ahsap: Color = Color(0.45, 0.3, 0.17).darkened(rng.randf_range(0.0, 0.2))
	var ust: Color = ahsap
	if rng.randf() < 0.5:
		ust = [Color(0.7, 0.18, 0.15), Color(0.2, 0.35, 0.6), Color(0.25, 0.5, 0.3)][rng.randi() % 3]
	_kutu(st, Vector3(q.x, y0 + 0.7, q.y), Vector3(0.62, 0.035, 0.62), ust)                    # tabla (72 cm üst)
	_kutu(st, Vector3(q.x, y0 + 0.64, q.y), Vector3(0.54, 0.08, 0.54), ahsap.darkened(0.1))      # kuşak
	for sx in [-0.26, 0.26]:
		for sz in [-0.26, 0.26]:
			_kutu(st, Vector3(q.x + sx, y0 + 0.34, q.y + sz), Vector3(0.045, 0.68, 0.045), ahsap.darkened(0.2))
	for _b2 in rng.randi_range(0, 3):
		var bx: float = q.x + rng.randf_range(-0.2, 0.2)
		var bz: float = q.y + rng.randf_range(-0.2, 0.2)
		_kutu(st, Vector3(bx, y0 + 0.722, bz), Vector3(0.11, 0.008, 0.11), Color(0.92, 0.92, 0.9))   # tabak
		_kutu(st, Vector3(bx, y0 + 0.75, bz), Vector3(0.05, 0.05, 0.05), Color(0.55, 0.16, 0.06))    # bardak gövde (demli)
		_kutu(st, Vector3(bx, y0 + 0.785, bz), Vector3(0.036, 0.02, 0.036), Color(0.6, 0.2, 0.08))   # ince bel
		_kutu(st, Vector3(bx, y0 + 0.81, bz), Vector3(0.05, 0.03, 0.05), Color(0.7, 0.3, 0.12))      # ağız
	var tabure: bool = rng.randf() < 0.3
	var tc: Color = [Color(0.2, 0.4, 0.75), Color(0.75, 0.2, 0.15), Color(0.42, 0.28, 0.16)][rng.randi() % 3]
	for o in [ex, -ex, ez, -ez]:
		if rng.randf() < 0.25:
			continue
		var dir: Vector2 = o
		var c: Vector2 = q + dir * rng.randf_range(0.55, 0.7)
		var cy: float = TR.at(c.x, c.y)
		var yaw: float = atan2(dir.x, dir.y)                  # yüz masaya: atan2(-dv.x, -dv.y), dv = -dir
		if tabure:
			_kutu(st, Vector3(c.x, cy + 0.41, c.y), Vector3(0.32, 0.03, 0.32), tc)
			_kutu(st, Vector3(c.x, cy + 0.2, c.y), Vector3(0.26, 0.4, 0.26), tc.darkened(0.35))
			seats.append([Vector3(c.x, cy + 0.47, c.y), yaw])
			OT.kaydet(c * 8.0, -dir, "Çay bahçesi taburesi")
		else:
			_sandalye(st, c, cy, dir, ahsap.lightened(0.08))
			seats.append([Vector3(c.x - dir.x * 0.03, cy + 0.52, c.y - dir.y * 0.03), yaw])
			OT.kaydet((c - dir * 0.03) * 8.0, -dir, "Çay bahçesi sandalyesi")


# Katlanır ahşap sandalye: oturak 40x40 cm / 44 cm, arkalık 82 cm (iki yatay çıta), arkalık masanın ters tarafında.
func _sandalye(st: SurfaceTool, c: Vector2, y0: float, dir: Vector2, col: Color) -> void:
	var yan: Vector2 = Vector2(-dir.y, dir.x)
	_kutu_yon(st, c, y0 + 0.44, dir, Vector3(0.4, 0.03, 0.4), col)
	for s in [-0.17, 0.17]:
		var on: Vector2 = c - dir * 0.17 + yan * float(s)
		var ar: Vector2 = c + dir * 0.18 + yan * float(s)
		_kutu(st, Vector3(on.x, y0 + 0.22, on.y), Vector3(0.035, 0.44, 0.035), col.darkened(0.25))
		_kutu(st, Vector3(ar.x, y0 + 0.41, ar.y), Vector3(0.035, 0.82, 0.035), col.darkened(0.25))
	for hy in [0.62, 0.76]:
		_kutu_yon(st, c + dir * 0.18, y0 + float(hy), dir, Vector3(0.38, 0.07, 0.02), col)


func _kutu_yon(st: SurfaceTool, c: Vector2, y: float, dir: Vector2, s: Vector3, col: Color) -> void:
	var yan: Vector3 = Vector3(-dir.y, 0.0, dir.x) * (s.x * 0.5)
	var ileri: Vector3 = Vector3(dir.x, 0.0, dir.y) * (s.z * 0.5)
	if yan.cross(Vector3.UP).dot(ileri) < 0.0:
		yan = -yan                                       # sağ elli eksen takımı (yüz sırası doğru kalsın)
	_kutu_genel(st, Vector3(c.x, y, c.y), yan, Vector3(0.0, s.y * 0.5, 0.0), ileri, col)


func _kulube(st: SurfaceTool, am: SurfaceTool, q: Vector2, yaw: float) -> void:
	var y0: float = TR.at(q.x, q.y)
	var b: Basis = Basis(Vector3.UP, -yaw)
	var o: Vector3 = Vector3(q.x, y0, q.y)
	_kutu_b(st, o, b, Vector3(0.0, 1.2, 0.0), Vector3(2.4, 2.4, 1.8), Color(0.82, 0.78, 0.66))       # gövde (badanalı)
	_kutu_b(st, o, b, Vector3(0.0, 2.48, -0.1), Vector3(2.8, 0.08, 2.4), Color(0.45, 0.47, 0.5))     # sac çatı, önde saçak
	_kutu_b(st, o, b, Vector3(0.0, 1.05, -0.95), Vector3(2.0, 0.08, 0.3), Color(0.5, 0.35, 0.2))     # tezgâh
	_kutu_b(st, o, b, Vector3(0.0, 1.7, -0.91), Vector3(1.9, 0.9, 0.02), Color(0.12, 0.1, 0.09))     # açık pencere (iç karanlık)
	_kutu_b(st, o, b, Vector3(-0.6, 1.32, -0.95), Vector3(0.28, 0.45, 0.28), Color(0.78, 0.76, 0.7)) # semaver (çelik)
	_kutu_b(st, o, b, Vector3(-0.6, 1.62, -0.95), Vector3(0.2, 0.14, 0.2), Color(0.85, 0.8, 0.7))    # demlik
	_kutu_b(st, o, b, Vector3(0.0, 2.3, -1.25), Vector3(1.2, 0.3, 0.04), Color(0.75, 0.12, 0.1))     # "ÇAY" levhası
	_kutu_b(am, o, b, Vector3(0.0, 2.3, -1.28), Vector3(0.7, 0.12, 0.02), Color(1.0, 0.95, 0.85))    # levha yazısı (gece yanar)


# ---------- NPC: çaycı + oturan müşteriler (yalnız en yakın bahçe) ----------
func _npc_kur(k: String) -> void:
	var e: Dictionary = _b[k]
	var kok: Node3D = e["kok"]
	_npc_k = k
	var seats: Array = e["seats"]
	var masalar: Array = e["masalar"]
	if seats.is_empty() or masalar.is_empty():
		return
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash(k) + Game.day
	var secilen: Dictionary = {}
	for i in rng.randi_range(2, 4):
		var si: int = rng.randi() % seats.size()
		if secilen.has(si):
			continue
		secilen[si] = true
		var s: Array = seats[si]
		var d: Dictionary = _model(kok, String(MUSTERI[rng.randi() % MUSTERI.size()]))
		if d.is_empty():
			return                                    # model yoksa (KR kapalı) hiçbirini kurma
		var bs: Basis = Basis(Vector3.UP, float(s[1]))
		(d["n"] as Node3D).transform = Transform3D(bs, (s[0] as Vector3) - bs * Vector3(d["hips0"]))
		d["el"] = "cay"
		_npc.append({"d": d, "kip": "masa", "sd": float(i) * 1.37, "yuru": false})
	var cd: Dictionary = _model(kok, "yaya_genc_1")
	if cd.is_empty():
		return
	var ev: Vector2 = e["kulube"]
	_npc.append({"d": cd, "kip": "tepsi", "sd": 0.4, "yuru": true, "p": ev, "ev": ev, "hedef": ev, "bekle": 1.0})


func _model(kok: Node3D, ad: String) -> Dictionary:
	if not KR.ENABLED:
		return {}
	var n: Node3D = KR.yukle(ad)
	if n == null:
		return {}
	kok.add_child(n)
	var d: Dictionary = KR.hazirla(n)
	if d.get("sk") == null:
		n.queue_free()
		return {}
	return d


func _npc_temizle() -> void:
	for e in _npc:
		var n = (e["d"] as Dictionary)["n"]
		if is_instance_valid(n):
			(n as Node3D).queue_free()
	_npc.clear()
	_npc_k = ""


func _npc_adim(delta: float) -> void:
	if _npc.is_empty() or not _b.has(_npc_k):
		return
	var masalar: Array = _b[_npc_k]["masalar"]
	for e in _npc:
		var d: Dictionary = e["d"]
		if not bool(e["yuru"]):
			KR.poz(d, String(e["kip"]), _zaman, float(e["sd"]))
			continue
		var n: Node3D = d["n"]
		var p: Vector2 = e["p"]
		var hd: Vector2 = e["hedef"]
		if float(e["bekle"]) > 0.0:
			e["bekle"] = float(e["bekle"]) - delta
			d["yuru"] = false
			if float(e["bekle"]) <= 0.0:                 # sıradaki durak: bir masanın yanı ya da kulübe
				if hd.distance_to(e["ev"] as Vector2) < 0.1 and not masalar.is_empty():
					var m: Vector2 = masalar[randi() % masalar.size()]
					e["hedef"] = m + Vector2(randf_range(-0.5, 0.5), 0.9)
				else:
					e["hedef"] = e["ev"]
		else:
			var dv: Vector2 = hd - p
			if dv.length() < 0.1:
				e["bekle"] = randf_range(1.5, 4.0)
			else:
				p += dv.normalized() * minf(dv.length(), 1.1 * delta)
				e["p"] = p
				d["yuru"] = true
				n.rotation.y = lerp_angle(n.rotation.y, atan2(-dv.x, -dv.y), clampf(delta * 8.0, 0.0, 1.0))
		n.position = Vector3(p.x, TR.at(p.x, p.y), p.y)
		KR.poz(d, "tepsi", _zaman, 0.4)


# ---------- kutu yardımcıları ----------
func _kutu_b(st: SurfaceTool, o: Vector3, b: Basis, c: Vector3, s: Vector3, col: Color) -> void:
	var h: Vector3 = s * 0.5
	var ax: Vector3 = b.x * h.x
	var ay: Vector3 = b.y * h.y
	var az: Vector3 = b.z * h.z
	if ax.cross(ay).dot(az) < 0.0:
		az = -az                                         # sol elli taban gelirse yüz sırası bozulmasın
	_kutu_genel(st, o + b * c, ax, ay, az, col)


func _kutu(st: SurfaceTool, c: Vector3, s: Vector3, col: Color) -> void:
	var h: Vector3 = s * 0.5
	_kutu_genel(st, c, Vector3(h.x, 0, 0), Vector3(0, h.y, 0), Vector3(0, 0, h.z), col)


# ax, ay, az sağ elli olmalı (ax x ay = az yönünde).
func _kutu_genel(st: SurfaceTool, c: Vector3, ax: Vector3, ay: Vector3, az: Vector3, col: Color) -> void:
	var yuz: Array = [[ax, ay, az], [-ax, ay, -az], [az, ay, -ax], [-az, ay, ax], [ay, -az, -ax], [-ay, az, -ax]]   # r = n x u
	st.set_color(col)
	for f in yuz:
		var n: Vector3 = f[0]
		var u: Vector3 = f[1]
		var r: Vector3 = f[2]
		var m: Vector3 = c + n
		st.set_normal(n.normalized())
		var p0: Vector3 = m - u - r
		var p1: Vector3 = m - u + r
		var p2: Vector3 = m + u + r
		var p3: Vector3 = m + u - r
		for v in [p0, p1, p2, p0, p2, p3]:                # dışarıdan saat yönü (Godot ön yüz)
			st.add_vertex(v)


# Asma yaprağı örtüsü: dünya koordinatında hücresel yaprak kümeleri, aralar oyuk (ışık sızar, benekli gölge).
const YAPRAK: String = """shader_type spatial;
render_mode cull_disabled;
varying vec3 wp;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
vec2 h22(vec2 p) {
	return fract(sin(vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)))) * 43758.5453);
}
void fragment() {
	vec2 q = wp.xz * 3.2;
	vec2 i = floor(q);
	float d = 9.0;
	float id = 0.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 g = vec2(float(x), float(y));
			vec2 o = h22(i + g);
			float dd = length(g + o - fract(q));
			if (dd < d) { d = dd; id = o.x; }
		}
	}
	float kume = sin(wp.x * 0.9 + sin(wp.z * 1.3)) * 0.5 + 0.5;
	float r = mix(0.36, 0.5, kume);
	if (d > r || h22(i + vec2(7.0)).y < 0.18) discard;
	vec3 c = mix(vec3(0.2, 0.38, 0.12), vec3(0.42, 0.55, 0.18), id);
	c *= 0.8 + 0.3 * (1.0 - d / r);
	ALBEDO = c;
	ROUGHNESS = 0.7;
	SPECULAR = 0.3;
	BACKLIGHT = vec3(0.35, 0.5, 0.15);
}
"""
