# Dark atmospheric BGM for Street Bloodbath
# Industrial/ambient style with deep bass, tense pads, heavy percussion
import struct, math, random, sys

SAMPLE_RATE = 44100
BPM = 90  # Slower, heavier
BEAT_DUR = 60.0 / BPM
S8 = BEAT_DUR / 2.0  # 8th note

# D minor (darker feel)
D1, E1, F1, G1 = 36.71, 41.20, 43.65, 49.0
D2, E2, F2, G2, A2, Bb2 = 73.42, 82.41, 87.31, 98.0, 110, 116.54
D3, E3, F3, G3, A3, Bb3, C4 = 146.83, 164.81, 174.61, 196, 220, 233.08, 261.63
D4, E4, F4, G4, A4, Bb4, C5, D5 = 293.66, 329.63, 349.23, 392, 440, 466.16, 523.25, 587.33

REST = 0
total_duration = 60.0  # seconds
total_samples = int(SAMPLE_RATE * total_duration)

# Buffers
bass_buf = [0.0] * total_samples
pad_buf = [0.0] * total_samples
arp_buf = [0.0] * total_samples
drum_buf = [0.0] * total_samples
fx_buf = [0.0] * total_samples

# ====== UTILITY ======
def saw(t, freq):
    return 2.0 * ((t * freq) % 1.0) - 1.0

def tri(t, freq):
    return 2.0 * abs(2.0 * ((t * freq) % 1.0) - 1.0) - 1.0

def sine(t, freq):
    return math.sin(2 * math.pi * freq * t)

def lowpass(samples, cutoff, sr=SAMPLE_RATE):
    """Simple one-pole lowpass filter"""
    dt = 1.0 / sr
    rc = 1.0 / (2 * math.pi * cutoff)
    alpha = dt / (rc + dt)
    result = [0.0] * len(samples)
    result[0] = samples[0] * alpha
    for i in range(1, len(samples)):
        result[i] = result[i-1] + alpha * (samples[i] - result[i-1])
    return result

def render_tone(buf, start_s, dur_s, freq, wave='saw', vol=1.0, attack=0.05, release=0.3):
    """Render a single tone with envelope"""
    start_i = int(SAMPLE_RATE * start_s)
    end_i = int(SAMPLE_RATE * (start_s + dur_s))
    n = end_i - start_i
    att_s = int(SAMPLE_RATE * attack)
    rel_s = int(SAMPLE_RATE * release)
    for i in range(n):
        if i >= end_i - start_i:
            break
        idx = start_i + i
        if idx >= len(buf):
            break
        t = idx / SAMPLE_RATE
        if freq > 0:
            if wave == 'saw':
                v = saw(t, freq)
            elif wave == 'tri':
                v = tri(t, freq)
            elif wave == 'sine':
                v = sine(t, freq)
            elif wave == 'square':
                v = 1.0 if ((t * freq) % 1.0) < 0.5 else -1.0
            elif wave == 'noise':
                v = random.random() * 2 - 1
            else:
                v = sine(t, freq)
        else:
            v = 0
        # Envelope
        env = 1.0
        if i < att_s:
            env = i / att_s
        elif i > n - rel_s:
            env = (n - i) / rel_s
        v *= env * vol
        buf[idx] += v

# ====== 1. DEEP BASS DRONE ======
# Sustained low D with slow modulation
for bar in range(16):
    base_freq = D1
    # Slight pitch wobble for tension
    for i in range(int(SAMPLE_RATE * BEAT_DUR * 4)):
        idx = int(bar * SAMPLE_RATE * BEAT_DUR * 4) + i
        if idx >= len(bass_buf):
            break
        t = idx / SAMPLE_RATE
        mod = 1.0 + 0.01 * math.sin(2 * math.pi * 0.5 * t)  # slow LFO
        v = saw(t, base_freq * mod) * 0.3
        # Gentle volume swell
        swell = 0.7 + 0.3 * math.sin(2 * math.pi * 0.25 * t)
        bass_buf[idx] += v * swell

# Bass hits on beat 1 of each bar
for bar in range(16):
    render_tone(bass_buf, bar * BEAT_DUR * 4, BEAT_DUR * 3, D1, 'sine', 0.6, 0.02, 1.5)

# ====== 2. TENSE PAD (filtered saw, slow chord changes) ======
pad_chords = [
    (D2, 16),  # Dm
    (F2, 8), (G2, 8),  # F -> G
    (D2, 16),
    (A2, 8), (Bb2, 8),  # Am -> Bb
    (D2, 16),
    (F2, 8), (G2, 8),
    (D2, 8), (A2, 8),
    (D2, 16),
]
# Render pad with layered fifths
pos_s = 0.0
for base, dur_beats in pad_chords:
    dur_s = dur_beats * BEAT_DUR
    # Root + fifth + octave
    render_tone(pad_buf, pos_s, dur_s, base, 'saw', 0.15, 0.5, 1.0)
    render_tone(pad_buf, pos_s, dur_s, base * 1.5, 'saw', 0.08, 0.5, 1.0)  # fifth
    render_tone(pad_buf, pos_s, dur_s, base * 2.0, 'tri', 0.1, 0.5, 1.0)  # octave
    pos_s += dur_s

# Apply lowpass to pad
pad_buf = lowpass(pad_buf, 500)

# ====== 3. ARPEGGIO (distant, filtered, rhythmic) ======
arp_pattern = [D3, F3, A3, D4, A3, F3, D3, A2]
arp_16th = BEAT_DUR / 4.0
for rep in range(int(total_duration / (len(arp_pattern) * arp_16th)) + 1):
    for i, note in enumerate(arp_pattern):
        start = rep * len(arp_pattern) * arp_16th + i * arp_16th
        render_tone(arp_buf, start, arp_16th * 0.8, note, 'tri', 0.12, 0.01, 0.05)

# Lowpass arp for distant feel
arp_buf = lowpass(arp_buf, 800)

# ====== 4. PERCUSSION (industrial, heavy) ======
# Kick on 1 and 3
for bar in range(16):
    for beat in [0, 2]:
        t = (bar * 4 + beat) * BEAT_DUR
        render_tone(drum_buf, t, 0.15, 55, 'sine', 0.8, 0.001, 0.08)
        # Add click for attack
        render_tone(drum_buf, t, 0.02, 200, 'noise', 0.3, 0.001, 0.01)

# Snare on 2 and 4 (darker, more like a thud)
for bar in range(16):
    for beat in [1, 3]:
        t = (bar * 4 + beat) * BEAT_DUR
        render_tone(drum_buf, t, 0.12, 120, 'noise', 0.4, 0.001, 0.06)
        render_tone(drum_buf, t, 0.08, 80, 'sine', 0.2, 0.001, 0.04)

# Hi-hat (mechanized, steady 8th notes)
for i in range(int(total_duration / S8)):
    t = i * S8
    render_tone(drum_buf, t, 0.015, 0, 'noise', 0.15, 0.001, 0.01)

# Occasional industrial hit (every 8 bars)
for bar in [0, 8]:
    t = bar * BEAT_DUR * 4
    render_tone(drum_buf, t, 0.5, 40, 'sine', 0.5, 0.005, 0.3)
    render_tone(drum_buf, t, 0.3, 100, 'noise', 0.3, 0.001, 0.15)

# ====== 5. FX / ATMOSPHERE ======
# Distant reversed-like swell at section changes
for t in [0, 15, 30, 45]:
    render_tone(fx_buf, t, 3.0, 120, 'noise', 0.08, 1.5, 1.5)
    render_tone(fx_buf, t, 3.0, 60, 'sine', 0.1, 1.5, 1.5)

# High tension drone (very quiet)
for bar in range(16):
    freq = D4 if bar % 8 < 4 else E4
    t = bar * BEAT_DUR * 4
    render_tone(fx_buf, t, BEAT_DUR * 4, freq, 'sine', 0.04, 0.5, 0.5)

# ====== MIX ======
mixed = []
for i in range(total_samples):
    b = bass_buf[i] * 1.0
    p = pad_buf[i] * 1.2
    a = arp_buf[i] * 1.0
    d = drum_buf[i] * 1.0
    f = fx_buf[i] * 1.0
    v = b + p + a + d + f
    # Master compression (soft)
    v = max(-0.95, min(0.95, v))
    mixed.append(int(v * 32767))

# ====== WRITE ======
path = sys.argv[1] if len(sys.argv) > 1 else 'd:/GodotStudy/game-001/assets/sound_effect/street_bgm_dark.wav'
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
