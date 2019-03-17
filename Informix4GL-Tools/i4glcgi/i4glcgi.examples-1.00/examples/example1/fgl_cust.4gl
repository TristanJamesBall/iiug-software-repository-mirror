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
#         Title: fgl_cust.4gl
#        SCCSid: @(#)fgl_cust.4gl	1.4    06/19/95 12:06:39 (c) Informix MIS
#   Description: Informix 4GL CGI Interface Example #1
#        Author: Matthew Eichler, Systems Technology Group, MIS
#       Created: Thu Jun 15 14:49:04 PDT 1995 matthew
# 
#***************************************************************************
#

GLOBALS

DEFINE
    g_quote CHAR(1),
    g_request_method CHAR(12),
    g_script_name CHAR(60)

DEFINE
    g_form_entry ARRAY[2] OF RECORD
            name         CHAR(256),
            value        CHAR(2048)
        END RECORD,

    g_customer RECORD
            customer_num INTEGER,
            fname        CHAR(15),
            lname        CHAR(15),
            company      CHAR(20),
            address1     CHAR(20),
            address2     CHAR(20),
            city         CHAR(15),
            state        CHAR(2),
            zipcode      CHAR(5),
            phone        CHAR(18)
        END RECORD

END GLOBALS

{
 #=========================================================================#
 #                                                                         #
 # FUNCTION NAME  : MAIN                                                   #
 # DESCRIPTION    : 4GL Example #1:                                        #
 #                  This is a straight forward example of how a query can  #
 #                  be implemented with CGI.  The query is based on a      #
 #                  single table from stores - customer.  The output is    #
 #                  HTML.                                                  #
 #                                                                         #
 #                  The design is stand-alone and does not require any     #
 #                  external HTML files.  When the browser sends the URL   #
 #                  for the first time, a default query form is sent (the  #
 #                  REQUEST_METHOD is set to 'GET' and the QUERY_STRING    #
 #                  is empty is this case).  Then, the user can put QBE    #
 #                  data in the fields and hit the Submit button.  The     #
 #                  executable will then send the QBE form again with      #
 #                  a listing of customers if any where found in the       #
 #                  query (the REQUEST_METHOD is set to 'POST' and the     #
 #                  QUERY_STRING contains the names of the fields and      #
 #                  the values they contain).  The user can continue to    #
 #                  submit queries (in the HTTP stateless environment,     #
 #                  the executable is run completely each time the form    #
 #                  is submitted).                                         #
 #                                                                         # 
 #                  Notice that the executable sets is own Informix        #
 #                  environment so that a shell wrapper is not required.   #
 #                  All environment variables required to connect to the   #
 #                  correct Informix server should be set in the function  #
 #                  informix_env().                                        #
 #                                                                         #
 # CREATED        : Fri Jun 16 13:49:00 PDT 1995 matthew                   #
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

    ####
    #### get the request method and the scriptname
    ####    
    LET g_quote = "\""
    LET g_request_method = icgi_getvalue("REQUEST_METHOD")
    LET g_script_name = icgi_getvalue("SCRIPT_NAME")
    LET g_script_name = g_quote,
                        g_script_name CLIPPED,
                        g_quote

    ####
    #### set the names of the fields involved in the form
    #### we only have 2 fields
    ####
    LET g_form_entry[1].name = "lname"
    LET g_form_entry[1].value = NULL
    LET g_form_entry[2].name = "company"
    LET g_form_entry[2].value = NULL

    CASE g_request_method

        WHEN "GET"
            #### get method assumes the executable has been called
            #### without a form, so simply output the query form
            CALL html_cust_form()

        WHEN "POST"
            #### the post method means a form has been submitted,
            #### so attempt to do the full query
            CALL query_customer()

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
    #### this example was built using 7.10.UD1 OnLine and ESQL/C
    #### if you're not using a DSA OnLine engine, other variables
    #### (such as DBPATH, TBCONFIG, SQLRM, etc.) may be required
    #### to connect to the database successfully
    ####
    
END FUNCTION

{
 #=========================================================================#
 #                                                                         #
 # FUNCTION NAME  : html_cust_form()                                       #
 # DESCRIPTION    : prints to CGI the HTML for the customer QBE form.      #
 #                  If the current execution is a result of being called   #
 #                  from the form, the field values are filled with the    #
 #                  previous data.  Also includes a hyperlink to this      #
 #                  source code.                                           #
 # INPUT(S)       : NONE                                                   #
 # OUTPUT(S)      : NONE                                                   #
 # IMPACT GLOBALS : g_customer.* is used in fetching customer rows         #
 # CREATED        : Fri Jun 16 13:49:00 PDT 1995 matthew                   #
 #=========================================================================#
 # REVISIONS      :                                                        #
 #                                                                         #
 #=========================================================================#
}

FUNCTION html_cust_form()

    DEFINE p_string CHAR(2048)

    ####
    #### Form Title and Greeting
    ####
    CALL icgi_print_text("<TITLE>INFORMIX-4GL CGI Interface Example #1</TITLE>")
    CALL icgi_print_text("<H1>INFORMIX-4GL CGI Interface Example #1</H1>")
    CALL icgi_print_text("Welcome to the INFORMIX stores database application! <P>")
    
    ####
    #### hyperlink to the source code
    ####
    LET p_string = "<A HREF=", g_quote,
                   "/grail/examples/source/fgl_cust.4gl", g_quote,
                   "><I>Click here to see the source code for this Example.",
                   "</I></A> <P><HR>"
    CALL icgi_print_text(p_string)

    CALL icgi_print_text("<H2>Customer Query</H2>")
    CALL icgi_print_text("<I>Enter Customer Contact Last Name or Company Name to Query</I> <P>")
    CALL icgi_print_text("<FORM METHOD=\"POST\" ")
    CALL icgi_print_text("ACTION=")
    CALL icgi_print_text(g_script_name)
    CALL icgi_print_text(" >")

    ####
    #### Last Name QBE field
    ####
    CALL icgi_print_text("Contact's Last Name: ")
    LET p_string = "<INPUT NAME=", g_quote,
                    g_form_entry[1].name CLIPPED,
                    g_quote

    IF ( LENGTH(g_form_entry[1].value) > 0 ) THEN
        ### if there was a previous value, set this as the default text ####
        LET p_string = p_string CLIPPED,
                       " VALUE = ", g_quote,
                       g_form_entry[1].value CLIPPED,
                       g_quote
    END IF
    LET p_string = p_string CLIPPED, ">";

    CALL icgi_print_text(p_string)

    ####
    #### Company Name QBE field
    ####
    CALL icgi_print_text("Company Name:")
    LET p_string= "<INPUT NAME=", g_quote,
                  g_form_entry[2].name CLIPPED,
                  g_quote

    IF ( LENGTH(g_form_entry[2].value) > 0 ) THEN
        #### if there was a previous value, set this as the default text
        LET p_string = p_string CLIPPED, 
                       " VALUE = ", g_quote,
                       g_form_entry[2].value CLIPPED,
                       g_quote
    END IF

    LET p_string = p_string CLIPPED, ">"
    
    CALL icgi_print_text(p_string)
    CALL icgi_print_text("<P>")

    ####
    #### Action Buttons
    ####
    CALL icgi_print_text("<INPUT TYPE=\"submit\" VALUE=\"Submit Query\">")
    CALL icgi_print_text("<INPUT TYPE=\"reset\" VALUE=\"Reset Query\">")

    ####
    #### End of form
    ####
    CALL icgi_print_text("<INPUT TYPE=\"hidden\" NAME=\"form_name\" VALUE=\"customer\".")
    CALL icgi_print_text("</FORM> <HR>")

    RETURN

END FUNCTION

{
 #=========================================================================#
 #                                                                         #
 # FUNCTION NAME  : query_customer()                                       #
 # DESCRIPTION    : Executes the SQL to perform the customer query using   #
 #                  the QBE data in the form entry fields.                 #
 # INPUT(S)       : NONE                                                   #
 # OUTPUT(S)      : NONE                                                   #
 # IMPACT GLOBALS : NONE                                                   #
 # CREATED        : Fri Jun 16 13:49:00 PDT 1995 matthew                   #
 #=========================================================================#
 # REVISIONS      :                                                        #
 #                                                                         #
 #=========================================================================#
}

FUNCTION query_customer()

    DEFINE p_sql_stmt      CHAR(2048),
           p_where_clause  CHAR(2048),
           p_row_cnt       INTEGER

    LET p_sql_stmt = NULL
    LET p_where_clause = NULL

    ####
    #### Construct a WHERE clause from the 2 form entries
    ####
    LET p_where_clause = construct_where_clause()

    LET p_sql_stmt = "SELECT customer_num, fname, lname, company, ",
                     "address1, address2, city, state, zipcode",
                     " FROM customer WHERE ",
                     p_where_clause
    

    DATABASE stores7
    PREPARE pre_cust FROM p_sql_stmt
    DECLARE customer_curs CURSOR FOR pre_cust

    ####
    #### output customer list to report
    ####
    LET p_row_cnt = 0
    START REPORT rpt_html_custlist
    FOREACH customer_curs INTO g_customer.*
        OUTPUT TO REPORT rpt_html_custlist(g_customer.*)
        LET p_row_cnt = p_row_cnt + 1
    END FOREACH
    FINISH REPORT rpt_html_custlist
    
    ####
    #### print the form and a "no rows found" message 
    #### if then query returned none
    ####
    IF ( p_row_cnt = 0 ) THEN
        CALL html_cust_form()
        CALL html_no_rows()
    END IF
    
    LET p_sql_stmt = fgl_getenv("INFORMIXSERVER")
    CALL icgi_print_text(p_sql_stmt)

#    LET p_sql_stmt = "SELECT SITENAME FROM systables WHERE tabid = 1;"
#    PREPARE pre_stmt FROM p_sql_stmt
#    DECLARE sitename_curs CURSOR FOR pre_stmt
#    OPEN sitename_curs
#    FETCH sitename_curs INTO p_where_clause
#    LET p_where_clause = "SITENAME = ", p_where_clause CLIPPED, "<P>"
#    CALL icgi_print_text(p_where_clause)

    RETURN

END FUNCTION

{
 #=========================================================================#
 #                                                                         #
 # FUNCTION NAME  : construct_where_clause()                               #
 # DESCRIPTION    : Constructs a WHERE clause from the QBE values in the   #
 #                  form entries.                                          #
 # INPUT(S)       : NONE                                                   #
 # OUTPUT(S)      : p_where is the finished where clause                   #
 # IMPACT GLOBALS : g_form_entry values are set using icgi_getvalue()      #
 # CREATED        : Fri Jun 16 13:49:00 PDT 1995 matthew                   #
 #=========================================================================#
 # REVISIONS      :                                                        #
 #                                                                         #
 #=========================================================================#
}

FUNCTION construct_where_clause()

    DEFINE p_where CHAR(2048)

    WHENEVER ERROR CONTINUE

    LET g_form_entry[1].value = icgi_getvalue(g_form_entry[1].name)

#   CALL icgi_print_text(g_form_entry[1].name)
#   CALL icgi_print_text("=")
#   CALL icgi_print_text(g_form_entry[1].value)
#   CALL icgi_print_text("<P>")

    IF ( LENGTH(g_form_entry[1].value) > 0 ) THEN
        LET p_where = g_form_entry[1].name CLIPPED,
                      " MATCHES \"",
                      g_form_entry[1].value CLIPPED,
                      "\""
    END IF

    LET g_form_entry[2].value = icgi_getvalue(g_form_entry[2].name)
    IF ( LENGTH(g_form_entry[2].value) > 0 ) THEN
        IF ( LENGTH(p_where) ) THEN
            LET p_where = p_where CLIPPED, " AND"
        END IF
        LET p_where = p_where CLIPPED, " ", 
                      g_form_entry[2].name CLIPPED,
                      " MATCHES \"",
                      g_form_entry[2].value CLIPPED,
                      "\""
    END IF

    ####
    #### if no values were entered into the form fields,
    #### query the entire contents of the customer table
    #### (not advisable for large tables)
    ####
    IF ( LENGTH(p_where) = 0 ) THEN
        LET p_where = "1=1"
    END IF

    LET p_where = p_where CLIPPED, ";"


    RETURN ( p_where )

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
    CALL icgi_print_text(" Error</TITLE>\n")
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

{
 #=========================================================================#
 #                                                                         #
 # FUNCTION NAME  : rpt_html_custlist()                                    #
 # DESCRIPTION    : A report which prints to CGI the list of customers     #
 #                  retrieved from the query.  Resends the QBE form as the #
 #                  PAGE HEADER.                                           #
 # INPUT(S)       : p_customer RECORD                                      #
 # OUTPUT(S)      : NONE                                                   #
 # IMPACT GLOBALS : NONE                                                   #
 # CREATED        : Fri Jun 16 13:49:00 PDT 1995 matthew                   #
 #=========================================================================#
 # REVISIONS      :                                                        #
 #                                                                         #
 #=========================================================================#
}

REPORT rpt_html_custlist(p_customer)

    DEFINE
        p_customer RECORD
            customer_num INTEGER,
            fname        CHAR(15),
            lname        CHAR(15),
            company      CHAR(20),
            address1     CHAR(20),
            address2     CHAR(20),
            city         CHAR(15),
            state        CHAR(2),
            zipcode      CHAR(5),
            phone        CHAR(18)
        END RECORD

    DEFINE
        p_string CHAR(2048)

    OUTPUT
        TOP MARGIN 0
        BOTTOM MARGIN 0
        LEFT MARGIN 0
        PAGE LENGTH 6

    FORMAT
        PAGE HEADER
            CALL html_cust_form()

        ON EVERY ROW
              LET p_string = p_customer.customer_num USING "<<<<<<<<<"
              CALL icgi_print_text("<H2>Customer #");
              CALL icgi_print_text(p_string);
              CALL icgi_print_text("</H2>");

              CALL icgi_print_text("Contact Name: <B>");
              CALL icgi_print_text(p_customer.fname);
              CALL icgi_print_text(" ");
              CALL icgi_print_text(p_customer.lname);
              CALL icgi_print_text("</B> <P>");

              CALL icgi_print_text("Company: <B>");
              CALL icgi_print_text(p_customer.company);
              CALL icgi_print_text("</B> <P>");

              CALL icgi_print_text("Address: <P>");

              IF ( LENGTH(p_customer.address1) > 0 ) THEN
                CALL icgi_print_text("<B>");
                CALL icgi_print_text(p_customer.address1);
                CALL icgi_print_text("</B> <P>");
              END IF

              IF ( LENGTH(p_customer.address2) > 0 ) THEN
                CALL icgi_print_text("<B>");
                CALL icgi_print_text(p_customer.address2);
                CALL icgi_print_text("</B> <P>");
              END IF

              CALL icgi_print_text("<B>");
              CALL icgi_print_text(p_customer.city);
              CALL icgi_print_text(", ");
              CALL icgi_print_text(p_customer.state);
              CALL icgi_print_text(" ");
              CALL icgi_print_text(p_customer.zipcode);
              CALL icgi_print_text("</B> <P><HR>");



END REPORT

{
 #=========================================================================#
 #                                                                         #
 # FUNCTION NAME  : html_no_rows()                                         #
 # DESCRIPTION    : prints an HTML message when no customer rows are       #
 #                  returned from the user's query                         #
 # INPUT(S)       : NONE                                                   #
 # OUTPUT(S)      : NONE                                                   #
 # IMPACT GLOBALS : NONE                                                   #
 # CREATED        : Fri Jun 16 13:49:00 PDT 1995 matthew                   #
 #=========================================================================#
 # REVISIONS      :                                                        #
 #                                                                         #
 #=========================================================================#
}

FUNCTION html_no_rows()

    CALL icgi_print_text(
    "<I>No customers found based on what you entered.</I> <P>");

    CALL icgi_print_text(
    "Enter new data, hit <B>Submit Query</B>.");

    CALL icgi_print_text(
    "Hit <B>Reset Query</B> to reset the form to default values. <HR><P>");

END FUNCTION





