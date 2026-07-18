# Combat BGM final attempt - clean triangle waves, proper filtering, no noise
import struct, math, sys

SR = 44100; BPM = 126; BEAT = 60.0/BPM; S8 = BEAT/2; S16 = BEAT/4

# Bb minor
Bb1,Db2,Eb2,F2,Gb2,Ab2 = 58.27,69.30,77.78,87.31,92.50,103.83
Bb2,Db3,Eb3,F3,Gb3,Ab3 = 116.54,138.59,155.56,174.61,185.00,207.65
Bb3,Db4,Eb4,F4,Gb4,Ab4 = 233.08,277.18,311.13,349.23,369.99,415.30
Bb4,C5,Db5,Eb5,F5 = 466.16,523.25,554.37,622.25,698.46
REST=0

bars=64; total_time=bars*4*BEAT; total_samples=int(SR*total_time)
print(f"{total_time:.1f}s, {bars} bars, {BPM} BPM")

kick=[0.0]*total_samples; snr=[0.0]*total_samples
bass=[0.0]*total_samples; lead=[0.0]*total_samples

def tri(t,f): return 2.0*abs(2.0*((t*f)%1.0)-1.0)-1.0
def sin(t,f): return math.sin(2*math.pi*f*t)

def env(i,n,a=0.003,r=0.06):
    at=min(1.0,i/(SR*a)); rs=max(0,n-int(SR*r))
    return at*(1.0 if i<rs else (n-i)/(SR*r))

def tone(buf,ss,dur,freq,wave='tri',vol=1.0):
    si=int(SR*ss); n=int(SR*dur)
    for i in range(n):
        idx=si+i
        if idx>=len(buf) or freq<=0: continue
        t=idx/SR
        v=tri(t,freq) if wave=='tri' else sin(t,freq)
        buf[idx]+=v*env(i,n,0.003,0.06)*vol

def lp(buf,cutoff):
    dt=1.0/SR; rc=1.0/(2*math.pi*cutoff); a=dt/(rc+dt)
    out=[0.0]*len(buf); out[0]=buf[0]*a
    for i in range(1,len(buf)): out[i]=out[i-1]+a*(buf[i]-out[i-1])
    return out

# KICK - very short clean thump
for bar in range(bars):
    for b in[0,1,2,3]:
        s=(bar*4+b)*BEAT
        si=int(SR*s); n=int(SR*0.04)
        for i in range(n):
            idx=si+i
            if idx>=len(kick): break
            f=120-(i/n)*85  # 120Hz -> 35Hz quick drop
            kick[idx]+=sin(idx/SR,f)*env(i,n,0.001,0.02)*0.25

# SNARE - short tone burst
for bar in range(bars):
    for b in[1,3]:
        s=(bar*4+b)*BEAT
        tone(snr,s,0.04,200,'tri',0.2)
        tone(snr,s,0.03,160,'sin',0.15)

# BASS - driving tri wave riff
pat=[(Bb1,4),(Bb1,2),(Bb1,2),(REST,8),(Gb2,4),(Gb2,2),(Gb2,2),(REST,8),
     (Eb2,4),(Eb2,2),(Eb2,2),(REST,8),(F2,4),(F2,2),(Gb2,2),(Ab2,2),(Bb2,2),(REST,4),
     (Bb1,4),(Bb1,2),(Bb2,2),(REST,8),(Gb2,4),(Gb2,2),(Gb2,2),(REST,8),
     (Eb2,4),(Eb2,2),(Eb2,2),(REST,4),(Eb2,4),(F2,4),(F2,4),(F2,4),(F2,2),(REST,2)]
p=0
for _ in range(bars*16//sum(d for _,d in pat)+1):
    for f,d in pat:
        if f>0: tone(bass,p*S16,d*S16*0.85,f,'tri',0.45)
        p+=d
bass=lp(bass,800)

# LEAD - simple hook, tri wave, filtered
hook=[(REST,128),(REST,8),(Bb3,4),(Db4,4),(Eb4,2),(F4,2),(Eb4,4),(Db4,4),(Bb3,2),(REST,2),
      (REST,4),(Gb3,4),(Ab3,4),(Bb3,2),(Db4,2),(Bb3,4),(Ab3,4),(Gb3,2),(REST,2),
      (REST,8),(Bb3,4),(Db4,4),(Eb4,6),(F4,2),(Eb4,4),(Db4,4),
      (Bb3,4),(C5,2),(Db5,2),(Eb5,4),(Db5,2),(Bb4,4),(Ab4,2),(Gb4,2),(F4,4),
      (REST,8),(Bb3,4),(Db4,4),(Eb4,2),(F4,2),(Eb4,4),(Db4,4),(Bb3,2),(REST,2),
      (REST,4),(Gb3,4),(Ab3,4),(Bb3,2),(Db4,2),(Bb3,4),(Ab3,4),(Gb3,2),(REST,2),
      (REST,8),(Bb3,4),(Db4,4),(F4,4),(Eb4,4),(Db4,4),(Bb3,4),(Ab3,4),
      (Gb3,4),(Ab3,4),(Bb3,4),(Db4,4),(Eb4,4),(F4,4),(Gb4,4),(Ab4,4)]
p=0
for _ in range(bars*16//sum(d for _,d in hook)+1):
    for f,d in hook:
        if f>0:
            tone(lead,p*S16,d*S16*0.8,f,'tri',0.3)
            if f<400: tone(lead,p*S16,d*S16*0.8,f*2,'tri',0.1)
        p+=d
lead=lp(lead,3000)

# MIX
mixed=[]
for i in range(total_samples):
    v=kick[i]*0.5+snr[i]*0.4+bass[i]*1.0+lead[i]*0.8
    if i>total_samples-int(SR*4): v*=(total_samples-i)/(SR*4)
    v=max(-0.9,min(0.9,v))
    mixed.append(int(v*32767))

path=sys.argv[1] if len(sys.argv)>1 else 'd:/GodotStudy/game-001/assets/sound_effect/street_bgm_combat.wav'
with open(path,'wb') as f:
    n=len(mixed)
    f.write(b'RIFF'); f.write(struct.pack('<I',36+n*2)); f.write(b'WAVE')
    f.write(b'fmt '); f.write(struct.pack('<IHHIIHH',16,1,1,SR,SR*2,2,16))
    f.write(b'data'); f.write(struct.pack('<I',n*2))
    for s in mixed: f.write(struct.pack('<h',max(-32768,min(32767,s))))
print(f"Created {path}: {n} samples, {n/SR:.1f}s")
