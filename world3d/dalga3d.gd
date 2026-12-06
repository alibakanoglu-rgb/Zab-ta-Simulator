extends RefCounted
# v277 G-GRAFİK (g) kalanı: "dalga yüksekliğine göre tekne/şamandıra sallanması".
#  * Su shader'ındaki (su2.gdshader) uzun dalgaların aynısı burada GDScript'te hesaplanır (aynı yön, dalga sayısı,
#    genlik, hız; shader TIME'ı ile aynı saat). Böylece tekne ve vapurlar gördüğün dalgayla birlikte iner-kalkar:
#    dalga tepesi altından geçerken yükselir, pruva-kıç ve iskele-sancak arasındaki yükseklik farkıyla baş vurur
#    (pitch) ve yalpa yapar (roll). Yan yana bağlı tekneler artık aynı anda değil, dalga geçtikçe sırayla sallanır.
#  * Kullanım: rıhtım tekneleri (water3d.gd), trafik vapurları (world3d._update_vehicles; binilen vapur hariç).
#  * Yağmurlu/ıslak havada sallantı biraz büyür (shader'da kısa kırışıklar da ıslaklıkla artar).
# KAPATMA: ENABLED = false (eski sinüs sallantısı geri gelir, vapurlar düz gider).

const ENABLED: bool = true
const DIRS: Array = [Vector2(0.8, 0.6), Vector2(-0.5, 0.86), Vector2(0.97, -0.24), Vector2(-0.3, -0.95), Vector2(0.2, 0.98)]
const KS: Array = [0.21, 0.37, 0.63, 1.1, 1.9]
const AMPS: Array = [0.10, 0.06, 0.035, 0.02, 0.01]

static var islak: float = 0.0               # world3d/water3d her kare yazabilir (0..1)


# Shader TIME: motor başlangıcından beri saniye, varsayılan 3600 sn'de başa sarar.
static func zaman() -> float:
	return fmod(float(Time.get_ticks_msec()) / 1000.0, 3600.0)


static func h(p: Vector2, t: float) -> float:
	var s: float = 0.0
	for i in 5:
		var d: Vector2 = DIRS[i]
		var k: float = KS[i]
		s += float(AMPS[i]) * sin(d.dot(p) * k + t * sqrt(9.8 * k))
	return s


# Gövde dönüşümüne dalga etkisi: L boy (yerel z), B en (yerel x), kazanc sallantı çarpanı. Taban (yaw/ölçek) korunur.
static func gemi(xf: Transform3D, L: float, B: float, kazanc: float) -> Transform3D:
	if not ENABLED:
		return xf
	var t: float = zaman()
	var o: Vector3 = xf.origin
	var bn: Basis = xf.basis.orthonormalized()
	var ileri: Vector3 = -bn.z
	var sag: Vector3 = bn.x
	var c: Vector2 = Vector2(o.x, o.z)
	var f2: Vector2 = Vector2(ileri.x, ileri.z) * (L * 0.5)
	var s2: Vector2 = Vector2(sag.x, sag.z) * (B * 0.5)
	var hb: float = h(c + f2, t)
	var hk: float = h(c - f2, t)
	var hs: float = h(c + s2, t)
	var hi: float = h(c - s2, t)
	var g: float = kazanc * (1.0 + 0.7 * clampf(islak, 0.0, 1.0))
	var pitch: float = atan((hb - hk) / maxf(L, 0.5)) * g
	var roll: float = atan((hs - hi) / maxf(B, 0.5)) * g * 1.6
	var kalk: float = (hb + hk + hs + hi) * 0.25 * minf(g, 1.6)
	var yeni: Basis = xf.basis * Basis(Vector3.RIGHT, pitch) * Basis(Vector3.BACK, roll)
	return Transform3D(yeni, o + Vector3(0.0, kalk, 0.0))
