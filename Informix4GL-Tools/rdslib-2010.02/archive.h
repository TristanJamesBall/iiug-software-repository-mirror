/*
@(#)File:           $RCSfile: archive.h,v $
@(#)Version:        $Revision: 3.8 $
@(#)Last changed:   $Date: 2010/02/28 16:27:27 $
@(#)Purpose:        Generic archive structure
@(#)Author:         J Leffler
@(#)Copyright:      (C) JLSS 1990-92,1997,1999,2006,2010
@(#)Product:        RDSLIB Version 2010.02 (2010-09-04)
*/

#ifndef ARCHIVE_H
#define ARCHIVE_H

/* -- Constant Definitions */

#ifndef NAME_MAX
#define NAME_MAX _POSIX_NAME_MAX
#endif

#define AR_HEADERSIZE   sizeof(struct ar_hdr)

/* -- Macro Definitions */

/* Used to round ar_size up to length in file */
#define AR_ROUND(x)     (((x) + 1) & ~0x1)

/* -- Type Definitions */

/*
**  NB: this structure does not correspond exactly to any structure defined
**  in any header <ar.h>, but it does represent a moderately portable superset
**  of those definitions.  Note in particular that the UID and GID fields are
**  short integers here, whereas they are normally char in binary archives.
*/
struct Archive
{
    char    ar_name[NAME_MAX + 1];
    long    ar_date;
    short   ar_uid;
    short   ar_gid;
    short   ar_mode;
    long    ar_size;
};
typedef struct Archive Archive;

/* -- Declarations */

extern int   ar_errno;

extern FILE *ar_check(FILE *fp);
extern FILE *ar_open(const char *archive);
extern int   ar_close(FILE *fp);
extern long  ar_find(FILE *fp, char *member, Archive *header);
extern long  ar_next(FILE *fp, long int offset, Archive *header);
extern char *ar_member(Archive *header);
extern long  ar_set(FILE *fp);

#endif  /* ARCHIVE_H */
