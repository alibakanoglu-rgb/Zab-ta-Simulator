extends Node3D
# v216 D6: Mahalle ve şehirli yürüyüşçüler (açık dünya, görev değil).
#  Oyuncu dışarıdayken 35-75 sn'de bir, 20-50 m ötede bir cephe boyunca kaldırımdan yürüyen bir "mahalle tipi" doğar
#  (aynı anda en çok 2, aynı tipten bir tane). Saat ve güne göre:
#   * kosucu      06.30-09.30 / 18.00-21.30 (hafta sonu 08-11): şortlu/taytlı koşucu, "kos" kipi, nefes nefese "Sağdan abi!".
#   * bebek       10.00-12.30 / 15.00-18.30: bebek arabası iten anne ya da baba; ara ara durup arabayı sallar.
#   * kopek       07.00-10.00 / 18.30-23.00: tasmalı köpek gezdiren genç; köpek ağaç dibinde koklar, bazen "işini görür"
#                 → E ile "Kakasını topla" (Vicdan +1). Toplanmayan kaka 90 sn kaldırımda kalır.
#   * cift        09.00-12.00 / 16.00-19.00: kol kola yaşlı çift, ağır adım, birbirine laf eder.
#   * beyaz_yaka  hafta içi 07.30-09.45 / 12.00-13.30 / 17.30-19.45: laptop çantası + "Kahve Âlemi" bardağı, telefonla toplantı.
#   * fotografci  09.30-18.00: durup sehpa kurar, sokağı çeker; önüne girersen "Abi kadrajdasın!"; gece flaş patlar.
#  Her birinin yanında E: tipe göre 2-3 seçenek (sev, sohbet, fotoğraf çektir, kaldırımı açtır...).
# v297 D10b kalan "Pazar sabahı sahil yürüyüşü": hafta sonu 08.00-12.30 (Pazar en yoğun) oyuncu rıhtımın 45 m yakınındaysa
#  mahalle tipleri rıhtımda, suya 2 m mesafede kıyı boyunca yürür: koşucular, köpekliler, kol kola yaşlı çiftler, bebek
#  arabalılar, fotoğrafçılar. Aynı anda 5'e kadar (aynı tipten 2), 10-22 sn'de bir yenisi; saat dışı tipler de (bebek
#  arabası sabah 8'de) sahilde çıkar. Sahile ilk gelişte kısa not. KAPATMA: SAHIL_ON = false.
# KAPATMA: ENABLED = false.

const ENABLED: bool = true
const PX: float = 8.0
const KR = preload("res://world3d/karakter3d.gd")
const TR3 = preload("res://world3d/terrain3d.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const T_STREET: int = 1
const T_BUILD: int = 3
const T_ROAD: int = 5
const NB: Array = [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]
const WALK_Y: float = 0.15
const EN_COK: int = 2
const SAHIL_ON: bool = true                 # v297
const T_WATER: int = 0
const T_QUAY: int = 8
const EN_COK_SAHIL: int = 5
const SAHIL_TIP: Array = ["kosucu", "kosucu", "kopek", "kopek", "cift", "bebek", "fotografci"]
const SAHIL_NOT: Array = [
	"Hafta sonu sabahı sahil: koşucular, köpekler, simit-çay elinde yürüyenler. Herkes \"bu hafta spora başlıyorum\"un ilk günündeymiş gibi.",
	"Sahilde Pazar kalabalığı: bir yanda koşu saatini kontrol eden, öbür yanda çekirdek çitleyen. İkisi de aynı bankta mola veriyor.",
]

const TIP: Dictionary = {
	"kosucu": {"ad": "Koşucu", "hiz": 2.9, "kip": "kos", "model": ["kosucu", "kosucu_kadin"], "renk": Color(0.7, 1.0, 0.75),
		"ses": ["Sağdan abi, sağdan!", "Sekiz kilometre... (nefes)... daha var...", "Pardon! Tempo bozulmasın!", "Saatim 'Harika!' diyor, bacağım demiyor."]},
	"bebek": {"ad": "Bebek arabalı", "hiz": 0.8, "kip": "it", "model": ["bebek_anne", "bebek_baba"], "renk": Color(1.0, 0.85, 0.95),
		"ses": ["Şşşt, uyudu uyudu...", "Bu kaldırıma araba sığmıyor ki!", "Ayy, emziği düşürdü yine.", "Rampa yok, basamak var; kim yaptı bunu?"]},
	"kopek": {"ad": "Köpek gezdiren", "hiz": 1.0, "kip": "yuru", "model": ["kopekli_genc"], "renk": Color(0.85, 0.95, 1.0),
		"ses": ["%s, gel! %s bırak onu!", "Isırmaz abi, sadece sever.", "%s, kediye bakma! Bakma dedim!", "Yavaş oğlum, kolumu kopardın!"]},
	"cift": {"ad": "Yaşlı çift", "hiz": 0.62, "kip": "yuru", "model": ["yaya_amca_1", "yaya_amca_2"], "renk": Color(1.0, 0.92, 0.7),
		"ses": ["Ben sana demedim mi Hayri, şemsiye al diye?", "Bu sokakta eskiden bostan vardı.", "Yavaş yürü hanım, yarış mı var?", "Kızın aradı mı? Aramadı. Ben aradım."]},
	"beyaz_yaka": {"ad": "Beyaz yakalı", "hiz": 1.45, "kip": "tel", "model": ["beyaz_yaka", "beyaz_yaka_kadin"], "renk": Color(0.8, 0.9, 1.0),
		"ses": ["Toplantıyı onbire çekelim, ben metrodayım.", "Sunumu Cuma'ya yetiştiririz, yetiştiririz...", "Kahve Âlemi'nde sıra vardı, geç kalıyorum.", "Mail attım, görmediniz mi? CC'deydiniz.", "Öğle arası kırk beş dakika, lahmacun otuz; hesap tutmuyor."]},
	"fotografci": {"ad": "Fotoğrafçı", "hiz": 0.9, "kip": "yuru", "model": ["fotografci"], "renk": Color(1.0, 1.0, 0.85),
		"ses": ["Şu cumbaya bak, ışık tam!", "Bir saniye... bir saniye... tamam.", "Bu kabloları kim çekti ya, kadraj gitti.", "Altın saat bu, kaçmaz!"]},
}
const KOPEK_AD: Array = ["Paşa", "Fıstık", "Karabaş", "Lokum", "Zeytin", "Bulut", "Tarçın"]
const KOPEK_RENK: Array = [Color(0.85, 0.64, 0.34), Color(0.12, 0.11, 0.1), Color(0.88, 0.82, 0.7), Color(0.5, 0.33, 0.2), Color(0.95, 0.94, 0.9)]
const ARABA_RENK: Array = [Color(0.16, 0.2, 0.36), Color(0.45, 0.46, 0.48), Color(0.5, 0.14, 0.2), Color(0.85, 0.8, 0.68), Color(0.3, 0.45, 0.4)]

var w = null
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _bekle: float = 25.0
var _ler: Array = []                 # varlıklar (sözlük)
var _kaka: Array = []                # {n: Node3D, t: kalan sn}
var _an: float = 0.0
var _soz: Label3D = null
var _soz_t: float = 0.0
var _mat_cache: Dictionary = {}
var _aktif: Dictionary = {}          # E ile konuşulan varlık
var _sahil_yakin: bool = false        # v297 son denetimde rıhtım yakın mıydı
var _sahil_not_gun: int = -1


func setup(wd) -> void:
	w = wd
	if not ENABLED:
		set_process(false)
		return
	_rng.randomize()


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.get("inside"))


func _sahil_saat() -> bool:
	var h: float = Game.hour()
	return SAHIL_ON and Game.weekday() >= 5 and h >= 8.0 and h < 12.5 and not _yagmur()


func _yagmur() -> bool:
	return w.main.get("weather") != null and bool(w.main.weather.raining)


func _saat_uygun(tip: String) -> bool:
	var h: float = Game.hour()
	var hs: bool = Game.weekday() >= 5
	if _sahil_saat() and SAHIL_TIP.has(tip) and _sahil_yakin:
		return true
	match tip:
		"kosucu":
			return (h >= 6.5 and h < 9.5) or (h >= 18.0 and h < 21.5) or (hs and h >= 8.0 and h < 11.0)
		"bebek":
			return (h >= 10.0 and h < 12.5) or (h >= 15.0 and h < 18.5)
		"kopek":
			return (h >= 7.0 and h < 10.0) or (h >= 18.5 and h < 23.0)
		"cift":
			return (h >= 9.0 and h < 12.0) or (h >= 16.0 and h < 19.0)
		"beyaz_yaka":
			return not hs and ((h >= 7.5 and h < 9.75) or (h >= 12.0 and h < 13.5) or (h >= 17.5 and h < 19.75))
		"fotografci":
			return h >= 9.5 and h < 18.0
	return false


func _process(delta: float) -> void:
	if w == null or w.main == null or w.city == null or Game.paused:
		return
	_an += delta
	if _soz != null:
		_soz_t -= delta
		_soz.visible = _soz_t > 0.0
	_kaka_adim(delta)
	var i: int = _ler.size() - 1
	while i >= 0:
		var e: Dictionary = _ler[i]
		if not _adim(e, delta):
			_kaldir(e)
			_ler.remove_at(i)
		i -= 1
	_bekle -= delta
	if _bekle > 0.0:
		return
	_bekle = _rng.randf_range(35.0, 75.0)
	if _icerde() or bool(w.main.car.driving):
		return
	# v297 hafta sonu sabahı sahil
	var sahil_hat: Dictionary = {}
	_sahil_yakin = false
	if _sahil_saat():
		sahil_hat = _hat_bul_sahil(w.main.player.position / PX, 12.0, 45.0)
		_sahil_yakin = not sahil_hat.is_empty()
	if _sahil_yakin:
		_bekle = _rng.randf_range(10.0, 22.0)
		if _sahil_not_gun != Game.day:
			_sahil_not_gun = Game.day
			Game.toast.emit(String(SAHIL_NOT[_rng.randi() % SAHIL_NOT.size()]))
		var sahildeki: int = 0
		var say: Dictionary = {}
		for e3 in _ler:
			if bool((e3 as Dictionary).get("sahil", false)):
				sahildeki += 1
			var t3: String = String((e3 as Dictionary)["tip"])
			say[t3] = int(say.get(t3, 0)) + 1
		if sahildeki < EN_COK_SAHIL:
			var ad2: Array = []
			for t4 in SAHIL_TIP:
				if int(say.get(String(t4), 0)) < 2:
					ad2.append(String(t4))
			if not ad2.is_empty():
				var once: int = _ler.size()
				_kur(String(ad2[_rng.randi() % ad2.size()]), sahil_hat)
				if _ler.size() > once:
					(_ler[_ler.size() - 1] as Dictionary)["sahil"] = true
			return
	if _ler.size() >= EN_COK:
		return
	var adaylar: Array = []
	for tip in TIP.keys():
		if not _saat_uygun(String(tip)):
			continue
		var var_mi: bool = false
		for e2 in _ler:
			if String((e2 as Dictionary)["tip"]) == String(tip):
				var_mi = true
		if not var_mi:
			adaylar.append(String(tip))
	if adaylar.is_empty():
		return
	var hat: Dictionary = _hat_bul(w.main.player.position / PX, 20.0, 50.0)
	if hat.is_empty():
		_bekle = 15.0
		return
	_kur(String(adaylar[_rng.randi() % adaylar.size()]), hat)


# Kaldırım hattı (postaci3d.gd ile aynı yöntem): binaya bakan düz cephe boyunca, cepheye 0.9 m.
func _hat_bul(pm: Vector2, r0: float, r1: float) -> Dictionary:
	var c = w.city
	for _i in range(40):
		var aci: float = _rng.randf() * TAU
		var r: float = _rng.randf_range(r0, r1)
		var q: Vector2 = pm + Vector2(cos(aci), sin(aci)) * r
		var tx: int = int(floor(q.x / 6.0))
		var ty: int = int(floor(q.y / 6.0))
		var t: int = int(c.t_at(tx, ty))
		if t != T_ROAD and t != T_STREET:
			continue
		var s0: int = _rng.randi() % 4
		for k in range(4):
			var s: int = (s0 + k) % 4
			var nv: Vector2i = NB[s]
			if int(c.t_at(tx + nv.x, ty + nv.y)) != T_BUILD:
				continue
			var yan: Vector2i = Vector2i(-nv.y, nv.x)
			var lo: int = 0
			var hi: int = 0
			while lo > -8 and int(c.t_at(tx + yan.x * (lo - 1), ty + yan.y * (lo - 1))) == t and int(c.t_at(tx + yan.x * (lo - 1) + nv.x, ty + yan.y * (lo - 1) + nv.y)) == T_BUILD:
				lo -= 1
			while hi < 8 and int(c.t_at(tx + yan.x * (hi + 1), ty + yan.y * (hi + 1))) == t and int(c.t_at(tx + yan.x * (hi + 1) + nv.x, ty + yan.y * (hi + 1) + nv.y)) == T_BUILD:
				hi += 1
			if hi - lo < 2:
				continue
			var n: Vector2 = Vector2(nv)
			var al: Vector2 = Vector2(yan)
			var c0: Vector2 = Vector2(float(tx) * 6.0 + 3.0, float(ty) * 6.0 + 3.0) + n * 1.95
			var a: Vector2 = c0 + al * (float(lo) * 6.0 - 2.0)
			var b: Vector2 = c0 + al * (float(hi) * 6.0 + 2.0)
			if _rng.randf() < 0.5:
				var tmp: Vector2 = a
				a = b
				b = tmp
			return {"a": a, "b": b, "n": n}
	return {}


# v297 rıhtım hattı: suya bakan rıhtım karoları boyunca, su kenarından 2 m içeride (n = suya doğru).
func _hat_bul_sahil(pm: Vector2, r0: float, r1: float) -> Dictionary:
	var c = w.city
	for _i in range(36):
		var aci: float = _rng.randf() * TAU
		var r: float = _rng.randf_range(r0, r1)
		var q: Vector2 = pm + Vector2(cos(aci), sin(aci)) * r
		var tx: int = int(floor(q.x / 6.0))
		var ty: int = int(floor(q.y / 6.0))
		if int(c.t_at(tx, ty)) != T_QUAY:
			continue
		for s in range(4):
			var nv: Vector2i = NB[s]
			if int(c.t_at(tx + nv.x, ty + nv.y)) != T_WATER:
				continue
			var yan: Vector2i = Vector2i(-nv.y, nv.x)
			var lo: int = 0
			var hi: int = 0
			while lo > -12 and int(c.t_at(tx + yan.x * (lo - 1), ty + yan.y * (lo - 1))) == T_QUAY and int(c.t_at(tx + yan.x * (lo - 1) + nv.x, ty + yan.y * (lo - 1) + nv.y)) == T_WATER:
				lo -= 1
			while hi < 12 and int(c.t_at(tx + yan.x * (hi + 1), ty + yan.y * (hi + 1))) == T_QUAY and int(c.t_at(tx + yan.x * (hi + 1) + nv.x, ty + yan.y * (hi + 1) + nv.y)) == T_WATER:
				hi += 1
			if hi - lo < 3:
				continue
			var n: Vector2 = Vector2(nv)
			var al: Vector2 = Vector2(yan)
			var c0: Vector2 = Vector2(float(tx) * 6.0 + 3.0, float(ty) * 6.0 + 3.0) + n * (1.0 - 0.6 * _rng.randf())
			var a: Vector2 = c0 + al * (float(lo) * 6.0 - 2.0)
			var b: Vector2 = c0 + al * (float(hi) * 6.0 + 2.0)
			if _rng.randf() < 0.5:
				var tmp: Vector2 = a
				a = b
				b = tmp
			return {"a": a, "b": b, "n": n}
	return {}


func _zemin(p: Vector2) -> float:
	return TR3.at(p.x, p.y) + WALK_Y


func _mat(c: Color, em: float = 0.0) -> StandardMaterial3D:
	var key: String = c.to_html() + str(em)
	if _mat_cache.has(key):
		return _mat_cache[key]
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.8
	if em > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = em
	_mat_cache[key] = m
	return m


func _kutu(ust: Node3D, boy: Vector3, poz: Vector3, c: Color, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = boy
	mi.mesh = bm
	mi.material_override = _mat(c)
	mi.position = poz
	mi.rotation = rot
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 60.0
	ust.add_child(mi)
	return mi


func _teker(ust: Node3D, poz: Vector3, r: float) -> void:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = 0.04
	cm.radial_segments = 10
	mi.mesh = cm
	mi.material_override = _mat(Color(0.08, 0.08, 0.08))
	mi.position = poz
	mi.rotation = Vector3(0.0, 0.0, PI * 0.5)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 60.0
	ust.add_child(mi)


func _model(ad: String) -> Dictionary:
	var nd: Node3D = KR.yukle(ad)
	if nd == null:
		return {}
	add_child(nd)
	var d: Dictionary = KR.hazirla(nd)
	if d.get("sk") == null:
		nd.queue_free()
		return {}
	return d


func _kur(tip: String, hat: Dictionary) -> void:
	var tt: Dictionary = TIP[tip]
	var ml: Array = tt["model"]
	var d: Dictionary = _model(String(ml[_rng.randi() % ml.size()]))
	if d.is_empty():
		return
	var kok: Node3D = d["n"]
	var e: Dictionary = {"tip": tip, "kok": kok, "d": d, "a": hat["a"], "b": hat["b"], "n": hat["n"], "s": 0.0, "hal": "yuru",
		"dur_t": 0.0, "ses_t": _rng.randf_range(1.5, 4.0), "sonraki": _rng.randf_range(6.0, 12.0), "hat_n": 0,
		"sd": _rng.randf() * 10.0, "ek": {}, "prop": null, "ad": "", "kaka": false, "tel_t": _rng.randf_range(4.0, 9.0), "tel": true}
	match tip:
		"bebek":
			e["prop"] = _bebek_arabasi(kok)
		"kopek":
			e["ad"] = String(KOPEK_AD[_rng.randi() % KOPEK_AD.size()])
			e["prop"] = _kopek(kok)
		"cift":
			var d2: Dictionary = _model("yaya_teyze_%d" % (1 + _rng.randi() % 3))
			if not d2.is_empty():
				var k2: Node3D = d2["n"]
				remove_child(k2)
				kok.add_child(k2)
				k2.position = Vector3(0.48, 0.0, 0.05)
				e["ek"] = d2
		"fotografci":
			e["prop"] = _sehpa(kok)
			(e["prop"] as Node3D).visible = false
	_ler.append(e)
	_yerles(e, hat["a"], Vector2(hat["b"]) - Vector2(hat["a"]))


# ---------- aksesuar düğümleri (kök modele bağlı; model ileri yönü −Z) ----------
func _bebek_arabasi(kok: Node3D) -> Node3D:
	var r: Node3D = Node3D.new()
	kok.add_child(r)
	r.position = Vector3(0.0, 0.0, -0.78)
	var c: Color = ARABA_RENK[_rng.randi() % ARABA_RENK.size()]
	_kutu(r, Vector3(0.44, 0.3, 0.72), Vector3(0.0, 0.58, 0.0), c)                         # sepet
	_kutu(r, Vector3(0.4, 0.04, 0.66), Vector3(0.0, 0.745, 0.0), Color(0.95, 0.93, 0.88))  # battaniye
	_kutu(r, Vector3(0.44, 0.34, 0.3), Vector3(0.0, 0.86, 0.24), c.darkened(0.15), Vector3(-0.35, 0.0, 0.0))   # tente
	var bas: MeshInstance3D = MeshInstance3D.new()                                          # bebeğin başı (bereli)
	var sm: SphereMesh = SphereMesh.new()
	sm.radius = 0.07
	sm.height = 0.13
	bas.mesh = sm
	bas.material_override = _mat(Color(0.95, 0.78, 0.68))
	bas.position = Vector3(0.0, 0.78, 0.12)
	r.add_child(bas)
	_kutu(r, Vector3(0.15, 0.05, 0.15), Vector3(0.0, 0.84, 0.13), Color(0.55, 0.75, 0.95))
	for sx in [-1.0, 1.0]:
		_kutu(r, Vector3(0.025, 0.42, 0.025), Vector3(0.2 * sx, 0.3, -0.25), Color(0.75, 0.75, 0.78), Vector3(-0.3, 0.0, 0.0))
		_kutu(r, Vector3(0.025, 0.42, 0.025), Vector3(0.2 * sx, 0.3, 0.25), Color(0.75, 0.75, 0.78), Vector3(0.3, 0.0, 0.0))
		_kutu(r, Vector3(0.025, 0.5, 0.025), Vector3(0.2 * sx, 0.9, 0.48), Color(0.2, 0.2, 0.22), Vector3(-0.75, 0.0, 0.0))   # itme kolu
		_teker(r, Vector3(0.22 * sx, 0.1, -0.33), 0.1)
		_teker(r, Vector3(0.22 * sx, 0.12, 0.33), 0.12)
	_kutu(r, Vector3(0.46, 0.035, 0.035), Vector3(0.0, 1.07, 0.66), Color(0.1, 0.1, 0.1))   # tutamak
	return r


func _kopek(kok: Node3D) -> Node3D:
	var r: Node3D = Node3D.new()
	kok.add_child(r)
	r.position = Vector3(0.55, 0.0, -1.35)
	var c: Color = KOPEK_RENK[_rng.randi() % KOPEK_RENK.size()]
	var govde: Node3D = Node3D.new()
	govde.name = "govde"
	r.add_child(govde)
	_kutu(govde, Vector3(0.2, 0.2, 0.52), Vector3(0.0, 0.42, 0.0), c)
	var bas: Node3D = Node3D.new()
	bas.name = "bas"
	bas.position = Vector3(0.0, 0.52, -0.28)
	govde.add_child(bas)
	_kutu(bas, Vector3(0.17, 0.17, 0.18), Vector3(0.0, 0.03, -0.04), c)
	_kutu(bas, Vector3(0.1, 0.09, 0.12), Vector3(0.0, -0.02, -0.17), c.darkened(0.1))
	_kutu(bas, Vector3(0.04, 0.035, 0.03), Vector3(0.0, 0.01, -0.235), Color(0.05, 0.05, 0.05))
	for sx in [-1.0, 1.0]:
		_kutu(bas, Vector3(0.05, 0.1, 0.04), Vector3(0.07 * sx, 0.1, 0.0), c.darkened(0.25), Vector3(0.0, 0.0, 0.3 * sx))
	_kutu(govde, Vector3(0.19, 0.05, 0.05), Vector3(0.0, 0.5, -0.22), Color(0.8, 0.1, 0.12))   # tasma
	var kuyruk: Node3D = Node3D.new()
	kuyruk.name = "kuyruk"
	kuyruk.position = Vector3(0.0, 0.5, 0.26)
	govde.add_child(kuyruk)
	_kutu(kuyruk, Vector3(0.04, 0.04, 0.22), Vector3(0.0, 0.05, 0.1), c, Vector3(0.5, 0.0, 0.0))
	var bacak: Array = []
	for z in [-0.18, 0.18]:
		for sx in [-1.0, 1.0]:
			var p: Node3D = Node3D.new()
			p.position = Vector3(0.07 * sx, 0.34, z)
			govde.add_child(p)
			_kutu(p, Vector3(0.06, 0.34, 0.06), Vector3(0.0, -0.17, 0.0), c.darkened(0.08))
			bacak.append(p)
	r.set_meta("bacak", bacak)
	# tasma ipi: sağ elden (≈0.24, 0.82, −0.1) köpeğin boynuna
	var el: Vector3 = Vector3(0.24, 0.82, -0.12)
	var boyun: Vector3 = r.position + Vector3(0.0, 0.5, -0.22)
	var ip: MeshInstance3D = _kutu(kok, Vector3(0.012, 0.012, el.distance_to(boyun)), (el + boyun) * 0.5, Color(0.8, 0.1, 0.12))
	ip.transform = Transform3D(Basis.looking_at(boyun - el, Vector3.UP), (el + boyun) * 0.5)
	return r


func _sehpa(kok: Node3D) -> Node3D:
	var r: Node3D = Node3D.new()
	kok.add_child(r)
	r.position = Vector3(0.05, 0.0, -0.62)
	for k in range(3):
		var a: float = TAU * float(k) / 3.0
		_kutu(r, Vector3(0.02, 1.4, 0.02), Vector3(sin(a) * 0.17, 0.68, cos(a) * 0.17), Color(0.12, 0.12, 0.13), Vector3(cos(a) * 0.14, 0.0, -sin(a) * 0.14))
	_kutu(r, Vector3(0.14, 0.1, 0.08), Vector3(0.0, 1.43, 0.0), Color(0.08, 0.08, 0.09))
	_kutu(r, Vector3(0.07, 0.07, 0.1), Vector3(0.0, 1.43, -0.08), Color(0.05, 0.05, 0.06))
	var flas: MeshInstance3D = _kutu(r, Vector3(0.06, 0.04, 0.04), Vector3(0.0, 1.51, -0.02), Color(1.0, 1.0, 0.95))
	flas.material_override = _mat(Color(1.0, 0.98, 0.9), 6.0)
	flas.visible = false
	r.set_meta("flas", flas)
	return r


# ---------- hareket ----------
func _yerles(e: Dictionary, p: Vector2, yon: Vector2) -> void:
	var kok: Node3D = e["kok"]
	kok.position = Vector3(p.x, _zemin(p), p.y)
	if yon.length_squared() > 0.0001:
		kok.rotation.y = atan2(-yon.x, -yon.y)


func _kaldir(e: Dictionary) -> void:
	var kok = e.get("kok")
	if kok != null and is_instance_valid(kok):
		(kok as Node3D).queue_free()
	if is_same(_aktif, e):
		_aktif = {}


func _kopek_anim(e: Dictionary, yuruyor: bool, kokla: bool) -> void:
	var r = e.get("prop")
	if r == null or not is_instance_valid(r):
		return
	var rn: Node3D = r as Node3D
	var t: float = _an * 9.0 + float(e["sd"])
	var bacak: Array = rn.get_meta("bacak", [])
	for i in range(bacak.size()):
		var faz: float = PI if (i == 1 or i == 2) else 0.0
		(bacak[i] as Node3D).rotation.x = sin(t + faz) * 0.55 if yuruyor else 0.0
	var gv: Node3D = rn.get_node_or_null("govde") as Node3D
	if gv != null:
		gv.position.y = absf(sin(t)) * 0.025 if yuruyor else 0.0
		var bas: Node3D = gv.get_node_or_null("bas") as Node3D
		if bas != null:
			bas.rotation.x = -0.6 + sin(_an * 7.0) * 0.08 if kokla else sin(_an * 1.3) * 0.08
			bas.rotation.y = 0.0 if kokla else sin(_an * 0.7 + float(e["sd"])) * 0.3
		var ky: Node3D = gv.get_node_or_null("kuyruk") as Node3D
		if ky != null:
			ky.rotation.y = sin(_an * 14.0) * 0.6


# false dönerse varlık kaldırılır.
func _adim(e: Dictionary, delta: float) -> bool:
	var kok = e.get("kok")
	if kok == null or not is_instance_valid(kok):
		return false
	var kn: Node3D = kok as Node3D
	var tip: String = String(e["tip"])
	var tt: Dictionary = TIP[tip]
	var d: Dictionary = e["d"]
	var ek: Dictionary = e["ek"]
	var pm: Vector2 = w.main.player.position / PX
	var p0: Vector2 = Vector2(kn.position.x, kn.position.z)
	kn.visible = not _icerde()
	var uzak: float = p0.distance_to(pm)
	if uzak > 95.0 or (not _saat_uygun(tip) and uzak > 40.0):
		return false
	var yakin: bool = uzak < 40.0
	var sd: float = float(e["sd"])
	var hal: String = String(e["hal"])
	if hal != "yuru":
		var kip: String = "dur"
		if hal == "konus":
			kip = "konus"
		elif hal == "cek":
			kip = "dur"
		KR.poz(d, kip, _an, sd)
		if not ek.is_empty():
			KR.poz(ek, "dur", _an, sd + 2.0)
		if tip == "kopek":
			_kopek_anim(e, false, hal == "kokla")
		if tip == "fotografci" and hal == "cek":
			_foto_cek(e, delta, pm)
		if tip == "bebek" and hal == "salla":
			var pr = e.get("prop")
			if pr != null and is_instance_valid(pr):
				var prn: Node3D = pr as Node3D
				prn.position.z = -0.78 + sin(_an * 3.2) * 0.1
		e["dur_t"] = float(e["dur_t"]) - delta
		if float(e["dur_t"]) <= 0.0:
			_hal_bitti(e, p0)
		return true
	# yürüyüş
	var kip2: String = String(tt["kip"])
	if tip == "beyaz_yaka":
		e["tel_t"] = float(e["tel_t"]) - delta
		if float(e["tel_t"]) <= 0.0:
			e["tel"] = not bool(e["tel"])
			e["tel_t"] = _rng.randf_range(5.0, 12.0)
		if not bool(e["tel"]):
			kip2 = "yuru"
	var hiz: float = float(tt["hiz"])
	KR.poz(d, kip2, _an * (1.0 if tip != "cift" else 0.62), sd)
	if not ek.is_empty():
		KR.poz(ek, "yuru", _an * 0.62, sd)
	if tip == "kopek":
		_kopek_anim(e, true, false)
	var a: Vector2 = e["a"]
	var b: Vector2 = e["b"]
	var L: float = maxf(a.distance_to(b), 0.01)
	var s: float = float(e["s"]) + hiz * delta
	e["s"] = s
	var p: Vector2 = a.lerp(b, minf(s / L, 1.0))
	_yerles(e, p, b - a)
	var st: float = float(e["ses_t"]) - delta
	e["ses_t"] = st
	if st <= 0.0:
		e["ses_t"] = _rng.randf_range(8.0, 15.0)
		if yakin:
			_balon(_replik(e), kn.position + Vector3(0.0, 2.2, 0.0), tt["renk"])
	# kosucu oyuncuya çok yaklaşınca seslenir
	if tip == "kosucu" and uzak < 3.5 and float(e["ses_t"]) > 3.0 and _soz_t <= 0.0:
		_balon("Sağdan abi, sağdan!", kn.position + Vector3(0.0, 2.2, 0.0), tt["renk"])
	if s >= float(e["sonraki"]) and s < L - 1.5:
		e["sonraki"] = s + _rng.randf_range(9.0, 16.0)
		_dur_baslat(e, p)
		return true
	if s >= L:
		e["hat_n"] = int(e["hat_n"]) + 1
		if int(e["hat_n"]) >= 3:
			return false
		var hat: Dictionary = _hat_bul_sahil(p, 4.0, 14.0) if bool(e.get("sahil", false)) else _hat_bul(p, 4.0, 14.0)
		if hat.is_empty():
			return false
		var ha: Vector2 = hat["a"]
		var hb: Vector2 = hat["b"]
		if hb.distance_to(p) < ha.distance_to(p):
			var tmp: Vector2 = ha
			ha = hb
			hb = tmp
		if ha.distance_to(p) > 9.0:
			return false
		e["a"] = ha
		e["b"] = hb
		e["n"] = hat["n"]
		e["s"] = 0.0
		e["sonraki"] = _rng.randf_range(5.0, 10.0)
		_yerles(e, ha, hb - ha)
	return true


func _replik(e: Dictionary) -> String:
	var tt: Dictionary = TIP[String(e["tip"])]
	var ses: Array = tt["ses"]
	var r: String = String(ses[_rng.randi() % ses.size()])
	if String(e["tip"]) == "kopek":
		r = r.replace("%s", String(e["ad"]))
	if String(e["tip"]) == "beyaz_yaka" and not bool(e["tel"]):
		r = "Kahve Âlemi'nde sıra vardı, geç kalıyorum."
	return r


func _dur_baslat(e: Dictionary, _p: Vector2) -> void:
	var tip: String = String(e["tip"])
	match tip:
		"kosucu":
			e["hal"] = "esne"           # saatine bakar, nefes alır
			e["dur_t"] = 3.0
		"bebek":
			e["hal"] = "salla"
			e["dur_t"] = 5.0
		"kopek":
			e["hal"] = "kokla"
			e["dur_t"] = 6.0
			if not bool(e["kaka"]) and _rng.randf() < 0.35:
				e["kaka"] = true
				_kaka_birak(e)
		"cift":
			e["hal"] = "soluklan"
			e["dur_t"] = 4.0
		"beyaz_yaka":
			e["hal"] = "esne"
			e["dur_t"] = 2.5
		"fotografci":
			e["hal"] = "cek"
			e["dur_t"] = _rng.randf_range(9.0, 14.0)
			e["flas_t"] = _rng.randf_range(1.5, 3.0)
			e["kadraj"] = false
			var pr = e.get("prop")
			if pr != null and is_instance_valid(pr):
				(pr as Node3D).visible = true


func _hal_bitti(e: Dictionary, p0: Vector2) -> void:
	var pr = e.get("prop")
	if String(e["tip"]) == "fotografci" and pr != null and is_instance_valid(pr):
		(pr as Node3D).visible = false
	if String(e["tip"]) == "bebek" and pr != null and is_instance_valid(pr):
		var prn: Node3D = pr as Node3D
		prn.position.z = -0.78
	if is_same(_aktif, e):
		_aktif = {}
	e["hal"] = "yuru"
	_yerles(e, p0, Vector2(e["b"]) - Vector2(e["a"]))


func _foto_cek(e: Dictionary, delta: float, pm: Vector2) -> void:
	var kn: Node3D = e["kok"]
	var pr = e.get("prop")
	if pr == null or not is_instance_valid(pr):
		return
	var flas: MeshInstance3D = (pr as Node3D).get_meta("flas", null)
	var ft: float = float(e.get("flas_t", 2.0)) - delta
	e["flas_t"] = ft
	var h: float = Game.hour()
	if flas != null:
		flas.visible = ft < 0.0 and ft > -0.12 and (h >= 16.5 or h < 7.0)
	if ft < -0.12:
		e["flas_t"] = _rng.randf_range(2.0, 4.0)
	# oyuncu kadrajda mı? (model önünde 1-7 m, ±25°)
	var ileri: Vector2 = Vector2(-sin(kn.rotation.y), -cos(kn.rotation.y))
	var dv: Vector2 = pm - Vector2(kn.position.x, kn.position.z)
	var L: float = dv.length()
	if L > 1.0 and L < 7.0 and ileri.dot(dv / L) > 0.9 and _soz_t <= 0.0 and not bool(e.get("kadraj", false)):
		e["kadraj"] = true
		_balon("Abi bir saniye... kadrajdasın! Tamam, sen de girdin, olsun.", kn.position + Vector3(0.0, 2.2, 0.0), TIP["fotografci"]["renk"])


# ---------- köpek kakası (zabıta işi) ----------
func _kaka_birak(e: Dictionary) -> void:
	var pr = e.get("prop")
	if pr == null or not is_instance_valid(pr):
		return
	var gp: Vector3 = (pr as Node3D).global_position
	var n: Node3D = Node3D.new()
	add_child(n)
	n.global_position = Vector3(gp.x, _zemin(Vector2(gp.x, gp.z)) - WALK_Y + 0.02, gp.z + 0.3)
	for k in range(3):
		var mi: MeshInstance3D = MeshInstance3D.new()
		var sm: SphereMesh = SphereMesh.new()
		sm.radius = 0.045 - 0.01 * float(k)
		sm.height = sm.radius * 1.4
		sm.radial_segments = 8
		sm.rings = 4
		mi.mesh = sm
		mi.material_override = _mat(Color(0.3, 0.2, 0.1))
		mi.position = Vector3(0.02 * float(k), 0.025 + 0.035 * float(k), 0.0)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = 30.0
		n.add_child(mi)
	_kaka.append({"n": n, "t": 90.0})
	e["kaka_n"] = n
	var kn: Node3D = e["kok"]
	if w.main.player.position.distance_to(Vector2(kn.position.x, kn.position.z) * PX) < 30.0 * PX:
		_balon("(%s ağacın dibinde işini gördü; sahibi telefona bakıyor...)" % String(e["ad"]), kn.position + Vector3(0.0, 2.2, 0.0), Color(0.9, 0.8, 0.6))


func _kaka_adim(delta: float) -> void:
	var i: int = _kaka.size() - 1
	while i >= 0:
		var k: Dictionary = _kaka[i]
		k["t"] = float(k["t"]) - delta
		var n = k["n"]
		if float(k["t"]) <= 0.0 or n == null or not is_instance_valid(n):
			if n != null and is_instance_valid(n):
				(n as Node3D).queue_free()
			_kaka.remove_at(i)
		i -= 1


func _balon(s: String, p: Vector3, c: Color) -> void:
	if _soz == null:
		_soz = Label3D.new()
		_soz.font = FONT
		_soz.font_size = 40
		_soz.pixel_size = 0.0045
		_soz.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_soz.outline_size = 10
		add_child(_soz)
	_soz.modulate = c
	_soz.text = s
	_soz.position = p
	_soz_t = 3.2
	_soz.visible = true


# ---------- etkileşim ----------
func _yakindaki() -> Dictionary:
	if not ENABLED or w == null or w.main == null or bool(w.main.car.driving) or _icerde():
		return {}
	var pm: Vector2 = w.main.player.position / PX
	var en: float = 2.6
	var r: Dictionary = {}
	for e in _ler:
		var kok = (e as Dictionary).get("kok")
		if kok == null or not is_instance_valid(kok):
			continue
		var L: float = pm.distance_to(Vector2((kok as Node3D).position.x, (kok as Node3D).position.z))
		if L < en:
			en = L
			r = e
	return r


func hud_prompt() -> Dictionary:
	var e: Dictionary = _yakindaki()
	if e.is_empty():
		return {}
	var tip: String = String(e["tip"])
	var alt: String = "E: konuş"
	match tip:
		"bebek":
			alt = "E: bebeği sev · kaldırımı açtır"
		"kopek":
			alt = "E: köpeği sev · kakasını topla" if bool(e["kaka"]) and e.has("kaka_n") else "E: köpeği sev · tasma lafı"
		"cift":
			alt = "E: sohbet · karşıya geçir"
		"fotografci":
			alt = "E: fotoğrafımı çek · sohbet"
		"kosucu":
			alt = "E: selam ver"
		"beyaz_yaka":
			alt = "E: yol sor · sohbet"
	return {"prompt": String(TIP[tip]["ad"]), "prompt_sub": alt, "prompt_key": "E"}


func key_e() -> bool:
	var e: Dictionary = _yakindaki()
	if e.is_empty():
		return false
	var kn: Node3D = e["kok"]
	var dm: Vector2 = w.main.player.position / PX - Vector2(kn.position.x, kn.position.z)
	var fp = e.get("prop")
	if String(e["tip"]) == "fotografci" and fp != null and is_instance_valid(fp):
		(fp as Node3D).visible = false
	e["hal"] = "konus"
	e["dur_t"] = 9.0
	kn.rotation.y = atan2(-dm.x, -dm.y)
	_aktif = e
	var tip: String = String(e["tip"])
	var ops: Array = []
	var bas: String = ""
	match tip:
		"kosucu":
			bas = "Koşucu yerinde saymaya başladı: \"Buyrun... (nefes)... çabuk ama... nabız düşmesin.\""
			ops.append({"t": "Selam ver, yolunu açma", "cb": _kosucu_selam})
		"bebek":
			bas = "Arabayı hafifçe sallayarak durdu: \"Buyrun memur bey? Yavaş konuşalım, yeni uyudu.\""
			ops.append({"t": "Bebeği sev (\"Maşallah!\")", "cb": _bebek_sev})
			if int(Game.flags.get("mahalle_kaldirim", -1)) != Game.day:
				ops.append({"t": "Kaldırımı kapatan aracı kaldırt", "cb": _kaldirim_ac})
		"kopek":
			bas = "Genç tasmayı kısalttı: \"Abi merhaba. %s, otur! Otur dedim. Tamam, oturmuyor.\"" % String(e["ad"])
			ops.append({"t": "Köpeği sev", "cb": _kopek_sev})
			if bool(e["kaka"]) and e.has("kaka_n") and is_instance_valid(e["kaka_n"]):
				ops.append({"t": "\"Kardeşim, kakasını topla.\"", "cb": _kaka_topla})
			else:
				ops.append({"t": "Tasma yönetmeliğini hatırlat", "cb": _tasma})
		"cift":
			bas = "Amca şapkasını düzeltti, teyze koluna girdi: \"Hayırdır evladım? Biz bir şey yapmadık, yürüyoruz.\""
			ops.append({"t": "Sohbet et", "cb": _cift_sohbet})
			if int(Game.flags.get("mahalle_gecir", -1)) != Game.day:
				ops.append({"t": "Karşıya geçmelerine yardım et", "cb": _cift_gecir})
		"beyaz_yaka":
			bas = "Telefonu kulağından indirdi: \"Pardon, mute'dayım, buyurun?\""
			ops.append({"t": "Yol sor", "cb": _beyaz_yol})
			ops.append({"t": "Sohbet et", "cb": _beyaz_sohbet})
		"fotografci":
			bas = "Fotoğrafçı vizörden başını kaldırdı: \"Üniforma güzel duruyor ha. Buyrun?\""
			ops.append({"t": "\"Bir fotoğrafımı çeker misin?\"", "cb": _foto})
			ops.append({"t": "Sohbet et", "cb": _foto_sohbet})
	ops.append({"t": "Kolay gelsin", "cb": _kapat})
	w.main.menu.open(bas, ops)
	return true


func _kapat() -> void:
	if not _aktif.is_empty():
		_aktif["dur_t"] = 0.5


func _kosucu_selam() -> void:
	_kapat()
	Game.toast.emit(["\"Selam! ...Sahile kadar... beş kilometre... (nefes)... Haftaya yarı maraton! Gelsenize siz de!\"",
		"\"Saatim 'koşuya devam' diyor, bacağım 'simitçiye uğra' diyor. Saati dinliyorum.\"",
		"\"Abi, kaldırımları açtırın! Masa, tabure, tezgâh... slalom yapıyorum, koşu değil bu.\""][_rng.randi() % 3])


func _bebek_sev() -> void:
	_kapat()
	Game.advance_minutes(2)
	Game.toast.emit(["\"Tü tü tü, maşallah! Aman uyandırmayın... ah, uyandı. Neyse, size el salladı bakın.\"",
		"Bebek parmağını yakaladı, bırakmadı. Annesi gülüyor: \"Zabıtayı sevdi, büyüyünce zabıta olacak!\"",
		"\"Kaç aylık?\" \"Sekiz.\" Bebek sana ciddi ciddi baktı; denetim yapan sen değilmişsin gibi hissettin."][_rng.randi() % 3])


func _kaldirim_ac() -> void:
	_kapat()
	Game.flags["mahalle_kaldirim"] = Game.day
	Game.advance_minutes(6)
	Game.vicdan += 1
	Game.stats_changed.emit()
	Game.toast.emit("Kaldırıma yarım park etmiş aracın sahibini fırından çıkarttın: \"İki dakikalığına abi!\" Araç çekildi, bebek arabası yola inmeden geçti. (Vicdan +1)")


func _kopek_sev() -> void:
	_kapat()
	Game.advance_minutes(1)
	Game.toast.emit(["%s kuyruğunu sallayıp ayakkabını kokladı, sonra üniformanın paçasını. Onay verdi.",
		"%s sırtüstü yattı. Genç: \"Herkese böyle yapıyor abi, bekçi köpeği olamadı.\"",
		"%s elini yaladı. Genç: \"Tuzlu seviyor, simitçinin yanından ayrılmıyor zaten.\""][_rng.randi() % 3] % String(_aktif.get("ad", "Köpek")))


func _kaka_topla() -> void:
	var e: Dictionary = _aktif
	_kapat()
	if e.is_empty():
		return
	var n = e.get("kaka_n")
	if n != null and is_instance_valid(n):
		(n as Node3D).queue_free()
	e["kaka"] = false
	e.erase("kaka_n")
	Game.advance_minutes(2)
	if int(Game.flags.get("mahalle_kaka", -1)) != Game.day:
		Game.flags["mahalle_kaka"] = Game.day
		Game.vicdan += 1
		Game.stats_changed.emit()
		Game.toast.emit("Genç kızardı, cebinden poşeti çıkardı: \"Pardon abi, telefona daldım.\" Topladı, çöpe attı. Kaldırım temiz. (Vicdan +1)")
	else:
		Game.toast.emit("Genç poşetini çıkarıp topladı: \"Haklısınız abi, bir daha olmaz.\" Bugün ikinci kez duyuyorsun bu cümleyi.")


func _tasma() -> void:
	_kapat()
	Game.toast.emit("\"Tasması var abi, ben de varım, ikimiz de bağlıyız.\" Köpek sana baktı, sonra kediye; yönetmeliği umursamadığı belli.")


func _cift_sohbet() -> void:
	_kapat()
	Game.advance_minutes(4)
	Game.toast.emit(["Teyze: \"Elli iki yıl oldu evleneli. Hâlâ şemsiyeyi unutuyor.\" Amca: \"Sen hatırlıyorsun ya, yeter.\"",
		"Amca: \"Bu sokakta eskiden bostan vardı, dut ağacı vardı. Şimdi otopark. Dut daha güzeldi.\"",
		"Teyze: \"Evladım sen evli misin? Bizim alt katın kızı var, öğretmen...\" Amca koluna dokundu: \"Hanım, adam görevde.\""][_rng.randi() % 3])


func _cift_gecir() -> void:
	_kapat()
	Game.flags["mahalle_gecir"] = Game.day
	Game.advance_minutes(5)
	Game.vicdan += 1
	Game.stats_changed.emit()
	Game.toast.emit("Elini kaldırıp arabaları durdurdun, çifti kol kola karşıya geçirdin. Bir minibüs korna çaldı; teyze ona da teşekkür etti. (Vicdan +1)")


func _beyaz_yol() -> void:
	_kapat()
	Game.toast.emit(["\"Metro mu? Şuradan düz, sağdan ikinci... ya da soldan. Ben hep Haritam'a bakıyorum, kafamda harita kalmadı.\"",
		"\"Plaza mı? Bilmiyorum, ben de ilk haftamdayım. Kahve Âlemi'ni biliyorum ama, her köşede bir tane var.\""][_rng.randi() % 2])


func _beyaz_sohbet() -> void:
	_kapat()
	Game.advance_minutes(2)
	Game.toast.emit(["\"Hibrit çalışıyoruz: evden toplantıya, ofisten toplantıya. Arada iş yapan yok.\"",
		"\"Siz de mesaiye kalıyor musunuz? Biz kalıyoruz ama 'esnek çalışma' diyorlar, adı güzel.\"",
		"\"Kahve kırk beş lira oldu abi. Ben aslında çay içerim, bardağı tutmak için alıyorum.\""][_rng.randi() % 3])


func _foto() -> void:
	_kapat()
	Game.advance_minutes(3)
	if int(Game.flags.get("mahalle_foto", -1)) != Game.day:
		Game.flags["mahalle_foto"] = Game.day
		Game.esnaf += 1
		Game.stats_changed.emit()
		Game.toast.emit("Arkada cumba, önde üniformalı sen, el belde. \"Sergiye koyarım: 'İstanbul'un Bekçileri'.\" Mahalle esnafı fotoğrafı görünce seni daha bir sevdi. (Esnaf +1)")
	else:
		Game.toast.emit("\"Bugün bir tane çektik ya, ikinciyi pozlu çekelim.\" Üç kez göz kırptın, dördüncüsü oldu.")


func _foto_sohbet() -> void:
	_kapat()
	Game.toast.emit(["\"Bu şehrin en güzel saati sabah yedi; martı, simit, kepenk sesi. Herkes uyuyor, ben çekiyorum.\"",
		"\"Elektrik kablosu olmayan bir sokak arıyorum on yıldır. Bulursan haber ver.\"",
		"\"Turistler Ayasofya'yı çeker, ben çamaşır ipini. Bence asıl İstanbul o.\""][_rng.randi() % 3])
