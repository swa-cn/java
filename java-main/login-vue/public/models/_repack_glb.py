import json, struct

GLB = 'D:/workSpace/java/java-main/login-vue/public/models/rabbit.glb'
NEWTEX = 'D:/workSpace/java/java-main/login-vue/public/models/_tex_1_fixed.png'
OUT = 'D:/workSpace/java/java-main/login-vue/public/models/rabbit.glb'

data = open(GLB, 'rb').read()
off = 12
clen, ctype = struct.unpack_from('<II', data, off)
gltf = json.loads(data[off+8:off+8+clen])
binpos = off + 8 + clen
blen, btype = struct.unpack_from('<II', data, binpos)
bin_chunk = bytearray(data[binpos+8:binpos+8+blen])

# baseColor 贴图是 images[1] -> bufferView 5
img = gltf['images'][1]
bv_idx = img['bufferView']
bv = gltf['bufferViews'][bv_idx]
old_off = bv.get('byteOffset', 0)
old_len = bv['byteLength']
new_tex = open(NEWTEX, 'rb').read()
new_len = len(new_tex)

print('old len', old_len, 'new len', new_len, 'delta', new_len-old_len)

# 重建 bin：替换该段，并调整后续所有 bufferView 的 byteOffset
old_end = old_off + old_len
prefix = bytes(bin_chunk[:old_off])
suffix = bytes(bin_chunk[old_end:])
delta = new_len - old_len
new_bin = bytearray(prefix + new_tex + suffix)

# 更新所有 bufferView 偏移 >= old_end 的加上 delta
for b in gltf['bufferViews']:
    o = b.get('byteOffset', 0)
    if o >= old_end:
        b['byteOffset'] = o + delta
# 更新目标 bufferView 长度
gltf['bufferViews'][bv_idx]['byteLength'] = new_len
# 更新 buffer 总长度
gltf['buffers'][0]['byteLength'] = len(new_bin)

# 重新序列化 JSON，补齐到 4 字节对齐
json_bytes = json.dumps(gltf, separators=(',', ':'), ensure_ascii=False).encode('utf-8')
json_pad = (4 - len(json_bytes) % 4) % 4
json_bytes += b' ' * json_pad
bin_pad = (4 - len(new_bin) % 4) % 4
new_bin += b'\x00' * bin_pad

total = 12 + 8 + len(json_bytes) + 8 + len(new_bin)
out = bytearray()
out += struct.pack('<III', 0x46546C67, 2, total)
out += struct.pack('<II', len(json_bytes), 0x4E4F534A)
out += json_bytes
out += struct.pack('<II', len(new_bin), 0x004E4942)
out += new_bin
open(OUT, 'wb').write(out)
print('written', OUT, 'size', len(out))
