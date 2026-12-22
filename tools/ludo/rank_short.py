#!/usr/bin/env python3
"""v2.10: a rank's painted board as it is worn small (the roster, the bar, the ending: 44 px high). The painted boards are
three times as tall as wide, and the badge's place is 0.56 as wide as it is high, so at that size a board was 15 px across and
its device a few pixels. This takes the plain cloth out from between the button and the device, eases the edges back
together, lifts the light and rims it in gold: assets/ranks/<id>.webp -> assets/ranks/small/<id>.webp. Needs numpy, scipy and Pillow.
    python3 tools/ludo/rank_short.py
"""
import os
import numpy as np
from PIL import Image, ImageFilter
from scipy.ndimage import uniform_filter1d
R=os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'assets', 'ranks', '')
ks=['ensign','lieutenant','captain','major','colonel','brigadier','general','marshal']
for i,k in enumerate(ks):
    im=np.array(Image.open(R+k+'.webp').convert('RGBA')).astype(float); h,w=im.shape[:2]
    want=int(w/0.56)
    lum=im[...,:3].mean(2)*im[...,3]/255
    c=lum[:,int(w*.28):int(w*.72)]
    e=uniform_filter1d(np.abs(c-np.median(c)).mean(1)+np.abs(np.gradient(c,axis=0)).mean(1)*2,9)
    e[:int(h*.03)]=1e9; e[-int(h*.05):]=1e9
    drop=np.argsort(e)[:max(0,h-want)]
    keep=np.ones(h,bool); keep[drop]=False
    s=im[keep]
    from scipy.ndimage import gaussian_filter1d
    L=np.array([np.argmax(r[:,3]>128) for r in s]).astype(float); Rr=np.array([w-1-np.argmax(r[::-1,3]>128) for r in s]).astype(float)
    n=len(s); mid=slice(int(n*.2),int(n*.86))
    L2=gaussian_filter1d(L,22); R2=gaussian_filter1d(Rr,22)
    wt=np.clip(np.minimum(np.arange(n)/(n*.22)-.35,(n-1-np.arange(n))/(n*.2)-.2),0,1)
    L2=L*(1-wt)+L2*wt; R2=Rr*(1-wt)+R2*wt
    out=np.zeros_like(s); xs=np.arange(w)
    for y in range(n):
        src=L[y]+(xs-L2[y])*(Rr[y]-L[y])/max(1,R2[y]-L2[y])
        for c_ in range(4): out[y,:,c_]=np.interp(src,xs,s[y,:,c_],left=0,right=0)
    s=out
    # brighter, trimmed to fill its place, and rimmed in the drawn board's gold, so its edge stands off the dark at 44 px
    s[...,:3]=255*np.clip(s[...,:3]/255*1.15,0,1)**0.72
    s=Image.fromarray(s.astype('uint8')); s=s.crop(s.getchannel('A').point(lambda v: 255 if v>120 else 0).getbbox())
    s=s.resize((100,188),Image.LANCZOS)
    o=Image.new('RGBA',(112,200),(0,0,0,0)); o.paste(s,(6,6))
    rim=o.getchannel('A').point(lambda v: 255 if v>120 else 0).filter(ImageFilter.MaxFilter(11)).filter(ImageFilter.GaussianBlur(0.8))
    g=Image.new('RGBA',o.size,(238,196,104,255)); g.putalpha(rim); g.alpha_composite(o)
    os.makedirs(R + 'small', exist_ok=True)
    g.save(R + 'small/%s.webp' % k,'WEBP',quality=94,method=6)
