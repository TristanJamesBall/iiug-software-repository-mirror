/*
@(#)File:            $RCSfile: range.h,v $
@(#)Version:         $Revision: 1.3 $
@(#)Last changed:    $Date: 1997/06/02 16:24:26 $
@(#)Purpose:         Declaration of range parsing functions
@(#)Author:          J Leffler
@(#)Copyright:       (C) JLSS 1997
@(#)Product:         :PRODUCT:
*/

/*TABSTOP=4*/

#ifndef RANGE_H
#define RANGE_H

#ifdef MAIN_PROGRAM
#ifndef lint
static const char range_h[] = "@(#)$Id: range.h,v 1.3 1997/06/02 16:24:26 johnl Exp $";
#endif	/* lint */
#endif	/* MAIN_PROGRAM */

/*
** parse_range(): parse range of positive numbers.
**
** Given a string, parse_range() returns the lo and hi values corresponding
** to the range specified by the string.  For example:
**      Input:          Low             High
**      23              23              23
**      23-25           23              25
**      23-             23              0
**      -23             0               23
** Any delimiter other than '-' before or after a number terminates the
** scan.  Returns pointer to character after last character parsed (which
** may or may not be '\0') if successful.  Otherwise, returns pointer to
** str if it fails, and does not set *lo or *hi.
*/
extern char    *parse_range(char *str, long *lo, long *hi);

/*
** numeric_range(): parse range of numbers, positive or negative.
**
**  Input:      Low     High
**  23          23      23
**  -23        -23     -23
**  23:25       23      25
**  23..25      23      25
**  -23..-25   -25     -23
**  -23..25    -23      25
**  23..-25    -25      23
**  Returns pointer to '\0' at end of string if OK, sets *lo and *hi,
**  and guarantees *lo <= *hi.
**  Otherwise, returns pointer to start of string and does not set *lo or *hi.
*/
extern char    *numeric_range(char *str, long *lo, long *hi);

#endif	/* RANGE_H */
