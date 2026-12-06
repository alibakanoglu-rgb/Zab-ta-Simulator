extends RefCounted
# v194 K7a2: Metro sokak girişi — kullanıcının referansına göre (docs/detay-gecesi.md §4, giris_vezneciler.jpg):
#  * kaldırımdan 2 basamakla yükselen açık gri granit platform (karo 6 m boyunca, 4.2 m genişlik);
#  * iki yanda ~1 m granit duvar, üstünde metal çerçeveli cam paneller; arkası camla kapalı, önü açık;
#  * hafif eğimli cam çatı (önde 3.0 m, arkada 2.75 m), çatı altında iki LED şerit (gece yanar);
#  * içeride iki yürüyen merdiven (paslanmaz yan panel, siyah kauçuk küpeşte) ve ortada sabit merdiven;
#  * ön alında beyaz zemin, lacivert istasyon adı (gece arkadan aydınlık); sağ önde 4.6 m direk üstünde
#    yuvarlak "M" totemi (beyaz zemin, mavi halka, kırmızı M; gece aydınlık).
#  Yalnız "M" (metro) girişleri; F/T/Marmaray eski görünümde. Yerel eksen: +z sokağa (ağız), −z binaya (iniş).
# KAPATMA: ENABLED = false → metro girişleri v63 görünümüne döner (merdiven ağzı + taş korkuluk + küçük saçak).

const ENABLED: bool = true
const GRANIT: Color = Color(0.7, 0.7, 0.68)
const GRANIT2: Color = Color(0.62, 0.62, 0.6)
const CELIK: Color = Color(0.55, 0.57, 0.6)
const KOYU: Color = Color(0.05, 0.05, 0.06)
const CAM: Color = Color(0.5, 0.66, 0.72)
const LACI: Color = Color(0.08, 0.14, 0.38)
const KEPENK_ON: bool = true                  # v202 K7a3: gece 00.30-06.00 önde inik metal kepenk (false: hep açık görünür)
const KEPENK_GRUP: String = "metro_kepenk"
const YM = preload("res://world3d/yuruyen_merdiven3d.gd")   # v286


# v202: metro gece kapalı mı (00.30-06.00). ic_mekan.json "metro" saati de [6, 24.5].
static func kapali_saat() -> bool:
	var h: float = fposmod(Game.hour(), 24.0)
	return h >= 0.5 and h < 6.0


static func _glow_mat() -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


# owner: metro_giris3d düğümü (_box ve _root için). c: karo merkezi (zemin), bas: yerel eksen.
static func kur(owner, st: SurfaceTool, c: Vector3, bas: Basis, nm: String) -> void:
	var gl: SurfaceTool = SurfaceTool.new()
	gl.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hp: float = 0.3                                   # platform yüksekliği (iki basamak)
	# basamaklar + platform
	owner._box(st, bas, c, Vector3(0, 0.075, 2.75), Vector3(4.2, 0.15, 0.4), GRANIT2)
	owner._box(st, bas, c, Vector3(0, 0.15, -0.2), Vector3(4.2, hp, 5.5), GRANIT)
	for i in 9:                                           # granit karo derzleri
		owner._box(st, bas, c, Vector3(0, hp + 0.003, 2.45 - float(i) * 0.6), Vector3(4.2, 0.004, 0.02), GRANIT2)
	# iniş ağzı: karanlık çukur (x −1.65..1.65, z −2.85..1.6)
	owner._box(st, bas, c, Vector3(0, hp + 0.01, -0.62), Vector3(3.3, 0.02, 4.45), KOYU)
	# ortada sabit merdiven: basamak çizgileri içeri doğru koyulaşır
	for i in 10:
		var z: float = 1.45 - float(i) * 0.42
		var k: float = 0.75 - float(i) * 0.07
		owner._box(st, bas, c, Vector3(0, hp + 0.025, z), Vector3(1.0, 0.01, 0.14), Color(k, k, k * 1.02))
	# iki yürüyen merdiven: oluklu metal basamaklar + paslanmaz yan paneller (geriye doğru alçalan) + kauçuk küpeşte
	for sx in [-1.0, 1.0]:
		var xm: float = 1.1 * float(sx)
		for i in 12:
			var z2: float = 1.5 - float(i) * 0.36
			var k2: float = 0.6 - float(i) * 0.045
			owner._box(st, bas, c, Vector3(xm, hp + 0.025, z2), Vector3(0.95, 0.01, 0.2), Color(k2, k2 * 1.01, k2 * 1.03))
		for side in [-1.0, 1.0]:
			var xp: float = xm + 0.52 * float(side)
			for j in 6:
				var z3: float = 1.25 - float(j) * 0.72
				var hh: float = maxf(0.08, 0.95 - float(j) * 0.17)
				owner._box(st, bas, c, Vector3(xp, hp + hh * 0.5, z3), Vector3(0.07, hh, 0.74), CELIK)
				owner._box(st, bas, c, Vector3(xp, hp + hh + 0.03, z3), Vector3(0.1, 0.06, 0.74), Color(0.08, 0.08, 0.09))
	YM.ekle(owner, c, bas, hp)                            # v286 kayan basamaklar (yuruyen_merdiven3d.gd ENABLED)
	# yan granit duvarlar + arka duvar (~1 m)
	for sx2 in [-1.0, 1.0]:
		owner._box(st, bas, c, Vector3(2.0 * float(sx2), hp + 0.5, -0.4), Vector3(0.22, 1.0, 5.1), GRANIT)
		owner._box(st, bas, c, Vector3(2.0 * float(sx2), hp + 1.02, -0.4), Vector3(0.26, 0.04, 5.14), GRANIT2)
	owner._box(st, bas, c, Vector3(0, hp + 0.5, -2.92), Vector3(4.22, 1.0, 0.2), GRANIT)
	# metal çerçeve: dikmeler (önde 3.0, arkada 2.75 m)
	for sx3 in [-1.0, 1.0]:
		for zz in [2.05, 0.35, -1.3, -2.95]:
			var tepe: float = lerpf(2.75, 3.0, (float(zz) + 2.95) / 5.0)
			owner._box(st, bas, c, Vector3(2.0 * float(sx3), hp + tepe * 0.5, float(zz)), Vector3(0.09, tepe, 0.09), CELIK)
		# yan cam paneller (duvar üstünden çatıya)
		owner._box(st, bas, c, Vector3(2.0 * float(sx3), hp + 1.04 + 0.85, -0.45), Vector3(0.03, 1.7, 5.0), CAM)
		owner._box(st, bas, c, Vector3(2.0 * float(sx3), hp + 1.9, -0.45), Vector3(0.06, 0.05, 5.0), CELIK)    # ara kayıt
	owner._box(st, bas, c, Vector3(0, hp + 1.04 + 0.8, -2.95), Vector3(4.0, 1.6, 0.03), CAM)
	# eğimli çatı: önde 3.0, arkada 2.75 m → eğim ~2.9°
	var egim: float = atan2(0.25, 5.0)
	var cb: Basis = bas * Basis(Vector3.RIGHT, -egim)
	var co: Vector3 = c + bas * Vector3(0, hp + 2.9, -0.45)
	owner._box(st, cb, co, Vector3.ZERO, Vector3(4.3, 0.05, 5.3), CAM)
	owner._box(st, cb, co, Vector3(0, 0.05, 2.62), Vector3(4.3, 0.1, 0.08), CELIK)
	owner._box(st, cb, co, Vector3(0, 0.05, -2.62), Vector3(4.3, 0.1, 0.08), CELIK)
	for sx4 in [-1.0, 1.0]:
		owner._box(st, cb, co, Vector3(2.12 * float(sx4), 0.05, 0.0), Vector3(0.08, 0.1, 5.3), CELIK)
		owner._box(gl, cb, co, Vector3(0.75 * float(sx4), -0.05, 0.0), Vector3(0.08, 0.02, 4.6), Color(0.95, 0.97, 1.0))   # LED şerit
	for zr in [-1.3, 0.35]:
		owner._box(st, cb, co, Vector3(0, 0.0, float(zr)), Vector3(4.2, 0.06, 0.06), CELIK)
	# ön alın: beyaz zemin + lacivert alt şerit; ışıklı (gece arkadan aydınlık)
	owner._box(gl, bas, c, Vector3(0, hp + 2.83, 2.1), Vector3(4.15, 0.36, 0.08), Color(0.97, 0.97, 0.95))
	owner._box(st, bas, c, Vector3(0, hp + 2.6, 2.1), Vector3(4.15, 0.1, 0.09), LACI)
	var fwd: Vector3 = bas * Vector3(0, 0, 1)
	var lb: Label3D = Label3D.new()
	lb.text = nm.to_upper()
	lb.font_size = 72
	lb.pixel_size = 0.0042
	lb.outline_size = 0
	lb.modulate = LACI
	lb.shaded = false
	lb.double_sided = false
	lb.visibility_range_end = 140.0
	lb.transform = Transform3D(Basis.looking_at(-fwd, Vector3.UP), c + bas * Vector3(0, hp + 2.83, 2.15))
	owner._root.add_child(lb)
	# "M" totemi: sağ önde direk + yuvarlak levha
	var tp: Vector3 = Vector3(2.55, 0.0, 2.55)
	owner._box(st, bas, c, tp + Vector3(0, 0.05, 0), Vector3(0.4, 0.1, 0.4), GRANIT2)
	owner._box(st, bas, c, tp + Vector3(0, 2.1, 0), Vector3(0.12, 4.2, 0.12), Color(0.25, 0.27, 0.3))
	var dm: Vector3 = c + bas * (tp + Vector3(0, 4.55, 0))
	var rx: Vector3 = bas * Vector3(1, 0, 0)
	for yon in [1.0, -1.0]:
		var nrm: Vector3 = fwd * float(yon)
		_disk(gl, dm + nrm * 0.035, rx, Vector3.UP, 0.5, Color(0.12, 0.35, 0.75), 28)
		_disk(gl, dm + nrm * 0.045, rx, Vector3.UP, 0.41, Color(0.98, 0.98, 0.98), 28)
		var m: Label3D = Label3D.new()
		m.text = "M"
		m.font = preload("res://fonts/Inter-Bold.otf")
		m.font_size = 160
		m.pixel_size = 0.0042
		m.outline_size = 0
		m.modulate = Color(0.85, 0.1, 0.12)
		m.shaded = false
		m.double_sided = false
		m.visibility_range_end = 220.0
		m.transform = Transform3D(Basis.looking_at(-nrm, Vector3.UP), dm + nrm * 0.06)
		owner._root.add_child(m)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = gl.commit()
	mi.material_override = _glow_mat()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 260.0
	owner._root.add_child(mi)
	if KEPENK_ON:
		_kepenk(owner, c, bas, hp)


# v202 K7a3: saçağın ön ağzında (z = 2.1) aşağı inmiş galvaniz kepenk: lameller, alt profil, asma kilit, saat yazısı.
# Ayrı düğüm, "metro_kepenk" grubunda; metro_giris3d saatle görünürlüğünü değiştirir.
static func _kepenk(owner, c: Vector3, bas: Basis, hp: float) -> void:
	var kp: SurfaceTool = SurfaceTool.new()
	kp.begin(Mesh.PRIMITIVE_TRIANGLES)
	var z: float = 2.16
	var boy: float = 2.55
	owner._box(kp, bas, c, Vector3(0, hp + boy * 0.5, z), Vector3(3.88, boy, 0.035), Color(0.6, 0.62, 0.63))
	var n: int = int(boy / 0.09)
	for i in n:
		var y: float = hp + 0.06 + float(i) * 0.09
		owner._box(kp, bas, c, Vector3(0, y, z + 0.02), Vector3(3.88, 0.018, 0.012), Color(0.45, 0.47, 0.48))
	owner._box(kp, bas, c, Vector3(0, hp + 0.05, z + 0.02), Vector3(3.9, 0.1, 0.05), Color(0.32, 0.33, 0.35))     # alt profil
	owner._box(kp, bas, c, Vector3(-1.94, hp + boy * 0.5, z), Vector3(0.08, boy, 0.08), Color(0.35, 0.36, 0.38))  # kızaklar
	owner._box(kp, bas, c, Vector3(1.94, hp + boy * 0.5, z), Vector3(0.08, boy, 0.08), Color(0.35, 0.36, 0.38))
	owner._box(kp, bas, c, Vector3(0.9, hp + 0.12, z + 0.06), Vector3(0.09, 0.11, 0.04), Color(0.75, 0.6, 0.25))  # asma kilit
	owner._box(kp, bas, c, Vector3(0, hp + 1.55, z + 0.025), Vector3(1.7, 0.36, 0.01), Color(0.95, 0.95, 0.92))   # bilgi kâğıdı
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = kp.commit()
	mi.material_override = owner._mat
	mi.visibility_range_end = 160.0
	mi.add_to_group(KEPENK_GRUP)
	var fwd: Vector3 = bas * Vector3(0, 0, 1)
	var lb: Label3D = Label3D.new()
	lb.text = "SEFERLER 06.00'DA BAŞLAR\nİlk tren 06.00 · Gece: otobüs / taksi"
	lb.font_size = 28
	lb.pixel_size = 0.0042
	lb.outline_size = 0
	lb.modulate = Color(0.08, 0.14, 0.38)
	lb.shaded = false
	lb.double_sided = false
	lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lb.transform = Transform3D(Basis.looking_at(-fwd, Vector3.UP), c + bas * Vector3(0, hp + 1.55, z + 0.04))
	mi.add_child(lb)
	mi.visible = kapali_saat()
	owner._root.add_child(mi)


# Dikey düzlemde yuvarlak levha (üçgen yelpazesi); r_ax ve u_ax düzlemin eksenleri.
static func _disk(st: SurfaceTool, o: Vector3, r_ax: Vector3, u_ax: Vector3, r: float, col: Color, seg: int) -> void:
	st.set_color(col)
	st.set_normal(r_ax.cross(u_ax).normalized())
	for i in seg:
		var a0: float = TAU * float(i) / float(seg)
		var a1: float = TAU * float(i + 1) / float(seg)
		st.add_vertex(o)
		st.add_vertex(o + (r_ax * cos(a0) + u_ax * sin(a0)) * r)
		st.add_vertex(o + (r_ax * cos(a1) + u_ax * sin(a1)) * r)
