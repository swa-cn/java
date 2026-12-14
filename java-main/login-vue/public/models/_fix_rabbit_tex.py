from PIL import Image
import numpy as np
from scipy import ndimage

SRC = 'D:/workSpace/java/java-main/login-vue/public/models/_tex_1_png.png'
OUT = 'D:/workSpace/java/java-main/login-vue/public/models/_tex_1_fixed.png'

im = np.array(Image.open(SRC).convert('RGB')).astype(int)
R, G, B = im[:,:,0], im[:,:,1], im[:,:,2]
pink = (R > G + 15) & (R > B + 10) & (R > 110) & (G > 60)

lab, n = ndimage.label(pink)
sizes = np.bincount(lab.ravel())
sizes[0] = 0

# 大粉色块(躯干/耳朵背面)改白；小块(腮红/鼻子/细节)保留
THRESH = 15000
big_ids = np.where(sizes > THRESH)[0]
mask_big = np.isin(lab, big_ids)
print('big regions:', len(big_ids), 'pixels to whiten:', mask_big.sum())

# 用原亮度映射到柔和白色，保留明暗层次和高光
lum = (0.299*R + 0.587*G + 0.114*B)
# 把亮度拉到偏白区间 (min 205, max 255)
newv = 205 + (lum - lum[mask_big].min()) / max(1, (lum[mask_big].max() - lum[mask_big].min())) * 50
newv = np.clip(newv, 205, 255)

out = im.copy()
for c in range(3):
    ch = out[:,:,c]
    ch[mask_big] = newv[mask_big]
    out[:,:,c] = ch

Image.fromarray(out.astype('uint8')).save(OUT)
print('saved', OUT)
