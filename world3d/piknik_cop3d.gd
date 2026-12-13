extends Node3D
# v251 D-GRAFİK kalanı (mangal3d.gd devamı): Piknik sonrası park çöpü + taşan çöp kutusu + sabah çöpçüsü.
#  * Cumartesi/Pazar 19.00'dan sonra, piknik yapılan park karolarında (mangal3d ile AYNI seçim formülü, aynı gün)
#    piknikten kalanlar: sararmış örtü izi, köz külü, bağlanmış/yırtık poşetler, pet şişe, karton tabak, ayran
#    kabı, yaz aylarında karpuz kabuğu. Yanında ağzına kadar dolu, kapağı kalkık yeşil belediye çöp kutusu,
#    dibine yığılmış torbalar. Pazar 15.00'ten sonra kutular piknik sürerken de taşmaya başlar.
#  * Ertesi sabah (Pazar/Pazartesi) 06.00-10.30: her alan, kendi saatinde (06.50-09.50) temizlenir; temizlenmeden
#    önceki ~35 dk çöpçü el arabasıyla başında, eğilmiş topluyor. Gündüz ve sabah alanlarda martılar gagalıyor.
#  * E: kendin topla (Vicdan +1, Enerji −5), Temizlik İşleri'ne bildir (Amir +1; sabah ekip erken gelir),
#    martılara bırak; çöpçü oradaysa yardım et (Vicdan +1, Enerji −4) ya da sohbet.
# KAPATMA: ENABLED = false.

const ENABLED: bool = true
const PX: float = 8.0
const PARK_T: int = 4
const AZAMI_ALAN: int = 6
const TR3 = preload("res://world3d/terrain3d.gd")
const VM = preload("res://world3d/vehicle_mesh.gd")
const KR = preload("res://world3d/karakter3d.gd")
const AR = preload("res://world3d/agac_ruzgar3d.gd")

const AKSAM_BASLIK: String = "Piknik bitmiş, geriye kalanlar kalmış: örtünün sarı izi, köz külü, ağzı bağlanmış iki poşet, rüzgârda yuvarlanan pet şişe. Hemen yandaki çöp kutusu çoktan pes etmiş; kapağı göğe bakıyor."
const SABAH_BASLIK: String = "Dünkü pikniğin artıkları sabah çiğiyle ıslanmış. Martılar poşetin birini çoktan açmış, karton tabaklar çimenin her yerinde."
const COPCU_BASLIK: String = "Turuncu yelekli çöpçü abi el arabasını çimenin kenarına çekmiş, eğilip tek tek topluyor. Arabanın yanında yarısı dolu dev bir çuval."
const TOPLA: Array = [
	"Poşeti açtın, şişeleri, tabakları, peçeteleri tek tek topladın. Bankta oturan amca izledi, sonra kalkıp yardım etti: \"Bizim zamanımızda pikniğe gidenin çöpü cebinde dönerdi.\" (Vicdan +1, Enerji −5)",
	"Yarım saat eğil kalk. Bir çocuk koşup gelip elindeki gofret kâğıdını da poşete attı, babası utanıp kendi çöplerini topladı. Zincirleme iyilik! (Vicdan +1, Enerji −5)",
]
const BILDIR: String = "Beyaz Hat'ı aradın: \"Park temizliği için bir ekip yönlendiriyoruz efendim.\" Arkadan biri telsizle konuşuyor: \"Pazartesi sabahı ilk iş orası.\" Fotoğrafı da attın; belediye grubuna düştü. (Amir +1)"
const MARTI: Array = [
	"Martılara bıraktın. Beş dakika içinde poşet açıldı, köfte artığı paylaşıldı, bir karton tabak Haliç yönüne uçtu. Doğa kendi temizliğini yapıyor; yalnız biraz dağınık.",
	"\"Martılar halleder\" dedin. Martılardan biri sana dönüp baktı, sonra pet şişeyi gagasıyla senin ayağının dibine yuvarladı. Mesaj alındı.",
]
const KUTU: Array = [
	"Kutunun üstünde belediye etiketi: \"Boşaltma: Pzt-Çrş-Cuma\". Pazar akşamı kutu değil, anıt. Biri kapağın üstüne karpuzun yarısını dengede bırakmış.",
	"Kutunun yanında tabela: \"Parkımızı temiz tutalım.\" Tabelanın dibinde dört torba. Herkes kendi payına tabelaya uymuş; tabelanın hemen yanına bırakarak.",
]
const COPCU_SOHBET: Array = [
	"\"Pazartesi sabahı burası savaş alanı evladım. Ama bak, kimi aile çöpünü torbalayıp bağlamış, Allah razı olsun. Kimi de mangalın külünü çimene dökmüş, çim yanmış.\"",
	"\"Martılardan önce gelmek lazım. Martı açarsa torbayı, yarım saatlik iş iki saat olur. Bugün martılar erkenci.\"",
	"\"Bayram sabahı daha beter. Ama ben severim burayı; sabah yedide park benim, kuşlar, çay ocağının dumanı...\"",
]
const YARDIM: String = "Bir çuval da sen tuttun. Çöpçü abi gülümsedi: \"Zabıtanın çöp topladığını ilk kez görüyorum, fotoğraf çekeyim de müdüre göstereyim.\" İş yarı sürede bitti. (Vicdan +1, Enerji −4)"

var w = null
var _mat: StandardMaterial3D = null
var _marti_mesh: ArrayMesh = null
var _root: Node3D = null
var _anah: String = ""
var _t: float = 0.0
var _an: float = 0.0
var _kisiler: Array = []      # [d, kip, sd]
var _martilar: Array = []     # [Node3D, Vector3 taban, sd, yön]
var _alanlar: Array = []      # {p: Vector2, id: String, copcu: bool, kirli: bool}
var _ref_gun: int = -1


func setup(wd) -> void:
	w = wd
	if not ENABLED:
		set_process(false)
		return
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.9
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	VM.box(st, Vector3(0.0, 0.16, 0.0), Vector3(0.14, 0.13, 0.36), Color(0.96, 0.96, 0.95))          # gövde
	VM.box(st, Vector3(0.0, 0.27, -0.17), Vector3(0.1, 0.1, 0.11), Color(0.97, 0.97, 0.97))          # baş
	VM.box(st, Vector3(0.0, 0.26, -0.25), Vector3(0.03, 0.03, 0.08), Color(0.95, 0.78, 0.15))        # gaga
	VM.box(st, Vector3(0.0, 0.19, 0.06), Vector3(0.18, 0.05, 0.3), Color(0.62, 0.65, 0.7))           # kanat
	VM.box(st, Vector3(0.0, 0.2, 0.22), Vector3(0.12, 0.03, 0.1), Color(0.12, 0.12, 0.13))           # kuyruk ucu
	VM.box(st, Vector3(0.04, 0.05, 0.0), Vector3(0.015, 0.1, 0.015), Color(0.9, 0.7, 0.4))
	VM.box(st, Vector3(-0.04, 0.05, 0.0), Vector3(0.015, 0.1, 0.015), Color(0.9, 0.7, 0.4))
	_marti_mesh = st.commit()


static func _hash(x: int, y: int) -> float:
	# city3d.gd / mangal3d.gd _hash ile aynı formül
	var v: float = sin(float(x) * 127.1 + float(y) * 311.7) * 43758.5453
	return v - floor(v)


static func _mevsim_k() -> float:
	var ay: int = AR.takvim_ayi()
	if ay >= 6 and ay <= 8:
		return 1.0
	if ay == 12 or ay <= 2:
		return 0.35
	return 0.7


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.get("inside"))


func _tip(tx: int, ty: int) -> int:
	return Game.tile_type(Vector2(float(tx) * 6.0 + 3.0, float(ty) * 6.0 + 3.0) * PX)


func _process(delta: float) -> void:
	if w == null or w.main == null:
		return
	_an += delta
	for k in _kisiler:
		KR.poz(k[0], String(k[1]), _an, float(k[2]))
	for m in _martilar:
		var n: Node3D = m[0]
		if not is_instance_valid(n):
			continue
		var sd: float = float(m[2])
		var gag: float = pow(maxf(0.0, sin(_an * 2.7 + sd)), 6.0)
		var zip: float = maxf(0.0, sin(_an * 0.9 + sd * 3.1))
		zip = pow(zip, 30.0) * 0.18
		n.position = (m[1] as Vector3) + Vector3(0.0, zip, 0.0)
		n.rotation.x = -0.6 * gag
		n.rotation.y = float(m[3]) + 0.5 * sin(_an * 0.31 + sd)
	_t -= delta
	if _t > 0.0:
		return
	_t = 1.0
	var ic: bool = _icerde()
	if _root != null and is_instance_valid(_root):
		_root.visible = not ic
	var pm: Vector2 = w.main.player.position / PX
	var h: float = Game.hour()
	var anah: String = "%d|%d|%s|%d|%d" % [Game.day, int(h * 6.0), String(Game.region), int(floor(pm.x / 60.0)), int(floor(pm.y / 60.0))]
	if anah != _anah:
		_anah = anah
		_kur(pm, h)


func _temizle() -> void:
	_kisiler.clear()
	_martilar.clear()
	_alanlar.clear()
	if _root != null and is_instance_valid(_root):
		_root.queue_free()
	_root = null


# hangi günün pikniği, hangi evre: [ref_gun, ref_hafta_gunu, evre] ; evre: "" | "dolu" | "aksam" | "sabah"
func _evre(h: float) -> Array:
	var wd: int = Game.weekday()
	if wd >= 5 and h >= 19.0:
		return [Game.day, wd, "aksam"]
	if wd == 6 and h >= 15.0:
		return [Game.day, wd, "dolu"]
	if (wd == 6 or wd == 0) and h >= 6.0 and h < 10.5:
		return [Game.day - 1, (wd + 6) % 7, "sabah"]
	return [-1, -1, ""]


func _kur(pm: Vector2, h: float) -> void:
	_temizle()
	var ev: Array = _evre(h)
	var evre: String = String(ev[2])
	if evre == "":
		return
	var gun: int = int(ev[0])
	_ref_gun = gun
	var oran: float = (0.35 if int(ev[1]) == 6 else 0.22) * _mevsim_k()
	var r: int = 14
	var ctx: int = int(floor(pm.x / 6.0))
	var cty: int = int(floor(pm.y / 6.0))
	var aday: Array = []
	for ty in range(cty - r, cty + r + 1):
		for tx in range(ctx - r, ctx + r + 1):
			# mangal3d._piknikler ile aynı seçim: o gün o karoda piknik vardı
			if _hash(tx, ty) <= 0.3 and _hash(tx + gun * 13, ty - gun * 7) < oran:
				if _tip(tx, ty) != PARK_T:
					continue
				if _tip(tx + 1, ty) != PARK_T or _tip(tx - 1, ty) != PARK_T or _tip(tx, ty + 1) != PARK_T or _tip(tx, ty - 1) != PARK_T:
					continue
				var c: Vector2 = Vector2(float(tx) * 6.0 + 3.0, float(ty) * 6.0 + 3.0)
				aday.append([c.distance_to(pm), c, tx, ty])
	if aday.is_empty():
		return
	aday.sort_custom(func(a, b) -> bool: return float(a[0]) < float(b[0]))
	_root = Node3D.new()
	_root.name = "PiknikCop"
	add_child(_root)
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var secilen: Array = []
	for e in aday:
		if secilen.size() >= AZAMI_ALAN:
			break
		var c: Vector2 = e[1]
		var uzak: bool = true
		for s in secilen:
			if (s as Vector2).distance_to(c) < 14.0:
				uzak = false
		if not uzak:
			continue
		secilen.append(c)
		var tx: int = int(e[2])
		var ty: int = int(e[3])
		var hm: int = tx * 31 + ty * 17 + gun
		var id: String = "pcop_%d_%d_%d" % [tx, ty, gun]
		_alan_kur(st, c, hm, id, evre, h)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 95.0
	_root.add_child(mi)


func _alan_kur(st: SurfaceTool, c: Vector2, hm: int, id: String, evre: String, h: float) -> void:
	var dr: bool = hm % 2 == 0
	var ox: Vector3 = Vector3(1, 0, 0) if dr else Vector3(0, 0, 1)
	var oz: Vector3 = Vector3(0, 0, 1) if dr else Vector3(1, 0, 0)
	var y0: float = TR3.at(c.x, c.y)
	var o: Vector3 = Vector3(c.x, y0, c.y)
	var temiz: bool = int(Game.flags.get("piknikcop_" + id, -1)) == _ref_gun
	var bildirildi: bool = int(Game.flags.get("piknikcop_bildir", -99)) == _ref_gun
	var tc: float = (6.3 if bildirildi else 6.8) + _hash(hm, 91) * 3.0
	var copcu: bool = false
	if evre == "sabah":
		if h >= tc:
			temiz = true
		elif h >= tc - 0.6 and not temiz:
			copcu = true
	# taşan çöp kutusu: alanın kenarında (temizlenince boşalmış, düzgün kutu)
	var kp: Vector3 = o + ox * 3.4 + oz * 1.6
	kp.y = TR3.at(kp.x, kp.z)
	_kutu(st, kp, ox, oz, not temiz, hm)
	if evre == "dolu":
		return
	if temiz:
		# temizlenmiş: yalnız örtü izi ve köz yanığı kalır
		_iz(st, o, ox, oz, hm, true)
		_alanlar.append({"p": c, "id": id, "copcu": false, "kirli": false})
		return
	_iz(st, o, ox, oz, hm, false)
	_cop(st, o, ox, oz, hm)
	_alanlar.append({"p": c, "id": id, "copcu": copcu, "kirli": true})
	# martılar: gün ışığında
	if h >= 6.2 and h < 20.3:
		var n: int = 1 + absi(hm) % 3
		for i in n:
			var a: float = _hash(hm + i * 7, 13) * TAU
			var rr: float = 0.6 + _hash(hm, i + 3) * 1.3
			var mp: Vector3 = o + Vector3(cos(a) * rr, 0.0, sin(a) * rr)
			mp.y = TR3.at(mp.x, mp.z)
			_marti(mp, a + PI, float(i) * 1.7 + _hash(hm, i) * 5.0)
	if copcu:
		var cp: Vector3 = o - ox * 1.3 + oz * 0.9
		cp.y = TR3.at(cp.x, cp.z)
		_kisi("copcu", Vector2(cp.x, cp.z), Vector2(ox.x, ox.z), "izgara", float(absi(hm) % 7))
		# el arabası (yeşil belediye arabası) + dev çuval
		var ap: Vector3 = cp - oz * 0.9
		VM.box(st, ap + Vector3(0.0, 0.5, 0.0), Vector3(0.62, 0.72, 0.62), Color(0.18, 0.42, 0.24))
		VM.box(st, ap + Vector3(0.0, 0.88, 0.0), Vector3(0.66, 0.05, 0.66), Color(0.14, 0.33, 0.19))
		VM.box(st, ap + Vector3(0.0, 0.14, 0.0) + ox * 0.22, Vector3(0.06, 0.26, 0.26), Color(0.08, 0.08, 0.08))
		VM.box(st, ap + Vector3(0.0, 0.14, 0.0) - ox * 0.22, Vector3(0.06, 0.26, 0.26), Color(0.08, 0.08, 0.08))
		var sp: Vector3 = cp + ox * 0.7 - oz * 0.3
		VM.box(st, sp + Vector3(0.0, 0.33, 0.0), Vector3(0.55, 0.66, 0.5), Color(0.1, 0.1, 0.11))
		VM.box(st, sp + Vector3(0.0, 0.71, 0.0), Vector3(0.18, 0.12, 0.16), Color(0.1, 0.1, 0.11))
		# yere bırakılmış süpürge
		VM.box(st, cp - ox * 0.6 + Vector3(0.0, 0.03, 0.0), (ox * 1.3 + oz * 0.04).abs() + Vector3(0.0, 0.04, 0.0), Color(0.55, 0.4, 0.22))


func _iz(st: SurfaceTool, o: Vector3, ox: Vector3, oz: Vector3, hm: int, solgun: bool) -> void:
	# örtü altında sararmış ezik çim + mangal yerinde köz yanığı
	var k: float = 0.6 if solgun else 1.0
	var cim: Color = Color(0.55, 0.55, 0.28).lerp(Color(0.35, 0.45, 0.22), 1.0 - k)
	VM.box(st, o + Vector3(0.0, 0.012, 0.0), (ox * 2.3 + oz * 1.6).abs() + Vector3(0.0, 0.01, 0.0), cim)
	var mp: Vector3 = o + ox * 2.0 - oz * 0.3
	VM.box(st, mp + Vector3(0.0, 0.014, 0.0), (ox * 0.8 + oz * 0.55).abs() + Vector3(0.0, 0.01, 0.0), Color(0.12, 0.11, 0.1))
	if not solgun:
		# dökülmüş kül + birkaç kömür parçası
		VM.box(st, mp + Vector3(0.0, 0.03, 0.0), (ox * 0.5 + oz * 0.35).abs() + Vector3(0.0, 0.03, 0.0), Color(0.55, 0.54, 0.52))
		for i in 4:
			var q: Vector3 = mp + ox * (_hash(hm, i * 5) - 0.5) * 0.7 + oz * (_hash(hm + 3, i) - 0.5) * 0.5
			VM.box(st, q + Vector3(0.0, 0.05, 0.0), Vector3(0.06, 0.04, 0.05), Color(0.05, 0.05, 0.05))


func _cop(st: SurfaceTool, o: Vector3, ox: Vector3, oz: Vector3, hm: int) -> void:
	# poşetler (ağzı bağlı siyah/beyaz market poşeti; biri yırtık)
	var poset: Array = [Color(0.08, 0.08, 0.09), Color(0.92, 0.92, 0.9), Color(0.25, 0.4, 0.75)]
	for i in 2 + absi(hm) % 2:
		var q: Vector3 = o + ox * (-0.9 + float(i) * 0.6) + oz * (0.5 - 0.3 * float(i % 2))
		var col: Color = poset[(absi(hm) + i) % poset.size()]
		VM.box(st, q + Vector3(0.0, 0.16, 0.0), Vector3(0.34, 0.3, 0.3), col)
		VM.box(st, q + Vector3(0.0, 0.34, 0.0), Vector3(0.08, 0.08, 0.06), col)       # bağlı ağız
	# dağılmış küçük çöpler
	var ayar: int = 7 + absi(hm) % 5
	var yaz: bool = AR.takvim_ayi() >= 6 and AR.takvim_ayi() <= 9
	for i in ayar:
		var a: float = _hash(hm + i * 11, 7) * TAU
		var rr: float = 0.4 + _hash(hm - i * 3, 17) * 2.6
		var q: Vector3 = o + Vector3(cos(a) * rr * 1.2, 0.0, sin(a) * rr)
		q.y = TR3.at(q.x, q.z)
		var tur: int = (absi(hm) + i * 3) % 6
		var yon: Vector3 = Vector3(cos(a * 2.0), 0.0, sin(a * 2.0))
		match tur:
			0:   # pet şişe yatık
				VM.box(st, q + Vector3(0.0, 0.045, 0.0), (yon * 0.26).abs() + Vector3(0.07, 0.07, 0.07), Color(0.75, 0.88, 0.95))
			1:   # karton tabak
				VM.box(st, q + Vector3(0.0, 0.015, 0.0), Vector3(0.22, 0.012, 0.22), Color(0.97, 0.96, 0.92))
			2:   # ayran kabı
				VM.box(st, q + Vector3(0.0, 0.05, 0.0), Vector3(0.08, 0.1, 0.08), Color(0.95, 0.95, 0.97))
				VM.box(st, q + Vector3(0.0, 0.1, 0.0), Vector3(0.085, 0.01, 0.085), Color(0.2, 0.45, 0.85))
			3:   # peçete / kâğıt
				VM.box(st, q + Vector3(0.0, 0.01, 0.0), Vector3(0.14, 0.008, 0.11), Color(0.98, 0.98, 0.98))
			4:   # kola kutusu / karpuz kabuğu (yazın)
				if yaz:
					VM.box(st, q + Vector3(0.0, 0.05, 0.0), Vector3(0.3, 0.09, 0.12), Color(0.2, 0.5, 0.2))
					VM.box(st, q + Vector3(0.0, 0.1, 0.0), Vector3(0.26, 0.02, 0.09), Color(0.85, 0.25, 0.25))
				else:
					VM.box(st, q + Vector3(0.0, 0.035, 0.0), (yon * 0.12).abs() + Vector3(0.065, 0.065, 0.065), Color(0.8, 0.1, 0.12))
			_:   # çekirdek kabuğu öbeği
				VM.box(st, q + Vector3(0.0, 0.01, 0.0), Vector3(0.3, 0.012, 0.24), Color(0.25, 0.22, 0.18))


func _kutu(st: SurfaceTool, p: Vector3, _ox: Vector3, oz: Vector3, tasik: bool, hm: int) -> void:
	# yeşil belediye çöp kutusu (direkli), taşıyorsa üstü tepeleme + dibinde torbalar
	VM.box(st, p + Vector3(0.0, 0.5, 0.0), Vector3(0.06, 1.0, 0.06), Color(0.2, 0.22, 0.22))
	VM.box(st, p + Vector3(0.0, 0.62, 0.0) + oz * 0.12, Vector3(0.46, 0.62, 0.46), Color(0.16, 0.38, 0.22))
	VM.box(st, p + Vector3(0.0, 0.6, 0.0) + oz * 0.36, Vector3(0.3, 0.12, 0.02), Color(0.95, 0.95, 0.9))     # etiket
	if not tasik:
		VM.box(st, p + Vector3(0.0, 0.94, 0.0) + oz * 0.12, Vector3(0.48, 0.03, 0.48), Color(0.12, 0.3, 0.17))
		return
	# kapak kalkık (dik duruyor), üstte tepeleme torba
	VM.box(st, p + Vector3(0.0, 1.17, 0.0) - oz * 0.1, Vector3(0.48, 0.48, 0.03), Color(0.12, 0.3, 0.17))
	VM.box(st, p + Vector3(0.0, 1.02, 0.0) + oz * 0.12, Vector3(0.42, 0.2, 0.42), Color(0.08, 0.08, 0.09))
	VM.box(st, p + Vector3(0.0, 1.15, 0.0) + oz * 0.16, Vector3(0.26, 0.14, 0.26), Color(0.92, 0.92, 0.9))
	for i in 3 + absi(hm) % 3:
		var a: float = float(i) * 1.3 + _hash(hm, i) * 0.8
		var q: Vector3 = p + oz * 0.12 + Vector3(cos(a), 0.0, sin(a)) * 0.55
		var col: Color = Color(0.08, 0.08, 0.09) if i % 2 == 0 else Color(0.9, 0.9, 0.88)
		var s: float = 0.32 + _hash(hm + i, 5) * 0.14
		VM.box(st, q + Vector3(0.0, s * 0.45, 0.0), Vector3(s, s * 0.9, s * 0.9), col)


func _marti(p: Vector3, yon: float, sd: float) -> void:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = _marti_mesh
	mi.material_override = _mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 60.0
	mi.position = p
	mi.rotation.y = yon
	_root.add_child(mi)
	_martilar.append([mi, p, sd, yon])


func _kisi(ad: String, p: Vector2, bak: Vector2, kip: String, sd: float) -> void:
	var nd: Node3D = KR.yukle(ad)
	if nd == null:
		return
	_root.add_child(nd)
	var d: Dictionary = KR.hazirla(nd)
	if d.get("sk") == null:
		nd.queue_free()
		return
	nd.position = Vector3(p.x, TR3.at(p.x, p.y), p.y)
	var b: Vector2 = bak.normalized()
	nd.rotation.y = atan2(-b.x, -b.y)
	_kisiler.append([d, kip, sd])


# ---------- etkileşim ----------
func _yakin() -> Dictionary:
	if not ENABLED or w == null or w.main == null or bool(w.main.car.driving) or _icerde():
		return {}
	var pm: Vector2 = w.main.player.position / PX
	for e in _alanlar:
		if bool(e["kirli"]) and (e["p"] as Vector2).distance_to(pm) < 4.2:
			return e
	return {}


func hud_prompt() -> Dictionary:
	var y: Dictionary = _yakin()
	if y.is_empty():
		return {}
	if bool(y["copcu"]):
		return {"prompt": "Çöpçü abi piknik artıklarını topluyor", "prompt_sub": "E: yardım et · sohbet", "prompt_key": "E"}
	return {"prompt": "Piknikten kalan çöpler, taşan çöp kutusu", "prompt_sub": "E: topla · Temizlik İşleri'ne bildir · martılara bırak", "prompt_key": "E"}


func key_e() -> bool:
	var y: Dictionary = _yakin()
	if y.is_empty():
		return false
	var id: String = String(y["id"])
	if bool(y["copcu"]):
		var ops: Array = [
			{"t": "Bir çuval da sen tut", "cb": func() -> void: _yardim(id)},
			{"t": "Sohbet et", "cb": _sohbet},
		]
		w.main.menu.open(COPCU_BASLIK, ops)
		return true
	var ops2: Array = [
		{"t": "Kendin topla", "cb": func() -> void: _topla(id)},
		{"t": "Çöp kutusuna bak", "cb": _kutu_bak},
		{"t": "Martılara bırak", "cb": _martiya},
	]
	if int(Game.flags.get("piknikcop_bildir", -99)) != _ref_gun:
		ops2.insert(1, {"t": "Temizlik İşleri'ne bildir (Beyaz Hat)", "cb": _bildir})
	var sabah: bool = Game.hour() < 12.0
	w.main.menu.open(SABAH_BASLIK if sabah else AKSAM_BASLIK, ops2)
	return true


func _enerji(n: int) -> void:
	Game.energy = clampi(int(Game.energy) + n, 0, 100)
	Game.stats_changed.emit()


func _yenile() -> void:
	_anah = ""
	_t = 0.0


func _topla(id: String) -> void:
	Game.flags["piknikcop_" + id] = _ref_gun
	Game.advance_minutes(12)
	_enerji(-5)
	Game.apply_fx({"vicdan": 1})
	Game.toast.emit(String(TOPLA[Game.day % TOPLA.size()]))
	_yenile()


func _bildir() -> void:
	Game.flags["piknikcop_bildir"] = _ref_gun
	Game.advance_minutes(3)
	Game.apply_fx({"amir": 1})
	Game.toast.emit(BILDIR)
	_yenile()


func _martiya() -> void:
	Game.advance_minutes(1)
	Game.toast.emit(String(MARTI[Game.day % MARTI.size()]))


func _kutu_bak() -> void:
	Game.toast.emit(String(KUTU[Game.day % KUTU.size()]))


func _sohbet() -> void:
	Game.advance_minutes(3)
	Game.toast.emit(String(COPCU_SOHBET[Game.day % COPCU_SOHBET.size()]))


func _yardim(id: String) -> void:
	Game.flags["piknikcop_" + id] = _ref_gun
	Game.advance_minutes(8)
	_enerji(-4)
	Game.apply_fx({"vicdan": 1})
	Game.toast.emit(YARDIM)
	_yenile()
