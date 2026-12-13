extends RefCounted
# v128 F1: Karakter fabrikası modelleri (tools/karakter_fabrikasi.py → art/models/karakterler/<ad>.glb) için yükleyici ve
# koddan iskelet animasyonu. Animasyon dosyası yok: kemikler her kare Skeleton3D.set_bone_pose_rotation ile döner.
# Kemik eksenleri (fabrika kuralı): X'te + dönüş uzvu öne (−Z) salar; Z'de + dönüş sağ kolu (+X) dışa açar.
# Kipler: "dur" (nefes, baş çevirme), "yuru" (adım, kol salınımı), "sat" (eli öne uzatıp mal gösterir, ara ara
# el sallar), "kasa" (iki kol önde kasa tutar), "otur" (yere oturmuş, bacaklar önde, kupayı uzatır), "cay" (çay içer).
# "halay"/"oyna" (v206: düğün salonu), "it" (v130: simit arabası iter), "tasi" (v131: kasa taşır), "sur" (v132: direksiyonda), "koltuk"/"tutun" (v133: araç içi yolcu), "tepsi" (v136: çaycı), "olta"/"masa" (v143: köprü oltacısı, lokanta müşterisi — world3d/kopru_insan3d.gd). Kullanan: world3d/street_life3d.gd (yakındaki ~10 sokak satıcısı/dilenci),
# world3d/yaya_model3d.gd (yayalar, pazar, simitçi arabası). Uzakta eski MultiMesh gövde kalır.
# KAPATMA: ENABLED = false → hiçbir model yüklenmez, sokak hayatı eskisi gibi kutu gövdeyle çizilir.

const ENABLED: bool = true
const KLASOR: String = "res://art/models/karakterler/"
const AG = preload("res://world3d/ayak_golge3d.gd")   # v215: temas gölgesi kaydı
const KM = preload("res://world3d/karakter_malzeme.gd")   # v432 karakter malzemesi + gölge (KM.ENABLED)
const KEMIKLER: Array = ["hips", "spine", "chest", "neck", "head", "upperarm_L", "forearm_L", "hand_L",
	"upperarm_R", "forearm_R", "hand_R", "thigh_L", "shin_L", "foot_L", "thigh_R", "shin_R", "foot_R"]

static var _cache: Dictionary = {}
static var _mat: StandardMaterial3D = null


# Modeli yükle ve örnekle; yoksa null. Godot editörü .glb'yi içe aktardıysa PackedScene, değilse çalışma anında
# GLTFDocument ile okunur (ilk açılışta içe aktarma bitmemiş olabilir).
static func yukle(ad: String) -> Node3D:
	if not ENABLED:
		return null
	var yol: String = KLASOR + ad + ".glb"
	var ps = null
	if _cache.has(ad):
		ps = _cache[ad]
	else:
		if ResourceLoader.exists(yol):
			ps = load(yol)
		_cache[ad] = ps
	var n: Node3D = null
	if ps is PackedScene:
		n = (ps as PackedScene).instantiate() as Node3D
	elif FileAccess.file_exists(yol):
		var key: String = ad + "#gltf"
		if not _cache.has(key):
			var doc0: GLTFDocument = GLTFDocument.new()
			var gs0: GLTFState = GLTFState.new()
			_cache[key] = [doc0, gs0] if doc0.append_from_file(yol, gs0) == OK else []
		var pair: Array = _cache[key]
		if not pair.is_empty():
			n = (pair[0] as GLTFDocument).generate_scene(pair[1] as GLTFState) as Node3D
	if n == null:
		return null
	_boya(n)
	return n


static func _boya(n: Node) -> void:
	if _mat == null:
		_mat = StandardMaterial3D.new()
		_mat.vertex_color_use_as_albedo = true
		_mat.roughness = 0.9
	if n is MeshInstance3D:
		var mi: MeshInstance3D = n as MeshInstance3D
		if KM.ENABLED:
			mi.material_override = KM.malzeme()
			KM.kaydet(mi)
		else:
			mi.material_override = _mat
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = 60.0
	for c in n.get_children():
		_boya(c)


static func _iskelet(n: Node) -> Skeleton3D:
	if n is Skeleton3D:
		return n as Skeleton3D
	for c in n.get_children():
		var s: Skeleton3D = _iskelet(c)
		if s != null:
			return s
	return null


# Örnek durumunu kur: {"n", "sk", "b" (ad → kemik), "hips0"}.
static func hazirla(n: Node3D) -> Dictionary:
	var d: Dictionary = {"n": n, "sk": null, "b": {}, "hips0": Vector3.ZERO}
	if n == null:
		return d
	var sk: Skeleton3D = _iskelet(n)
	if sk == null:
		return d
	d["sk"] = sk
	var b: Dictionary = {}
	for nm in KEMIKLER:
		b[nm] = sk.find_bone(String(nm))
	d["b"] = b
	var hi: int = int(b["hips"])
	if hi >= 0:
		d["hips0"] = sk.get_bone_rest(hi).origin
	AG.ekle(n)
	return d


static func _r(d: Dictionary, nm: String, x: float, z: float = 0.0, y: float = 0.0) -> void:
	var i: int = int((d["b"] as Dictionary).get(nm, -1))
	if i < 0:
		return
	var q: Quaternion = Quaternion(Vector3.UP, y) * Quaternion(Vector3.RIGHT, x) * Quaternion(Vector3.BACK, z)
	(d["sk"] as Skeleton3D).set_bone_pose_rotation(i, q)


static func _hips(d: Dictionary, off: Vector3) -> void:
	var i: int = int((d["b"] as Dictionary).get("hips", -1))
	if i < 0:
		return
	(d["sk"] as Skeleton3D).set_bone_pose_position(i, Vector3(d["hips0"]) + off)


# v409 namaz evreleri (sn, poz). Kalça y 0 = ayakta (değişmez). Kemik açıları karakter3d eksen kuralıyla.
const NAMAZ_KIYAM: Array = [0.0, 0.0, 0.0, 0.0, 0.32, -0.18, 1.45, 0.12]
const NAMAZ_RUKU: Array = [1.42, 0.0, 0.05, 0.0, -1.05, 0.05, 0.05, -0.25]
const NAMAZ_SECDE: Array = [1.75, 0.46, 0.62, -2.15, -1.25, 0.12, 0.35, 0.45]
const NAMAZ_OTUR: Array = [0.08, 0.27, 1.5, -2.95, 0.55, 0.0, 0.35, 0.18]
const NAMAZ_SIRA: Array = [[14.0, "k"], [5.0, "r"], [2.5, "k"], [4.0, "s"], [2.2, "o"], [4.0, "s"],
	[14.0, "k"], [5.0, "r"], [2.5, "k"], [4.0, "s"], [2.2, "o"], [4.0, "s"], [12.0, "o"]]


static func _namaz_poz(t: float, h0: float) -> Array:
	var top: float = 0.0
	for e in NAMAZ_SIRA:
		top += float((e as Array)[0])
	var ph: float = fposmod(t, top)
	var onceki: String = String((NAMAZ_SIRA[NAMAZ_SIRA.size() - 1] as Array)[1])
	for e2 in NAMAZ_SIRA:
		var ea: Array = e2
		var sure: float = float(ea[0])
		if ph < sure:
			var k: float = smoothstep(0.0, 1.1, ph)          # 1,1 sn'de bir sonraki evreye geçiş
			var a: Array = _namaz_ev(onceki)
			var b: Array = _namaz_ev(String(ea[1]))
			var out: Array = []
			for i in a.size():
				var va: float = h0 if i == 1 and float(a[i]) <= 0.0 else float(a[i])   # kalça 0 = ayakta boyu
				var vb: float = h0 if i == 1 and float(b[i]) <= 0.0 else float(b[i])
				out.append(lerpf(va, vb, k))
			return out
		ph -= sure
		onceki = String(ea[1])
	var son: Array = NAMAZ_KIYAM.duplicate()
	son[1] = h0
	return son


static func _namaz_ev(c: String) -> Array:
	match c:
		"r":
			return NAMAZ_RUKU
		"s":
			return NAMAZ_SECDE
		"o":
			return NAMAZ_OTUR
	return NAMAZ_KIYAM


static func _dalga(t: float, per: float, sd: float) -> float:
	# 0..1 arası yumuşak "ara ara" darbesi (per sn'de bir, ~1.6 sn sürer)
	var ph: float = fposmod(t + sd * 7.3, per)
	return smoothstep(0.0, 0.4, ph) * (1.0 - smoothstep(1.2, 1.6, ph))


# Her kare: kip + zaman (sn) + tohum (kişiye özgü faz).
static func poz(d: Dictionary, kip: String, t: float, sd: float) -> void:
	if d.get("sk") == null:
		return
	var nefes: float = sin(t * 1.7 + sd) * 0.025
	var bak: float = sin(t * 0.31 + sd * 3.0) * 0.35
	# varsayılan: dik duruş
	var th_l: float = 0.0
	var th_r: float = 0.0
	var sh_l: float = 0.0
	var sh_r: float = 0.0
	var ua_l: Vector2 = Vector2(0.0, -0.07)          # (x öne, z dışa)
	var ua_r: Vector2 = Vector2(0.0, 0.07)
	var fa_l: float = 0.05
	var fa_r: float = 0.05
	var spine: float = 0.0
	var hips_off: Vector3 = Vector3.ZERO
	var head_x: float = 0.0
	match kip:
		"yuru":
			var ph: float = t * 6.0 + sd
			var s: float = sin(ph)
			th_l = s * 0.45
			th_r = -s * 0.45
			sh_l = -maxf(0.0, cos(ph)) * 0.7
			sh_r = -maxf(0.0, -cos(ph)) * 0.7
			ua_l.x = -s * 0.35
			ua_r.x = s * 0.35
			fa_l = 0.25
			fa_r = 0.25
			hips_off.y = absf(cos(ph)) * 0.03 - 0.02
			bak *= 0.3
		"sat":
			ua_l = Vector2(0.45, -0.12)
			fa_l = 1.05 + sin(t * 0.9 + sd) * 0.08
			var el: float = _dalga(t, 9.0, sd)
			ua_r = Vector2(0.1 + 2.3 * el, 0.07 + 0.35 * el)
			fa_r = 0.1 + 0.6 * el * (0.5 + 0.5 * sin(t * 9.0))
			spine = 0.04
		"it":
			# v130: araba iter — bacaklar yürür, iki kol önde sapı tutar, gövde hafif öne
			var ph2: float = t * 5.0 + sd
			var s2: float = sin(ph2)
			th_l = s2 * 0.38
			th_r = -s2 * 0.38
			sh_l = -maxf(0.0, cos(ph2)) * 0.6
			sh_r = -maxf(0.0, -cos(ph2)) * 0.6
			ua_l = Vector2(1.0, -0.04)
			ua_r = Vector2(1.0, 0.04)
			fa_l = 0.35
			fa_r = 0.35
			spine = 0.12
			hips_off.y = absf(cos(ph2)) * 0.02 - 0.02
			bak *= 0.2
		"kos":
			# v216: koşu — büyük adım, diz bükük, dirsekler 90°, gövde öne
			var ph5: float = t * 9.5 + sd
			var s5: float = sin(ph5)
			th_l = s5 * 0.75
			th_r = -s5 * 0.75
			sh_l = -maxf(0.0, cos(ph5)) * 1.25 - 0.15
			sh_r = -maxf(0.0, -cos(ph5)) * 1.25 - 0.15
			ua_l = Vector2(-s5 * 0.6, -0.1)
			ua_r = Vector2(s5 * 0.6, 0.1)
			fa_l = 1.45
			fa_r = 1.45
			spine = 0.14
			hips_off.y = absf(cos(ph5)) * 0.06 - 0.03
			bak *= 0.1
		"tel":
			# v216: yürürken telefonla konuşur — sağ el kulakta, sol kol sallanır
			var ph6: float = t * 5.6 + sd
			var s6: float = sin(ph6)
			th_l = s6 * 0.42
			th_r = -s6 * 0.42
			sh_l = -maxf(0.0, cos(ph6)) * 0.65
			sh_r = -maxf(0.0, -cos(ph6)) * 0.65
			ua_l.x = -s6 * 0.3
			fa_l = 0.3
			ua_r = Vector2(0.45, 0.32)
			fa_r = 2.35
			hips_off.y = absf(cos(ph6)) * 0.03 - 0.02
			bak = sin(t * 0.7 + sd) * 0.15
		"tasi":
			# v131: elinde kasa yürür (kasa kolları + yürüme bacakları)
			var ph3: float = t * 5.5 + sd
			var s3: float = sin(ph3)
			th_l = s3 * 0.35
			th_r = -s3 * 0.35
			sh_l = -maxf(0.0, cos(ph3)) * 0.55
			sh_r = -maxf(0.0, -cos(ph3)) * 0.55
			ua_l = Vector2(0.4, 0.08)
			ua_r = Vector2(0.4, -0.08)
			fa_l = 1.15
			fa_r = 1.15
			spine = -0.06
			hips_off.y = absf(cos(ph3)) * 0.02 - 0.02
			bak *= 0.2
		"sur":
			# v132: araç koltuğunda oturur, iki el direksiyonda. d["dir"] (-1..1) direksiyon dönüşü,
			# d["bas_y"] ek baş dönüşü (laf atarken arkaya bakar). Model kökü kalça koltukta olacak şekilde konur.
			var dr: float = float(d.get("dir", 0.0))
			th_l = 1.45
			th_r = 1.4
			sh_l = -1.35
			sh_r = -1.3
			spine = -0.05
			ua_l = Vector2(0.95 - dr * 0.25, -0.12)
			ua_r = Vector2(0.95 + dr * 0.25, 0.12)
			fa_l = 0.7
			fa_r = 0.7
			bak *= 0.15
			head_x = 0.0
		"koltuk":
			# v133: araç koltuğunda oturan yolcu (world3d/arac_yolcu3d.gd). Kök, kalça oturak üstünde olacak şekilde konur.
			# d["el"]: "" (eller kucakta), "telefon", "gazete", "uyu" (başı düşer, ara ara silkinip uyanır), "cam" (dışarı bakar;
			# baş açısı d["bas_y"]), "cay" (v134: çay yudumlar).
			th_l = 1.5
			th_r = 1.45
			sh_l = -1.4
			sh_r = -1.35
			spine = 0.04
			ua_l = Vector2(0.45, -0.1)
			ua_r = Vector2(0.45, 0.1)
			fa_l = 0.95
			fa_r = 0.95
			bak *= 0.4
			match String(d.get("el", "")):
				"telefon":
					ua_l = Vector2(0.35, -0.05)
					ua_r = Vector2(0.35, 0.05)
					fa_l = 1.7
					fa_r = 1.9 + sin(t * 2.3 + sd) * 0.05
					head_x = -0.4
					bak *= 0.2
				"gazete":
					ua_l = Vector2(0.75, -0.25)
					ua_r = Vector2(0.75, 0.25)
					fa_l = 1.0
					fa_r = 1.0
					head_x = -0.25
					bak = sin(t * 0.4 + sd) * 0.12
				"uyu":
					var uy: float = _dalga(t, 14.0, sd)
					head_x = -0.55 + sin(t * 0.45 + sd) * 0.06 + uy * 0.5
					bak = 0.25 * (1.0 - uy) * (1.0 if fmod(sd, 2.0) < 1.0 else -1.0)
					spine = 0.1
					ua_l = Vector2(0.3, -0.08)
					ua_r = Vector2(0.3, 0.08)
					fa_l = 0.7
					fa_r = 0.7
				"cam":
					bak *= 0.2
				"tespih":
					# v144: rıhtım bankındaki amca — sağ elde tespih çeker, denize bakar
					fa_r = 1.0 + sin(t * 3.2 + sd) * 0.06 + _dalga(t, 4.0, sd) * 0.2
					ua_r = Vector2(0.5, 0.06)
					spine = -0.04
				"cay":
					# v134: vapurda elinde ince belli bardak, ara ara yudumlar
					var cy: float = _dalga(t, 7.0, sd)
					ua_r = Vector2(0.4 + 0.35 * cy, 0.12)
					fa_r = 1.1 + 1.0 * cy
					head_x = 0.1 * cy
				"simit":
					# v298: rıhtım bankında simit koparıp yer (sol el kucakta simit tutar, sağ el ağza)
					var sm2: float = _dalga(t, 5.5, sd)
					ua_l = Vector2(0.55, -0.02)
					fa_l = 1.25
					ua_r = Vector2(0.45 + 0.45 * sm2, 0.1)
					fa_r = 1.0 + 1.1 * sm2
					head_x = -0.1 + 0.12 * sm2
		"tepsi":
			# v136: çaycı — ağır adımla yürür (d["yuru"] false ise durur), sağ el önde tepsiyi taşır, sol kol sallanır
			var ph4: float = t * 3.6 + sd
			var s4: float = sin(ph4) if bool(d.get("yuru", true)) else 0.0
			th_l = s4 * 0.32
			th_r = -s4 * 0.32
			sh_l = -maxf(0.0, cos(ph4)) * 0.5 * absf(s4)
			sh_r = -maxf(0.0, -cos(ph4)) * 0.5 * absf(s4)
			ua_r = Vector2(1.25, 0.05)
			fa_r = 0.35
			ua_l = Vector2(-s4 * 0.25, -0.08)
			fa_l = 0.2
			hips_off.y = absf(s4) * 0.015 - 0.01
			bak *= 0.3
		"tutun":
			# v133: ayakta, sağ el tavan kayışında/boruda. d["kol"] üst kol açısı (alçak tavanlı dolmuşta küçük),
			# ön kol yukarıyı gösterecek kadar bükülür; sol el aşağıda (poşet/çanta). Hafif ağırlık aktarımı.
			var kol: float = float(d.get("kol", 2.4))
			ua_r = Vector2(kol, 0.14)
			fa_r = clampf(PI - 0.15 - kol, 0.1, 1.4)
			ua_l = Vector2(0.08, -0.1)
			fa_l = 0.35
			var ag: float = sin(t * 0.6 + sd) * 0.5
			th_l = 0.04 + ag * 0.04
			th_r = -0.04 - ag * 0.04
			sh_l = -maxf(0.0, ag) * 0.08
			sh_r = -maxf(0.0, -ag) * 0.08
			hips_off.x = ag * 0.02
			bak *= 0.6
		"olta":
			# v143: köprüde oltacı — iki el önde (korkuluk üstünde) oltayı tutar, gözü suda; ara ara oltayı silkeler.
			# d["cek"] (0..1): balık çekerken kollar yukarı kalkar, gövde geriye yaslanır.
			var ck: float = float(d.get("cek", 0.0))
			var jig: float = sin(t * 1.3 + sd) * 0.04 + _dalga(t, 11.0, sd) * 0.18
			ua_l = Vector2(0.4 + 0.55 * ck, 0.1)
			ua_r = Vector2(0.4 + 0.55 * ck, -0.1)
			fa_l = 1.05 - 0.35 * ck + jig
			fa_r = 1.05 - 0.35 * ck + jig
			spine = 0.04 - 0.14 * ck
			head_x = 0.28 - 0.2 * ck
			var ag2: float = sin(t * 0.4 + sd) * 0.5
			th_l = 0.03 + ag2 * 0.03
			th_r = -0.03 - ag2 * 0.03
			hips_off.x = ag2 * 0.015
			bak *= 0.35
		"bank":
			# v419 E3: bankta/sandalyede oturur (kök, kalça oturakta olacak şekilde indirilir); eller dizlerde,
			# ara sıra öne eğilip etrafı seyreder.
			th_l = 1.5
			th_r = 1.5
			sh_l = -1.45
			sh_r = -1.4
			var eg: float = _dalga(t, 11.0, sd)
			spine = 0.06 + 0.12 * eg
			ua_l = Vector2(0.55 + 0.1 * eg, -0.1)
			ua_r = Vector2(0.55 + 0.1 * eg, 0.1)
			fa_l = 0.75
			fa_r = 0.75
			head_x = 0.05 - 0.1 * eg
			bak *= 1.4
		"masa":
			# v143: lokanta masasında oturur (kök, kalça sandalyede olacak şekilde konur); sol kol masada, sağ elle
			# çatalı ağzına götürür, arada karşısındakiyle konuşur.
			th_l = 1.5
			th_r = 1.45
			sh_l = -1.35
			sh_r = -1.3
			spine = 0.1
			ua_l = Vector2(0.75, -0.05)
			fa_l = 0.55
			var ym: float = _dalga(t, 5.5, sd)
			ua_r = Vector2(0.6 + 0.25 * ym, 0.08)
			fa_r = 1.0 + 1.0 * ym
			head_x = 0.18 - 0.22 * ym
			bak *= 0.6
		"simit":
			# v144: rıhtımda martıya simit atar — sol el önde poşet, sağ kol geriye kurulup öne-yukarı savurur
			var sp4: float = fposmod(t + sd * 5.0, 4.5)
			var kur: float = smoothstep(0.0, 0.6, sp4) * (1.0 - smoothstep(0.6, 0.75, sp4))
			var at: float = smoothstep(0.6, 0.85, sp4) * (1.0 - smoothstep(1.4, 2.2, sp4))
			ua_r = Vector2(-0.45 * kur + 1.9 * at, 0.1 + 0.1 * at)
			fa_r = 0.5 * kur + 0.15
			ua_l = Vector2(0.3, -0.12)
			fa_l = 0.95
			spine = -0.05 * at + 0.05 * kur
			head_x = -0.18
			bak *= 0.5
		"okey":
			# v146 İ1: kahvehanede okey/tavla masasında oturur — sol el istakada, sağ el ara ara taş çeker/atar
			th_l = 1.5
			th_r = 1.45
			sh_l = -1.35
			sh_r = -1.3
			spine = 0.14
			ua_l = Vector2(0.8, -0.15)
			fa_l = 0.7
			var ok: float = _dalga(t, 6.5, sd)
			ua_r = Vector2(0.8 + 0.35 * ok, 0.15 - 0.1 * ok)
			fa_r = 0.6 + 0.3 * ok
			head_x = 0.3
			bak *= 0.3
		"izgara":
			# v146 İ1: ocakbaşı ustası / börek kesen — ayakta, iki el tezgâhta, sağ el şişleri çevirir
			ua_l = Vector2(0.7, -0.1)
			fa_l = 0.9
			var iz: float = sin(t * 2.2 + sd)
			ua_r = Vector2(0.75 + 0.12 * iz, 0.1)
			fa_r = 0.85 + 0.25 * iz
			spine = 0.12
			head_x = 0.25
			bak *= 0.3
		"kasa":
			ua_l = Vector2(0.4, 0.08)
			ua_r = Vector2(0.4, -0.08)
			fa_l = 1.15
			fa_r = 1.15
			spine = -0.04
		"cay":
			var c: float = _dalga(t, 6.0, sd)
			ua_r = Vector2(0.35 + 0.5 * c, 0.1)
			fa_r = 1.3 + 0.9 * c
			head_x = -0.12 * c
		"konus":
			# v155: görev kişisi konuşurken — iki el anlatır, baş hafif sallanır
			var g: float = sin(t * 3.1 + sd)
			var g2: float = sin(t * 2.3 + sd * 1.7)
			ua_l = Vector2(0.35 + 0.15 * g2, -0.12)
			fa_l = 0.9 + 0.35 * maxf(0.0, g2)
			ua_r = Vector2(0.4 + 0.2 * g, 0.12)
			fa_r = 1.0 + 0.4 * maxf(0.0, g)
			head_x = sin(t * 4.0 + sd) * 0.06
			spine = 0.03
			bak *= 0.2
		"selam":
			# v155: el sallama — sağ kol yukarıda, önkol iki yana
			ua_r = Vector2(2.6, 0.3 + 0.22 * sin(t * 11.0))
			fa_r = 0.45 + 0.25 * sin(t * 11.0 + 0.8)
			head_x = -0.08
			bak *= 0.2
		"halay":
			# v206: halay — kollar yanda omuz hizasında (komşunun serçe parmağı), adım-vuruş-adım, omuzlar zıplar
			var hp: float = t * 4.4 + sd * 0.15
			var hs: float = sin(hp)
			th_l = maxf(0.0, hs) * 0.55
			th_r = maxf(0.0, -hs) * 0.22
			sh_l = -maxf(0.0, hs) * 0.75
			sh_r = -maxf(0.0, -hs) * 0.35
			ua_l = Vector2(0.2, -1.2 - 0.08 * absf(hs))
			ua_r = Vector2(0.2, 1.2 + 0.08 * absf(hs))
			fa_l = 0.35
			fa_r = 0.35
			hips_off.y = absf(hs) * 0.035 - 0.01
			spine = 0.06 * hs
			bak *= 0.2
		"oyna":
			# v206: pistte oyun havası — kollar havada, bilekler kıvrak, kalça iki yana
			var op: float = t * 3.6 + sd
			ua_l = Vector2(2.3 + 0.25 * sin(op), -0.45 - 0.15 * sin(op * 0.5))
			ua_r = Vector2(2.3 + 0.25 * sin(op + 1.4), 0.45 + 0.15 * sin(op * 0.5))
			fa_l = 0.7 + 0.35 * sin(op * 2.0)
			fa_r = 0.7 + 0.35 * sin(op * 2.0 + 1.0)
			th_l = 0.12 + 0.1 * sin(op)
			th_r = 0.12 - 0.1 * sin(op)
			sh_l = -0.25
			sh_r = -0.25
			hips_off = Vector3(sin(op) * 0.05, -0.04, 0.0)
			spine = 0.05
			head_x = sin(op * 2.0) * 0.05
		"namaz":
			# v409 L1-a: cemaatle namaz — kıyam (eller bağlı), rükû, secde, celse, secde, kalkış; 2 rekatta bir oturuş.
			# Herkes aynı t ile çağrılır → saf birlikte eğilir (imama uyar). Poz: [spine, kalça y, uyluk, baldır, kol x, kol z, önkol, baş]
			var np: Array = _namaz_poz(t, Vector3(d["hips0"]).y)
			spine = float(np[0])
			hips_off = Vector3(0.0, float(np[1]) - Vector3(d["hips0"]).y, 0.0)
			th_l = float(np[2])
			th_r = th_l
			sh_l = float(np[3])
			sh_r = sh_l
			ua_l = Vector2(float(np[4]), -float(np[5]))
			ua_r = Vector2(float(np[4]), float(np[5]))
			fa_l = float(np[6])
			fa_r = fa_l
			head_x = float(np[7])
			nefes *= 0.4
			bak = 0.0
		"otur":
			hips_off = Vector3(0.0, -(Vector3(d["hips0"]).y - 0.15), 0.0)
			th_l = 1.5
			th_r = 1.45
			sh_l = 0.0
			sh_r = -0.08
			spine = 0.22
			ua_l = Vector2(0.55, -0.1)
			fa_l = 0.85
			var k: float = _dalga(t, 7.0, sd)
			ua_r = Vector2(0.45 + 0.55 * k, 0.12)
			fa_r = 0.8 - 0.4 * k
			head_x = 0.12 - 0.1 * k
			bak *= 0.5
	_hips(d, hips_off)
	_r(d, "spine", spine + nefes * 0.5)
	_r(d, "chest", nefes)
	_r(d, "neck", 0.0, 0.0, bak * 0.4)
	_r(d, "head", head_x, 0.0, bak * 0.6 + float(d.get("bas_y", 0.0)))
	_r(d, "thigh_L", th_l)
	_r(d, "thigh_R", th_r)
	_r(d, "shin_L", sh_l)
	_r(d, "shin_R", sh_r)
	_r(d, "foot_L", 0.0)
	_r(d, "foot_R", 0.0)
	_r(d, "upperarm_L", ua_l.x, ua_l.y)
	_r(d, "upperarm_R", ua_r.x, ua_r.y)
	_r(d, "forearm_L", fa_l)
	_r(d, "forearm_R", fa_r)
