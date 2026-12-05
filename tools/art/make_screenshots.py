from PIL import Image, ImageFilter, ImageDraw, ImageFont, ImageEnhance
import os
import sys
U=sys.argv[1] if len(sys.argv) > 1 else 'publishing/screenshots/raw/'
REPO=''
FONT=REPO+'addon/DropSense/Media/Fonts/'
OUT='publishing/screenshots/'
ICON=Image.open(REPO+'assets/icon-source/DropSenseIcon-preview.png').convert('RGBA')
GOLD=(232,180,92); TEXT=(236,232,222); MUTED=(160,164,172)

shots=[ # file, crop box, slug, caption
 ('options-categories.jpg',(141,162,1245,978),'categories','Pick what counts as noteworthy. Each kind has its own colour.'),
 ('options-tooltip.jpg',(131,69,1235,885),'tooltip-settings','Choose how much the tooltip shows.'),
 ('options-sources.jpg',(85,79,1189,895),'sources','Real Forever drop data, with Classic estimates to fill the gaps.'),
 ('options-wishlist.jpg',(126,92,1230,908),'wishlist','Track the items you are hunting.'),
]
TOOLTIP=('tooltip-dread-swoop.jpg',(28,16,449,217),'tooltip','Hover an enemy to see its useful drops, what they are for and what they are worth.')

def rounded(img, r):
    m=Image.new('L',img.size,0); ImageDraw.Draw(m).rounded_rectangle((0,0,img.width-1,img.height-1),r,fill=255)
    out=img.convert('RGBA'); out.putalpha(m); return out

def backdrop(src, W, H):
    s=src.convert('RGB'); sc=max(W/s.width,H/s.height)*1.1
    s=s.resize((int(s.width*sc),int(s.height*sc)),Image.LANCZOS)
    l=(s.width-W)//2; t=(s.height-H)//2
    s=s.crop((l,t,l+W,t+H)).filter(ImageFilter.GaussianBlur(max(W,H)/60))
    s=ImageEnhance.Brightness(s).enhance(0.6); s=ImageEnhance.Color(s).enhance(0.75)
    # vignette + faint blue/gold glow
    v=Image.new('L',(W,H),0); d=ImageDraw.Draw(v)
    for i in range(40):
        a=int(255*(1-i/40)**2*0.9); pad=int(i*min(W,H)/80)
        d.rectangle((pad,pad,W-pad,H-pad),outline=None)
    grad=Image.radial_gradient('L').resize((W,H)); # 0 center ->255 edge
    dark=Image.new('RGB',(W,H),(6,7,10))
    s=Image.composite(dark,s,ImageEnhance.Brightness(grad.convert('RGB')).enhance(0.65).convert('L'))
    return s.convert('RGBA')

def shadow(size, r, blur, alpha=170):
    w,h=size; pad=blur*3
    sh=Image.new('RGBA',(w+pad*2,h+pad*2),(0,0,0,0))
    ImageDraw.Draw(sh).rounded_rectangle((pad,pad,pad+w,pad+h),r,fill=(0,0,0,alpha))
    return sh.filter(ImageFilter.GaussianBlur(blur)), pad

def place(canvas, img, x, y, r=10):
    sh,pad=shadow(img.size,r,max(8,img.width//60))
    canvas.alpha_composite(sh,(x-pad,y-pad+6))
    canvas.alpha_composite(rounded(img,r),(x,y))
    # thin gold hairline
    ImageDraw.Draw(canvas).rounded_rectangle((x-1,y-1,x+img.width,y+img.height),r+1,outline=(232,180,92,70),width=1)

def font(w,size): return ImageFont.truetype(FONT+f'Inter-{w}.ttf',size)

def compose(src, box, W, H, caption=None, scale_fit=0.86, upscale_max=1.0, top_band=0):
    full=Image.open(U+src); crop=full.crop(box).convert('RGB')
    avail_h=H-top_band
    sc=min(W*scale_fit/crop.width, avail_h*scale_fit/crop.height, upscale_max)
    img=crop.resize((round(crop.width*sc),round(crop.height*sc)),Image.LANCZOS) if sc!=1 else crop
    if sc>1: img=img.filter(ImageFilter.UnsharpMask(1.2,60,2))
    c=backdrop(full,W,H)
    x=(W-img.width)//2; y=top_band+(avail_h-img.height)//2
    place(c,img,x,y, r=8 if sc<=1.2 else 10)
    if caption:
        d=ImageDraw.Draw(c)
        ic=ICON.resize((52,52),Image.LANCZOS); c.alpha_composite(ic,(40,(top_band-52)//2))
        d.text((108,top_band//2-17),'DropSense',font=font('Bold',30),fill=GOLD,anchor='lm')
        d.text((108,top_band//2+17),caption,font=font('Medium',22),fill=TEXT,anchor='lm')
        d.text((W-40,top_band//2),'WoW Forever addon',font=font('Medium',18),fill=MUTED,anchor='rm')
    return c

os.makedirs(OUT+'curseforge',exist_ok=True); os.makedirs(OUT+'reddit',exist_ok=True)
items=[TOOLTIP]+shots
for i,(f,box,slug,cap) in enumerate(items,1):
    up = 2.6 if slug=='tooltip' else 1.0
    cf=compose(f,box,1600,1000,None,0.88,up)
    cf.convert('RGB').save(OUT+f'curseforge/{i:02d}-{slug}.png',optimize=True)
    rd=compose(f,box,1920,1080,cap,0.86,up*1.15 if slug=='tooltip' else 1.2,top_band=110)
    rd.convert('RGB').save(OUT+f'reddit/{i:02d}-{slug}.png',optimize=True)

# Reddit cover: banner + big tooltip
W,H=1920,1080
c=backdrop(Image.open(U+TOOLTIP[0]),W,H)
banner=Image.open(REPO+'addon/DropSense/Media/DropSenseBanner.tga').convert('RGBA')
bw=1100; banner=banner.resize((bw,round(banner.height*bw/banner.width)),Image.LANCZOS)
c.alpha_composite(banner,((W-bw)//2,40))
tt=Image.open(U+TOOLTIP[0]).crop(TOOLTIP[1]).convert('RGB')
sc=min(1500/tt.width, (H-40-banner.height-110)/tt.height)
tt=tt.resize((round(tt.width*sc),round(tt.height*sc)),Image.LANCZOS).filter(ImageFilter.UnsharpMask(1.2,60,2))
place(c,tt,(W-tt.width)//2,40+banner.height+30,10)
d=ImageDraw.Draw(c)
d.text((W//2,H-40),'Useful drops, what they are for and what they are worth, right in the enemy tooltip.',font=font('Medium',26),fill=TEXT,anchor='mb')
c.convert('RGB').save(OUT+'reddit/00-cover.png',optimize=True)
# CurseForge logo-ish square already exists; also a 16:9 header
print(sorted(os.listdir(OUT+'curseforge')), sorted(os.listdir(OUT+'reddit')))
