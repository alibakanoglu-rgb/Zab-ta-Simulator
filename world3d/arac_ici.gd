extends RefCounted
# v107 ACİL: Araç iç mekânları için ortak kanca (iç mekânlar sonra detaylanacak).
# data/arac_ici.json her araç türünün YEREL iç planını tutar (zemin, tavan, kapılar, koltuk blokları, ayakta
# alanlar, merdivenler...). Bu dosya planı okur ve bir plan noktasını dünyaya çevirir:
#   * tramvay_t1: eklemli gövde → world3d/tramvay3d.gd body_point (nokta hangi modüldeyse o modülle döner)
#   * tramvay_nostaljik: tek gövde (vehicles.pose_of + terrain eğimi)
#   * vapur / halic_vapur: vapur3d.place_player ile aynı dönüşüm (Haliç tipinde halic_vapur3d.ship_xf ölçeği)
# Yeni iç mekân dosyası (ör. world3d/tramvay_ici3d.gd) koltukları buradaki bloklara dizip ARI.nokta(...) ile
# dünyaya koyar; binilen aracın dış gövdesini gizlemek için tramvay3d.hide_v (T1) / world3d hidden_vehicle kancaları.

const TV3 = preload("res://world3d/tramvay3d.gd")
const HV = preload("res://world3d/halic_vapur3d.gd")
const TR = preload("res://world3d/terrain3d.gd")
const WATER_Y: float = -0.7

static var _data: Dictionary = {}


static func veri(tur: String) -> Dictionary:
	if _data.is_empty():
		var f: FileAccess = FileAccess.open("res://data/arac_ici.json", FileAccess.READ)
		if f == null:
			return {}
		var parsed = JSON.parse_string(f.get_as_text())
		if parsed is Dictionary:
			_data = parsed
	var d = _data.get(tur, {})
	if d is Dictionary:
		return d
	return {}


# Aracın yerel planındaki bir noktanın dünya konumu. wd = world3d, tr = main.traffic, v = araç sözlüğü.
static func nokta(wd, tr0, v: Dictionary, tur: String, local: Vector3) -> Vector3:
	if tur == "tramvay_t1":
		return TV3.body_point(wd, tr0, v, local)
	var pose: Array = tr0.pose_of(v)
	if tur == "vapur" or tur == "halic_vapur":
		var w: Vector3 = wd.p3(pose[0], WATER_Y)
		var xf: Transform3D = HV.ship_xf(tr0, v, Transform3D(TR.tilt(w, wd.yaw_of(pose[1]), 2.0), w))
		return xf * local
	var w2: Vector3 = wd.p3(pose[0], 0.0)
	return Transform3D(TR.tilt(w2, wd.yaw_of(pose[1]), 2.0), w2) * local
