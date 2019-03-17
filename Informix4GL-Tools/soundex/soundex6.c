From: anasaz!qip.naomi@enuucp.eas.asu.edu (Naomi Walker)
Subject: Re: Fuzzy Text search routine for 4GL ??
Date: Mon, 7 Dec 92 10:23:47 MST

/*TITLE r_soundex.c - Calculate Soundex Code for a String - 1.3.1.1 */
/*
** (]$[) r_soundex.c:1.3.1.1 | CDATE= 6/26/90 13:19:25
**
**	Copyright 1990, Anasazi, Inc.
**	All Rights Reserved
*/			

/*
**      Two types of soundex coding exist, default and airline.
**
**      The following are the rules for default coding:
**	DEFAULT SOUNDEX CODING
**
**	Rules:
**	1.	Retain the first letter; ignore non-alphabetic characters.
**	2.	Replace second and subsequent characters by a group code.
**		Group	Letters
**		1		BFPV
**		2		CGJKSXZ
**		3		DT
**		4		L
**		5		MN
**		6		R
**	3.	Do not repeat digits
**	4.	Truncate or ser-pad to 4-character result.
**
**	Code by: Jonathan Leffler (john@sphinx.co.uk)
**	This code is shareware -- I wrote it; you can have it for free
**	if you supply it to anyone else who wants it for free.
**
**	BUGS: Assumes ASCII
***********************************************************************
**      The following are the rules for airline coding:
**	AIRLINE SOUNDEX CODING
**
**	Rules:
**	1.	Eliminate Double Consonants
**	2.	Eliminate Vowels
**	3.	If resulting code is greater than 6 char, use first and
**		last three characters.
***********************************************************************
*/

#include <stdio.h>
#include <dbug.h>
#include <ctype.h>
#include "config.h"

static char	lookup[] = {
	'0',	/* A */
	'1',	/* B */
	'2',	/* C */
	'3',	/* D */
	'0',	/* E */
	'1',	/* F */
	'2',	/* G */
	'0',	/* H */
	'0',	/* I */
	'2',	/* J */
	'2',	/* K */
	'4',	/* L */
	'5',	/* M */
	'5',	/* N */
	'0',	/* O */
	'1',	/* P */
	'0',	/* Q */
	'6',	/* R */
	'2',	/* S */
	'3',	/* T */
	'0',	/* U */
	'1',	/* V */
	'0',	/* W */
	'2',	/* X */
	'0',	/* Y */
	'2',	/* Z */
};


char	*r_soundex(to, from, n) 
char	*to;	/* Out: Place to put soundex code */
char	*from;	/* In: String to be converted */
int	n;	/* In: Number of characters in result froming */
{
  register char	*s;
  register char	*t;
  char	c;
  char	l;
  char tolim[200];
  char *to1 = &tolim[0];
  char fromlim[200];
  char *from1 = &fromlim[0];
  char last;
  long saveda;
  long savedb;
  int x, len;

DBUG_ENTER( "r_soundex" ); 

#ifdef DEFAULT_SOUNDEX
  DBUG_PRINT("r_soundex",("DEFAULT SOUNDEX CODING"));
  if (n <= 0)
    n = 4;	/* Default */

  t = to;

  for (s = from; ((c = *s) != '\0') && t < &to[n]; s++)
  {
    if (!isascii(c))
      continue;
    if (!isalpha(c))
      continue;
    c = toupper(c);
    if (t == to)
    {
      l = *t++ = c;
      continue;
    }
    c = lookup[c-'A'];
    if (c != '0' && c != l)
      l = *t++ = c;
  }
  while (t < &to[n])
    *t++ = '0';
  *t = '\0';

 DBUG_RETURN(to);
#endif


#ifdef AIRLINE_SOUNDEX
/* Airline Soundex */

 DBUG_PRINT("r_soundex",("AIRLINE SOUNDEX CODING"));

 /* Eliminate repeating consonants */
 last = '\0';

 saveda = (long)to1;
 for (;  *from != '\0'; ++from, ++to1 ) {
   *from = (toupper(*from));
   *to1 = *from;
   if (*from == last)
     *to1--;
   last = *from;
 }
 *to1 = '\0';

 /* reset to beginning for string */
 to1 = (char *)saveda;
 DBUG_PRINT("r_soundex",("step 1 -----to=%s\n",to1));

 savedb = (long)from1;
 /* Eliminate all vowels, except in the first postition, and all blanks */
 for (x = 0;  *to1 != '\0'; ++to1, ++from1 , x++) {
   *from1 = *to1;

   /* if not first position, and vowel, remove from string */
   if (x && (*from1 == 'A' || *from1 == 'E' || *from1 == 'I' || *from1 == 'O' ||
      *from1 == 'U') ) 
     *from1--;

   if (*from1 == ' ')
      *from1--;
 }
 *from1 = '\0';
 from1 = (char *)savedb;
 to1 = (char *)saveda;

 DBUG_PRINT("r_soundex",("step 2 ---- from1=%s len=%d\n",from1, strlen(from1)));

 len = strlen(from1);
 if (len > 6) {
    /* save the first three chars */
    for (x = 0; x < 3; x++) {
      to1[x] = from1[x];
    }

    /* and the last three chars */
    to1[3] = from1[(len-3)];

    to1[4] = from1[(len-2)];

    to1[5] = from1[(len-1)];

    to1[6] = '\0';
    strcpy(to, to1);

 }
 else /* length is not greater than 6 */
  strcpy(to, from1);

 DBUG_PRINT("r_soundex",("step 3 -----to=%s\n",to));

 DBUG_RETURN(&to[0]);

#endif
}

-- 
  Naomi Walker  (aka N7FSA)     naomi%anasaz.UUCP@asuvax.eas.asu.edu

  Enthusiasm is caught,         In tennis, 
  not taught.                   love means nothing.
