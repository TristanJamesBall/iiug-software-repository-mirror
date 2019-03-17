/*
@(#)File:           $RCSfile: signal.c,v $
@(#)Version:        $Revision: 3.3 $
@(#)Last changed:   $Date: 2006/11/17 01:11:35 $
@(#)Purpose:        Signal handling for RDSLIB and RDSLINK
@(#)Author:         J Leffler
@(#)Copyright:      (C) JLSS 1990-92,1997,2006
@(#)Product:        RDSLIB Version 2010.02 (2010-09-04)
*/

/*TABSTOP=4*/
/*LINTLIBRARY*/

/* -- Include Files */

#include "config.h"

#include <signal.h>
#include <stdio.h>

#include "rdslib.h"
#include "debug.h"

/* -- Declarations */

static struct
{
    int             sig_num;
    Signal          sig_dfl;
}   sig_list[] =
{
    { SIGHUP,  NIL(Signal) },
    { SIGINT,  NIL(Signal) },
    { SIGQUIT, NIL(Signal) },
    { SIGPIPE, NIL(Signal) },
    { SIGTERM, NIL(Signal) },
    { 0,       NIL(Signal) }
};

#ifndef lint
static const char rcs[] = "@(#)$Id: signal.c,v 3.3 2006/11/17 01:11:35 jleffler Exp $";
#endif

void            dfl_signals(void)
{
    int             i;

    for (i = 0; sig_list[i].sig_num > 0; i++)
    {
        /* Record default signals */
        sig_list[i].sig_dfl = signal(sig_list[i].sig_num, SIG_IGN);
        /* Restore default signals */
        (void) signal(sig_list[i].sig_num, sig_list[i].sig_dfl);
    }
}

void            set_signals(Signal flag)
{
    int             i;

    for (i = 0; sig_list[i].sig_num > 0; i++)
    {
        if (flag == SIG_IGN)
            /* Record default signals */
            sig_list[i].sig_dfl = signal(sig_list[i].sig_num, flag);
        else if (flag == SIG_DFL)
            /* Restore default signals */
            (void) signal(sig_list[i].sig_num, sig_list[i].sig_dfl);
        else
            (void) signal(sig_list[i].sig_num, flag);
    }
}
