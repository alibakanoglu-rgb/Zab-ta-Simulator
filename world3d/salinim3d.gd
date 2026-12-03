extends Node
# v195 D-GRAFİK / D8b: Rüzgârda sallanan çamaşırlar. Balkon iplerindeki ve sokak üstü iplerdeki çamaşırlar
# (facade_life3d.gd _bez: UV2 = (ağırlık, −1)) city.gdshader'da yüzey normali yönünde dalgalanır; ipe yakın kenar
# sabit, alt uç en çok oynar. Rüzgâr şiddeti burada: hafif esinti + yavaş değişen ani rüzgâr (lodos/poyraz hissi),
# yağmurda daha sert. Her çamaşırın fazı dünya konumundan: komşu çamaşırlar aynı anda sallanmaz.
# KAPATMA: ENABLED = false → çamaşırlar eskisi gibi durağan (şehir mesh'i de eski usulle kurulur).

const ENABLED: bool = true

var w = null                 # world3d
var _t: float = 0.0
var _son: float = -1.0


func setup(w3d) -> void:
	w = w3d
	if not ENABLED:
		set_process(false)


func _process(delta: float) -> void:
	if w == null or w.city == null or w.city.material == null or w.main == null:
		return
	_t += delta
	# ani rüzgâr: iki yavaş sinüsün çarpımı (dakikalık dalgalar), 0.35..1.0
	var hamle: float = 0.5 + 0.5 * sin(_t * 0.21) * sin(_t * 0.067 + 1.3)
	var s: float = 0.35 + 0.45 * hamle
	if w.main.get("weather") != null and bool(w.main.weather.raining):
		s += 0.35
	s = clampf(s, 0.0, 1.2)
	if absf(s - _son) < 0.02:
		return
	_son = s
	w.city.material.set_shader_parameter("salinim", s)
