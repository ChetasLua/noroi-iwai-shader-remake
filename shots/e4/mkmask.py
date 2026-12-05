import cv2, numpy as np
im=cv2.imread('ref/gen/e4.png')
for p in [(600,400),(940,500),(1300,400),(500,1000),(900,1000),(1400,1000),(100,100),(200,1000),(960,150),(750,500),(1700,900)]:
    print(p, im[p[1],p[0]])
lab=cv2.cvtColor(im,cv2.COLOR_BGR2LAB).astype(int)
L=lab[...,0]; b=lab[...,2]-128; a=lab[...,1]-128
print('L pct',np.percentile(L,[1,5,10,20,50]))
m=((L<52)&(b>-9)).astype(np.uint8)*255
m=cv2.morphologyEx(m,cv2.MORPH_OPEN,np.ones((5,5),np.uint8))
m=cv2.morphologyEx(m,cv2.MORPH_CLOSE,np.ones((5,5),np.uint8))
n,lbl,st,cen=cv2.connectedComponentsWithStats(m)
idx=np.argsort(-st[1:,4])[:6]+1
for i in idx: print(i,st[i],cen[i])
big=sorted(idx[:3],key=lambda i:cen[i][0])
ov=im.copy()
for name,i,col in zip(['left','mid','right'],big,[(0,0,255),(0,255,0),(255,0,0)]):
    mm=(lbl==i).astype(np.uint8)*255
    # fill holes
    ff=mm.copy(); cv2.floodFill(ff,None,(0,0),255); mm=mm|cv2.bitwise_not(ff)
    cv2.imwrite(f'shots/e4/masks/{name}.png',mm)
    cs,_=cv2.findContours(mm,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE)
    cv2.drawContours(ov,cs,-1,col,2)
cv2.imwrite('shots/e4/masks/_overlay.jpg',ov)
