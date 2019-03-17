/*
@(#)File:           $RCSfile: dirname.c,v $
@(#)Version:        $Revision: 2.5 $
@(#)Last changed:   $Date: 2008/02/11 08:44:50 $
@(#)Purpose:        Return directory name for filename
@(#)Author:         J Leffler
@(#)Copyright:      (C) JLSS 1989,1991-93,1997,2001,2005,2008
@(#)Product:        RDSLIB Version 2010.02 (2010-09-04)
*/

/*TABSTOP=4*/

#include "jlss.h"
#include "stderr.h"
#include <stdlib.h>
#include <string.h>

static char     s_buf[64];
static size_t   s_len = sizeof(s_buf);
static char    *s_str = s_buf;

#ifndef lint
/* Prevent over-aggressive optimizers from eliminating ID string */
const char jlss_id_dirname_c[] = "@(#)$Id: dirname.c,v 2.5 2008/02/11 08:44:50 jleffler Exp $";
#endif /* lint */

const char *jlss_dirname(const char *s)
{
    const char *cp;
    int         c_len;

    /* Strip trailing slashes, worrying about "/" */
    if ((cp = strrchr(s, '/')) != 0 && cp > s && cp[1] == '\0')
    {
        /* Skip backwards over trailing slashes */
        while (cp > s && *cp == '/')
            cp--;
        /* Skip backwards over non-slashes */
        while (cp > s && *cp != '/')
            cp--;
    }

    if (cp == 0)
        (void)strcpy(s_str, ".");
    else if (cp == s)
        (void)strcpy(s_str, "/");
    else
    {
        c_len = cp - s;
        if (c_len > s_len)
        {
            if (s_str != s_buf)
                free(s_str);
            s_len = cp - s + 1;
            s_str = (char *)malloc(s_len);
            if (s_str == 0)
                err_error("out of memory\n");
        }
        (void)strncpy(s_str, s, c_len);
        s_str[c_len] = '\0';
    }
    return(s_str);
}

#ifdef TEST
#include <stdio.h>

#define DIM(x)  (sizeof(x)/sizeof(*(x)))

static const char *files[] =
{
    "/usr/lib",
    "/usr/",
    "usr",
    "/",
    ".",
    "..",
"/the/lion/is/the/king/of/the/jungle/and/this/is/more/than/64/chars/long",
"/the/lion/is/the/king/of/the/jungle/and/this/is/much/longer/than/the/other/is",
};
static const char *dirs[]  =
{
    "/usr",
    "/",
    ".",
    "/",
    ".",
    ".",
"/the/lion/is/the/king/of/the/jungle/and/this/is/more/than/64/chars",
"/the/lion/is/the/king/of/the/jungle/and/this/is/much/longer/than/the/other",
};

/*
** The test must interact with malloc in its own right to show up the bug in
** version 1.4 (where the free released the argument s instead of s_str).
*/
int main(void)
{
    const char **p1;
    const char **p2;
    char        *p;

    for (p1 = files, p2 = dirs; p1 < files + DIM(files); p1++, p2++)
    {
        printf("File = %-10s Dirname = %-10s Correct = %s\n", *p1, jlss_dirname(*p1),
                (strcmp(jlss_dirname(*p1), *p2) == 0) ? "Yes" : "No");
        p = malloc(32);
        strncpy(p, "complete and utter garbage", 32);
    }

#if 0
    {
        char            buff[512];
        printf("Name? ");
        while (fgets(buff, sizeof(buff), stdin) != 0)
        {
            buff[strlen(buff) - 1] = '\0';
            printf("Full Name: %s\nDirectory: %s\n", buff, jlss_dirname(buff));
            printf("Name? ");
        }
        putchar('\n');
    }
#endif /* 0 */

    return(0);
}

#endif /* TEST */
