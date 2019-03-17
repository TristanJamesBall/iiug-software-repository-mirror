static char ident[] = "@(#) $Id: rixnet.c,v 1.1 2002/10/22 15:09:15 rix Exp $";

/*
	rixnet.c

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
 * $Log: rixnet.c,v $
 * Revision 1.1  2002/10/22 15:09:15  rix
 * Initial revision
 *
 */


#include "rixnet.h"

#ifdef HAVE_CONFIG_H
	#include "config.h"
#endif

#include <string.h>
#include <stdlib.h>
#include <sys/types.h>
#include <sys/socket.h>
#include <netinet/in.h>

#ifndef NULL
	#define NULL 0
#endif

int	send_x(int s, const char *what, const char *data)
{
	unsigned short l, n;
	int				m, i;

	if	( (i=send(s, (void*) what, 5, 0)) != 5 )
	{
		return(0);
	}
	
	if	( !recv_okay(s) )
	{
		return(0);
	}

	l=strlen(data) + 1;
	n=htons(l);
	m=sizeof(n);

	if	( (i=send(s, (void*) &n, m, 0)) != m )
	{
		return(0);
	}

	if	( !recv_okay(s) )
	{
		return(0);
	}

	if	( (i=send(s, (void*) data, l, 0)) != l )
	{
		return(0);
	}

	if	( !recv_okay(s) )
	{
		return(0);
	}

	return(1);
}

void	*recv_x(int s, const char *what)
{
	unsigned short l, n;
	int				m;
	char		*buf;
	char		*rwhat;

	m=sizeof(unsigned short);

	rwhat=recv_what(s);

	if	( rwhat==(char*) NULL )
	{
		return((char*) NULL);
	}

	if	( strcmp(what, rwhat) != 0 )
	{
		free(rwhat);
		return((char*) NULL);
	}

	free(rwhat);

	if	( send_okay(s) )
	{
		if	(	recv(s, (void*) &n, m, 0) == m
				&&	send_okay(s)
			)
		{
			l=ntohs(n);
			buf=(char*) malloc(sizeof(char) * l);

			if	(	recv(s, (void*) buf, l, 0) == l )
			{
				buf[--l]='\0';

				if	( !send_okay(s) )
				{
					free(buf);
				}

				return(buf);
			}
			else
			{
				free(buf);
			}
		}
	}

	return((char*) NULL);
}

int	recv_okay(int s)
{
	char	rbuf[5];

	if	( recv(s, (void*) rbuf, 5, 0) == 5 )
	{
		if	( strcmp(rbuf, "OKAY") == 0 )
		{
			return(1);
		}
	}

	return(0);
}

int	send_okay(int s)
{
	int	n;

	if	( (n=send(s, (void*) "OKAY", 5, 0)) == 5 )
	{
		return(1);
	}
	else
	{
		return(0);
	}
}

char	*recv_what(int s)
{
	char	*rwhat;
	int		i;

	rwhat=(char*) malloc(sizeof(char) * 5);

	if	( (i=recv(s, (void*) rwhat, 5, 0)) != 5 )
	{
		free(rwhat);
		rwhat=(char*) NULL;
	}

	return(rwhat);
}
