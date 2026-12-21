"""
Render core/visual/kernel.gif: the three-fold closure, turning.

The same figure as kernel.svg: three equal vectors head to tail,
1 + ω + ω² = 0, each with its direction. The whole figure turns one way by a
third of a turn per loop; the last frame runs into the first without a seam.
"""

from PIL import Image, ImageDraw
import math

OUT = 400                 # final size
SS = 4                    # supersampling
S = OUT * SS
cx = cy = S / 2
R = 0.36 * S
LOOP_SEC = 12.0           # a third of a turn per loop
FPS = 20
N_FRAMES = int(LOOP_SEC * FPS)
FRAME_MS = int(1000 / FPS)
COLOR = (107, 115, 146, 255)
STROKE = int(2 * SS)
HEAD = 10 * SS


def vertices(phi):
    return [(cx + R * math.cos(math.radians(a) + phi), cy + R * math.sin(math.radians(a) + phi))
            for a in (-90, 30, 150)]


def arrowhead(p, q):
    mx, my = (p[0] + q[0]) / 2, (p[1] + q[1]) / 2
    dx, dy = q[0] - p[0], q[1] - p[1]
    L = math.hypot(dx, dy)
    ux, uy = dx / L, dy / L
    tip = (mx + ux * HEAD / 2, my + uy * HEAD / 2)
    back = (mx - ux * HEAD / 2, my - uy * HEAD / 2)
    nx, ny = -uy, ux
    w = HEAD * 0.55
    return [(back[0] + nx * w, back[1] + ny * w), tip, (back[0] - nx * w, back[1] - ny * w)]


def round_line(d, pts):
    d.line(pts, fill=COLOR, width=STROKE)
    r = STROKE / 2
    for x, y in pts:
        d.ellipse([x - r, y - r, x + r, y + r], fill=COLOR)


def frame(k):
    phi = (2 * math.pi / 3) * k / N_FRAMES      # clockwise on screen
    im = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    v = vertices(phi)
    round_line(d, v + [v[0]])
    for i in range(3):
        round_line(d, arrowhead(v[i], v[(i + 1) % 3]))
    return im.resize((OUT, OUT), Image.LANCZOS)


def to_paletted(im):
    # transparent GIF: alpha below half becomes the transparent index
    alpha = im.getchannel('A')
    p = im.convert('RGB').convert('P', palette=Image.ADAPTIVE, colors=255)
    mask = alpha.point(lambda a: 255 if a < 128 else 0)
    p.paste(255, mask=mask)
    return p


def main():
    frames = [to_paletted(frame(k)) for k in range(N_FRAMES)]
    frames[0].save('/home/user/Ouroboros/core/visual/kernel.gif', save_all=True,
                   append_images=frames[1:], duration=FRAME_MS, loop=0,
                   transparency=255, disposal=2, optimize=False)
    print(f'wrote kernel.gif: {N_FRAMES} frames @ {FRAME_MS}ms = {LOOP_SEC}s')


if __name__ == '__main__':
    main()
