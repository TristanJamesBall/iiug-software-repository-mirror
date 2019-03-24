/* $Header: /vol/tag/isqlperl/RCS/usersub.c,v 1.2 1993/09/05 22:26:53 bill Exp $
 *
 * $Log: usersub.c,v $
 * Revision 1.2  1993/09/05  22:26:53  bill
 * added license
 *
 * Revision 1.1  1993/09/05  22:25:12  bill
 * Initial revision
 *
 * Revision 4.0  91/03/20  01:56:34  lwall
 * 4.0 baseline.
 * 
 * Revision 3.0.1.1  90/08/09  04:06:10  lwall
 * patch19: Initial revision
 * 
 */
/*
     This file is part of the isql system.
   
     (c) Copyright 1993 by William Hails
         All rights reserved.
   
       This program is free software; you can redistribute it and/or modify
       it under the terms of the GNU General Public License as published by
       the Free Software Foundation.
   
       This program is distributed in the hope that it will be useful, 
       but WITHOUT ANY WARRANTY; without even the implied warranty of 
       MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
       GNU General Public License for more details.
   
       You should have received a copy of the GNU General Public License
       along with this program; if not, write to the Free Software
       Foundation, Inc., 675 Mass Ave, Cambridge, MA 02139, USA.
   
     You can email me as bill@tardis.co.uk or write to William Hails, CLI
     Connect Ltd., 19, Quarry Street, Guildford, Surrey, GU1 3UY. England.
*/

#include "EXTERN.h"
#include "perl.h"

int
userinit()
{
    init_isql();
}

