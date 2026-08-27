#!/usr/bin/env python3
"""Generates Align's entire sound pack.

There are no recorded assets in this app and there is no sound designer. Every
tone is synthesised here from sine partials, which keeps the pack under a
megabyte, makes it reproducible, and means the palette can be retuned by
changing one dictionary rather than commissioning nine files.

Two rules the pack obeys:

  1. **One scale, always.** Everything is drawn from F# minor pentatonic, so no
     two sounds the app can play together are ever sour against each other.
     A study app that jangles is a study app that gets muted.
  2. **Nothing percussive above mediumImpact.** The same rule the haptics obey.
     These are cues, not rewards. If a sound makes someone want to hear it
     again, it is doing the wrong job — see the note on gamifying the warm-up
     in docs/GAME_LAYER.md.

Run: python3 tool/make_audio.py
"""
import numpy as np, struct, os

SR = 22050  # 11 kHz Nyquist. These are soft partials; nothing lives above it.
OUT = os.path.join(os.path.dirname(__file__), '..', 'assets', 'audio')

def write(name, sig, gain=0.85):
    sig = sig / (np.max(np.abs(sig)) + 1e-9) * gain
    n = len(sig); f = min(int(SR * 0.006), n // 2)
    if f > 0:                                  # no clicks at either edge
        sig[:f] *= np.linspace(0, 1, f)
        sig[-f:] *= np.linspace(1, 0, f)
    d = (sig * 32767).astype('<i2').tobytes()
    os.makedirs(OUT, exist_ok=True)
    with open(os.path.join(OUT, name), 'wb') as fh:
        fh.write(b'RIFF' + struct.pack('<I', 36 + len(d)) + b'WAVEfmt ' +
                 struct.pack('<IHHIIHH', 16, 1, 1, SR, SR * 2, 2, 16) +
                 b'data' + struct.pack('<I', len(d)) + d)
    return len(d)

def t(dur): return np.linspace(0, dur, int(SR * dur), endpoint=False)
def sine(f, tt, ph=0.0): return np.sin(2 * np.pi * f * tt + ph)
def decay(tt, tau): return np.exp(-tt / tau)

# F# minor pentatonic.
F = {'f#': 185.0, 'a': 220.0, 'b': 246.94, 'c#': 277.18,
     'e': 329.63, 'f#2': 369.99, 'a2': 440.0, 'c#2': 554.37}

def bell(freq, dur=0.9, tau=0.28, odd=0.35, shimmer=0.12):
    """A struck partial with a little inharmonicity, like a small metal bar."""
    tt = t(dur)
    s  = sine(freq, tt) * decay(tt, tau)
    s += odd * sine(freq * 2.0, tt) * decay(tt, tau * 0.5)
    s += shimmer * sine(freq * 3.01, tt) * decay(tt, tau * 0.28)
    s += 0.06 * sine(freq * 0.5, tt) * decay(tt, tau * 1.4)
    return s

def pad(freqs, dur, tau_up=0.45):
    """A slow chord that swells and falls. Detuned twins give it body."""
    tt = t(dur)
    env = (1 - np.exp(-tt / tau_up)) * np.exp(-tt / (dur * 0.62))
    s = np.zeros_like(tt)
    for i, f in enumerate(freqs):
        s += sine(f, tt, ph=i * 1.7) / (i + 1.4)
        s += 0.22 * sine(f * 1.002, tt, ph=i * 0.9) / (i + 1.4)
    return s * env

def click(dur=0.05, freq=1250):
    tt = t(dur)
    return sine(freq, tt) * decay(tt, 0.008) + 0.3 * sine(freq * 1.9, tt) * decay(tt, 0.005)

def thud(dur=0.5):
    """Lights out. A falling sub with just enough tone to be heard on a phone."""
    tt = t(dur)
    sweep = 120 * np.exp(-tt / 0.07) + 52
    s = np.sin(2 * np.pi * np.cumsum(sweep) / SR) * decay(tt, 0.13)
    return s + 0.18 * bell(F['f#2'], dur, 0.10)

FILES = {
    'breath_in.wav':  (pad([F['f#'], F['c#'], F['a2']], 3.6), 0.72),
    'breath_out.wav': (pad([F['f#'] * 0.5, F['a'], F['e']], 5.2), 0.72),
    'sigh_top.wav':   (bell(F['e'], 0.45, 0.12, odd=0.18, shimmer=0.04) * 0.8, 0.8),
    'tick.wav':       (click() * 0.55, 0.85),
    'cell.wav':       (bell(F['a2'], 0.30, 0.075, odd=0.22, shimmer=0.05), 0.85),
    'settle.wav':     (np.concatenate([bell(F['c#2'], 0.34, 0.11),
                                       bell(F['a2'], 0.72, 0.24)]), 0.85),
    'lights_out.wav': (thud(), 0.85),
    'commit.wav':     (pad([F['f#'], F['a'], F['c#2']], 1.5, 0.12) +
                       0.5 * np.concatenate([bell(F['a2'], 0.5, 0.16),
                                             bell(F['c#2'], 1.0, 0.3)]), 0.85),
    'enter.wav':      (pad([F['f#'] * 0.5, F['f#'], F['c#']], 2.0, 0.7), 0.72),
    'close.wav':      (pad([F['f#'] * 0.5, F['a'] * 0.5, F['e'] * 0.5], 3.0, 0.9), 0.72),
}

if __name__ == '__main__':
    total = sum(write(k, v, g) for k, (v, g) in FILES.items())
    print(f'{len(FILES)} files, {total / 1024:.0f} KB')
