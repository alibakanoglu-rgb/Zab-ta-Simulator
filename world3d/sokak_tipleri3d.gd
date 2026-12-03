extends Node3D
# v191 D6 İnsan tipleri paketi 2 (sokak): tools/karakter_fabrikasi.py ile üretilen 10 yeni model sokakta, saate göre.
#  Yürüyenler (kaldırım boyunca 10-25 m'lik açık hatlarla dolaşır):
#   çöpçü 06-11 (turuncu yelek, süpürge; yavaş), kapıcı 07-10 (ekmek poşeti), hamal 08-18 (sırtta semer + koli),
#   kurye 11-23 (sırtta kırmızı kutu, aceleci), bozacı 20-01 ("Boozaaa!" seslenişi baloncukla),
#   rehber + 5 turist 09-17 (sarı bayraklı rehberin peşinde küme).
#  Duranlar (kaldırımda bina önü, yola dönük):
#   midyeci 18-02 (tepsi), kestaneci 10-22 (kömür közlü araba + duman), ayakkabı boyacısı 09-18 (yerde oturur),
#   sokak müzisyeni 12-22 (bağlama, önünde açık kılıf).
#  E ile her birine özel menü (satın al, bahşiş, ruhsat/denetim, sohbet). Oyuncunun 75 m çevresinde en fazla 7 kişi.
# KAPATMA: ENABLED = false.

const ENABLED: bool = true
const PX: float = 8.0
const KR = preload("res://world3d/karakter3d.gd")
const TR = preload("res://world3d/terrain3d.gd")
const VM = preload("res://world3d/vehicle_mesh.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const WALK_Y: float = 0.15
const NB: Array = [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]
const R_DOGUS_MIN: float = 30.0
const R_DOGUS_MAX: float = 60.0
const R_SIL: float = 90.0
const AZAMI: int = 7
# ad, model, saat başı, saat sonu (24+ = gece yarısından sonra), yürür mü, hız m/s, ağırlık
const TIPLER: Array = [
	["copcu", "copcu", 6.0, 11.0, true, 0.45, 2],
	["kapici", "kapici", 7.0, 10.0, true, 0.8, 1],
	["hamal", "hamal", 8.0, 18.0, true, 0.85, 2],
	["kurye", "kurye", 11.0, 23.0, true, 1.5, 2],
	["bozaci", "bozaci", 20.0, 25.0, true, 0.7, 2],
	["rehber", "rehber", 9.0, 17.0, true, 0.75, 1],
	["midyeci", "midyeci", 18.0, 26.0, false, 0.0, 2],
	["kestaneci", "kestaneci", 10.0, 22.0, false, 0.0, 2],
	["boyaci", "boyaci", 9.0, 18.0, false, 0.0, 1],
	["muzisyen", "muzisyen", 12.0, 22.0, false, 0.0, 1],
]
const TURIST: Array = ["yaya_turist_1", "yaya_turist_2", "turist"]
# v201 D6b: semt ağırlığı — tip başına semt adı parçası → çarpan ("_" = diğer semtler). Hamal yalnız ticaret/liman
# semtlerinde, rehber yalnız turistik merkezde, midyeci kıyıda; müzisyen İstiklal/Galata/Kadıköy'de sık.
# KAPATMA: SEMT_AGIRLIK_ON = false → eski düz ağırlıklar (her tip her semtte).
const SEMT_AGIRLIK_ON: bool = true
const SEMT_AGIRLIK: Dictionary = {
	"hamal": {"Eminönü": 3.0, "Sirkeci": 2.5, "Aksaray": 2.0, "Karaköy": 1.5, "Kadıköy Çarşı": 1.0, "_": 0.0},
	"rehber": {"Sultanahmet": 3.0, "Karaköy-Galata": 2.0, "Eminönü": 1.5, "Beyazıt": 1.5, "İstiklal": 1.5, "Süleymaniye": 1.0, "Fener-Balat": 0.8, "_": 0.0},
	"midyeci": {"Kumkapı": 2.5, "Eminönü": 2.0, "Karaköy": 2.0, "Kadıköy": 2.0, "Beşiktaş": 2.0, "Taksim": 1.5, "İstiklal": 1.5, "Üsküdar": 1.5, "Moda": 1.5, "Samatya": 1.5, "Haliç": 1.0, "Fener-Balat": 1.0, "_": 0.25},
	"boyaci": {"Eminönü": 2.0, "Sirkeci": 2.0, "Beyazıt": 1.5, "Karaköy": 1.5, "Taksim": 1.5, "Kadıköy Çarşı": 1.5, "Mecidiyeköy": 1.2, "_": 0.6},
	"muzisyen": {"İstiklal": 3.0, "Karaköy-Galata": 2.5, "Kadıköy": 2.0, "Moda": 1.5, "Cihangir": 1.5, "Taksim": 1.5, "Sultanahmet": 1.0, "_": 0.4},
	"kestaneci": {"Eminönü": 2.0, "Beyazıt": 1.5, "Taksim": 2.0, "İstiklal": 2.0, "Sirkeci": 1.5, "_": 0.8},
	"kapici": {"Cihangir": 2.0, "Moda": 2.0, "Yeldeğirmeni": 1.5, "Süleymaniye": 1.5, "Samatya": 1.5, "Fener-Balat": 1.2, "Bahariye": 1.5, "Eminönü": 0.3, "Sirkeci": 0.3, "_": 1.0},
	"bozaci": {"Süleymaniye": 2.0, "Fener-Balat": 2.0, "Samatya": 1.5, "Çapa": 1.5, "Edirnekapı": 1.5, "Üsküdar": 1.5, "Yeldeğirmeni": 1.5, "Zincirlikuyu": 0.3, "Mecidiyeköy": 0.4, "_": 1.0},
}
const COPCU_TOZ: bool = true                 # v212: çöpçünün süpürge tozu (false → toz yok)
const BOZA_SES: Array = ["Boozaaa!", "Ekşi, tatlı bozaaa!", "Leblebisi de vaaar!"]
const SOZ: Dictionary = {
	"copcu": ["\"Sabah beşten beri buradayım evladım. Sokak temiz, ama yarım saat sonra yine aynı.\"",
		"\"Bayram sonrası gel de gör. Şu kaldırımdan iki çuval çekirdek kabuğu çıktı.\""],
	"kapici": ["\"Dördüncü kattaki yine iki ekmek istedi, sonra 'bir tane demiştim' diyecek.\"",
		"\"Yönetici aidatı artırdı, bana kalan yine aynı. Sen bir şey diyemez misin?\""],
	"hamal": ["\"Abi şu yük doksan kilo. Mahmutpaşa'dan Sirkeci'ye. Yol ver, yeter.\"",
		"\"Kamyonet giremiyor, forklift sığmıyor. Kala kala bu sırt kaldı.\""],
	"kurye": ["\"Abi on iki dakika kaldı, uygulama 'gecikiyor' diye kırmızı yanıyor. Sonra konuşalım!\"",
		"\"Üçüncü kat, asansör yok, zil çalışmıyor. Müşteri 'kapıya bırakın' yazmış ama kapı numarası yok.\""],
	"bozaci": ["\"Babamdan kaldı bu güğüm. Kırk yıldır aynı sokaklar, aynı ses. Bir bardak?\""],
	"rehber": ["\"And here, ladies and gentlemen, a real Turkish municipal officer! Smile please!\" Turistler fotoğrafını çekti.",
		"\"Grup Sultanahmet'e gidecekti, biri dondurmacıya takıldı. Yarım saattir şov izliyorlar.\""],
	"midyeci": ["\"Limon bol, midye taze. Sabah Tuzla'dan geldi abi, yemin ederim.\""],
	"kestaneci": ["\"Kestane Bursa'dan, kömür Zonguldak'tan, ben Kastamonu'dan. Bu arabada Türkiye haritası var.\""],
	"boyaci": ["\"Ayakkabıdan adam tanırım evladım. Seninki devriye ayakkabısı: tozlu ama dürüst.\""],
	"muzisyen": ["\"İstek alıyorum ama yabancı pop yok, baştan söyleyeyim. Türkü olur, arabesk olur.\""],
}

const AD: Dictionary = {"copcu": "Çöpçü Hüseyin Abi", "kapici": "Kapıcı Remzi Efendi", "hamal": "Hamal (sırtta 90 kilo)",
	"kurye": "Kurye (acelesi var)", "bozaci": "Bozacı", "rehber": "Turist rehberi + grup", "midyeci": "Midyeci",
	"kestaneci": "Kestaneci", "boyaci": "Ayakkabı boyacısı", "muzisyen": "Sokak müzisyeni"}

var w = null                                 # world3d.gd
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _kisiler: Array = []                     # {tip, d, p, hedef, hiz, yuru, bekle, kip, yon, ek: Array[Node], balon, grup: Array}
var _tick: float = 0.0
var _t: float = 0.0
var _bozuk: Dictionary = {}
var _mat: StandardMaterial3D
var _kor_mat: StandardMaterial3D
var _semt: String = ""
var _semt_t: float = 0.0


func setup(world) -> void:
	w = world
	if not ENABLED:
		return
	_rng.seed = 191
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.8
	_kor_mat = StandardMaterial3D.new()
	_kor_mat.albedo_color = Color(1.0, 0.45, 0.12)
	_kor_mat.emission_enabled = true
	_kor_mat.emission = Color(1.0, 0.4, 0.1)
	_kor_mat.emission_energy_multiplier = 2.5


# --- zemin yardımcıları ---
func _tt(pm: Vector2) -> int:
	return Game.tile_type(pm * PX)


func _yurunur(pm: Vector2) -> bool:
	var k: int = _tt(pm)
	return k == 1 or k == 2 or k == 5 or k == 7 or k == 8


func _zemin(pm: Vector2) -> float:
	return TR.at(pm.x, pm.y) + (0.0 if _tt(pm) == 5 else WALK_Y)


func _hat_acik(a: Vector2, b: Vector2) -> bool:
	var n: int = maxi(1, int(a.distance_to(b) / 1.5))
	for i in range(n + 1):
		if not _yurunur(a.lerp(b, float(i) / float(n))):
			return false
	return true


func _saatte(tip: Array) -> bool:
	var h: float = Game.hour()
	var a: float = float(tip[2])
	var b: float = float(tip[3])
	return (h >= a and h < b) or (h + 24.0 >= a and h + 24.0 < b)


# Kaldırım noktası: oyuncudan r0-r1 uzakta, yürünür. dur=true ise bina dibinde (komşu karo bina), yola dönük yön de döner.
func _nokta_bul(me: Vector2, dur: bool) -> Dictionary:
	for _i in range(24):
		var a: float = _rng.randf() * TAU
		var r: float = _rng.randf_range(R_DOGUS_MIN, R_DOGUS_MAX)
		var q: Vector2 = me + Vector2(cos(a), sin(a)) * r
		var tx: int = int(floor(q.x / 6.0))
		var ty: int = int(floor(q.y / 6.0))
		var c: Vector2 = Vector2(float(tx) * 6.0 + 3.0, float(ty) * 6.0 + 3.0)
		if not dur:
			if _yurunur(q):
				return {"p": q, "yon": Vector2(cos(a), sin(a))}
			continue
		var t: int = int(w.city.t_at(tx, ty))
		if t != 1 and t != 5:
			continue
		for s in 4:
			var nv: Vector2i = NB[s]
			if int(w.city.t_at(tx + nv.x, ty + nv.y)) != 3:
				continue
			var n: Vector2 = Vector2(nv)
			var p: Vector2 = c + n * 2.35 + Vector2(-n.y, n.x) * _rng.randf_range(-1.5, 1.5)
			if not _yurunur(p) and _tt(p) != 5:
				continue
			if _cok_yakin(p):
				continue
			return {"p": p, "yon": -n}
	return {}


func _cok_yakin(p: Vector2) -> bool:
	for k in _kisiler:
		if (k["p"] as Vector2).distance_to(p) < 8.0:
			return true
	return false


func _model(ad: String) -> Dictionary:
	if _bozuk.has(ad):
		return {}
	var n: Node3D = KR.yukle(ad)
	if n == null:
		_bozuk[ad] = true
		return {}
	add_child(n)
	return KR.hazirla(n)


# --- döngü ---
func _process(delta: float) -> void:
	if not ENABLED or w == null or w.main == null or w.city == null or Game.paused:
		return
	_t += delta
	var ic: bool = w.mekan != null and bool(w.mekan.inside)
	visible = not ic
	if ic:
		return
	var me: Vector2 = w.main.player.position / PX
	_tick -= delta
	if _tick <= 0.0:
		_tick = 2.0
		_temizle(me)
		_dogur(me)
	for k in _kisiler:
		_adim(k, delta, me)


func _temizle(me: Vector2) -> void:
	for i in range(_kisiler.size() - 1, -1, -1):
		var k: Dictionary = _kisiler[i]
		var uzak: bool = (k["p"] as Vector2).distance_to(me) > R_SIL
		var mesai: bool = _saatte(k["tipv"])
		if uzak or (not mesai and (k["p"] as Vector2).distance_to(me) > 35.0):
			_sil(k)
			_kisiler.remove_at(i)


func _sil(k: Dictionary) -> void:
	var n: Node3D = k["d"]["n"]
	if is_instance_valid(n):
		n.queue_free()
	for e in k["ek"]:
		if is_instance_valid(e):
			(e as Node).queue_free()
	for g in k["grup"]:
		var gn: Node3D = (g as Dictionary)["d"]["n"]
		if is_instance_valid(gn):
			gn.queue_free()


func _dogur(me: Vector2) -> void:
	if _kisiler.size() >= AZAMI:
		return
	var var_olan: Dictionary = {}
	for k in _kisiler:
		var_olan[String(k["tip"])] = true
	var adaylar: Array = []
	var agirlik: Array = []
	var top: float = 0.0
	_semt_guncelle(me)
	for tip in TIPLER:
		var ta: Array = tip
		if var_olan.has(String(ta[0])) or not _saatte(ta) or _bozuk.has(String(ta[1])):
			continue
		var wk: float = float(ta[6]) * _semt_k(String(ta[0]))
		if wk <= 0.0:
			continue
		adaylar.append(ta)
		agirlik.append(wk)
		top += wk
	if adaylar.is_empty() or top <= 0.0:
		return
	var r: float = _rng.randf() * top
	var sec: Array = adaylar[adaylar.size() - 1]
	for i in adaylar.size():
		r -= float(agirlik[i])
		if r < 0.0:
			sec = adaylar[i]
			break
	var yuru: bool = bool(sec[4])
	var nk: Dictionary = _nokta_bul(me, not yuru)
	if nk.is_empty():
		return
	var d: Dictionary = _model(String(sec[1]))
	if d.is_empty():
		return
	var k: Dictionary = {"tip": String(sec[0]), "tipv": sec, "d": d, "p": nk["p"], "hedef": nk["p"], "hiz": float(sec[5]),
		"yuru": yuru, "bekle": _rng.randf_range(0.0, 3.0), "yon": nk["yon"], "ek": [], "balon": null, "grup": [], "seed": _rng.randf() * 10.0}
	_kisiler.append(k)
	_ekler(k)


# v201 D6b: oyuncunun bulunduğu semt (500 m içindeki en yakın semtli mekândan; 10 s'de bir).
func _semt_guncelle(me: Vector2) -> void:
	_semt_t -= 2.0
	if _semt_t > 0.0:
		return
	_semt_t = 10.0
	var v: Dictionary = Game.nearest_venue(me * PX, 500.0 * PX, _semtli)
	_semt = String(v.get("z", "")) if not v.is_empty() else ""


func _semtli(x: Dictionary) -> bool:
	var z: String = String(x.get("z", ""))
	return z != "" and z != "Scooter ağı"


func _semt_k(tip: String) -> float:
	if not SEMT_AGIRLIK_ON or not SEMT_AGIRLIK.has(tip):
		return 1.0
	if Game.region != "istanbul" and Game.region != "yarimada":
		return 1.0                                   # Antalya/Bodrum/Adana: semt tablosu yok, eski ağırlık
	var tb: Dictionary = SEMT_AGIRLIK[tip]
	if _semt == "":
		return float(tb.get("_", 1.0))
	for k in tb.keys():
		if String(k) != "_" and _semt.contains(String(k)):
			return float(tb[k])
	return float(tb.get("_", 1.0))


# Tipe özel çevre eşyası: kestane arabası, boyacı sandığı önü, müzisyen kılıfı, bozacı balonu, turist grubu.
func _ekler(k: Dictionary) -> void:
	var p: Vector2 = k["p"]
	var yon: Vector2 = k["yon"]
	var y: float = _zemin(p)
	match String(k["tip"]):
		"kestaneci":
			var st: SurfaceTool = SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			var c: Vector2 = p + yon * 0.75
			VM.box(st, Vector3(c.x, y + 0.45, c.y), Vector3(0.9, 0.5, 0.6), Color(0.55, 0.15, 0.1))
			VM.box(st, Vector3(c.x, y + 0.72, c.y), Vector3(0.95, 0.05, 0.65), Color(0.25, 0.25, 0.27))
			for sx in [-0.38, 0.38]:
				VM.box(st, Vector3(c.x + float(sx), y + 0.12, c.y), Vector3(0.05, 0.24, 0.24), Color(0.1, 0.1, 0.1))
			VM.box(st, Vector3(c.x + 0.25, y + 1.3, c.y), Vector3(0.08, 1.1, 0.08), Color(0.3, 0.3, 0.32))   # baca
			var mi: MeshInstance3D = MeshInstance3D.new()
			mi.mesh = st.commit()
			mi.material_override = _mat
			add_child(mi)
			k["ek"].append(mi)
			var kor: MeshInstance3D = MeshInstance3D.new()
			var bm: BoxMesh = BoxMesh.new()
			bm.size = Vector3(0.7, 0.03, 0.45)
			kor.mesh = bm
			kor.material_override = _kor_mat
			kor.position = Vector3(c.x, y + 0.76, c.y)
			add_child(kor)
			k["ek"].append(kor)
			var duman: CPUParticles3D = CPUParticles3D.new()
			duman.amount = 14
			duman.lifetime = 2.6
			duman.direction = Vector3.UP
			duman.spread = 12.0
			duman.initial_velocity_min = 0.4
			duman.initial_velocity_max = 0.7
			duman.gravity = Vector3(0.15, 0.1, 0.0)
			duman.scale_amount_min = 0.5
			duman.scale_amount_max = 1.2
			var gr: Gradient = Gradient.new()
			gr.set_color(0, Color(0.75, 0.75, 0.75, 0.35))
			gr.set_color(1, Color(0.8, 0.8, 0.8, 0.0))
			duman.color_ramp = gr
			var qm: QuadMesh = QuadMesh.new()
			qm.size = Vector2(0.35, 0.35)
			var dm: StandardMaterial3D = StandardMaterial3D.new()
			dm.vertex_color_use_as_albedo = true
			dm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			dm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			dm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
			qm.material = dm
			duman.mesh = qm
			duman.position = Vector3(c.x + 0.25, y + 1.9, c.y)
			add_child(duman)
			k["ek"].append(duman)
			_yazi(k, "KESTANE", Vector3(c.x, y + 0.6, c.y) + Vector3(yon.x, 0.0, yon.y) * 0.31, yon, Color(1.0, 0.9, 0.5))
		"boyaci":
			var st2: SurfaceTool = SurfaceTool.new()
			st2.begin(Mesh.PRIMITIVE_TRIANGLES)
			var c2: Vector2 = p + yon * 0.75
			VM.box(st2, Vector3(c2.x, y + 0.2, c2.y), Vector3(0.45, 0.4, 0.35), Color(0.55, 0.3, 0.15))
			VM.box(st2, Vector3(c2.x, y + 0.42, c2.y), Vector3(0.48, 0.04, 0.38), Color(0.8, 0.65, 0.25))
			VM.box(st2, Vector3(c2.x, y + 0.5, c2.y), Vector3(0.12, 0.12, 0.25), Color(0.45, 0.25, 0.12))   # ayak koyma
			var mi2: MeshInstance3D = MeshInstance3D.new()
			mi2.mesh = st2.commit()
			mi2.material_override = _mat
			add_child(mi2)
			k["ek"].append(mi2)
		"muzisyen":
			var st3: SurfaceTool = SurfaceTool.new()
			st3.begin(Mesh.PRIMITIVE_TRIANGLES)
			var c3: Vector2 = p + yon * 0.8
			VM.box(st3, Vector3(c3.x, y + 0.04, c3.y), Vector3(0.9, 0.08, 0.32), Color(0.12, 0.12, 0.12))
			VM.box(st3, Vector3(c3.x, y + 0.085, c3.y), Vector3(0.82, 0.01, 0.26), Color(0.55, 0.12, 0.18))
			for i in range(5):
				VM.box(st3, Vector3(c3.x - 0.25 + 0.12 * float(i), y + 0.1, c3.y + 0.03 * float(i % 2)), Vector3(0.07, 0.01, 0.04), Color(0.7, 0.85, 0.6))
			var mi3: MeshInstance3D = MeshInstance3D.new()
			mi3.mesh = st3.commit()
			mi3.material_override = _mat
			add_child(mi3)
			k["ek"].append(mi3)
		"copcu":
			if COPCU_TOZ:
				# v212 D-GRAFİK: süpürgenin ucundan kalkan toz (modele bağlı; dünya uzayında kalır, iz bırakır)
				var toz: CPUParticles3D = CPUParticles3D.new()
				toz.amount = 18
				toz.lifetime = 1.6
				toz.local_coords = false
				toz.direction = Vector3(0.0, 0.4, 1.0)
				toz.spread = 55.0
				toz.initial_velocity_min = 0.15
				toz.initial_velocity_max = 0.45
				toz.gravity = Vector3(0.0, 0.05, 0.0)
				toz.damping_min = 0.3
				toz.damping_max = 0.6
				toz.scale_amount_min = 0.6
				toz.scale_amount_max = 1.5
				var tg: Gradient = Gradient.new()
				tg.set_color(0, Color(0.72, 0.66, 0.55, 0.32))
				tg.set_color(1, Color(0.75, 0.7, 0.6, 0.0))
				toz.color_ramp = tg
				var tq: QuadMesh = QuadMesh.new()
				tq.size = Vector2(0.3, 0.3)
				var tm: StandardMaterial3D = StandardMaterial3D.new()
				tm.vertex_color_use_as_albedo = true
				tm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				tm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				tm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
				tq.material = tm
				toz.mesh = tq
				toz.position = Vector3(0.25, 0.08, -0.55)
				toz.emitting = false
				var dn: Node3D = k["d"]["n"]
				dn.add_child(toz)
				k["toz"] = toz
		"bozaci":
			var lb: Label3D = Label3D.new()
			lb.font = FONT
			lb.font_size = 48
			lb.pixel_size = 0.006
			lb.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			lb.modulate = Color(1.0, 0.95, 0.7)
			lb.outline_size = 8
			lb.visible = false
			lb.text = String(BOZA_SES[0])
			add_child(lb)
			k["balon"] = lb
			k["ek"].append(lb)
		"rehber":
			for i in range(5):
				var gd: Dictionary = _model(String(TURIST[i % TURIST.size()]))
				if gd.is_empty():
					break
				var off: Vector2 = Vector2(_rng.randf_range(-0.9, 0.9), _rng.randf_range(1.2, 3.2))
				k["grup"].append({"d": gd, "p": p + off, "off": off, "seed": _rng.randf() * 10.0})


func _yazi(k: Dictionary, s: String, pos: Vector3, yon: Vector2, col: Color) -> void:
	var lb: Label3D = Label3D.new()
	lb.text = s
	lb.font = FONT
	lb.font_size = 36
	lb.pixel_size = 0.005
	lb.modulate = col
	lb.position = pos
	lb.rotation.y = atan2(yon.x, yon.y)
	lb.visibility_range_end = 40.0
	add_child(lb)
	k["ek"].append(lb)


func _yeni_hedef(k: Dictionary) -> void:
	var p: Vector2 = k["p"]
	var yon: Vector2 = k["yon"]
	for _i in range(10):
		var dirs: Array = [yon, yon, Vector2(-yon.y, yon.x), Vector2(yon.y, -yon.x), -yon]
		var dv: Vector2 = (dirs[_rng.randi() % dirs.size()] as Vector2).rotated(_rng.randf_range(-0.25, 0.25))
		var q: Vector2 = p + dv * _rng.randf_range(10.0, 25.0)
		if _yurunur(q) and _hat_acik(p, q):
			k["hedef"] = q
			k["yon"] = dv.normalized()
			return
	k["yon"] = -yon
	k["bekle"] = 2.0


func _adim(k: Dictionary, delta: float, me: Vector2) -> void:
	var d: Dictionary = k["d"]
	var n: Node3D = d["n"]
	var p: Vector2 = k["p"]
	var tip: String = String(k["tip"])
	var kip: String = "dur"
	var konus: bool = p.distance_to(me) < 2.2
	if bool(k["yuru"]):
		if konus:
			var dm: Vector2 = me - p
			n.rotation.y = atan2(-dm.x, -dm.y)
		elif float(k["bekle"]) > 0.0:
			k["bekle"] = float(k["bekle"]) - delta
		else:
			var dv: Vector2 = (k["hedef"] as Vector2) - p
			if dv.length() < 0.3:
				k["bekle"] = _rng.randf_range(1.0, 6.0) if tip != "kurye" else 0.3
				_yeni_hedef(k)
			else:
				p += dv.normalized() * minf(dv.length(), float(k["hiz"]) * delta)
				k["p"] = p
				n.rotation.y = atan2(-dv.x, -dv.y)
				kip = "yuru"
	else:
		var yon: Vector2 = k["yon"]
		if konus:
			yon = (me - p).normalized()
		n.rotation.y = atan2(-yon.x, -yon.y)
		match tip:
			"midyeci":
				kip = "tepsi"
			"boyaci":
				kip = "otur"
			"muzisyen", "kestaneci":
				kip = "sat"
	n.position = Vector3(p.x, _zemin(p), p.y)
	if k.has("toz"):
		var tz: CPUParticles3D = k["toz"]
		if is_instance_valid(tz):
			tz.emitting = kip == "yuru"
	KR.poz(d, kip, _t, float(k["seed"]))
	if k["balon"] != null:
		var lb: Label3D = k["balon"]
		var ph: float = fposmod(_t + float(k["seed"]), 9.0)
		lb.visible = ph < 2.2
		if ph < delta * 1.5:
			lb.text = String(BOZA_SES[_rng.randi() % BOZA_SES.size()])
		lb.position = Vector3(p.x, _zemin(p) + 2.3, p.y)
	for g in k["grup"]:
		var gd: Dictionary = g
		var gn: Node3D = gd["d"]["n"]
		var yv: Vector2 = k["yon"]
		var off: Vector2 = gd["off"]
		var hd: Vector2 = p - yv * off.y + Vector2(-yv.y, yv.x) * off.x
		var gp: Vector2 = gd["p"]
		var dv2: Vector2 = hd - gp
		var gk: String = "dur"
		if dv2.length() > 0.25:
			gp += dv2.normalized() * minf(dv2.length(), 0.95 * delta)
			gd["p"] = gp
			gn.rotation.y = atan2(-dv2.x, -dv2.y)
			gk = "yuru"
		else:
			var dr: Vector2 = p - gp
			if dr.length() > 0.01:
				gn.rotation.y = atan2(-dr.x, -dr.y)
		gn.position = Vector3(gp.x, _zemin(gp), gp.y)
		KR.poz(gd["d"], gk, _t, float(gd["seed"]))


# --- E / HUD ---
func _yakin() -> Dictionary:
	if not ENABLED or w == null or w.main == null or bool(w.main.car.driving):
		return {}
	if w.mekan != null and bool(w.mekan.inside):
		return {}
	var me: Vector2 = w.main.player.position / PX
	var en: Dictionary = {}
	var bd: float = 2.0
	for k in _kisiler:
		var dd: float = (k["p"] as Vector2).distance_to(me)
		if dd < bd:
			bd = dd
			en = k
	return en


func hud_prompt() -> Dictionary:
	var k: Dictionary = _yakin()
	if k.is_empty():
		return {}
	return {"prompt": String(AD.get(String(k["tip"]), "")), "prompt_sub": "E: konuş", "prompt_key": "E"}


func key_e() -> bool:
	var k: Dictionary = _yakin()
	if k.is_empty():
		return false
	var tip: String = String(k["tip"])
	var ops: Array = [{"t": "Sohbet et", "cb": _sohbet.bind(tip)}]
	match tip:
		"bozaci":
			ops.push_front({"t": "Bir bardak boza al (25 TL, +6 enerji)", "cb": _al.bind(25, 6, "Tarçınlı, leblebili boza. İlk yudumda çocukluğun geldi aklına.")})
		"midyeci":
			ops.push_front({"t": "Beş midye al (50 TL, +5 enerji)", "cb": _al.bind(50, 5, "Limonu sıktın, midyeyi kabukla kaşık gibi yedin. Beşte duramazsın ama duracaksın.")})
			ops.append({"t": "Denetim: soğuk zincir ve ruhsat", "cb": _denetim.bind(tip, k)})
		"kestaneci":
			ops.push_front({"t": "Bir külah kestane al (60 TL, +5 enerji)", "cb": _al.bind(60, 5, "Sıcak külah eline yapıştı. Üçü yanık, biri çiğ, gerisi mükemmel.")})
			ops.append({"t": "Denetim: seyyar satıcı ruhsatı", "cb": _denetim.bind(tip, k)})
		"boyaci":
			ops.push_front({"t": "Ayakkabılarını boyat (40 TL)", "cb": _boyat})
		"muzisyen":
			ops.push_front({"t": "Kılıfa bahşiş bırak (20 TL, Vicdan +1)", "cb": _bahsis})
			ops.append({"t": "Denetim: amfi ses seviyesi izni", "cb": _denetim.bind(tip, k)})
		"rehber":
			ops.push_front({"t": "Turistlere yol tarif et (Vicdan +1)", "cb": _turist})
			ops.append({"t": "Denetim: rehber kokartı", "cb": _denetim.bind(tip, k)})
	w.main.menu.open(String(AD.get(tip, tip)), ops)
	return true


func _sohbet(tip: String) -> void:
	Game.advance_minutes(4)
	var l: Array = SOZ.get(tip, ["\"Kolay gelsin.\""])
	Game.toast.emit(String(l[_rng.randi() % l.size()]))


func _al(fiyat: int, enerji: int, txt: String) -> void:
	if Game.money < fiyat:
		Game.toast.emit("Cebinde %d TL yok. Satıcı \"Sonra verirsin\" dedi ama sen almadın; zabıta borçlanmaz." % fiyat)
		return
	Game.money -= fiyat
	Game.energy = mini(100, Game.energy + enerji)
	Game.advance_minutes(5)
	Game.stats_changed.emit()
	Game.toast.emit("%s (−%d TL, +%d enerji)" % [txt, fiyat, enerji])


func _boyat() -> void:
	if Game.money < 40:
		Game.toast.emit("Cebinde 40 TL yok. Boyacı: \"Ayakkabın ağlıyor ama neyse.\"")
		return
	Game.money -= 40
	Game.advance_minutes(10)
	Game.flags["ayakkabi_boyali"] = Game.day
	Game.stats_changed.emit()
	Game.toast.emit("Fırça, krem, bez, tükürük yok (söz verdi). Ayakkabıların ayna gibi; kendini gördün. Bugün amir bile fark eder. (−40 TL)")


func _bahsis() -> void:
	if Game.money < 20:
		Game.toast.emit("Cebinde bozuk yok. Başınla tempo tuttun; o da sayılır.")
		return
	Game.money -= 20
	Game.vicdan += 1
	Game.stats_changed.emit()
	Game.toast.emit("Kılıfa yirmi lira bıraktın. Müzisyen bir türküye geçti, iki teyze eşlik etti. (Vicdan +1)")


func _turist() -> void:
	Game.advance_minutes(6)
	if int(Game.flags.get("turist_yardim", -1)) == Game.day:
		Game.toast.emit("Aynı grup yine kaybolmuş. Bu sefer elinle Sultanahmet'i gösterdin, gittiler.")
		return
	Game.flags["turist_yardim"] = Game.day
	Game.vicdan += 1
	Game.stats_changed.emit()
	Game.toast.emit("\"Hagia Sophia? Straight, then left, then ask again.\" Turistler teşekkür etti, biri seninle selfie çekti. (Vicdan +1)")


func _denetim(tip: String, k: Dictionary) -> void:
	Game.advance_minutes(6)
	Game.stat("denetim")
	var anahtar: String = "sokak_den_%s_%d" % [tip, Game.day]
	if Game.flags.has(anahtar):
		Game.toast.emit("Bugün zaten denetledin. Seni görünce belgeleri kendiliğinden uzattı.")
		return
	Game.flags[anahtar] = true
	var ruhsatli: bool = fposmod(float(k["seed"]) * 7.3, 1.0) > 0.4
	if ruhsatli:
		var iyi: Dictionary = {"midyeci": "Buz kutusu soğuk, termometre 4 derece, ruhsat laminasyonlu. \"Abi biz işimizi biliyoruz.\"",
			"kestaneci": "Seyyar satıcı belgesi cebinde, köşesi kömür lekeli ama geçerli.",
			"muzisyen": "İzin belgesi var; amfi ses sınırının altında. \"Saat 22'de susarım abi, söz.\"",
			"rehber": "Kokart boynunda, kimliği geçerli. Turistler denetimi de fotoğrafladı."}
		Game.toast.emit(String(iyi.get(tip, "Belgeler tamam.")))
		return
	Game.stat("ceza")
	Game.amir += 1
	Game.esnaf -= 1
	Game.stats_changed.emit()
	var kot: Dictionary = {"midyeci": "Buz eriyik, midyeler ılık. Tutanak tuttun, tepsi imha. Midyeci \"Sabah taze idi abi!\" diye söylendi. (Amir +1)",
		"kestaneci": "Ruhsat 2021'de bitmiş. Tutanak tuttun; kestaneci sana bir külah uzattı, almadın. (Amir +1)",
		"muzisyen": "İzin yok, amfi sonuna kadar açık. Tutanak tuttun; şarkının ortasında kesmek kalbini kırdı. (Amir +1)",
		"rehber": "Kokart yok: \"Ben rehber değilim, arkadaşlarım bunlar.\" On iki arkadaş, hepsi aynı şapkalı. Tutanak. (Amir +1)"}
	Game.toast.emit(String(kot.get(tip, "Tutanak tuttun. (Amir +1)")))
