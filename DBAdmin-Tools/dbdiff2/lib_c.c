/* Author:  R. Alan Popiel
 * Date:    12 Nov 1993
 *
 * usage:
 *   CALL translate ( old, new, strin ) RETURNING strout
 *   LET strout = translate ( old, new, strin )
 *
 * translate()  replaces all occurences of 'old' in 'strin' with 'new'
 *
 * maximum lengths of input and output strings:
 *   old, new are limited to 256 characters
 *   strin, strout are limited to 512 characters
 */

#define SPACE ' '
#define NULL  '\0'
#include <string.h>
#include <stdio.h>

translate (nparms)
int     nparms;

{
  char  old[257];       /* old pattern to seek */
  char  new[257];       /* new pattern to replace 'old' */
  char  strin[2001];     /* string in which to do replacement */

  char  strout[2001];    /* resulting string */

  int   lo, ln, ls;     /* string lengths */
  char  *sin, *sout;    /* pointers for 'strin', 'strout' */
  char  *pfound;        /* pointer to 'old' in 'strin' */
  int   offset;         /* number of chars between sin and pfound */

                        /* fetch arguments */
  popquote( strin, sizeof(strin) );
  popquote(   new, sizeof(new) );
  popquote(   old, sizeof(old) );

                        /* initializations */
  ls = strlen( strin );
  ln = strlen( new );
  lo = strlen( old );

  while ( strin[ls-1] == SPACE ) ls--;  strin[ls] = NULL;
  while (   new[ln-1] == SPACE ) ln--;    new[ln] = NULL;
  while (   old[lo-1] == SPACE ) lo--;    old[lo] = NULL;

  sin  = strin;
  sout = strout;
  strout[0] = NULL;

                        /* loop until input string is exhausted */
  while ( *sin != NULL ) {
    pfound = strstr( sin, old );
    if ( pfound != NULL ) { /* 'old' found in 'strin' */
      offset = pfound - sin;

      strncpy( sout, sin, offset ); /* copy up to 'old' */
      sout = sout + offset;
      strncpy( sout, new, ln ); /* copy 'new' to 'strout' */
      sout = sout + ln;
      *sout = NULL;             /* terminate 'strout' */

      sin = pfound + lo;        /* position past 'old' in 'strin' */
    }
    else {                      /* no more 'old' exist in 'strin' */
      strcpy( sout, sin );      /* copy the end of 'strin' to 'strout' */
      break;
    }
  } /* end while loop on input string */

  retquote( strout );
  return(1);
}

/******************************************************************************
*
*	read_line.c	Read a line from any file and return it
*
*			jparker 12/5/92
*
*			(C) Copyright Hewlett Packard 1992
*
******************************************************************************/

FILE	*fopen(), *fp;
char c;				/* global, so we can check for EOF */

char *get_strg();

int read_line(narg)
int narg;
{
char	fle[130], fl_ln[120]; 
int	lenf, ret_code;

				/* get file name */
   popint(&lenf); popquote(fle, lenf);

				/* If the file isn't open do it */
   if (!fp) fp = fopen(fle, "r");

   ret_code=0;			/* init to 0 */
   fl_ln[0]='\0';

   strcpy(fl_ln,get_strg());	/* read line */

				/* If eof, close file and set ret_code */
   if (c==EOF)
	{
	fclose(fp);
        fp='\0';
	fl_ln[0]='\0';
        ret_code=1;
	}

				/* Return data */
   retquote(fl_ln);
   retint(ret_code);
   return(2);

}

char *get_strg()
{
char	strg[120];
int	i;
			/* Read a char until end of line, or file */
  i=0;
  while ((c=getc(fp)) != EOF && c != '\n') 
	strg[i++]=c;

  strg[i]='\0';
  return strg;
}


/*
 fle_acc(), check access permission/existence of a file
*/

fle_acc(argc)
{
char    fle[60];
int     retcode, siz;

   popint(&siz);                        /* get dir name */
   popquote(fle,siz);

   retcode=access(fle,4);               /* test read access & existence*/

   retint(retcode);                     /* return retcode */

   return(1);
}
