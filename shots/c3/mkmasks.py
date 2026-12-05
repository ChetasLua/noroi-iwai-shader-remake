import cv2, numpy as np
R='ref/gen/'; O='shots/c3/'
E=lambda k: cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(k,k))
def largest(m):
    n,lab,st,_=cv2.connectedComponentsWithStats(m)
    return (lab==1+np.argmax(st[1:,cv2.CC_STAT_AREA])).astype(np.uint8) if n>1 else m
def fill(m):
    return cv2.drawContours(np.zeros_like(m),cv2.findContours(m,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE)[0],-1,1,-1)
def save(img,m,path):
    cv2.imwrite(path,m*255); ov=img.copy(); ov[m==0]=(ov[m==0]*0.25).astype(np.uint8)
    cv2.imwrite(path.replace('.png','_overlay.jpg'),cv2.resize(ov,(960,540)))
    print(path,'%.1f%%'%(100*m.mean()))
# ---- p1
img=cv2.imread(R+'c3a.png'); hsv=cv2.cvtColor(img,cv2.COLOR_BGR2HSV); H,S,V=[hsv[...,i].astype(int) for i in range(3)]
b,g,r=[img[...,i].astype(int) for i in range(3)]
print('bg',img[100,300],'shadow',img[500,1200],'sleeve',img[900,60],'skin',img[700,600],'cuff',img[800,140])
colored=((S>70)&(V>50))|((r-b>25))|((V>200))            # skin, navy, gold, white cuff
colored=colored.astype(np.uint8); colored[:, 1000:]=0
colored=cv2.morphologyEx(colored,cv2.MORPH_OPEN,E(5))
colored=cv2.morphologyEx(colored,cv2.MORPH_CLOSE,E(15))
hands=fill(largest(colored)); hands=cv2.dilate(hands,E(5))    # take the ink outline with it
save(img,hands,O+'p1/masks/hands.png')
dark=((V<70)&(S<90)).astype(np.uint8); dark[hands>0]=0
dark=cv2.morphologyEx(dark,cv2.MORPH_OPEN,E(5)); dark=largest(dark)
poly=np.array([[640,575],[980,575],[980,1080],[395,1080]],np.int32)
under=np.zeros_like(dark); cv2.fillPoly(under,[poly],1)
wolf=dark|(under&cv2.dilate(hands,E(9)))
wolf=cv2.morphologyEx(wolf,cv2.MORPH_CLOSE,E(9)); wolf=cv2.dilate(largest(wolf),E(5))
save(img,wolf,O+'p1/masks/wolf.png')
def hsvof(img):
    hsv=cv2.cvtColor(img,cv2.COLOR_BGR2HSV); return [hsv[...,i].astype(int) for i in range(3)]
# ---- p2: grabcut mask minus the teal glow
img=cv2.imread(R+'c3b.png'); H,S,V=hsvof(img)
m=(cv2.imread(O+'p2/masks/hand.png',0)>127).astype(np.uint8)
m[(H>75)&(H<112)&(S>110)]=0
m=cv2.morphologyEx(m,cv2.MORPH_OPEN,E(5)); m=fill(largest(m)); m=cv2.dilate(m,E(3))
save(img,m,O+'p2/masks/hand.png')
# ---- p3: minus lightning
img=cv2.imread(R+'c3c.png'); H,S,V=hsvof(img)
m=(cv2.imread(O+'p3/masks/fist.png',0)>127).astype(np.uint8)
m[(H>85)&(H<112)&(S>90)&(V>150)]=0
m=cv2.morphologyEx(m,cv2.MORPH_OPEN,E(7)); m=fill(largest(m))
save(img,m,O+'p3/masks/fist.png')
# ---- p4: colour
img=cv2.imread(R+'c3d.png'); H,S,V=hsvof(img); b,g,r=[img[...,i].astype(int) for i in range(3)]
m=(((r>b-8)&~((S<40)&(V>225)))|(V<120)).astype(np.uint8)
lo=(V<185).astype(np.uint8); lo[:780]=0; m|=lo
m[:, :650]=0; m[:,1250:]=0
m=cv2.morphologyEx(m,cv2.MORPH_OPEN,E(7)); m=cv2.morphologyEx(m,cv2.MORPH_CLOSE,E(41)); m=fill(largest(m)); m=cv2.dilate(m,E(9))
save(img,m,O+'p4/masks/hand.png')
