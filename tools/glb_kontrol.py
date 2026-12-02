# v128 F1: .glb doğrulama (karakter fabrikası çıktısı ve elle eklenen modeller için).
# Kullanım: python3 tools/glb_kontrol.py [dosya.glb ...]   (verilmezse art/models/karakterler/*.glb)
# Denetler: başlık/parça uzunlukları, bufferView/accessor sınırları, indeks < köşe sayısı, JOINTS < eklem sayısı,
# ağırlık toplamı ≈ 1, inverseBindMatrices sayısı, eklem düğümlerinin tek ağaç oluşturması, boyut ≤ 2 MB.
import glob, json, os, struct, sys
import numpy as np

CT = {5120: np.int8, 5121: np.uint8, 5122: np.int16, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}
NC = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4, 'MAT4': 16}


def oku(yol):
	b = open(yol, 'rb').read()
	mag, ver, tot = struct.unpack_from('<III', b, 0)
	assert mag == 0x46546C67 and ver == 2, 'glTF başlığı yok'
	assert tot == len(b), 'toplam uzunluk %d ≠ dosya %d' % (tot, len(b))
	jl, jt = struct.unpack_from('<II', b, 12)
	assert jt == 0x4E4F534A, 'JSON parçası yok'
	gl = json.loads(b[20:20 + jl])
	o = 20 + jl
	bl, bt = struct.unpack_from('<II', b, o)
	assert bt == 0x004E4942, 'BIN parçası yok'
	return gl, b[o + 8:o + 8 + bl]


def acc(gl, binb, i):
	a = gl['accessors'][i]
	v = gl['bufferViews'][a['bufferView']]
	dt = CT[a['componentType']]; n = NC[a['type']]
	off = v.get('byteOffset', 0) + a.get('byteOffset', 0)
	ln = a['count'] * n * np.dtype(dt).itemsize
	assert off + ln <= v.get('byteOffset', 0) + v['byteLength'] <= len(binb), 'accessor %d taşıyor' % i
	return np.frombuffer(binb, dt, a['count'] * n, off).reshape(a['count'], n)


def kontrol(yol):
	hata = []
	try:
		gl, binb = oku(yol)
		assert gl['buffers'][0]['byteLength'] <= len(binb)
		if os.path.getsize(yol) > 2 * 1024 * 1024:
			hata.append('2 MB üstü')
		for m in gl['meshes']:
			for pr in m['primitives']:
				at = pr['attributes']
				P = acc(gl, binb, at['POSITION'])
				n = len(P)
				for k in at.values():
					assert len(acc(gl, binb, k)) == n, 'öznitelik sayısı farklı'
				if 'indices' in pr:
					I = acc(gl, binb, pr['indices'])
					if I.max() >= n:
						hata.append('indeks taşıyor')
					if I.size % 3:
						hata.append('üçgen sayısı tam değil')
				if 'JOINTS_0' in at:
					J = acc(gl, binb, at['JOINTS_0']); W = acc(gl, binb, at['WEIGHTS_0'])
					nj = len(gl['skins'][0]['joints'])
					if J.max() >= nj:
						hata.append('JOINTS eklem sayısını aşıyor')
					if np.abs(W.sum(1) - 1.0).max() > 0.01:
						hata.append('ağırlık toplamı 1 değil')
		for sk in gl.get('skins', []):
			ibm = acc(gl, binb, sk['inverseBindMatrices'])
			if len(ibm) != len(sk['joints']):
				hata.append('inverseBindMatrices sayısı')
			js = set(sk['joints'])
			ebeveyn = {}
			for i, nd in enumerate(gl['nodes']):
				for c in nd.get('children', []):
					if c in ebeveyn:
						hata.append('düğüm iki ebeveynli: %d' % c)
					ebeveyn[c] = i
			kok = [j for j in js if ebeveyn.get(j) not in js]
			if len(kok) != 1:
				hata.append('eklemler tek ağaç değil: kökler %s' % kok)
		ad = [nd.get('name', '') for nd in gl['nodes']]
		if len(set(ad)) != len(ad):
			hata.append('aynı adlı düğüm')
	except AssertionError as e:
		hata.append(str(e))
	return hata


if __name__ == '__main__':
	dosyalar = sys.argv[1:] or sorted(glob.glob(os.path.join(os.path.dirname(__file__), '..', 'art', 'models', 'karakterler', '*.glb')))
	kotu = 0
	for d in dosyalar:
		h = kontrol(d)
		print('%-24s %s' % (os.path.basename(d), 'tamam' if not h else 'HATA: ' + '; '.join(h)))
		kotu += bool(h)
	print('toplam %d hatalı' % kotu)
	sys.exit(1 if kotu else 0)
