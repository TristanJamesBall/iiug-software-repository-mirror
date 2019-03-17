/* $Id: token.h,v 1.1 2002/10/22 15:33:35 rix Exp $ */

/*
	token.h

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
 * $Log: token.h,v $
 * Revision 1.1  2002/10/22 15:33:35  rix
 * Initial revision
 *
 */


#ifndef TOKEN_H
	#define	TOKEN_H

	void	init_tokens(void);

	int		new_tokens(void);	/* returns tokens_id */
	void	destroy_tokens(int tokens_id);

	void	add_line(int tokens_id, const char *txt,
						const void *in,
						void (callback) (int, int, int, const char*, const void*));

	void	add_token(int tokens_id, const char *token);

	void	set_tabstop(int tokens_id, int ts);

	char	*get_token(int tokens_id);
	char	*get_word(int tokens_id, char *word);

	int		get_curr_line(int tokens_id);
	int		get_curr_token(int tokens_id);

	int		no_more_tokens(int tokens_id);

	int		token_phrase(
				int tokens_id,
				const char *phrase,
				const void *param,
				void (callback) (int, int, int, const char*, const void*)
			);

	void	dump_tokens(int tokens_id);

	void	add_line_callback(int line, int pos, int ws, const char *token, const void *in);
#endif
