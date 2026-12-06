#!/usr/bin/env python3
"""v343 D10b kalan: pazar yeri uğultusu + halı saha tezahüratı (sentez, harici kayıt yok; anlaşılır kelime yok).
Kullanım: python3 tools/kalabalik_sesi2.py
  sfx/pazar.wav       4 s döngü: kalabalık mırıltısı (kalabalik_sesi.py yöntemi, daha seyrek) + arada bir uzun,
                      perdesi inen "pazarcı bağırışı" (a/e/o formantlı uzatılmış ünlü, kelime değil) + kasa poşet hışırtısı.
  sfx/tezahurat.wav   2.4 s tek seferlik: 10-12 kişinin birden yükselen "oooo" sevinci + iki el çırpma dizisi, sönerek biter.
22050 Hz, mono, 16 bit.
"""
import wave
from pathlib import Path

import numpy as np

SR = 22050
KOK = Path(__file__).resolve().parent.parent
FORMANT = [(730, 1090), (270, 2290), (530, 1840), (570, 840), (300, 870), (440, 1020)]   # a i e o u ı (yaklaşık)


def bant_sabit(x, f, q):
	w0 = 2 * np.pi * f / SR
	al = np.sin(w0) / (2 * q)
	b0, b2 = al, -al
	a0, a1, a2 = 1 + al, -2 * np.cos(w0), 1 - al
	y = np.zeros_like(x)
	x1 = x2 = y1 = y2 = 0.0
	for i in range(len(x)):
		v = (b0 * x[i] + b2 * x2 - a1 * y1 - a2 * y2) / a0
		x2, x1 = x1, x[i]
		y2, y1 = y1, v
		y[i] = v
	return y


def mirilti(rng, N, t, kisi, siklik):
	top = np.zeros(N)
	for k in range(kisi):
		f0 = rng.uniform(105, 230)
		kaynak = np.sign(np.sin(2 * np.pi * f0 * t)) * 0.3 + rng.standard_normal(N) * 0.7
		fa, fb = FORMANT[k % len(FORMANT)]
		ses = bant_sabit(kaynak, fa, 4.0) + 0.6 * bant_sabit(kaynak, fb, 6.0)
		hece = rng.uniform(3.0, 6.0)
		zarf = np.clip(np.sin(2 * np.pi * hece * t + rng.uniform(0, 6.28)), 0, None) ** 1.5
		cumle = (np.sin(2 * np.pi * rng.uniform(0.15, 0.4) * t + rng.uniform(0, 6.28)) > siklik).astype(float)
		cumle = np.convolve(cumle, np.ones(800) / 800, mode="same")
		top += ses * zarf * cumle * rng.uniform(0.4, 1.0)
	return top


def bagiris(rng, N, bas, sure, f0, fm):
	# uzatılmış ünlü: perde f0'dan %25 aşağı süzülür, sonunda kısa titreme; formant fm (a/e/o)
	y = np.zeros(N)
	n = int(sure * SR)
	i0 = int(bas * SR)
	tt = np.arange(n) / SR
	perde = f0 * (1.0 - 0.25 * (tt / sure) ** 1.5) * (1 + 0.012 * np.sin(2 * np.pi * 5.5 * tt))
	faz = 2 * np.pi * np.cumsum(perde) / SR
	kaynak = np.sign(np.sin(faz)) * 0.6 + np.sin(2 * faz) * 0.3 + rng.standard_normal(n) * 0.25
	fa, fb = fm
	ses = bant_sabit(kaynak, fa, 5.0) + 0.7 * bant_sabit(kaynak, fb, 7.0)
	zarf = np.minimum(1.0, tt / 0.06) * np.minimum(1.0, (sure - tt) / 0.25)
	# iki hece: kısa ön hece + uzun ünlü ("Do-maaaa" havası, ama kelime yok)
	zarf *= np.where(tt < 0.12, 1.0, np.where(tt < 0.17, 0.25, 1.0))
	seg = ses * np.clip(zarf, 0, 1)
	son = min(N, i0 + n)
	y[i0:son] += seg[:son - i0]
	return y


def hisirti(rng, N, bas, sure):
	y = np.zeros(N)
	n = int(sure * SR)
	i0 = int(bas * SR)
	g = rng.standard_normal(n)
	g = g - np.convolve(g, np.ones(6) / 6, mode="same")   # tiz kısım
	tt = np.arange(n) / SR
	z = np.abs(np.sin(2 * np.pi * 7.0 * tt)) * np.minimum(1.0, (sure - tt) / 0.1)
	son = min(N, i0 + n)
	y[i0:son] += (g * z)[:son - i0]
	return y


def dongu_yaz(top, sure, gecis, ad, tavan):
	n = int(SR * sure)
	g = int(SR * gecis)
	d = top[:n].copy()
	r = np.linspace(0, 1, g)
	d[:g] = top[:g] * r + top[n:n + g] * (1 - r)
	d = d / (np.abs(d).max() + 1e-9) * tavan
	yaz(d, ad)


def yaz(d, ad):
	with wave.open(str(KOK / "sfx" / ad), "wb") as w:
		w.setnchannels(1)
		w.setsampwidth(2)
		w.setframerate(SR)
		w.writeframes((d * 32767).astype(np.int16).tobytes())
	print("%s %.2f s" % (ad, len(d) / SR))


def pazar():
	rng = np.random.default_rng(31)
	SURE, GECIS = 4.0, 0.8
	N = int(SR * (SURE + GECIS))
	t = np.arange(N) / SR
	top = mirilti(rng, N, t, 10, -0.1) * 0.8
	m = np.abs(top).max() + 1e-9
	b = bagiris(rng, N, 0.35, 1.15, 245.0, FORMANT[0]) + 0.7 * bagiris(rng, N, 2.3, 0.9, 205.0, FORMANT[3])
	b = b / (np.abs(b).max() + 1e-9) * m * 0.9
	h = hisirti(rng, N, 1.6, 0.35) + hisirti(rng, N, 3.4, 0.3)
	h = h / (np.abs(h).max() + 1e-9) * m * 0.18
	dongu_yaz(top + b + h, SURE, GECIS, "pazar.wav", 0.7)


def tezahurat():
	rng = np.random.default_rng(47)
	SURE = 2.4
	N = int(SR * SURE)
	t = np.arange(N) / SR
	top = np.zeros(N)
	for k in range(11):
		f0 = rng.uniform(120, 260)
		gir = rng.uniform(0.0, 0.18)
		perde = f0 * (1.0 + 0.35 * np.clip((t - gir) / 0.4, 0, 1)) * (1 - 0.15 * np.clip((t - 1.2) / 1.0, 0, 1))
		faz = 2 * np.pi * np.cumsum(perde) / SR
		kaynak = np.sign(np.sin(faz)) * 0.5 + rng.standard_normal(N) * 0.5
		fa, fb = FORMANT[3] if k % 3 else FORMANT[0]
		ses = bant_sabit(kaynak, fa, 3.5) + 0.6 * bant_sabit(kaynak, fb, 5.0)
		zarf = np.clip((t - gir) / 0.12, 0, 1) * np.clip((SURE - 0.2 - t) / 1.1, 0, 1) ** 1.3
		top += ses * zarf * rng.uniform(0.5, 1.0)
	m = np.abs(top).max() + 1e-9
	el = np.zeros(N)
	for i in range(7):
		bas = 1.05 + i * 0.17 + rng.uniform(-0.02, 0.02)
		i0 = int(bas * SR)
		n = int(0.03 * SR)
		if i0 + n < N:
			el[i0:i0 + n] += rng.standard_normal(n) * np.exp(-np.arange(n) / (0.006 * SR))
	el = el / (np.abs(el).max() + 1e-9) * m * 0.45
	d = top + el
	d = d / (np.abs(d).max() + 1e-9) * 0.8
	yaz(d, "tezahurat.wav")


if __name__ == "__main__":
	pazar()
	tezahurat()
