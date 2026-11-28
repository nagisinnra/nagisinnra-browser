#!/usr/bin/env python3
"""Firefox のロゴ類を Nagisinnra のロゴに、アプリ名を「Nagisinnra Browser」に差し替える。
使い方: rebrand.py <アプリのディレクトリ> <packaging/branding>
 - browser/omni.ja / omni.ja 内の branding 画像 (about ダイアログ, プライベート画面, URLバーの識別アイコン等)
 - browser/chrome/icons/default/*.png (Linux のウィンドウアイコン)
 - browser/VisualElements/*.png (Windows のタイル画像)
見つからないものは黙ってスキップする (Firefox のバージョンで構成が変わるため)。
"""
import os, re, struct, sys, zipfile, glob, shutil

app, assets = sys.argv[1], sys.argv[2]
sizes = sorted(int(m.group(1)) for f in os.listdir(assets) if (m := re.fullmatch(r'icon(\d+)\.png', f)))
def icon_for(px):
    best = min(sizes, key=lambda s: (s < px, abs(s - px)))
    return open(os.path.join(assets, f'icon{best}.png'), 'rb').read()
LOGO_SVG = open(os.path.join(assets, 'logo.svg'), 'rb').read()
EMPTY_SVG = b'<svg xmlns="http://www.w3.org/2000/svg" width="1" height="1" viewBox="0 0 1 1"/>\n'

def png_width(data):
    return struct.unpack('>I', data[16:20])[0] if data[:8] == b'\x89PNG\r\n\x1a\n' else 128

def rename_text(old):
    """brand.ftl / brand.dtd / brand.properties の Firefox → Nagisinnra (商標の注記行は触らない)"""
    out = []
    for line in old.decode('utf-8').split('\n'):
        if 'trademark' not in line.lower():
            line = line.replace('Mozilla Firefox', 'Nagisinnra Browser').replace('Firefox', 'Nagisinnra')
        out.append(line)
    return '\n'.join(out).encode('utf-8')

def replacement(path, old):
    if '/branding/' not in '/' + path:
        return None
    name = os.path.basename(path)
    if re.fullmatch(r'brand\.(ftl|dtd|properties)', name):
        return rename_text(old)
    if name.endswith('.png') and re.match(r'^(about-logo.*|icon\d+|logo.*|firefox.*)\.png$', name):
        return icon_for(png_width(old))
    if name.endswith('.svg'):
        if 'wordmark' in name: return EMPTY_SVG
        if name.startswith(('about-logo', 'identity-icons-brand', 'logo', 'icon')): return LOGO_SVG
    return None

def patch_jar(jar):
    if not os.path.isfile(jar): return
    tmp = jar + '.new'; n = 0
    with zipfile.ZipFile(jar) as zin, zipfile.ZipFile(tmp, 'w') as zout:
        for info in zin.infolist():
            data = zin.read(info)
            if not info.is_dir():
                new = replacement(info.filename, data)
                if new is not None: data = new; n += 1
            ni = zipfile.ZipInfo(info.filename, info.date_time)
            ni.compress_type = info.compress_type; ni.external_attr = info.external_attr
            zout.writestr(ni, data)
    os.replace(tmp, jar)
    print(f'  {os.path.relpath(jar, app)}: {n} 個のロゴ/名前を差し替え')

jars = [os.path.join(app, 'browser', 'omni.ja'), os.path.join(app, 'omni.ja')]
jars += glob.glob(os.path.join(app, 'distribution', 'extensions', 'langpack-*.xpi'))   # 言語パック (ja など)
jars += glob.glob(os.path.join(app, 'browser', 'extensions', 'langpack-*.xpi'))
for jar in jars:
    patch_jar(jar)

# 外部ファイル (omni.ja の外)
n = 0
for pat in ('browser/chrome/icons/default/*.png', 'browser/VisualElements/*.png', 'chrome/icons/default/*.png'):
    for f in glob.glob(os.path.join(app, pat)):
        old = open(f, 'rb').read()
        m = re.search(r'(\d+)', os.path.basename(f))
        open(f, 'wb').write(icon_for(int(m.group(1)) if m else png_width(old))); n += 1
print(f'  外部アイコン: {n} 個を差し替え')
