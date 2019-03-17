/* $Id: rix.h,v 1.1 2002/10/22 15:32:06 rix Exp $ */

/*
	rix.h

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
 * $Log: rix.h,v $
 * Revision 1.1  2002/10/22 15:32:06  rix
 * Initial revision
 *
 */


#ifndef RIX_H
	#define RIX_H

	char			*rix_get_rixhost(void);

	int				rix_connect(const char *hostname);
	/* rix_connect return +ve on success, or one of ... */
	#define	RIX_UNKNOWN_HOST	-1	/* cannot get hostent for 'hostname' */
	#define RIX_NO_SERVICE		-2	/* 'rix' is not in /etc/services */
	#define RIX_SOCKET			-3	/* cannot create socket */
	#define RIX_CONNECT			-4	/* cannot connect to socket */
	/* ... on error */

	void			rix_disconnect(int rix_id);

	/* rix_set_user is not implemented */
	int				rix_set_user(int rix_id,
								const char *username,
								const char *passwd);

	int				rix_new_command(int rix_id,
								const char *instance,
								const char *command);

	char			*rix_get_host(int rix_id, int cmd_id);

	void			rix_free_command(int rix_id, int cmd_id);

	int				rix_check_command(int rix_id, int cmd_id);
	int				rix_execute_command(int rix_id, int cmd_id);

	int				rix_get_output(int rix_id, int cmd_id);
	unsigned short	rix_get_exitcode(int rix_id, int cmd_id);

	int				rix_get_hosts(int rix_id);
	int				rix_get_instances(int rix_id, const char *host);

	/* rix_check_command and rix_execute_command return one of ... */
	#define	RIX_OKAY			0	/* okay, command exitcode is in errno */
	#define	RIX_REFER			1	/* instance is on another host */
	#define	RIX_PERMISSION		2	/* permission denied */
	#define	RIX_COMMAND			3	/* unknown command */
	#define	RIX_INSTANCE		4	/* unknown instance */
	#define	RIX_NO_CONNECTION	-4	/* no connection */
	#define	RIX_NO_COMMAND		-1	/* no command */
	#define RIX_NOT_EXECUTED	-2
	#define RIX_ERROR			-3
#endif	/* RIX_H */

