#
#**************************************************************************
#
#                           INFORMIX SOFTWARE, INC.
#                              PROPRIETARY DATA
#
#   THIS DOCUMENT CONTAINS TRADE SECRET DATA WHICH IS THE PROPERTY OF 
#   INFORMIX SOFTWARE, INC.  THIS DOCUMENT IS SUBMITTED TO RECIPIENT IN
#   CONFIDENCE.  INFORMATION CONTAINED HEREIN MAY NOT BE USED, COPIED OR 
#   DISCLOSED IN WHOLE OR IN PART EXCEPT AS PERMITTED BY WRITTEN AGREEMENT 
#   SIGNED BY AN OFFICER OF INFORMIX SOFTWARE, INC.
#
#   THIS MATERIAL IS PROTECTED BY COPYRIGHT AS AN UNPUBLISHED WORK UNDER
#   SECTIONS 104 AND 408 OF TITLE 17 OF THE UNITED STATES CODE. UNAUTHORIZED
#   USE, COPYING OR OTHER REPRODUCTION IS PROHIBITED BY LAW, AND MAY GIVE
#   RISE TO CIVIL AND CRIMINAL LIABLILTIES.
# 
#         Title: fgl_catalog.4gl
#        SCCSid: @(#)fgl_catalog.4gl	1.2 06/22/95 10:11:17 (c) Informix MIS Systems Technology Group
#   Description: Informix 4GL CGI Interface Example #3
#        Author: Matthew Eichler, Systems Technology Group, MIS
#       Created: Tue Jun 20 14:12:51 PDT 1995 matthew
# 
#***************************************************************************
#

GLOBALS

DEFINE
    g_quote CHAR(1),
    g_request_method CHAR(12),
    g_script_name CHAR(60),
    g_source_url CHAR(255),
    g_catpic_url CHAR(255)

DEFINE
    g_form_entry ARRAY[3] OF RECORD
            name         CHAR(256),
            value        CHAR(2048)
        END RECORD,

    g_catalog_list RECORD
            catalog_num  INTEGER,
            cat_advert   VARCHAR(255)
        END RECORD,

    g_catalog_info RECORD
            catalog_num  INTEGER,
            stock_num    SMALLINT,
            manu_code    CHAR(3),
            cat_descr    TEXT,
            cat_advert   VARCHAR(255),
            manu_name    CHAR(15),
            lead_time    INTERVAL DAY(3) TO DAY,
            unit_price   MONEY(6,2),
            unit_descr   CHAR(15)
        END RECORD

END GLOBALS

{
 #=========================================================================#
 #                                                                         #
 # FUNCTION NAME  : MAIN                                                   #
 # DESCRIPTION    : 4GL Example #3:                                        #
 #                  This example #3 is a Catalog Browser using the catalog #
 #                  table as its focus.  It demonstrates the following:    #
 #                  -- a 3 table join for showing item information         #
 #                  -- use of a form to select items                       #
 #                  -- displaying BLOB images using the utility function   #
 #                     from example #2                                     #
 #                  -- reading and displaying TEXT BLOB's                  #
 #                  -- displaying MONEY and INTERVAL column data           #
 #                                                                         #
 # CREATED        : Tue Jun 20 14:12:51 PDT 1995 matthew                   #
 #=========================================================================#
 # REVISIONS      :                                                        #
 #                                                                         #
 #=========================================================================#
}

MAIN

    DEFINE p_retval INTEGER

    WHENEVER ERROR CALL html_error_msg

    ####
    #### always send the MIME-type first, otherwise results
    #### can be unpredictable
    ####
    CALL icgi_mimetype("text/html")

    IF ( icgi_start() != 0 ) THEN
        CALL html_error_msg()
    END IF
    
    ####
    #### set the Informix environment
    ####
    CALL informix_env()

    DATABASE stores7

    ####
    #### get the request method, the scriptname
    ####    
    LET g_quote = "\""
    LET g_request_method = icgi_getvalue("REQUEST_METHOD")
    LET g_script_name = icgi_getvalue("SCRIPT_NAME")
    LET g_script_name = g_quote,
                        g_script_name CLIPPED,
                        g_quote

    ####
    #### set the URL's for this source code and the CGI function
    #### that fetches the picture BLOBS
    ####
    LET g_source_url = g_quote,
                       "/grail/examples/source/fgl_catalog.4gl",
                       g_quote
    LET g_catpic_url = "/cgi-bin/fgl_catpic.4ge"
    

    ####
    #### set the names of the fields involved in the form
    #### we only have 2 fields
    ####
    LET g_form_entry[1].name = "form_name"
    LET g_form_entry[1].value = NULL
    LET g_form_entry[2].name = "catalog_list"
    LET g_form_entry[2].value = NULL
    LET g_form_entry[3].name = "include_pic"
    LET g_form_entry[3].value = NULL

    CASE g_request_method

        WHEN "GET"
            #### get method assumes the executable has been called
            #### without a form, so simply output the query form
            CALL html_page_title()
            CALL html_catalog_form()

        WHEN "POST"
            #### the post method means a form has been submitted,
            #### so attempt to do the full query
            CALL query_item_info()

        OTHERWISE
            CALL html_error_msg()

    END CASE

    LABEL main_exit:
        CALL icgi_free()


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

    IF ( i4gl_setenv("INFORMIXSERVER=pokey_ol2") != 0 ) THEN
        CALL html_error_msg()
    END IF

    ####
    #### this example was built using 7.10.UD1 OnLine and 6.01.UD1 4GL
    #### if you're not using a DSA OnLine engine, other variables
    #### (such as DBPATH, TBCONFIG, SQLRM, etc.) may be required
    #### to connect to the database successfully
    ####
    
END FUNCTION

{
 #=========================================================================#
 #                                                                         #
 # FUNCTION NAME  : html_page_title()                                      #
 # DESCRIPTION    : Prints the page title                                  #
 # INPUT(S)       : NONE                                                   #
 # OUTPUT(S)      : NONE                                                   #
 # IMPACT GLOBALS : NONE                                                   #
 # CREATED        : Tue Jun 20 14:36:41 PDT 1995 matthew                   #
 #=========================================================================#
 # REVISIONS      :                                                        #
 #                                                                         #
 #=========================================================================#
}

FUNCTION html_page_title()

    DEFINE p_string CHAR(2048)

    IF ( LENGTH(g_form_entry[2].value) = 0 ) THEN

        CALL icgi_print_text(
            "<TITLE>INFORMIX-4GL CGI Interface Example #3</TITLE>")
        CALL icgi_print_text(
            "<H1>INFORMIX-4GL CGI Interface Example #3</H1>")
        CALL icgi_print_text(
            "Welcome to the INFORMIX stores database application! <P>")
    
    ELSE
        
        LET p_string = "<TITLE>Stores Catalog Browser: Item #",
                       g_form_entry[2].value CLIPPED,
                       "</TITLE>\n" 
        CALL icgi_print_text(p_string);

        LET p_string = "<H1>Item #",
                       g_form_entry[2].value CLIPPED,
                       "</H1>"
        CALL icgi_print_text(p_string);

    END IF

    ####
    #### print a hyperlink to this source code
    ####
    LET p_string = "<A HREF=", g_source_url,
                   "><I>Click here to see the source code for this Example.",
                   "</I></A> <P><HR>"
    CALL icgi_print_text(p_string)

END FUNCTION

{
 #=========================================================================#
 #                                                                         #
 # FUNCTION NAME  : html_catalog_form()                                    #
 # DESCRIPTION    : Prints out the basic catalog item selection form.      #
 # INPUT(S)       : NONE                                                   #
 # OUTPUT(S)      : NONE                                                   #
 # IMPACT GLOBALS : NONE                                                   #
 # CREATED        : Tue Jun 20 14:36:41 PDT 1995 matthew                   #
 #=========================================================================#
 # REVISIONS      :                                                        #
 #                                                                         #
 #=========================================================================#
}

FUNCTION html_catalog_form()

    DEFINE p_counter INTEGER

    ####
    #### this selects the entire list of descriptions from the
    #### catalog table -- inadvisable if you had a table with lots of rows!
    #### 
    DECLARE sel_list_curs CURSOR FOR
        SELECT catalog_num,
               cat_advert
          FROM catalog
         WHERE cat_picture IS NOT NULL
         ORDER BY catalog_num

    START REPORT rpt_selection_list
    LET p_counter = 0

    FOREACH  sel_list_curs INTO g_catalog_list.*
        LET p_counter = p_counter + 1
        OUTPUT TO REPORT rpt_selection_list(g_catalog_list.*)
    END FOREACH

    FINISH REPORT rpt_selection_list

    IF ( p_counter = 0 ) THEN
        CALL html_error_msg()
    END IF

    RETURN

END FUNCTION

{
 #=========================================================================#
 #                                                                         #
 # FUNCTION NAME  : rpt_selection_list()                                   #
 # DESCRIPTION    : Prints the basic catalog item selection list from the  #
 #                  catalog.cat_advert column data.                        #
 # INPUT(S)       : NONE                                                   #
 # OUTPUT(S)      : NONE                                                   #
 # IMPACT GLOBALS : NONE                                                   #
 # CREATED        : Tue Jun 20 14:36:41 PDT 1995 matthew                   #
 #=========================================================================#
 # REVISIONS      :                                                        #
 #                                                                         #
 #=========================================================================#
}

REPORT rpt_selection_list(p_catalog_list)

    DEFINE
        p_catalog_list RECORD
                catalog_num  INTEGER,
                cat_advert   VARCHAR(255)
            END RECORD,
        p_counter INTEGER,
        p_string CHAR(2048),
        p_value INTEGER

    OUTPUT
        TOP MARGIN 0
        BOTTOM MARGIN 0
        LEFT MARGIN 0
        PAGE LENGTH 2

    ORDER EXTERNAL BY p_catalog_list.catalog_num

    FORMAT

        FIRST PAGE HEADER
            ####
            #### Form Title and Greeting
            ####
            CALL icgi_print_text("<H2>Stores Catalog Browser</H2>")
            CALL icgi_print_text(
            "<I>Select from our extensive sports equipment catalog:</I> <P>")
            CALL icgi_print_text("<FORM METHOD=\"POST\" ")

            LET p_string = "ACTION=", g_script_name CLIPPED, ">"
            CALL icgi_print_text(p_string)

            CALL icgi_print_text("<SELECT NAME=\"catalog_list\" SIZE=15>")
            LET p_counter = 0

        ON EVERY ROW
            LET p_counter = p_counter + 1
            LET p_value = g_form_entry[2].value

            LET p_string = "<OPTION VALUE=", g_quote,
                           p_catalog_list.catalog_num USING "<<<<<<<<<",
                           g_quote
            ####
            #### set the item that is selected
            #### if form was called before, select the previous choice
            #### otherwise the first one in the list is selected
            ####
            IF ( ( LENGTH(g_form_entry[2].value) > 0 AND 
                        p_value = p_catalog_list.catalog_num ) OR
                 ( LENGTH(g_form_entry[2].value) = 0 AND p_counter = 1 ) ) THEN
                LET p_string = p_string CLIPPED, " SELECTED"
            END IF
            LET p_string = p_string CLIPPED, ">",   
                           p_catalog_list.cat_advert[1,72]

            CALL icgi_print_text(p_string)
            
        ON LAST ROW
            ####
            #### End of List Box
            ####
            CALL icgi_print_text("</SELECT> <P>")

            ####
            #### Action Buttons
            ####
            CALL icgi_print_text("<INPUT TYPE=\"submit\" VALUE=\"More Info\">")
            CALL icgi_print_text(
            "<INPUT TYPE=\"checkbox\" NAME=\"include_pic\" VALUE=\"YES\" CHECKED>")
            CALL icgi_print_text("Include Picture? <P>")

            ####
            #### End of form
            ####
            CALL icgi_print_text(
            "<INPUT TYPE=\"hidden\" NAME=\"form_name\" VALUE=\"catalog\">")
            CALL icgi_print_text("</FORM> <HR>")


END REPORT

{
 #=========================================================================#
 #                                                                         #
 # FUNCTION NAME  : query_item_info()                                      #
 # DESCRIPTION    : Prints complete information about catalog item.        #
 #                  Also outputs picture of item if the include_pic        #
 #                  checkbox was checked.                                  #
 # INPUT(S)       : NONE                                                   #
 # OUTPUT(S)      : NONE                                                   #
 # IMPACT GLOBALS : g_catalog_info RECORD                                  #
 # CREATED        : Tue Jun 20 14:36:41 PDT 1995 matthew                   #
 #=========================================================================#
 # REVISIONS      :                                                        #
 #                                                                         #
 #=========================================================================#
}

FUNCTION query_item_info()

    DEFINE i SMALLINT,
           p_sql_stmt CHAR(2048),
           p_string CHAR(2048)

    ####
    #### get the values from the 3 form entry fields
    ####
    FOR i = 1 TO 3
        LET g_form_entry[i].value = icgi_getvalue(g_form_entry[i].name)
    END FOR

    IF ( g_form_entry[1].value != "catalog" ) THEN
        ### called from the wrong form!!
        CALL html_error_msg()
    END IF

    IF ( LENGTH(g_form_entry[2].value) = 0 ) THEN
        ### no catalog item selected
        CALL html_error_msg()
    END IF

    ####
    #### try using MEMORY or temporary FILE here
    #### for TEXT BLOB field
    ####
    LOCATE g_catalog_info.cat_descr IN MEMORY

    LET p_sql_stmt = "SELECT c.catalog_num, c.stock_num, c.manu_code,",
                     " c.cat_descr, c.cat_advert, m.manu_name, m.lead_time,",
                     " s.unit_price, s.unit_descr",
                     " FROM catalog c, manufact m, stock s",
                     " WHERE c.catalog_num = ?",
                     " AND c.manu_code = m.manu_code",
                     " AND c.manu_code = s.manu_code",
                     " AND c.stock_num = s.stock_num;"

    ####
    #### FETCH the catalog row from the table
    ####
    PREPARE pre_item_info FROM p_sql_stmt
    DECLARE item_info_curs 
        CURSOR FOR pre_item_info
    OPEN item_info_curs 
        USING g_form_entry[2].value
    FETCH item_info_curs 
        INTO g_catalog_info.*

    IF ( status = NOTFOUND ) THEN
        CALL html_error_msg()
    END IF

    ####
    #### output info as HTML
    ####
    
    ####
    #### Page Title
    ####
    CALL html_page_title()

    ####
    #### Catalog Picture Field
    #### only if "include_pic" field is set to "YES"
    ####
    IF ( g_form_entry[3].value = "YES" ) THEN
        LET p_string = "<IMG SRC = ", g_quote,
                       g_catpic_url CLIPPED, "?",
                       g_catalog_info.catalog_num USING "<<<<<<<<<",
                       g_quote, " ALIGN = \"BOTTOM\" >"
        CALL icgi_print_text(p_string)
    END IF

    ####
    #### Advertisement Copy Field
    ####
    LET p_string = "<I> ", g_catalog_info.cat_advert CLIPPED,
                   "</I> <P>"
    CALL icgi_print_text(p_string)

    ####
    #### Description (TEXT BLOB) Field
    #### send the MIME-type as an empty string, we don't want it here
    ####
    LET p_string = NULL
    CALL icgi_print_blob(p_string, g_catalog_info.cat_descr)
    CALL icgi_print_text(" <P>")

    CALL icgi_print_text("<UL>")

    ####
    #### Manufacturer Fields
    ####
    LET p_string = "<LI>Manufacturer: <B>",
                   g_catalog_info.manu_code, " ",
                   g_catalog_info.manu_name, "</B>"
    CALL icgi_print_text(p_string)

    ####
    #### Lead Time Field
    ####
    LET p_string = g_catalog_info.lead_time
    LET p_string = "<LI>Lead Time Required: <B>",
                   p_string CLIPPED, " Days</B>"
    CALL icgi_print_text(p_string)
                   
    ####
    #### Unit Price Field
    ####
    LET p_string = "<LI>Unit Price: <B>",
                   g_catalog_info.unit_price USING "$,$$$,$$$.##",
                   "</B>"
    CALL icgi_print_text(p_string)

    ####
    #### Orderable Unit Field
    ####
    LET p_string = "<LI>Orderable Unit: <B>",
                   g_catalog_info.unit_descr CLIPPED, "</B>"
    CALL icgi_print_text(p_string)

    CALL icgi_print_text("</UL> <HR>")

    #### 
    #### Selection List Form
    ####
    CALL html_catalog_form()
    
    FREE g_catalog_info.cat_descr
    RETURN

END FUNCTION

{
 #=========================================================================#
 #                                                                         #
 # FUNCTION NAME  : html_error_msg()                                       #
 # DESCRIPTION    : prints an HTML error message upon a fatal error in     #
 #                  the program.  Attempts to show SQL and ISAM errors     #
 #                  if they're not zero.                                   #
 # INPUT(S)       : NONE                                                   #
 # OUTPUT(S)      : NONE                                                   #
 # IMPACT GLOBALS : NONE                                                   #
 # CREATED        : Fri Jun 16 13:49:00 PDT 1995 matthew                   #
 #=========================================================================#
 # REVISIONS      :                                                        #
 #                                                                         #
 #=========================================================================#
}

FUNCTION html_error_msg()
    DEFINE p_sqlcode     INTEGER,
           p_isamcode    INTEGER,
           p_sqlcodestr  CHAR(11),
           p_isamcodestr CHAR(11),
           p_sqlmsg      CHAR(2048)

    LET p_sqlcode = SQLCA.SQLCODE
    LET p_isamcode = SQLCA.SQLERRD[2]
    LET p_sqlcodestr = p_sqlcode USING "-<<<<<<<<<&"
    LET p_isamcodestr = p_isamcode  USING "-<<<<<<<<<&"

    

    WHENEVER ERROR CONTINUE

    CALL icgi_print_text("<TITLE>")
    CALL icgi_print_text(g_script_name)
    CALL icgi_print_text(" Error</TITLE>")
    CALL icgi_print_text("<H1>")
    CALL icgi_print_text(g_script_name)
    CALL icgi_print_text(": Error, contact Webmaster.</H1>")


    IF ( p_sqlcode != 0 ) THEN
        CALL icgi_print_text("<B>SQL ERROR =")
        CALL icgi_print_text(p_sqlcodestr)
        CALL icgi_print_text("</B><BLOCKQUOTE>")
        LET p_sqlmsg = err_get(p_sqlcode)
        CALL icgi_print_text(p_sqlmsg)
        CALL icgi_print_text("</BLOCKQUOTE>")
    END IF


    IF ( p_isamcode != 0 ) THEN 
        CALL icgi_print_text("<B>ISAM ERROR =")
        CALL icgi_print_text(p_isamcodestr)
        CALL icgi_print_text("</B><BLOCKQUOTE>")
        LET p_sqlmsg = err_get(p_isamcode)
        CALL icgi_print_text(p_sqlmsg)
        CALL icgi_print_text("</BLOCKQUOTE>")
    END IF
    

    CALL icgi_free()
    EXIT PROGRAM

END FUNCTION




