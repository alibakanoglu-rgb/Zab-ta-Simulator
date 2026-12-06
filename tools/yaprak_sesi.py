#!/usr/bin/env python3
"""v320 D-ÇEŞİT kalan "yaprak yığınına basınca hışırtı" sesleri (sentez, harici kayıt yok).
Kullanım: python3 tools/yaprak_sesi.py
  sfx/yaprak.wav        tek adım: kuru yaprak çıtırtısı (kısa kırılma tıkları + bant geçiren hışırtı), 0.32 s
  sfx/yaprak_yigin.wav  yığına dalış: uzun hışırtı + çok sayıda çıtırtı + sonda yaprak savrulması, 0.9 s
22050 Hz, mono, 16 bit.
"""
import wave
from pathlib import Path

import numpy as np

SR = 22050
KOK = Path(__file__).resolve().parent.parent
rng = np.random.default_rng(7)


def yaz(ad, x):
	x = x / (np.abs(x).max() + 1e-9) * 0.8
	n = int(SR * 0.004)
	x[:n] *= np.linspace(0, 1, n)
	x[-n * 4:] *= np.linspace(1, 0, n * 4)
	d = (x * 32767).astype(np.int16)
	with wave.open(str(KOK / "sfx" / ad), "wb") as w:
		w.setnchannels(1)
		w.setsampwidth(2)
		w.setframerate(SR)
		w.writeframes(d.tobytes())
	print(ad, "%.2f s" % (len(x) / SR))


def bant(x, lo, hi):
	X = np.fft.rfft(x)
	f = np.fft.rfftfreq(len(x), 1.0 / SR)
	m = ((f >= lo) & (f <= hi)).astype(float)
	# yumuşak kenar
	m = np.convolve(m, np.ones(31) / 31.0, mode="same")
	return np.fft.irfft(X * m, len(x))


def citirti(n, adet, yogun_t):
	x = np.zeros(n)
	for _ in range(adet):
		t0 = int(rng.random() ** yogun_t * (n - 400))
		L = int(SR * rng.uniform(0.002, 0.009))
		tik = rng.standard_normal(L) * np.exp(-np.linspace(0, 6, L))
		x[t0:t0 + L] += tik * rng.uniform(0.3, 1.0)
	return bant(x, 1800, 9000)


def adim():
	n = int(SR * 0.32)
	t = np.arange(n) / SR
	hisirti = bant(rng.standard_normal(n), 2500, 8000) * np.exp(-((t - 0.07) / 0.06) ** 2) * 0.5
	return hisirti + citirti(n, 26, 1.6) * 1.2


def yigin():
	n = int(SR * 0.9)
	t = np.arange(n) / SR
	zarf = np.clip(t / 0.05, 0, 1) * np.exp(-np.clip(t - 0.1, 0, None) * 3.2)
	hisirti = bant(rng.standard_normal(n), 1500, 7500) * zarf * 0.7
	savrulma = bant(rng.standard_normal(n), 3000, 9000) * np.exp(-((t - 0.55) / 0.15) ** 2) * 0.3
	return hisirti + savrulma + citirti(n, 120, 1.3) * 1.1


if __name__ == "__main__":
	yaz("yaprak.wav", adim())
	yaz("yaprak_yigin.wav", yigin())
