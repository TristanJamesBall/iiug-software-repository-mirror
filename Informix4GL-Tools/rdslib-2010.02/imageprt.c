/*
@(#)File:           $RCSfile: imageprt.c,v $
@(#)Version:        $Revision: 2008.2 $
@(#)Last changed:   $Date: 2008/08/18 22:06:40 $
@(#)Purpose:        Print hexadecimal/printable image of memory block
@(#)Author:         J Leffler
@(#)Copyright:      (C) JLSS 1990-91,1997,1999,2005,2008
@(#)Product:        RDSLIB Version 2010.02 (2010-09-04)
*/

/*TABSTOP=4*/

#include "imageprt.h"
#include <assert.h>
#include <ctype.h>
#include <stdio.h>
#include <string.h>

#define MIN(a,b)    (((a)<(b))?(a):(b))

#ifndef lint
/* Prevent over-aggressive optimizers from eliminating ID string */
const char jlss_id_imageprt_c[] = "@(#)$Id: imageprt.c,v 2008.2 2008/08/18 22:06:40 jleffler Exp $";
#endif /* lint */

static void print_count(FILE *fp, long count)
{
    if (count > 0)
        fprintf(fp, "* (%ld)\n", count);
}

static void print_offset(FILE *fp, long offset, char pad)
{
    fprintf(fp, "0x%04lX:%c", offset, pad);
}

/* Print one line image of record as hex and characters */
static void print_line(FILE *fp, long offset, const char *buffer, long nbytes)
{
    long        i;
    const char *s;
    const char *base = buffer;

    assert(nbytes > 0 && nbytes <= 16);
    print_offset(fp, offset, ' ');
    s = base;
    for (i = 0; i < nbytes; i++)
        fprintf(fp, "%02X ", *s++ & 0xFF);
    while (i++ < 16)
        fprintf(fp, "   ");
    fprintf(fp, "  ");
    s = base;
    for (i = 0; i++ < nbytes; s++)
        fprintf(fp, "%c", (isprint((unsigned char)*s) ? *s : '.'));
    putc('\n', fp);
}

/*
**  Print image of record as hex and characters
*/
void image_print(FILE *fp, long offset, const char *buffer, long nbytes)
{
    int             n;
    const char     *base = buffer;
    const char     *end = buffer + nbytes;

    for (base = buffer; base < end; base += 16)
    {
        n = MIN(base + 16, end) - base;
        print_line(fp, offset, base, n);
        offset += 16;
    }
}

/*
**  Print image of record as hex and characters
**  Compress repeated output lines.
*/
void image_print_compressed(FILE *fp, long offset, const char *buffer, long nbytes)
{
    int         n;
    const char *base = buffer;
    int         mode = 1;
    int         count = 0;
    char        obuffer[16];
    const char *end = buffer + nbytes;

    for (base = buffer; base < end; base += 16)
    {
        if (base != buffer && memcmp(obuffer, base, sizeof(obuffer)) == 0)
        {
            if (mode == 1)
                mode = 0;
            count++;
            offset += 16;
        }
        else
        {
            print_count(fp, count);
            count = 0;
            n = MIN(base + 16, end) - base;
            print_line(fp, offset, base, n);
            memcpy(obuffer, base, sizeof(obuffer));
            mode = 1;
            offset += n;
        }
    }
    print_count(fp, count);
    print_offset(fp, offset, '\n');
}

#ifdef TEST

#include "stderr.h"
#include "filter.h"

enum { BIGBUFFSIZE = 16375 };   /* Deliberately not quite 16384 - test partial lines */

static void useit(FILE *fp, char *fn)
{
    long            offset;
    long            bytes;
    char            buffer[BIGBUFFSIZE];

    printf("%s:\n", fn);
    offset = 0L;
    while ((bytes = fread(buffer, sizeof(char), sizeof(buffer), fp)) > 0)
    {
        puts("Plain:");
        image_print(stdout, offset, buffer, bytes);
        puts("Fancy:");
        image_print_compressed(stdout, offset, buffer, bytes);
        offset += bytes;
    }
}

int main(int argc, char **argv)
{
    err_setarg0(argv[0]);
    filter(argc, argv, 1, useit);
    return(0);
}

#endif /* TEST */
