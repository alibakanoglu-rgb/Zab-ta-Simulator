extends "res://world3d/cay_bahcesi3d.gd"
# v178 D0: İç mekân ortak tabanı — yeni mekân türleri (banka, ileride okul, spor salonu, eczane, muhtarlık...) buradan girer.
#  * Zincir: mekan_ici3d.gd (kahvehane/lokanta/ocakbaşı/börekçi) → cay_bahcesi3d.gd (çay bahçesi) → bu dosya.
#    world3d.gd yalnızca bu dosyayı yükler; main/world3d kancaları (inside, fits, cam_fix, key_e, hud_prompt, floor_y) aynı.
#  * Eşleme verisi: data/ic_mekan.json → tür: anahtar kelimeler, hariç kelimeler, kategori, açık saat, kapalı günler.
#  * Tür modülü (TURLER): RefCounted; bu düğümün yapı yardımcılarını (_oda, _b, _blk, _lamba, _levha, _yazi, _isci, _model)
#    kullanarak odayı kurar ve kendi hayatını yürütür. Modül arayüzü:
#      kur(t, st, gl, wn)      oda + eşya (yerel çerçeve: kapı z = 0, oda +z içeri; _oda çağrısı x0/x1/d/h'yi ayarlar)
#      insanlar(t)              çalışan + müşteri modelleri (t._npc'ye eklenir; KR.poz bu dosyada çağrılır)
#      adim(t, delta, lp)       her kare (lp = oyuncunun yerel konumu)
#      hud(t, lp) -> Dictionary, key_e(t, lp) -> bool, laf() -> Array, sohbet() -> Array
#      giris(ad) -> String, cikis() -> String, kapali(t, v) -> bool (kapalı saatte kapıda E; true = iş gördü)
#      kapali_hud(v) -> String, dis(t, st, a, f, r) (sokaktaki dış parça: ATM, levha...; tek ağ, bölge değişince)
#  * Kapalı saat/gün: kapıda "Kapalı (09-17)" ve türün kapalı menüsü (banka: Paramatik 7/24).
# KAPATMA: IC_ENABLED = false → yeni türlere girilmez, kapıları eskisi gibi davranır (alt türler değişmez).

const IC_ENABLED: bool = true
const IC_VERI: String = "res://data/ic_mekan.json"
const TR3 = preload("res://world3d/terrain3d.gd")
const IK = preload("res://world3d/ic_sablon/ic_kesinti3d.gd")   # v291 kesintide iç mekân karanlığı (IK.ENABLED)
const TURLER: Dictionary = {
	"cami": preload("res://world3d/ic_sablon/cami_ici3d.gd"),         # v382 L1-a cami içi (kubbe, mihrap, minber)
	"banka": preload("res://world3d/ic_sablon/banka_ici3d.gd"),
	"okul": preload("res://world3d/ic_sablon/okul_ici3d.gd"),         # v179 D2
	"spor": preload("res://world3d/ic_sablon/spor_ici3d.gd"),         # v180 D3
	"eczane": preload("res://world3d/ic_sablon/eczane_ici3d.gd"),     # v182 D4
	"ishani": preload("res://world3d/ic_sablon/ishani_ici3d.gd"),     # v183 D-KAT (çok katlı bina)
	"metro": preload("res://world3d/ic_sablon/metro_ici3d.gd"),       # v187 K7a (bilet holü)
	"muhtar": preload("res://world3d/ic_sablon/dukkan_ici3d.gd"),     # v193 D9 (beş tür tek dosyada)
	"kirtasiye": preload("res://world3d/ic_sablon/dukkan_ici3d.gd"),
	"terzi": preload("res://world3d/ic_sablon/dukkan_ici3d.gd"),
	"kundura": preload("res://world3d/ic_sablon/dukkan_ici3d.gd"),
	"cilingir": preload("res://world3d/ic_sablon/dukkan_ici3d.gd"),
	"nalbur": preload("res://world3d/ic_sablon/esnaf2_ici3d.gd"),      # v198 D9b (dört tür tek dosyada)
	"camasir": preload("res://world3d/ic_sablon/esnaf2_ici3d.gd"),
	"emlak": preload("res://world3d/ic_sablon/esnaf2_ici3d.gd"),
	"doviz": preload("res://world3d/ic_sablon/esnaf2_ici3d.gd"),
	"kuyumcu": preload("res://world3d/ic_sablon/kuyumcu_ici3d.gd"),   # v224 D11 kuyumcu
	"hamam": preload("res://world3d/ic_sablon/hamam_ici3d.gd"),       # v225 D9 hamam
	"benzinlik": preload("res://world3d/ic_sablon/benzinlik_ici3d.gd"),   # v227 D16 benzinlik market
	"oto_tamir": preload("res://world3d/ic_sablon/oto_tamir_ici3d.gd"),   # v228 D11+ oto tamirci
	"halisaha": preload("res://world3d/ic_sablon/halisaha_ici3d.gd"),   # v233 D11 kapalı halı saha
	"netkafe": preload("res://world3d/ic_sablon/netkafe_ici3d.gd"),   # v230 D17 internet kafe + PS (iki tür tek dosyada)
	"kutuphane": preload("res://world3d/ic_sablon/netkafe_ici3d.gd"),
	"dugun": preload("res://world3d/ic_sablon/dugun_ici3d.gd"),     # v206 D11 düğün salonu
	"vergi": preload("res://world3d/ic_sablon/kamu_ici3d.gd"),     # v220 D13 gişe salonu (iki tür tek dosyada)
	"ptt": preload("res://world3d/ic_sablon/kamu_ici3d.gd"),
	"market": preload("res://world3d/ic_sablon/market_ici3d.gd"),     # v436 E7 zincir market + bakkal (iki tür tek dosyada)
	"bakkal": preload("res://world3d/ic_sablon/market_ici3d.gd"),
	"amirlik": preload("res://world3d/ic_sablon/amirlik_ici3d.gd"),   # v439 E7 Zabıta Amirliği (görev üssü)
	"berber": preload("res://world3d/ic_sablon/berber_ici3d.gd"),     # v437 E7 berber + bayan kuaförü (iki tür tek dosyada)
	"kuafor": preload("res://world3d/ic_sablon/berber_ici3d.gd"),
	"kapalicarsi": preload("res://world3d/ic_sablon/kapalicarsi_ici3d.gd"),   # v344 D11+ Kapalıçarşı Kuyumcular Caddesi
}

var _ic = null                               # aktif tür modülü (içerideyken)
var _ik = null                               # v291 kesinti karanlığı (ic_kesinti3d)
var _ic_tur: Dictionary = {}                 # data/ic_mekan.json "turler"
var _ic_cache: Dictionary = {}               # mekân id → tür ("" = bizim değil)
var _dis_root: Node3D = null
var _dis_key: String = ""
var _dis_t: float = 0.0
var ic_kat: int = 0                          # v183: çok katlı binada bulunulan kat (0 = zemin)
var _md_kapali = null                        # kapalı saat menüsünün modülü (menü geri çağrıları bunu tutmaz)


func setup(wd) -> void:
	super.setup(wd)
	if not ENABLED or not IC_ENABLED:
		return
	var d: Dictionary = Game.load_dict(IC_VERI)
	var tl = d.get("turler", {})
	if tl is Dictionary:
		for k in (tl as Dictionary).keys():
			if TURLER.has(String(k)) and bool((TURLER[String(k)] as Script).get_script_constant_map().get("ENABLED", true)):
				_ic_tur[String(k)] = tl[k]


func ic_tur_of(v: Dictionary) -> String:
	if not ENABLED or not IC_ENABLED or _ic_tur.is_empty():
		return ""
	var id: int = int(v.get("id", -1))
	if _ic_cache.has(id):
		return String(_ic_cache[id])
	var sonuc: String = ""
	var n: String = String(v.get("n", ""))
	var c: String = String(v.get("c", ""))
	for k in _ic_tur.keys():
		var cfg: Dictionary = _ic_tur[k]
		if not (cfg.get("kategori", []) as Array).has(c):
			continue
		var uy: bool = false
		for a in (cfg.get("anahtar", []) as Array):
			if n.contains(String(a)) or n.ends_with(String(a).strip_edges()):
				uy = true
				break
		for h in (cfg.get("haric", []) as Array):
			if n.contains(String(h)):
				uy = false
		if uy:
			sonuc = String(k)
			break
	_ic_cache[id] = sonuc
	return sonuc


func _bizim(t: String) -> bool:
	return _ic_tur.has(t)


func _tip(v: Dictionary) -> String:
	var t: String = ic_tur_of(v)
	if t != "":
		return t
	return super._tip(v)


func _acik(t: String) -> bool:
	if not _bizim(t):
		return super._acik(t)
	var cfg: Dictionary = _ic_tur[t]
	var kg: Array = cfg.get("kapali_gun", [])
	if kg.has(float(Game.weekday())) or kg.has(Game.weekday()):
		return false
	var a: Array = cfg.get("saat", [0.0, 24.0])
	var h: float = Game.hour()
	return (h >= float(a[0]) and h < float(a[1])) or (h + 24.0 >= float(a[0]) and h + 24.0 < float(a[1]))


# Mekâna özel açıklık: tür saati ya da modülün acik_ozel(v)'si (eczane: bugün nöbetçiyse 24 saat).
func _acik_v(t: String, v: Dictionary) -> bool:
	if _acik(t):
		return true
	return _bizim(t) and bool(TURLER[t].acik_ozel(v))


func saat_yazi(t: String) -> String:
	var a: Array = (_ic_tur.get(t, {}) as Dictionary).get("saat", [0.0, 24.0])
	return "%02d.00-%02d.00" % [int(a[0]) % 24, int(a[1]) % 24]


func gir(v: Dictionary) -> bool:
	var t: String = ic_tur_of(v)
	if t == "":
		return super.gir(v)
	if inside or _wd == null or _wd.main == null or bool(_wd.main.car.driving):
		return false
	var pm: Vector2 = _wd.main.player.position / PX
	if pm.distance_to(Game.venue_pos(v) / PX) > KAPI_MESAFE:
		return false
	if not _acik_v(t, v):
		var md = TURLER[t].new()
		_md_kapali = md
		if md.kapali(self, v):
			return true
		Game.toast.emit("%s kapalı (%s). Kepenk inik; camdaki kâğıtta \"Anlayışınız için teşekkürler\" yazıyor." % [String(v["n"]), saat_yazi(t)])
		return true
	ic_kat = 0
	_kur(v, t)
	_wd.main.player.position = _dunya(Vector2(0.0, 1.3)) * PX
	_set_inside(true)
	if _ic != null:
		Game.toast.emit(_ic.giris(String(v["n"])))
	return true


func _kur(v: Dictionary, t: String) -> void:
	if not _bizim(t):
		super._kur(v, t)
		_ik = IK.new()                       # v293 eski zincir mekânlar da kesintide karanlık (IK.ESKI_ON)
		if _root != null:
			_ik.kur(self, t)
		return
	_bos()
	floor_y = DERIN
	acik_hava = false
	_v = v
	tip = t
	var c: Dictionary = _cerceve(v)
	_a = c["a"]
	_f = c["f"]
	_r = c["r"]
	_rng.seed = int(v.get("id", 0)) * 7919 + Game.day
	_root = Node3D.new()
	add_child(_root)
	_root.transform = Transform3D(Basis(Vector3(_r.x, 0.0, _r.y), Vector3.UP, Vector3(_f.x, 0.0, _f.y)), Vector3(_a.x, floor_y, _a.y))
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var gl: SurfaceTool = SurfaceTool.new()
	gl.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wn: SurfaceTool = SurfaceTool.new()
	wn.begin(Mesh.PRIMITIVE_TRIANGLES)
	_ic = TURLER[t].new()
	_ic.kur(self, st, gl, wn)
	IM.ayar(_mat, floor_y)                       # v438 iç mekân malzemesi: döşeme kotu
	for pair in [[st, _mat], [gl, _glow], [wn, _win]]:
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.mesh = (pair[0] as SurfaceTool).commit()
		mi.material_override = pair[1]
		if pair[1] != _mat:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_root.add_child(mi)
	_soz = Label3D.new()
	_soz.font = FONT
	_soz.font_size = 40
	_soz.pixel_size = 0.0045
	_soz.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_soz.outline_size = 10
	_soz.modulate = Color(1.0, 0.97, 0.85)
	_soz.width = 520.0
	_soz.autowrap_mode = TextServer.AUTOWRAP_WORD
	_soz.visible = false
	_root.add_child(_soz)
	_ic.insanlar(self)
	_ik = IK.new()
	_ik.kur(self, t)


func _bos() -> void:
	super._bos()
	_ic = null
	_ik = null


func _process(delta: float) -> void:
	_dis_t -= delta
	if _dis_t <= 0.0:
		_dis_t = 2.0
		_dis_guncelle()
	if not inside or _ic == null or _wd == null or _wd.main == null:
		super._process(delta)
		if inside and _ic == null and _ik != null and _root != null:
			_ik.adim(self, delta)
		return
	var m = _wd.main
	_t += delta
	var pm: Vector2 = m.player.position / PX
	var lp: Vector2 = _yerel(pm)
	if bool(m.car.driving) or lp.x < _x0 - 3.0 or lp.x > _x1 + 3.0 or lp.y < -3.0 or lp.y > _d + 3.0:
		_set_inside(false)
		return
	var nk: float = float(_wd.night_k)
	_win.emission_energy_multiplier = 1.5 * (1.0 - nk) + 0.25
	_win.emission = Color(0.95, 0.96, 0.9).lerp(Color(0.95, 0.6, 0.3), nk * 0.8)
	for l in _lights:
		(l as OmniLight3D).light_energy = 0.9 + 0.8 * nk
	for e in _npc:
		KR.poz(e["d"], String(e["kip"]), _t, float(e["sd"]))
	_ic.adim(self, delta, lp)
	if _ik != null:
		_ik.adim(self, delta)
	_laf_t -= delta
	if _laf_t <= 0.0:
		_laf_t = _rng.randf_range(6.0, 11.0)
		var ll: Array = _ic.laf()
		if _ik != null:
			ll = _ik.laf(tip, ll)
		var gorunen: Array = []
		for e2 in _npc:
			if (e2["n"] as Node3D).visible:
				gorunen.append(e2)
		if not ll.is_empty() and not gorunen.is_empty():
			_balon(gorunen[_rng.randi() % gorunen.size()], String(ll[_rng.randi() % ll.size()]))
	if _soz != null:
		_soz_t -= delta
		_soz.visible = _soz_t > 0.0


func kapanis_saati() -> float:
	if not _bizim(tip):
		return super.kapanis_saati()
	var a: Array = (_ic_tur[tip] as Dictionary).get("saat", [0.0, 24.0])
	return float(a[1])


func key_e() -> bool:
	if not inside or _ic == null or _wd == null:
		return super.key_e()
	var lp: Vector2 = _yerel(_wd.main.player.position / PX)
	if _ic.has_method("kapi_e") and _ic.kapi_e(self, lp):
		return true
	if lp.y < 1.6 and absf(lp.x) < 1.6:
		var cs: String = _ic.cikis()
		_cik()
		Game.toast.emit(cs)
		return true
	if _ic.key_e(self, lp):
		return true
	var en: Dictionary = yakin_npc(lp, 1.7)
	var sl: Array = _ic.sohbet()
	if not en.is_empty() and not sl.is_empty():
		var s: String = String(sl[_rng.randi() % sl.size()])
		_balon(en, s.replace("\"", ""))
		Game.toast.emit(s)
		return true
	return true


# v183: çok katlı binada kat değiştir (tür modülünden call_deferred ile; oda o katın planıyla yeniden kurulur).
func ic_kat_degis(k: int) -> void:
	if not inside or _ic == null or _v.is_empty() or _wd == null or _wd.main == null:
		return
	var v: Dictionary = _v
	var tt: String = tip
	ic_kat = k
	_kur(v, tt)
	_wd.main.player.position = _dunya(Vector2(0.0, 1.3)) * PX
	_wd._cam_snap = true
	if _ic != null and _ic.has_method("kat_giris"):
		Game.toast.emit(String(_ic.kat_giris(self)))


# Oyuncuya en yakın görünür kişi (mesafe < r), yoksa boş sözlük.
func yakin_npc(lp: Vector2, r: float) -> Dictionary:
	var en: Dictionary = {}
	var bd: float = r
	for e in _npc:
		if not (e["n"] as Node3D).visible:
			continue
		var dd: float = lp.distance_to(e["p"])
		if dd < bd:
			bd = dd
			en = e
	return en


func hud_prompt() -> Dictionary:
	if not ENABLED or _wd == null or _wd.main == null or bool(_wd.main.car.driving):
		return {}
	var pm: Vector2 = _wd.main.player.position / PX
	if not inside:
		var v: Dictionary = _kapi_mekan(pm)
		var t: String = ic_tur_of(v) if not v.is_empty() else ""
		if t == "":
			return super.hud_prompt()
		if not _acik_v(t, v):
			var md = TURLER[t].new()
			var alt: String = md.kapali_hud(v)
			return {"prompt": String(v["n"]), "prompt_sub": "Kapalı (%s)%s" % [saat_yazi(t), alt], "prompt_key": "E" if alt != "" else ""}
		return {"prompt": String(v["n"]), "prompt_sub": "E: içeri gir", "prompt_key": "E"}
	if _ic == null:
		return super.hud_prompt()
	var lp: Vector2 = _yerel(pm)
	if _ic.has_method("kapi_hud"):
		var kh: Dictionary = _ic.kapi_hud(self, lp)
		if not kh.is_empty():
			return kh
	if lp.y < 1.6 and absf(lp.x) < 1.6:
		return {"prompt": String(_v.get("n", "")), "prompt_sub": "E: dışarı çık", "prompt_key": "E"}
	var h: Dictionary = _ic.hud(self, lp)
	if not h.is_empty():
		return h
	if not yakin_npc(lp, 1.7).is_empty():
		return {"prompt": String(_v.get("n", "")), "prompt_sub": "E: sohbet et", "prompt_key": "E"}
	return {}


func _menu() -> void:
	if _ic == null:
		super._menu()


func _laf_at() -> void:
	if _ic == null:
		if _ik != null and _ik.aktif() and IK.ESKI_LAF and IK.ESKI.has(tip) and not _npc.is_empty():
			var ll: Array = _ik.laf(tip, [])          # v323 kesintide eski mekânlarda karanlık lafları
			if not ll.is_empty():
				_balon(_npc[_rng.randi() % _npc.size()], String(ll[_rng.randi() % ll.size()]))
				return
		super._laf_at()


# ---------- sokaktaki dış parçalar (ATM, levha) ----------
func _dis_guncelle() -> void:
	if not ENABLED or not IC_ENABLED or _ic_tur.is_empty():
		return
	var key: String = "%s|%d" % [Game.region, Game.venues.size()]
	if key == _dis_key:
		return
	_dis_key = key
	if _dis_root != null and is_instance_valid(_dis_root):
		_dis_root.queue_free()
	_dis_root = Node3D.new()
	_dis_root.name = "IcMekanDis"
	add_child(_dis_root)
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var gl: SurfaceTool = SurfaceTool.new()
	gl.begin(Mesh.PRIMITIVE_TRIANGLES)
	var adet: int = 0
	var caps: Array = []
	for v in Game.venues:
		var t: String = ic_tur_of(v)
		if t == "":
			continue
		var c: Dictionary = _cerceve(v)
		var a: Vector2 = c["a"]
		var f: Vector2 = c["f"]
		if Game.tile_type((a + f * 6.0) * PX) != 3:      # kapının içerisi bina karosu değilse dış parça yok
			continue
		var md = TURLER[t].new()
		var cp: Array = md.dis(self, st, gl, v, a, f, c["r"])
		caps.append_array(cp)
		adet += 1
	Game.set_solids("ic_mekan_dis", caps)
	if adet == 0:
		return
	for pair in [[st, _mat], [gl, _glow]]:
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.mesh = (pair[0] as SurfaceTool).commit()
		mi.material_override = pair[1]
		mi.visibility_range_end = 140.0
		if pair[1] != _mat:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_dis_root.add_child(mi)


# Dış parça için yer yüksekliği (m) — sokak zemini.
func zemin_y(x: float, z: float) -> float:
	return TR3.at(x, z)
