from PIL import Image
im = Image.open('/home/ssbul/rmx3630-arch/work/unlock_enter.png').convert('L')
px = im.load()
w,h = im.size
for y in range(1050, 1550, 5):
    cnt = sum(1 for x in range(0,w,2) if px[x,y] > 25)
    if cnt:
        print(y, cnt)
