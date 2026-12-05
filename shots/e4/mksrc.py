import cv2, numpy as np
im=cv2.imread('ref/gen/e4.png').astype(np.float32)
H,W=im.shape[:2]
ms=[cv2.imread(f'shots/e4/masks/{n}.png',0)>0 for n in ['left','mid','right']]
union=ms[0]|ms[1]|ms[2]
hole=cv2.dilate(union.astype(np.uint8),np.ones((9,9),np.uint8))>0
lab=cv2.cvtColor(im.astype(np.uint8),cv2.COLOR_BGR2LAB)
white=cv2.dilate(((lab[...,0]>150)&(lab[...,2]<132)).astype(np.uint8),np.ones((91,91),np.uint8))>0
w=(~hole).astype(np.float32)
num=cv2.GaussianBlur(im*w[...,None],(0,0),16); den=cv2.GaussianBlur(w,(0,0),16)
low=num/np.maximum(den[...,None],1e-4)
sm=cv2.resize(low,(W//8,H//8),interpolation=cv2.INTER_AREA)
hm=cv2.resize(cv2.dilate(hole.astype(np.uint8),np.ones((25,25),np.uint8)),(W//8,H//8),interpolation=cv2.INTER_NEAREST)
smf=cv2.inpaint(np.clip(sm,0,255).astype(np.uint8),hm*255,6,cv2.INPAINT_TELEA).astype(np.float32)
smf=cv2.GaussianBlur(smf,(0,0),2.5)
fill=cv2.resize(smf,(W,H),interpolation=cv2.INTER_CUBIC)
a=cv2.GaussianBlur(cv2.dilate(hole.astype(np.uint8),np.ones((25,25),np.uint8)).astype(np.float32),(0,0),6)[...,None]
lowf=low*(1-a)+fill*a
ratio=im/np.maximum(low,1.0)
src_ok=(~cv2.dilate(hole.astype(np.uint8),np.ones((5,5),np.uint8)).astype(bool))&~white
out=im.copy(); filled=~hole
ys,xs=np.mgrid[0:H,0:W]
offs=[(-150,0),(150,0),(-120,-40),(120,40),(0,-180),(0,180),(-200,-150),(200,150),(200,-150),(-200,150),(-300,0),(300,0),(0,-320),(0,320),(-330,200),(330,200),(-330,-200),(330,-200),(-450,100),(450,100),(-450,-150),(450,-150),(-600,0),(600,0),(0,-500),(0,500),(-700,200),(700,200)]
lit=lowf[...,2]-lowf[...,0]
print('lit pct',np.percentile(lit[~hole],[5,25,50,75,95]),np.percentile(lit[hole],[5,25,50,75,95]))
cls=np.digitize(lit,[12,45])
for dx,dy in offs:
    sx=np.clip(xs+dx,0,W-1); sy=np.clip(ys+dy,0,H-1)
    inb=(xs+dx>=0)&(xs+dx<W)&(ys+dy>=0)&(ys+dy<H)
    ok=inb&src_ok[sy,sx]&~filled&(cls[sy,sx]==cls)
    out[ok]=lowf[ok]*ratio[sy[ok],sx[ok]]
    filled|=ok
print('unfilled',int((~filled).sum()))
out[~filled]=lowf[~filled]
out=np.clip(out,0,255)
cv2.imwrite('shots/e4/src.png',out.astype(np.uint8))
cv2.imwrite('shots/e4/_src_prev.jpg',cv2.resize(out,(1280,720)).astype(np.uint8))
# cracks: thicken by a pixel so the tracer's denoise keeps them as lines
o8=out.astype(np.uint8)
Lc=cv2.cvtColor(o8,cv2.COLOR_BGR2LAB)[...,0]
bh=cv2.morphologyEx(Lc,cv2.MORPH_BLACKHAT,cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(9,9)))
cm=cv2.dilate((bh>22).astype(np.uint8),cv2.getStructuringElement(cv2.MORPH_CROSS,(3,3)))>0
er=cv2.erode(o8,cv2.getStructuringElement(cv2.MORPH_CROSS,(3,3)))
o8[cm]=er[cm]
print('crack px',int(cm.sum()))
cv2.imwrite('shots/e4/src.png',o8)
