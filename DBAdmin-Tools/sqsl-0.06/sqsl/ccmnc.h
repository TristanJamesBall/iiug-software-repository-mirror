/*
	CCMNC.h  -  Functions used by C functions only, definitions

	The 4glWorks application framework
	The Structured Query Scripting Language
	Copyright (C) 1992-2006 Marco Greco (marco@4glworks.com)

	Initial release: Oct 99
	Current release: Jul 06

	This library is free software; you can redistribute it and/or
	modify it under the terms of the GNU Lesser General Public
	License as published by the Free Software Foundation; either
	version 2.1 of the License, or (at your option) any later version.

	This library is distributed in the hope that it will be useful,
	but WITHOUT ANY WARRANTY; without even the implied warranty of
	MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
	Lesser General Public License for more details.

	You should have received a copy of the GNU Lesser General Public
	License along with this library; if not, write to the Free Software
	Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA 02111-1307 USA
*/

#ifndef CCMNC_H

#ifndef __STDC__
#define void int
#define unsigned
#endif

#include <errno.h>

/*
** we do not require ordered access, but need to locate single list elements
** quickly. to this end,  we use a hierarchical hash structure: a tree of 
** hash buckets of decreasing sizes. the cost of walking the tree is always
** FGW_LISTHASHSZ comparisons at most (unless all the keys share the same
** value, that is), independently of the tree depth, and since there's no
** sorting or rebalancing to do, tree maintenance is fairly cheap.
*/
#define FGW_LISTHASHSZ 10

typedef struct listhash
{
    int size;
    struct listhash *up;
    int pos;
    struct
    {
	struct listhash *down;
	int count;
    } hash[FGW_LISTHASHSZ];
} fgw_listhash;

typedef struct fgw_list
{
    char *char_id;
    int int_id;
    unsigned int hash;
    int signature;
    struct fgw_list *next,
		    *prev,
		    *hashnext,
		    *hashprev;
    fgw_listhash *up;
} fgw_listentry;

typedef struct
{
    int base;
    int notfound;
    int (*cmpr)();
    unsigned int (*hash)();
    fgw_listhash root;
    fgw_listentry *head;
} fgw_listtype;

extern int fgw_intcmp();
extern int fgw_strcmp();
extern unsigned int fgw_inthash();
extern unsigned int fgw_strhash();

#define FGW_LISTSERIAL(arg1, arg2) fgw_listtype arg1 = {		\
   1,									\
   arg2,								\
   fgw_intcmp,								\
   fgw_inthash,								\
   FGW_LISTHASHSZ							\
}

#define FGW_LISTINT(arg1, arg2) fgw_listtype arg1 = {			\
   0,									\
   arg2,								\
   fgw_intcmp,								\
   fgw_inthash,								\
   FGW_LISTHASHSZ							\
}

#define FGW_LISTCHAR(arg1, arg2) fgw_listtype arg1 = {			\
   0,									\
   arg2,								\
   fgw_strcmp,								\
   fgw_strhash,								\
   FGW_LISTHASHSZ							\
}

#define FGW_LISTRAW(arg1, arg2, arg3, arg4) fgw_listtype arg1 = {	\
   0,									\
   arg2,								\
   arg3,								\
   arg4,								\
   FGW_LISTHASHSZ							\
}

typedef struct fgw_stack
{
    int len;
    int count;
    int size;
    char *stack;
} fgw_stacktype;

typedef struct fgw_tss
{
    struct fgw_tss *next;
    struct fgw_tss *prev;
    char string;
} fgw_tsstype;

extern char *fgw_popquote();
extern fgw_listentry *fgw_listsearch();
extern fgw_listentry *fgw_listnext();
extern char *fgw_stackpop();
extern char *fgw_stackpeek();
extern char *fgw_tssmalloc();
extern char *fgw_tssrealloc();

#define FGW_EINVAL	EINVAL	/* invalid parameter */
#define FGW_ENOMEM	-1319	/* out of memory */
#define FGW_EBUSY	-107	/* item is locked */
#define FGW_ENOSYS	-999	/* not implemented */
#define CCMNC_H
#endif
