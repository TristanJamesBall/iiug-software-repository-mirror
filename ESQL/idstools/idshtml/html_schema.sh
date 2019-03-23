#!/bin/sh
################################################################################
# PROGRAM: html_schema.sh
#  AUTHOR: Tim Schaefer, The Computer Business Company, Inc.
#          Copyright 1996, ALL RIGHTS RESERVED
#   USAGE: html_schema.sh data-base
#   NOTES: Generates an HTML-Framed Document that allows a data-base developer 
#          to goto specific table listings simply by clicking on the table name 
#          in a list.  One frame is a listing of tables, 
#          the other frame is the detail table listing, showing the columns.  
#          By clicking on a hypertexted link of the table name, a NAME reference 
#          in the master table file takes the viewer directly to the top of the 
#          table reference.
#  OUTPUT: Produces several files:
#          data-base.main.html   - Contains start-up code.  Load this into your
#                                  browser.
#          data-base.table.html  - Contains an HTML frame of table info
#          data-base.list.html   - Contains an HTML list of tables
#          data-base.ccx.html    - Contains an HTML cross-reference of columns
#          data-base.tabs        - List of tables.
################################################################################
#----------------------------------------------------------------------------
#                              RCS Information
#----------------------------------------------------------------------------
#   $Revision: 1.2 $
#     $Author: informix $
#      $State: Exp $
#       $Date: 1999/09/09 23:20:45 $
#     $Locker:  $
#        $Log: html_schema.sh,v $
#        Revision 1.2  1999/09/09 23:20:45  informix
#        Corrections made for release.
#
#-----------------------------------------------------------------------------
################################################################################
clean_up()
{
rm $DB_TABLE_LIST $DB_TABLE_DATA
}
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
DB_IDX_CCX_FILE=${DATA_BASE}.idxccx.html
DB_CONSTR_FILE=${DATA_BASE}.constr.html
################################################################################
echo "Generating ${DB_MAIN_FILE}"
echo "
<FRAMESET COLS=\"50%,50%\">
  <FRAMESET ROWS=\"20%,80%\"> 
      <FRAMESET COLS=\"45%,55%\">
         <FRAME SRC=Master.database.html NAME=\"MasterFrame\">
         <FRAME SRC=${DB_LIST_FILE} NAME=\"listFrame\">
      </FRAMESET>
         <FRAME SRC=${DB_TABLE_FILE} NAME=\"tableFrame\">
  </FRAMESET>
  <FRAMESET ROWS=\"50%,50%\"> 
      <FRAME SRC=${DB_CCX_FILE} NAME=\"ccxFrame\">
      <FRAME SRC=${DB_INDEX_FILE} NAME=\"indexFrame\">
  </FRAMESET>
</FRAMESET> 
" > ${DB_MAIN_FILE}
################################################################################
echo "Generating ${DB_TABLE_DATA}"
if [ "${DATA_BASE}" = "sysmaster" -o "${DATA_BASE}" = "sysutils" ] ; then

${SQL_ENGINE} ${DATA_BASE} > ${DB_TABLE_DATA} 2>/dev/null  <<+
--unload to "${DB_TABLE_DATA}"
select tabname, tabid, rowsize from systables
order by tabname
+

else

${SQL_ENGINE} ${DATA_BASE} > ${DB_TABLE_DATA} 2>/dev/null  <<+
--unload to "${DB_TABLE_DATA}"
select tabname, tabid, rowsize from systables
where tabid > 99
order by tabname
+

fi

sed -e '/^$/d' -e '/^tabname/d' -e '/VERSION/d' ${DB_TABLE_DATA} > FOO.TMP
mv FOO.TMP ${DB_TABLE_DATA}
################################################################################
echo "Generating ${DB_TABLE_LIST}"
if [ "${DATA_BASE}" = "sysmaster" -o "${DATA_BASE}" = "sysutils" ] ; then

   ${SQL_ENGINE} ${DATA_BASE} > ${DB_TABLE_LIST} 2>/dev/null <<+
   select tabname from systables
   order by tabname
+
else

   ${SQL_ENGINE} ${DATA_BASE} > ${DB_TABLE_LIST} 2>/dev/null <<+
   select tabname from systables
   where tabid > 99
   order by tabname
+

fi

sed -e '/^$/d' -e '/^tabname/d' -e '/VERSION/d' ${DB_TABLE_LIST} > FOO.TMP
mv FOO.TMP ${DB_TABLE_LIST}
################################################################################
echo "Generating ${DB_LIST_FILE} header"
echo "
<HEAD>
<TITLE>${DATA_BASE} Table Listing</TITLE>
</HEAD>
<BODY BGCOLOR=#FFFFFF TEXT=#000000>
<TABLE BORDER>
<TR><TH ALIGN=CENTER COLSPAN=3> ${DATA_BASE} Table Listing <BR><FONT SIZE=-2>${RUN_DATE}</FONT></TH></TR>
<TR><TH> Table </TH> <TH> Tabid </TH> <TH> Row Size </TH> </TR>
" > ${DB_LIST_FILE}
################################################################################
if [ $TABLE_FLAG -eq 1 ] ; then
echo "Generating ${DB_LIST_FILE} body"
awk  ' 
{
{ printf("<TR><TD><A NAME=\"%s\"> ",$1 ) }
{ printf(" <A HREF=\"%s%#s\" TARGET=\"tableFrame\">%s</A></TD>\n","'${DB_TABLE_FILE}'",$1,$1,$2,"'${DB_TABLE_FILE}'",$1,$2 ) }
{ printf("<TD><A NAME=\"%s\"><A HREF=\"%s#%s\" TARGET=\"tableFrame\">%s</A></TD>\n","'${DB_TABLE_FILE}'",$1,$1,$2,"'${DB_TABLE_FILE}'",$1,$2 ) }
{ printf("<TD>%s</TD>\n",$3 ) }
{ printf("</TR>\n" ) }
} ' ${DB_TABLE_DATA} >> ${DB_LIST_FILE}
echo "</TABLE>" >> ${DB_LIST_FILE}
fi

################################################################################

if [ $TABLE_FLAG -eq 2 ] ; then
  echo "Generating ${DB_LIST_FILE} body for database: ${DATA_BASE}"
  awk  ' 
{
{ printf("<TR><TD><A NAME=\"%s\"> ",$1 ) }
{ printf("<A HREF=\"%s.%s.html\" TARGET=\"tableFrame\">%s</A></TD>\n","'${DATA_BASE}'",$1, $1,$2,"'${DATA_BASE}'",$1,$1,$2) }
{ printf("<TD><A HREF=\"%s.%s.html\" TARGET=\"tableFrame\">%s</A></TD>\n","'${DATA_BASE}'",$1,$2,$2,"'${DATA_BASE}'",$1,$1,$2) }
{ printf("<TD>%s</TD>\n",$3 ) }
{ printf("</TR>\n" ) }
} ' ${DB_TABLE_DATA} >> ${DB_LIST_FILE}
echo "</TABLE>" >> ${DB_LIST_FILE}
fi

################################################################################
#	Usage: html_table database table-name output-file [1 or 2]
#
#		1 = reference all tables to "database.table.html"
#		  - all tables are referenced in one big HTML file
#
#		2 = reference tables to individual table files 
#		  - each table is documented in a separate HTML file
################################################################################
if [ $TABLE_FLAG -eq 1 ] ; then
  echo "Generating ${DB_TABLE_FILE}"
  echo  "<HEAD>
<TITLE> ${DATA_BASE} Master Table Listing  ${RUN_DATE} </TITLE>
<HEAD>
<BODY BGCOLOR=#FFFFFF TEXT=#000000>
<A NAME=\"TOP\"</A>
" > ${DB_TABLE_FILE}

  for TABLE in `cat ${DB_TABLE_LIST}`
  do
      html_table ${DATA_BASE}  ${TABLE}  ${DATA_BASE}.${TABLE}.html ${TABLE_FLAG}
      cat ${DATA_BASE}.${TABLE}.html >> ${DB_TABLE_FILE}
      rm ${DATA_BASE}.${TABLE}.html 
  done
fi
################################################################################
if [ $TABLE_FLAG -eq 2 ] ; then
  echo "Generating ${DB_TABLE_FILE} only as a cover sheet\n\t - tables will be documented into separate HTML files"
  echo  "<HEAD>
<TITLE> ${DATA_BASE} Master Table Listing ${RUN_DATE} </TITLE>
<HEAD>
<BODY BGCOLOR=#FFFFFF TEXT=#000000>
<A NAME=\"TOP\"</A>
<BR>
<BR>
<H2> ${DATA_BASE} <BR> <FONT SIZE=-3> ${RUN_DATE} </FONT> </H2>
<BR>
<BR>
<BR>
" > ${DB_TABLE_FILE}
  echo "Generating separate HTML files for ${DATA_BASE}"
  for TABLE in `cat ${DB_TABLE_LIST}`
  do
      echo $TABLE
      html_table ${DATA_BASE} ${TABLE} ${DATA_BASE}.${TABLE}.html ${TABLE_FLAG}
  done
fi
################################################################################
echo "Generating ${DB_CCX_FILE}"

if [ "${DATA_BASE}" = "sysmaster" -o "${DATA_BASE}" = "sysutils" ] ; then
     html_ccx ${DATA_BASE} ${DB_CCX_FILE}  $TABLE_FLAG  1
else
     html_ccx ${DATA_BASE} ${DB_CCX_FILE}  $TABLE_FLAG  0
fi

echo "Generating ${DB_INDEX_FILE}"

if [ "${DATA_BASE}" = "sysmaster" -o "${DATA_BASE}" = "sysutils" ] ; then
   html_index   ${DATA_BASE} ${DB_INDEX_FILE}  ${TABLE_FLAG} 1
else
   html_index   ${DATA_BASE} ${DB_INDEX_FILE}  ${TABLE_FLAG} 0
fi

echo "Generating ${DB_IDX_CCX_FILE}"

if [ "${DATA_BASE}" = "sysmaster" -o "${DATA_BASE}" = "sysutils" ] ; then
   html_idx_ccx ${DATA_BASE} ${DB_IDX_CCX_FILE} ${TABLE_FLAG} 1
else
   html_idx_ccx ${DATA_BASE} ${DB_IDX_CCX_FILE} ${TABLE_FLAG} 0
fi

echo "Generating ${DB_CONSTR_FILE}"

html_constr ${DATA_BASE} ${DB_CONSTR_FILE}  ${TABLE_FLAG} 0
################################################################################
echo "To use, open your browser and load the ${DB_MAIN_FILE} file..."
clean_up
################################################################################
