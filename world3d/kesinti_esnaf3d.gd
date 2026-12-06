extends Node3D
# v267 D-OLAY2 devamı: Gündüz elektrik kesintisinde esnaf kapı önüne çıkıyor.
#  * Gündüz kesintisi (elektrik_kesinti3d GUNDUZ_K) sürerken kesinti alanındaki, oyuncuya en yakın 3 dükkânın (esnaf,
#    kahve, lokanta, market; jeneratörlü bakkal hariç) önüne tabureler çıkar: dükkân sahibi oturur, komşu esnaf ayakta
#    anlatır, bir müşteri telefonundan "elektrik ne zaman gelir" diye bakar.
#  * Kahvehanenin önünde çaycı tüpe bağlı ocakta çay demler: mavi tüp, üç ayaklı ocak, alevde ikili çaydanlık + buhar,
#    küçük tepside ince belli bardaklar; tabureli müşteriler çay içer.
#  * E (grubun yanında): sohbet (kesinti dedikodusu, dükkâna göre), kahvede çay iç (Enerji +, 5 ₺ ödersin, çaycı
#    "elektrik yok, fiyat aynı" der), tüp uyarısı (kaldırımda açık alev: Amir +1, Esnaf −1; çaycı tüpü kapıya çeker).
#  * Elektrik gelince herkes içeri girer, tabureler toplanır.
#  * v275 (AKSAM_ON): akşam kesintisinde de (23.30'a kadar) esnaf kapı önünde: her grubun yanında meyve kasası üstünde
#    titreyen mum (sıcak nokta ışığı), kahvede tüp ocağın yanında gaz lambası; sohbetler mum ışığına göre.
#  * v275 (DAGIT_ON): kahvenin çırağı tepsiyle aynı kaldırımdaki (ya da karşı kaldırımdaki) kapı önü gruplarına çay
#    taşır; bardağı bırakınca oturan esnafın elinde çay belirir, çırak kahveye döner, tur tekrarlar.
# KAPATMA: ENABLED = false. Yalnız akşam: AKSAM_ON = false; yalnız çay dağıtımı: DAGIT_ON = false.

const ENABLED: bool = true
const EK = preload("res://world3d/elektrik_kesinti3d.gd")
const KR = preload("res://world3d/karakter3d.gd")
const VM = preload("res://world3d/vehicle_mesh.gd")
const TR3 = preload("res://world3d/terrain3d.gd")
const PX: float = 8.0
const MENZIL_M: float = 70.0
const AKSAM_ON: bool = true
const DAGIT_ON: bool = true
const CIRAK: String = "yaya_genc_3"
const CIRAK_HIZ: float = 1.25
const SOHBET_AKSAM: Dictionary = {
	"kahve": [
		"Gaz lambasının ışığında okey yok ama hikâye bol: \"1999'da da böyle kesildi\" diye başlayan amca, lafı nedense askerlik anısına bağladı.",
		"Çaycı lambanın fitilini kıstı: \"Babamdan kaldı. Elektrik gelir gider, gaz lambası kalır.\" Masadakiler saygıyla susup çay üfledi.",
		"Biri telefonun fenerini açtı, öteki \"Kapat şunu, mum varken ayıp\" dedi. Fener kapandı, romantizm geri geldi.",
	],
	"esnaf": [
		"Esnaf mumun ışığında para sayıyor: \"Mum ışığında para iki kat görünüyor. Sabah ışıkta yarıya iniyor.\"",
		"\"Kepenk elektrikli, inmiyor. Ya elektrik gelecek ya da sabaha kadar burada mum bekçisiyim.\"",
		"Mumun alevi rüzgârda eğildikçe esnaf da eğiliyor: \"Söndürmeyeyim diye yarım saattir yan yatıyorum.\"",
	],
	"yemek": [
		"Lokantacı masalara mum dikmiş: \"Mum ışığında akşam yemeği, aynı fiyat.\" Müşteri mercimeği romantik romantik içiyor.",
		"\"Ocak gazlı, çorba sıcak, ışık mum. Fine dining dedikleri bu herhalde.\"",
	],
	"market": [
		"Marketçi kasada mum yakmış, fiyatları el feneriyle okuyor: \"Ekmek, süt, mum. Bu akşam en çok mum sattım, mumun da mumu bitti.\"",
		"\"Dondurma dolabını açmayın!\" diye bağırıyor marketçi. Çocuk yine de açıyor; içerisi mum ışığında bir buzul mağarası.",
	],
}
const AZAMI: int = 3
const KAT: Array = ["kahve", "esnaf", "yemek", "market"]
const ESNAF: Array = ["yaya_esnaf_1", "yaya_esnaf_2", "yaya_esnaf_3", "bakkal"]
const KOMSU: Array = ["yaya_amca_1", "yaya_teyze_2", "yaya_amca_3", "beyaz_yaka", "yaya_teyze_1", "yaya_genc_2"]
const SOHBET: Dictionary = {
	"kahve": [
		"Çaycı tüpün vanasını çevirdi: \"Kahvenin elektriği gider, çay gitmez. Bu ocak 1994 depreminden kalma, hiçbir kesintiye boyun eğmedi.\"",
		"Okey masası kaldırıma taşınmış ama taşlar içeride kalmış. Amcalar boş masanın başında yine de kimin yendiğini tartışıyor.",
		"\"Televizyon yok, maç özeti yok, haberler yok\" dedi biri. Öteki: \"Oh be. Otuz yıldır ilk kez birbirimizle konuşuyoruz.\"",
	],
	"esnaf": [
		"Esnaf tabureye kuruldu: \"POS cihazı çalışmıyor abi. Veresiye defterini çıkardım, tozunu aldım. Defter geri döndü, nostalji.\"",
		"\"Kasa açılmıyor, çekmece elektrikli. Müşteriye para üstünü komşudan bozdurdum. Komşunun da kasası açılmıyor.\"",
		"\"BOĞAZDAŞ'ın SMS'i geldi: 'Planlı çalışma, 14.00'te gelir.' Saat 14.20. Planlı olan sadece SMS.\"",
	],
	"yemek": [
		"Lokantacı kapıya çıkmış: \"Buzdolabını açmıyoruz, soğuk kaçmasın. Müşteri ne istiyor? Kuru fasulye. Fasulye kuru zaten, sorun yok.\"",
		"\"Döner ocağı gazlı, döner dönüyor. Ama aspiratör elektrikli; mahalle bugün dönerin kokusunu bedava alıyor.\"",
		"Garson kapıda menüyü yelpaze yapmış: \"Klima yok, müşteri yok. Müşteri yok, bahşiş yok. Bahşiş yok, ben yokum.\"",
	],
	"market": [
		"Marketçi dondurma dolabının kapağına bant çekmiş: \"Açan erimişini öder.\" Altında küçük harflerle: \"Ama bugün yarı fiyat.\"",
		"\"Kasa elektrikli, barkod elektrikli, ben elektriksiz. Fiyatları ezbere söylüyorum; peynire kafadan 20 lira zam geldi.\"",
		"\"Modem gitti, bütün mahalle benim kapıda; 'abi şifren neydi' diye. Abi, modem de gitti.\"",
	],
}
const CAY: Array = [
	"Çaycı ince belli bardağı uzattı: \"Elektrik yok, fiyat aynı. Tüp de para.\" Çay tavşan kanı, şeker iki. (Enerji +8, −5 ₺)",
	"Tüpte demlenen çay elektriklinden güzel oluyormuş; çaycıya göre \"alev yumuşak, demlik daha sabırlı\". Haklı galiba. (Enerji +8, −5 ₺)",
]
const TUP: String = "\"Kaldırımda açık alev olmaz\" dedin. Çaycı yarım ağızla \"Haklısın abi\" deyip tüpü kapı eşiğine çekti, ocağı da arkasından. Çay yine demleniyor, ama artık yasal mesafeden. (Amir +1, Esnaf −1)"

var w = null
var _mat: StandardMaterial3D = null
var _root: Node3D = null
var _t: float = 0.0
var _an: float = 0.0
var _kurulu: bool = false
var _merkez: Vector2 = Vector2(1e9, 1e9)     # son kurulumda oyuncu (m)
var _gruplar: Array = []                    # {a: Vector2, k: String, v: String, mi: MeshInstance3D, tup_cek: bool}
var _kisiler: Array = []                    # [d, kip, sd]
var _buharlar: Array = []
var _tup_uyari_gun: int = -1
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _aksam: bool = false                    # v275 son kurulum akşam kesintisi mi
var _isiklar: Array = []                    # v275 [OmniLight3D, tohum]
var _alev_mat: StandardMaterial3D = null
var _son_otur: Dictionary = {}              # v275 _oturt'un son kurduğu model (çay dağıtımı için)
var _cirak: Dictionary = {}                 # v275 {d, n, tepsi, p, ev, hedefler, i, bekle}


func setup(world) -> void:
	w = world
	if not ENABLED:
		set_process(false)
		return
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.8
	_rng.seed = 2671
	_alev_mat = StandardMaterial3D.new()
	_alev_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_alev_mat.vertex_color_use_as_albedo = true
	_alev_mat.emission_enabled = true
	_alev_mat.emission = Color(1.0, 0.7, 0.3)
	_alev_mat.emission_energy_multiplier = 3.0


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.inside)


func _process(delta: float) -> void:
	if w == null or w.main == null:
		return
	_an += delta
	for k in _kisiler:
		KR.poz(k[0], String(k[1]), _an, float(k[2]))
	for li in _isiklar:
		var la: Array = li
		if is_instance_valid(la[0]):
			var sd: float = float(la[1])
			(la[0] as OmniLight3D).light_energy = 1.1 + 0.22 * sin(_an * 9.0 + sd) + 0.12 * sin(_an * 23.0 + sd * 3.1)
	if not _cirak.is_empty():
		_cirak_adim(delta)
	_t -= delta
	if _t > 0.0:
		return
	_t = 1.0
	var aksam_su_an: bool = AKSAM_ON and not EK.GUNDUZ_K and Game.hour() >= 17.0 and Game.hour() < 23.5
	var aktif: bool = EK.AKTIF and (EK.GUNDUZ_K or aksam_su_an)
	if not aktif:
		if _kurulu or _root != null:
			_temizle()
		return
	if _root != null:
		_root.visible = not _icerde()
	var me: Vector2 = w.main.player.position / PX
	if not _kurulu or _root == null or me.distance_to(_merkez) > 35.0 or _aksam != aksam_su_an:
		_temizle()
		_kur(me)


func _temizle() -> void:
	if _root != null and is_instance_valid(_root):
		_root.queue_free()
	_root = null
	_kurulu = false
	_gruplar.clear()
	_kisiler.clear()
	_buharlar.clear()
	_isiklar.clear()
	_cirak.clear()


func _kur(me: Vector2) -> void:
	_kurulu = true
	_merkez = me
	_aksam = not EK.GUNDUZ_K
	_root = Node3D.new()
	_root.name = "KesintiEsnaf"
	add_child(_root)
	if w.mekan == null or not w.mekan.has_method("_cerceve"):
		return
	var jen_a: Vector2 = Vector2(1e9, 1e9)
	if EK.JEN.has("a"):
		jen_a = EK.JEN["a"]
	var aday: Array = []
	for v0 in Game.venues:
		var v: Dictionary = v0
		var c: String = String(v.get("c", ""))
		if not KAT.has(c):
			continue
		var p: Vector2 = Game.venue_pos(v) / PX
		if p.distance_to(EK.MERKEZ) > EK.YARICAP * 0.95 or p.distance_to(me) > MENZIL_M:
			continue
		if p.distance_to(jen_a) < 5.0:
			continue
		# kahve önce gelsin (çaycı sahnesi), sonra yakınlık
		aday.append([p.distance_to(me) - (25.0 if c == "kahve" else 0.0), v])
	aday.sort_custom(func(x: Array, y: Array) -> bool: return float(x[0]) < float(y[0]))
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sf: SurfaceTool = SurfaceTool.new()        # v275 alevler (parlak)
	sf.begin(Mesh.PRIMITIVE_TRIANGLES)
	var alev_var: bool = false
	var n: int = 0
	var kahve_var: bool = false
	for e in aday:
		if n >= AZAMI:
			break
		var v: Dictionary = (e as Array)[1]
		var c: String = String(v.get("c", ""))
		if c == "kahve":
			if kahve_var:
				continue
			kahve_var = true
		_grup(st, v, c, n)
		if _aksam and AKSAM_ON:
			_mum_kur(st, sf, _gruplar[_gruplar.size() - 1], v, c == "kahve")
			alev_var = true
		n += 1
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 70.0
	_root.add_child(mi)
	if alev_var:
		var fm: MeshInstance3D = MeshInstance3D.new()
		fm.mesh = sf.commit()
		fm.material_override = _alev_mat
		fm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		fm.visibility_range_end = 90.0
		_root.add_child(fm)
	if DAGIT_ON:
		_cirak_kur()


func _grup(st: SurfaceTool, v: Dictionary, c: String, i: int) -> void:
	var cer: Dictionary = w.mekan._cerceve(v)
	var a: Vector2 = cer["a"]
	var f: Vector2 = cer["f"]           # binaya doğru; sokak -f
	var r: Vector2 = cer["r"]
	var g: Vector2 = a - f * 1.5        # kapının önü, kaldırım
	var id: int = int(v.get("id", 0))
	var gr: Dictionary = {"a": g, "k": c, "v": String(v.get("n", "")), "id": id, "f": f, "r": r}
	_gruplar.append(gr)
	# iki tabure, kapıya yaslı; sahibi birinde oturur, ötekinde komşu/müşteri
	var t1: Vector2 = g - r * 0.9 + f * 0.6
	var t2: Vector2 = g + r * 0.9 + f * 0.6
	for tp in [t1, t2]:
		var t3: Vector2 = tp
		_tabure(st, Vector3(t3.x, TR3.at(t3.x, t3.y), t3.y))
	var sahip: String = "cayci" if c == "kahve" else String(ESNAF[(id + i) % ESNAF.size()])
	var komsu: String = String(KOMSU[(id * 3 + i + Game.day) % KOMSU.size()])
	if c == "kahve":
		# çaycı ayakta ocağın başında; iki müşteri taburede çay içiyor
		var oc: Vector2 = g + r * 2.0 + (f * 1.15 if _tup_uyari_gun == Game.day else -f * 0.1)
		_ocak(st, Vector3(oc.x, TR3.at(oc.x, oc.y), oc.y), r, f)
		_kisi(sahip, oc - r * 0.75 - f * 0.1, r, "cay", 0.4)
		_oturt(komsu, t1, -f + r * 0.3, "cay", 1.1)
		gr["oc"] = oc
		_oturt(String(KOMSU[(id + 4) % KOMSU.size()]), t2, -f - r * 0.3, "cay", 2.3)
	else:
		_son_otur = {}
		_oturt(sahip, t1, -f + r * 0.4, "", 0.9)
		gr["sahip_d"] = _son_otur
		_kisi(komsu, g + r * 0.2 - f * 0.9, f + r * 0.4, "konus", 1.7)
		if i % 2 == 0:
			_kisi(String(KOMSU[(id + 2) % KOMSU.size()]), g + r * 1.6 - f * 0.6, -r + f * 0.2, "tel", 2.9)
		else:
			_oturt(String(KOMSU[(id + 5) % KOMSU.size()]), t2, -f - r * 0.4, "telefon", 2.9)
	if c == "market" or c == "esnaf":
		# kapı önünde elle yazılmış karton: "POS YOK / NAKİT"
		var kp: Vector2 = a - f * 0.35 + r * 0.5
		var ky: float = TR3.at(kp.x, kp.y)
		var r3: Vector3 = Vector3(r.x, 0.0, r.y)
		var f3: Vector3 = Vector3(f.x, 0.0, f.y)
		VM.box(st, Vector3(kp.x, ky + 1.25, kp.y), (r3 * 0.42 + f3 * 0.01).abs() + Vector3(0.0, 0.3, 0.0), Color(0.78, 0.66, 0.45))
		VM.box(st, Vector3(kp.x, ky + 1.32, kp.y) - f3 * 0.012, (r3 * 0.32 + f3 * 0.005).abs() + Vector3(0.0, 0.035, 0.0), Color(0.12, 0.1, 0.35))
		VM.box(st, Vector3(kp.x, ky + 1.2, kp.y) - f3 * 0.012, (r3 * 0.26 + f3 * 0.005).abs() + Vector3(0.0, 0.035, 0.0), Color(0.6, 0.08, 0.08))


# v275: akşam kesintisi — meyve kasası üstünde mum (kahvede gaz lambası) + titreyen sıcak nokta ışığı.
func _mum_kur(st: SurfaceTool, sf: SurfaceTool, gr: Dictionary, v: Dictionary, kahve: bool) -> void:
	var g: Vector2 = gr["a"]
	var f: Vector2 = gr["f"]
	var r: Vector2 = gr["r"]
	var kp: Vector2 = g - r * 1.8 + f * 0.7
	var y: float = TR3.at(kp.x, kp.y)
	var b: Vector3 = Vector3(kp.x, y, kp.y)
	var tahta: Color = Color(0.68, 0.53, 0.3)
	VM.box(st, b + Vector3(0.0, 0.17, 0.0), Vector3(0.5, 0.34, 0.36), tahta)
	VM.box(st, b + Vector3(0.0, 0.12, 0.0), Vector3(0.52, 0.04, 0.38), tahta.darkened(0.35))   # kasa çıtası
	var ust: float = 0.34
	var alev: Vector3
	if kahve:
		# gaz lambası: pirinç gövde, cam şişe (içi yanar), üstte kapak
		VM.box(st, b + Vector3(0.0, ust + 0.04, 0.0), Vector3(0.14, 0.08, 0.14), Color(0.72, 0.56, 0.22))
		VM.box(st, b + Vector3(0.0, ust + 0.1, 0.0), Vector3(0.07, 0.04, 0.07), Color(0.6, 0.46, 0.18))
		VM.box(sf, b + Vector3(0.0, ust + 0.21, 0.0), Vector3(0.085, 0.18, 0.085), Color(1.0, 0.82, 0.5))
		VM.box(st, b + Vector3(0.0, ust + 0.31, 0.0), Vector3(0.1, 0.025, 0.1), Color(0.25, 0.22, 0.2))
		alev = b + Vector3(0.0, ust + 0.22, 0.0)
	else:
		VM.box(st, b + Vector3(0.0, ust + 0.008, 0.0), Vector3(0.13, 0.016, 0.13), Color(0.85, 0.85, 0.87))   # tabak
		VM.box(st, b + Vector3(0.0, ust + 0.08, 0.0), Vector3(0.045, 0.13, 0.045), Color(0.96, 0.95, 0.9))     # mum
		VM.box(sf, b + Vector3(0.0, ust + 0.175, 0.0), Vector3(0.022, 0.055, 0.022), Color(1.0, 0.8, 0.35))   # alev
		alev = b + Vector3(0.0, ust + 0.175, 0.0)
	var li: OmniLight3D = OmniLight3D.new()
	li.position = alev + Vector3(0.0, 0.12, 0.0)
	li.light_color = Color(1.0, 0.68, 0.36)
	li.omni_range = 6.0 if kahve else 4.5
	li.omni_attenuation = 1.6
	li.light_energy = 1.1
	li.shadow_enabled = false
	_root.add_child(li)
	_isiklar.append([li, float(int(v.get("id", 0)) % 17)])


# v275: kahve çırağı tepsiyle komşu kapı önü gruplarına çay taşır.
func _cirak_kur() -> void:
	var kh: Dictionary = {}
	for g0 in _gruplar:
		if (g0 as Dictionary).has("oc"):
			kh = g0
			break
	if kh.is_empty():
		return
	var ka: Vector2 = kh["a"]
	var kf: Vector2 = kh["f"]
	var kr: Vector2 = kh["r"]
	var hed: Array = []
	for g1 in _gruplar:
		var o: Dictionary = g1
		if is_same(o, kh) or not o.has("sahip_d"):
			continue
		var dv: Vector2 = Vector2(o["a"]) - ka
		if dv.length() > 30.0:
			continue
		var ayni: bool = absf(dv.dot(kf)) < 3.0
		var karsi: bool = dv.dot(kf) < -3.0 and dv.dot(kf) > -22.0 and Vector2(o["f"]).dot(kf) < -0.6 and absf(dv.dot(kr)) < 10.0
		if ayni or karsi:
			hed.append(o)
	if hed.is_empty():
		return
	var nd: Node3D = KR.yukle(CIRAK)
	if nd == null:
		return
	_root.add_child(nd)
	var d: Dictionary = KR.hazirla(nd)
	if d.get("sk") == null:
		nd.queue_free()
		return
	var ev: Vector2 = ka + kr * 1.1 - kf * 0.4
	nd.position = Vector3(ev.x, TR3.at(ev.x, ev.y), ev.y)
	# tepsi: askılı pirinç tepsi + üç ince belli bardak (karakterin önünde, el hizasında; her kare konumlanır)
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	VM.box(st, Vector3(0.0, 0.0, 0.0), Vector3(0.3, 0.015, 0.3), Color(0.78, 0.62, 0.28))
	VM.box(st, Vector3(0.0, 0.17, 0.0), Vector3(0.012, 0.32, 0.012), Color(0.7, 0.56, 0.25))
	VM.box(st, Vector3(0.0, 0.33, 0.0), Vector3(0.08, 0.012, 0.012), Color(0.7, 0.56, 0.25))
	for k in 3:
		VM.box(st, Vector3(-0.08 + float(k) * 0.08, 0.045, 0.03 * float(k % 2)), Vector3(0.04, 0.075, 0.04), Color(0.62, 0.16, 0.06))
	var tm: MeshInstance3D = MeshInstance3D.new()
	tm.mesh = st.commit()
	tm.material_override = _mat
	tm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_root.add_child(tm)
	_cirak = {"d": d, "n": nd, "tepsi": tm, "p": ev, "ev": ev, "hed": hed, "i": 0, "bekle": 2.0, "don": false}


func _cirak_adim(delta: float) -> void:
	var c: Dictionary = _cirak
	var nd: Node3D = c["n"]
	var tm: MeshInstance3D = c["tepsi"]
	if not is_instance_valid(nd) or not is_instance_valid(tm):
		_cirak = {}
		return
	var d: Dictionary = c["d"]
	var p: Vector2 = c["p"]
	var hed: Array = c["hed"]
	var o: Dictionary = hed[int(c["i"]) % hed.size()]
	var hedef: Vector2 = c["ev"] if bool(c["don"]) else Vector2(o["a"]) - Vector2(o["f"]) * 0.2
	if float(c["bekle"]) > 0.0:
		c["bekle"] = float(c["bekle"]) - delta
		d["yuru"] = false
	else:
		var dv: Vector2 = hedef - p
		if dv.length() < 0.2:
			if bool(c["don"]):
				c["don"] = false
				c["i"] = int(c["i"]) + 1
				c["bekle"] = _rng.randf_range(5.0, 9.0)
			else:
				c["don"] = true
				c["bekle"] = 2.5
				var sd: Dictionary = o.get("sahip_d", {})
				if not sd.is_empty():
					sd["el"] = "cay"                 # esnafın elinde artık çay var
				if w.main.player.position.distance_to(Vector2(p.x, p.y) * PX) < 64.0 and not _icerde():
					Game.toast.emit("Kahvenin çırağı tepsiyle %s önüne geldi: \"Usta yolladı abi, elektrik yok ama çay var!\" Bardağı tabureye bıraktı, boşları topladı." % String(o["v"]))
		else:
			var st: float = minf(dv.length(), CIRAK_HIZ * delta)
			p += dv.normalized() * st
			c["p"] = p
			d["yuru"] = true
			nd.rotation.y = lerp_angle(nd.rotation.y, atan2(-dv.x, -dv.y), clampf(delta * 8.0, 0.0, 1.0))
	nd.position = Vector3(p.x, TR3.at(p.x, p.y), p.y)
	KR.poz(d, "tepsi", _an, 0.4)
	var yb: Basis = Basis(Vector3.UP, nd.rotation.y)
	tm.position = nd.position + yb * Vector3(0.16, 1.02, -0.36)
	tm.rotation.y = nd.rotation.y


func _tabure(st: SurfaceTool, p: Vector3) -> void:
	var ren: Color = Color(0.2, 0.3, 0.6) if int(absf(p.x * 7.0)) % 2 == 0 else Color(0.62, 0.2, 0.16)
	VM.box(st, p + Vector3(0.0, 0.4, 0.0), Vector3(0.34, 0.04, 0.34), ren)
	for o in [Vector2(-0.13, -0.13), Vector2(0.13, -0.13), Vector2(-0.13, 0.13), Vector2(0.13, 0.13)]:
		var ov: Vector2 = o
		VM.box(st, p + Vector3(ov.x, 0.19, ov.y), Vector3(0.03, 0.38, 0.03), ren.darkened(0.25))


func _ocak(st: SurfaceTool, p: Vector3, r: Vector2, f: Vector2) -> void:
	var r3: Vector3 = Vector3(r.x, 0.0, r.y)
	var f3: Vector3 = Vector3(f.x, 0.0, f.y)
	# mavi tüp (12 kg) — kutu yaklaşık silindir: iki çapraz kutu
	var tp: Vector3 = p + r3 * 0.5 + f3 * 0.2
	var mavi: Color = Color(0.16, 0.36, 0.72)
	VM.box(st, tp + Vector3(0.0, 0.28, 0.0), Vector3(0.3, 0.5, 0.22), mavi)
	VM.box(st, tp + Vector3(0.0, 0.28, 0.0), Vector3(0.22, 0.5, 0.3), mavi)
	VM.box(st, tp + Vector3(0.0, 0.56, 0.0), Vector3(0.16, 0.06, 0.16), mavi.darkened(0.2))
	VM.box(st, tp + Vector3(0.0, 0.62, 0.0), Vector3(0.05, 0.07, 0.05), Color(0.75, 0.62, 0.25))      # vana
	# hortum: tüpten ocağa, yerde
	var h0: Vector3 = tp + Vector3(0.0, 0.03, 0.0)
	var h1: Vector3 = p + Vector3(0.0, 0.03, 0.0)
	var uz: Vector3 = h1 - h0
	VM.box(st, (h0 + h1) * 0.5, Vector3(absf(uz.x) + 0.025, 0.025, absf(uz.z) + 0.025), Color(0.85, 0.4, 0.1))
	# üç ayaklı ocak
	for k in 3:
		var a: float = float(k) / 3.0 * TAU
		VM.box(st, p + Vector3(cos(a) * 0.16, 0.12, sin(a) * 0.16), Vector3(0.025, 0.24, 0.025), Color(0.15, 0.15, 0.15))
	VM.box(st, p + Vector3(0.0, 0.25, 0.0), Vector3(0.36, 0.03, 0.36), Color(0.18, 0.18, 0.18))
	VM.box(st, p + Vector3(0.0, 0.28, 0.0), Vector3(0.12, 0.03, 0.12), Color(0.35, 0.55, 1.0))          # mavi alev
	# ikili çaydanlık: altta büyük (su), üstte demlik
	VM.box(st, p + Vector3(0.0, 0.4, 0.0), Vector3(0.26, 0.2, 0.26), Color(0.78, 0.78, 0.8))
	VM.box(st, p + Vector3(0.0, 0.55, 0.0), Vector3(0.16, 0.12, 0.16), Color(0.82, 0.82, 0.84))
	VM.box(st, p + Vector3(0.0, 0.63, 0.0), Vector3(0.05, 0.04, 0.05), Color(0.1, 0.1, 0.1))
	VM.box(st, p + r3 * 0.17 + Vector3(0.0, 0.42, 0.0), Vector3(0.05, 0.04, 0.05) + (r3 * 0.06).abs(), Color(0.75, 0.75, 0.77))  # emzik
	# tepsi + bardaklar, tabure üstünde (ocağın yanında)
	var ts: Vector3 = p - r3 * 0.0 - f3 * 0.55
	_tabure(st, ts)
	VM.box(st, ts + Vector3(0.0, 0.43, 0.0), Vector3(0.3, 0.015, 0.3), Color(0.72, 0.6, 0.35))
	for k in 4:
		var o: Vector3 = r3 * (float(k % 2) * 0.12 - 0.06) + f3 * (float(k >> 1) * 0.12 - 0.06)
		VM.box(st, ts + o + Vector3(0.0, 0.475, 0.0), Vector3(0.04, 0.075, 0.04), Color(0.62, 0.16, 0.06))
	_buhar(p + Vector3(0.0, 0.66, 0.0))


func _buhar(p: Vector3) -> void:
	var b: CPUParticles3D = CPUParticles3D.new()
	b.amount = 14
	b.lifetime = 2.2
	b.position = p
	b.direction = Vector3(0.0, 1.0, 0.0)
	b.spread = 14.0
	b.initial_velocity_min = 0.25
	b.initial_velocity_max = 0.45
	b.gravity = Vector3(0.15, 0.05, 0.0)
	b.scale_amount_min = 0.6
	b.scale_amount_max = 1.6
	var qm: QuadMesh = QuadMesh.new()
	qm.size = Vector2(0.14, 0.14)
	var pm: StandardMaterial3D = StandardMaterial3D.new()
	pm.vertex_color_use_as_albedo = true
	pm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	qm.material = pm
	b.mesh = qm
	var gr: Gradient = Gradient.new()
	gr.set_color(0, Color(0.95, 0.95, 0.95, 0.45))
	gr.set_color(1, Color(0.95, 0.95, 0.95, 0.0))
	b.color_ramp = gr
	_root.add_child(b)
	_buharlar.append(b)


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


# Taburede oturan: kalça taburenin üstünde (0.46 m), el: "" / "cay" / "telefon" (karakter3d "koltuk" kipi).
func _oturt(ad: String, p: Vector2, bak: Vector2, el: String, sd: float) -> void:
	var nd: Node3D = KR.yukle(ad)
	if nd == null:
		return
	_root.add_child(nd)
	var d: Dictionary = KR.hazirla(nd)
	if d.get("sk") == null:
		nd.queue_free()
		return
	var fb: Vector2 = bak.normalized()
	var b: Basis = Basis(Vector3.UP, atan2(-fb.x, -fb.y))
	var hip: Vector3 = Vector3(p.x, TR3.at(p.x, p.y) + 0.46, p.y)
	nd.transform = Transform3D(b, hip - b * Vector3(d["hips0"]))
	d["el"] = el
	_kisiler.append([d, "koltuk", sd])
	_son_otur = d


# --- etkileşim ---
func _yakin() -> Dictionary:
	if w == null or w.main == null or not _kurulu or bool(w.main.car.driving) or _icerde():
		return {}
	var me: Vector2 = w.main.player.position / PX
	for gr in _gruplar:
		var g: Dictionary = gr
		if (g["a"] as Vector2).distance_to(me) < 3.2:
			return g
	return {}


func hud_prompt() -> Dictionary:
	var g: Dictionary = _yakin()
	if g.is_empty():
		return {}
	if _aksam:
		if String(g["k"]) == "kahve":
			return {"prompt": "Gaz lambası yanıyor, çay tüpte demleniyor", "prompt_sub": "E: sohbet · çay iç · tüp uyarısı", "prompt_key": "E"}
		return {"prompt": "Esnaf mum ışığında kapı önünde", "prompt_sub": "E: sohbet", "prompt_key": "E"}
	if String(g["k"]) == "kahve":
		return {"prompt": "Elektrik yok, çay tüpte demleniyor", "prompt_sub": "E: sohbet · çay iç · tüp uyarısı", "prompt_key": "E"}
	return {"prompt": "Esnaf kesintide kapı önüne çıkmış", "prompt_sub": "E: sohbet", "prompt_key": "E"}


func key_e() -> bool:
	var g: Dictionary = _yakin()
	if g.is_empty():
		return false
	var k: String = String(g["k"])
	var ops: Array = [{"t": "Sohbet et", "cb": _sohbet.bind(k)}]
	var baslik: String = "%s: elektrik gidince içerisi karanlık, kasa kilitli, buzdolabı sessiz. Esnaf tabureyi kapı önüne çekmiş, mahalleyi seyrediyor." % String(g["v"])
	if _aksam:
		baslik = "%s: vitrin karanlık, kepenk inmiyor. Esnaf meyve kasasının üstüne bir mum dikmiş, kapı önünde nöbette." % String(g["v"])
	if k == "kahve":
		baslik = "%s: televizyon kapalı, okey masası kaldırımda. Çaycı mavi tüpü kapının önüne çıkarmış, ocakta ikili çaydanlık fokurduyor." % String(g["v"])
		if _aksam:
			baslik = "%s: içerisi zifiri karanlık, kaldırımda bir gaz lambası. Amcalar lambanın etrafında, çaycı mavi alevin başında; sohbet televizyondan daha uzun sürüyor." % String(g["v"])
		ops.append({"t": "Bir çay iç (5 ₺)", "cb": _cay})
		if _tup_uyari_gun != Game.day:
			ops.append({"t": "Kaldırımda açık alev: tüpü uyar", "cb": _tup})
	w.main.menu.open(baslik, ops)
	return true


func _sohbet(k: String) -> void:
	Game.advance_minutes(2)
	var l: Array = SOHBET.get(k, SOHBET["esnaf"])
	if _aksam and AKSAM_ON:
		l = SOHBET_AKSAM.get(k, SOHBET_AKSAM["esnaf"])
	Game.toast.emit(String(l[_rng.randi() % l.size()]))


func _cay() -> void:
	Game.advance_minutes(4)
	Game.apply_fx({"para": -5})
	Game.energy = clampi(int(Game.energy) + 8, 0, 100)
	Game.stats_changed.emit()
	Game.toast.emit(String(CAY[_rng.randi() % CAY.size()]))


func _tup() -> void:
	_tup_uyari_gun = Game.day
	Game.advance_minutes(2)
	Game.apply_fx({"amir": 1, "esnaf": -1})
	Game.toast.emit(TUP)
	_kurulu = false                         # ocak kapı eşiğine çekilmiş hâliyle yeniden kurulur
	_t = 0.0
