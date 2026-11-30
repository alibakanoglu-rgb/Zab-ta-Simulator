extends RefCounted
# H3 (v33): şehir malzemesine prosedürel doku katmanı. Dokular tools/doku_uret.py ile üretilir
# (art/textures/: sıva, kesme taş, asfalt, grafiti). city.gdshader `doku` > 0.5 iken kullanır:
# sıva lekeleri, taş blok deseni, pencere altı akıntı izi, zemin hizası kir, zemin katta grafiti
# ve yırtık afiş, asfaltta tane + çatlak + yama.
# KAPATMA: ENABLED = false → shader eski düz renklerle çizer.

const ENABLED: bool = true
const TEX: Dictionary = {
	"siva_tex": "res://art/textures/siva.png",
	"tas_tex": "res://art/textures/tas.png",
	"asfalt_tex": "res://art/textures/asfalt.png",
	"grafiti_tex": "res://art/textures/grafiti.png"}


static func apply(mat: ShaderMaterial) -> void:
	if not ENABLED or mat == null:
		return
	for k in TEX:
		var path: String = TEX[k]
		if not ResourceLoader.exists(path):
			push_warning("doku yok: " + path)
			return                                  # biri eksikse hiç açma (yarım görünüm olmasın)
	for k in TEX:
		var tex: Texture2D = load(TEX[k]) as Texture2D
		mat.set_shader_parameter(k, tex)
	mat.set_shader_parameter("doku", 1.0)
