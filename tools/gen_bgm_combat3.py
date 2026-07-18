# Combat BGM - inspired by M.O.O.N. "Hydrogen" (Hotline Miami)
# 126 BPM, Bb minor, driving bassline + pluck melody
import struct, math, sys

SR = 44100
BPM = 126
BEAT = 60.0 / BPM
S8 = BEAT / 2
S16 = BEAT / 4

# Bb minor scale
Bb1,Db2,Eb2,F2,Gb2,Ab2 = 58.27,69.30,77.78,87.31,92.50,103.83
Bb2,Db3,Eb3,F3,Gb3,Ab3 = 116.54,138.59,155.56,174.61,185.00,207.65
Bb3,Db4,Eb4,F4,Gb4,Ab4 = 233.08,277.18,311.13,349.23,369.99,415.30
Bb4,C5,Db5,Eb5,F5 = 466.16,523.25,554.37,622.25,698.46
REST = 0

loop_bars = 32
total_bars = loop_bars * 3  # play 3 times with fade on last
total_beats = total_bars * 4
total_time = total_beats * BEAT
total_samples = int(SR * total_time)
print(f"Duration: {total_time:.1f}s, {total_bars} bars at {BPM} BPM")

kick_buf = [0.0]*total_samples
snr_buf  = [0.0]*total_samples
hat_buf  = [0.0]*total_samples
bass_buf = [0.0]*total_samples
lead_buf = [0.0]*total_samples

def sqr(t,f): return 1.0 if ((t*f)%1.0)<0.5 else -1.0
def sin(t,f): return math.sin(2*math.pi*f*t)
def tri(t,f): return 2.0*abs(2.0*((t*f)%1.0)-1.0)-1.0

def env(i,n,a=0.002,r=0.05):
    at=min(1.0,i/(SR*a))
    rs=max(0,n-int(SR*r))
    return at*(1.0 if i<rs else (n-i)/(SR*r))

def tone(buf,ss,dur,freq,wave='sqr',vol=1.0,att=0.002,rel=0.04):
    si=int(SR*ss); n=int(SR*dur)
    for i in range(n):
        idx=si+i
        if idx>=len(buf) or freq<=0: continue
        t=idx/SR
        if wave=='sqr': v=sqr(t,freq)
        elif wave=='tri': v=tri(t,freq)
        elif wave=='sin': v=sin(t,freq)
        else: v=0
        buf[idx]+=v*env(i,n,att,rel)*vol

# ====== KICK (disabled - sounded bad) ======

# ====== SNARE (crisp 2 & 4) ======
for bar in range(total_bars):
    bt=bar*BEAT*4
    for b in[1,3]:
        s=bt+b*BEAT
        tone(snr_buf,s,0.05,180,'sin',0.25,0.001,0.02)
        tone(snr_buf,s,0.04,200,'sqr',0.12,0.001,0.015)

# ====== HAT (offbeat accents only, no continuous noise) ======
for bar in range(total_bars):
    bt=bar*BEAT*4
    for b in[0,1,2,3]:
        t=bt+b*BEAT+BEAT*0.5  # offbeat
        n_h=int(SR*0.015)
        si=int(SR*t)
        for j in range(n_h):
            idx=si+j
            if idx>=len(hat_buf): break
            hat_buf[idx]+=sin(idx/SR,8000)*0.03*env(j,n_h,0.001,0.003)

# ====== BASS (Hydrogen-style driving bassline in Bb minor) ======
# Iconic pattern: root note pulsing with octave jumps
bass_pat = [
    (Bb1,4),(Bb1,2),(Bb1,2),(REST,8),   # Bb
    (Gb2,4),(Gb2,2),(Gb2,2),(REST,8),   # Gb
    (Eb2,4),(Eb2,2),(Eb2,2),(REST,8),   # Eb
    (F2,4),(F2,2),(Gb2,2),(Ab2,2),(Bb2,2),(REST,4),  # F -> Gb -> Ab -> Bb walk up
    # Repeat with variation
    (Bb1,4),(Bb1,2),(Bb2,2),(REST,8),
    (Gb2,4),(Gb2,2),(Gb2,2),(REST,8),
    (Eb2,4),(Eb2,2),(Eb2,2),(REST,4),(Eb2,4),
    (F2,4),(F2,4),(F2,4),(F2,2),(REST,2),
]

pos16=0
for rep in range(total_bars*16//sum(d for _,d in bass_pat)+1):
    for freq,dur in bass_pat:
        s=pos16*S16
        d=dur*S16*0.88
        if freq>0:
            tone(bass_buf,s,d,freq,'sqr',0.4,0.001,0.03)
            tone(bass_buf,s,d,freq*0.5,'tri',0.2,0.001,0.03)
        pos16+=dur

# ====== LEAD (pluck melody, layered over bass) ======
# Simple catchy hook in Bb minor, enters after bass
lead_pat = [
    (REST,128),  # 8 bars intro - bass only
    # Main hook (8 bars)
    (REST,8),(Bb3,4),(Db4,4),(Eb4,2),(F4,2),(Eb4,4),(Db4,4),(Bb3,2),(REST,2),
    (REST,4),(Gb3,4),(Ab3,4),(Bb3,2),(Db4,2),(Bb3,4),(Ab3,4),(Gb3,2),(REST,2),
    (REST,8),(Bb3,4),(Db4,4),(Eb4,6),(F4,2),(Eb4,4),(Db4,4),
    (Bb3,4),(C5,2),(Db5,2),(Eb5,4),(Db5,2),(Bb4,4),(Ab4,2),(Gb4,2),(F4,4),
    # Variation (8 bars)
    (REST,8),(Bb3,4),(Db4,4),(Eb4,2),(F4,2),(Eb4,4),(Db4,4),(Bb3,2),(REST,2),
    (REST,4),(Gb3,4),(Ab3,4),(Bb3,2),(Db4,2),(Bb3,4),(Ab3,4),(Gb3,2),(REST,2),
    (REST,8),(Bb3,4),(Db4,4),(F4,4),(Eb4,4),(Db4,4),(Bb3,4),(Ab3,4),
    (Gb3,4),(Ab3,4),(Bb3,4),(Db4,4),(Eb4,4),(F4,4),(Gb4,4),(Ab4,4),
]

pos16=0
for rep in range(3):
    for freq,dur in lead_pat:
        s=pos16*S16
        d=dur*S16*0.8
        if freq>0:
            # Main pluck voice - bright pulse
            tone(lead_buf,s,d,freq,'sqr',0.22,0.002,0.03)
            # Octave for sparkle
            if freq<500:
                tone(lead_buf,s,d,freq*2,'sqr',0.08,0.002,0.02)
        pos16+=dur

# ====== MIX ======
mixed=[]
fs=int(SR*4)  # 4 second fade out
for i in range(total_samples):
    v=(snr_buf[i]*0.45+
       hat_buf[i]*0.35+
       bass_buf[i]*1.0+
       lead_buf[i]*0.85)
    if i>total_samples-fs:
        v*=(total_samples-i)/fs
    v=max(-0.95,min(0.95,v))
    mixed.append(int(v*32767))

path=sys.argv[1] if len(sys.argv)>1 else 'd:/GodotStudy/game-001/assets/sound_effect/street_bgm_combat.wav'
with open(path,'wb') as f:
    n=len(mixed)
    f.write(b'RIFF'); f.write(struct.pack('<I',36+n*2)); f.write(b'WAVE')
    f.write(b'fmt '); f.write(struct.pack('<IHHIIHH',16,1,1,SR,SR*2,2,16))
    f.write(b'data'); f.write(struct.pack('<I',n*2))
    for s in mixed: f.write(struct.pack('<h',max(-32768,min(32767,s))))
print(f"Created {path}: {n} samples, {n/SR:.1f}s")
