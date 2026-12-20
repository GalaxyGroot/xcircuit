"""Win64 / modern-GCC fixes for XCircuit 3.10.46, applied to a scratch COPY."""
import sys

R = sys.argv[1]


def patch(name, pairs):
    p = f'{R}/{name}'
    s = open(p, encoding='latin-1', newline='').read()
    for old, new in pairs:
        assert s.count(old) == 1, (name, old[:60], s.count(old))
        s = s.replace(old, new)
    open(p, 'w', encoding='latin-1', newline='').write(s)
    print('patched', name)


# 1. prototypes for the functions w32x11.c implements (they were implicitly
#    declared 'int' -- fatal on Win64 where they return pointers/handles)
patch('tkwin32.h', [(
    'extern XFontStruct* XLoadQueryFont(Display *dpy, char *fontname);\n',
    '''extern XFontStruct* XLoadQueryFont(Display *dpy, char *fontname);

/* --- Win64 build: prototypes for the emulation layer in w32x11.c --- */
#include <process.h>
int XClearArea(Display *dpy, Window w, int x, int y, unsigned int width, unsigned int height, Bool exposures);
Pixmap XCreatePixmap(Display *dpy, Drawable d, unsigned int width, unsigned int height, unsigned int depth);
int XFreePixmap(Display *dpy, Pixmap pix);
int XTextWidth(XFontStruct *font, char *string, int len);
int XDrawString(Display *dpy, Drawable d, GC gc, int x, int y, char *string, int len);
Bool XCheckWindowEvent(Display *dpy, Window w, long event_mask, XEvent *event);
Cursor XCreateFontCursor(Display *dpy, unsigned int shape);
void XDefineCursor_TkW32(Display *dpy, Window w, Cursor c);
Cursor CreateW32Cursor(Tcl_Interp *interp, Tk_Window w, unsigned char *src, unsigned char *mask, int width, int height, int xhot, int yhot, Tk_Uid fg, Tk_Uid bg);
int XRecolorCursor(Display *dpy, Cursor cursor, XColor *foreground, XColor *background);
Status XAllocNamedColor(Display *dpy, Colormap cm, char *cname, XColor *screen_return, XColor *exact_return);
Status XLookupColor_TkW32(Display *dpy, Colormap cmap, const char *name, XColor *cvcolor, XColor *cvexact);
int XQueryColors_TkW32(Display *dpy, Colormap cmap, XColor *colors, int ncolors);
Bool XQueryPointer_TkW32(Display *dpy, Window w, Window *root_return, Window *child_return, int *root_x, int *root_y, int *win_x, int *win_y, unsigned int *mask);
Colormap XCopyColormapAndFree(Display *dpy, Colormap cmap);
char *XDisplayString(Display *dpy);
char *XKeysymToString_TkW32(KeySym ks);
extern HWND Tk_GetHWND(Window w);
''')])

# 2. X input-method (XIM) and Xrm resource calls do not exist on Windows
patch('events.c', [(
    '''   if (event->keycode != 0) {\t\t/* Only for actual key events */
''', '''#ifndef XC_WIN32
   if (event->keycode != 0) {\t\t/* Only for actual key events */
'''), (
    '''\t\tkeywstate = utf8enc;
\t}
   }
''', '''\t\tkeywstate = utf8enc;
\t}
   }
#endif /* !XC_WIN32 */
'''), (
    '''\t SelectObject(hdc, Tk_GetHWND(areawin->window));''',
    '''\t SelectObject(hdc, (HGDIOBJ)Tk_GetHWND(areawin->window));''')])

patch('xcircuit.c', [(
    '''    XrmDatabase  db;
    XrmValue\tval;
    char *resource_manager;
    char *type, *var;

    XrmInitialize();''', '''#ifndef XC_WIN32
    XrmDatabase  db;
    XrmValue\tval;
    char *resource_manager;
    char *type, *var;

    XrmInitialize();'''), (
    '''    x = DisplayWidth(dpy, DefaultScreen(dpy));
    xmm = DisplayWidthMM(dpy, DefaultScreen(dpy));''',
    '''#endif /* !XC_WIN32 */
    x = DisplayWidth(dpy, DefaultScreen(dpy));
    xmm = DisplayWidthMM(dpy, DefaultScreen(dpy));''')])

# 3. mktemp() returns a pointer, not a descriptor
patch('files.c', [(
    '         fd = mktemp(template);\n',
    '         mktemp(template);\n'
    '         fd = _open(template, _O_CREAT | _O_EXCL | _O_RDWR, 0600);\n')])
patch('render.c', [(
    '   tfd = mktemp(file_in + 1);\n',
    '   mktemp(file_in + 1);\n'
    '   tfd = _open(file_in + 1, _O_CREAT | _O_EXCL | _O_RDWR, 0600);\n')])

# 4. HANDLE -> descriptor needs an explicit integer cast on Win64
patch('ngspice.c', [
    ('_open_osfhandle(tmp, _O_RDONLY)', '_open_osfhandle((intptr_t)tmp, _O_RDONLY)'),
    ('_open_osfhandle(tmp, _O_WRONLY)', '_open_osfhandle((intptr_t)tmp, _O_WRONLY)')])

# 5. Tk events delivered inside GUI_init() (while the window maps) can run Tcl
#    handlers that call "xcircuit::library" BEFORE post_initialize() has created
#    the library pages -> NULL dereference.  Treat "no libraries yet" as empty.
patch('tclxcircuit.c', [(
    '''   result = ParseLibArguments(interp, objc, objv, &nidx, &libnum);
   if ((result != TCL_OK) || (nidx < 0)) return result;
   else if ((objc - nidx) > 5) {''',
    '''   if (xobjs.libtop == NULL) return TCL_OK;	/* too early: no libraries yet */
   result = ParseLibArguments(interp, objc, objv, &nidx, &libnum);
   if ((result != TCL_OK) || (nidx < 0)) return result;
   else if ((objc - nidx) > 5) {''')])

# 6. GUI_init() maps the drawing window and pumps events BEFORE it stores
#    newwin->window; the first <Configure>/<Expose> then reaches the resize /
#    redraw handlers with an uninitialised window id (garbage -> Tk_GetPixmap
#    crash).  Zero it on creation and ignore those early events.
patch('tclxcircuit.c', [(
    '''      newwin = create_new_window();
      sprintf(winpath, "%s.mainframe.mainarea.sbleft", xctopwin);''',
    '''      newwin = create_new_window();
      newwin->window = 0;
      sprintf(winpath, "%s.mainframe.mainarea.sbleft", xctopwin);'''), (
    '''void xctk_drawarea(ClientData clientData, XEvent *eventPtr)
{
''', '''void xctk_drawarea(ClientData clientData, XEvent *eventPtr)
{
   if (areawin == NULL || areawin->window == 0) return;
'''), (
    '''void xctk_resizearea(ClientData clientData, XEvent *eventPtr)
{
''', '''void xctk_resizearea(ClientData clientData, XEvent *eventPtr)
{
   if (areawin == NULL || areawin->window == 0) return;
''')])

# 7. Tk on Windows does not reliably deliver VisibilityNotify, so GUI_init()
#    could wait forever inside Tcl_DoOneEvent().  A MapNotify is good enough.
patch('tclxcircuit.c', [(
    '''    if (eventPtr->type == VisibilityNotify) {
        *donePtr = 1;
    }''', '''    if (eventPtr->type == VisibilityNotify || eventPtr->type == MapNotify) {
        *donePtr = 1;
    }''')])

# 8. GUI_init() waited in Tcl_DoOneEvent() for a VisibilityNotify that Windows
#    Tk never sends (the toplevel is not shown yet), so start-up never finished:
#    no pages, empty canvas, and the window id stayed 0 (toolbar clicks crashed).
#    Show the toplevel and flush its events instead.
patch('tclxcircuit.c', [(
    '''      while (!done) Tcl_DoOneEvent(0);
''', '''      {
	 char showcmd[600];
	 sprintf(showcmd, "catch {wm deiconify %s}; update", xctopwin);
	 Tcl_Eval(xcinterp, showcmd);
	 done = 1;
      }
''')])

# 9. GUI sizing (user request): bigger right-hand toolbar icons (1.5x: 20 -> 30 px),
#    smaller Symbol / Schematic / Wire Mode buttons on the info bar.
patch('lib/tcl/wrapper.tcl', [(
    '''    set gsize [expr {int($XCOps(scale) * 20)}]
    set gscale [expr {int($XCOps(scale))}]
''', '''    # toolbar icon size: 20 px source images, shown at 3/2 (30 px) by default
    if [catch {set XCOps(iconzoom)}] {set XCOps(iconzoom) 3}
    if [catch {set XCOps(iconsub)}] {set XCOps(iconsub) 2}
    set gscale [expr {int($XCOps(scale))}]
    set gsize [expr {int($XCOps(scale) * 20 * $XCOps(iconzoom) / $XCOps(iconsub))}]
'''), (
    '''	img_${bname} copy stdimage -zoom $gscale
''', '''	img_${bname} copy stdimage -zoom [expr {$gscale * $XCOps(iconzoom)}] -subsample $XCOps(iconsub)
'''), (
    '''  button ${name}.infobar.symb -text "Symbol" -bg gray30 -fg white
  button ${name}.infobar.schem -text "Schematic" -bg red -fg white
  button ${name}.infobar.mode -text "Wire Mode" -bg skyblue2 -fg gray20
''', '''  button ${name}.infobar.symb -text "Symbol" -bg gray30 -fg white \
	-font {Helvetica 7} -padx 2 -pady 0
  button ${name}.infobar.schem -text "Schematic" -bg red -fg white \
	-font {Helvetica 7} -padx 2 -pady 0
  button ${name}.infobar.mode -text "Wire Mode" -bg skyblue2 -fg gray20 \
	-font {Helvetica 7} -padx 2 -pady 0
'''), (
    '''	${name}.infobar.mode -side left -ipadx 6 -fill y
''', '''	${name}.infobar.mode -side left -ipadx 2 -fill y
''')])

# 10. Toolbar icons: use the redrawn antialiased 32x32 PNGs (pixmaps/<name>.png,
#     made by _build/icons/make_icons.py) and fall back to the old 20x20 GIFs.
patch('lib/tcl/wrapper.tcl', [(
    '''	image create photo stdimage -file ${XCIRCUIT_LIB_DIR}/pixmaps/${bname}.gif
	image create photo img_${bname} -width $gsize -height $gsize
	img_${bname} copy stdimage -zoom [expr {$gscale * $XCOps(iconzoom)}] -subsample $XCOps(iconsub)
''', '''	set pngfile ${XCIRCUIT_LIB_DIR}/pixmaps/${bname}.png
	if {[file exists $pngfile]} {
	    image create photo img_${bname} -file $pngfile
	    continue
	}
	image create photo stdimage -file ${XCIRCUIT_LIB_DIR}/pixmaps/${bname}.gif
	image create photo img_${bname} -width $gsize -height $gsize
	img_${bname} copy stdimage -zoom [expr {$gscale * $XCOps(iconzoom)}] -subsample $XCOps(iconsub)
''')])
