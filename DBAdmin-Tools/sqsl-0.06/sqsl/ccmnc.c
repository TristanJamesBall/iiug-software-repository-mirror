/*
	CCMNC.c  -  Functions used by C functions only

	The 4glWorks application framework
	The Structured Query Scripting Language
	Copyright (C) 1992-2009 Marco Greco (marco@4glworks.com)

	Initial release: Oct 92
	Current release: Jan 09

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

#include <string.h>
#include <stdlib.h>
#include "ccmpc.h"
#include "ccmnc.h"
#define MINHASHLIST 4

/*
**  Internal routine to clip strings
*/
fgw_clip(c)
char *c;
{
    char *p;
    int i;

    i=1;
    if (c)
    {
	while (*c)
	{
	    if (*c!=' ')
		i=1;
	    else if (i)
	    {
		p=c;
		i=0;
	    }
	    c++;
	}
	if (!i)
	    *p=0;
    }
}

/*
**  returns the position of a substring within a string
*/
fgw_pos(s1, s2)
char *s1, *s2;
{
    char *p, *q, *r;

    if (!*s2)
	return 0;
    for (p=s1; *p;)
    {
	r=p++;
	q=s2;
	while (*r==*q)
	{
	    r++;
	    q++;
	    if (!*q)
		return p-s1;
	}
    }
    return 0;
}

/*
**  moves buffer contents (memmove not available in all systems)
*/
fgw_move(d, s, c)
char *d, *s;
int c;
{
    if (d>s)
    {
	d+=c;
	s+=c;
	while (c--)
	    *--d=*--s;
    }
    else
	while (c--)
	    *d++=*s++;
}

#if defined (I4GLVER) || defined(A4GL)
/*
**  pops a char, allocating appropriate mem amount
*/
char *fgw_popquote()
{
    char *p, *q;
    int l;
    char b[2];

    p=(char *) malloc(36000);
    if (p)
    {
	popquote(p, 32000);
	fgw_clip(p);
/*
** buffer is going to be 10% bigger than the string being popped and at
** least 10 chars more. if you exceed this amount, expect a core dump!
*/
	if ((l=strlen(p))<100)
	   l+=10;
	else
	   l+=(l/10);
	if (q=(char *) realloc(p, l))
	    p=q;		/* defensive code, really */
    }
    else popquote(&b, 2);	/* clear stack */
    return(p);
}
#endif

/*
** int comparison
*/
int fgw_intcmp(e1, e2)
fgw_listentry *e1, *e2;
{
    return e1->int_id-e2->int_id;
}

/*
** string comparison
*/
int fgw_strcmp(e1, e2)
fgw_listentry *e1, *e2;
{
    return strcmp(e1->char_id, e2->char_id);
}

/*
** ints we don't really hash
*/
unsigned int fgw_inthash(e)
fgw_listentry *e;
{
#ifdef __STDC__
    return (unsigned int) e->int_id;;
#else
    return e->int_id & (MAXINT>>1);
#endif
}

/*
**  string hash function
*/
unsigned int fgw_strhash(e)
fgw_listentry *e;
{
    char *c;
    unsigned long h;
 
    h=0;
    c=e->char_id;
    while (*c)
	h=*c++ +65599*h;
#ifndef __STDC__
    h&=(MAXINT>>1);     /* avoid negative hashes! */
#endif
    return h;
}

/*
**  search list entry
*/
fgw_listentry *fgw_listsearch(e, list)
fgw_listentry *e;
fgw_listtype *list;
{
    unsigned int h;
    int p;
    fgw_listhash *hp=&list->root;
    fgw_listentry *t;

    h=(list->hash)(e);
    for (;;)
    {
	p=h % hp->size;
/*
** we have hit a list, finally
*/
	if (hp->hash[p].count>0)
	{
	    t=(fgw_listentry *) hp->hash[p].down;
	    while (t)
	    {
		if (!(list->cmpr)(t, e) && t->signature==e->signature)
		    return t;
		t=t->hashprev;
	    }
	    return NULL;
	}
/*
** yet another hash
*/
	else if (hp->hash[p].count<0)
	    hp=hp->hash[p].down;
/*
** empty, exit
*/
	else
	    return NULL;
    }
}

/*
** scans list
*/
fgw_listentry *fgw_listnext(list, el)
fgw_listtype *list;
fgw_listentry *el;
{
    if (el)
	return el->prev;
    else
	return list->head;
}

/*
**  add entry to list
*/
fgw_newentry(entry, list)
fgw_listentry *entry;
fgw_listtype *list;
{
    unsigned int h;
    int p;
    fgw_listhash *hp=&list->root, *nhp;
    fgw_listentry *t, *nt;

    if (list->base)
	entry->int_id=list->base++;
    entry->prev=list->head;
    if (list->head)
	list->head->next=entry;
    entry->next=NULL;
    list->head=entry;
    h=(list->hash)(entry);
/*
** follow hash hierarchy
*/
    for (;;)
    {
	p=h % hp->size;
	if (hp->hash[p].count<0)
	    hp=hp->hash[p].down;
/*
** found list, there is no space, split
*/
	else if (hp->hash[p].count>=hp->size-1 && hp->size>MINHASHLIST)
	{
/*
** undo insert in case of error
*/
	    if (!(nhp=(fgw_listhash *) malloc(sizeof(fgw_listhash))))
	    {
		status=FGW_ENOMEM;
		list->head=entry->prev;
		if (entry->prev)
		    entry->prev->next=NULL;
		return;
	    }
	    byfill(nhp, 0, sizeof(fgw_listhash));
	    nhp->size=hp->size-1;
	    nhp->up=hp;
	    nhp->pos=p;
	    t=(fgw_listentry *) hp->hash[p].down;
	    hp->hash[p].down=nhp;
	    hp->hash[p].count=-1;
/*
** append all entries
*/
	    while (t)
	    {
		nt=t;
		t=t->hashprev;
		p=nt->hash % nhp->size;
		nhp->hash[p].count++;
		nt->up=nhp;
		nt->hashprev=(fgw_listentry *) nhp->hash[p].down;
		nt->hashnext=NULL;
		nhp->hash[p].down=(fgw_listhash *) nt;
		if (nt->hashprev)
		    nt->hashprev->hashnext=nt;
	    }
/*
** next loop will append entry
*/
	    hp=nhp;
	}
/*
** add to this hash
*/
	else
	{
	    entry->up=hp;
	    entry->hash=h;
	    entry->hashnext=NULL;
	    entry->hashprev=(fgw_listentry *) hp->hash[p].down;
	    if (entry->hashprev)
		entry->hashprev->hashnext=entry;
	    hp->hash[p].down=(fgw_listhash *) entry;
	    hp->hash[p].count++;
	    return;
	}
    }
}

/*
**  remove entry from list
*/
fgw_dropentry(entry, list)
fgw_listentry *entry;
fgw_listtype *list;
{
    int p;
    fgw_listhash *hp;
    fgw_listentry *t;

/*
** detach from list
*/
    if (list->head==entry)
    {
	list->head=entry->next;
	if (list->head)
	   list->head->next=NULL;
    }
    else
    {
	entry->next->prev=entry->prev;
	if (entry->prev)
	    entry->prev->next=entry->next;
    }
/*
** detach from hash
*/
    hp=entry->up;
    p=entry->hash % hp->size;
    hp->hash[p].count--;
    if (hp->hash[p].down==(fgw_listhash *) entry)
    {
	hp->hash[p].down=(fgw_listhash *) entry->hashprev;
	if (entry->hashprev)
	    entry->hashprev->hashnext=NULL;
    }
    else
    {
	entry->hashnext->hashprev=entry->hashprev;
	if (entry->hashprev)
	    entry->hashprev->hashnext=entry->hashnext;
    }
/*
** shrink yierarchy
*/
    if (hp->up)
    {
	int c=0;

	for (p=0; p<hp->size; p++)
	{
	    if (hp->hash[p].count<0)
	    {
		c=-1;
		break;
	    }
	    c+=hp->hash[p].count;
	}
/*
** only if all buckets contain lists (and not other hashes)
** and there are less than size entries
*/
	if (c>=0 && c<hp->size)
	{
	    hp->up->hash[hp->pos].count=c;
	    hp->up->hash[hp->pos].down=NULL;
	    for (p=0; p<hp->size; p++)
	    {
		if (hp->hash[p].count)
		{
		    if (hp->up->hash[hp->pos].down)
		    {
			t=(fgw_listentry *) hp->hash[p].down;
			while (t->hashprev)
			    t=t->hashprev;
			t->hashprev=(fgw_listentry *) hp->up->hash[hp->pos].down;
			t->hashprev->hashnext=t;
			hp->up->hash[hp->pos].down=hp->hash[p].down;
		    }
		    else
			hp->up->hash[hp->pos].down=hp->hash[p].down;
		}
	    }
	}
    }
    free(entry);
}

/*
** initializes stack structure
*/
fgw_stackinit(stack, size)
fgw_stacktype *stack;
int size;
{
    stack->size=size;
    stack->count=0;
    stack->len=0;
    stack->stack=NULL;
}

/*
** frees stack structure
*/
fgw_stackfree(stack, clear)
fgw_stacktype *stack;
void (*clear)();
{
    int i;
    char *s;

    if (clear)
        for (i=0, s=stack->stack; i<stack->count; i++, s+=stack->size)
	    (*clear)(s);
    if (stack->stack)
	free(stack->stack);
    stack->len=0;
    stack->count=0;
    stack->size=0;
    stack->stack=NULL;
}

/*
** pushes element onto stack
*/
fgw_stackpush(stack, element)
fgw_stacktype *stack;
char *element;
{
    char *dummy;

    if (stack->len==stack->count || !stack->len)
    {
	if (!(dummy=(char *) realloc(stack->stack, (stack->len+10)*stack->size)))
	{
	    status=FGW_ENOMEM;
	    return;
	}
	stack->len+=10;
	stack->stack=dummy;
    }
    fgw_move(stack->stack+(stack->count*stack->size), element, stack->size);
    stack->count++;
}

/*
** pops element off stack
*/
char *fgw_stackpop(stack)
fgw_stacktype *stack;
{
    if (stack->count)
    {
	stack->count--;
	return stack->stack+(stack->count*stack->size);
    }
    else
	return NULL;
}

/*
** peeks top of stack
*/
char *fgw_stackpeek(stack)
fgw_stacktype *stack;
{
    if (stack->count)
	return stack->stack+((stack->count-1)*stack->size);
    else
	return NULL;
}

/*
** drops n elements off stack
*/
fgw_stackdrop(stack, n)
fgw_stacktype *stack;
int n;
{
    if (n>0)
	if (stack->count>=n)
	    stack->count-=n;
	else
	    stack->count=0;	/* FIXME: tighter error checking */
}

/* circular linked list going backwards (allows fast ordered inserts)
   linked list going forward (easy end of list test) */


/*
** attach element to temporary space
*/
fgw_tssattach(head, element)
fgw_tsstype **head;
char *element;
{
    fgw_tsstype *p;
 
    p=(fgw_tsstype *) ((char *) element-2*sizeof(char *));
    if (*head)
    {
	(*head)->prev->next=p;
	p->prev=(*head)->prev;
	(*head)->prev=p;
    }
    else
    {
	p->prev=p;
	(*head)=p;
    }
    p->next=NULL;
}

/*
** detach element from temporary space
*/
fgw_tssdetach(head, element)
fgw_tsstype **head;
char *element;
{
    fgw_tsstype *s;
 
    s=(fgw_tsstype *) ((char *) element-2*sizeof(char *));
    if (s==*head)
    {
	*head=s->next;
	if (*head)
	    (*head)->prev=s->prev;    
    }
    else
    {
	if (s->next)
	{
	    s->prev->next=s->next;
	    s->next->prev=s->prev;
	}
	else
	{
	    s->prev->next=NULL;
	    (*head)->prev=s->prev;
	}
    }
}

/*
** allocate temporary space
*/
char *fgw_tssmalloc(head, size)
fgw_tsstype **head;
int size;
{
    fgw_tsstype *p;
 
    if (!(p=(fgw_tsstype *) malloc(size+sizeof(fgw_tsstype))))
    {
	status=FGW_ENOMEM;
	return NULL;
    }
    fgw_tssattach(head, &(p->string));
    return &(p->string);
}


/*
** reallocate temporary space
*/
char *fgw_tssrealloc(head, element, size)
fgw_tsstype **head;
char *element;
int size;
{
    fgw_tsstype *p, *n;
 
    if (!element)
	return fgw_tssmalloc(head, size);
    p=(fgw_tsstype *) ((char *) element-2*sizeof(char *));
    if (n=(fgw_tsstype *) realloc(p, size+sizeof(fgw_tsstype)))
    {
	if (*head==p)
	    *head=n;
	else
	    n->prev->next=n;
	if (n->next)
	    n->next->prev=n;
	return &(n->string);
    }
    else
    {
	status=FGW_ENOMEM;
	return NULL;
    }
}

/*
** free temporary space
*/
fgw_tssfree(head, element)
fgw_tsstype **head;
char *element;
{
    fgw_tsstype *s;
 
    s=(fgw_tsstype *) ((char *) element-2*sizeof(char *));
    fgw_tssdetach(head, element);
    free(s);
}

/*
** drop temporary space
*/
fgw_tssdrop(head)
fgw_tsstype **head;
{
    fgw_tsstype *h, *n;
 
    h=*head;
    while (n=h)         /* not an error */
    {
        h=h->next;
        free(n);
    }
    *head=NULL;
}

/*
** hash function
*/
fgw_hash(s, b)
char *s;
long b;
{
    char *c;
    unsigned long h;
 
    h=0;
    c=s;
    while (*c)
	h=*c++ +65599*h;
#ifndef __STDC__
    h&=(MAXINT>>1);     /* avoid negative hashes! */
#endif
    return (h%b);
}
