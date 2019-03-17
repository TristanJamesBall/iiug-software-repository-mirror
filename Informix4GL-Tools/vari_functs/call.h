
/*
  DFCI definitions.

  Written by Emil Sarkissian
  Copyright( c ) 1997, Svilosa Co.
*/

#ifndef __CALL_H
#define __CALL_H

/* define constants  cache will be around 2K */

#define MAXFUNCNAME 30
#define MAXFUNCS    50  

/* Definition of the function description structure */

struct FuncDesc {

  char name[MAXFUNCNAME]; /* function name */
  long value;              /* function address */

};

/* Definition of the cache structure */

struct DynamicCache {

  char fileName[255];    /* filename of program where functions reside */
  int   numFuncs;        /* number of function descriptions in cache */

  struct FuncDesc funcDefs[MAXFUNCS]; 
};

#endif /* __CALL_H */
