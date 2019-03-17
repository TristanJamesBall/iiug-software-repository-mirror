/* $Id: vector.h,v 1.1 2002/10/22 15:33:16 rix Exp $ */

/*
	vector.h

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
 * $Log: vector.h,v $
 * Revision 1.1  2002/10/22 15:33:16  rix
 * Initial revision
 *
 */


#ifndef VECTOR_H
	#define VECTOR_H

	int		new_vector(int incr, void (free_elem) (void*));
	void	destroy_vector(int vector_id);

	int		get_size(int vector_id);
	int		get_count(int vector_id);

	int		insert_elem(int vector_id, void *elem);
	void	*get_elem(int vector_id, int pos);
	void	delete_elem(int vector_id, int pos);

	void	delete_all(int vector_id);

	#define VECTOR_ERROR -1
#endif

