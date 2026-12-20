"""Redraw XCircuit's 29 toolbar icons as antialiased 32x32 PNGs (alpha).

Each icon is drawn at 8x on a 256 px canvas (coordinates below are in a 0..32
grid) and reduced with LANCZOS.  Usage: make_icons.py <outdir> [size]
"""
import math
import sys
from PIL import Image, ImageDraw, ImageFont

OUT = sys.argv[1]
SIZE = int(sys.argv[2]) if len(sys.argv) > 2 else 32
SS = 8                      # supersampling
U = SIZE * SS / 32.0        # pixels per grid unit on the big canvas

K = (20, 20, 24, 255)       # ink
DK = (60, 60, 66, 255)
G = (40, 160, 50, 255)
B = (30, 80, 225, 255)
LB = (90, 170, 255, 255)
R = (225, 30, 25, 255)
Y = (255, 226, 0, 255)
T = (222, 184, 135, 255)
TD = (140, 100, 55, 255)
GR = (170, 170, 176, 255)
LG = (222, 222, 226, 255)
W = (255, 255, 255, 255)
CY = (0, 215, 235, 255)
OR = (245, 170, 40, 255)

TNR_B = 'C:/Windows/Fonts/timesbd.ttf'
TNR_I = 'C:/Windows/Fonts/timesi.ttf'
TNR_BI = 'C:/Windows/Fonts/timesbi.ttf'
ARIAL_B = 'C:/Windows/Fonts/arialbd.ttf'


class Canvas:
    def __init__(self):
        n = int(SIZE * SS)
        self.im = Image.new('RGBA', (n, n), (0, 0, 0, 0))
        self.d = ImageDraw.Draw(self.im)

    def p(self, pts):
        return [(x * U, y * U) for x, y in pts]

    def line(self, pts, w=1.6, c=K, joint='curve'):
        self.d.line(self.p(pts), fill=c, width=max(1, int(w * U)), joint=joint)
        r = w * U / 2
        for x, y in self.p([pts[0], pts[-1]]):
            self.d.ellipse([x - r, y - r, x + r, y + r], fill=c)

    def poly(self, pts, fill=None, outline=None, w=1.2):
        self.d.polygon(self.p(pts), fill=fill)
        if outline:
            self.line(list(pts) + [pts[0]], w, outline)

    def rect(self, x0, y0, x1, y1, fill=None, outline=None, w=1.6):
        if fill:
            self.d.rectangle([x0 * U, y0 * U, x1 * U, y1 * U], fill=fill)
        if outline:
            self.line([(x0, y0), (x1, y0), (x1, y1), (x0, y1), (x0, y0)], w, outline, 'curve')

    def ellipse(self, x0, y0, x1, y1, fill=None, outline=None, w=1.6):
        self.d.ellipse([x0 * U, y0 * U, x1 * U, y1 * U], fill=fill,
                       outline=outline, width=max(1, int(w * U)))

    def arc(self, cx, cy, r, a0, a1, w=1.8, c=K):
        self.d.arc([(cx - r) * U, (cy - r) * U, (cx + r) * U, (cy + r) * U],
                   a0, a1, fill=c, width=max(1, int(w * U)))

    def arrow(self, x0, y0, x1, y1, c=B, w=1.6, head=5.0):
        ang = math.atan2(y1 - y0, x1 - x0)
        bx, by = x1 - head * 0.8 * math.cos(ang), y1 - head * 0.8 * math.sin(ang)
        self.line([(x0, y0), (bx, by)], w, c)
        hw = head * 0.55
        self.poly([(x1, y1),
                   (bx + hw * math.sin(ang), by - hw * math.cos(ang)),
                   (bx - hw * math.sin(ang), by + hw * math.cos(ang))], fill=c)

    def star(self, cx, cy, r, fill=K, inner=0.42):
        pts = []
        for i in range(10):
            a = -math.pi / 2 + i * math.pi / 5
            rr = r if i % 2 == 0 else r * inner
            pts.append((cx + rr * math.cos(a), cy + rr * math.sin(a)))
        self.poly(pts, fill=fill)

    def text(self, x, y, s, size, font=TNR_B, fill=K, anchor='mm'):
        f = ImageFont.truetype(font, int(size * U))
        self.d.text((x * U, y * U), s, font=f, fill=fill, anchor=anchor)

    def save(self, name):
        out = self.im.resize((SIZE, SIZE), Image.LANCZOS)
        out.save(f'{OUT}/{name}.png')


def new():
    return Canvas()


def pointer(c, x=22, y=4):
    """the small blue 'click here' arrow used by the drawing tools"""
    c.arrow(x + 5, y + 5, x, y, B, 1.4, 4.6)


# ---------------------------------------------------------------- tools
def pn():
    c = new()
    # hand: palm + four fingers + thumb
    pal = [(9, 28), (8, 20), (5.5, 14.5), (7.5, 13), (10, 16.5), (10, 6), (13, 6),
           (13, 14), (13.5, 4.5), (16.5, 4.5), (16.5, 14), (17.5, 5.5), (20.5, 5.5),
           (20.5, 15), (21.5, 8), (24.5, 8), (24.5, 20), (22.5, 28)]
    c.poly(pal, fill=T, outline=TD, w=1.0)
    c.save('pn')


def wire():
    c = new()
    c.line([(4, 26), (15, 22), (6, 14), (20, 9)], 2.0, K)
    for x, y in [(4, 26), (20, 9)]:
        c.ellipse(x - 1.7, y - 1.7, x + 1.7, y + 1.7, fill=K)
    pointer(c, 22, 3)
    c.save('w')


def box():
    c = new()
    c.rect(4, 9, 24, 28, outline=K, w=2.2)
    pointer(c, 22, 2)
    c.save('b')


def arc():
    c = new()
    c.ellipse(3, 8, 25, 30, outline=K, w=2.0)
    c.line([(14, 19), (22, 24)], 1.4, G)
    c.ellipse(12.5, 17.5, 15.5, 20.5, fill=G)
    pointer(c, 23, 2)
    c.save('a')


def spline():
    c = new()
    pts = []
    for i in range(41):
        t = i / 40.0
        x = (1 - t) ** 3 * 6 + 3 * (1 - t) ** 2 * t * 6 + 3 * (1 - t) * t * t * 26 + t ** 3 * 26
        y = (1 - t) ** 3 * 26 + 3 * (1 - t) ** 2 * t * 3 + 3 * (1 - t) * t * t * 29 + t ** 3 * 6
        pts.append((x, y))
    c.line([(6, 26), (6, 12)], 1.0, G)
    c.line([(26, 6), (26, 20)], 1.0, G)
    c.line(pts, 2.2, K)
    for x, y in [(6, 26), (26, 6)]:
        c.ellipse(x - 1.8, y - 1.8, x + 1.8, y + 1.8, fill=K)
    for x, y in [(6, 12), (26, 20)]:
        c.rect(x - 1.5, y - 1.5, x + 1.5, y + 1.5, fill=G)
    c.save('s')


def text():
    c = new()
    c.text(15, 17, 'A', 30, TNR_B, K)
    c.rect(27.2, 3, 29.2, 29, fill=G)
    c.save('t')


def move():
    c = new()
    c.star(10, 10, 8, (178, 178, 188, 255))
    c.arrow(14, 12, 22, 20, DK, 1.4, 4.2)
    c.star(21, 22, 8.2, K)
    c.save('mv')


def copy_():
    c = new()
    c.star(9, 9, 7.5, K)
    c.star(22, 23, 7.5, K)
    c.arc(18, 11, 6, 200, 70, 1.6, R)
    c.arrow(21.5, 15.5, 22.5, 14, R, 1.6, 4.5)
    c.save('cp')


def edit():
    c = new()
    # dashed square with a blue pointer: select / edit
    for (a, b) in [((5, 5), (12, 5)), ((15, 5), (22, 5)), ((5, 5), (5, 12)), ((5, 15), (5, 22)),
                   ((27, 9), (27, 16)), ((27, 19), (27, 27)), ((9, 27), (16, 27)), ((19, 27), (27, 27))]:
        c.line([a, b], 2.0, K)
    c.arrow(25, 7, 13, 19, B, 1.8, 6)
    c.save('e')


def delete():
    c = new()
    # scissors: two crossed blades (tips up-right), a ring handle for each
    # blade at the lower left, a pivot screw, and red cut marks past the tips
    px, py = 14.5, 15.5
    th, half = math.radians(-45), math.radians(20)
    SILVER = (214, 217, 226, 255)

    def d(a, r):
        return px + r * math.cos(a), py + r * math.sin(a)

    blades = []
    for a in (th - half, th + half):
        tip = d(a, 13.8)
        nx, ny = -math.sin(a), math.cos(a)
        base1 = (px + nx * 2.7 + math.cos(a) * -2, py + ny * 2.7 + math.sin(a) * -2)
        base2 = (px - nx * 2.7 + math.cos(a) * -2, py - ny * 2.7 + math.sin(a) * -2)
        blades.append((a, [base1, tip, base2]))
        ring = d(a + math.pi, 11.5)
        c.line([d(a + math.pi, 3.0), d(a + math.pi, 8.0)], 2.4, DK)       # shank
        c.ellipse(ring[0] - 3.4, ring[1] - 3.4, ring[0] + 3.4, ring[1] + 3.4,
                  outline=K, w=2.3)
    for a, tri in blades:
        c.poly(tri, fill=SILVER, outline=DK, w=1.3)
    c.ellipse(px - 1.7, py - 1.7, px + 1.7, py + 1.7, fill=W, outline=K, w=1.2)
    mx, my = d(th, 11.0)
    for da in (-38, 0, 38):
        a = th + math.radians(da)
        c.line([(mx + 4.0 * math.cos(a), my + 4.0 * math.sin(a)),
                (mx + 7.0 * math.cos(a), my + 7.0 * math.sin(a))], 1.7, R)
    c.save('d2')


def rotate(cw=True):
    c = new()
    cx, cy, r = 16, 16.5, 9.5
    S, E = 125, 352                      # arc start/end (deg, clockwise from 3 o'clock)
    c.arc(cx, cy, r, S, E - 4, 3.0, B)
    th = math.radians(E)
    px, py = cx + r * math.cos(th), cy + r * math.sin(th)      # arc end point
    tx, ty = -math.sin(th), math.cos(th)                       # clockwise tangent
    nx, ny = math.cos(th), math.sin(th)                        # outward normal
    tip = (px + tx * 6.0, py + ty * 6.0)
    c.poly([tip, (px + nx * 4.6, py + ny * 4.6), (px - nx * 4.6, py - ny * 4.6)], fill=B)
    c.ellipse(cx - 1.6, cy - 1.6, cx + 1.6, cy + 1.6, fill=GR)
    if not cw:
        c.im = c.im.transpose(Image.FLIP_LEFT_RIGHT)
    c.save('cw' if cw else 'ccw')


def shape(c, x, y, w=10, h=10, flip='none', fillc=Y):
    pts = [(0, 0), (w * 0.55, 0), (w, h * 0.3), (w, h * 0.7), (w * 0.55, h), (0, h), (w * 0.2, h * 0.5)]
    out = []
    for px, py in pts:
        if flip in ('x', 'xy'):
            px = w - px
        if flip in ('y', 'xy'):
            py = h - py
        out.append((x + px, y + py))
    c.poly(out, fill=fillc, outline=R, w=1.6)


def flipx():
    c = new()
    shape(c, 3, 3, 12, 11)
    shape(c, 17, 19, 12, 11, 'x')
    c.arc(21, 12, 6, 250, 30, 1.6, B)
    c.arrow(25, 14, 26, 17, B, 1.6, 4.4)
    c.save('fx')


def flipy():
    c = new()
    shape(c, 3, 3, 12, 11)
    shape(c, 17, 19, 12, 11, 'y')
    c.arc(21, 12, 6, 250, 30, 1.6, B)
    c.arrow(25, 14, 26, 17, B, 1.6, 4.4)
    c.save('fy')


def resize():
    c = new()
    shape(c, 3, 3, 9, 8)
    shape(c, 13, 14, 16, 15)
    c.arc(20, 10, 6, 250, 30, 1.6, B)
    c.arrow(24, 12, 25, 15, B, 1.6, 4.4)
    c.save('r')


def push():
    c = new()
    c.poly([(11, 3), (21, 3), (21, 14), (27, 14), (16, 29), (5, 14), (11, 14)], fill=B)
    c.poly([(5, 14), (27, 14), (16, 29)], fill=LB)
    c.rect(1, 14.2, 31, 15.4, fill=K)
    c.save('pu2')


def pop():
    c = new()
    c.poly([(11, 29), (21, 29), (21, 18), (27, 18), (16, 3), (5, 18), (11, 18)], fill=LB)
    c.poly([(5, 18), (27, 18), (16, 3)], fill=B)
    c.rect(1, 16.6, 31, 17.8, fill=K)
    c.save('po2')


def book(c, x, y, w, h, page=GR, edge=None, lines=True):
    if edge:
        c.rect(x - 1.2, y - 1.2, x + w + 1.2, y + h + 1.2, fill=edge)
    c.rect(x, y, x + w / 2 - 0.3, y + h, fill=page, outline=K, w=1.0)
    c.rect(x + w / 2 + 0.3, y, x + w, y + h, fill=page, outline=K, w=1.0)
    if lines:
        n = max(3, int(h / 3.2))
        for i in range(n):
            yy = y + 2 + i * (h - 3) / n
            c.line([(x + 2, yy), (x + w / 2 - 2, yy)], 0.8, K)
            c.line([(x + w / 2 + 2, yy), (x + w - 2, yy)], 0.8, K)
    c.rect(x - 0.2, y + h, x + w + 0.2, y + h + 2.2, fill=OR)


def make_obj():
    c = new()
    c.star(9, 9, 7, K)
    c.arc(17, 12, 6, 200, 60, 1.5, R)
    c.arrow(21, 16, 22.5, 13.5, R, 1.5, 4.2)
    book(c, 11, 18, 18, 9, GR)
    c.save('mk')


def path(c, parts, ink=K, fill=Y, w=3.6):
    for pts in parts:
        c.line(pts, w + 1.8, ink)
    for pts in parts:
        c.line(pts, w, fill)


def join():
    c = new()
    c.rect(0.5, 0.5, 31.5, 31.5, fill=(180, 240, 70, 255), outline=K, w=1.0)
    path(c, [[(6, 25), (13, 18), (13, 10)], [(13, 10), (22, 8), (26, 18)]])
    for x, y in [(13, 10)]:
        c.rect(x - 2.2, y - 2.2, x + 2.2, y + 2.2, fill=K)
    c.save('pz')


def unjoin():
    c = new()
    c.rect(0.5, 0.5, 31.5, 31.5, fill=(180, 240, 70, 255), outline=K, w=1.0)
    path(c, [[(5, 26), (11, 20), (11, 14)], [(17, 10), (23, 8), (27, 18)]], K, K, 3.6)
    c.rect(9, 11.5, 13, 15.5, fill=K)
    c.rect(15, 7, 19, 11, fill=K)
    c.save('uj')


def color():
    c = new()
    c.rect(2, 2, 16, 16, fill=R)
    c.rect(16, 2, 30, 16, fill=B)
    c.rect(2, 16, 16, 30, fill=Y)
    c.rect(16, 16, 30, 30, fill=(0, 220, 0, 255))
    c.rect(2, 2, 30, 30, outline=K, w=2.6)
    c.save('co')


def border():
    c = new()
    c.rect(2, 2, 30, 30, outline=R, w=2.6)
    c.line([(5, 8), (27, 8)], 2.0, K)
    for x in (5, 12, 19):
        c.line([(x, 16), (x + 4.5, 16)], 2.2, K)
    for x in (6, 11.5, 17, 22.5):
        c.rect(x, 22.5, x + 2.4, 25, fill=K)
    c.save('bd')


def fill():
    c = new()
    c.rect(2, 2, 30, 30, fill=W)
    # checker (left), dots (top right), stripes (bottom right)
    for i in range(5):
        for j in range(5):
            if (i + j) % 2 == 0:
                c.rect(4 + i * 2.4, 4 + j * 2.4, 4 + (i + 1) * 2.4, 4 + (j + 1) * 2.4, fill=K)
    for i in range(4):
        for j in range(3):
            c.ellipse(18 + i * 3 - 0.7, 5 + j * 3 - 0.7, 18 + i * 3 + 0.7, 5 + j * 3 + 0.7, fill=K)
    for j in range(4):
        c.rect(4, 19 + j * 2.8, 28, 19 + j * 2.8 + 1.4, fill=K)
    c.rect(2, 2, 30, 30, outline=R, w=2.6)
    c.save('fi')


def params():
    c = new()
    c.rect(1, 1, 16, 16, fill=K)
    c.rect(16, 1, 31, 16, fill=R)
    c.rect(1, 16, 16, 31, fill=R)
    c.rect(16, 16, 31, 31, fill=B)
    c.text(8.5, 9.5, 'A', 14, TNR_B, W)
    c.text(24, 9, 'B', 12, TNR_B, (255, 235, 235, 255))
    c.text(8.5, 24, 'A', 12, TNR_B, (255, 235, 235, 255))
    c.text(23.5, 24, 'B', 14, TNR_B, W)
    c.save('pm')


def pages():
    c = new()
    c.rect(1.5, 1.5, 30.5, 30.5, fill=LG, outline=(70, 130, 190, 255), w=2.4)
    c.text(16, 17.5, 'P', 27, TNR_B, R)
    c.save('pa')


def lib(name, page, edge):
    c = new()
    book(c, 3, 4, 26, 20, page, edge)
    c.save(name)


def zoomout():
    c = new()
    c.ellipse(13.5, 13.5, 18.5, 18.5, fill=GR)
    for a, b in [((4, 4), (12, 12)), ((28, 4), (20, 12)), ((4, 28), (12, 20)), ((28, 28), (20, 20))]:
        c.arrow(b[0], b[1], a[0], a[1], K, 1.7, 5.6)
    c.save('z4')


def zoomin():
    c = new()
    c.ellipse(13.5, 13.5, 18.5, 18.5, fill=GR)
    for a, b in [((4, 4), (11.5, 11.5)), ((28, 4), (20.5, 11.5)), ((4, 28), (11.5, 20.5)), ((28, 28), (20.5, 20.5))]:
        c.arrow(a[0], a[1], b[0], b[1], K, 1.7, 5.6)
    c.save('z5')


def info():
    c = new()
    c.rect(1, 1, 31, 31, fill=(0, 20, 220, 255))
    c.text(16, 17, 'i', 28, TNR_BI, W)
    c.save('i')


for fn in (pn, wire, box, arc, spline, text, move, copy_, edit, delete, flipx, flipy,
           resize, push, pop, make_obj, join, unjoin, color, border, fill, params,
           pages, zoomout, zoomin, info):
    fn()
rotate(True)
rotate(False)
lib('li', GR, CY)
lib('yp', (255, 205, 60, 255), None)
lib('pl', (60, 190, 255, 255), CY)
print('icons written to', OUT)
