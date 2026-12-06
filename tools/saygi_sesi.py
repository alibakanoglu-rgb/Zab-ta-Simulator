#!/usr/bin/env python3
"""v356 D-GRAFİK kalan "10 Kasım 09.05 siren sesi" (sentez, harici kayıt yok).
Kullanım: python3 tools/saygi_sesi.py
  sfx/saygi_siren.wav   şehrin dört bir yanından gelen sabit tonlu sirenler (uzak, yankılı koro), 12 s, dikişsiz döngü
  sfx/vapur_duduk.wav   uzaktan kalın vapur düdüğü (iki uzun), 5 s
22050 Hz, mono, 16 bit.
"""
import wave
from pathlib import Path

import numpy as np

SR = 22050
KOK = Path(__file__).resolve().parent.parent
rng = np.random.default_rng(1938)


def yaz(ad, x, tepe=0.8, kenar=True):
	x = x / (np.abs(x).max() + 1e-9) * tepe
	if kenar:
		n = int(SR * 0.02)
		x[:n] *= np.linspace(0, 1, n)
		x[-n * 4:] *= np.linspace(1, 0, n * 4)
	d = (x * 32767).astype(np.int16)
	with wave.open(str(KOK / "sfx" / ad), "wb") as w:
		w.setnchannels(1)
		w.setsampwidth(2)
		w.setframerate(SR)
		w.writeframes(d.tobytes())
	print(ad, "%.2f s" % (len(x) / SR))


def alcak(x, a):
	# tek kutuplu alçak geçiren (uzaklık hissi)
	y = np.empty_like(x)
	s = 0.0
	for i in range(len(x)):
		s += a * (x[i] - s)
		y[i] = s
	return y


def yanki(x, sure, sonum):
	n = int(SR * sure)
	ir = rng.standard_normal(n) * np.exp(-np.arange(n) / SR * sonum)
	ir[0] = 6.0
	y = np.convolve(x, ir)[:len(x)]
	return y


# --- siren korosu: 5 siren, her biri kendi perdesinde sabit ton, yavaş vibrato, farklı uzaklık ---
SURE = 12.0
t = np.arange(int(SR * SURE)) / SR
top = np.zeros_like(t)
for i, (f, kaz, faz) in enumerate([(392.0, 1.0, 0.0), (415.0, 0.7, 1.3), (370.0, 0.55, 2.1), (440.0, 0.4, 0.7), (349.0, 0.35, 3.0)]):
	# döngüye tam oturan vibrato: periyot SURE'yi tam bölsün
	vib = 1.0 + 0.006 * np.sin(2 * np.pi * (2.0 / SURE) * (i + 1) * t + faz)
	ph = 2 * np.pi * np.cumsum(f * vib) / SR
	s = np.sin(ph) + 0.45 * np.sin(2 * ph) + 0.25 * np.sin(3 * ph) + 0.12 * np.sin(4 * ph)
	# rüzgârla gelip giden genlik (döngüye oturan)
	gen = 0.75 + 0.25 * np.sin(2 * np.pi * (1.0 / SURE) * (i % 3 + 1) * t + faz * 2)
	top += s * gen * kaz
top = alcak(top, 0.18)
top = yanki(top, 1.6, 2.4)
# döngü dikişi: son 1 s başa çapraz geçişle bindirilir, dosya 11 s olur ve uç uca dikişsiz döner
n = int(SR * 1.0)
top2 = top[:-n].copy()
top2[:n] = top[:n] * np.linspace(0, 1, n) + top[-n:] * np.linspace(1, 0, n)
yaz("saygi_siren.wav", top2, 0.75, kenar=False)

# --- vapur düdüğü: iki uzun, kalın (110 + 165 Hz), uzak ---
SURE2 = 5.0
t2 = np.arange(int(SR * SURE2)) / SR
v = np.zeros_like(t2)
for bas, bit in [(0.2, 1.9), (2.4, 4.3)]:
	m = (t2 >= bas) & (t2 < bit)
	z = np.zeros_like(t2)
	z[m] = np.minimum(1.0, (t2[m] - bas) / 0.15) * np.minimum(1.0, (bit - t2[m]) / 0.3)
	ph = 2 * np.pi * 110.0 * t2
	v += z * (np.sin(ph) + 0.6 * np.sin(1.5 * ph) + 0.35 * np.sin(2 * ph) + 0.2 * np.sin(3 * ph))
v = alcak(v, 0.12)
v = yanki(v, 2.0, 1.8)
yaz("vapur_duduk.wav", v, 0.7)
