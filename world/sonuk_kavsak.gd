extends RefCounted
# v259 D-OLAY2 (elektrik kesintisi devamı): ışığı sönmüş kavşakta sürücüler.
#  * Kesinti dairesindeki (traffic_lights SONUK_C/SONUK_R) sönük kavşağa gelen araç, durma çizgisinde 0.7-3.2 sn
#    durup "bakınır", sonra geçer. Böylece kavşakta herkes bir an duruyor, arkada kuyruk birikiyor, kimin önce
#    geçeceği belli değil; kavşak kilidi (kavsak_kilit.gd) içerideki araçla çarpışmayı yine önler.
#  * Bekleyen araçlar oyuncunun 50 m yakınındaysa ara sıra korna çalar, balon: "Işık yok diye yol senin mi oldu!"...
#  * Oyuncu el işaretiyle yönetiyorsa (kesinti_ek3d, TL.YONETILEN) o kavşak sönük sayılmaz: araçlar oyuncunun
#    düdüğüne (normal ışık döngüsüne) uyar, bekleme ve korna kalkar — yönetmenin farkı görünür.
#  * Yalnız kara araçları ("yol"/"kopru" hatları); acil araç, metrobüs, tramvay beklemez.
# KAPATMA: ENABLED = false → v249 davranışı (sönük kavşakta araçlar durmadan geçer).

const ENABLED: bool = true
const TL = preload("res://world/traffic_lights.gd")
const YOK: Vector2 = Vector2(1e9, 1e9)
const KORNA: Array = ["Işık yok diye yol senin mi oldu!", "Geç abi geç, ben bekliyorum zaten!", "Sağdan gelen önce! Hangi sağ?",
	"Kardeşim ya sen geç ya ben!", "DIIIT! Herkes bekleyince kimse geçmiyor!", "Bir zabıta yok mu şurada!",
	"Elektrik gitti, kural da mı gitti!", "Sinyal versene en azından!"]

static var _son_korna: int = 0


static func bekle(veh, v: Dictionary, pos: Vector2, dir: Vector2, delta: float) -> bool:
	if not ENABLED or TL.SONUK_R <= 0.0 or veh.lights == null or pos.distance_to(TL.SONUK_C) > TL.SONUK_R + 300.0:
		if v.has("sk_ok"):
			v.erase("sk_ok")
			v.erase("sk_j")
		return false
	var side_v: Vector2 = Vector2(-dir.y, dir.x)
	var hedef: Vector2 = YOK
	for j in veh.lights.junctions:
		var jp: Vector2 = j["p"]
		var rel: Vector2 = jp - pos
		if absf(rel.x) > 220.0 or absf(rel.y) > 220.0:
			continue
		var ahead: float = rel.dot(dir)
		if ahead > TL.STOP_R - 6.0 and ahead < TL.STOP_R + TL.STOP_WIN + 16.0 and absf(rel.dot(side_v)) < 90.0 and TL.sonuk(jp):
			hedef = jp
			break
	if hedef.x > 1e8:
		var ok0: Vector2 = v.get("sk_ok", YOK)
		if ok0.x < 1e8 and ok0.distance_to(pos) > 320.0:
			v.erase("sk_ok")                  # kavşaktan uzaklaştı: bir sonrakinde yine bekler
		return false
	var ok: Vector2 = v.get("sk_ok", YOK)
	if ok.distance_to(hedef) < 1.0:
		return false                          # bu kavşakta bakınmasını yaptı, geçiyor
	var jk: Vector2 = v.get("sk_j", YOK)
	if jk.distance_to(hedef) > 1.0:
		v["sk_j"] = hedef
		v["sk_t"] = randf_range(0.7, 3.2)
	var t: float = float(v.get("sk_t", 0.0)) - delta
	v["sk_t"] = t
	if t > 0.0:
		if veh.focus != null and pos.distance_to(veh.focus.position) < 400.0 and float(v.get("honk_cd", 0.0)) <= 0.0:
			var simdi: int = Time.get_ticks_msec()
			if simdi - _son_korna > 2600 and randf() < 0.35:
				_son_korna = simdi
				veh.honk.emit(pos, String(KORNA[randi() % KORNA.size()]))
			v["honk_cd"] = 3.0
		return true
	v["sk_ok"] = hedef
	v.erase("sk_j")
	return false
