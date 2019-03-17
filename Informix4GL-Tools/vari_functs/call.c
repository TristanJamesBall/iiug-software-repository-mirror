/*
  Dynamic Calling Interface for 4GL programs.

  Written by Emil Sarkissian
  Copyright( c ) 1997, Svilosa Co. 
*/

#include <memory.h>
#include <stdio.h>
#include "error.h"
#include "call.h"
#include <string.h>
#include <ctype.h>

/* default cache */

long searchDefaultCache();
struct DynamicCache *DefaultCache = 0;

/* default 4gl function type */

typedef (*TFglFunc)();

/*   
  LET IdFunc = GetFuncId( FuncName )
*/

int getfuncid ( arg )
int arg;
{
  char funcName[ MAXFUNCNAME ];
  char fgeName[ 255 ];
  long funcAdr;
  int i;

  popvchar( funcName, MAXFUNCNAME );

  i=0;
  while( funcName[i] )
  {
    funcName[i] = tolower( funcName[i] );
    i++;
  }

  if( (funcAdr = searchDefaultCache( funcName )) == -1 )
  {
    pushint( 0 );
    arg_val(1);
    popvchar( fgeName, 254 );

    if( (funcAdr = getFuncAdr( fgeName, funcName )) == -1 )
      SysError("function name not found", M_CALL );
  }
   retlong( funcAdr );
  return 1;
}

/*
  Search default cache for a certain function. Return -1 if 
  address not found.
*/

long searchDefaultCache( funcName )
char *funcName;
{
  int i;
  long address;

  if( !DefaultCache )
    return -1;

  for( i = 0;i<DefaultCache->numFuncs;i++ )
    if( (strcmp( funcName, DefaultCache->funcDefs[i].name  ) == 0)) 
      if( DefaultCache->funcDefs[i].value )
      {
        return DefaultCache->funcDefs[i].value;
      }
      else
        return -1;

  return -1;
}

/*
  --------- Cache Functions -----------

  Caches can be created for a certain file and a number of functions.
  One cache can be used as the default cache. When a function address
  is required, the default cache is searched first. If it is not found
  there, the current executable file will be searched and then, if 
  the function is not found, an error will be generated.

*/

/*
  LET IdCache = NewCache( FileName )

  Creates a new cache for the current file name.
  Returns the cache handle ( address ).
*/

int newcache( arg )
int arg;
{
  int i;
  struct DynamicCache *cache;

  cache = (struct DynamicCache*)malloc( sizeof( struct DynamicCache ) );

  if( !cache )
    SysError("unable to allocate dynamic cache",M_CALL );

  popvchar( cache->fileName, 254 );

  cache->numFuncs = 0;

  for( i = 0;i<MAXFUNCS;i++ )
  {
    cache->funcDefs[i].value = 0;
    cache->funcDefs[i].name[0] = 0;
  }

  pushlong( (long)cache );
  return 1;
}

/*
  CALL AddCacheFunc( FuncName, CacheId )
*/

#define CF_NAME cache->funcDefs[cache->numFuncs].name

int addcachefunc( arg )
int arg;
{
  struct DynamicCache *cache;
  int i;

  poplong( (long*)&cache );
  popvchar( CF_NAME, MAXFUNCNAME );

  for( i=0;i<strlen( CF_NAME );i++ )
      CF_NAME[i] = tolower( CF_NAME[i] );
  
  cache->numFuncs++;
  return 0;
}

/*

  CALL  LoadCache( CacheId )

  Loads the entire cache up from its associated executable file.

*/

int loadcache( arg )
int arg;
{
  struct DynamicCache *cache;

  poplong( (long*)&cache );

  createCache( cache );

  return 0;
}

/*
  CALL DestroyCache( CacheId )

  Destroys the cache, and removes it from the default position if it
  is the default cache as well.
*/

int destroycache( arg )
int arg;
{
  struct DynamicCache *cache;

  poplong( (long*)&cache );

  if( DefaultCache == cache )
    DefaultCache = 0;

  if( cache )
    free( cache );

  return 0;
}

/*
  CALL SetDefaultCache( CacheId )

  Set the default cache.
*/

int setdefaultcache( arg )
int arg;
{
  poplong( (long*)&DefaultCache );
}

/* 
  CALL ExecFuncId( ..., Id )

  The point of having several ExecFuncIds is that the 4GL compiler
  checks all function calls within a certain module and makes sure
  that the same function is always called with the same number of
  params, thus the following will be wrong:

    CALL ExecFuncId( Param1, Param2, FuncId1 )  # OK

    ...

    # later in the same sourse file

    CALL ExecFuncId( Param1, FuncId2 ) # Error - function ExecFuncId called
                                       # with 2 params, instead of 3.

  So, to solve this problem I've provided several ExecFuncIds. So, the
  correct way of writing the above will be:

    CALL ExecFuncId( Param1, Param2, FuncId1 )  # OK

    ...

    # later in the same sourse file ( we use ExecFuncId1 )

    CALL ExecFuncId1( Param1, FuncId2 ) # Error - function ExecFuncId called
                                        # with 2 params, instead of 3.
*/

int execfuncid( arg )
int arg;
{
   int fgl_ret;

   TFglFunc func;
    
   poplong( &func );
   fgl_ret = func( arg-1 );
   return fgl_ret;
}

int execfuncid1( arg )
int arg;
{
   int fgl_ret;

   TFglFunc func;
    
   poplong( &func );
   fgl_ret = func( arg-1 );
   return fgl_ret;
}

int execfuncid2( arg )
int arg;
{
   int fgl_ret;

   TFglFunc func;
    
   poplong( &func );
   fgl_ret = func( arg-1 );
   return fgl_ret;
}

int execfuncid3( arg )
int arg;
{
   int fgl_ret;

   TFglFunc func;
    
   poplong( &func );
   fgl_ret = func( arg-1 );
   return fgl_ret;
}

int execfuncid4( arg )
int arg;
{
   int fgl_ret;

   TFglFunc func;
    
   poplong( &func );
   fgl_ret = func( arg-1 );
   return fgl_ret;
}

int execfuncid5( arg )
int arg;
{
   int fgl_ret;

   TFglFunc func;
    
   poplong( &func );
   fgl_ret = func( arg-1 );
   return fgl_ret;
}

int execfuncid6( arg )
int arg;
{
   int fgl_ret;

   TFglFunc func;
    
   poplong( &func );
   fgl_ret = func( arg-1 );
   return fgl_ret;
}

#ifdef __DEBUG_ME_

int cdebuginfo( arg )
int arg;
{
  int i;
  struct DynamicCache *cache;

  poplong( &cache );

  fprintf(stderr,"numFuncs: %d, fileName: >%s<\n",
          cache->numFuncs, cache->fileName);

  for( i = 0;i<cache->numFuncs; i++ )
    fprintf(stderr,"%s --> %d\n", cache->funcDefs[i].name, 
                                  cache->funcDefs[i].value );
  return 0;
}

#endif
