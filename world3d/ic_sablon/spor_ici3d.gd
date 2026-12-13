extends RefCounted
# v180 D3: Spor salonu içi (ic_temel3d.gd tür modülü). Tarif: docs/detay-gecesi.md §1 D3.
#  Oda 14 x 10 m (yerel x −7..7, kapı z = 0), yükseklik 3.2 m; kauçuk siyah zemin, koyu gri duvar, sarı-siyah şerit.
#  * Girişte solda resepsiyon (turnike, protein/smoothie dolabı), önde cama bakan 4 koşu bandı (tavanda TV),
#    sağ duvar boydan boya ayna + dambıl rafı, ortada bench press, arkada squat kafesi ve kablo istasyonu,
#    arka solda soyunma odası kapısı, duvarlarda hoparlör ve afişler ("Bugün bacak günü").
#  * Saate göre kalabalık: sabah emekliler bantta, öğlen beyaz yakalılar, akşam 18-22 tıklım tıklım, gece seyrek.
#    Bantta yürüyenler, aynada dambıl kaldıranlar, aynaya selfie çeken genç, sohbet eden "hep aynı aleti kullanan abi";
#    antrenör istasyonlar arasında dolaşır.
#  * E: resepsiyon (günlük giriş, aylık üyelik, protein shake, gece yüksek müzik denetimi), istasyonlarda antrenman =
#    ritim mini oyunu (ekranda "ŞİMDİ!" yazınca E; 8 vuruş): enerji harcar, iyi ritimde form toplanır.
#  * Sokakta: kapının önünde kaldırıma taşan "Kayıtlar başladı %50" A-tabelası (zabıta için klasik işgal).
# KAPATMA: ic_temel3d.gd TURLER'den "spor" satırını sil (ya da IC_ENABLED = false).

const PS = preload("res://world3d/ic_sablon/personel3d.gd")   # v203 D5 çalışan modelleri
const RES_P: Vector2 = Vector2(-5.7, 2.6)
const ISTASYON: Array = [
	["Koşu bandı", Vector2(1.2, 2.9)], ["Dambıl rafı", Vector2(5.6, 6.0)], ["Bench press", Vector2(1.0, 6.0)],
	["Squat kafesi", Vector2(-1.5, 6.6)], ["Kablo istasyonu", Vector2(-4.4, 7.4)]]
const ANTR_YOL: Array = [Vector2(-2.0, 3.6), Vector2(1.6, 4.6), Vector2(4.8, 5.0), Vector2(4.6, 7.8), Vector2(2.2, 8.4), Vector2(0.0, 8.4),
	Vector2(0.0, 6.0), Vector2(-3.4, 5.4)]
const VURUS: int = 8
const ARALIK: float = 0.9
const PENCERE: float = 0.22
const EN_COK: int = 22
const LAF: Array = ["Bugün bacak günü! — Dün de bacak günüydü. — Dün kaçırdım.", "Abi bu aleti kullanıyor musun? — Üç setim daha var. — Bir saattir üç setin var.",
	"Hocam form nasıl? — Form güzel. Ağırlığı biraz azalt. — Azaltırsam form bozulur.", "Bir dakika, bir selfie daha. Işık şuradan güzel geliyor.",
	"Koşu bandında telefonla konuşan amca: \"Evet, evet, yürüyorum. Hayır, sokakta değil. Bantta.\"",
	"Protein tozu mu? Ben yoğurt yiyorum abi. Dedem de yoğurt yerdi, 90 yaşına geldi.", "Müziği kim açtı? Kim kıstı? Kim yine açtı?",
	"Hocam karın kası için ne yapayım? — Ekmeği azalt. — Başka?"]
const SOHBET: Array = ["\"Zabıta bey, siz de mi geliyorsunuz? Kovalamaca için kondisyon şart, değil mi?\"",
	"\"Üç aydır geliyorum. Kilo vermedim ama aynada daha iyi görünüyorum. Ayna değişti galiba.\"",
	"\"Bu salonun en güçlüsü temizlikçi abla, 20 kiloluk dambılları tek elle kaldırıp silip yerine koyuyor.\"",
	"\"Hoca 'nefes al' diyor. Abi ben nefes alırsam ağırlığı unuturum.\""]


var _antrenor: Dictionary = {}
var _antr_i: int = 0
var _antr_bekle: float = 2.0
var oyun: bool = false                       # ritim mini oyunu sürüyor mu
var _oyun_t: float = 0.0
var _vurus: int = 0
var _isabet: int = 0
var _basti: bool = false
var _istasyon: String = ""


# Kapalı saatte yine de açık mı (eczane: nöbetçi). Bu türde hep false.
static func acik_ozel(_v: Dictionary) -> bool:
	return false


# ---------- kurulum ----------
func kur(t, st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool) -> void:
	var siyah: Color = Color(0.12, 0.12, 0.13)
	t._oda(st, gl, wn, -7.0, 7.0, 10.0, 3.2, Color(0.15, 0.15, 0.16), Color(0.13, 0.13, 0.14), Color(0.32, 0.33, 0.36), siyah, 0.25, Color(0.2, 0.2, 0.22), 1.0)
	t._b(st, -7.0, 1.0, 9.97, 7.0, 1.15, 10.0, Color(0.95, 0.8, 0.1))                       # sarı şerit
	t._b(st, -6.97, 1.0, 0.0, -7.0, 1.15, 10.0, Color(0.95, 0.8, 0.1))
	# tavan: açık tesisat (siyah kanal) + spot lambalar
	t._b(st, -6.0, 2.85, 4.6, 6.0, 3.1, 5.0, Color(0.1, 0.1, 0.1))
	for lx in [-4.2, 0.0, 4.2]:
		for lz in [2.6, 7.2]:
			t._lamba(st, gl, float(lx), float(lz), true, Color(1.0, 0.98, 0.94))
	_resepsiyon(t, st, gl)
	_bantlar(t, st, gl)
	_ayna(t, st, gl)
	_aletler(t, st)
	_suslar(t, st, gl)


func _resepsiyon(t, st: SurfaceTool, gl: SurfaceTool) -> void:
	t._b(st, -6.9, 0.0, 1.6, -4.4, 1.1, 2.1, Color(0.9, 0.8, 0.1))
	t._b(st, -6.95, 1.1, 1.55, -4.35, 1.15, 2.15, Color(0.15, 0.15, 0.15))
	t._blk(-7.0, 1.55, -4.35, 2.15)
	t._b(gl, -6.85, 0.3, 1.59, -4.45, 0.45, 1.6, Color(0.95, 0.85, 0.2))
	t._yazi("RESEPSİYON", Vector3(-5.65, 0.75, 1.58), PI, 30, Color(0.1, 0.1, 0.1))
	t._b(st, -6.95, 0.0, 3.4, -6.35, 2.0, 4.6, Color(0.85, 0.86, 0.9))                      # içecek dolabı
	t._b(gl, -6.36, 0.2, 3.5, -6.35, 1.9, 4.5, Color(0.7, 0.9, 1.0))
	for k in range(4):
		for k2 in range(4):
			t._b(st, -6.36, 0.35 + float(k) * 0.42, 3.6 + float(k2) * 0.22, -6.33, 0.6 + float(k) * 0.42, 3.75 + float(k2) * 0.22,
				[Color(0.9, 0.5, 0.6), Color(0.5, 0.8, 0.4), Color(0.95, 0.75, 0.3), Color(0.9, 0.9, 0.9)][k2])
	t._blk(-7.0, 3.4, -6.3, 4.6)
	# turnike
	t._b(st, -3.9, 0.0, 1.5, -3.6, 1.0, 2.3, Color(0.7, 0.72, 0.75))
	t._b(gl, -3.85, 1.0, 1.6, -3.65, 1.04, 1.8, Color(0.2, 0.9, 0.3))
	t._b(st, -3.6, 0.85, 1.85, -2.9, 0.9, 1.9, Color(0.75, 0.77, 0.8))
	t._blk(-3.9, 1.5, -3.6, 2.3)


func _bantlar(t, st: SurfaceTool, gl: SurfaceTool) -> void:
	for k in range(4):
		var x: float = 1.6 + float(k) * 1.35
		t._b(st, x - 0.42, 0.0, 0.8, x + 0.42, 0.22, 2.6, Color(0.2, 0.2, 0.22))
		t._b(st, x - 0.32, 0.22, 0.95, x + 0.32, 0.24, 2.55, Color(0.08, 0.08, 0.08))
		for sx in [-0.4, 0.4]:
			t._b(st, x + float(sx) - 0.03, 0.22, 0.82, x + float(sx) + 0.03, 1.25, 0.9, Color(0.55, 0.57, 0.6))
		t._b(st, x - 0.42, 1.2, 0.78, x + 0.42, 1.45, 0.95, Color(0.25, 0.25, 0.28))
		t._b(gl, x - 0.2, 1.28, 0.95, x + 0.2, 1.4, 0.96, Color(0.2, 0.8, 0.95))
		t._blk(x - 0.45, 0.75, x + 0.45, 2.6)
	# tavandan sarkan TV (müzik kanalı)
	t._b(st, 2.9, 2.2, 0.35, 5.3, 2.95, 0.45, Color(0.05, 0.05, 0.05))
	t._b(gl, 2.97, 2.26, 0.46, 5.23, 2.89, 0.47, Color(0.75, 0.35, 0.85))
	t._b(st, 4.08, 2.95, 0.38, 4.12, 3.2, 0.42, Color(0.3, 0.3, 0.3))


func _ayna(t, st: SurfaceTool, gl: SurfaceTool) -> void:
	for k in range(5):
		var z0: float = 3.2 + float(k) * 1.3
		t._b(gl, 6.96, 0.3, z0 + 0.04, 6.98, 2.6, z0 + 1.26, Color(0.72, 0.78, 0.82))
		t._b(st, 6.97, 0.25, z0, 7.0, 2.65, z0 + 0.04, Color(0.6, 0.6, 0.62))
	# dambıl rafı (aynanın önü)
	t._b(st, 6.2, 0.0, 4.0, 6.85, 0.75, 8.0, Color(0.15, 0.15, 0.16))
	for k2 in range(10):
		var z: float = 4.2 + float(k2) * 0.38
		var r: float = 0.06 + float(k2) * 0.006
		t._b(st, 6.35, 0.75, z - 0.12, 6.7, 0.75 + r * 2.0, z + 0.12, Color(0.25, 0.25, 0.27))
		t._b(st, 6.3, 0.4, z - 0.12, 6.75, 0.4 + r * 2.0, z + 0.12, Color(0.25, 0.25, 0.27))
	t._blk(6.15, 4.0, 7.0, 8.0)


func _aletler(t, st: SurfaceTool) -> void:
	var met: Color = Color(0.45, 0.47, 0.5)
	# bench press
	t._b(st, 0.8, 0.0, 6.4, 1.2, 0.45, 7.8, Color(0.1, 0.1, 0.12))
	t._b(st, 0.75, 0.45, 6.45, 1.25, 0.55, 7.75, Color(0.75, 0.1, 0.1))
	for sx in [0.3, 1.7]:
		t._b(st, float(sx) - 0.04, 0.0, 6.55, float(sx) + 0.04, 1.2, 6.65, met)
	t._b(st, -0.2, 1.12, 6.57, 2.2, 1.16, 6.63, Color(0.7, 0.7, 0.72))                     # bar
	for px in [-0.05, 2.05]:
		t._b(st, float(px) - 0.06, 0.92, 6.4, float(px) + 0.06, 1.36, 6.8, Color(0.12, 0.12, 0.12))
	t._blk(0.2, 6.35, 1.8, 7.85)
	# squat kafesi
	for p in [Vector2(-2.6, 7.6), Vector2(-0.4, 7.6), Vector2(-2.6, 9.2), Vector2(-0.4, 9.2)]:
		var q: Vector2 = p
		t._b(st, q.x - 0.04, 0.0, q.y - 0.04, q.x + 0.04, 2.4, q.y + 0.04, met)
	t._b(st, -2.64, 2.36, 7.56, -0.36, 2.42, 9.24, met)
	t._b(st, -2.8, 1.45, 7.62, -0.2, 1.49, 7.68, Color(0.7, 0.7, 0.72))
	t._b(st, -2.7, 1.25, 7.45, -2.58, 1.69, 7.85, Color(0.12, 0.12, 0.12))
	t._b(st, -0.42, 1.25, 7.45, -0.3, 1.69, 7.85, Color(0.12, 0.12, 0.12))
	t._b(st, -2.6, 0.0, 7.6, -0.4, 0.04, 9.2, Color(0.3, 0.22, 0.14))                        # platform
	t._blk(-2.7, 7.5, -0.3, 7.75)
	t._blk(-2.7, 9.1, -0.3, 9.3)
	# kablo istasyonu
	t._b(st, -5.6, 0.0, 8.4, -3.2, 0.1, 9.4, Color(0.2, 0.2, 0.22))
	for sx2 in [-5.5, -3.3]:
		t._b(st, float(sx2) - 0.06, 0.0, 8.8, float(sx2) + 0.06, 2.6, 9.0, met)
		t._b(st, float(sx2) - 0.15, 0.1, 8.75, float(sx2) + 0.15, 0.9, 9.05, Color(0.15, 0.15, 0.15))
	t._b(st, -5.6, 2.5, 8.8, -3.2, 2.6, 9.0, met)
	t._blk(-5.7, 8.7, -3.1, 9.1)


func _suslar(t, st: SurfaceTool, gl: SurfaceTool) -> void:
	t._b(st, -6.9, 0.0, 9.95, -5.7, 2.1, 9.99, Color(0.45, 0.45, 0.5))                      # soyunma odası kapısı
	t._yazi("SOYUNMA ODASI\nBAYLAR / BAYANLAR →", Vector3(-6.3, 2.35, 9.94), PI, 22, Color(0.95, 0.95, 0.95))
	t._levha(st, String("BUGÜN BACAK GÜNÜ"), 2.2, 2.3, 3.6, 0.5, Color(0.95, 0.8, 0.1), Color(0.1, 0.1, 0.1), 40)
	t._b(st, -6.99, 1.4, 5.4, -6.96, 2.5, 7.0, Color(0.95, 0.8, 0.1))
	t._yazi("KAYITLAR\nBAŞLADI\n%50", Vector3(-6.95, 1.95, 6.2), PI * 0.5, 34, Color(0.1, 0.1, 0.1))
	t._yazi("Ağırlıkları yerine koyalım.\nAyna sizin değil.", Vector3(-6.95, 2.2, 8.2), PI * 0.5, 18, Color(0.9, 0.9, 0.9))
	for hp in [Vector3(-6.9, 2.7, 1.0), Vector3(6.9, 2.7, 1.0), Vector3(-6.9, 2.7, 9.0)]:
		var q: Vector3 = hp
		t._b(st, q.x - 0.1, q.y - 0.2, q.z - 0.15, q.x + 0.1, q.y + 0.2, q.z + 0.15, Color(0.08, 0.08, 0.08))   # hoparlör
	t._b(gl, -0.3, 3.08, 4.65, 0.3, 3.1, 4.95, Color(0.5, 0.3, 0.9))                         # tavan neon


# ---------- insanlar ----------
func _yogun() -> float:
	var h: float = Game.hour()
	if h >= 18.0 and h < 22.0:
		return 1.0
	if (h >= 6.0 and h < 9.0) or (h >= 12.0 and h < 14.0):
		return 0.65
	if h >= 22.0:
		return 0.3
	return 0.4


func insanlar(t) -> void:
	var rng: RandomNumberGenerator = t._rng
	var h: float = Game.hour()
	t._isci(PS.ad("resepsiyonist", "yaya_genc_2"), RES_P.x, RES_P.y, 0.0, "kasa")                                    # resepsiyonist
	var sabah: bool = h < 10.0
	var havuz: Array = ["yaya_amca_1", "yaya_teyze_1", "yaya_amca_2", "yaya_teyze_3"] if sabah else \
		(["yaya_asosyal_1", "yaya_genc_1", "yaya_asosyal_2", "yaya_esnaf_1"] if h < 17.0 else ["yaya_genc_1", "yaya_genc_3", "yaya_hoduk_1", "yaya_hoduk_2", "yaya_asosyal_3", "ogrenci"])
	var yog: float = _yogun()
	# koşu bantları (yürüyen, yüzü cama)
	for k in range(4):
		if rng.randf() > yog + 0.1:
			continue
		_koy(t, String(havuz[rng.randi() % havuz.size()]), Vector2(1.6 + float(k) * 1.35, 1.75), 0.0, "yuru", 0.24)
	# aynada dambıl (kip "cay": kol bükme), selfie çeken (kip "selam")
	for z in [4.6, 5.8, 7.0]:
		if rng.randf() > yog:
			continue
		_koy(t, String(havuz[rng.randi() % havuz.size()]), Vector2(5.6, float(z)), -PI * 0.5, "cay")
	if h >= 12.0 and rng.randf() < 0.8:
		_koy(t, "yaya_genc_3", Vector2(5.4, 3.4), -PI * 0.5, "selam")
	# bench yanında sohbet eden "hep aynı aleti kullanan abi" + squat kafesinde biri
	if rng.randf() < 0.5 + yog * 0.4:
		_koy(t, "yaya_hoduk_3", Vector2(1.9, 7.2), PI * 0.5, "konus")
	if rng.randf() < yog:
		_koy(t, String(havuz[rng.randi() % havuz.size()]), Vector2(-1.5, 8.4), 0.0, "kasa")
	if rng.randf() < yog:
		_koy(t, String(havuz[rng.randi() % havuz.size()]), Vector2(-4.4, 8.3), 0.0, "kasa")
	# antrenör
	var d: Dictionary = t._model(PS.ad("antrenor", "yaya_genc_1"))
	if not d.is_empty() and t._npc.size() < EN_COK:
		var p: Vector2 = ANTR_YOL[0]
		(d["n"] as Node3D).position = Vector3(p.x, 0.0, p.y)
		_antrenor = {"d": d, "kip": "yuru", "sd": 4.4, "n": d["n"], "p": p, "ayakta": true}
		t._npc.append(_antrenor)


func _koy(t, ad: String, p: Vector2, yaw: float, kip: String, yukseklik: float = 0.0) -> void:
	if t._npc.size() >= EN_COK:
		return
	var once: int = t._npc.size()
	t._isci(ad, p.x, p.y, yaw, kip)
	if yukseklik != 0.0 and t._npc.size() > once:
		var e: Dictionary = t._npc[t._npc.size() - 1]
		(e["n"] as Node3D).position.y = yukseklik             # koşu bandının üstünde


func adim(t, delta: float, _lp: Vector2) -> void:
	if oyun:
		_oyun_adim(t, delta)
	if _antrenor.is_empty():
		return
	var n: Node3D = _antrenor["n"]
	if _antr_bekle > 0.0:
		_antr_bekle -= delta
		_antrenor["kip"] = "konus"
		return
	var p: Vector2 = _antrenor["p"]
	var hedef: Vector2 = ANTR_YOL[_antr_i % ANTR_YOL.size()]
	var dv: Vector2 = hedef - p
	var adimm: float = 1.0 * delta
	_antrenor["kip"] = "yuru"
	if dv.length() <= adimm:
		p = hedef
		_antr_i += 1
		_antr_bekle = t._rng.randf_range(2.5, 6.0)
	else:
		p += dv.normalized() * adimm
	_antrenor["p"] = p
	if dv.length() > 0.01:
		n.transform = Transform3D(Basis(Vector3.UP, atan2(-dv.x, -dv.y)), Vector3(p.x, 0.0, p.y))


# ---------- ritim mini oyunu ----------
func _giris_var(t) -> bool:
	var id: int = int(t._v.get("id", 0))
	return Game.flags.has("spor_giris_%d_%d" % [id, Game.day]) or Game.flags.has("spor_uye_%d_%d" % [id, Game.month()])


func _baslat(_t, ad: String) -> void:
	if Game.energy < 15:
		Game.toast.emit("Enerjin %d. Antrenör: \"Önce bir şey ye, sonra kaldır. Aç karnına ağırlık, tok karnına pişmanlık.\"" % Game.energy)
		return
	oyun = true
	_oyun_t = -1.2
	_vurus = 0
	_isabet = 0
	_basti = false
	_istasyon = ad
	Game.toast.emit("%s: antrenman başladı! Ekranda \"ŞİMDİ!\" yazınca E'ye bas (%d tekrar)." % [ad, VURUS])


func _oyun_adim(_t, delta: float) -> void:
	_oyun_t += delta
	if _oyun_t > float(_vurus) * ARALIK + PENCERE:
		if _oyun_t >= 0.0:
			_vurus += 1
			_basti = false
		if _vurus >= VURUS:
			_bitir()


func _pencerede() -> bool:
	var en_yakin: float = roundf(_oyun_t / ARALIK) * ARALIK
	return _oyun_t >= -PENCERE and absf(_oyun_t - en_yakin) <= PENCERE


func _bas() -> void:
	if _basti:
		return
	_basti = true
	if _pencerede():
		_isabet += 1


func _bitir() -> void:
	oyun = false
	Game.advance_minutes(45)
	Game.stat("antrenman")
	var e: int = 18 if _isabet < 5 else 10
	Game.energy = maxi(0, Game.energy - e)
	Game.stats_changed.emit()
	if _isabet >= 7:
		Game.flags["form"] = int(Game.flags.get("form", 0)) + 1
		Game.toast.emit("%s: %d/%d tam ritim! Antrenör alkışladı: \"Bu ne form zabıta bey!\" Aynadaki selfie'ci bile çekmeyi bıraktı. (Enerji −%d, form +1)" % [_istasyon, _isabet, VURUS, e])
	elif _isabet >= 4:
		Game.toast.emit("%s: %d/%d. Fena değil; antrenör \"Nefesini ayarla\" dedi, sen nefesini unuttun. (Enerji −%d)" % [_istasyon, _isabet, VURUS, e])
	else:
		Game.toast.emit("%s: %d/%d. Ağırlık seni kaldırdı. Hep aynı aleti kullanan abi \"İlk gün böyle olur\" dedi; onun ilk günü 2011'deydi. (Enerji −%d)" % [_istasyon, _isabet, VURUS, e])


# ---------- etkileşim ----------
func _istasyon_yakin(lp: Vector2) -> String:
	for s in ISTASYON:
		if lp.distance_to(s[1]) < 1.0:
			return String(s[0])
	return ""


func hud(t, lp: Vector2) -> Dictionary:
	if oyun:
		if _pencerede() and not _basti:
			return {"prompt": "ŞİMDİ!", "prompt_sub": "%s — tekrar %d/%d · isabet %d" % [_istasyon, mini(_vurus + 1, VURUS), VURUS, _isabet], "prompt_key": "E"}
		return {"prompt": "...", "prompt_sub": "%s — tekrar %d/%d · isabet %d" % [_istasyon, mini(_vurus + 1, VURUS), VURUS, _isabet], "prompt_key": ""}
	if lp.distance_to(RES_P + Vector2(0.0, -1.2)) < 1.1:
		return {"prompt": "Resepsiyon", "prompt_sub": "E: giriş · üyelik · protein shake · denetim", "prompt_key": "E"}
	var ist: String = _istasyon_yakin(lp)
	if ist != "":
		return {"prompt": ist, "prompt_sub": "E: antrenman (ritim)" if _giris_var(t) else "Önce resepsiyondan giriş al", "prompt_key": "E" if _giris_var(t) else ""}
	return {}


func key_e(t, lp: Vector2) -> bool:
	if oyun:
		_bas()
		return true
	var m = t._wd.main
	var id: int = int(t._v.get("id", 0))
	if lp.distance_to(RES_P + Vector2(0.0, -1.2)) < 1.1:
		var opts: Array = []
		if not _giris_var(t):
			opts.append({"t": "Günlük giriş — 150 ₺", "cb": _ode.bind(t, "spor_giris_%d_%d" % [id, Game.day], 150, "Turnike yeşil yandı. Resepsiyonist bileğine bir bant taktı: \"Havlu yanınızda mı?\" Değil.")})
			opts.append({"t": "Aylık üyelik — 1.200 ₺ (bu ay giriş serbest)", "cb": _ode.bind(t, "spor_uye_%d_%d" % [id, Game.month()], 1200, "Üye oldun! İlk ay %50 indirimli; ikinci ay için kimse bir şey söylemedi.")})
		opts.append({"t": "Protein shake — 90 ₺ (enerji +12)", "cb": m._buy.bind("Muzlu protein shake. Tadı muz değil, protein değil, ama soğuk", 90, 12, 3)})
		var dk: String = "spor_denetim_%d_%d" % [id, Game.day]
		if not Game.flags.has(dk):
			opts.append({"t": "Denetim: ruhsat, kaldırım tabelası, gece müzik sesi (zabıta)", "cb": _denetim.bind(t, dk)})
		m.menu.open("%s — Enerji: %d/100   Cüzdan: %s ₺" % [String(t._v.get("n", "")), Game.energy, Game.fmt(Game.money)], opts)
		return true
	var ist: String = _istasyon_yakin(lp)
	if ist != "":
		if not _giris_var(t):
			Game.toast.emit("Antrenör: \"Abi önce resepsiyon. Bileklik yoksa ağırlık yok; kural kural.\"")
		else:
			_baslat(t, ist)
		return true
	return false


func _ode(_t, flag: String, tutar: int, msg: String) -> void:
	if Game.money < tutar:
		Game.toast.emit("Cüzdan %s ₺. Resepsiyonist: \"Kartla da olur.\" Kart borcu: %s ₺. Olmaz." % [Game.fmt(Game.money), Game.fmt(Game.debt)])
		return
	Game.money -= tutar
	Game.stat("harcama", tutar)
	Game.flags[flag] = true
	Game.stats_changed.emit()
	Game.toast.emit(msg)


func _denetim(t, dk: String) -> void:
	Game.flags[dk] = true
	Game.stat("denetim")
	Game.advance_minutes(15)
	if Game.hour() >= 22.0 or Game.hour() < 6.0:
		Game.stat("uyari")
		Game.toast.emit("Saat %s, hoparlörden bas sesi apartmanın üç katını titretiyor. Komşular şikâyetçi. Müziği kıstırdın; antrenör \"Motivasyon düştü\" dedi, komşu \"Uyku geldi\" dedi. Sözlü uyarı." % Game.clock_text())
		return
	if t._rng.randf() < 0.5:
		Game.stat("uyari")
		Game.toast.emit("Ruhsat duvarda. Ama kapının önündeki \"Kayıtlar başladı %50\" tabelası kaldırımın yarısını kapatmış. Tabelayı içeri aldırdın, sözlü uyarı. Resepsiyonist: \"İndirim de mi kalkıyor?\"")
	else:
		Game.toast.emit("Ruhsat, yangın tüpü, acil çıkış levhası tamam. Antrenör sana bir bileklik uzattı: \"Bir gün gelin, beraber çalışalım.\"")


func laf() -> Array:
	return LAF


func sohbet() -> Array:
	return SOHBET


func giris(ad: String) -> String:
	var h: float = Game.hour()
	if h >= 18.0 and h < 22.0:
		return "%s'ne girdin. Akşam kalabalığı: her alette biri, her aynada iki kişi, hoparlörde bas sesi kalbinle aynı ritimde." % ad
	if h < 9.0:
		return "%s'ne girdin. Sabah: bantlarda emekliler yürüyor, biri telefonda \"Yürüyorum işte\" diyor." % ad
	return "%s'ne girdin. Lastik kokusu, metal şıngırtısı ve 'bir set daha' sesleri." % ad


func cikis() -> String:
	oyun = false
	var l: Array = ["Spor salonundan çıktın. Merdiveni çıkarken bacakların \"bugün bacak günü müydü\" diye sordu.",
		"Çıktın. Kapıdaki tabela hâlâ %50 indirim diyor; tabela da senin gibi ısrarcı."]
	return String(l[randi() % l.size()])


func kapali(_t, v: Dictionary) -> bool:
	Game.toast.emit("%s kapalı (06.00-24.00). Camda \"Yarın erkenden, form seni bekliyor\" yazıyor." % String(v.get("n", "Spor salonu")))
	return true


func kapali_hud(_v: Dictionary) -> String:
	return ""


# ---------- sokak: kaldırım A-tabelası ----------
func dis(t, st: SurfaceTool, _gl: SurfaceTool, _v: Dictionary, a: Vector2, f: Vector2, r: Vector2) -> Array:
	var c: Vector2 = a + f * 1.3 + r * 1.5
	var y0: float = float(t.zemin_y(c.x, c.y))
	var u0: Vector2 = c - r * 0.32 - f * 0.18
	var u1: Vector2 = c + r * 0.32 + f * 0.18
	t._b(st, minf(u0.x, u1.x), y0, minf(u0.y, u1.y), maxf(u0.x, u1.x), y0 + 0.95, maxf(u0.y, u1.y), Color(0.95, 0.8, 0.1))
	t._b(st, minf(u0.x, u1.x) + 0.03, y0 + 0.95, minf(u0.y, u1.y) + 0.03, maxf(u0.x, u1.x) - 0.03, y0 + 1.0, maxf(u0.y, u1.y) - 0.03, Color(0.1, 0.1, 0.1))
	for yon in [-1.0, 1.0]:
		var lb: Label3D = Label3D.new()
		lb.text = "KAYITLAR\nBAŞLADI\n%50"
		lb.font = preload("res://fonts/Inter-Bold.otf")
		lb.font_size = 26
		lb.pixel_size = 0.004
		lb.outline_size = 0
		lb.modulate = Color(0.1, 0.1, 0.1)
		var nf: Vector2 = f * float(yon)
		lb.position = Vector3(c.x + nf.x * 0.19, y0 + 0.55, c.y + nf.y * 0.19)
		lb.rotation.y = atan2(nf.x, nf.y)
		lb.double_sided = false
		lb.visibility_range_end = 40.0
		t._dis_root.add_child(lb)
	return [[c * 8.0, c * 8.0, 0.35 * 8.0]]
