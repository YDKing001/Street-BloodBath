import struct, math, random, sys

SAMPLE_RATE = 44100
BPM = 130
BEAT_DUR = 60.0 / BPM
S16 = BEAT_DUR / 4.0  # 16th note

# A minor scale
A2, B2, C3, D3, E3, F3, G3 = 110, 123.47, 130.81, 146.83, 164.81, 174.61, 196.0
A3, B3, C4, D4, E4, F4, G4 = 220, 246.94, 261.63, 293.66, 329.63, 349.23, 392.0
A4, B4, C5, D5, E5, F5, G5 = 440, 493.88, 523.25, 587.33, 659.25, 698.46, 783.99
A5 = 880.0
REST = 0

# Melody A section (8 bars)
melody_a = [
    (E4,4),(REST,2),(E4,2),(G4,2),(A4,4),(E4,2),(C4,2),
    (D4,4),(REST,2),(D4,2),(E4,2),(C4,4),(A3,2),(C4,2),
    (E4,4),(REST,2),(E4,2),(G4,2),(A4,6),(G4,2),
    (E4,4),(D4,2),(C4,2),(D4,4),(E4,2),(C4,2),
]
# Melody B section (8 bars)
melody_b = [
    (A4,4),(G4,2),(E4,2),(A4,4),(G4,2),(E4,2),
    (A4,2),(C5,2),(D5,4),(C5,2),(A4,2),(G4,4),
    (E4,4),(G4,2),(A4,2),(C5,6),(D5,2),
    (E5,2),(D5,2),(C5,4),(A4,4),(G4,2),(E4,2),
]

# Bass (triangle wave)
bass_a = [
    (A2,8),(A3,4),(A2,4),(D3,8),(D3,8),
    (A2,8),(A3,4),(A2,4),(D3,4),(E3,4),(A2,8),
]
bass_b = [
    (F3,8),(F3,8),(C3,8),(C3,8),
    (A2,8),(E3,8),(D3,4),(E3,4),(A2,4),(A2,4),
]

# Drum pattern (16th notes): 0=rest, 1=kick, 2=snare, 3=hihat
drum_pat = [
    1,0,0,3,2,0,3,0,1,3,0,0,2,0,3,0,
    1,0,3,0,2,0,0,3,1,0,0,3,2,3,0,0,
    1,0,0,3,2,0,3,0,1,3,0,0,2,0,3,0,
    1,0,3,0,2,0,0,3,1,3,0,0,2,3,0,0,
]

def total_16ths(notes):
    return sum(d for _, d in notes)

total16 = total_16ths(melody_a) + total_16ths(melody_b)
total_samples = int(SAMPLE_RATE * total16 * S16)
print(f"Duration: {total16*S16:.1f}s, samples: {total_samples}")

mel_buf = [0.0] * total_samples
bass_buf = [0.0] * total_samples
drum_buf = [0.0] * total_samples

def render_track(buf, notes, start_pos, wave_type='pulse', duty=0.25, vol=1.0):
    pos = start_pos
    for freq, dur in notes:
        n = int(SAMPLE_RATE * dur * S16)
        for i in range(n):
            if freq > 0:
                t = (pos + i) / SAMPLE_RATE
                phase = (t * freq) % 1.0
                if wave_type == 'pulse':
                    v = (1.0 if phase < duty else -1.0)
                elif wave_type == 'tri':
                    v = 2.0 * abs(2.0 * phase - 1.0) - 1.0
                else:
                    v = math.sin(2 * math.pi * freq * t)
                # ADSR
                att = min(1.0, i / (SAMPLE_RATE * 0.003))
                rel_s = max(0, n - int(SAMPLE_RATE * 0.015))
                rel = 1.0 if i < rel_s else (n - i) / (SAMPLE_RATE * 0.015)
                v *= att * rel * vol
                buf[pos + i] += v
        pos += n

def render_drums(buf, start_pos, repeat):
    pos = start_pos
    for rep in range(repeat):
        for dt in drum_pat:
            n = int(SAMPLE_RATE * S16)
            if dt == 0:
                pos += n
                continue
            for i in range(n):
                idx = pos + i
                if idx >= len(buf):
                    continue
                env = max(0, 1.0 - i / (n * 0.5))
                if dt == 1:  # kick
                    freq = 150 - (i / n) * 80
                    t = i / SAMPLE_RATE
                    v = math.sin(2 * math.pi * freq * t) * env * 0.6
                elif dt == 2:  # snare
                    v = (random.random() * 2 - 1) * max(0, 1.0 - i / (SAMPLE_RATE * 0.08)) * 0.5
                elif dt == 3:  # hihat
                    v = (random.random() * 2 - 1) * max(0, 1.0 - i / (SAMPLE_RATE * 0.03)) * 0.3
                buf[idx] += v
            pos += n

# Build full track: melody A + melody B (repeated once for length)
full_melody = melody_a + melody_b + melody_a + melody_b
full_bass = bass_a + bass_b + bass_a + bass_b

# Recalculate total
total16 = total_16ths(full_melody)
total_samples = int(SAMPLE_RATE * total16 * S16)
mel_buf = [0.0] * total_samples
bass_buf = [0.0] * total_samples
drum_buf = [0.0] * total_samples

print(f"Final duration: {total16*S16:.1f}s")

render_track(mel_buf, full_melody, 0, 'pulse', 0.25, 0.45)
render_track(bass_buf, full_bass, 0, 'tri', 0.0, 0.55)
# Add harmony (octave down, quieter)
harm_notes = [(f/2 if f > 0 else 0, d) for f, d in full_melody]
render_track(bass_buf, harm_notes, 0, 'tri', 0.0, 0.2)

drum_repeat = total16 // len(drum_pat) + 1
render_drums(drum_buf, 0, drum_repeat)

# Mix and add fade-out for last 2 seconds
mixed = []
fade_start = total_samples - int(SAMPLE_RATE * 2)
for i in range(total_samples):
    m = mel_buf[i]
    b = bass_buf[i]
    d = drum_buf[i]
    v = m + b + d
    # Fade out at end
    if i > fade_start:
        v *= (total_samples - i) / (total_samples - fade_start)
    v = max(-0.95, min(0.95, v))
    mixed.append(int(v * 32767))

# Write WAV
path = sys.argv[1] if len(sys.argv) > 1 else 'd:/GodotStudy/game-001/assets/sound_effect/street_bgm.wav'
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
