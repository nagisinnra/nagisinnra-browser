#!/usr/bin/env python3
"""Firefox のロゴ類を Nagisinnra のロゴに、アプリ名を「Nagisinnra Browser」に差し替える。
使い方: rebrand.py <アプリのディレクトリ> <packaging/branding>
 - browser/omni.ja / omni.ja 内の branding 画像 (about ダイアログ, プライベート画面, URLバーの識別アイコン等)
 - browser/chrome/icons/default/*.png (Linux のウィンドウアイコン)
 - browser/VisualElements/*.png (Windows のタイル画像)
見つからないものは黙ってスキップする (Firefox のバージョンで構成が変わるため)。
"""
import os, re, struct, sys, glob, shutil, subprocess, tempfile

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
    """omni.ja は Mozilla 独自の zip で Python の zipfile では読めない (Bad magic number)。
    unzip (警告は無視) → 差し替え → zip -qr9XD で作り直す (一般的な omni.ja 改造手順)。"""
    if not os.path.isfile(jar): return
    tmpd = tempfile.mkdtemp(prefix='omni-')
    try:
        r = subprocess.run(['unzip', '-q', '-o', jar, '-d', tmpd], stderr=subprocess.DEVNULL)
        if r.returncode > 2:   # 1,2 = 「先頭に余分なバイト」等の警告。それ以上は失敗
            print(f'::warning::{jar} を展開できませんでした (unzip exit {r.returncode}) — ロゴ差し替えをスキップ')
            return
        n = 0
        for root, _, files in os.walk(tmpd):
            for fn in files:
                full = os.path.join(root, fn)
                rel = os.path.relpath(full, tmpd).replace(os.sep, '/')
                if '/branding/' not in '/' + rel: continue
                old = open(full, 'rb').read()
                new = replacement(rel, old)
                if new is not None:
                    open(full, 'wb').write(new); n += 1
        out = os.path.abspath(jar + '.new')
        if os.path.exists(out): os.remove(out)
        subprocess.run(['zip', '-qr9XD', out, '.'], cwd=tmpd, check=True)
        os.replace(out, jar)
        print(f'  {os.path.relpath(jar, app)}: {n} 個のロゴ/名前を差し替え')
    finally:
        shutil.rmtree(tmpd, ignore_errors=True)

for tool in ('unzip', 'zip'):
    if not shutil.which(tool):
        sys.exit(f'{tool} が必要です (sudo apt install {tool})')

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

# Windows: exe 内蔵アイコン (ウィンドウ左上 / タスクバー / Alt-Tab) と、ウィンドウアイコン用 .ico
here = os.path.dirname(os.path.abspath(__file__))
for exe in ('firefox.exe', 'private_browsing.exe'):
    f = os.path.join(app, exe)
    if os.path.isfile(f):
        subprocess.run([sys.executable, os.path.join(here, 'patch_exe_icon.py'), f, os.path.join(assets, 'exe')])
ico = os.path.join(assets, '..', 'nagisinnra.ico')
if os.path.isfile(os.path.join(app, 'firefox.exe')) and os.path.isfile(ico):
    for d in ('browser/chrome/icons/default', 'chrome/icons/default'):
        os.makedirs(os.path.join(app, d), exist_ok=True)
        for name in ('main-window.ico', 'default.ico'):
            shutil.copyfile(ico, os.path.join(app, d, name))
    print('  ウィンドウアイコン (.ico) を配置')
