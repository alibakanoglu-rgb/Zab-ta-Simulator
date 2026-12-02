extends RefCounted
# v161 G3: Mekân içi sahne — mekânın içinde konuşma kutusu açılınca (görev "mekan" adımı, yan görev, ocakçıyla laf)
#  * Garson/çaycı oyuncunun yanına (1.2 m) gelir, ona döner; konuşan esnafsa ("Ocakçı", "Köfteci Yavuz", "Usta"...)
#    el kol hareketiyle konuşur (karakter3d "konus"), değilse dinler.
#  * Kamera omuz üstü: esnaf konuşurken oyuncunun omzundan garsona, oyuncu konuşurken garsonun omzundan oyuncuya;
#    konuşmacı değişince kesme. Oda duvarlarına mekan_ici3d.cam_fix ile hapsedilir.
# Bağ: mekan_ici3d.setup (sahne) + _garson_adim (garson_adim) + world3d._update_camera (cam_on/camera).
# KAPATMA: ENABLED = false → konuşmada garson işine devam eder, kamera normal.

const ENABLED: bool = true
const KR = preload("res://world3d/karakter3d.gd")
const DINLEYEN: Array = ["amca", "teyze", "müşteri", "masadaki", "turist", "yolcu", "genç", "kedi", "Ahmet", "Emre", "Salih", "Elif", "Yusuf"]

var _anahtar: String = ""
var _kes: bool = true
var _cp: Vector3 = Vector3.ZERO
var _cl: Vector3 = Vector3.ZERO


static func _konusan(mk) -> String:
	if mk == null or mk._wd == null or mk._wd.main == null:
		return ""
	var dl = mk._wd.main.dialogue
	if dl == null or not dl.active:
		return ""
	return String(dl.konusan())


static func aktif(mk) -> bool:
	if not ENABLED or mk == null or not mk.inside or mk._garson.is_empty():
		return false
	var dl = mk._wd.main.dialogue
	return dl != null and dl.active


# Konuşan, garsonun canlandırabileceği bir esnaf mı? (oyuncu, müşteri, amca... değil)
static func esnaf_konusuyor(mk) -> bool:
	var s: String = _konusan(mk)
	if s == "" or s == String(Game.hero) or s.begins_with("📺"):
		return false
	var l: String = s.to_lower()
	for w in DINLEYEN:
		if l.contains(String(w).to_lower()):
			return false
	return true


# mekan_ici3d._garson_adim başında; true dönerse garson bu kare başka iş yapmaz.
func garson_adim(mk, delta: float, me: Vector2) -> bool:
	if not aktif(mk):
		return false
	var g: Dictionary = mk._garson
	var d: Dictionary = g["d"]
	var n: Node3D = d["n"]
	var p: Vector2 = g["p"]
	var dv: Vector2 = me - p
	if dv.length() > 1.6:
		var hq: Vector2 = me - dv.normalized() * 1.2
		var dq: Vector2 = mk.yol_noktasi(p, hq, delta) - p     # v164: masaların arasından
		if dq.length() > 0.01:
			p += dq.normalized() * minf(dq.length(), 1.5 * delta)
			g["p"] = p
			n.position = Vector3(p.x, 0.0, p.y)
			n.rotation.y = atan2(-dq.x, -dq.y)
		d["yuru"] = true
		KR.poz(d, "tepsi", float(mk._t), 0.4)
		return true
	if dv.length() > 0.05:
		n.rotation.y = lerp_angle(n.rotation.y, atan2(-dv.x, -dv.y), clampf(delta * 5.0, 0.0, 1.0))
	d["yuru"] = false
	KR.poz(d, "konus" if esnaf_konusuyor(mk) else "dur", float(mk._t), 0.4)
	return true


func cam_on(mk) -> bool:
	if not aktif(mk):
		_anahtar = ""
		return false
	var n: Node3D = (mk._garson["d"] as Dictionary).get("n")
	return n != null and is_instance_valid(n) and n.is_inside_tree()


func camera(mk, cam: Camera3D, delta: float) -> void:
	var pr: Node3D = mk._wd.player_root
	var n: Node3D = (mk._garson["d"] as Dictionary).get("n")
	if pr == null or n == null:
		return
	var ph: Vector3 = pr.global_position + Vector3(0.0, 1.55, 0.0)
	var gh: Vector3 = n.global_position + Vector3(0.0, 1.5, 0.0)
	# v162: masada oturuyorsan ters çekim oturan zabıta modeline (oyuncu gövdesi gizli)
	var oturan: Node3D = null
	if mk.masa != null and int(mk.masa.oturdu) >= 0 and not (mk.masa._pm as Dictionary).is_empty():
		oturan = (mk.masa._pm as Dictionary).get("n")
	if oturan != null and is_instance_valid(oturan):
		ph = oturan.global_position + Vector3(0.0, 1.5, 0.0)   # model kökü kalça payı kadar aşağıda: baş ≈ +1.5
	else:
		var yon: Vector3 = gh - ph
		yon.y = 0.0
		if yon.length() > 0.2:
			pr.rotation.y = atan2(-yon.x, -yon.z)
	var esnaf: bool = esnaf_konusuyor(mk)
	var anahtar: String = "e" if esnaf else "o"
	if anahtar != _anahtar:
		_anahtar = anahtar
		_kes = true
	var a: Vector3 = ph if esnaf else gh
	var b: Vector3 = gh if esnaf else ph
	var fl: Vector3 = b - a
	fl.y = 0.0
	if fl.length() < 0.3:
		fl = Vector3(0.0, 0.0, -1.0)
	fl = fl.normalized()
	var sag: Vector3 = fl.cross(Vector3.UP)
	var pos: Vector3 = mk.cam_fix(a - fl * 1.2 + sag * 0.5 + Vector3(0.0, 0.15, 0.0), b)
	var bak: Vector3 = b + Vector3(0.0, -0.05, 0.0)
	if _kes:
		_kes = false
		_cp = pos
		_cl = bak
	else:
		var k: float = clampf(delta * 5.0, 0.0, 1.0)
		_cp = _cp.lerp(pos, k)
		_cl = _cl.lerp(bak, k)
	cam.fov = lerpf(cam.fov, 55.0, clampf(delta * 6.0, 0.0, 1.0))
	cam.global_position = _cp
	if _cp.distance_to(_cl) > 0.1:
		cam.look_at(_cl, Vector3.UP)
