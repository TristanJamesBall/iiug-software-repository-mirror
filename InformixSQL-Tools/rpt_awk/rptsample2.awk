#   rptsample2.awk   Report to list Login-ID's
#
#
#   Usage:  sort /etc/passwd | nawk -F: -f rptsample2.awk -f rptfuncs.awk
#
#      or:  cat rptsample2.awk rptfuncs.awk > temp.awk
#           sort /etc/passwd | nawk -F: -f temp.awk
#
#
#   This report prints a list of login-ID's.  A preceding blank line is output
#   every time the first character of the login-ID's changes, unless a new
#   page is about to be started or has just started.
#
#
#   SCCS ID:  @(#) rptsample2.awk 1.2 2/17/94 13:33:55
#
#   (c) Copyright 1994 by Walt Hultgren.  All rights reserved.
#
#


BEGIN {

    start_report( 60, 66, 1 )  # force header so need(0) is right on 1st record

    cur_char = " "
    }

{
    if ( index( $1, cur_char) != 1 )
      {
        cur_line = need(0)

        if ( cur_line != 7 && cur_line != 60 )
          {
            need(1)
            print ""
          }

        cur_char = substr( $1, 1, 1)
      }

    need(1)
    printf ( "%-8s  %7s  %-26s  %-30s\n", $1, $3, $5, $6 )
    }


END {

    need(2)

    print ""
    print "Total of " NR " Login-ID's listed."

    finish_report()
    }


function page_header(pageno) {

    printf "                              "
    print  "Login-ID Listing"

    printf "%-8s %64s %3d\n", rp_date, "Page", pageno

    print rp_time

    print ""

    printf "Login-ID  User-ID             Name           "
    print  "       Home Directory"

    printf "--------  -------  --------------------------"
    print  "  ------------------------------"

    print ""

    return 7
    }


function page_trailer(pageno) {

    print ""
    print ""

    printf "        "
    print   "** Proprietary and Confidential - Restricted Distribution **"

    return 3
    }
