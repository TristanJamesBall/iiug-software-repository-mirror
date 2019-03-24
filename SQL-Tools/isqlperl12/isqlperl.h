#ident "$Id: isqlperl.h,v 1.5 1993/12/08 16:13:15 bill Exp $"

/*---------------------------------------------------*
 *
 * Module:	isqlperl.h
 *
 * Purpose:	defines structs for cacheing cursor info
 *		for embedded sql in perl
 *
 * Author:	William Hails
 *
 * Date:	Sun Sep  5 11:35:49 BST 1993
 *
 *---------------------------------------------------*/
/*
     This file is part of the isqlperl system.
   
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

#define WARN(msg) do { if(dowarn) warn(msg); } while(0)

typedef enum cursorstate {
    closed,
    prepared,
    described,
    allocated,
    declared,
    opened
} cursorstate;

/* retain type and size info for &isql_types() */
struct sqltype_struct {
    short sqltype;
    short sqllen;
};

struct sqlta {
    short sqld;
    struct sqltype_struct *sqltype;
};

typedef struct {
    struct sqlda *udesc;
    struct sqlta *tdesc;
    char *buffer;
    cursorstate is_open;
    int sttmnttype;
    char *statement;
} cursor;
