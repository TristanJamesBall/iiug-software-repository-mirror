#	MAKEFILE.am - Aubit 4gl SQSL library automake defs
#
#	The Structured Query Scripting Language
#	Copyright (C) 1992-2009 Marco Greco (marco@4glworks.com)
#
#	Initial release: Feb 05
#	Current release: Jan 09
#
#	This library is free software; you can redistribute it and/or
#	modify it under the terms of the GNU Lesser General Public
#	License as published by the Free Software Foundation; either
#	version 2.1 of the License, or (at your option) any later version.
#
#	This library is distributed in the hope that it will be useful,
#	but WITHOUT ANY WARRANTY; without even the implied warranty of
#	MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
#	Lesser General Public License for more details.
#
#	You should have received a copy of the GNU Lesser General Public
#	License along with this library; if not, write to the Free Software
#	Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA 02111-1307 USA

COMPILE = $(INFORMIXC) -I$(ESQLINC) -I$(AUBITINCLDIR) -DA4GL $(DNT)
lib_LIBRARIES = libsqslaubit.a
libsqslaubit_a_SOURCES = cascc.c cbytc.c cexpc.c chstc.c csqpc.c \
			 csqxc.c ccmnc.c cfioc.c clddc.c csqoc.c csqsc.c \
			 csqic.c csqpy.y cascc.h ccmpc.h cexpc.h cfnmc.h \
			 chstc.h csqhc.h csqpc.h csqsc.h ccmnc.h cfioc.h \
			 csqec.h csqoc.h csqrc.h csqxc.h

# FIXME - work out dependencies
.y.c:
	$(YACCCMP)

.c.o:
	$(COMPILE) -c -o $@ $<
