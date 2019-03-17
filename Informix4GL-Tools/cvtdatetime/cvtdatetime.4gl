###########     #   INFORMIX PROFESSIONAL SERVICES
#######     #  ##   Denver, Colorado
######     #  ###   ==================================================
#####     #  ####   File: %M%  SCCS: %I% %P%
####     #  #####   Program: example
###     #  ######   Client:
##     #  #######   Author: Dennis J. Pimple
#     ###########   Date: %G% %U%

# THE PROBLEM: need to have a local DATETIME converted to Greenwich
#              Mean Time and vice versa
# THE APPROACH: Based on TZ environment and information found in
#               date and tztab (see Unix manual entries)
#               Add or subtract hours as required.
#               tztab may be unique to HPUX, but as long as TZ is of
#               the same format, this code should work.
# DISCLAIMER: You got this for free, and that's about what it's worth.
#             I tested a reasonable amount, but did not throughly try
#             every Date/TZ combination. You should test to your
#             satisfaction before putting into production.

{
# if you have a database with the Daylight Savings Time table in it,
# (discussed more below), you can define a modular record like so:
DATABASE dbname
DEFINE m_dst        RECORD LIKE dst.*
}

# since my (uncommented) code deals not with a database, I do thus:
DEFINE m_dst    RECORD
    tz              CHAR(10),   # timezone with not DST part, eg MST7
    st_yy           SMALLINT,   # start year
    st_mm           SMALLINT,   # start month
    st_dd           SMALLINT,   # start day; DST actually begins the 1st
                                # Sunday on or after this day
    st_hh           SMALLINT,   # start hour, usually 1 (1:00 AM)
    en_mm           SMALLINT,   # end month; month DST ends.
                                # If en_mm < st_mm, then DST runs
                                # through the end of the current year
                                # and into en_mm of the next year
    en_dd           SMALLINT,   # end day; DST ends 1st Sunday on/after
    en_hh           SMALLINT    # end hour, usually 3
END RECORD

MAIN
DEFINE ldatetime    DATETIME YEAR TO MINUTE
DEFINE ltz          CHAR(18)
DEFINE gdatetime    DATETIME YEAR TO MINUTE

OPTIONS PROMPT LINE 10
CLEAR SCREEN

# loop until the user hits INTERRUPT
WHILE TRUE
    LET gdatetime = CURRENT
    PROMPT "Enter Datetime, or RETURN for ", gdatetime, ":"
        FOR ldatetime
    IF ldatetime IS NULL THEN
        LET ldatetime = gdatetime
    END IF
    # this is where you would have your SELECT from the Database
    LET ltz = fgl_getenv("TZ")
    PROMPT "Enter Timezone, or RETURN for ", ltz CLIPPED, ":" FOR ltz
    IF ltz IS NULL THEN
        LET ltz = fgl_getenv("TZ")
    END IF
    LET gdatetime = loc_to_gmt(ldatetime, ltz)
    DISPLAY ldatetime, " ", ltz CLIPPED, " is ",
            gdatetime, " GMT", "" AT 5,1
    LET ldatetime = gmt_to_loc(gdatetime, ltz)
    DISPLAY gdatetime, " GMT is ",
            ldatetime, " ", ltz CLIPPED, "" AT 6,1
END WHILE

END MAIN

#---------------------------------------------------------------------#
FUNCTION loc_to_gmt(ldatetime, ltz)
# Arguments: local DATETIME, char of the timezone it came from
# Purpose:   Convert the passed DATETIME to GMT DATETIME
# Returns:   DATETIME with GMT
#---------------------------------------------------------------------#
# comments below will use my local TZ, MST7MDT as example
DEFINE ldatetime    DATETIME YEAR TO SECOND
DEFINE ltz          CHAR(18)    # MST7MDT
DEFINE gdatetime    DATETIME YEAR TO SECOND
DEFINE ftz          CHAR(10)    # formatted tz sans DST entry: MST7
DEFINE htm          INTERVAL HOUR TO MINUTE
DEFINE fdst         CHAR(10)    # DST entry: MDT or NULL if no DST

LET gdatetime = NULL

# walk through the ltz sent and break it into ftz, offset (htm) and fdst
CALL parse_tz(ltz) RETURNING ftz, htm, fdst

IF htm IS NOT NULL THEN
    # do we need to decrement an hour for DST?
    # we do if fdst (the DST part of ltz) is not null
    # and if we're not in most of Indiana (EST5CDT), since there
    # they go from EST5 (5 hours off GMT)
    # to CDT (also 5 hours off GMT), so they don't change.
    IF LENGTH(fdst) > 0 AND ltz != "EST5CDT" THEN
        IF daylight_savings(ldatetime, ftz) THEN
            # since during DST we "spring ahead" an hour,
            # we need to "fall back" the time we're trying to calculate
            LET ldatetime = ldatetime - 1 UNITS HOUR
        END IF
    END IF
    # Calculate GMT
    LET gdatetime = ldatetime + htm
END IF # htm IS NOT NULL

RETURN gdatetime

END FUNCTION # loc_to_gmt(ldatetime, ltz)

#---------------------------------------------------------------------#
FUNCTION gmt_to_loc(gdatetime, ltz)
# Arguments: gmt DATETIME, char of the timezone we want to convert to
# Purpose:   Convert the passed GMT DATETIME to a local DATETIME
# Returns:   local DATETIME
#---------------------------------------------------------------------#
# comments below will use my local TZ, MST7MDT as example
DEFINE gdatetime    DATETIME YEAR TO SECOND
DEFINE ltz          CHAR(18)    # MST7MDT
DEFINE ldatetime    DATETIME YEAR TO SECOND
DEFINE ftz          CHAR(10)    # formatted tz sans DST entry: MST7
DEFINE htm          INTERVAL HOUR TO MINUTE
DEFINE fdst         CHAR(10)    # DST entry: MDT or NULL if no DST

LET ldatetime = NULL

# walk through the ltz sent and break it into ftz, offset (htm) and fdst
CALL parse_tz(ltz) RETURNING ftz, htm, fdst

IF htm IS NOT NULL THEN
    # Calculate local time
    LET ldatetime = gdatetime - htm
    # do we need to increment an hour for DST?
    # we do if fdst (the DST part of ltz) is not null
    # and if we're not in most of Indiana (EST5CDT), since there
    # they go from EST5 (5 hours off GMT)
    # to CDT (also 5 hours off GMT), so they don't change
    IF LENGTH(fdst) > 0 AND ltz != "EST5CDT" THEN
        IF daylight_savings(ldatetime, ftz) THEN
            # we are in DST, so we need to "Spring Ahead" an hour
            LET ldatetime = ldatetime + 1 UNITS HOUR
        END IF
    END IF
END IF # htm IS NOT NULL

RETURN ldatetime

END FUNCTION # gmt_to_loc(gdatetime, ltz)

#---------------------------------------------------------------------#
FUNCTION parse_tz(ltz)
# Arguments: timzone
# Purpose:   break tz (MST7MDT),
#            into the local timezone (MST7), the offset (" 07:00"),
#            and the DST tz if any (MDT)
# Returns:   the three described above
#---------------------------------------------------------------------#
# comments below will use my local TZ, MST7MDT as example
DEFINE ltz          CHAR(18)    # MST7MDT
#
DEFINE lth          SMALLINT    # LENGTH
DEFINE ct           SMALLINT    # FOR counter
DEFINE colon        SMALLINT    # TRUE if we find ":" in the string
DEFINE minus        SMALLINT    # TRUE if we find "-" in the string
#
DEFINE ftz          CHAR(10)    # formatted tz sans DST entry: MST7
DEFINE coffset      CHAR(6)     # char of offset -hh:mm
DEFINE htm          INTERVAL HOUR TO MINUTE
DEFINE fdst         CHAR(10)    # DST entry: MDT or NULL if no DST

LET ftz = NULL
LET coffset = NULL
LET htm = NULL
LET fdst = NULL

LET lth = LENGTH(ltz)
IF lth > 0 THEN
    LET colon = FALSE
    LET minus = FALSE
    FOR ct = 1 TO lth
        IF ltz[ct] MATCHES "[0123456789]"
        OR ltz[ct] = "-"
        OR ltz[ct] = ":" THEN
            # this is part of the numeric offset: MST7MDT
            #                                        ^
            # it is of the form -hh:mm with "-" and ":mm" optional
            # track whether or not we find ":" and/or "-"
            IF ltz[ct] = ":" THEN
                LET colon = TRUE
            END IF
            IF ltz[ct] = "-" THEN
                LET minus = TRUE
            ELSE
                # store all of the offset except the - sign
                LET coffset = coffset CLIPPED, ltz[ct]
            END IF
            # this is also part of ftz
            LET ftz = ftz CLIPPED, ltz[ct]
        ELSE
            # this is part of ftz if we haven't gotten to offset yet,
            # else it's part of fdst
            IF coffset IS NULL THEN
                LET ftz = ftz CLIPPED, ltz[ct]
            ELSE
                LET fdst = fdst CLIPPED, ltz[ct]
            END IF
        END IF
    END FOR # ct = 1 TO lth

    IF coffset IS NOT NULL THEN
        # format coffset now so that it will go into a INTERVAL
        # right now in my example it is "7     "
        IF NOT colon THEN
            # add minutes if not in place
            LET coffset = coffset CLIPPED, ":00" #  "7:00  "
        END IF
        IF LENGTH(coffset) < 5 THEN
            # need to add a "0" to the front
            LET coffset = "0", coffset CLIPPED  # "07:00"
        END IF
        IF minus THEN
            LET coffset = "-", coffset CLIPPED
        ELSE
            LET coffset = " ", coffset CLIPPED  # " 07:00"
        END IF
        # put the CHAR into an INTERVAL
        LET htm = coffset
    END IF # coffset IS NOT NULL

END IF # lth > 0

RETURN ftz, htm, fdst

END FUNCTION # parse_tz(ltz)

#---------------------------------------------------------------------#
FUNCTION daylight_savings(ldatetime, ftz)
# Arguments: DATETIME, char of the timezone
# Purpose:   See if the passed DATETIME is within Daylight Savings Time
#            range for the passed Timezone
# Returns:   TRUE if in DST, FALSE otherwise
#---------------------------------------------------------------------#
# comments below will use my local TZ, MST7MDT as example
DEFINE ldatetime    DATETIME YEAR TO HOUR
DEFINE ftz          CHAR(10)    # formatted tz sans DST entry: MST7
DEFINE cdatetime    CHAR(13)    # yyyy-mm-dd hh
DEFINE cyy          CHAR(4)     # yyyy
DEFINE yy           SMALLINT
DEFINE dstok        SMALLINT    # TRUE if ldatetime w/in DST date range
DEFINE ldate        DATE
DEFINE dstdatetime  DATETIME YEAR TO HOUR   # DST datetime
DEFINE stddatetime  DATETIME YEAR TO HOUR   # Standard datetime

LET dstok = FALSE

# put the datetime into a CHAR
LET cdatetime = ldatetime
# get the year
LET cyy = cdatetime[1,4]
LET yy = cyy

# get the dst row that matches timezone and has max(year) <= yy
CALL sel_dst(ftz, yy)
# m_dst.* is filled in for the relavent dst row.
# if null, it means DST does NOT apply
IF m_dst.tz IS NOT NULL THEN
    # determine when DST started for the year of the day in question
    # yy has the year already
    LET ldate = MDY(m_dst.st_mm, m_dst.st_dd, yy)
    # get the next Sunday
    WHILE WEEKDAY(ldate) != 0
        LET ldate = ldate + 1
    END WHILE # WEEKDAY(ldate) != 0
    LET cdatetime = ldate USING "yyyy-mm-dd", " ",
                    m_dst.st_hh USING "&&"
    LET dstdatetime = EXTEND(cdatetime, YEAR TO HOUR)
    # determine when DST ended
    # if the m_dst.en_mm < m_dst.st_mm, we're south of the equator
    # and DST runs through the end of the year
    IF m_dst.en_mm < m_dst.st_mm THEN
        LET yy = yy + 1
        LET cdatetime = yy USING "&&&&", "-01-01 00"
    ELSE
        LET ldate = MDY(m_dst.en_mm, m_dst.en_dd, yy)
        # get the next Sunday
        WHILE WEEKDAY(ldate) != 0
            LET ldate = ldate + 1
        END WHILE # WEEKDAY(ldate) != 0
        LET cdatetime = ldate USING "yyyy-mm-dd", " ",
                        m_dst.en_hh USING "&&"
    END IF
    LET stddatetime = EXTEND(cdatetime, YEAR TO HOUR)
    IF ldatetime >= dstdatetime AND ldatetime < stddatetime THEN
        # our datetime is within the DST epoch
        LET dstok = TRUE
    END IF
END IF

RETURN dstok

END FUNCTION # daylight_savings(ldatetime, ftz)

#---------------------------------------------------------------------#
FUNCTION sel_dst(ftz, yy)
# Arguments: TZ & year we're interested # e.g. MST7 1995
# Purpose:   Get the Daylight Savings Time row for given TZ & year
#            This can be done as a database SELECT or hard_coded;
#            I'll show both below.
#            The values of m_dst were derived from HPUX's tztab
# Returns:   NA; m_dst.* is filled in
#---------------------------------------------------------------------#
DEFINE ftz          CHAR(10)    # formatted tz sans DST entry: MST7
DEFINE yy           SMALLINT

LET m_dst.tz = ftz
CASE
WHEN ftz = "MEZ-1"
OR ftz = "MET-1"
OR ftz = "PWT0"
    IF yy >= 1983 THEN
        LET m_dst.st_yy = 1983
        LET m_dst.st_mm = 3
        LET m_dst.st_dd = 25
        LET m_dst.st_hh = 3
        LET m_dst.en_mm = 9
        LET m_dst.en_dd = 24
        LET m_dst.en_hh = 2
    ELSE
        INITIALIZE m_dst.* TO NULL
    END IF
WHEN ftz = "GMT0"
OR ftz = "WET0"
    CASE
    WHEN yy >= 1991 AND ftz != "WET0"
        LET m_dst.st_yy = 1991
        LET m_dst.st_mm = 3
        LET m_dst.st_dd = 25
        LET m_dst.st_hh = 3
        LET m_dst.en_mm = 10
        LET m_dst.en_dd = 23
        LET m_dst.en_hh = 1
    WHEN yy >= 1986
        LET m_dst.st_yy = 1986
        LET m_dst.st_mm = 3
        LET m_dst.st_dd = 23
        LET m_dst.st_hh = 3
        LET m_dst.en_mm = 10
        LET m_dst.en_dd = 23
        LET m_dst.en_hh = 1
    WHEN yy >= 1985
        LET m_dst.st_yy = 1985
        LET m_dst.st_mm = 3
        LET m_dst.st_dd = 23
        LET m_dst.st_hh = 3
        LET m_dst.en_mm = 10
        LET m_dst.en_dd = 25
        LET m_dst.en_hh = 1
    WHEN yy >= 1983
        LET m_dst.st_yy = 1983
        LET m_dst.st_mm = 3
        LET m_dst.st_dd = 25
        LET m_dst.st_hh = 3
        LET m_dst.en_mm = 10
        LET m_dst.en_dd = 25
        LET m_dst.en_hh = 1
    OTHERWISE
        INITIALIZE m_dst.* TO NULL
    END CASE # yy
WHEN ftz = "PST8"
OR ftz = "EST5"
OR ftz = "CST6"
OR ftz = "MST7"
OR ftz = "AST4"
OR ftz = "NST3:30"
OR ftz = "AST10"
OR ftz = "YST9"
    CASE
    WHEN yy >= 1987 AND ftz != "AST10" AND ftz != "YST9"
        LET m_dst.st_yy = 1987
        LET m_dst.st_mm = 4
        LET m_dst.st_dd = 1
        LET m_dst.st_hh = 3
        LET m_dst.en_mm = 10
        LET m_dst.en_dd = 25
        LET m_dst.en_hh = 1
    WHEN yy >= 1976
        LET m_dst.st_yy = 1976
        LET m_dst.st_mm = 4
        LET m_dst.st_dd = 24
        LET m_dst.st_hh = 3
        LET m_dst.en_mm = 10
        LET m_dst.en_dd = 25
        LET m_dst.en_hh = 1
    WHEN yy >= 1975
        LET m_dst.st_yy = 1975
        LET m_dst.st_mm = 2
        LET m_dst.st_dd = 22
        LET m_dst.st_hh = 3
        LET m_dst.en_mm = 10
        LET m_dst.en_dd = 25
        LET m_dst.en_hh = 1
    WHEN yy >= 1974
        LET m_dst.st_yy = 1974
        LET m_dst.st_mm = 1
        LET m_dst.st_dd = 6
        LET m_dst.st_hh = 3
        LET m_dst.en_mm = 11
        LET m_dst.en_dd = 24
        LET m_dst.en_hh = 1
    WHEN yy >= 1970
        LET m_dst.st_yy = 1970
        LET m_dst.st_mm = 4
        LET m_dst.st_dd = 24
        LET m_dst.st_hh = 3
        LET m_dst.en_mm = 10
        LET m_dst.en_dd = 25
        LET m_dst.en_hh = 1
    OTHERWISE
        INITIALIZE m_dst.* TO NULL
    END CASE # yy
WHEN ftz = "SAST-2"
    IF yy >= 1985 THEN
        LET m_dst.st_yy = 1985
        LET m_dst.st_mm = 10
        LET m_dst.st_dd = 25
        LET m_dst.st_hh = 3
        LET m_dst.en_mm = 3
        LET m_dst.en_dd = 1
        LET m_dst.en_hh = 1
    ELSE
        INITIALIZE m_dst.* TO NULL
    END IF
WHEN ftz = "CST-9:30"
    CASE
    WHEN yy >= 1972
        LET m_dst.st_yy = 1972
        LET m_dst.st_mm = 10
        LET m_dst.st_dd = 25
        LET m_dst.st_hh = 3
        LET m_dst.en_mm = 2
        LET m_dst.en_dd = 27
        LET m_dst.en_hh = 1
    WHEN yy >= 1971
        LET m_dst.st_yy = 1971
        LET m_dst.st_mm = 10
        LET m_dst.st_dd = 25
        LET m_dst.st_hh = 3
        LET m_dst.en_mm = 3
        LET m_dst.en_dd = 1
        LET m_dst.en_hh = 1
    OTHERWISE
        INITIALIZE m_dst.* TO NULL
    END CASE # yy
WHEN ftz = "EST-10"
    CASE
    WHEN yy >= 1971
        LET m_dst.st_yy = 1971
        LET m_dst.st_mm = 10
        LET m_dst.st_dd = 25
        LET m_dst.st_hh = 3
        LET m_dst.en_mm = 2
        LET m_dst.en_dd = 27
        LET m_dst.en_hh = 1
    WHEN yy >= 1972
        LET m_dst.st_yy = 1972
        LET m_dst.st_mm = 10
        LET m_dst.st_dd = 25
        LET m_dst.st_hh = 3
        LET m_dst.en_mm = 3
        LET m_dst.en_dd = 1
        LET m_dst.en_hh = 1
    WHEN yy >= 1985
        LET m_dst.st_yy = 1985
        LET m_dst.st_mm = 10
        LET m_dst.st_dd = 25
        LET m_dst.st_hh = 3
        LET m_dst.en_mm = 3
        LET m_dst.en_dd = 15
        LET m_dst.en_hh = 1
    WHEN yy >= 1986
        LET m_dst.st_yy = 1986
        LET m_dst.st_mm = 10
        LET m_dst.st_dd = 25
        LET m_dst.st_hh = 3
        LET m_dst.en_mm = 3
        LET m_dst.en_dd = 1
        LET m_dst.en_hh = 1
    OTHERWISE
        INITIALIZE m_dst.* TO NULL
    END CASE # yy
WHEN ftz = "NZST-12"
    CASE
    WHEN yy > 1999
        -- tztab shows no DST for this tz after 1999
        INITIALIZE m_dst.* TO NULL
    WHEN yy >= 1990
        LET m_dst.st_yy = 1990
        LET m_dst.st_mm = 10
        LET m_dst.st_dd = 1
        LET m_dst.st_hh = 3
        LET m_dst.en_mm = 3
        LET m_dst.en_dd = 15
        LET m_dst.en_hh = 1
    WHEN yy >= 1989
        LET m_dst.st_yy = 1989
        LET m_dst.st_mm = 10
        LET m_dst.st_dd = 8
        LET m_dst.st_hh = 3
        LET m_dst.en_mm = 3
        LET m_dst.en_dd = 15
        LET m_dst.en_hh = 1
    WHEN yy >= 1985
        LET m_dst.st_yy = 1985
        LET m_dst.st_mm = 10
        LET m_dst.st_dd = 25
        LET m_dst.st_hh = 3
        LET m_dst.en_mm = 3
        LET m_dst.en_dd = 1
        LET m_dst.en_hh = 1
    OTHERWISE
        INITIALIZE m_dst.* TO NULL
    END CASE # yy
WHEN ftz = "EST6"
    IF yy >= 1970 THEN
        LET m_dst.st_yy = 1970
        LET m_dst.st_mm = 1
        LET m_dst.st_dd = 1
        LET m_dst.st_hh = 0
        LET m_dst.en_mm = 12
        LET m_dst.en_dd = 31
        LET m_dst.en_hh = 23
    ELSE
        INITIALIZE m_dst.* TO NULL
    END IF
OTHERWISE
    INITIALIZE m_dst.* TO NULL
END CASE # ftz

END FUNCTION # sel_dst(ftz, yy)
