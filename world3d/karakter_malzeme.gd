extends RefCounted
# v432 gerçekçilik turu: karakter malzemesi ve gölgesi.
#  * karakter3d._boya tüm fabrika modellerine tek düz StandardMaterial yerine karakter.gdshader'ı verir (ten / kumaş /
#    koyu deri-saç ayrımı, ten ışık geçirgenliği, kumaş tüy parlaması, ayak dibi ortam gölgesi).
#  * Yüksek ve Ultra gölge kalitesinde yakındaki karakter modelleri (en çok ~40, 60 m içinde) güneş gölgesi atar;
#    Düşük/Orta'da eskisi gibi yalnız ayak temas gölgesi. golge_kalite3d._uygula_kalite kaliteyi bildirir.
# KAPATMA: ENABLED = false → v128 düz malzeme, gölge yok. Yalnız gölgeyi kapatmak: GOLGE_MIN = 9.

const ENABLED: bool = true
const GOLGE_MIN: int = 2                 # bu gölge kalitesinden (0 Düşük .. 3 Ultra) itibaren karakterler gölge atar
const SH: Shader = preload("res://world3d/karakter.gdshader")

static var _mat: ShaderMaterial = null
static var _q: int = 1
static var _mis: Array = []              # gölge ayarı değişince güncellenecek MeshInstance3D'ler


static func malzeme() -> Material:
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = SH
	return _mat


static func kaydet(mi: MeshInstance3D) -> void:
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if _q >= GOLGE_MIN else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if _mis.size() > 600:
		_temizle()
	_mis.append(mi)


static func kalite(q: int) -> void:
	if not ENABLED or q == _q:
		return
	_q = q
	_temizle()
	var ac: bool = _q >= GOLGE_MIN
	for m in _mis:
		(m as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if ac else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


static func _temizle() -> void:
	var yeni: Array = []
	for m in _mis:
		if is_instance_valid(m):
			yeni.append(m)
	_mis = yeni
