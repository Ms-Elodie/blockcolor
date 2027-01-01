"""Synthesise the game and vehicle sound effects from scratch (CC0).

usage, from the repository root: python3 tools/build_sounds.py
needs: numpy, soundfile
"""

import os

import numpy as np
import soundfile as sf

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "mods")
RATE = 44100
rng = np.random.default_rng(20240607)


def t(seconds):
    return np.arange(int(seconds * RATE)) / RATE


def noise(seconds):
    return rng.uniform(-1, 1, int(seconds * RATE))


def lowpass(x, cutoff):
    a = np.exp(-2 * np.pi * cutoff / RATE)
    out = np.empty_like(x)
    acc = 0.0
    for i, v in enumerate(x):
        acc = (1 - a) * v + a * acc
        out[i] = acc
    return out


def highpass(x, cutoff):
    return x - lowpass(x, cutoff)


def decay(seconds, rate, attack=0.004):
    x = t(seconds)
    return np.minimum(1, x / attack) * np.exp(-rate * x)


def sine(freq, seconds):
    return np.sin(2 * np.pi * freq * t(seconds))


def sweep(start, end, seconds):
    freq = np.linspace(start, end, int(seconds * RATE))
    return np.sin(2 * np.pi * np.cumsum(freq) / RATE)


def normalise(x, level=0.8):
    return x / max(1e-9, np.abs(x).max()) * level


def fade_edges(x, ms=6):
    n = int(ms / 1000 * RATE)
    x = x.copy()
    x[:n] *= np.linspace(0, 1, n)
    x[-n:] *= np.linspace(1, 0, n)
    return x


def save(mod, name, x, level=0.8):
    x = fade_edges(normalise(x, level))
    path = os.path.join(ROOT, mod, "sounds", name)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    sf.write(path, x, RATE, format="OGG", subtype="VORBIS")


def loop_tone(seconds, freqs, noise_level, cutoff):
    # whole numbers of cycles per frequency, so the loop has no seam
    x = t(seconds)
    out = sum(np.sin(2 * np.pi * round(f * seconds) / seconds * x) * a
              for f, a in freqs)
    hiss = lowpass(noise(seconds), cutoff)
    return out + noise_level * hiss


# blocks: dig, dug, place, footstep
def block_sound(freq, seconds, rate, grit):
    body = sweep(freq * 1.4, freq, seconds) * decay(seconds, rate)
    crunch = lowpass(noise(seconds), 2400) * decay(seconds, rate * 1.6) * grit
    return body + crunch


save("base/bc_core", "default_dig_blockcolor.1.ogg", block_sound(300, 0.2, 22, 0.7))
save("base/bc_core", "default_dug_blockcolor.1.ogg", block_sound(200, 0.24, 18, 0.9))
save("base/bc_core", "default_place_blockcolor.1.ogg", block_sound(420, 0.16, 28, 0.35))
save("base/bc_core", "default_footsteep_blockcolor.1.ogg", block_sound(150, 0.18, 26, 0.6), 0.6)

# doors
def door(opening):
    length = 0.6
    creak = sweep(180, 260, length) if opening else sweep(260, 180, length)
    creak = creak * np.sin(np.pi * t(length) / length) * 0.3
    out = np.zeros(int(0.9 * RATE))
    out[:len(creak)] += creak
    hit = lowpass(noise(0.25), 500) * decay(0.25, 16, 0.002)
    start = int((0.02 if opening else 0.5) * RATE)
    out[start:start + len(hit)] += hit
    return out

save("blocks/bc_doors", "doors_door_open.ogg", door(True), 0.7)
save("blocks/bc_doors", "doors_door_close.ogg", door(False), 0.8)

# awards: three rising bell notes
bells = np.zeros(int(1.3 * RATE))
for k, f in enumerate((660, 880, 1320)):
    n = t(0.9)
    bell = (np.sin(2 * np.pi * f * n) + 0.4 * np.sin(2 * np.pi * f * 2.76 * n)) * decay(0.9, 5)
    at = int(k * 0.16 * RATE)
    bells[at:at + len(bell)] += bell
save("player/bc_awards", "awards_trophy.ogg", bells, 0.7)

# piano: one struck string at A4, pitched by the game
piano = np.zeros(int(1.4 * RATE))
n = t(1.4)
for h, a in ((1, 1), (2, 0.5), (3, 0.3), (4, 0.15), (5, 0.08)):
    piano += a * np.sin(2 * np.pi * 440 * h * n) * np.exp(-(2.2 + 1.5 * h) * n)
piano *= np.minimum(1, n / 0.004)
piano += 0.15 * lowpass(noise(1.4), 3000) * np.exp(-40 * n)
save("player/bc_phone", "bc_piano.ogg", piano, 0.8)

# animals
def meow():
    d = 0.55
    f = 500 + 350 * np.sin(np.pi * np.linspace(0, 1, int(d * RATE))) ** 0.7
    voice = np.sin(2 * np.pi * np.cumsum(f) / RATE)
    voice += 0.5 * np.sin(4 * np.pi * np.cumsum(f) / RATE)
    return voice * np.sin(np.pi * t(d) / d) ** 1.2

def bark():
    out = np.zeros(int(0.5 * RATE))
    for at in (0.0, 0.22):
        d = 0.16
        f = np.linspace(420, 230, int(d * RATE))
        b = (np.sign(np.sin(2 * np.pi * np.cumsum(f) / RATE)) * 0.4
             + np.sin(2 * np.pi * np.cumsum(f) / RATE))
        b = lowpass(b, 1800) * decay(d, 14, 0.008)
        i = int(at * RATE)
        out[i:i + len(b)] += b
    return out

save("nature/bc_animals", "mobs_animal_cat.ogg", meow(), 0.6)
save("nature/bc_animals", "mobs_animal_dog.ogg", bark(), 0.7)

# cars
horn_len = 0.5
horn = (sine(392, horn_len) + sine(494, horn_len) + 0.3 * sine(784, horn_len))
horn = np.sign(horn) * 0.3 + horn * 0.5
save("vehicles/bc_cars", "driftcar_horn.ogg", horn * np.minimum(1, t(horn_len) / 0.02), 0.6)
siren = sweep(650, 1000, 0.35)
siren = np.concatenate([siren, sweep(1000, 650, 0.35)])
siren = np.sign(siren) * 0.3 + siren
save("vehicles/bc_cars", "driftcar_siren.ogg", siren, 0.5)

# carts: wheels rumbling on rails, three variants, loopable
for k in (1, 2, 3):
    length = 1.4
    rumble = lowpass(noise(length), 700 + 150 * k)
    joints = np.zeros_like(rumble)
    for at in np.arange(0.1 * k, length, 0.35):
        i = int(at * RATE)
        hit = highpass(noise(0.05), 800) * decay(0.05, 60, 0.001)
        joints[i:i + len(hit)] += hit
    save("vehicles/bc_carts", f"carts_cart_moving.{k}.ogg", rumble + 0.6 * joints, 0.5)

# hovercraft
loop = loop_tone(2.0, ((55, 1), (110, 0.6), (165, 0.3)), 3.0, 900)
save("vehicles/bc_hovercraft", "hovercraft_thrust_loop.ogg", loop, 0.6)
fade = loop_tone(1.0, ((55, 1), (110, 0.6)), 3.0, 900) * np.linspace(1, 0, RATE) ** 2
save("vehicles/bc_hovercraft", "hovercraft_thrust_fade.ogg", fade, 0.6)
jump = (sweep(180, 520, 0.3) * decay(0.3, 6) + 0.4 * lowpass(noise(0.3), 1500) * decay(0.3, 9))
save("vehicles/bc_hovercraft", "hovercraft_jump.ogg", jump, 0.7)
bounce = sweep(260, 90, 0.25) * decay(0.25, 14) + 0.3 * lowpass(noise(0.25), 900) * decay(0.25, 20)
save("vehicles/bc_hovercraft", "hovercraft_bounce.ogg", bounce, 0.7)
