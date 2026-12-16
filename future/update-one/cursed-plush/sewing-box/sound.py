"""Render three original fabric-toy sound studies and a gap-separated listening strip."""
from pathlib import Path
import numpy as np
from scipy.signal import butter,sosfilt
from scipy.io import wavfile
here=Path(__file__).resolve().parent
rng=np.random.default_rng(1216)
rate=44100
def t(n):return np.arange(int(n*rate))/rate
def wave(hz):return np.sin(np.cumsum(hz)*np.pi*2/rate)
def env(x,attack,decay):
    return (1-np.exp(-x/attack))*np.exp(-x/decay)*np.clip((x[-1]-x)/.014,0,1)
def noise(x,lo,hi):
    a=sosfilt(butter(2,[lo,hi],btype='bandpass',fs=rate,output='sos'),rng.normal(size=len(x)))
    return a/np.std(a)
def lay(m,at,s):
    i=int(rate*at)
    m[i:i+len(s)]+=s[:len(m)-i]
def tap(m,at,note,level):
    x=t(.12)
    lay(m,at,level*((wave(note*(1+.30*np.exp(-x/.006)))+.38*wave(note*2.16+0*x))*env(x,.0007,.025)+.31*noise(x,600,4700)*env(x,.0003,.009)))
def zipper():
    m=t(.335)*0
    x=t(.108)
    lay(m,0,.15*noise(x,890,4500)*env(x,.014,.058))
    for j in range(8):
        tap(m,.002+.004*j**1.47,590+j*125,.12+.017*j)
    tap(m,.097,390,.56)
    tap(m,.106,207,.94)
    tap(m,.122,1430,.29)
    tap(m,.156,737,.13)
    return m
def squeeze():
    m=t(.41)*0
    x=t(.29)
    breath=noise(x,550,3600)
    a=.4*np.sin(np.pi*np.linspace(0,1,len(x)))**2
    lay(m,0,a*breath*.58)
    freq=370+540*np.exp(-((x-.112)/.041)**2)+12*np.sin(127*x)
    lay(m,0,(wave(freq)+.21*wave(freq*2))*np.exp(-((x-.117)/.053)**2)*.53)
    x=t(.19)
    lay(m,.156,env(x,.001,.036)*(wave(163+581*np.exp(-x/.012))+.27*noise(x,240,2050)))
    return m
def vanish():
    m=t(.626)*0
    x=t(.37)
    lay(m,0,.22*noise(x,600,3500)*np.exp(-((x-.117)/.052)**2))
    tap(m,.059,565,.37)
    tap(m,.073,1035,.26)
    for j in range(3):
        x=t(.115)
        lay(m,.095+j*.069,.19*np.sin(np.pi*x/.115)**2*noise(x,230,1240))
    x=t(.456)
    f=972-414*np.exp(-x/.053)+27*np.sin(77*x)
    lay(m,.127,(wave(f)+.26*wave(1.50*f)+.12*wave(2.003*f))*env(x,.024,.109))
    lay(m,.216,.26*wave(f*1.5)*env(x,.008,.072))
    return m
def emit(name,s):
    s=np.int16(np.rint(s*32767))
    wavfile.write(here/(name+'.wav'),rate,s)
    assert abs(s.astype(float)).max()<29000 and abs(s[-1])<32
clips=[]
for name,fn in [('zipper-chomp',zipper),('hiccup',squeeze),('vanish',vanish)]:
    sig=fn()
    sig=sosfilt(butter(2,95,btype='highpass',fs=rate,output='sos'),sig)
    sig=np.tanh(sig*.14/np.sqrt(np.mean(sig**2)))*.79
    sig[:50]*=np.linspace(0,1,50)
    sig[-300:]*=np.linspace(1,0,300)
    emit(name,sig)
    clips.extend([sig,t(.47)*0])
emit('listen',np.concatenate(clips[:-1]))
