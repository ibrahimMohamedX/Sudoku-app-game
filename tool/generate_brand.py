import os

import numpy as np
from PIL import Image, ImageDraw

ROOT = os.path.join(os.path.dirname(__file__), '..')
ACCENT = (0x4C, 0x5F, 0xD5)
SAFFRON = (0xF2, 0xA3, 0x3A)
END = tuple(round(a + (b - a) * 0.45) for a, b in zip(ACCENT, SAFFRON))
FILLED = (0, 2, 4, 6, 8)
SS = 4


def gradient(size):
    ys, xs = np.mgrid[0:size, 0:size].astype(np.float64)
    t = (xs + ys) / (2 * (size - 1))
    arr = np.zeros((size, size, 4), dtype=np.uint8)
    for i in range(3):
        arr[..., i] = (ACCENT[i] + (END[i] - ACCENT[i]) * t).astype(np.uint8)
    arr[..., 3] = 255
    return Image.fromarray(arr, 'RGBA')


def tiles_layer(size, filled_alpha=0.95, empty_alpha=0.28, color=(255, 255, 255)):
    big = size * SS
    layer = Image.new('RGBA', (big, big), (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)
    pad = big * 0.17
    cell = (big - pad * 2) / 3
    gap = cell * 0.12
    for index in range(9):
        row, col = divmod(index, 3)
        x0 = pad + col * cell + gap / 2
        y0 = pad + row * cell + gap / 2
        alpha = filled_alpha if index in FILLED else empty_alpha
        draw.rounded_rectangle(
            [x0, y0, x0 + cell - gap, y0 + cell - gap],
            radius=cell * 0.22,
            fill=color + (round(alpha * 255),),
        )
    return layer.resize((size, size), Image.LANCZOS)


def logo(size, rounded=True, tiles_scale=1.0, mono=False):
    big = size * SS
    if mono:
        base = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    else:
        grad = gradient(big)
        mask = Image.new('L', (big, big), 0)
        radius = big * 0.26 if rounded else 0
        ImageDraw.Draw(mask).rounded_rectangle([0, 0, big - 1, big - 1], radius=radius, fill=255)
        grad.putalpha(mask)
        base = grad.resize((size, size), Image.LANCZOS)
    tiles = tiles_layer(size, 1.0 if mono else 0.95, 0.4 if mono else 0.28, (255, 255, 255))
    if tiles_scale != 1.0:
        inner = round(size * tiles_scale)
        tiles = tiles.resize((inner, inner), Image.LANCZOS)
        holder = Image.new('RGBA', (size, size), (0, 0, 0, 0))
        offset = (size - inner) // 2
        holder.paste(tiles, (offset, offset), tiles)
        tiles = holder
    return Image.alpha_composite(base, tiles)


def foreground(size):
    return tiles_layer(size, 1.0, 0.45, (255, 255, 255)).resize((size, size), Image.LANCZOS)


def save(img, rel, flatten=False):
    path = os.path.join(ROOT, rel)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    if flatten:
        bg = Image.new('RGB', img.size, (0x44, 0x62, 0xD0))
        grad = gradient(img.size[0]).convert('RGB')
        bg = grad
        bg.paste(img, (0, 0), img)
        bg.save(path)
    else:
        img.save(path)


def adaptive_foreground(size):
    canvas = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    inner = round(size * 0.9)
    tiles = tiles_layer(inner, 1.0, 0.5, (255, 255, 255))
    canvas.paste(tiles, ((size - inner) // 2, (size - inner) // 2), tiles)
    return canvas


def adaptive_mono(size):
    canvas = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    inner = round(size * 0.9)
    tiles = tiles_layer(inner, 1.0, 0.45, (0, 0, 0))
    canvas.paste(tiles, ((size - inner) // 2, (size - inner) // 2), tiles)
    return canvas


def android():
    legacy = {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192}
    for name, px in legacy.items():
        save(logo(px), f'android/app/src/main/res/mipmap-{name}/ic_launcher.png')
        save(adaptive_foreground(px * 108 // 48), f'android/app/src/main/res/mipmap-{name}/ic_launcher_foreground.png')
        save(gradient(px * 108 // 48), f'android/app/src/main/res/mipmap-{name}/ic_launcher_background.png')
        save(adaptive_mono(px * 108 // 48), f'android/app/src/main/res/mipmap-{name}/ic_launcher_monochrome.png')
    splash = {'mdpi': 120, 'hdpi': 180, 'xhdpi': 240, 'xxhdpi': 360, 'xxxhdpi': 480}
    for name, px in splash.items():
        save(logo(px), f'android/app/src/main/res/drawable-{name}/splash_logo.png')
    save(logo(768, tiles_scale=1.0), 'android/app/src/main/res/drawable-nodpi/splash_icon.png')


def ios():
    sizes = {
        'Icon-App-20x20@1x': 20, 'Icon-App-20x20@2x': 40, 'Icon-App-20x20@3x': 60,
        'Icon-App-29x29@1x': 29, 'Icon-App-29x29@2x': 58, 'Icon-App-29x29@3x': 87,
        'Icon-App-40x40@1x': 40, 'Icon-App-40x40@2x': 80, 'Icon-App-40x40@3x': 120,
        'Icon-App-60x60@2x': 120, 'Icon-App-60x60@3x': 180,
        'Icon-App-76x76@1x': 76, 'Icon-App-76x76@2x': 152, 'Icon-App-83.5x83.5@2x': 167,
        'Icon-App-1024x1024@1x': 1024,
    }
    for name, px in sizes.items():
        save(logo(px, rounded=False), f'ios/Runner/Assets.xcassets/AppIcon.appiconset/{name}.png', flatten=True)
    for suffix, px in (('', 120), ('@2x', 240), ('@3x', 360)):
        save(logo(px), f'ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage{suffix}.png')


def macos():
    for px in (16, 32, 64, 128, 256, 512, 1024):
        canvas = Image.new('RGBA', (px, px), (0, 0, 0, 0))
        inner = round(px * 0.82)
        icon = logo(inner)
        canvas.paste(icon, ((px - inner) // 2, (px - inner) // 2), icon)
        save(canvas, f'macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_{px}.png')


def windows():
    base = logo(256)
    path = os.path.join(ROOT, 'windows/runner/resources/app_icon.ico')
    base.save(path, format='ICO', sizes=[(16, 16), (24, 24), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)])


def web():
    save(logo(32), 'web/favicon.png')
    save(logo(192), 'web/icons/Icon-192.png')
    save(logo(512), 'web/icons/Icon-512.png')
    for px in (192, 512):
        save(logo(px, rounded=False, tiles_scale=0.8), f'web/icons/Icon-maskable-{px}.png', flatten=True)


def preview():
    sheet = Image.new('RGBA', (1500, 520), (245, 240, 230, 255))
    sheet.paste(logo(480), (20, 20), logo(480))
    ad = Image.new('RGBA', (480, 480), (0, 0, 0, 0))
    bg = gradient(480)
    mask = Image.new('L', (480, 480), 0)
    ImageDraw.Draw(mask).ellipse([0, 0, 479, 479], fill=255)
    fg = adaptive_foreground(480)
    bg.paste(fg, (0, 0), fg)
    ad.paste(bg, (0, 0), mask)
    sheet.paste(ad, (520, 20), ad)
    dark = Image.new('RGBA', (460, 480), (21, 26, 56, 255))
    s = logo(300)
    dark.paste(s, (80, 90), s)
    sheet.paste(dark, (1020, 20))
    sheet.convert('RGB').save('/tmp/brand_preview.png')


if __name__ == '__main__':
    android()
    ios()
    macos()
    windows()
    web()
    preview()
    print('brand assets generated')
