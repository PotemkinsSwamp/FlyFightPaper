"""Print the two board faces, foil insignia and material ramps in one UV layout."""
import numpy as np
import cv2

def award_print(paper,metal,rough,grain):
    """Fit the knight and the bright check into unused corners outside both wing triangles."""
    # Upright knight in a gold frame. X runs aft along the swept panel.
    knight=np.zeros((196,292),np.uint8)
    def path(pts,ink=255):
        cv2.fillPoly(knight,[np.array(pts,np.int32)],ink,cv2.LINE_AA)
    def arc(a,b,c,d):
        t=np.linspace(0,1,22)[:,None]
        return ((1-t)**3*a+3*t*(1-t)**2*b+3*t**2*(1-t)*c+t**3*d).round().astype(int).tolist()
    # Counter the sweep so the horse stands straight when seen side-on.
    path([(103,139)]+arc([103,139],[104,118],[139,100],[134,81])+
         [(124,92),(109,92),(96,105),(85,100),(80,90),(103,60),(111,47),
          (113,26),(128,37),(143,25),(144,39)]+
         arc([144,39],[191,50],[208,84],[204,139]))
    path([(101,144),(203,144),(215,158),(91,158)])
    path([(91,163),(214,163),(217,169),(88,169)])
    # Separate the swept mane and cut the eye, bridle notch and nostril through the foil.
    path(arc([149,49],[179,66],[191,111],[178,139])+[(170,139)]+arc([170,139],[187,102],[173,70],[149,49]),0)
    path([(190,70),(173,68),(199,91),(187,89),(203,108),(199,105),(206,130),(220,116),(211,60)],0)
    path([(110,63),(125,58),(116,69),(109,68)],0)
    cv2.circle(knight,(94,89),3,0,-1,cv2.LINE_AA)
    # Pre-shear the printed silhouette to compensate for the backwards lean.
    knight=cv2.warpAffine(knight,np.float32([[.89,.296,-13],[0,1,0]]),(292,196))
    cv2.rectangle(knight,(9,9),(282,186),255,4,cv2.LINE_AA)
    v,u=np.mgrid[:196,:292]
    shadow=cv2.GaussianBlur(np.roll(knight,(4,2),(0,1)),(9,9),2)/255
    row=np.s_[273:469,28:320]
    gleam=np.exp(-((u+.56*v-195)/24)**2)
    backing=(np.array([2,91,54])+np.array([1,25,17])*((196-v)/196)[...,None])*(1-.69*shadow[...,None])
    foil=np.array([244,163,31])+np.array([9,62,78])*(.28+.72*gleam)[...,None]
    bevel=cv2.Sobel(knight,cv2.CV_32F,0,1)/1020.
    foil+=(bevel*66)[...,None]
    alpha=knight/255
    paper[row]=backing+(foil-backing)*alpha[...,None]+grain[row][...,None]*1.5
    metal[row]=alpha*157
    rough[row]=112-58*alpha


def paint(out,palette,spec):
    rng=np.random.default_rng(153)
    y,x=np.mgrid[:1024,:1024]
    # Coloured card fibres and a broad fold shade survive distance filtering.
    grain=rng.normal(size=x.shape)
    for k,w in [(3,.4),(12,.58),(27,.28)]:
        grain+=w*cv2.resize(rng.normal(size=(1024//k,1024//k)),(1024,1024),interpolation=cv2.INTER_CUBIC)
    grain+=cv2.GaussianBlur(rng.normal(size=x.shape),(15,3),4,.35)*3
    def col(rgb):return np.array(list(bytes.fromhex(rgb)),float)
    def mix(a,b,t):return a+(b-a)*t[...,None]
    rules=spec['underside_print']
    z=3.25+(x-25)/68
    rev=y>=506
    span=(y-np.where(rev,528,21))/69
    grid=(np.floor((span-.24)/rules['field'])+np.floor((14.14-rules['stripe']-z)/rules['field']))%2
    board=mix(col('005132'),col('167443'),grid)
    stripe=(np.floor((span-.2)/rules['pitch'])%2)
    row=mix(col('292426'),col('ffe2ae'),stripe)
    border=14.14-rules['stripe']
    board=np.where((z>border)[...,None],row,board)
    board[np.abs(z-border)<.022]=col('ffc449')
    paint=np.where(rev[...,None],board,col('ffe0a9'))
    ao=1-.27*np.exp(-np.maximum(0,span-.34)*4)
    paint*=ao[...,None]
    paper=np.clip(paint+grain[...,None]*2.65,0,255)
    metal=np.zeros((1024,1024))
    rough=158+grain*6
    # Gold and ebony have separate specular widths. The shadowed edge is warm brown.
    swatch={'ebony':('171519','383436',.12,.37),'shadow':('0e0d11','221d1d',0,.57),
        'gold':('863907','ffb02b',.68,.28),'light':('df7911','ffde71',.52,.23),
        'brass':('60320a','db8217',.51,.38),'green':('00361f','007044',.08,.44),
        'jade':('004426','02955b',.27,.21),'leaf':('00562a','2abe65',.19,.19),
        'glint':('4ec384','c3ffd0',.1,.16),'check':('201d20','302c2c',.03,.49),
        'ivory':('ecd1a7','fff2ce',0,.58),'felt':('00331d','008139',0,.58)}
    for i,name in enumerate(palette):
        a,b,m,r=swatch[name]
        block=np.s_[i*56:(i+1)*56,772:]
        t=np.clip((x[block]-788)/218,0,1)
        tone=mix(col(a),col(b),t)
        if name in ('gold','light','ebony'):
            tone+=np.exp(-((t-.69)/.069)**2)[...,None]*(64 if name!='ebony' else 43)
        if name=='ebony':
            tone+=(np.exp(-((t-.21)/.09)**2)*21)[...,None]
        paper[block]=tone+grain[block][...,None]*(2.6 if name=='check' else 1.3)
        rough[block]=255*r+grain[block]*4
        metal[block]=255*m
    # Stamp spans both sides of the central ridge. Shape and foil are independent of the art PNG.
    block=np.s_[672:,772:]
    paper[block]=mix(col('171519'),col('504b4a'),np.clip(1-abs(x[block]-908)/74,0,1)**2)+grain[block][...,None]*1.2
    paper[block]+=23*np.exp(-((x[block]-885)/11)**2)[...,None]
    rough[block]=98
    metal[block]=29
    mask=np.zeros((1024,1024),np.uint8)
    def P(x,y):return (908+x,861+y)
    teeth=[(-41,-42),(-22,-56),(0,-67),(22,-56),(41,-42)]
    shape=[(-30,27),teeth[0],(-23,0),teeth[1],(-10,-6),teeth[2],(10,-6),teeth[3],(23,0),teeth[4],(30,27)]
    cv2.fillPoly(mask,[np.array([P(*a) for a in shape],np.int32)],255,cv2.LINE_AA)
    for a in teeth:cv2.circle(mask,P(*a),6,255,-1,cv2.LINE_AA)
    for h,r in [(34,34),(48,30),(61,35)]:
        cv2.line(mask,P(-r,h),P(r,h),255,7,cv2.LINE_AA)
    foil=mix(col('eca326'),col('ffe58b'),.5+.5*np.sin((x+.4*y)/18))
    paper=mix(paper,foil,mask/255)
    metal[mask>120]=133;rough[mask>120]=59
    award_print(paper,metal,rough,grain)
    def save(name,arr):
        u=np.clip(arr,0,255).astype('uint8')
        if u.ndim==3:u=u[:,:,::-1]
        assert cv2.imwrite(str(out/(name+'.png')),u)
    save('Board',paper)
    save('Metal',cv2.resize(metal,(512,512),interpolation=cv2.INTER_AREA))
    save('Satin',cv2.resize(rough,(512,512),interpolation=cv2.INTER_AREA))
