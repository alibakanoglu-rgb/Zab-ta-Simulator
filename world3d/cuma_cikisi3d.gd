extends Node3D
# v248 D10b kalan "Cuma öğle avlu kalabalığı" (detay defteri §3 haftalık ritim — nötr ortam): Cuma öğlesi cami önü.
#  * Cuma 12.30-14.00, adında "Cami" geçen mekânların önündeki meydan/sokak karolarında (cami gövdesinden 4-12 karo,
#    camiye en yakın açık karo = avlu kapısı tarafı): 12.30-13.00 gelen gruplar, 13.00-13.35 vakit (önü sakin, yalnız
#    satıcılar bekler), 13.35-14.00 çıkış kalabalığı (sohbet eden gruplar, el sıkışanlar).
#  * Kapı önünde üç seyyar tezgâh: süzme bal-peynir, takke-tespih-misvak, "3 çift çorap 100 ₺".
#  * E (tezgâhların yanında): göz yum (Esnaf +1) / kaldırımı açmalarını söyle (Amir +1) / tutanak (Amir +2, Esnaf −1,
#    Vicdan −1); kalabalıkta "ayakkabısını bulamayan amcaya yardım" (Vicdan +1). Cami başına günde bir.
#  * Mizah yalnız satıcılar, park ve ayakkabı karmaşası üzerine; ibadetin kendisi konu edilmez.
# v270 D10b devamı: (1) "Park durumuna bak"taki çift sıra park artık görünür: camiye en yakın caddede kaldırım şeridinde
#  4 araç, onların yanında ikinci sırada 2 araç (dörtlüleri yanıp söner, ön camda "5 dk" kâğıdı); ikinci sıra şeridi
#  kapatır, trafik arkada birikir (v265 ek_engel). 12.30-14.00 arası durur. (2) Çıkışta kalabalık kapıdan gerçekten çıkıyor:
#  13.35'ten itibaren birer ikişer kapıdan çıkan cemaat ayakkabısını giyip kaldırım boyunca iki yana dağılıyor.
# v276 D10b devamı (PARK_E): ikinci sıradaki araçların yanında E: ön cama uyarı kâğıdı (sarı kâğıt görünür, Amir +1),
#  tutanak (Amir +2, Vicdan −1; sahipler koşup araçları çeker, şerit açılır), çıkışta kalabalığa seslen ("Gri sedan
#  kimin?" → sahipler gelir, şerit açılır, Amir +1, Vicdan +1). Cami başına günde bir; sonra "park durumuna bak".
# KAPATMA: ENABLED = false → Cuma cami önü eskisi gibi. Yalnız park: PARK_ON = false; yalnız dağılma: DAGIL_ON = false;
#  yalnız park etkileşimi: PARK_E = false.

const ENABLED: bool = true
const KR = preload("res://world3d/karakter3d.gd")
const SEM = preload("res://world3d/semsiye_ek3d.gd")   # v281
const VM = preload("res://world3d/vehicle_mesh.gd")
const TR3 = preload("res://world3d/terrain3d.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const PX: float = 8.0
const PARK_ON: bool = true
const DAGIL_ON: bool = true
const SES_ON: bool = true                      # v342 ortam uğultusu (sfx/kalabalik.wav)
const PARK_E: bool = true
const PARK_UYARI: Array = [
	"İkinci sıradaki iki aracın ön camına sarı uyarı kâğıdı sıkıştırdın: \"Çift sıra park. Bir dahakine tutanak.\" Kâğıt, \"5 dk\" yazan kâğıdın yanına yerleşti; şimdi camda iki kâğıt birbiriyle tartışıyor. (Amir +1)",
	"Uyarı kâğıdını sileceğin altına koydun. Kaldırımdaki bir amca onayladı: \"Doğru yaptın evladım. Benimki değil ama doğru yaptın.\" (Amir +1)",
]
const PARK_TUTANAK: String = "Plakaları yazdın, tutanak tuttun: çift sıra park, şerit işgali. Kalabalıktan iki kişi koşarak çıktı: \"Beş dakikalığına bırakmıştık!\" Beş dakika kırk dakika olmuş. Araçlar çekildi, şerit açıldı; arkadaki minibüs sana selektör yaptı. (Amir +2, Vicdan −1)"
const PARK_ANONS: String = "Kalabalığa seslendin: \"Gri sedanla beyaz sedan kimin? Şerit kapalı!\" Önce kimse duymadı; sonra biri \"Hah, bizimki!\" deyip anahtarı cebinde aradı, öteki ayakkabısını yarım giymiş koştu. Araçlar çekildi, trafik aktı. Tutanaksız, gürültüsüz. (Amir +1, Vicdan +1)"
const PARK_BAK: String = "İkinci sıra bugün halledildi. Kaldırım kenarındaki araçlar duruyor, ama en azından şerit açık; minibüs şoförü geçerken sana selam verdi."
const RENKLER: Array = [Color(0.92, 0.92, 0.9), Color(0.08, 0.08, 0.09), Color(0.55, 0.56, 0.58), Color(0.15, 0.22, 0.4),
	Color(0.5, 0.1, 0.1), Color(0.75, 0.72, 0.65), Color(0.2, 0.3, 0.25)]
const YAKIN_M: float = 110.0
const ERKEK: Array = ["yaya_amca_1", "yaya_amca_2", "yaya_amca_3", "yaya_genc_1", "yaya_esnaf_1", "yaya_esnaf_2", "kapici", "ogrenci"]
const TEZGAH: Array = [
	["SÜZME BAL · KÖY PEYNİRİ", Color(0.85, 0.6, 0.15)],
	["TAKKE · TESPİH · MİSVAK", Color(0.25, 0.45, 0.3)],
	["3 ÇİFT ÇORAP 100 ₺", Color(0.3, 0.35, 0.6)],
]
const GOZ_YUM: Array = [
	"\"Bugün Cuma, yarım saat sonra toplarlar\" dedin. Balcı bir kavanozun kapağını açıp kaşık uzattı: \"Tadına bak abi, arı bizzat kendisi getirdi.\" Bakmadın; görevdesin. (Esnaf +1)",
	"Göz yumdun. Çorapçı arkandan seslendi: \"Abi senin numaran kaç? 42 mi? Al şunu, hediye.\" Almadın. Çorapçı yine de cebine sıkıştırmaya çalıştı. (Esnaf +1)",
]
const UYAR: Array = [
	"\"Arkadaşlar kaldırımı açın, yaşlılar geçemiyor!\" Tezgâhlar yarım metre geri çekildi. Takkeci: \"Abi yarım metre yetti mi?\" Yetti. (Amir +1)",
	"Uyardın. Balcı tezgâhı duvara yasladı, peynirci bir kasayı yere indirdi; geçiş açıldı. Çıkan kalabalık sana dua ederek geçti. (Amir +1)",
]
const TUTANAK: String = "Tutanak tuttun: izinsiz satış, kaldırım işgali. Çorapçı tezgâhını iki dakikada katladı, çoraplar çantaya, kendisi köşeye. Haftaya aynı yerde olacağını ikiniz de biliyorsunuz. (Amir +2, Esnaf −1, Vicdan −1)"
const AYAKKABI: Array = [
	"Bir amca kapının önünde ayakkabısını arıyor: \"Siyahtı, 43 numara, bağcıklı.\" Kapıda kırk tane siyah, 43 numara, bağcıklı ayakkabı var. Birlikte aradınız; sonunda ayakkabı amcanın elindeki poşetten çıktı. (Vicdan +1)",
	"\"Evladım benim terlik buradaydı!\" Terlik bulundu, ama teki. Diğer teki üç kişi sonra, başka bir amcanın ayağında, o da kendi teki sanıyormuş. Barışarak ayrıldılar. (Vicdan +1)",
]
const PARK: String = "Cami önünde ikinci, hatta üçüncü sıra park: dörtlüler yanıyor, ön camlarda \"5 dk\" kâğıdı. Sokağın ortasından tek şerit kalmış; bir minibüs şoförü camdan sana bakıyor: \"Bir şey yapmayacak mısın?\""

var w = null
var _root: Node3D = null
var _camiler: Array = []                     # [venue, kapı noktası (m), camiye yön (birim)]
var _key: String = ""
var _aktif: String = ""
var _kisiler: Array = []                     # [d, kip, sd]
var _tezgah_p: Vector2 = Vector2(1e9, 1e9)
var _kalab_p: Vector2 = Vector2(1e9, 1e9)
var _cami: Dictionary = {}
var _t: float = 0.0
var _an: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _dortlu: Array = []                      # MeshInstance3D (yanıp söner)
var _dagilan: Array = []                     # {d, n, p, v, yol}
var _dagil_t: float = 0.0
var _kapi: Vector2 = Vector2.ZERO
var _yon: Vector2 = Vector2.ZERO
var _sedan: ArrayMesh = null
var _park_yer: Array = []                    # v276 ikinci sıra araç noktaları (m)
var _faz_k: String = ""


func setup(world) -> void:
	w = world
	if not ENABLED:
		set_process(false)
		return
	_rng.seed = 5051


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.inside)


func _listele() -> void:
	var k: String = "%s|%d" % [Game.region, Game.venues.size()]
	if k == _key:
		return
	_key = k
	_camiler.clear()
	for v in Game.venues:
		var n: String = String(v.get("n", ""))
		if not n.contains("Cami"):
			continue
		var pv: Vector2 = Game.venue_pos(v)
		var tc: Vector2i = Vector2i(int(pv.x / 48.0), int(pv.y / 48.0))
		var en: float = 1e9
		var kapi: Vector2 = Vector2.ZERO
		for dy in range(-12, 13):
			for dx in range(-12, 13):
				var dd: float = Vector2(float(dx), float(dy)).length()
				if dd < 4.0 or dd > 12.0:
					continue
				var tp: Vector2 = Vector2(float(tc.x + dx) + 0.5, float(tc.y + dy) + 0.5) * 48.0
				var tt: int = Game.tile_type(tp)
				if tt != 2 and tt != 1:
					continue
				if dd < en:
					en = dd
					kapi = tp / PX
		if en > 100.0:
			continue
		var yon: Vector2 = (pv / PX - kapi).normalized()
		_camiler.append([v, kapi, yon])


func _faz() -> String:
	if Game.weekday() != 4:
		return ""
	var h: float = Game.hour()
	if h >= 12.5 and h < 13.0:
		return "gelis"
	if h >= 13.0 and h < 13.58:
		return "vakit"
	if h >= 13.58 and h < 14.0:
		return "cikis"
	return ""


func _process(delta: float) -> void:
	if w == null or w.main == null:
		return
	_an += delta
	for k in _kisiler:
		KR.poz(k[0], String(k[1]), _an, float(k[2]))
	var yan_sonuk: bool = fmod(_an, 0.9) < 0.45
	for dm in _dortlu:
		if is_instance_valid(dm):
			(dm as MeshInstance3D).visible = yan_sonuk
	_dagil_adim(delta)
	_t -= delta
	if _t > 0.0:
		return
	_t = 1.0
	var faz: String = _faz()
	if faz == "" or _icerde():
		if _aktif != "":
			_temizle()
		return
	_listele()
	var pm: Vector2 = w.main.player.position / PX
	var en: float = YAKIN_M
	var sec: Array = []
	for c in _camiler:
		var d: float = (c[1] as Vector2).distance_to(pm)
		if d < en:
			en = d
			sec = c
	if sec.is_empty():
		if _aktif != "":
			_temizle()
		return
	var anahtar: String = "%d|%s|%d" % [int((sec[0] as Dictionary).get("id", 0)), faz, Game.day]
	if anahtar != _aktif:
		_temizle()
		_aktif = anahtar
		_kur(sec, faz)


func _temizle() -> void:
	if _root != null and is_instance_valid(_root):
		_root.queue_free()
	_root = null
	_kisiler.clear()
	_dortlu.clear()
	_dagilan.clear()
	_park_yer.clear()
	_engel("cuma_park", [])
	_aktif = ""
	_tezgah_p = Vector2(1e9, 1e9)
	_kalab_p = Vector2(1e9, 1e9)


func _kur(c: Array, faz: String) -> void:
	_root = Node3D.new()
	_root.name = "CumaCikisi"
	add_child(_root)
	_cami = c[0]
	var kapi: Vector2 = c[1]
	var yon: Vector2 = c[2]
	var yan: Vector2 = Vector2(-yon.y, yon.x)
	var rr: RandomNumberGenerator = RandomNumberGenerator.new()
	rr.seed = int(_cami.get("id", 0)) * 911 + Game.day
	_kapi = kapi
	_yon = yon
	_faz_k = faz
	_dagil_t = 0.0
	if PARK_ON:
		_park_kur(kapi)
	# tezgâhlar: kapının iki yanında, kalabalığın kenarında
	var tp0: Vector2 = kapi - yon * 2.5 + yan * 3.2
	_tezgah_p = tp0
	for i in TEZGAH.size():
		var tp: Vector2 = tp0 + yan * (float(i) * 1.6) - yon * float(i % 2) * 0.3
		_tezgah(tp, yon, TEZGAH[i])
		_kisi(String(ERKEK[(i * 3 + Game.day) % ERKEK.size()]), tp + yon * 0.8, -yon, "sat" if faz != "vakit" else "dur", float(i) * 1.4)
	# kalabalık
	var adet: int = {"gelis": 6, "vakit": 1, "cikis": 11}[faz]
	_kalab_p = kapi - yon * 2.0
	for i in adet:
		var g: int = i / 3
		var merkez: Vector2 = kapi - yon * (1.5 + float(g) * 1.6) + yan * (float(g % 3) - 1.0) * 2.4
		var a: float = TAU * float(i % 3) / 3.0 + rr.randf() * 0.6
		var p: Vector2 = merkez + Vector2(cos(a), sin(a)) * 0.62
		var bak: Vector2 = (merkez - p).normalized()
		var kip: String = "konus" if rr.randf() < 0.55 else "dur"
		if faz == "gelis" and i % 3 == 0:
			bak = yon
			kip = "dur"
		if faz == "cikis" and i % 5 == 4:
			kip = "selam"
		_kisi(String(ERKEK[(i + int(_cami.get("id", 0))) % ERKEK.size()]), p, bak, kip, float(i) * 0.9 + rr.randf())
	# kapı önünde ayakkabı sırası (vakitte ve çıkışta)
	if faz != "gelis":
		var st: SurfaceTool = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 18:
			var sp: Vector2 = kapi - yon * 0.6 + yan * (float(i) * 0.32 - 2.9) + yon * rr.randf_range(-0.12, 0.12)
			var y0: float = TR3.at(sp.x, sp.y)
			var col: Color = [Color(0.08, 0.08, 0.08), Color(0.25, 0.15, 0.08), Color(0.12, 0.1, 0.09), Color(0.45, 0.3, 0.18)][rr.randi() % 4]
			for ay in [-0.05, 0.05]:
				var ap: Vector2 = sp + yan * ay
				VM.box(st, Vector3(ap.x, y0 + 0.04, ap.y), (Vector3(yon.x, 0.0, yon.y) * 0.27 + Vector3(yan.x, 0.0, yan.y) * 0.09).abs() + Vector3(0.0, 0.07, 0.0), col)
		_mesh(st, 40.0)
	_ses_kur(faz)


# ---------- v342 ortam uğultusu ----------
# Kalabalığın ortasında döngüde kalabalık sesi (sfx/kalabalik.wav, tools/kalabalik_sesi.py): gelişte orta, vakitte (namaz
#  sürerken dışarıda yalnız birkaç kişi) çok kısık, çıkışta yüksek. 3D ses: uzaklaştıkça söner (45 m'de biter).
func _ses_kur(faz: String) -> void:
	if not SES_ON or _root == null:
		return
	var a = load("res://sfx/kalabalik.wav")
	if a == null or not (a is AudioStreamWAV):
		return
	var wav: AudioStreamWAV = a
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = int(wav.get_length() * wav.mix_rate)
	var pl: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
	pl.stream = wav
	pl.unit_size = 7.0
	pl.max_distance = 45.0
	pl.volume_db = float({"gelis": -8.0, "vakit": -20.0, "cikis": -2.0}.get(faz, -10.0)) + float(Sfx.fx_db)
	pl.pitch_scale = 0.96 + 0.08 * float(Game.day % 3) * 0.5
	var kp: Vector2 = _kalab_p if _kalab_p.x < 1e8 else _kapi
	pl.position = Vector3(kp.x, TR3.at(kp.x, kp.y) + 1.6, kp.y)
	pl.autoplay = true
	_root.add_child(pl)


# ---------- v270 çift sıra park ----------
func _park_kur(kapi: Vector2) -> void:
	var prng: RandomNumberGenerator = RandomNumberGenerator.new()
	prng.seed = int(_cami.get("id", 0)) * 577 + Game.day * 13
	var kt: Vector2i = Vector2i(int(floor(kapi.x / 6.0)), int(floor(kapi.y / 6.0)))
	var en: float = 1e9
	var sec: Vector2i = Vector2i(-99999, 0)
	for dy in range(-6, 7):
		for dx in range(-6, 7):
			var t: Vector2i = kt + Vector2i(dx, dy)
			if _karo(t) != 5:
				continue
			var d: float = Vector2(float(dx), float(dy)).length()
			if d < en:
				en = d
				sec = t
	if sec.x == -99999:
		return
	var along: Vector2 = Vector2.ZERO
	if _karo(sec + Vector2i(1, 0)) == 5 or _karo(sec + Vector2i(-1, 0)) == 5:
		along = Vector2(1, 0)
	if _karo(sec + Vector2i(0, 1)) == 5 or _karo(sec + Vector2i(0, -1)) == 5:
		if along == Vector2.ZERO or absf((kapi - _merkez(sec)).x) > absf((kapi - _merkez(sec)).y):
			along = Vector2(0, 1)                 # kavşakta: kapının yan tarafındaki yol yönü
	if along == Vector2.ZERO:
		return
	var perp: Vector2 = Vector2(-along.y, along.x)
	var c0: Vector2 = _merkez(sec)
	var side: float = signf((kapi - c0).dot(perp))
	if side == 0.0:
		side = 1.0
	if _sedan == null:
		_sedan = VM.sedan()
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = _sedan
	var yer: Array = []
	var engel: Array = []
	var pk: String = _park_k()                   # v276 bugün yapılan park işlemi ("", "uyari", "tutanak", "anons")
	var cekildi: bool = pk == "tutanak" or pk == "anons"
	for k in 4:
		var p1: Vector2 = c0 + perp * side * 2.0 + along * (float(k) * 5.0 - 7.5)
		if _karo(Vector2i(int(floor(p1.x / 6.0)), int(floor(p1.y / 6.0)))) == 5:
			yer.append([p1, false])
	for k in 2:
		var p2: Vector2 = c0 + perp * side * 0.05 + along * (float(k) * 5.2 - 2.6)
		if cekildi:
			break                                 # v276 sahipleri araçları çekti
		if _karo(Vector2i(int(floor(p2.x / 6.0)), int(floor(p2.y / 6.0)))) == 5:
			_park_yer.append(p2)
			yer.append([p2, true])
			engel.append(p2)
	if yer.is_empty():
		return
	mm.instance_count = yer.size()
	var dsurf: SurfaceTool = SurfaceTool.new()
	dsurf.begin(Mesh.PRIMITIVE_TRIANGLES)
	var kagit: SurfaceTool = SurfaceTool.new()
	kagit.begin(Mesh.PRIMITIVE_TRIANGLES)
	var yaw: float = atan2(-along.x, -along.y) + (PI if prng.randf() < 0.5 else 0.0)
	for i in yer.size():
		var e: Array = yer[i]
		var p: Vector2 = e[0]
		var y0: float = TR3.at(p.x, p.y)
		var yw: float = yaw + prng.randf_range(-0.06, 0.06)
		var b: Basis = Basis(Vector3.UP, yw)
		var o: Vector3 = Vector3(p.x, y0, p.y)
		mm.set_instance_transform(i, Transform3D(b, o))
		var rk: Color = RENKLER[prng.randi() % RENKLER.size()]
		mm.set_instance_custom_data(i, Color(rk.r, rk.g, rk.b, 0.7))
		if bool(e[1]):
			for q in [Vector3(-0.62, 0.74, -2.17), Vector3(0.62, 0.74, -2.17), Vector3(-0.62, 0.78, 2.17), Vector3(0.62, 0.78, 2.17)]:
				VM.box(dsurf, o + b * (q as Vector3), Vector3(0.16, 0.1, 0.16), Color(1.0, 0.55, 0.05))
		# ön camda "5 dk" kâğıdı (beyaz küçük dikdörtgen)
		VM.box(kagit, o + b * Vector3(0.35, 1.2, -1.02), Vector3(0.22, 0.12, 0.02), Color(0.97, 0.97, 0.95))
		if bool(e[1]) and pk == "uyari":
			VM.box(kagit, o + b * Vector3(-0.3, 1.18, -1.03), Vector3(0.24, 0.15, 0.02), Color(1.0, 0.85, 0.1))   # v276 sarı uyarı
	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.multimesh = mm
	if w.get("veh_mat") != null and w.veh_mat != null:
		mmi.material_override = w.veh_mat
	mmi.visibility_range_end = 140.0
	_root.add_child(mmi)
	var km: MeshInstance3D = MeshInstance3D.new()
	km.mesh = kagit.commit()
	var kmat: StandardMaterial3D = StandardMaterial3D.new()
	kmat.vertex_color_use_as_albedo = true
	km.material_override = kmat
	km.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	km.visibility_range_end = 40.0
	_root.add_child(km)
	if not engel.is_empty():
		var dm: MeshInstance3D = MeshInstance3D.new()
		dm.mesh = dsurf.commit()
		var umat: StandardMaterial3D = StandardMaterial3D.new()
		umat.vertex_color_use_as_albedo = true
		umat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		dm.material_override = umat
		dm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		dm.visibility_range_end = 120.0
		_root.add_child(dm)
		_dortlu.append(dm)
		var pts: Array = []
		for ep in engel:
			var epv: Vector2 = ep
			pts.append(epv - along * 2.4)
			pts.append(epv + along * 2.4)
		_engel("cuma_park", pts)


func _karo(t: Vector2i) -> int:
	return Game.tile_type(Vector2(float(t.x) + 0.5, float(t.y) + 0.5) * 48.0)


static func _merkez(t: Vector2i) -> Vector2:
	return Vector2(float(t.x) * 6.0 + 3.0, float(t.y) * 6.0 + 3.0)


# v265 trafik engeli (world/vehicles.gd ek_engel); noktalar metre, boş liste kaldırır.
func _engel(k: String, noktalar: Array) -> void:
	if w == null or w.main == null or w.main.get("traffic") == null or not ("ek_engel" in w.main.traffic):
		return
	if noktalar.is_empty():
		w.main.traffic.ek_engel.erase(k)
		return
	var px: Array = []
	for n in noktalar:
		px.append((n as Vector2) * PX)
	w.main.traffic.ek_engel[k] = px


# ---------- v270 çıkışta kapıdan dağılma ----------
func _dagil_adim(delta: float) -> void:
	if not DAGIL_ON or _root == null or not _aktif.contains("|cikis|"):
		return
	_dagil_t -= delta
	if _dagil_t <= 0.0 and _dagilan.size() < 9:
		_dagil_t = randf_range(1.6, 3.2)
		var yan: Vector2 = Vector2(-_yon.y, _yon.x)
		var sgn: float = 1.0 if randf() < 0.5 else -1.0
		var p0: Vector2 = _kapi + _yon * 0.4 + yan * randf_range(-1.2, 1.2)
		var v: Vector2 = (-_yon * 0.55 + yan * sgn).normalized()
		var nd: Node3D = KR.yukle(String(ERKEK[randi() % ERKEK.size()]))
		if nd != null:
			_root.add_child(nd)
			var d: Dictionary = KR.hazirla(nd)
			if d.get("sk") == null:
				nd.queue_free()
			else:
				nd.position = Vector3(p0.x, TR3.at(p0.x, p0.y), p0.y)
				nd.rotation.y = atan2(-v.x, -v.y)
				_dagilan.append({"d": d, "n": nd, "p": p0, "v": v, "yol": 0.0, "sd": randf() * 5.0})
	var kalan: Array = []
	for e in _dagilan:
		var n: Node3D = e["n"]
		if not is_instance_valid(n):
			continue
		var yol: float = float(e["yol"])
		var hiz: float = 0.5 if yol < 1.0 else 1.15      # ilk metrede ayakkabı giyer gibi ağır
		var adim: float = hiz * delta
		e["yol"] = yol + adim
		var p: Vector2 = (e["p"] as Vector2) + (e["v"] as Vector2) * adim
		e["p"] = p
		n.position = Vector3(p.x, TR3.at(p.x, p.y), p.y)
		KR.poz(e["d"], "yuru", _an * (0.6 if yol < 1.0 else 1.2), float(e["sd"]))
		if float(e["yol"]) > 24.0:
			n.queue_free()
			continue
		kalan.append(e)
	_dagilan = kalan


func _mesh(st: SurfaceTool, menzil: float) -> void:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.85
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = menzil
	_root.add_child(mi)


func _tezgah(p: Vector2, yon: Vector2, t: Array) -> void:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var y0: float = TR3.at(p.x, p.y)
	var o: Vector3 = Vector3(p.x, y0, p.y)
	var yan3: Vector3 = Vector3(-yon.y, 0.0, yon.x)
	var y3: Vector3 = Vector3(yon.x, 0.0, yon.y)
	var renk: Color = t[1]
	VM.box(st, o + Vector3(0.0, 0.75, 0.0), (yan3 * 1.2 + y3 * 0.6).abs() + Vector3(0.0, 0.04, 0.0), Color(0.9, 0.9, 0.88))   # katlanır masa
	for sx in [-0.55, 0.55]:
		VM.box(st, o + yan3 * sx + Vector3(0.0, 0.37, 0.0), Vector3(0.04, 0.74, 0.04) + (y3 * 0.5).abs(), Color(0.3, 0.3, 0.32))
	for i in 5:
		var k: Vector3 = o + yan3 * (float(i) * 0.22 - 0.44) + Vector3(0.0, 0.84, 0.0)
		VM.box(st, k, Vector3(0.14, 0.14, 0.14), renk.lightened(0.15 * float(i % 3)))   # kavanoz / kutu / paket
	VM.box(st, o + y3 * 0.28 + Vector3(0.0, 1.05, 0.0), (yan3 * 1.1).abs() + Vector3(0.02, 0.24, 0.02), renk)   # tabela kartonu
	_mesh(st, 50.0)
	var lb: Label3D = Label3D.new()
	lb.text = String(t[0])
	lb.font = FONT
	lb.font_size = 26
	lb.pixel_size = 0.0045
	lb.outline_size = 0
	lb.modulate = Color(1, 1, 0.95)
	var lp: Vector3 = o + y3 * 0.26 + Vector3(0.0, 1.05, 0.0)
	lb.position = lp
	lb.rotation.y = atan2(-yon.x, -yon.y)
	lb.visibility_range_end = 30.0
	_root.add_child(lb)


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
	var b: Vector2 = bak.normalized() if bak.length() > 0.01 else Vector2(0, 1)
	nd.rotation.y = atan2(-b.x, -b.y)
	_kisiler.append([d, kip, sd])
	SEM.tak(nd, int(sd * 17.0) + int(p.y * 5.0), w)   # v281 yağmurda şemsiye


# ---------- etkileşim ----------
func _yakin() -> String:
	if not ENABLED or _aktif == "" or w == null or w.main == null or bool(w.main.car.driving) or _icerde():
		return ""
	var pm: Vector2 = w.main.player.position / PX
	if PARK_E:
		for pp in _park_yer:
			if pm.distance_to(pp) < 4.0:
				return "park"
	if pm.distance_to(_tezgah_p) < 4.5:
		return "tezgah"
	if pm.distance_to(_kalab_p) < 5.0:
		return "kalabalik"
	return ""


func hud_prompt() -> Dictionary:
	match _yakin():
		"tezgah":
			return {"prompt": "Cami önünde seyyar tezgâhlar", "prompt_sub": "E: göz yum · kaldırımı aç · tutanak", "prompt_key": "E"}
		"kalabalik":
			return {"prompt": "Cuma çıkışı kalabalığı", "prompt_sub": "E: yardım et · park durumuna bak", "prompt_key": "E"}
		"park":
			return {"prompt": "Cami önünde ikinci sıra park, dörtlüler yanıyor", "prompt_sub": "E: uyarı kâğıdı · tutanak · sahibini çağır", "prompt_key": "E"}
	return {}


func key_e() -> bool:
	var y: String = _yakin()
	if y == "":
		return false
	var anah: String = "cuma_%d" % int(_cami.get("id", 0))
	var bugun: bool = int(Game.flags.get(anah, -1)) == Game.day
	var ops: Array = []
	if y == "park":
		var pk: String = _park_k()
		if pk == "":
			ops.append({"t": "Ön cama uyarı kâğıdı bırak", "cb": _park_islem.bind("uyari")})
		if pk == "" or pk == "uyari":
			ops.append({"t": "Tutanak: çift sıra park", "cb": _park_islem.bind("tutanak")})
			if _faz_k == "cikis":
				ops.append({"t": "Kalabalığa seslen: \"Bu araçlar kimin?\"", "cb": _park_islem.bind("anons")})
		if ops.is_empty():
			ops.append({"t": "Park durumuna bak", "cb": _park})
		w.main.menu.open("İkinci sırada iki araç: dörtlüler yanıp sönüyor, ön camda \"5 dk\" kâğıdı. Sokağın ortasında tek şerit kalmış, arkada kuyruk uzuyor.", ops)
		return true
	if y == "tezgah":
		if not bugun:
			ops.append({"t": "Göz yum (Cuma)", "cb": _goz_yum.bind(anah)})
			ops.append({"t": "Kaldırımı açmalarını söyle", "cb": _uyar.bind(anah)})
			ops.append({"t": "Tutanak (izinsiz satış)", "cb": _tutanak.bind(anah)})
		else:
			ops.append({"t": "Tezgâhlara bak", "cb": _bak})
		w.main.menu.open("%s önünde üç katlanır masa: bal kavanozları, takke ve tespihler, üçü yüze çoraplar. Kaldırımın yarısı tezgâh." % String(_cami.get("n", "Cami")), ops)
	else:
		if int(Game.flags.get(anah + "_y", -1)) != Game.day:
			ops.append({"t": "Ayakkabısını arayan amcaya yardım et (5 dk)", "cb": _ayakkabi.bind(anah)})
		ops.append({"t": "Park durumuna bak", "cb": _park})
		w.main.menu.open("Cami önünde kalabalık; tanıdıklar el sıkışıyor, birileri ayakkabısını arıyor, köşede dörtlüler yanıyor.", ops)
	return true


func _goz_yum(anah: String) -> void:
	Game.flags[anah] = Game.day
	Game.advance_minutes(2)
	Game.esnaf += 1
	Game.stats_changed.emit()
	Game.toast.emit(String(GOZ_YUM[_rng.randi() % GOZ_YUM.size()]))


func _uyar(anah: String) -> void:
	Game.flags[anah] = Game.day
	Game.advance_minutes(3)
	Game.amir += 1
	Game.stats_changed.emit()
	Game.toast.emit(String(UYAR[_rng.randi() % UYAR.size()]))


func _tutanak(anah: String) -> void:
	Game.flags[anah] = Game.day
	Game.advance_minutes(8)
	Game.stat("denetim")
	Game.stat("ceza")
	Game.amir += 2
	Game.esnaf -= 1
	Game.vicdan -= 1
	Game.stats_changed.emit()
	Game.toast.emit(TUTANAK)


func _bak() -> void:
	Game.advance_minutes(1)
	Game.toast.emit("Tezgâhlar bugün denetlendi; satıcılar sana \"Hayırlı Cumalar abi\" diyor, sesleri biraz temkinli.")


func _ayakkabi(anah: String) -> void:
	Game.flags[anah + "_y"] = Game.day
	Game.advance_minutes(5)
	Game.vicdan += 1
	Game.stats_changed.emit()
	Game.toast.emit(String(AYAKKABI[_rng.randi() % AYAKKABI.size()]))


func _park() -> void:
	Game.advance_minutes(1)
	if _park_k() == "tutanak" or _park_k() == "anons":
		Game.toast.emit(PARK_BAK)
		return
	Game.toast.emit(PARK)


# ---------- v276 park etkileşimi ----------
func _park_k() -> String:
	var ak: String = "cuma_park_%d" % int(_cami.get("id", 0))
	if int(Game.flags.get(ak, -1)) != Game.day:
		return ""
	return String(Game.flags.get(ak + "_k", ""))


func _park_islem(k: String) -> void:
	var ak: String = "cuma_park_%d" % int(_cami.get("id", 0))
	Game.flags[ak] = Game.day
	Game.flags[ak + "_k"] = k
	match k:
		"uyari":
			Game.advance_minutes(2)
			Game.amir += 1
			Game.toast.emit(String(PARK_UYARI[_rng.randi() % PARK_UYARI.size()]))
		"tutanak":
			Game.advance_minutes(6)
			Game.stat("denetim")
			Game.stat("ceza")
			Game.amir += 2
			Game.vicdan -= 1
			Game.toast.emit(PARK_TUTANAK)
		"anons":
			Game.advance_minutes(4)
			Game.amir += 1
			Game.vicdan += 1
			Game.toast.emit(PARK_ANONS)
	Game.stats_changed.emit()
	_aktif = ""                                  # sahne yeniden kurulur (sarı kâğıt / çekilen araçlar)
	_t = 0.0
