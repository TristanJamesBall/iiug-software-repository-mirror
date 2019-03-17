/*
@(#)File:           $RCSfile: decimal.h,v $
@(#)Version:        $Revision: 6.3 $
@(#)Last changed:   $Date: 2006/11/17 16:49:32 $
@(#)Purpose:        Substitute decimal.h
@(#)Author:         J Leffler
@(#)Copyright:      (C) JLSS 1989-90,2006
*/

#ifndef DECIMAL_H
#define DECIMAL_H

/*
**  If a client has not got ESQL/C, this file gives sufficient information
**  for the code which uses decimals to compile correctly.  It is, however,
**  subject to change if Informix ever change their version of the file.
*/

struct decimal
{
	short	s[3];
	char	c[16];
};

typedef struct decimal dec_t;

#endif	/* DECIMAL_H */
