from PIL import Image
import numpy as np
from scipy import ndimage

SRC = 'D:/workSpace/java/java-main/login-vue/public/models/_tex_1_png.png'
OUT = 'D:/workSpace/java/java-main/login-vue/public/models/_tex_1_fixed.png'

im = np.array(Image.open(SRC).convert('RGB')).astype(int)
R, G, B = im[:,:,0], im[:,:,1], im[:,:,2]
# 更宽松的粉色判定，覆盖抗锯齿过渡像素
pink = (R > G + 8) & (R > B + 5) & (R > 95) & (G > 45)

lab, n = ndimage.label(pink)
sizes = np.bincount(lab.ravel())
sizes[0] = 0
THRESH = 12000
big_ids = np.where(sizes > THRESH)[0]
mask_big = np.isin(lab, big_ids)

# 膨胀 2 像素，覆盖边界抗锯齿残留
mask_big = ndimage.binary_dilation(mask_big, iterations=2)
print('big regions:', len(big_ids), 'pixels:', mask_big.sum())

lum = 0.299*R + 0.587*G + 0.114*B
lo, hi = np.percentile(lum[mask_big], 5), np.percentile(lum[mask_big], 95)
newv = np.clip(215 + (lum - lo) / max(1,(hi-lo)) * 40, 212, 255)

out = im.copy()
for c in range(3):
    ch = out[:,:,c].copy()
    ch[mask_big] = newv[mask_big]
    out[:,:,c] = ch
Image.fromarray(out.astype('uint8')).save(OUT)
print('saved')
