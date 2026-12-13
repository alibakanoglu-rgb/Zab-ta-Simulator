extends RefCounted
# v149 İ3b: Mekânda masa hayatı — mekan_ici3d.gd (ve alt sınıfı cay_bahcesi3d.gd) bunu `masa` olarak tutar.
#  * Oturma: boş sandalyenin yanında E → zabıta modeli (zabita_yedek) sandalyeye oturur, oyuncu gövdesi gizlenir.
#    Otururken E = mekânın menüsü masadan; çay söylersen çaycı masanın yanına gelir. W/A/S/D ile kalkarsın.
#    Otururken yavaş dinlenme: enerji 70'e kadar 30 sn'de +1.
#  * Masaya servis: çaycı/garson oyuncuya ya da el kaldıran müşteriye servis edince masaya gerçekten çay bardağı,
#    tabak, şiş tabağı, kahve fincanı ya da semaver konur (koltuk başına en çok 3, mekânda en çok 40 parça).
#  * Kapanış: son 20 dakikada garson boş masaların sandalyelerini tek tek masaların üstüne ters çevirir
#    (sandalyeler artık tek tek düğüm; oyun masaları ve dolu sandalyeler çevrilmez).
#  * v157 Gündüz toplama: boş koltuktaki bardak/tabak 60 sn'den eskiyse garson boş vaktinde gidip o masayı toplar
#    (oyuncunun oturduğu ve müşterili koltuklar dokunulmaz). KAPATMA (yalnız bu): TOPLA_ENABLED = false.
# KAPATMA: ENABLED = false → sandalyeler eski toplu mesh'e döner, oturma / masaya servis / çevirme olmaz (v148 davranışı).

const ENABLED: bool = true
const KR = preload("res://world3d/karakter3d.gd")
const VM = preload("res://world3d/vehicle_mesh.gd")
const PX: float = 8.0
const OTUR_MESAFE: float = 1.0
const EN_COK_ESYA: int = 40
const TOPLA_ENABLED: bool = true
const TOPLA_SN: float = 60.0

var oturdu: int = -1                         # mk._seats indeksi (oturulmuyorsa −1)
var _pm: Dictionary = {}                     # oturan zabıta modelinin karakter durumu
var _kalk_p: Vector2 = Vector2.ZERO          # oturmadan önceki konum (px)
var _tus: bool = false                       # oturduktan sonra yön tuşları bir kez bırakıldı mı
var _dinlen: float = 0.0
var _esya: Array = []                        # [{"n": Node3D, "s": koltuk}]
var _is_i: int = -1                          # kapanışta garsonun gittiği sandalye
var _topla_i: int = -1                       # v157: gündüz artık toplamaya gidilen koltuk
var _mesh: Dictionary = {}                   # önbellek: sandalye / eşya mesh'leri
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _init() -> void:
	_rng.randomize()


func temizle() -> void:
	oturdu = -1
	_pm = {}
	_esya.clear()
	_is_i = -1
	_topla_i = -1


# Oyuncu gövdesi gizlensin mi (world3d._update_player)
func gizle() -> bool:
	return oturdu >= 0 and not _pm.is_empty()


# ---------- sandalyeler ----------
# mekan_ici3d._masa her sandalye için çağırır; dönen sözlük koltuk kaydına eklenir.
func sandalye(mk, cp: Vector2, yaw: float, tabure: bool, sc: Color, nrm: Vector2, mc: Vector2) -> Dictionary:
	if mk._root == null:
		return {}
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = _sandalye_mesh(mk, tabure, sc)
	mi.material_override = mk._mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.transform = Transform3D(Basis(Vector3.UP, yaw), Vector3(cp.x, 0.0, cp.y))
	mk._root.add_child(mi)
	return {"sn": mi, "cp": cp, "nrm": nrm, "mc": mc, "cyaw": yaw, "ters": false}


func _sandalye_mesh(mk, tabure: bool, sc: Color) -> ArrayMesh:
	var k: String = "s_%s_%s" % [str(tabure), sc.to_html()]
	if _mesh.has(k):
		return _mesh[k]
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	mk._sandalye(st, 0.0, 0.0, 0.0, tabure, sc)     # yaw 0: sırtlık +z (masadan uzak), düğüm yaw ile döner
	var m: ArrayMesh = st.commit()
	_mesh[k] = m
	return m


func _cevir(s: Dictionary) -> void:
	var n: MeshInstance3D = s.get("sn")
	if n == null or not is_instance_valid(n):
		return
	s["ters"] = true
	# masa kenarına doğru 0,52 m: oturak masanın üstünde (y 0,76), sırtlık masa kenarından aşağı sarkar
	var cp: Vector2 = s["cp"]
	var nrm: Vector2 = s["nrm"]
	var c: Vector2 = cp - nrm * 0.52
	var b: Basis = Basis(Vector3.UP, float(s["cyaw"])) * Basis(Vector3(0, 0, 1), PI)
	n.transform = Transform3D(b, Vector3(c.x, 1.23, c.y))


func _dolu(mk, i: int) -> bool:
	var hp: Vector3 = mk._seats[i]["p"]
	var sp: Vector2 = Vector2(hp.x, hp.z)
	for e in mk._npc:
		if sp.distance_to(e["p"]) < 0.2:
			return true
	return false


# Masada iki eksende de sandalye varsa (ör. dört yanlı masa) yalnız n/s yanındakiler çevrilir; yoksa iç içe geçerler.
func _eksen_disi(mk, i: int) -> bool:
	var s: Dictionary = mk._seats[i]
	var nrm: Vector2 = s["nrm"]
	if absf(nrm.y) > 0.5:
		return false
	var mc: Vector2 = s["mc"]
	for s2 in mk._seats:
		if s2.has("nrm") and (s2["mc"] as Vector2).distance_to(mc) < 0.05 and absf((s2["nrm"] as Vector2).y) > 0.5:
			return true
	return false


func _cevrilebilir(mk, i: int) -> bool:
	if i < 0 or i >= mk._seats.size():
		return false
	var s: Dictionary = mk._seats[i]
	if not s.has("sn") or bool(s.get("ters", false)) or i == oturdu or String(s.get("oyun", "")) != "":
		return false
	return not _dolu(mk, i) and not _eksen_disi(mk, i)


# ---------- oturma ----------
func yakin_bos(mk, lp: Vector2) -> int:
	if oturdu >= 0:
		return -1
	var en: int = -1
	var bd: float = OTUR_MESAFE
	for i in range(mk._seats.size()):
		var s: Dictionary = mk._seats[i]
		if bool(s.get("ters", false)):
			continue
		var hp: Vector3 = s["p"]
		var dd: float = lp.distance_to(Vector2(hp.x, hp.z))
		if dd < bd and not _dolu(mk, i):
			bd = dd
			en = i
	if en < 0:
		return -1
	for e in mk._npc:
		if lp.distance_to(e["p"]) < bd:
			return -1                            # müşteri daha yakın: E onunla sohbet
	return en


func otur(mk, i: int) -> void:
	var m = mk._wd.main
	var s: Dictionary = mk._seats[i]
	var hp: Vector3 = s["p"]
	_kalk_p = m.player.position
	oturdu = i
	_tus = false
	_dinlen = 0.0
	m.player.position = mk._dunya(Vector2(hp.x, hp.z)) * PX
	_pm = mk._model(preload("res://world3d/kahraman_model.gd").model_adi(String(Game.hero_sprite)))   # v159: bölüm kahramanı
	if not _pm.is_empty():
		var b: Basis = Basis(Vector3.UP, float(s["yaw"]))
		(_pm["n"] as Node3D).transform = Transform3D(b, hp - b * Vector3(_pm["hips0"]))
		_pm["el"] = ""
		KR.poz(_pm, "koltuk", float(mk._t), 0.7)
	var l: Dictionary = {
		"kahvehane": "Boş bir sandalyeye ilistin. Yan masadaki amca gazetenin üstünden baktı, başıyla onayladı.",
		"bahce": "Çınarın gölgesinde bir masaya kuruldun. Çaycı da, %s seni gördü." % ("martılar da" if bool(mk.get("_deniz")) else "güvercinler de"),
		"lokanta": "Masaya oturdun. Garson sen daha yerleşmeden ekmek sepetini koydu.",
		"ocakbasi": "Ocağı gören bir yere oturdun. Közün sıcağı yüzüne vurdu.",
		"borekci": "Mermer masaya oturdun. Börek kokusu masaya senden önce oturmuştu."}
	Game.toast.emit("%s (E: masadan sipariş · yürü: kalk)" % String(l.get(mk.tip, "Oturdun.")))


func kalk(mk, sessiz: bool = false) -> void:
	if oturdu < 0:
		return
	oturdu = -1
	if not _pm.is_empty():
		var n: Node3D = _pm["n"]
		if is_instance_valid(n):
			n.queue_free()
	_pm = {}
	mk._wd.main.player.position = _kalk_p
	if not sessiz:
		var l: Array = ["Kalktın; sandalye gıcırdayarak uğurladı.", "Kalktın. Yan masadan \"Kalkıyor musun zabıta bey?\" diye soran oldu, cevap beklemedi.",
			"Masadan kalktın, peçeteyi katlayıp bıraktın. Eski usul."]
		Game.toast.emit(String(l[_rng.randi() % l.size()]))


# Çaycının oturan oyuncuya geleceği yer: sandalyenin yanı.
func yan_nokta(mk) -> Vector2:
	var s: Dictionary = mk._seats[oturdu]
	var hp: Vector3 = s["p"]
	var sp: Vector2 = Vector2(hp.x, hp.z)
	var dv: Vector2 = (s["m"] as Vector2) - sp
	var dir: Vector2 = dv.normalized() if dv.length() > 0.01 else Vector2(0, 1)
	var tan0: Vector2 = Vector2(dir.y, -dir.x)
	var q: Vector2 = sp + tan0 * 0.55 - dir * 0.1
	if q.x < mk._x0 + 0.3 or q.x > mk._x1 - 0.3:
		q = sp - tan0 * 0.55 - dir * 0.1
	return q


func hud(mk) -> Dictionary:
	return {"prompt": String(mk._v.get("n", "")), "prompt_sub": "Masadasın — E: sipariş / menü · yürü: kalk", "prompt_key": "E"}


# Kare başı (mk._process): oturma pozu, kalkma, dinlenme.
func adim(mk, delta: float) -> void:
	if oturdu < 0:
		return
	if oturdu >= mk._seats.size():
		temizle()
		return
	var m = mk._wd.main
	if not _pm.is_empty():
		KR.poz(_pm, "koltuk", float(mk._t), 0.7)
	var mv: bool = (m.last_move as Vector2).length() > 0.01
	if not mv:
		_tus = true
	elif _tus:
		kalk(mk)
		return
	_dinlen += delta
	if _dinlen >= 30.0:
		_dinlen = 0.0
		if Game.energy < 70:
			Game.energy = mini(70, Game.energy + 1)
			Game.stats_changed.emit()


# ---------- masaya servis ----------
func _tur_of(mk, t: String) -> String:
	var l: String = t.to_lower()
	if l.contains("semaver"):
		return "semaver"
	if l.contains("kahve"):
		return "fincan"
	if l.contains("enerji +"):
		return "sis" if mk.tip == "ocakbasi" else "tabak"
	return ""


# Otururken açılan menüde yiyecek/içecek seçenekleri: ödeme olursa masaya eşya konur.
func sarmala(mk, opts: Array) -> Array:
	if oturdu < 0:
		return opts
	var r: Array = []
	for o in opts:
		var d: Dictionary = (o as Dictionary).duplicate()
		var tur: String = _tur_of(mk, String(d.get("t", "")))
		if tur != "" and d.has("cb"):
			var cb: Callable = d["cb"]
			d["cb"] = _sarili.bind(mk, cb, tur)
		r.append(d)
	return r


func _sarili(mk, cb: Callable, tur: String) -> void:
	var once: int = Game.money
	cb.call()
	if Game.money < once and oturdu >= 0 and mk._root != null:
		esya_ekle(mk, oturdu, tur)
		if (tur == "fincan" or tur == "semaver") and not _pm.is_empty():
			_pm["el"] = "cay"


# Çaycı oyuncunun çayını getirdi (mekan_ici3d._garson_adim).
func oyuncu_servis(mk) -> void:
	if oturdu < 0:
		return
	esya_ekle(mk, oturdu, "cay")
	if not _pm.is_empty():
		_pm["el"] = "cay"


# Garson el kaldıran müşteriye servis etti.
func npc_servis(mk, ni: int) -> void:
	if ni < 0 or ni >= mk._npc.size():
		return
	var p: Vector2 = mk._npc[ni]["p"]
	for i in range(mk._seats.size()):
		var hp: Vector3 = mk._seats[i]["p"]
		if p.distance_to(Vector2(hp.x, hp.z)) < 0.2:
			var tur: String = "cay"
			if mk.tip == "lokanta" or mk.tip == "borekci":
				tur = "tabak"
			elif mk.tip == "ocakbasi":
				tur = "sis"
			esya_ekle(mk, i, tur)
			return


func esya_ekle(mk, si: int, tur: String) -> void:
	if mk._root == null or si < 0 or si >= mk._seats.size():
		return
	var s: Dictionary = mk._seats[si]
	var hp: Vector3 = s["p"]
	var sp: Vector2 = Vector2(hp.x, hp.z)
	var dv: Vector2 = (s["m"] as Vector2) - sp
	if dv.length() < 0.01:
		return
	var dir: Vector2 = dv.normalized()
	var tan0: Vector2 = Vector2(dir.y, -dir.x)
	var ust: float = float(s.get("ust", 0.75))
	var bar: bool = ust > 0.9
	# aynı koltuktaki önceki eşyalar: yana kaydır; 3'ten fazlaysa en eskisi kalkar
	var ayni: Array = []
	for e in _esya:
		if int(e["s"]) == si:
			ayni.append(e)
	if ayni.size() >= 3:
		_sil(ayni[0])
		ayni.remove_at(0)
	if _esya.size() >= EN_COK_ESYA:
		_sil(_esya[0])
	var kay: float = -0.12 + 0.13 * float(ayni.size())
	var q: Vector2 = sp + dir * (0.6 if bar else 0.44) + tan0 * kay
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = _esya_mesh(tur)
	mi.material_override = mk._mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.transform = Transform3D(Basis(Vector3.UP, float(s["yaw"]) + _rng.randf_range(-0.15, 0.15)), Vector3(q.x, ust + 0.004, q.y))
	mk._root.add_child(mi)
	_esya.append({"n": mi, "s": si, "t": float(mk._t)})


func _sil(e: Dictionary) -> void:
	var n: Node3D = e["n"]
	if is_instance_valid(n):
		n.queue_free()
	_esya.erase(e)


func _esya_mesh(tur: String) -> ArrayMesh:
	if _mesh.has(tur):
		return _mesh[tur]
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var beyaz: Color = Color(0.94, 0.94, 0.92)
	var gumus: Color = Color(0.75, 0.76, 0.78)
	match tur:
		"cay":
			VM.box(st, Vector3(0, 0.005, 0), Vector3(0.1, 0.01, 0.1), beyaz)
			VM.box(st, Vector3(0, 0.055, 0), Vector3(0.05, 0.09, 0.05), Color(0.62, 0.16, 0.05))
			VM.box(st, Vector3(0.035, 0.012, 0.0), Vector3(0.05, 0.004, 0.01), gumus)       # kaşık
		"fincan":
			VM.box(st, Vector3(0, 0.005, 0), Vector3(0.11, 0.01, 0.11), beyaz)
			VM.box(st, Vector3(0, 0.04, 0), Vector3(0.065, 0.06, 0.065), beyaz)
			VM.box(st, Vector3(0, 0.071, 0), Vector3(0.05, 0.004, 0.05), Color(0.22, 0.12, 0.06))
			VM.box(st, Vector3(0.045, 0.012, 0.03), Vector3(0.03, 0.02, 0.03), Color(0.95, 0.55, 0.6))   # lokum
		"tabak":
			VM.box(st, Vector3(0, 0.007, 0), Vector3(0.26, 0.014, 0.26), beyaz)
			VM.box(st, Vector3(-0.02, 0.026, 0), Vector3(0.16, 0.026, 0.14), Color(0.72, 0.38, 0.16))
			VM.box(st, Vector3(0.06, 0.022, 0.06), Vector3(0.08, 0.018, 0.06), Color(0.96, 0.94, 0.86))   # pilav
			VM.box(st, Vector3(0.2, 0.02, -0.04), Vector3(0.08, 0.04, 0.12), Color(0.85, 0.68, 0.42))     # ekmek
			VM.box(st, Vector3(-0.16, 0.004, 0), Vector3(0.015, 0.006, 0.17), gumus)                      # çatal
		"sis":
			VM.box(st, Vector3(0, 0.007, 0), Vector3(0.42, 0.014, 0.2), beyaz)
			VM.box(st, Vector3(0, 0.016, 0), Vector3(0.36, 0.004, 0.16), Color(0.9, 0.78, 0.55))           # lavaş
			VM.box(st, Vector3(0, 0.032, -0.02), Vector3(0.3, 0.03, 0.04), Color(0.45, 0.22, 0.1))         # kebap
			VM.box(st, Vector3(0.12, 0.034, 0.05), Vector3(0.05, 0.04, 0.05), Color(0.78, 0.12, 0.08))     # közlenmiş domates
			VM.box(st, Vector3(-0.1, 0.028, 0.05), Vector3(0.1, 0.02, 0.025), Color(0.2, 0.45, 0.12))      # biber
			VM.box(st, Vector3(0.24, 0.024, -0.06), Vector3(0.07, 0.03, 0.07), Color(0.95, 0.95, 0.95))    # ayran
		"semaver":
			VM.box(st, Vector3(0, 0.02, 0), Vector3(0.18, 0.04, 0.18), gumus)
			VM.box(st, Vector3(0, 0.2, 0), Vector3(0.14, 0.32, 0.14), gumus)
			VM.box(st, Vector3(0, 0.38, 0), Vector3(0.1, 0.04, 0.1), Color(0.6, 0.6, 0.62))
			VM.box(st, Vector3(0, 0.44, 0), Vector3(0.09, 0.08, 0.09), beyaz)                           # demlik
			VM.box(st, Vector3(0.08, 0.12, 0), Vector3(0.05, 0.015, 0.015), Color(0.2, 0.2, 0.2))       # musluk
			for k in range(2):
				var z: float = -0.08 + 0.16 * float(k)
				VM.box(st, Vector3(0.18, 0.005, z), Vector3(0.1, 0.01, 0.1), beyaz)
				VM.box(st, Vector3(0.18, 0.055, z), Vector3(0.05, 0.09, 0.05), Color(0.62, 0.16, 0.05))
		_:
			VM.box(st, Vector3(0, 0.01, 0), Vector3(0.1, 0.02, 0.1), beyaz)
	var m: ArrayMesh = st.commit()
	_mesh[tur] = m
	return m


# ---------- kapanış: sandalyeleri masaya çevir ----------
func _kapanista(mk) -> bool:
	if mk.tip == "" or not mk._acik(mk.tip):
		return false
	var kap: float = float(mk.kapanis_saati())
	var h: float = Game.hour()
	if kap > 24.0 and h < 12.0:
		h += 24.0
	return kap - h < 0.34


func garson_isi(mk) -> bool:
	if mk._garson.is_empty():
		_is_i = -1
		_topla_i = -1
		return false
	if not _kapanista(mk):
		_is_i = -1
		return _topla_var(mk)
	_topla_i = -1
	if _cevrilebilir(mk, _is_i):
		return true
	_is_i = -1
	var gp: Vector2 = mk._garson["p"]
	var bd: float = 1e9
	for i in range(mk._seats.size()):
		if not _cevrilebilir(mk, i):
			continue
		var dd: float = gp.distance_to(mk._seats[i]["cp"])
		if dd < bd:
			bd = dd
			_is_i = i
	return _is_i >= 0


func garson_hedefi(mk) -> Vector2:
	var hi: int = _is_i
	if hi < 0:
		hi = _topla_i
	if hi < 0 or hi >= mk._seats.size():
		return mk._garson["p"]
	var s: Dictionary = mk._seats[hi]
	if not s.has("cp") or not s.has("nrm"):
		var hp: Vector3 = s["p"]
		return Vector2(clampf(hp.x, mk._x0 + 0.3, mk._x1 - 0.3), hp.z)
	var q: Vector2 = (s["cp"] as Vector2) + (s["nrm"] as Vector2) * 0.35
	return Vector2(clampf(q.x, mk._x0 + 0.3, mk._x1 - 0.3), q.y)


func garson_vardi(mk) -> void:
	var g: Dictionary = mk._garson
	g["bekle"] = 0.9
	if _is_i < 0 and _topla_i >= 0:
		_topla(mk)
		return
	if _is_i < 0 or _is_i >= mk._seats.size():
		_is_i = -1
		return
	var mc: Vector2 = mk._seats[_is_i]["mc"]
	var n: int = 0
	for i in range(mk._seats.size()):
		var s: Dictionary = mk._seats[i]
		if s.has("mc") and (s["mc"] as Vector2).distance_to(mc) < 0.05 and _cevrilebilir(mk, i):
			_cevir(s)
			n += 1
	# o masanın eşyaları da toplanır
	for e in _esya.duplicate():
		var es: Dictionary = mk._seats[int(e["s"])]
		if es.has("mc") and (es["mc"] as Vector2).distance_to(mc) < 0.05 and int(e["s"]) != oturdu and not _dolu(mk, int(e["s"])):
			_sil(e)
	_is_i = -1
	if n > 0 and _rng.randf() < 0.35:
		var l: Array = ["Hadi bakalım, sandalyeler masaya!", "Yarın erkenden açıyoruz abi.", "Paspas geliyor, ayaklar yukarı!"]
		mk._balon({"p": g["p"], "ayakta": true}, String(l[_rng.randi() % l.size()]))


# ---------- v157: gündüz boş masaların artıklarını toplama ----------
func _artik(mk, si: int) -> bool:
	return si >= 0 and si < mk._seats.size() and si != oturdu and not _dolu(mk, si)


func _ayni_masa(mk, a: int, b: int) -> bool:
	if a == b:
		return true
	var sa: Dictionary = mk._seats[a]
	var sb: Dictionary = mk._seats[b]
	return sa.has("mc") and sb.has("mc") and (sa["mc"] as Vector2).distance_to(sb["mc"]) < 0.05


func _topla_var(mk) -> bool:
	if not TOPLA_ENABLED:
		_topla_i = -1
		return false
	if _topla_i >= 0:
		for e in _esya:
			if _ayni_masa(mk, int(e["s"]), _topla_i) and _artik(mk, int(e["s"])):
				return true
		_topla_i = -1
	var simdi: float = float(mk._t)
	for e in _esya:
		var si: int = int(e["s"])
		if simdi - float(e.get("t", simdi)) > TOPLA_SN and _artik(mk, si):
			_topla_i = si
			return true
	return false


func _topla(mk) -> void:
	var n: int = 0
	if _topla_i < mk._seats.size():
		for e in _esya.duplicate():
			var si: int = int(e["s"])
			if _ayni_masa(mk, si, _topla_i) and _artik(mk, si):
				_sil(e)
				n += 1
	_topla_i = -1
	if n > 0 and _rng.randf() < 0.3:
		var l: Array = ["Şunları bir alayım.", "Masa temiz, buyurun oturun!", "Bardaklar mutfağa!", "Bu masa boşaldı, silelim bari."]
		mk._balon({"p": mk._garson["p"], "ayakta": true}, String(l[_rng.randi() % l.size()]))
