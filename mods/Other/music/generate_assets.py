"""Generate original BlockColor ambience and villager sound effects with Blender."""

import math
import os
import random
import struct
import tempfile
import wave

import bpy


ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
SAMPLE_RATE = 22050
FPS = 24


def write_wave(path, samples, channels):
    with wave.open(path, "wb") as target:
        target.setnchannels(channels)
        target.setsampwidth(2)
        target.setframerate(SAMPLE_RATE)
        frames = bytearray()
        for sample in samples:
            values = sample if channels == 2 else (sample,)
            for value in values:
                frames.extend(struct.pack("<h", max(-32767, min(32767, int(value * 32767)))))
        target.writeframes(frames)


def smoothstep(value):
    value = max(0.0, min(1.0, value))
    return value * value * (3.0 - 2.0 * value)


def ambient_music():
    duration = 48.0
    chords = (
        (132, 165, 196, 264),
        (175, 220, 264, 330),
        (147, 175, 220, 294),
        (196, 247, 294, 392),
    )
    samples = []
    for frame in range(int(duration * SAMPLE_RATE)):
        time = frame / SAMPLE_RATE
        section = int(time // 12) % 4
        local = time % 12
        fade = 2.0
        next_weight = smoothstep(local / fade) if local < fade else 0.0
        previous = (section - 1) % 4
        current = section
        if local < fade:
            old_weight = 1.0 - next_weight
        else:
            old_weight = 0.0
            next_weight = 1.0
        value = 0.0
        for chord_index, weight in ((previous, old_weight), (current, next_weight)):
            for tone_index, frequency in enumerate(chords[chord_index]):
                level = (0.008, 0.006, 0.0045, 0.0025)[tone_index]
                modulation = 1.0 + 0.008 * math.sin(2.0 * math.pi * 0.07 * time)
                value += weight * level * math.sin(
                    2.0 * math.pi * frequency * time * modulation
                    + tone_index * 0.37
                )
        pulse_time = time % 8.0
        if pulse_time < 5.0:
            envelope = math.exp(-pulse_time * 0.9) * (1.0 - math.exp(-pulse_time * 35.0))
            note = (528, 660, 587, 784, 660, 587)[int(time // 8) % 6]
            value += 0.012 * envelope * math.sin(2.0 * math.pi * note * time)
        pan = 0.025 * math.sin(2.0 * math.pi * time / duration)
        samples.append((value * (1.0 - pan), value * (1.0 + pan)))
    return samples, duration


def villager_voice(kind, duration):
    settings = {
        "happy": (270, 430, 0.36),
        "tired": (180, 118, 0.44),
        "hungry": (145, 190, 0.48),
        "uncomfortable": (225, 160, 0.4),
        "lonely": (215, 145, 0.45),
        "focused": (250, 280, 0.3),
        "content": (220, 260, 0.3),
        "angry": (155, 110, 0.42),
    }
    start, finish, level = settings[kind]
    samples = []
    for frame in range(int(duration * SAMPLE_RATE)):
        time = frame / SAMPLE_RATE
        progress = time / duration
        envelope = math.sin(math.pi * progress) ** 1.7
        frequency = start + (finish - start) * progress
        vibrato = 1.0 + 0.035 * math.sin(time * 2.0 * math.pi * 5.1)
        voice = (
            math.sin(2.0 * math.pi * frequency * time * vibrato)
            + 0.36 * math.sin(2.0 * math.pi * frequency * 2.03 * time)
            + 0.12 * math.sin(2.0 * math.pi * frequency * 3.97 * time)
        )
        breath = 0.025 * math.sin(2.0 * math.pi * (1100 + 240 * progress) * time)
        value = envelope * level * (voice * 0.62 + breath)
        samples.append((value, value))
    return samples, duration


def birds():
    duration = 18.0
    events = ((0.8, 2050, 0.24), (1.18, 2450, 0.18), (4.7, 1800, 0.3),
              (8.3, 2300, 0.22), (8.68, 2700, 0.18), (13.5, 1950, 0.3))
    samples = []
    for frame in range(int(duration * SAMPLE_RATE)):
        time = frame / SAMPLE_RATE
        value = 0.0
        for start, pitch, length in events:
            elapsed = time - start
            if 0 <= elapsed <= length:
                progress = elapsed / length
                envelope = math.sin(math.pi * progress) ** 1.4
                frequency = pitch + 550 * math.sin(math.pi * progress)
                value += 0.16 * envelope * math.sin(2.0 * math.pi * frequency * elapsed)
        samples.append((value, value))
    return samples, duration


def rain():
    duration = 16.0
    rng = random.Random(4815)
    samples = []
    low = 0.0
    for frame in range(int(duration * SAMPLE_RATE)):
        time = frame / SAMPLE_RATE
        noise = rng.uniform(-1.0, 1.0)
        low = low * 0.94 + noise * 0.06
        texture = (noise * 0.7 + low * 0.3)
        swell = 0.82 + 0.18 * math.sin(2.0 * math.pi * time / duration)
        value = texture * 0.12 * swell
        samples.append((value, value))
    fade_frames = int(0.5 * SAMPLE_RATE)
    for index in range(fade_frames):
        blend = index / fade_frames
        mirrored = samples[-fade_frames + index]
        start = samples[index]
        merged = tuple(start[channel] * blend + mirrored[channel] * (1.0 - blend)
                       for channel in range(2))
        samples[index] = merged
        samples[-fade_frames + index] = merged
    return samples, duration


def car_pass():
    duration = 3.0
    samples = []
    for frame in range(int(duration * SAMPLE_RATE)):
        time = frame / SAMPLE_RATE
        progress = time / duration
        envelope = math.sin(math.pi * progress) ** 2
        frequency = 72.0 + 35.0 * math.sin(math.pi * progress)
        engine = math.sin(2.0 * math.pi * frequency * time)
        engine += 0.35 * math.sin(2.0 * math.pi * frequency * 2.0 * time)
        road = math.sin(2.0 * math.pi * (310.0 + 750.0 * progress) * time)
        value = envelope * (0.055 * engine + 0.012 * road)
        samples.append((value, value))
    return samples, duration


def mixdown(source, destination, duration):
    scene = bpy.context.scene
    scene.render.fps = FPS
    scene.render.fps_base = 1.0
    scene.frame_start = 1
    scene.frame_end = max(2, round(duration * FPS))
    editor = scene.sequence_editor or scene.sequence_editor_create()
    for strip in list(editor.strips):
        editor.strips.remove(strip)
    editor.strips.new_sound("BlockColor audio", source, 1, 1)
    result = bpy.ops.sound.mixdown(
        filepath=destination,
        container="OGG",
        codec="VORBIS",
        channels="STEREO",
        format="S16",
        mixrate=SAMPLE_RATE,
        bitrate=96,
    )
    if "FINISHED" not in result or not os.path.isfile(destination):
        raise RuntimeError("Blender failed to encode " + destination)
    with open(destination, "rb") as encoded:
        if encoded.read(4) != b"OggS":
            raise RuntimeError("The generated sound is not an Ogg Vorbis file.")


def main():
    destinations = {
        "blockcolor_ambient.ogg": ambient_music,
        "city_rain_loop.ogg": rain,
        "city_birds_loop.ogg": birds,
        "city_car_pass.ogg": car_pass,
        "city_villager_happy.ogg": lambda: villager_voice("happy", 0.36),
        "city_villager_tired.ogg": lambda: villager_voice("tired", 0.44),
        "city_villager_hungry.ogg": lambda: villager_voice("hungry", 0.48),
        "city_villager_uncomfortable.ogg":
            lambda: villager_voice("uncomfortable", 0.4),
        "city_villager_lonely.ogg": lambda: villager_voice("lonely", 0.45),
        "city_villager_focused.ogg": lambda: villager_voice("focused", 0.3),
        "city_villager_content.ogg": lambda: villager_voice("content", 0.3),
        "city_villager_angry.ogg": lambda: villager_voice("angry", 0.42),
    }
    music_dir = os.path.dirname(os.path.abspath(__file__))
    output_dirs = {
        "blockcolor_ambient.ogg": os.path.join(music_dir, "sounds"),
    }
    for filename in destinations:
        if filename.startswith("city_"):
            output_dirs[filename] = os.path.join(ROOT, "mods", "city", "sounds")
    temp_dir = tempfile.mkdtemp(prefix="blockcolor-audio-")
    try:
        for filename, generator in destinations.items():
            samples, duration = generator()
            channels = len(samples[0])
            wav_path = os.path.join(temp_dir, "source.wav")
            output_dir = output_dirs[filename]
            os.makedirs(output_dir, exist_ok=True)
            output_path = os.path.join(output_dir, filename)
            write_wave(wav_path, samples, channels)
            mixdown(wav_path, output_path, duration)
            print("Generated {} ({:.2f}s)".format(output_path, duration))
    finally:
        import shutil
        shutil.rmtree(temp_dir)


main()
