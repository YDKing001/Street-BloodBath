# Hotline Miami inspired combat BGM - Clean, tight, punchy
# Inspired by M.O.O.N. - Hydrogen / Paris
import struct, math, random, sys

SR = 44100
BPM = 140
BEAT = 60.0 / BPM
S8 = BEAT / 2
S16 = BEAT / 4

# E minor / G major
E1,G1,A1,B1 = 41.2,49.0,55.0,61.74
E2,G2,A2,B2,C3,D3,E3 = 82.41,98.0,110,123.47,130.81,146.83,164.81
G3,A3,B3,C4,D4,E4,Fs4 = 196.0,220,246.94,261.63,293.66,329.63,369.99
G4,A4,B4,C5,D5,E5 = 392.0,440,493.88,523.25,587.33,659.25
REST = 0

loop_bars = 32  # 32 bar loop, ~55s
total_bars = loop_bars * 2  # play twice + fade
total_beats = total_bars * 4
total_time = total_beats * BEAT
total_samples = int(SR * total_time)
print(f"Duration: {total_time:.1f}s")

kick_buf  = [0.0]*total_samples
snr_buf   = [0.0]*total_samples
hat_buf   = [0.0]*total_samples
bass_buf  = [0.0]*total_samples
lead_buf  = [0.0]*total_samples

def saw(t,f): return 2.0*((t*f)%1.0)-1.0
def sqr(t,f): return 1.0 if ((t*f)%1.0)<0.5 else -1.0
def sin(t,f): return math.sin(2*math.pi*f*t)

def env(i,n,a=0.002,r=0.05):
    at=min(1.0,i/(SR*a))
    rs=max(0,n-int(SR*r))
    return at*(1.0 if i<rs else (n-i)/(SR*r))

def tone(buf,ss,dur,freq,wave='sqr',vol=1.0,att=0.002,rel=0.05):
    si=int(SR*ss); n=int(SR*dur)
    for i in range(n):
        idx=si+i
        if idx>=len(buf) or freq<=0: continue
        t=idx/SR
        if wave=='sqr': v=sqr(t,freq)
        elif wave=='saw': v=saw(t,freq)
        elif wave=='sin': v=sin(t,freq)
        else: v=0
        buf[idx]+=v*env(i,n,att,rel)*vol

# ====== KICK - tight, clean 4/4 ======
for bar in range(total_bars):
    bt=bar*BEAT*4
    for b in[0,1,2,3]:
        s=bt+b*BEAT
        si=int(SR*s)
        for i in range(int(SR*0.1)):
            idx=si+i
            if idx>=len(kick_buf): break
            f=60-(i/(SR*0.1))*30
            kick_buf[idx]+=sin(idx/SR,f)*env(i,int(SR*0.1),0.001,0.08)*0.5

# ====== SNARE - crisp 2 & 4 ======
for bar in range(total_bars):
    bt=bar*BEAT*4
    for b in[1,3]:
        s=bt+b*BEAT
        tone(snr_buf,s,0.06,180,'sin',0.3,0.001,0.03)
        si=int(SR*s)
        for i in range(int(SR*0.05)):
            idx=si+i
            if idx>=len(snr_buf): break
            snr_buf[idx]+=(random.random()*2-1)*env(i,int(SR*0.05),0.001,0.03)*0.35

# ====== HAT - steady 8ths ======
for i in range(int(total_time/S8)):
    t=i*S8
    v=0.15 if i%2==0 else 0.1
    si=int(SR*t)
    for j in range(int(SR*0.015)):
        idx=si+j
        if idx>=len(hat_buf): break
        hat_buf[idx]+=(random.random()*2-1)*v*env(j,int(SR*0.015),0.001,0.003)

# ====== BASS - catchy riff (Hydrogen style) ======
bass_16th_loop = [
    (E1,4),(E1,4),(E1,4),(REST,4),
    (G1,4),(G1,4),(G1,4),(REST,4),
    (A1,4),(A1,4),(A1,4),(REST,4),
    (B1,4),(B1,4),(C3,4),(D3,4),
    (E1,4),(E1,4),(E1,4),(REST,4),
    (G1,4),(G1,4),(G1,4),(REST,4),
    (A1,4),(A1,4),(A1,2),(A1,2),(REST,4),
    (B1,4),(C3,4),(D3,4),(E3,4),
]
pos=0
for rep in range(total_bars*16//sum(d for _,d in bass_16th_loop)+1):
    for freq,dur in bass_16th_loop:
        s=pos*S16
        if freq>0:
            tone(bass_buf,s,dur*S16*0.85,freq,'sqr',0.45,0.001,0.03)
            tone(bass_buf,s,dur*S16*0.85,freq*0.5,'sin',0.25,0.001,0.03)
        pos+=dur

# ====== LEAD - simple hook ======
lead_loop = [
    (REST,64),
    (REST,64),
    (E4,4),(G4,4),(A4,4),(B4,4),(A4,4),(G4,4),(E4,4),(REST,4),
    (E4,2),(G4,2),(A4,6),(B4,2),(A4,2),(G4,4),(E4,4),
    (REST,8),(E4,4),(Fs4,4),(G4,8),(A4,4),(G4,4),
    (E4,8),(REST,4),(D4,4),(E4,8),(REST,8),
    (REST,64),
    (REST,64),
    (E4,4),(G4,4),(A4,4),(B4,4),(D5,4),(C5,4),(B4,4),(A4,4),
    (G4,2),(A4,2),(B4,4),(C5,6),(B4,2),(A4,2),(G4,2),(E4,2),
    (E4,4),(Fs4,4),(G4,4),(A4,4),(B4,4),(C5,4),(D5,4),(E5,4),
    (D5,4),(C5,4),(B4,4),(A4,4),(G4,4),(E4,4),(REST,8),
]

pos=0
for rep in range(2):
    for freq,dur in lead_loop:
        s=pos*S16
        if freq>0:
            tone(lead_buf,s,dur*S16*0.8,freq,'sqr',0.25,0.003,0.04)
            if dur>=4:
                tone(lead_buf,s,dur*S16*0.8,freq*2,'sin',0.08,0.003,0.04)
        pos+=dur

# ====== MIX ======
mixed=[]
fs=int(SR*3)
for i in range(total_samples):
    v=(kick_buf[i]*0.6+
       snr_buf[i]*0.5+
       hat_buf[i]*0.4+
       bass_buf[i]*1.0+
       lead_buf[i]*0.8)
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
