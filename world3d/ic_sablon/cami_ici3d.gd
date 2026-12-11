extends RefCounted
# v382 L1-a: Cami içi. Adında "Camii" geçen simge yapılar (ve Ayasofya) — avludaki kapı noktasında E ile girilir.
# Ölçü data/camiler.json'dan (cami_plan.spec): harim genişliği/derinliği, kubbe çapı D ve tepe yüksekliği H gerçek.
#  * Oda: harim w x d (en çok 64 m); kubbe merkezi harimin ortasında. Duvar yüksekliği hw = H - D/2 - 2 (2 m kasnak),
#    tavanda kubbe kadar kare açıklık; köşelerde pandantif halkası, 2 m kasnakta pencere dizisi, üstte yarım küre kubbe.
#    Kubbe içi kalem işi gölgelendiriciyle: tepede göbek madalyonu, 16 dilim rumi motifi, eteğinde yazı kuşağı.
#    Çatılı küçük camilerde (cati) kubbe yok: ahşap tavan.
#  * Dört fil ayağı (kubbe köşelerinde), kıble duvarında mermer mihrap (mukarnas başlık, iki şamdan), mihrabın
#    sağında 14 basamaklı minber ve külahlı köşkü, solda vaaz kürsüsü, yan duvarda müezzin mahfili, kapıda ayakkabılık.
#  * Halı kırmızı, kıble duvarına paralel saf çizgileri 1.2 m arayla. Kubbenin altında 4.2 m'de avize çemberi
#    (demir halka, cam kandiller, kubbeye çıkan zincirler). Yan duvarlarda iki sıra pencere (alt sıra çini kuşağı).
#  * Görevli kapı yanında (E: dinlen / kubbe bilgisi / bağış), birkaç ziyaretçi dolaşır; yüksek sesle konuşan olmaz.
# Bağlantı: data/ic_mekan.json "cami" + ic_temel3d.gd TURLER. Tavan açıklığı mekan_ici3d._oda'da (t._kubbe_r).
# KAPATMA: ENABLED = false → camiye girilmez (eskisi gibi dışarıdan bakılır).

const ENABLED: bool = true
const CP = preload("res://world3d/cami_plan.gd")
const CMI = preload("res://world3d/ic_sablon/cami_malzeme_ic.gd")
const CMF = preload("res://world3d/ic_sablon/cami_mahfil_ic.gd")   # v416 kadınlar mahfili (CMF.ENABLED)
const CYI = preload("res://world3d/ic_sablon/cami_yarim_ic.gd")   # v415 yarım kubbeler (CYI.ENABLED)
const AYA = preload("res://world3d/ic_sablon/ayasofya_ic.gd")   # v412 Ayasofya altın kubbe + hat levhaları (AYA.ENABLED)
const CIS = preload("res://world3d/ic_sablon/cami_isik_ic.gd")   # v406 pencereden süzülen gün ışığı (CIS.ENABLED)
const GOREVLI_P: Vector2 = Vector2(2.4, 2.0)
const LAF: Array = ["(fısıltıyla) Bak, kubbede yazı var. — Okuyabiliyor musun? — Hayır ama güzel.",
	"Telefonu sessize aldın mı? — Aldım. — Titreşimi de kapat, halı titriyor.",
	"Ayakkabılarımı hangi rafa koymuştum? Hepsi siyah, hepsi kırk iki.",
	"Şu avize çemberini kim temizliyor acaba? — Kubbe kadar sabır lazım."]
const SOHBET: Array = ["\"Zabıta bey, bu kubbe dört yüz yıldır deprem görüyor, hâlâ dimdik. Bizim apartmanın balkonu geçen kış düştü.\"",
	"\"Mimar Sinan kubbenin sesini bile hesaplamış derler; imam fısıldasa arka safta duyulurmuş.\"",
	"\"Turist hanım başını örtmek için şal istedi, verdik; çıkarken şalı katlayıp teşekkür etti. Biz de şaşırdık.\""]

# v409 L1-a: namaz vakitlerinde cemaat (İstanbul, Aralık; dakika). Vakitten 5 dk önce - 22 dk sonra harimde saflar.
const NAMAZ_ON: bool = true
const VAKIT: Array = [[405, "sabah"], [785, "öğle"], [920, "ikindi"], [1060, "akşam"], [1150, "yatsı"]]
const NAMAZ_LAF: Array = ["(Cemaat namazda; kubbenin altında yalnız imamın sesi yankılanıyor.)",
	"(Arka safta bir telefon titredi; sahibi kıpkırmızı oldu, ama kıpırdamadı.)",
	"(Saflar birlikte eğildi; halının üstünde bir hışırtı dalgası gitti geldi.)",
	"(Kapının yanındaki turist çift fısıldamayı bıraktı; telefonlarını da indirdiler.)"]
var _namaz: String = ""
var _sp: Dictionary = {}
var _isik = null
var _aya: bool = false


static func acik_ozel(_v: Dictionary) -> bool:
	return false


func kur(t, st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool) -> void:
	var n: String = String(t._v.get("n", ""))
	_sp = CP.spec(n, int(t._v.get("t", 2)))
	_aya = AYA.aktif(n)
	var w: float = clampf(float(_sp["w"]), 14.0, 64.0)
	var d: float = clampf(float(_sp["d"]), 14.0, 64.0)
	var cati: bool = bool(_sp["cati"])
	var r: float = 0.0 if cati else minf(float(_sp["D"]) * 0.5, minf(w, d) * 0.5 - 2.0)
	var hw: float = clampf(w * 0.3, 6.0, 10.0) if cati else maxf(9.0, float(_sp["H"]) - r - 2.0)
	var dc: float = d * 0.5
	var x0: float = -w * 0.5
	var x1: float = w * 0.5
	var hali: Color = Color(0.62, 0.13, 0.11)
	t._kubbe_r = r
	# v390: halı tek parça (1.2 m damalı karolar yandan ışık alıp kırmızı-siyah ızgara gibi görünüyordu)
	t._oda(st, gl, wn, x0, x1, d, hw, hali, hali, Color(0.93, 0.9, 0.82), Color(0.72, 0.8, 0.88), 2.6,
		Color(0.55, 0.38, 0.22) if cati else Color(0.9, 0.86, 0.76), maxf(w, d) + 1.0)
	t._kubbe_r = 0.0
	# halı: saf çizgileri (kıble duvarına paralel) ve kenar bordürü
	var z: float = 2.2
	while z < d - 3.0:
		t._b(st, x0, 0.0, z, x1, 0.004, z + 0.08, Color(0.5, 0.09, 0.08))     # v390: koyu kırmızı saf şeridi
		t._b(st, x0, 0.0, z + 0.08, x1, 0.004, z + 0.1, Color(0.78, 0.6, 0.3))  # ince altın kenar
		z += 1.2
	t._b(st, x0, 0.0, 0.0, x1, 0.007, 0.35, Color(0.15, 0.2, 0.4))
	# çini kuşağı üstünde rumi bordür (lambri üstü)
	for side in [x0 + 0.04, x1 - 0.06]:
		t._b(st, float(side), 2.6, 0.5, float(side) + 0.02, 2.75, d - 0.5, Color(0.12, 0.3, 0.55))
	# pencereler: iki sıra, yan duvarlar + kıble duvarı (mihrap çevresi boş)
	var ust1: float = minf(hw - 3.0, 9.0)
	for row in [[2.9, 4.9], [ust1, ust1 + 2.4]]:
		var y0: float = float(row[0])
		var y1: float = float(row[1])
		var zz: float = 3.0
		while zz < d - 2.0:
			t._b(wn, x0 + 0.005, y0, zz, x0 + 0.03, y1, zz + 1.3, Color.WHITE)
			t._b(wn, x1 - 0.03, y0, zz, x1 - 0.005, y1, zz + 1.3, Color.WHITE)
			zz += 3.6
		var xx: float = x0 + 2.0
		while xx < x1 - 2.0:
			if absf(xx + 0.65) > 4.5:
				t._b(wn, xx, y0, d - 0.03, xx + 1.3, y1, d - 0.005, Color.WHITE)
			xx += 3.6
	# fil ayakları ve kubbe
	if r > 0.0:
		var ps: float = clampf(r * 0.32, 1.4, 6.5)
		for sx in [-1.0, 1.0]:
			for sz in [-1.0, 1.0]:
				var cx: float = float(sx) * (r + ps * 0.5)
				var cz: float = dc + float(sz) * (r + ps * 0.5)
				t._b(st, cx - ps * 0.5, 0.0, cz - ps * 0.5, cx + ps * 0.5, hw, cz + ps * 0.5, Color(0.88, 0.85, 0.78))
				t._b(st, cx - ps * 0.5 - 0.05, 0.0, cz - ps * 0.5 - 0.05, cx + ps * 0.5 + 0.05, 2.6, cz + ps * 0.5 + 0.05, Color(0.72, 0.8, 0.88))
				t._blk(cx - ps * 0.5, cz - ps * 0.5, cx + ps * 0.5, cz + ps * 0.5)
		_pandantif(st, r, hw, dc)
		_kasnak(st, wn, r, hw, dc)
		_kubbe(t, r, hw + 2.0, dc)
	# mihrap
	var mer: Color = Color(0.93, 0.91, 0.86)
	var mh: float = minf(hw - 1.0, 7.5)
	t._b(st, -2.2, 0.0, d - 0.45, -1.2, mh, d, mer)
	t._b(st, 1.2, 0.0, d - 0.45, 2.2, mh, d, mer)
	t._b(st, -1.2, mh - 1.4, d - 0.45, 1.2, mh, d, mer)
	t._b(st, -1.2, 0.0, d - 0.08, 1.2, mh - 1.4, d - 0.04, Color(0.8, 0.76, 0.68))     # niş içi
	for k in range(5):                                                                    # mukarnas basamakları
		var ky: float = mh - 1.4 - float(k) * 0.28
		var kw: float = 1.2 - float(k) * 0.2
		t._b(st, -kw, ky - 0.28, d - 0.08 - float(5 - k) * 0.06, kw, ky, d - 0.04, mer.darkened(0.04 * float(k % 2)))
	t._b(st, -2.4, mh, d - 0.5, 2.4, mh + 0.5, d, Color(0.85, 0.72, 0.4))                # alem kuşağı (yaldız)
	t._blk(-2.4, d - 0.6, 2.4, d)
	for sx in [-2.9, 2.9]:                                                                # şamdanlar
		t._b(st, float(sx) - 0.2, 0.0, d - 1.2, float(sx) + 0.2, 0.2, d - 0.8, Color(0.75, 0.6, 0.28))
		t._b(st, float(sx) - 0.06, 0.2, d - 1.06, float(sx) + 0.06, 2.0, d - 0.94, Color(0.8, 0.65, 0.3))
		t._b(gl, float(sx) - 0.05, 2.0, d - 1.05, float(sx) + 0.05, 2.35, d - 0.95, Color(1.0, 0.85, 0.5))
		t._blk(float(sx) - 0.25, d - 1.25, float(sx) + 0.25, d - 0.75)
	_minber(t, st, -3.6, d, minf(hw - 2.0, 8.5))
	# kürsü (mihrabın solunda, ön safların yanında)
	var kx: float = minf(6.0, x1 - 3.0)
	t._b(st, kx - 0.8, 0.0, d - 7.8, kx + 0.8, 1.6, d - 6.2, Color(0.45, 0.3, 0.18))
	t._b(st, kx - 0.85, 1.6, d - 7.85, kx + 0.85, 1.7, d - 6.15, Color(0.55, 0.38, 0.22))
	t._b(st, kx - 0.75, 1.7, d - 6.25, kx + 0.75, 2.3, d - 6.2, Color(0.45, 0.3, 0.18))
	t._blk(kx - 0.8, d - 7.8, kx + 0.8, d - 6.2)
	# müezzin mahfili (sağ yan duvarda, ön taraf)
	var mz: float = d * 0.3
	var mx0: float = x1 - 5.0
	for cx in [mx0 + 0.3, x1 - 0.3]:
		for cz in [mz, mz + 3.6]:
			t._b(st, float(cx) - 0.15, 0.0, float(cz) - 0.15, float(cx) + 0.15, 2.6, float(cz) + 0.15, mer)
			t._blk(float(cx) - 0.2, float(cz) - 0.2, float(cx) + 0.2, float(cz) + 0.2)
	t._b(st, mx0, 2.6, mz - 0.2, x1, 2.85, mz + 3.8, Color(0.5, 0.33, 0.2))
	t._b(st, mx0, 2.85, mz - 0.2, mx0 + 0.08, 3.75, mz + 3.8, Color(0.5, 0.33, 0.2))       # korkuluk
	# ayakkabılık (kapı yanı)
	for sx in [-1.0, 1.0]:
		var ax: float = float(sx) * 2.2
		t._b(st, ax - 0.9, 0.0, 0.25, ax + 0.9, 1.6, 0.6, Color(0.42, 0.28, 0.17))
		for k in range(4):
			t._b(st, ax - 0.85, 0.3 + float(k) * 0.35, 0.22, ax + 0.85, 0.33 + float(k) * 0.35, 0.6, Color(0.3, 0.2, 0.12))
		t._blk(ax - 0.9, 0.2, ax + 0.9, 0.6)
	if CMI.ENABLED:
		CMI.kur(t, w, d, hw, r, clampf(r * 0.32, 1.4, 6.5), _aya)   # v403 çini, kesme taş, büyük kemerler (cami_malzeme_ic.gd)
	if CYI.ENABLED:
		CYI.kur(t, st, String(_sp.get("yarim", "yok")), w, d, hw, r, clampf(r * 0.32, 1.4, 6.5), _aya)   # v415 yarım kubbeler
	if CMF.ENABLED and not _aya:
		CMF.kur(t, st, w, d, hw, r, clampf(r * 0.32, 1.4, 6.5))   # v416 kadınlar mahfili
	if _aya:
		AYA.madalyonlar(t, r, hw, dc, clampf(r * 0.32, 1.4, 6.5))
	if CIS.ENABLED:
		_isik = CIS.new()
		_isik.kur(w, d, hw, r, clampi(int(_sp.get("pencere", 24)), 12, 40))
	else:
		_isik = null
	_avize(t, st, gl, r if r > 0.0 else minf(w, d) * 0.22, hw if r <= 0.0 else hw + 2.0 + r * 0.9, dc)
	# ışık (v390): eski 4 uzak lamba 40 m'lik harimi aydınlatamıyordu (gece zemin simsiyah). Şimdi 5.5 m yükseklikte
	# ~10 m arayla ızgara dolgu (gerçekte avize çemberlerinin ve kandillerin ışığı) + kubbe için yukarı dolgu.
	var nx: int = clampi(int(ceilf(w / 11.0)), 2, 5)
	var nz: int = clampi(int(ceilf(d / 11.0)), 2, 5)
	for ix in nx:
		for iz in nz:
			var ol: OmniLight3D = OmniLight3D.new()
			ol.position = Vector3(x0 + w * (float(ix) + 0.5) / float(nx), 5.5, d * (float(iz) + 0.5) / float(nz))
			ol.omni_range = maxf(w / float(nx), d / float(nz)) * 1.15
			ol.omni_attenuation = 0.7
			ol.light_color = Color(1.0, 0.9, 0.74)
			ol.shadow_enabled = false
			ol.set_meta("k", 2.2)
			t._root.add_child(ol)
			t._lights.append(ol)
	var ku: OmniLight3D = OmniLight3D.new()
	ku.position = Vector3(0.0, hw * 0.75, dc)
	ku.omni_range = maxf(w, d) * 0.9
	ku.omni_attenuation = 0.5
	ku.light_color = Color(1.0, 0.94, 0.84)
	ku.shadow_enabled = false
	ku.set_meta("k", 1.6)
	t._root.add_child(ku)
	t._lights.append(ku)


# Pandantif halkası: kare açıklığı (2r) daire (r) ağzına bağlayan yatay dolgu, aşağıdan görünür (iki yüzlü).
func _pandantif(st: SurfaceTool, r: float, y: float, dc: float) -> void:
	var n: int = 48
	st.set_color(Color(0.9, 0.86, 0.76))
	for i in n:
		var a: float = TAU * float(i) / float(n)
		var b: float = TAU * float(i + 1) / float(n)
		var ca: Vector3 = Vector3(cos(a) * r, y, dc + sin(a) * r)
		var cb: Vector3 = Vector3(cos(b) * r, y, dc + sin(b) * r)
		var ka: float = r / maxf(absf(cos(a)), absf(sin(a)))
		var kb: float = r / maxf(absf(cos(b)), absf(sin(b)))
		var sa: Vector3 = Vector3(cos(a) * ka, y, dc + sin(a) * ka)
		var sb: Vector3 = Vector3(cos(b) * kb, y, dc + sin(b) * kb)
		st.set_normal(Vector3.DOWN)
		for v in [ca, sa, sb, ca, sb, cb, ca, sb, sa, ca, cb, sb]:
			st.add_vertex(v)


# Kasnak: 2 m yüksek silindir, iç yüz; arada pencereler (dış ışık camı).
func _kasnak(st: SurfaceTool, wn: SurfaceTool, r: float, y: float, dc: float) -> void:
	var n: int = 40
	st.set_color(Color(0.9, 0.86, 0.76))
	for i in n:
		var a: float = TAU * float(i) / float(n)
		var b: float = TAU * float(i + 1) / float(n)
		var p0: Vector3 = Vector3(cos(a) * r, y, dc + sin(a) * r)
		var p1: Vector3 = Vector3(cos(b) * r, y, dc + sin(b) * r)
		var q0: Vector3 = p0 + Vector3(0.0, 2.0, 0.0)
		var q1: Vector3 = p1 + Vector3(0.0, 2.0, 0.0)
		st.set_normal(-Vector3(cos(a), 0.0, sin(a)))
		for v in [p0, q0, q1, p0, q1, p1, p0, q1, q0, p0, p1, q1]:
			st.add_vertex(v)
	var pn: int = clampi(int(_sp.get("pencere", 24)), 12, 40)
	for i in pn:
		var a: float = TAU * (float(i) + 0.5) / float(pn)
		var c: Vector3 = Vector3(cos(a) * (r - 0.05), y + 0.3, dc + sin(a) * (r - 0.05))
		wn.set_color(Color.WHITE)
		var tg: Vector3 = Vector3(-sin(a), 0.0, cos(a)) * minf(0.45, r * 0.06)
		var nn: Vector3 = -Vector3(cos(a), 0.0, sin(a))
		wn.set_normal(nn)
		var u: Vector3 = Vector3(0.0, 1.4, 0.0)
		for v in [c - tg, c - tg + u, c + tg + u, c - tg, c + tg + u, c + tg, c - tg, c + tg + u, c - tg + u, c - tg, c + tg, c + tg + u]:
			wn.add_vertex(v)


# Kubbe: yarım küre iç yüzü, kalem işi gölgelendiricisi (UV: x = açı, y = 0 etek → 1 tepe).
func _kubbe(t, r: float, y: float, dc: float) -> void:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nl: int = 12
	var nb: int = 48
	for i in nl:
		for j in nb:
			var e0: float = PI * 0.5 * float(i) / float(nl)
			var e1: float = PI * 0.5 * float(i + 1) / float(nl)
			var a0: float = TAU * float(j) / float(nb)
			var a1: float = TAU * float(j + 1) / float(nb)
			var pts: Array = []
			for e in [[e0, a0], [e0, a1], [e1, a1], [e1, a0]]:
				var el: float = float(e[0])
				var az: float = float(e[1])
				pts.append([Vector3(cos(el) * cos(az) * r, y + sin(el) * r, dc + cos(el) * sin(az) * r), Vector2(az / TAU, el / (PI * 0.5))])
			for k in [0, 1, 2, 0, 2, 3]:
				var pp: Array = pts[k]
				var pv: Vector3 = pp[0]
				st.set_uv(pp[1])
				st.set_normal(-(pv - Vector3(0.0, y, dc)).normalized())
				st.add_vertex(pv)
	var sh: Shader = Shader.new()
	sh.code = AYA.KUBBE if _aya else KALEM
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = sh
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	t._root.add_child(mi)


# Minber: kıble duvarına dik, 14 basamak (merdiven korkuluğu basamak basamak), üstte dört dikmeli köşk + külah.
func _minber(t, st: SurfaceTool, x: float, d: float, h: float) -> void:
	var mer: Color = Color(0.92, 0.9, 0.85)
	var n: int = 14
	var bas: float = h * 0.62 / float(n)
	var z_ust: float = d - 1.0
	var z_alt: float = z_ust - float(n) * 0.45
	for k in range(n):
		var z0: float = z_alt + float(k) * 0.45
		var yy: float = float(k + 1) * bas
		t._b(st, x - 0.6, 0.0, z0, x + 0.6, yy, z0 + 0.45, mer)
		t._b(st, x - 0.7, yy, z0, x - 0.6, yy + 0.9, z0 + 0.45, mer.darkened(0.05))       # yan korkuluk
		t._b(st, x + 0.6, yy, z0, x + 0.7, yy + 0.9, z0 + 0.45, mer.darkened(0.05))
	t._b(st, x - 0.75, 0.0, z_alt - 0.4, x + 0.75, 2.6, z_alt, mer)                        # giriş taç kapısı
	t._b(st, x - 0.5, 0.0, z_alt - 0.42, x + 0.5, 2.1, z_alt - 0.38, Color(0.35, 0.25, 0.15))
	var ky: float = float(n) * bas
	for sx in [-0.6, 0.6]:
		for sz in [z_ust - 0.45, z_ust + 0.4]:
			t._b(st, x + float(sx) - 0.06, ky, float(sz) - 0.06, x + float(sx) + 0.06, h - 1.2, float(sz) + 0.06, mer)
	for k in range(6):                                                                       # külah (basamaklı piramit)
		var kw: float = 0.75 - float(k) * 0.12
		t._b(st, x - kw, h - 1.2 + float(k) * 0.2, z_ust - kw * 0.6, x + kw, h - 1.0 + float(k) * 0.2, z_ust + kw * 0.6, Color(0.55, 0.6, 0.65))
	t._b(st, x - 0.04, h, z_ust - 0.04, x + 0.04, h + 0.5, z_ust + 0.04, Color(0.85, 0.7, 0.35))   # alem
	t._blk(x - 0.75, z_alt - 0.4, x + 0.75, d)


# Avize çemberi: kubbe altında demir halka, cam kandiller, merkeze ve kubbeye çıkan zincirler.
func _avize(t, st: SurfaceTool, gl: SurfaceTool, rr: float, tavan: float, dc: float) -> void:
	var ra: float = rr * 0.72
	var y: float = 4.2
	var n: int = maxi(16, int(TAU * ra / 0.8))
	for i in n:
		var a: float = TAU * float(i) / float(n)
		var p: Vector3 = Vector3(cos(a) * ra, y, dc + sin(a) * ra)
		t._b(st, p.x - 0.22, y - 0.03, p.z - 0.22, p.x + 0.22, y + 0.03, p.z + 0.22, Color(0.15, 0.13, 0.12))
		t._b(gl, p.x - 0.06, y + 0.03, p.z - 0.06, p.x + 0.06, y + 0.2, p.z + 0.06, Color(1.0, 0.88, 0.6))
	for i in 8:
		var a: float = TAU * float(i) / 8.0
		var p: Vector3 = Vector3(cos(a) * ra, y, dc + sin(a) * ra)
		t._b(st, p.x - 0.015, y, p.z - 0.015, p.x + 0.015, tavan, p.z + 0.015, Color(0.15, 0.13, 0.12))
	var ol: OmniLight3D = OmniLight3D.new()
	ol.position = Vector3(0.0, y + 0.5, dc)
	ol.omni_range = ra * 2.5
	ol.omni_attenuation = 0.6
	ol.set_meta("k", 3.0)                     # v390: avize çemberi altını gerçekten aydınlatsın
	ol.light_color = Color(1.0, 0.85, 0.6)
	ol.shadow_enabled = false
	t._root.add_child(ol)
	t._lights.append(ol)


func insanlar(t) -> void:
	var rng: RandomNumberGenerator = t._rng
	t._isci("yaya_amca_1", GOREVLI_P.x, GOREVLI_P.y + 0.6, 0.0, "dur")                     # cami görevlisi
	_namaz = _vakit() if NAMAZ_ON else ""
	if _namaz != "":
		_cemaat(t, rng)
		t._isci("yaya_turist_1", -2.6, 1.6, PI * 0.9, "dur")                               # kapı dibinde bekleyen turist
		return
	var havuz: Array = ["yaya_turist_1", "yaya_amca_3", "yaya_teyze_1", "yaya_genc_2", "yaya_turist_1", "yaya_amca_2"]
	var w: float = float(t._x1) - float(t._x0)
	var d: float = float(t._d)
	for i in range(3 + rng.randi() % 3):
		var x: float = rng.randf_range(-w * 0.3, w * 0.3)
		var z: float = rng.randf_range(3.0, d * 0.45)
		t._isci(String(havuz[rng.randi() % havuz.size()]), x, z, rng.randf_range(-PI, PI), "dur" if i % 2 == 0 else "telefon")


func _vakit() -> String:
	var m: int = int(Game.minute) % 1440
	for v0 in VAKIT:
		var v: Array = v0
		if m >= int(v[0]) - 5 and m < int(v[0]) + 22:
			return String(v[1])
	return ""


# İmam mihrabın önünde, cemaat arkasında 1,25 m arayla saflar (omuz omuza ~0,8 m). Cuma öğlesi kalabalık.
func _cemaat(t, rng: RandomNumberGenerator) -> void:
	var w: float = float(t._x1) - float(t._x0)
	var d: float = float(t._d)
	t._isci("yaya_amca_2", 0.0, d - 2.7, PI, "namaz")
	var saf: int = 2
	if _namaz == "öğle" and Game.weekday() == 4:
		saf = 6
	elif _namaz == "sabah":
		saf = 1
	var kisi_saf: int = clampi(int((w - 4.0) / 0.8), 4, 14)
	var havuz: Array = ["yaya_amca_1", "yaya_amca_2", "yaya_amca_3", "yaya_genc_1", "yaya_genc_2", "yaya_genc_3",
		"yaya_esnaf_1", "yaya_esnaf_2", "yaya_esnaf_3", "muhtar", "kapici", "simitci", "beyaz_yaka"]
	var toplam: int = 0
	for i in saf:
		var z: float = d - 4.3 - float(i) * 1.25
		if z < 3.0:
			break
		var n: int = kisi_saf if i < saf - 1 else maxi(3, kisi_saf - rng.randi_range(0, kisi_saf >> 1))
		for j in n:
			if toplam >= 40:
				return
			var x: float = (float(j) - float(n - 1) * 0.5) * 0.8      # saf ortadan iki yana dolar
			if _blokta(t, x, z):
				continue
			t._isci(String(havuz[rng.randi() % havuz.size()]), x, z, PI, "namaz")
			toplam += 1


func _blokta(t, x: float, z: float) -> bool:
	for r0 in t._blocks:
		if (r0 as Rect2).grow(0.35).has_point(Vector2(x, z)):
			return true
	return false


func adim(t, delta: float, _lp: Vector2) -> void:
	if _isik != null:
		_isik.adim(t, delta)


func hud(_t, lp: Vector2) -> Dictionary:
	if lp.distance_to(GOREVLI_P) < 1.4:
		return {"prompt": "Cami görevlisi", "prompt_sub": "E: dinlen · kubbe bilgisi · bağış kutusu", "prompt_key": "E"}
	return {}


func key_e(t, lp: Vector2) -> bool:
	if lp.distance_to(GOREVLI_P) >= 1.4:
		return false
	var m = t._wd.main
	var dd: float = float(_sp.get("D", 0.0))
	var hh: float = float(_sp.get("H", 0.0))
	var bilgi: String = "Görevli fısıldadı: \"Kubbe çapı %.1f m, yerden tepesi %.1f m. Harim %d x %d m.\" Başını kaldırdın; kubbe senden çok daha sabırlı." % [dd, hh, int(_sp.get("w", 0)), int(_sp.get("d", 0))]
	if bool(_sp.get("cati", false)):
		bilgi = "Görevli: \"Bu camimiz ahşap çatılı, kubbesi yok; harim %d x %d m. Küçük ama mahallenin kalbi.\"" % [int(_sp.get("w", 0)), int(_sp.get("d", 0))]
	var opts: Array = []
	opts.append({"t": "Ayakkabını çıkar, halıya otur, sessizce dinlen (15 dk, enerji +10)", "cb": m._buy.bind("Halının yumuşaklığı, kubbenin serinliği. Telsiz bile sustu; on beş dakika dünya biraz yavaşladı", 0, 10, 15)})
	opts.append({"t": "Kubbe hakkında bilgi al", "cb": m._buy.bind(bilgi, 0, 0, 2)})
	opts.append({"t": "Bağış kutusuna 20 ₺ at", "cb": m._buy.bind("Bağış kutusuna 20 ₺ attın. Görevli başıyla selam verdi; kimse görmedi, iyi de oldu", 20, 0, 1)})
	m.menu.open("%s" % String(t._v.get("n", "Cami")), opts)
	return true


func laf() -> Array:
	return NAMAZ_LAF if _namaz != "" else LAF


func sohbet() -> Array:
	return SOHBET


func giris(ad: String) -> String:
	return "%s — ayakkabılarını rafa bıraktın ve içeri girdin. Halı ayağının altında yumuşak; kubbenin altında sesler kendiliğinden alçalıyor." % ad


func cikis() -> String:
	return "Avluya çıktın, ayakkabılarını giydin. Şadırvandan gelen su sesi şehrin gürültüsüne karıştı."


func kapali(_t, v: Dictionary) -> bool:
	Game.toast.emit("%s kapalı; yatsıdan sonra kapılar kilitlenir, sabah namazından önce açılır. Avlu açık." % String(v.get("n", "Cami")))
	return true


func kapali_hud(_v: Dictionary) -> String:
	return " · sabah açılır"


func dis(_t, _st: SurfaceTool, _gl: SurfaceTool, _v: Dictionary, _a: Vector2, _f: Vector2, _r: Vector2) -> Array:
	return []


# Kalem işi: krem zemin; tepede göbek madalyonu (yaldız + lacivert halka, ortada "yazı" kuşağı), 16 dilimde kırmızı-
# lacivert rumi damlaları ve aralarında ince dilim çizgileri, etekte lacivert yazı kuşağı (beyaz/yaldız harf izleri).
const KALEM: String = """shader_type spatial;
render_mode cull_disabled;
float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void fragment() {
	float u = UV.x;
	float v = UV.y;
	vec3 krem = vec3(0.93, 0.89, 0.8);
	vec3 kir = vec3(0.62, 0.14, 0.11);
	vec3 lac = vec3(0.12, 0.22, 0.45);
	vec3 yal = vec3(0.82, 0.64, 0.28);
	vec3 c = krem;
	// dilim çizgileri
	float s = fract(u * 16.0);
	if (abs(s - 0.5) > 0.485 && v > 0.12 && v < 0.82) c = kir;
	// rumi damlaları
	vec2 q = vec2((s - 0.5) * 2.0, (v - 0.45) / 0.22);
	float dam = length(vec2(q.x * (1.4 + q.y * 0.5), q.y));
	if (dam < 1.0) c = mix(lac, kir, step(0.55, dam));
	if (dam < 0.3) c = yal;
	// ikinci sıra küçük motifler (ara dilimde)
	float s2 = fract(u * 16.0 + 0.5);
	float k2 = length(vec2((s2 - 0.5) * 3.0, (v - 0.68) / 0.06));
	if (k2 < 1.0) c = mix(kir, yal, step(0.5, k2));
	// göbek madalyonu
	if (v > 0.84) {
		float rr = 1.0 - v;
		c = (rr < 0.05) ? yal : ((rr < 0.1) ? lac : krem);
		if (rr > 0.06 && rr < 0.09 && h2(floor(vec2(u * 120.0, rr * 200.0))) > 0.55) c = vec3(0.95, 0.92, 0.85);
		if (abs(rr - 0.1) < 0.006 || abs(rr - 0.16) < 0.006) c = yal;
	}
	// etek yazı kuşağı
	if (v < 0.1) {
		c = lac;
		if (v > 0.02 && v < 0.08) {
			float hf = h2(floor(vec2(u * 260.0, v * 40.0)));
			if (hf > 0.55) c = mix(vec3(0.95, 0.93, 0.88), yal, step(0.85, hf));
		}
		if (v < 0.012 || (v > 0.088)) c = yal;
	}
	ALBEDO = c;
	ROUGHNESS = 0.85;
	EMISSION = c * 0.18;          // kasnak pencerelerinden süzülen gün ışığı
}
"""
