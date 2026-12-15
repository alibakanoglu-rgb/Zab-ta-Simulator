extends RefCounted
# v455: Kilise yapı türü (Aya İrini, Kumkapı Meryem Ana, Kuzguncuk Surp Krikor Lusavoriç).
# Yerleşim, karo açma, kapıya taşıma ve çarpışma camiyle ortak (world3d/cami_plan.gd; ölçüler data/camiler.json,
# kayıtta "tur": "kilise"). Yerel +Z = apsis yönü (doğu; tabloda "yon"), -Z = batı cephesi, narteks ve atrium.
# Gövde: üç nefli bazilika kutusu, kırma/beşik çatı (PrismMesh), çokgen apsis + yarım kubbe, yan duvarlarda
# iki sıra kemerli pencere (galeri katı), batı cephesinde çift kanatlı kapı ve gül pencere; "D" > 0 ise
# yüksek kasnaklı kubbe (Aya İrini: 20 pencereli kasnak, haç kollarında beşik çatılar, batıda basık ikinci kubbe);
# "can" > 0 ise batı köşesinde açık çan katlı kule ("can_cift": iki köşede, "can_kubbe": piramit yerine çinko kubbe, v470); "avlu" varsa revaklı atrium (tek eğimli revak çatısı).
# KAPATMA: ENABLED = false → kilise kayıtları cami sayılmaz, yerlerinde eski taş blok kalır.

const ENABLED: bool = true
const AZ = preload("res://world3d/avlu_zemin3d.gd")
const RENK: Dictionary = {"tas": Color(0.84, 0.8, 0.72), "tugla": Color(0.66, 0.43, 0.34),
	"siva": Color(0.86, 0.83, 0.76), "beyaz": Color(0.9, 0.88, 0.84)}
const KIREMIT: Color = Color(0.6, 0.32, 0.23)
const KURSUN: Color = Color(0.52, 0.58, 0.63)
const CAM: Color = Color(0.2, 0.26, 0.3)
# v477 vitray: yan pencereler ve gül pencere renkli kurşunlu cam (cami_malzeme.gd → world3d/vitray.gdshader).
# KAPATMA: VITRAY_ON = false → düz koyu cam (v455).
const VITRAY_ON: bool = true
const VITRAY: Color = Color(0.21, 0.25, 0.31)
const TAS_BANT: Color = Color(0.82, 0.78, 0.7)
const AHSAP: Color = Color(0.3, 0.18, 0.1)
const ALTIN: Color = Color(0.78, 0.64, 0.3)
const DEMIR: Color = Color(0.1, 0.1, 0.11)


static func _b(L, c: Vector3, sz: Vector3, col: Color) -> MeshInstance3D:
	return L._add(L._box(sz), c, col)


# Beşik/kırma çatı: sırt yerel Z boyunca; c = saçak seviyesinin ortası.
static func _cati(L, c: Vector3, en: float, boy: float, yuk: float, col: Color, yaw: float) -> void:
	var pm: PrismMesh = PrismMesh.new()
	pm.size = Vector3(en, yuk, boy)
	var mi: MeshInstance3D = L._add(pm, c + Vector3(0, yuk * 0.5, 0), col)
	mi.rotation.y = yaw


static func _hac(L, c: Vector3, h: float, col: Color) -> void:
	_b(L, c + Vector3(0, h * 0.5, 0), Vector3(h * 0.12, h, h * 0.12), col)
	_b(L, c + Vector3(0, h * 0.68, 0), Vector3(h * 0.55, h * 0.12, h * 0.12), col)


# Kemerli pencere: c = dış yüz merkezi, ry = yüzün bakış yönü (0: +Z).
static func _pencere(L, c: Vector3, ry: float, gen: float, yuk: float, kemer: Color) -> void:
	var dis: Vector3 = Vector3(sin(ry), 0.0, cos(ry))
	var cc: Color = VITRAY if VITRAY_ON else CAM
	var w0: MeshInstance3D = _b(L, c, Vector3(gen, yuk, 0.14), cc)
	w0.rotation.y = ry
	var cy: CylinderMesh = L._cyl(gen * 0.5, gen * 0.5, 0.14, 10)
	var k: MeshInstance3D = L._add(cy, c + Vector3(0, yuk * 0.5, 0) + dis * 0.01, cc)
	k.rotation = Vector3(PI * 0.5, ry, 0.0)
	var t: MeshInstance3D = _b(L, c + Vector3(0, yuk * 0.5 + gen * 0.5 + 0.12, 0) + dis * 0.05, Vector3(gen + 0.5, 0.24, 0.16), kemer)
	t.rotation.y = ry


static func govde(L, s: Dictionary) -> void:
	var w: float = float(s["w"])
	var d: float = float(s["d"])
	var z0: float = float(s["z0"])
	var dD: float = float(s["D"])
	var H: float = float(s["H"])
	var col: Color = RENK.get(String(s["renk"]), RENK["tas"])
	if String(s["renk"]) == "siva" or String(s["renk"]) == "beyaz":   # v474: her kiliseye kendi sıva tonu (ayrı malzeme, ayrı dip nemi kotu)
		var hs: int = absi(hash(str(s.get("_kaynak", "")) + str(s["w"]) + str(s["d"])))
		col = Color(col.r + float(hs % 7 - 3) * 0.006, col.g + float((hs / 7) % 7 - 3) * 0.005, col.b + float((hs / 49) % 7 - 3) * 0.006)
	var cati_col: Color = KURSUN if String(s.get("cati_renk", "kiremit")) == "kursun" else KIREMIT
	var duvar: float = float(s.get("duvar", 0.0))
	if duvar <= 0.0:
		duvar = clampf(w * 0.55, 8.0, 18.0)
	var cati_h: float = clampf(w * 0.22, 2.5, 7.0)
	var bati: float = z0 - d * 0.5
	var dogu: float = z0 + d * 0.5
	# temel (eğimli zeminde boşluk kalmasın) + gövde + saçak + taş bantlar
	_b(L, Vector3(0, -1.0, z0), Vector3(w + 0.6, 2.0, d + 0.6), col.darkened(0.12))
	_b(L, Vector3(0, duvar * 0.5, z0), Vector3(w, duvar, d), col)
	_b(L, Vector3(0, duvar + 0.2, z0), Vector3(w + 0.8, 0.4, d + 0.8), col.darkened(0.12))
	if String(s["renk"]) == "tugla":
		for by in [duvar * 0.33, duvar * 0.66]:
			_b(L, Vector3(0, by, z0), Vector3(w + 0.08, 0.5, d + 0.08), TAS_BANT)
	# yan duvar pencereleri: alt sıra (yan nefler) + üst sıra (galeri)
	var nw: int = maxi(3, int(d / 5.5))
	var gp: float = clampf(duvar * 0.11, 1.1, 1.8)
	for i in nw:
		var z: float = bati + d * (float(i) + 0.5) / float(nw)
		for xs in [-1.0, 1.0]:
			var ry: float = PI * 0.5 * float(xs)
			var x: float = float(xs) * (w * 0.5 + 0.02)
			_pencere(L, Vector3(x, duvar * 0.3, z), ry, gp, duvar * 0.2, col.darkened(0.2))
			if duvar >= 10.0:
				_pencere(L, Vector3(x, duvar * 0.68, z), ry, gp, duvar * 0.17, col.darkened(0.2))
	# çatı: kubbeli kilisede haç kollarında beşik çatılar, yoksa boydan boya kırma çatı
	if dD > 0.0:
		var kz: float = z0 + d * 0.08
		var kol: float = dD + 4.0
		_cati(L, Vector3(0, duvar + 0.4, z0), kol, d, cati_h, cati_col, 0.0)
		_cati(L, Vector3(0, duvar + 0.4, kz), kol, w, cati_h, cati_col, PI * 0.5)
		var r: float = dD * 0.5
		var kb: float = maxf(duvar + cati_h, H - r)              # kubbe tabanı (kasnak üstü)
		var drum: float = maxf(2.0, kb - duvar - 0.4)
		_b(L, Vector3(0, duvar + 0.4 + cati_h * 0.5, kz), Vector3(dD + 2.0, cati_h + 0.8, dD + 2.0), col.darkened(0.05))
		L._add(L._cyl(r * 1.04, r * 1.08, drum, 20), Vector3(0, kb - drum * 0.5, kz), col)
		var nk: int = int(s.get("pencere", 20))
		for i in nk:
			var a: float = (float(i) + 0.5) / float(nk) * TAU
			var wm: MeshInstance3D = _b(L, Vector3(sin(a) * r * 1.08, kb - drum * 0.45, kz + cos(a) * r * 1.08), Vector3(TAU * r / float(nk) * 0.42, drum * 0.5, 0.16), CAM)
			wm.rotation.y = a
		L._add(L._dome(r), Vector3(0, kb, kz), cati_col)
		if bool(s.get("hac", true)):
			_hac(L, Vector3(0, kb + r, kz), 2.4, ALTIN)
		if bool(s.get("ikinci", false)):                          # batıda basık, yayvan ikinci kubbe
			var r2: float = dD * 0.42
			var mz: float = z0 - d * 0.22
			L._add(L._cyl(r2 * 1.02, r2 * 1.05, 1.4, 16), Vector3(0, duvar + cati_h + 0.7, mz), col)
			var d2: MeshInstance3D = L._add(L._dome(r2), Vector3(0, duvar + cati_h + 1.4, mz), cati_col)
			d2.scale = Vector3(1.0, 0.45, 1.25)
	else:
		_cati(L, Vector3(0, duvar + 0.4, z0), w + 0.9, d + 0.9, cati_h, cati_col, 0.0)
		if bool(s.get("hac", true)):
			_hac(L, Vector3(0, duvar + 0.4 + cati_h, dogu - 1.0), 1.8, DEMIR)
	# apsis: dışta çokgen (altıgen yarısı), yarım kubbe örtü, üç pencere
	var ar: float = clampf(w * 0.24, 3.0, 8.0)
	var ah: float = duvar * 0.72
	L._add(L._cyl(ar, ar, ah, 6), Vector3(0, ah * 0.5, dogu), col)
	var ad0: MeshInstance3D = L._add(L._dome(ar), Vector3(0, ah, dogu), cati_col)
	ad0.scale = Vector3(1.0, 0.55, 1.0)                     # apsis örtüsü basık yarım kubbe
	for j in 3:
		var aa: float = (float(j) - 1.0) * 0.9
		_pencere(L, Vector3(sin(aa) * (ar * 0.9 + 0.05), ah * 0.5, dogu + cos(aa) * (ar * 0.9 + 0.05)), aa, 1.2, ah * 0.32, col.darkened(0.2))
	# batı cephesi: kapı + gül pencere
	var kg: float = clampf(w * 0.12, 2.2, 3.6)
	var ky: float = clampf(duvar * 0.32, 3.2, 5.0)
	_b(L, Vector3(0, ky * 0.5, bati - 0.12), Vector3(kg + 1.0, ky + 0.8, 0.3), col.darkened(0.18))
	for xs2 in [-1.0, 1.0]:
		_b(L, Vector3(float(xs2) * kg * 0.25, ky * 0.5 - 0.2, bati - 0.3), Vector3(kg * 0.48, ky - 0.4, 0.12), AHSAP)
	var gul: MeshInstance3D = L._add(L._cyl(ky * 0.38, ky * 0.38, 0.18, 16), Vector3(0, ky + 2.4, bati - 0.12), VITRAY if VITRAY_ON else CAM)
	gul.rotation.x = PI * 0.5
	# çan kulesi: batı köşesinde kare gövde, açık çan katı, piramit külah, haç
	var can: float = float(s.get("can", 0.0))
	var yanlar: Array = [1.0, -1.0] if bool(s.get("can_cift", false)) else [1.0]
	if can > 0.0:
		for yn in yanlar:
			var ke: float = clampf(can * 0.17, 3.6, 5.5)
			var kx: float = float(yn) * (w * 0.5 - ke * 0.5)
			var kc: Vector3 = Vector3(kx, 0, bati - ke * 0.5 + 0.4)
			var govde_h: float = can * 0.68
			_b(L, kc + Vector3(0, govde_h * 0.5, 0), Vector3(ke, govde_h, ke), col)
			_b(L, kc + Vector3(0, govde_h + 0.2, 0), Vector3(ke + 0.5, 0.4, ke + 0.5), col.darkened(0.12))
			var ckh: float = can * 0.17
			for cx in [-1.0, 1.0]:
				for cz in [-1.0, 1.0]:
					_b(L, kc + Vector3(float(cx) * (ke * 0.5 - 0.35), govde_h + 0.4 + ckh * 0.5, float(cz) * (ke * 0.5 - 0.35)), Vector3(0.7, ckh, 0.7), col)
			L._add(L._cyl(ke * 0.18, ke * 0.2, ke * 0.3, 10), kc + Vector3(0, govde_h + 0.4 + ckh * 0.55, 0), ALTIN.darkened(0.3))   # çan
			_b(L, kc + Vector3(0, govde_h + 0.6 + ckh, 0), Vector3(ke + 0.4, 0.4, ke + 0.4), col.darkened(0.12))
			var kulah_h: float = can - govde_h - ckh - 0.8
			if bool(s.get("can_kubbe", false)):                  # neoklasik kule: kasnak + çinko kubbe
				var kr: float = ke * 0.42
				L._add(L._cyl(kr, kr, 1.2, 12), kc + Vector3(0, govde_h + 1.4 + ckh, 0), col)
				L._add(L._dome(kr), kc + Vector3(0, govde_h + 2.0 + ckh, 0), KURSUN)
				_hac(L, kc + Vector3(0, govde_h + 2.0 + ckh + kr, 0), 1.4, DEMIR)
			else:
				var kul: MeshInstance3D = L._add(L._cyl(0.05, ke * 0.72, kulah_h, 4), kc + Vector3(0, govde_h + 0.8 + ckh + kulah_h * 0.5, 0), cati_col)
				kul.rotation.y = PI * 0.25
				_hac(L, kc + Vector3(0, can, 0), 1.6, DEMIR)
	# atrium: üç yanı revaklı, tek eğimli revak çatısı; ön duvarda kapı aralığı
	var av: Array = s["avlu"]
	if av.size() == 2:
		var aw: float = float(av[0])
		var ad: float = float(av[1])
		var sc: float = float(s["sc"])
		var ac: Vector3 = Vector3(0, 0, bati - sc - ad * 0.5)
		var t: float = 1.0
		var hh: float = 6.0
		AZ.kur(L, ac, aw, ad, t, col)
		var seg: float = (aw - 6.0) * 0.5
		for sg in [-1.0, 1.0]:
			_b(L, ac + Vector3(float(sg) * (3.0 + seg * 0.5), hh * 0.5 - 1.0, -ad * 0.5), Vector3(seg, hh + 2.0, t), col)
		for xs3 in [-1.0, 1.0]:
			_b(L, ac + Vector3(float(xs3) * aw * 0.5, hh * 0.5 - 1.0, 0), Vector3(t, hh + 2.0, ad), col)
		if sc > 0.0:                                                  # narteks
			_b(L, Vector3(0, duvar * 0.4, bati - sc * 0.5), Vector3(w + 2.0, duvar * 0.8, sc), col.darkened(0.04))
			_cati(L, Vector3(0, duvar * 0.8, bati - sc * 0.5), sc + 0.6, w + 2.6, 1.6, cati_col, PI * 0.5)
		var pd: float = 4.5
		var nc: int = maxi(4, int(ad / 3.6))
		for xs4 in [-1.0, 1.0]:
			var rx: float = float(xs4) * (aw * 0.5 - t * 0.5 - pd)
			for i in nc + 1:
				var cz2: float = -ad * 0.5 + pd + (ad - 2.0 * pd) * float(i) / float(nc)
				L._add(L._cyl(0.28, 0.32, hh - 1.2, 8), ac + Vector3(rx, (hh - 1.2) * 0.5, cz2), RENK["beyaz"])
			var rc: MeshInstance3D = _b(L, ac + Vector3(rx + float(xs4) * pd * 0.5, hh - 0.6, 0), Vector3(pd + 0.8, 0.35, ad - 2.0 * pd + 1.0), cati_col)
			rc.rotation.z = -0.18 * float(xs4)
