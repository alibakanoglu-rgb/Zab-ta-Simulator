shader_type spatial;
render_mode cull_disabled;
// v38 martı: kanat uçları (|x| büyük) zamanla yukarı-aşağı çırpar; her örnek farklı evrede.
uniform float night = 0.0;

void vertex() {
	float ph = float(INSTANCE_ID) * 1.73;
	float w = abs(VERTEX.x);
	VERTEX.y += sin(TIME * 6.5 + ph) * w * 0.55;
}

void fragment() {
	ALBEDO = COLOR.rgb * (1.0 - night * 0.7);
	ROUGHNESS = 0.8;
}
