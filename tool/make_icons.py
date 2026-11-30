"""Fans tool/icon/*.png out to every platform's icon files. Run from the repo root
after `flutter test tool/icon_test.dart`."""
import json, os, re
from PIL import Image

SAGE = '#B9E4A4'  # design/tokens.json -> markerTints.sage.light (baseApp)
master = Image.open('tool/icon/icon-1024.png').convert('RGBA')
fg = Image.open('tool/icon/foreground-432.png').convert('RGBA')
maskable = Image.open('tool/icon/maskable-512.png').convert('RGBA')

def save(img, size, path, rgb=False):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    out = img.resize((size, size), Image.LANCZOS)
    if rgb:  # App Store icons must not have an alpha channel.
        out = out.convert('RGB')
    out.save(path)

# iOS
ios = 'ios/Runner/Assets.xcassets/AppIcon.appiconset'
for name in json.load(open(f'{ios}/Contents.json'))['images']:
    fn = name['filename']
    m = re.match(r'Icon-App-([\d.]+)x[\d.]+@(\d)x\.png', fn)
    save(master, round(float(m.group(1)) * int(m.group(2))), f'{ios}/{fn}', rgb=True)

# macOS
for s in [16, 32, 64, 128, 256, 512, 1024]:
    save(master, s, f'macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_{s}.png')

# Android: legacy squares, adaptive foreground (+ monochrome) on a sage background.
res = 'android/app/src/main/res'
for d, s in {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192}.items():
    save(master, s, f'{res}/mipmap-{d}/ic_launcher.png')
    save(fg, s * 108 // 48, f'{res}/mipmap-{d}/ic_launcher_foreground.png')
os.makedirs(f'{res}/mipmap-anydpi-v26', exist_ok=True)
open(f'{res}/mipmap-anydpi-v26/ic_launcher.xml', 'w').write('''<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
    <monochrome android:drawable="@mipmap/ic_launcher_foreground" />
</adaptive-icon>
''')
open(f'{res}/values/ic_launcher_background.xml', 'w').write(f'''<?xml version="1.0" encoding="utf-8"?>
<resources>
    <!-- Evolve's marker tint (sage), the icon's paper. -->
    <color name="ic_launcher_background">{SAGE}</color>
</resources>
''')

# Web
save(master, 192, 'web/icons/Icon-192.png'); save(master, 512, 'web/icons/Icon-512.png')
save(maskable, 192, 'web/icons/Icon-maskable-192.png'); save(maskable, 512, 'web/icons/Icon-maskable-512.png')
save(master, 32, 'web/favicon.png')
man = json.load(open('web/manifest.json'))
man['background_color'] = SAGE
json.dump(man, open('web/manifest.json', 'w'), indent=4)

# Windows
master.save('windows/runner/resources/app_icon.ico', sizes=[(16, 16), (24, 24), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)])
print('icons written')
