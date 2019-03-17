FUNCTION sel_dst(ftz, yy)
# Arguments: TZ & year we're interested # e.g. MST7 1995
# Purpose:   Get the Daylight Savings Time row for given TZ & year
#            The values of m_dst were derived from HPUX's tztab
# Returns:   NA; m_dst.* is filled in
#---------------------------------------------------------------------#
DEFINE ftz          CHAR(10)    # formatted tz sans DST entry: MST7
DEFINE yy           SMALLINT

INITIALIZE m_dst.* TO NULL

SELECT * INTO m_dst.* FROM dst
    WHERE tz = ftz
    AND st_yy =
        (SELECT MAX(st_yy)
         FROM dst
         WHERE tz = ftz
         AND st_yy <= yy)

END FUNCTION # sel_dst(ftz, yy)
