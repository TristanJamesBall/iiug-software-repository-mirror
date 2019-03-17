/*
	CLI.c  -  sample SQSL command line interface application

	The Structured Query Scripting Language
	Copyright (C) 1992-2009 Marco Greco (marco@4glworks.com)

	Initial release: Apr 04
	Current release: Jan 09

	This library is free software; you can redistribute it and/or
	modify it under the terms of the GNU Lesser General Public
	License as published by the Free Software Foundation; either
	version 2.1 of the License, or (at your option) any later version.

	This library is distributed in the hope that it will be useful,
	but WITHOUT ANY WARRANTY; without even the implied warranty of
	MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
	Lesser General Public License for more details.

	You should have received a copy of the GNU Lesser General Public
	License along with this library; if not, write to the Free Software
	Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA 02111-1307 USA
*/

#include <errno.h>
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <unistd.h>
#include "locator.h"
#include "cfioc.h"
#include "csqpc.h"
#include "csqrc.h"

/*
 * this is sloppy, but given the use that we make of readline, going through
 * all the hoops of discovering an installed (vs just built) library plus
 * all possible variations of header locations was too much of a hassle
 */
#ifdef READLINE_LIBRARY
char *readline();
#endif

#define ERRMSGSZ 256

/*
 * usage output
 */
static usage(argv)
char *argv;
{
    printf("%s [-v|[-N] [-D var=expr...] [file arg...]]]\n", argv);
    exit(0);
}

/*
 * version output
 */
static version()
{
    printf ("%s:%s Version %s (%s)\n\n", PACKAGE_NAME, COMP_NAME, VERSION,
	    PACKAGE_DATE);
}

/*
** parses put variable
*/
static evalvar(instr, vars)
char *instr;
loc_t *vars;
{
    parserstate_t state;                /* passed in bulk to yyparse */
    int rc;

    byfill(&state, sizeof(parserstate_t), 0);
    state.vars=vars;
    state.o_query=instr;
    state.phase1.output_buffer_len=strlen(instr);
    state.parseroptions=VASONLY;
    fgw_stackinit(&state.exprlist, sizeof(exprstack_t));
    sql_parserinit(&state);
    rc=sql_parser(&state);
    if (state.o_query+strlen(instr)!=state.ibufp)
	rc=-201;
    fgw_stackfree(&state.exprlist, NULL);
    fgw_tssdrop(&state.exphead);
    sql_parserfree(&state);
}

/*
 * store extra args in ARGV
 */
static addargv(vars, cnt, arg)
loc_t *vars;
int cnt;
char *arg;
{
    char buf[10];
    fgw_hstentry *hid;
    int d;

    sprintf((char *) &buf, "%d", cnt);
    hid=fgw_hstget(vars, 0, "argv", &d);
    fgw_hstadd(vars, hid->magic, &buf, CSTRINGTYPE, strlen(arg), arg);
}

/*
 * the actual beast
 */
main(argc, argv)
int argc;
char **argv;
{
    loc_t vars, txtvar, q;
    fgw_fdesc *ifd;
    char *inf=NULL;
    int cnt=1;
    int dorc=1;
    int ofd;
    int flags=K_isbatch|K_verbose|K_dml|K_noconf|K_preserve;
    int width=80;
    int r;

    memset(&vars, 0, sizeof(vars));
    vars.loc_loctype=LOCMEMORY;
    vars.loc_indicator=-1;
    memset(&txtvar, 0, sizeof(txtvar));
    txtvar.loc_loctype=LOCMEMORY;
    txtvar.loc_indicator=-1;
    memset(&q, 0, sizeof(q));
    q.loc_loctype=LOCMEMORY;
    q.loc_indicator=-1;
    r=fgw_sqlexec(" ", 1, 0, flags, width, &vars, &txtvar);
    if (r && !risnull(CINTTYPE, (char *) &r))
    {
	char errmsg[ERRMSGSZ];

	sqsl_getmessage(r, (char *) errmsg, sizeof(errmsg));
	fprintf(stderr, "\n%s\n\n", errmsg);
	exit(1);
    }
    if ((ofd=fgw_addfd(1, read, write, close))==-1)
    {
	fprintf(stderr, "cannot register stdout: probable lack of memory\n");
	exit(1);
    }
/*
 * parse command line
 */
    {
	int rc, opt;
	char *optstring="D:Nv";

	while ((opt=getopt(argc, argv, optstring))!=EOF)
	    switch(opt)
	    {
	      case 'D':
		rc=fgw_evalassign(optarg, &vars);
		if (rc)
		{
		    char errmsg[ERRMSGSZ];

		    sqsl_getmessage(rc, (char *) errmsg, sizeof(errmsg));
		    fprintf(stderr, "\n%s\n\n", errmsg);
		    exit(1);
		}
		break;
	      case 'N':
		dorc=0;
		break;
	      case 'v':
		version();
		if (argc==2)
		    break;
	      default:
		usage();
	    }
/*
 * from here on pupulate ARGV
 */
	fgw_hstaddnode(&vars, 0, "argv", 10);
	while (optind<argc)
	{
	    if (cnt==1)
		inf=argv[optind];
	    addargv(&vars, cnt, argv[optind]);
	    cnt++;
	    optind++;
	}
/*
 * complete ARGV, ARGC
 */
	addargv(&vars, 0, argv[0]);
	fgw_hstadd(&vars, 0, "argc", CINTTYPE, 0, &cnt);
    }
/*
 * fire rc script
 */
    if (dorc)
    {
	char rcp[256];
	fgw_fdesc *rfd;

#ifdef NT
	char *hp, *hd, *h;

	if (strlen(h=getenv("HOME")))
	    sprintf((char *) &rcp, "%s\\.sqslrc", h);
	else if (strlen(hd=getenv("HOMEDRIVE")) &&
		 strlen(hp=getenv("HOMEPATH")))
	    sprintf((char *) &rcp, "%s%s\\.sqslrc", hd, hp);
	else
	    strcat(&rcp, "\\.sqslrc");
#else
	sprintf((char *) &rcp, "%s/.sqslrc", getenv("HOME"));
#endif
	if (rfd=fgw_fileopen(rcp, "r"))
	{
	    fgw_blobread(rfd->fd_entry.int_id, &q);
	    r=fgw_sqlexec(q.loc_buffer, q.loc_size, 0, flags&~K_verbose, width,
			  &vars, &txtvar);
	    if (r && !risnull(CINTTYPE, (char *) &r))
	    {
		char errmsg[ERRMSGSZ];

		sqsl_getmessage(r, (char *) errmsg, sizeof(errmsg));
		fprintf(stderr, "\n%s\n\n", errmsg);
		exit(1);
	    }
	    if (q.loc_buffer)
		free(q.loc_buffer);
	    q.loc_size=0;
	    q.loc_bufsize=0;
	    q.loc_indicator=-1;
	    fgw_fdclose(rfd);
	}
    }
/*
 * interactive
 */
    if (!inf)
    {
	char prompt[30], *c, *c1;

	flags|=K_quit|K_preserve;
/*
 * remove directory prefix from program name
 */
	c=strrchr(argv[0], '/');
#ifdef NT
	if ((c1=strrchr(argv[0], '\\')) && c && c1>c)
	    c=c1;
#endif
	if (c)
	    argv[0]=c+1;

/* FIXME: change in between vi and emacs modes */
#ifdef READLINE_LIBRARY
	rl_variable_bind("editing-mode", "emacs"); 
#endif
	sprintf(prompt, "%.27s> ", argv[0]);
	while (1)
	{
	    char *bp, *c;

/*
 * query user
 */
#ifndef READLINE_LIBRARY
	    char buff[200];

	    printf(prompt);
	    if (fgets(bp=(char *) &buff, sizeof(buff)-1, stdin))
	    {
#else
	    if (bp=readline(prompt))
	    {
		if (*bp)
		    add_history(bp);
#endif
/*
 * service bang
 * FIXME: this should be more sofisticated, eg skip blanks, remove trailer
 *	  [CR]LF. Also we should handle a lone !, rather than forcing the
 *	  user to !exec $SHELL. But then, Informix GA apps don't so why
 *	  should I bother?
 */
		if (*bp=='!')
		    system(bp+1);
/*
 * service request
 */
		else
		{
		    if ((r=fgw_sqlexec(bp, strlen(bp), ofd, flags, width,
					&vars, &txtvar))==RC_QUIT)
			exit(0);
		    if (r && !risnull(CINTTYPE, (char *) &r))
		    {
			char errmsg[ERRMSGSZ];

			sqsl_getmessage(r, (char *) errmsg, sizeof(errmsg));
			fprintf(stderr, "\n%s\n\n", errmsg);
		    }
		}
	    }
	}
    }
/*
 * Standard input
 */
    else if (!strcmp(inf, "-"))
    {
	int i;

	if ((i=fgw_addfd(0, read, write, close))==-1)
	{
	    fprintf(stderr, "cannot register stdin: probable lack of memory\n");
	    exit(1);
	}
	ifd=fgw_findfd(i, 0);
    }
/*
 * File
 */
    else if (!(ifd=fgw_fileopen(inf, "r")))
    {
	fprintf(stderr, "error %i while opening %s\n", errno, argv[1]);
	exit(1);
    }
    fgw_blobread(ifd->fd_entry.int_id, &q);
    fgw_fdclose(ifd);
/*
 * process query
 */
    r=fgw_sqlexec(q.loc_buffer, q.loc_size, ofd, flags, width, &vars, &txtvar);
    if (r && !risnull(CINTTYPE, (char *) &r))
    {
	char errmsg[ERRMSGSZ];

	sqsl_getmessage(r, (char *) errmsg, sizeof(errmsg));
	fprintf(stderr, "\n%s\n\n", errmsg);
	exit(1);
    }
    exit(0);
}
