#!/usr/bin/env python3
"""v342 D10b kalan "Cuma çıkışı ortam uğultusu" (sentez, harici kayıt yok; anlaşılır kelime yok).
Kullanım: python3 tools/kalabalik_sesi.py
  sfx/kalabalik.wav  4 s döngüye uygun kalabalık uğultusu: 14 "konuşmacı" — her biri sesli harf formantlarıyla süzülmüş
                     gürültü + 110-220 Hz gırtlak tınısı, hece hızında (3-6 Hz) genlik zarfı; uçları çapraz geçişli.
22050 Hz, mono, 16 bit.
"""
import wave
from pathlib import Path

import numpy as np

SR = 22050
KOK = Path(__file__).resolve().parent.parent
rng = np.random.default_rng(23)
SURE = 4.0
GECIS = 0.8
N = int(SR * (SURE + GECIS))
t = np.arange(N) / SR
FORMANT = [(730, 1090), (270, 2290), (530, 1840), (570, 840), (300, 870), (440, 1020)]   # a i e o u ı (yaklaşık)


def bant(x, f, q):
	# basit ikinci derece rezonatör (biquad bant geçiren)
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


top = np.zeros(N)
for k in range(14):
	f0 = rng.uniform(105, 230)
	kaynak = np.sign(np.sin(2 * np.pi * f0 * t * (1 + 0.03 * np.sin(2 * np.pi * rng.uniform(0.2, 0.6) * t)))) * 0.3 + rng.standard_normal(N) * 0.7
	fa, fb = FORMANT[k % len(FORMANT)]
	ses = bant(kaynak, fa, 4.0) + 0.6 * bant(kaynak, fb, 6.0)
	hece = rng.uniform(3.0, 6.0)
	zarf = np.clip(np.sin(2 * np.pi * hece * t + rng.uniform(0, 6.28)), 0, None) ** 1.5
	cumle = (np.sin(2 * np.pi * rng.uniform(0.15, 0.4) * t + rng.uniform(0, 6.28)) > -0.3).astype(float)
	cumle = np.convolve(cumle, np.ones(800) / 800, mode="same")
	top += ses * zarf * cumle * rng.uniform(0.4, 1.0)
# döngü: son GECIS saniyesini başa çapraz geçirerek ekle
n = int(SR * SURE)
g = int(SR * GECIS)
dongu = top[:n].copy()
r = np.linspace(0, 1, g)
dongu[:g] = top[:g] * r + top[n:n + g] * (1 - r)
dongu = dongu / (np.abs(dongu).max() + 1e-9) * 0.7
d = (dongu * 32767).astype(np.int16)
with wave.open(str(KOK / "sfx" / "kalabalik.wav"), "wb") as w:
	w.setnchannels(1)
	w.setsampwidth(2)
	w.setframerate(SR)
	w.writeframes(d.tobytes())
print("kalabalik.wav %.2f s" % (len(dongu) / SR))
