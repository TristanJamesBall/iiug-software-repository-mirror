/* $Id: rix_config.h,v 1.1 2002/10/22 15:33:01 rix Exp $ */

/*
	rix_config.h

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
 * $Log: rix_config.h,v $
 * Revision 1.1  2002/10/22 15:33:01  rix
 * Initial revision
 *
 */


#ifndef CFG_H
	#define CFG_H

	typedef struct cfg_s
	{
		int			filenames;		/* vector of char*s */
		int			tokens;			/* the tokens */
		int			info;
	} config_t;

	config_t			*new_config(const char *filename);

	void				free_config(void *ptr);

	void				syntax_error(config_t *config,
										const char *msg);

	void				save_file_info(int line,
										int token,
										int ws,
										const char *txt,
										const void *param);
#endif /* CFG_H */
