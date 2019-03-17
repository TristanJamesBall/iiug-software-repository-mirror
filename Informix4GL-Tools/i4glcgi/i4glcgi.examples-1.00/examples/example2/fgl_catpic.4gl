#
#**************************************************************************
#
#			                INFORMIX SOFTWARE, INC.
#			                   PROPRIETARY DATA
#
#	THIS DOCUMENT CONTAINS TRADE SECRET DATA WHICH IS THE PROPERTY OF 
#	INFORMIX SOFTWARE, INC.  THIS DOCUMENT IS SUBMITTED TO RECIPIENT IN
#	CONFIDENCE.  INFORMATION CONTAINED HEREIN MAY NOT BE USED, COPIED OR 
#	DISCLOSED IN WHOLE OR IN PART EXCEPT AS PERMITTED BY WRITTEN AGREEMENT 
#	SIGNED BY AN OFFICER OF INFORMIX SOFTWARE, INC.
#
#	THIS MATERIAL IS PROTECTED BY COPYRIGHT AS AN UNPUBLISHED WORK UNDER
#	SECTIONS 104 AND 408 OF TITLE 17 OF THE UNITED STATES CODE. UNAUTHORIZED
#	USE, COPYING OR OTHER REPRODUCTION IS PROHIBITED BY LAW, AND MAY GIVE
#	RISE TO CIVIL AND CRIMINAL LIABLILTIES.
# 
#         Title: fgl_catpic.4gl
#        SCCSid: @(#)fgl_catpic.4gl	1.1	06/15/95	14:41:32 (c) Informix MIS Systems Technology Group
#   Description: Informix 4GL CGI Interface Example #2
#        Author: Matthew Eichler, Systems Technology Group, MIS
#       Created: Wed Jun 14 15:39:03 PDT 1995 matthew

# 
#***************************************************************************
#
GLOBALS
DEFINE
	g_catalog_num INTEGER,
	g_cat_picture BYTE
END GLOBALS

{
 #=========================================================================#
 #                                                                         #
 # FUNCTION NAME  : MAIN                                                   #
 # DESCRIPTION    : This example #2 is a simple utility to output the      #
 #                  Byte BLOB catalog picture from the catalog table in    #
 #                  stores.  Its meant to be used in an image URL          #
 #                  imbedded in other HTML pages, for example:             #
 #                  <IMG SRC="/cgi-bin/fgl_catpic.4ge?10001"               #
 #                     ALIGN="MIDDLE" >                                    #
 #                  The catalog_num primary key value is passed as the     #
 #                  first argument.  It assumes that the GIF version of    #
 #                  the catalog images have been loaded into the table.    #
 #                  Therefore, the content type is sent as "image/gif"     #
 #                                                                         #
 # INPUT(S)       : NONE                                                   #
 # OUTPUT(S)      : NONE                                                   #
 # IMPACT GLOBALS : g_catalog_num INTEGER, g_cat_picture BYTE              #
 # CREATED        : Thu Jun 15 14:35:08 PDT 1995 matthew                   #
 #=========================================================================#
 # REVISIONS      :                                                        #
 #                                                                         #
 #=========================================================================#
}

MAIN
	DEFINE p_stat SMALLINT
	IF ( num_args() != 1 ) THEN
		EXIT PROGRAM
	END IF

	CALL informix_env()
	
	LET g_catalog_num = arg_val(1)

#### locate the blob here, try memory or a temorary file
	LOCATE g_cat_picture IN MEMORY
#	LOCATE g_cat_picture IN FILE

	DATABASE stores7
	IF ( status != 0 ) THEN
		EXIT PROGRAM
	END IF

	SELECT cat_picture
	  INTO g_cat_picture
	  FROM catalog
	 WHERE @catalog_num = g_catalog_num

	IF ( status = 0 ) THEN
		# pass the MIME-type and the blob
		CALL icgi_print_blob("image/gif", g_cat_picture)
	END IF

	FREE g_cat_picture # this is really optional, blob is freed on exit
	CALL cgi_free()

END MAIN

{
 #=========================================================================#
 #                                                                         #
 # FUNCTION NAME  : informix_env()                                         #
 # DESCRIPTION    : sets the Informix environment for the correct          #
 #                  server                                                 #
 # INPUT(S)       : NONE                                                   #
 # OUTPUT(S)      : NONE                                                   #
 # IMPACT GLOBALS : NONE                                                   #
 # CREATED        : Thu Jun 15 14:35:08 PDT 1995 matthew                   #
 #=========================================================================#
 # REVISIONS      :                                                        #
 #                                                                         #
 #=========================================================================#
}

FUNCTION informix_env()

	IF ( i4gl_setenv("INFORMIXSERVER=grimmy_ol1") != 0 ) THEN
		EXIT PROGRAM
	END IF
	
END FUNCTION

