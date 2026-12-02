extends RefCounted
# v164 G3c: Mekân içinde garson/çaycı masaların içinden geçmesin diye basit yol bulma.
# Oda yerel x-z düzleminde 0.25 m'lik ızgara; mekan_ici3d._blocks (masa, tezgâh, ocak, sütun...) bir pay
# büyütülerek kapalı sayılır. Hedef görünürse doğrudan gidilir; görünmüyorsa 8 komşulu BFS + ip çekme
# (string pulling) ile birkaç ara nokta. Yol hedef değişince ya da 1.5 sn'de bir yeniden hesaplanır.
# Bağ: mekan_ici3d.yol_noktasi() (_garson_adim ve mekan_sahne3d.garson_adim kullanır), _bos() → sifirla().
# KAPATMA: ENABLED = false → garson eskisi gibi hedefe düz yürür.

const ENABLED: bool = true
const H: float = 0.25                       # hücre (m)
const PAY: float = 0.18                     # engellerin çevresine bırakılan pay (garson gövdesi)
const UC_TOLERANS: float = 0.4              # uç noktaların bu kadar yakınındaki engel görüş kontrolünde sayılmaz
const YENILE: float = 1.5

var _hazir: bool = false
var _w: int = 0
var _h: int = 0
var _ox: float = 0.0
var _oz: float = 0.0
var _acik: PackedByteArray = PackedByteArray()
var _yol: PackedVector2Array = PackedVector2Array()
var _hedef: Vector2 = Vector2(1.0e9, 1.0e9)
var _sayac: float = 0.0


func sifirla() -> void:
	_hazir = false
	_yol = PackedVector2Array()
	_hedef = Vector2(1.0e9, 1.0e9)


func kur(x0: float, x1: float, z0: float, z1: float, blocks: Array) -> void:
	_ox = x0
	_oz = z0
	_w = maxi(1, int(ceil((x1 - x0) / H)))
	_h = maxi(1, int(ceil((z1 - z0) / H)))
	_acik.resize(_w * _h)
	var buyuk: Array = []
	for b in blocks:
		buyuk.append((b as Rect2).grow(PAY))
	for j in range(_h):
		for i in range(_w):
			var c: Vector2 = Vector2(_ox + (float(i) + 0.5) * H, _oz + (float(j) + 0.5) * H)
			var ok: bool = c.x > x0 + 0.25 and c.x < x1 - 0.25 and c.y > z0 + 0.25 and c.y < z1 - 0.25
			if ok:
				for r in buyuk:
					if (r as Rect2).has_point(c):
						ok = false
						break
			_acik[j * _w + i] = 1 if ok else 0
	_hazir = true
	_yol = PackedVector2Array()
	_hedef = Vector2(1.0e9, 1.0e9)


func hazir() -> bool:
	return _hazir


# p'den hedefe giderken şu an yönelinecek nokta.
func nokta(p: Vector2, hedef: Vector2, delta: float) -> Vector2:
	if not ENABLED or not _hazir:
		return hedef
	_sayac -= delta
	if hedef.distance_to(_hedef) > 0.3 or _sayac <= 0.0:
		_hedef = hedef
		_sayac = YENILE
		_yol = _bul(p, hedef)
	while _yol.size() > 1 and p.distance_to(_yol[0]) < 0.12:
		_yol.remove_at(0)
	if _yol.is_empty():
		return hedef
	return _yol[0]


func _hucre(q: Vector2) -> Vector2i:
	return Vector2i(int(floor((q.x - _ox) / H)), int(floor((q.y - _oz) / H)))


func _merkez(c: Vector2i) -> Vector2:
	return Vector2(_ox + (float(c.x) + 0.5) * H, _oz + (float(c.y) + 0.5) * H)


func _acik_mi(c: Vector2i) -> bool:
	if c.x < 0 or c.y < 0 or c.x >= _w or c.y >= _h:
		return false
	return _acik[c.y * _w + c.x] == 1


# En yakın açık hücre (6 hücre yarıçapında halka halka); yoksa (-1,-1).
func _yakin_acik(q: Vector2) -> Vector2i:
	var c: Vector2i = _hucre(q)
	if _acik_mi(c):
		return c
	var en: Vector2i = Vector2i(-1, -1)
	var en_d: float = 1.0e9
	for r in range(1, 7):
		for dj in range(-r, r + 1):
			for di in range(-r, r + 1):
				if maxi(absi(di), absi(dj)) != r:
					continue
				var k: Vector2i = Vector2i(c.x + di, c.y + dj)
				if _acik_mi(k):
					var dd: float = _merkez(k).distance_squared_to(q)
					if dd < en_d:
						en_d = dd
						en = k
		if en.x >= 0:
			return en
	return en


# a→b doğrusu açık hücrelerden mi geçiyor (uçlara çok yakın kısımlar sayılmaz)?
func _gorur(a: Vector2, b: Vector2) -> bool:
	var L: float = a.distance_to(b)
	if L < 0.01:
		return true
	var n: int = int(ceil(L / 0.1))
	for k in range(1, n):
		var q: Vector2 = a.lerp(b, float(k) / float(n))
		if q.distance_to(a) < UC_TOLERANS or q.distance_to(b) < UC_TOLERANS:
			continue
		if not _acik_mi(_hucre(q)):
			return false
	return true


func _bul(p: Vector2, hedef: Vector2) -> PackedVector2Array:
	var sonuc: PackedVector2Array = PackedVector2Array()
	if _gorur(p, hedef):
		sonuc.append(hedef)
		return sonuc
	var bas: Vector2i = _yakin_acik(p)
	var son: Vector2i = _yakin_acik(hedef)
	if bas.x < 0 or son.x < 0:
		sonuc.append(hedef)
		return sonuc
	var n: int = _w * _h
	var ata: PackedInt32Array = PackedInt32Array()
	ata.resize(n)
	ata.fill(-1)
	var bi: int = bas.y * _w + bas.x
	var si: int = son.y * _w + son.x
	ata[bi] = bi
	var kuyruk: PackedInt32Array = PackedInt32Array([bi])
	var okunan: int = 0
	var bulundu: bool = bi == si
	while okunan < kuyruk.size() and not bulundu:
		var cur: int = kuyruk[okunan]
		okunan += 1
		var cx: int = cur % _w
		var cy: int = int(float(cur) / float(_w))
		for dj in range(-1, 2):
			for di in range(-1, 2):
				if di == 0 and dj == 0:
					continue
				var k: Vector2i = Vector2i(cx + di, cy + dj)
				if not _acik_mi(k):
					continue
				if di != 0 and dj != 0 and (not _acik_mi(Vector2i(cx + di, cy)) or not _acik_mi(Vector2i(cx, cy + dj))):
					continue                   # köşeden kesme
				var ki: int = k.y * _w + k.x
				if ata[ki] != -1:
					continue
				ata[ki] = cur
				if ki == si:
					bulundu = true
				kuyruk.append(ki)
	if not bulundu:
		sonuc.append(hedef)
		return sonuc
	# hücre zinciri (sondan başa)
	var zincir: PackedVector2Array = PackedVector2Array()
	var c: int = si
	var guvenlik: int = 0
	while c != bi and guvenlik < n:
		zincir.append(_merkez(Vector2i(c % _w, int(float(c) / float(_w)))))
		c = ata[c]
		guvenlik += 1
	zincir.reverse()
	zincir.append(hedef)
	# ip çekme: bulunduğun noktadan görülebilen en uzak noktaya atla
	var cur_p: Vector2 = p
	var i: int = 0
	while i < zincir.size():
		var en: int = i
		for k in range(zincir.size() - 1, i - 1, -1):
			if _gorur(cur_p, zincir[k]):
				en = k
				break
		sonuc.append(zincir[en])
		cur_p = zincir[en]
		i = en + 1
	return sonuc
