/*
  Error reporting functions.

  Written by Emil Sarkissian
  Copyright( c ) 1997, Svilosa Co.
*/

#include "error.h"
#include <signal.h>
#include <stdio.h>
#include <memory.h>
#include <stdlib.h>

/* error message definitions */

static char *typeErrMsg[] =
{
  "Noname",
  "DFCI"
};

/*
  report an error and abort, creating a coredump file, so
  we can trace the stack with some debugger and see where
  we actually stopped.
*/

void SysError( msg, typeErr )
char *msg;
int typeErr;
{
  fprintf(stderr,"ƒ°¥¸ª : (%s) %s.\n", typeErrMsg[ typeErr ], msg );
  signal( SIGABRT, SIG_DFL );
  abort();
  /*exit( EXIT_FAILURE ); */
}

char *
NameOfModule( Index )
int Index;
{
  return typeErrMsg[ Index ];
}
