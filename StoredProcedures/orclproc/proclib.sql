--------------------------------------------------------
-- ceil()
--------------------------------------------------------
DROP PROCEDURE "informix".ceil;
CREATE PROCEDURE "informix".ceil(num DECIMAL(32,8))
        RETURNING DECIMAL(32);

DEFINE trunc_num DECIMAL(32,0);

   IF num IS NULL THEN
     RETURN NULL;
   END IF;

   SELECT trunc(num) INTO trunc_num FROM systables WHERE tabid=1;

   IF num = trunc_num THEN
      RETURN num;
   END IF;

   IF num < 0 THEN
      RETURN trunc_num;
   ELSE
      RETURN trunc_num + 1;
   END IF;
END PROCEDURE;

--------------------------------------------------------
-- char_to_date()
--------------------------------------------------------
DROP PROCEDURE "informix".char_to_date;
CREATE PROCEDURE "informix".char_to_date(str VARCHAR(255),
        frmt VARCHAR(255) DEFAULT 'DD-MON-YY')
        RETURNING DATETIME YEAR TO SECOND;

DEFINE dt DATETIME YEAR TO SECOND;
DEFINE dt_str VARCHAR(255);
DEFINE year SMALLINT;
DEFINE i INT;
DEFINE length_str INT;
DEFINE month VARCHAR(255);

--  raise exception on: -1213 character to numeric conversion error.
--                      -1263 field in a datetime or interval value is out of
--                            range or incorrect.
-- The exception raised: -1276 format conversion character not supported.
   ON EXCEPTION IN (-1213 , 1263)
         RAISE EXCEPTION -1276;
   END EXCEPTION;

   IF str IS NULL THEN
      RETURN NULL;
   END IF;

   SELECT length(str) INTO length_str FROM systables WHERE tabid=1;
   IF length_str = 0 THEN
      RETURN NULL;
   END IF;


   LET dt = "0001-01-01 00:00:00";

   IF ( frmt = 'HH24:MI:SS' OR frmt = 'hh24:mi:ss' ) AND length_str = 8 THEN
      LET dt_str = dt;
      LET dt_str[12,13] = str[1,2];
      LET dt_str[15,16] = str[4,5];
      LET dt_str[18,19] = str[7,8];
      LET dt = dt_str;
   ELIF ( frmt = 'YYMMDD' OR frmt = 'yymmdd' ) AND length_str = 6  THEN
      LET dt_str = dt;
      LET year = str[1,2];
      IF year > 50 THEN
         LET dt_str[1,2] = '19';
      ELSE
         LET dt_str[1,2] = '20';
      END IF;
      LET dt_str[3,4] = str[1,2];
      LET dt_str[6,7] = str[3,4];
      LET dt_str[9,10] = str[5,6];
      LET dt = dt_str;
   ELIF ( frmt = 'DDMMYY' OR frmt = 'ddmmyy' ) AND length_str = 6  THEN
      LET dt_str = dt;
      LET year = str[5,6];
      IF year > 50 THEN
         LET dt_str[1,2] = '19';
      ELSE
         LET dt_str[1,2] = '20';
      END IF;
      LET dt_str[3,4] = str[5,6];
      LET dt_str[6,7] = str[3,4];
      LET dt_str[9,10] = str[1,2];
      LET dt = dt_str;
   ELIF ( frmt = 'MM/DD/YY' OR frmt = 'mm/dd/yy' ) AND length_str = 8 THEN
      LET dt_str = dt;
      LET year = str[7,8];
      IF year > 50 THEN
         LET dt_str[1,2] = '19';
      ELSE
         LET dt_str[1,2] = '20';
      END IF;
      LET dt_str[3,4] = str[7,8];
      LET dt_str[6,7] = str[1,2];
      LET dt_str[9,10] = str[4,5];
      LET dt = dt_str;
   ELIF ( frmt = 'DD/MM/YY' OR frmt = 'dd/mm/yy' ) AND length_str = 8 THEN
      LET dt_str = dt;
      LET year = str[7,8];
      IF year > 50 THEN
         LET dt_str[1,2] = '19';
      ELSE
         LET dt_str[1,2] = '20';
      END IF;
      LET dt_str[3,4] = str[7,8];
      LET dt_str[6,7] = str[4,5];
      LET dt_str[9,10] = str[1,2];
      LET dt = dt_str;
   ELIF ( frmt = 'YYYYMMDD' OR frmt = 'yyyymmdd' ) AND length_str = 8 THEN
      LET dt_str = dt;
      LET dt_str[1,4] = str[1,4];
      LET dt_str[6,7] = str[5,6];
      LET dt_str[9,10] = str[7,8];
      LET dt = dt_str;
   ELIF ( frmt = 'MMDDYYYY' OR frmt = 'mmddyyyy' ) AND length_str = 8 THEN
      LET dt_str = dt;
      LET dt_str[1,4] = str[5,8];
      LET dt_str[6,7] = str[1,2];
      LET dt_str[9,10] = str[3,4];
      LET dt = dt_str;
   ELIF ( frmt = 'MM/DD/YYYY' OR frmt = 'mm/dd/yyyy' ) AND length_str = 10 THEN
      LET dt_str = dt;
      LET dt_str[1,4] = str[7,10];
      LET dt_str[6,7] = str[1,2];
      LET dt_str[9,10] = str[4,5];
      LET dt = dt_str;
   ELIF ( frmt = 'DD/MM/YYYY' OR frmt = 'dd/mm/yyyy' ) AND length_str = 10 THEN
      LET dt_str = dt;
      LET dt_str[1,4] = str[7,10];
      LET dt_str[6,7] = str[4,5];
      LET dt_str[9,10] = str[1,2];
      LET dt = dt_str;
   ELIF ( frmt = 'YYYY/MM/DD' OR frmt = 'yyyy/mm/dd' ) AND length_str = 10 THEN
      LET dt_str = dt;
      LET dt_str[1,4] = str[1,4];
      LET dt_str[6,7] = str[6,7];
      LET dt_str[9,10] = str[9,10];
      LET dt = dt_str;
   ELIF ( frmt = 'DD-MON-YYYY' OR frmt = 'dd-mon-yyyy' ) AND length_str =
11 THEN
      LET dt_str = dt;
      LET dt_str[1,4] = str[8,11];
      LET i = 1;
      FOR month IN ('Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep',
'Oct','Nov','Dec')
         IF month = str[4,6] THEN
            IF i < 10 THEN
               LET dt_str[6,6] = 0;
               LET dt_str[7,7] = i;
            ELSE
               LET dt_str[6,7] = i;
            END IF;
            EXIT FOR;
         END IF;
         LET i = i + 1;
      END FOR;
      IF i > 12 THEN
         RAISE EXCEPTION -1276;
      END IF;
      LET dt_str[9,10] = str[1,2];
      LET dt = dt_str;
   ELIF ( frmt = 'MM/DD/YYYY HH24:MI:SS' OR frmt = 'mm/dd/yyyy hh24:mi:ss' )
           AND length_str = 19 THEN
      LET dt_str = dt;
      LET dt_str[1,4] = str[7,10];
      LET dt_str[6,7] = str[1,2];
      LET dt_str[9,10] = str[4,5];
      LET dt_str[12,13] = str[12,13];
      LET dt_str[15,16] = str[15,16];
      LET dt_str[18,19] = str[18,19];
      LET dt = dt_str;
   ELIF ( frmt = 'YYYYMMDDHH24MISS' OR frmt = 'yyyymmddhh24miss' )
           AND length_str = 14 THEN
      LET dt_str = dt;
      LET dt_str[1,4] = str[1,4];
      LET dt_str[6,7] = str[5,6];
      LET dt_str[9,10] = str[7,8];
      LET dt_str[12,13] = str[9,10];
      LET dt_str[15,16] = str[11,12];
      LET dt_str[18,19] = str[13,14];
      LET dt = dt_str;
   ELIF ( frmt = 'YYYYMMDDHH24MI' OR frmt = 'yyyymmddhh24mi' )
           AND length_str = 12 THEN
      LET dt_str = dt;
      LET dt_str[1,4] = str[1,4];
      LET dt_str[6,7] = str[5,6];
      LET dt_str[9,10] = str[7,8];
      LET dt_str[12,13] = str[9,10];
      LET dt_str[15,16] = str[11,12];
      LET dt = dt_str;
   ELIF ( frmt = 'DD-MON-YYYY HH24:MI:SS' OR frmt = 'dd-mon-yyyy hh24:mi:ss' )
           AND length_str = 20 THEN
      LET dt_str = dt;
      LET dt_str[1,4] = str[8,11];
      LET i = 1;
      FOR month IN ('Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep',
'Oct','Nov','Dec')
         IF month = str[4,6] THEN
            IF i < 10 THEN
               LET dt_str[6,6] = 0;
               LET dt_str[7,7] = i;
            ELSE
               LET dt_str[6,7] = i;
            END IF;
            EXIT FOR;
         END IF;
         LET i = i + 1;
      END FOR;
      IF i > 12 THEN
         RAISE EXCEPTION -1276;
      END IF;
      LET dt_str[9,10] = str[1,2];
      LET dt_str[12,13] = str[13,14];
      LET dt_str[15,16] = str[16,17];
      LET dt_str[18,19] = str[19,20];
      LET dt = dt_str;
   ELSE
      RAISE EXCEPTION -1276;
   END IF;

   RETURN dt;
END PROCEDURE;

--------------------------------------------------------
-- date_to_char()
--------------------------------------------------------
DROP PROCEDURE "informix".date_to_char;
CREATE PROCEDURE "informix".date_to_char(dt DATETIME YEAR TO SECOND, frmt VARCHAR(255))
        RETURNING VARCHAR(255);

DEFINE dt_str VARCHAR(255);
DEFINE str VARCHAR(255);
DEFINE i INT;
DEFINE month VARCHAR(255);

   IF dt IS NULL THEN
      RETURN NULL;
   END IF;

   LET str = NULL;

   IF frmt = 'MM' OR frmt = 'mm' THEN
      LET dt_str = dt;
      LET str[1,2] = dt_str[6,7];
   ELIF frmt = 'YYYY' OR frmt = 'yyyy' THEN
      LET dt_str = dt;
      LET str[1,4] = dt_str[1,4];
   ELIF frmt = 'HH24:MI:SS' OR frmt = 'hh24:mi:ss' THEN
      LET dt_str = dt;
      LET str[1,2] = dt_str[12,13];
      LET str[3,3] = ':';
      LET str[4,5] = dt_str[15,16];
      LET str[6,6] = ':';
      LET str[7,8] = dt_str[18,19];
   ELIF frmt = 'YYMMDD' OR frmt = 'yymmdd' THEN
      LET dt_str = dt;
      LET str[1,2] = dt_str[3,4];
      LET str[3,4] = dt_str[6,7];
      LET str[5,6] = dt_str[9,10];
   ELIF frmt = 'DDMMYY' OR frmt = 'ddmmyy' THEN
      LET dt_str = dt;
      LET str[1,2] = dt_str[9,10];
      LET str[3,4] = dt_str[6,7];
      LET str[5,6] = dt_str[3,4];
   ELIF frmt = 'MM/DD/YY' OR frmt = 'mm/dd/yy' THEN
      LET dt_str = dt;
      LET str[1,2] = dt_str[6,7];
      LET str[3,3] = '/';
      LET str[4,5] = dt_str[9,10];
      LET str[6,6] = '/';
      LET str[7,8] = dt_str[3,4];
   ELIF frmt = 'DD/MM/YY' OR frmt = 'dd/mm/yy' THEN
      LET dt_str = dt;
      LET str[1,2] = dt_str[9,10];
      LET str[3,3] = '/';
      LET str[4,5] = dt_str[6,7];
      LET str[6,6] = '/';
      LET str[7,8] = dt_str[3,4];
   ELIF frmt = 'YYYYMMDD' OR frmt = 'yyyymmdd' THEN
      LET dt_str = dt;
      LET str[1,4] = dt_str[1,4];
      LET str[5,6] = dt_str[6,7];
      LET str[7,8] = dt_str[9,10];
   ELIF frmt = 'MMDDYYYY' OR frmt = 'mmddyyyy' THEN
      LET dt_str = dt;
      LET str[1,2] = dt_str[6,7];
      LET str[3,4] = dt_str[9,10];
      LET str[5,8] = dt_str[1,4];
   ELIF frmt = 'MM/DD/YYYY' OR frmt = 'mm/dd/yyyy' THEN
      LET dt_str = dt;
      LET str[1,2] = dt_str[6,7];
      LET str[3,3] = '/';
      LET str[4,5] = dt_str[9,10];
      LET str[6,6] = '/';
      LET str[7,10] = dt_str[1,4];
   ELIF frmt = 'YYYY/MM/DD' OR frmt = 'yyyy/mm/dd' THEN
      LET dt_str = dt;
      LET str[1,4] = dt_str[1,4];
      LET str[5,5] = '/';
      LET str[6,7] = dt_str[6,7];
      LET str[8,8] = '/';
      LET str[9,10] = dt_str[9,10];
   ELIF frmt = 'DD/MM/YYYY' OR frmt = 'dd/mm/yyyy' THEN
      LET dt_str = dt;
      LET str[1,2] = dt_str[9,10];
      LET str[3,3] = '/';
      LET str[4,5] = dt_str[6,7];
      LET str[6,6] = '/';
      LET str[7,10] = dt_str[1,4];
   ELIF frmt = 'DD-MON-YYYY' OR frmt = 'dd-mon-yyyy' THEN
      LET dt_str = dt;
      LET str[1,2] = dt_str[9,10];
      LET str[3,3] = '-';
      LET i = 1;
      FOR month IN ('Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep',
'Oct','Nov','Dec')
         IF i = dt_str[6,7] THEN
            LET str[4,6] = month;
            EXIT FOR;
         END IF;
         LET i = i + 1;
      END FOR;
      LET str[7,7] = '-';
      LET str[8,11] = dt_str[1,4];
   ELIF frmt = 'MM/DD/YYYY HH24:MI:SS' OR frmt = 'mm/dd/yyyy hh24:mi:ss' THEN
      LET dt_str = dt;
      LET str[7,10] = dt_str[1,4];
      LET str[3,3]='/';
      LET str[1,2] = dt_str[6,7];
      LET str[6,6]='/';
      LET str[4,5] = dt_str[9,10];
      LET str[12,13] = dt_str[12,13];
      LET str[14,14]=':';
      LET str[15,16] = dt_str[15,16];
      LET str[17,17]=':';
      LET str[18,19] = dt_str[18,19];
   ELIF frmt = 'YYYYMMDDHH24MISS' OR frmt = 'yyyymmddhh24miss' THEN
      LET dt_str = dt;
      LET str[1,4] = dt_str[1,4];
      LET str[5,6] = dt_str[6,7];
      LET str[7,8] = dt_str[9,10];
      LET str[9,10] = dt_str[12,13];
      LET str[11,12] = dt_str[15,16];
      LET str[13,14] = dt_str[18,19];
   ELIF frmt = 'YYYYMMDDHH24MI' OR frmt = 'yyyymmddhh24mi' THEN
      LET dt_str = dt;
      LET str[1,4] = dt_str[1,4];
      LET str[5,6] = dt_str[6,7];
      LET str[7,8] = dt_str[9,10];
      LET str[9,10] = dt_str[12,13];
      LET str[11,12] = dt_str[15,16];
   ELIF frmt = 'DD-MON-YYYY HH24:MI:SS' OR frmt = 'dd-mon-yyyy hh24:mi:ss' THEN
      LET dt_str = dt;
      LET str[1,2] = dt_str[9,10];
      LET str[3,3] = '-';
      LET i = 1;
      FOR month IN ('Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep',
'Oct','Nov','Dec')
         IF i = dt_str[6,7] THEN
            LET str[4,6] = month;
            EXIT FOR;
         END IF;
         LET i = i + 1;
      END FOR;
      LET str[7,7] = '-';
      LET str[8,11] = dt_str[1,4];
      LET str[12,12] = ' ';
      LET str[13,14] = dt_str[12,13];
      LET str[15,15] = ':';
      LET str[16,17] = dt_str[15,16];
      LET str[18,18] = ':';
      LET str[19,20] = dt_str[18,19];
   ELSE
      RAISE EXCEPTION -1276;
   END IF;

   RETURN str;
END PROCEDURE;

--------------------------------------------------------
-- decode()
--------------------------------------------------------
DROP PROCEDURE "informix".decode;
CREATE PROCEDURE "informix".decode(basis VARCHAR(255),
                        case1 VARCHAR(255),
                        retn1 VARCHAR(255),
                        case2 VARCHAR(255) default null,
                        retn2 VARCHAR(255) default null,
                        case3 VARCHAR(255) default null,
                        retn3 VARCHAR(255) default null,
                        case4 VARCHAR(255) default null,
                        retn4 VARCHAR(255) default null,
                        case5 VARCHAR(255) default null,
                        retn5 VARCHAR(255) default null,
                        case6 VARCHAR(255) default null,
                        retn6 VARCHAR(255) default null,
                        case7 VARCHAR(255) default null,
                        retn7 VARCHAR(255) default null,
                        case8 VARCHAR(255) default null,
                        retn8 VARCHAR(255) default null,
                        case9 VARCHAR(255) default null,
                        retn9 VARCHAR(255) default null,
                        deflt VARCHAR(255) default null)
      RETURNING VARCHAR(255);

   IF basis = case1 THEN
      RETURN retn1;
   END IF;

   IF case2 IS NULL THEN { no default value available. }
      RETURN null;
   ELSE
      IF retn2 IS NULL THEN { case2 is default value.}
         RETURN case2;
      ELSE { matching pattern found. }
         IF basis = case2 THEN
            RETURN retn2;
         END IF;
      END IF;
   END IF;

   IF case3 IS NULL THEN { no default value available. }
      RETURN null;
   ELSE
      IF retn3 IS NULL THEN { case3 is default value.}
         RETURN case3;
      ELSE { matching pattern found. }
         IF basis = case3 THEN
            RETURN retn3;
         END IF;
      END IF;
   END IF;

   IF case4 IS NULL THEN { no default value available. }
      RETURN null;
   ELSE
      IF retn4 IS NULL THEN { case4 is default value.}
         RETURN case4;
      ELSE { matching pattern found. }
         IF basis = case4 THEN
            RETURN retn4;
         END IF;
      END IF;
   END IF;

   IF case5 IS NULL THEN { no default value available. }
      RETURN null;
   ELSE
      IF retn5 IS NULL THEN { case5 is default value.}
         RETURN case5;
      ELSE { matching pattern found. }
         IF basis = case5 THEN
            RETURN retn5;
         END IF;
      END IF;
   END IF;

   If case6 IS NULL THEN { no default value available. }
      RETURN null;
   ELSE
      IF retn6 IS NULL THEN { case6 is default value.}
         RETURN case6;
      ELSE { matching pattern found. }
         IF basis = case6 THEN
            RETURN retn6;
         END IF;
      END IF;
   END IF;

   IF case7 IS NULL THEN { no default value available. }
      RETURN null;
   ELSE
      IF retn7 IS NULL THEN { case7 is default value.}
         RETURN case7;
      ELSE { matching pattern found. }
         IF basis = case7 THEN
            RETURN retn7;
         END IF;
      END IF;
   END IF;

   IF case8 IS NULL THEN { no default value available. }
      RETURN null;
   ELSE
      IF retn8 IS NULL THEN { case8 is default value.}
         RETURN case8;
      ELSE { matching pattern found. }
         IF basis = case8 THEN
            RETURN retn8;
         END IF;
      END IF;
   END IF;

   IF case9 IS NULL THEN { no default value available. }
      RETURN null;
   ELSE
      IF retn9 IS NULL THEN { case9 is default value.}
         RETURN case9;
      ELSE { matching pattern found. }
         IF basis = case9 THEN
            RETURN retn9;
         END IF;
      END IF;
   END IF;

   IF deflt IS NULL then
      RETURN null;
   END IF;

   RETURN deflt;
END PROCEDURE;

--------------------------------------------------------
-- decode_sint_4()
--------------------------------------------------------
DROP PROCEDURE "informix".decode_sint_4;
CREATE PROCEDURE "informix".decode_sint_4(
                                param SMALLINT,
                                val SMALLINT ,
                                ret SMALLINT ,
                                default_ret SMALLINT)
  RETURNING SMALLINT;

  IF param = val OR ( param IS NULL AND val IS NULL ) THEN
    return ret;
  ELSE
    return default_ret;
  END IF;
END PROCEDURE;

--------------------------------------------------------
-- decode_dt_4()
--------------------------------------------------------
DROP PROCEDURE "informix".decode_dt_4;
CREATE PROCEDURE "informix".decode_dt_4(
                                param DATETIME YEAR TO SECOND,
                                val DATETIME YEAR TO SECOND ,
                                ret DATETIME YEAR TO SECOND ,
                                default_ret DATETIME YEAR TO SECOND)
  RETURNING DATETIME YEAR TO SECOND;

  IF param = val OR ( param IS NULL AND val IS NULL ) THEN
    return ret;
  ELSE
    return default_ret;
  END IF;
END PROCEDURE;

--------------------------------------------------------
-- lower()
--------------------------------------------------------
DROP PROCEDURE "informix".lower;
CREATE PROCEDURE "informix".lower(str VARCHAR(255))
        RETURNING VARCHAR(255);

DEFINE i INTEGER;
DEFINE length_str INTEGER;
DEFINE retstr VARCHAR(255);

   IF str IS NULL THEN
      RETURN NULL;
   ELSE
      SELECT length(str) INTO length_str FROM systables WHERE tabid=1;
      LET retstr = '';
      FOR i = 1 TO length_str
         IF str[1,1] BETWEEN 'A' AND 'Z' THEN
            IF str[1,1] = 'A' THEN
               LET retstr = retstr || 'a';
            ELIF str[1,1] = 'B' THEN
               LET retstr = retstr || 'b';
            ELIF str[1,1] = 'C' THEN
               LET retstr = retstr || 'c';
            ELIF str[1,1] = 'D' THEN
               LET retstr = retstr || 'd';
            ELIF str[1,1] = 'E' THEN
               LET retstr = retstr || 'e';
            ELIF str[1,1] = 'F' THEN
               LET retstr = retstr || 'f';
            ELIF str[1,1] = 'G' THEN
               LET retstr = retstr || 'g';
            ELIF str[1,1] = 'H' THEN
               LET retstr = retstr || 'h';
            ELIF str[1,1] = 'I' THEN
               LET retstr = retstr || 'i';
            ELIF str[1,1] = 'J' THEN
               LET retstr = retstr || 'j';
            ELIF str[1,1] = 'K' THEN
               LET retstr = retstr || 'k';
            ELIF str[1,1] = 'L' THEN
               LET retstr = retstr || 'l';
            ELIF str[1,1] = 'M' THEN
               LET retstr = retstr || 'm';
            ELIF str[1,1] = 'N' THEN
               LET retstr = retstr || 'n';
            ELIF str[1,1] = 'O' THEN
               LET retstr = retstr || 'o';
            ELIF str[1,1] = 'P' THEN
               LET retstr = retstr || 'p';
            ELIF str[1,1] = 'Q' THEN
               LET retstr = retstr || 'q';
            ELIF str[1,1] = 'R' THEN
               LET retstr = retstr || 'r';
            ELIF str[1,1] = 'S' THEN
               LET retstr = retstr || 's';
            ELIF str[1,1] = 'T' THEN
               LET retstr = retstr || 't';
            ELIF str[1,1] = 'U' THEN
               LET retstr = retstr || 'u';
            ELIF str[1,1] = 'V' THEN
               LET retstr = retstr || 'v';
            ELIF str[1,1] = 'W' THEN
               LET retstr = retstr || 'w';
            ELIF str[1,1] = 'X' THEN
               LET retstr = retstr || 'x';
            ELIF str[1,1] = 'Y' THEN
               LET retstr = retstr || 'y';
            ELSE
               LET retstr = retstr || 'z';
            END IF;
         ELSE
            LET retstr = retstr || str[1,1];
         END IF;

         LET str = str[2,255];

      END FOR;

--      LET retstr = retstr[2,255];

      RETURN retstr;

   END IF;

END PROCEDURE;

--------------------------------------------------------
-- lpad()
--------------------------------------------------------
DROP PROCEDURE "informix".lpad;
CREATE PROCEDURE "informix".lpad(str VARCHAR(255),
                          maxlen integer,
                          padchar varchar(255) DEFAULT'')
        RETURNING VARCHAR(255);

        DEFINE i      INTEGER;
        DEFINE l      INTEGER;
        DEFINE retstr VARCHAR(255);
        DEFINE retstr2 VARCHAR(255);
        DEFINE plen   INTEGER;
        DEFINE len    INTEGER;


    LET len=1;
    LET plen=LENGTH(padchar);

    IF  plen=0 THEN
         LET plen=1;
    END IF;

    IF str IS NULL THEN
         RETURN NULL;
    ELSE
         LET l=LENGTH(str);
         LET retstr=padchar;

         IF   l=MAXLEN THEN
                LET retstr=str;

         ELIF l>MAXLEN THEN
             LET retstr=str[1,1];
                FOR i=2 TO MAXLEN
                    LET str=str[2,255];
                    LET retstr=retstr||str[1,1];
                END FOR;
         ELSE
              WHILE len < MAXLEN-l
                 LET len=len+plen;
                 LET retstr=retstr||padchar;
              END WHILE;
              IF len >= MAXLEN-l THEN

                  LET retstr2=retstr[1,1];
                  FOR i=2 TO MAXLEN-l
                      LET retstr=retstr[2,255];
                      LET retstr2=retstr2||retstr[1,1];
                  END FOR;
                  LET retstr=retstr2;
              END IF;

              LET retstr=retstr||str;
          END IF;
       RETURN retstr;
    END IF;
END PROCEDURE;

--------------------------------------------------------
-- next_day()
--------------------------------------------------------
DROP PROCEDURE "informix".next_day;
CREATE PROCEDURE "informix".next_day(dt DATETIME YEAR TO SECOND,
        day VARCHAR(255))
        RETURNING DATETIME YEAR TO SECOND;

DEFINE d DATE;
DEFINE ret DATETIME YEAR TO SECOND;
DEFINE dt_day_id INTEGER;
DEFINE day_id INTEGER;
DEFINE tmp_day VARCHAR(255);
DEFINE i INTEGER;
DEFINE diff_days INTEGER;

   IF dt IS NULL AND day IS NOT NULL THEN
       RETURN NULL;
   END IF;

   LET d = dt;
   LET dt_day_id = weekday(d);  -- SUNDAY=0, SATURDAY=6.
   LET i = 0;
   FOR tmp_day IN ('SUNDAY','MONDAY','TUESDAY','WEDNESDAY','THURSDAY',
'FRIDAY','SATURDAY')
      IF tmp_day = day THEN
         LET day_id = i;
         EXIT FOR;
      END IF;
      LET i = i + 1;
   END FOR;
   IF day_id > 6 THEN
      RAISE EXCEPTION -1301;
   END IF;

   IF day_id < dt_day_id THEN
      LET diff_days = 7 - (dt_day_id - day_id);
      IF diff_days = 1 THEN
         LET ret = dt + INTERVAL(1) DAY TO DAY;
      ELIF diff_days = 2 THEN
         LET ret = dt + INTERVAL(2) DAY TO DAY;
      ELIF diff_days = 3 THEN
         LET ret = dt + INTERVAL(3) DAY TO DAY;
      ELIF diff_days = 4 THEN
         LET ret = dt + INTERVAL(4) DAY TO DAY;
      ELIF diff_days = 5 THEN
         LET ret = dt + INTERVAL(5) DAY TO DAY;
      ELIF diff_days = 6 THEN
         LET ret = dt + INTERVAL(6) DAY TO DAY;
      END IF;
   ELIF day_id > dt_day_id THEN
      LET diff_days = day_id - dt_day_id;
      IF diff_days = 1 THEN
         LET ret = dt + INTERVAL(1) DAY TO DAY;
      ELIF diff_days = 2 THEN
         LET ret = dt + INTERVAL(2) DAY TO DAY;
      ELIF diff_days = 3 THEN
         LET ret = dt + INTERVAL(3) DAY TO DAY;
      ELIF diff_days = 4 THEN
         LET ret = dt + INTERVAL(4) DAY TO DAY;
      ELIF diff_days = 5 THEN
         LET ret = dt + INTERVAL(5) DAY TO DAY;
      ELIF diff_days = 6 THEN
         LET ret = dt + INTERVAL(6) DAY TO DAY;
      END IF;
   ELSE
      LET ret = dt + INTERVAL(7) DAY TO DAY;
   END IF;
   RETURN ret;
END PROCEDURE;

--------------------------------------------------------
-- nvl()
--------------------------------------------------------
DROP PROCEDURE "informix".nvl;
CREATE PROCEDURE "informix".nvl(str1 VARCHAR(255), str2 VARCHAR(255) )
  RETURNING VARCHAR(255);

  IF str1 IS NULL THEN
    return str2;
  ELSE
    return str1;
  END IF;

END PROCEDURE;

--------------------------------------------------------
-- nvln()
--------------------------------------------------------
DROP PROCEDURE "informix".nvln;
CREATE PROCEDURE "informix".nvln(num1 VARCHAR(255), num2 VARCHAR(255) )
  RETURNING DECIMAL(32,8);

  IF num1 IS NULL THEN
    return num2;
  ELSE
    return num1;
  END IF;

END PROCEDURE;

--------------------------------------------------------
-- nvl_dt()
--------------------------------------------------------
DROP PROCEDURE "informix".nvl_dt;
CREATE PROCEDURE "informix".nvl_dt(str1 datetime year to second,
  str2 datetime  year to second)
  RETURNING datetime year to second;

  IF str1 IS NULL THEN
    return str2;
  ELSE
    return str1;
  END IF;
END PROCEDURE;

--------------------------------------------------------
-- nvl_sint()
--------------------------------------------------------
DROP PROCEDURE "informix".nvl_sint;
CREATE PROCEDURE "informix".nvl_sint(str1 SMALLINT, str2 SMALLINT)
  RETURNING SMALLINT;

  IF str1 IS NULL THEN
    return str2;
  ELSE
    return str1;
  END IF;
END PROCEDURE;

--------------------------------------------------------
-- nvl_dec()
--------------------------------------------------------
DROP PROCEDURE "informix".nvl_dec;
CREATE PROCEDURE "informix".nvl_dec(str1 decimal (24,6) , str2 decimal (24,6) )
  RETURNING decimal (24,6) ;

  IF str1 IS NULL THEN
    return str2;
  ELSE
    return str1;
  END IF;
END PROCEDURE;

--------------------------------------------------------
-- replace()
--------------------------------------------------------
DROP PROCEDURE "informix".replace;
CREATE PROCEDURE "informix".replace(str VARCHAR(255),
                             search_str VARCHAR(255),
                             replace_str VARCHAR(255) DEFAULT NULL)
        RETURNING VARCHAR(255);

   DEFINE i INTEGER;
   DEFINE j INTEGER;
   DEFINE sw INTEGER;
   DEFINE sw1 INTEGER;
   DEFINE a VARCHAR(255);
   DEFINE b VARCHAR(255);
   DEFINE str1 VARCHAR(255);
   DEFINE retstr VARCHAR(255);
   DEFINE search_str1 VARCHAR(255);
   DEFINE l INTEGER;
   DEFINE l1 INTEGER;
   DEFINE m INTEGER;

   IF str IS NULL THEN
      RETURN NULL;
   ELSE
     LET search_str1=search_str;
     LET l=LENGTH(str);
     LET l1=LENGTH(search_str);
     IF l1>1 THEN
        LET str1=str;
        LET m=1;
        FOR i=1 TO l
         LET search_str=search_str1;
         IF str[1,1]=search_str[1,1] THEN
            LET a=str[1,1];
            LET b=str[1,1];
            LET j=1;
            LET sw=0;
            WHILE sw<>1
               LET str1=str1[2,255];
               LET search_str=search_str[2,255];
               IF str1[1,1]=search_str[1,1] THEN
                   LET sw=0;
                   LET b=b||str1[1,1];
                   LET j=j+1;
               ELSE
                   LET sw=1;
               END IF;
               IF j=l1 THEN
                LET sw=1;
               END IF;

            END WHILE;

            IF b<>search_str1 THEN
                IF m=1 THEN
                   LET retstr=a;
                ELSE
                   LET retstr=retstr||a;
                END IF;
                LET m=m+1;
            ELSE
                IF replace_str IS NOT NULL THEN
                   IF m=1 THEN
                      LET retstr=replace_str;
                   ELSE
                    LET retstr=retstr||replace_str;
                   END IF;
                   LET m=m+1;
                END IF;
            END IF;

         ELSE
             IF m=1 THEN
               LET retstr=str[1,1];
             ELSE
               LET retstr=retstr||str[1,1];
             END IF;
             LET m=m+1;
         END IF;

         LET str=str1[2,255];
         LET str1=str1[2,255];
       END FOR;
     ELSE
      LET m=1;
      IF str[1,1]=search_str THEN
        IF replace_str IS NOT NULL THEN
         LET retstr=replace_str;
         LET m=m+1;
        END IF;
      ELSE
        LET retstr=str[1,1];
        LET m=m+1;
      END IF;

      FOR i=2 TO l
         LET str=str[2,255];
         IF str[1,1]=search_str THEN
            IF replace_str IS NOT NULL THEN
              LET retstr=retstr||replace_str;
            END IF;
         ELSE
            IF m=1 THEN
             LET retstr=str[1,1];
            ELSE
             LET retstr=retstr||str[1,1];
            END IF;
            LET m=m+1;
         END IF;
      END FOR;
      END IF;
       RETURN retstr;
     END IF;
END PROCEDURE;

--------------------------------------------------------
-- rpad()
--------------------------------------------------------
DROP PROCEDURE "informix".rpad;
CREATE PROCEDURE "informix".rpad(str VARCHAR(255),
                          maxlen integer,
                          padchar varchar(255) DEFAULT NULL)
        RETURNING VARCHAR(255);

        DEFINE i      INTEGER;
        DEFINE l      INTEGER;
        DEFINE retstr VARCHAR(255);
        DEFINE retstr1 VARCHAR(255);
        DEFINE retstr2 VARCHAR(255);
        DEFINE plen   INTEGER;
        DEFINE len    INTEGER;


    LET len=1;
    LET plen=LENGTH(padchar);

    IF  plen=0 THEN
         LET plen=1;
    END IF;

    IF str IS NULL THEN
         RETURN NULL;
    ELSE
         LET l=LENGTH(str);
         LET retstr=padchar;

         IF   l=MAXLEN THEN
                LET retstr=str;

         ELIF l>MAXLEN THEN
             LET retstr=str[1,1];
                FOR i=2 TO MAXLEN
                    LET str=str[2,255];
                    LET retstr=retstr||str[1,1];
                END FOR;
         ELSE
              WHILE len < MAXLEN-l
                 LET len=len+plen;
                 LET retstr=retstr||padchar;
              END WHILE;
              IF len >= MAXLEN-l THEN

                 LET retstr2=retstr[1,1];
                 FOR i=2 TO MAXLEN-l
                      LET retstr=retstr[2,255];
                       LET retstr2=retstr2||retstr[1,1];
                 END FOR;
                 LET retstr=retstr2;
              END IF;
              LET retstr1=str[1,1];
              FOR i=2 TO l
                LET str=str[2,255];
                LET retstr1=retstr1||str[1,1];
              END FOR;

             LET retstr=retstr1||retstr;
          END IF;
     RETURN retstr;
     END IF;
END PROCEDURE;

--------------------------------------------------------
-- sign()
--------------------------------------------------------
DROP PROCEDURE "informix".sign;
CREATE PROCEDURE "informix".sign(n DECIMAL(32,8))
  RETURNING INTEGER;

  IF n > 0 THEN
    RETURN 1;
  ELIF n < 0 THEN
    RETURN -1;
  ELSE
    RETURN 0;
  END IF;

END PROCEDURE;

--------------------------------------------------------
-- substr()
--------------------------------------------------------
DROP PROCEDURE "informix".substr;
CREATE PROCEDURE "informix".substr(str VARCHAR(255), pos INTEGER,
        len INTEGER DEFAULT 0)
        RETURNING VARCHAR(255);

DEFINE i INTEGER;
DEFINE length_str INTEGER;
DEFINE abs_pos INTEGER;
DEFINE retstr VARCHAR(255);

   IF str IS NULL OR pos IS NULL OR len IS NULL THEN
      RETURN NULL;
   END IF;

   LET retstr = '';

   -- len can't be less then 0.
   IF len < 0 THEN
      RETURN retstr;
   END IF;

   -- pos can't be equal to 0.
   IF pos = 0 THEN
      RETURN retstr;
   END IF;

   -- if len equal 0 ,len gets new value.
   IF len = 0 AND pos > 0 THEN
      SELECT length(str) INTO length_str FROM systables WHERE tabid=1;
      LET len = length_str - pos + 1;
   END IF;

   IF len = 0 AND pos < 0 THEN
      SELECT abs(pos) INTO abs_pos FROM systables WHERE tabid=1;
      LET len = abs_pos;
   END IF;

   -- if pos is possitive the counting is done from the begining of str to the
   -- right.
   IF pos > 0 THEN
      IF pos > 1 THEN
         FOR i = 2 TO pos
            LET str = str[2,255];
         END FOR;
      END IF;
      FOR i = 1 TO len
         LET retstr = retstr || str[1,1];
         LET str = str[2,255];
      END FOR;
--      LET retstr = retstr[2,255];

   -- if pos is negative the counting is done from the end of str to the left.
   ELIF pos < 0 THEN
      SELECT length(str) INTO length_str FROM systables WHERE tabid=1;
      LET pos = length_str + pos + 1;
      IF pos > 1 THEN
         FOR i = 2 TO pos
            LET str = str[2,255];
         END FOR;
      END IF;
      FOR i = 1 TO len
         LET retstr = retstr || str[1,1];
         LET str = str[2,255];
      END FOR;
--      LET retstr = retstr[2,255];
    END IF;

    RETURN retstr;
END PROCEDURE;

--------------------------------------------------------
-- to_number()
--------------------------------------------------------
DROP PROCEDURE "informix".to_number;
CREATE PROCEDURE "informix".to_number(str VARCHAR(255)) RETURNING DECIMAL(32,8);
    return str;
END PROCEDURE;

--------------------------------------------------------
-- upper()
--------------------------------------------------------
DROP PROCEDURE "informix".upper;
CREATE PROCEDURE "informix".upper(str VARCHAR(255))
        RETURNING VARCHAR(255);

DEFINE i INTEGER;
DEFINE length_str INTEGER;
DEFINE retstr VARCHAR(255);

   IF str IS NULL THEN
      RETURN NULL;
   ELSE
      SELECT length(str) INTO length_str FROM systables WHERE tabid=1;
      LET retstr = '';
      FOR i = 1 TO length_str
         IF str[1,1] BETWEEN 'a' AND 'z' THEN
            IF str[1,1] = 'a' THEN
               LET retstr = retstr || 'A';
            ELIF str[1,1] = 'b' THEN
               LET retstr = retstr || 'B';
            ELIF str[1,1] = 'c' THEN
               LET retstr = retstr || 'C';
            ELIF str[1,1] = 'd' THEN
               LET retstr = retstr || 'D';
            ELIF str[1,1] = 'e' THEN
               LET retstr = retstr || 'E';
            ELIF str[1,1] = 'f' THEN
               LET retstr = retstr || 'F';
            ELIF str[1,1] = 'g' THEN
               LET retstr = retstr || 'G';
            ELIF str[1,1] = 'h' THEN
               LET retstr = retstr || 'H';
            ELIF str[1,1] = 'i' THEN
               LET retstr = retstr || 'I';
            ELIF str[1,1] = 'j' THEN
               LET retstr = retstr || 'J';
            ELIF str[1,1] = 'k' THEN
               LET retstr = retstr || 'K';
            ELIF str[1,1] = 'l' THEN
               LET retstr = retstr || 'L';
            ELIF str[1,1] = 'm' THEN
               LET retstr = retstr || 'M';
            ELIF str[1,1] = 'n' THEN
               LET retstr = retstr || 'N';
            ELIF str[1,1] = 'o' THEN
               LET retstr = retstr || 'O';
            ELIF str[1,1] = 'p' THEN
               LET retstr = retstr || 'P';
            ELIF str[1,1] = 'q' THEN
               LET retstr = retstr || 'Q';
            ELIF str[1,1] = 'r' THEN
               LET retstr = retstr || 'R';
            ELIF str[1,1] = 's' THEN
               LET retstr = retstr || 'S';
            ELIF str[1,1] = 't' THEN
               LET retstr = retstr || 'T';
            ELIF str[1,1] = 'u' THEN
               LET retstr = retstr || 'U';
            ELIF str[1,1] = 'v' THEN
               LET retstr = retstr || 'V';
            ELIF str[1,1] = 'w' THEN
               LET retstr = retstr || 'W';
            ELIF str[1,1] = 'x' THEN
               LET retstr = retstr || 'X';
            ELIF str[1,1] = 'y' THEN
               LET retstr = retstr || 'Y';
            ELSE
               LET retstr = retstr || 'Z';
            END IF;
         ELSE
            LET retstr = retstr || str[1,1];
         END IF;

         LET str = str[2,255];

      END FOR;

--      LET retstr = retstr[2,255];

      RETURN retstr;
   END IF;
END PROCEDURE;

grant  execute on "informix".ceil to "public" as "informix";
grant  execute on "informix".char_to_date to "public" as "informix";
grant  execute on "informix".date_to_char to "public" as "informix";
grant  execute on "informix".decode to "public" as "informix";
grant  execute on "informix".decode_sint_4 to "public" as "informix";
grant  execute on "informix".decode_dt_4 to "public" as "informix";
grant  execute on "informix".lower to "public" as "informix";
grant  execute on "informix".lpad to "public" as "informix";
grant  execute on "informix".next_day to "public" as "informix";
grant  execute on "informix".nvl to "public" as "informix";
grant  execute on "informix".nvln to "public" as "informix";
grant  execute on "informix".nvl_dt to "public" as "informix";
grant  execute on "informix".nvl_sint to "public" as "informix";
grant  execute on "informix".nvl_dec to "public" as "informix";
grant  execute on "informix".replace to "public" as "informix";
grant  execute on "informix".rpad to "public" as "informix";
grant  execute on "informix".sign to "public" as "informix";
grant  execute on "informix".substr to "public" as "informix";
grant  execute on "informix".to_number to "public" as "informix";
grant  execute on "informix".upper to "public" as "informix";

DROP VIEW "informix".dual;
CREATE VIEW "informix".dual (tabname) AS
  SELECT x0.tabname FROM "informix".systables x0 WHERE (x0.tabid = 1 );

DROP VIEW "informix".sequence;
CREATE VIEW "informix".sequence (tabname,currval) AS
  SELECT x1.tabname ,x0.ti_serialv FROM sysmaster:"informix".systabinfo
    x0 ,sysmaster:"informix".systabnames x1 WHERE ((x0.ti_partnum = x1.partnum
    ) AND (x1.dbsname = '>> YOUR DATABASE NAME GOES HERE <<' ) ) ;
