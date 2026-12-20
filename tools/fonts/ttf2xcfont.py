#!/usr/bin/env python
"""Convert TrueType fonts to XCircuit vector fonts (.lps glyph library + .xfe).

Usage: ttf2xcfont.py <ttf-folder> <out-folder> [--preview preview.png]

Every glyph becomes one or more filled XCircuit paths.  A path is one closed
chain, so a glyph with holes (O, A, B, ...) is joined to its holes with a
zero-width "bridge" that is walked out and back; the hole stays open when filled.
The encoding (which character sits in which slot) is taken from the stock
times_roman.xfe next to the output files, so nothing outside this repo is used.
Needs: fontTools (pip install fonttools); Pillow only for --preview.
"""
import sys, os, re, math
from fontTools.ttLib import TTFont
from fontTools.pens.recordingPen import DecomposingRecordingPen
from fontTools.pens.basePen import decomposeQuadraticSegment
from fontTools import agl

CAP = 260          # cap height in file units; xfe says "scale: 0.1" => cap 26, like the stock fonts
FILL = 248         # FILLSOLID(224)+FILLED(16)+NOBORDER(8), closed
EXTRA = {'ordfem': 0xAA, 'ordmasc': 0xBA, 'onesup': 0xB9, 'sset': 0xDF,
         'osl': 0xF8, 'lslash': 0x142, 'Lslash': 0x141}

# (family, style) -> source file ; style: R, B, I, BI
SETS = [
    ('XCSans',        'LiberationSans-%s.ttf',  dict(R='Regular', B='Bold', I='Italic', BI='BoldItalic')),
    ('XCSerif',       'LiberationSerif-%s.ttf', dict(R='Regular', B='Bold', I='Italic', BI='BoldItalic')),
    ('Cousine',       'Cousine-%s.ttf',         dict(R='Regular', B='Bold', I='Italic', BI='BoldItalic')),
    ('DejaVu-Sans',   'DejaVuSans%s.ttf',       dict(R='', B='-Bold', I='-Oblique', BI='-BoldOblique')),
    ('AVHershey-Simplex', 'AVHersheySimplex%s.ttf', dict(R='Medium', B='Heavy', I='MediumItalic', BI='HeavyItalic')),
]
SUFFIX = dict(R='', B='-Bold', I='-Italic', BI='-BoldItalic')
WEIGHT = dict(R='normal', B='bold', I='normal', BI='bold')
SHAPE = dict(R='normal', B='normal', I='italic', BI='italic')


def stock_encoding(xfe):
    names = []
    started = False
    for line in open(xfe, encoding='latin-1'):
        if line.startswith('encoding:'):
            started = True; continue
        if started:
            if line.startswith(('derived', 'name', '%')) or not line.strip():
                if names: break
                continue
            names += [t.split('::', 1)[1] for t in line.split()]
    assert len(names) == 256, len(names)
    return names


def codepoint(name):
    if name == 'nullchar':
        return None
    if name in EXTRA:
        return EXTRA[name]
    u = agl.toUnicode(name)
    return ord(u[0]) if u and len(u) == 1 else None


# ---------------------------------------------------------------- outlines
def contours_of(font, gname, scale):
    """-> list of contours; contour = (start, [seg]); seg = ('L',p) | ('C',c1,c2,p)"""
    gs = font.getGlyphSet()
    pen = DecomposingRecordingPen(gs)
    gs[gname].draw(pen)
    out, cur, start, last = [], None, None, None
    S = lambda p: (p[0] * scale, p[1] * scale)
    for op, args in pen.value:
        if op == 'moveTo':
            start = last = S(args[0]); cur = []
        elif op == 'lineTo':
            last = S(args[0]); cur.append(('L', last))
        elif op == 'qCurveTo':
            if args[-1] is None:             # contour made only of off-curve points
                pts = [S(p) for p in args[:-1]]
                start = last = ((pts[-1][0] + pts[0][0]) / 2, (pts[-1][1] + pts[0][1]) / 2)
                cur = []
                pts = pts + [start]
            else:
                pts = [S(p) for p in args]
            for c, e in decomposeQuadraticSegment(pts):
                p0 = last
                c1 = (p0[0] + 2 / 3 * (c[0] - p0[0]), p0[1] + 2 / 3 * (c[1] - p0[1]))
                c2 = (e[0] + 2 / 3 * (c[0] - e[0]), e[1] + 2 / 3 * (c[1] - e[1]))
                cur.append(('C', c1, c2, e)); last = e
        elif op == 'curveTo':
            c1, c2, e = (S(p) for p in args)
            cur.append(('C', c1, c2, e)); last = e
        elif op in ('closePath', 'endPath'):
            if cur:
                if last != start:
                    cur.append(('L', start))
                out.append((start, cur))
            cur = None
    return out


def flatten(c):
    start, segs = c
    pts, p0 = [start], start
    for s in segs:
        if s[0] == 'L':
            pts.append(s[1]); p0 = s[1]
        else:
            _, c1, c2, e = s
            for i in range(1, 9):
                t = i / 8; u = 1 - t
                pts.append((u**3*p0[0] + 3*u*u*t*c1[0] + 3*u*t*t*c2[0] + t**3*e[0],
                            u**3*p0[1] + 3*u*u*t*c1[1] + 3*u*t*t*c2[1] + t**3*e[1]))
            p0 = e
    return pts


def area(pts):
    return 0.5 * sum(pts[i][0]*pts[(i+1) % len(pts)][1] - pts[(i+1) % len(pts)][0]*pts[i][1]
                     for i in range(len(pts)))


def inside(pt, poly):
    x, y, n, r = pt[0], pt[1], len(poly), False
    for i in range(n):
        a, b = poly[i], poly[(i+1) % n]
        if (a[1] > y) != (b[1] > y) and x < (b[0]-a[0]) * (y-a[1]) / (b[1]-a[1]) + a[0]:
            r = not r
    return r


def reverse(c):
    start, segs = c
    pts = [start] + [s[-1] for s in segs]
    rev = []
    for i in range(len(segs) - 1, -1, -1):
        s = segs[i]; prev = pts[i]
        rev.append(('L', prev) if s[0] == 'L' else ('C', s[2], s[1], prev))
    return (pts[-1], rev)


def islands(conts):
    """group contours -> [(outer, [holes])]"""
    polys = [flatten(c) for c in conts]
    depth, parent = [], []
    for i, c in enumerate(conts):
        cont = [j for j in range(len(conts)) if j != i and inside(polys[i][0], polys[j])]
        depth.append(len(cont))
        parent.append(max(cont, key=lambda j: len(
            [k for k in range(len(conts)) if k != j and inside(polys[j][0], polys[k])]), default=None) if cont else None)
    res = []
    for i, c in enumerate(conts):
        if depth[i] % 2 == 0:
            holes = [conts[j] for j in range(len(conts)) if depth[j] % 2 == 1 and parent[j] == i]
            ar = area(polys[i])
            fixed = []
            for h in holes:
                if area(flatten(h)) * ar > 0:       # same winding as outer -> reverse
                    h = reverse(h)
                fixed.append(h)
            res.append((c, fixed))
    return res


def join(outer, holes):
    """one closed chain: outer contour with every hole spliced in through a bridge"""
    start, segs = outer
    verts = [start] + [s[-1] for s in segs]          # verts[k] = point before segs[k]
    plan = {}                                        # outer vertex index -> [hole chain]
    for h in holes:
        best = None
        for k in range(len(verts) - 1):
            for hi, hp in enumerate([h[0]] + [s[-1] for s in h[1][:-1]]):
                d = (verts[k][0]-hp[0])**2 + (verts[k][1]-hp[1])**2
                if best is None or d < best[0]:
                    best = (d, k, hi)
        _, k, hi = best
        hstart, hsegs = h
        hv = [hstart] + [s[-1] for s in hsegs]
        rot = hsegs[hi:] + hsegs[:hi]                # begin walking at hole vertex hi
        hp = hv[hi]
        chain = [('L', hp)] + rot + [('L', verts[k])]
        plan.setdefault(k, []).append(chain)
    chain = []
    for k, s in enumerate(segs):
        for ch in plan.get(k, []):
            chain += ch
        chain.append(s)
    first = []
    # holes bridged at vertex 0 are walked right after the moveto (k == 0 handled above)
    return start, chain


def emit_path(start, chain):
    r = lambda v: int(round(v))
    lines = ['%d %d beginpath' % (r(start[0]), r(start[1]))]
    run = []
    def flush():
        # short lines only: XCircuit's reader splits long lines in 150-char chunks
        while run:
            part, run[:] = run[:12], run[12:]
            lines.append(' '.join('%d %d' % p for p in part) + ' %d polyc' % len(part))
    for s in chain:
        if s[0] == 'L':
            run.append((r(s[1][0]), r(s[1][1])))
        else:
            flush()
            lines.append('%d %d %d %d %d %d curveto' % tuple(r(v) for p in s[1:] for v in p))
    flush()
    lines.append('%d 1.00 endpath' % FILL)
    return lines


# ---------------------------------------------------------------- font files
NULLCHAR = ['% 0 0 24 32 bbox', 'begingate', '0  1.00 0 0 0 32 24 32 24 0 4 polygon', 'endgate']


def build(ttf, prefix, enc, upm_cap=CAP):
    font = TTFont(ttf)
    cmap = font.getBestCmap()
    hmtx = font['hmtx']
    gs = font.getGlyphSet()
    cap = getattr(font['OS/2'], 'sCapHeight', 0) or 0
    if not cap:
        pen = DecomposingRecordingPen(gs); gs[cmap[ord('H')]].draw(pen)
        ys = [p[1] for op, a in pen.value for p in a if p]
        cap = max(ys)
    scale = upm_cap / cap
    glyphs, seen = {}, {}
    for slot, name in enumerate(enc):
        cp = codepoint(name)
        if cp is None or cp not in cmap or name in glyphs:
            continue
        gname = cmap[cp]
        adv = int(round(hmtx[gname][0] * scale))
        try:
            isl = islands(contours_of(font, gname, scale))
        except Exception as e:
            print('   skip', name, e); continue
        body, xs, ys = [], [], []
        for outer, holes in isl:
            st, ch = join(outer, holes)
            body += emit_path(st, ch)
            for p in flatten(outer):
                xs.append(p[0]); ys.append(p[1])
        if body:
            lly, h = int(math.floor(min(ys))), int(math.ceil(max(ys) - min(ys)))
        else:
            lly, h = 0, upm_cap
        glyphs[name] = ['%% 0 %d %d %d bbox' % (lly, max(adv, 1), h), 'begingate'] + body + ['endgate']
    return glyphs, scale


def write_lps(path, prefix, glyphs):
    with open(path, 'w', newline='\n') as f:
        f.write('%%! PostScript set of library objects for XCircuit\n%%  Library name is: %s\n'
                '%%  Version: 2.0\n%%\n%%\n\n%% XCircuitLib library built-in objects\n' % prefix)
        f.write('/%s::nullchar {\n%s\n} def\n\n' % (prefix, '\n'.join(NULLCHAR)))
        for name, body in glyphs.items():
            f.write('/%s::%s {\n%s\n} def\n\n' % (prefix, name, '\n'.join(body)))
        f.write('% EndLib\n')


def write_xfe(path, psname, fname, family, style, prefix, enc, glyphs, scale_note):
    with open(path, 'w', newline='\n') as f:
        f.write('%% XCircuit Font encoding (XFE) file\nname:     %s\nfile:     %s\nfamily:   %s\n'
                'weight:   %s\nshape:    %s\ntype:     drawn\nscale:    0.1\nencoding: Standard\n'
                % (psname, fname, family, WEIGHT[style], SHAPE[style]))
        slots = ['%s::%s' % (prefix, n if n in glyphs else 'nullchar') for n in enc]
        for i in range(0, 256, 6):
            f.write(' '.join(slots[i:i+6]) + ' \n')


def main():
    src, out = sys.argv[1], sys.argv[2]
    enc = stock_encoding(os.path.join(out, 'times_roman.xfe'))
    made = []
    n = 0
    for family, pat, styles in SETS:
        for st in ('R', 'B', 'I', 'BI'):
            ttf = os.path.join(src, pat % styles[st])
            if not os.path.exists(ttf):
                print('missing', ttf); continue
            n += 1
            prefix = 'X%02d' % n
            base = (family + SUFFIX[st]).lower().replace('-', '_')
            glyphs, scale = build(ttf, prefix, enc)
            write_lps(os.path.join(out, base + '.lps'), prefix, glyphs)
            write_xfe(os.path.join(out, base + '.xfe'), family + SUFFIX[st], base + '.lps',
                      family, st, prefix, enc, glyphs, scale)
            made.append(base + '.xfe')
            print('%-28s %3d glyphs  scale %.4f' % (base, len(glyphs), scale))
    with open(os.path.join(out, 'extra_fonts.txt'), 'w', newline='\n') as f:
        f.write('\n'.join(made) + '\n')


if __name__ == '__main__':
    main()
