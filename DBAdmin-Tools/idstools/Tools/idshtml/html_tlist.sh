#!/bin/sh
################################################################################
# begin doc
#
#     Program: html_tlist.sh
#      Module: html_tlist.sh
#      Author: Tim Schaefer, Data Design Technologies, Inc.
#       Login: informix
#     Created: 1994
# Description: Creates a list of tables for the html_ec series of programs.
#-------------------------------------------------------------------------------
#                              PVCS/RCS Information
#-------------------------------------------------------------------------------
#   $Revision: 1.1 $
#     $Author: informix $
#      $State: Exp $
#       $Date: 1999/09/09 23:19:44 $
#     $Locker:  $
#        $Log: html_tlist.sh,v $
#        Revision 1.1  1999/09/09 23:19:44  informix
#        Initial revision
#
#-------------------------------------------------------------------------------
#
# end doc
################################################################################
AWK=awk
SQL_ENGINE=dbaccess
DATA_BASE=$1
TABLE_FLAG=$2
RUN_DATE="`date '+%Y-%m-%d %T'`" 
if [ $# -lt 2 ] ; then
   echo "Usage: html_schema.sh data-base [1 or 2]\n
\t\t1 = reference all tables to \"database.table.html\"\n\t\t  - all tables are referenced in one big HTML file\n\n
\t\t2 = reference tables to individual table files \n\t\t  - each table is documented in a separate HTML file\n\n"
   exit
fi
################################################################################
DB_MASTER_DB_FILE=${DATA_BASE}.database.html
DB_TABLE_LIST=${DATA_BASE}.lst
DB_TABLE_DATA=${DATA_BASE}.dat
DB_LIST_FILE=${DATA_BASE}.list.html
DB_TABLE_FILE=${DATA_BASE}.table.html
DB_MAIN_FILE=${DATA_BASE}.main.html
DB_CCX_FILE=${DATA_BASE}.ccx.html
DB_INDEX_FILE=${DATA_BASE}.index.html
DB_CONSTR_FILE=${DATA_BASE}.constr.html
################################################################################
clean_up()
{
rm $DB_TABLE_LIST $DB_TABLE_DATA
}
################################################################################
echo "Generating ${DB_LIST_FILE} header"
echo "
<HEAD>
<TITLE>${DATA_BASE} Table Listing</TITLE>
</HEAD>
<BODY BGCOLOR=#FFFFFF TEXT=#000000>
<TABLE BORDER>
<TR><TH ALIGN=CENTER COLSPAN=2> ${DATA_BASE} Table Listing <BR> ${RUN_DATE} </TH></TR>
<TR><TH> Table </TH> <TH> Tabid </TH> </TR>
" > ${DB_LIST_FILE}
################################################################################
echo "Generating ${DB_TABLE_DATA}"
${SQL_ENGINE} ${DATA_BASE}  > ${DB_TABLE_DATA} 2>/dev/null <<+
--unload to ${DB_TABLE_DATA}
select tabname, tabid from systables
where tabname not matches "VERSION"
  and tabname not matches "GL*"
  and tabid > 99
order by tabname
+
sed -e '/^$/d' -e '/tabname/d' ${DB_TABLE_DATA} > FOO.TMP
mv FOO.TMP ${DB_TABLE_DATA}
################################################################################
echo "Generating ${DB_TABLE_LIST}"
${SQL_ENGINE} ${DATA_BASE} > ${DB_TABLE_LIST} 2>/dev/null <<+
select tabname from systables
where tabname not matches "VERSION"
  and tabname not matches "GL*"
  and tabid > 99
order by tabname
+
sed -e '/^$/d' -e '/tabname/d' ${DB_TABLE_LIST} > FOO.TMP
mv FOO.TMP ${DB_TABLE_LIST}
################################################################################
if [ $TABLE_FLAG -eq 1 ] ; then
echo "Generating ${DB_LIST_FILE} body"
    awk ' { printf("<TR> <TD><A HREF=\"%s#%s\" TARGET=\"tableFrame\">%s</A></TD> <TD><A HREF=\"%s#%s\" TARGET=\"tableFrame\">%s</A></TD> </TR>\n", "'${DB_TABLE_FILE}'",$1, $1 , "'${DB_TABLE_FILE}'", $1, $2 ) } ' ${DB_TABLE_DATA} >> ${DB_LIST_FILE}
echo "</TABLE>" >> ${DB_LIST_FILE}
fi

################################################################################
if [ $TABLE_FLAG -eq 2 ] ; then
  echo "Generating ${DB_LIST_FILE} body"
    awk ' { printf("<TR> <TD><A HREF=\"%s.%s.html#%s\" TARGET=\"tableFrame\">%s</A></TD> <TD><A HREF=\"%s.%s.html#%s\" TARGET=\"tableFrame\">%s</A></TD> </TR>\n", "'${DATA_BASE}'",$1,$1, $1, "'${DATA_BASE}'",$1,$1, $2 ) } ' ${DB_TABLE_DATA} >> ${DB_LIST_FILE}
echo "</TABLE>" >> ${DB_LIST_FILE}
fi
################################################################################
clean_up
################################################################################
