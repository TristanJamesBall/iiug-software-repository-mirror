/*
 * mds.globals.h    Header file containing structures & definitions 
 *                  needed by ALL of the subroutines for the mds database.
 */

/*
*
*   Set Xenix to 1 so SCO xenix precompiler picksup Xenix specific 
*  routines not Sun OS
*
*/



#include <stdio.h>
#include <sys/types.h>
#include <ctype.h>

#define FALSE   0
#define TRUE    !FALSE
/* #define  XENIX 1 */

#ifdef XENIX
#include <sys/ndir.h>
#else
#include <sys/dir.h>
#endif

extern int errno;

/*  
 * Subroutine Declarations.
 */

char    *mktemp(), *strclip(), *strfromdate(), *index(), *getenv(), *malloc();
char *strchr();
int strncmp(), int_search(), strlen();
