"""Builds the foreground service demo video for the Play Console declaration.

The app screens are Quickie's real screens, rendered by the design test:

    QUICKIE_VIDEO=1 flutter test test/design --update-goldens --plain-name video
    python tool/fgs_video.py

This script adds the phone's status bar, tap marks and captions, draws the lock
screen with Quickie's real foreground notification (TransferService.kt: small
upload icon, title "Quickie", text "Transferring files"), and encodes
store/video/quickie_foreground_service.mp4 (1080 x 2338, 30 fps, H.264).
"""
import math
import os
import sys

import imageio_ffmpeg
from PIL import Image, ImageDraw, ImageFont, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FRAMES = os.path.join(ROOT, 'build', 'video')
OUT = os.path.join(ROOT, 'store', 'video', 'quickie_foreground_service.mp4')

W, H = 1170, 2532          # design frames (390 x 844 at 3x)
OW, OH = 1080, 2338        # output
FPS = 30
S = 3                      # px per logical px

WIN = 'C:/Windows/Fonts/'
JAKARTA = os.path.join(ROOT, 'assets', 'fonts', 'PlusJakartaSans-{}.ttf')


def font(path, size):
    return ImageFont.truetype(path, size)


F_STATUS = font(WIN + 'segoeuib.ttf', 40)
F_CLOCK = font(WIN + 'segoeuil.ttf', 300)
F_DATE = font(WIN + 'segoeui.ttf', 54)
F_NOTE_APP = font(WIN + 'segoeui.ttf', 38)
F_NOTE_TITLE = font(WIN + 'segoeuib.ttf', 46)
F_NOTE_TEXT = font(WIN + 'segoeui.ttf', 44)
F_HINT = font(WIN + 'segoeui.ttf', 40)
F_CAPTION = font(JAKARTA.format('SemiBold'), 44)


def load(name):
    return Image.open(os.path.join(FRAMES, name + '.png')).convert('RGB')


def upload_icon(d, cx, cy, size, color, width=None):
    """Android's stat_sys_upload: an arrow up onto a bar."""
    w = width or max(3, size // 8)
    top, bottom = cy - size * 0.45, cy + size * 0.2
    d.line([(cx, bottom), (cx, top)], fill=color, width=w)
    d.line([(cx - size * 0.3, top + size * 0.3), (cx, top), (cx + size * 0.3, top + size * 0.3)], fill=color, width=w, joint='curve')
    d.line([(cx - size * 0.38, cy + size * 0.42), (cx + size * 0.38, cy + size * 0.42)], fill=color, width=w)


def status_bar(img, time='2:14', uploading=False, dark_text=None):
    d = ImageDraw.Draw(img)
    if dark_text is None:
        px = img.resize((W // 10, 8), Image.BILINEAR).getpixel((W // 20, 3))
        dark_text = (0.299 * px[0] + 0.587 * px[1] + 0.114 * px[2]) > 150
    c = (20, 24, 40) if dark_text else (255, 255, 255)
    y = 36
    d.text((60, y), time, font=F_STATUS, fill=c, anchor='lm')
    if uploading:
        upload_icon(d, 170, y, 40, c, 5)
    # Wi-Fi: a filled quarter-circle fan.
    x = W - 210
    d.pieslice([x - 30, y - 22, x + 30, y + 38], 225, 315, fill=c)
    # Battery.
    bx = W - 150
    d.rounded_rectangle([bx, y - 16, bx + 60, y + 16], radius=7, outline=c, width=4)
    d.rectangle([bx + 7, y - 9, bx + 44, y + 9], fill=c)
    d.rectangle([bx + 62, y - 6, bx + 67, y + 6], fill=c)
    return img


def tap(img, x, y, t):
    """A touch mark at logical (x, y); t in 0..1 is how far into the tap."""
    over = Image.new('RGBA', img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(over)
    r = 70 + 40 * t
    a = int(150 * (1 - t * 0.6))
    cx, cy = x * S, y * S
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(120, 120, 130, a))
    out = img.convert('RGBA')
    out.alpha_composite(over)
    return out.convert('RGB')


def caption(img, text, alpha=1.0):
    over = Image.new('RGBA', img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(over)
    lines = text.split('\n')
    lh = 60
    widths = [d.textlength(l, font=F_CAPTION) for l in lines]
    bw = max(widths) + 90
    bh = lh * len(lines) + 56
    x0 = (W - bw) / 2
    y0 = H - 360 - bh
    d.rounded_rectangle([x0, y0, x0 + bw, y0 + bh], radius=40, fill=(10, 18, 40, int(225 * alpha)))
    for i, l in enumerate(lines):
        d.text((W / 2, y0 + 28 + lh * i + lh / 2), l, font=F_CAPTION, fill=(255, 255, 255, int(255 * alpha)), anchor='mm')
    out = img.convert('RGBA')
    out.alpha_composite(over)
    return out.convert('RGB')


def lock_screen(note_alpha=1.0, time='2:14', swipe=0.0):
    """Android-style lock screen showing Quickie's ongoing notification."""
    img = Image.new('RGB', (W, H))
    top, bottom = (24, 38, 92), (58, 30, 110)
    px = img.load()
    for yy in range(H):
        t = yy / H
        col = tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(3))
        for xx in range(W):
            px[xx, yy] = col
    glow = Image.new('L', (W, H), 0)
    ImageDraw.Draw(glow).ellipse([-300, 1500, 900, 2700], fill=90)
    glow = glow.filter(ImageFilter.GaussianBlur(160))
    img = Image.composite(Image.new('RGB', (W, H), (80, 110, 230)), img, glow)
    d = ImageDraw.Draw(img)
    status_bar(img, time, uploading=True, dark_text=False)
    # Lock icon.
    lx, ly = W / 2, 190
    d.rounded_rectangle([lx - 26, ly - 6, lx + 26, ly + 36], radius=6, fill='white')
    d.arc([lx - 18, ly - 38, lx + 18, ly + 4], 180, 360, fill='white', width=6)
    d.line([(lx - 18, ly - 18), (lx - 18, ly - 4)], fill='white', width=6)
    d.line([(lx + 18, ly - 18), (lx + 18, ly - 4)], fill='white', width=6)
    d.text((W / 2, 520), time, font=F_CLOCK, fill='white', anchor='mm')
    d.text((W / 2, 740), 'Friday, December 11', font=F_DATE, fill=(225, 230, 245), anchor='mm')
    # Notification card.
    over = Image.new('RGBA', img.size, (0, 0, 0, 0))
    od = ImageDraw.Draw(over)
    a = int(255 * note_alpha)
    x0, y0, x1, y1 = 60, 900, W - 60, 1150
    od.rounded_rectangle([x0, y0, x1, y1], radius=56, fill=(245, 246, 252, int(240 * note_alpha)))
    icx, icy = x0 + 90, y0 + 92
    od.ellipse([icx - 44, icy - 44, icx + 44, icy + 44], fill=(43, 109, 246, a))
    upload_icon(od, icx, icy + 2, 46, (255, 255, 255, a), 6)
    od.text((x0 + 166, y0 + 62), 'Quickie • now', font=F_NOTE_APP, fill=(90, 96, 115, a), anchor='lm')
    od.text((x0 + 166, y0 + 122), 'Quickie', font=F_NOTE_TITLE, fill=(20, 24, 40, a), anchor='lm')
    od.text((x0 + 166, y0 + 180), 'Transferring files', font=F_NOTE_TEXT, fill=(60, 66, 85, a), anchor='lm')
    # Bottom: swipe hint.
    od.text((W / 2, H - 150), 'Swipe up to open', font=F_HINT, fill=(230, 235, 250, 220), anchor='mm')
    od.rounded_rectangle([W / 2 - 70, H - 70, W / 2 + 70, H - 60], radius=5, fill=(255, 255, 255, 200))
    img = img.convert('RGBA')
    img.alpha_composite(over)
    img = img.convert('RGB')
    if swipe > 0:
        # Slide the lock screen up off the screen.
        shifted = Image.new('RGB', (W, H), (0, 0, 0))
        shifted.paste(img, (0, -int(H * swipe)))
        return shifted
    return img


class Writer:
    def __init__(self, path):
        os.makedirs(os.path.dirname(path), exist_ok=True)
        self.w = imageio_ffmpeg.write_frames(
            path, (OW, OH), fps=FPS, codec='libx264', quality=8, macro_block_size=2,
            output_params=['-pix_fmt', 'yuv420p', '-movflags', '+faststart'],
        )
        self.w.send(None)
        self.last = None
        self.count = 0

    def frame(self, img):
        out = img.resize((OW, OH), Image.LANCZOS)
        self.w.send(out.tobytes())
        self.last = img
        self.count += 1

    def hold(self, img, seconds):
        out = img.resize((OW, OH), Image.LANCZOS).tobytes()
        for _ in range(round(seconds * FPS)):
            self.w.send(out)
            self.count += 1
        self.last = img

    def fade_to(self, img, seconds=0.25):
        n = max(1, round(seconds * FPS))
        for i in range(1, n + 1):
            self.frame(Image.blend(self.last, img, i / n))

    def close(self):
        self.w.close()


def screen(name, uploading=False, cap=None):
    img = status_bar(load(name), uploading=uploading)
    return caption(img, cap) if cap else img


def with_tap(base, x, y, w, seconds=0.5):
    n = round(seconds * FPS)
    for i in range(n):
        w.frame(tap(base, x, y, i / n))


def main():
    if not os.path.exists(os.path.join(FRAMES, 'v_home.png')):
        sys.exit('Run first: QUICKIE_VIDEO=1 flutter test test/design --update-goldens --plain-name video')
    w = Writer(OUT)

    home = screen('v_home', cap='Send a large transfer: 3 videos, 2.5 GB')
    w.hold(home, 2.2)
    with_tap(home, 119, 168, w)

    sel = screen('v_select', cap='3 videos selected (2.5 GB)')
    w.fade_to(sel)
    w.hold(sel, 1.8)
    with_tap(sel, 717, 805, w)

    to = screen('v_send_to', cap='Pick the phone to send to')
    w.fade_to(to)
    w.hold(to, 1.8)
    with_tap(to, 1136 - 800, 543, w)

    first = True
    for p in [2, 8, 14, 20, 26]:
        s = screen(f'v_send_{p}', uploading=True, cap='Transfer started: the foreground\nservice notification is posted')
        if first:
            w.fade_to(s)
            first = False
        w.hold(s, 0.9)

    # Power button: screen off, then the lock screen.
    black = Image.new('RGB', (W, H), (0, 0, 0))
    black_cap = caption(black.copy(), 'Screen locked (power button)')
    w.fade_to(black, 0.15)
    w.hold(black_cap, 1.2)
    locked_caption = 'Screen is locked. Quickie keeps\nsending in a data sync foreground\nservice; its notification stays shown'
    for i in range(1, 13):
        frame = caption(lock_screen(note_alpha=1.0), locked_caption)
        w.frame(Image.blend(black_cap, frame, i / 12))
    lock = caption(lock_screen(time='2:14'), locked_caption)
    w.hold(lock, 3.0)
    lock2 = caption(lock_screen(time='2:15'), locked_caption)
    w.hold(lock2, 2.5)

    # Unlock: swipe up, back to the transfer, which kept going.
    for i in range(1, 13):
        t = i / 12
        frame = lock_screen(time='2:15', swipe=t * t)
        below = screen('v_send_84', uploading=True)
        mixed = Image.blend(below, frame, 1 - t) if t > 0.5 else frame
        w.frame(mixed)
    for p in [84, 90, 96]:
        s = screen(f'v_send_{p}', uploading=True, cap='Unlocked: the transfer kept running\nwhile the screen was off (84% now)'
                   if p == 84 else 'Unlocked: the transfer kept running\nwhile the screen was off')
        w.fade_to(s, 0.1)
        w.hold(s, 1.1)

    done = screen('v_done', cap='Done. The service stops and its\nnotification goes away')
    w.fade_to(done)
    w.hold(done, 3.2)
    w.close()
    print(f'{OUT}: {w.count} frames, {w.count / FPS:.1f} s')


if __name__ == '__main__':
    main()
