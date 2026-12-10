extends RefCounted
# v389 (kullanıcı 10.12 "artık bir şeyler birbirinin içine geçmesin"): yaya yerleşim düzeni.
#  * Yayalar birbirinin içinden geçmez: 0.75 m'den yakın iki yaya yana itilir (kaba ızgara, yalnız kameraya yakın olanlar).
#  * Oyuncunun ve görev kişilerinin (Amir Rıza, nöbetçi memur...) içine girmez: 1 m'de kenara çekilir, yön değiştirir.
#  * Sokak eşyasının (bank, direk, kulübe: Game.solid_at) içine yürümez; içinde doğduysa çıkabilir.
# npc_layer._process her kare çağırır. KAPATMA: ENABLED = false.

const ENABLED: bool = true
const YAKIN: float = 6.0          # px (0.75 m) yaya-yaya
const KISI: float = 8.0           # px (1 m) oyuncu / görev kişisi
const HUCRE: float = 8.0

static var engeller: Array = []   # Vector2 px; gorev_kisi3d kurar/temizler


# np adımı sokak eşyasına giriyorsa false (pp zaten içindeyse çıkabilsin).
static func adim_serbest(pp: Vector2, np: Vector2) -> bool:
	if not ENABLED:
		return true
	return not Game.solid_at(np, 2.0) or Game.solid_at(pp, 2.0)


static func uygula(peds: Array, fp: Vector2, cull: float, oyuncu: Vector2) -> void:
	if not ENABLED:
		return
	var izgara: Dictionary = {}
	var aktif: Array = []
	for ped in peds:
		var p: Vector2 = ped["p"]
		if absf(p.x - fp.x) > cull * 0.5 or absf(p.y - fp.y) > cull * 0.5:
			continue
		if ped.has("cross") or ped.has("wait"):
			continue
		aktif.append(ped)
		var key: Vector2i = Vector2i(int(floorf(p.x / HUCRE)), int(floorf(p.y / HUCRE)))
		if izgara.has(key):
			(izgara[key] as Array).append(ped)
		else:
			izgara[key] = [ped]
	var kisiler: Array = engeller.duplicate()
	kisiler.append(oyuncu)
	for ped in aktif:
		var p: Vector2 = ped["p"]
		var it: Vector2 = Vector2.ZERO
		var c: Vector2i = Vector2i(int(floorf(p.x / HUCRE)), int(floorf(p.y / HUCRE)))
		for dx in [-1, 0, 1]:
			for dy in [-1, 0, 1]:
				var k: Vector2i = c + Vector2i(int(dx), int(dy))
				if not izgara.has(k):
					continue
				for o in izgara[k]:
					if is_same(o, ped):
						continue
					var d: Vector2 = p - Vector2(o["p"])
					var l: float = d.length()
					if l < YAKIN:
						it += (d / l if l > 0.01 else Vector2.from_angle(float(ped["ph"]) * 7.0)) * (YAKIN - l) * 0.5
		for q0 in kisiler:
			var q: Vector2 = q0
			var d2: Vector2 = p - q
			var l2: float = d2.length()
			if l2 < KISI:
				it += (d2 / l2 if l2 > 0.01 else Vector2.RIGHT) * (KISI - l2)
				var v: Vector2 = ped["v"]
				if v.dot(-d2) > 0.0:
					ped["v"] = v.reflect(d2.normalized()) if l2 > 0.01 else -v
		if it != Vector2.ZERO:
			var np: Vector2 = p + it.limit_length(3.0)
			if Game.is_land(np) and adim_serbest(p, np):
				ped["p"] = np
