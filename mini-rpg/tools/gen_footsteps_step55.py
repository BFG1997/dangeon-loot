# -*- coding: utf-8 -*-
"""Шаг 55: правдоподобная физика ходьбы — звук постановки стопы.

  sfx_step.wav (0.10 с): мягкий «туп» шага по камню —
    низкий шумовой удар (полоса 200-900 Гц, спад ~20 1/с) +
    короткий тон 110 Гц (пятка) + лёгкий шорох верхней полосы
    (1.5-3 кГц), атака 0.008 без щелчков, пик 0.4.
    Один сэмпл; разнообразие даёт Sfx.play с pitch_jitter
    (и три фиксированных тона VARIANT_PITCHES).

Правила шага 20 сохранены: пик < 0.55, ФНЧ на хвосте, без клиппинга.
Запуск:  python3 tools/gen_footsteps_step55.py
"""
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gen_audio_step20 import SR, save_wav, env, lowpass, noise_band  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SFX_DIR_REL = "assets/audio/sfx"


def sfx_step() -> np.ndarray:
    n = int(SR * 0.10)
    t = np.arange(n) / SR
    e = env(n, attack=0.008, release=0.5)
    # низкий удар стопы: полоса 200-900 Гц, быстро гаснет
    thud = noise_band(n, 200.0, 900.0) * np.exp(-t * 22.0)
    # тон пятки: 110 Гц, почти мгновенный спад
    heel = np.sin(2 * np.pi * 110.0 * t) * np.exp(-t * 46.0) * 0.5
    # шорох подошвы: верхняя полоса, чуть длиннее удара
    scuff = noise_band(n, 1500.0, 3000.0) * np.exp(-t * 32.0) * 0.25
    x = (thud * 0.8 + heel + scuff) * e
    x = lowpass(x, 0.55)
    return np.stack([x, x], axis=1)


def main() -> None:
    save_wav(SFX_DIR_REL, "sfx_step.wav", sfx_step())
    print("OK: sfx_step.wav")


if __name__ == "__main__":
    main()
