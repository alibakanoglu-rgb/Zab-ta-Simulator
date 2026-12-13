extends RefCounted
# v228 D11+: Oto tamirci / sanayi dükkânı (ic_temel3d.gd tür modülü). Tarif: YAPILACAKLAR "D11+" (oto sanayi).
#  * 10 x 9 m atölye: ortada iki direkli lift üstünde 1,3 m'ye kaldırılmış araç (altından geçilir), solda üst üste lastik
#    yığınları, sağda mengeneli tezgâh + takım panosu, arkada atık yağ varilleri, sol arkada tüplü çay ocağı, duvarda
#    parodi marka takvimi, betonda yağ lekeleri.
#  * Usta liftin yanında, çırak tezgâhta, önde aracını bekleyen müşteri ("abi akşama yetişir mi?").
#  * E: ustaya aracı baktır (teşhis esprisi), çaya otur, zabıta denetimi (kaldırım işgali + atık yağ), sohbet;
#    lift altında "aracın altına bak".
#  * Sokakta kapı üstünde sarı zemin siyah yazı "OTO TAMİR · ELEKTRİK" tahtası ve kaldırıma taşan lastik yığını (çarpışmalı).
# KAPATMA: ENABLED = false (ya da ic_temel3d.gd TURLER'den "oto_tamir" satırını sil).

const ENABLED: bool = true
const EN_COK: int = 8
const USTA_P: Vector2 = Vector2(1.1, 3.0)
const ALT_P: Vector2 = Vector2(-1.5, 4.5)
const CAY_P: Vector2 = Vector2(-3.6, 7.6)
const BAKIM: int = 300
const LAF: Array = ["Usta liftin altından: \"Çırak! On üçlük anahtar!\" Çırak on dörtlüğü getirdi. Usta onunla da açtı.",
	"Müşteri: \"Abi akşama yetişir mi?\" Usta: \"Hangi akşama?\"",
	"Radyoda arabesk, kompresörde tıslama; atölyenin kendi orkestrası.",
	"Çırak yağlı eliyle telefonuna dokunmamak için ekranı burnuyla kaydırıyor.",
	"Duvardaki takvim üç yıl önceki ayda kalmış; usta: \"O ay güzeldi, değiştirmedik.\""]
const SOHBET: Array = ["\"Bu sanayide kırk yıl oldum. Araba değişti, motor değişti, müşteri değişmedi: hepsi 'basit bir şey galiba' diye gelir.\"",
	"\"Eskiden kulaktan anlardık arızayı; şimdi bilgisayara bağlıyoruz, bilgisayar da kulağa bağlıyor.\"",
	"\"Zabıta bey, dükkânın önü dar; araçları kaldırıma mecburen koyuyoruz. Siz de mecburen yazıyorsunuz, anlıyorum.\"",
	"\"Çırak iyi çocuk; ilk gün buji ile bujiteri karıştırdı, şimdi ikisini de ayırıyor, bir de bana anlatıyor.\""]
const TESHIS: Array = ["Usta zabıta aracının kaputunu açtı, motoru dinledi, gözlerini kapattı: \"Bu araç yorulmuş. Siz de yorgunsunuz. İkinize de yağ değişimi.\" Yağını değiştirdi, silecek suyunu doldurdu.",
	"Usta direksiyona geçti, iki tur attı, döndü: \"Sağa çekiyor. Belediye aracı ya, alışkanlık.\" Rot ayarını yaptı; araç artık dümdüz gidiyor (şimdilik).",
	"Usta arıza lambasına baktı: \"Bu lamba üç yıldır yanıyor, değil mi?\" — \"Evet.\" — \"O zaman bozuk olan lamba.\" Lambayı söndürdü, fren balatasını değiştirdi."]
const ALT: Array = ["Kaldırılmış aracın altına girdin: egzozda koca bir delik, şaftta kurumuş çamur, depoya yapıştırılmış eski bir otopark bileti.",
	"Aracın altından bakınca atölye başka görünüyor: her yer yağlı, her şey yerli yerinde. Usta: \"Kafana dikkat, kafana!\" Geç kaldı.",
	"Alt takımda tel ile bağlanmış bir egzoz askısı. Usta: \"O tel orijinal sayılır artık, on yıldır orada.\""]


static func acik_ozel(_v: Dictionary) -> bool:
	return false


# ---------- kurulum ----------
func kur(t, st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool) -> void:
	var beton: Color = Color(0.52, 0.52, 0.5)
	t._oda(st, gl, wn, -5.0, 5.0, 9.0, 3.8, beton, Color(0.48, 0.48, 0.47), Color(0.8, 0.78, 0.72), Color(0.25, 0.35, 0.45), 1.1, Color(0.7, 0.7, 0.68), 1.0)
	# betonda yağ lekeleri
	for p in [Vector3(-1.4, 4.2, 0.9), Vector3(1.8, 6.5, 0.6), Vector3(-3.0, 2.8, 0.5), Vector3(0.4, 1.6, 0.4)]:
		var q: Vector3 = p
		t._b(st, q.x - q.z, 0.0, q.y - q.z * 0.7, q.x + q.z, 0.004, q.y + q.z * 0.7, Color(0.2, 0.2, 0.2))
	# iki direkli lift + kaldırılmış araç
	var sari: Color = Color(0.92, 0.72, 0.1)
	for xp in [-3.15, 0.15]:
		var x: float = float(xp)
		t._b(st, x - 0.15, 0.0, 4.3, x + 0.15, 3.3, 4.7, sari)
		t._b(st, x - 0.25, 0.0, 4.2, x + 0.25, 0.05, 4.8, Color(0.3, 0.3, 0.3))
		t._blk(x - 0.15, 4.3, x + 0.15, 4.7)
	t._b(st, -3.0, 1.2, 3.2, 0.0, 1.28, 3.35, Color(0.35, 0.35, 0.37))                       # kollar
	t._b(st, -3.0, 1.2, 5.65, 0.0, 1.28, 5.8, Color(0.35, 0.35, 0.37))
	var kasa: Color = Color(0.7, 0.12, 0.12)
	t._b(st, -2.4, 1.32, 2.4, -0.6, 1.95, 6.6, kasa)                                           # gövde
	t._b(st, -2.3, 1.95, 3.5, -0.7, 2.45, 5.6, kasa.darkened(0.1))                            # kabin
	t._b(st, -2.32, 2.0, 3.55, -0.68, 2.4, 3.6, Color(0.55, 0.7, 0.8))                        # ön cam
	t._b(st, -2.32, 2.0, 5.5, -0.68, 2.4, 5.55, Color(0.55, 0.7, 0.8))
	t._b(st, -2.4, 1.28, 2.4, -0.6, 1.32, 6.6, Color(0.15, 0.15, 0.15))                       # alt takım
	t._b(st, -1.7, 1.2, 4.0, -1.3, 1.28, 6.7, Color(0.4, 0.38, 0.35))                         # egzoz
	t._b(gl, -2.35, 1.6, 2.38, -2.05, 1.75, 2.4, Color(1.0, 0.95, 0.8))                       # farlar
	t._b(gl, -0.95, 1.6, 2.38, -0.65, 1.75, 2.4, Color(1.0, 0.95, 0.8))
	for w in [[-2.5, 3.0], [-0.75, 3.0], [-2.5, 5.4], [-0.75, 5.4]]:
		var wx: float = float(w[0])
		var wz: float = float(w[1])
		t._b(st, wx, 1.12, wz, wx + 0.25, 1.75, wz + 0.62, Color(0.08, 0.08, 0.09))
		t._b(st, wx - 0.01, 1.32, wz + 0.2, wx + 0.26, 1.55, wz + 0.42, Color(0.6, 0.6, 0.62))
	t._yazi("34 ZB 1453", Vector3(-1.5, 1.5, 2.37), PI, 16, Color(0.1, 0.1, 0.1))
	# sol: lastik yığınları
	for yg in [[-4.35, 1.3, 5], [-4.35, 2.15, 3], [-3.5, 1.3, 2]]:
		var lx: float = float(yg[0])
		var lz: float = float(yg[1])
		for k in range(int(yg[2])):
			t._prizma(st, lx, lz, float(k) * 0.23, float(k) * 0.23 + 0.21, 0.36, 0.36, Color(0.1, 0.1, 0.11), 10)
			t._prizma(st, lx, lz, float(k) * 0.23 + 0.21, float(k) * 0.23 + 0.22, 0.2, 0.2, Color(0.25, 0.25, 0.27), 8)
		t._blk(lx - 0.36, lz - 0.36, lx + 0.36, lz + 0.36)
	# sağ: tezgâh + mengene + takım panosu
	t._b(st, 4.3, 0.0, 2.0, 5.0, 0.92, 6.0, Color(0.35, 0.3, 0.25))
	t._b(st, 4.28, 0.92, 1.98, 5.0, 0.97, 6.02, Color(0.25, 0.25, 0.27))
	t._b(st, 4.4, 0.97, 3.0, 4.75, 1.2, 3.3, Color(0.2, 0.35, 0.6))                          # mengene
	t._b(st, 4.95, 1.2, 2.2, 5.0, 2.6, 5.8, Color(0.75, 0.65, 0.45))                         # pano
	var i: int = 0
	for zz in range(9):
		for yy in range(3):
			var z0: float = 2.4 + float(zz) * 0.37
			var y0: float = 1.35 + float(yy) * 0.4
			t._b(st, 4.92, y0, z0, 4.95, y0 + (0.25 if (zz + yy) % 2 == 0 else 0.12), z0 + 0.07 + float(i % 3) * 0.04, [Color(0.15, 0.15, 0.16), Color(0.8, 0.1, 0.1), Color(0.6, 0.6, 0.62)][i % 3])
			i += 1
	t._blk(4.3, 2.0, 5.0, 6.0)
	# arka: atık yağ varilleri + kompresör
	t._prizma(st, 3.7, 8.4, 0.0, 0.9, 0.3, 0.3, Color(0.15, 0.3, 0.65), 10)
	t._prizma(st, 4.4, 8.4, 0.0, 0.9, 0.3, 0.3, Color(0.7, 0.15, 0.1), 10)
	t._yazi("ATIK YAĞ", Vector3(4.05, 1.25, 8.0), PI, 18, Color(0.95, 0.85, 0.2))
	t._blk(3.4, 8.1, 4.7, 8.7)
	t._prizma(st, 1.8, 8.5, 0.0, 0.7, 0.25, 0.25, Color(0.8, 0.2, 0.15), 10)
	t._b(st, 1.5, 0.0, 8.3, 2.1, 0.12, 8.7, Color(0.2, 0.2, 0.2))
	t._blk(1.5, 8.2, 2.1, 8.8)
	# sol arka: çay ocağı (tüp + çaydanlık) ve tabureler
	t._prizma(st, -4.4, 8.3, 0.0, 0.55, 0.16, 0.16, Color(0.2, 0.45, 0.75), 8)
	t._prizma(st, -4.4, 8.3, 0.55, 0.62, 0.2, 0.2, Color(0.2, 0.2, 0.2), 8)
	t._prizma(st, -4.4, 8.3, 0.62, 0.9, 0.12, 0.1, Color(0.75, 0.75, 0.78), 8)
	t._b(gl, -4.47, 0.56, 8.12, -4.33, 0.6, 8.14, Color(0.3, 0.5, 1.0))
	t._blk(-4.65, 8.05, -4.15, 8.55)
	t._sandalye(st, -3.4, 7.9, 0.0, true, Color(0.2, 0.3, 0.6))
	t._sandalye(st, -2.8, 8.3, 0.6, true, Color(0.2, 0.3, 0.6))
	# duvar: takvim + "veresiye yok" + radyo
	t._b(st, -4.97, 1.6, 5.4, -4.95, 2.5, 6.0, Color(0.95, 0.95, 0.92))
	t._yazi("TURKCEL\n2023 · MART", Vector3(-4.93, 2.05, 5.7), PI * 0.5, 14, Color(0.15, 0.25, 0.6))
	t._levha(st, "VERESİYE YOK — PARÇA PARASI PEŞİN", 0.0, 3.1, 3.4, 0.4, Color(0.95, 0.85, 0.15), Color(0.1, 0.1, 0.1), 24)
	t._b(st, 4.4, 0.97, 5.3, 4.75, 1.2, 5.7, Color(0.3, 0.22, 0.15))                        # radyo
	t._b(gl, 4.42, 1.05, 5.29, 4.6, 1.12, 5.3, Color(1.0, 0.7, 0.2))
	# ışık: floresan
	t._lamba(st, gl, -1.5, 3.0, true, Color(0.95, 0.98, 1.0))
	t._lamba(st, gl, -1.5, 6.5, true, Color(0.95, 0.98, 1.0))
	t._lamba(st, gl, 3.0, 4.5, true, Color(0.95, 0.98, 1.0))


func insanlar(t) -> void:
	var rng: RandomNumberGenerator = t._rng
	t._isci("yaya_esnaf_2", 0.7, 3.9, PI * 0.5, "dur")                                       # usta (araca bakıyor)
	t._isci("yaya_genc_3", 3.9, 4.2, -PI * 0.5, "dur")                                      # çırak tezgâhta
	if rng.randf() < 0.7:
		t._isci("yaya_amca_1" if rng.randf() < 0.5 else "yaya_hoduk_2", 1.6, 1.4, PI * 0.85, "konus")   # aracını bekleyen müşteri
	if Game.hour() >= 12.0 and Game.hour() < 14.0 and rng.randf() < 0.6:
		t._isci("yaya_esnaf_1", -2.9, 7.4, 0.3, "dur")                                       # komşu usta öğle çayında


func adim(_t, _delta: float, _lp: Vector2) -> void:
	pass


# ---------- etkileşim ----------
func hud(_t, lp: Vector2) -> Dictionary:
	if lp.distance_to(USTA_P) < 1.3:
		return {"prompt": "Usta", "prompt_sub": "E: aracı baktır · çay · denetim · sohbet", "prompt_key": "E"}
	if lp.distance_to(ALT_P) < 1.0:
		return {"prompt": "Liftteki araç", "prompt_sub": "E: aracın altına bak", "prompt_key": "E"}
	if lp.distance_to(CAY_P) < 1.1:
		return {"prompt": "Çay ocağı", "prompt_sub": "E: tabureye otur, çay iç", "prompt_key": "E"}
	return {}


func key_e(t, lp: Vector2) -> bool:
	if lp.distance_to(USTA_P) < 1.3:
		var ops: Array = []
		var bk: String = "oto_bakim_%d" % Game.day
		if not Game.flags.has(bk):
			ops.append({"t": "Zabıta aracına baktır (yağ, silecek, fren) — %d ₺  [araç: %d/100]" % [BAKIM, int(float(Game.flags.get("arac_durum", 72.0)))], "cb": _bakim.bind(t, bk)})
		ops.append({"t": "Çaya otur (ikram)", "cb": _cay})
		var dk: String = "oto_den_%d_%d" % [int(t._v.get("id", 0)), Game.day]
		if not Game.flags.has(dk):
			ops.append({"t": "Denetim: kaldırım işgali + atık yağ (zabıta)", "cb": _denetim.bind(t, dk)})
		ops.append({"t": "Sohbet", "cb": _sohbet.bind(t)})
		t._wd.main.menu.open("%s — Cüzdan: %s ₺" % [String(t._v.get("n", "Oto tamir")), Game.fmt(Game.money)], ops)
		return true
	if lp.distance_to(ALT_P) < 1.0:
		Game.advance_minutes(2)
		Game.toast.emit(String(ALT[t._rng.randi() % ALT.size()]))
		return true
	if lp.distance_to(CAY_P) < 1.1:
		_cay()
		return true
	return false


func _bakim(t, bk: String) -> void:
	if Game.money < BAKIM:
		Game.toast.emit("Cüzdan %s ₺. Usta: \"Belediye öder mi bunu?\" — \"Fiş keserseniz... üç ay sonra.\" Usta kaputu kapattı." % Game.fmt(Game.money))
		return
	Game.money -= BAKIM
	Game.stat("harcama", BAKIM)
	Game.flags[bk] = true
	Game.flags["arac_bakim"] = Game.day
	Game.advance_minutes(40)
	Game.stats_changed.emit()
	Game.toast.emit("%s (−%d ₺)" % [String(TESHIS[t._rng.randi() % TESHIS.size()]), BAKIM])


func _cay() -> void:
	Game.advance_minutes(6)
	Game.energy = mini(100, Game.energy + 2)
	Game.stats_changed.emit()
	Game.toast.emit("Tüpte demlenmiş, kapkara bir sanayi çayı; bardağın kenarında yağlı bir parmak izi. Usta: \"İkram, abi.\" Hayatının en sert çayı. (enerji +2)")


func _sohbet(t) -> void:
	Game.advance_minutes(4)
	Game.toast.emit(String(SOHBET[t._rng.randi() % SOHBET.size()]))


func _denetim(t, dk: String) -> void:
	Game.flags[dk] = true
	Game.stat("denetim")
	Game.advance_minutes(15)
	if t._rng.randf() < 0.45:
		Game.toast.emit("Atık yağ varilleri lisanslı firmaya veriliyor, teslim fişleri dosyada; dükkânın önü bugün boş. Usta: \"Sizin geleceğinizi biliyorduk.\" — \"Nereden?\" — \"Sanayide haber motordan hızlı gider.\"")
		return
	Game.stat("uyari")
	Game.amir += 1
	Game.esnaf -= 1
	Game.stats_changed.emit()
	Game.toast.emit("Dükkânın önünde üç araç kaldırımda; biri iki yıldır \"parça bekliyor\", üstünde kedi doğmuş. Lastik yığını yaya yolunu kapatıyor. Usta: \"Abi parça gelince çekeceğiz.\" Parça gelmiyor. Kaldırım boşaltma tutanağı + sözlü uyarı. (Amir +1, Esnaf −1)")


func laf() -> Array:
	return LAF


func sohbet() -> Array:
	return SOHBET


func giris(ad: String) -> String:
	return "%s. Kompresör tıslıyor, radyo çalıyor, her yer yanık yağ ve çay kokuyor; lifte kaldırılmış bir araç seni ameliyat masasındaki hasta gibi bekliyor." % ad


func cikis() -> String:
	return "Atölyeden çıktın; ellerine bir şey sürmedin ama yine de yağ kokuyor."


func kapali(_t, v: Dictionary) -> bool:
	Game.advance_minutes(1)
	Game.toast.emit("%s kapalı. Kepenge tebeşirle: \"Usta yedek parçaya gitti, dönünce açılır.\" Altında başka bir el: \"Üç gündür dönmedi.\"" % String(v.get("n", "Oto tamir")))
	return true


func kapali_hud(_v: Dictionary) -> String:
	return " · E: kepengi oku"


# ---------- sokak: sarı tahta tabela + kaldırıma taşan lastik yığını ----------
func dis(t, st: SurfaceTool, _gl: SurfaceTool, _v: Dictionary, a: Vector2, f: Vector2, r: Vector2) -> Array:
	if not ENABLED:
		return []
	var c: Vector2 = a + f * 2.95
	var y0: float = float(t.zemin_y(c.x, c.y))
	var p0: Vector2 = c - r * 1.7
	var p1: Vector2 = c + r * 1.7 - f * 0.06
	t._b(st, minf(p0.x, p1.x), y0 + 2.7, minf(p0.y, p1.y), maxf(p0.x, p1.x), y0 + 3.3, maxf(p0.y, p1.y), Color(0.95, 0.8, 0.1))
	var lb: Label3D = Label3D.new()
	lb.text = "OTO TAMİR · ELEKTRİK"
	lb.font = preload("res://fonts/Inter-Bold.otf")
	lb.font_size = 48
	lb.pixel_size = 0.004
	lb.outline_size = 0
	lb.shaded = false
	lb.modulate = Color(0.08, 0.08, 0.08)
	var lc: Vector2 = c - f * 0.08
	lb.position = Vector3(lc.x, y0 + 3.0, lc.y)
	lb.rotation.y = atan2(-f.x, -f.y)
	lb.double_sided = false
	lb.visibility_range_end = 70.0
	t._dis_root.add_child(lb)
	# kaldırıma taşan lastik yığını (kapının sağında, cepheden 0,6 m dışarı)
	var ly: Vector2 = c - f * 0.6 + r * 1.9
	var yy: float = float(t.zemin_y(ly.x, ly.y))
	for k in range(4):
		t._prizma(st, ly.x, ly.y, yy + float(k) * 0.23, yy + float(k) * 0.23 + 0.21, 0.36, 0.36, Color(0.1, 0.1, 0.11), 10)
	t._prizma(st, ly.x - r.x * 0.75, ly.y - r.y * 0.75, yy, yy + 0.21, 0.36, 0.36, Color(0.1, 0.1, 0.11), 10)
	var px: float = 8.0
	return [[(ly + r * 0.1) * px, (ly - r * 0.85) * px, 0.4 * px]]
