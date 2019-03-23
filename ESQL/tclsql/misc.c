/* misc.c
**
**  Copyright (C) 1993 BALTIMORE RH TYPING Laboratory, Inc. All Rights Reserved
**
** Program   :    TclSql library
** File      :    miscelaneous functions for tclsql
**
** Written   :    Bradley M. Kuhn        Computer Systems Development, Inc.
**   By                                  5916 Glenoak Ave.
**                                       Baltimore, MD 21214-2009
**                                       410-254-7060
**
** Written   :    BALTIMORE RH TYPING Laboratory, Inc.
**   For          400 West Franklin Street
**                Baltimore, MD 21201
**                410-225-9595
**
** RCS        :
** $Source: /usr5/src/tclsql/lib/RCS/misc.c $
** $Revision: 0.5 $
** $Date: 1993/10/21 14:54:24 $
**
** $Log: misc.c $
** Revision 0.5  1993/10/21  14:54:24  bkuhn
**   -- added the memset in CheckMalloc() ... solved a world of problems...
**
** Revision 0.4  1993/09/28  17:26:31  bkuhn
**   -- commented out free() call...FIX THIS!
**
** Revision 0.3  1993/08/16  21:20:19  bkuhn
**   major naming convention changes; some semantic changes
**
** Revision 0.2  1993/08/12  12:36:38  bkuhn
**   # cosmetic changes
**
** Revision 0.1  1993/08/08  22:33:46  bkuhn
**   revision before adding INTERNET stuff
**
**
** HISTORY    :   started by Bradley M. Kuhn on 12 June 1993
*/
#include <stdio.h>
#include <string.h>
#include <sys/types.h>
#include <malloc.h>
#include <sqlca.h>
#include "tclsqlP.h"

static char rcsid[] =
  "$Id: misc.c 0.5 1993/10/21 14:54:24 bkuhn Exp $";
/*****************************************************************************
** FormatSqlcaMsg -- calls rgetmsg and formats with the fields from sqlca
**   PRECONDITIONS: sqlcd != 0
**   POSTCONDITIONS: a pointer to a formatted string with errmsg will be
**                   returned.
*/
char *FormatSqlcaMsg(cur_sqlca)
    struct sqlca_s cur_sqlca;
{
    static char msg[MISC_MSG_STR_LEN];
    char fmt[MISC_FORMAT_STR_LEN];
    
    msg[0] = '\0';
    rgetmsg(cur_sqlca.sqlcode, fmt, MISC_FORMAT_STR_LEN);
  
    if ( strrchr(fmt, '%') == strchr(fmt, '%') )   /* check for only one % */
      sprintf(msg, fmt, cur_sqlca.sqlerrm);
    else
      strcpy(msg, fmt);

    return msg;
}
/*****************************************************************************
** CheckMalloc -- this function simply checks to make sure that malloc
**                does not return a NULL pointer.
**  PRECONDITIONS:  None
**  POSTCONDTIONS: a memory block of size, mem_size will be returned.
*/
void *CheckMalloc(mem_size)
    size_t mem_size;
{
    void *ptr;

    ptr = (void *) malloc(mem_size);

    if (ptr == NULL) {
        fprintf(stderr,
                "CheckMalloc(): No more memory available...Aborting...\n");
        exit(-1);
    }
    else {
        memset(ptr, 0, mem_size);   /* clear the memory to a known value */
        return ptr;
    }
}
/*****************************************************************************
** CheckFree --  this function simply checks to make sure that the pointer
**                is not NULL before freeing it.
**  PRECONDITIONS:  None
**  POSTCONDTIONS:  the memory pointed to by ptr will be freed if not NULL.
*/
void CheckFree(ptr)
    void *ptr;
{
    if (ptr != NULL) free(ptr);
    return;
}
