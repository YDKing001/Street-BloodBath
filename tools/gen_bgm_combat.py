# Combat BGM for Street Bloodbath
# Intense but not overwhelming, driving rhythm, E minor
import struct, math, random, sys

SAMPLE_RATE = 44100
BPM = 145  # Fast, driving
BEAT = 60.0 / BPM
S8 = BEAT / 2.0
S16 = BEAT / 4.0

# E minor scale
E1, Fs1, G1, A1, B1, C2, D2, E2 = 41.2, 46.25, 49.0, 55.0, 61.74, 65.41, 73.42, 82.41
E2n, Fs2, G2, A2, B2, C3, D3, E3 = 82.41, 92.5, 98.0, 110, 123.47, 130.81, 146.83, 164.81
Fs3, G3, A3, B3, C4, D4, E4, Fs4 = 185.0, 196.0, 220, 246.94, 261.63, 293.66, 329.63, 369.99
G4, A4, B4, C5, D5, E5, G5 = 392.0, 440, 493.88, 523.25, 587.33, 659.25, 783.99
REST = 0

bars_total = 48  # ~32 seconds at 145 BPM
total_beats = bars_total * 4
total_time = total_beats * BEAT
total_samples = int(SAMPLE_RATE * total_time)
print(f"Duration: {total_time:.1f}s, bars: {bars_total}")

bass_buf = [0.0] * total_samples
guitar_buf = [0.0] * total_samples
lead_buf = [0.0] * total_samples
drum_buf = [0.0] * total_samples
pad_buf = [0.0] * total_samples

def sine(t, f): return math.sin(2 * math.pi * f * t)
def saw(t, f): return 2.0 * ((t * f) % 1.0) - 1.0
def tri(t, f): return 2.0 * abs(2.0 * ((t * f) % 1.0) - 1.0) - 1.0

def env(i, total, att=0.003, rel=0.05):
    a = min(1.0, i / (SAMPLE_RATE * att))
    rs = max(0, total - int(SAMPLE_RATE * rel))
    r = 1.0 if i < rs else (total - i) / (SAMPLE_RATE * rel)
    return a * r

def tone(buf, start_s, dur_s, freq, wave='saw', vol=1.0, att=0.005, rel=0.1):
    si = int(SAMPLE_RATE * start_s)
    n = int(SAMPLE_RATE * dur_s)
    for i in range(n):
        idx = si + i
        if idx >= len(buf) or freq <= 0: continue
        t = idx / SAMPLE_RATE
        if wave == 'saw': v = saw(t, freq)
        elif wave == 'tri': v = tri(t, freq)
        elif wave == 'pulse': v = 1.0 if ((t * freq) % 1.0) < 0.25 else -1.0
        elif wave == 'sine': v = sine(t, freq)
        elif wave == 'noise': v = random.random() * 2 - 1
        else: v = 0
        buf[idx] += v * env(i, n, att, rel) * vol

def tone_sweep(buf, start_s, dur_s, f1, f2, vol=1.0):
    si = int(SAMPLE_RATE * start_s)
    n = int(SAMPLE_RATE * dur_s)
    for i in range(n):
        idx = si + i
        if idx >= len(buf): continue
        t = idx / SAMPLE_RATE
        prog = i / n
        freq = f1 + (f2 - f1) * prog
        v = saw(t, freq)
        buf[idx] += v * env(i, n, 0.01, 0.1) * vol

def lowpass(buf, cutoff):
    dt = 1.0 / SAMPLE_RATE
    rc = 1.0 / (2 * math.pi * cutoff)
    a = dt / (rc + dt)
    out = [0.0] * len(buf)
    out[0] = buf[0] * a
    for i in range(1, len(buf)):
        out[i] = out[i-1] + a * (buf[i] - out[i-1])
    return out

# ====== BASS (driving 8th notes, distorted) ======
bass_riff_16ths = [
    (E1,2),(E1,2),(E1,2),(E2,2), (E1,2),(E1,2),(E2,2),(E1,2),
    (G1,2),(G1,2),(G1,2),(G2,2), (G1,2),(G1,2),(G2,2),(G1,2),
    (A1,2),(A1,2),(A1,2),(A2,2), (A1,2),(A1,2),(A2,2),(A1,2),
    (B1,2),(B1,2),(B1,2),(B2,2), (B1,2),(B1,1),(B1,1),(B2,2),(B1,2),
]

pos16 = 0
for rep in range(bars_total * 16 // sum(d for _, d in bass_riff_16ths) + 1):
    for freq, dur in bass_riff_16ths:
        start = pos16 * S16
        d = dur * S16 * 0.9
        tone(bass_buf, start, d, freq, 'saw', 0.4, 0.002, 0.04)
        tone(bass_buf, start, d, freq * 0.5, 'sine', 0.2, 0.002, 0.04)
        pos16 += dur
bass_buf = lowpass(bass_buf, 450)

# ====== RHYTHM GUITAR (power chords, muted) ======
chord_hits = [
    (E2, 0), (E2, 6), (E2, 8), (E2, 12), (E2, 14),
    (G2, 16), (G2, 22), (G2, 24), (G2, 28), (G2, 30),
    (A2, 32), (A2, 38), (A2, 40), (A2, 44), (A2, 46),
    (B2, 48), (B2, 54), (B2, 56), (C3, 60), (D3, 62),
]
for rep in range(4):
    for note, start16 in chord_hits:
        s = (rep * 64 + start16) * S16
        tone(guitar_buf, s, S16 * 1.5, note, 'saw', 0.25, 0.001, 0.03)
        tone(guitar_buf, s, S16 * 1.5, note * 1.5, 'saw', 0.12, 0.001, 0.03)
guitar_buf = lowpass(guitar_buf, 900)

# ====== TENSION PAD (high strings, sustained) ======
for bar in range(0, bars_total, 2):
    s = bar * BEAT * 4
    if bar % 8 < 4:
        tone(pad_buf, s, BEAT * 7.5, E3, 'tri', 0.08, 0.3, 0.5)
        tone(pad_buf, s, BEAT * 7.5, B3, 'tri', 0.05, 0.3, 0.5)
    else:
        tone(pad_buf, s, BEAT * 7.5, A3, 'tri', 0.08, 0.3, 0.5)
        tone(pad_buf, s, BEAT * 7.5, C4, 'tri', 0.05, 0.3, 0.5)
pad_buf = lowpass(pad_buf, 1500)

# ====== LEAD (aggressive, syncopated) ======
lead = [
    (REST,16),(REST,16),
    (E4,2),(REST,1),(G4,1),(A4,2),(B4,2), (A4,2),(G4,2),(E4,2),(D4,2),
    (REST,2),(E4,2),(G4,2),(A4,4), (B4,2),(A4,2),(G4,4),
    (REST,2),(E4,2),(Fs4,2),(G4,4), (A4,2),(G4,2),(E4,4),
    (D4,4),(E4,4),(G4,4),(E4,4),
    # Second pass
    (E4,2),(REST,1),(G4,1),(A4,2),(B4,2), (D5,2),(C5,2),(B4,2),(A4,2),
    (REST,2),(E4,2),(G4,2),(A4,4), (B4,2),(A4,2),(G4,4),
    (REST,2),(E4,2),(Fs4,2),(G4,4), (A4,2),(B4,2),(C5,4),
    (D5,4),(C5,4),(B4,4),(A4,4),(G4,4),(E4,4),
    # Third pass (more intense)
    (E4,2),(REST,1),(G4,1),(A4,2),(B4,2), (A4,2),(G4,2),(E4,2),(D4,2),
    (REST,2),(E4,2),(G4,2),(A4,4), (B4,2),(A4,2),(G4,4),
    (REST,2),(E4,2),(Fs4,2),(G4,4), (A4,2),(G4,2),(E4,4),
    (D4,4),(E4,4),(G4,4),(E4,4),
    # Fourth pass (variation)
    (E4,2),(REST,1),(G4,1),(A4,2),(B4,2), (D5,2),(C5,2),(B4,2),(A4,2),
    (REST,2),(E4,2),(G4,2),(A4,4), (B4,2),(A4,2),(G4,4),
    (REST,2),(E4,2),(Fs4,2),(G4,4), (A4,2),(B4,2),(C5,4),
    (E5,8),(D5,4),(B4,4),(G4,4),(E4,4),
]

pos16 = 32  # Start after 2 bar intro
for freq, dur in lead:
    start = pos16 * S16
    d = dur * S16 * 0.85
    tone(lead_buf, start, d, freq, 'pulse', 0.32, 0.005, 0.06)
    if freq > 0:
        tone(lead_buf, start, d, freq * 2, 'sine', 0.08, 0.005, 0.06)
    pos16 += dur

lead_buf = lowpass(lead_buf, 3000)

# ====== DRUMS (heavy, driving) ======
for bar in range(bars_total):
    bt = bar * BEAT * 4
    # Kick - four on the floor with variations
    for b in [0, 1, 2, 3]:
        if b == 2:  # stronger on beat 3
            tone(drum_buf, bt + b * BEAT, 0.15, 50, 'sine', 0.7, 0.001, 0.08)
        else:
            tone(drum_buf, bt + b * BEAT, 0.12, 55, 'sine', 0.5, 0.001, 0.06)
        tone(drum_buf, bt + b * BEAT, 0.02, 180, 'noise', 0.2, 0.001, 0.01)
    # Snare on 2 and 4
    for b in [1, 3]:
        tone(drum_buf, bt + b * BEAT, 0.08, 180, 'noise', 0.45, 0.001, 0.04)
        tone(drum_buf, bt + b * BEAT, 0.05, 250, 'sine', 0.2, 0.001, 0.02)
    # Hi-hat 8th notes (driving)
    for i in range(8):
        vol = 0.15 if i % 2 == 0 else 0.1  # accented on downbeats
        tone(drum_buf, bt + i * S8, 0.012, 0, 'noise', vol, 0.001, 0.005)
    # Crash cymbal every 8 bars
    if bar % 8 == 0:
        tone(drum_buf, bt, 0.4, 0, 'noise', 0.3, 0.005, 0.2)
    # Ride bell every 4 bars
    if bar % 4 == 0 and bar % 8 != 0:
        tone(drum_buf, bt + 2 * BEAT, 0.2, 0, 'noise', 0.15, 0.005, 0.1)

# ====== INTRO RISER ======
tone_sweep(pad_buf, 0, 2.0, 100, 800, 0.08)
tone_sweep(pad_buf, 0, 2.0, 200, 1600, 0.05)

# ====== MIX ======
mixed = []
fade_start = total_samples - int(SAMPLE_RATE * 2)
for i in range(total_samples):
    v = (bass_buf[i] * 0.9 +
         guitar_buf[i] * 0.7 +
         lead_buf[i] * 0.8 +
         drum_buf[i] * 1.0 +
         pad_buf[i] * 0.6)
    if i > fade_start:
        v *= (total_samples - i) / (total_samples - fade_start)
    v = max(-0.95, min(0.95, v))
    mixed.append(int(v * 32767))

path = sys.argv[1] if len(sys.argv) > 1 else 'd:/GodotStudy/game-001/assets/sound_effect/street_bgm_combat.wav'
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
