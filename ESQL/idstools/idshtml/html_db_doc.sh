#!/bin/sh
################################################################################
#     PROGRAM: html_db_doc.sh
#      AUTHOR: Tim Schaefer, Copyright 1996 All Rights Reserved
#
# DESCRIPTION: Generates documentation for a list of data bases
#
#       USAGE: html_db_doc.sh
#
#       NOTES: Edit the DATA_BASE_LIST and include all the data bases you wish
#              to document.  This script can be set up in cron to automagically
#              regenerate documentation for you about all your data bases.
# 
#----------------------------------------------------------------------------
#                              RCS Information
#----------------------------------------------------------------------------
#   $Revision: 1.2 $
#     $Author: informix $
#      $State: Exp $
#       $Date: 1999/09/09 23:15:33 $
#     $Locker:  $
#        $Log: html_db_doc.sh,v $
#        Revision 1.2  1999/09/09 23:15:33  informix
#        Corrections made for release.
#
#-----------------------------------------------------------------------------
################################################################################
# EDIT THIS LIST : Make a list of data bases, place them in $HOME/bin or 
#                  where-ever you feel comfortable
#
DATA_BASE_LIST=`cat $HOME/bin/dbs.lst`
TABLE_FLAG=2
################################################################################
# First run the Master.database.html generator shown below.  This creates a 
# master lookup of all your data bases.  This master listing of data bases will 
# display in the upper left corner of your browser.
################################################################################

html_master.sh

################################################################################
# Then run a loop through all your data bases to generate the separate html
# files.  Be sure to run this script, html_db_doc.sh,  in a separate directory! 
################################################################################

for database in ${DATA_BASE_LIST}
do
	html_schema.sh $database $TABLE_FLAG
done

################################################################################
