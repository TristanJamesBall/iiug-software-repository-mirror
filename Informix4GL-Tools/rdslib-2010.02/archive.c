/*
@(#)File:           $RCSfile: archive.c,v $
@(#)Version:        $Revision: 3.13 $
@(#)Last changed:   $Date: 2010/08/31 04:11:39 $
@(#)Purpose:        Library archive scanning functions
@(#)Author:         J Leffler
@(#)Copyright:      (C) JLSS 1990-92,1997,1999,2006-07,2010
@(#)Product:        RDSLIB Version 2010.02 (2010-09-04)
*/

/*TABSTOP=4*/
/*LINTLIBRARY*/

/*
**  There are at least three different types of archive in existence.
**  Type A, denoted by #defining AR_BINARY, has a two byte magic number
**  and stores the header information in a binary format.  It is used on
**  Xenix, and was used on older versions of Unix (e.g. Version 7).
**
**  Types B and C both have a string in place of a magic number.  The
**  normal version of this string is "!<arch>\n" -- there may be others
**  too.  These types store the data in ASCII strings; the date is still
**  the number of seconds since time 0, but instead of being a 4-byte
**  long, it is a 10-byte string (or thereabouts).  Similar constraints
**  apply to the size and uid and gid and etc.  The distinguishing
**  feature of types B and C is that type B marks the end of the archive
**  member name with a slash, whereas type C just leaves it as a
**  blank-padded string.  These are typically used on COFF systems.
**
**  GNU ar 2.16 used on Linux uses the !<arch>\n header, but puts the
**  symbol table (if present) into an archive entry with the name '/  '
**  (for a fixed number of blanks).
**
**  The code handles all these variants, but it is not pretty.
*/

/* -- Include files */

#include "config.h"

#include <assert.h>
#include <limits.h>
#include <stdio.h>
#include <sys/types.h>
#include <string.h>
#include <time.h>
#include <ar.h>
#include "archive.h"
#include "stderr.h"
#include "system.h"

/* -- Constant definitions */

#ifdef AR_BINARY
#define SARMAG  sizeof(ushort)
#endif

/* -- Macro definitions */

#define NIL(x)      ((x)0)

/* -- Type definitions */

typedef struct  ar_hdr  Ar_hdr;

/* -- Declarations */

#ifndef lint
/* Prevent over-aggressive optimizers from eliminating ID string */
const char jlss_id_archive_c[] = "@(#)$Id: archive.c,v 3.13 2010/08/31 04:11:39 jleffler Exp $";
#endif /* lint */

int     ar_errno = 0;

static char *filenames = NULL;

FILE *ar_check(FILE *fp)
{
    char    *mbuff;
#ifdef AR_BINARY
    ushort  magic;
#else   /* AR_BINARY */
    char    magic[SARMAG];
#endif  /* AR_BINARY */

    /* Check that it is actually an archive */
#ifdef AR_BINARY
    mbuff = (char *)&magic;
#else   /* AR_BINARY */
    mbuff = magic;
#endif  /* AR_BINARY */

    if (fread(mbuff, sizeof(magic), 1, fp) != 1)
    {
        ar_errno = -2;
        return(NIL(FILE *));
    }

#ifdef AR_BINARY
    if (magic != ARMAG)
#else   /* AR_BINARY */
    if (strncmp(magic, ARMAG, sizeof(magic)) != 0)
#endif  /* AR_BINARY */
    {
        ar_errno = -2;
        return(NIL(FILE *));
    }
    return(fp);
}

/*
**  Open an archive for reading: verify that it is an archive.
**  Return -1:            cannot open archive
**  Return -2:            not an archive
**  Return 0..OPEN_MAX-1: valid archive
*/
FILE *ar_open(const char *archive)
{
    FILE    *fp;

    /* Open the file */
    if ((fp = fopen(archive, "r")) == NIL(FILE *))
        ar_errno = -1;
    else if (ar_check(fp) == 0)
    {
        fclose(fp);
        fp = NIL(FILE *);
    }

    return(fp);
}

/*
**  Close archive
*/
int     ar_close(FILE *fp)
{
    (void)fclose(fp);
    return(0);
}

/*
**  Return offset for rescanning the archive
*/
/*ARGSUSED*/
long    ar_set(FILE *fp)
{
    return(SARMAG);
}

/*
**  Find member in archive.
**  Return header structure via argument and offset in file as value.
**  Return value < 0 => error; return value of 0 => not found.
**  (Minimum valid offset is 2 anyway, because of magic number)
*/
long    ar_find(FILE *fp, char *member, Archive *header)
{
    long    offset;

    for (offset = ar_set(fp);
        (offset = ar_next(fp, offset, header)) > 0;
        offset += AR_ROUND(header->ar_size))
    {
        if (strcmp(ar_member(header), member) == 0)
            return(offset);
    }

    /* Member was not in archive */
    return(0);
}

/*
**  Convert header read from file into standard format.
*/
static void ar_unpack(Ar_hdr *ar1, Archive *ar2)
{
    strncpy(ar2->ar_name, ar1->ar_name, sizeof(ar2->ar_name)-1);
    ar2->ar_name[sizeof(ar2->ar_name)-1] = '\0';

#ifdef AR_BINARY

    ar2->ar_gid  = ar1->ar_gid;
    ar2->ar_uid  = ar1->ar_uid;
    ar2->ar_date = ar1->ar_date;
    ar2->ar_size = ar1->ar_size;
    ar2->ar_mode = ar1->ar_mode;

#else

    ar2->ar_date = atol(ar1->ar_date);
    ar2->ar_size = atol(ar1->ar_size);
    ar2->ar_gid  = atoi(ar1->ar_gid);
    ar2->ar_uid  = atoi(ar1->ar_uid);
    ar2->ar_mode = atoi(ar1->ar_mode);

    /*
    ** Fettle name; some versions have a slash to delimit the name,
    ** others have blanks.  Insert a null at the end.
    ** NB: Some versions of ar have an entry '/  ' for the symbols.
    */
    {
        char    *cp;

        cp = strchr(ar2->ar_name, '/');
        if (cp != (char *)0 && cp > ar2->ar_name)
            *cp = '\0';
        else if ((cp = strchr(ar2->ar_name, ' ')) != NIL(char *))
            *cp = '\0';
    }

#endif /* AR_BINARY */
}

/*
**  Find next member in archive.
**  Return header structure via argument and offset of file in archive as value.
**  (Return value < 0) => error; (return value == 0) => not found.
**  (Minimum valid offset is 2 anyway, because of magic number)
**
**  Typical use:
**  for (offset = ar_set(fp);
**      (offset = ar_next(fp, offset, header)) > 0;
**      offset += AR_ROUND(header->ar_size))
**  {
**      -- offset is the seek value for the start of the file.
**  }
*/
long ar_next(FILE *fp, long int offset, Archive *header)
{
    Ar_hdr      ar;

    if (fseek(fp, offset, 0) != 0)
    {
        (void)ar_close(fp);
        return(-1);
    }

    offset = ftell(fp);

    if (fread((char *)&ar, sizeof(Ar_hdr), 1, fp) != 1)
        return(0);

    /**
    ** Solaris 2.6 (and other SVR4-based versions of ar(1)) encode a
    ** filename table when any file name exceeds the static space in
    ** the ar_hdr struct.
    */
    if (ar.ar_name[0] == '/' && ar.ar_name[1] == '/')
    {
        int         size = atoi(ar.ar_size);
        int         i;

        /* It's a filename table - store it */
        if ((filenames = (char *)malloc(size)) == NULL)
            err_error("Couldn't malloc %d bytes\n", size);
        if (fread(filenames, size, 1, fp) != 1)
            err_error("Incomplete archive (failed to read filename table)\n");

        for (i = 0; i < size; i++)
        {
            if (filenames[i] == '/')
                filenames[i] = '\0';
        }

        /* And read the next true file header */
        return ar_next(fp, offset + sizeof(Ar_hdr) + size, header);
    }

    ar_unpack(&ar, header);

#ifndef AR_BINARY
    {
        /*
        ** Still others (MacOS X - BSD) sometimes use a notation #1/xx
        ** where xx is a number (a multiple of 4 bytes).  This seems to
        ** indicate that the actual file name (of which, at least one
        ** is too long to fit into the space in the structure) follows
        ** immediately after the header entry, in a null-terminated
        ** string of xx bytes.
        ** Further, dammit, the ar->size member includes the length of
        ** the file name in the 'file size'.
        */
        if (strncmp(ar.ar_name, "#1/", sizeof("#1/")-1) == 0)
        {
            ssize_t nbytes;
            size_t namelen = atoi(ar.ar_name + sizeof("#1/") - 1);
            assert(namelen % 4 == 0 && namelen < sizeof(header->ar_name));
            nbytes = fread(header->ar_name, sizeof(char), namelen, fp);
            assert(nbytes < sizeof(header->ar_name));
            if (nbytes < 0 || (size_t)nbytes != namelen)
                err_error("Incomplete archive: failed to read archive member name (%d vs %d)\n",
                          (int)nbytes, (int)namelen);
        }
    }
#endif /* AR_BINARY */

    return(offset + sizeof(Ar_hdr));
}

/*
** Return the filename stored in or referenced by an archive header
*/
char *ar_member(Archive *header)
{
    if (*header->ar_name)
        return header->ar_name;
    else {
        /* It's a filename offset */
        int fname_offset = atoi(header->ar_name+1);

        return filenames + fname_offset;
    }
}

#ifdef TEST

static void
print_header(long offset, Archive *ar)
{
    /* ctime() includes a '\n' in the string */
    printf("0x%08lX  %14.14s  %10ld  %s", offset, ar_member(ar), ar->ar_size,
           ctime(&ar->ar_date));
}

int main(int argc, char **argv)
{
    FILE    *fp;
    long    offset;
    Archive header;

    err_setarg0(argv[0]);
    if (argc != 2)
        err_usage("library");

    /* Open archive */
    fp = ar_open(argv[1]);
    if (fp == NIL(FILE *))
    {
        if (ar_errno == -2)
            err_error2(argv[1], "is not an archive");
        else
            err_error2("cannot open file", argv[1]);
    }

    /* Print pertinent details of each file in archive */
    printf("%-10.10s  %-14.14s  %10.10s  %-s\n", "Offset", "Name",
            "Size", "Date/Time");
    for (offset = ar_set(fp);
        (offset = ar_next(fp, offset, &header)) > 0;
         offset += AR_ROUND(header.ar_size))
    {
        print_header(offset, &header);
    }

    /* Close archive */
    if (ar_close(fp) < 0)
        err_error1("failed to close archive");
    return(0);
}

#endif /* TEST */
