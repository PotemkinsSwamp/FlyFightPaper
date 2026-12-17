"""Original Plush weapon sounds. Render mono game samples and a spaced demo at firing cadence."""
from pathlib import Path
import json
import numpy as np
from scipy.io import wavfile
from scipy.signal import butter,sosfilt

out=Path(__file__).resolve().parent
rate=44100
rng=np.random.default_rng(466)
def clock(seconds):
    return np.arange(round(seconds*rate))/rate
def tone(f):
    return np.sin(np.cumsum(f)*(2*np.pi/rate))
def ring(t,hz,attack,decay,bend=0):
    env=(1-np.exp(-t/attack))*np.exp(-t/decay)
    return tone(hz+bend*np.exp(-t/.019))*env
def hiss(t,l,h):
    s=sosfilt(butter(2,[l,h],btype="bandpass",fs=rate,output='sos'),rng.normal(size=len(t)))
    return s/max(s.std(),.001)
def tap(t,pitch,amount=1):
    return amount*(ring(t,pitch,.0007,.015,pitch*.49)+.6*ring(t,pitch*2.71,.0004,.009)+
                   .28*hiss(t,1070,6700)*np.exp(-t/.006))
def swipe(t,speed):
    return (.76*hiss(t,490,2250)+.36*hiss(t,1730,6800))*(1-np.exp(-t/.002))*np.exp(-t/speed)
def spirit(t,f,life,rise=-.29):
    # An airy, slightly detuned vowel that falls away behind the transient.
    bend=f*(1+rise*(1-np.exp(-t/(life*.8)))+.012*np.sin(39*t))
    env=(1-np.exp(-t/(.003+life*.08)))*np.exp(-t/(life*1.14))
    partials=tone(bend)+.34*tone(2.01*bend)+.29*tone(1.498*bend)+.24*tone(.991*bend)
    return env*(partials*(.63+.13*hiss(t,80,450))+.43*hiss(t,740,1530)+.19*hiss(t,1600,3150))
def layer(m,delay,part):
    i=round(delay*rate)
    n=min(len(m)-i,len(part))
    if n>0:m[i:i+n]+=part[:n]
def zipteeth(m,duration,count):
    for i in range(count):
        u=i/count
        layer(m,.003+duration*(u**.8),tap(clock(.045),920-440*u,.23+.11*rng.random()))
def snap(t,f):
    return ring(t,f,.0009,.049,f*2.6)+.46*swipe(t,.026)
def design(name,len_s):
    t=clock(len_s)
    if name=='pellet':
        m=.81*tap(t,1160)+.94*snap(t,388)+.56*spirit(t,855,.043)
    elif name=='popper':
        m=1.28*snap(t,154)+.61*swipe(t,.053)+.64*spirit(t,590,.105,-.56)
        zipteeth(m,.054,6)
        layer(m,.038,ring(t,1204,.005,.08))
    elif name=='staple':
        m=tap(t,1140)+.60*snap(t,279)+.55*spirit(t,681,.051)
        layer(m,.017,tap(t,1833,.88))
    elif name=='thumbtack':
        m=.93*tap(t,785)+.8*ring(t,1832,.0009,.055)+.48*ring(t,2870,.002,.046)
        m+=.92*snap(t,233)+.57*spirit(t,825,.072,.32)
    elif name=='spitball':
        m=.32*swipe(t,.03)+1.18*ring(t,236,.001,.049,632)+.69*spirit(t,620,.062,-.54)
        layer(m,.036,ring(t,764,.003,.035,-465))
    elif name=='rubber':
        m=.6*tap(t,1210)+ring(t,320,.001,.024,403)+.42*spirit(t,733,.028,-.52)
    elif name=='paperclip':
        m=.77*swipe(t,.038)+.86*ring(t,1975,.001,.092,440)+.38*ring(t,3256,.001,.061)
        m+=.72*spirit(t,1031,.118,-.74)+.94*snap(t,177)
        layer(m,.026,tap(t,2360,.76))
    elif name=='crayon':
        m=1.3*ring(t,91,.002,.111,341)+.74*snap(t,157)+.43*swipe(t,.08)
        m+=.69*spirit(t,365,.152,-.5)+.24*hiss(t,78,410)*np.exp(-t/.082)
        layer(m,.044,tap(t,331,.67))
    elif name=='eraser':
        m=.89*snap(t,132)+.55*swipe(t,.066)+.59*spirit(t,258,.194,.94)
        zipteeth(m,.129,15)
        layer(m,.064,.44*spirit(t,381,.16,.78))
    elif name=='pencil':
        m=1.51*ring(t,84,.002,.15,415)+.83*snap(t,170)+.72*swipe(t,.071)
        m+=.52*spirit(t,554,.166,-.58)
        layer(m,.058,.61*spirit(t,331,.188,-.58)+.39*swipe(t,.129))
        zipteeth(m,.08,8)
    elif name=='flight':
        m=.64*spirit(t,743,.12,-.47)+.94*swipe(t,.102)
    elif name=='wake':
        m=.14*hiss(t,270,1450)*np.exp(-((t-.1)/.085)**2)
        zipteeth(m,.15,13)
        for at,pitch in [(.095,86),(.294,77)]:
            layer(m,at,1.34*ring(t,pitch,.003,.094,193)+.21*swipe(t,.04))
        for at,pitch in [(.09,247),(.17,370),(.23,494),(.31,740)]:
            layer(m,at,.24*spirit(t,pitch,.29,-.11)+.22*ring(t,pitch*2,.014,.29))
    else:raise KeyError(name)
    # Cloth snap followed by a short reversed breath and the ring of a toy spring.
    if name not in ("flight","wake"):
        light=name in ("pellet","rubber","staple")
        rise=min(len_s*.12,.041)
        m=.78*m+.35*swipe(t,2*rise)+.27*hiss(t,260,1010)*np.exp(-t/(rise*1.4))
        m+=.51*hiss(t,950,2400)*np.exp(-((t-.81*rise)/(.59*rise))**2)
        if not light:
            layer(m,.018,.19*ring(t,1377,.002,.052)+.23*ring(t,890,.003,.063))
            layer(m,rise,.18*spirit(t,460,len_s*.29,.26))
        # Quiet scattered reflections, capped to keep rapid sequences clear.
        dry=m.copy()
        for delay in [.028,.044,.067,.094,.116,.153,.19,.224]:
            layer(m,delay,dry*.155*np.exp(-delay/(.065 if light else .13)))
    m=sosfilt(butter(2,64,btype='highpass',fs=rate,output='sos'),m)
    m*=np.minimum(1,np.maximum(0,(len_s-t)/min(.04,len_s*.23)))**2
    m*=np.clip(t/.0008,0,1)
    peak=np.percentile(np.abs(m),99.5)
    return .88*np.tanh(m*(1.25/peak))

if __name__=='__main__':
    durations=dict(pellet=.17,popper=.43,staple=.19,thumbtack=.33,spitball=.29,rubber=.124,
                   paperclip=.52,crayon=.61,eraser=.78,pencil=.86,flight=.42,wake=1.55)
    guns=json.loads((out.parents[3]/'config/catalog.json').read_text())['weapons']
    assert {w['id'] for w in guns}==set(durations)-{'flight','wake'}
    def save(name,m):
        assert abs(m).max()<.89 and abs(m[-1])<1.e-4
        wavfile.write(out/(name+'.wav'),rate,np.int16(np.rint(m*32767)))
    clips={}
    for name,seconds in durations.items():
        clips[name]=design(name,seconds)
        save(name,clips[name])
    demo=[]
    for w in guns:
        name=w['id']
        gap=w.get('burst_spacing',w.get('shot_interval'))
        count=w.get('burst_count',max(1,round(.44/gap)))
        shot=clips[name]
        audio=clock((count-1)*gap+durations[name]+.38)*0
        for i in range(count):layer(audio,i*gap,shot)
        print(f'{sum(len(s) for s in demo)/rate:.2f}',name)
        demo.append(audio*.8/max(1,abs(audio).max()))
    save('listen',np.concatenate(demo+[clips['wake']]))
