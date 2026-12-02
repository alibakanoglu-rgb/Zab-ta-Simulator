extends Node3D
# v143 F1b-2h: Köprü insanları (v144 F1b-2i: + rıhtım insanları — shore_life3d → water3d.kspots: oltacı, martıya
# simit atan, bankta tespih çeken amca, çay bahçesinde tabureye oturmuş çay içenler).
# v143: Köprü insanları — Galata'nın üst katındaki oltacılar, diğer köprülerin korkuluğundaki oltacılar ve
# alt kattaki balık lokantalarının müşterileri. Yerleri world3d/bridge_life3d.gd parça kurarken `spots`'a yazar
# (olta, misina, kova orada sabit çizilir). Burada:
#  - uzakta: yaya shader'lı iki MultiMesh (ayakta oltacı / sandalyede oturan) — tek çizim çağrısı;
#  - 32 m içinde (en çok EN_COK): iskeletli karakter modeli (karakter3d "olta" / "masa" kipi), kutu gövde gizlenir;
#  - oltacı ara ara balık çeker: kollar kalkar, misinanın ucunda gümüş bir istavrit sudan yükselip kovaya girer,
#    yakındaysan baloncukla sevinir ("Rastgele!");
#  - oyuncu oltacının yanında E: selam ver (kova sayısı, laf), bir istavrit iste, olta denetimi (bazıları
#    kurala aykırı: arkaya savurma, kova/tabure yaya yolunda, yemi korkuluğa dizme → nazikçe uyar ya da tutanak).
# Bağlar: world3d.kopru_insan (world3d.setup), main._on_key E → key_e(), main HUD → hud_prompt().
# KAPATMA: ENABLED = false → bridge_life3d eskisi gibi kutu oltacı/müşteri gömer, bu düğüm hiçbir şey yapmaz.

const ENABLED: bool = true
const KR = preload("res://world3d/karakter3d.gd")
const PeopleMesh = preload("res://world3d/people_mesh.gd")
const PX_PER_M: float = 8.0
const MODEL_M: float = 32.0
const BIRAK: float = 38.0
const EN_COK: int = 18
const CULL_M: float = 190.0
const YAKIN_M: float = 4.0                   # E menzili (yatay; Galata oltacısı üst katta, korkuluğun dışında)
const WATER_Y: float = -0.7
const OLTACI: Array = ["yaya_oltaci_1", "yaya_oltaci_2", "yaya_oltaci_3", "yaya_amca_1", "yaya_amca_2"]
const SIMITCI: Array = ["yaya_teyze_1", "yaya_amca_2", "yaya_turist_1", "yaya_genc_3", "yaya_teyze_3"]
const BANKCI: Array = ["yaya_amca_1", "yaya_amca_2", "yaya_amca_3", "yaya_oltaci_3"]
const MUSTERI: Array = ["yaya_amca_1", "yaya_amca_3", "yaya_teyze_1", "yaya_teyze_2", "yaya_genc_1", "yaya_genc_2",
	"yaya_turist_1", "yaya_turist_2", "yaya_hoduk_1", "yaya_esnaf_2"]
const ADLAR: Array = ["Kemal Abi", "Rıza Amca", "Hüsnü Usta", "Şükrü Dayı", "Cemal Abi", "Selim", "Nuri Amca", "Bayram Abi",
	"Tayfun", "Halil Dayı", "Yaşar Usta", "Kadir Abi"]
const BALIK: Array = ["istavrit", "istavrit", "istavrit", "çinekop", "zargana", "kolyoz", "sardalya"]
const SEVINC: Array = ["Hah! Geldi!", "İstavrit! Üçüncü!", "Rastgele!", "Gel babam gel...", "Ooo, çinekop bu!", "Akşama tava!"]
const BOS: Array = ["Yemi yedi kaçtı...", "Yine yosun.", "Kanca boş, kısmet."]
const SELAM: Array = [
	"\"Rastgele amirim! Kovada %d balık var. Sabah ezanından beri buradayım; balık az, laf çok.\"",
	"\"Eyvallah amirim. %d tane tuttum, ikisi bana bakıyor, ben de onlara. Hamsi gelmedi bu sene, darıldı herhalde.\"",
	"\"Rastgele! Kovada %d balık. Emekli olunca hanım 'evde durma' dedi, köprüye geldim; 11 yıl oldu.\"",
	"\"Sağ ol amirim. %d balık var; yarısını martılara kaptırdım, onlar da vergi alıyor sanki.\"",
	"\"Hoş geldin amirim. Kovada %d tane var. Oltayı 1987'de babamdan aldım, misinası değişti sadece.\"",
]
const SELAM_BOS: Array = [
	"\"Rastgele amirim... Daha bir şey tutmadım. Balık da zabıtadan çekiniyor herhalde.\"",
	"\"Kova boş amirim, ama çay sıcak. Balık tutmak bahane, köprüde durmak şahane.\"",
]
const ISTAVRIT: Array = [
	"Bir istavriti gazete kâğıdına sarıp uzattı: \"Al amirim, akşama una bula, tavaya at; iki dakika.\"",
	"\"Al bunu da hanımına götür\" dedi, istavriti poşete koydu. Poşet tanıdık geldi: Trendoş'tan.",
	"Kovadan en tombul istavriti seçti. \"Bu bizim köprünün balığı, ithal değil\" dedi gururla.",
]
const ISTAVRIT_YOK: Array = [
	"\"Daha bir şey tutmadım amirim, kısmet. Bir saat sonra uğra, sana ayırırım.\"",
	"\"Kova boş amirim; tutunca martıdan önce sana veririm, söz.\"",
]
# Olta denetimi: kurala aykırı durumlar [görünen, uyarı sonrası söz]
const IHLAL: Array = [
	["Oltayı arkaya savurarak atıyor; kanca yaya yolunun üstünden geçiyor.", "\"Haklısın amirim, kancayı geçen hafta bir turistin şapkasına takmıştım. Artık yandan atarım.\""],
	["Kovası, taburesi ve yem kutusu yaya yolunu yarı yarıya kapatmış.", "\"Tamam amirim, toparlıyorum. Taburem 1994 model, ona dikkat edin.\""],
	["Yem sardalyalarını korkuluğa dizmiş; martılar yayaların başına dalıyor.", "\"Martılar da aç amirim ama haklısın, yemi kovaya koyuyorum.\""],
	["Üç oltayı birden korkuluğa bağlamış, bir metrelik yeri dokuz metre yapmış.", "\"İkisi kardeşimin amirim, o çay almaya gitti. Neyse, topluyorum.\""],
]
const UYGUN: Array = [
	"Her şey usulüne uygun. Yine de cebinden 1998 tarihli, laminasyonu kalkmış bir balıkçı kartı çıkarıp gösterdi.",
	"Olta tek, kova kenarda, kanca yandan atılıyor. Adam \"Köprüde 20 yıl, bir kere ceza yemedim\" dedi gururla.",
	"Usule uygun. Oltacı \"Zabıta da balık tutar mı?\" diye sordu; \"Görevdeyken tutmaz\" dedin.",
]
const TUTANAK: Array = [
	"Tutanağı yazdın. Oltacı imzaladı, sonra \"Çayını da iç bari\" dedi. Bozulmuştu ama terbiyesini bozmadı.",
	"Tutanak tutuldu. Yandaki oltacılar sessizce kovalarını kenara çekti; köprüde bir anda yer açıldı.",
]

var w3d
var main
var _rev: int = -1
var _keys: Array = []                        # sıra → spot anahtarı
var _list: Array = []                        # sıra → spot sözlüğü
var _mm_ayak: MultiMeshInstance3D
var _mm_otur: MultiMeshInstance3D
var _gorunur: Array = []                     # sıra → 0 gizli, 1 MultiMesh, 2 model
var _atanan: Dictionary = {}                 # spot anahtarı → karakter3d durumu (+ "ad"); parça yeniden kurulunca korunur
var _havuz: Dictionary = {}                  # tarif adı → boşta duran durumlar
var _bozuk: Dictionary = {}
var _durum: Dictionary = {}                  # spot anahtarı → {"kova", "cd", "cek", "ihlal"} (oltacılar)
var _baliklar: Array = []                    # [MeshInstance3D, sıra, zaman, tutuldu mu]
var _clock: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _yakin: int = -1                         # E menzilindeki oltacı sırası
var _tick: float = 0.0


func setup(w) -> void:
	w3d = w
	main = w.main
	_rng.randomize()
	if not ENABLED:
		return
	_mm_ayak = _make_mm(PeopleMesh.build())
	_mm_otur = _make_mm(_otur_mesh())
	var fm: BoxMesh = BoxMesh.new()
	fm.size = Vector3(0.05, 0.2, 0.025)
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = Color(0.78, 0.82, 0.86)
	mat.metallic = 0.6
	mat.roughness = 0.3
	fm.material = mat
	for i in 4:
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.mesh = fm
		mi.visible = false
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		_baliklar.append([mi, -1, 0.0, false])


func _make_mm(mesh: Mesh) -> MultiMeshInstance3D:
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = 0
	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.multimesh = mm
	var sm: ShaderMaterial = ShaderMaterial.new()
	sm.shader = preload("res://world3d/people.gdshader")
	mmi.material_override = sm
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)
	return mmi


# Sandalyede oturan kutu insan: köken zeminde, oturak 0.45 m, dizler önde (−Z), ayaklar yerde.
static func _otur_mesh() -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for sx in [-1.0, 1.0]:
		var x: float = sx
		PeopleMesh._box(st, Vector3(0.1 * x, 0.5, -0.2), Vector3(0.15, 0.15, 0.45), PeopleMesh.PANTS, 0)   # uyluk
		PeopleMesh._box(st, Vector3(0.1 * x, 0.24, -0.4), Vector3(0.14, 0.46, 0.15), PeopleMesh.PANTS, 0)  # baldır
		PeopleMesh._box(st, Vector3(0.1 * x, 0.04, -0.45), Vector3(0.14, 0.08, 0.24), PeopleMesh.SHOES, 0)
		PeopleMesh._box(st, Vector3(0.27 * x, 0.86, -0.1), Vector3(0.11, 0.38, 0.13), PeopleMesh.SHIRT, 0)  # kol
		PeopleMesh._box(st, Vector3(0.2 * x, 0.72, -0.32), Vector3(0.09, 0.09, 0.14), PeopleMesh.SKIN, 0)   # el masada
	PeopleMesh._box(st, Vector3(0.0, 0.85, 0.0), Vector3(0.44, 0.58, 0.25), PeopleMesh.SHIRT, 0)
	PeopleMesh._box(st, Vector3(0.0, 1.19, 0.0), Vector3(0.1, 0.08, 0.1), PeopleMesh.SKIN, 0)
	PeopleMesh._box(st, Vector3(0.0, 1.34, 0.0), Vector3(0.21, 0.25, 0.23), PeopleMesh.SKIN, 0)
	PeopleMesh._box(st, Vector3(0.0, 1.48, 0.02), Vector3(0.23, 0.06, 0.25), PeopleMesh.HAIR, 0)
	return st.commit()


func _hidden() -> Transform3D:
	return Transform3D(Basis.from_scale(Vector3(0.001, 0.001, 0.001)), Vector3(0.0, -50.0, 0.0))


# Kaynaklar: bridge_life3d.spots (köprü) + water3d.kspots (rıhtım). İkisinin sürümü yalnız artar → toplam da artar.
func _kaynak() -> Array:
	var out: Array = []
	if w3d == null or w3d.city == null:
		return out
	if w3d.city._br != null:
		out.append([w3d.city._br.spots, int(w3d.city._br.rev)])
	if w3d.city._wt != null:
		out.append([w3d.city._wt.kspots, int(w3d.city._wt.krev)])
	return out


func _rebuild(kay: Array, rev: int) -> void:
	_rev = rev
	var hepsi: Dictionary = {}
	for e in kay:
		hepsi.merge((e as Array)[0] as Dictionary, true)
	for k in _atanan.keys():
		if not hepsi.has(k):
			_birak(String(k))
	_keys = hepsi.keys()
	_list.clear()
	_gorunur.clear()
	for f in _baliklar:
		(f as Array)[1] = -1
		((f as Array)[0] as MeshInstance3D).visible = false
	for k in _keys:
		_list.append(hepsi[k])
		_gorunur.append(-1)
	var n: int = _list.size()
	_mm_ayak.multimesh.instance_count = n
	_mm_otur.multimesh.instance_count = n
	for i in n:
		var sp: Dictionary = _list[i]
		var h: float = float(sp["h"])
		var shirt: int = [7, 4, 8, 1, 5, 2, 0, 6][int(h * 997.0) % 8]
		var pants: int = int(h * 131.0) % 6
		var skin: int = int(h * 37.0) % 4
		var hair: int = 3 if String(sp["tur"]) == "olta" and h > 0.4 else int(h * 53.0) % 3
		var cd: Color = Color(float(shirt) / 255.0, float(pants) / 255.0, float(hair * 4 + skin) / 255.0, 0.1)
		_mm_ayak.multimesh.set_instance_custom_data(i, cd)
		_mm_otur.multimesh.set_instance_custom_data(i, cd)
		_mm_ayak.multimesh.set_instance_transform(i, _hidden())
		_mm_otur.multimesh.set_instance_transform(i, _hidden())
		var key: String = String(_keys[i])
		if String(sp["tur"]) == "olta" and not _durum.has(key):
			_durum[key] = {"kova": int(h * 9.0), "cd": 8.0 + h * 40.0, "cek": 0.0, "ihlal": (int(h * 1000.0) % 4) if h < 0.3 else -1}


func _process(delta: float) -> void:
	if not ENABLED or main == null or Game.paused:
		return
	var kay: Array = _kaynak()
	if kay.is_empty():
		return
	_clock += delta
	var rev: int = 0
	for e in kay:
		rev += int((e as Array)[1])
	if rev != _rev:
		_rebuild(kay, rev)
	if _list.is_empty():
		_yakin = -1
		return
	var pp: Vector2 = main.player.position
	var me: Vector3 = Vector3(pp.x / PX_PER_M, 0.0, pp.y / PX_PER_M)
	_tick -= delta
	var tam: bool = _tick <= 0.0                  # 0.25 sn'de bir mesafe/atama taraması
	if tam:
		_tick = 0.25
	var yakin: int = -1
	var yd: float = YAKIN_M
	for i in _list.size():
		var sp: Dictionary = _list[i]
		var p: Vector3 = sp["p"]
		var olta: bool = String(sp["tur"]) == "olta"
		if olta:
			_balik_sayaci(i, delta)
		var key: String = String(_keys[i])
		if not tam and not _atanan.has(key):
			continue
		var dist: float = Vector2(p.x - me.x, p.z - me.z).length()
		if olta and dist < yd:
			yd = dist
			yakin = i
		var hedef: int = 0
		if dist < CULL_M:
			hedef = 1
			if _atanan.has(key):
				if dist > BIRAK:
					_birak(key)
				else:
					hedef = 2
			elif dist < MODEL_M and _atanan.size() < EN_COK:
				if not _ata(i).is_empty():
					hedef = 2
		elif _atanan.has(key):
			_birak(key)
		if hedef == 2:
			_poz(i, sp)
		if hedef != int(_gorunur[i]):
			_gorunur[i] = hedef
			_mm_ciz(i, sp, hedef == 1)
	if tam:
		_yakin = yakin
	_baliklari_ciz()


func _mm_ciz(i: int, sp: Dictionary, goster: bool) -> void:
	var olta: bool = _ayakta(sp)
	var mm_on: MultiMesh = _mm_ayak.multimesh if olta else _mm_otur.multimesh
	var mm_off: MultiMesh = _mm_otur.multimesh if olta else _mm_ayak.multimesh
	mm_off.set_instance_transform(i, _hidden())
	if not goster:
		mm_on.set_instance_transform(i, _hidden())
		return
	var b: Basis = Basis(Vector3.UP, float(sp["yaw"]))
	var p: Vector3 = sp["p"]
	if not olta:
		p = p + b * Vector3(0.0, 0.0, 0.04)
		p.y -= 0.53                              # kalça noktasından zemine (oturak 0.45 + kalça payı)
	mm_on.set_instance_transform(i, Transform3D(b, p))


func _ata(i: int) -> Dictionary:
	var sp: Dictionary = _list[i]
	var tarif: Array = MUSTERI
	match String(sp["tur"]):
		"olta":
			tarif = OLTACI
		"simit":
			tarif = SIMITCI
		"bank":
			tarif = BANKCI if String(sp.get("el", "")) == "tespih" else MUSTERI
	var ad: String = String(tarif[int(float(sp["h"]) * 7919.0) % tarif.size()])
	if _bozuk.has(ad):
		return {}
	var d: Dictionary = {}
	var hv: Array = _havuz.get(ad, [])
	if not hv.is_empty():
		d = hv.pop_back()
	else:
		var n: Node3D = KR.yukle(ad)
		if n == null:
			_bozuk[ad] = true
			return {}
		add_child(n)
		d = KR.hazirla(n)
		if d.get("sk") == null:
			n.queue_free()
			_bozuk[ad] = true
			return {}
	d["ad"] = ad
	(d["n"] as Node3D).visible = true
	_atanan[String(_keys[i])] = d
	return d


func _birak(key: String) -> void:
	if not _atanan.has(key):
		return
	var d: Dictionary = _atanan[key]
	_atanan.erase(key)
	(d["n"] as Node3D).visible = false
	var ad: String = String(d.get("ad", ""))
	if not _havuz.has(ad):
		_havuz[ad] = []
	(_havuz[ad] as Array).append(d)


static func _ayakta(sp: Dictionary) -> bool:
	var t: String = String(sp["tur"])
	return t == "olta" or t == "simit"


func _poz(i: int, sp: Dictionary) -> void:
	var d: Dictionary = _atanan[String(_keys[i])]
	var b: Basis = Basis(Vector3.UP, float(sp["yaw"]))
	var p: Vector3 = sp["p"]
	var sd: float = float(sp["h"]) * 31.0
	var n: Node3D = d["n"]
	var tur: String = String(sp["tur"])
	if tur == "olta":
		var st: Dictionary = _durum.get(String(_keys[i]), {})
		d["cek"] = float(st.get("cek", 0.0))
		n.transform = Transform3D(b, p)
		KR.poz(d, "olta", _clock, sd)
	elif tur == "simit":
		n.transform = Transform3D(b, p)
		KR.poz(d, "simit", _clock, sd)
	elif tur == "bank":
		var h1: Vector3 = d["hips0"]
		n.transform = Transform3D(b, p - b * h1)
		d["el"] = String(sp.get("el", ""))
		KR.poz(d, "koltuk", _clock, sd)
	else:
		var h0: Vector3 = d["hips0"]
		n.transform = Transform3D(b, p - b * h0)
		KR.poz(d, "masa", _clock, sd)


# --- balık çekme ---
func _balik_sayaci(i: int, delta: float) -> void:
	var key: String = String(_keys[i])
	var st: Dictionary = _durum.get(key, {})
	if st.is_empty():
		return
	var ck: float = float(st["cek"])
	if ck > 0.0:
		st["cek"] = maxf(0.0, ck - delta * 0.35)
	st["cd"] = float(st["cd"]) - delta
	if float(st["cd"]) > 0.0:
		return
	st["cd"] = _rng.randf_range(25.0, 70.0)
	if not _atanan.has(key):
		# uzaktakiler de tutar, yalnız görünmez (kova dolar)
		if _rng.randf() < 0.45:
			st["kova"] = mini(30, int(st["kova"]) + 1)
		return
	st["cek"] = 1.0
	var tuttu: bool = _rng.randf() < 0.6
	for f in _baliklar:
		var fa: Array = f
		if int(fa[1]) < 0:
			fa[1] = i
			fa[2] = 0.0
			fa[3] = tuttu
			(fa[0] as MeshInstance3D).visible = tuttu
			break
	if not tuttu:
		_baloncuk(i, String(BOS[_rng.randi() % BOS.size()]), 22.0)


func _baliklari_ciz() -> void:
	var dt: float = get_process_delta_time()
	for f in _baliklar:
		var fa: Array = f
		var i: int = int(fa[1])
		if i < 0:
			continue
		if i >= _list.size():
			fa[1] = -1
			(fa[0] as MeshInstance3D).visible = false
			continue
		fa[2] = float(fa[2]) + dt
		var t: float = float(fa[2])
		var sp: Dictionary = _list[i]
		var tip: Vector3 = sp["tip"]
		var mi: MeshInstance3D = fa[0]
		if t >= 2.6:
			fa[1] = -1
			mi.visible = false
			if bool(fa[3]):
				var st: Dictionary = _durum.get(String(_keys[i]), {})
				if not st.is_empty():
					st["kova"] = mini(30, int(st["kova"]) + 1)
				_baloncuk(i, String(SEVINC[_rng.randi() % SEVINC.size()]), 26.0)
			continue
		if not bool(fa[3]):
			continue
		# sudan oltanın ucuna doğru yükselir, kıvranır
		var k: float = smoothstep(0.0, 1.8, t)
		var y: float = lerpf(WATER_Y + 0.1, tip.y - 0.55, k)
		mi.position = Vector3(tip.x, y, tip.z)
		mi.rotation = Vector3(sin(t * 22.0) * 0.35, t * 3.0, sin(t * 17.0) * 0.3)


func _baloncuk(i: int, metin: String, menzil: float) -> void:
	if main == null or main.bubbles == null:
		return
	var p: Vector3 = (_list[i] as Dictionary)["p"]
	var pp: Vector2 = main.player.position
	var w2: Vector2 = Vector2(p.x, p.z) * PX_PER_M
	if w2.distance_to(pp) > menzil * PX_PER_M:
		return
	main.bubbles.say(w2, metin)


# --- etkileşim ---
func _mesgul() -> bool:
	if main.menu.active or main.phone.active:
		return true
	return bool(main.car.driving)


func _ad(i: int) -> String:
	return String(ADLAR[int(float((_list[i] as Dictionary)["h"]) * 4801.0) % ADLAR.size()])


func hud_prompt() -> Dictionary:
	if not ENABLED or main == null or _yakin < 0 or _yakin >= _list.size() or _mesgul():
		return {}
	var st: Dictionary = _durum.get(String(_keys[_yakin]), {})
	return {"prompt": "Oltacı · " + _ad(_yakin), "prompt_sub": "Kovada %d balık · E: selam / istavrit iste / olta denetimi" % int(st.get("kova", 0)), "prompt_key": "E"}


func key_e() -> bool:
	if not ENABLED or main == null or _yakin < 0 or _yakin >= _list.size() or _mesgul():
		return false
	var i: int = _yakin
	main.menu.open("%s · oltacı" % _ad(i), [
		{"t": "\"Rastgele!\" de, iki laf et", "cb": _selam.bind(i)},
		{"t": "Bir istavrit iste", "cb": _istavrit.bind(i)},
		{"t": "Olta denetimi yap", "cb": _denetle.bind(i)},
		{"t": "Vazgeç", "cb": func() -> void: pass},
	])
	return true


func _st(i: int) -> Dictionary:
	if i < 0 or i >= _keys.size():
		return {}
	return _durum.get(String(_keys[i]), {})


func _selam(i: int) -> void:
	var st: Dictionary = _st(i)
	if st.is_empty():
		return
	var n: int = int(st["kova"])
	if n > 0:
		main._on_toast("%s: %s" % [_ad(i), String(SELAM[_rng.randi() % SELAM.size()]) % n])
	else:
		main._on_toast("%s: %s" % [_ad(i), String(SELAM_BOS[_rng.randi() % SELAM_BOS.size()])])
	_baloncuk(i, "Rastgele amirim!", 30.0)
	Game.stat("oltaci_sohbet")


func _istavrit(i: int) -> void:
	var st: Dictionary = _st(i)
	if st.is_empty():
		return
	if int(st["kova"]) < 2:
		main._on_toast("%s: %s" % [_ad(i), String(ISTAVRIT_YOK[_rng.randi() % ISTAVRIT_YOK.size()])])
		return
	st["kova"] = int(st["kova"]) - 1
	Game.energy = mini(100, Game.energy + 2)
	var bl: String = String(BALIK[_rng.randi() % BALIK.size()])
	var s: String = String(ISTAVRIT[_rng.randi() % ISTAVRIT.size()])
	if bl != "istavrit":
		s = s.replace("istavrit", bl)
	main._on_toast(s + " (enerji +2)")
	Game.stat("oltaci_balik")


func _denetle(i: int) -> void:
	var st: Dictionary = _st(i)
	if st.is_empty():
		return
	var ih: int = int(st["ihlal"])
	if ih < 0:
		main._on_toast(String(UYGUN[_rng.randi() % UYGUN.size()]))
		Game.stat("oltaci_denetim")
		return
	var e: Array = IHLAL[ih % IHLAL.size()]
	main.menu.open("Olta denetimi · %s — %s" % [_ad(i), String(e[0])], [
		{"t": "Nazikçe uyar (vicdan +1)", "cb": _uyar.bind(i)},
		{"t": "Tutanak tut (Amir +1, vicdan −1)", "cb": _tutanak.bind(i)},
		{"t": "Görmezden gel", "cb": func() -> void: pass},
	])


func _uyar(i: int) -> void:
	var st: Dictionary = _st(i)
	if st.is_empty() or int(st["ihlal"]) < 0:
		return
	var e: Array = IHLAL[int(st["ihlal"]) % IHLAL.size()]
	st["ihlal"] = -1
	Game.apply_fx({"vicdan": 1})
	main._on_toast("%s: %s (vicdan +1)" % [_ad(i), String(e[1])])
	_baloncuk(i, "Tamam amirim, hallediyorum.", 30.0)
	Game.stat("oltaci_denetim")


func _tutanak(i: int) -> void:
	var st: Dictionary = _st(i)
	if st.is_empty() or int(st["ihlal"]) < 0:
		return
	st["ihlal"] = -1
	Game.apply_fx({"amir": 1, "vicdan": -1})
	main._on_toast(String(TUTANAK[_rng.randi() % TUTANAK.size()]) + " (Amir +1, vicdan −1)")
	_baloncuk(i, "Tutanak mı? Köprüde mi?", 30.0)
	Game.stat("oltaci_denetim")
	Game.stat("tutanak")
