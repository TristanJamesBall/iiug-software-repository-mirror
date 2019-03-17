#ifndef lint
static char rcsid[] = "$XConsortium: xload.c,v 1.26 89/12/11 15:53:27 kit Exp $";
#endif /* lint */

#include <stdio.h> 
#include <sys/types.h>
#include <sys/time.h>
#include <X11/Intrinsic.h>
#include <X11/Xatom.h>
#include <X11/StringDefs.h>
#include <X11/Shell.h>

#include <X11/Xaw/Cardinals.h>
#include <X11/Xaw/Label.h>
#include <X11/Xaw/Paned.h>
#include <X11/Xaw/StripChart.h>
#include <X11/Xmu/SysUtil.h>

#include "xtbload.bit"

char *ProgramName;

void GetLoadPoint();
static void quit();

/*
* Definition of the Application resources structure.
*/

typedef struct _XLoadResources {
Boolean show_label;
} XLoadResources;

char tbconfig[64], * label;
char tbstat[80];
Widget toplevel, load, pane, label_wid, load_parent;
Arg args[1];
XLoadResources resources;
int bef = 0;
time_t beft = 0;
int laststatus;

#define ONLDOWN -1
#define ONLUP   0
#define ONLUNKN -2

/*
* Command line options table.  Only resources are entered here...there is a
* pass over the remaining options after XtParseCommand is let loose. 
*/

static XrmOptionDescRec options[] = {
{"-scale",	"*load.minScale",	XrmoptionSepArg,	   NULL},
{"-update",	"*load.update",		XrmoptionSepArg,	   NULL},
{"-hl",		"*load.highlight",	XrmoptionSepArg,	   NULL},
{"-highlight",	"*load.highlight",	XrmoptionSepArg,	   NULL},
{"-label",	"*label.label",		XrmoptionSepArg,	   NULL},
{"-nolabel",	"*showLabel",	        XrmoptionNoArg,          "False"},
{"-jumpscroll",	"*load.jumpScroll",	XrmoptionSepArg,	   NULL},
};

/*
* The structure containing the resource information for the
* Xload application resources.
*/

#define Offset(field) (XtOffset(XLoadResources *, field))

static XtResource my_resources[] = {
{"showLabel", XtCBoolean, XtRBoolean, sizeof(Boolean),
Offset(show_label), XtRImmediate, (caddr_t) TRUE},
};

#undef Offset

static XtActionsRec xload_actions[] = {
{ "quit",	quit },
};
static Atom wm_delete_window;


/*
* Exit with message describing command line format.
*/

void usage()
{
fprintf (stderr, "usage:  %s [-options ...]\n\n", ProgramName);
fprintf (stderr, "where options include:\n");
fprintf (stderr,
"    -display dpy            X server on which to display\n");
fprintf (stderr,
"    -geometry geom          size and location of window\n");
fprintf (stderr, 
"    -fn font                font to use in label\n");
fprintf (stderr, 
"    -scale number           minimum number of scale lines\n");
fprintf (stderr, 
"    -update seconds         interval between updates\n");
fprintf (stderr,
"    -label string           annotation text\n");
fprintf (stderr, 
"    -bg color               background color\n");
fprintf (stderr, 
"    -fg color               graph color\n");
fprintf (stderr, 
"    -hl color               scale and text color\n");
fprintf (stderr, 
"    -nolabel                removes the label from above the chart.\n");
fprintf (stderr, 
"    -jumpscroll value       number of pixels to scroll on overflow\n");
fprintf (stderr, "\n");
exit(1);
}

void main(argc, argv)
int argc;
char **argv;
{
Pixmap icon_pixmap = None;

ProgramName = argv[0];
toplevel = XtInitialize(NULL, "XTbLoad", 
		    options, XtNumber(options), &argc, argv);

XtGetApplicationResources( toplevel, (caddr_t) &resources, 
		      my_resources, XtNumber(my_resources),
		      NULL, (Cardinal) 0);
if (argc != 1) usage();

/*
* This is a hack so that f.delete will do something useful in this
* single-window application.
*/
XtAppAddActions (XtWidgetToApplicationContext(toplevel),
	     xload_actions, XtNumber(xload_actions));
XtOverrideTranslations(toplevel,
	    XtParseTranslationTable ("<Message>WM_PROTOCOLS: quit()"));

XtSetArg (args[0], XtNiconPixmap, &icon_pixmap);
XtGetValues(toplevel, args, ONE);
if (icon_pixmap == None) {
XtSetArg(args[0], XtNiconPixmap, 
	 XCreateBitmapFromData(XtDisplay(toplevel),
			       XtScreen(toplevel)->root,
			       xtbload_bits, xtbload_width, xtbload_height));
XtSetValues (toplevel, args, ONE);
}

if (resources.show_label) {
pane = XtCreateManagedWidget ("paned", panedWidgetClass,
			    toplevel, NULL, ZERO);
label_wid = XtCreateManagedWidget ("label", labelWidgetClass,
				 pane, NULL, ZERO);

XtSetArg (args[0], XtNlabel, &label);

load_parent = pane;
}
else
load_parent = toplevel;

load = XtCreateManagedWidget ("load", stripChartWidgetClass,
			  load_parent, NULL, ZERO);    

XtAddCallback(load, XtNgetValue, GetLoadPoint, NULL);

    XtRealizeWidget (toplevel);
    wm_delete_window = XInternAtom (XtDisplay(toplevel), "WM_DELETE_WINDOW",
                                    False);
    (void) XSetWMProtocols (XtDisplay(toplevel), XtWindow(toplevel),
                            &wm_delete_window, 1);
    xtbloadinit();
    XtMainLoop();
}


static void quit (w, event, params, num_params)
    Widget w;
    XEvent *event;
    String *params;
    Cardinal *num_params;
{
    if (event->type == ClientMessage &&
        event->xclient.data.l[0] != wm_delete_window) {
        XBell (XtDisplay(w), 0);
        return;
    }
    XCloseDisplay (XtDisplay(w));
    exit (0);
}

void
GetLoadPoint( w, closure, call_data )
     Widget	w;		/* unused */
     caddr_t	closure;	/* unused */
     caddr_t	call_data;	/* pointer to (double) return value */
{
  	double *loadavg = (double *)call_data;
	time_t now;
	char line[BUFSIZ];
	int commit,dum;
	FILE *tbs;

	if ( (tbs = popen(tbstat, "r")) == NULL ) {
	    fprintf(stderr, "tbstat not found\n");
	    exit(-1);
	}

	fgets(line, BUFSIZ, tbs); /* skip 1'st line */

	if ( fgets(line, BUFSIZ, tbs) == NULL ) { /* not online up */
	  if (resources.show_label && laststatus != ONLDOWN) {
	    XtSetArg (args[0], XtNlabel, "DOWN");
	    XtSetValues (label_wid, args, ONE);
	    *loadavg = 0;
	    laststatus = ONLDOWN;
	    return;
	  }
	} else { /* up */
	  if (resources.show_label && laststatus != ONLUP) {
	    XtSetArg (args[0], XtNlabel, tbconfig);
	    XtSetValues (label_wid, args, ONE);
	    laststatus = ONLUP;
	  }
	}

	fgets(line, BUFSIZ, tbs);fgets(line, BUFSIZ, tbs);
	fgets(line, BUFSIZ, tbs);fgets(line, BUFSIZ, tbs);
	fgets(line, BUFSIZ, tbs);fgets(line, BUFSIZ, tbs);

	fscanf(tbs, "%d %d %d %d %d %d %d %d", &dum, &dum, &dum,
	       &dum, &dum, &dum, &dum, &commit);
	pclose(tbs);
	time(&now);
	*loadavg = (commit - bef) / (float)(now - beft); 
	if ( *loadavg < 0.0 || bef == 0) {
	   *loadavg = 0;
	}
	bef = commit;
	beft = now;
	return;
}

xtbloadinit()
{
  if ( getenv("TBCONFIG") == NULL ) {
    strcpy(tbconfig, "tbconfig");
  } else {
    strcpy(tbconfig, getenv("TBCONFIG"));
  }

  if ( getenv("INFORMIXDIR") == NULL ) {
    strcpy(tbstat, "/usr/informix/");
  } else {
    strcpy(tbstat, getenv("INFORMIXDIR"));
  }
  strcat(tbstat, "/bin/tbstat -p");
  
  laststatus = ONLUNKN;
}
