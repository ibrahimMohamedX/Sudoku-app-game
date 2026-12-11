import os
import subprocess
import wave

import numpy as np

OUT = os.path.join(os.path.dirname(__file__), '..', 'assets')
SR = 44100
rng = np.random.default_rng(7)


def midi(n):
    return 440.0 * 2 ** ((n - 69) / 12)


def t_axis(dur):
    return np.arange(int(SR * dur)) / SR


def lowpass(x, cutoff):
    rc = 1.0 / (2 * np.pi * cutoff)
    a = (1 / SR) / (rc + 1 / SR)
    y = np.empty_like(x)
    acc = 0.0
    for i, v in enumerate(x):
        acc += a * (v - acc)
        y[i] = acc
    return y


def make_ir(length, decay, seed, cutoff=5000):
    r = np.random.default_rng(seed)
    n = int(SR * length)
    noise = r.standard_normal(n)
    env = np.exp(-np.arange(n) / SR * decay)
    ir = noise * env
    k = int(SR / cutoff)
    if k > 1:
        ir = np.convolve(ir, np.ones(k) / k, mode='same')
    ir[: int(0.004 * SR)] *= np.linspace(0, 1, int(0.004 * SR))
    return ir / np.sqrt(np.sum(ir ** 2))


def reverb(x, ir, wet):
    n = len(x) + len(ir)
    size = 1 << (n - 1).bit_length()
    y = np.fft.irfft(np.fft.rfft(x, size) * np.fft.rfft(ir, size), size)[:n]
    y = y / (np.max(np.abs(y)) + 1e-9) * np.max(np.abs(x))
    out = np.zeros(n)
    out[: len(x)] += x * (1 - wet)
    out += y * wet
    return out


def adsr(n, attack, release, curve=2.0):
    env = np.ones(n)
    a = max(1, int(attack * SR))
    r = max(1, int(release * SR))
    env[:a] = (np.arange(a) / a) ** 1.0
    env[-r:] *= (np.linspace(1, 0, r)) ** curve
    return env


def marimba(freq, dur=0.7, vel=1.0):
    t = t_axis(dur)
    parts = [(1.0, 1.0, 5.5), (3.95, 0.38, 13.0), (9.9, 0.12, 30.0), (0.5, 0.18, 4.0)]
    x = np.zeros_like(t)
    for ratio, amp, decay in parts:
        x += amp * np.sin(2 * np.pi * freq * ratio * t) * np.exp(-decay * t)
    click = rng.standard_normal(len(t)) * np.exp(-t * 420)
    x += 0.10 * lowpass(click, 3200)
    x *= adsr(len(t), 0.002, 0.08)
    return x * vel


def bell(freq, dur=1.4, vel=1.0):
    t = t_axis(dur)
    x = np.zeros_like(t)
    for ratio, amp, decay in [(1, 1.0, 2.6), (2.01, 0.5, 3.4), (2.76, 0.3, 4.6), (4.2, 0.18, 6.5), (5.4, 0.1, 9.0)]:
        x += amp * np.sin(2 * np.pi * freq * ratio * t + 0.3) * np.exp(-decay * t)
    x *= adsr(len(t), 0.001, 0.2)
    return x * vel


def pluck(freq, dur=0.5, vel=1.0):
    t = t_axis(dur)
    x = (np.sin(2 * np.pi * freq * t) + 0.35 * np.sin(2 * np.pi * freq * 2 * t) * np.exp(-8 * t)) * np.exp(-9 * t)
    return x * adsr(len(t), 0.001, 0.05) * vel


def wood(freq, dur=0.18, vel=1.0):
    t = t_axis(dur)
    x = np.sin(2 * np.pi * freq * t * (1 + 0.15 * np.exp(-25 * t))) * np.exp(-28 * t)
    x += 0.4 * lowpass(rng.standard_normal(len(t)) * np.exp(-t * 160), 2500)
    return x * adsr(len(t), 0.0008, 0.05) * vel


def swish(dur=0.16, up=True, vel=1.0):
    t = t_axis(dur)
    sweep = np.linspace(0, 1, len(t)) if up else np.linspace(1, 0, len(t))
    noise = rng.standard_normal(len(t))
    out = np.zeros_like(t)
    chunk = 400
    for i in range(0, len(t), chunk):
        c = 900 + 3200 * sweep[min(i, len(t) - 1)]
        out[i:i + chunk] = lowpass(noise[i:i + chunk], c)
    env = np.sin(np.linspace(0, np.pi, len(t))) ** 1.5
    return out * env * 0.5 * vel


def place(x, y, start):
    s = int(start * SR)
    need = s + len(y)
    if len(x) < need:
        x = np.concatenate([x, np.zeros(need - len(x))])
    x[s:s + len(y)] += y
    return x


def finish(x, name, wet=0.18, ir=None, gain=0.9, tail=0.02):
    ir = ir if ir is not None else make_ir(0.5, 9, 1)
    x = reverb(x, ir, wet)
    x = np.concatenate([x, np.zeros(int(tail * SR))])
    peak = np.max(np.abs(x)) + 1e-9
    x = x / peak * gain
    loud = np.where(np.abs(x) > 0.004)[0]
    if len(loud):
        x = x[: min(len(x), loud[-1] + int(0.05 * SR))]
    fade = int(0.015 * SR)
    x[-fade:] *= np.linspace(1, 0, fade)
    data = (x * 32767).astype(np.int16)
    path = os.path.join(OUT, 'sounds', name + '.wav')
    with wave.open(path, 'wb') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(data.tobytes())


def build_sfx():
    os.makedirs(os.path.join(OUT, 'sounds'), exist_ok=True)
    scale = [60, 62, 64, 67, 69, 72, 74, 76, 79]
    for i, note in enumerate(scale):
        finish(marimba(midi(note + 12), 0.65), f'tone{i + 1}', wet=0.2, gain=0.85)
    finish(wood(1900, 0.06, 0.8), 'tap', wet=0.05, gain=0.55)
    finish(pluck(midi(96), 0.18, 0.7) * 0.8, 'pencil', wet=0.05, gain=0.5)
    finish(swish(0.2, up=False), 'erase', wet=0.05, gain=0.55)
    x = place(np.zeros(1), marimba(midi(76), 0.3), 0)
    x = place(x, marimba(midi(69), 0.35), 0.07)
    finish(x, 'undo', wet=0.15, gain=0.7)
    x = place(np.zeros(1), marimba(midi(69), 0.3), 0)
    x = place(x, marimba(midi(76), 0.35), 0.07)
    finish(x, 'redo', wet=0.15, gain=0.7)
    x = place(np.zeros(1), wood(210, 0.25, 1.0), 0)
    x = place(x, wood(165, 0.3, 0.9), 0.1)
    finish(x, 'error', wet=0.12, gain=0.8)
    x = np.zeros(1)
    for i, n in enumerate([84, 88, 91, 96]):
        x = place(x, bell(midi(n), 0.9, 0.7 + 0.1 * i), i * 0.06)
    finish(x, 'hint', wet=0.3, ir=make_ir(1.2, 4.0, 3), gain=0.8)
    x = np.zeros(1)
    for i, n in enumerate([72, 76, 79, 84, 88]):
        x = place(x, marimba(midi(n), 0.8, 0.9), i * 0.075)
    x = place(x, bell(midi(96), 1.2, 0.5), 0.3)
    finish(x, 'unit', wet=0.28, ir=make_ir(1.4, 3.6, 4), gain=0.85)
    x = np.zeros(1)
    for i, n in enumerate([88, 95, 100]):
        x = place(x, bell(midi(n), 1.0, 0.6), i * 0.05)
    finish(x, 'digit', wet=0.3, ir=make_ir(1.2, 4.0, 5), gain=0.75)
    x = np.zeros(1)
    seq = [(72, 0.0), (76, 0.11), (79, 0.22), (84, 0.33), (88, 0.46), (91, 0.6), (96, 0.76)]
    for n, st in seq:
        x = place(x, marimba(midi(n), 1.0, 1.0), st)
        x = place(x, bell(midi(n + 12), 1.4, 0.35), st)
    for n in (72, 76, 79, 84):
        x = place(x, bell(midi(n), 2.6, 0.55), 0.95)
    finish(x, 'win', wet=0.34, ir=make_ir(2.0, 2.6, 6), gain=0.9, tail=0.4)
    x = np.zeros(1)
    for n, st in [(67, 0), (64, 0.22), (60, 0.44), (55, 0.68)]:
        x = place(x, marimba(midi(n), 0.9, 0.9), st)
    finish(x, 'lose', wet=0.25, ir=make_ir(1.4, 3.2, 7), gain=0.8, tail=0.2)


def pad_voice(freq, dur, detune_cents, pan_seed):
    t = t_axis(dur)
    out = np.zeros_like(t)
    for h, amp in [(1, 1.0), (2, 0.45), (3, 0.22), (4, 0.12), (5, 0.07)]:
        for d in (-detune_cents, 0, detune_cents):
            f = freq * h * 2 ** (d / 1200)
            out += amp * np.sin(2 * np.pi * f * t + pan_seed * d)
    a = min(1.6, dur / 3)
    env = np.minimum(1, t / a) * np.minimum(1, (dur - t) / 1.8)
    return out * env * 0.05


def epiano(freq, dur, vel=1.0):
    t = t_axis(dur)
    mod = 1.6 * np.exp(-5 * t)
    x = np.sin(2 * np.pi * freq * t + mod * np.sin(2 * np.pi * freq * 2 * t))
    x += 0.2 * np.sin(2 * np.pi * freq * 4 * t) * np.exp(-10 * t)
    x *= np.exp(-1.8 * t) * np.minimum(1, t / 0.004)
    x *= np.minimum(1, (dur - t) / 0.2)
    return x * vel * 0.22


def sub(freq, dur):
    t = t_axis(dur)
    x = np.sin(2 * np.pi * freq * t) * np.minimum(1, t / 0.08) * np.minimum(1, (dur - t) / 0.5)
    return x * 0.2


def build_music():
    os.makedirs(os.path.join(OUT, 'music'), exist_ok=True)
    bpm = 68
    beat = 60 / bpm
    bar = beat * 4
    chords = [
        (48, [55, 59, 62, 66]),
        (45, [52, 57, 60, 64]),
        (41, [53, 57, 60, 64]),
        (43, [55, 59, 62, 65]),
    ]
    bars = 16
    total = bars * bar
    n = int(total * SR)
    left = np.zeros(n)
    right = np.zeros(n)
    arp_pattern = [0, 2, 1, 3, 2, 1, 3, 2]
    penta = [72, 74, 76, 79, 81, 84, 79, 76, 74]
    melody_rng = np.random.default_rng(11)
    for b in range(bars):
        root, notes = chords[(b // 2) % 4]
        start = b * bar
        s = int(start * SR)
        if b % 2 == 0:
            dur = bar * 2 + 0.6
            for k, nt in enumerate(notes):
                vl = pad_voice(midi(nt), dur, 7, 0.3 + k)
                vr = pad_voice(midi(nt), dur, 9, 1.1 + k)
                e = min(n, s + len(vl))
                left[s:e] += vl[: e - s]
                right[s:e] += vr[: e - s] * 0.96
            sb = sub(midi(root), bar * 2)
            e = min(n, s + len(sb))
            left[s:e] += sb[: e - s]
            right[s:e] += sb[: e - s]
        for i, idx in enumerate(arp_pattern):
            st = start + i * beat / 2
            note = notes[idx] + 12
            v = epiano(midi(note), 1.6, 0.8 if i % 2 else 1.0)
            si = int(st * SR)
            e = min(n, si + len(v))
            pan = 0.35 + 0.3 * ((i % 4) / 3)
            left[si:e] += v[: e - si] * (1 - pan) * 1.2
            right[si:e] += v[: e - si] * pan * 1.2
        if b % 2 == 1 or b % 4 == 0:
            for q in range(2):
                if melody_rng.random() < 0.7:
                    nt = int(melody_rng.choice(penta))
                    st = start + (q * 2 + int(melody_rng.integers(0, 2)) + 0.5) * beat
                    v = marimba(midi(nt), 1.2, 0.55)
                    si = int(st * SR)
                    e = min(n, si + len(v))
                    left[si:e] += v[: e - si] * 0.45
                    right[si:e] += v[: e - si] * 0.55
    ir_l = make_ir(2.6, 2.1, 21, 4500)
    ir_r = make_ir(2.6, 2.1, 22, 4500)

    def wet(x, ir):
        size = 1 << (len(x) + len(ir) - 1).bit_length()
        y = np.fft.irfft(np.fft.rfft(x, size) * np.fft.rfft(ir, size), size)
        out = y[: len(x)].copy()
        tail = y[len(x): len(x) + len(ir)]
        out[: len(tail)] += tail
        return out

    wl = wet(left, ir_l)
    wr = wet(right, ir_r)
    mix_l = left * 0.72 + wl * 0.55
    mix_r = right * 0.72 + wr * 0.55
    stereo = np.stack([mix_l, mix_r], axis=1)
    stereo = stereo / np.max(np.abs(stereo)) * 0.42
    fi = int(2.0 * SR)
    fo = int(3.0 * SR)
    stereo[:fi] *= np.linspace(0, 1, fi)[:, None]
    stereo[-fo:] *= np.linspace(1, 0, fo)[:, None]
    wav_path = os.path.join(OUT, 'music', 'ambient_loop.wav')
    data = (stereo * 32767).astype(np.int16)
    with wave.open(wav_path, 'wb') as w:
        w.setnchannels(2)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(data.tobytes())
    mp3 = os.path.join(OUT, 'music', 'ambient_loop.mp3')
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', wav_path, '-ar', '44100',
                    '-codec:a', 'libmp3lame', '-b:a', '112k', mp3], check=True)
    os.remove(wav_path)
    print('music seconds', round(total, 1), 'bytes', os.path.getsize(mp3))


if __name__ == '__main__':
    build_sfx()
    build_music()
