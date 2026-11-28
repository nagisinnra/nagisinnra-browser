#!/usr/bin/env python3
"""exe 内蔵のアイコン (ウィンドウ / タスクバー / Alt-Tab に出る Firefox アイコン) を差し替える。
使い方: patch_exe_icon.py <exe> <packaging/branding/exe>
 リソースのアイコン画像を「元のサイズ以内」で in-place 上書きする (PE 構造は変えない)。
 書き込む前に、対象位置が元のアイコン画像であることを確認し、違えばその画像は触らない。
 失敗しても exe は壊さない (警告だけ出して終了コード 0)。
"""
import os, struct, sys

RT_ICON, RT_GROUP_ICON = 3, 14

def u16(b, o): return struct.unpack_from('<H', b, o)[0]
def u32(b, o): return struct.unpack_from('<I', b, o)[0]

def main(exe, assets):
    buf = bytearray(open(exe, 'rb').read())
    pe = u32(buf, 0x3C)
    if buf[pe:pe+4] != b'PE\0\0': raise ValueError('PE ではありません')
    nsec = u16(buf, pe + 6); optsz = u16(buf, pe + 20); opt = pe + 24
    magic = u16(buf, opt)
    ddir = opt + (112 if magic == 0x20B else 96)
    rsrc_rva = u32(buf, ddir + 16)
    if not rsrc_rva: raise ValueError('リソースがありません')
    secs = []
    so = opt + optsz
    for i in range(nsec):
        o = so + 40 * i
        vsz, va, rsz, rptr = struct.unpack_from('<IIII', buf, o + 8)
        secs.append((va, max(vsz, rsz), rptr))
    def rva2off(rva):
        for va, sz, ptr in secs:
            if va <= rva < va + sz: return rva - va + ptr
        raise ValueError('RVA 変換に失敗')
    base = rva2off(rsrc_rva)

    def read_dir(off):
        named, ids = u16(buf, off + 12), u16(buf, off + 14)
        out = []
        for i in range(named + ids):
            e = off + 16 + 8 * i
            name, target = u32(buf, e), u32(buf, e + 4)
            out.append((name, target))
        return out

    def leaves(target):          # → [(data_entry_offset)]
        if target & 0x80000000:
            res = []
            for _, t in read_dir(base + (target & 0x7FFFFFFF)): res += leaves(t)
            return res
        return [base + target]

    icons, groups = {}, []       # icons: id → [data_entry_off], groups: [data_entry_off]
    for tname, ttarget in read_dir(base):
        if tname not in (RT_ICON, RT_GROUP_ICON) or not (ttarget & 0x80000000): continue
        for rid, rt in read_dir(base + (ttarget & 0x7FFFFFFF)):
            for de in leaves(rt):
                if tname == RT_ICON: icons.setdefault(rid, []).append(de)
                else: groups.append(de)

    avail = sorted(int(f[:-4]) for f in os.listdir(assets) if f.endswith('.png'))
    def frame(w, limit):
        w = 256 if w == 0 else w
        pick = min(avail, key=lambda s: (abs(s - w), s))
        for kind in ('dib', 'png'):
            p = os.path.join(assets, f'{pick}.{kind}')
            if os.path.isfile(p):
                d = open(p, 'rb').read()
                if len(d) <= limit: return d
        return None

    done = skipped = 0
    for gde in groups:
        gdata_off = rva2off(u32(buf, gde)); gsz = u32(buf, gde + 4)
        count = u16(buf, gdata_off + 4)
        for i in range(count):
            ent = gdata_off + 6 + 14 * i
            w = buf[ent]; iid = u16(buf, ent + 12)
            for ide in icons.get(iid, []):
                ioff = rva2off(u32(buf, ide)); isz = u32(buf, ide + 4)
                head = bytes(buf[ioff:ioff + 8])
                ok = head[:4] == b'\x89PNG' or u32(buf, ioff) == 40        # 元は PNG か BMP(40 バイトのヘッダ)
                new = frame(w, isz) if ok else None
                if new is None: skipped += 1; continue
                buf[ioff:ioff + len(new)] = new
                struct.pack_into('<I', buf, ide + 4, len(new))               # リソースのサイズ
                struct.pack_into('<I', buf, ent + 8, len(new))               # グループ側のサイズ
                done += 1
    tmp = exe + '.new'
    open(tmp, 'wb').write(buf)
    os.replace(tmp, exe)
    print(f'  {os.path.basename(exe)}: アイコン {done} 枚を差し替え (スキップ {skipped})')

if __name__ == '__main__':
    try:
        main(sys.argv[1], sys.argv[2])
    except Exception as e:
        print(f'::warning::{sys.argv[1]} のアイコン差し替えに失敗: {e}')
