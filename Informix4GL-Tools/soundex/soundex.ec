/* I/O Routines for the reporting functions of the mds 4gl database */

#include "mds.globals.h"

$include sqltypes;

#define SURNAMELEN  21
#define SOUNDEXLEN  5
#define UPSHIFT     ('a' - 'A')

/*
 * Args :   1st off - string to be `soundex'ed (usually a surname) 
 */

make_soundex (nargs)
int nargs;
{
    char    inputstr[SURNAMELEN];
    char    workstr[SURNAMELEN];
    char    longsoundex[SURNAMELEN];
    char    outputstr[SOUNDEXLEN];
    char    nullstr[SOUNDEXLEN];
    char    *inptr, *workptr, *outworkptr, *longsoundptr, *nodupsptr, *outptr;
    char    ch, oldch;

    rsetnull (CCHARTYPE, nullstr);

    if (nargs != 1) {

        /*
       * Close the database safely 
       */

        retquote (nullstr);
        return (1);
    }

    /*
    * Pop input string 
    */

    popquote (inputstr, SURNAMELEN);

    if ((risnull (inputstr)) || (*inputstr == '\0')) {
        retquote (nullstr);
        return (1);
    }
    inptr = inputstr;
    workptr = workstr;

    /*
    * Remove ALL non alphabetic characters and force to uppercase 
    */

    for (; ((ch = *inptr) != '\0'); inptr++)
        if ((ch >= 'A') && (ch <= 'Z'))
            *workptr++ = ch;
        else if ((ch >= 'a') && (ch <= 'z'))
            *workptr++ = (ch - UPSHIFT);

    *workptr = '\0';

    /*
    * Remove any duplicates at the beginning of the string 
    */

    for (outworkptr = workptr = workstr, oldch = '\0'; ((ch = *workptr) != '\0'); workptr++) {
        if (ch != oldch)
            *outworkptr++ = ch;
        oldch = ch;
    }

    *outworkptr = '\0';

    /*
    * Test whether soundex string has any alphabetic characters in it 
    */

    if (*workstr == '\0') {
        retquote (nullstr);
        return (1);
    }
    for (workptr = (workstr + 1), longsoundptr = longsoundex; ((ch = *workptr) != '\0'); workptr++)
        switch (ch) {
        case 'B':
        case 'F':
        case 'P':
        case 'V':
            *longsoundptr++ = '1';
            break;

        case 'C':
        case 'G':
        case 'J':
        case 'K':
        case 'Q':
        case 'S':
        case 'X':
        case 'Z':
            *longsoundptr++ = '2';
            break;

        case 'D':
        case 'T':
            *longsoundptr++ = '3';
            break;

        case 'L':
            *longsoundptr++ = '4';
            break;

        case 'M':
        case 'N':
            *longsoundptr++ = '5';
            break;

        case 'R':
            *longsoundptr++ = '6';
            break;
        }

    *longsoundptr = '\0';

    /*
    * Remove any duplicates. eg. "11234453" --> "123453" 
    */

    for (longsoundptr = nodupsptr = longsoundex, oldch = '0'; ((ch = *longsoundptr) != '\0'); longsoundptr++) {
        if (ch != oldch)
            *nodupsptr++ = ch;
        oldch = ch;
    }

    *nodupsptr = '\0';

    /*
    * Copy 1st character from upshifted original and then upto 3 digits from the longsoundex 
    */

    outputstr[0] = *workstr;

    for (outptr = (outputstr + 1), longsoundptr = longsoundex; (((ch = *longsoundptr) != '\0') && (longsoundptr <= (longsoundex +
        3))); longsoundptr++)
        *outptr++ = ch;

    *outptr = '\0';


    retquote (outputstr);
    return (1);
}


