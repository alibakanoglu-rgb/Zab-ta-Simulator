extends RefCounted
# v181 D-GRAFİK (e): Saate göre renk derecelendirme (film tarzı "split toning").
# post.gdshader'a gölge rengi, ışık rengi, güç ve doygunluk farkı verir: sabah şeftali-mor, öğlen nötr, altın saatte
# turuncu ışık + mor gölge, gece sodyum turuncusu + lacivert gölge (GTA'nın gece İstanbul'u), yağmurda soğuk ve soluk.
# Ton parlaklığı korur (renk normalize edilir), yalnız renk karakterini değiştirir; vinyet/gren/S eğrisiyle birlikte çalışır.
# Bağ: grafik_ek3d.gd update() → RD.uygula(_mat, saat, gün, yağmur). Kalite Düşük'te post katmanı zaten kapalı.
# KAPATMA: ENABLED = false → güç 0 (eski görüntü birebir).

const ENABLED: bool = true
const GUC_CARPAN: float = 1.0                # genel ayar: 0.5 = daha hafif, 1.5 = daha sinematik
# [saat, gölge rengi, ışık rengi, güç, doygunluk farkı]
const ANAHTAR: Array = [
	[0.0, Color(0.36, 0.46, 0.78), Color(1.0, 0.74, 0.46), 0.15, -0.04],
	[5.0, Color(0.4, 0.46, 0.78), Color(1.0, 0.78, 0.6), 0.14, -0.05],
	[6.5, Color(0.55, 0.55, 0.86), Color(1.0, 0.84, 0.7), 0.13, 0.0],
	[8.5, Color(0.6, 0.68, 0.84), Color(1.0, 0.95, 0.86), 0.08, 0.02],
	[12.0, Color(0.62, 0.76, 0.8), Color(1.0, 0.98, 0.93), 0.05, 0.03],
	[15.5, Color(0.6, 0.7, 0.82), Color(1.0, 0.94, 0.84), 0.07, 0.03],
	[17.8, Color(0.52, 0.5, 0.78), Color(1.0, 0.78, 0.52), 0.16, 0.06],
	[19.3, Color(0.45, 0.44, 0.75), Color(1.0, 0.7, 0.5), 0.15, 0.0],
	[20.5, Color(0.36, 0.46, 0.78), Color(1.0, 0.74, 0.46), 0.15, -0.04],
	[24.0, Color(0.36, 0.46, 0.78), Color(1.0, 0.74, 0.46), 0.15, -0.04]]
const YAGMUR: Array = [Color(0.55, 0.66, 0.78), Color(0.86, 0.9, 0.96), 0.12, -0.16]


static func uygula(mat: ShaderMaterial, h: float, yagmur: bool) -> void:
	if mat == null:
		return
	if not ENABLED:
		mat.set_shader_parameter("ton_guc", 0.0)
		return
	var hh: float = fposmod(h, 24.0)
	var a: Array = ANAHTAR[0]
	var b: Array = ANAHTAR[ANAHTAR.size() - 1]
	for i in range(ANAHTAR.size() - 1):
		if hh >= float(ANAHTAR[i][0]) and hh <= float(ANAHTAR[i + 1][0]):
			a = ANAHTAR[i]
			b = ANAHTAR[i + 1]
			break
	var span: float = maxf(0.001, float(b[0]) - float(a[0]))
	var k: float = smoothstep(0.0, 1.0, clampf((hh - float(a[0])) / span, 0.0, 1.0))
	var golge: Color = (a[1] as Color).lerp(b[1], k)
	var isik: Color = (a[2] as Color).lerp(b[2], k)
	var guc: float = lerpf(float(a[3]), float(b[3]), k)
	var doy: float = lerpf(float(a[4]), float(b[4]), k)
	if yagmur:
		golge = golge.lerp(YAGMUR[0], 0.7)
		isik = isik.lerp(YAGMUR[1], 0.7)
		guc = lerpf(guc, float(YAGMUR[2]), 0.7)
		doy += float(YAGMUR[3])
	mat.set_shader_parameter("ton_golge", Vector3(golge.r, golge.g, golge.b))
	mat.set_shader_parameter("ton_isik", Vector3(isik.r, isik.g, isik.b))
	mat.set_shader_parameter("ton_guc", guc * GUC_CARPAN)
	mat.set_shader_parameter("ton_doygunluk", doy)
