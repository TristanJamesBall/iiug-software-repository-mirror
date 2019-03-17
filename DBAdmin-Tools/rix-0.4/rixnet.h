/* $Id: rixnet.h,v 1.1 2002/10/22 15:32:36 rix Exp $ */

/*
	rixnet.h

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
 * $Log: rixnet.h,v $
 * Revision 1.1  2002/10/22 15:32:36  rix
 * Initial revision
 *
 */


#ifndef RIXNET_H
	#define RIXNET_H

	int		send_x(int s, const char *what, const char *data);
	void	*recv_x(int s, const char *what);
	int		recv_okay(int s);
	int		send_okay(int s);
	char	*recv_what(int s);
#endif
