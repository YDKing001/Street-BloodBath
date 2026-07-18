# Hotline Miami-style intense combat BGM
# Driving beats, heavy bass, aggressive synths, E minor
import struct, math, random, sys

SR = 44100
BPM = 155
BEAT = 60.0 / BPM
S8 = BEAT / 2
S16 = BEAT / 4
S32 = BEAT / 8

# E minor / G major
E1,G1,A1,B1,C2,D2,E2 = 41.2,49.0,55.0,61.74,65.41,73.42,82.41
Fs2,G2,A2,B2,C3,D3,E3 = 92.5,98.0,110,123.47,130.81,146.83,164.81
Fs3,G3,A3,B3,C4,D4,E4 = 185.0,196.0,220,246.94,261.63,293.66,329.63
Fs4,G4,A4,B4,C5,D5,E5 = 369.99,392.0,440,493.88,523.25,587.33,659.25
G5,A5,B5,D6,E6 = 783.99,880,987.77,1174.66,1318.51
REST = 0

bars = 64  # ~99s at 155 BPM
total_beats = bars * 4
total_time = total_beats * BEAT
total_samples = int(SR * total_time)
print(f"Duration: {total_time:.1f}s")

bass_buf  = [0.0]*total_samples
kick_buf  = [0.0]*total_samples
snare_buf = [0.0]*total_samples
hat_buf   = [0.0]*total_samples
lead_buf  = [0.0]*total_samples
pad_buf   = [0.0]*total_samples
arp_buf   = [0.0]*total_samples
fx_buf    = [0.0]*total_samples

def saw(t,f): return 2.0*((t*f)%1.0)-1.0
def tri(t,f): return 2.0*abs(2.0*((t*f)%1.0)-1.0)-1.0
def sin(t,f): return math.sin(2*math.pi*f*t)
def sqr(t,f): return 1.0 if ((t*f)%1.0)<0.5 else -1.0

def e(i,n,a=0.003,r=0.05):
    at=min(1.0,i/(SR*a))
    rs=max(0,n-int(SR*r))
    rl=1.0 if i<rs else (n-i)/(SR*r)
    return at*rl

def lp(buf,cutoff):
    dt=1.0/SR; rc=1.0/(2*math.pi*cutoff); a=dt/(rc+dt)
    out=[0.0]*len(buf); out[0]=buf[0]*a
    for i in range(1,len(buf)): out[i]=out[i-1]+a*(buf[i]-out[i-1])
    return out

def tone(buf,ss,dur,freq,wave='saw',vol=1.0,att=0.003,rel=0.05):
    si=int(SR*ss); n=int(SR*dur)
    for i in range(n):
        idx=si+i
        if idx>=len(buf) or freq<=0: continue
        t=idx/SR
        if wave=='saw': v=saw(t,freq)
        elif wave=='tri': v=tri(t,freq)
        elif wave=='sin': v=sin(t,freq)
        elif wave=='sqr': v=sqr(t,freq)
        elif wave=='noise': v=random.random()*2-1
        else: v=0
        buf[idx]+=v*e(i,n,att,rel)*vol

def bass_hit(buf,ss,note,vol=1.0):
    """Thick bass hit with sub + distorted layer"""
    dur=BEAT*0.3
    tone(buf,ss,dur,note,'saw',vol*0.5,0.001,0.08)
    tone(buf,ss,dur,note*0.5,'sin',vol*0.6,0.001,0.08)
    tone(buf,ss,dur*0.3,note*2,'saw',vol*0.15,0.001,0.02)

def kick(ss,vol=1.0):
    tone(kick_buf,ss,0.18,55,'sin',vol*0.8,0.001,0.08)
    tone(kick_buf,ss,0.03,200,'noise',vol*0.3,0.001,0.01)
    # Sub thump
    si=int(SR*ss)
    for i in range(int(SR*0.08)):
        if si+i>=len(kick_buf): break
        t=(si+i)/SR
        f=80-(i/(SR*0.08))*40
        kick_buf[si+i]+=sin(t,f)*e(i,int(SR*0.08),0.001,0.04)*vol*0.6

def snare(ss,vol=1.0):
    tone(snare_buf,ss,0.1,180,'noise',vol*0.5,0.001,0.04)
    tone(snare_buf,ss,0.06,250,'sin',vol*0.3,0.001,0.03)
    # Body
    tone(snare_buf,ss,0.08,150,'tri',vol*0.2,0.001,0.02)

def hat(ss,vol=1.0,dur=0.02):
    tone(hat_buf,ss,dur,0,'noise',vol,0.001,0.005)

# ====== BASS LINE (pumping, sidechain feel) ======
bass_pat = [E1,E1,E1,REST, G1,G1,G1,REST, A1,A1,A1,REST, B1,B1,C2,D2]
bass_pat2= [E1,E1,REST,E1, G1,G1,REST,G1, A1,A1,REST,A1, B1,C2,D2,REST]
for bar in range(bars):
    bt = bar*BEAT*4
    pat = bass_pat2 if bar%8>=4 else bass_pat
    for i,note in enumerate(pat):
        if note>0:
            bass_hit(bass_buf, bt+i*S16, note, 1.0)
# Distort and filter
bass_buf = lp(bass_buf, 500)

# ====== KICK (disabled) ======

# ====== SNARE/CLAP (heavy 2 & 4) ======
for bar in range(bars):
    bt = bar*BEAT*4
    for b in [1,3]:
        v = 1.3 if bar>=16 else 1.0
        snare(bt+b*BEAT, v)
    # Ghost notes on 16th offbeats
    if bar>=8:
        for i in [4,12,20,28]:
            if random.random()<0.3:
                snare(bt+i*S16, 0.3)

# ====== HI-HATS (driving 16th notes) ======
for i in range(int(total_time/S16)):
    t = i*S16
    is_down = i%4==0
    is_off  = i%2==1
    v = 0.22 if is_down else (0.14 if is_off else 0.1)
    # Open hat on offbeats occasionally
    if is_off and random.random()<0.3:
        hat(t, v*1.5, 0.04)
    else:
        hat(t, v)

# ====== PAD (dark atmospheric synth) ======
for bar in range(0,bars,4):
    s = bar*BEAT*4
    dur = BEAT*16
    if bar%16==0:
        freqs=[E2,B2,E3]
    elif bar%16==4:
        freqs=[G2,D3,G3]
    elif bar%16==8:
        freqs=[A2,E3,A3]
    else:
        freqs=[C3,G3,C4]
    for f in freqs:
        tone(pad_buf,s,dur*0.95,f,'saw',0.06,0.8,1.5)
        tone(pad_buf,s,dur*0.95,f*1.002,'saw',0.04,0.8,1.5)  # detune
pad_buf = lp(pad_buf, 800)

# ====== LEAD SYNTH (aggressive, melodic) ======
# Intro build
lead_a = [
    (REST,32),(REST,32),
    # Main riff
    (E4,2),(REST,1),(G4,1),(A4,3),(B4,3), (A4,2),(G4,2),(E4,4),(D4,2),(E4,2),
    (REST,1),(E4,1),(G4,2),(A4,3),(B4,3), (D5,2),(C5,2),(B4,4),(A4,2),(G4,2),
    (REST,1),(E4,1),(Fs4,2),(G4,3),(A4,3), (B4,2),(A4,2),(G4,4),(E4,2),(D4,2),
    (E4,2),(G4,2),(A4,3),(B4,3),(D5,2),(C5,2), (B4,4),(A4,2),(G4,2),
]
lead_b = [
    # Variation - more intense
    (E4,2),(REST,1),(G4,1),(A4,3),(B4,3), (A4,2),(G4,2),(E4,4),(D4,2),(E4,2),
    (E4,2),(G4,2),(A4,3),(B4,3), (D5,2),(C5,2),(B4,2),(A4,2),(G4,2),(E4,2),
    (REST,1),(E4,1),(Fs4,2),(G4,3),(A4,3), (B4,3),(C5,3),(D5,4),(C5,2),(B4,2),
    (A4,2),(B4,2),(C5,3),(D5,3), (E5,4),(D5,2),(C5,2),(B4,2),(A4,2),
]
lead_c = [
    # Climax - fastest notes
    (E5,1),(D5,1),(C5,1),(B4,1),(A4,2),(G4,2), (E4,2),(G4,2),(A4,2),(B4,2),(D5,2),(C5,2),
    (B4,1),(A4,1),(G4,1),(Fs4,1),(E4,2),(D4,2), (E4,4),(REST,2),(G4,2),
    (A4,1),(B4,1),(C5,1),(D5,1),(E5,4),(D5,2), (C5,2),(B4,2),(A4,2),(G4,2),
    (E5,2),(D5,2),(C5,2),(B4,2),(A4,2),(G4,2), (E4,4),(REST,4),
]

full_lead = lead_a + lead_b + lead_a + lead_c
pos16 = 0
for freq,dur in full_lead:
    s = pos16*S16
    d = dur*S16*0.85
    # Main voice - detuned saw
    tone(lead_buf,s,d,freq,'saw',0.35,0.005,0.06)
    tone(lead_buf,s,d,freq*1.007,'saw',0.25,0.005,0.06)  # detune for thickness
    # Octave up sparkle
    if freq>0:
        tone(lead_buf,s,d,freq*2,'saw',0.1,0.005,0.04)
    # Filter sweep on long notes
    if dur>=4 and freq>0:
        si=int(SR*s); ni=int(SR*d)
        for i in range(ni):
            idx=si+i
            if idx>=len(lead_buf): break
            t=idx/SR
            cutoff=2000+(i/ni)*3000  # opening filter
            prog=i/ni
            v=saw(t,freq)*0.15+saw(t,freq*1.007)*0.1
            lead_buf[idx]+=v*e(i,ni,0.01,0.1)*prog
    pos16+=dur
lead_buf = lp(lead_buf, 6000)

# ====== ARPEGGIO (fast, driving, background) ======
arp_notes = [E3,G3,B3,D4, B3,G3,E3,D3, G3,B3,D4,E4, D4,B3,G3,E3]
arp_len = len(arp_notes)
for i in range(int(total_time/(S16*0.5))):
    note = arp_notes[i%arp_len]
    s = i*S16*0.5
    tone(arp_buf,s,S16*0.4,note,'tri',0.1,0.001,0.03)
arp_buf = lp(arp_buf, 2500)

# ====== RISER FX on section transitions ======
for t in [30,60,90]:
    si=int(SR*t); ni=int(SR*2)
    for i in range(ni):
        idx=si+i
        if idx>=len(fx_buf): break
        prog=i/ni
        f=100+prog*2000
        v=saw(idx/SR,f)*0.08*prog
        fx_buf[idx]+=v*e(i,ni,0.3,0.5)

# ====== MIX ======
mixed=[]
fs=int(SR*2)
for i in range(total_samples):
    v=(bass_buf[i]*1.0+
       snare_buf[i]*0.8+
       hat_buf[i]*0.5+
       lead_buf[i]*0.9+
       pad_buf[i]*0.5+
       arp_buf[i]*0.4+
       fx_buf[i]*0.6)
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
