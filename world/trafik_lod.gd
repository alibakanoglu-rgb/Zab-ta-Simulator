extends RefCounted
# v461 AKICILIK: trafik ayrıntı kademesi (LOD). Gerçek ölçekli İstanbul'da ~4.400 araç var; eskiden hepsi her karede
#  tam benzetiliyor (ışık, geçit, kuyruk, kavşak kilidi), 3D'de tek tek konumlanıyor ve taksi/dolmuş yazıları hepsini
#  tarıyordu. Şimdi:
#   * Odaktan (oyuncu ya da hayalet kamera) UZAK_PX ötedeki araçlar ADIM karede bir, yalnız yol boyunca kayar
#     (ışık/kuyruk yok: o mesafede görünmüyorlar). Yaklaşınca tam benzetime döner.
#   * vehicles.gd her kare YAKIN_PX içindeki araçları `yakin` listesine koyar; yakın araç arayan sistemler bunu tarar.
#   * world3d._update_vehicles uzak aracı bir kez gizler, her kare yeniden konumlamaz.
# Bağlar: world/vehicles.gd (_process), world3d/world3d.gd (_update_vehicles), world/dolmus.gd, world/taksi_el.gd.
# KAPATMA: ENABLED = false → v460 davranışı (her araç her kare tam).

const ENABLED: bool = true
const UZAK_PX: float = 3000.0       # 375 m: 3D'de araçlar zaten 255 m (CULL_M x 1,5) ötede çizilmiyor
const YAKIN_PX: float = 2800.0      # 350 m: taksi/dolmuş/durak taramaları için yeter (en büyüğü HAIL ~ 60 m)
const ADIM: int = 8                 # uzak araç kaç karede bir ilerler
const SINIF_S: float = 0.5          # v464: yakın/uzak sınıflaması kaç saniyede bir yenilenir


# Son bilinen konuma göre araç uzak mı? (_p yoksa henüz bilinmiyor: tam benzetilsin)
static func uzak(v: Dictionary, fp: Vector2) -> bool:
	var p = v.get("_p")
	if p == null:
		return false
	return (p as Vector2).distance_squared_to(fp) > UZAK_PX * UZAK_PX


# Uzak araç: kuyruk/ışık yok, yol boyunca ilerler, uçta döner. Park etmiş, durakta bekleyen araç yerinde kalır.
static func ilerlet(trf, v: Dictionary, p: Dictionary, dt: float) -> void:
	if bool(v.get("park", false)):
		return
	var hold: float = float(v.get("hold", 0.0))
	if hold > 0.0:
		v["hold"] = hold - dt
		return
	v["stopped"] = false
	var s: float = float(v["s"]) + float(v["dir"]) * float(v["speed"]) * dt
	var ln: float = float(p["len"])
	if (s > ln or s < 0.0) and bool(p.get("tek", false)):
		s = 0.0
	elif s > ln or s < 0.0:
		v["dir"] = -float(v["dir"])
		s = clampf(s, 0.0, ln)
	v["s"] = s
	v["_p"] = trf._sample(p, s)[0]


# Yakın araç listesi (yoksa tüm araçlar): taramalar için.
static func liste(trf) -> Array:
	if ENABLED and trf.get("yakin") != null and trf.focus != null:
		return trf.yakin
	return trf.vehicles


# v461: araba olmayan araçlar (otobüs, metrobüs, tramvay, vapur...): kapı/siluet katmanları her kare 4.400 aracı
#  süzmek yerine bu kısa listeyi tarar. Araç sayısı değişince ya da 2 sn'de bir yeniden kurulur.
static var _ozel: Array = []
static var _ozel_n: int = -1
static var _ozel_ms: int = 0


static func ozel(trf) -> Array:
	if not ENABLED:
		return trf.vehicles
	var now: int = Time.get_ticks_msec()
	if trf.vehicles.size() != _ozel_n or now - _ozel_ms > 2000:
		_ozel_n = trf.vehicles.size()
		_ozel_ms = now
		_ozel = []
		var bus: Rect2 = trf.BUS_SRC
		for v in trf.vehicles:
			var k: String = String(trf.paths[int(v["path"])]["kind"])
			if (k != "yol" and k != "kopru") or Rect2(v["src"]) == bus:
				_ozel.append(v)
	return _ozel
