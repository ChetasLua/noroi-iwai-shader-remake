import cv2, numpy as np
im=cv2.imread('ref/gen/e4.png')
lab=cv2.cvtColor(im,cv2.COLOR_BGR2LAB).astype(int)
dark=((lab[...,0]<52)&(lab[...,2]-128>-9))
for n in ['left','mid','right']:
    m=cv2.imread(f'shots/e4/masks/{n}.png',0)
    inv=((m>0)&~dark).astype(np.uint8)
    inv=cv2.morphologyEx(inv,cv2.MORPH_OPEN,np.ones((3,3),np.uint8))
    k,lbl,st,_=cv2.connectedComponentsWithStats(inv)
    for i in range(1,k):
        if st[i,4]>120:
            m[lbl==i]=0; print(n,'hole',st[i])
    cv2.imwrite(f'shots/e4/masks/{n}.png',m)
