# Bright urban street BGM for Street Bloodbath
# Light funky groove, walking-around-town feel, G major
import struct, math, random, sys

SAMPLE_RATE = 44100
BPM = 95
BEAT = 60.0 / BPM
S8 = BEAT / 2.0   # 8th note
S16 = BEAT / 4.0   # 16th note

# G major / E minor scale
G1, A1, B1, C2, D2, E2, Fs2, G2 = 49.0, 55.0, 61.74, 65.41, 73.42, 82.41, 92.5, 98.0
E2b = E2
G2n, A2, B2, C3, D3, E3, Fs3, G3 = 98.0, 110, 123.47, 130.81, 146.83, 164.81, 185.0, 196.0
A3, B3, C4, D4, E4, Fs4, G4, A4, B4 = 220, 246.94, 261.63, 293.66, 329.63, 369.99, 392.0, 440, 493.88
C5, D5, E5, G5 = 523.25, 587.33, 659.25, 783.99

REST = 0

# Total: 8 bars intro + 32 bars main loop = 40 bars
bars_total = 40
total_beats = bars_total * 4
total_time = total_beats * BEAT
total_samples = int(SAMPLE_RATE * total_time)
print(f"Duration: {total_time:.1f}s, bars: {bars_total}")

bass_buf = [0.0] * total_samples
chord_buf = [0.0] * total_samples
melody_buf = [0.0] * total_samples
drum_buf = [0.0] * total_samples
fx_buf = [0.0] * total_samples

def saw(t, f):
    return 2.0 * ((t * f) % 1.0) - 1.0

def tri(t, f):
    return 2.0 * abs(2.0 * ((t * f) % 1.0) - 1.0) - 1.0

def sine(t, f):
    return math.sin(2 * math.pi * f * t)

def pulse(t, f, duty=0.5):
    return 1.0 if ((t * f) % 1.0) < duty else -1.0

def env(i, total, att=0.003, rel=0.05):
    a = min(1.0, i / (SAMPLE_RATE * att))
    rs = max(0, total - int(SAMPLE_RATE * rel))
    r = 1.0 if i < rs else (total - i) / (SAMPLE_RATE * rel)
    return a * r

def tone(buf, start_s, dur_s, freq, wave='sine', vol=1.0, att=0.005, rel=0.1):
    si = int(SAMPLE_RATE * start_s)
    n = int(SAMPLE_RATE * dur_s)
    for i in range(n):
        idx = si + i
        if idx >= len(buf) or freq <= 0:
            continue
        t = idx / SAMPLE_RATE
        if wave == 'saw': v = saw(t, freq)
        elif wave == 'tri': v = tri(t, freq)
        elif wave == 'pulse': v = pulse(t, freq, 0.3)
        elif wave == 'sine': v = sine(t, freq)
        elif wave == 'noise': v = random.random() * 2 - 1
        else: v = 0
        buf[idx] += v * env(i, n, att, rel) * vol

def lowpass(buf, cutoff):
    dt = 1.0 / SAMPLE_RATE
    rc = 1.0 / (2 * math.pi * cutoff)
    a = dt / (rc + dt)
    out = [0.0] * len(buf)
    out[0] = buf[0] * a
    for i in range(1, len(buf)):
        out[i] = out[i-1] + a * (buf[i] - out[i-1])
    return out

def bar_to_s(bar, beat=0):
    return bar * BEAT * 4 + beat * BEAT

# ====== BASS LINE (funky, melodic) ======
# Walking bass with syncopation
bass_line = [
    # Intro (bars 0-7) - simple
    (G1,2),(REST,2),(D2,2),(REST,2), (G1,2),(REST,1),(A1,1),(B1,2),(REST,2),
    (C2,2),(REST,2),(G1,2),(REST,2), (D2,4),(REST,4),
    (E2,2),(REST,2),(B1,2),(REST,2), (C2,2),(REST,1),(D2,1),(E2,2),(REST,2),
    (A1,2),(REST,2),(D2,2),(REST,2), (G1,4),(REST,4),
    # Main loop starts bar 8
    (G1,2),(REST,1),(G1,1),(D2,2),(G2,2),
    (G2,2),(REST,1),(Fs3,1),(E2,2),(D2,2),
    (C2,2),(REST,1),(C2,1),(G2,2),(E2,2),
    (D2,2),(REST,1),(D2,1),(A1,2),(D2,1),(REST,1),
    (E2,2),(REST,2),(B1,2),(E2,2),
    (E2,2),(REST,1),(Fs3,1),(G3,2),(A2,2),
    (A1,2),(REST,2),(E2,2),(A2,2),
    (D2,2),(REST,1),(D2,1),(D2,2),(REST,2),
    (G1,2),(REST,1),(G1,1),(D2,2),(G2,2),
    (G2,2),(REST,1),(Fs3,1),(E2,2),(D2,2),
    (C2,2),(REST,1),(C2,1),(G2,2),(E2,2),
    (D2,2),(REST,1),(D2,1),(A1,2),(D3,1),(REST,1),
    (E2,2),(REST,2),(B1,2),(E2,2),
    (Fs3,2),(REST,1),(G3,1),(A3,2),(REST,2),
    (A1,2),(REST,1),(A1,1),(E2,2),(REST,2),
    (D2,4),(REST,2),(G1,1),(REST,1),
    # Repeat main (bars 24-39)
    (G1,2),(REST,1),(G1,1),(D2,2),(G2,2),
    (G2,2),(REST,1),(Fs3,1),(E2,2),(D2,2),
    (C2,2),(REST,1),(C2,1),(G2,2),(E2,2),
    (D2,2),(REST,1),(D2,1),(A1,2),(D2,1),(REST,1),
    (E2,2),(REST,2),(B1,2),(E2,2),
    (E2,2),(REST,1),(Fs3,1),(G3,2),(A2,2),
    (A1,2),(REST,2),(E2,2),(A2,2),
    (D2,2),(REST,1),(D2,1),(D2,2),(REST,2),
    (G1,2),(REST,1),(G1,1),(D2,2),(G2,2),
    (G2,2),(REST,1),(Fs3,1),(E2,2),(D2,2),
    (C2,2),(REST,1),(C2,1),(G2,2),(E2,2),
    (D2,2),(REST,1),(D2,1),(A1,2),(D3,1),(REST,1),
    (E2,2),(REST,2),(B1,2),(E2,2),
    (Fs3,2),(REST,1),(G3,1),(A3,2),(REST,2),
    (A1,2),(REST,1),(A1,1),(E2,2),(REST,2),
    (D2,6),(REST,2),
]

pos_16th = 0
for freq, dur16 in bass_line:
    start = pos_16th * S16
    dur = dur16 * S16
    # Use filtered saw for bass-guitar-like tone
    tone(bass_buf, start, dur * 0.95, freq, 'saw', 0.35, 0.005, 0.08)
    tone(bass_buf, start, dur * 0.95, freq, 'sine', 0.15, 0.005, 0.08)
    pos_16th += dur16

# Lowpass bass for warmth
bass_buf = lowpass(bass_buf, 600)

# ====== CHORDS (Rhodes-like stabs) ======
chord_prog = [
    # G major chord tones: G-B-D
    (G3, 0, 8), (B3, 0, 8), (D4, 0, 8), (G3, 8, 8), (B3, 8, 8), (D4, 8, 8),
    # C major: C-E-G
    (C4, 16, 8), (E4, 16, 8), (G4, 16, 8), (C4, 24, 8), (E4, 24, 8), (G4, 24, 8),
    # E minor: E-G-B
    (E3, 32, 8), (G3, 32, 8), (B3, 32, 8), (E3, 40, 8), (G3, 40, 8), (B3, 40, 8),
    # A minor: A-C-E
    (A3, 48, 8), (C4, 48, 8), (E4, 48, 8), (A3, 56, 8), (C4, 56, 8), (E4, 56, 8),
    # Repeat for remaining bars
    (G3, 64, 8), (B3, 64, 8), (D4, 64, 8), (G3, 72, 8), (B3, 72, 8), (D4, 72, 8),
    (C4, 80, 8), (E4, 80, 8), (G4, 80, 8), (C4, 88, 8), (E4, 88, 8), (G4, 88, 8),
    (E3, 96, 8), (G3, 96, 8), (B3, 96, 8), (E3, 104, 8), (G3, 104, 8), (B3, 104, 8),
    (A3, 112, 8), (C4, 112, 8), (E4, 112, 8), (D3, 120, 8), (Fs3, 120, 8), (A3, 120, 8),
]

for freq, start_16th, dur_16th in chord_prog:
    start = start_16th * S16
    dur = dur_16th * S16
    # Soft triangle wave, like a muted Rhodes
    tone(chord_buf, start, dur * 0.9, freq, 'tri', 0.12, 0.03, 0.2)

chord_buf = lowpass(chord_buf, 1200)

# ====== MELODY (bright, relaxed) ======
melody_notes = [
    # Intro (rest)
    (REST, 64),
    # Main theme
    (B3,4),(D4,4),(G4,8), (REST,4),(B3,4),(A3,4),(G3,8),
    (REST,4),(C4,4),(E4,4),(G4,8), (REST,8),
    (B3,4),(D4,4),(E4,4),(G4,4), (A4,8),(G4,4),(E4,4),
    (D4,8), (REST,4),(C4,4),(B3,8),
    (B3,4),(D4,4),(G4,8), (REST,4),(B3,4),(A3,4),(G3,8),
    (REST,4),(C4,4),(E4,4),(G4,8), (REST,4),(A4,4),
    (B4,4),(A4,4),(G4,4),(E4,4), (D4,8),(E4,4),(D4,4),
    (C4,8), (REST,4),(D4,4),(B3,4),(G3,4),
    # Second pass
    (B3,4),(D4,4),(G4,8), (REST,4),(B3,4),(A3,4),(G3,8),
    (REST,4),(C4,4),(E4,4),(G4,8), (REST,8),
    (B3,4),(D4,4),(E4,4),(G4,4), (A4,8),(G4,4),(E4,4),
    (D4,8), (REST,4),(C4,4),(B3,8),
    (B3,4),(D4,4),(G4,8), (REST,4),(B3,4),(A3,4),(G3,8),
    (REST,4),(C4,4),(E4,4),(G4,8), (REST,4),(A4,4),
    (B4,4),(A4,4),(G4,4),(E4,4), (D4,8),(E4,4),(D4,4),
    (G4,16),
]

pos16 = 0
for freq, dur16 in melody_notes:
    start = pos16 * S16
    dur = dur16 * S16
    # Bright pulse wave for lead
    tone(melody_buf, start, dur * 0.9, freq, 'pulse', 0.3, 0.01, 0.08)
    # Add octave for sparkle
    if freq > 0:
        tone(melody_buf, start, dur * 0.9, freq * 2, 'sine', 0.1, 0.01, 0.08)
    pos16 += dur16

melody_buf = lowpass(melody_buf, 2500)

# ====== DRUMS (light, crisp) ======
for bar in range(bars_total):
    bt = bar * BEAT * 4
    # Kick on 1 and 3 (soft)
    for b in [0, 2]:
        tone(drum_buf, bt + b * BEAT, 0.12, 55, 'sine', 0.5, 0.002, 0.06)
    # Snare rim-shot on 2 and 4 (crisp)
    for b in [1, 3]:
        tone(drum_buf, bt + b * BEAT, 0.06, 200, 'noise', 0.25, 0.001, 0.03)
        tone(drum_buf, bt + b * BEAT, 0.04, 300, 'sine', 0.15, 0.001, 0.02)
    # Offbeat accent only
    for b in[0,1,2,3]:
        tone(drum_buf, bt + b * BEAT + BEAT*0.5, 0.015, 0, 'noise', 0.08, 0.001, 0.006)

# Open hi-hat every 4 bars
for bar in range(0, bars_total, 4):
    tone(drum_buf, bar * BEAT * 4 + 3.5 * BEAT, 0.15, 0, 'noise', 0.25, 0.005, 0.1)

# ====== MIX ======
mixed = []
fade_start = total_samples - int(SAMPLE_RATE * 3)
for i in range(total_samples):
    v = (bass_buf[i] * 1.0 +
         chord_buf[i] * 0.7 +
         melody_buf[i] * 0.8 +
         drum_buf[i] * 0.9)
    if i > fade_start:
        v *= (total_samples - i) / (total_samples - fade_start)
    v = max(-0.95, min(0.95, v))
    mixed.append(int(v * 32767))

path = sys.argv[1] if len(sys.argv) > 1 else 'd:/GodotStudy/game-001/assets/sound_effect/street_bgm_light.wav'
with open(path, 'wb') as f:
    n = len(mixed)
    f.write(b'RIFF')
    f.write(struct.pack('<I', 36 + n * 2))
    f.write(b'WAVE')
    f.write(b'fmt ')
    f.write(struct.pack('<IHHIIHH', 16, 1, 1, SAMPLE_RATE, SAMPLE_RATE * 2, 2, 16))
    f.write(b'data')
    f.write(struct.pack('<I', n * 2))
    for s in mixed:
        f.write(struct.pack('<h', max(-32768, min(32767, s))))
print(f"Created {path}: {n} samples, {n/SAMPLE_RATE:.1f}s")
