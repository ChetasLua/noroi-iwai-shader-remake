# extra masks for the rigged rebuild (run from the project root, after mkmasks.py's masks exist)
import cv2, numpy as np, sys
R='ref/gen/'; O='shots/c3/'
E=lambda k: cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(k,k))
def largest(m):
    n,lab,st,_=cv2.connectedComponentsWithStats(m)
    return (lab==1+np.argmax(st[1:,cv2.CC_STAT_AREA])).astype(np.uint8) if n>1 else m
def fill(m):
    return cv2.drawContours(np.zeros_like(m),cv2.findContours(m,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE)[0],-1,1,-1)
def hsvof(img):
    hsv=cv2.cvtColor(img,cv2.COLOR_BGR2HSV); return [hsv[...,i].astype(int) for i in range(3)]
tiles=[]
def save(img,m,path):
    cv2.imwrite(path,m*255); ov=img.copy(); ov[m==0]=(ov[m==0]*0.25+np.array([60,0,60])).astype(np.uint8)
    tiles.append(cv2.resize(ov,(960,540))); print(path,'%.1f%%'%(100*m.mean()))
# p2: figure = everything that is not the teal wall or its glow
img=cv2.imread(R+'c3b.png'); H,S,V=hsvof(img)
for pt in [(1800,600),(100,300),(1500,150),(900,700),(700,950),(1250,60),(1560,330)]: print(pt,H[pt[1],pt[0]],S[pt[1],pt[0]],V[pt[1],pt[0]])
fist=(cv2.imread(O+'p2/masks/hand.png',0)>127).astype(np.uint8)
teal=((H>=80)&(H<=104)&(S>120)).astype(np.uint8)
fig=1-teal; fig=cv2.morphologyEx(fig,cv2.MORPH_OPEN,E(7)); fig=fill(largest(fig))
poly=np.array([[215,560],[240,470],[420,425],[560,440],[660,500],[665,600],[590,640],[500,600],[480,700],[480,860],[420,1010],[300,1080],[120,1080],[150,900],[215,700],[330,585]],np.int32)
ham=np.zeros_like(fig); cv2.fillPoly(ham,[poly],1); ham&=fig
save(img,ham,O+'p2/masks/hammer.png')
body=fig.copy(); body[fist>0]=0; body[ham>0]=0
save(img,body,O+'p2/masks/body.png')
save(img,fist,O+'p2/masks/hand.png')
# p3: the painted lightning, so the background is filled under it and the shader strikes its own
img=cv2.imread(R+'c3c.png'); H,S,V=hsvof(img)
fi=(cv2.imread(O+'p3/masks/fist.png',0)>127).astype(np.uint8)
au=((H>85)&(H<112)&(S>70)&(V>140)).astype(np.uint8); au=cv2.dilate(au,E(21)); au[fi>0]=0
save(img,au,O+'p3/masks/aura.png'); save(img,fi,O+'p3/masks/fist.png')
img=cv2.imread(R+'c3d.png'); save(img,(cv2.imread(O+'p4/masks/hand.png',0)>127).astype(np.uint8),O+'p4/masks/hand.png')
img=cv2.imread(R+'c3a.png'); save(img,(cv2.imread(O+'p1/masks/hands.png',0)>127).astype(np.uint8),O+'p1/masks/hands.png')
t=tiles+[np.zeros_like(tiles[0])]*(8-len(tiles))
cv2.imwrite(sys.argv[1],cv2.resize(np.vstack([np.hstack(t[:4]),np.hstack(t[4:8])]),(2560,720)))
# p2: the three nails as their own layer (steel grey inside a tapered capsule along each nail)
img=cv2.imread(R+'c3b.png'); H,S,V=hsvof(img)
cap=np.zeros(img.shape[:2],np.uint8)
for (hx,hy),(tx,ty) in [((1100,195),(1262,545)),((1387,92),(1375,712)),((1675,190),(1490,520))]:
    for i in range(41):
        k=i/40.0; x=hx+(tx-hx)*k; y=hy+(ty-hy)*k; r=75 if k<0.12 else int(34-22*k)
        cv2.circle(cap,(int(hx+(tx-hx)*(k*1.04-0.04)),int(hy+(ty-hy)*(k*1.04-0.04))),r,1,-1)
steel=((S<125)&(V<175)&(H>95)&(H<135))|(V<70)
nm=(cap>0)&steel&(fist>0); nm=nm.astype(np.uint8)
nm=cv2.morphologyEx(nm,cv2.MORPH_OPEN,E(5)); nm=cv2.morphologyEx(nm,cv2.MORPH_CLOSE,E(9))
n,lab,st,_=cv2.connectedComponentsWithStats(nm); keep=np.zeros_like(nm)
for i in range(1,n):
    if st[i,cv2.CC_STAT_AREA]>3000: keep[lab==i]=1
nm=cv2.dilate(fill(keep),E(3))
cv2.imwrite(O+'p2/masks/nails.png',nm*255); f2=fist.copy(); f2[nm>0]=0; f2=largest(cv2.morphologyEx(f2,cv2.MORPH_OPEN,E(9)))|(fist&cv2.dilate(nm,E(13))&(1-nm)); f2=largest(f2); cv2.imwrite(O+'p2/masks/fist.png',f2*255)
core=fill(cv2.morphologyEx(f2,cv2.MORPH_CLOSE,E(71))); cv2.imwrite(O+'p2/masks/core.png',core*255); print('core %.3f fist %.3f'%(core.mean(),f2.mean()))
ov=img.copy(); ov[nm==0]=(ov[nm==0]*0.35+np.array([70,0,70])).astype(np.uint8)
cv2.imwrite(sys.argv[1].replace('.jpg','_n.jpg'),ov[40:760,1000:1780])
for pt in [(1130,330),(1380,300),(1300,400),(1250,620),(1500,330)]: print('p2',pt,H[pt[1],pt[0]],S[pt[1],pt[0]],V[pt[1],pt[0]],img[pt[1],pt[0]][::-1])
img=cv2.imread(R+'c3c.png')
for pt in [(900,270),(830,780),(700,740),(880,480),(1000,600),(600,1000),(1500,800),(300,800)]: print('p3',pt,img[pt[1],pt[0]][::-1])
img=cv2.imread(R+'c3d.png')
for pt in [(880,500),(1000,700),(900,1000),(820,950)]: print('p4',pt,img[pt[1],pt[0]][::-1])
