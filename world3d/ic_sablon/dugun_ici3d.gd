extends RefCounted
# v206 D11: Düğün salonu içi (ic_temel3d.gd tür modülü; data/ic_mekan.json "dugun": "Düğün Salonu").
#  Salon 16 x 14 m (yerel x −8..8, kapı z = 0), 4.2 m; krem duvar, mor-pembe LED şerit, ortada parlak dans pisti.
#  * Arkada 45 cm sahne: org başında orgcu, kırmızı yelekli sazcı, iki yanda kolon hoparlör.
#  * Sahnenin önünde gelin-damat masası (çiçekli, üstünde çiçek kemeri ve "Gelin & Damat" yazısı), gelin beyaz
#    gelinlikte elinde buket, damat siyah takımda; yanında kurdeleli takı masası.
#  * Pistte 6-9 kişilik halay halkası yavaşça döner (halaybaşı mendil sallar), iki yanda yuvarlak masalarda misafirler.
#  * Saat: Cuma-Pazar 18.00-00.30. 18-19.30 misafir geliyor (pist boş, masalar doluyor), 19.30-23.30 halay,
#    23.30 sonrası dağılma. Hafta içi kapıda "Bu akşam düğün yok — rezervasyon" afişi.
#  * E: takı masası (çeyrek altın / banknot iğneyle / tebrik), orkestra (istek parça, 23.00 sonrası ses denetimi),
#    misafir masası (düğün yemeği: et-pilav, günde bir), pist (halaya katıl).
# KAPATMA: ic_temel3d.gd TURLER'den "dugun" satırını sil (ya da IC_ENABLED = false).

const PS = preload("res://world3d/ic_sablon/personel3d.gd")
const ENABLED: bool = true
const EN_COK: int = 22
const MERKEZ: Vector2 = Vector2(0.0, 7.0)
const YARICAP: float = 2.5
const TAKI_P: Vector2 = Vector2(2.9, 9.7)
const ORK_P: Vector2 = Vector2(-2.4, 11.6)
const MASALAR: Array = [Vector2(-6.0, 3.0), Vector2(-6.0, 6.6), Vector2(-6.0, 10.2), Vector2(6.0, 3.0), Vector2(6.0, 6.6), Vector2(6.0, 10.2)]
const CIFT: Array = ["Ayşe & Mehmet", "Zeynep & Emre", "Elif & Burak", "Merve & Oğuz", "Büşra & Kaan", "Selin & Yusuf", "Esra & Serkan"]
const MISAFIR: Array = ["yaya_teyze_1", "yaya_teyze_2", "yaya_teyze_3", "yaya_amca_1", "yaya_amca_2", "yaya_amca_3", "yaya_genc_1",
	"yaya_genc_2", "yaya_genc_3", "yaya_esnaf_1", "yaya_esnaf_2", "yaya_afacan_1", "yaya_afacan_2", "ogrenci", "teyze"]
const LAF: Array = ["Kızım sen kimin nesisin? — Damadın teyzesinin kayınbiraderinin kızıyım. — Haa, Sevim'in kızı!",
	"Pilav soğumuş. — Düğün pilavı soğuk olur, gelenek.",
	"Halaybaşı mendili bırakmıyor. — Kırk yıldır bırakmadı, bu akşam da bırakmaz.",
	"Takıyı kim taktı, ne taktı, hepsini anons ediyorlar. — Biz de yarım altın deriz, arkadan çeyrek takarız.",
	"Orkestra 'Hadi bakalım!' dedi, kimse kalkmadı. İkinci 'Hadi bakalım'da teyzeler kalktı.",
	"Çocuklar pistte kayıyor. Garson üçüncü kez \"Yavaş!\" dedi, üçüncü kez dinlemediler.",
	"Gelin çok güzel olmuş. — Damat da fena değil. — Damat hep böyleydi, gelin güzelleşti.",
	"Fotoğrafçı herkesi tek tek masaya diziyor; on ikinci kareden sonra herkes aynı yüzü yapıyor."]
const SOHBET: Array = ["\"Zabıta bey, siz de mi davetlisiniz? Kim çağırdı? Neyse, buyurun, bir tabak da size.\"",
	"\"Bu salon otuz yıldır burada; kendi düğünüm de burada oldu. Halaybaşı aynı adam.\"",
	"\"Gelinin annesi ağlıyor, damadın annesi takı listesini sayıyor. İkisi de mutlu.\"",
	"\"Bu şarkıyı üçüncü kez çalıyorlar. Dördüncüde ben de kalkarım.\""]

var _isim: String = ""
var _halay: Array = []                         # {e, a (açı)}
var _aci0: float = 0.0
var _siz_halayda: bool = false


static func acik_ozel(_v: Dictionary) -> bool:
	return false


static func _faz() -> int:
	var h: float = Game.hour()
	if h >= 18.0 and h < 19.5:
		return 0                                   # misafir geliyor
	if (h >= 19.5 and h < 23.5):
		return 1                                   # halay
	return 2                                       # dağılma (23.30 sonrası)


# ---------- kurulum ----------
func kur(t, st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool) -> void:
	_isim = String(CIFT[(int(t._v.get("id", 0)) + Game.day) % CIFT.size()])
	var krem: Color = Color(0.95, 0.91, 0.84)
	var bordo: Color = Color(0.45, 0.08, 0.15)
	t._oda(st, gl, wn, -8.0, 8.0, 14.0, 4.2, Color(0.82, 0.78, 0.72), Color(0.86, 0.82, 0.76), krem, bordo, 1.0, Color(0.96, 0.94, 0.9), 0.8)
	# dans pisti: parlak koyu karo (zeminin hemen üstünde)
	for ix in range(9):
		for iz in range(7):
			var c: Color = Color(0.18, 0.12, 0.2) if (ix + iz) % 2 == 0 else Color(0.26, 0.2, 0.3)
			t._b(st, -3.6 + float(ix) * 0.8, 0.0, 3.8 + float(iz) * 0.8, -2.8 + float(ix) * 0.8, 0.015, 4.6 + float(iz) * 0.8, c)
	# yan duvarlarda mor-pembe LED şerit + perdeler
	for sx in [-1.0, 1.0]:
		var xw: float = 8.0 * float(sx)
		var xi: float = xw - 0.05 * float(sx)
		t._b(gl, minf(xw, xi), 3.6, 0.5, maxf(xw, xi), 3.7, 13.5, Color(0.85, 0.3, 0.75))
		for k in range(5):
			var z0: float = 1.2 + float(k) * 2.6
			t._b(st, minf(xw, xi) - 0.02, 0.2, z0, maxf(xw, xi), 3.5, z0 + 0.9, Color(0.7, 0.15, 0.25))
	# sahne + orkestra
	t._b(st, -4.2, 0.0, 12.1, 4.2, 0.45, 14.0, Color(0.3, 0.12, 0.18))
	t._b(gl, -4.2, 0.43, 12.08, 4.2, 0.47, 12.12, Color(1.0, 0.8, 0.4))
	t._blk(-4.2, 12.1, 4.2, 14.0)
	t._b(st, -2.9, 0.45, 12.55, -1.7, 1.25, 12.85, Color(0.1, 0.1, 0.12))           # org
	t._b(st, -2.85, 1.25, 12.5, -1.75, 1.3, 12.75, Color(0.92, 0.92, 0.9))
	for hx in [-4.7, 4.7]:
		t._b(st, float(hx) - 0.35, 0.0, 12.9, float(hx) + 0.35, 1.7, 13.5, Color(0.08, 0.08, 0.09))
		t._b(gl, float(hx) - 0.2, 1.1, 12.89, float(hx) + 0.2, 1.5, 12.9, Color(0.3, 0.3, 0.9))
		t._blk(float(hx) - 0.35, 12.9, float(hx) + 0.35, 13.5)
	t._levha(st, "CANLI MÜZİK", 0.0, 3.4, 4.5, 0.5, Color(0.12, 0.05, 0.1), Color(1.0, 0.85, 0.5), 36)
	# gelin-damat masası + çiçek kemeri
	t._b(st, -1.6, 0.0, 10.6, 1.6, 0.78, 11.2, Color(0.98, 0.97, 0.95))
	t._b(st, -1.65, 0.78, 10.55, 1.65, 0.82, 11.25, Color(0.99, 0.99, 0.98))
	for k2 in range(7):
		var fx: float = -1.4 + float(k2) * 0.47
		t._b(st, fx - 0.1, 0.82, 10.75, fx + 0.1, 1.0, 10.95, [Color(0.95, 0.4, 0.55), Color(0.99, 0.99, 0.99), Color(0.95, 0.75, 0.3)][k2 % 3])
	t._blk(-1.65, 10.55, 1.65, 11.25)
	for k3 in range(13):
		var a: float = PI * float(k3) / 12.0
		var ax: float = -cos(a) * 1.9
		var ay: float = 0.3 + sin(a) * 2.6
		t._b(st, ax - 0.13, ay - 0.13, 11.95, ax + 0.13, ay + 0.13, 12.15, [Color(0.98, 0.98, 0.98), Color(0.95, 0.5, 0.65)][k3 % 2])
	t._yazi("%s\nHoş geldiniz" % _isim, Vector3(0.0, 2.55, 11.92), PI, 30, Color(0.55, 0.1, 0.2))
	# takı masası (kırmızı kurdele, üstünde kadife pano)
	t._b(st, 2.4, 0.0, 10.2, 3.4, 0.78, 10.8, Color(0.75, 0.08, 0.12))
	t._b(st, 2.5, 0.78, 10.55, 3.3, 1.35, 10.62, Color(0.4, 0.05, 0.1))
	for k4 in range(6):
		t._b(gl, 2.58 + float(k4 % 3) * 0.25, 0.92 + float(k4 / 3) * 0.2, 10.53, 2.68 + float(k4 % 3) * 0.25, 1.02 + float(k4 / 3) * 0.2, 10.55, Color(1.0, 0.82, 0.3))
	t._yazi("TAKI", Vector3(2.9, 1.5, 10.5), PI, 30, Color(0.9, 0.75, 0.3))
	t._blk(2.4, 10.2, 3.4, 10.8)
	# misafir masaları (sekizgen beyaz örtülü) + sandalyeler
	for m in MASALAR:
		var mp: Vector2 = m
		t._b(st, mp.x - 0.75, 0.0, mp.y - 0.75, mp.x + 0.75, 0.76, mp.y + 0.75, Color(0.97, 0.96, 0.94))
		t._b(st, mp.x - 0.55, 0.76, mp.y - 0.55, mp.x + 0.55, 0.8, mp.y + 0.55, Color(0.99, 0.99, 0.98))
		t._b(st, mp.x - 0.08, 0.8, mp.y - 0.08, mp.x + 0.08, 1.1, mp.y + 0.08, Color(0.95, 0.5, 0.65))        # çiçek
		for k5 in range(6):
			var ca: float = TAU * float(k5) / 6.0
			t._sandalye(st, mp.x + cos(ca) * 1.15, mp.y + sin(ca) * 1.15, ca + PI * 0.5, false, Color(0.95, 0.9, 0.85))
		t._blk(mp.x - 0.8, mp.y - 0.8, mp.x + 0.8, mp.y + 0.8)
	# girişte karşılama şövalesi
	t._b(st, -2.2, 0.0, 1.0, -2.1, 1.6, 1.1, Color(0.5, 0.35, 0.2))
	t._b(st, -2.5, 1.0, 1.0, -1.8, 1.8, 1.05, Color(0.98, 0.96, 0.92))
	t._yazi("Düğünümüze\nhoş geldiniz\n%s" % _isim, Vector3(-2.15, 1.42, 1.07), 0.0, 14, Color(0.45, 0.1, 0.2))
	t._blk(-2.5, 0.9, -1.8, 1.15)
	# avizeler
	for lz in [3.0, 7.0, 11.0]:
		t._lamba(st, gl, 0.0, float(lz), false, Color(1.0, 0.88, 0.7))
	for lx in [-5.5, 5.5]:
		for lz2 in [4.5, 9.5]:
			t._lamba(st, gl, float(lx), float(lz2), false, Color(1.0, 0.75, 0.85))


func _koy(t, ad: String, p: Vector2, y: float, yaw: float, kip: String, sd: float) -> Dictionary:
	if t._npc.size() >= EN_COK:
		return {}
	var d: Dictionary = t._model(ad)
	if d.is_empty():
		return {}
	var n: Node3D = d["n"]
	n.transform = Transform3D(Basis(Vector3.UP, yaw), Vector3(p.x, y, p.y))
	var e: Dictionary = {"d": d, "kip": kip, "sd": sd, "n": n, "p": p, "ayakta": true}
	t._npc.append(e)
	return e


func _otur(t, ad: String, mp: Vector2, k: int) -> void:
	if t._npc.size() >= EN_COK:
		return
	var d: Dictionary = t._model(ad)
	if d.is_empty():
		return
	var ca: float = TAU * float(k) / 6.0
	var hp: Vector3 = Vector3(mp.x + cos(ca) * 1.15, 0.47, mp.y + sin(ca) * 1.15)
	var yaw: float = atan2(cos(ca), sin(ca))                          # masaya dönük
	var b: Basis = Basis(Vector3.UP, yaw)
	var n: Node3D = d["n"]
	n.transform = Transform3D(b, hp - b * Vector3(d["hips0"]))
	d["el"] = "" if k % 3 != 0 else "telefon"
	t._npc.append({"d": d, "kip": "koltuk", "sd": hp.x * 2.3 + hp.z, "n": n, "p": Vector2(hp.x, hp.z)})


func insanlar(t) -> void:
	var rng: RandomNumberGenerator = t._rng
	var faz: int = _faz()
	_halay.clear()
	_siz_halayda = false
	# sahne
	_koy(t, "yaya_esnaf_3", Vector2(-2.3, 13.15), 0.45, 0.0, "kasa", 1.0)                    # orgcu
	_koy(t, PS.ad("kemanci", "muzisyen"), Vector2(1.6, 13.0), 0.45, 0.0, "sat", 2.0)            # sazcı
	# gelin + damat (dağılmada kapıda uğurlar)
	if faz < 2:
		_koy(t, PS.ad("gelin", "yaya_teyze_1"), Vector2(-0.45, 11.6), 0.0, 0.0, "dur" if faz == 0 else "selam", 3.0)
		_koy(t, PS.ad("damat", "yaya_esnaf_1"), Vector2(0.45, 11.6), 0.0, 0.0, "dur", 4.0)
	else:
		_koy(t, PS.ad("gelin", "yaya_teyze_1"), Vector2(-0.6, 2.0), 0.0, PI, "selam", 3.0)
		_koy(t, PS.ad("damat", "yaya_esnaf_1"), Vector2(0.6, 2.0), 0.0, PI, "konus", 4.0)
	# halay halkası
	if faz == 1:
		var adet: int = 6 + rng.randi() % 4
		for i in range(adet):
			var a: float = TAU * float(i) / float(adet)
			var e: Dictionary = _koy(t, String(MISAFIR[rng.randi() % MISAFIR.size()]), MERKEZ, 0.0, 0.0, "selam" if i == 0 else "halay", float(i) * 0.7)
			if e.is_empty():
				break
			_halay.append({"e": e, "a": a})
		_halay_yerlestir()
		# pistin kenarında oynayan iki kişi
		for j in range(2):
			_koy(t, String(MISAFIR[rng.randi() % MISAFIR.size()]), Vector2(-2.6 + 5.2 * float(j), 9.6), 0.0, PI * 0.15 * (1.0 - 2.0 * float(j)), "oyna", 9.0 + float(j))
	# masalarda oturanlar
	var doluluk: float = [0.45, 0.3, 0.2][faz]
	for mi in range(MASALAR.size()):
		for k in range(6):
			if rng.randf() < doluluk:
				_otur(t, String(MISAFIR[rng.randi() % MISAFIR.size()]), MASALAR[mi], k)


func _halay_yerlestir() -> void:
	for h in _halay:
		var e: Dictionary = h["e"]
		var a: float = float(h["a"]) + _aci0
		var p: Vector2 = MERKEZ + Vector2(cos(a), sin(a)) * YARICAP
		var ic: Vector2 = MERKEZ - p
		var yaw: float = atan2(-ic.x, -ic.y) + 0.35                    # merkeze dönük, hafif hareket yönüne
		var n: Node3D = e["n"]
		if is_instance_valid(n):
			n.transform = Transform3D(Basis(Vector3.UP, yaw), Vector3(p.x, 0.015, p.y))
		e["p"] = p


func adim(_t, delta: float, _lp: Vector2) -> void:
	if _halay.is_empty():
		return
	_aci0 -= delta * 0.07                                            # halay sağa doğru, ağır ağır
	_halay_yerlestir()


# ---------- etkileşim ----------
func _yakin_masa(lp: Vector2) -> int:
	for i in range(MASALAR.size()):
		if lp.distance_to(MASALAR[i]) < 1.7:
			return i
	return -1


func hud(_t, lp: Vector2) -> Dictionary:
	if lp.distance_to(TAKI_P) < 1.1:
		return {"prompt": "Takı masası", "prompt_sub": "E: takı tak · tebrik et", "prompt_key": "E"}
	if lp.distance_to(ORK_P) < 1.4:
		return {"prompt": "Orkestra", "prompt_sub": "E: istek parça · ses denetimi", "prompt_key": "E"}
	if _yakin_masa(lp) >= 0:
		return {"prompt": "Misafir masası", "prompt_sub": "E: düğün yemeği", "prompt_key": "E"}
	if lp.distance_to(MERKEZ) < YARICAP + 0.9:
		return {"prompt": "Dans pisti", "prompt_sub": "E: halaya katıl" if not _halay.is_empty() else "E: pistte biraz oyna", "prompt_key": "E"}
	return {}


func key_e(t, lp: Vector2) -> bool:
	var m = t._wd.main
	if lp.distance_to(TAKI_P) < 1.1:
		var tops: Array = [
			{"t": "Çeyrek altın tak — 2.400 ₺", "cb": _taki.bind(t, 2400)},
			{"t": "İğneyle banknot tak — 200 ₺", "cb": _taki.bind(t, 200)},
			{"t": "Sadece tebrik et", "cb": _taki.bind(t, 0)}]
		var cep: int = int(Game.flags.get("cep_ceyrek", 0))
		if cep > 0:
			tops.insert(0, {"t": "Cebindeki çeyreği tak (kuyumcudan, %d adet)" % cep, "cb": _cep_taki.bind(t)})     # v224
		m.menu.open("Takı töreni — %s · Cüzdan: %s ₺" % [_isim, Game.fmt(Game.money)], tops)
		return true
	if lp.distance_to(ORK_P) < 1.4:
		var ops: Array = [{"t": "İstek parça: halay havası", "cb": _istek.bind(t)}]
		var dk: String = "dugun_ses_%d_%d" % [int(t._v.get("id", 0)), Game.day]
		if Game.hour() >= 23.0 or Game.hour() < 6.0:
			if not Game.flags.has(dk):
				ops.append({"t": "Denetim: 23.00 sonrası ses seviyesi (zabıta)", "cb": _ses_denetim.bind(t, dk)})
		m.menu.open("Orkestra", ops)
		return true
	if _yakin_masa(lp) >= 0:
		var yk: String = "dugun_yemek_%d" % Game.day
		if Game.flags.has(yk):
			Game.toast.emit("Bir tabak daha uzattılar: \"Ye ye, zayıflamışsın.\" Nezaketen bir kaşık aldın; bugün yeterince pilav yedin.")
			return true
		Game.flags[yk] = true
		Game.energy = mini(100, Game.energy + 8)
		Game.advance_minutes(15)
		Game.stats_changed.emit()
		var l: Array = ["Et-pilav, cacık, yanında revani. Masadaki teyze tabağına bir kepçe daha koydu: \"Üniforma acıkır.\" (+8 enerji)",
			"Düğün pilavı: tereyağlı, nohutlu, tam kıvamında. Karşındaki amca sana gelinin kimin nesi olduğunu üç kez anlattı. (+8 enerji)"]
		Game.toast.emit(String(l[t._rng.randi() % l.size()]))
		return true
	if lp.distance_to(MERKEZ) < YARICAP + 0.9:
		_halaya(t)
		return true
	return false


# v224: kuyumcudan alınmış kutulu çeyrek (Game.flags "cep_ceyrek"); para düşmez.
func _cep_taki(t) -> void:
	var cep: int = int(Game.flags.get("cep_ceyrek", 0))
	if cep <= 0:
		return
	Game.flags["cep_ceyrek"] = cep - 1
	var tk: String = "dugun_taki_%d_%d" % [int(t._v.get("id", 0)), Game.day]
	Game.advance_minutes(4)
	if not Game.flags.has(tk):
		Game.flags[tk] = true
		Game.vicdan += 1
		Game.esnaf += 1
	Game.stats_changed.emit()
	Game.toast.emit("Kırmızı kadife kutuyu açtın, fiyonklu çeyreği gelinin kurdelesine iğneledin. Anons: \"Zabıta ekibimizden, kutusuyla bir çeyrek!\" Gelinin annesi kutuyu ayrıca beğendi. (Vicdan +1, Esnaf +1)")


func _taki(t, tutar: int) -> void:
	var tk: String = "dugun_taki_%d_%d" % [int(t._v.get("id", 0)), Game.day]
	if tutar == 0:
		Game.advance_minutes(3)
		Game.toast.emit("Gelini ve damadı tebrik ettin: \"Bir yastıkta kocayın.\" Damadın annesi takı listesine bir çizgi çekti; boş kalmasın diye \"zabıta — tebrik\" yazdı.")
		return
	if Game.money < tutar:
		Game.toast.emit("Cüzdan %s ₺. Takı masasının önünde cebini yokladın; gelinin annesi anlayışla gülümsedi, sen anlayışsızca kızardın." % Game.fmt(Game.money))
		return
	Game.money -= tutar
	Game.stat("harcama", tutar)
	Game.advance_minutes(4)
	if not Game.flags.has(tk):
		Game.flags[tk] = true
		Game.vicdan += 1
		Game.esnaf += 1
	Game.stats_changed.emit()
	if tutar >= 2400:
		Game.toast.emit("Mikrofondan anons: \"Zabıta ekibimizden bir çeyrek altın!\" Salon alkışladı, orkestra bir tuş vurdu. Gelinin babası elini sıktı. (Vicdan +1, Esnaf +1)")
	else:
		Game.toast.emit("Damadın yakasına iki yüzlüğü iğneyle tutturdun; iğne parmağına battı, gülümsemeye devam ettin. Anons: \"Bir iki yüz de zabıtadan!\" (Vicdan +1, Esnaf +1)")


func _istek(t) -> void:
	Game.advance_minutes(5)
	var l: Array = ["Orgcu başını salladı: \"Abi bu akşam dördüncü kez çalıyoruz ama senin için beşinci.\" Halay hızlandı.",
		"İsteğini kâğıda yazıp verdin. Sazcı kâğıda bakmadan çalmaya başladı; zaten o parçaydı.",
		"\"Zabıta abimizin isteği geliyor!\" Halaybaşı mendili sana doğru salladı. Kaçış yok."]
	Game.toast.emit(String(l[t._rng.randi() % l.size()]))
	_aci0 += 0.6


func _ses_denetim(t, dk: String) -> void:
	Game.flags[dk] = true
	Game.stat("denetim")
	Game.advance_minutes(8)
	if t._rng.randf() < 0.55:
		Game.toast.emit("Ses ölçer 78 desibel gösterdi, sınırın altında. Orgcu: \"Gece yarısından sonra yalnız slow çalıyoruz abi.\" Slow da halaya döndü.")
	else:
		Game.stat("ceza")
		Game.amir += 1
		Game.stats_changed.emit()
		Game.toast.emit("Ses ölçer 96 desibel: komşu apartmandan üç şikâyet var. Salon müdürüne tutanak tuttun; orkestra sesi kıstı, halay kesilmedi. Damadın babası seni de halaya çekmeye çalıştı. (Amir +1)")


func _halaya(t) -> void:
	Game.advance_minutes(12)
	Game.energy = maxi(0, Game.energy - 4)
	var hk: String = "dugun_halay_%d" % Game.day
	var ek: String = ""
	if not Game.flags.has(hk):
		Game.flags[hk] = true
		Game.esnaf += 1
		ek = " (Esnaf +1)"
	Game.stats_changed.emit()
	if _halay.is_empty():
		Game.toast.emit("Pistte biraz oynadın; teyzeler alkış tuttu, çocuklar taklit etti. Üniformalı oynamak da bir hizmet.%s" % ek)
		return
	var l: Array = ["Halaya girdin: sağındaki amcanın serçe parmağı demir gibi. Üç adım ileri, bir vuruş... Halaybaşı mendili sana verdi; bir tur başı çektin.",
		"Halay seni içine aldı, on iki dakika sonra bıraktı. Damadın dayısı \"Bu zabıta bizden!\" diye bağırdı.",
		"Ayak uyduramadın, ikinci turda uydurdun, üçüncüde halaybaşıyla göz göze geldin: onaylandın."]
	Game.toast.emit(String(l[t._rng.randi() % l.size()]) + ek)
	_aci0 += 0.9


func laf() -> Array:
	return LAF


func sohbet() -> Array:
	return SOHBET


func giris(ad: String) -> String:
	match _faz():
		0:
			return "%s: misafirler geliyor. Kapıda gelinin dayısı herkesin elini sıkıyor, senin de. \"Hoş geldin evladım, kimin tarafındansın?\"" % ad
		1:
			return "%s: içerisi halay! Davul yok ama org davul sesi veriyor; pist dolu, masalar boş, garsonlar pilav taşıyor." % ad
	return "%s: düğün dağılıyor. Gelin-damat kapıda uğurluyor, çocuklar balonları patlatıyor, garsonlar sandalyeleri topluyor." % ad


func cikis() -> String:
	return "Düğün salonundan çıktın. Arkandan org bir \"Hadi bakalım!\" daha bağırdı; kulağın biraz çınlıyor."


func kapali(_t, v: Dictionary) -> bool:
	var gun: int = Game.weekday()
	if gun < 4:
		Game.toast.emit("%s: bu akşam düğün yok. Camda \"Kına · Nişan · Düğün — Hafta sonu rezervasyon için arayınız\" afişi; içeride biri sandalyelere kılıf geçiriyor." % String(v.get("n", "Düğün salonu")))
	else:
		Game.toast.emit("%s: düğün akşam 18.00'de başlıyor. Kapıda çiçekçi kamyoneti, içeriden ses provası: \"Bir, iki... bir, iki...\"" % String(v.get("n", "Düğün salonu")))
	return true


func kapali_hud(_v: Dictionary) -> String:
	return ""


# ---------- sokak: kapı üstünde ışıklı "DÜĞÜN SALONU" levhası ----------
func dis(t, st: SurfaceTool, gl: SurfaceTool, v: Dictionary, a: Vector2, f: Vector2, r: Vector2) -> Array:
	var c: Vector2 = a + f * 2.9
	var y0: float = float(t.zemin_y(c.x, c.y))
	var p0: Vector2 = c - r * 1.8 - f * 0.12
	var p1: Vector2 = c + r * 1.8 - f * 0.02
	t._b(st, minf(p0.x, p1.x), y0 + 3.0, minf(p0.y, p1.y), maxf(p0.x, p1.x), y0 + 3.7, maxf(p0.y, p1.y), Color(0.35, 0.06, 0.15))
	var g0: Vector2 = c - r * 1.85 - f * 0.14
	var g1: Vector2 = c + r * 1.85 - f * 0.12
	t._b(gl, minf(g0.x, g1.x), y0 + 2.96, minf(g0.y, g1.y), maxf(g0.x, g1.x), y0 + 3.0, maxf(g0.y, g1.y), Color(1.0, 0.75, 0.85))
	var lb: Label3D = Label3D.new()
	lb.text = String(v.get("n", "DÜĞÜN SALONU")).to_upper()
	lb.font = preload("res://fonts/Inter-Bold.otf")
	lb.font_size = 64
	lb.pixel_size = 0.004
	lb.outline_size = 0
	lb.shaded = false
	lb.modulate = Color(1.0, 0.88, 0.6)
	var cc: Vector2 = c - f * 0.15
	lb.position = Vector3(cc.x, y0 + 3.35, cc.y)
	lb.rotation.y = atan2(-f.x, -f.y)
	lb.double_sided = false
	lb.visibility_range_end = 90.0
	t._dis_root.add_child(lb)
	return []
