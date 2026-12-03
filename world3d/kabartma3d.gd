extends Node
# v218 D-GRAFİK(c): Cephe kabartması. city.gdshader'daki "kabartma" katsayısını açar: pervazlar kabarık silme gibi
# (iç yarısı cama, dış yarısı duvara bakar), cam girintisinin yan/üst yüzleri, kat silmesinin üstü ışık altı gölge,
# taş apartmanda pencere alınlığı ve rustik zemin derzi, tuğla kenarları, ahşap bindirme, kepenk oluğu ışığı
# gerçekten kırar. Geometri eklenmez; yalnız normal eğilir (40-90 m arası söner, uzakta pırpır yok).
# Düşük kalitede kapalı (Esc → G). KAPATMA: ENABLED = false → katsayı 0, cephe eskisi gibi düz.

const ENABLED: bool = true
const GUC: float = 1.0

var w = null
var _mat_son = null
var _deger: float = -1.0
var _t: float = 0.0


func setup(w3d) -> void:
	w = w3d
	if not ENABLED:
		set_process(false)


func _process(delta: float) -> void:
	_t -= delta
	if _t > 0.0:
		return
	_t = 1.0
	if w == null or w.city == null or w.city.material == null:
		return
	var q: int = 1
	var st = w.main.settings if w.main != null else null
	if st != null and st.get("quality") != null:
		q = int(st.get("quality"))
	var hedef: float = GUC if q > 0 else 0.0
	if w.city.material == _mat_son and absf(hedef - _deger) < 0.001:
		return
	_mat_son = w.city.material
	_deger = hedef
	w.city.material.set_shader_parameter("kabartma", hedef)
