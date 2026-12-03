extends Node
# v238 D-ÇEŞİT kalan "ağaçların rüzgârda salınımı ve kış/yaz yaprak durumu" + D-GRAFİK: cadde ağaçları yaşıyor.
#  * sokak_kimlik3d'nin çınar/ıhlamur/akasya/palmiye taçları agac_ruzgar.gdshader ile çizilir: taç rüzgâr yönünde
#    hafifçe yatar ve sallanır, yapraklar titrer; palmiye yaprakları daha çok oynar. Komşu ağaçlar aynı anda sallanmaz.
#  * Rüzgâr: salinim3d'deki gibi yavaş değişen hamleler (lodos/poyraz hissi), yağmurda daha sert; yön dakikalar içinde döner.
#  * Mevsim: oyun ayı → takvim ayı (oyun Aralık'ta başlar: BASLANGIC_AY). Aralık geç sonbahar (altın-kahve, yarı seyrek),
#    Ocak-Şubat çıplağa yakın (dallar görünür), Mart körpe yeşil, Nisan-Ağustos yeşil, Eylül sararma, Ekim-Kasım altın/turuncu.
#    Ay içinde gün gün bir sonraki aya geçiş. Palmiye her mevsim yeşil.
#  * v242: park (city3d) ve refüj (medians3d) ağaçlarının taçları da aynı salınım + mevsimle (city.gdshader agac_* uniform'ları,
#    köşe işareti UV2.y = -4).
# KAPATMA: ENABLED = false → taçlar eski StandardMaterial ile durağan ve hep yeşil (park/refüj taçları işaretlenmez).

const ENABLED: bool = true
const BASLANGIC_AY: int = 12
# takvim ayı → [ton rengi, ton_k, seyrek]
const MEVSIM: Dictionary = {
	1: [Color(0.42, 0.3, 0.2), 0.85, 0.62],
	2: [Color(0.42, 0.3, 0.2), 0.8, 0.58],
	3: [Color(0.55, 0.85, 0.3), 0.45, 0.3],
	4: [Color(0.5, 0.85, 0.3), 0.25, 0.05],
	5: [Color(0.4, 0.7, 0.25), 0.0, 0.0],
	6: [Color(0.4, 0.7, 0.25), 0.0, 0.0],
	7: [Color(0.4, 0.7, 0.25), 0.0, 0.0],
	8: [Color(0.55, 0.62, 0.22), 0.1, 0.0],
	9: [Color(0.75, 0.66, 0.22), 0.3, 0.03],
	10: [Color(0.85, 0.6, 0.18), 0.6, 0.12],
	11: [Color(0.82, 0.48, 0.16), 0.8, 0.3],
	12: [Color(0.6, 0.38, 0.2), 0.85, 0.48],
}

static var _malzeme: ShaderMaterial = null

var w = null
var _t: float = 0.0
var _gun: int = -1
var _tara: float = 0.0
var _sehir_ilk: bool = true


# sokak_kimlik3d taç mesh'i için malzeme (kapalıysa verilen eski malzeme döner).
static func malzeme(eski: Material) -> Material:
	if not ENABLED:
		return eski
	if _malzeme == null:
		_malzeme = ShaderMaterial.new()
		_malzeme.shader = preload("res://world3d/agac_ruzgar.gdshader")
	return _malzeme


static func takvim_ayi() -> int:
	return (BASLANGIC_AY - 1 + Game.month() - 1) % 12 + 1


func setup(w3d) -> void:
	w = w3d
	if not ENABLED:
		set_process(false)
		return
	malzeme(null)


func _process(delta: float) -> void:
	if _malzeme == null or w == null or w.main == null:
		return
	_t += delta
	_tara -= delta
	if _tara > 0.0:
		return
	_tara = 0.2
	var hamle: float = 0.5 + 0.5 * sin(_t * 0.21) * sin(_t * 0.067 + 1.3)
	var s: float = 0.3 + 0.5 * hamle
	if w.main.get("weather") != null and bool(w.main.weather.raining):
		s += 0.4
	var an: float = 0.7 + 0.9 * sin(_t * 0.011)
	_ver("ruzgar", clampf(s, 0.0, 1.2))
	_ver("yon", Vector2(cos(an), sin(an)))
	if Game.day != _gun or _sehir_ilk:
		_sehir_ilk = w.city == null or w.city.material == null
		_gun = Game.day
		_mevsim()


func _mevsim() -> void:
	var ay: int = takvim_ayi()
	var sonra: int = ay % 12 + 1
	var f: float = float((Game.day - 1) % 30) / 30.0
	var a: Array = MEVSIM[ay]
	var b: Array = MEVSIM[sonra]
	var c: Color = (a[0] as Color).lerp(b[0], f)
	_ver("ton", Vector3(c.r, c.g, c.b))
	_ver("ton_k", lerpf(float(a[1]), float(b[1]), f))
	_ver("seyrek", lerpf(float(a[2]), float(b[2]), f))


# v242: aynı değerler şehir malzemesine de (park + refüj taçları, city.gdshader "agac_" önekli).
func _ver(ad: String, v) -> void:
	_malzeme.set_shader_parameter(ad, v)
	if w.city != null and w.city.material != null:
		w.city.material.set_shader_parameter("agac_" + ad, v)
