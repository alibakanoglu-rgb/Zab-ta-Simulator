extends RefCounted
# v187 K7a: Metro istasyonu bilet holü (ic_temel3d.gd tür modülü). Referans: art/referans/metro/bilet_holu_turnike.jpg,
# gözlem docs/detay-gecesi.md §4.
#  * Sokaktaki metro girişinde (mekân adı "metro (") E → merdivenden inilen bilet holü: krem seramik duvar + gri yatay şerit,
#    açık gri granit zemin, metal ızgara asma tavan ve iki uzun LED şerit, solda Şehirkart dolum makinesi + turist bilgi
#    tabelası, ortada 6 paslanmaz turnike (yeşil ok), sağda engelli kapısı, sağ duvarda istasyona göre motifli çini pano,
#    lacivert yön tabelaları; turnikelerin ardında perona inen yürüyen merdiven ağzı ve gidip gelen yolcular.
#  * Turnikede E → kart bas → sokağa değil doğrudan sefer menüsüne (main._open_transit; tünel ekranı metro_giris3d.ride).
#    Peron ve tren içi görsel bekliyor (K7b).
#  * Saat: sabah 07-09.30 ve akşam 17-19.30 kalabalık.
# KAPATMA: ic_temel3d.gd TURLER'den "metro" satırını sil (girişte E eskisi gibi doğrudan sefer menüsü açar).

const PS = preload("res://world3d/ic_sablon/personel3d.gd")   # v203 D5 çalışan modelleri
const MAKINE_P: Vector2 = Vector2(-5.0, 3.3)
const TURNIKE_P: Vector2 = Vector2(0.0, 4.7)
const GUV_P: Vector2 = Vector2(5.6, 4.6)
const EN_COK: int = 20
const LAF: Array = ["Sayın yolcularımız, lütfen sarı çizginin gerisinde bekleyiniz.", "Kartımı okutmuyor! — Ters tutuyorsun abla.",
	"Hacıosman'a giden tren 2 dakika sonra... 3 dakika... gelmiş, kaçırdık.", "Turnike bip dedi, kimse geçmedi, herkes birbirine baktı.",
	"Yürüyen merdivende sağda durulur! — Herkes solda.", "Bir turist haritayı ters tutuyor; harita da metro gibi, iki yönlü."]
const SOHBET: Array = ["\"Zabıta bey, gece son seferden sonra burada ne olur biliyor musunuz? Hiçbir şey. Çok güzel.\"",
	"\"Turnikenin altından geçen gençleri ben yakalarım, merdivenden kaçanları siz yakalayın.\"",
	"\"Bu çiniler İznik usulü; her istasyonda başka çiçek. Yolcular bakmıyor ama turistler fotoğraflıyor.\""]
const CINI: Array = [[Color(0.1, 0.2, 0.55), Color(0.8, 0.15, 0.15), Color(0.15, 0.6, 0.65)],
	[Color(0.15, 0.45, 0.7), Color(0.9, 0.55, 0.15), Color(0.1, 0.2, 0.45)],
	[Color(0.1, 0.35, 0.3), Color(0.75, 0.1, 0.2), Color(0.2, 0.25, 0.6)]]

var _yolcu: Array = []                       # {"e": npc, "x0", "x1", "z", "v"}


func _istasyon(t) -> String:
	return String(t._v.get("n", "Metro")).get_slice(" metro", 0)


func kur(t, st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool) -> void:
	var krem: Color = Color(0.9, 0.86, 0.76)
	t._oda(st, gl, wn, -7.0, 7.0, 11.0, 3.4, Color(0.72, 0.72, 0.73), Color(0.67, 0.67, 0.68), krem, Color(0.86, 0.82, 0.72), 1.2, Color(0.74, 0.75, 0.77), 0.8)
	# ön cephe camlarını kapat (yer altı): krem duvar; kapı boşluğu = sokaktan inen merdivenin dibi
	for sx in [-1.0, 1.0]:
		var a0: float = 0.85 * float(sx)
		var a1: float = 7.0 * float(sx)
		t._b(st, minf(a0, a1), 0.0, 0.0, maxf(a0, a1), 3.4, 0.06, krem)
	# gri yatay şerit (yan ve arka duvar)
	t._b(st, -6.99, 1.3, 0.06, -6.95, 1.45, 11.0, Color(0.55, 0.56, 0.58))
	t._b(st, 6.95, 1.3, 0.06, 6.99, 1.45, 11.0, Color(0.55, 0.56, 0.58))
	t._b(st, -7.0, 1.3, 10.95, 7.0, 1.45, 10.99, Color(0.55, 0.56, 0.58))
	t._b(st, -0.85, 1.3, 0.06, -7.0, 1.45, 0.1, Color(0.55, 0.56, 0.58))
	t._b(st, 0.85, 1.3, 0.06, 7.0, 1.45, 0.1, Color(0.55, 0.56, 0.58))
	# asma tavan ızgarası + iki uzun LED şerit
	for i in range(14):
		t._b(st, -7.0, 3.3, 0.4 + float(i) * 0.8, 7.0, 3.34, 0.43 + float(i) * 0.8, Color(0.6, 0.61, 0.63))
	for lx in [-3.0, 3.0]:
		t._b(gl, float(lx) - 0.08, 3.26, 0.8, float(lx) + 0.08, 3.3, 10.4, Color(0.95, 0.97, 1.0))
	for lz in [2.5, 8.0]:
		var ol: OmniLight3D = OmniLight3D.new()
		ol.position = Vector3(0.0, 2.9, float(lz))
		ol.omni_range = 9.0
		ol.light_color = Color(0.95, 0.97, 1.0)
		ol.shadow_enabled = false
		t._root.add_child(ol)
		t._lights.append(ol)
	# Şehirkart dolum makinesi (sol) + turist bilgi tabelası
	t._b(st, -6.95, 0.0, 2.9, -6.2, 1.9, 3.7, Color(0.15, 0.5, 0.55))
	t._b(gl, -6.21, 1.05, 3.05, -6.19, 1.5, 3.55, Color(0.55, 0.85, 0.95))
	t._b(st, -6.2, 0.75, 3.15, -6.15, 0.95, 3.45, Color(0.1, 0.1, 0.12))
	t._yazi("ŞEHİRKART\nDOLUM", Vector3(-6.18, 1.72, 3.3), PI * 0.5, 18, Color(1, 1, 1))
	t._blk(-7.0, 2.9, -6.1, 3.7)
	t._b(st, -6.98, 0.9, 4.2, -6.94, 2.2, 5.4, Color(0.1, 0.2, 0.45))
	t._yazi("TOURIST TICKET\nTek biniş · Single ride\n2 geçiş · 2 rides\n← Makineden alınız", Vector3(-6.93, 1.55, 4.8), PI * 0.5, 14, Color(1, 1, 1))
	# turnike sırası (z = 6), 6 paslanmaz turnike + cam paneller; sağda engelli kapısı
	var tx: Array = [-4.2, -3.0, -1.8, -0.6, 0.6, 1.8]
	for i2 in range(tx.size()):
		var x: float = float(tx[i2])
		t._b(st, x - 0.13, 0.0, 5.45, x + 0.13, 1.0, 6.55, Color(0.78, 0.8, 0.83))
		t._b(st, x - 0.11, 1.0, 5.5, x + 0.11, 1.05, 5.85, Color(0.2, 0.2, 0.22))
		t._b(gl, x - 0.07, 1.06, 5.55, x + 0.07, 1.08, 5.75, Color(0.2, 0.9, 0.4))
		t._b(st, x + 0.13, 0.55, 5.95, x + 0.6, 0.95, 6.0, Color(0.75, 0.88, 0.95))
	t._b(st, 2.6, 0.0, 5.45, 2.85, 1.0, 6.55, Color(0.78, 0.8, 0.83))
	t._b(st, 2.85, 0.4, 5.95, 4.15, 1.0, 6.0, Color(0.75, 0.88, 0.95))
	t._b(st, 4.15, 0.0, 5.45, 4.4, 1.0, 6.55, Color(0.78, 0.8, 0.83))
	t._yazi("ENGELLİ GEÇİŞİ", Vector3(3.5, 1.15, 5.9), PI, 16, Color(0.2, 0.4, 0.85))
	t._b(st, -7.0, 0.0, 5.75, -4.33, 1.1, 6.25, Color(0.78, 0.8, 0.83))
	t._b(st, 4.4, 0.0, 5.75, 7.0, 1.1, 6.25, Color(0.78, 0.8, 0.83))
	t._b(st, -6.0, 0.0, 4.6, 6.0, 0.005, 4.7, Color(0.95, 0.8, 0.1))                  # sarı çizgi
	t._blk(-7.0, 5.45, 7.0, 6.55)
	# turnikelerin ardı: perona inen yürüyen merdiven ağzı (arka duvar ortası)
	t._b(st, -2.2, -0.01, 9.0, 2.2, 0.0, 11.0, Color(0.15, 0.15, 0.17))
	for sx2 in [-1.0, 0.0, 1.0]:
		var ex: float = float(sx2) * 1.3
		t._b(st, ex - 0.5, 0.0, 9.0, ex - 0.42, 1.0, 11.0, Color(0.7, 0.72, 0.75))
		t._b(st, ex + 0.42, 0.0, 9.0, ex + 0.5, 1.0, 11.0, Color(0.7, 0.72, 0.75))
		t._b(st, ex - 0.52, 0.95, 9.0, ex - 0.4, 1.02, 11.0, Color(0.1, 0.1, 0.1))
		t._b(st, ex + 0.4, 0.95, 9.0, ex + 0.52, 1.02, 11.0, Color(0.1, 0.1, 0.1))
	t._blk(-2.2, 9.0, 2.2, 11.0)
	# çini pano (sağ duvar), istasyona göre motif
	var pal: Array = CINI[int(t._v.get("id", 0)) % CINI.size()]
	t._b(st, 6.94, 0.9, 1.4, 6.99, 2.6, 5.0, Color(0.95, 0.95, 0.92))
	for iy in range(8):
		for iz in range(18):
			var u: int = (iy * 3 + iz * 5) % 7
			var cz: float = 1.5 + float(iz) * 0.19
			var cy: float = 1.0 + float(iy) * 0.2
			if u < 3:
				t._b(st, 6.925, cy + 0.04, cz + 0.04, 6.94, cy + 0.14, cz + 0.14, pal[u])
			elif (iy + iz) % 2 == 0:
				t._b(st, 6.925, cy + 0.07, cz + 0.02, 6.94, cy + 0.11, cz + 0.17, pal[0])
	t._b(st, 6.92, 0.88, 1.38, 6.95, 0.92, 5.02, pal[0])
	t._b(st, 6.92, 2.58, 1.38, 6.95, 2.62, 5.02, pal[0])
	# lacivert yön tabelaları (tavandan asılı)
	var lac: Color = Color(0.08, 0.16, 0.4)
	t._b(st, -2.5, 2.55, 6.9, 2.5, 3.0, 6.95, lac)
	t._b(st, -0.02, 3.0, 6.9, 0.02, 3.3, 6.95, Color(0.5, 0.5, 0.52))
	t._yazi("M  PERONLAR ↓\nYenikapı · Hacıosman", Vector3(0.0, 2.78, 6.88), PI, 22, Color(1, 1, 1))
	t._yazi("M  PERONLAR ↓\nYenikapı · Hacıosman", Vector3(0.0, 2.78, 6.97), 0.0, 22, Color(1, 1, 1))
	t._b(st, -6.5, 2.55, 1.0, -3.5, 2.95, 1.05, lac)
	t._yazi("← ÇIKIŞ / EXIT  ·  %s" % _istasyon(t).to_upper(), Vector3(-5.0, 2.75, 1.06), 0.0, 18, Color(1, 1, 1))
	t._b(st, 3.5, 2.55, 1.0, 6.5, 2.95, 1.05, lac)
	t._yazi("Tramvay / Tram →\nOtobüs · Bus", Vector3(5.0, 2.75, 1.06), 0.0, 16, Color(1, 1, 1))
	t._yazi("İSTASYON: %s" % _istasyon(t).to_upper(), Vector3(0.0, 2.2, 10.94), PI, 30, lac)


func insanlar(t) -> void:
	_yolcu.clear()
	var h: float = Game.hour()
	var yogun: bool = (h >= 7.0 and h < 9.5) or (h >= 17.0 and h < 19.5)
	t._isci(PS.ad("guvenlik", "yaya_esnaf_3"), GUV_P.x, GUV_P.y, -PI * 0.5, "dur")      # güvenlik görevlisi (v203 D5 modeli)
	var hav: Array = ["yaya_genc_1", "yaya_genc_2", "yaya_teyze_1", "yaya_amca_1", "yaya_asosyal_1", "yaya_asosyal_2", "yaya_turist_1", "yaya_turist_2", "ogrenci"]
	var rng: RandomNumberGenerator = t._rng
	if rng.randf() < 0.7:
		t._isci(String(hav[rng.randi() % hav.size()]), -5.6, 3.3, PI * 0.5, "dur")    # makinede biri
	if rng.randf() < 0.5:
		t._isci("yaya_turist_1", -6.2, 4.9, PI * 0.5, "konus")                        # turist bilgi tabelasında
	var kac: int = (5 + rng.randi() % 3) if yogun else (1 + rng.randi() % 3)
	for i in range(kac):
		if t._npc.size() >= EN_COK:
			break
		var z: float = 7.2 + float(i % 3) * 0.6
		var x: float = rng.randf_range(-5.5, 5.5)
		t._isci(String(hav[rng.randi() % hav.size()]), x, z, PI * 0.5, "yuru")
		var e: Dictionary = t._npc[t._npc.size() - 1]
		_yolcu.append({"e": e, "z": z, "v": (1.0 if rng.randf() < 0.5 else -1.0) * rng.randf_range(1.0, 1.5)})
	if yogun:
		for j in range(3):
			if t._npc.size() >= EN_COK:
				break
			t._isci(String(hav[rng.randi() % hav.size()]), -1.2 + float(j) * 1.2, 4.2 - float(j % 2) * 0.5, PI, "dur")   # turnike kuyruğu


func adim(_t, delta: float, _lp: Vector2) -> void:
	for y in _yolcu:
		var e: Dictionary = y["e"]
		var n: Node3D = e["n"]
		if not is_instance_valid(n):
			continue
		var p: Vector2 = e["p"]
		p.x += float(y["v"]) * delta
		if p.x > 6.2 or p.x < -6.2:
			y["v"] = -float(y["v"])
			p.x = clampf(p.x, -6.2, 6.2)
		e["p"] = p
		n.position = Vector3(p.x, 0.0, p.y)
		n.rotation.y = PI * 0.5 if float(y["v"]) < 0.0 else -PI * 0.5


# ---------- etkileşim ----------
func hud(_t, lp: Vector2) -> Dictionary:
	if lp.distance_to(MAKINE_P) < 1.1:
		return {"prompt": "Şehirkart dolum makinesi", "prompt_sub": "E: bakiye · turiste yardım", "prompt_key": "E"}
	if lp.distance_to(TURNIKE_P) < 1.6 or (absf(lp.x) < 5.0 and lp.y > 4.3 and lp.y < 5.45):
		return {"prompt": "Turnikeler", "prompt_sub": "E: kart bas, perona in (sefer seç) · denetim", "prompt_key": "E"}
	return {}


func key_e(t, lp: Vector2) -> bool:
	var m = t._wd.main
	if lp.distance_to(MAKINE_P) < 1.1:
		var opts: Array = [{"t": "Bakiye sorgula", "cb": _bakiye}]
		var dk: String = "metro_turist_%d" % Game.day
		if not Game.flags.has(dk):
			opts.append({"t": "Makinede kaybolan turistlere yardım et", "cb": _turist.bind(dk)})
		m.menu.open("Şehirkart dolum makinesi", opts)
		return true
	if lp.distance_to(TURNIKE_P) < 1.6 or (absf(lp.x) < 5.0 and lp.y > 4.3 and lp.y < 5.45):
		var opts2: Array = [{"t": "Kart bas, perona in (sefer seç)", "cb": _bin.bind(t)}]
		var dk2: String = "metro_turnike_%d_%d" % [int(t._v.get("id", 0)), Game.day]
		if not Game.flags.has(dk2):
			opts2.append({"t": "Turnike nöbeti (zabıta): 10 dakika gözle", "cb": _nobet.bind(t, dk2)})
		m.menu.open("Turnikeler — %s" % _istasyon(t), opts2)
		return true
	return false


func _bakiye() -> void:
	Game.toast.emit("Ekranda: \"Bakiye: %s ₺\". Cüzdanındaki parayla kuruşu kuruşuna aynı; Şehirkart seni senden iyi tanıyor." % Game.fmt(Game.money))


func _turist(dk: String) -> void:
	Game.flags[dk] = true
	Game.vicdan += 1
	Game.advance_minutes(5)
	Game.stats_changed.emit()
	Game.toast.emit("İki turist makinenin önünde on dakikadır Lehçe menü arıyordu. İngilizceyi bulup iki geçişlik bilet aldırdın. \"Teşekkür!\" dediler, Türkçe. (Vicdan +1)")


func _bin(t) -> void:
	var id: int = int(t._v.get("id", -1))
	Game.toast.emit("Kartı bastın, turnike yeşil yandı: \"İyi yolculuklar.\" Yürüyen merdivenle perona iniyorsun.")
	var m = t._wd.main
	t.call_deferred("_cik")                                    # modül _cik içinde serbest kalır: ertelenmiş
	if m.has_method("_open_transit"):
		m.call_deferred("_open_transit", id)


func _nobet(t, dk: String) -> void:
	Game.flags[dk] = true
	Game.stat("denetim")
	Game.advance_minutes(10)
	var l: Array = ["Bir genç turnikenin altından geçmek üzereydi; seni görünce cebinden kartını \"buldu\". Güvenlik görevlisi göz kırptı.",
		"On dakika boyunca herkes kartını bastı. Biri iki kez bastı, bir kez geçti; makine onu affetmedi.",
		"Merdivenin dibinde mendil satan bir teyze vardı; yağmurdan sığınmış. Seni görünce toparlandı. Ona çay ısmarladın, yukarı çıktı. (Vicdan +1)"]
	var i: int = t._rng.randi() % l.size()
	if i == 2:
		Game.vicdan += 1
		Game.stats_changed.emit()
	Game.toast.emit(String(l[i]))


func laf() -> Array:
	return LAF


func sohbet() -> Array:
	return SOHBET


func giris(ad: String) -> String:
	return "%s: merdivenden indin. Serin hava, granit zemin, LED ışığı; turnikelerin bip sesi ve uzaktan gelen bir tren uğultusu." % ad.get_slice(" (", 0)


func cikis() -> String:
	return "Merdivenden sokağa çıktın. Gün ışığı ve korna sesleri aynı anda yüzüne çarptı."


func kapali(_t, v: Dictionary) -> bool:
	Game.advance_minutes(1)
	Game.toast.emit("%s kapalı: kepenk inik, üstünde \"SEFERLER 06.00'DA BAŞLAR\" yazıyor. Merdivenin dibinden temizlik makinesinin uğultusu geliyor. Gece için otobüs ya da taksi." % String(v.get("n", "Metro")))
	return true


func kapali_hud(_v: Dictionary) -> String:
	return ""


static func acik_ozel(_v: Dictionary) -> bool:
	return true


func dis(_t, _st: SurfaceTool, _gl: SurfaceTool, _v: Dictionary, _a: Vector2, _f: Vector2, _r: Vector2) -> Array:
	return []
