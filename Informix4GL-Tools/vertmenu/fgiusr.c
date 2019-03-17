/*

	fgiusr.c - sample fgiusr.c for vertlib.c

	Marco Greco (marcog@ctonline.it), Catania, Italy

	Initial release: Nov 92
	Current release: Apr 96

*/
#include "fgicfunc.h"

int help_ok();
int readkey();

cfunc_t usrcfuncs[] =
    {
    "help_ok", help_ok, 0,
    "readkey", readkey, 0,
    0, 0, 0
    };
