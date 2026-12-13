extends Node
const HTR = preload("res://world3d/terrain3d.gd")
# v168 P6: Hayalet / gezgin modu. F7 ile serbest uçuş kamerası: haritayı hızlıca gezmek, semt semt bozulma taraması
# (P7) ve yol/bina karşılaştırması (P2) için. Oyun duraklamaz (trafik, saat, yayalar akar); oyuncu olduğu yerde
# bekler, görev/itibar/kayıt etkilenmez. Kamera duvar ve binalardan geçer.
#  * WASD / oklar: bakılan yöne uç (yatay), Space yüksel, Ctrl alçal, Shift 4 kat hızlı, fare tekerleği hız çarpanı.
#  * Fare: bakış (normal kamera gibi yaw/pitch; world3d.look).
#  * T: "buraya in" — kameranın altındaki en yakın yürünebilir noktaya ışınlan (araçta/scooterda değilken).
#  * F7: çık — oyuncu bıraktığın yerde, kamera arkasına döner.
# Şehir parçaları (city3d.focus_px) hayalet noktasına göre yüklenir; trafik/yaya oyuncunun çevresinde kalır.
# Açılamadığı yerler: toplu taşıma/taksi yolculuğu, mekân/çarşı içi, üst geçit (kendi kameraları var).
# v169 P6b: F6 ekran görüntüsü (hayalette de, normal oyunda da) → user://tarama/g<gün>_<saat>_<x>_<y>.png; P7 bozulma
# taraması ve yol/bina raporları için. Görüntü yalnız diske yazılır, oyuna etkisi yok.
# v367: hayalette mini harita kamerayla kayar (karakter ayrı mavi noktayla), M haritası açılır: hayalet kamera
#  turkuaz işaret, sol tık = oraya uç. F7 ile çıkınca karakter başlangıç yerine dönmez, kameranın altındaki en
#  yakın yürünebilir noktaya iner (araçta/scooterdaysa ya da altı su/binaysa eski davranış: bıraktığın yerde).
# KAPATMA: ENABLED = false → F7 hiçbir şey yapmaz. Yalnız v367 eklerini kapatmak: HARITA_ON / CIKIS_IN = false.

const ENABLED: bool = true
const PX: float = 8.0
const HIZ_MIN: float = 4.0
const HIZ_MAX: float = 240.0
const HARITA_ON: bool = true             # v367: mini harita + M haritası hayalet kamerayı izler, haritadan uç
const CIKIS_IN: bool = true              # v367: F7 çıkışında kameranın altına in (başlangıca dönme)

var on: bool = false
var pos: Vector3 = Vector3.ZERO
var hiz: float = 24.0                    # m/sn (Shift ile 4 katı)
var _wd = null                           # world3d
var _layer: CanvasLayer
var _lbl: Label


func _init() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 40
	_lbl = Label.new()
	_lbl.anchor_top = 1.0                # ekranın altında (HUD'un saat/para köşesine binmesin)
	_lbl.anchor_bottom = 1.0
	_lbl.offset_left = 16.0
	_lbl.offset_top = -40.0
	_lbl.offset_bottom = -14.0
	_lbl.add_theme_font_size_override("font_size", 16)
	_lbl.add_theme_color_override("font_color", Color(0.75, 0.95, 1.0))
	_lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	_lbl.add_theme_constant_override("outline_size", 6)
	_layer.add_child(_lbl)
	_layer.visible = false
	add_child(_layer)


func setup(wd) -> void:
	_wd = wd


# F7: aç/kapa. Döner: gösterilecek kısa bilgi ("" = sessiz).
func toggle() -> String:
	if not ENABLED or _wd == null:
		return ""
	if on:
		if CIKIS_IN:
			var ln: String = _land_at(focus_px())
			if ln != "":
				return ln
		_exit()
		return "Hayalet modu kapandı (karakter bıraktığın yerde)."
	var m = _wd.main
	if m.tram.riding or m.vapur.riding or m.dolmus.riding or m.otobus.riding or m.metrobus.riding or m.taksi.riding:
		return "Yolculukta hayalet modu açılmaz; önce in."
	if m.ust_gecit.on or (_wd.mekan != null and _wd.mekan.inside) or (_wd.carsi != null and _wd.carsi.inside):
		return "Burada hayalet modu açılmaz; önce dışarı çık."
	on = true
	pos = (_wd.cam as Camera3D).global_position
	pos.y = maxf(pos.y, 3.0) + 6.0                     # biraz yukarıdan başla: sokak hemen görünsün
	_layer.visible = true
	return "Hayalet modu: WASD uç, Space/Ctrl yüksel/alçal, Shift hızlı, tekerlek hız, M harita (tıkla = uç), T buraya in, F7 çık (aşağıya inersin)."


func _exit() -> void:
	on = false
	_layer.visible = false
	_wd._cam_snap = true


# Fare tekerleği: hız çarpanı.
func wheel(up: bool) -> void:
	hiz = clampf(hiz * (1.25 if up else 0.8), HIZ_MIN, HIZ_MAX)


# Şehir parçalarının yükleneceği nokta (dünya pikseli).
func focus_px() -> Vector2:
	return Vector2(pos.x * PX, pos.z * PX)


# T: kameranın altındaki en yakın yürünebilir noktaya in. Döner: bilgi metni.
func land() -> String:
	if not on:
		return ""
	var m = _wd.main
	if m.car.driving or m.on_scooter:
		return "Araçtayken/scooterdayken inilmez; önce F7 ile dön ve araçtan in."
	var r: String = _land_at(focus_px())
	if r == "":
		return "Yakında yürünebilir yer yok (su/bina); biraz kaydır."
	return r


# v367: base (dünya pikseli) çevresindeki en yakın yürünebilir noktaya karakteri koy ve hayaletten çık.
# Döner: bilgi metni; "" = yer bulunamadı ya da araçta (hiçbir şey değişmedi).
func _land_at(base: Vector2) -> String:
	var m = _wd.main
	if m.car.driving or m.on_scooter:
		return ""
	# v402 (Ali 10.12: "inince duvara çok yakın kalıyorum"): önce çevresinde 2,5 m boşluk olan nokta aranır,
	# bulunmazsa eski usul en yakın yürünebilir nokta. KAPATMA: BOSLUK = 0.0.
	for bos in [BOSLUK, 0.0]:
		var r: String = _land_tara(base, float(bos))
		if r != "":
			return r
	return ""


const BOSLUK: float = 20.0


func _bos_mu(q: Vector2, bos: float) -> bool:
	var m = _wd.main
	if not m._fits(q):
		return false
	if bos <= 0.0:
		return true
	for a in 8:
		if not m._fits(q + Vector2.from_angle(float(a) * TAU / 8.0) * bos):
			return false
	return true


func _land_tara(base: Vector2, bos: float) -> String:
	var m = _wd.main
	for rr in range(0, 600, 12):
		for a in 16:
			var q: Vector2 = base + Vector2.from_angle(float(a) * TAU / 16.0) * float(rr)
			if _bos_mu(q, bos):
				var yuk: int = int(round(pos.y))
				m.player.position = q
				m.cam.reset_smoothing()
				_exit()
				if yuk > 25:
					return "%d metreden süzülüp buraya indin." % yuk
				return "Buraya indin."
			if rr == 0:
				break
	return ""


# v367: M haritasından tıklanan noktaya uç (dünya pikseli). Yükseklik korunur, en az 40 m (çatılara çarpmadan bak).
func uc(px: Vector2) -> void:
	if not on:
		return
	pos.x = px.x / PX
	pos.z = px.y / PX
	pos.y = maxf(pos.y, (HTR.at(pos.x, pos.z) if HTR.active() else 0.0) + 40.0)


# world3d._update_camera her karede çağırır (hayalet açıkken).
func camera(cam: Camera3D, delta: float) -> void:
	var yaw: float = float(_wd.yaw)
	var pitch: float = float(_wd.pitch)
	var back: Vector3 = Basis(Vector3.UP, yaw) * (Basis(Vector3.RIGHT, -pitch) * Vector3(0.0, 0.0, 1.0))
	var look: Vector3 = -back
	var f: Vector3 = Vector3(look.x, 0.0, look.z)
	if f.length() < 0.001:
		f = Vector3(0.0, 0.0, -1.0)
	f = f.normalized()
	var r: Vector3 = Vector3(-f.z, 0.0, f.x)
	var fwd_in: float = float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)) - float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))
	var side_in: float = float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
	var up_in: float = float(Input.is_key_pressed(KEY_SPACE)) - float(Input.is_key_pressed(KEY_CTRL))
	var mv: Vector3 = f * fwd_in + r * side_in + Vector3.UP * up_in
	var spd: float = hiz * (4.0 if Input.is_key_pressed(KEY_SHIFT) else 1.0)
	if _wd.main.map_open:
		mv = Vector3.ZERO                    # v367: M haritası açıkken WASD haritayı kaydırır, kamera uçmaz
	if mv.length() > 0.001:
		pos += mv.normalized() * spd * minf(delta, 0.1)
	var ws: Vector2 = Game.world_size / PX
	pos.x = clampf(pos.x, -200.0, ws.x + 200.0)
	pos.z = clampf(pos.z, -200.0, ws.y + 200.0)
	var zemin: float = HTR.at(pos.x, pos.z) if HTR.active() else 0.0   # v446: yokuşta zeminin altına inilmesin (alttan deniz görünüyordu)
	pos.y = clampf(pos.y, zemin + 0.6, zemin + 700.0)
	cam.fov = lerpf(cam.fov, 70.0, clampf(delta * 3.0, 0.0, 1.0))
	cam.global_position = pos
	cam.look_at(pos + look, Vector3.UP)
	_lbl.text = "HAYALET  %d m/sn%s  ·  yerden %d m  ·  WASD uç · Space/Ctrl yüksel/alçal · Shift hızlı · tekerlek hız · M harita · T buraya in · F7 çık (aşağı in)" % [
		int(round(spd)), " (hızlı)" if spd > hiz else "", int(round(pos.y - zemin))]


# v169 P6b: F6 — ekran görüntüsünü user://tarama/ altına kaydet. Döner: bilgi metni.
func screenshot() -> String:
	if not ENABLED:
		return ""
	var vp: Viewport = get_viewport()
	if vp == null:
		return ""
	var img: Image = vp.get_texture().get_image()
	if img == null:
		return "Ekran görüntüsü alınamadı."
	DirAccess.make_dir_recursive_absolute("user://tarama")
	var at: Vector2 = focus_px() if on else Vector2(_wd.main.player.position)
	var hm: String = Game.clock_text().replace(":", "")
	var path: String = "user://tarama/g%d_%s_%d_%d.png" % [Game.day, hm, int(at.x), int(at.y)]
	var err: int = img.save_png(path)
	if err != OK:
		return "Ekran görüntüsü kaydedilemedi (hata %d)." % err
	return "Ekran görüntüsü: %s" % ProjectSettings.globalize_path(path)
