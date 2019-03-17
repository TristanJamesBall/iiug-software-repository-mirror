#!/bin/sh
################################################################################
#     PROGRAM: html_master.sh
#      AUTHOR: Tim Schaefer, FL Copyright 1996 All Rights Reserved
# DESCRIPTION: Builds a Master.database.html file for a list of data bases.
#       USAGE: html_master.sh
#       NOTES: Edit the DATA_BASE_LIST and include all the data bases you wish
#              to document.  This script can be set up in cron to automagically
#              regenerate documentation for you about all your data bases. EDIT
#              THE LIST IN html_schema.sh TO MATCH THE LIST HERE.
#
#  Targets are FRAMES
#----------------------------------------------------------------------------
#                              RCS Information
#----------------------------------------------------------------------------
#   $Revision: 1.2 $
#     $Author: informix $
#      $State: Exp $
#       $Date: 1999/09/09 23:17:55 $
#     $Locker:  $
#        $Log: html_master.sh,v $
#        Revision 1.2  1999/09/09 23:17:55  informix
#        Corrections made for release.
#
#-----------------------------------------------------------------------------
################################################################################
DB_MASTER_DB_FILE=Master.database.html
DATA_BASE_LIST=`cat $HOME/bin/dbs.lst`
TABLE_FLAG=2
RUN_DATE="`date '+%Y-%m-%d %T'`" 
################################################################################
echo "Generating ${DB_MASTER_DB_FILE}"
echo "
<HEAD>
<BODY BGCOLOR=#FFFFFF TEXT=#000000>
</HEAD>
<BODY>
" > ${DB_MASTER_DB_FILE}
################################################################################
echo " <H3>Data Bases <BR> <FONT SIZE=-2> ${RUN_DATE} </FONT></H3> " >> ${DB_MASTER_DB_FILE}
################################################################################
for database in ${DATA_BASE_LIST}
do
   DATA_BASE=$database
   DB_DB_FILE=${DATA_BASE}.main.html
echo "<A HREF=\"${DB_DB_FILE}\" TARGET=new >${DATA_BASE}</A><BR>" >> ${DB_MASTER_DB_FILE}
done
################################################################################
echo "<H3>Data Base Lists</H3>" >> ${DB_MASTER_DB_FILE}
################################################################################
for database in ${DATA_BASE_LIST}
do
   DATA_BASE=$database
   DB_MAIN_FILE=${DATA_BASE}.table.html
   DB_LIST_FILE=${DATA_BASE}.list.html
echo "<A HREF=\"${DB_LIST_FILE}\" TARGET=\"listFrame\">${DATA_BASE}</A><BR>" >> ${DB_MASTER_DB_FILE}
done
################################################################################
echo "
<BR>
<H3>Indexes </H3>
<TABLE>
<TR>
<TH ALIGN=LEFT COLSPAN=1 > By Index </TH>
<TH ALIGN=LEFT COLSPAN=1 > By Column  </TH>
</TR>
" >> ${DB_MASTER_DB_FILE}
for database in ${DATA_BASE_LIST}
do
   DATA_BASE=$database
   DB_INDEX_FILE=${DATA_BASE}.index.html
   DB_IDX_CCX_FILE=${DATA_BASE}.idxccx.html
echo "
<TD> <A HREF=\"${DB_INDEX_FILE}\" TARGET=\"indexFrame\" >${DATA_BASE}</A></TD> 
<TD> <A HREF=\"${DB_IDX_CCX_FILE}\" TARGET=\"indexFrame\" > ${DATA_BASE}</A> </TD>
</TR> " >> ${DB_MASTER_DB_FILE}
done
echo "</TABLE>" >> ${DB_MASTER_DB_FILE}
################################################################################
echo "
<BR>
<H3>Column Cross-References</H3> " >> ${DB_MASTER_DB_FILE}
for database in ${DATA_BASE_LIST}
do
   DATA_BASE=$database
   DB_CCX_FILE=${DATA_BASE}.ccx.html
   echo "<A HREF=\"${DB_CCX_FILE}\" TARGET=\"ccxFrame\" > ${DATA_BASE}</A><BR> " >> ${DB_MASTER_DB_FILE}
done
################################################################################
echo "
<BR>
<H3>Constraints</H3> " >> ${DB_MASTER_DB_FILE}
for database in ${DATA_BASE_LIST}
do
   DATA_BASE=$database
   DB_CONSTR_FILE=${DATA_BASE}.constr.html
echo "<A HREF=\"${DB_CONSTR_FILE}\" TARGET=\"indexFrame\" >${DATA_BASE}</A><BR> " >> ${DB_MASTER_DB_FILE}
done
################################################################################
cp $DB_MASTER_DB_FILE index.html
