"""Every sound of the Vale, made from noise and sines: no samples, so nothing to license. python tools/vale/sounds.py
Writes OGG files to game/assets/audio/vale/ (needs numpy, and ffmpeg on the path). Same seeds, same sounds."""
import os
import subprocess
import sys
import numpy as np

SR = 44100
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "game", "assets", "audio", "vale")
rng = np.random.default_rng(7)


# --- tools ----------------------------------------------------------------------------------------

def span(sec): return np.arange(int(SR * sec)) / SR
def white(sec): return rng.standard_normal(int(SR * sec))


def shaped(x, curve):
    """Filter by a drawn curve of gain against frequency."""
    n = len(x)
    return np.fft.irfft(np.fft.rfft(x) * curve(np.fft.rfftfreq(n, 1 / SR)), n)


def band(x, lo, hi, soft=0.35):
    def g(f):
        f = np.maximum(f, 1.0)
        return 1 / (1 + (lo / f) ** (2 / soft)) / (1 + (f / hi) ** (2 / soft))
    return shaped(x, g)


def swept(sec, path, width=0.5, steps=24):
    """Noise whose band moves along `path` (Hz at each point in time)."""
    x, t = white(sec), np.linspace(0, 1, int(SR * sec))
    at = np.interp(np.linspace(0, 1, steps), np.linspace(0, 1, len(path)), path)
    out = np.zeros(len(x))
    for i, hz in enumerate(at):
        out += band(x, hz * (1 - width / 2), hz * (1 + width), 0.4) * np.clip(1 - np.abs(t * (steps - 1) - i), 0, 1)
    return out


def env(sec, attack, fall, power=1.0):
    t = span(sec)
    return np.clip(t / max(attack, 1e-4), 0, 1) ** power * np.exp(-np.maximum(t - attack, 0) / fall)


def tone(hz, sec, phase=0.0):
    """hz may be a number or a curve over time."""
    n = int(SR * sec)
    f = np.full(n, float(hz)) if np.isscalar(hz) else np.interp(np.linspace(0, 1, n), np.linspace(0, 1, len(hz)), hz)
    return np.sin(2 * np.pi * np.cumsum(f) / SR + phase)


def modes(hzs, falls, gains, sec):
    """A struck body: each mode rings and dies on its own."""
    t = span(sec)
    return sum(g * np.sin(2 * np.pi * h * t + rng.random() * 6) * np.exp(-t / d) for h, d, g in zip(hzs, falls, gains))


def mix(*parts):
    """(sound, start, gain) laid over each other."""
    n = max(int(s * SR) + len(x) for x, s, _ in parts)
    out = np.zeros(n)
    for x, s, g in parts:
        i = int(s * SR)
        out[i:i + len(x)] += x * g
    return out


def unit(x): return x / max(np.abs(x).max(), 1e-9)
def push(x, k): return np.tanh(unit(x) * k) / np.tanh(k)


def hall(x, size=1.4, wet=0.3, dark=2600, tail=None):
    n = int(SR * size * 1.6)
    ir = band(rng.standard_normal(n), 120, dark) * np.exp(-np.arange(n) / SR / (size / 3.0))
    ir[: int(SR * 0.012)] = 0
    ir /= np.sqrt((ir ** 2).sum())
    m = len(x) + n
    y = np.fft.irfft(np.fft.rfft(x, m) * np.fft.rfft(ir, m), m)
    out = np.zeros(m)
    out[: len(x)] = x
    out += y * wet * np.abs(x).max() / max(np.abs(y).max(), 1e-9) * 1.6
    return out[: int(SR * tail)] if tail else out


def voice(hz, sec, mouth, breath=0.25, rough=0.3, drive=2.0):
    """A throat: rough pulses through the resonances in `mouth`, each (start Hz, end Hz, width, gain)."""
    n = int(SR * sec)
    f = np.interp(np.linspace(0, 1, n), np.linspace(0, 1, len(hz)), hz)
    wob = band(rng.standard_normal(n), 5, 45)
    f = f * (1 + rough * 0.35 * wob / wob.std())
    ph = np.cumsum(np.maximum(f, 8.0)) / SR
    src = (1 - 2 * (ph % 1.0)) + 0.6 * (1 - 2 * ((ph * 0.5) % 1.0))  # an octave below, as in a growl
    src = src * (1 + rough * unit(band(rng.standard_normal(n), 18, 70))) + breath * 2.2 * rng.standard_normal(n)
    k = np.linspace(0, 1, n)
    out = np.zeros(n)
    for side in (0, 1):
        def g(fr, side=side):
            return sum(m[3] / (1 + ((fr - m[side]) / m[2]) ** 2) for m in mouth) / (1 + (fr / 6500) ** 4)
        out += shaped(src, g) * (k if side else 1 - k)
    return push(out, drive)


def click(hz, sec=0.05, soft=0.004): return band(white(sec), hz * 0.6, hz * 1.7) * env(sec, 0.0005, soft)
def thump(top, low, sec, fall): return tone(np.geomspace(top, low, 30), sec) * env(sec, 0.002, fall)


def debris(sec, many, lo, hi, fall):
    out = np.zeros(int(SR * (sec + 0.2)))
    for _ in range(many):
        at = min(rng.exponential(fall), sec)
        c = click(np.exp(rng.uniform(np.log(lo), np.log(hi))), 0.06, rng.uniform(0.003, 0.014)) * rng.uniform(0.15, 1.0) * np.exp(-at / fall)
        i = int(at * SR)
        out[i:i + len(c)] += c
    return out


def bell(hz, sec, gain_high=1.0, crack=0.0):
    """Church bell partials: hum, prime, minor third, fifth, nominal. The minor third makes it mourn."""
    ratio = [0.5, 1.0, 1.0 + 0.004, 1.19, 1.5, 2.0, 2.007, 2.52, 3.01, 4.17, 5.43, 6.8]
    fall = np.array([1.0, 0.62, 0.55, 0.45, 0.28, 0.33, 0.30, 0.17, 0.14, 0.09, 0.06, 0.04]) * sec * 0.55
    gain = np.array([0.55, 0.6, 0.35, 0.55, 0.3, 0.7, 0.4, 0.35, 0.28, 0.2, 0.14, 0.1])
    gain[5:] *= gain_high
    x = modes([hz * r for r in ratio], fall, gain, sec)
    if crack:
        x += crack * push(x, 6) * env(sec, 0.001, 0.25)
    return mix((x, 0, 1), (click(hz * 7, 0.08, 0.01), 0, 0.5 * gain_high))


def save(name, x, peak=0.8, loop=False):
    x = x - x.mean()
    if not loop:
        fade = min(len(x) // 4, int(SR * 0.03))
        x[-fade:] *= np.linspace(1, 0, fade)
        x[:32] *= np.linspace(0, 1, 32)
    x = unit(x) * peak
    raw = (np.clip(x, -1, 1) * 32767).astype("<i2").tobytes()
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "s16le", "-ar", str(SR), "-ac", "1", "-i", "-", "-map_metadata", "-1", "-fflags", "+bitexact",
                    "-flags:a", "+bitexact", "-c:a", "libvorbis", "-q:a", "5", os.path.join(OUT, name + ".ogg")], input=raw, check=True)
    print(f"{name:18s} {len(x) / SR:5.2f} s  rms {20 * np.log10(np.sqrt((x ** 2).mean()) + 1e-9):6.1f} dB")


# --- her ------------------------------------------------------------------------------------------

def her():
    for i, top in enumerate([1500, 1750, 2100]):  # the scythe: air, then the edge singing
        s = swept(0.30, [350, top, 700, 300], 0.7) * env(0.30, 0.085, 0.055, 2)
        ring = modes([3100 + i * 170, 4730, 6200], [0.09, 0.06, 0.04], [0.5, 0.3, 0.2], 0.30) * env(0.30, 0.09, 0.07, 2)
        save(f"swing_{i + 1}", mix((unit(s), 0, 1), (ring, 0, 0.10)), 0.55)
    s = swept(0.62, [130, 260, 1150, 420, 150], 0.9) * env(0.62, 0.24, 0.10, 2.5)
    save("swing_heavy", mix((unit(s), 0, 1), (thump(95, 48, 0.4, 0.10), 0.2, 0.5)), 0.75)
    for i in range(3):  # into the dead: cloth, wet, bone
        x = mix((thump(170 - i * 18, 52, 0.22, 0.05), 0, 1.0), (band(white(0.16), 300, 1500) * env(0.16, 0.001, 0.028), 0, 0.9),
                (click(2400 + i * 500, 0.05, 0.005), 0, 0.8), (debris(0.12, 7, 900, 3200, 0.04), 0.015, 0.5),
                (swept(0.16, [900, 350, 220], 0.5) * env(0.16, 0.02, 0.04), 0.03, 0.4))
        save(f"hit_{i + 1}", push(x, 2.4), 0.8)
    for i in range(2):  # into iron and gravestone
        x = mix((thump(150, 60, 0.2, 0.05), 0, 0.9), (click(3400, 0.05, 0.006), 0, 1.0),
                (modes([612 + i * 60, 1433, 2290 + i * 90, 3710, 5150], [0.16, 0.12, 0.09, 0.06, 0.04], [0.5, 0.6, 0.5, 0.35, 0.2], 0.5), 0, 0.45))
        save(f"hit_iron_{i + 1}", push(x, 2.0), 0.75)
    x = mix((thump(120, 38, 0.5, 0.13), 0, 1.2), (band(white(0.3), 180, 1100) * env(0.3, 0.001, 0.05), 0, 0.9), (debris(0.3, 16, 700, 3800, 0.08), 0.01, 0.9))
    save("hit_heavy", push(x, 3.0), 0.9)
    x = mix((thump(140, 50, 0.3, 0.07), 0, 1.0), (band(white(0.2), 250, 900) * env(0.2, 0.001, 0.04), 0, 0.9),
            (voice([300, 260, 190], 0.26, [(750, 600, 130, 1), (1500, 1200, 200, 0.6), (2900, 2700, 300, 0.25)], 0.5, 0.25, 1.4) * env(0.26, 0.02, 0.09), 0.02, 0.30))
    save("hurt", push(x, 2.2), 0.85)
    save("dodge", swept(0.34, [250, 900, 500, 220], 0.9) * env(0.34, 0.07, 0.08, 1.5), 0.45)
    save("jump", swept(0.22, [300, 700, 500], 0.8) * env(0.22, 0.05, 0.05), 0.3)
    for i in range(4):  # boots on wet cobbles
        x = mix((thump(120 + i * 9, 62, 0.1, 0.02), 0, 0.7), (click(1300 + i * 260, 0.06, 0.008), 0, 0.6), (band(white(0.11), 1800, 5200) * env(0.11, 0.01, 0.022), 0.012, 0.22))
        save(f"step_{i + 1}", x, 0.42)
    x = mix((thump(100, 45, 0.25, 0.06), 0, 1), (band(white(0.2), 400, 2400) * env(0.2, 0.002, 0.04), 0, 0.5))
    save("land", x, 0.55)
    x = mix(*[(tone(np.linspace(260 + 30 * i, 420 + 30 * i, 10), 0.10) * env(0.10, 0.02, 0.03), 0.08 + i * 0.16, 0.8) for i in range(3)], (click(2600, 0.05, 0.01), 0, 0.5),
            (swept(0.7, [500, 1600, 2600], 0.4) * env(0.7, 0.3, 0.14), 0.35, 0.6))
    save("drink", hall(x, 0.6, 0.2), 0.5)
    x = mix((bell(1180, 1.3, 0.7), 0, 0.7), (bell(1770, 1.0, 0.5), 0.03, 0.4), (swept(0.35, [4200, 1400, 500], 0.5) * env(0.35, 0.01, 0.10), 0, 0.5), (thump(70, 40, 0.5, 0.15), 0, 0.7))
    save("perfect", hall(x, 1.6, 0.45), 0.7)


# --- what they are about to do ----------------------------------------------------------------------

def warnings():
    x = bell(2350, 0.42, 0.8)
    save("glint", mix((x, 0, 1), (click(5200, 0.05, 0.004), 0, 0.6)), 0.5)  # now: the same sound for every blow in the game
    for i in range(2):
        x = voice([85, 120, 160 + i * 25], 0.55, [(480, 800, 120, 1), (1050, 1500, 180, 0.7), (2500, 2700, 300, 0.4)], 0.9, 0.7, 2.2) * env(0.55, 0.36, 0.07, 1.6)
        save(f"warn_husk_{i + 1}", hall(x, 0.7, 0.18), 0.55)
    x = voice([140, 210, 330], 0.42, [(600, 950, 150, 1), (1700, 2100, 260, 0.8), (3300, 3500, 400, 0.4)], 0.6, 0.9, 3.0) * env(0.42, 0.28, 0.05, 1.4)
    save("warn_cur", x, 0.55)
    x = mix((voice([48, 58, 72], 0.95, [(300, 460, 90, 1), (760, 980, 140, 0.6), (2100, 2200, 300, 0.2)], 0.6, 0.9, 2.6) * env(0.95, 0.62, 0.10, 1.5), 0, 1),
            (debris(0.7, 22, 700, 2600, 0.5), 0.05, 0.35))
    save("warn_bearer", hall(x, 0.9, 0.2), 0.7)
    scrape = swept(0.7, [1400, 2100, 3400], 0.25) * (0.6 + 0.4 * tone([34, 52], 0.7)) * env(0.7, 0.5, 0.05, 1.8)
    x = mix((unit(scrape), 0, 0.8), (modes([820, 1960, 3130, 4400], [0.3] * 4, [0.4, 0.5, 0.4, 0.3], 0.75) * env(0.75, 0.5, 0.07, 2), 0, 0.35),
            (voice([55, 70], 0.7, [(240, 300, 60, 1), (900, 1000, 90, 0.5)], 0.9, 0.5, 1.8) * env(0.7, 0.45, 0.08), 0, 0.5))
    save("warn_warden", hall(x, 1.1, 0.25), 0.65)
    x = mix((voice([34, 44, 62], 1.05, [(220, 380, 70, 1), (620, 820, 110, 0.7), (1900, 2000, 260, 0.3)], 0.7, 1.0, 3.0) * env(1.05, 0.72, 0.10, 1.4), 0, 1),
            (bell(196, 1.2, 0.5), 0.0, 0.30))
    save("warn_sexton", hall(x, 1.6, 0.3), 0.85)
    n = 1.1  # the ground about to break: lifts, and stops dead
    x = mix((band(white(n), 35, 170) * np.linspace(0, 1, int(SR * n)) ** 2, 0, 1), (tone(np.geomspace(38, 88, 20), n) * np.linspace(0, 1, int(SR * n)) ** 2.4, 0, 0.09),
            (debris(n, 40, 500, 2400, 0.8)[::-1][: int(SR * n)], 0, 0.12))
    save("warn_ground", x, 0.7)


# --- the dead ---------------------------------------------------------------------------------------

def dead():
    say = {"husk": ([95, 130, 88], 0.9, [(420, 640, 110, 1), (980, 1250, 170, 0.6), (2500, 2400, 300, 0.3)], 0.8, 0.8, 1.8, 0.35, 0.16, 0.6),
           "cur": ([190, 270, 150], 0.55, [(620, 800, 140, 1), (1650, 1400, 240, 0.8), (3200, 2900, 400, 0.4)], 0.5, 1.0, 3.2, 0.06, 0.16, 0.6),
           "bearer": ([52, 66, 42], 1.3, [(280, 380, 80, 1), (720, 640, 130, 0.6), (2000, 1900, 300, 0.2)], 0.6, 0.9, 2.6, 0.35, 0.28, 0.7),
           "warden": ([62, 58, 40], 1.5, [(210, 260, 45, 1), (840, 760, 70, 0.7), (1700, 1600, 110, 0.4)], 1.0, 0.4, 1.8, 0.4, 0.35, 0.7),
           "sexton": ([38, 58, 50, 28], 2.8, [(240, 420, 80, 1), (640, 900, 130, 0.8), (1800, 2100, 280, 0.35)], 0.7, 1.0, 3.4, 0.5, 0.75, 0.95)}
    for kind, (hz, sec, mouth, breath, rough, drive, attack, fall, peak) in say.items():
        save("wake_" + kind, hall(voice(hz, sec, mouth, breath, rough, drive) * env(sec, attack, fall), 1.3, 0.3), peak)
        down = [h * 0.9 for h in hz[1:]] + [hz[0] * 0.45]
        x = voice(down, sec * 0.9, [(m[1], m[0] * 0.7, m[2], m[3]) for m in mouth], breath * 1.3, rough, drive) * env(sec * 0.9, 0.03, fall * 1.1)
        fallen = {"husk": 14, "cur": 20, "bearer": 34, "warden": 40, "sexton": 90}[kind]
        heavy = kind in ("bearer", "warden", "sexton")
        x = mix((x, 0, 0.8), (debris(0.9 if heavy else 0.4, fallen, 500 if heavy else 1200, 3000 if heavy else 5200, 0.25 if heavy else 0.12), 0.08, 1.0),
                (thump(85, 34, 0.7, 0.16), 0.22 if heavy else 0.02, 1.1 if heavy else 0.4))
        if kind in ("warden", "sexton"):
            x = mix((x, 0, 1), (bell(146.8 if kind == "warden" else 98, 5.0, 0.6), 0.45, 0.8))
        save("fall_" + kind, hall(x, 2.2 if heavy else 0.9, 0.35), min(0.95, peak + 0.1))
    for i in range(2):
        save(f"swipe_{i + 1}", swept(0.32, [220, 900 + i * 260, 380], 0.8) * env(0.32, 0.07, 0.07, 1.6), 0.5)
    save("swipe_big", mix((swept(0.55, [110, 520, 190], 0.9) * env(0.55, 0.14, 0.12, 1.8), 0, 1), (thump(70, 40, 0.4, 0.12), 0.08, 0.05)), 0.75)
    x = mix((thump(95, 28, 1.1, 0.26), 0, 1.4), (band(white(0.7), 60, 700) * env(0.7, 0.002, 0.12), 0, 1.0), (debris(1.0, 60, 350, 3200, 0.28), 0.02, 0.8))
    save("slam", hall(push(x, 3.0), 1.3, 0.25), 0.95)
    x = mix((click(1500, 0.08, 0.016), 0, 1.0), (debris(0.4, 26, 900, 5200, 0.09), 0, 0.9), (thump(190, 45, 0.4, 0.09), 0, 1.0), (bell(392, 1.6, 0.9, 0.6), 0.01, 0.55))
    save("broken", hall(push(x, 2.0), 1.2, 0.3), 0.85)
    save("call", hall(mix(*[(bell(196 * r, 2.4, 0.8, 0.5), i * 0.16, 0.7) for i, r in enumerate([1, 1.06, 0.94, 1.12])]), 2.2, 0.4), 0.8)


# --- places and fate --------------------------------------------------------------------------------

def fate():
    x = mix((bell(130.8, 7.0, 0.9), 0, 1.0), (bell(131.6, 6.0, 0.4), 0.02, 0.4))
    save("bell_rest", hall(x, 3.4, 0.4, 2200, 8.0), 0.9)
    x = mix((bell(73.4, 6.0, 0.4), 0.0, 1.0), (band(white(3.6), 60, 420) * env(3.6, 1.1, 0.7, 2), 0, 0.25),
            (voice([110, 104, 92, 73], 3.4, [(420, 300, 60, 1), (840, 640, 90, 0.5), (2500, 2300, 200, 0.12)], 0.5, 0.06, 1.0) * env(3.4, 0.7, 0.8), 0.15, 0.35))
    save("death", hall(push(x, 1.6), 3.2, 0.45, 1800, 6.0), 0.9)
    air = swept(1.3, [300, 900, 2300], 0.5) * np.linspace(0, 1, int(SR * 1.3)) ** 2.2
    save("wake", hall(mix((unit(air), 0, 0.5), (bell(196, 3.0, 0.5), 1.28, 0.8), (thump(60, 38, 0.5, 0.15), 1.28, 0.6)), 2.4, 0.4), 0.7)

    def souls(notes, sec, rise):
        parts = []
        for i, n in enumerate(notes):
            for d in (-0.6, 0.0, 0.7):
                v = voice([n * 2 ** (d / 100)] * 3, sec, [(620, 560, 90, 1), (1080, 1000, 110, 0.7), (2700, 2700, 220, 0.25)], 0.12, 0.03, 0.8)
                parts.append((v * env(sec, rise, sec * 0.28), i * 0.11, 0.3))
        return mix(*parts)
    save("dropped", hall(mix((souls([146.8, 174.6], 2.0, 0.5)[::1], 0, 0.8), (swept(1.6, [2400, 700, 240], 0.5) * env(1.6, 0.1, 0.45), 0, 0.6)), 2.6, 0.5), 0.6)
    save("recovered", hall(mix((souls([146.8, 220, 293.7, 349.2], 2.0, 0.35), 0, 1.0), (bell(587.3, 2.2, 0.5), 0.05, 0.5), (swept(0.9, [500, 1800, 3600], 0.5) * env(0.9, 0.4, 0.16), 0, 0.6)), 2.8, 0.5), 0.8)
    save("relic", hall(mix((debris(0.25, 10, 700, 2500, 0.08), 0, 0.5), (bell(440, 2.6, 0.6), 0.28, 0.6), (bell(523.3, 2.4, 0.5), 0.42, 0.5), (souls([220, 261.6], 1.8, 0.5), 0.3, 0.6)), 2.6, 0.45), 0.7)
    for i in range(3):
        save(f"ember_{i + 1}", mix((bell([880, 1046.5, 1174.7][i], 0.5, 0.4), 0, 0.5), (click(3800, 0.05, 0.01), 0, 0.4)), 0.28)
    save("bought", hall(mix((bell(293.7, 1.8, 0.6), 0, 0.7), (bell(440, 1.8, 0.4), 0.10, 0.5), (band(white(0.5), 900, 4200) * env(0.5, 0.03, 0.12), 0, 0.25)), 1.6, 0.35), 0.65)
    save("sealed", hall(mix((thump(80, 40, 0.5, 0.13), 0, 1), (thump(74, 38, 0.5, 0.13), 0.24, 0.7), (modes([210, 480, 830], [0.2, 0.12, 0.08], [0.6, 0.4, 0.3], 0.6), 0, 0.4)), 1.6, 0.4), 0.7)
    save("place", hall(mix((bell(110, 5.0, 0.35), 0, 0.7), (souls([110, 164.8], 2.6, 0.9), 0.1, 0.5)), 3.2, 0.5, 1800, 6.0), 0.55)
    x = mix((thump(60, 24, 2.0, 0.6), 0, 1.3), (band(white(2.6), 40, 500) * env(2.6, 0.7, 0.5, 2), 0, 0.8), (debris(2.2, 130, 300, 2600, 0.7), 0.05, 0.8),
            (bell(65.4, 7.0, 0.8, 0.3), 0.9, 1.0), (voice([38, 60, 48, 26], 3.0, [(240, 430, 80, 1), (660, 920, 130, 0.8), (1800, 2100, 280, 0.35)], 0.7, 1.0, 3.4) * env(3.0, 0.6, 0.8), 1.5, 0.8))
    save("boss", hall(push(x, 1.8), 3.0, 0.4, 2400, 7.5), 0.95)
    save("won", hall(mix((bell(98, 7.0, 0.7), 0, 1), (bell(146.8, 6.0, 0.5), 1.6, 0.8), (bell(196, 6.0, 0.5), 3.2, 0.7), (souls([98, 146.8, 196, 246.9], 5.0, 2.0), 1.2, 0.8)), 3.6, 0.45, 2400, 10.0), 0.9)
    # Last Rite: seven bells, seven cuts
    x = mix((swept(0.8, [200, 700, 2600], 0.6) * np.linspace(0, 1, int(SR * 0.8)) ** 2, 0, 0.6), (bell(220, 2.6, 0.8), 0, 0.8), (thump(75, 36, 0.7, 0.2), 0, 0.9))
    save("rite", hall(x, 2.2, 0.4), 0.85)
    x = mix((swept(0.26, [700, 3400, 1100], 0.7) * env(0.26, 0.05, 0.05, 2), 0, 0.8), (bell(659, 0.9, 0.9), 0.03, 0.5), (thump(160, 55, 0.25, 0.06), 0.03, 0.9))
    save("rite_cut", push(x, 1.8), 0.75)
    x = mix((thump(110, 24, 1.8, 0.45), 0, 1.5), (band(white(1.0), 70, 1500) * env(1.0, 0.002, 0.2), 0, 0.9), (bell(110, 6.0, 1.0, 0.5), 0, 0.9), (debris(1.0, 50, 600, 5000, 0.3), 0.03, 0.6))
    save("rite_last", hall(push(x, 2.6), 3.0, 0.4, 3000, 6.0), 0.95)
    save("tap", mix((click(1700, 0.05, 0.008), 0, 1), (thump(220, 120, 0.08, 0.02), 0, 0.5)), 0.35)


# --- what never stops: loops --------------------------------------------------------------------------

def ring_noise(sec, lo, hi, soft=0.35): return unit(band(white(sec), lo, hi, soft))  # filtered in the frequency domain, so its end meets its start


def slow(sec, cycles, low, high, seed):
    """A swell that repeats exactly over the loop."""
    r, t = np.random.default_rng(seed), np.arange(int(SR * sec)) / (SR * sec)
    w = sum(np.sin(2 * np.pi * (c * t + r.random())) / c ** 0.5 for c in range(1, cycles + 1))
    w = (w - w.min()) / (w.max() - w.min())
    return low + (high - low) * w


def even(hz, sec): return round(hz * sec) / sec  # nearest pitch that fits the loop


def drone(sec, notes, voices=3, bright=4, spread=0.35, seed=1):
    r, t = np.random.default_rng(seed), span(sec)
    out = np.zeros(len(t))
    for hz, gain in notes:
        for _ in range(voices):
            f = even(hz * (1 + r.uniform(-spread, spread) / 100), sec)
            swell = slow(sec, 4, 0.25, 1.0, int(r.integers(1 << 30)))
            for k in range(1, bright + 1):
                out += gain * swell ** (0.6 + 0.4 * k) / k ** 1.5 * np.sin(2 * np.pi * f * k * t + r.random() * 6)
    return out


def ring_mix(sec, parts):
    """Like mix, but tails run round to the start of the loop."""
    n = int(SR * sec)
    out = np.zeros(n)
    for x, s, g in parts:
        i = (int(s * SR) + np.arange(len(x))) % n
        np.add.at(out, i, x * g)
    return out


def loops():
    s = 24.0
    wind = ring_noise(s, 90, 420) * slow(s, 7, 0.15, 1.0, 3) + 0.42 * ring_noise(s, 480, 900, 0.2) * slow(s, 9, 0.0, 1.0, 4) ** 2 + 0.20 * ring_noise(s, 1100, 1500, 0.15) * slow(s, 11, 0.0, 1.0, 5) ** 3
    save("loop_wind", wind, 0.6, True)
    s = 9.0
    fire = 0.35 * ring_noise(s, 60, 380) * slow(s, 24, 0.3, 1.0, 6) + ring_mix(s, [(click(np.exp(rng.uniform(6.6, 8.6)), 0.05, rng.uniform(0.002, 0.009)), rng.uniform(0, s), rng.uniform(0.05, 0.9) ** 2) for _ in range(150)])
    save("loop_fire", fire, 0.6, True)
    s = 32.0  # D, A and the flat sixth: walking
    far = [(bell(hz, 7.0, 0.25), at, g) for hz, at, g in [(146.8, 5.0, 0.5), (138.6, 17.5, 0.35), (110, 27.0, 0.4)]]
    walk = unit(drone(s, [(73.4, 1.0), (110, 0.5), (116.5, 0.22), (36.7, 0.8)], 3, 5, 0.35, 11)) + 0.55 * unit(ring_mix(s, [(hall(x, 3.0, 0.6, 1600), a, g) for x, a, g in far]))
    save("music_walk", walk, 0.6, True)
    beat = 60 / 96  # fight: the same key, drums like someone digging
    s = beat * 32
    parts = []
    for bar in range(8):
        for hit, g in [(0, 1.0), (1.5, 0.55), (2, 0.8), (3.25, 0.4), (3.5, 0.6)]:
            parts.append((push(mix((thump(105, 42, 0.5, 0.11), 0, 1), (band(white(0.12), 200, 1400) * env(0.12, 0.001, 0.02), 0, 0.35)), 1.8), (bar * 4 + hit) * beat, g))
        for q in range(8):
            parts.append((band(white(0.1), 2500, 6500) * env(0.1, 0.004, 0.018), (bar * 4 + q * 0.5) * beat, 0.10 + 0.08 * (q % 2)))
        if bar % 2 == 1:
            parts.append((modes([310, 742, 1210, 1890], [0.5, 0.35, 0.25, 0.15], [0.5, 0.5, 0.4, 0.3], 1.4), (bar * 4 + 3) * beat, 0.22))
    fight = unit(ring_mix(s, parts)) + 0.45 * unit(drone(s, [(73.4, 1.0), (77.8, 0.35), (36.7, 0.9)], 3, 7, 0.5, 12))
    save("music_fight", fight, 0.7, True)
    beat = 60 / 84  # the Sexton: a bell, low voices, and the spade
    s = beat * 32
    parts, tune = [], [73.4, 73.4, 87.3, 69.3, 73.4, 116.5, 110, 69.3]
    for bar, root in enumerate(tune):
        at = bar * 4 * beat
        for hit, g in [(0, 1.1), (0.75, 0.5), (1.5, 0.7), (2.5, 0.9), (3, 0.5), (3.5, 0.7)]:
            parts.append((push(mix((thump(95, 34, 0.7, 0.16), 0, 1), (band(white(0.2), 150, 1100) * env(0.2, 0.001, 0.03), 0, 0.4)), 2.2), at + hit * beat, g * 0.9))
        parts.append((push(debris(0.3, 14, 900, 4200, 0.07), 1.5), at + 1.0 * beat, 0.22))
        parts.append((push(debris(0.3, 14, 900, 4200, 0.07), 1.5), at + 3.0 * beat, 0.30))
        for m, g in [(1, 0.55), (1.5, 0.35), (2, 0.35), (2.378, 0.22)]:
            v = voice([root * m] * 4, 4.2 * beat, [(520, 440, 80, 1), (880, 820, 100, 0.7), (2600, 2600, 220, 0.15)], 0.10, 0.04, 0.9)
            k = np.linspace(0, 1, len(v))
            parts.append((v * np.clip(k * 7, 0, 1) * np.clip((1 - k) * 6, 0, 1), at, g))
        if bar % 2 == 0:
            parts.append((bell(root * 2, 5.0, 0.8, 0.2), at, 0.55))
    save("music_sexton", push(ring_mix(s, parts), 1.5), 0.8, True)


def night():
    def howl(top, sec, far):
        x = voice([top * 0.55, top * 0.8, top, top * 1.02, top * 0.98, top * 0.7, top * 0.5], sec,
                  [(480, 620, 120, 1), (980, 1150, 160, 0.55), (2500, 2500, 260, 0.12)], 0.10, 0.05, 1.1)
        k = np.linspace(0, 1, len(x))
        return hall(band(x * np.clip(k * 5, 0, 1) * np.clip((1 - k) * 2.6, 0, 1), 150, far), 3.6, 0.75, 1500)
    save("dusk", hall(mix((bell(98, 7.0, 0.35), 0, 1), (bell(92.5, 7.0, 0.3), 2.1, 0.85), (band(white(5.0), 80, 380) * env(5.0, 2.0, 1.0, 2), 0, 0.15)), 3.4, 0.5, 1700, 10.0), 0.75)
    save("nightfall", hall(mix((thump(66, 26, 2.2, 0.6), 0, 1.0), (bell(73.4, 7.0, 0.5, 0.2), 0, 0.7), (unit(howl(392, 3.2, 1900)), 0.9, 0.55), (unit(howl(330, 2.8, 1100)), 2.6, 0.30)), 2.6, 0.3, 2000, 10.0), 0.9)
    save("dawn", hall(mix((bell(293.7, 5.0, 0.35), 0, 0.6), (bell(220, 5.0, 0.3), 1.3, 0.5), (band(white(4.0), 300, 1600) * env(4.0, 1.4, 0.9, 2), 0, 0.22)), 3.2, 0.5, 2600, 8.0), 0.6)
    s = 40.0
    low = drone(s, [(36.7, 1.0), (73.4, 0.5), (77.8, 0.28), (103.8, 0.2)], 3, 4, 0.6, 21)
    cries = [(howl(349, 3.0, 800), 9.0, 0.30), (howl(294, 2.6, 650), 26.0, 0.22)]
    cries += [(hall(voice([210, 180], 0.5, [(700, 600, 120, 1), (1500, 1300, 200, 0.5)], 0.6, 0.6, 1.6) * env(0.5, 0.05, 0.12), 2.5, 0.8, 1200), a, 0.10) for a in (3.5, 17.0, 34.0)]  # crows that do not sleep
    save("loop_night", 0.7 * unit(low) + unit(ring_mix(s, cries)) * 0.55 + 0.22 * ring_noise(s, 200, 700) * slow(s, 9, 0.0, 1.0, 22), 0.6, True)


# --- the pole in the way ------------------------------------------------------------------------------

def defence():
    for i in range(2):  # held: old wood takes it, the iron on it only rattles
        x = mix((thump(210 - i * 24, 74, 0.24, 0.05), 0, 1.0), (modes([286 + i * 22, 517, 903], [0.07, 0.05, 0.03], [0.8, 0.5, 0.3], 0.3), 0, 0.7),
                (click(1500 + i * 300, 0.06, 0.008), 0, 0.8), (modes([2140, 3380], [0.05, 0.03], [0.4, 0.2], 0.2), 0.006, 0.25), (debris(0.12, 5, 600, 1800, 0.05), 0.02, 0.3))
        save(f"guard_{i + 1}", push(x, 2.0), 0.7)
    # turned aside: short, dry, high, and nothing after it
    x = mix((click(4300, 0.04, 0.003), 0, 1.0), (modes([1870, 2960, 4410, 6230], [0.11, 0.08, 0.05, 0.03], [0.7, 0.6, 0.4, 0.25], 0.42), 0, 0.8),
            (thump(180, 70, 0.14, 0.03), 0, 0.6), (swept(0.22, [5200, 2600, 1100], 0.4) * env(0.22, 0.02, 0.05), 0.012, 0.35))
    save("parry", push(x, 1.8), 0.85)
    # beaten down: the wood gives, and he with it
    x = mix((thump(130, 36, 0.6, 0.15), 0, 1.3), (band(white(0.25), 200, 1300) * env(0.25, 0.001, 0.04), 0, 0.9), (debris(0.30, 14, 500, 2600, 0.07), 0.005, 0.9),
            (modes([233, 411, 742], [0.10, 0.07, 0.04], [0.8, 0.5, 0.3], 0.4), 0, 0.6))
    save("guard_break", push(x, 2.8), 0.9)


# --- the one behind a coffin lid, and the one under the candles ------------------------------------------

def dragged(sec, lo, hi, chatter):
    """Wood over stone: it catches and lets go."""
    n = int(SR * sec)
    catch = np.clip(unit(band(rng.standard_normal(n), 5, chatter)) * 1.6, 0, 1) ** 1.5
    return unit(band(white(sec), lo, hi) * catch[:n])


def choir(hz, sec, mouth, breath, wide=0.012):
    """Women who have wept too long: three throats that do not quite agree."""
    return unit(sum(voice([h * (1 + wide * k) for h in hz], sec, mouth, breath, 0.10, 1.1) * g for k, g in ((0, 1.0), (1, 0.6), (-1.4, 0.5))))


def lid_and_candles():
    hollow = [118, 171, 236, 342]   # a box with nobody in it any more
    say = [(230, 300, 60, 1), (610, 540, 100, 0.5), (1500, 1300, 200, 0.15)]
    x = mix((voice([58, 74, 46], 1.0, say, 0.8, 0.9, 2.2) * env(1.0, 0.3, 0.22), 0, 0.8), (dragged(0.8, 260, 1500, 26) * env(0.8, 0.25, 0.2), 0.05, 0.6), (modes(hollow, [0.2, 0.16, 0.1, 0.06], [1, 0.7, 0.5, 0.3], 0.5), 0.72, 0.9))
    save("wake_lid", hall(x, 1.1, 0.25), 0.62)
    x = mix((voice([50, 64, 86], 0.62, say, 0.9, 1.0, 2.6) * env(0.62, 0.42, 0.07, 1.5), 0, 1), (dragged(0.5, 300, 1900, 34) * env(0.5, 0.36, 0.06), 0.04, 0.5))
    save("warn_lid", hall(x, 0.8, 0.18), 0.62)
    # he is gone at once; the lid takes its time, and comes down flat
    x = mix((voice([70, 52, 30], 0.7, say, 1.1, 0.8, 2.0) * env(0.7, 0.03, 0.2), 0, 0.6), (thump(105, 40, 0.6, 0.14), 0.58, 1.3), (modes(hollow, [0.30, 0.24, 0.16, 0.1], [1, 0.8, 0.6, 0.4], 0.8), 0.58, 1.0),
            (click(900, 0.08, 0.014), 0.58, 0.9), (modes(hollow, [0.12, 0.1, 0.07, 0.05], [1, 0.8, 0.6, 0.4], 0.4), 0.80, 0.35), (debris(0.5, 16, 500, 2600, 0.14), 0.60, 0.6))
    save("fall_lid", hall(push(x, 2.0), 1.3, 0.28), 0.8)
    for i in range(3):   # stopped by it: planks, and the room behind them
        x = mix((thump(165 - 14 * i, 62, 0.22, 0.05), 0, 1.0), (modes([h * (1 + 0.05 * i) for h in hollow], [0.16, 0.12, 0.08, 0.05], [1, 0.8, 0.6, 0.5], 0.5), 0, 1.0), (click(1250 + 260 * i, 0.06, 0.008), 0, 0.9), (debris(0.16, 6, 700, 2600, 0.05), 0.01, 0.5))
        save(f"lid_stops_{i + 1}", push(x, 2.0), 0.75)
    x = mix((debris(0.35, 24, 500, 4200, 0.07), 0, 1.0), (swept(0.24, [500, 2400, 900], 0.5) * env(0.24, 0.004, 0.05), 0, 0.7), (thump(150, 50, 0.3, 0.07), 0, 1.0), (modes(hollow, [0.2] * 4, [0.8, 0.8, 0.6, 0.5], 0.5), 0.01, 0.6))
    save("lid_splits", hall(push(x, 2.4), 0.8, 0.2), 0.85)
    x = mix((thump(92, 40, 0.4, 0.09), 0, 1.2), (modes(hollow, [0.10, 0.08, 0.05, 0.03], [1, 0.7, 0.4, 0.3], 0.3), 0, 0.6), (debris(0.2, 7, 400, 1500, 0.06), 0.01, 0.4))
    save("lid_down", x, 0.6)
    for i in range(3):   # a step under it: a foot, and then its edge along the ground
        x = mix((thump(88 + 6 * i, 44, 0.2, 0.05), 0, 1.0), (dragged(0.34, 240, 1300 + 200 * i, 30) * env(0.34, 0.08, 0.09), 0.06, 0.45))
        save(f"lid_step_{i + 1}", x, 0.45)

    oo, ah = [(330, 340, 60, 1), (760, 800, 90, 0.5), (2600, 2600, 260, 0.10)], [(400, 720, 90, 1), (860, 1180, 120, 0.7), (2700, 2800, 280, 0.16)]
    x = choir([220, 233, 207], 1.9, oo, 0.5) * env(1.9, 0.7, 0.42)
    save("wake_mourner", hall(x, 2.6, 0.5), 0.5)
    sizzle = unit(band(white(0.8), 3200, 9000)) * (0.4 + 0.6 * np.clip(unit(band(white(0.8), 8, 60)), 0, 1)) * env(0.8, 0.5, 0.09, 1.6)
    x = mix((choir([207, 220, 233, 277], 1.12, ah, 0.4) * env(1.12, 0.86, 0.06, 1.3), 0, 0.8), (sizzle, 0.32, 0.40), (modes([1410, 2230, 3620], [0.2, 0.14, 0.1], [0.5, 0.4, 0.3], 0.3), 0.20, 0.10))
    save("warn_mourner", hall(x, 1.6, 0.35), 0.55)
    x = mix((choir([233, 311, 175, 98], 1.3, ah, 0.9, 0.03) * env(1.3, 0.05, 0.38), 0, 0.9), (debris(0.5, 12, 1500, 5200, 0.16), 0.12, 0.35), (swept(0.6, [3800, 1500, 500], 0.6) * env(0.6, 0.01, 0.16), 0.05, 0.35))
    save("fall_mourner", hall(x, 2.2, 0.45), 0.62)
    x = mix((swept(0.55, [5200, 2400, 900], 0.5) * env(0.55, 0.012, 0.13), 0, 1.0), (choir([330, 262, 196], 0.45, oo, 1.4) * env(0.45, 0.02, 0.12), 0, 0.5))
    save("candles_out", hall(x, 1.0, 0.25), 0.5)
    x = mix(*[(swept(0.16, [900, 2600, 1500], 0.6) * env(0.16, 0.03, 0.03), 0.09 * i, 0.5 + 0.08 * i) for i in range(5)])
    save("candles_lit", hall(x, 1.0, 0.3), 0.30)
    x = mix((swept(0.30, [700, 3200, 1200], 0.4) * env(0.30, 0.03, 0.06), 0, 1.0), (modes([1730, 2890, 4210], [0.16, 0.1, 0.07], [0.6, 0.4, 0.3], 0.35), 0.01, 0.35))
    save("nail_thrown", x, 0.55)
    say = [choir([196 * r, 196 * r * 1.01], 0.17, ah if i % 3 == 0 else oo, 1.6) * env(0.17, 0.04, 0.04) for i, r in enumerate([1, 1, 1.06, 1, 1, 0.94, 1, 0.89])]
    save("prayer", hall(mix(*[(v, 0.15 * i + 0.03 * (i % 3), 0.8) for i, v in enumerate(say)]), 1.9, 0.45), 0.30)


def sin():
    """The Last Sin: him breathing over the pole, a bell from very far off, the iron taking the weight of a hand, and what stays."""
    global rng
    rng = np.random.default_rng(269)
    mouth = [(480, 420, 260, 1.0), (1150, 980, 380, 0.5), (2500, 2200, 800, 0.25)]

    def breath(sec, up, rasp, seed_hz):
        n = band(white(sec), 260, 3000) * env(sec, sec * up, sec * 0.28, 1.6)
        return mix((unit(n), 0, 1), (voice([seed_hz, seed_hz * 0.86], sec, mouth, 1.6, 0.8, 1.4) * env(sec, sec * up, sec * 0.2, 1.8), 0, rasp))
    save("sin_breath_1", hall(breath(0.55, 0.45, 0.10, 92), 0.5, 0.12), 0.40)              # in
    save("sin_breath_2", hall(breath(0.95, 0.22, 0.28, 84), 0.5, 0.12), 0.45)              # out, and it shakes
    save("sin_breath_3", hall(mix((breath(0.34, 0.5, 0.10, 96), 0, 0.8), (breath(1.1, 0.2, 0.42, 72), 0.36, 1.0)), 0.6, 0.15), 0.5)   # caught, and let go
    far = shaped(hall(bell(98, 6.0, 0.25, 0.1), 3.6, 0.75, 1100, 8.0), lambda f: 1 / (1 + (f / 620) ** 4))
    save("sin_bell", far, 0.55)
    save("sin_grip", hall(mix((dragged(0.30, 300, 1500, 26), 0, 0.6), (modes([311, 742, 1290, 2170], [0.5, 0.35, 0.2, 0.1], [0.5, 0.4, 0.25, 0.12], 0.9), 0.06, 0.5)), 0.6, 0.15), 0.4)
    ring = modes([412, 1030, 1874, 2960], [0.7, 0.5, 0.3, 0.2], [0.5, 0.5, 0.35, 0.2], 1.0)
    save("vestige", hall(mix((unit(ring[::-1]) * env(1.0, 0.85, 0.05), 0, 0.6), (swept(0.9, [300, 900, 260], 0.8) * env(0.9, 0.6, 0.1), 0, 0.5)), 1.2, 0.4, 1800), 0.4)
    save("vestige_cut", hall(mix((swept(0.40, [160, 720, 240], 0.8) * env(0.40, 0.10, 0.08, 1.6), 0, 1), (ring * env(1.0, 0.01, 0.2), 0.10, 0.35), (thump(84, 44, 0.3, 0.08), 0.10, 0.5)), 1.0, 0.3, 2000), 0.6)
    save("vestige_gone", hall(mix((band(white(1.6), 200, 1200) * env(1.6, 0.2, 0.5), 0, 0.7), (unit(ring[::-1]), 0.1, 0.12)), 2.2, 0.5, 1500), 0.35)


def second():
    """The second that is held: it goes low, he tears, the iron has no echo, a body falls; and the one bell, stopped by a hand."""
    global rng
    rng = np.random.default_rng(276)
    dull = lambda x, hz: shaped(x, lambda f: 1 / (1 + (f / hz) ** 4))
    x = mix((tone([98, 60, 41, 36], 1.7) * env(1.7, 0.9, 0.4, 1.5), 0, 1.0), (tone([147, 88, 61, 54], 1.7) * env(1.7, 0.8, 0.3, 1.5), 0, 0.35), (swept(1.5, [2400, 900, 260, 110], 0.7) * env(1.5, 0.12, 0.45), 0, 0.5))
    save("sin_low", dull(x, 900), 0.5)
    wet = mix(*[(band(white(0.12), 700, 3400) * env(0.12, 0.004, 0.02), 0.035 * i + 0.01 * rng.random(), rng.uniform(0.4, 1.0)) for i in range(9)])
    bone = mix(*[(click(hz, 0.07, 0.008), at, 0.9) for hz, at in ((900, 0.05), (640, 0.13), (1300, 0.20), (480, 0.27))])
    gut = voice([70, 120, 88], 0.75, [(420, 640, 220, 1.0), (1100, 1500, 360, 0.6), (2600, 2400, 700, 0.3)], 0.7, 0.9, 3.0) * env(0.75, 0.10, 0.22)
    save("sin_tears", hall(mix((unit(wet), 0, 0.55), (unit(bone), 0, 0.6), (gut, 0.06, 0.9), (thump(120, 38, 0.4, 0.10), 0.10, 0.9)), 0.5, 0.12), 0.75)
    save("sin_cut", mix((swept(0.26, [400, 2600, 900], 0.5) * env(0.26, 0.055, 0.045, 1.4), 0, 1.0), (tone([190, 72], 0.26) * env(0.26, 0.05, 0.05), 0, 0.5)), 0.6)       # quite dry: nothing gives it back
    save("sin_meets", dull(mix((thump(150, 52, 0.22, 0.05), 0, 1.0), (band(white(0.18), 250, 1300) * env(0.18, 0.002, 0.03), 0, 0.5)), 1500), 0.55)
    claws = mix(*[(dragged(0.35, 900, 3600, 30), 0.03 * i, 0.4) for i in range(3)])
    save("sin_falls", hall(mix((thump(96, 34, 0.5, 0.12), 0, 1.0), (unit(claws), 0.05, 0.4), (debris(0.6, 14, 500, 2600, 0.16), 0.03, 0.4)), 0.5, 0.12), 0.65)
    throat = [(520, 330, 220, 1.0), (980, 760, 300, 0.7), (2300, 1900, 700, 0.35)]
    roar = mix((voice([64, 118, 104, 58], 1.7, throat, 0.6, 0.8, 4.0) * env(1.7, 0.10, 0.55), 0, 1.0), (voice([33, 60, 52, 30], 1.7, throat, 0.4, 0.9, 4.0) * env(1.7, 0.08, 0.6), 0, 0.7))
    save("sin_roar", hall(roar, 2.4, 0.4, 2000), 0.8)
    ring = bell(131, 2.0, 0.8, 0.35)
    n = len(ring)
    at = np.arange(n) / SR
    ring = ring * np.where(at < 0.34, 1.0, np.exp(-(at - 0.34) / 0.028))      # the hand
    hand = mix((thump(170, 90, 0.10, 0.02), 0, 1.0), (band(white(0.08), 300, 1500) * env(0.08, 0.002, 0.012), 0, 0.5))
    low = mix((push(thump(92, 27, 1.8, 0.42), 2.2), 0, 1.0), (dull(white(1.2), 190) * env(1.2, 0.004, 0.30) * 6, 0, 0.5))
    crack = mix((debris(0.9, 46, 500, 5200, 0.14), 0, 0.7), (band(white(0.5), 900, 6000) * env(0.5, 0.001, 0.05), 0, 0.6))
    save("sin_returns", mix((unit(low), 0, 1.0), (hall(unit(crack), 1.8, 0.35), 0.0, 0.42), (unit(ring), 0.035, 0.62), (unit(hand), 0.37, 0.30)), 0.95)


def feed():
    """The Devourer gets it down: teeth, the throat closing twice, and a low note that is not contentment."""
    global rng
    rng = np.random.default_rng(271)
    low = [(300, 260, 120, 1.0), (620, 480, 200, 0.4)]
    gulp = lambda top: unit(tone(np.geomspace(top, top * 0.45, 20), 0.16) * env(0.16, 0.03, 0.04))
    x = mix((debris(0.25, 9, 700, 2600, 0.09), 0, 0.45), (gulp(210), 0.34, 0.8), (gulp(170), 0.58, 0.7), (band(white(0.4), 200, 900) * env(0.4, 0.08, 0.10), 0.30, 0.30), (voice([62, 55], 0.9, low, 0.5, 0.7, 2.2) * env(0.9, 0.2, 0.25), 0.70, 0.55))
    save("swallow", hall(x, 0.7, 0.18), 0.5)


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    for part in (her, warnings, dead, fate, loops, night, defence, lid_and_candles, sin, second, feed):
        if len(sys.argv) < 2 or part.__name__ in sys.argv[1:]:
            part()
