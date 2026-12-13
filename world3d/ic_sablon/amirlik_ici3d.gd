extends RefCounted
# v439 E7: Zabıta Amirliği içi (görev üssü; ic_temel3d.gd tür modülü). 7/24 açık (nöbetçi memur).
#  Ölçüler gerçek bir belediye zabıta amirliği zemin katına göre: 14 x 10 m, 3.2 m asma tavan. Kapının sağında
#  danışma bankosu (1.05 m, "ALO 153"), solunda bekleme bankı (şikâyetçi vatandaş). Ortada dört çalışma masası
#  (monitör, dosya yığını), sağ duvarda personel dolapları ve çay ocağı. Arka sağda camlı amir odası (bölme 1 m
#  dolu + üstü buzlu cam, masa, bayrak), arka solda tel örgülü emanet deposu (el konan mallar rafları + teslim gişesi).
#  * E: danışma → günlük rapor (günde bir; bugünkü denetim/uyarı/ceza/olay sayısı, yeterliyse Amir +1), ihbar defteri;
#    emanet gişesi → el konan malları teslim (envanter.gd _teslim) ya da yeni tutanak defteri; amir odası → amirle
#    konuş (Amir puanına göre); çay ocağı → çay (günde bir, enerji +3).
# KAPATMA: ENABLED = false (ya da ic_temel3d.gd TURLER'den "amirlik" satırını sil) → kapı eskisi gibi.

const ENABLED: bool = true
const PS = preload("res://world3d/ic_sablon/personel3d.gd")
const EN_COK: int = 14
const DANISMA_P: Vector2 = Vector2(3.2, 1.35)
const EMANET_P: Vector2 = Vector2(-5.2, 7.6)
const AMIR_P: Vector2 = Vector2(4.6, 7.6)
const CAY_P: Vector2 = Vector2(5.6, 4.3)
const AMIRLER: Array = [["Beyoğlu", "amir_selma"], ["Kadıköy", "amir_hulya"], ["Şişli", "amir_kenan"]]
const IHBAR: Array = ["İhbar defteri: \"Komşunun balkonundan sürekli kuruyemiş kabuğu düşüyor.\" Altına biri not düşmüş: \"Fıstık mı çekirdek mi?\"",
	"İhbar defteri: \"Simitçi her sabah aynı saatte bağırıyor, saatimi ona göre kuruyorum. Şikâyet değil, teşekkür.\"",
	"İhbar defteri: \"Köşedeki manavın domatesi kırmızı değil turuncu.\" Nöbetçi yanına \"zabıtanın konusu değil\" yazmış, sonra silmiş.",
	"İhbar defteri: \"Yan dükkân tabelasını benim tabelamdan büyük yapmış.\" Ölçülmüş: 2 cm büyük. Dosya açık."]
const LAF: Array = ["Alo 153, buyurun. — Hayır teyze, kedinin ağaçtan inmesi itfaiyenin işi.", "Tutanak defteri bitti, yenisi depoda mı?",
	"Amirim, Sirkeci'de seyyar yine geldi. — Yine mi? Dün kaldırmıştık. — Bu başka seyyar amirim.",
	"Çaycı! İki çay, biri açık!", "Telsiz şarjda, ben de şarjdayım.", "Bu mısır arabasını kim teslim etti? Depoya sığmıyor."]
const SOHBET: Array = ["\"Zabıta bey, ben şikâyete geldim. Neyi? Unuttum, ama çok kızgındım.\"",
	"\"Bu emanet deposunda otuz yıllık mal var. Bir şemsiye var, kimse almaya gelmedi; artık bizim şemsiyemiz.\"",
	"\"Nöbet gecesi en çok gelen ihbar: 'Komşu gece yarısı halı çırpıyor.' Saat üçte, evet.\""]

var _bayrak_dalga: float = 0.0


static func acik_ozel(_v: Dictionary) -> bool:
	return true


static func _amir_model(v: Dictionary) -> String:
	var n: String = String(v.get("n", ""))
	for a in AMIRLER:
		if n.contains(String(a[0])):
			return String(a[1])
	return "amir_riza"


# ---------- kurulum ----------
func kur(t, st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool) -> void:
	t._oda(st, gl, wn, -7.0, 7.0, 10.0, 3.2, Color(0.62, 0.62, 0.6), Color(0.55, 0.55, 0.54), Color(0.88, 0.88, 0.84),
		Color(0.28, 0.33, 0.4), 1.0, Color(0.95, 0.95, 0.94), 0.6)
	var rng: RandomNumberGenerator = t._rng
	var ahsap: Color = Color(0.5, 0.36, 0.24)
	var metal: Color = Color(0.6, 0.62, 0.64)
	var lacivert: Color = Color(0.16, 0.22, 0.38)
	# asma tavan ızgarası (60 cm karelik Armstrong panel çizgileri)
	var gx: float = -7.0
	while gx <= 7.0:
		t._b(st, gx - 0.01, 3.18, 0.0, gx + 0.01, 3.2, 10.0, Color(0.8, 0.8, 0.8))
		gx += 1.2
	# danışma bankosu (kapının sağı) + monitör + telefon + telsiz şarj ünitesi
	t._b(st, 2.0, 0.0, 2.0, 4.6, 1.05, 2.6, lacivert)
	t._b(st, 1.95, 1.05, 1.95, 4.65, 1.09, 2.65, Color(0.85, 0.85, 0.83))
	t._b(st, 2.0, 0.0, 3.25, 4.6, 0.75, 3.65, Color(0.8, 0.8, 0.78))                 # arka çalışma tezgâhı
	t._b(st, 3.0, 1.09, 2.35, 3.5, 1.45, 2.4, Color(0.1, 0.1, 0.11))
	t._b(gl, 3.02, 1.12, 2.34, 3.48, 1.43, 2.35, Color(0.4, 0.55, 0.75))
	t._b(st, 2.2, 1.09, 2.2, 2.45, 1.15, 2.45, Color(0.15, 0.15, 0.16))              # telefon
	t._b(st, 4.0, 1.09, 2.2, 4.5, 1.2, 2.5, Color(0.2, 0.2, 0.22))                   # telsiz şarj ünitesi
	for k in range(4):
		t._b(st, 4.05 + float(k) * 0.11, 1.2, 2.3, 4.12 + float(k) * 0.11, 1.42, 2.36, Color(0.08, 0.08, 0.09))
		t._b(gl, 4.07 + float(k) * 0.11, 1.21, 2.29, 4.1 + float(k) * 0.11, 1.23, 2.3, Color(0.3, 0.9, 0.4))
	t._blk(2.0, 2.0, 4.6, 2.6)
	t._blk(2.0, 3.25, 4.6, 3.65)
	t._yazi("DANIŞMA · ALO 153", Vector3(3.3, 0.7, 1.99), PI, 22, Color(0.95, 0.95, 0.9))
	# bekleme bankı (kapının solu)
	t._b(st, -6.9, 0.0, 0.8, -6.4, 0.45, 3.6, metal)
	t._b(st, -6.95, 0.45, 0.8, -6.85, 0.95, 3.6, metal)
	t._blk(-6.95, 0.8, -6.4, 3.6)
	# çalışma masaları (2 x 2): masa 1.4 x 0.75 m, monitör, dosya yığını, döner sandalye
	for p in [[-4.6, 4.6], [-1.8, 4.6], [-4.6, 7.0], [-1.8, 7.0]]:
		var mx: float = float(p[0])
		var mz: float = float(p[1])
		t._b(st, mx - 0.7, 0.72, mz - 0.38, mx + 0.7, 0.75, mz + 0.38, Color(0.82, 0.78, 0.7))
		for o in [-0.65, 0.62]:
			t._b(st, mx + float(o), 0.0, mz - 0.35, mx + float(o) + 0.03, 0.72, mz + 0.35, metal)
		t._b(st, mx - 0.25, 0.75, mz + 0.15, mx + 0.25, 1.08, mz + 0.18, Color(0.1, 0.1, 0.11))
		t._b(gl, mx - 0.23, 0.78, mz + 0.145, mx + 0.23, 1.06, mz + 0.15, Color(0.45, 0.55, 0.7))
		var yk: float = 0.75
		for _k in range(1 + rng.randi() % 4):
			var hh: float = rng.randf_range(0.03, 0.08)
			t._b(st, mx + 0.35, yk, mz - 0.25, mx + 0.62, yk + hh, mz + 0.1, [Color(0.9, 0.85, 0.5), Color(0.55, 0.7, 0.9), Color(0.92, 0.9, 0.85)][rng.randi() % 3])
			yk += hh
		t._b(st, mx - 0.22, 0.42, mz - 0.95, mx + 0.22, 0.48, mz - 0.55, Color(0.12, 0.12, 0.13))   # sandalye
		t._b(st, mx - 0.22, 0.48, mz - 1.0, mx + 0.22, 0.98, mz - 0.95, Color(0.12, 0.12, 0.13))
		t._b(st, mx - 0.03, 0.0, mz - 0.78, mx + 0.03, 0.42, mz - 0.72, metal)
		t._blk(mx - 0.7, mz - 0.38, mx + 0.7, mz + 0.38)
	# personel dolapları (sağ duvar, ön) + çay ocağı
	for k2 in range(6):
		var lz: float = 0.4 + float(k2) * 0.45
		t._b(st, 6.55, 0.0, lz, 7.0, 1.9, lz + 0.43, Color(0.55, 0.6, 0.65))
		t._b(st, 6.53, 1.2, lz + 0.05, 6.55, 1.5, lz + 0.08, Color(0.25, 0.25, 0.27))
	t._blk(6.55, 0.4, 7.0, 3.1)
	t._b(st, 6.2, 0.0, 3.6, 7.0, 0.9, 5.0, ahsap)
	t._b(st, 6.4, 0.9, 3.8, 6.7, 1.25, 4.1, metal)                                     # semaver
	t._b(st, 6.45, 1.25, 3.85, 6.65, 1.35, 4.05, Color(0.8, 0.35, 0.12))               # demlik
	for k3 in range(5):
		t._b(gl, 6.3, 0.9, 4.3 + float(k3) * 0.12, 6.36, 0.99, 4.36 + float(k3) * 0.12, Color(0.75, 0.3, 0.12))
	t._blk(6.2, 3.6, 7.0, 5.0)
	# duyuru panosu (sol duvar)
	t._b(st, -6.98, 1.2, 4.5, -6.95, 2.2, 6.5, Color(0.65, 0.48, 0.3))
	for k4 in range(6):
		t._b(st, -6.95, 1.35 + float(k4 % 2) * 0.42, 4.65 + float(int(k4 / 2.0)) * 0.6, -6.94, 1.7 + float(k4 % 2) * 0.42, 5.05 + float(int(k4 / 2.0)) * 0.6, Color(0.96, 0.95, 0.9))
	t._yazi("NÖBET ÇİZELGESİ\nSeyyar denetimi: Perşembe\nPazar yeri: Cumartesi", Vector3(-6.93, 2.35, 5.5), PI * 0.5, 16, Color(0.15, 0.15, 0.2))
	# amir odası (arka sağ): 1 m dolu bölme + buzlu cam, kapı aralığı x 2.4..3.3
	for seg in [[2.0, 2.4], [3.3, 7.0]]:
		var a0: float = float(seg[0])
		var a1: float = float(seg[1])
		t._b(st, a0, 0.0, 6.45, a1, 1.0, 6.55, Color(0.7, 0.68, 0.64))
		t._b(st, a0, 1.0, 6.48, a1, 2.5, 6.52, Color(0.82, 0.88, 0.9))                 # buzlu cam
		t._b(st, a0, 2.5, 6.45, a1, 3.2, 6.55, Color(0.88, 0.88, 0.84))
		t._blk(a0, 6.45, a1, 6.55)
	t._b(st, 2.0, 0.0, 6.45, 2.08, 3.2, 10.0, Color(0.7, 0.68, 0.64))                  # yan bölme
	t._blk(2.0, 6.45, 2.08, 10.0)
	t._b(st, 2.4, 2.2, 6.43, 3.3, 3.2, 6.55, Color(0.88, 0.88, 0.84))                   # kapı üstü
	t._yazi("AMİR", Vector3(4.5, 2.7, 6.44), PI, 30, lacivert)
	t._b(st, 3.8, 0.72, 8.2, 6.0, 0.77, 9.0, Color(0.42, 0.28, 0.18))                  # amir masası
	t._b(st, 3.85, 0.0, 8.25, 5.95, 0.72, 8.3, Color(0.38, 0.25, 0.16))
	t._b(st, 4.2, 0.77, 8.4, 4.5, 0.8, 8.7, Color(0.95, 0.95, 0.92))                   # imza dosyası
	t._b(st, 5.3, 0.77, 8.5, 5.45, 0.95, 8.65, Color(0.85, 0.75, 0.3))                 # kalemlik
	t._blk(3.8, 8.2, 6.0, 9.0)
	t._b(st, 4.5, 0.45, 9.3, 5.3, 1.3, 9.9, Color(0.1, 0.1, 0.11))                     # makam koltuğu
	t._b(st, 6.4, 0.0, 9.3, 6.46, 2.3, 9.36, Color(0.75, 0.65, 0.3))                   # bayrak direği
	t._b(st, 6.46, 1.5, 9.32, 6.47, 2.25, 9.95, Color(0.85, 0.1, 0.12))                # bayrak
	t._b(st, 4.2, 1.7, 9.95, 5.6, 2.55, 10.0, Color(0.55, 0.42, 0.25))                 # çerçeve (portre)
	t._b(st, 4.3, 1.8, 9.94, 5.5, 2.45, 9.95, Color(0.78, 0.75, 0.68))
	t._b(st, 2.2, 0.0, 9.5, 3.4, 2.0, 10.0, Color(0.55, 0.42, 0.3))                    # dosya dolabı
	t._blk(2.2, 9.5, 3.4, 10.0)
	# emanet deposu (arka sol): tel örgü + raflar + teslim gişesi
	var gz: float = 8.3
	var bx: float = -7.0
	while bx <= -3.5:
		if absf(bx + 5.2) > 0.45:
			t._b(st, bx, 0.0, gz - 0.02, bx + 0.025, 2.6, gz + 0.02, metal)
		bx += 0.15
	t._b(st, -7.0, 2.6, gz - 0.03, -3.5, 2.65, gz + 0.03, metal)
	t._b(st, -7.0, 1.1, gz - 0.03, -3.5, 1.13, gz + 0.03, metal)
	t._b(st, -5.65, 0.0, gz - 0.2, -4.75, 1.0, gz + 0.1, Color(0.6, 0.6, 0.58))       # gişe tezgâhı
	t._blk(-7.0, gz - 0.2, -3.5, gz + 0.05)
	t._b(st, -3.55, 0.0, gz, -3.5, 3.2, 10.0, Color(0.88, 0.88, 0.84))
	t._blk(-3.6, gz, -3.5, 10.0)
	for ry in [0.4, 1.0, 1.6]:
		t._b(st, -6.95, float(ry), 9.4, -3.7, float(ry) + 0.04, 9.95, metal)
		var ex: float = -6.9
		while ex < -3.8:
			var w: float = rng.randf_range(0.2, 0.5)
			t._b(st, ex, float(ry) + 0.04, 9.45, ex + w, float(ry) + rng.randf_range(0.15, 0.45), 9.9,
				[Color(0.7, 0.55, 0.35), Color(0.85, 0.2, 0.2), Color(0.2, 0.4, 0.75), Color(0.9, 0.85, 0.3), Color(0.3, 0.3, 0.32)][rng.randi() % 5])
			ex += w + 0.06
	t._blk(-7.0, 9.35, -3.6, 10.0)
	t._b(st, -6.6, 0.0, 8.6, -5.9, 0.9, 9.1, Color(0.85, 0.75, 0.3))                    # el konmuş seyyar tezgâhı (mısır arabası)
	t._b(st, -6.55, 0.9, 8.65, -5.95, 1.2, 9.05, Color(0.9, 0.9, 0.85))
	t._yazi("EMANET DEPOSU\nTeslim gişesi", Vector3(-5.2, 2.3, gz - 0.05), PI, 20, lacivert)
	t._levha(st, String(t._v.get("n", "ZABITA AMİRLİĞİ")).to_upper().replace(" (KURGUSAL)", ""), -0.8, 2.85, 5.0, 0.4, lacivert, Color(1, 1, 1), 30)
	for lx in [-4.8, -1.2, 2.4, 5.4]:
		for lz in [2.0, 5.0, 8.4]:
			t._lamba(st, gl, float(lx), float(lz), true, Color(0.96, 0.98, 1.0))


func _oturt(t, ad: String, x: float, y: float, z: float, yaw: float, el: String) -> void:
	if t._npc.size() >= EN_COK:
		return
	var d: Dictionary = t._model(ad)
	if d.is_empty():
		return
	var hp: Vector3 = Vector3(x, y, z)
	var b: Basis = Basis(Vector3.UP, yaw)
	(d["n"] as Node3D).transform = Transform3D(b, hp - b * Vector3(d["hips0"]))
	d["el"] = el
	t._npc.append({"d": d, "kip": "koltuk", "sd": x * 2.3 + z, "n": d["n"], "p": Vector2(hp.x, hp.z)})


func insanlar(t) -> void:
	var rng: RandomNumberGenerator = t._rng
	var zab: Array = [PS.ad("zabita_yedek", "yaya_esnaf_3"), PS.ad("zabita_kadin", "yaya_teyze_2")]
	t._isci(String(zab[0]), 3.3, 2.92, 0.0, "kasa")                                            # nöbetçi (danışma)
	_oturt(t, PS.ad(_amir_model(t._v), "yaya_amca_3"), 4.9, 0.53, 9.5, 0.0, "")              # amir masasında
	_oturt(t, String(zab[1]), -4.6, 0.53, 3.85, PI, "")                                       # masada memur
	if rng.randf() < 0.7:
		_oturt(t, String(zab[0]), -1.8, 0.53, 6.25, PI, "telefon")
	t._isci(PS.ad("zabita_yedek", "yaya_esnaf_2"), -5.2, 8.8, 0.0, "kasa")                     # depocu
	var vat: Array = ["yaya_teyze_1", "yaya_amca_1", "yaya_amca_2", "yaya_esnaf_1", "yaya_hoduk_1"]
	for i in range(1 + rng.randi() % 3):
		_oturt(t, String(vat[rng.randi() % vat.size()]), -6.55, 0.5, 1.2 + float(i) * 0.8, -PI * 0.5, "telefon" if i == 1 else "")
	if Game.hour() >= 8.0 and Game.hour() < 18.0:
		t._isci(String(vat[rng.randi() % vat.size()]), 2.4, 1.6, PI, "konus")                # danışmada şikâyetçi


func adim(_t, _delta: float, _lp: Vector2) -> void:
	pass


# ---------- etkileşim ----------
func hud(_t, lp: Vector2) -> Dictionary:
	if lp.distance_to(DANISMA_P) < 1.1:
		return {"prompt": "Danışma (nöbetçi)", "prompt_sub": "E: günlük rapor · ihbar defteri", "prompt_key": "E"}
	if lp.distance_to(EMANET_P) < 1.1:
		return {"prompt": "Emanet deposu", "prompt_sub": "E: el konan malları teslim et · tutanak defteri", "prompt_key": "E"}
	if lp.distance_to(AMIR_P) < 1.3:
		return {"prompt": "Amir odası", "prompt_sub": "E: amirle konuş", "prompt_key": "E"}
	if lp.distance_to(CAY_P) < 1.0:
		return {"prompt": "Çay ocağı", "prompt_sub": "E: çay", "prompt_key": "E"}
	return {}


func key_e(t, lp: Vector2) -> bool:
	var m = t._wd.main
	if lp.distance_to(DANISMA_P) < 1.1:
		var o: Array = [{"t": "İhbar defterine bak", "cb": _ihbar.bind(t)}]
		if not Game.flags.has("amirlik_rapor_%d" % Game.day):
			o.insert(0, {"t": "Günlük raporu yaz ve teslim et", "cb": _rapor})
		m.menu.open("Danışma — nöbetçi memur", o)
		return true
	if lp.distance_to(EMANET_P) < 1.1:
		_emanet(t)
		return true
	if lp.distance_to(AMIR_P) < 1.3:
		_amir()
		return true
	if lp.distance_to(CAY_P) < 1.0:
		_cay()
		return true
	return false


func _rapor() -> void:
	Game.flags["amirlik_rapor_%d" % Game.day] = true
	var ds: Dictionary = Game.day_stats
	var den: int = int(ds.get("denetim", 0))
	var uy: int = int(ds.get("uyari", 0))
	var ce: int = int(ds.get("ceza", 0))
	var ol: int = int(ds.get("olay", 0))
	Game.advance_minutes(15)
	var ozet: String = "Bugün: %d denetim, %d uyarı, %d ceza, %d olay." % [den, uy, ce, ol]
	if den + ol >= 3:
		Game.amir += 1
		Game.stats_changed.emit()
		Game.toast.emit("Raporu yazdın, nöbetçi kaşeyi bastı. %s Amir dosyayı görünce başını salladı. (Amir +1)" % ozet)
	elif den + ol == 0:
		Game.toast.emit("Rapor bomboş. %s Nöbetçi: \"Bunu böyle verirsen amir 'Gün boyu çay mı içtin?' der.\"" % ozet)
	else:
		Game.toast.emit("Raporu teslim ettin. %s Nöbetçi: \"Fena değil, yarın biraz daha sahaya.\"" % ozet)


func _ihbar(t) -> void:
	Game.advance_minutes(3)
	Game.toast.emit(String(IHBAR[t._rng.randi() % IHBAR.size()]))


func _emanet(t) -> void:
	var env = t._wd.main.get("envanter")
	if env == null or not bool(env.ENABLED):
		Game.toast.emit("Depocu: \"Teslim edecek bir şey yoksa çay iç, git.\"")
		return
	var d: Dictionary = env._d()
	if env._emanet_say(d["emanet"]) > 0:
		env._teslim()
		return
	if int(d.get("defter", 0)) < int(env.DEFTER):
		d["defter"] = int(env.DEFTER)
		Game.toast.emit("Teslim edecek malın yok; depocu yeni tutanak defteri verdi (%d sayfa). \"İsrafa gitmesin, arkalı önlü yaz.\"" % int(env.DEFTER))
		return
	Game.toast.emit("Depocu rafları gösterdi: otuz yıllık şemsiyeler, bir mısır arabası, kırk çift çorap. \"Sen de bir şey getir de dolsun.\"")


func _amir() -> void:
	var a: int = Game.amir
	Game.advance_minutes(5)
	if a >= 15:
		Game.toast.emit("Amir: \"Gel otur evladım. Sahada adın iyi geçiyor; esnaf da seni soruyor. Böyle devam, terfi dosyan masamda.\"")
	elif a >= 5:
		Game.toast.emit("Amir: \"İyi gidiyorsun ama tutanaklarında imla hatası var. 'Seyyar' iki y, 'işgal' tek ş.\"")
	elif a >= 0:
		Game.toast.emit("Amir gözlüğünün üstünden baktı: \"Yenisin, biliyorum. Az konuş, çok yürü. Bir de raporu her akşam getir.\"")
	else:
		Game.toast.emit("Amir dosyayı kapattı: \"Hakkında üç şikâyet var. Biri annenden. 'Oğlum hiç aramıyor' diyor.\"")


func _cay() -> void:
	var ck: String = "amirlik_cay_%d" % Game.day
	if Game.flags.has(ck):
		Game.toast.emit("Çaycı: \"Abi bugünkü çay hakkın bitti, kaynak suyuna geçtik.\"")
		return
	Game.flags[ck] = true
	Game.energy = mini(100, Game.energy + 3)
	Game.advance_minutes(5)
	Game.stats_changed.emit()
	Game.toast.emit("Çay ocağından tavşan kanı bir çay aldın; bardağın altına kimse peçete koymamış, gelenek. (enerji +3)")


func laf() -> Array:
	return LAF


func sohbet() -> Array:
	return SOHBET


func giris(ad: String) -> String:
	return "%s'ne girdin. Telsiz cızırtısı, telefon zili, çay kaşığı sesi; danışmadaki nöbetçi kafasını kaldırıp \"Hoş geldin\" dedi." % ad.replace(" (kurgusal)", "")


func cikis() -> String:
	return "Amirlikten çıktın. Arkandan nöbetçi seslendi: \"Telsizi açık tut!\""


func kapali(_t, _v: Dictionary) -> bool:
	return false


func kapali_hud(_v: Dictionary) -> String:
	return ""


func dis(_t, _st: SurfaceTool, _gl: SurfaceTool, _v: Dictionary, _a: Vector2, _f: Vector2, _r: Vector2) -> Array:
	return []
