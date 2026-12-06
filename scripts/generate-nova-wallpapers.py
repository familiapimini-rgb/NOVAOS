#!/usr/bin/env python3
"""Generate NOVAOS' original nature/city wallpapers and compact previews."""
from pathlib import Path
import math
from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "output" / "nova-wallpapers"
W, H = 1920, 1200


def mix(a, b, t):
    return tuple(round(a[i] + (b[i] - a[i]) * max(0, min(1, t))) for i in range(3))


def gradient(stops, size=(W, H)):
    w, h = size
    img = Image.new("RGB", size)
    d = ImageDraw.Draw(img)
    for y in range(h):
        p = y / max(1, h - 1)
        for i in range(len(stops) - 1):
            if stops[i][0] <= p <= stops[i + 1][0]:
                a, ca = stops[i]
                b, cb = stops[i + 1]
                c = mix(ca, cb, (p - a) / max(.0001, b - a))
                break
        else:
            c = stops[-1][1]
        d.line((0, y, w, y), fill=c)
    return img


def glow(img, xy, radius, color, alpha=110, blur=90):
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    x, y = xy
    d.ellipse((x-radius, y-radius, x+radius, y+radius), fill=(*color, alpha))
    layer = layer.filter(ImageFilter.GaussianBlur(blur))
    img.paste(Image.alpha_composite(img.convert("RGBA"), layer).convert("RGB"))


def aurora():
    img = gradient([(0,(7,18,40)),(.34,(19,44,69)),(.59,(22,92,105)),(1,(5,25,43))])
    glow(img, (1240, 350), 280, (39, 223, 191), 100, 170)
    glow(img, (640, 410), 220, (105, 103, 220), 75, 140)
    ribbons = Image.new("RGBA", img.size, (0,0,0,0))
    d = ImageDraw.Draw(ribbons)
    colors = [(74,231,198,54),(85,220,211,46),(118,158,255,42),(185,139,246,32)]
    for k in range(13):
        pts=[]
        for x in range(-100, W+100, 26):
            t=x/W
            y=245 + k*17 + 105*math.sin(t*math.pi*1.35+k*.18) + 38*math.sin(t*math.pi*3.1+k*.32) - 85*t
            pts.append((x,int(y)))
        d.line(pts, fill=colors[k%len(colors)], width=32-k)
    ribbons=ribbons.filter(ImageFilter.GaussianBlur(28))
    img.paste(Image.alpha_composite(img.convert("RGBA"),ribbons).convert("RGB"))
    d=ImageDraw.Draw(img)
    for i in range(125):
        x=(i*197+71)%W; y=(i*83+37)%470
        r=1 if i%5 else 2
        d.ellipse((x-r,y-r,x+r,y+r),fill=(174,221,232))
    horizon=690
    d.polygon([(0,horizon),(220,590),(410,670),(690,520),(890,685),(1160,550),(1400,675),(1630,565),(1920,680),(1920,H),(0,H)],fill=(14,39,58))
    d.polygon([(0,760),(260,675),(510,745),(760,620),(990,750),(1270,665),(1510,750),(1740,655),(1920,720),(1920,H),(0,H)],fill=(7,25,43))
    # Snow caps catch the blue-green aurora.
    d.polygon([(330,665),(410,670),(690,520),(620,604),(570,578),(505,650),(450,621)],fill=(118,164,175))
    d.polygon([(1200,640),(1400,675),(1630,565),(1565,640),(1515,615),(1450,667)],fill=(93,151,162))
    water=gradient([(0,(11,38,55)),(.45,(7,29,49)),(1,(3,14,27))],(W,H-horizon))
    img.paste(water,(0,horizon))
    d=ImageDraw.Draw(img)
    for i in range(105):
        y=horizon+20+i*4+(i%7)*2
        x=(i*137)%W; length=35+(i*31)%210
        c=(26,79+((i*3)%40),83+((i*7)%55))
        d.line((x,y,min(W,x+length),y),fill=c,width=1+(i%2))
    d.rectangle((0,H-85,W,H),fill=(3,15,27))
    return img.filter(ImageFilter.GaussianBlur(.25))


def coast():
    img=gradient([(0,(23,34,69)),(.38,(90,90,125)),(.58,(228,145,125)),(.72,(241,183,143)),(1,(27,74,103))])
    glow(img,(1430,610),155,(255,205,157),135,95)
    d=ImageDraw.Draw(img)
    d.ellipse((1335,515,1515,695),fill=(255,218,173))
    # Distant headlands.
    d.polygon([(0,640),(210,570),(390,612),(590,560),(780,635),(1040,590),(1210,660),(0,760)],fill=(61,80,102))
    # Sea plane.
    sea=gradient([(0,(45,104,126)),(.42,(20,85,112)),(1,(8,37,65))],(W,H-650))
    img.paste(sea,(0,650))
    d=ImageDraw.Draw(img)
    for i in range(80):
        y=690+i*6
        x=(i*127)%W
        length=70+(i*47)%300
        d.line((x,y,min(W,x+length),y),fill=(89,155,162) if i%3 else (189,164,147),width=1+(i%2))
    # Foreground cliffs frame the water like a cinematic coastline.
    d.polygon([(0,580),(150,610),(240,680),(340,750),(435,825),(520,980),(620,H),(0,H)],fill=(22,48,62))
    d.polygon([(0,650),(120,655),(220,730),(340,805),(390,915),(470,H),(0,H)],fill=(11,34,50))
    d.polygon([(W,540),(1770,575),(1660,655),(1575,760),(1500,900),(1420,H),(W,H)],fill=(20,45,61))
    d.polygon([(W,620),(1825,670),(1735,785),(1685,920),(1605,H),(W,H)],fill=(10,31,48))
    # Warm edges on the rock faces.
    d.line([(0,582),(150,612),(240,682),(340,752),(435,828)],fill=(194,146,117),width=5)
    d.line([(W,545),(1770,578),(1660,658),(1575,762)],fill=(204,157,125),width=4)
    return img.filter(ImageFilter.GaussianBlur(.2))


def golden():
    img=gradient([(0,(14,22,49)),(.34,(52,63,103)),(.62,(197,116,105)),(.78,(241,174,126)),(1,(31,75,98))])
    glow(img,(1110,650),210,(255,190,140),92,110)
    # Soft cloud streaks.
    cl=Image.new("RGBA",img.size,(0,0,0,0)); cd=ImageDraw.Draw(cl)
    for i in range(16):
        x=(i*179)%W; y=290+(i*47)%310
        cd.ellipse((x,y,x+260,y+24),fill=(235,194,188,18))
    cl=cl.filter(ImageFilter.GaussianBlur(34))
    img.paste(Image.alpha_composite(img.convert("RGBA"),cl).convert("RGB"))
    d=ImageDraw.Draw(img)
    # Bay and distant Marin hills.
    d.polygon([(0,620),(230,560),(420,600),(650,545),(860,612),(1120,565),(1400,620),(1600,575),(1920,640),(1920,830),(0,830)],fill=(53,68,91))
    sea=gradient([(0,(41,100,126)),(.42,(21,73,102)),(1,(7,31,53))],(W,H-675))
    img.paste(sea,(0,675))
    d=ImageDraw.Draw(img)
    # Bridge deck and suspension cables.
    left,right=420,1510
    deck=720
    cable=[]
    for x in range(left,right+1,18):
        t=(x-left)/(right-left)
        y=430+145*(2*t-1)**2
        cable.append((x,int(y)))
    d.line(cable,fill=(245,185,145),width=6)
    d.line((0,deck,W,deck),fill=(28,38,51),width=18)
    d.line((0,deck-5,W,deck-5),fill=(241,159,117),width=3)
    for x,top in [(525,285),(1390,315)]:
        d.rectangle((x-19,top,x+19,deck+30),fill=(213,115,91))
        d.rectangle((x-8,top,x+8,deck+30),fill=(244,163,128))
        d.rectangle((x-50,top+45,x+50,top+58),fill=(230,140,111))
        d.rectangle((x-50,top+112,x+50,top+125),fill=(230,140,111))
        d.line((x-18,top+5,x-18,deck),fill=(117,70,69),width=3)
        d.line((x+18,top+5,x+18,deck),fill=(117,70,69),width=3)
    for x in range(left+18,right,24):
        t=(x-left)/(right-left); y=int(430+145*(2*t-1)**2)
        d.line((x,y,x,deck-8),fill=(227,166,142),width=2)
    # City silhouette on the left shore and dark water glints.
    d.rectangle((0,680,350,735),fill=(20,37,56))
    for i in range(22):
        x=i*16; h=22+(i*37)%95
        d.rectangle((x,680-h,x+10,680),fill=(25,43,62))
        if i%4==0: d.rectangle((x+4,690-h,x+6,680),fill=(246,179,127))
    for i in range(90):
        y=770+i*4; x=(i*113)%W
        d.line((x,y,min(W,x+40+(i*19)%150),y),fill=(89,143,155) if i%2 else (169,137,133),width=1)
    return img.filter(ImageFilter.GaussianBlur(.15))


def forest():
    img=gradient([(0,(12,27,57)),(.3,(36,66,105)),(.59,(151,151,151)),(.75,(220,176,136)),(1,(23,57,62))])
    glow(img,(1450,650),175,(255,201,147),100,100)
    d=ImageDraw.Draw(img)
    # Layered ridges.
    d.polygon([(0,700),(220,540),(430,660),(680,460),(900,665),(1160,500),(1370,655),(1600,490),(1920,680),(1920,H),(0,H)],fill=(48,79,91))
    d.polygon([(0,760),(260,630),(500,735),(760,570),(1020,760),(1260,610),(1490,760),(1710,600),(1920,740),(1920,H),(0,H)],fill=(23,59,72))
    # Lake.
    water=gradient([(0,(50,111,123)),(.5,(21,76,89)),(1,(7,35,48))],(W,H-720))
    img.paste(water,(0,720))
    d=ImageDraw.Draw(img)
    for i in range(65):
        y=750+i*6; x=(i*151)%W
        d.line((x,y,min(W,x+50+(i*17)%180),y),fill=(95,151,145) if i%2 else (157,153,135),width=1)
    # Pine silhouettes in several depths.
    for layer, base, color, step in [(0,815,(17,48,59),112),(1,930,(9,34,48),86),(2,1080,(5,24,37),62)]:
        x=-30; i=0
        while x<W+50:
            h=150+((i*71+layer*39)%260)
            w=75+((i*19)%48)
            d.polygon([(x,base),(x+w*.5,base-h),(x+w,base)],fill=color)
            d.polygon([(x+w*.18,base-h*.45),(x+w*.5,base-h*.78),(x+w*.82,base-h*.45)],fill=color)
            d.rectangle((x+w*.44,base-h*.13,x+w*.56,base),fill=color)
            x += step; i += 1
    return img.filter(ImageFilter.GaussianBlur(.18))


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    scenes = {
        "nova-aurora": aurora,
        "nova-coast": coast,
        "nova-golden": golden,
        "nova-forest": forest,
    }
    for name, make in scenes.items():
        image = make().convert("RGB")
        target = OUT / f"{name}.png"
        image.save(target, format="PNG", optimize=True)
        thumb = image.resize((320, 200), Image.Resampling.LANCZOS)
        thumb.save(OUT / f"{name}-thumb.png", format="PNG", optimize=True)
        print(f"Created {target.name}: {target.stat().st_size} bytes")
    print("NOVAOS wallpaper pack: 4 original landscapes + previews")


if __name__ == "__main__":
    main()
