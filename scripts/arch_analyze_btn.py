from PIL import Image
im = Image.open('/home/ssbul/rmx3630-arch/work/unlock_enter.png').convert('L')
w,h = im.size
print('size', w, h)
px = im.load()
# find bright-ish (button background) rows in y 1100..1700
rows=[]
for y in range(1100, 1700):
    cnt = sum(1 for x in range(0,w,4) if px[x,y] > 25)
    if cnt > 30:
        rows.append((y,cnt))
if rows:
    print('bright rows range', rows[0], rows[-1], 'n=', len(rows))
    ys = [r[0] for r in rows]
    y0,y1 = min(ys), max(ys)
    xs=[]
    for y in range(y0,y1+1):
        for x in range(0,w,2):
            if px[x,y] > 25:
                xs.append(x)
    print('x range', min(xs), max(xs))
# also find dots row (white dots) around y 1000..1150
for y in range(950, 1200):
    cnt = sum(1 for x in range(0,w,2) if px[x,y] > 150)
    if cnt > 10:
        print('dot row y', y, 'cnt', cnt)
        break
