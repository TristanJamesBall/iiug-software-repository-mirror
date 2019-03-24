/*
**  File: Split.h
**
** About:
**
**     Header files for Split
**
**/
#include <stdio.h>
#include <stdlib.h>
#include <mi.h>

typedef struct {
	mi_char	    *	pchInterChar;
	mi_char		*	pchWhere;
	mi_char     *   pchDelim;
} Iter_Split_FParam;
