#!/usr/bin/env python3
"""v337 D-KAT2 (d) kalan "asansör ding sesi" (sentez, harici kayıt yok).
Kullanım: python3 tools/asansor_sesi.py
  sfx/asansor_ding.wav    kat geldi: iki tonlu çan (E6 → C6), metalik üst harmonik + yavaş sönüm, 1.1 s
  sfx/asansor_ugultu.wav  kabin hareketi: 95 Hz motor uğultusu + kablo hışırtısı + rayda tık, 1.4 s (uca doğru söner)
22050 Hz, mono, 16 bit.
"""
import wave
from pathlib import Path

import numpy as np

SR = 22050
KOK = Path(__file__).resolve().parent.parent
rng = np.random.default_rng(11)


def yaz(ad, x, tepe=0.8):
	x = x / (np.abs(x).max() + 1e-9) * tepe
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


def can(f, sure, t0, top):
	t = np.arange(int(SR * sure)) / SR
	zarf = np.exp(-t * 3.2) * np.minimum(1.0, t / 0.003)
	s = np.sin(2 * np.pi * f * t) + 0.35 * np.sin(2 * np.pi * f * 2.76 * t) * np.exp(-t * 9) + 0.18 * np.sin(2 * np.pi * f * 5.4 * t) * np.exp(-t * 16)
	i = int(SR * t0)
	top[i:i + len(t)] += s * zarf


top = np.zeros(int(SR * 1.1))
can(1318.5, 0.75, 0.0, top)
can(1046.5, 0.8, 0.28, top)
yaz("asansor_ding.wav", top, 0.6)

n = int(SR * 1.4)
t = np.arange(n) / SR
motor = np.sin(2 * np.pi * 95 * t) + 0.5 * np.sin(2 * np.pi * 190 * t) + 0.2 * np.sin(2 * np.pi * 285 * t)
motor *= 1.0 + 0.15 * np.sin(2 * np.pi * 3.0 * t)
gur = rng.standard_normal(n)
gur = np.convolve(gur, np.ones(40) / 40, mode="same") * 2.5
tik = np.zeros(n)
for k in (0.35, 0.95):
	i = int(SR * k)
	m = int(SR * 0.02)
	tik[i:i + m] += rng.standard_normal(m) * np.exp(-np.arange(m) / (SR * 0.004)) * 3.0
zarf = np.minimum(1.0, t / 0.25) * np.minimum(1.0, (1.4 - t) / 0.35)
yaz("asansor_ugultu.wav", (motor * 0.6 + gur * 0.3 + tik) * zarf, 0.45)
