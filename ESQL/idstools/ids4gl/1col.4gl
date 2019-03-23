{
    PROGRAM:  1col.4ge
     MODULE:  1col.4gl
     AUTHOR:  Tim Schaefer, Data Design Technologies, Inc.
              Copyright 1991, 1992, 1993, 1999 ALL RIGHTS RESERVED
              Certain portions of this program are derived from source 
              code provided by Informix Software Corp. and are copyright
              Informix Software.
     LATEST:  Mon Jan  6 14:31:53 EST 1992
DESCRIPTION:  Shows a listing of columns and what tables use each column 
              listed.
     TABLES:  systables, syscolumns
       MAKE:  c4gl 1col.4gl -o 1col.4ge  
      NOTES:  USAGE: 1col.4ge data-base-nm OUTPUT-file
  -----------------------------------------------------------------------------
                                RCS LOG
    $Author: informix $
      $Date: 1999/07/23 23:58:56 $
   $Modtime:$
       $Log: 1col.4gl,v $
       Revision 1.1  1999/07/23 23:58:56  informix
       Initial revision

  -----------------------------------------------------------------------------
}
MAIN

DEFINE db_nm char(120)
DEFINE table_nm char(20)
DEFINE column_nm char(20)
DEFINE file_nm char(120)
DEFINE prg_nm char(120)
DEFINE numargs smallint

LET  numargs = num_args()
LET  prg_nm = arg_val(0)
LET  prg_nm = prg_nm clipped

IF  numargs < 3 then
    display "Usage: 1col.4ge data-base-nm table column " 
ELSE
    LET  db_nm = arg_val(1)
    LET  table_nm = arg_val(2)
    LET  column_nm = arg_val(3)
    LET  file_nm = arg_val(4)
    call get_tabs(db_nm, table_nm, column_nm )
END IF

END MAIN

function get_tabs(db_nm, table_nm, column_nm )

DEFINE db_nm char(120)
DEFINE table_nm char(20)
DEFINE column_nm char(20)
DEFINE file_nm char(120)

DEFINE col_list record 
       tabid     integer,
       colno     smallint,
       colname   char(25),
       coltype   smallint,
       collength smallint,
       tabname   char(25)
END RECORD

DEFINE coltype_nm char(50)

let db_nm = db_nm clipped
let table_nm = table_nm clipped
let file_nm = file_nm clipped
INITIALIZE     col_list.*, coltype_nm TO NULL

  database db_nm

   declare curs_1 cursor for
    select syscolumns.tabid, colno, colname, coltype, collength, tabname 
      from syscolumns, systables 
     where systables.tabid = syscolumns.tabid 
       and systables.tabname  = table_nm
       and syscolumns.colname  = column_nm

  start REPORT table_lst 

      FOREACH curs_1 into col_list.*
         IF status != 0 then
            exit FOREACH
         END IF

call convert_type(col_list.coltype, col_list.collength) RETURNING coltype_nm

    { message col_list.colname }

    OUTPUT TO REPORT table_lst( col_list.*, db_nm, coltype_nm )

      INITIALIZE     col_list.*, coltype_nm TO NULL

    END FOREACH
  
END function

REPORT table_lst(c, db_nm, coltype_nm )

DEFINE c record 
       tabid     integer,
       colno     smallint,
       colname   char(25),
       coltype   smallint,
       collength smallint,
       tabname   char(25)
END RECORD

DEFINE db_nm char(12)

DEFINE coltype_nm char(50)

OUTPUT
  page length 66000
  left margin 0
  top margin 0
  bottom margin 0

format

on every row
  print column 1, c.colname , "     ", coltype_nm clipped
{ print "[1]:",db_nm clipped,"[2]:",c.tabname clipped,"[3]:",c.colname clipped }
END REPORT

{ INFORMIX SUPPLIED FUNCTIONS FROM HERE DOWN }

FUNCTION convert_type(coltype_num, col_length)
  DEFINE coltype_num    SMALLINT
  DEFINE col_length     SMALLINT
  DEFINE msize          SMALLINT
  DEFINE nsize          SMALLINT
  DEFINE ct_str         CHAR(50)
  DEFINE dt_length      CHAR(35)
  DEFINE intv_length    CHAR(35)
  DEFINE not_null       CHAR(9)
  DEFINE max_length     SMALLINT
  DEFINE min_length     SMALLINT

  LET not_null = NULL
   IF coltype_num >= 256 THEN
      LET coltype_num = coltype_num - 256
      LET not_null = " NOT NULL "
  END IF
    
  CASE coltype_num
       WHEN 0    
             LET ct_str = "CHAR(", col_length USING "<<<<<<<<<<<", ")"
       WHEN 1    
            LET ct_str = "SMALLINT"
       WHEN 2    
            LET ct_str = "INTEGER"
       WHEN 3    
            LET ct_str = "FLOAT"
       WHEN 4    
            LET ct_str = "SMALLFLOAT"
       WHEN 5    
            LET msize = col_length / 256
            LET nsize = col_length MOD 256
		IF nsize = 255 or nsize <= 0 THEN
			LET ct_str = "DECIMAL(", msize USING "<<<<<", ")"
		ELSE
			LET ct_str = "DECIMAL(", msize USING "<<<<<",
			   	",", nsize USING "<<<<<", ")"
		END IF
       WHEN 6  
            LET ct_str = "SERIAL"
       WHEN 7    
            LET ct_str = "DATE"
       WHEN 8    
            LET msize = col_length / 256
            LET nsize = col_length MOD 256
            LET ct_str = "MONEY(", msize USING "<<<<<"
            IF nsize <> 2 THEN 
               LET ct_str = ct_str CLIPPED,
                      ",", nsize USING "<<<<<"
            END IF
            LET ct_str = ct_str CLIPPED, ")"
       WHEN 9 
            LET ct_str = "UNDEFINED"
       WHEN 10     
            CALL cnvrt_dt(col_length) RETURNING dt_length
            LET ct_str = "DATETIME ", dt_length CLIPPED
       WHEN 11    
            LET ct_str = "BYTE"
       WHEN 12    
            LET ct_str = "TEXT"
       WHEN 13     
            CALL cnvrt_varch(col_length) RETURNING max_length, min_length
            LET ct_str = "VARCHAR(", max_length USING "<<<<<" 
            IF min_length > 0 THEN 
               LET ct_str = ct_str CLIPPED, ",", min_length USING "<<<<<"
            END IF
            LET ct_str = ct_str CLIPPED, ")"
       WHEN 14     
            CALL cnvrt_intvl(col_length) RETURNING intv_length
            LET ct_str = "INTERVAL ", intv_length CLIPPED
       OTHERWISE     
            LET ct_str = "UNDEFINED: ", coltype_num
    END CASE

    LET ct_str = ct_str CLIPPED, not_null
    
    RETURN (ct_str)

END FUNCTION  

FUNCTION cnvrt_dt(clngth)

  DEFINE clngth       SMALLINT
  DEFINE large_fld    CHAR(11)
  DEFINE small_fld    CHAR(11)
  DEFINE dt_size      CHAR(35)
  DEFINE hex_length   CHAR(3)
  DEFINE null_size    SMALLINT

     LET hex_length = to_hex(clngth, 3)
    CALL qual_fld("l", hex_length[2]) RETURNING large_fld, null_size
    CALL qual_fld("s", hex_length[3]) RETURNING small_fld, null_size
     LET dt_size = large_fld CLIPPED, " TO ", small_fld CLIPPED

  RETURN (dt_size CLIPPED) 

END FUNCTION  

FUNCTION cnvrt_intvl(clngth)

  DEFINE clngth       SMALLINT
  DEFINE large_fld    CHAR(11)
  DEFINE large_size   SMALLINT
  DEFINE small_fld    CHAR(11)
  DEFINE small_size   SMALLINT
  DEFINE intv_size    CHAR(35)
  DEFINE hex_length   CHAR(3)
  DEFINE fld_lngth    SMALLINT
  DEFINE i            SMALLINT

     LET hex_length = to_hex(clngth,3)
    
    CALL qual_fld("l", hex_length[2]) RETURNING large_fld, large_size
    CALL qual_fld("s", hex_length[3]) RETURNING small_fld, small_size
    
     LET fld_lngth = intvl_lngth(hex_length, large_size, small_size)
    
      IF fld_lngth > 0 THEN
         LET i = LENGTH(large_fld) + 1
         LET large_fld[i, i + 2] = "(", fld_lngth USING "<", ")"
      END IF
    
     LET intv_size = large_fld CLIPPED, " TO ", small_fld CLIPPED

  RETURN (intv_size) 

END FUNCTION  

FUNCTION to_hex(dec_number, power_num )

  DEFINE dec_number  INTEGER
  DEFINE power_num   SMALLINT
  DEFINE the_num     INTEGER
  DEFINE i           SMALLINT
  DEFINE j           SMALLINT
  DEFINE hex_power   INTEGER
  DEFINE hex_number  CHAR(4)

     LET the_num = dec_number
      IF the_num < 0 THEN 
         LET the_num = 65536 + the_num
     END IF

     LET hex_power = 16 ** power_num 
     LET hex_number = "0000"
    
     FOR i = 1 TO power_num 
          IF the_num = 0 THEN
             EXIT FOR
         END IF
         LET hex_power = hex_power / 16
 
         IF the_num >= hex_power THEN
            LET hex_number[i] = hex_digit(the_num / hex_power)
            LET the_num = the_num MOD hex_power
         END IF
    END FOR
    
 RETURN (hex_number[1,power_num ])

END FUNCTION  

FUNCTION qual_fld(ftype, fvalue)

  DEFINE ftype     CHAR(1)
  DEFINE fvalue    CHAR(1)
  DEFINE fld_nm    CHAR(11)
  DEFINE fld_size  SMALLINT

    CASE 
         WHEN (fvalue = "0")          
              LET fld_nm = "YEAR"
              LET fld_size = 4
     
         WHEN (fvalue = "2")          
              LET fld_nm = "MONTH"
              LET fld_size = 2
     
         WHEN (fvalue = "4")          
              LET fld_nm = "DAY"
              LET fld_size = 2
     
         WHEN (fvalue = "6")          
              LET fld_nm = "HOUR"
              LET fld_size = 2
     
         WHEN (fvalue = "8")          
              LET fld_nm = "MINUTE"
              LET fld_size = 2
     
         WHEN (fvalue MATCHES "[Aa]")  
              LET fld_nm = "SECOND"
              LET fld_size = 2
     
         WHEN (fvalue MATCHES "[Bb]")  
              LET fld_nm = "FRACTION(1)"
              LET fld_size = 1
     
         WHEN (fvalue MATCHES "[Cc]")  
              LET fld_size = 2          
              IF ftype = "l" THEN
                 LET fld_nm = "FRACTION"
              ELSE
                 LET fld_nm = "FRACTION(2)"
              END IF
     
         WHEN (fvalue MATCHES "[Dd]")  
              LET fld_nm = "FRACTION"   
              LET fld_size = 3
     
         WHEN (fvalue MATCHES "[Ee]")  
              LET fld_nm = "FRACTION(4)"
              LET fld_size = 4
     
         WHEN (fvalue MATCHES "[Ff]")  
              LET fld_nm = "FRACTION(5)"
              LET fld_size = 5
     
         OTHERWISE
              LET fld_nm = "uh oh: ", fvalue
              LET fld_size = 0
    END CASE

 RETURN fld_nm, fld_size

END FUNCTION  

FUNCTION hex_digit(dec_num)

  DEFINE dec_num     SMALLINT
  DEFINE hex_char    CHAR(1)

    CASE dec_num
         WHEN 10
              LET hex_char = "A"
         WHEN 11
              LET hex_char = "B"
         WHEN 12
              LET hex_char = "C"
         WHEN 13
              LET hex_char = "D"
         WHEN 14
              LET hex_char = "E"
         WHEN 15
              LET hex_char = "F"
         OTHERWISE
              LET hex_char = dec_num
    END CASE
 RETURN hex_char

END FUNCTION  

FUNCTION intvl_lngth(hex_lngth, large_lngth, small_lngth)

  DEFINE hex_lngth      CHAR(3)
  DEFINE large_lngth    SMALLINT
  DEFINE small_lngth    SMALLINT
  DEFINE dec_lngth      SMALLINT
  DEFINE default_lngth  SMALLINT
  DEFINE num_flds       SMALLINT
  DEFINE ret_lngth      SMALLINT
  
     LET dec_lngth = dec_digit(hex_lngth[1])

     LET num_flds = dec_digit(hex_lngth[3]) - dec_digit(hex_lngth[2])

    CASE num_flds
         WHEN 0    
              IF dec_lngth = large_lngth THEN  
                 LET ret_lngth = 0
              ELSE
                 LET ret_lngth = dec_lngth  
              END IF
         WHEN 1    
              LET ret_lngth = 0 
         WHEN -1    
              LET ret_lngth = 0 
         OTHERWISE   
              LET default_lngth = (large_lngth + small_lngth) + (num_flds - 2)
              IF default_lngth = dec_lngth THEN    
                 LET ret_lngth = 0
              ELSE    
                 LET ret_lngth = large_lngth + ( dec_lngth - default_lngth )
              END IF
    END CASE
    
 RETURN ret_lngth

END FUNCTION  

FUNCTION cnvrt_varch(clngth)

  DEFINE clngth        SMALLINT
  DEFINE hex_length    CHAR(4)
  DEFINE min_length    SMALLINT
  DEFINE max_length    SMALLINT

     LET hex_length = to_hex(clngth, 4)
     LET min_length = dec_digit(hex_length[1]) * 16 
                      + dec_digit(hex_length[2])
     LET max_length = dec_digit(hex_length[3]) * 16 
                      + dec_digit(hex_length[4])
  RETURN max_length, min_length 

END FUNCTION  

FUNCTION dec_digit(hex_char)

  DEFINE hex_char    CHAR(1)
  DEFINE dec_num     SMALLINT

      IF hex_char MATCHES "[ABCDEF]" THEN
         CASE hex_char
              WHEN "A"
                   LET dec_num = 10
              WHEN "B"
                   LET dec_num = 11
              WHEN "C"
                   LET dec_num = 12
              WHEN "D"
                   LET dec_num = 13
              WHEN "E"
                   LET dec_num = 14
              WHEN "F"
                   LET dec_num = 15
         END CASE
      ELSE
         LET dec_num = hex_char
      END IF

   RETURN dec_num

END FUNCTION  

