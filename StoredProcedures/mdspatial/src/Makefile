#!/bin/sh

# Informix DataBlade MdSpatial

# TARGET must be set to the location/filename
# of the platform-specific make include file.
include $(TARGET)

# ===============================================================
PROJECT_TITLE = MdSpatial


# Informix Locations
MI_INCL=$(INFORMIXDIR)/incl

# Compiler Directives
#DEBUG=NO_DEBUG
DEBUG=DEBUG
COORD_TYPE=COORD_DOUBLE


CFLAGS= -DMI_SERVBUILD -D$(DEBUG) -D$(COORD_TYPE) $(CC_PIC)  \
	-DUSR_BLD_NAME=\"MdSpatial\" \
	-I$(MI_INCL)/public -I$(MI_INCL)/esql -I$(MI_INCL) $(COPTS) \
	-I./ #-fast
LINKFLAGS = $(SHLIBLFLAG) $(SYSFLAG)


SPSRC =	bldSpatialTypes.c \
	bldSpatialMethods.c \
	bldGenericUtils.c \
	bldSpatialXConv.c \
	bldDebugProcs.c


SPOBJ=	bldSpatialTypes.o \
	bldSpatialMethods.o \
	bldGenericUtils.o \
	bldSpatialXConv.o \
	bldDebugProcs.o

HDR =	bldSpatialTypes.h \
	bldGeneric.h

CC  =	cc


.c.o:	$(SPSRC) $(HDR) 
	$(CC) $(CFLAGS) -c $*.c

# Make Spatial Blade using Informix Builitin Rtrees
splat:
	$(CC) $(CFLAGS) -c $(SPSRC)
	ld -dy -G -Bsymbolic -o MdSpatial.bld $(SPOBJ) \
	-ldl -lnsl -lsocket -lm \
	-fast

clean:
	/bin/rm -f *.o *bld 

