import glob,re,sys
from PIL import Image,ImageDraw
K="Butcher Leper Sexton Midwife Miller Knight Houndmaster Torchbearer".split()
src,out=sys.argv[1],sys.argv[2]
w,h=396,312
im=Image.new("RGB",(w*6,(h+14)*8),(25,21,18)); d=ImageDraw.Draw(im)
for r,k in enumerate(K):
    fs=sorted(glob.glob(src+"/film_%s_*.jpg"%k))
    ph=[re.sub(r".*_(\w+)\.jpg",r"\1",f) for f in fs]
    b=next((i for i,p in enumerate(ph) if p!="warning"),len(fs)-1)
    dd=ph.index("dead") if "dead" in ph else len(fs)-1
    pick=[max(b-9,0),max(b-2,0),b,b+1,b+4,min(dd+9,len(fs)-1)]
    for c,i in enumerate(pick):
        im.paste(Image.open(fs[i]).resize((w,h),Image.LANCZOS),(c*w,r*(h+14)+14)); d.text((c*w+3,r*(h+14)+1),"%s %s %d"%(k,ph[i],i),fill=(244,230,195))
im.save(out,quality=82)
