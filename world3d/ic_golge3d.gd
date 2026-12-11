extends RefCounted
# v420 G-GRAFİK kalan "iç mekân lambalarında gölge" (gerçekçilik): mekân içinde (dükkân, kahvehane, cami...) Yüksek
# gölge kalitesinde oyuncuya en yakın 1 tavan lambası, Ultra'da en yakın 2 lamba gerçek gölge atar (masa, sandalye,
# tezgâh, insanlar yere ve duvara gölge düşürür). Çift paraboloit gölge (küp haritadan ucuz), sapma 0.06.
# Lamba seçimi 0.25 sn'de bir; yeni lamba eskisinden %25'ten fazla yakın değilse değişmez (gölge pırpır etmesin).
# Düşük/Orta'da ve dışarıda hiçbir iç lamba gölge atmaz (FPS bütçesi).
# Bağlantı: golge_kalite3d._process tek satır. KAPATMA: ENABLED = false.

const ENABLED: bool = true
const HISTEREZ: float = 0.75

static var _secili: Array = []


static func guncelle(w, q: int, ic: bool) -> void:
	if not ENABLED:
		return
	var lights: Array = []
	if ic and w.mekan != null and bool(w.mekan.inside):
		lights = w.mekan._lights
	var n: int = 0
	if not lights.is_empty() and q >= 2:
		n = 2 if q >= 3 else 1
	if n == 0:
		_kapat()
		return
	var pp: Vector3 = w.player_root.global_position + Vector3(0, 1.0, 0)
	var sirali: Array = []
	for l in lights:
		var ol: OmniLight3D = l as OmniLight3D
		if ol == null or not is_instance_valid(ol) or not ol.is_inside_tree():
			continue
		sirali.append([ol.global_position.distance_to(pp), ol])
	sirali.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	var yeni: Array = []
	for i in mini(n, sirali.size()):
		yeni.append(sirali[i][1])
	# histerezis: eski seçili hâlâ geçerli ve yeni adaydan çok uzak değilse kalsın
	if _secili.size() == yeni.size() and not yeni.is_empty():
		var degis: bool = false
		for i in yeni.size():
			var eski = _secili[i]
			if eski == null or not is_instance_valid(eski) or not lights.has(eski):
				degis = true
				break
			var de: float = (eski as OmniLight3D).global_position.distance_to(pp)
			var dy: float = (yeni[i] as OmniLight3D).global_position.distance_to(pp)
			if dy < de * HISTEREZ:
				degis = true
		if not degis:
			return
	_kapat()
	for l2 in yeni:
		var o: OmniLight3D = l2
		o.shadow_enabled = true
		o.shadow_bias = 0.06
		o.shadow_normal_bias = 1.2
		o.omni_shadow_mode = OmniLight3D.SHADOW_DUAL_PARABOLOID
		_secili.append(o)


static func _kapat() -> void:
	for l in _secili:
		if l != null and is_instance_valid(l):
			(l as OmniLight3D).shadow_enabled = false
	_secili.clear()
