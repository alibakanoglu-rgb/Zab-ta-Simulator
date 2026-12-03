extends RefCounted
# v182 D4: Eczane içi + nöbetçi eczane sistemi (ic_temel3d.gd tür modülü). Tarif: docs/detay-gecesi.md §1 D4.
#  Oda 10 x 7 m (yerel x −5..5, kapı z = 0), 3.1 m; beyaz-yeşil, parlak karo.
#  * Duvarlar boyunca raflar (renkli ilaç/kozmetik kutuları), arkada tezgâh + kasa + reçete ekranı, arkasında çekmeceli
#    ilaç dolabı; eczacı (beyaz önlük) ve kalfa; sağ önde tansiyon köşesi (sandalye + cihaz), solda baskül, ortada
#    kozmetik/güneş kremi standı; camda "Nöbetçi Eczaneler" listesi.
#  * Saat: 08.30-19.00, Pazar kapalı. Her gün eczanelerin bir kısmı NÖBETÇİ (gün + mekân koduyla, herkes için aynı):
#    nöbetçi eczane 24 saat açık; kapalı eczanenin kapısında E → en yakın nöbetçinin adı, uzaklığı ve yönü.
#  * İçeride 1-4 müşteri sırada; gece nöbetinde kapı kapalı, "nöbet penceresinden" hizmet esprisi.
#  * E: tezgâh (kolonya, mendil, güneş kremi, nöbet listesi sor, denetim), tansiyon köşesi, baskül.
#  * Sokakta: cepheye dik yeşil "E" levhası (gece yanar) ve kapının yanında küçük nöbet listesi panosu.
# KAPATMA: ic_temel3d.gd TURLER'den "eczane" satırını sil (ya da IC_ENABLED = false).

const PS = preload("res://world3d/ic_sablon/personel3d.gd")   # v203 D5 çalışan modelleri
const TEZ_P: Vector2 = Vector2(0.0, 4.4)
const TANS_P: Vector2 = Vector2(3.6, 2.0)
const BASKUL_P: Vector2 = Vector2(-3.9, 1.6)
const EN_COK: int = 22
const LAF: Array = ["Bu ilacın muadili var mı? — Var. — Muadilinin muadili?", "Reçetem e-reçete, şifresi telefonda, telefon evde.",
	"Abla şu kremden bir tane, bir de annem için şundan. Annem bunu kullanmaz ama alayım.",
	"Bir kolonya, bir de... ne alacaktım? Kolonya.", "Eczacı bey, bu bitki çayı her şeye iyi geliyormuş. — Kim söyledi? — Komşu.",
	"Nöbetçi eczane listesi camda; nöbetçi olmayan herkes listeyi okuyor."]
const SOHBET: Array = ["\"Zabıta bey, siz de tansiyon ölçtürün; bu şehirde herkesin tansiyonu trafikte yükseliyor.\"",
	"\"Gece nöbetinde en çok ne istenir biliyor musunuz? Bebek maması, ağrı kesici ve yol tarifi.\"",
	"\"Bu eczane 1987'den beri burada. Raflar değişti, kolonya aynı.\"",
	"\"Reçeteyi okuyamıyorum diyorlar. Eskiden okuyamıyorduk, şimdi e-reçete; artık şifreyi bulamıyoruz.\""]


static func nobetci(v: Dictionary) -> bool:
	var id: int = int(v.get("id", 0))
	return (id * 7919 + Game.day * 104729) % 3 == 0


static func acik_ozel(v: Dictionary) -> bool:
	return nobetci(v)


static func _yon(d: Vector2) -> String:
	var a: float = rad_to_deg(atan2(d.x, -d.y))                 # 0 = kuzey (−y), saat yönünde
	var adlar: Array = ["kuzey", "kuzeydoğu", "doğu", "güneydoğu", "güney", "güneybatı", "batı", "kuzeybatı"]
	return String(adlar[int(fposmod(round(a / 45.0), 8.0))])


# En yakın nöbetçi eczane: {"v": Dictionary, "m": metre, "yon": String} ya da boş.
static func en_yakin_nobetci(t, p: Vector2) -> Dictionary:
	var en: Dictionary = {}
	var bd: float = 1e12
	for v in Game.venues:
		if t.ic_tur_of(v) != "eczane" or not nobetci(v):
			continue
		var d: float = Game.venue_pos(v).distance_to(p)
		if d < bd:
			bd = d
			en = v
	if en.is_empty():
		return {}
	return {"v": en, "m": bd / 8.0, "yon": _yon(Game.venue_pos(en) - p)}


# ---------- kurulum ----------
func kur(t, st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool) -> void:
	var yesil: Color = Color(0.1, 0.55, 0.35)
	t._oda(st, gl, wn, -5.0, 5.0, 7.0, 3.1, Color(0.93, 0.94, 0.93), Color(0.88, 0.9, 0.89), Color(0.97, 0.97, 0.96), yesil, 0.15, Color(0.97, 0.97, 0.97), 0.5)
	var renk: Array = [Color(0.85, 0.2, 0.25), Color(0.2, 0.45, 0.85), Color(0.95, 0.8, 0.2), Color(0.95, 0.95, 0.95), Color(0.3, 0.7, 0.45),
		Color(0.9, 0.55, 0.2), Color(0.6, 0.35, 0.75), Color(0.5, 0.8, 0.9)]
	var rng: RandomNumberGenerator = t._rng
	# yan duvar rafları (sol x = −5, sağ x = 5), z 2.6..6.6
	for sx in [-1.0, 1.0]:
		var xw: float = 5.0 * float(sx)
		var xi: float = xw - 0.45 * float(sx)
		t._b(st, minf(xw, xi), 0.0, 2.6, maxf(xw, xi), 2.3, 6.6, Color(0.92, 0.92, 0.9))
		for k in range(5):
			var y: float = 0.35 + float(k) * 0.42
			t._b(st, minf(xw, xi) - 0.01, y - 0.02, 2.6, maxf(xw, xi) + 0.01, y, 6.6, Color(0.8, 0.8, 0.78))
			var z: float = 2.7
			while z < 6.45:
				var w: float = rng.randf_range(0.1, 0.22)
				var hh: float = rng.randf_range(0.14, 0.32)
				var x0: float = xi - 0.02 * float(sx)
				t._b(st, minf(x0, x0 - 0.25 * float(sx)), y, z, maxf(x0, x0 - 0.25 * float(sx)), y + hh, z + w, renk[rng.randi() % renk.size()])
				z += w + 0.03
		t._blk(minf(xw, xi), 2.6, maxf(xw, xi), 6.6)
	# arka: çekmeceli ilaç dolabı + tezgâh
	t._b(st, -4.5, 0.0, 6.55, 4.5, 2.5, 7.0, Color(0.9, 0.9, 0.88))
	for k2 in range(6):
		for k3 in range(12):
			t._b(st, -4.35 + float(k3) * 0.73, 0.2 + float(k2) * 0.38, 6.53, -3.75 + float(k3) * 0.73, 0.5 + float(k2) * 0.38, 6.55, Color(0.82, 0.86, 0.84))
	t._b(st, -3.2, 0.0, 4.9, 3.2, 1.0, 5.5, yesil)
	t._b(st, -3.25, 1.0, 4.85, 3.25, 1.05, 5.55, Color(0.95, 0.95, 0.95))
	t._b(st, 1.6, 1.05, 5.1, 2.1, 1.4, 5.15, Color(0.1, 0.1, 0.12))                         # reçete ekranı
	t._b(gl, 1.63, 1.08, 5.095, 2.07, 1.37, 5.1, Color(0.7, 0.9, 0.95))
	t._b(st, -1.6, 1.05, 5.0, -1.1, 1.25, 5.35, Color(0.2, 0.2, 0.22))                     # kasa
	t._b(st, -0.4, 1.05, 4.95, 0.4, 1.5, 5.05, Color(0.85, 0.92, 0.9))                     # tezgâh üstü pleksi
	t._blk(-3.25, 4.85, 3.25, 7.0)
	t._blk(-5.0, 6.5, 5.0, 7.0)
	# kozmetik standı (orta)
	t._b(st, -0.5, 0.0, 2.4, 0.5, 1.4, 2.9, Color(0.95, 0.9, 0.92))
	for k4 in range(3):
		for k5 in range(4):
			t._b(st, -0.45 + float(k5) * 0.24, 0.3 + float(k4) * 0.38, 2.37, -0.28 + float(k5) * 0.24, 0.55 + float(k4) * 0.38, 2.4,
				[Color(0.95, 0.75, 0.3), Color(0.95, 0.95, 0.95), Color(0.4, 0.7, 0.95), Color(0.95, 0.6, 0.7)][k5])
	t._yazi("GÜNEŞ KREMİ\n2 AL 1 ÖDE", Vector3(0.0, 1.6, 2.38), PI, 22, Color(0.85, 0.35, 0.1))
	t._blk(-0.5, 2.4, 0.5, 2.9)
	# tansiyon köşesi (sağ ön) + baskül (sol ön)
	t._sandalye(st, 4.3, 1.8, -PI * 0.5, false, Color(0.2, 0.5, 0.35))
	t._b(st, 4.55, 0.0, 1.0, 4.95, 0.9, 1.4, Color(0.9, 0.9, 0.9))
	t._b(gl, 4.6, 0.92, 1.1, 4.9, 1.1, 1.3, Color(0.3, 0.85, 0.5))
	t._yazi("TANSİYON\nÖLÇÜMÜ", Vector3(4.96, 1.7, 1.2), -PI * 0.5, 22, Color(0.1, 0.45, 0.3))
	t._blk(4.1, 1.0, 5.0, 2.0)
	t._b(st, -4.2, 0.0, 1.3, -3.6, 0.08, 1.9, Color(0.85, 0.85, 0.87))
	t._b(st, -3.95, 0.08, 1.85, -3.85, 1.1, 1.92, Color(0.6, 0.6, 0.62))
	t._b(gl, -4.0, 1.1, 1.82, -3.8, 1.25, 1.95, Color(0.95, 0.4, 0.2))
	# levhalar
	t._levha(st, String(t._v.get("n", "ECZANE")).to_upper(), 0.0, 2.75, 5.0, 0.4, yesil, Color(1, 1, 1), 36)
	t._yazi("NÖBETÇİ ECZANELER\n(liste camda)", Vector3(-2.4, 2.25, 0.02), 0.0, 20, Color(0.1, 0.45, 0.3))
	t._yazi("Lütfen sıraya giriniz.\nReçetesiz antibiyotik verilmez.", Vector3(2.4, 1.7, 4.84), PI, 18, Color(0.3, 0.3, 0.32))
	for lx in [-2.5, 2.5]:
		for lz in [2.0, 5.0]:
			t._lamba(st, gl, float(lx), float(lz), true, Color(0.97, 1.0, 0.98))


func insanlar(t) -> void:
	var rng: RandomNumberGenerator = t._rng
	t._isci(PS.ad("eczaci", "yaya_asosyal_3" if rng.randf() < 0.5 else "yaya_teyze_2"), 0.6, 6.0, 0.0, "kasa")     # eczacı
	t._isci(PS.ad("eczaci_kalfa", "yaya_genc_2"), -2.0, 6.0, 0.0, "dur")                                                  # kalfa
	var h: float = Game.hour()
	var adet: int = 1 + rng.randi() % 3 if (h >= 8.5 and h < 19.0) else rng.randi() % 2
	var havuz: Array = ["yaya_teyze_1", "yaya_amca_1", "yaya_teyze_3", "yaya_amca_2", "yaya_genc_1", "yaya_esnaf_1"]
	for i in range(adet):
		if t._npc.size() >= EN_COK:
			break
		t._isci(String(havuz[rng.randi() % havuz.size()]), -1.0 + float(i) * 0.1, 4.2 - float(i) * 0.75, PI, "dur" if i > 0 else "konus")
	if rng.randf() < 0.5 and t._npc.size() < EN_COK:
		var d: Dictionary = t._model("yaya_amca_3")
		if not d.is_empty():
			var hp: Vector3 = Vector3(4.28, 0.53, 1.8)
			var b: Basis = Basis(Vector3.UP, -PI * 0.5)
			(d["n"] as Node3D).transform = Transform3D(b, hp - b * Vector3(d["hips0"]))
			d["el"] = ""
			t._npc.append({"d": d, "kip": "koltuk", "sd": 3.3, "n": d["n"], "p": Vector2(hp.x, hp.z)})


func adim(_t, _delta: float, _lp: Vector2) -> void:
	pass


# ---------- etkileşim ----------
func hud(_t, lp: Vector2) -> Dictionary:
	if lp.distance_to(TEZ_P) < 1.2:
		return {"prompt": "Eczacı", "prompt_sub": "E: kolonya · mendil · güneş kremi · nöbet listesi · denetim", "prompt_key": "E"}
	if lp.distance_to(TANS_P) < 1.0:
		return {"prompt": "Tansiyon köşesi", "prompt_sub": "E: ölçtür (ücretsiz)", "prompt_key": "E"}
	if lp.distance_to(BASKUL_P) < 0.9:
		return {"prompt": "Baskül", "prompt_sub": "E: tartıl", "prompt_key": "E"}
	return {}


func key_e(t, lp: Vector2) -> bool:
	var m = t._wd.main
	if lp.distance_to(TEZ_P) < 1.2:
		var opts: Array = [
			{"t": "Limon kolonyası (400 ml) — 70 ₺", "cb": _al.bind(t, 70, "Kolonya aldın. Eczacı kapağı açıp eline biraz döktü: \"Deneme.\" Bütün eczane limon kokuyor.")},
			{"t": "Islak mendil + cep mendili — 35 ₺", "cb": _al.bind(t, 35, "Mendil aldın. Zabıtanın en sadık silahı: ıslak mendil.")},
			{"t": "Güneş kremi (2 al 1 öde) — 240 ₺", "cb": _al.bind(t, 240, "İki güneş kremi aldın, biri bedava. Kasada \"Üçüncüsü de indirimli\" dediler, kaçtın.")},
			{"t": "Bugünkü nöbetçi eczaneleri sor", "cb": _nobet_sor.bind(t)}]
		var dk: String = "eczane_denetim_%d_%d" % [int(t._v.get("id", 0)), Game.day]
		if not Game.flags.has(dk):
			opts.append({"t": "Denetim: ruhsat, nöbet listesi, kaldırım standı (zabıta)", "cb": _denetim.bind(t, dk)})
		m.menu.open("%s — Cüzdan: %s ₺" % [String(t._v.get("n", "")), Game.fmt(Game.money)], opts)
		return true
	if lp.distance_to(TANS_P) < 1.0:
		Game.advance_minutes(5)
		var l: Array = ["Tansiyon: 12'ye 8. Kalfa: \"Maşallah, zabıta değil sanki sporcu.\" Kapıdan bir amca \"Benimki 18\" dedi, kimse sormadı.",
			"Tansiyon: 13'e 9. Kalfa: \"Trafikte mi geldiniz?\" Evet. \"Normal.\"",
			"Cihaz bir kez sıktı, bir kez daha sıktı, sonra \"Hata\" yazdı. Kalfa: \"Sakin olun, tekrar deneyelim.\" Sakindin."]
		Game.toast.emit(String(l[t._rng.randi() % l.size()]))
		return true
	if lp.distance_to(BASKUL_P) < 0.9:
		Game.advance_minutes(1)
		var l2: Array = ["Baskül 82 kilo gösterdi. Yelek, telsiz, ceza makbuzu: en az 3 kilosu teçhizat. Öyle kabul ettin.",
			"Baskülün ekranında \"Lütfen ayakkabılarınızı çıkarmayın\" yazıyor. Neden yazdıklarını anlamadın, sonra anladın.",
			"Tartıldın. Arkadaki teyze: \"Akşam yemeğinden önce tartılınır oğlum.\" Haklı."]
		Game.toast.emit(String(l2[t._rng.randi() % l2.size()]))
		return true
	return false


func _al(_t, fiyat: int, msg: String) -> void:
	if Game.money < fiyat:
		Game.toast.emit("Cüzdan %s ₺, yetmiyor. Eczacı: \"Kart geçerli.\" Kart borcunu düşündün, vazgeçtin." % Game.fmt(Game.money))
		return
	Game.money -= fiyat
	Game.stat("harcama", fiyat)
	Game.stats_changed.emit()
	Game.toast.emit(msg)


func _nobet_sor(t) -> void:
	var ny: Dictionary = en_yakin_nobetci(t, t._wd.main.player.position)
	if ny.is_empty():
		Game.toast.emit("Eczacı: \"Bu gece nöbetçi biziz.\" Gülümsedi, ama gözlerinin altı da gülümsüyordu.")
		return
	var v: Dictionary = ny["v"]
	if int(v.get("id", -1)) == int(t._v.get("id", -2)):
		Game.toast.emit("Eczacı: \"Bugün nöbetçi biziz; gece de buradayız. Kapı kapalı olur, zile basın, pencereden veririz.\"")
		return
	_hedef(t, v)
	Game.toast.emit("Eczacı listeye baktı: \"Bugünün nöbetçisi en yakın %s — %d metre %s tarafta.\" Haritana işaretledin." % [String(v.get("n", "")), int(float(ny["m"])), String(ny["yon"])])


func _denetim(t, dk: String) -> void:
	Game.flags[dk] = true
	Game.stat("denetim")
	Game.advance_minutes(10)
	if t._rng.randf() < 0.6:
		Game.toast.emit("Ruhsat, nöbet listesi, fiyat etiketleri tamam. Eczacı: \"Denetim iyi, ama bir dahakine tansiyonunuzu da ölçelim.\"")
	else:
		Game.stat("uyari")
		Game.toast.emit("Kapının önündeki güneş kremi standı kaldırımın yarısını kaplamış, bir bebek arabası geçemiyor. Standı içeri aldırdın; eczacı \"Kremler güneşi görmeli\" dedi. Sözlü uyarı.")


func laf() -> Array:
	return LAF


func sohbet() -> Array:
	return SOHBET


func giris(ad: String) -> String:
	var h: float = Game.hour()
	if h < 8.5 or h >= 19.0:
		return "%s: bu gece nöbetçi. Kapı kilitli değil ama eczacı gözlüğünün üstünden \"Hayırdır?\" diye baktı." % ad
	return "%s'ne girdin. Kolonya, plastik ve hafif nane kokusu; tezgâhta biri reçete şifresini arıyor." % ad


func cikis() -> String:
	return "Eczaneden çıktın. Kapıdaki yeşil E levhası, arkandan göz kırpar gibi bir an titredi."


func kapali(t, v: Dictionary) -> bool:
	var ny: Dictionary = en_yakin_nobetci(t, Game.venue_pos(v))
	var ek: String = ""
	if not ny.is_empty():
		var nv: Dictionary = ny["v"]
		ek = " Camdaki listede bugünün en yakın nöbetçisi: %s (%d m %s). Haritana işaretledin." % [String(nv.get("n", "")), int(float(ny["m"])), String(ny["yon"])]
		_hedef(t, nv)
	Game.toast.emit("%s kapalı (08.30-19.00, Pazar kapalı).%s" % [String(v.get("n", "Eczane")), ek])
	return true


# v185+ D4b: nöbetçi eczaneyi navigasyon hedefi yap (minimap yolu + 3D işaret; M haritasında yeşil artı).
static func _hedef(t, v: Dictionary) -> void:
	if t == null or t._wd == null or t._wd.main == null or t._wd.main.get("phone") == null:
		return
	t._wd.main.phone.waypoint = Game.venue_pos(v)
	t._wd.main.phone.waypoint_name = "%s (nöbetçi)" % String(v.get("n", "Eczane"))


func kapali_hud(_v: Dictionary) -> String:
	return " · E: nöbetçi eczane"


# ---------- sokak: yeşil E levhası ----------
func dis(t, st: SurfaceTool, gl: SurfaceTool, _v: Dictionary, a: Vector2, f: Vector2, r: Vector2) -> Array:
	var c: Vector2 = a + f * 2.95 + r * 1.3
	var y0: float = float(t.zemin_y(c.x, c.y))
	# cepheden dışarı uzanan kol + iki yüzlü levha (levha düzlemi f doğrultusunda, yüzleri ±r)
	var k0: Vector2 = c
	var k1: Vector2 = c - f * 0.75
	t._b(st, minf(k0.x, k1.x) - 0.02, y0 + 3.3, minf(k0.y, k1.y) - 0.02, maxf(k0.x, k1.x) + 0.02, y0 + 3.35, maxf(k0.y, k1.y) + 0.02, Color(0.3, 0.3, 0.32))
	var m0: Vector2 = c - f * 0.85 - r * 0.04
	var m1: Vector2 = c - f * 0.15 + r * 0.04
	t._b(gl, minf(m0.x, m1.x), y0 + 2.45, minf(m0.y, m1.y), maxf(m0.x, m1.x), y0 + 3.25, maxf(m0.y, m1.y), Color(0.15, 0.85, 0.45))
	for yon in [-1.0, 1.0]:
		var nr: Vector2 = r * float(yon)
		var lb: Label3D = Label3D.new()
		lb.text = "E"
		lb.font = preload("res://fonts/Inter-Bold.otf")
		lb.font_size = 140
		lb.pixel_size = 0.004
		lb.outline_size = 0
		lb.shaded = false
		lb.modulate = Color(1, 1, 1)
		var cc: Vector2 = c - f * 0.5 + nr * 0.05
		lb.position = Vector3(cc.x, y0 + 2.85, cc.y)
		lb.rotation.y = atan2(nr.x, nr.y)
		lb.double_sided = false
		lb.visibility_range_end = 90.0
		t._dis_root.add_child(lb)
	return []
