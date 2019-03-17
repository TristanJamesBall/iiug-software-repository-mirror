/***************************************************************************
 *
 *			   INFORMIX SOFTWARE, INC.
 *
 *			      PROPRIETARY DATA
 *
 *	THIS DOCUMENT CONTAINS TRADE SECRET DATA WHICH IS THE PROPERTY OF
 *	INFORMIX SOFTWARE, INC.  THIS DOCUMENT IS SUBMITTED TO RECIPIENT IN
 *	CONFIDENCE.  INFORMATION CONTAINED HEREIN MAY NOT BE USED, COPIED OR
 *	DISCLOSED IN WHOLE OR IN PART EXCEPT AS PERMITTED BY WRITTEN AGREEMENT
 *	SIGNED BY AN OFFICER OF INFORMIX SOFTWARE, INC.
 *
 *	THIS MATERIAL IS ALSO COPYRIGHTED AS AN UNPUBLISHED WORK UNDER
 *	SECTIONS 104 AND 408 OF TITLE 17 OF THE UNITED STATES CODE.
 *	UNAUTHORIZED USE, COPYING OR OTHER REPRODUCTION IS PROHIBITED BY LAW.
 *
 *       Title: cgisetuid.c
 *      Sccsid: @(#)cgisetuid.c	1.2	06/22/95	10:10:30 (c) Informix MIS/STG
 * Description: Sets the uid to a new user. User must exist in /etc/passwd.
 *              Usage of setuid is platform specific. Check your user manual
 *              for correct usage.
 *      Author: William H Grant & Matthew Eichler,
 *              Systems Technology Group, MIS
 *        Date: June 2, 1995
 *
 ***************************************************************************
 */

#include <stdio.h>
#include <pwd.h>
#include <errno.h>
#include <signal.h>
#include <string.h>
#include "cgiusr.h"

extern struct passwd *getpwnam();
extern int  getuid();
extern void endpwent();

/*
 *=========================================================================*
 * Function Name  : cgi_setuid()                                           *
 * Programmer     : William H Grant                                        *
 * Created        : Fri Jun  2 14:15:21 PDT 1995 wgrant                    *
 * Description    : Sets the effective UID to a new user                   *
 * Notes          :                                                        *
 * Input(s)       :                                                        *
 * Output(s)      : Pass/Fail                                              *
 * Impact Globals : NONE                                                   *
 *=========================================================================*
 * Revisions      :                                                        *
 *=========================================================================*
 */

int
cgi_setuid(username)
     char       *username;
{

    int         newuid;
    struct passwd *tmp_pw;

    if ((tmp_pw = getpwnam(username)) == (struct passwd *) NULL)
        {
        return (-1);
        }

    if ((newuid = tmp_pw->pw_uid) <= 0)
        {
        return (-1);
        }

    endpwent();

    if (!(newuid == getuid()))
        {
        if ((setuid(newuid)) == -1)
            return (-1);
        }

    return (0);
}
