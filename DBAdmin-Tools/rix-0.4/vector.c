static char ident[] = "@(#) $Id: vector.c,v 1.2 2002/11/20 11:06:49 rix Exp $";

/*
	vector.c

    rix - Remote InformiX
    Copyright (C) 2002  Oninit

	Richard Harnden <rh@oninit.com>


    This program is free software; you can redistribute it and/or modify
    it under the terms of the GNU General Public License as published by
    the Free Software Foundation; either version 2 of the License, or
    (at your option) any later version.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
    GNU General Public License for more details.

    You should have received a copy of the GNU General Public License
    along with this program; if not, write to the Free Software
    Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA  02111-1307  USA
*/

/*
 * $Log: vector.c,v $
 * Revision 1.2  2002/11/20 11:06:49  rix
 * inline'd get_elem_
 *
 * Revision 1.1  2002/10/22 15:13:58  rix
 * Initial revision
 *
 */


#include "vector.h"

#ifdef HAVE_CONFIG_H
	#include "config.h"
#endif

#include <stdlib.h>

#ifndef NULL
	#define NULL 0
#endif

	typedef struct vector_s
	{
		int		count;		/* current filled # of elements */
		int		size;		/* current malloc'd # of elements */
		int		incr;		/* increase size by incr */
		void	**elements;	/* contents */
	} vector_t;

	typedef struct vector_info_s
	{
		int			vector_id;
		vector_t	*vector;
		void		(*free_elem) (void*);
		char		pad[4];
	} vector_info_t;

	static	vector_info_t	*new_vector_info(void);
	static	void			free_vector_info(void *ptr);

	static	vector_t		*malloc_vector(int incr);

	static inline void		*get_elem_(vector_t *vector, int pos);

	static int				insert_elem_(vector_t *vector, void *elem);

	static void				delete_elem_(vector_t *vector, int pos,
											void (free_elem) (void*));
	static void				delete_all_(vector_t *vector,
											void (free_elem) (void*));

	static vector_info_t	*get_vector_info(int vector_id);

	static void				free_vector_(vector_t *vector,
											void (free_elem) (void*));

	static int				insert_elem_x(vector_t *vector, void *elem);

	static void				delete_elem_x(vector_t *vector, int pos,
											void (free_elem) (void*));

	static void				void_free(void *ptr);

static vector_t *vector_list=(vector_t*) NULL;	/* of vector_info_t*s */

int		new_vector(int incr, void (free_elem) (void*))
{
	vector_t		*vector;
	vector_info_t	*vector_info;
	int				vector_id;

	if	( vector_list == (vector_t*) NULL )
	{
		if	( (vector_list=malloc_vector(32)) == (vector_t*) NULL )
			return(VECTOR_ERROR);
	}

	if	( (vector_info=new_vector_info()) == (vector_info_t*) NULL )
		return(VECTOR_ERROR);

	vector_id=insert_elem_x(vector_list, (void*) vector_info);

	if	( (vector=malloc_vector(incr)) == (vector_t*) NULL )
		return(VECTOR_ERROR);

	vector_info->vector_id = vector_id;
	vector_info->vector = vector;
	vector_info->free_elem = free_elem;

	return(vector_id);
}

void	destroy_vector(int vector_id)
{
	vector_info_t	*info;

	if	( (info=get_vector_info(vector_id)) == (vector_info_t*) NULL )
		return;

	free_vector_(info->vector, info->free_elem);

	info->vector_id=-1;
	info->vector=(vector_t*) NULL;
	info->free_elem=void_free;

	delete_elem_x(vector_list, vector_id, free_vector_info);
}

int		get_size(int vector_id)
{
	vector_info_t	*info;

	if	( (info=get_vector_info(vector_id)) == (vector_info_t*) NULL )
		return(-1);

	return(info->vector->size);
}

int		get_count(int vector_id)
{
	vector_info_t	*info;

	if	( (info=get_vector_info(vector_id)) == (vector_info_t*) NULL )
		return(-1);

	return(info->vector->count);
}

int		insert_elem(int vector_id, void *elem)
{
	vector_info_t	*info;
	int				pos;

	if	( (info=get_vector_info(vector_id)) == (vector_info_t*) NULL )
		return(-1);

	pos=insert_elem_(info->vector, elem);

	return(pos);
}

void	*get_elem(int vector_id, int pos)
{
	vector_info_t	*info;

	if	( (info=get_vector_info(vector_id)) == (vector_info_t*) NULL )
		return((void*) NULL);

	return(get_elem_(info->vector, pos));
}

void	delete_elem(int vector_id, int pos)
{
	vector_info_t	*info;
	vector_t		*vector;

	if	( (info=get_vector_info(vector_id)) == (vector_info_t*) NULL )
		return;

	vector=info->vector;

	delete_elem_(info->vector, pos, info->free_elem);
}

void	delete_all(int vector_id)
{
	vector_info_t	*info;
	vector_t		*vector;

	if	( (info=get_vector_info(vector_id)) == (vector_info_t*) NULL )
		return;

	vector=info->vector;

	delete_all_(info->vector, info->free_elem);
}

/* private ... */

static void void_free(void *ptr)
{
	/* do nothing */
}

static	vector_info_t	*new_vector_info()
{
	vector_info_t	*info;

	if	( (info=(vector_info_t*) malloc(sizeof(vector_info_t))) != (vector_info_t*) NULL )
	{
		info->vector_id=-1;
		info->vector=(vector_t*) NULL;
		info->free_elem=void_free;
	}

	return(info);
}

static void	free_vector_info(void *ptr)
{
	free(ptr);
}

static	vector_t	*malloc_vector(int incr)
{
	vector_t	*vector;
	int			i;

	/* if incr is 1, then sometime get segvs on freeing realloc'd elements */
	incr=128;

	if	( (vector=(vector_t*) malloc(sizeof(vector_t))) == NULL )
	{
		return((vector_t*) NULL);
	}

	if	( (vector->elements=(void**) malloc(sizeof(void*) * incr)) == NULL)
	{
		return((vector_t*) NULL);
	}

	vector->count=0;
	vector->size=incr;
	vector->incr=incr;

	for	(i=0;i<incr;i++)
		vector->elements[i]=(void*) NULL;

	return(vector);
}


static inline void	*get_elem_(vector_t *vector, int pos)
{
	return((pos < 0 || pos >= vector->count) ? (void*) NULL : vector->elements[pos]);
}

static int	insert_elem_(vector_t *vector, void *elem)
{
	void	**tmp;
	int		i, old_size, new_size;
	int		pos;

	if	( vector->size == vector->count )
	{
		old_size=vector->size;
		new_size=old_size + vector->incr;

		tmp=(void**) realloc(vector->elements, (sizeof(void*) * new_size));

		if	( tmp == (void**) NULL )
			return(VECTOR_ERROR);

		vector->elements=tmp;
		vector->size=new_size;

		for	(i=old_size;i<new_size;i++)
			vector->elements[i]=(void*) NULL;
	}

	pos=vector->count;
	vector->count++;

	vector->elements[pos]=elem;

	return(pos);
}

static void	delete_elem_(vector_t *vector, int pos, void (free_elem) (void*))
{
	int	i, j;

	if	( pos < 0 || pos >= vector->count ) return;

	free_elem(vector->elements[pos]);
	vector->elements[pos]=(void*) NULL;

	for	(i=pos;i<vector->count;i++)
	{
		j=i+1;

		vector->elements[i]=vector->elements[j];
		vector->elements[j]=(void*) NULL;
	}

	vector->count--;
}

static void	delete_all_(vector_t *vector, void (free_elem) (void*))
{
	int	i;
	int	n;

	if	( vector->elements != (void**) NULL )
	{
		n=vector->count;

		for (i=n;i>=0;--i)
		{
			if	( vector->elements[i] != (void*) NULL )
			{
				free_elem(vector->elements[i]);
				vector->elements[i]=(void*) NULL;
			}
		}
	}

	vector->count=0;
}

static vector_info_t *get_vector_info(int vector_id)
{
	vector_info_t	*info;

	if	( vector_list == (vector_t*) NULL )
		return((vector_info_t*) NULL);

	if	( vector_id >= vector_list->count )
		return((vector_info_t*) NULL);

	info=(vector_info_t*) get_elem_(vector_list, vector_id);

	if	( info == (vector_info_t*) NULL )
		return((vector_info_t*) NULL);

	if	( info->vector_id != vector_id )
		return((vector_info_t*) NULL);

	return(info);
}

static void	free_vector_(vector_t *vector, void (free_elem) (void*))
{
	if	( vector == (vector_t*) NULL )
		return;

	delete_all_(vector, free_elem);

	free((void*) vector->elements);
	vector->elements=(void**) NULL;

	free((void*) vector);
}

/* these for vector_list ... */

static int	insert_elem_x(vector_t *vector, void *elem)
{
	int		i;
	int		pos;

	pos=-1;

	for	(i=0;i<vector->size;i++)
	{
		if	( vector->elements[i] == (void*) NULL )
		{
			pos=i;
			break;
		}
	}

	if	( pos != -1 )
	{
		vector->elements[pos]=elem;

		if	( pos == vector->count )
			vector->count++;

		return(pos);
	}

	return(insert_elem_(vector, elem));
}

static void	delete_elem_x(vector_t *vector, int pos, void (free_elem) (void*))
{
	int		i;

	if	( pos < 0 || pos >= vector->count ) return;

	free_elem(vector->elements[pos]);
	vector->elements[pos]=(void*) NULL;

	vector->count=0;
	for	(i=0;i<vector->size;i++)
	{
		if	( vector->elements[i] != (void*) NULL )
		{
			vector->count=i+1;
		}
	}
}

