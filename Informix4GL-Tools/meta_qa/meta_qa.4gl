################################################################
# meta_qa: A program for auditing data quality by comparing a 
# 		 delimited input file with a database table.
# Copyright (C) 2007  Mark Besaans
# 
# This program is free software; you can redistribute it and/or
# modify it under the terms of the GNU General Public License
# as published by the Free Software Foundation; either version 2
# of the License, or (at your option) any later version.
# 
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
# 
# You should have received a copy of the GNU General Public License
# along with this program; if not, write to the Free Software
# Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA  02110-1301, USA.
# 
# Refer to gpl.txt distributed with this file.
# 
# Contact obscured Email address: wwmbes at Woolworths dot co dot za
################################################################
#     Purpose: Report on differences between data from an external
#              source and data in a target database table.
#  Parameters: use -h for help on parameters.
# Requirement: A delimited input file matches the target database
#              table layout.
#   Algorythm: For each row in the input file, use the primary key
#              to lookup the corresponding row in the database table
#              and then, for each non-key column, compare the values
#              and report the differences.
# Technically: Use arrays to store the columns from the table and
#              loop through the elements to compare each one to the
#              corresponding field from the flat file.
#      Author: Mark Besaans. Tue Jul 25 18:14:27 USAST 2006
#       Notes: The program was created with AIX Unix vi in
#              a Terra Term terminal emulator with default font.
# Maintenance: MB. 01/02/2007. Version 2. Added logging to a log file.
# Maintenance: MB. 03/04/2007. Version 3. Changed the test for
#              comparing numbers in character fields, by
#              multiplying the number by one and
#              testing the result for null.
# Maintenance: MB. 04/04/2007. Version 4. Added functionality to
#              continue the audit run even if some of the columns
#              in the input file are not in the table.
#              Those that are, will still be audited.
# Maintenance: MB. 26/04/2007. Version 5. Added the line number of
#              the input file to the .xls audit file when there is
#              a difference between the matching source file field and
#              the target table column value.
# Maintenance: MB. 26/04/2007. Version 6. Added reverse audit logic
#              to pick up rows in the Target table that
#              were not in the input file.
# Maintenance: MB. 26/04/2007. Version 7. Print input line no for
#              Missing rows and replace negative rtrim() with tab.
# Maintenance: MB. 21/05/2007. Version 8. Main cursor "with hold".
#              Improve usability by removing case sensitivity by
#              downshifting meta-data queries.
# Maintenance: MB. 28/05/2007. Version 9. Tolerate null fields in 
#              the header. eg. "xyz||ABC|"
################################################################

globals
 define
     _end_time,
     _start_time datetime year to second,
     _numeric,                            # Constant.
     _character,                          # Constant.
     _line_err,                           # Indicates lines with errors in them.
     _key_ind,                            # Boolian.
     _last_row_was_header,                # Boolian.
     _numeric_checking,                   # Boolian.
     _reverse_compare,                    # Boolian.
     _fetch_result,                       # Boolian.
     _col_names_in_header char(1),        # Boolian.
     _version,
     _dbase               char(17),
     _input_keys,
     _table_name,
     _column_name,
     _column_type,
     _source_column_name,
     _source_table_name,
     _source_system,
     _target_system,
     _input_file_name,
     _user_id,
     _interface_number,
     _transaction_type    char(512),
     _end_of_file         smallint,       # Read ascii end of file indicator.
     _i,_j,                               # "FOR" loop counters.
     _max_err,                            # The maximum number of errors allowed.
     _max_line_err,                       # The max number of lines with errs allowed.
     _line_err_count,                     # Count lines with errors in them.
     _qa_count,                           # The comparisons counted.
     _err_count,                          # The errors counted.
     _reverse_err_count,                  # Total reverse missing keys.
     _key_count,                          # How many columns make up the key.
     _key_element,                        # The current Key Element.
     _field_count,                        # How many fields in the input string.
     _col_count           integer,        # How many columns in the table.
     _line_count          integer,        # How many lines in the input file.
     _progress_every      integer,        # Show progress every ? input lines.
     _scratch             char(16384),    # Generic string working with text.
     _type      array [256] of char(1),   # Data type indicator, _numeric or _character.
     _meta_type array [256] of char(30),  # Data type from the meta data.
     _meta_colm array [256] of char(30),  # Data column name from the meta data.
     _meta_tabl array [256] of char(30),  # Data table name from the meta data.
     c          array [256] of char(512), # Name of column.
     n          array [256] of float,     # Numeric data type.
     s          array [256] of char(512), # String  data type.
     p          array [256] of char(512), # Parameters for target lookup.
     k          array [256] of char(1),   # Indicator for key element, true / false.
     key_pos    array [20]  of integer    # Columnar position of the key in the table.
                                          # I.E. element 1 may be in column 6.
end globals

main
let _version = "meta_qa Ver 9"
display _version clipped

let _start_time = extend(current year to second)

# Initialize code libraries.
call init_lib_std()
call init_lib()

# Initialize all variables.
initialize _numeric             to null
initialize _character           to null
initialize _max_err             to null
initialize _max_line_err        to null
initialize _key_ind             to null
initialize _last_row_was_header to null
initialize _numeric_checking    to null
initialize _col_names_in_header to null
initialize _dbase               to null
initialize _input_keys          to null
initialize _table_name          to null
initialize _column_name         to null
initialize _column_type         to null
initialize _source_column_name  to null
initialize _source_table_name   to null
initialize _source_system       to null
initialize _target_system       to null
initialize _input_file_name     to null
initialize _end_of_file         to null
initialize _user_id             to null
initialize _interface_number    to null
initialize _transaction_type    to null
initialize _i                   to null
initialize _j                   to null
initialize _col_count           to null
initialize _field_count         to null
initialize _line_count          to null
initialize _progress_every      to null
initialize _line_err            to null
initialize _line_err_count      to null
initialize _qa_count            to null
initialize _err_count           to null
initialize _key_count           to null
initialize _key_element         to null
initialize _scratch             to null
initialize c                    to null
initialize n                    to null
initialize s                    to null
initialize p                    to null
initialize k                    to null
initialize key_pos              to null

# Set defaults values.
let _numeric             = 'N'
let _character           = 'C'
let _max_err             = 20000
let _max_line_err        = 20000
let _last_row_was_header = false
let _numeric_checking    = true
let _col_names_in_header = false
let _dbase               = 'dwh'
let _input_keys          = ''
let _table_name          = 'MP_CHAIN_SUBCLASS_SN'
let _source_system       = 'MP'
let _target_system       = 'DWH'
let _input_file_name     = 'test_data'
let _user_id             = user()
let _interface_number    = ''
let _transaction_type    = ''
let _scratch             = ''
let _col_count           = 0
let _field_count         = 0
let _line_count          = 0
let _progress_every      = 1000
let _line_err            = 0
let _line_err_count      = 0
let _qa_count            = 0
let _err_count           = 0
let _key_count           = 0
let _key_element         = 0
let _reverse_compare     = false

# Overwrite defaults.
if is_param( "-m"    ) then let _max_err             = get_param("-m") end if
if is_param( "-l"    ) then let _max_line_err        = get_param("-l") end if
if is_param( "-d"    ) then let _dbase               = get_param("-d") end if
if is_param( "-k"    ) then let _input_keys          = get_param("-k") end if
if is_param( "-t"    ) then let _table_name          = get_param("-t") end if
if is_param( "-s"    ) then let _source_system       = get_param("-s") end if
if is_param( "-T"    ) then let _target_system       = get_param("-T") end if
if is_param( "-i"    ) then let _input_file_name     = get_param("-i") end if
if is_param( "-p"    ) then let _progress_every      = get_param("-p") end if
if is_param( "-n"    ) then let _numeric_checking    = false           end if
if is_param( "-H"    ) then let _col_names_in_header = true            end if
if is_param( "-u"    ) then let _user_id             = get_param("-u") end if
if is_param( "-I"    ) then let _interface_number    = get_param("-I") end if
if is_param( "-x"    ) then let _transaction_type    = get_param("-x") end if
if is_param( "-h"    ) or
   is_param( "-help" )
then
    call usage()
    exit program 0
end if

database _dbase
set isolation to dirty read;

# Program defaults to a user interface. -b means run in batch mode.
if is_param( "-b"  ) then
    if  ( _input_keys and not _col_names_in_header ) then
        display "Error 7: Usage: Specify -H if -k is used."
        call usage()
        exit program 7
    end if
else
    call screen_loop()
    # Create a shell script matching this on-line in-put for repeat use.
    call open_out_ascii_w( cat( _table_name,'.sh' ) )
    let _scratch =
        'meta_qa -b -d ',_dbase           clipped,
        ' -t ',          _table_name      clipped,
        ' -T ',          _target_system   clipped,
        ' -s ',          _source_system   clipped,
        ' -i ',          _input_file_name clipped,
        ' -p ',          _progress_every  using "<<<<<<<<#",
        ' -m ',          _max_err         using "<<<<<<<<#",
        ' -l ',          _max_line_err    using "<<<<<<<<#"
    call write_out_ascii( _scratch clipped )
    call close_out_ascii()
    let _scratch = 'chmod 775 ', _table_name clipped,'.sh'
    run _scratch clipped returning _i
end if

let _scratch = time, " Program started running on: ", _table_name clipped
display _scratch clipped
call check_if_table_exists()

if not file_there( _input_file_name ) then
    display "Error 1: The file: ",_input_file_name clipped, " cant be found."
    exit program 1
end if

# Open the input and do the priming read for the HEADER| record.
call open_ascii( _input_file_name clipped ) returning _end_of_file
call read_ascii() returning _scratch, _end_of_file
let _field_count = split( "|",_scratch )

# Get column names from one of: input_file header; or from meta-data.
call open_out_ascii_w( cat( _table_name,'.sql' ) ) # Record query in a .sql file.
if _col_names_in_header then
    if _scratch matches 'HEADER|*' then
        call build_header_based_main_query()
        let _last_row_was_header = true
    else
        display "Error 6: The input-file must begin with a HEADER| record"
        display "         if -H (columns-in-the-header) parameter is used."
        exit program 6
    end if
else
    call build_meta_data_main_query()
    if field(1) = 'HEADER' then
        if _field_count > 1 then
            call compare_header_column_names()
            call check_if_columns_exist()
        end if
        let _last_row_was_header = true
    end if
end if

# Record the main lookup query in the .sql file.
call write_out_ascii( _scratch clipped )
call close_out_ascii()

# Prepare the SQL for the lookup into the target table.
whenever error call do_nothing
prepare target_q from _scratch
call trap_sql( 10 )
declare target_c cursor with hold for target_q
call trap_sql( 11 )
whenever error stop

if _reverse_compare                     #Set by online function?
or is_param( "-r" )                     #Setby command-line parameter?
then
    let _reverse_compare = true
    call build_the_reverse_query()
end if

call log_progress()
display "Checking matching keyed rows for mismatching columns..."

# Open the output file and write a header.
call open_out_ascii_w( cat( _table_name,'.xls' ) )
let _scratch =
    'Program:',         tab(),_version    clipped,tab(),
    'Audit of table:',  tab(),_table_name clipped,tab(),
    'Run date:',        tab(),date,               tab(),
    ' @ ',              tab(),time,               tab()
call write_out_ascii( _scratch )
if _numeric_checking then
    call write_out_ascii( ' Numeric character data was treated as numbers. (eg. 1 = 0001)' )
else
    call write_out_ascii( ' Character data was treated literally. (eg. 1 <> 0001)' )
end if

# Output the audit trail spreadsheet heading line.
let _scratch = ''
for _i = 1 to _key_count
    let _j = key_pos[_i]                   # Work around the nested array subscript limitation.
    let _scratch = _scratch clipped, c[_j] clipped,tab()
end for
let _scratch =
    _scratch clipped,
    "Column Name",           tab(),
    _dbase clipped, " Value",tab(),
    "Source Value",          tab(),
    "File Line#",            tab(),
    "Data Type",             tab(),
    "Column",                tab(),
    "Table",                 tab()
call write_out_ascii( _scratch clipped )

# Do another priming read after reading the HEADER.
if _last_row_was_header then
    call read_ascii() returning _scratch, _end_of_file
    let _scratch = _scratch clipped
    let _field_count = split( "|",_scratch )
end if

# Main Program Loop ################################################
while not _end_of_file

    # Initialise indicator for this line.
    let _line_err = false

    # Handle the trailer.
    if _scratch[1,8] = 'TRAILER|' then
        let _scratch = "Trailer total: ", field(2) using "<<<<<<<<#",
            " Lines counted: ", _line_count using "<<<<<<<<#"
        display _scratch clipped
        call read_ascii() returning _scratch, _end_of_file
        let _field_count = split( "|",_scratch )
        continue while
    end if

    # The line count is here in order to ignore the header and trailer.
    let _line_count = _line_count+1

    # Trap mismatching number of columns error.
    if  _field_count <> _col_count then
        let _scratch =
            " WARNING: Line: ",_line_count using "<<<<<<<<#",
            " The SOURCE and TARGET column counts differ respectively: ",
            _field_count using "<<<<<<<<#", " , ", _col_count using "<<<<<<<<#"
        display _scratch clipped
    end if

    # Order the keys to open the cursor with.
    for _i = 1 to _key_count
        let p[_i] = field( key_pos[_i] )
    end for

    # Record the unique key of every line from the file in a temp table.
    if _reverse_compare then
        call save_key_for_reverse_compare(_key_count)
    end if

    # Do the lookup into the target table.
    if not open_cursor_with( _key_count ) then
        # read lines from the flat file while not _end_of_file.
        call read_ascii() returning _scratch, _end_of_file
        let _field_count = split( "|",_scratch )
        continue while
    end if
    let _fetch_result = fetch_keyed_row()
    if _fetch_result = false or _fetch_result is null then
        call report_missing()
        call read_ascii() returning _scratch, _end_of_file
        let _field_count = split( "|",_scratch )
        continue while
    end if
    # Compare corresponding SOURCE and TARGET columns.
    for _i = 1 to minimum( _field_count,_col_count )
        if k[_i] then continue for end if                # Skip over key elements.
        if c[_i] = '""' or                               # Skip over null named columns.
           c[_i] = "''" then continue for end if         # Skip over null named columns.
        let _qa_count = _qa_count+1
        case _type[_i]
            when _numeric
                call numeric_diff()
            when _character
                if _numeric_checking then
                    if actually_numeric() then
                        call numeric_diff()
                    else
                        call character_diff()
                    end if
                else
                    call character_diff()
                end if
        end case
    end for
    # Count line errors and exit if more than allowed or show progress.
    if _line_err then
        let _line_err_count = _line_err_count + 1 # Count lines with errors.
    end if
    if _line_err_count >= _max_line_err then
        call log_progress()
        let _scratch = "Maximum number of lines with errors reached: ",
            _line_err_count using "<<<<<<<<#"
        display _scratch
        call write_out_ascii( _scratch clipped )
        call end_main()
        exit program 8
    end if
    if not ( _line_count mod _progress_every ) then
        call log_progress()
    end if

    # Read lines from the flat file while not _end_of_file.
    call read_ascii() returning _scratch, _end_of_file
    let _field_count = split( "|",_scratch )

end while  ############### END of Main Program Loop ################

if _reverse_compare then
    call reverse_compare()
end if

call end_main()

end main


####################################################################
# Purpose: Trap array boundary violations.
####################################################################
function array_boundary( n )
define n integer
    if n > 256 then
        let _scratch =
            "Error 2: Recompile this program with array of: ",n,
            " to hold all the columns in this table."
        display _scratch clipped
        exit program 2
    end if
end function {  array_boundary( n )  }


####################################################################
# Purpose: Trap array boundary violations.
####################################################################
function open_cursor_with(keys_)
define keys_ integer
    if keys_ > 20 then
        let _scratch = "Error 3: Change and Recompile this program ",
        " to take ",keys_ using "<<<<<<<<#",
        " keys, in the function open_cursor_with(integer)."
        display _scratch clipped
        exit program 3
    end if
    whenever error call do_nothing
    # Max keys per table found in meta-dat was 13 at the time of writing this program.
    case keys_
    when 1 open target_c using p[1]
    when 2 open target_c using p[1],p[2]
    when 3 open target_c using p[1],p[2],p[3]
    when 4 open target_c using p[1],p[2],p[3],p[4]
    when 5 open target_c using p[1],p[2],p[3],p[4],p[5]
    when 6 open target_c using p[1],p[2],p[3],p[4],p[5],p[6]
    when 7 open target_c using p[1],p[2],p[3],p[4],p[5],p[6],p[7]
    when 8 open target_c using p[1],p[2],p[3],p[4],p[5],p[6],p[7],p[8]
    when 9 open target_c using p[1],p[2],p[3],p[4],p[5],p[6],p[7],p[8],p[9]
    when 10 open target_c using p[1],p[2],p[3],p[4],p[5],p[6],p[7],p[8],p[9],p[10]
    when 11 open target_c using p[1],p[2],p[3],p[4],p[5],p[6],p[7],p[8],p[9],p[10],p[11]
    when 12 open target_c using p[1],p[2],p[3],p[4],p[5],p[6],p[7],p[8],p[9],p[10],p[11],p[12]
    when 13 open target_c using p[1],p[2],p[3],p[4],p[5],p[6],p[7],p[8],p[9],p[10],p[11],p[12],p[13]
    when 14 open target_c using p[1],p[2],p[3],p[4],p[5],p[6],p[7],p[8],p[9],p[10],p[11],p[12],p[13],p[14]
    when 15 open target_c using p[1],p[2],p[3],p[4],p[5],p[6],p[7],p[8],p[9],p[10],p[11],p[12],p[13],p[14],p[15]
    when 16 open target_c using p[1],p[2],p[3],p[4],p[5],p[6],p[7],p[8],p[9],p[10],p[11],p[12],p[13],p[14],p[15],p[16]
    when 17 open target_c using p[1],p[2],p[3],p[4],p[5],p[6],p[7],p[8],p[9],p[10],p[11],p[12],p[13],p[14],p[15],p[16],p[17]
    when 18 open target_c using p[1],p[2],p[3],p[4],p[5],p[6],p[7],p[8],p[9],p[10],p[11],p[12],p[13],p[14],p[15],p[16],p[17],p[18]
    when 19 open target_c using p[1],p[2],p[3],p[4],p[5],p[6],p[7],p[8],p[9],p[10],p[11],p[12],p[13],p[14],p[15],p[16],p[17],p[18],p[19]
    when 20 open target_c using p[1],p[2],p[3],p[4],p[5],p[6],p[7],p[8],p[9],p[10],p[11],p[12],p[13],p[14],p[15],p[16],p[17],p[18],p[19],p[20]

    end case
    if sql_err() then
        display "Error 5: SQLerr number on open target cursor: ", sqlca.sqlcode
        let _scratch = 'Descrip: ', sql_err_get( sqlca.sqlcode )
        display _scratch clipped
        display '  Table: ', _table_name clipped
        display 'In File: ', _input_file_name clipped
        display 'Line No: ', _line_count using "<<<<<<<<#"

        let _scratch = 'Key Col: '
        for _i = 1 to _key_count
            let _scratch = _scratch clipped, " ", c[_i] clipped
        end for
        display _scratch clipped

        let _scratch = 'Key Val: '
        for _i = 1 to _key_count
            let _scratch = _scratch clipped, " ", p[_i]
        end for
        display _scratch clipped

        let _scratch = "   Data: ", split_str()
        display _scratch clipped

        if sql_err() != -1213 then
            exit program 5
        end if
        call max_err_exit()
        return false
    end if
    whenever error stop
    return true
end function {  open_cursor_with(keys_)  }


####################################################################
# Purpose: Report the missing rows from TARGET.
####################################################################
function report_missing()
define i integer
    let _line_err = 1                                   # Set the indicator.
    let _scratch = ''
    for i = 1 to _key_count                             # The key from source.
        let _scratch =
            _scratch clipped, field( key_pos[i] ) clipped, tab()
    end for
    if not _fetch_result then
        let _scratch = _scratch clipped, "Missing"
    else # then _fetch_result is null.
        let _scratch = _scratch clipped, "BadLine"
    end if
    let _scratch = _scratch clipped, 
        tab(), tab(), tab(), _line_count using "<<<<<<<<<<#"
    call write_out_ascii( _scratch clipped )
    call max_err_exit()
end function {  report_missing()  }


####################################################################
# Purpose: Report the mismatching column with its key.
####################################################################
function report_inequality()
define i integer
    let _line_err = true                                     # Set the indicator.
    let _scratch = ''
    for i = 1 to _key_count                                  # The key from source.
        let _scratch =
            _scratch clipped, field( key_pos[i] ) clipped, tab()
    end for
    let _scratch = _scratch clipped,
        c[_i]                                clipped, tab(), # Column name.
        see_a_null( s[_i] clipped )          clipped, tab(), # Value from TARGET.
        see_a_null( field(_i) clipped )      clipped, tab(), # Value from Source.
        see_a_null( _line_count clipped )    clipped, tab(), # Line No from Source File.
        see_a_null( _meta_type[_i] clipped ) clipped, tab(), # Meta Data type.
        see_a_null( _meta_colm[_i] clipped ) clipped, tab(), # Meta Data column.
        see_a_null( _meta_tabl[_i] clipped ) clipped, tab()  # Meta Data table.
    call write_out_ascii( _scratch clipped )
    call max_err_exit()
end function {  report_inequality()  }


####################################################################
# Purpose: Determine if a string contains only numerics.
####################################################################
function actually_numeric()

    # If the product of the string and 1 is null it is not a number.
    case
        when ( s[_i]    *1 ) is null return false
        when ( field(_i)*1 ) is null return false
        otherwise return true
    end case

end function {  actually_numeric()  }


####################################################################
# Purpose: Do the numeric comparison.
####################################################################
function numeric_diff()

   let n[_i] = s[_i]   # First convert to numeric before compare.
   if ch_null( n[_i] ) <> field(_i) then
       call report_inequality()
   end if

end function {  numeric_diff()  }


####################################################################
# Purpose: Do an alpha-numeric comparison.
####################################################################
function character_diff()

    if s[_i] <> field(_i) then
        call report_inequality()
    end if

end function {  character_diff()  }


####################################################################
# Purpose: Log elapsed time.
####################################################################
function log_progress()
     let _scratch = time,
         ", Rows checked: ",        _line_count     using "<<<<<<<<#",
         ", Columns checked: ",     _qa_count       using "<<<<<<<<#",
         ", Rows with errors: ",    _line_err_count using "<<<<<<<<#",
         ", Columns with errors: ", _err_count      using "<<<<<<<<#"
     if _reverse_compare then
         let _scratch = _scratch clipped,
         ", Reverse-compare loss: ", _reverse_err_count using "<<<<<<<<#"
     end if
     display _scratch clipped
end function {  log_progress()  }


####################################################################
# Purpose: Just a place to keep this unweildy peice of code.
# Variable s used to minimize the mess.
####################################################################
function  fetch_keyed_row()
    whenever error call do_nothing
    fetch   target_c into
        s[1],  s[2],   s[3],   s[4],   s[5],   s[6],  s[7],   s[8],   s[9],   s[10],
        s[11], s[12],  s[13],  s[14],  s[15],  s[16], s[17],  s[18],  s[19],  s[20],
        s[21], s[22],  s[23],  s[24],  s[25],  s[26], s[27],  s[28],  s[29],  s[30],
        s[31], s[32],  s[33],  s[34],  s[35],  s[36], s[37],  s[38],  s[39],  s[40],
        s[41], s[42],  s[43],  s[44],  s[45],  s[46], s[47],  s[48],  s[49],  s[50],
        s[51], s[52],  s[53],  s[54],  s[55],  s[56], s[57],  s[58],  s[59],  s[60],
        s[61], s[62],  s[63],  s[64],  s[65],  s[66], s[67],  s[68],  s[69],  s[70],
        s[71], s[72],  s[73],  s[74],  s[75],  s[76], s[77],  s[78],  s[79],  s[80],
        s[81], s[82],  s[83],  s[84],  s[85],  s[86], s[87],  s[88],  s[89],  s[90],
        s[91], s[92],  s[93],  s[94],  s[95],  s[96], s[97],  s[98],  s[99],  s[100],
        s[101],s[102], s[103], s[104], s[105], s[106],s[107], s[108], s[109], s[110],
        s[111],s[112], s[113], s[114], s[115], s[116],s[117], s[118], s[119], s[120],
        s[121],s[122], s[123], s[124], s[125], s[126],s[127], s[128], s[129], s[130],
        s[131],s[132], s[133], s[134], s[135], s[136],s[137], s[138], s[139], s[140],
        s[141],s[142], s[143], s[144], s[145], s[146],s[147], s[148], s[149], s[150],
        s[151],s[152], s[153], s[154], s[155], s[156],s[157], s[158], s[159], s[160],
        s[161],s[162], s[163], s[164], s[165], s[166],s[167], s[168], s[169], s[170],
        s[171],s[172], s[173], s[174], s[175], s[176],s[177], s[178], s[179], s[180],
        s[181],s[182], s[183], s[184], s[185], s[186],s[187], s[188], s[189], s[190],
        s[191],s[192], s[193], s[194], s[195], s[196],s[197], s[198], s[199], s[200],
        s[201],s[202], s[203], s[204], s[205], s[206],s[207], s[208], s[209], s[210],
        s[211],s[212], s[213], s[214], s[215], s[216],s[217], s[218], s[219], s[220],
        s[221],s[222], s[223], s[224], s[225], s[226],s[227], s[228], s[229], s[230],
        s[231],s[232], s[233], s[234], s[235], s[236],s[237], s[238], s[239], s[240],
        s[241],s[242], s[243], s[244], s[245], s[246],s[247], s[248], s[249], s[250],
        s[251],s[252], s[253], s[254], s[255], s[256]
    whenever error stop
    if sql_err() then
        if status = notfound then
            return false
        end if
        let _scratch = "Error 4: SQL err: ", sqlca.sqlcode using "<<<<<<<<#",
            " Database fetch of input line: ", _line_count using "<<<<<<<<#"
        display _scratch clipped

        let _scratch = "Error description: ", sql_err_get( sql_err() )
        display _scratch clipped

        let _scratch = "Bad line: ", split_str()
        display _scratch clipped
        return ""
#       exit program 4
    end if
    return true

end function {  fetch_keyed_row()  }


####################################################################
# Purpose: Get the table name from the user.
####################################################################
function choose_a_table()

call set_pic_dflt( _table_name )
call open_piclist( 'Choose a table from the Meta-Data',3,7 )
declare tables_c cursor for
    select distinct table_name
    from meta_dwh_table_field
    order by 1
foreach tables_c into _table_name
    if addto_piclist( _table_name ) then end if
end foreach
if num_pict( 1,1 ) then end if
let _table_name = get_next_pict()
close tables_c

end function {  choose_a_table()  }


####################################################################
# Purpose: Get the source system from the user.
####################################################################
function choose_source_system()

call set_pic_dflt( _source_system )
call open_piclist( 'Which Source System',8,12 )
declare system_c cursor for
    select distinct source_system_name
    from meta_dwh_table_field
    where table_name = _table_name
    order by 1
foreach system_c into _source_system
    if addto_piclist( _source_system ) then end if
end foreach
if num_pict( 1,1 ) then end if
let _source_system = get_next_pict()
close system_c

end function {  choose_source_system()  }


####################################################################
# Purpose: Get the target system from the user.
####################################################################
function choose_target_system()
define i,j integer,
         s char(150)

whenever error continue
create temp table target_systems (
    target_system varchar(150)
    ) in dwh_report;
whenever error stop

call set_pic_dflt( _target_system )
call open_piclist( 'Choose a Target System Name',8,12 )
declare target_system_c cursor for
    select distinct source_system_name
    from meta_dwh_table_field
foreach target_system_c into _target_system
    let j = split( "/",replace( ":","",_target_system ) )
    for i = 1 to j
        let s = left( field(i) )
        whenever error call tell_error
        insert into target_systems values ( s );
        whenever error stop
    end for
end foreach
declare systems_c cursor for
    select distinct target_system
    from target_systems
    order by target_system
foreach systems_c into _target_system
    if addto_piclist( _target_system ) then end if
end foreach
if num_pict( 1,1 ) then end if
let _target_system = get_next_pict()
close target_system_c

end function {  choose_target_system()  }


####################################################################
# Purpose: Change nulls to something you can see.
####################################################################
function see_a_null( x )
define x    char(4096)
    if x is null then return 'Null' else return x clipped end if
end function {  see_a_null( x )  }


####################################################################
# Purpose: trap SQL errors
####################################################################
function trap_sql( x )
define x    integer
    if sql_err() then
        let _scratch =
            "Error trap_sql( ",x using "<<<<<<<<#", " )",
            " Line: ", _line_count using "<<<<<<<#",
            " SQLerr: ", sql_err(),
            " SQLmsq: ", sql_err_get( sql_err() ),
            " SQL statement: ", _scratch clipped
        display _scratch clipped
        if x = 10 or x = 11 then
            exit program x
        end if
    end if
end function {  trap_sql( x )  }


####################################################################
# Purpose: Compare the columns specified in a header
#          with columns specified by the meta data.
# Data eg: HEADER|COL_ONE|COL_TWO|COL_THREE|...|COL_N|
####################################################################
function compare_header_column_names()
define txt char(16384),
       errs, i integer
    let errs = 0
    let txt =
        "Warning: The -H command line option was not used, ",
        "but a header was found in the input-file; and ",
        "the HEADER and META-DATA mismatch, in the following columns: "
    for i = 1 to maximum( _field_count,_col_count )
        if field(i+1) <> see_a_null( c[i] ) then
            let errs = errs+1
            if errs = 1 then display txt clipped end if
            let txt =
                "    column: ",  i using "<<<<<<<<#",
                " input-file: ", field(i+1),
                " meta-data: ",  see_a_null( c[i] )
            display txt clipped
        end if
    end for
    if errs >= 1 then
        display "    Continuing, using the meta-data layout."
    end if
end function {  compare_header_column_names()  }


####################################################################
# Purpose: Check if the HEADER columns exist in the target table
#          database.
# Data eg: HEADER|COL_ONE|COL_TWO|COL_THREE|...|COL_N|
####################################################################
function check_if_columns_exist()
define i integer
    for i = 1 to _field_count
        # Test if the column from the header is actually in the table.
        call check_if_column_exists(i)
    end for
end function {  check_if_columns_exist()  }


####################################################################
# Purpose: Test if the column from the header is actually in the
#          table in the target database.
# Data eg: HEADER|COL_ONE|COL_TWO|COL_THREE|...|COL_N|
####################################################################
function check_if_column_exists(i)
define txt char(16384), i integer
    let txt =
        'select ', field(i+1), # Use _i+1 offset avoiding initial HEADER|.
        ' from ', _table_name
    whenever error call do_nothing
    prepare col_exists_p from txt
    whenever error stop
    if sql_err() = -217 then
        let c[i] = '""'
        let txt = "Warning: HEADER column number: ",(i+1) using "<<<#", " - ", field(i+1),","
        display txt clipped
        let txt = "    does not exist in the target table: ", _table_name clipped
        display txt clipped
        let txt = "    and will be treated as if a ('') null column had been"
        display txt clipped
        let txt = "    selected to create the input-file..."
        display txt clipped
    end if
end function {  check_if_column_exists()  }


####################################################################
# Purpose: Test if the table from the command-line is actually in the
#          target database.
####################################################################
function check_if_table_exists()
define txt char(16384)

    let txt = 'select * from ', _table_name
    whenever error call do_nothing
    prepare tab_exists_p from txt
    whenever error stop
    if sql_err() = -206 then
        let txt =
            "Error 8: The target table: '",
            "', does not exist in the database: '", _dbase,
            "'.  Examine your meta_qa command line parameters and try 'meta_qa -help'."
        display txt clipped
        exit program 8
    end if
end function {  check_if_table_exists()  }


####################################################################
# Purpose: Show the program parameter usage.
####################################################################
function usage()

display "Usage: meta_qa.4ge [-h][-help][-d db][-t table][-m max-errs][-l line-err-max][-s src-sys][-i input-file][-p progress][-n][-b][-H [-k 1,2,3,...,n,]] [-u user-id][-I interface-no][-x ait-transaction-type] [-r]"
display "   -T target-system  Defaults to DWH."
display "   -d db             Database of target system. Defaults to 'dwh'."
display "   -t target-table   Defaults to MP_CHAIN_SUBCLASS_SN."
display "   -m max-errs       Defaults to 20000 errors in total."
display "   -l line-err-max   Defaults to 20000 lines of errors."
display "   -s source-system  Defaults to MP."
display "   -i input-file     Defaults to mp_chain_subclass_sn."
display "   -p progress       Show progress after every 500? number of input lines."
display "   -n                Don't treat numeric text as numbers.(Eg. 1=0001)."
display "   -b                Batch mode only. No user interface."
display "   -H                Get the column names from the input-file 'HEADER|'."
display "   -k 1,2,3..,n      Use with -H. The primary-key columns in order."
display "                         NB. Specify -H if -k is used."
display "   -u user-id        The unix user_id."
display "   -I interface-no   The unique Meta Data Interface number."
display "   -x ait-trans-type The Transaction Type, unique per AIT Interface."
display "   -r                Reverse comparison from table to file."
display ""
display "  Other limits: keys=20; Columns=256; Col-width=512; Errors=2147483647;"
display "                Line-errors=2147483647; Iput-file-record-width=16384"

end function {  usage()  }


####################################################################
# Purpose: Build the main query from meta-data in the database.
####################################################################
function build_meta_data_main_query()

call write_out_ascii( "-- This is the meta data query used to create the DWH SQL." )
# Prepare meta-data queries.
let _scratch =
    de_dup( ' select field_name,                             ',' ',1 ) clipped,
    de_dup( '        lower(source_field_type),               ',' ',1 ) clipped,
    de_dup( '        lower(source_field_name),               ',' ',1 ) clipped,
    de_dup( '        lower(source_table_name),               ',' ',1 ) clipped,
    de_dup( '        primary_unique_key_ind                  ',' ',1 ) clipped,
    de_dup( ' from meta_dwh_table_field                      ',' ',1 ) clipped,
       cat( ' where table_name           = "',_table_name    clipped ) clipped,
       cat( '"  and ( source_system_name = "',_source_system clipped ) clipped,
    de_dup( '"        or primary_unique_key_ind = "Y" )      ',' ',1 ) clipped,
    de_dup( '   and design_status not matches "*Remove*"     ',' ',1 ) clipped,
    de_dup( ' order by design_sequence                       ',' ',1 )
call write_out_ascii( _scratch clipped )
whenever error call do_nothing
prepare meta_column_q from _scratch
call trap_sql( 8 )
declare meta_column_c cursor for meta_column_q
call trap_sql( 9 )
whenever error stop
call write_out_ascii( '' )

# Develop the query for the DWH meta data.
call write_out_ascii( "-- This is the DWH SQL created from the meta data." )
let _scratch = "select"
foreach meta_column_c into
    _column_name,
    _column_type,
    _source_column_name,
    _source_table_name,
    _key_ind
    let _col_count = _col_count+1
    call array_boundary( _col_count )

    # Add the columns to the select clause.
    let _scratch = _scratch clipped,
        " ", _column_name clipped, ","
    let c[_col_count] = _column_name
    if _key_ind = 'Y' then
        let k[_col_count] = true
        let _key_element = _key_element+1
        let key_pos[_key_element] = _col_count
    else
        let k[_col_count] = false
    end if

    # Record the meta data of each column.
    let _meta_colm[_col_count] = _source_column_name
    let _meta_tabl[_col_count] = _source_table_name
    let _meta_type[_col_count] = _column_type
    if _column_type clipped matches "*NUM*"   or
       _column_type clipped matches "*DEC*"   or
       _column_type clipped matches "*INT*"   or
       _column_type clipped matches "*FLOAT*" or
       _column_type clipped matches "*PIC9*"  or
       _column_type clipped matches "*PIC 9*"
    then
        let _type[_col_count] = _numeric
    else
        let _type[_col_count] = _character
    end if
end foreach
let _key_count = _key_element
let _scratch = rtrim( _scratch,1) clipped, # Remove the last comma.
        " from ", _table_name clipped,
        " where"
# Build the where clause from the key elements.
for _i = 1 to _key_element
    let _j = key_pos[_i]                   # Work around subscript limitation.
    let _scratch = _scratch clipped,
        " ", c[_j] clipped, " = ? and"
end for
let _scratch = rtrim( _scratch,3) # Remove the last "and".

end function {  build_meta_data_main_query()  }


####################################################################
# Purpose: Build the main query from the header in the input-file
#          and the keys from the command line, using the <scratch>-pad.
####################################################################
function build_header_based_main_query()

# Writing to the .sql file here.
call write_out_ascii( "-- The main query is built from the header of the input-file." )

# Set up the meta_data lookup for inserting into the .xls audit trail with errors.
let _scratch =
    "select source_field_type,",
    "       source_field_name,",
    "       source_table_name ",
    "   from meta_dwh_table_field    ",
    "   where lower(table_name) = lower('",_table_name clipped,"')",
    "     and lower(field_name) = lower( ? ) "
whenever error call do_nothing               # Incase the table is not in this database.
prepare meta_p from _scratch
declare meta_c cursor for meta_p
whenever error stop

let _col_count = _field_count -1             # Remove one for the HEADER| column.
let _scratch = "select"
for _i = 1 to _col_count
    call array_boundary( _i )

    let c[_i] = field(_i+1)                  # Use _i+1 offset avoiding initial HEADER|.
    call check_if_column_exists(_i)

    # Add the columns to the select clause.
	if c[_i] is null then let c[_i] = '""' end if
    let _scratch = _scratch clipped,
        " ", c[_i] clipped, ","
    let _type[_i] = _character               # Default to character data type.
    whenever error call do_nothing           # Incase the table is not in this database.
    open meta_c using c[_i]
    fetch meta_c into _meta_type[_i],
                      _meta_colm[_i],
                      _meta_tabl[_i]
    whenever error stop
end for

# Add the where clause to the select.
let _scratch = rtrim( _scratch,1) clipped,   # Remove the last comma.
        " from ", _table_name clipped,
        " where"

# Build the where clause from either meta-data or from command line data.
if _input_keys is null then
    # Use the meta-data to work out the key.
    declare primary_key cursor for select
            field_name,
            lower(source_field_type),
            lower(source_field_name),
            lower(source_table_name)
        from meta_dwh_table_field
        where lower(table_name)         = lower(_table_name)
          and lower(source_system_name) = lower(_source_system)
          and primary_unique_key_ind    = 'Y'
          and design_status not matches "*Remove*"
        order by design_sequence
        ;

    # Initialze the the meta-data key indicator to false.
    for _i = 1 to _col_count
        let k[_i] = false
    end for

    # Get the meta-data keys.
    foreach primary_key
        into _column_name,
            _column_type,
            _source_column_name,
            _source_table_name
        let _key_count = _key_count +1

        # Find the matching column and set the key indicator and data type.
        for _i = 1 to _col_count
            if c[_i] = _column_name then
                let k[_i] = true
                let _meta_type[_i] = _column_type
                let _meta_colm[_i] = _source_column_name
                let _meta_tabl[_i] = _source_table_name
                call make_where_clause( _i,_key_count )
                exit for
            end if
        end for
    end foreach
else
    # Use the key elements specified on the command line.
    if length( _input_keys ) = 1 then
        let _key_count = 1
        call make_where_clause( _input_keys clipped,_key_count )
    else
        let _key_count = split( ",",_input_keys )
        if _key_count is null or _key_count < 1 or _key_count > 20 then
            display "Error 9: the min/max number of key columns specified in ",
                    "-k must be between 1 and 20. Ran with: -k ", _input_keys clipped
            exit program 9
        end if
        for _i = 1 to _key_count
            call make_where_clause( field(_i),_i )
        end for
    end if
end if
let _scratch = rtrim( _scratch,3)           # Remove the last "and".

end function {  build_header_based_main_query()  }


####################################################################
# Purpose: Place the keys into the where clause of the main query.
####################################################################
function make_where_clause( column_no,key_element_no )
define column_no,             # The column no. of the key.
       key_element_no integer # The offset no. of the key element in the key.

let k[column_no] = true
let key_pos[key_element_no] = column_no
let _scratch = _scratch clipped,
    " ", c[column_no] clipped, " = ? and"

end function {  make_where_clause( i )  }


####################################################################
# Purpose: Set the screen window stack up or down based on the user's
#          Key strokes.
####################################################################
function backward_or_forward( i )
define i integer
    if fgl_lastkey() = fgl_keyval("F3") then  # F3 to go back.
        let i = i-1
    else
        let i = i+1
    end if
    return i
end function


####################################################################
# Purpose: Online user interface trap for SQLCA error.
####################################################################
function tell_error()
    call lib_msg_win( 3,sql_err_get( sql_err( ) ) )
end function { tell_error }


####################################################################
# Purpose: Loop through the screens going backward or forward in-case
#          the user wants to correct a mistake in a previous screen.
####################################################################
function screen_loop()
define i,j integer
    let i = 1
    while i <= 8  # Loop through input screens backwards or forwards.
        case i
        when 1
            call choose_target_system()
            let i = backward_or_forward( i )
            if i = 0 then exit program 0 end if
        when 2
            let _dbase =
                get_str_value( 'Enter Target database','dwh' clipped,3,7 )
            let i = backward_or_forward( i )
            if i = 1 then continue while end if
            whenever error call tell_error
            database _dbase
            whenever error stop
        when 3
            call choose_a_table()
            let i = backward_or_forward( i )
        when 4
            let _max_err =
                get_int_value( 'Max errors?',1,2147483647,20000,3,7,
                    'The maximum number of errors to count before exiting.')
            let i = backward_or_forward( i )
            if _max_err is null and i = 4 then let i = 3 end if
        when 5
            let _max_line_err =
                get_int_value( 'Error lines?',1,2147483647,20000,3,7,
                    'The maximum number of input lines with errors before exiting.')
            let i = backward_or_forward( i )
            if _max_line_err is null and i = 5 then let i = 4 end if
        when 6
            call choose_source_system()
            let i = backward_or_forward( i )
        when 7
            let _input_file_name =
                get_str_value( 'Enter the input file name','test_data',3,7 )
            let i = backward_or_forward( i )
            if _input_file_name is null and i = 7 then let i = 6 end if
        when 8
            if get_yn( "Reverse compare table for rows missing input? " ) = 'Y' then
                let _reverse_compare = true
            end if
            let i = backward_or_forward( i )
        when 9
            if get_yn( "Treat numeric text as numbers? (Eg. 1 = 0001)" ) = 'N' then
                let _numeric_checking = false
            end if
            let i = backward_or_forward( i )
        otherwise
            let i = 1
        end case
    end while
end function { screen_loop() }


####################################################################
# Purpose: Exit if maximum errors reached.
####################################################################
function max_err_exit()
    let _err_count = _err_count+1
    if _err_count >= _max_err then
        let _scratch = 'Maximum errors parameter was reached: ', _err_count
        display _scratch clipped
        call write_out_ascii( _scratch clipped )
        call end_main()
        exit program 0
    end if
end function { max_err_exit() }


####################################################################
# Purpose: Standardise the end of run from early exits.
####################################################################
function end_main()
define i integer,
       txt char(16000)
    initialize i to null
    initialize txt to null
    call close_ascii()
    call write_out_ascii( 'End of data.' )
    call write_out_ascii( 'Statistics of the run:' )
    call log_progress()
    call write_out_ascii( _scratch clipped )
    let _scratch = time, " Program ended normally checking table:  ",
        _table_name clipped
    display _scratch clipped
    call write_out_ascii( _scratch clipped )

    # Show columns audited and not audited in this run.
    let _scratch =
        'select field_name ',
        ' from meta_dwh_table_field ',
        ' where lower(table_name) = lower("', _table_name clipped,'")',
        '   and lower(source_system_name) like lower("*',_source_system clipped,'*")',
        '   and lower(field_name) not in ("'
    for i = 1 to _col_count
        let _scratch = _scratch clipped, downshift( c[i] clipped ),'","'
        let txt = txt clipped, downshift( c[i] clipped), tab()
    end for
    call write_out_ascii( 'Columns audited in this run: ' )
    call write_out_ascii( txt clipped )
    let i = length( _scratch ) -2
    let _scratch = _scratch[1,i], ')',
        ' order by design_sequence'
    whenever error call do_nothing                 # Incase this table is not in this database.
    prepare not_meta_p from _scratch
    declare not_meta_c cursor for not_meta_p
    let _scratch = ''
    foreach not_meta_c into _column_name
        let _scratch = _scratch clipped,_column_name,tab()
    end foreach
    whenever error stop
    call write_out_ascii( 'Columns in meta data not audited in this run: ' )
    call write_out_ascii( _scratch clipped )

    let _scratch =
        'Program: meta_qa audit trail. End of run date: ',
        date, ' @ ', time
    display _scratch clipped
    call write_out_ascii( _scratch clipped )
    call close_out_ascii()
    if not file_there( 'meta_qa.log' ) then
        call open_out_ascii_w( 'meta_qa.log' )
        let _scratch =
            "Start time",          tab(),
            "End time",            tab(),
            "Table name",          tab(),
            "Input file name",     tab(),
            "Rows checked",        tab(),
            "Columns checked",     tab(),
            "Rows with errors",    tab(),
            "Columns with errors", tab(),
            "Reverse missing rows",tab(),
            "User Id",             tab(),
            "Interface number",    tab(),
            "AIT Xaction number",  tab()
        call write_out_ascii( _scratch clipped )
    else
        call open_out_ascii_a( 'meta_qa.log' )
    end if
    let _end_time = extend(current year to second)
    let _scratch =
        _start_time,                          tab(),
        _end_time,                            tab(),
        _table_name        clipped,           tab(),
        _input_file_name   clipped,           tab(),
        _line_count        using "<<<<<<<<#", tab(), # Rows checked.
        _qa_count          using "<<<<<<<<#", tab(), # Columns checked.
        _line_err_count    using "<<<<<<<<#", tab(), # Rows with errors.
        _err_count         using "<<<<<<<<#", tab(), # Columns with errors.
        _reverse_err_count using "<<<<<<<<#", tab(), # Reverse missing rows.
        _user_id           clipped,           tab(), # The unix user id.
        _interface_number  using "<<<<<<<<#", tab(), # The unique Meta Data Interface Number.
        _transaction_type  clipped,           tab()  # The unique AIT transaction type.
    call write_out_ascii( _scratch clipped )
    call close_out_ascii()
end function { end_main() }


####################################################################
# Purpose: Build the following SQLs where A,B,C is the unique key.
#         ##Create the temp table.
#          select first 1 A,B,C from target_table into temp temp_source_key_table;
#         ##Empty the temp table.
#          delete from temp_source_key_table where 1=1;
#         ##Insert the source keys into the temp table.
#          insert into temp_source_key_table values (?,?,?);
#         ##Do the reverse comparison.
#          select A,B,C from target_table A where not exists
#          (select A,B,C from temp_source_key_table B
#               where A.A=B.A and A.B=B.B and A.C=B.C ...);
#   Usage: if is_param( "-r" ) then call build_the_reverse_query() end if
####################################################################
function build_the_reverse_query()
define key_string,               # Contains the A,B,C...N column names.
       key_places,               # Contains the ?,?,?...? column value place holders.
       key_join   char(16384),   # Contains where A.A=B.A and A.B=B.B and A.C=B.C ...).
       i,j integer

let key_string = ""
let key_places = ""
let key_join   = ""

for i = 1 to _key_count
    let j = key_pos[i]           # Work around nested subscript limitation.
    let key_string = key_string clipped, c[j] clipped, ","
    let key_places = key_places clipped, "?,"
    let key_join = key_join clipped,
        " A.",c[j] clipped, "=B.",c[j] clipped, " and"
end for
let key_string = rtrim( key_string,1)      # Remove the last "," comma.
let key_places = rtrim( key_places,1)      # Remove the last "," comma.
let key_join = rtrim( key_join,3)          # Remove the last "and".

let _scratch =                             # Create the temp table.
    "select ", key_string clipped,         # A challenge in Oracle.
    " from ", _table_name clipped,
    " where 1=0 into temp temp_source_key_table"
prepare create_the_unique_key_emp_table_p from _scratch
execute create_the_unique_key_emp_table_p

let _scratch =                             # Create insert statement.
    "insert into temp_source_key_table values (",
    key_places clipped, ")"
prepare insert_temp_p from _scratch

let _scratch =                             # Create reverse compare.
    "select ",key_string clipped, " from ", _table_name clipped,
    " A where not exists (select ",key_string clipped,
    " from temp_source_key_table B where ",key_join clipped, ")"
prepare reverse_compare_p from _scratch
declare reverse_compare_c cursor with hold for reverse_compare_p

end function {  build_the_reverse_query() }


####################################################################
# Purpose: Records the input key for reverse comarion at end of job.
#    Note: If the 20 key element limitation is changed, do it here too.
####################################################################
function save_key_for_reverse_compare(keys_)
define keys_ integer
    if keys_ > 20 then
        let _scratch = "Error 3: Change and Recompile this program ",
        " to take ",keys_ using "<<<<<<<<#",
        " keys, in the function open_cursor_with(integer)."
        display _scratch clipped
        exit program 3
    end if
    whenever error call do_nothing
    # Max keys per table found in meta-dat was 13 at the time of writing this program.
    case keys_
    when 1 execute insert_temp_p using p[1]
    when 2 execute insert_temp_p using p[1],p[2]
    when 3 execute insert_temp_p using p[1],p[2],p[3]
    when 4 execute insert_temp_p using p[1],p[2],p[3],p[4]
    when 5 execute insert_temp_p using p[1],p[2],p[3],p[4],p[5]
    when 6 execute insert_temp_p using p[1],p[2],p[3],p[4],p[5],p[6]
    when 7 execute insert_temp_p using p[1],p[2],p[3],p[4],p[5],p[6],p[7]
    when 8 execute insert_temp_p using p[1],p[2],p[3],p[4],p[5],p[6],p[7],p[8]
    when 9 execute insert_temp_p using p[1],p[2],p[3],p[4],p[5],p[6],p[7],p[8],p[9]
    when 10 execute insert_temp_p using p[1],p[2],p[3],p[4],p[5],p[6],p[7],p[8],p[9],p[10]
    when 11 execute insert_temp_p using p[1],p[2],p[3],p[4],p[5],p[6],p[7],p[8],p[9],p[10],p[11]
    when 12 execute insert_temp_p using p[1],p[2],p[3],p[4],p[5],p[6],p[7],p[8],p[9],p[10],p[11],p[12]
    when 13 execute insert_temp_p using p[1],p[2],p[3],p[4],p[5],p[6],p[7],p[8],p[9],p[10],p[11],p[12],p[13]
    when 14 execute insert_temp_p using p[1],p[2],p[3],p[4],p[5],p[6],p[7],p[8],p[9],p[10],p[11],p[12],p[13],p[14]
    when 15 execute insert_temp_p using p[1],p[2],p[3],p[4],p[5],p[6],p[7],p[8],p[9],p[10],p[11],p[12],p[13],p[14],p[15]
    when 16 execute insert_temp_p using p[1],p[2],p[3],p[4],p[5],p[6],p[7],p[8],p[9],p[10],p[11],p[12],p[13],p[14],p[15],p[16]
    when 17 execute insert_temp_p using p[1],p[2],p[3],p[4],p[5],p[6],p[7],p[8],p[9],p[10],p[11],p[12],p[13],p[14],p[15],p[16],p[17]
    when 18 execute insert_temp_p using p[1],p[2],p[3],p[4],p[5],p[6],p[7],p[8],p[9],p[10],p[11],p[12],p[13],p[14],p[15],p[16],p[17],p[18]
    when 19 execute insert_temp_p using p[1],p[2],p[3],p[4],p[5],p[6],p[7],p[8],p[9],p[10],p[11],p[12],p[13],p[14],p[15],p[16],p[17],p[18],p[19]
    when 20 execute insert_temp_p using p[1],p[2],p[3],p[4],p[5],p[6],p[7],p[8],p[9],p[10],p[11],p[12],p[13],p[14],p[15],p[16],p[17],p[18],p[19],p[20]

    end case
    if sql_err() then
        display "Error 0: SQLerr number on exec insert statement: ", sqlca.sqlcode
        let _scratch = 'Descrip: ', sql_err_get( sqlca.sqlcode )
        display _scratch clipped
        display '  Table: ', _table_name clipped
        display 'In File: ', _input_file_name clipped
        display 'Line No: ', _line_count using "<<<<<<<<#"

        let _scratch = 'Key Col: '
        for _i = 1 to _key_count
            let _scratch = _scratch clipped, " ", c[_i] clipped
        end for
        display _scratch clipped

        let _scratch = 'Key Val: '
        for _i = 1 to _key_count
            let _scratch = _scratch clipped, " ", p[_i]
        end for
        display _scratch clipped

        let _scratch = "   Data: ", split_str()
        display _scratch clipped

        if sql_err() != -1213 then
            exit program 5
        end if
        call max_err_exit()
    end if
    whenever error stop
end function { save_key_for_reverse_compare() }


####################################################################
# Purpose: Do the reverse compare from table to file on unique key.
#    Note: If the 20 key element limitation is changed, do it here too.
####################################################################
function reverse_compare()
define
    i integer
foreach reverse_compare_c into
        s[1],  s[2],  s[3],  s[4],  s[5],
        s[6],  s[7],  s[8],  s[9],  s[10],
        s[11], s[12], s[13], s[14], s[15],
        s[16], s[17], s[18], s[19], s[20]
    # Report missing from source.
    let _reverse_err_count = _reverse_err_count + 1
    let _scratch = ''
    for i = 1 to _key_count                # The key from source.
        let _scratch = _scratch clipped,
            s[i] clipped, tab()
    end for
    let _scratch = rtrim( _scratch,-1 ),   # Preserve the tab.
        "NotInFile"
    call write_out_ascii( _scratch clipped )
    call max_err_exit()
end foreach
end function { reverse_compare( n ) }


#EOF
