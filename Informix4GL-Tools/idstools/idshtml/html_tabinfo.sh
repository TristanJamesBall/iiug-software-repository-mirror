#!/bin/sh
################################################################################
# begin doc
#
#     Program: html_tabinfo.sh
#      Module: html_tabinfo
#      Author: Tim Schaefer, Copyright 1996 All Rights Reserved
#       Login: informix
#
#     Created: 1996-06-09 16:51:21
#
# Description:
#
#       Usage: html_tabinfo
#
# ----------------------------------------------------------------------------
#                              RCS Information
# ----------------------------------------------------------------------------
#   $Revision: 1.1 $
#     $Author: informix $
#      $State: Exp $
#       $Date: 1999/07/09 16:42:36 $
#     $Locker:  $
#        $Log: html_tabinfo.sh,v $
#        Revision 1.1  1999/07/09 16:42:36  informix
#        Initial revision
#
# ---------------------------------------------------------------------------
#                        Copyright (C) 1996, Tim Schaefer 
# ----------------------------- All Rights Reserved -------------------------  
#
#
# end doc
################################################################################
disp_usage()
{
echo "
Usage:	html_tabinfo data-base 

	where:
		html_tabinfo	-	name of this program

		data-base 	-	name of your database

"

}
################################################################################

report_html_tabinfo()
{
RUN_DATE="`date '+%Y-%m-%d %T'`"

echo "
<TITLE>HTML Table</TITLE>
<BODY TEXT=\"#000000\" BGCOLOR=\"#FFFFFF\" >
<TABLE BORDER>
<TR>
<TH ALIGN=CENTER VALIGN=TOP COLSPAN=5> Data Base $DBNAME </TH>
</TR>
<TR>
<TH ALIGN=CENTER VALIGN=TOP COLSPAN=5> $RUN_DATE </TH>
</TR>
" 
awk -F"|" '
BEGIN { 
	{ printf ("<TR ALIGN=RIGHT VALIGN=TOP>\n" ) }
	{ printf ("<TD> %s </TD><TD>%s</TD><TD> %s</TD><TD> %s</TD><TD> %s</TD></TR>\n", "Table Name", "Indexes", "Row Size", "Rows", "Total Bytes" ) }
	{ printf ("</TR>\n" ) }
	ttl_bytes=0.00
        tab_count=0
      }
{
	ttl_bytes+=$5
        ++tab_count
        { printf( "<TR ALIGN=RIGHT VALIGN=TOP><TD>%18s</TD><TD> %7d</TD><TD> %10s</TD><TD> %20s</TD><TD> %21s</TD></TR>\n", $1, $2, $3, $4, $5 ) }
}
END	{
	{ printf( "<TR ALIGN=RIGHT VALIGN=TOP><TD>%18s</TD><TD> %7d</TD><TD> %10s</TD><TD> %20s</TD><TD> %21.2f</TD></TR>\n", "Tables:", tab_count, " ", " ", ttl_bytes) }
        { printf( "</TABLE>\n" ) }
	}

' ${DATA_FILE}

}

################################################################################

get_html_tabinfo()
{
dbaccess $DBNAME 2>/dev/null <<+

unload to ${DATA_FILE}
select tabname, nindexes, rowsize, nrows, nrows*rowsize
  from systables 
 where tabid > 99 
order by tabname ;

+
}

################################################################################
DBNAME=$1
DATA_FILE=/tmp/{$LOGNAME}.html_${DBNAME}.dat
################################################################################
case $# in

0)	disp_usage
	exit
	;;
1)
	get_html_tabinfo
	report_html_tabinfo
	;;
*)	disp_usage
	exit
	;;

esac
