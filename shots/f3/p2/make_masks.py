# builds p2 masks from the GrabCut seed mask masks/fig0.png (see engine/mask.py call in the report)
import cv2, numpy as np
b=cv2.imread('ref/gen/f3b.png'); H,W=b.shape[:2]
fig=cv2.imread('shots/f3/p2/masks/fig0.png',0)>127
yy,xx=np.mgrid[0:H,0:W]
# sky that GrabCut kept round the cloth: flood it away from seeds (ink outlines stop the flood)
sm=cv2.GaussianBlur(b,(0,0),1.0)
skyfl=np.zeros((H+2,W+2),np.uint8)
for s in [(670,850),(1160,850),(640,700),(1195,800),(700,150),(1300,400),(1130,760),(690,790)]:
    cv2.floodFill(sm,skyfl,s,0,(5,5,5),(5,5,5),flags=4|cv2.FLOODFILL_MASK_ONLY|(255<<8))
sky=skyfl[1:-1,1:-1]>0
sky=cv2.dilate(sky.astype(np.uint8),np.ones((3,3),np.uint8))>0
print('sky removed inside fig',(sky&fig).sum())
fig&=~sky
C=(965.5,155.0)
r=np.hypot(xx-C[0],yy-C[1])
bright=(b[:,:,1]>70)
n,lab=cv2.connectedComponents((bright&(r<126)).astype(np.uint8))
wheel=lab==lab[155,965]
wheel=cv2.dilate(wheel.astype(np.uint8),cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(7,7)))>0
wheel&=(r<127)
brd=cv2.dilate(bright.astype(np.uint8),np.ones((5,5),np.uint8))>0
body=fig.copy()
top=(yy<300)&(r<200)
body[top]=(fig&brd)[top]
body&=~wheel
body=cv2.morphologyEx(body.astype(np.uint8),cv2.MORPH_OPEN,np.ones((3,3),np.uint8))>0
n,lab,st,_=cv2.connectedComponentsWithStats(body.astype(np.uint8))
keep=np.zeros_like(body)
for i in range(1,n):
    if st[i,cv2.CC_STAT_AREA]>400: keep|=lab==i
body=keep
x_line=708+(yy-360)*(-24/128.0)
arm=body&(xx<x_line)&~((xx>650)&(yy>270)&(yy<350))&(yy<520)
n,lab,st,_=cv2.connectedComponentsWithStats(arm.astype(np.uint8))
arm=lab==1+np.argmax(st[1:,cv2.CC_STAT_AREA])
body&=~arm
for nm,m in [('wheel',wheel),('mahoraga',body),('arm',arm)]:
    cv2.imwrite(f'shots/f3/p2/masks/{nm}.png',m.astype(np.uint8)*255)
ov=b.copy()//3
ov[body]=b[body]; ov[arm]=(b[arm]*0.6+np.array([200,80,0])*0.4); ov[wheel]=(b[wheel]*0.6+np.array([0,200,0])*0.4)
cv2.imwrite('shots/f3/scratch/ov2.jpg',ov)
# ink layer: the figure's black line work as its own mask (the tracer's polygon simplification drops thin lines)
fg=cv2.dilate((body|arm).astype(np.uint8),np.ones((5,5),np.uint8))>0
bf=b.astype(int)
ink=(bf.max(2)<140)&((bf[:,:,2]-bf[:,:,1])<30)&fg&~wheel
cv2.imwrite('shots/f3/p2/masks/ink.png',ink.astype(np.uint8)*255)
print('ink px',ink.sum())
