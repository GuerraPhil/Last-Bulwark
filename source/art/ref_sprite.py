# 用法: python3 ref_sprite.py 参考图.png 输出.json
# 把参考像素图（纯色背景）转成游戏内精灵数据：每个美术像素=2 个画布像素，40 色调色板
from PIL import Image;import numpy as np,json,sys
src=Image.open(sys.argv[1]).convert('RGB')
W,H=src.size
tw,th=round(W*2/10.12),round(H*2/10.40)
im=np.array(src.resize((tw,th),Image.BOX)).astype(float)
bg=np.array([158,190,197.])
d=np.abs(im-bg).sum(2)
mask=d>24
# remove tiny islands
ys,xs=np.where(mask);y0,y1,x0,x1=ys.min(),ys.max(),xs.min(),xs.max()
im=im[y0:y1+1,x0:x1+1];mask=mask[y0:y1+1,x0:x1+1];h,w=mask.shape
# 去除与背景混合的边缘色（避免浅色描边光晕）
OL=np.array([38,28,40.])
for it in range(2):
  edge=mask&~(np.roll(mask,1,0)&np.roll(mask,-1,0)&np.roll(mask,1,1)&np.roll(mask,-1,1))
  v=OL-bg;t=((im-bg)*v).sum(2)/(v*v).sum();proj=bg+t[...,None]*v;off=np.sqrt(((im-proj)**2).sum(2))
  blend=edge&(off<38)
  mask[blend&(t<0.45)]=False
  im[blend&(t>=0.45)]=OL
pts=im[mask];k=40
rng=np.random.default_rng(3);C=pts[rng.choice(len(pts),k,replace=False)]
for it in range(60):
  dd=((pts[:,None]-C[None])**2).sum(2);lab=dd.argmin(1)
  for j in range(k):
    if (lab==j).any():C[j]=pts[lab==j].mean(0)
dd=((im[:,:,None]-C[None,None])**2).sum(3);lab=dd.argmin(2)
used=sorted(set(lab[mask].tolist()));remap={u:i for i,u in enumerate(used)}
AL='ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'
rows=[]
for y in range(h):
  rows.append(''.join(AL[remap[lab[y,x]]] if mask[y,x] else '.' for x in range(w)))
pal=['#%02x%02x%02x'%tuple(int(round(v)) for v in C[u]) for u in used]
# legs: bottom 16% rows; feet center
cols=np.where(mask[-3:].any(0))[0];fx=int((cols.min()+cols.max())/2)
legY=int(h*0.84)
lc=np.where(mask[legY:].any(0))[0];mid=int((lc.min()+lc.max())/2)
json.dump({'w':w,'h':h,'pal':pal,'d':rows,'fx':fx,'legY':legY,'mid':mid},open(sys.argv[2],'w'))
print(w,h,len(pal),fx,legY,mid)
out=np.zeros((h,w,4),np.uint8);out[...,:3]=np.round(C[lab]);out[...,3]=mask*255
Image.fromarray(out,'RGBA').resize((w*5,h*5),Image.NEAREST).save(sys.argv[2]+'.preview.png')
