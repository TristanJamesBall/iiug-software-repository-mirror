####################################################################
# NAME        : lib_dwh.4gl
# PURPOSE     : Enhancements to 4gl in the form of non-database specific
#               objects without forms ( i.e. no user interface )
# CREATED     : 30-08-2001 
# MODIFIED    : 
# MAINTAINANCE: 
# AUTHORS     : Jeandre Williams,  Anze Bertram
#
# This module builds on from the Woolworths std library 'lib_std.4gl' 
# to cater for data warehouse requirements
#
#
# Objects and their external functions:
# -------------------------------------
#
#      Date/Time functions
#      -------------------
#      formdate
#      formdate_b
#
#      String functions
#      ----------------
#      Display_Jobstats
#      is_data_numeric
#      ch_char_null
#
#      Table updates
#      -------------
#      Update_Jobstats
#      Update_Job_Flag
#
#      Other
#      ----- 
#      build_values_line
#      
#
################################################################################

globals         

end globals                                              #416

######################################################################
# Purpose : Convert non-delimited date from yyyymmdd to dd/mm/yyyy 
# Returns : Reformatted date
# Bounds  : 
# Authors : JCW
######################################################################
function formdate(date_x)

define date_x                char(10)

let date_x = date_x[7,8], "/", date_x[5,6], "/", date_x[1,4]

return date_x
  
end function {  formdate()  }

######################################################################
# Purpose : Convert non-delimited date from ddmmyyyy to dd/mm/yyyy
# Returns : Reformatted date
# Bounds  :
# Authors : AB 
######################################################################
function formdate_c(date_x)

define date_x                char(10)

let date_x = date_x[1,2], "/", date_x[3,4], "/", date_x[5,8]

return date_x

end function {  formdate_c()  }

######################################################################
# Purpose : Convert date from CCYY-MM-DD to DD/MM/CCYY
# Returns : Reformatted date
# Bounds  :
# Authors : AB
######################################################################
function formdate_b(date_x)
   
define date_x               char(10)

let date_x =
			date_x[9,10] ,  "/" ,  date_x[6,7] ,  "/" ,  date_x[1,4]
return date_x

end function {  formatdate_b()  }

######################################################################
# Purpose : Read the next incoming record 
# Returns : Next record 
# Bounds  :
# Authors : ADW
######################################################################

function xRead_Record(g_ascii_status)

define g_ascii_status          smallint,
	   g_input_record          char(800)

if g_ascii_status = 0 then
    call  read_ascii()
    returning g_input_record, g_ascii_status
end if

end function {  xRead_Record()  }

######################################################################
# Purpose : Display stats at end of job 
# Returns : Display 
# Bounds  :
# Authors : JCW 
######################################################################

function Display_Jobstats(g_time, g_recs_read, g_recs_inserted, g_recs_updated, g_recs_blank)

define g_time                   char(10),
	   g_recs_read              integer,
	   g_recs_inserted          integer,
	   g_recs_updated           integer,
	   g_recs_blank             integer 

display "Time ended  : ", g_time
display "No of records read           : ",g_recs_read
display "No of records written        : ",g_recs_inserted
display "No of records updated        : ",g_recs_updated
display "Blank records rejected       : ",g_recs_blank
#display "Records not found            : ",g_recs_not_found

end function
{  Display_Jobstats()  }

######################################################################
# Purpose : Display stats at end of job
# Returns : Display
# Bounds  :
# Authors : ab 
######################################################################

function update_jobstats(g_pgm_path, g_filename, g_tablename,
g_rundate, 
g_start, 
g_end, 
g_recs_read, 
g_recs_inserted, 
g_recs_updated, 
g_recs_null,
g_other_1,
g_value_1, 
g_other_2, 
g_value_2, 
g_other_3,
g_value_3)

define
	   m_prep_insert            char(200),
	   g_pgm_path               char(30),
           g_pgm_name               char(10),
		   g_filename           char(50),
		   g_tablename          char(50),
	   g_job_no                 smallint,  
       g_rundate                date, 
       g_start                  datetime year to second,
       g_end                    datetime year to second,
	   g_recs_read              integer,
	   g_recs_inserted          integer,
	   g_recs_updated           integer,
	   g_recs_null              integer,
	   g_other_1                char(20),
	   g_value_1                integer,
	   g_other_2                char(20),
	   g_value_2                integer,
	   g_other_3                char(20),
	   g_value_3                integer,
           numfields                smallint 

# PREPARE SQL STMTS

let m_prep_insert = 
" insert into dwh_report@dwh:dwh_joblog ",
" values (?,?,?,?,?,?,?,?,?,?,?,?,?,?)"

prepare ins_statement from m_prep_insert

# SELECT RELEVANT JOB NO FOR UPDATING

let numfields = split("/", g_pgm_path)
let g_pgm_name = field(3)
let numfields = split(".",g_pgm_name)
let g_pgm_name = field(1)

display "g_pgm_name = ", g_pgm_name

select job_no
into g_job_no
from dwh_report@dwh:dwh_jobs
where procedure_name = g_pgm_name 
and input_file = g_filename
and table_name  = g_tablename

# UPDATE THE JOBLOG TABLE

whenever error continue

execute ins_statement using
		g_job_no,
		g_rundate,
		g_start,
		g_end,
		g_recs_read,
		g_recs_inserted,
		g_recs_updated,
		g_recs_null,
		g_other_1,
		g_value_1,
		g_other_2,
		g_value_2,
		g_other_3,
		g_value_3

whenever error stop

case
	when sqlca.sqlcode = 0
		 display "Joblog updated"
    otherwise
		 display "Joblog not updated ", g_job_no, g_rundate, g_start, g_end
		 display sqlca.sqlcode
		 display sqlca.sqlerrd[2]
end case

end function {  Update_Jobstats()  }

######################################################################
# Purpose : Fetch current trading week 
# Returns : Current Trading Week 
# Bounds  :
# Authors : JCW
######################################################################
 
function Fetch_Current(factor, g_date)

define g_date                  date, 
	   g_trading_week          smallint,
	   g_trading_year          smallint,
	   factor                  char(1)

if factor = "W" then
   select trading_week
   into   g_trading_week
   from   TIME
   where  trading_date = g_date 
else
   if factor = "Y" then
      select trading_year 
	  into   g_trading_year
      from   TIME
      where  trading_date = g_date 
   else
	  display "Factor not recognised. Use W or Y"
   end if
end if

end function {  Fetch_Current()  }


######################################################################
# Purpose : Numeric check on data      
# Returns : True or False        
# Bounds  :
# Authors : AB 
######################################################################

function is_data_numeric(val_field)

define val_field   char(20),
       int_field  integer

let int_field = val_field

if  int_field is null then
	return false
else
	return true
end if

end function { is_data_numeric() }

######################################################################
# Purpose: Allow values that could be null to be used in calculations.
# Returns: <x> or 0
# Bounds :
# See    :
# Authors: AB
# Date   : 2002
######################################################################
function ch_char_null( x )
	define x    char(10)
		if x is null then return 0 else return x end if
end function {  ch_char_null( x )  }

######################################################################
# Purpose : Update jobflag on successful competion of job
# Returns : Display
# Bounds  :
# Authors : AB 
######################################################################

function Update_Job_Status(g_tables)

define
	   m_prepvar                char(200),
	   g_tables                 char(30)  ,
	   g_update_date            Date,
	   g_update_time            datetime hour to second 

# PREPARE SQL STMTS
let g_update_date = TODAY 
let g_update_time = Current hour to second

let m_prepvar =
" insert into txt_job_status ",
" values (?,?,?)"

prepare ins_flag from m_prepvar

# UPDATE THE JOBFLAG TABLE

whenever error continue

execute ins_flag using
		g_tables,
	    g_update_date ,
		g_update_time

whenever error stop

case
	when sqlca.sqlcode = 0
		 display "Jobstatus table updated"
    otherwise
		 display "ERROR : Jobstatus table not updated for ", g_tables
end case

end function {  Update_Jobstats()  }

######################################################################
# Purpose : Builds up values(?,?,?,?) part of insert statement
# Returns : Display
# Bounds  :
# Authors : AB
######################################################################

function build_values_line(g_tablename)

define g_ncols  integer,
	   i        smallint,
	   g_tablename char(60),
	   values_line char(2000)

select ncols  #get number of columns for table
into g_ncols
from systables
where tabname = g_tablename

let g_ncols = g_ncols - 1

let values_line = ' values ('

for i = 1 to  g_ncols
    let values_line = values_line  clipped || '?,'   #build up ?,?,?,? part
end for

let values_line = values_line clipped || '?)'

return values_line

end function


######################################################################
# Purpose   : Convert a random_mass long sku to a short sku
# Parameter : SKU (decimal(13,0)
# Returns   : SKU (decimal(13,0)
# Date      : 28/07/2005
# Author    : Sonja Joerning (cloned by DWH)
######################################################################
function convert_sku(fd_input_sku)

   define fd_input_sku   decimal(13,0)
   define fc_long_sku    char(13)
   define fd_short_sku   decimal(13,0)

   let fd_short_sku = fd_input_sku
   let fc_long_sku  = fd_input_sku

   if LENGTH(fc_long_sku) > 11 AND 
      (fc_long_sku[1,2] = "20" or fc_long_sku[1,2] = "25" or
       fc_long_sku[1,2] = "28") then

             # Create a 4 digit number
             let fd_short_sku = fc_long_sku[3,6]
   end if

   if LENGTH(fc_long_sku) > 11 AND 
      (fc_long_sku[1,2] = "29") then

             # Create a 5 digit number
             let fd_short_sku = fc_long_sku[3,7]
   end if

   return fd_short_sku

end function

#----------------------------------------------------------------------#
function lookup_supplier(fi_supplier)
# Remarks            : Temporary use until supplier conversion completed
#----------------------------------------------------------------------#

   define fi_ok                 integer
   define fi_supplier           integer
   define fi_correct_supplier   integer

   let fi_ok = 0
   initialize fi_correct_supplier to null

   whenever error continue
   select supplier into fi_correct_supplier
     from supplier_conv
    where old_supplier = fi_supplier
   whenever error stop

   case sqlca.sqlcode
	  when 0	# ok
	     let fi_ok = 0
	  when 100	# notfound
	     let fi_ok = 1
	  otherwise
	     let fi_ok = 2
	     display "ERROR in lookup of supplier number on supplier_conv"
	     display "sqlca.sqlcode = ", sqlca.sqlcode
   end case

   return fi_ok, fi_correct_supplier

end function #lookup_supplier(fi_supplier)


