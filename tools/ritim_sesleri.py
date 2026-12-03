#!/usr/bin/env python3
"""v200 D10: şehir ritmi sesleri (sentez, harici kayıt yok). Kullanım: python3 tools/ritim_sesleri.py
  sfx/zil.wav          elektrikli okul zili (çekiç 18 Hz, metalik kısmi tonlar), 2.8 s
  sfx/kepenk.wav       inen kepenk (lamel tıkırtısı + sonda tok vuruş), 1.8 s
  sfx/cop_kamyonu.wav  çöp kamyonu (dizel uğultu, geri vites bip, hidrolik vınlama, konteyner tangırtısı), 6 s
22050 Hz, mono, 16 bit.
"""
import wave
from pathlib import Path

import numpy as np

SR = 22050
KOK = Path(__file__).resolve().parent.parent
rng = np.random.default_rng(42)


def yaz(ad, x):
	x = x / (np.abs(x).max() + 1e-9) * 0.85
	n = int(SR * 0.01)
	x[:n] *= np.linspace(0, 1, n)
	x[-n * 3:] *= np.linspace(1, 0, n * 3)
	d = (x * 32767).astype(np.int16)
	with wave.open(str(KOK / "sfx" / ad), "wb") as w:
		w.setnchannels(1)
		w.setsampwidth(2)
		w.setframerate(SR)
		w.writeframes(d.tobytes())
	print(ad, "%.1f s" % (len(x) / SR))


def alcak(x, a):
	y = np.zeros_like(x)
	acc = 0.0
	for i, v in enumerate(x):
		acc += a * (v - acc)
		y[i] = acc
	return y


def zil():
	T = 2.8
	t = np.arange(int(SR * T)) / SR
	x = np.zeros_like(t)
	per = 1.0 / 18.0
	k = 0
	while k * per < T - 0.25:
		t0 = k * per
		i0 = int(t0 * SR)
		tt = t[i0:] - t0
		env = np.exp(-tt * 9.0)
		s = 0
		for f, a in ((1150, 1.0), (2530, 0.5), (3570, 0.3), (4810, 0.15)):
			s = s + a * np.sin(2 * np.pi * f * tt + k * 0.7)
		x[i0:] += s * env * (0.85 + 0.15 * rng.random())
		k += 1
	x += 0.08 * np.sin(2 * np.pi * 100 * t)                 # mekanizma vızıltısı
	return x


def kepenk():
	T = 1.8
	n = int(SR * T)
	t = np.arange(n) / SR
	x = np.zeros(n)
	frek = rng.uniform(700, 2600, 6)
	tk = 0.02
	while tk < 1.5:
		i0 = int(tk * SR)
		tt = t[i0:] - tk
		env = np.exp(-tt * 70.0)
		s = sum(np.sin(2 * np.pi * f * tt + rng.uniform(0, 6)) for f in rng.choice(frek, 3))
		x[i0:] += s * env * rng.uniform(0.4, 1.0)
		tk += 1.0 / rng.uniform(18, 30)
	x += alcak(rng.normal(0, 1, n), 0.25) * 0.25 * (t < 1.5)
	i0 = int(1.52 * SR)
	tt = t[i0:] - 1.52
	x[i0:] += (np.sin(2 * np.pi * 85 * tt) * 3.0 + np.sin(2 * np.pi * 420 * tt)) * np.exp(-tt * 14.0)
	return x


def cop():
	T = 6.0
	n = int(SR * T)
	t = np.arange(n) / SR
	mot = sum(np.sin(2 * np.pi * 42 * h * t) / h for h in range(1, 7))
	mot *= 0.6 + 0.4 * np.sin(2 * np.pi * 7 * t) ** 2
	mot += alcak(rng.normal(0, 1, n), 0.05) * 3.0
	x = mot * 0.5
	for b in range(4):                                       # geri vites bip
		a0 = 0.3 + b * 0.8
		m = (t >= a0) & (t < a0 + 0.4)
		x += m * np.sign(np.sin(2 * np.pi * 1030 * t)) * 0.35
	h0 = 3.4
	m = t >= h0
	fr = 300 + 260 * np.clip((t - h0) / 2.0, 0, 1)
	faz = np.cumsum(2 * np.pi * fr / SR)
	x += m * np.sin(faz) * 0.3 * np.clip((t - h0) * 3, 0, 1)
	for c0 in (4.6, 4.85, 5.3):                              # konteyner tangırtısı
		i0 = int(c0 * SR)
		tt = t[i0:] - c0
		x[i0:] += (np.sin(2 * np.pi * 190 * tt) + 0.6 * np.sin(2 * np.pi * 523 * tt) + 0.4 * rng.normal(0, 1, len(tt))) * np.exp(-tt * 11.0) * 1.2
	return x


if __name__ == "__main__":
	yaz("zil.wav", zil())
	yaz("kepenk.wav", kepenk())
	yaz("cop_kamyonu.wav", cop())
