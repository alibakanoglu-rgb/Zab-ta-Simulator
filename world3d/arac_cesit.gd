extends RefCounted
# v84 U6 araç çeşitliliği: trafikteki sıradan arabaların bir kısmı 3D'de başka araç olarak çizilir.
#   kurye motosikleti (kırmızı "Doyurgan" kutusu, kasklı kurye) · panel kamyonet (turuncu "Trendoş Kargo" bandı)
#   · servis minibüsü (önde yanan sarı SERVİS levhası) · çöp kamyonu (yeşil sıkıştırıcı, arkada basamakta görevli,
#   turuncu döner lamba) · ambulans (112, kırmızı-mavi çakar) · itfaiye (kırmızı, tavanda merdiven, çakar).
# Çakarlar vehicle.gdshader'da köşe alfası 0.9 ile yanıp söner. 2D mantığa dokunmaz; yalnız hız çarpanı
# bir kez uygulanır (kurye hızlı, çöp kamyonu ağır — arkasında kuyruk olur).
# KAPATMA: ENABLED = false → herkes v83'teki gibi sedan/taksi.

const ENABLED: bool = true
const VM = preload("res://world3d/vehicle_mesh.gd")
const KINDS: Array = ["kurye", "kamyonet", "servis", "cop", "ambulans", "itfaiye"]
const SPEED: Dictionary = {"kurye": 1.2, "kamyonet": 0.95, "servis": 1.0, "cop": 0.62, "ambulans": 1.3, "itfaiye": 1.12}
const FLASH_R: Color = Color(0.95, 0.08, 0.06, 0.9)     # a = 0.9 → shader çakar (kırmızı faz)
const FLASH_B: Color = Color(0.1, 0.3, 1.0, 0.9)        # mavi faz
const FLASH_A: Color = Color(1.0, 0.55, 0.05, 0.9)      # turuncu döner lamba
const WHITE: Color = Color(0.95, 0.95, 0.94, 0.5)
const RED: Color = Color(0.78, 0.1, 0.1, 0.5)
const SKIN: Color = Color(0.78, 0.58, 0.45, 0.5)


# Sıradan arabanın (taksi değil) türü: [] → değişmez, yoksa [tür, gövde rengi].
static func pick(v: Dictionary, h: int) -> Array:
	if not ENABLED:
		return []
	var r: int = (h / 13) % 100
	var k: String = ""
	var c: Color = Color(0.93, 0.93, 0.92)
	if r < 9:
		k = "kurye"
		var tanks: Array = [Color(0.15, 0.15, 0.17), Color(0.75, 0.12, 0.1), Color(0.2, 0.3, 0.6), Color(0.85, 0.85, 0.85)]
		c = tanks[(h / 7) % tanks.size()]
	elif r < 16:
		k = "kamyonet"
		if (h / 11) % 4 == 0:
			c = Color(0.55, 0.57, 0.6)
	elif r < 20:
		k = "servis"
	elif r < 22:
		k = "cop"
	elif r < 24:
		k = "ambulans"
	elif r < 25:
		k = "itfaiye"
	if k == "":
		return []
	if not v.has("ac_sp"):
		v["ac_sp"] = true                                   # hız çarpanı bir kez (pick sık çağrılır)
		v["speed"] = float(v["speed"]) * float(SPEED[k])
		if k == "ambulans" or k == "itfaiye":
			v["acil"] = true                                # v85: world/acil_arac.gd yol verme + siren
	return [k, c]


static func meshes() -> Dictionary:
	return {"kurye": kurye(), "kamyonet": kamyonet(), "servis": servis(), "cop": cop(), "ambulans": ambulans(), "itfaiye": itfaiye()}


static func _st() -> SurfaceTool:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


static func _b(st: SurfaceTool, c: Vector3, s: Vector3, col: Color) -> void:
	VM.box(st, c, s, col)


# Ön -Z. Gövde (depo) rengi INSTANCE_CUSTOM; kurye ve kutu sabit.
static func kurye() -> ArrayMesh:
	var st: SurfaceTool = _st()
	for z in [-0.72, 0.68]:
		_b(st, Vector3(0, 0.3, float(z)), Vector3(0.12, 0.6, 0.6), VM.TIRE)
		_b(st, Vector3(0, 0.3, float(z)), Vector3(0.14, 0.26, 0.26), VM.RIM)
	_b(st, Vector3(0, 0.62, -0.12), Vector3(0.32, 0.3, 0.86), VM.BODY)                 # depo/gövde
	_b(st, Vector3(0, 0.5, 0.45), Vector3(0.28, 0.24, 0.6), VM.BODY)                   # arka kaporta
	_b(st, Vector3(0, 0.8, 0.32), Vector3(0.3, 0.08, 0.62), VM.TRIM)                   # sele
	_b(st, Vector3(0, 0.66, -0.66), Vector3(0.07, 0.62, 0.07), VM.TRIM)                # çatal
	_b(st, Vector3(0, 1.0, -0.58), Vector3(0.7, 0.04, 0.04), VM.TRIM)                  # gidon
	_b(st, Vector3(0, 0.9, -0.76), Vector3(0.16, 0.13, 0.06), VM.HEAD)
	_b(st, Vector3(0, 0.74, 0.8), Vector3(0.12, 0.06, 0.04), VM.TAIL)
	# Doyurgan kutusu
	_b(st, Vector3(0, 1.2, 0.72), Vector3(0.5, 0.48, 0.5), Color(0.86, 0.14, 0.12, 0.5))
	_b(st, Vector3(0, 1.22, 0.72), Vector3(0.52, 0.08, 0.52), WHITE)
	# kurye: mont, pantolon, kask
	var mont: Color = Color(0.9, 0.3, 0.1, 0.5)
	var pant: Color = Color(0.12, 0.13, 0.18, 0.5)
	for sx in [-1.0, 1.0]:
		_b(st, Vector3(sx * 0.13, 0.86, 0.08), Vector3(0.14, 0.14, 0.5), pant)            # uyluk
		_b(st, Vector3(sx * 0.17, 0.56, -0.18), Vector3(0.12, 0.46, 0.12), pant)          # baldır
		_b(st, Vector3(sx * 0.17, 0.32, -0.24), Vector3(0.11, 0.08, 0.22), VM.TRIM)       # ayakkabı
		_b(st, Vector3(sx * 0.25, 1.22, -0.2), Vector3(0.1, 0.1, 0.62), mont)             # kollar gidona
		_b(st, Vector3(sx * 0.3, 1.02, -0.52), Vector3(0.08, 0.08, 0.08), SKIN)
	_b(st, Vector3(0, 1.25, 0.18), Vector3(0.42, 0.58, 0.26), mont)
	_b(st, Vector3(0, 1.62, 0.14), Vector3(0.14, 0.12, 0.14), SKIN)
	_b(st, Vector3(0, 1.78, 0.12), Vector3(0.28, 0.28, 0.32), Color(0.1, 0.1, 0.12, 0.5))   # kask
	_b(st, Vector3(0, 1.76, -0.045), Vector3(0.22, 0.1, 0.02), VM.GLASS)                    # vizör
	return st.commit()


# Panel kamyonet (Transit tipi): gövde rengi INSTANCE_CUSTOM (çoğu beyaz), turuncu kargo bandı.
static func kamyonet() -> ArrayMesh:
	var st: SurfaceTool = _st()
	var w: float = 1.96
	_b(st, Vector3(0, 1.3, 0.45), Vector3(w, 1.9, 4.3), VM.BODY)                     # yük bölümü
	_b(st, Vector3(0, 0.82, -2.1), Vector3(w - 0.04, 0.9, 0.9), VM.BODY)              # burun
	_b(st, Vector3(0, 1.55, -1.72), Vector3(w - 0.14, 0.62, 0.12), VM.GLASS)          # ön cam
	_b(st, Vector3(0, 1.6, -1.18), Vector3(w + 0.01, 0.52, 0.9), VM.GLASS)            # kabin yan camları
	_b(st, Vector3(0, 1.3, 1.1), Vector3(w + 0.012, 0.34, 2.9), Color(0.95, 0.5, 0.1, 0.5))   # kargo bandı
	_b(st, Vector3(0, 1.3, 2.61), Vector3(0.04, 1.7, 0.02), VM.TRIM)                  # arka kapı arası
	_b(st, Vector3(0, 0.46, -2.56), Vector3(w + 0.04, 0.22, 0.12), VM.TRIM)
	_b(st, Vector3(0, 0.46, 2.62), Vector3(w + 0.04, 0.2, 0.1), VM.TRIM)
	_b(st, Vector3(0, 0.78, -2.56), Vector3(0.7, 0.2, 0.04), VM.TRIM)                  # ızgara
	for sx in [-0.68, 0.68]:
		_b(st, Vector3(sx, 0.95, -2.57), Vector3(0.32, 0.16, 0.04), VM.HEAD)
		_b(st, Vector3(sx * 1.2, 0.9, 2.62), Vector3(0.12, 0.38, 0.04), VM.TAIL)
		_b(st, Vector3(sx * 1.55, 1.55, -1.55), Vector3(0.12, 0.2, 0.08), VM.TRIM)     # ayna
	VM._wheels(st, w / 2.0 - 0.08, [-1.6, 1.7], 0.36)
	return st.commit()


# Servis minibüsü (Sprinter tipi, yüksek tavan): beyaz, sarı alt şerit, önde yanan SERVİS levhası.
static func servis() -> ArrayMesh:
	var st: SurfaceTool = _st()
	var w: float = 2.02
	var l: float = 6.4
	_b(st, Vector3(0, 0.95, 0.35), Vector3(w, 1.2, l - 0.7), WHITE)
	_b(st, Vector3(0, 0.8, -2.85), Vector3(w - 0.04, 0.9, 0.7), WHITE)                # burun
	_b(st, Vector3(0, 0.62, 0.35), Vector3(w + 0.01, 0.18, l - 0.7), Color(0.95, 0.75, 0.1, 0.5))   # sarı şerit
	_b(st, Vector3(0, 1.95, 0.35), Vector3(w, 0.8, l - 0.8), VM.GLASS)
	_b(st, Vector3(0, 2.6, 0.35), Vector3(w, 0.5, l - 0.7), WHITE)
	for i in 5:
		_b(st, Vector3(0, 1.95, -2.2 + float(i) * 1.25), Vector3(w + 0.01, 0.8, 0.1), WHITE)
	_b(st, Vector3(0, 1.9, -2.5), Vector3(w - 0.12, 0.8, 0.1), VM.GLASS)               # ön cam
	_b(st, Vector3(0, 2.62, -2.52), Vector3(1.1, 0.26, 0.04), Color(1.0, 0.85, 0.1, 1.0))   # SERVİS levhası
	_b(st, Vector3(0, 0.5, -3.22), Vector3(w + 0.04, 0.22, 0.12), VM.TRIM)
	for sx in [-0.7, 0.7]:
		_b(st, Vector3(sx, 0.95, -3.22), Vector3(0.3, 0.16, 0.04), VM.HEAD)
		_b(st, Vector3(sx * 1.25, 1.05, l / 2.0 + 0.02), Vector3(0.14, 0.4, 0.04), VM.TAIL)
	VM._wheels(st, w / 2.0 - 0.08, [-2.2, 1.9], 0.37)
	return st.commit()


# Belediye çöp kamyonu: beyaz kabin, yeşil sıkıştırıcı kasa, arkada konteyner ve basamakta turuncu yelekli görevli.
static func cop() -> ArrayMesh:
	var st: SurfaceTool = _st()
	var w: float = 2.5
	var green: Color = Color(0.22, 0.52, 0.3, 0.5)
	_b(st, Vector3(0, 1.55, -3.3), Vector3(w, 2.0, 1.7), WHITE)                        # kabin
	_b(st, Vector3(0, 1.95, -4.16), Vector3(w - 0.2, 0.8, 0.04), VM.GLASS)
	_b(st, Vector3(0, 1.95, -3.3), Vector3(w + 0.01, 0.6, 1.1), VM.GLASS)              # kabin yan camı
	_b(st, Vector3(0, 0.75, 0.6), Vector3(w - 0.4, 0.4, 6.6), VM.TRIM)                 # şasi
	_b(st, Vector3(0, 2.0, 0.6), Vector3(w, 2.5, 5.0), green)                          # sıkıştırıcı
	_b(st, Vector3(0, 1.3, 0.6), Vector3(w + 0.012, 0.22, 5.0), WHITE)                 # beyaz bant
	for zr in [-1.4, -0.2, 1.0, 2.2]:
		_b(st, Vector3(0, 2.0, float(zr)), Vector3(w + 0.02, 2.5, 0.08), Color(0.17, 0.42, 0.24, 0.5))   # kaburga
	_b(st, Vector3(0, 1.75, 3.6), Vector3(w - 0.1, 2.1, 1.0), Color(0.16, 0.38, 0.22, 0.5))   # arka kapak
	_b(st, Vector3(0, 0.75, 4.25), Vector3(1.9, 0.08, 0.4), VM.RIM)                    # basamak
	_b(st, Vector3(0.3, 1.0, 4.35), Vector3(1.0, 0.9, 0.55), Color(0.45, 0.47, 0.5, 0.5))   # kaldırılan konteyner
	# basamaktaki görevli
	var vest: Color = Color(1.0, 0.5, 0.05, 0.5)
	_b(st, Vector3(-0.75, 1.05, 4.3), Vector3(0.3, 0.5, 0.2), Color(0.15, 0.2, 0.3, 0.5))
	_b(st, Vector3(-0.75, 1.55, 4.3), Vector3(0.4, 0.55, 0.24), vest)
	_b(st, Vector3(-0.75, 1.55, 4.3), Vector3(0.42, 0.06, 0.26), Color(0.9, 0.9, 0.85, 1.0))   # reflektör bant
	_b(st, Vector3(-0.75, 1.95, 4.3), Vector3(0.2, 0.24, 0.2), SKIN)
	_b(st, Vector3(-0.55, 1.75, 4.05), Vector3(0.08, 0.5, 0.08), vest)                 # tutunan kol
	_b(st, Vector3(0, 2.62, -3.2), Vector3(0.3, 0.16, 0.3), FLASH_A)                  # döner lamba
	_b(st, Vector3(0, 0.5, -4.2), Vector3(w + 0.04, 0.24, 0.14), VM.TRIM)
	for sx in [-0.95, 0.95]:
		_b(st, Vector3(sx, 0.9, -4.2), Vector3(0.3, 0.16, 0.04), VM.HEAD)
		_b(st, Vector3(sx * 1.15, 0.85, 4.12), Vector3(0.14, 0.3, 0.04), VM.TAIL)
	VM._wheels(st, w / 2.0 - 0.1, [-3.0, 1.7, 2.9], 0.5)
	return st.commit()


# 112 ambulans: yüksek beyaz kasa, kırmızı bant ve dama şerit, tavanda kırmızı-mavi çakar.
static func ambulans() -> ArrayMesh:
	var st: SurfaceTool = _st()
	var w: float = 2.02
	_b(st, Vector3(0, 1.4, 0.55), Vector3(w, 2.1, 4.1), WHITE)                         # hasta bölümü
	_b(st, Vector3(0, 0.85, -2.1), Vector3(w - 0.04, 0.95, 1.1), WHITE)                # burun
	_b(st, Vector3(0, 1.55, -1.5), Vector3(w - 0.14, 0.62, 0.12), VM.GLASS)
	_b(st, Vector3(0, 1.62, -1.0), Vector3(w + 0.01, 0.5, 0.75), VM.GLASS)
	_b(st, Vector3(0, 1.2, 0.55), Vector3(w + 0.012, 0.22, 4.1), Color(0.85, 0.08, 0.08, 0.5))   # kırmızı bant
	for i in 14:
		var z: float = -1.45 + float(i) * 0.3
		var cc: Color = Color(0.95, 0.85, 0.1, 0.5) if i % 2 == 0 else Color(0.85, 0.08, 0.08, 0.5)
		_b(st, Vector3(0, 0.82, z), Vector3(w + 0.014, 0.22, 0.3), cc)               # dama şerit
	for sx in [-1.0, 1.0]:
		_b(st, Vector3(sx * (w * 0.5 + 0.01), 1.85, 1.3), Vector3(0.01, 0.5, 0.5), Color(0.85, 0.08, 0.08, 0.5))   # yan haç
		_b(st, Vector3(sx * (w * 0.5 + 0.012), 1.85, 1.3), Vector3(0.01, 0.16, 0.16), WHITE)
	_b(st, Vector3(-0.4, 2.52, -1.1), Vector3(0.7, 0.14, 0.3), FLASH_R)               # tavan çakar
	_b(st, Vector3(0.4, 2.52, -1.1), Vector3(0.7, 0.14, 0.3), FLASH_B)
	_b(st, Vector3(-0.85, 2.5, 2.55), Vector3(0.2, 0.14, 0.1), FLASH_B)
	_b(st, Vector3(0.85, 2.5, 2.55), Vector3(0.2, 0.14, 0.1), FLASH_R)
	_b(st, Vector3(0, 0.5, -2.66), Vector3(w + 0.04, 0.22, 0.12), VM.TRIM)
	for sx2 in [-0.68, 0.68]:
		_b(st, Vector3(sx2, 0.95, -2.67), Vector3(0.32, 0.16, 0.04), VM.HEAD)
		_b(st, Vector3(sx2 * 1.25, 1.1, 2.62), Vector3(0.12, 0.4, 0.04), VM.TAIL)
	VM._wheels(st, w / 2.0 - 0.08, [-1.75, 1.75], 0.37)
	return st.commit()


# İtfaiye: kırmızı kabin ve kasa, gümüş kepenkler, tavanda merdiven, çakar.
static func itfaiye() -> ArrayMesh:
	var st: SurfaceTool = _st()
	var w: float = 2.5
	var red: Color = Color(0.78, 0.07, 0.06, 0.5)
	var steel: Color = Color(0.7, 0.72, 0.75, 0.5)
	_b(st, Vector3(0, 1.55, -3.55), Vector3(w, 2.1, 1.9), red)                         # kabin
	_b(st, Vector3(0, 2.05, -4.51), Vector3(w - 0.2, 0.75, 0.04), VM.GLASS)
	_b(st, Vector3(0, 2.05, -3.55), Vector3(w + 0.01, 0.6, 1.4), VM.GLASS)
	_b(st, Vector3(0, 1.55, 1.0), Vector3(w, 2.2, 7.0), red)                           # kasa
	for zk in [-1.6, 0.1, 1.8, 3.4]:
		_b(st, Vector3(0, 1.6, float(zk)), Vector3(w + 0.014, 1.5, 1.4), steel)        # kepenkler
	_b(st, Vector3(0, 0.75, 1.0), Vector3(w + 0.016, 0.16, 7.0), WHITE)                # beyaz şerit
	_b(st, Vector3(0, 2.62, -3.55), Vector3(w - 0.3, 0.06, 1.0), WHITE)                # kabin tavan şeridi
	# merdiven
	for sx in [-0.45, 0.45]:
		_b(st, Vector3(sx, 2.85, 0.6), Vector3(0.08, 0.1, 7.6), steel)
	for i in 19:
		_b(st, Vector3(0, 2.85, -3.0 + float(i) * 0.4), Vector3(0.9, 0.05, 0.05), steel)
	_b(st, Vector3(0, 2.72, 4.0), Vector3(0.6, 0.25, 0.6), Color(0.3, 0.3, 0.32, 0.5))   # döner tabla
	_b(st, Vector3(-0.5, 2.7, -3.9), Vector3(0.8, 0.14, 0.3), FLASH_R)
	_b(st, Vector3(0.5, 2.7, -3.9), Vector3(0.8, 0.14, 0.3), FLASH_B)
	_b(st, Vector3(0, 0.55, -4.55), Vector3(w + 0.04, 0.28, 0.16), steel)
	for sx2 in [-0.95, 0.95]:
		_b(st, Vector3(sx2, 0.95, -4.55), Vector3(0.3, 0.16, 0.04), VM.HEAD)
		_b(st, Vector3(sx2 * 1.1, 0.9, 4.52), Vector3(0.14, 0.3, 0.04), VM.TAIL)
		_b(st, Vector3(sx2 * 1.15, 1.25, 4.4), Vector3(0.12, 0.12, 0.12), FLASH_A)
	VM._wheels(st, w / 2.0 - 0.1, [-3.4, 2.4, 3.6], 0.5)
	return st.commit()
