####################################################################
# SCCS        : @(#) lib_std.4gl 1.1.1.60 02/05/13
# NAME        : lib_std.4gl
# PURPOSE     : Enhancements to 4gl in the form of non-database specific
#               objects without forms ( i.e. no user interface )
# CREATED     : 29-08-91
# MODIFIED    : 23-08-91    locking functions
# MAINTAINANCE: See lib_tester.4gl
# AUTHORS     : Jeremy Hatting, Lineve Lesch, Mark Besaans, Eric van der Merwe.
#
# The following object classes are not dependant on the
# Informix 4gl front end. ( i.e. forms )  This module can
# typically be used when using a GUI interface and middle-ware
# in a three-tier client-server architecture,  as services
# may still be written in 4gl.
#
# Macros:
#  :! cp % x ; end_function x > %
#
# Objects and their external functions:
# -------------------------------------
#    4GL parameters and environment variables:
#    -----------------------------------------
#       get_param( key ) # formerly get_arg()
#       is_param( key )  # formerly is_arg()
#       default_printer()
#
#    Database:
#    --------
#       is_online()
#
#     Error handling/sqlca info
#     ----------------------------
#       init_lib_std()
#       sql_err_class()
#       sql_err()
#       sql_err_get( sql_code )
#       sql_nrows()
#       do_nothing()
#       act_do_nothing()
#
#     Record locking for standard engine
#     ----------------------------------
#       start_lock()
#       lock_rows()
#       end_lock()
#
#      Date/Time functions
#      --------------
#       month_name( n )
#       month_no( n )
#       monday_in_week_of( d )
#       days_in_month( m,y )
#       day_name( n )
#       time_diff( t1,t2 )
#
#      Boolian functions ( i.e. True False )
#      --------------
#       is_special( c )
#       is_lower( c )
#       is_upper( c )
#       is_numeric( c )
#       is_forms_numeric( c )
#       is_alpha_num( c )
#       is_special_key()
#       n_eq( a,b )
#       eq( a,b )
#       file_there( f )
#       parent_dir_there( f )
#       is_white_space( c )
#
#      Numeric Functions
#      -----------------
#       abs_( x )
#       maximum( x,y )
#       minimum( x,y )
#       ch_null( x )
#       perc_inc( x,y )
#       perc_of( x,y )
#       positive( n )
#       rnd( x )
#       perc_diff( x,y )
#       trim_decimals( val,decimals )
#
#     String functions:
#     ----------------
#       arrow_headder( str_,len_ )
#       cat ( s1,s2 )
#       de_dup( l_string,l_dup_chars,l_no_dup_allow )
#       dupl( ch,n )
#       field( n )
#       get_centre()
#       get_centre_col()
#       in_list( value_,list_ )
#       in_string( fld, str )
#       last( str,n )
#       last_in_string( fld,str )
#       left( s )
#       ltrim( str,n )
#       rtrim( str,n )
#       quote()
#       quotes()
#       replace( a,b,str )
#       replicate( chr,times )
#       right( str,n )
#       split( delimiter,str )
#       strip_non_alpha_num( str )
#       substr( str,b,e )
#       tab()
#       pad()
#
#     De-Bugging Functions
#     --------------------
#       tss_hog()
#       show_sqlca()
#
#     Write-Ascii Functions ( NB. See 4glaccess.c for ascii read )
#     ---------------------
#       dump_str( v,pipe_str )
#       dump_syslog( v )
#       open_pipe( pipe_str )
#       write_pipe( str )
#       close_pipe()
#       open_out_ascii_w( file_name )
#       open_out_ascii_a( file_name )
#       write_out_ascii( str )
#       close_out_ascii()
#
################################################################################

globals
define _online       smallint


# You need to include lib_std_glb.4gl when creating an executable for
# the next define code block of Error classification "constants".
define  _ok        smallint
define  _duplicate smallint
define  _locked    smallint
define  _no_perm   smallint
define  _unknown   smallint

define _lock_cond  char(256)
define _lock_tab   char(26)
define _lock_col   char(26)

# See split() and field().
define _field_no   smallint
define _s          smallint
define _e          smallint # Defined here to save on initialization.
define _split_str  char(16384)
define _split
    array [1024]
        of record
            _st  smallint,
            _end smallint
        end record
end globals                                              #416

######################################################################
# Purpose : Init this module
# Returns :
# Bounds  : Run this module at the start of your program OR ELSE !!!
# Authors : JH
######################################################################
function init_lib_std()
define i integer
    let _ok        = 0
    let _duplicate = 1
    let _locked    = 2
    let _no_perm   = 3
    let _unknown   = 4
    let _online    = is_online()
    initialize _field_no to null
    initialize _split[1] to null
    for i = 1 to 1024
        let _split[i].* = _split[1].*
    end for
end function {  init_lib_std()  }


{
######################################################################
# Purpose : Lock a single row in table <t> explicitly
# Returns : >0 if all OK
# Bounds  : Must not be in transaction when called
#           Will ONLY WORK ON A SINGLE ROW
# See     : end_lock()
# Authors : JH
######################################################################
#function start_lock( tab,col,c )
    define tab   char(32)    # Table in which row is.
    define col   char(32)    # Any column in that table.
    define c,s   char(256)
    define dummy char(1)

    let _lock_tab=tab
    let _lock_cond=c
    let _lock_col=col

    # This works by attempting to declare a FOR UPDATE cursor on tghe
    # table , locking the row via an update.

    # Declare and open the FOR UPDATE cursor.
    let s="select * from ",tab clipped," where ",c clipped,
        " for update "
    prepare s_start_lock from s
    declare c_start_lock cursor with hold for s_start_lock

    open c_start_lock            # prepare the lock environment

    whenever error continue
    begin work            # Have to start a transaction if you have a log
    fetch c_start_lock into dummy
    if sql_err() then
        commit work
        whenever error stop
        return 0
    end if
    whenever error stop

    whenever error continue
    let s="update ",tab clipped," set ",col clipped," = ",
        col clipped," where ",c clipped
    prepare s_lock from s
    execute s_lock
    commit work
    whenever error stop

    return sql_nrows()

#end function
}


{
################################################################################
## refresh locks as defined by start_lock. This should be used by
## programs wanting to flush transactions
################################################################################
#function refresh_lock()
    define    dummy    char(32)    # Table to be locked.
    define    s        char(256)

    return

    whenever error continue
    commit work
    whenever error stop

    whenever error continue
    begin work        # Have to start a transaction if you have a log
    whenever error stop

    foreach c_start_lock into dummy
        let s="update ",_lock_tab clipped," set ",
            _lock_col clipped," = ",
            _lock_col clipped," where current of c_start_lock "
        prepare s_ref_lock from s
        execute s_ref_lock
    end foreach

#end function
}

{
######################################################################
# Purpose : Lock a collection of rows in table <t> under
#           condition <c>. Must supply at least one columnname
#           in <o>. <c> is a Boolean expression
# Returns : Number of rows locked, else SQL error
# Bounds  : Start_lock() must be called first.
#           Should NOT be used for large data sets
#           Must be used in transaction if there is a log
# See     : start_lock(), unlock_rows()
# Authors : JH
######################################################################
#function lock_rows( t,o,c )
    define    t    char(32)    # TABLE NAME
    define    o    char(32)    # Any column in the table
    define    c    char(128)    # conditional describing the row set
    define    s    char(256)

    # Try to lock the rows

    let s="update ",t clipped," set ",o clipped,"=",o clipped,
        " where ",c clipped
    prepare b from s
    whenever error continue
    execute b
    whenever error stop

    # what happened ?

    if sql_err() then
        return sql_err()
    end if
    return sql_nrows()

#end function
}

{
######################################################################
# Purpose : Release a set of locked rows locked by start_lock()
#           and lock_rows().
# Returns :
# Bounds  : start_lock() must have been run first
# See     : lock_rows()
# Authors : JH
######################################################################
#function end_lock()

    whenever error continue
    close c_start_lock
    whenever error stop

#end function
}


######################################################################
# Purpose: To classify the sql error codes
# Returns: _ok          successful
#          _duplicate   record exists
#          _locked      row/table is locked
#          _no_perm     no table permissions
#          notfound     record not found
#          _unknown     none of the above
# **> NOTE *** IF NO ROWS ARE UPDATED AFTER AN UPDATE STATEMENT,    <**
# **>      THIS FUNCTION WILL NOT RETURN <NOTFOUND>.  YOU MUST TEST <**
# **>      IF SQL_NROWS() < 1 THEN RETURN <NOTFOUND> END IF         <**
# See    : init_lib() for values of _ok, _duplicate, _locked,
#          _no_perm, _unknown
# Authors: LL
######################################################################
function sql_err_class()
   define sql_code,err_class integer

initialize err_class to null
let sql_code = sqlca.sqlcode

   case
      when sql_code = 0
         let err_class =_ok

      when sql_code = notfound
          let err_class = notfound

      when sql_code = -100
         # There is already a record with the same value in
         # a unique key.
         let err_class = _duplicate

      when sql_code = -107
         # Record or file has been locked by another user.
         let err_class = _locked

      when sql_code = -113
         # File is exclusively locked by another user.
         let err_class = _locked

      when sql_code = -201
         # A syntax error has occurred.
         let err_class =_locked

      when sql_code = -233
         # Cannot read record that is locked by another user.
         let err_class =_locked

      when sql_code = -239
         # Could not insert new row - duplicate value in a
         # UNIQUE INDEX column.
         let err_class =_duplicate

      when sql_code = -243
         # Could not do an position within a table 'tablename'.
         # Check isam error for info.


      when sql_code = -244
         # Could not do an physiical-order read to fetch next row.
         # Check isam error for info.


      when sql_code = -245
         # Could not position within a file via an index.
         # Check isam error for info.
         let err_class =_locked

      when sql_code = -246
         # Could not do an indexed read to get the next record.
         # Check isam error for info.
         let err_class =_locked

      when sql_code = -250
         # Cannot read record from file for update.
         # Check isam error for info re source of error.
            let err_class = _locked

      when sql_code = -263
         # Could not lock row for update.
         # Check isam error for info.
         let err_class = _locked

      when sql_code = -271
         # Could not insert new row into the table.
         # Check isam error for info about source of error.
         let err_class = _locked

       when sql_code = -272
         # No select permission.
         let err_class = _no_perm

      when sql_code = -273
         # No update permission.
         let err_class = _no_perm

      when sql_code = -274
         # No delete permission.
         let err_class = _no_perm

      otherwise
         let err_class = _unknown
   end case

   return err_class

end function {  sql_err_class()  }


######################################################################
# Purpose: Grab error code
# Returns: SQL error code
# Bounds :
# See    :
# Authors:
######################################################################
function sql_err()
    return sqlca.sqlcode
end function {  sql_err()  }


# Number of sql rows processed by last SQL statement.
function sql_nrows()
    return sqlca.sqlerrd[3]
end function {  sql_nrows()  }



######################################################################
# Purpose: Determine if the Informix online engine is in use.
# Returns: true or false
# Authors: MB
# Date   : 1994
######################################################################
function is_online()
    whenever error continue
    select fextsize from systables where tabname = "systables"
    whenever error stop

    if sqlca.sqlcode = -217  then
        return false    #standard engine
    else
        return true     #online engine
    end if

end function {  is_online()  }

######################################################################
# Purpose: Get message corresponding to sql error code
# Returns: The informix error message except in the case where
#           the error code = 100 ( not found )
# Bounds :
# See    :
# Authors: LL
######################################################################
function sql_err_get( sql_code )
    define sql_code        integer

    if sql_code = 100 then
        return "not found"
    else
        return err_get( sql_code )
    end if

end function {  sql_err_get( sql_code )  }

######################################################################
# Purpose: This function is designed to do nothing in the event of an
#           error but is called from WHENEVER ERROR CALL do_nothing
#           because it causes an error to go to the error log file
#           specified in CALL startlog() whereas WHENEVER ERROR CONTINUE
#           does not log the error.
# Returns:
# Authors: Unknown ( QUANTUM? )
######################################################################
function do_nothing()
end function {  do_nothing()  }


######################################################################
# Purpose: Same as do_nothing()
######################################################################
function act_do_nothing()
end function {  act_do_nothing()  }


######################################################################
# Purpose: Get parameter/s following key
# Returns: The command line parameter following the key given
#           or null if not there.
# Bounds : Command line arguments are all space separated.
# See    : is_param( key )
# Authors: Unknown ( QUANTUM? )
######################################################################
function get_param( key ) # Formerly get_arg().
define
   key        char(20),
   i          smallint,
   arg_,param char(16384)

let i=0
initialize arg_  to null
initialize param to null

let i = num_args()
for i = 1 to ( num_args()-1 )       # Find the key in this loop.
    let arg_ = arg_val( i )
    if arg_ = key then

       # Multiple parameters for this key? ( eg. "HP Laserjet" ).
       let arg_ = arg_val( i+1 )
       while ( arg_[1,1] != "-" and i < num_args() )
          let param = param clipped, " ", arg_
          let i = ( i+1 )
          let arg_ = arg_val( i+1 )
       end while
       return left( param )

    end if
end for

return left( param )

end function {  get_param( key ) # Formerly get_arg().  }


######################################################################
# Purpose: Determine if <key> is a command line parameter.
# Returns: <the arg number> ( ie. true ) or false
# Bounds : command line arguments are all space separated.
# See    : get_param()
# Authors: unknown ( QUANTUM? )
######################################################################
function is_param( key ) # Formerly is_arg().
define
   key char(20),
   cnt smallint

let cnt=0

for cnt = 1 to num_args()
   if arg_val( cnt ) = key then
      return cnt
   end if
end for

return false

end function {  is_param( key ) # Formerly is_arg().  }


####################################################################
# Purpose: Locate a <fld>string in a <str>ing.
# Returns: The <col>umn offset from left where the string occours
#          or <null>.
# Author : MB
# Date   : 28-07-95
# Refer  :
####################################################################
function in_string( fld,str )
define fld,str       char(16384),
       i,f_len,s_len smallint

let i=0 let f_len=0 let s_len=0

    let fld = upshift( fld )
    let str = upshift( str )
    let f_len = length( fld )
    let s_len = length( str )

    if f_len>s_len or f_len=0 or s_len=0 then
        return ""
    end if

    for i = 1 to ( s_len-f_len )
        if fld = str[i,i+f_len-1] then
            return i
        end if
    end for

    return ""
end function {  in_string( fld, str )  }


####################################################################
# Purpose: Locate the last occourance of a string in a string.
# Returns: The <col>umn offset from left where the string occours
#          or null.
# Author : MB
# Date   : 28-07-95
# Refer  :
####################################################################
function last_in_string( fld,str )
define fld,str       char(16384),
       i,f_len,s_len smallint

let i=0 let f_len=0 let s_len=0

    let fld = upshift( fld )
    let str = upshift( str )
    let f_len = length( fld )
    let s_len = length( str )

    for i = ( s_len-f_len+1 ) to 1 step -1
        if fld = str[i,i+f_len-1] then
            return i
        end if
    end for

    return ""
end function {  last_in_string( fld, str )  }


####################################################################
# Purpose: To trim off trailing zero's from a decimal type <val>ue.
# Returns: A trimmed <str>ing.
# Author : EvdM
# Date   : 17/10/95.
####################################################################
function trim_decimals( val,decimals )
define val          decimal( 15,6 ),
        decimals    smallint,
        str         char(30),
        len         smallint,
        decimal_pos smallint,
        i           smallint

initialize str to null
let len=0 let decimal_pos=0 let i=0

    let str = val using "--------------#.######"
    let len = length( str )
    if not len then return "" end if
    let decimal_pos = in_string( ".", str )

    for i = len to ( decimal_pos+decimals+1 ) step -1
        if str[i,i] <> "0" then
            exit for
        end if
    end for
    return str[1,i]

end function {  trim_decimals( val,decimals )  }



######################################################################
# Purpose: Strip characters from a string leaving only numerics [0-9].
# Returns: <s>tripped string
# Author : MB
# Date   : Thu Apr 20 07:01:19 USAST 2000
# See    : strip_non_alpha_num()
######################################################################
function strip_non_numeric( str )
    define str,s char(16384)
    define i,j,l integer

initialize s to null
let i=0 let j=0 let l=0

    if str is null then return str end if
    let i = 1 let j = 1
    let l = length( str )

    for i = 1 to l
        let s[i,i] = " "
        if str[i,i] matches "[0-9]" then
           let s[j,j] = str[i,i]
           let j=j+1
        end if
    end for

    return s clipped

end function {  strip_non_numeric( str )  }



######################################################################
# Purpose: Strip non alpa / numeric like control characters
#          from a string.
# Returns: <ret>urn string
# Author : MB
# Date   : 03/05/95
# See    : strip_non_numeric()
######################################################################
function strip_non_alpha_num( str )
    define str char(16384)
    define ret char(16384)
    define i,j,l integer

initialize ret to null
let i=0 let j=0 let l=0

    if str is null then return str end if
    let i = 1 let j = 1
    let l = length( str )

    for i = 1 to l
        let ret[i,i] = " "
        if is_alpha_num( str[i,i] ) or
           is_special( str[i,i] )
        then
           let ret[j,j] = str[i,i]
           let j=j+1
        end if
    end for

    return ret clipped

end function {  strip_non_alpha_num( str )  }


####################################################################
# Purpose: Alpha-Numeric ?
# Returns: True or False
# Bounds :
# Author : MB
# Date   : 27 April 95
# See    : is_lower() is_upper()
####################################################################
function is_alpha_num( c )
    define c char(1)

    # Trap the null.
    if c is null then return false end if

    if c matches "[a-z0-9A-Z]" then
        return true
    else
        return false
    end if

end function {  is_alpha_num( c )  }


####################################################################
# Purpose: Numeric, negative or exponent ?
# Returns: True or False
# Bounds :
# Author : MB
# Date   : 27 April 95
# See    : is_lower() is_upper()
####################################################################
function is_numeric( c )
    define c char(1)

    # Trap the null.
    if c is null then return false end if

    if c matches "[0-9e-]" then
        return true
    else
        return false
    end if

end function {  is_numeric( c )  }


#################################################################
# Purpose: Apply the same rules as informix forms to trap
#          character to numeric conversion errors.
# Returns: True or False or null.
# Date   : Mon Feb  3 16:55:20 USAST 1997
# Author : MB
#################################################################
function is_forms_numeric( c )
define c char(1)

    # Trap the null.
    if c is null then return false end if

    if c matches "[-e 0-9 ]" then
        return true
    else
        return false
    end if

end function {  is_forms_numeric( c )  }


####################################################################
# Purpose: Upper case?
# Returns: True or False
# Bounds :
# Author : MB
# Date   : 27 April 95
# See    : is_lower() is_numeric()
####################################################################
function is_upper( c )
    define c char(1)

    # Trap the null.
    if c is null then return false end if

    if c matches "[A-Z]" then
        return true
    else
        return false
    end if

end function {  is_upper( c )  }


####################################################################
# Purpose: Lower case?
# Returns: True or False
# Bounds :
# Author : MB
# Date   : 27 April 95
# See    : is_upper() is_numeric()
####################################################################
function is_lower( c )
    define c char(1)

    # Trap the null.
    if c is null then return false end if

    if c matches "[a-z]" then
        return true
    else
        return false
    end if

end function {  is_lower( c )  }


####################################################################
# Purpose: Upper case?
# Returns: True or False
# Bounds :
# Author : MB
# Date   : 27 April 95
# See    : is_lower() is_numeric()
####################################################################
function is_special( c )
    define c char(1)

    if c matches "[-!@#$%^&*()_+={}|:;<,>.?/]" then return true end if
    if c = "["  then return true end if
    if c = "]"  then return true end if
    if c = '"'  then return true end if
    if c = "'"  then return true end if
    if c = "`"  then return true end if
    if c = "\\" then return true end if
    return false

end function {  is_special( c )  }


####################################################################
# Purpose: Determine if last key pressed is a special key.
# Returns: <true/false>
# Author : MB
# Date   : 24/11/95
# Note   : For use in after field functions.
# Refer  : is_downward()
####################################################################
function is_special_key()
    # Matches `~!@#$%^&*()_+-={}[]|\:;"'<,>./?
    if ( fgl_lastkey() >= 0   and fgl_lastkey() <= 47 )  or
       ( fgl_lastkey() >= 58  and fgl_lastkey() <= 64 )  or
       ( fgl_lastkey() >= 91  and fgl_lastkey() <= 96 )  or
       ( fgl_lastkey() >= 123 and fgl_lastkey() < 2000 ) or
       ( fgl_lastkey() > 2002 and fgl_lastkey() < 2006 ) or
       ( fgl_lastkey() > 2006 and fgl_lastkey() < 2016 ) or
       ( fgl_lastkey() > 2016 )
    then
        return true
    end if
    return false
end function {  is_special_key()  }


####################################################################
# NB     : DON'T USE THE DEBUGGER WITH THIS ERROR TRAP.
# Purpose: To isolate the bug which does not free up temporary
#          string storage.
#          Causes " $gl run_time error number -4518 "
# Author : Lauren West, co Roger Milligan and the internet.
# Date   : Jan 1993.
# Note   :
#          let nul_str = null
#          let var = 1
#          let str[1,1] = null_str[var,var] # This is the offending line.
#
#          It only gives the error if the receiving string is also
#          a substring and a variable is used to specify the substring
#          parameters.
# Usage  : display "debug1"  sleep 2 call tss_hog() display "debug1a" sleep 2
# NB     : DON'T USE THE DEBUGGER WITH THIS ERROR TRAP.
####################################################################
function tss_hog()
define
    n smallint,
    str char(50)

    let n=0

    for n = 1 to 1000
        let str = tss_hog1()
    end for
end function {  tss_hog()  }


####################################################################
# See    :  tss_hog()
####################################################################
function tss_hog1()
    return "XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX"
end function {  tss_hog1()  }


######################################################################
# Purpose: Trim off the left <n> number of chaqracters of <str>ing.
# Returns: The trimmed <str>ing or NULL if error.
# Authors: MB Tue Jul  8 13:28:30 USAST 1997
# Refer  : rtrim()
######################################################################
function ltrim( str,n )
define str char(16384),
    n,l smallint

    let l=0

    let l = length( str )
    return substr( str, ( n+1 ), l )

end function {  ltrim( str,n )  }


######################################################################
# Purpose: Trim off the last <n> number of chaqracters of <str>ing.
# Returns: The trimmed <str>ing or NULL if error.
# Authors: MB Tue Jul  8 13:28:30 USAST 1997
# Refer  : ltrim()
######################################################################
function rtrim( str,n )
define str char(16384),
    n,len_ smallint

initialize len_ to null

    let len_ = (length( str ) -n)
    return substr( str,1,len_ )

end function {  rtrim( str,n )  }


######################################################################
# Purpose: left justify contents of <s>
# Returns: contents of <s>
# Bounds :
# See    :
# Authors: MB
######################################################################
function left( s )
define s   char(16384),
       i,j smallint

    let i=0 let j=0

    if s is null   then return "" end if
    let j=length( s )
    if  j=0        then return "" end if

    # Find the first non whitespace character in <s>.
    for i=1 to j
        if not is_white_space( s[i,i] ) then exit for end if
    end for

    let s = s[i,j]
    return s clipped
end function {  left( s )  }


######################################################################
# Purpose: Create a <header> imbedded in a bidirectional arrorw
#          of specified <length>.
# Returns: the <header> or null if error
# Bounds : The <header> must fit into the specified <length>.
# See    :
# Authors: MB 28/12/94
######################################################################
function arrow_headder( str_,len_ )
define str_ char(16384)
define len_ smallint

    if length( str_ ) > ( len_ -4 )
    or len_ > 16384
    or len_ < 4
    then
        return ""
    end if

    let str_ = "<",
               replicate( "-",( ( ( len_ -4 ) -length( str_ )) /2 )),
               " ", str_ clipped, " ",
               replicate( "-",( ( ( len_ -4 ) -length( str_ )) /2 )), ">"
    return str_ clipped
end function {  arrow_headder( str_,len_ )  }


#############################################################################
# Purpose: To provide access to the current string being split.
# Returns: The current string being split.
# Bounds : No stack is implemented. Calling split() re-initialises the
#          elements of an earlier call.
#          Max <str>ing length is 16384. Max fields is 1024.
# Author : OG.  Tue Jul  8 11:47:08 USAST 1997
# Refer  : split(), field( n ), in_list()
#############################################################################
function split_str()
return _split_str
end function {  split_str()  }


#############################################################################
# Purpose: Split a <str>ing of fields delimited by <delimiter> by recording
#          the start and end positions in an array.
#          Use field( n ) to access the individual fields.
# Returns: The number of fields or null if error.
# Usage  : Call init_lib_std() just after the main in your program.
#          let number_of_fields = split( "|","hello|world|" )
# Bounds : No stack is implemented. Calling split() re-initialises the
#          elements of an earlier call.
#          Max <str>ing length is 16384. Max fields is 1024.
#          The first field does not begin with the <delimiter>.
# Author : MB. 18/01/96.
# Note   : Inspired by awk and lib_get_next_fld(), lib_get_del_fld().
# Refer  : field( n ), in_list()
#############################################################################
function split( delimiter,str )
define
   delimiter char(1),
   str       char(16384),
   len       smallint,
   i         smallint,
   frst      smallint

initialize len      to null
initialize i        to null
initialize frst     to null

# Trap null string.
if str is null then return 0 end if

let _split_str = str

let _field_no = 0
let len       = 0
let i         = 1
let frst      = 1

let len = length( str )
# Begin at 2 to enable first field_no to be null if both
# first and second characters were delimiters.
for i = 2 to len
    # Find next <delimeter>.
    if str[i,i] = delimiter then
        let _field_no = _field_no + 1

        # If the start and end characters are the delimiter then change to null.
        if str[i-1,i-1] = delimiter then
            let _split[ _field_no ]._st = ""
            let _split[ _field_no ]._end = ""
        else
            if str[frst,frst] = delimiter then let frst = frst + 1 end if
            let _split[ _field_no ]._st = frst
            # If the delimiter is the first character
            if i = frst then
                let _split[ _field_no ]._end = i
            else
                let _split[ _field_no ]._end = i-1
            end if
        end if
        let frst = i+1
    end if
end for

# Trap no end delimeter condition.
if str[len,len] != delimiter then
    let _field_no = _field_no + 1
    let _split[ _field_no ]._st  = frst
    let _split[ _field_no ]._end = i
end if
return _field_no

end function {  split( delimiter,str )  }


#############################################################################
# Purpose: Get the substring representing field number of a split string.
# Returns: The field contents or null if error.
# Usage  : Call init_lib_std() just after the main in your program.
#          let first_word = field( 1 )
# Bounds : Max <str>ing length is 16384. Max fields is 1024.
# Author : MB. 18/01/96.
# Refer  : split(), in_list()
#############################################################################
function field( n )
define n smallint

    # Trap errors.
    if n is null                          then return "" end if
    if n > _field_no                      then return "" end if
    if _split[ n ]._st  is null           then return "" end if
    if _split[ n ]._end is null           then return "" end if
    #if _split[ n ]._st > _split[ n ]._end then return "" end if

    # Substrings have to be ints or smallints.
    let _s = _split[ n ]._st
    let _e = _split[ n ]._end
    return _split_str[ _s,_e ]

end function {  field( n )  }


####################################################################
# Purpose: Determine whether a word is in a string of
#          pipe delimited words.  eg. "xyz|qrs|abc"
# Returns: Field number if <value_> is in <list_> or Flase.
# Bounds : Returns after the first match.
# Author : MB. 18/01/96.
# Refer  : Reserved word "matches".
####################################################################
function in_list( value_,list_ )
define value_ char(16384),
       list_  char(16384),
       i      smallint

    initialize i to null

    for i = 1 to split( "|", list_ )
        if value_ is null and field( i ) is null then
            return i
        end if
        if value_ = field( i ) then return i end if
    end for
    return false
end function {  in_list( value_,list_ )  }


####################################################################
# Purpose: Removes duplicates of characters specified from the string.
#          Allows for specific no of duplicates to be retained
#          Allows for string of filter characters to be specified
# Notes  : call function with string,duplicate char to remove and the no of
#          duplicates to allow - then filter duplicates out for specified character
#          l-string - string to filter
#          l_dup_chars - characters to use as filters( not more than 10 )
#          l_no_dup_allow - number of duplicates allowed
#          example :
#              let l_string = "AAABBBAAAABBBCCDDEFGHHHHHHH"
#              let l_dup_chars = "ABCDH"
#              let l_no_dup_allow = 2
#              will return "AABBAABBCCDDEFGHH"
# Returns: The stripped string.
# Bounds :
# Author : EvdM
# Date   : 22/09/95
####################################################################
function de_dup( l_string,l_dup_chars,l_no_dup_allow )

define
   l_string         char(16384),
   l_new_string     char(16384),
   l_dup_chars      char(24),
   l_dup_char       char(1),
   l_no_dup_allow   smallint,
   l_cnt            smallint,
   t_cnt            smallint,
   l_dup_cnt        smallint,
   l_length         smallint,
   m_length         smallint,
   l_dupl_cnt       smallint,
   exit_while       smallint,
   rem_ind          smallint

initialize l_new_string to null
initialize l_dup_char   to null
initialize l_cnt        to null
initialize t_cnt        to null
initialize l_dup_cnt    to null
initialize l_length     to null
initialize m_length     to null
initialize l_dupl_cnt   to null
initialize exit_while   to null
initialize rem_ind      to null

# Return if string empty.
if l_string is null or l_string = "" then return l_string end if

# Return string if no filter characters specified.
if l_dup_chars is null then return l_string end if

# Set default no of dupl = 1 if not specified.
if l_no_dup_allow is null or l_no_dup_allow = "" then
   let l_no_dup_allow = 1
end if

if l_dup_chars = " " then
   let m_length = 1
else
   let m_length = length( l_dup_chars )
end if
for l_dupl_cnt = 1 to m_length
   while true
      let l_length = length( l_string )
      let exit_while = true
      for l_cnt = 1 to l_length
         if l_string[l_cnt,l_cnt] = l_dup_chars[l_dupl_cnt,l_dupl_cnt] then
            let l_dup_cnt = l_dup_cnt + 1
            if l_dup_cnt > l_no_dup_allow then
               #check if it is following
               if l_cnt > l_no_dup_allow then
                  let rem_ind = false
                  for t_cnt = l_cnt to ( l_cnt - l_no_dup_allow ) step -1
                     if l_string[t_cnt,t_cnt] !=
                        l_dup_chars[l_dupl_cnt,l_dupl_cnt] then
                        let rem_ind = true
                     end if
                  end for
               end if
               if rem_ind = false then
                  if l_cnt = 1 then
                     let l_string = l_string[l_cnt+1,l_length]
                  else
                     if l_cnt = l_length then
                        let l_string = l_string[1,l_cnt-1]
                     else
                        let l_string = l_string[1,l_cnt-1],
                            l_string[l_cnt+1,l_length]
                     end if
                  end if
                  let l_dup_cnt = 0
                  let exit_while = false
                  exit for
               end if
            end if
         end if
      end for
      if exit_while = true then exit while end if
   end while
end for

return l_string

end function {  de_dup( l_string,l_dup_chars,l_no_dup_allow )  }


######################################################################
# Purpose: Convert number to positive.
# Returns: positive <n>umber
# Bounds :
# Author : LL
# Date   : '91
######################################################################
function abs_( x )
    define x    float
    if x >= 0 or x is null then return x else return -x end if
end function {  abs_( x )  }


####################################################################
# See    : abs_( n )
####################################################################
function positive( n )
    define n float
    return abs_( n )
end function {  positive( n )  }


######################################################################
# Purpose: Allow values that could be null to be used in calculations.
# Returns: <x> or 0
# Bounds :
# See    :
# Authors: LL
# Date   : '91
######################################################################
function ch_null( x )
    define x    float
    if x is null then return 0 else return x end if
end function {  ch_null( x )  }


######################################################################
# Purpose: Determine <x> as a percentage increase on <y>
# Returns: the percentage, null if either of <x>, <y> are null
# Bounds :
# See    :
# Authors: LL
######################################################################
function perc_inc( x, y )
    define x, y     float
    define perc_inc float

initialize perc_inc to null

    if y = 0 and x = 0 then
        let perc_inc = 0
    end if

    if y <> 0 then
        let perc_inc = ( ( x - y ) / y ) * 100
    end if

    return perc_inc

end function {  perc_inc( x, y )  }


######################################################################
# Purpose: Determine <x> as a % of <y>
# Returns: The percentage, null if either of <x>, <y>    are null
# Bounds :
# See    :
# Authors: LL
######################################################################
function perc_of( x,y )
    define x,y  float
    define perc float

initialize perc to null

    if y = 0 and x = 0 then
        let perc = 0
    end if

    if y <> 0 then
        let perc = ( x / y ) * 100
    end if

    return perc
end function {  perc_of( x,y )  }


######################################################################
# Purpose: To round a float number to the nearest unit
# Returns: the rounded value - an integer
# Bounds :
# See    :
# Authors: LL
######################################################################
function rnd( x )
    define x      float
    define int_x  integer
    define frac_x float

initialize int_x  to null
initialize frac_x to null

    let int_x = x                 # Get the integer part of x
    let frac_x = x - int_x        # Get the fraction
    if abs_( frac_x ) >= 0.5 then
        if x >= 0 then
            return int_x + 1
        else
            return  int_x - 1
        end if
    else
        return int_x
    end if

end function {  rnd( x )  }


######################################################################
# Purpose: Determine the percentage difference between <x>,<y>
# Returns: the percentage, null if either of <x>, <y> are null
# Bounds :
# See    :
# Authors: LL
######################################################################
function perc_diff( x, y )
    define x, y      float
    define perc_diff float

initialize perc_diff to null

    if y = 0 and x = 0 then
        let perc_diff = 0
    end if

    if x <> 0 then
        let perc_diff = ( ( x - y ) / x ) * 100
    end if

    return perc_diff

end function {  perc_diff( x, y )  }


######################################################################
# Purpose: Create a <s>tring of <chr>acter strings, <times> long.
# Returns: the string or null if error
# Bounds :
# See    :
# Authors: MB
######################################################################
function replicate( chr,times )
define
    chr      char(16384),
    times,i  smallint,
    s        char(16384)

initialize i to null
initialize s to null

    let times = ch_null( times )
    let i = length( chr )
    if i = 0 then return times spaces end if
#   if (i*times) > 16384 then return "" end if
    for i = 1 to times
        let s = s clipped, chr
    end for
    return s clipped
end function {  replicate( chr,times )  }


######################################################################
# Purpose: To determine the column at which to display a string
#           centred across a line of length <width>
# Returns: the column
# Bounds :
# See    :
# Authors: LL
######################################################################
function get_centre_col( str,width )
    define str   char(16384)
    define width smallint
    define c     smallint

initialize c to null

    let c = ( width - length( str )) / 2
    if c <= 0 then
        return 1
    else
        return c
    end if

end function {  get_centre_col( str,width )  }


######################################################################
# Purpose: Determines the column at which to centre the string in 80.
# Returns: the column
# Bounds :
# See    :
# Authors: LL
######################################################################
function get_centre( str )
    define str char(80)
    return get_centre_col( str,80 )
end function {  get_centre( str )  }


######################################################################
# Purpose: Return minimum of two floats.
# Returns: The smallest float ( - < + ).
# Bounds :
# See    :
# Authors: LL
######################################################################
function minimum( a,b )
    define a,b float
    if a < b then return a else return b end if
end function {  minimum( a,b )  }


######################################################################
# Purpose: Return maximum of two floats.
# Returns: The maximum of two floats.
# Bounds :
# See    :
# Authors: LL
######################################################################
function maximum( a,b )
    define a,b float
    if a > b then return a else return b end if
end function {  maximum( a,b )  }



######################################################################
# Purpose: Duplicate a character
# Returns: Character string <n> chars long, clipped
# Bounds :
# See    :
# Authors: JH
######################################################################
function dupl( ch,n )
    define ch  char(1)
    define n,i smallint
    define s   char(16384)

initialize s to null

    for i=1 to n
        let s=s clipped,ch
    end for

    return s

end function {  dupl( ch,n )  }


######################################################################
# Purpose: Tests if <a> and <b> are not equal, assuming that
#             either or both may be ( null ). Normally , a simple 'a<>b'
#             will return ( null ) if one or both is
#             null.
# Returns: 1 if a<>b or only one is null, else 0
# Bounds : argument length 32
# See    :
# Authors:
######################################################################
function n_eq( a,b )
    define a,b char(16384)

    case
        when a<>b
            return 1

        when ( a is null and b is not null ) or
             ( a is not null and b is null )
            return 1
    end case

    return 0

end function {  n_eq( a,b )  }


######################################################################
# Purpose: Tests if <a> and <b> ARE equal, assuming that
#          either or both may be ( null ).
# Returns: 1 if a=b or both are null, else 0
# Bounds :
# See    : n_eq()
# Authors: JH
######################################################################
function eq( a,b )
    define a,b char(16384)
    return not n_eq( a,b )
end function {  eq( a,b )  }


######################################################################
# Purpose: Shift <str> string right by <n> positions
# Returns: Shifted string
# Bounds : 16384 byte strings.
# See    : left()
# Authors: MB.
######################################################################
function right( str,n )
    define str char(16384)
    define n   smallint

    let n = abs_( ch_null( n ) )
    if  n < 1 then return str clipped end if
    let str = n spaces, str

    return str clipped
end function {  right( str,n )  }

function shr_char( str,n )
    define str char(16384)
    define n   smallint
    return right( str,n )
end function {  shr_char( str,n )  }


####################################################################
# Purpose: Open a pipe to another process
# Returns:
# Author : MB
# Date   : 06/11/95
####################################################################
function open_pipe( pipe_str )
    define pipe_str char(16384)
    start report out_pipe to pipe pipe_str
end function {  open_pipe( pipe_str )  }


####################################################################
# Purpose: Write to another process contained in a <str>ing
#          through a pipe.
# Returns:
# Author : MB
# Date   : 06/11/95
####################################################################
function write_pipe( str )
    define str char(16384)
    output to report out_pipe( str clipped )
end function {  write_pipe( str )  }


####################################################################
# Purpose: Close the pipe to another process.
# Returns:
# Author : MB
# Date   : 06/11/95
####################################################################
function close_pipe()
    finish report out_pipe
end function {  close_pipe()  }


####################################################################
# Purpose: Used to write strings to UNIX pipe.
# Returns:
# Author : JH
# Date   : coppied MB 28-07-95 wr_strings() lib_usr.4gl
# Refer  : cat_viewer()
####################################################################

report out_pipe( str )
    define str char(16384)

    output
        page length 1
        top margin 0
        bottom margin 0
        left margin 0
        right margin 0

    format
        on every row
            print
                str clipped
end report { out_pipe( str ) }


####################################################################
# Purpose: Open a file to write to from beginning of file.
# Note   : Replaces the "C" write_ascii() functions.
# Returns:
# Author : MB
# Date   : 06/11/95
####################################################################
function open_out_ascii_w( file_name )
    define file_name char(64)
    start report ascii_out to file_name
end function {  open_out_ascii_w( file_name )  }


####################################################################
# Purpose: Open a file for appending data.
# Returns:
# Author : MB
# Date   : 06/11/95
####################################################################
function open_out_ascii_a( file_name )
define
    file_name,pipe_str char(64)

    initialize pipe_str to null

    let pipe_str = "cat >> ", left( file_name )
    start report ascii_out to pipe pipe_str
end function {  open_out_ascii_a( file_name )  }


####################################################################
# Purpose: Write to another process contained in a <str>ing
#          through a pipe.
# Returns:
# Author : MB
# Date   : 06/11/95
####################################################################
function write_out_ascii( str )
    define str char(16384)
    output to report ascii_out( str clipped )
end function {  write_out_ascii( str )  }


####################################################################
# Purpose: Close the open output file.
# Returns:
# Author : MB
# Date   : 06/11/95
####################################################################
function close_out_ascii()
    finish report ascii_out
end function {  close_out_ascii()  }


####################################################################
# Purpose: Used to write strings to UNIX flat file.
# Returns:
# Author : JH
# Date   : coppied MB 28-07-95 wr_strings() lib_usr.4gl
# Refer  : cat_viewer()
####################################################################
report ascii_out( str )
    define str char(16384)

    output
        page length 1
        top margin 0
        bottom margin 0
        left margin 0
        right margin 0

    format
        on every row
            print
                str clipped
end report { ascii_out( str ) }


#####################################################################
# Purpose: Check if file exists
# Returns: <true> if it does
# Bounds :
# See    :
# Authors: JH
#####################################################################
function file_there( f )
    define f char(80)
    define s smallint

initialize s to null

    let f="[ -e """,f clipped,""" ] "
    run f returning s
    return not s
end function {  file_there( f )  }


#####################################################################
# Purpose: Check if parent directory of a file exists
# Returns: 1 if it does
# Bounds :
# See    : log393
# Authors: MB
#####################################################################
function parent_dir_there( f )
    define f char(80)
    define s smallint

initialize s to null

    let f='[ -d "` dirname ',f clipped,' `" ] '
    run f returning s
    return not s
end function {  parent_dir_there( f )  }


#####################################################################
# Purpose: Dump string to pipe
# Returns:
# Bounds : string length <1024
# See    :
# Authors: JH
#####################################################################
function dump_str( v,pipe_str )
    define v,pipe_str char(16384)
    define stmt       char(16384)

initialize stmt to null

    let stmt = "echo """,v clipped,""" | ",pipe_str clipped
    run stmt
end function {  dump_str( v,pipe_str )  }


#####################################################################
# Purpose: Dump string to system log syslog
# Returns:
# Bounds : string length <1024
# See    :
# Authors: JH
#####################################################################
function dump_syslog( v )
    define v,pipe_str char(16384)

initialize pipe_str to null

    let pipe_str = " { echo ""`date '+%d/%m/%y %H:%M'`  \\c"" >>$HOME/syslog; cat>>$HOME/syslog; } "
    call dump_str( v,pipe_str )
end function {  dump_syslog( v )  }


#####################################################################
# Purpose: describe month <n>umber
# Returns: month <name> or null if error
# Bounds :
# See    :
# Authors: MB 03/95.
#####################################################################
function month_name( n )
define n smallint
case n
    when  1 return "January"
    when  2 return "February"
    when  3 return "March"
    when  4 return "April"
    when  5 return "May"
    when  6 return "June"
    when  7 return "July"
    when  8 return "August"
    when  9 return "September"
    when 10 return "October"
    when 11 return "November"
    when 12 return "December"
    otherwise return ""
end case
end function {  month_name( n )  }


#####################################################################
# Purpose: month <n>ame to <number> lookup.
# Returns: month <number> or null if error
# Eg.    : converts "January" to 1
# See    :
# Authors: MB 03/95.
#####################################################################
function month_no( n )
define n char(3)
case downshift( n )
    when "jan" return  1
    when "feb" return  2
    when "mar" return  3
    when "apr" return  4
    when "may" return  5
    when "jun" return  6
    when "jul" return  7
    when "aug" return  8
    when "sep" return  9
    when "oct" return 10
    when "nov" return 11
    when "dec" return 12
    otherwise return ""
end case
end function {  month_no( n )  }


#####################################################################
# Purpose: lookup howmany days in <m>onth of <y>ear.
# Returns: <days> in month or null if error.
# Bounds : <m>onth between 1 & 12
#           century defaults to current if year < 100
# See    : month_no( name )
#           month( today )
#           year( today )
# Authors: MB 30/03/95.
#####################################################################
function days_in_month( m,y )
define m smallint, # Month.
       y smallint, # Year.
       i smallint, # Counter.
       d date,     # Date.
       s char(12)  # String.

initialize i to null
initialize d to null
initialize s to null

if m > 12 or m < 1 or m is null then return "" end if

# Fix year.
if y < 100 then
    let s= year( today )
    let s= s[1,2], y using "&&"
    let y= s
end if

# Check last 4 possibilities.
let d= mdy( m, 28, y )
for i= 1 to 4
    if month( d+i ) != m then return 27+i end if
end for

end function {  days_in_month( m,y )  }


#####################################################################
# Purpose: describe week day <n>umber
# Returns: week day <name> or null if error
# Bounds :
# Note   : sunday can be 0 or 7.
# Authors: MB 03/95.
#####################################################################
function day_name( n )
define n smallint
case n
    when 0 return "Sunday"
    when 1 return "Monday"
    when 2 return "Tuesday"
    when 3 return "Wednesday"
    when 4 return "Thursday"
    when 5 return "Friday"
    when 6 return "Saturday"
    when 7 return "Sunday"
    otherwise return ""
end case
end function {  day_name( n )  }

####################################################################
# Purpose: To subtract two times from each other.
# Returns: Time difference like "hh:mm:ss" or null if error.
# Author : Angelo Clayton. Thu Aug 13 16:58:41 USAST 1998
# Bounds : Valid times within a 24hr time period.
####################################################################

function time_diff( t1,t2 )
define
    t1, t2 char(12),
    date1, date2 datetime day to second

initialize date1 to null
initialize date2 to null

let t1 = "01 ", t1
let t2 = "01 ", t2
let date1 = t1
let date2 = t2

if t1 < t2 then
    return left( ltrim( (date1-date2),3 ) )
else
    return left( ltrim( (date2-date1),3 ) )
end if

end function { time_diff( t1,t2 ) }

####################################################################
# Purpose: Convert any <d>ate to the <monday date> in the same week.
# Returns: <monday date>
# Bounds :
# Author : Mark Besaans.
# Date   : 5 May 95
# See    : day_name()
####################################################################
function monday_in_week_of( d )
    define d date
    define n smallint

    let n=0

##    ( 1 )
##    same functionality as ( 2 )
##  case day_name( weekday( d ) )
##      when "Sunday"
##          return  d -6
##      when "Monday"
##          return  d
##      when "Tuesday"
##          return  d -1
##      when "Wednsday"
##          return  d -2
##      when "Thursday"
##          return  d -3
##      when "Friday"
##          return  d -4
##      when "Saturday"
##          return  d -5
##      otherwise
##          return  d
##  end case

    # ( 2 )
    # same functionality as ( 1 )
    let n = weekday( d )
    if n = 0 then let n = 7 end if
    return d -( n-1 )

end function {  monday_in_week_of( d )  }


####################################################################
# Purpose: Test for white space. ( space or tab ).
# Returns: True or False.
# Bounds :
# Author : MB.
# Date   : 21/09/96.
# See    : de_dup() split()
####################################################################
function is_white_space( c )
define c char(1)
    if c is null then return false end if
    if c=" " or c=tab() then return true end if
    return false
end function {  is_white_space( c )  }


####################################################################
# Purpose: Replace every string <a> with string <b> in a <str>ing.
# Returns: The <new> string OR NULL if out of bounds.
# Bounds : 16384 char string limit.
#          and if <a> or <b> is spaces we can only cater for one space.
# Example: replace( "1234", " ", "1234aa1234cc1234") = " aa cc "
# Author : MB. 21/09/96.
# Delta  : Wed Jul  8 14:33:02 USAST 1998
#          16384 byte paterns and spaces.
# See    : white_space() de_dup() split() and other string functions.
####################################################################
function replace( a,b,str )
define
    a,b,str,new               char(16384),
    len_a,len_b,len_s,len_n,i integer

    initialize new to null
    let len_a=0 let len_b=0 let len_s=0 let len_n=0 let i=0

    if str is null then return "" end if
    if a is null or a = b then return str clipped end if
    let len_a = length( a )
    let len_b = length( b )
    let len_s = length( str )
    let len_n = 0

    # What if <a> or <b> is spaces?   We can only cater for one space.
    if a = " " then let len_a = 1 end if
    if b = " " then let len_b = 1 end if
    for i = 1 to len_s
        if str[i,i+len_a-1] = a then
            let new = substr( new,1,len_n ),substr( str,1,(i-1) ),substr( b,1,len_b )
            let len_n = len_n+i-1+len_b

            # New string exceeds string limit?
            if len_n > 16384 then return "" end if

            # End of search?
            if i+len_a > len_s then
                return new[1,len_n]
            else
                # Shift <str>ing left.
                let str = str[i+len_a,len_s]
                let i = 1
                let len_s = length( str )
            end if
        end if
    end for
    let new = new clipped,str
    return new clipped

end function {  replace( a,b,str )  }


####################################################################
# Purpose: Cut a sub-string from a string returned by another
#          function.
# Returns: <str[b,e]> or <str[e,b]> or NULL if out of bounds.
# Bounds : 16384 byte strings and references to sub strings.
# Example: return substr( replace( "x","Y","xyz" ), 1,2 )
# Author : MB Fri Feb 14 14:17:19 USAST 1997
####################################################################
function substr( str,b,e )
define
    str char(16384),
    b,e integer                          # Begin, End.

    if str is null                       # Out of bounds trap.
    or e is null or e=0
    or b is null or b=0
    then
        return ""
    end if
    if e > 16384 then let e=16384 end if
    if b > 16384 then let b=16384 end if
    let b = abs_( b )
    let e = abs_( e )
    if e>=b then
        return str[b,e]
    else
        return str[e,b]
    end if

end function {  substr( str,b,e )  }


####################################################################
# Purpose: Obviates the need to imbed a tab character in 4gl code.
# Returns: A tab character.
# Usage  : if str[1,1] = tab() then return end if
# Author : MB. Mon Feb 17 13:37:03 USAST 1997
####################################################################
function tab()
    return ascii( 9 )
end function {  tab()  }


####################################################################
# Purpose: Obviates the need to imbed a single quote character in
#          4gl code.
# Returns: A ' character.
# Usage  : if str[1,1] = quote() then return end if
# Author : MB. Mon Feb 17 13:37:03 USAST 1997
####################################################################
function quote()
    return ascii( 39 )
end function {  quote()  }


####################################################################
# Purpose: Obviates the need to imbed a double quotes character in
#          4gl code.
# Returns: A " character.
# Usage  : if str[1,1] = quotes() then return end if
# Author : MB. Mon Feb 17 13:37:03 USAST 1997
####################################################################
function quotes()
    return ascii( 34 )
end function {  quotes()  }


####################################################################
# Purpose: Represent the last <n> characters of a <str>ing.
# Returns: The last <n> characters of the <str>ing or NULL if error.
# Author : MB.  Mon Feb 17 15:10:07 USAST 1997
####################################################################
function last( n,str )
define
    n,l smallint,
    str char(16384)

let l=0

if n   is null then return "" end if
if str is null then return "" end if
let l = length( str )
let n = abs_( n )
if n > l then return "" end if
return str[( l-n+1 ),l]

end function {  last( n,str )  }


####################################################################
# Purpose: Read the printer from the environment.
# Returns: The unix <p>rinter name or <null>
# Date   : 19/09/95
# Autor  : MB
####################################################################
function default_printer()
define
    p char(30)

initialize p to null

let p = fgl_getenv( "DEFAULT_PRINTER" )
if p is null then
  let p = fgl_getenv( "PRINTER" )
      if p is null then
          let p = fgl_getenv( "LPDEST" )
      end if
end if
return p

end function {  default_printer()  }


####################################################################
# Purpose: Concatinate two strings.
# Returns: The resultant concatinated <str>ing clipped.
# Usage  : call set_pic_dflt( cat( bot_lvl_,"*" ) )
# Author : MB. Fri Mar 14 14:25:59 USAST 1997
####################################################################
function cat( s1,s2 )
define
    s1,s2 char(16384)

let s1 = s1 clipped, s2 clipped
return s1 clipped

end function {  cat( s1,s2 )  }


####################################################################
# Purpose: Get user login id.
# Returns: Returns user login id.
# Author : MB. Tue Mar 18 08:11:01 USAST 1997
####################################################################
function user()
    return fgl_getenv( "USER" )
end function {  user()  }


####################################################################
# Purpose: Pad a <str>ing with spaces up to a length of <n> characters.
# Returns: A <str>ing, <n> characters long.
# Usage  : let str = pad( member_name( "0","967122_W1" ),20 ),"|"
# Author : MB. Mon Mar 24 15:53:12 USAST 1997
####################################################################
function pad( str,n )
define
    str char(16384),
    n,l integer

let l=0
let l = length( str )

if n is null or str is null then return str end if
if l >= n then return str end if
let str = str, ( n-l ) spaces
return str[1,n]

end function {  pad( str,n )  }


####################################################################
# Purpose: To define a delimiter based on two ascii values for a pipe
# Returns: returns the pipe value and a boolean of true or false
# Bounds : The pipes it searches for are either ascii(166) or ascii(124)
# Author : Pratiba Daya
# Date   : 3 July 2000
# See    :
####################################################################
function set_pipe_delimiter(l_string)
define
    l_string      char(16384),
    l_length,l    integer,
    x,y           char(1)

    let l_length=0 let l=0
    let x= ascii(166)
    let y= ascii(124)
    let l=length(l_string)

    for l_length = 1 to l
        case
            when l_string[l_length,l_length] = x
                return x,true
            when l_string[l_length,l_length] = y
                return y,true
        end case
    end for

    return "|",false

end function
####################################################################
# Purpose:
# Returns:
# Bounds :
# Author :
# Date   :
# See    :
####################################################################
# Macros :
#  :! cp % x ; end_function x > %
#EOF
