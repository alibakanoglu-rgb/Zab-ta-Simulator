shader_type spatial;
// v476 berber direği: silindir UV'sinde sarmal kırmızı-beyaz-mavi şerit, TIME ile döner (dönme hissi, kod gerektirmez).
// Cam kılıf parlaklığı + hafif iç ışık (geceleri sokaktan seçilsin).
uniform float hiz = 0.45;
uniform float isik = 0.35;

void fragment() {
	float s = fract(UV.x * 2.0 + UV.y * 3.0 - TIME * hiz);
	vec3 c = vec3(0.96, 0.96, 0.94);
	if (s < 0.25) {
		c = vec3(0.82, 0.08, 0.08);
	} else if (s >= 0.5 && s < 0.75) {
		c = vec3(0.08, 0.18, 0.62);
	}
	ALBEDO = c;
	ROUGHNESS = 0.12;
	SPECULAR = 0.7;
	EMISSION = c * isik;
}
