
#
# Filename: timeoout.4gl
# Desc    : Sample Program to Test Application Timeout
# Version : 1.00
# Author  : Chetan Anand
# SCCS    : "@(#) timeout.4gl 1.1 95/01/25 07:12:43 (C) Copyright"
# Date    : 19-May-1994
# 
# Usage   : $0 <Timeout Seconds>
#
# Compile : c4gl $0 alarm.o -o <Executable>
#
# Amended :
# Initials   Amend date   Version    Description of amendment
#   anand     19 May 94    1.00       initial release
# 
#

GLOBALS

    Define    g_timeout_secs  smallint,
		      g_program       char(25)	

END GLOBALS

MAIN

    let g_program      = arg_val(0)	

    # --- Command Line Timeout Interval 

    let g_timeout_secs = arg_val(1)

    if(g_timeout_secs is NULL or g_timeout_secs <= 0) then
       display " Usage : $0 <Timeout Seconds> "
       exit program 1 
    end if

    Call AcceptDetails()

END MAIN

# --- Function Will be Called From alarm.c For Application Timeout

FUNCTION ApplStop()

    display "Program : [", g_program CLIPPED, "]",
          " got self terminated after ", g_timeout_secs Using "&&", " Secs "	

    exit program 2 # --- Timeout Status for Further Action in Calling Script
                   # --- Check Exit Status thru $?

END FUNCTION

# --- Function to Set/Reset Timeout Interval & Accept Input Entries 

FUNCTION AcceptDetails()

    Define    v_getchar    char(5)

    while(1)

        let v_getchar = NULL

        # --- InitAlarm() is a 'C' Function to Set SIGNAL ALARM for Timeout

        Call InitAlarm(g_timeout_secs) # --- Initiate Timeout 

        message " Timeout = ", g_timeout_secs Using "&&", 
				" Secs, F11 = Exit Program "

        Prompt " Enter Something Before Timeout : " for v_getchar
            on key(F11)
               exit program 0
        End Prompt

        Call InitAlarm(0) # --- Deactivate Timeout to do some Process
                          # --- Based on the Input Entries

        Call DoSomething()

    end while

END FUNCTION

FUNCTION DoSomething()

    Define    v_getchar    char(1)

    let v_getchar = NULL

	message " "
    Prompt " Do Something, as Timeout has been Deactivated : " 
                    for char v_getchar

END FUNCTION
