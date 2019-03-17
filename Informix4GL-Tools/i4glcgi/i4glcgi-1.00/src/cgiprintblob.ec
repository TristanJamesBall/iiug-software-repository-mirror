/***************************************************************************
 *
 *			   INFORMIX SOFTWARE, INC.
 *
 *			      PROPRIETARY DATA
 *
 *	THIS DOCUMENT CONTAINS TRADE SECRET DATA WHICH IS THE PROPERTY OF
 *	INFORMIX SOFTWARE, INC.  THIS DOCUMENT IS SUBMITTED TO RECIPIENT IN
 *	CONFIDENCE.  INFORMATION CONTAINED HEREIN MAY NOT BE USED, COPIED OR
 *	DISCLOSED IN WHOLE OR IN PART EXCEPT AS PERMITTED BY WRITTEN AGREEMENT
 *	SIGNED BY AN OFFICER OF INFORMIX SOFTWARE, INC.
 *
 *	THIS MATERIAL IS ALSO COPYRIGHTED AS AN UNPUBLISHED WORK UNDER
 *	SECTIONS 104 AND 408 OF TITLE 17 OF THE UNITED STATES CODE.
 *	UNAUTHORIZED USE, COPYING OR OTHER REPRODUCTION IS PROHIBITED BY LAW.
 *
 *       Title: cgiprintblob.c
 *      Sccsid: @(#)cgiprintblob.ec	1.4	06/22/95	10:10:25 (c) Informix MIS/STG
 * Description: Esql/c functions for CGI interface
 *      Author: Matthew Eichler, Systems Technology Group, MIS
 *        Date: Thu Jun  8 09:42:03 PDT 1995 matthew
 *
 ***************************************************************************
 */

#include <stdio.h>
#include <stdlib.h>
#include "cgiusr.h"

$include    sqltypes.h;
$include    locator.h;

#define TEXTOUTBUFSIZE 1025
#define BYTEOUTBUFSIZE 2048

/*
 *=========================================================================*
 * Function Name  : cgi_print_blob()                                       *
 * Programmer     : Matthew Eichler                                        *
 * Created        : Thu Jun  8 09:42:03 PDT 1995 matthew                   *
 * Description    : Prints blob out to CGI (stdout)                        *
 * Notes          : May be used for all blob types.                        *
 *                  There are 4 possibilities:                             *
 *                      -- TEXT BLOB                                       *
 *                         -- located in memory                            *
 *                         -- located in a file                            *
 *                      -- BYTE BLOB                                       *
 *                         -- located in memory                            *
 *                         -- located in a file                            *
 *                  If were using a file, assumes we're pointed at the     *
 *                  beginning of that file.                                *
 * Input(s)       : char  *type (Content-Type: string)                     *
 *                : loc_t* blob_loc (pointer to blob location)             *
 * Output(s)      : stdout                                                 *
 * Returns        : nothing                                                *
 * Impact Globals : NONE                                                   *
 *=========================================================================*
 * Revisions      :                                                        *
 *=========================================================================*
 */

void
cgi_print_blob(type, blob_loc)
     char       *type;
     loc_t      *blob_loc;
{

    void        print_TEXTmemory();
    void        print_TEXTfile();
    void        print_BYTEmemory();
    void        print_BYTEfile();

    /*
     * send the MIME-type
     */
    cgi_mimetype(type);

    if (blob_loc->loc_type == SQLTEXT)
        {

        /*
         * TEXT BLOB
         */
        if (blob_loc->loc_loctype == LOCMEMORY)
            print_TEXTmemory(blob_loc->loc_buffer, blob_loc->loc_size);

        else if ((blob_loc->loc_loctype == LOCFILE) ||
                 (blob_loc->loc_loctype == LOCFNAME))
            print_TEXTfile(blob_loc->loc_fname);

        else
            return;

        }
    else if (blob_loc->loc_type == SQLBYTES)
        {

        /*
         * BYTE BLOB
         */
        if (blob_loc->loc_loctype == LOCMEMORY)
            print_BYTEmemory(blob_loc->loc_buffer, blob_loc->loc_size);

        else if ((blob_loc->loc_loctype == LOCFILE) ||
                 (blob_loc->loc_loctype == LOCFNAME))
            print_BYTEfile(blob_loc->loc_fname);

        else
            return;

        }

  cgi_print_blob_exit:
    return;
}

void
print_TEXTmemory(buf, size)
     char       *buf;
     long        size;
{
    char        str_buf[TEXTOUTBUFSIZE];

    while (size >= TEXTOUTBUFSIZE)
        {
        strncpy(str_buf, buf, TEXTOUTBUFSIZE - 1);
        str_buf[TEXTOUTBUFSIZE - 1] = (char)0;
        cgi_print_text(str_buf);
        size -= (TEXTOUTBUFSIZE - 1);
        buf += (TEXTOUTBUFSIZE - 1);
        }

    strncpy(str_buf, buf, size);
    str_buf[size] = NULL;
    cgi_print_text(str_buf);

    return;
}

void
print_TEXTfile(fname)
     char       *fname;
{
    FILE       *blobfd;
    char        c;

    if ((blobfd = fopen(fname, "r")) == (FILE *) 0)
        return;

    while (TRUE)
        {

        c = (char) fgetc(blobfd);
        if (feof(blobfd) || ferror(blobfd))
            break;

        putchar(c);

        }

    fclose(blobfd);

    return;
}

void
print_BYTEmemory(buf, size)
     char       *buf;
     long        size;
{
    fwrite(buf, (size_t) size, 1, stdout);
    return;
}

void
print_BYTEfile(fname)
     char       *fname;
{
    FILE       *blobfd;
    char       *buf = (char *) 0;
    size_t      bufsize = BYTEOUTBUFSIZE * sizeof(char);

    if ((buf = (char *)malloc(bufsize)) == (char *) 0)
        return;

    if ((blobfd = fopen(fname, "rb")) == (FILE *) 0)
        return;

    while (!feof(blobfd))
        {

        fread(buf, bufsize, 1, blobfd);
        if (ferror(blobfd))
            return;

        fwrite(buf, bufsize, 1, stdout);

        }

    fclose(blobfd);

    free(buf);
    return;
}
