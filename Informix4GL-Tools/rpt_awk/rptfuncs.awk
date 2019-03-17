#   rptfuncs.awk
#
#
#   SCCS ID:  @(#) rptfuncs.awk 1.2 8/26/96 15:53:27
#
#   (c) Copyright 1994 by Walt Hultgren.  All rights reserved.
#
#
#   Functions:
#
#      start_report          initialize report control & start report
#      need                  account for lines about to be printed
#      skip_to_top_of_page   finish current page & move to top of next page
#      finish_page           finish current page & stop at bottom
#      finish_report         finish report by finishing current page if needed
#
#


function start_report( arg_prtppg, arg_linppg, arg_hdrflg ) {

    rp_prtppg = arg_prtppg        # printed lines/page including header
    rp_linppg = arg_linppg        # total lines/page for NLs, 0 for FFDs
    rp_lincnt = 0                 # current line count (lines printed)
    rp_pageno = 1                 # current page number
    rp_hdrflg = 1                 # ==> need header before next report line
    rp_status = 0                 # status return

    "date +%D" | getline rp_date  # current date MM/DD/YY
    "date +%T" | getline rp_time  # current time HH:MM:SS

    if ( arg_hdrflg != 0 ) skip_to_top_of_page()

    return rp_status
  }


function need( arg_lines ) {

    if ( arg_lines > 0 )
      {
        if ( rp_hdrflg == 1 || rp_lincnt + arg_lines > rp_prtppg )
          {
            if ( skip_to_top_of_page() ) return rp_status
          }

        rp_lincnt = rp_lincnt + arg_lines
      }

    rp_status = 0

    return rp_lincnt
  }


function skip_to_top_of_page() {

    if ( finish_page() ) return rp_status

    rp_status = page_header( rp_pageno )

    if ( rp_status < 0 ) return rp_status

    rp_lincnt = rp_status
    rp_hdrflg = 0

    rp_status = 0

    return rp_status

  }


function finish_page() {

    if ( rp_lincnt > 0 )
      {
        while ( rp_lincnt < rp_prtppg )
          {
            print ""
            ++rp_lincnt
          }

        rp_status = page_trailer( rp_pageno )

        if ( rp_status < 0 ) return rp_status

        rp_lincnt = rp_lincnt + rp_status

        if ( rp_linppg > 0 )
          {
            while ( rp_lincnt < rp_linppg )
              {
                print ""
                ++rp_lincnt
              }
          }
        else
          {
            printf( "%c", 12 )
          }

        rp_pageno = rp_pageno + 1

        rp_lincnt = 0
        rp_hdrflg = 1

      }

    rp_status = 0

    return rp_status

  }


function finish_report() {

    return finish_page()

  }
