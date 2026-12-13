extends RefCounted
# v438 gerçekçilik turu: iç mekân ortak malzemesi (world3d/ic_malzeme.gdshader). mekan_ici3d.gd'nin _mat'ı (bütün
# iç mekân türleri, ic_sablon modülleri, masa/sandalye, kesinti karanlığı aynı malzemeyi paylaşır) StandardMaterial3D
# yerine bu shader olur: yüz lekesi + pürüz, cilalı döşeme, döşeme teması gölgesi, süpürgelik kiri, koyu tavan.
# Oda kurulurken ayar(_mat, floor_y) çağrılır; açık hava çay bahçesinde taban -1000 (temas gölgesi kapalı).
# KAPATMA: ENABLED = false → eski düz StandardMaterial3D (vertex renk, roughness 0.85).

const ENABLED: bool = true
const SHADER: Shader = preload("res://world3d/ic_malzeme.gdshader")


static func yap() -> Material:
	if not ENABLED:
		var sm: StandardMaterial3D = StandardMaterial3D.new()
		sm.vertex_color_use_as_albedo = true
		sm.roughness = 0.85
		return sm
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = SHADER
	return m


static func ayar(m: Material, taban: float) -> void:
	if m is ShaderMaterial:
		(m as ShaderMaterial).set_shader_parameter("taban", taban)
