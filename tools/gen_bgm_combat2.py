# AGGRESSIVE COMBAT BGM - Industrial dark, no casual vibes
# Heavy distorted percussion, tense bass, alarm synths, E minor
import struct, math, random, sys

SR = 44100
BPM = 165  # Fast, aggressive
BEAT = 60.0 / BPM
S8 = BEAT / 2
S16 = BEAT / 4

# E minor
E0,A0,B0 = 20.6,27.5,30.87
E1,A1,B1,C2,D2 = 41.2,55.0,61.74,65.41,73.42
E2,A2,B2,C3,D3,Eb3,E3 = 82.41,110,123.47,130.81,146.83,155.56,164.81
G3,A3,B3,C4,D4,Eb4,E4 = 196.0, 220,246.94,261.63,293.66,311.13,329.63
G4,A4,B4,C5,D5,E5 = 392.0,440,493.88,523.25,587.33,659.25
REST = 0

bars = 80
total_beats = bars*4
total_time = total_beats*BEAT
total_samples = int(SR*total_time)
print(f"Duration: {total_time:.1f}s, bars: {bars}")

kick_buf  = [0.0]*total_samples
snr_buf   = [0.0]*total_samples
hat_buf   = [0.0]*total_samples
bass_buf  = [0.0]*total_samples
synth_buf = [0.0]*total_samples
pad_buf   = [0.0]*total_samples
stab_buf  = [0.0]*total_samples
rise_buf  = [0.0]*total_samples

def saw(t,f): return 2.0*((t*f)%1.0)-1.0
def tri(t,f): return 2.0*abs(2.0*((t*f)%1.0)-1.0)-1.0
def sin(t,f): return math.sin(2*math.pi*f*t)
def noise(): return random.random()*2-1

def env(i,n,a=0.002,r=0.05):
    at=min(1.0,i/(SR*a))
    rs=max(0,n-int(SR*r))
    rl=1.0 if i<rs else (n-i)/(SR*r)
    return at*rl

def lp(buf,cutoff):
    dt=1.0/SR; rc=1.0/(2*math.pi*cutoff); a=dt/(rc+dt)
    out=[0.0]*len(buf); out[0]=buf[0]*a
    for i in range(1,len(buf)): out[i]=out[i-1]+a*(buf[i]-out[i-1])
    return out

def hp(buf,cutoff):
    """Simple highpass"""
    dt=1.0/SR; rc=1.0/(2*math.pi*cutoff); a=rc/(rc+dt)
    out=[0.0]*len(buf)
    for i in range(1,len(buf)):
        out[i]=a*(out[i-1]+buf[i]-buf[i-1])
    return out

def tone(buf,ss,dur,freq,wave='saw',vol=1.0,att=0.002,rel=0.05):
    si=int(SR*ss); n=int(SR*dur)
    for i in range(n):
        idx=si+i
        if idx>=len(buf) or freq<=0: continue
        t=idx/SR
        if wave=='saw': v=saw(t,freq)
        elif wave=='tri': v=tri(t,freq)
        elif wave=='sin': v=sin(t,freq)
        elif wave=='noise': v=noise()
        else: v=0
        buf[idx]+=v*env(i,n,att,rel)*vol

def distort(buf,gain=3.0):
    """Soft clip distortion"""
    return [max(-0.95,min(0.95,v*gain)) for v in buf]

# ====== KICK - Tight, punchy ======
for bar in range(bars):
    bt=bar*BEAT*4
    for b in[0,1,2,3]:
        s=bt+b*BEAT
        # Short punch
        si=int(SR*s)
        for i in range(int(SR*0.12)):
            idx=si+i;
            if idx>=len(kick_buf): break
            t=idx/SR
            prog=i/(SR*0.12)
            f=60-prog*35
            kick_buf[idx]+=sin(t,f)*env(i,int(SR*0.12),0.001,0.1)*0.4
        # Light click
        tone(kick_buf,s,0.01,120,'noise',0.2,0.001,0.003)

# ====== SNARE - Crisp ======
for bar in range(bars):
    bt=bar*BEAT*4
    for b in[1,3]:
        s=bt+b*BEAT
        tone(snr_buf,s,0.08,180,'noise',0.45,0.001,0.04)
        tone(snr_buf,s,0.04,200,'tri',0.2,0.001,0.02)
        tone(snr_buf,s,0.015,400,'noise',0.25,0.001,0.005)
    if bar%16==15:
        for i in range(6):
            tone(snr_buf,bt+3.5*BEAT+i*S16,0.03,150,'noise',0.25,0.001,0.015)

# ====== HI-HAT - Relentless, mechanized ======
for i in range(int(total_time/S8)):
    t=i*S8
    vol=0.2 if i%2==0 else 0.12
    tone(hat_buf,t,0.015,0,'noise',vol,0.001,0.004)
# Occasional open hat
for i in range(0,int(total_time/S8),32):
    tone(hat_buf,i*S8,0.08,0,'noise',0.25,0.003,0.04)

# ====== BASS - Distorted, rumbling, oppressive ======
for bar in range(bars):
    bt=bar*BEAT*4
    bar_in_section=bar%16
    if bar_in_section<8:
        pattern=[(E1,S8),(E1,S8),(E1,S8*0.5),(REST,S8*0.5),(E1,S8),(REST,S8),(E2,S8),(E1,S8)]
    elif bar_in_section<12:
        pattern=[(A1,S8),(A1,S8),(A1,S8),(A2,S8),(A1,S8),(REST,S8),(A1,S8),(A1,S8)]
    elif bar_in_section<14:
        pattern=[(B1,S8),(B1,S8),(B1,S8),(B2,S8),(B1,S8),(REST,S8),(C2,S8),(D2,S8)]
    else:
        pattern=[(E1,S8),(E1,S8),(E1,S8),(E1,S8),(E1,BEAT),(E1,BEAT),(REST,BEAT)]

    pos=0
    for note,dur in pattern:
        s=bt+pos
        if note>0:
            tone(bass_buf,s,dur*0.85,note,'saw',0.5,0.001,0.04)
            tone(bass_buf,s,dur*0.85,note*0.5,'sin',0.4,0.001,0.04)
            # Distortion harmonics
            tone(bass_buf,s,dur*0.3,note*2,'saw',0.15,0.001,0.02)
        pos+=dur

# Heavy distortion + lowpass
bass_temp=distort(bass_buf,2.5)
bass_buf=[bass_temp[i]*0.4 for i in range(total_samples)]
bass_buf=lp(bass_buf,600)

# ====== SYNTH STABS - Aggressive, alarm-like ======
stab_pattern=[
    (E3,0),(G3,0),(B3,0),(E4,S16*2),
    (REST,S16*4),
    (E3,0),(G3,0),(B3,0),(D4,S16*2),
    (REST,S16*4),
]
# Intense dissonant stabs
dissonant_stabs=[
    (E3,0),(G3,0),(B3,0),(Eb4,S16),(E4,S16*2),
    (Eb4,S16*2),(D4,S16*2),(C4,S16*2),
    (E3,0),(G3,0),(A3,0),(C4,S16*2),(Eb4,S16*2),
    (E4,S16*3),(REST,S16),
]

for bar in range(16,bars):
    bt=bar*BEAT*4
    use_dissonant=bar>=48
    pat=dissonant_stabs if use_dissonant else stab_pattern
    pos=0
    for note,dur in pat:
        s=bt+pos
        if note>0:
            # Aggressive detuned sawtooth
            tone(stab_buf,s,dur*0.7,note,'saw',0.25,0.001,0.03)
            tone(stab_buf,s,dur*0.7,note*1.01,'saw',0.2,0.001,0.03)  # detune
        pos+=dur
stab_buf=lp(stab_buf,4000)

# ====== PAD - Dark, ominous drone ======
for bar in range(0,bars,8):
    s=bar*BEAT*4
    if bar%32<16:
        freqs=[E1,B1,E2]
    else:
        freqs=[A1,E2,A2]
    for f in freqs:
        tone(pad_buf,s,BEAT*31.5,f,'saw',0.05,0.05,0.8)
        tone(pad_buf,s,BEAT*31.5,f*1.005,'saw',0.03,0.05,0.8)
pad_buf=lp(pad_buf,500)

# ====== MIX ======
mixed=[]
fs=int(SR*2)
for i in range(total_samples):
    v=(kick_buf[i]*0.5+
       snr_buf[i]*0.5+
       hat_buf[i]*0.35+
       bass_buf[i]*0.9+
       stab_buf[i]*0.7+
       pad_buf[i]*0.5)
    if i>total_samples-fs:
        v*=(total_samples-i)/fs
    v=max(-0.95,min(0.95,v))
    mixed.append(int(v*32767))

import sys
path=sys.argv[1] if len(sys.argv)>1 else 'd:/GodotStudy/game-001/assets/sound_effect/street_bgm_combat.wav'
with open(path,'wb') as f:
    n=len(mixed)
    f.write(b'RIFF'); f.write(struct.pack('<I',36+n*2)); f.write(b'WAVE')
    f.write(b'fmt '); f.write(struct.pack('<IHHIIHH',16,1,1,SR,SR*2,2,16))
    f.write(b'data'); f.write(struct.pack('<I',n*2))
    for s in mixed: f.write(struct.pack('<h',max(-32768,min(32767,s))))
print(f"Created {path}: {n} samples, {n/SR:.1f}s")

