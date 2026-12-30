"""Builds the game's sounds into sounds/*.wav, by synthesis: no recordings and no outside packs.

    python tools/sounds.py            every sound
    python tools/sounds.py hit_crush  some

Plain Python, no libraries, and the same output every time (each sound has its own seeded noise).
Mono, 16-bit, 22050 Hz. Godot imports the files; scripts/core/sfx.gd plays them by name. Loops (names
starting amb_ or drone) are made seamless by crossfading their tail into their head.

Kept short and fairly quiet on purpose: nobody has listened to these yet. To change one, change its
recipe below and run this again.
"""
import math
import os
import random
import struct
import sys
import wave

RATE = 22050
OUT = os.path.join(os.path.dirname(__file__), "..", "sounds")
TAU = math.tau


# --- Building blocks: every sound is a list of floats in -1..1. ---

def silence(seconds):
    return [0.0] * int(seconds * RATE)


def noise(seconds, rng):
    return [rng.uniform(-1.0, 1.0) for _ in range(int(seconds * RATE))]


def brown(seconds, rng):
    """Noise with its weight in the lows: rumble."""
    out, v = [], 0.0
    for _ in range(int(seconds * RATE)):
        v = (v + rng.uniform(-1.0, 1.0) * 0.05) * 0.998
        out.append(v * 6.0)
    return out


def tone(seconds, freq, shape="sine", phase=0.0):
    """freq may be a number or a function of time (a glide)."""
    out, p = [], phase
    for i in range(int(seconds * RATE)):
        f = freq(i / RATE) if callable(freq) else freq
        p += f / RATE
        x = p % 1.0
        if shape == "sine":
            out.append(math.sin(TAU * x))
        elif shape == "saw":
            out.append(2.0 * x - 1.0)
        elif shape == "square":
            out.append(1.0 if x < 0.5 else -1.0)
        else:  # triangle
            out.append(4.0 * abs(x - 0.5) - 1.0)
    return out


def env(sig, attack=0.005, decay=0.2, hold=0.0, curve=1.0):
    """A quick rise, an optional hold, then an exponential fall (decay = time to about -60 dB)."""
    out = []
    a, h = int(attack * RATE), int(hold * RATE)
    k = 6.9 / max(decay * RATE, 1.0)
    for i, x in enumerate(sig):
        if i < a:
            g = (i / max(a, 1)) ** curve
        elif i < a + h:
            g = 1.0
        else:
            g = math.exp(-k * (i - a - h))
        out.append(x * g)
    return out


def bell(sig):
    """Swell up and down over the whole length: a whoosh's shape."""
    n = len(sig)
    return [x * math.sin(math.pi * i / max(n - 1, 1)) ** 2 for i, x in enumerate(sig)]


def fade(sig, inn=0.01, out=0.03):
    n = len(sig)
    a, b = int(inn * RATE), int(out * RATE)
    res = list(sig)
    for i in range(min(a, n)):
        res[i] *= i / a
    for i in range(min(b, n)):
        res[n - 1 - i] *= i / b
    return res


def lowpass(sig, cutoff):
    """One pole. cutoff in Hz, or a function of time."""
    out, y = [], 0.0
    for i, x in enumerate(sig):
        c = cutoff(i / RATE) if callable(cutoff) else cutoff
        a = 1.0 - math.exp(-TAU * c / RATE)
        y += a * (x - y)
        out.append(y)
    return out


def highpass(sig, cutoff):
    low = lowpass(sig, cutoff)
    return [x - l for x, l in zip(sig, low)]


def band(sig, centre, q=4.0):
    """A resonant band (state variable filter). centre in Hz, or a function of time."""
    out, low, bp = [], 0.0, 0.0
    damp = 1.0 / q
    for i, x in enumerate(sig):
        c = centre(i / RATE) if callable(centre) else centre
        f = 2.0 * math.sin(math.pi * min(c, RATE / 6.0) / RATE)
        low += f * bp
        high = x - low - damp * bp
        bp += f * high
        out.append(bp)
    return out


def formants(sig, freqs, q=6.0, gains=None):
    gains = gains or [1.0] * len(freqs)
    parts = [band(sig, f, q) for f in freqs]
    return [sum(p[i] * g for p, g in zip(parts, gains)) for i in range(len(sig))]


def rough(sig, rate, depth, rng):
    """Amplitude flutter, for growls and rattles."""
    out, p = [], 0.0
    for i, x in enumerate(sig):
        p += rate * (1.0 + rng.uniform(-0.3, 0.3)) / RATE
        out.append(x * (1.0 - depth * (0.5 + 0.5 * math.sin(TAU * p))))
    return out


def mix(*parts):
    """Lay sounds over each other. A part may be (signal, gain) or (signal, gain, start seconds)."""
    norm = []
    for part in parts:
        if isinstance(part, tuple):
            sig, gain = part[0], part[1]
            start = int(part[2] * RATE) if len(part) > 2 else 0
        else:
            sig, gain, start = part, 1.0, 0
        norm.append((sig, gain, start))
    n = max(start + len(sig) for sig, _, start in norm)
    out = [0.0] * n
    for sig, gain, start in norm:
        for i, x in enumerate(sig):
            out[start + i] += x * gain
    return out


def gain(sig, g):
    return [x * g for x in sig]


def reverb(sig, room=0.6, wet=0.3, tail=0.8):
    """A small Schroeder reverb: four combs and two allpasses. room is 0..1, tail in seconds."""
    pad = sig + [0.0] * int(tail * RATE)
    combs = [1116, 1188, 1277, 1356]
    fb = 0.7 + 0.25 * room
    acc = [0.0] * len(pad)
    for length in combs:
        length = int(length * RATE / 44100)
        buf = [0.0] * length
        idx, damp = 0, 0.0
        for i, x in enumerate(pad):
            y = buf[idx]
            damp = y * 0.6 + damp * 0.4
            buf[idx] = x + damp * fb
            idx = (idx + 1) % length
            acc[i] += y * 0.25
    for length in (556, 441):
        length = int(length * RATE / 44100)
        buf = [0.0] * length
        idx = 0
        for i, x in enumerate(acc):
            b = buf[idx]
            y = -x + b
            buf[idx] = x + b * 0.5
            idx = (idx + 1) % length
            acc[i] = y
    return [d * (1.0 - wet) + w * wet for d, w in zip(pad, acc)]


def pluck(seconds, freq, rng, bright=0.5):
    """A plucked string (Karplus-Strong)."""
    period = int(RATE / freq)
    buf = [rng.uniform(-1.0, 1.0) for _ in range(period)]
    out = []
    for i in range(int(seconds * RATE)):
        a, b = buf[i % period], buf[(i + 1) % period]
        v = (a * bright + b * (1.0 - bright)) * 0.996
        buf[i % period] = v
        out.append(a)
    return out


def partials(seconds, freqs, decays, amps=None):
    """Struck metal: inharmonic sines, each dying at its own rate."""
    amps = amps or [1.0] * len(freqs)
    parts = [env(tone(seconds, f), 0.001, d) for f, d in zip(freqs, decays)]
    return mix(*[(p, a) for p, a in zip(parts, amps)])


def loop(sig, cross=1.0):
    """Seamless: the last `cross` seconds fade into the first."""
    c = int(cross * RATE)
    body = sig[:len(sig) - c]
    for i in range(c):
        t = i / c
        body[i] = body[i] * t + sig[len(sig) - c + i] * (1.0 - t)
    return body


def normal(sig, peak):
    top = max((abs(x) for x in sig), default=0.0)
    return sig if top == 0.0 else [x * peak / top for x in sig]


# --- Recipes. Each takes its own seeded rng and returns a signal; `peak` sets how loud it is. ---

def whoosh(rng, seconds, lo, hi, q=1.6):
    n = noise(seconds, rng)
    sweep = lambda t: lo + (hi - lo) * math.sin(math.pi * min(t / seconds, 1.0))
    return bell(band(n, sweep, q))


def thud(rng, seconds, freq, crunch=0.3, cut=900.0):
    body = env(tone(seconds, lambda t: freq * (1.0 + 1.5 * math.exp(-t * 40.0))), 0.002, seconds * 0.6)
    grit = env(lowpass(noise(seconds, rng), cut), 0.001, seconds * 0.35)
    return mix((body, 1.0), (grit, crunch))


def voice(rng, seconds, pitch, vowels, breath=0.2, growl=0.0, shape="saw", q=5.0):
    """A creature's cry: a buzzing source shaped by formants. pitch is a function of time (0..1 of the
    length); vowels is a list of formant sets, glided across."""
    src = tone(seconds, lambda t: pitch(t / seconds) * (1.0 + rng.uniform(-0.02, 0.02)), shape)
    src = mix((src, 1.0), (noise(seconds, rng), breath))
    if growl:
        src = rough(src, 34.0, growl, rng)
    parts = []
    n = len(src)
    for k, vowel in enumerate(vowels):
        shaped = formants(src, vowel, q)
        lo, hi = k / len(vowels), (k + 1) / len(vowels)
        w = []
        for i in range(n):
            t = i / n
            centre = (lo + hi) / 2
            w.append(max(0.0, 1.0 - abs(t - centre) / (hi - lo)) if len(vowels) > 1 else 1.0)
        parts.append([s * g for s, g in zip(shaped, w)])
    out = [sum(p[i] for p in parts) for i in range(n)]
    return fade(env(out, 0.02, seconds * 0.9, hold=seconds * 0.3), 0.01, 0.05)


A, E, O, U, I = (730, 1090, 2440), (530, 1840, 2480), (570, 840, 2410), (300, 870, 2240), (390, 1990, 2550)


def make(name, rng):
    r = rng
    # Swings and footwork.
    if name == "swing":
        return whoosh(r, 0.18, 700, 2200), 0.35
    if name == "swing_heavy":
        return whoosh(r, 0.3, 300, 1100, 1.2), 0.45
    if name == "dodge":
        return mix((whoosh(r, 0.16, 500, 1600), 1.0), (env(highpass(noise(0.12, r), 2500), 0.005, 0.08), 0.15)), 0.3
    if name == "throw":
        return whoosh(r, 0.2, 900, 2600, 2.0), 0.3
    # Blows landing.
    if name in ("hit", "hit_slash"):
        slice_ = env(highpass(noise(0.14, r), 1800), 0.001, 0.09)
        return mix((thud(r, 0.18, 110, 0.4), 0.8), (slice_, 0.7)), 0.6
    if name == "hit_pierce":
        click = env(band(noise(0.05, r), 3200, 3.0), 0.0005, 0.03)
        return mix((thud(r, 0.12, 140, 0.2), 0.7), (click, 1.0)), 0.55
    if name in ("heavy", "hit_crush"):
        crack = env(band(noise(0.1, r), 1400, 2.0), 0.001, 0.06)
        return mix((thud(r, 0.34, 62, 0.6, 600), 1.0), (crack, 0.4)), 0.75
    if name == "hit_magic":
        zap = env(tone(0.3, lambda t: 1100 * math.exp(-t * 9.0) + 160, "square"), 0.002, 0.22)
        fizz = env(band(noise(0.3, r), lambda t: 4000 - 9000 * t, 2.0), 0.002, 0.2)
        return mix((lowpass(zap, 2500), 0.45), (fizz, 0.5), (thud(r, 0.15, 120, 0.1), 0.4)), 0.55
    # Guarding.
    if name == "block_shield":
        wood = partials(0.3, [150, 331, 523], [0.12, 0.08, 0.05], [1.0, 0.5, 0.25])
        return mix((wood, 1.0), (env(lowpass(noise(0.1, r), 1200), 0.001, 0.05), 0.4)), 0.6
    if name in ("block", "block_steel"):
        clang = partials(0.45, [1250, 1873, 2651, 3307], [0.3, 0.22, 0.14, 0.1], [1.0, 0.6, 0.4, 0.25])
        return mix((clang, 1.0), (env(highpass(noise(0.03, r), 3000), 0.0005, 0.02), 0.5)), 0.45
    if name == "parry":
        ring = partials(0.9, [1760, 2637, 3520, 4186], [0.7, 0.5, 0.35, 0.25], [1.0, 0.7, 0.4, 0.3])
        return reverb(ring, 0.4, 0.2, 0.4), 0.45
    # Bodies.
    if name == "knockdown":
        return mix((thud(r, 0.35, 70, 0.5, 500), 1.0), (env(lowpass(noise(0.25, r), 2500), 0.01, 0.2), 0.2, 0.05)), 0.6
    if name == "fall":
        dust = env(lowpass(noise(0.5, r), 1800), 0.02, 0.4)
        return mix((thud(r, 0.45, 55, 0.6, 450), 1.0), (dust, 0.3, 0.04)), 0.7
    if name == "death":
        clatter = mix(*[(env(partials(0.2, [2200 + 400 * k, 3100 + 300 * k], [0.08, 0.05]), 0.001, 0.08), 0.25, 0.1 + 0.07 * k) for k in range(3)])
        return mix((thud(r, 0.4, 60, 0.5, 500), 1.0), (clatter, 1.0)), 0.6
    if name.startswith("step_stone"):
        k = int(name[-1])
        tap = env(band(noise(0.08, r), 900 + 260 * k, 1.5), 0.001, 0.045)
        return mix((tap, 1.0), (env(tone(0.06, 90 + 12 * k), 0.001, 0.03), 0.4)), 0.22
    if name.startswith("step_water"):
        k = int(name[-1])
        splash = env(band(noise(0.25, r), lambda t: 1200 + 900 * math.sin(t * 30 + k), 1.2), 0.01, 0.18)
        drops = mix(*[(env(tone(0.05, lambda t, f=900 + 500 * j + 200 * k: f * (1 + 4 * t)), 0.001, 0.03), 0.2, 0.05 + 0.04 * j) for j in range(3)])
        return mix((splash, 1.0), (drops, 1.0)), 0.25
    # Shots.
    if name == "bow":
        twang = env(pluck(0.35, 98, r, 0.45), 0.001, 0.3)
        return mix((lowpass(twang, 1800), 1.0), (whoosh(r, 0.2, 1500, 3500, 2.5), 0.3, 0.03)), 0.45
    if name == "crossbow":
        click = env(band(noise(0.04, r), 2500, 3.0), 0.0005, 0.02)
        twang = env(pluck(0.25, 147, r, 0.4), 0.001, 0.18)
        return mix((click, 0.8), (lowpass(twang, 2200), 1.0, 0.01), (thud(r, 0.1, 160, 0.2), 0.4)), 0.45
    # Spells, by colour.
    if name == "cast_white":
        notes = [784, 988, 1175, 1568]
        chime = mix(*[(env(tone(0.7, f), 0.003, 0.5), 0.3, 0.05 * k) for k, f in enumerate(notes)])
        return reverb(chime, 0.6, 0.3, 0.6), 0.4
    if name == "cast_red":
        roar = env(lowpass(noise(0.6, r), lambda t: 400 + 2500 * math.sin(math.pi * min(t / 0.6, 1.0))), 0.08, 0.5)
        crackle = [x if r.random() < 0.004 else 0.0 for x in noise(0.6, r)]
        return mix((roar, 1.0), (env(crackle, 0.05, 0.5), 2.0)), 0.5
    if name == "cast_blue":
        glass = mix(*[(env(rough(tone(0.8, f), 12.0, 0.5, r), 0.01, 0.6), 0.3) for f in (1320, 1980, 2489, 3135)])
        return reverb(glass, 0.5, 0.3, 0.5), 0.35
    if name == "cast_green":
        rustle = bell(band(noise(0.7, r), lambda t: 700 + 500 * math.sin(t * 9), 1.0))
        hum = env(tone(0.7, 110, "triangle"), 0.1, 0.6)
        return mix((rustle, 1.0), (hum, 0.35)), 0.4
    if name == "cast_black":
        low = env(mix((tone(0.9, 55, "saw"), 0.5), (tone(0.9, 58.3, "saw"), 0.5), (tone(0.9, 82.4, "saw"), 0.3)), 0.15, 0.7)
        whisper = bell(band(noise(0.9, r), lambda t: 2400 - 1500 * t, 3.0))
        return mix((lowpass(low, 400), 1.0), (whisper, 0.5)), 0.5
    # Denizens: a cry on spotting you, and one when hurt.
    if name.endswith("_spot") or name.endswith("_hurt"):
        return creature(name, r)
    # A Nemesis finding you.
    if name.startswith("nemesis_"):
        return nemesis(name[8:], r)
    # Places.
    if name == "amb_dungeon":
        return dungeon_air(r), 0.3
    if name == "amb_road":
        return road_air(r), 0.3
    if name == "amb_town":
        return town_air(r), 0.3
    if name == "drone":
        return drone(r), 0.35
    # The interface and old cues.
    if name == "alarm":
        horn = env(mix((tone(1.3, 146.8, "saw"), 0.5), (tone(1.3, 220, "saw"), 0.3), (tone(1.3, 147.6, "saw"), 0.4)), 0.12, 1.0, hold=0.3)
        return reverb(lowpass(horn, 900), 0.7, 0.3, 0.8), 0.5
    if name == "learn":
        return reverb(mix((env(tone(0.6, 523), 0.003, 0.5), 0.5), (env(tone(0.6, 784), 0.003, 0.5), 0.5, 0.08)), 0.4, 0.25, 0.4), 0.35
    if name == "coin":
        return mix((env(partials(0.3, [2100, 3150], [0.15, 0.1]), 0.001, 0.2), 1.0), (env(partials(0.3, [2600, 3900], [0.15, 0.1]), 0.001, 0.2), 0.8, 0.07)), 0.35
    if name == "door":
        creak = env(band(tone(0.8, lambda t: 70 + 40 * math.sin(t * 7), "saw"), lambda t: 900 + 400 * math.sin(t * 5), 8.0), 0.05, 0.6, hold=0.2)
        return mix((creak, 1.0), (thud(r, 0.3, 60, 0.3), 0.8, 0.6)), 0.45
    if name == "tick":
        return env(tone(0.04, 900), 0.001, 0.02), 0.25
    # The cauldron at work.
    if name == "grind":  # a pestle crunching something in a stone bowl
        grit = rough(band(noise(0.22, r), 1800, 1.2), 40.0, 0.8, r)
        return mix((env(grit, 0.004, 0.18), 1.0), (thud(r, 0.12, 120, 0.5, 600), 0.5)), 0.3
    if name == "bellows":  # one breath of the bellows into the coals
        return mix((bell(lowpass(brown(0.45, r), 700)), 1.0), (bell(band(noise(0.45, r), 500, 1.5)), 0.4)), 0.3
    if name == "bubble":  # a plop from the pot
        return reverb(env(tone(0.14, lambda t: 260 + 2600 * t, "sine"), 0.003, 0.1), 0.4, 0.2, 0.2), 0.3
    if name == "stir":  # the spoon going round
        slosh = band(noise(0.5, r), lambda t: 500 + 300 * math.sin(t * TAU * 2), 3.0)
        return bell(lowpass(slosh, 1600)), 0.25
    if name == "pour":  # a trickle into glass
        drops = silence(0.7)
        for k in range(9):
            f = 900 + 80 * k + r.uniform(-60, 60)
            drops = mix((drops, 1.0), (env(tone(0.06, lambda t, f=f: f * (1 + 2 * t)), 0.002, 0.05), 0.5, 0.06 * k + r.uniform(0, 0.03)))
        return mix((drops, 1.0), (bell(band(noise(0.7, r), 2400, 2.0)), 0.3)), 0.3
    raise SystemExit("no recipe for " + name)


# Who cries how: pitch (start, end), vowels, breath, growl, source shape, length.
CREATURES = {
    "goblin": dict(pitch=(420, 560), vowels=[E, I], breath=0.25, growl=0.35, shape="saw", seconds=0.32),
    "hobgoblin": dict(pitch=(170, 140), vowels=[A, O], breath=0.15, growl=0.2, shape="saw", seconds=0.36),
    "orc": dict(pitch=(95, 80), vowels=[O, A], breath=0.3, growl=0.7, shape="saw", seconds=0.5),
    "bandit": dict(pitch=(190, 150), vowels=[E, I], breath=0.2, growl=0.05, shape="saw", seconds=0.3),
    "dead": dict(pitch=(110, 85), vowels=[U, O], breath=0.9, growl=0.8, shape="triangle", seconds=0.8),
    "beast": dict(pitch=(85, 75), vowels=[O], breath=0.6, growl=0.8, shape="saw", seconds=0.55),
    "vermin": dict(pitch=(900, 1300), vowels=[I], breath=0.7, growl=0.5, shape="square", seconds=0.22),
}


def creature(name, r):
    kind, what = name.rsplit("_", 1)
    c = CREATURES[kind]
    lo, hi = c["pitch"]
    if what == "hurt":  # higher, shorter, rising then falling
        seconds = c["seconds"] * 0.6
        pitch = lambda t: lo * 1.35 * (1.0 + 0.4 * math.sin(math.pi * t))
    else:
        seconds = c["seconds"]
        pitch = lambda t: lo + (hi - lo) * t
    cry = voice(r, seconds, pitch, c["vowels"], c["breath"], c["growl"], c["shape"])
    if kind == "vermin":
        cry = mix((cry, 0.7), (env(highpass(noise(seconds, r), 4000), 0.02, seconds), 0.4))
    return reverb(cry, 0.5, 0.15, 0.3), 0.5


def nemesis(shape, r):
    if shape == "hound":
        howl = voice(r, 2.2, lambda t: 260 + 260 * math.sin(math.pi * min(t * 1.3, 1.0)) - 80 * t, [U, O, U], 0.3, 0.15, "saw", 8.0)
        return reverb(howl, 0.85, 0.4, 1.5), 0.55
    if shape == "king":
        toll = partials(3.0, [65.4, 130.8 * 1.01, 196.0 * 0.99, 261.6 * 1.02, 345.0], [2.8, 2.0, 1.4, 1.0, 0.6], [1.0, 0.6, 0.4, 0.3, 0.2])
        return reverb(toll, 0.9, 0.4, 1.5), 0.6
    if shape == "warden":
        grind = env(highpass(lowpass(brown(2.0, r), 300), 30), 0.4, 1.6, hold=0.4)
        return reverb(mix((grind, 1.0), (thud(r, 0.6, 45, 0.7, 400), 1.0, 1.3)), 0.8, 0.35, 1.2), 0.7
    if shape == "saint":
        choir = mix(*[(voice(r, 2.4, lambda t, f=f: f, [A, O], 0.1, 0.0, "saw", 10.0), 0.3) for f in (220, 277.2, 329.6, 440 * 1.005)])
        return reverb(choir, 0.9, 0.45, 1.6), 0.5
    if shape == "eater":
        swell = env(band(noise(2.4, r), lambda t: 300 + 2500 * (t / 2.4) ** 2, 4.0), 1.8, 0.5, curve=2.0)
        sub = env(tone(2.4, lambda t: 40 + 10 * t), 1.5, 0.8, curve=2.0)
        return reverb(mix((swell, 1.0), (sub, 0.8)), 0.8, 0.35, 1.0), 0.55
    raise SystemExit("no Nemesis " + shape)


def dungeon_air(r):
    secs = 12.0
    rumble = lowpass(brown(secs + 1, r), 140)
    air = rough(band(noise(secs + 1, r), 420, 1.5), 0.15, 0.6, r)
    drips = silence(secs + 1)
    for _ in range(7):
        at = r.uniform(0.3, secs - 0.5)
        f = r.uniform(1200, 2200)
        d = env(tone(0.12, lambda t, f=f: f * (1.0 - 2.5 * t)), 0.001, 0.08)
        drips = mix((drips, 1.0), (d, r.uniform(0.15, 0.35), at))
    drips = reverb(drips[:int((secs + 1) * RATE)], 0.9, 0.5, 0.0)
    return loop(mix((rumble, 0.5), (air, 0.25), (drips, 1.0))[:int((secs + 1) * RATE)], 1.0)


def road_air(r):
    """Soft and low: wind in gusts, leaves stirring when it blows, and now and then a bird some way off."""
    secs = 20.0
    n = secs + 1
    gust = lambda t: 0.45 + 0.55 * (0.5 + 0.5 * math.sin(TAU * t * 2 / n + 0.7)) * (0.6 + 0.4 * math.sin(TAU * t * 3 / n + 2.1))
    wind = lowpass(lowpass(brown(n, r), 260), 400)
    wind = [x * gust(i / RATE) for i, x in enumerate(wind)]
    leaves = lowpass(highpass(noise(n, r), 1200), 3500)
    leaves = [x * gust(i / RATE) ** 3 for i, x in enumerate(leaves)]
    birds = silence(n)
    for _ in range(4):
        at = r.uniform(1.0, secs - 2.0)
        base = r.uniform(1700, 2600)
        for j in range(r.randint(2, 3)):
            note = env(tone(0.16, lambda t, b=base: b * (1.0 - 0.25 * t / 0.16)), 0.02, 0.14)
            birds = mix((birds, 1.0), (note, 1.0, at + 0.22 * j))
    birds = reverb(birds[:int(n * RATE)], 0.8, 0.45, 0.0)
    return loop(mix((wind, 1.0), (leaves, 0.05), (birds, 0.035))[:int(n * RATE)], 1.5)


def town_air(r):
    """A low murmur of people somewhere near, no words in it, and far off now and then a hammer on iron."""
    secs = 20.0
    n = secs + 1
    murmur = silence(n)
    for k in range(4):
        voice = band(brown(n, r), r.uniform(280, 520), 1.5)
        rate = r.uniform(0.15, 0.35)
        ph = r.uniform(0, TAU)
        swell = [x * (0.5 + 0.5 * math.sin(TAU * rate * i / RATE + ph)) ** 2 for i, x in enumerate(voice)]
        murmur = mix((murmur, 1.0), (lowpass(swell, 800), 0.25))
    hammer = silence(n)
    at = r.uniform(1.0, 4.0)
    while at < secs - 1.0:
        for j in range(3):
            strike = lowpass(env(partials(0.4, [1200, 1900, 2700], [0.3, 0.22, 0.15]), 0.001, 0.3), 2200)
            hammer = mix((hammer, 1.0), (strike, 1.0, at + 0.55 * j))
        at += r.uniform(6.0, 9.0)
    hammer = reverb(hammer[:int(n * RATE)], 0.85, 0.5, 0.0)
    air = lowpass(lowpass(brown(n, r), 200), 300)
    return loop(mix((murmur, 1.0), (hammer, 0.04), (air, 0.4))[:int(n * RATE)], 1.5)


def drone(r):
    secs = 8.0
    voices = [(55.0, 0.5), (55.4, 0.4), (82.4, 0.3), (110.3, 0.15), (77.8, 0.12)]
    body = mix(*[(tone(secs + 1, f, "saw"), g) for f, g in voices])
    body = lowpass(body, lambda t: 260 + 90 * math.sin(TAU * t / (secs + 1)))
    return loop(body, 1.0)


NAMES = (["swing", "swing_heavy", "dodge", "throw", "hit", "hit_slash", "hit_pierce", "heavy", "hit_crush", "hit_magic",
          "block", "block_shield", "block_steel", "parry", "knockdown", "fall", "death",
          "step_stone1", "step_stone2", "step_stone3", "step_stone4", "step_water1", "step_water2", "step_water3",
          "bow", "crossbow", "cast_white", "cast_red", "cast_blue", "cast_green", "cast_black"]
         + [f"{k}_{w}" for k in CREATURES for w in ("spot", "hurt")]
         + [f"nemesis_{s}" for s in ("hound", "king", "warden", "saint", "eater")]
         + ["amb_dungeon", "amb_road", "amb_town", "drone", "alarm", "learn", "coin", "door", "tick", "grind", "bellows", "bubble", "stir", "pour"])


def write(name, sig, peak):
    sig = normal(sig, peak)
    if not (name.startswith("amb_") or name == "drone"):
        sig = fade(sig, 0.002, 0.02)
    data = b"".join(struct.pack("<h", int(max(-1.0, min(1.0, x)) * 32000)) for x in sig)
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(data)


def main():
    os.makedirs(OUT, exist_ok=True)
    wanted = sys.argv[1:] or NAMES
    for name in wanted:
        rng = random.Random(sum(ord(c) * (i + 1) for i, c in enumerate(name)))
        sig, peak = make(name, rng)
        write(name, sig, peak)
        print(f"built {name} ({len(sig) / RATE:.2f} s)")


if __name__ == "__main__":
    main()
