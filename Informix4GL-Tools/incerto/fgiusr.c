/*

	fgiusr.c - sample fgiusr.c for incerto.c

	Marco Greco (marcog@ctonline.it), Catania, Italy

	Initial release: Nov 92

*/
#include "fgicfunc.h"

int get_rand();
int start_rand();
int say_seed();
int get_seed();

cfunc_t usrcfuncs[] = 
    {
    "get_rand", get_rand, 1,
    "start_rand", start_rand, 1,
    "say_seed", say_seed, 0,
    "get_seed", get_seed, 0,
    0, 0, 0
    };
