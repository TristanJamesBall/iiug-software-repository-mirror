#lib_view2.4gl Ver 1.1.1.3 Last changed 03/08/27
###################################################################
#  Logical System Description:
#  An array is defined at module level and holds data for viewing.
#  The viewer must be opened first.
#  Then the array is filled using the insert function insert_to_viewer().
#  This data cannot exeed the maximum dimensions of the array.
#  The data inserted sets the high water marks of width and depth.
#  The visible data is defined from the top left hand corner to an offset.
#  This top left hand corner must always be within the high water marks.
#  Moving the visible area is done by setting the new location of the
#  top left hand corner with set_loc_viewer().
#  The display_viewer() function must be called after every move to put
#  the new visable data on screen.
#
#  NOTE: This module replaces lib_view.4gl - July 2003   
#
#  #################################################################
#  This module contains the library functions for the
#
#  DRIVER OBJECT-CLASS
#  -------------------
#     view_flat_file()
#     view_flat_file_no_print()
#     view_flat_file_with_custom_menu( file )
#     pic_n_view_a_file()
#     get_file_spec()
#     pic_a_file()
#
#  VIEWER OBJECT-BASE-CLASS.
#  ------------------------
#     open_viewer( row_, col_, rows, cols )
#     re_open_viewer( row_, col_, rows, cols )
#     insert_to_viewer( str )
#     browse_viewer()
#     get_xit_key_viewer()
#     get_loc_viewer()
#     get_max_viewer()
#     set_loc_viewer( row_, col_ )
#     close_viewer()
#     locate_viewer( direction,str )
#     page_up_viewer()
#     page_dn_viewer()
#     page_lft_viewer()
#     page_rht_viewer()
#     tab_up_viewer()
#     tab_dn_viewer()
#     tab_lft_viewer()
#     tab_rht_viewer()
#     curs_up_viewer()
#     curs_dn_viewer()
#     curs_lft_viewer()
#     curs_rht_viewer()
#     display_viewer( row_, col_ )
#     in_data_viewer( row_, col_ )
#     get_patern_viewer(s)
#     next_patern_viewer( str_ )
#     prev_patern_viewer( str_ )
#     valid_file_spec()
#     print_viewer_yn()
#     drive_viewer_exit()
#     cat_viewer()
#     offset_viewer()
#     f1_viewer()
#     write_pipe()
#     allow_print()
#     disallow_print()
#     set_viewer_form( form_)
#     get_viewer_form()
#     set_fkey_message( msg_str )
#     get_fkey_message()
#
# An example VIEWER DRIVER program is provided in
# view_drivr.4gl but please don't let it limit you. This module can be
# used for many purposes in many ways.
#
# Modifications:
# 14/04/03 Tracy-Lee Reaper Cater for use in stores (check FKEY_STANDARD)
#                           and add stipping of control characters from
#                           report strings.
#                           sviewer.per is used in addition to viewer.per
#                           as the function keys are best displayed on the
#                           form and differ according to FKEY_STANDARD.
# 13/05/03 Tracy-Lee Reaper Certain Control Characters need additional work
####################################################################

globals
    define _row array[3000] of char(270)
    define _row_max integer          # Array size, [3000] changed from 1000 LS.
    define _col_max integer          # Array size, (270).
    define _row_high integer         # Rows loaded into array.
    define _col_high integer         # Widest row loaded.
    define _row_marg integer         # Bottom margin.
    define _col_marg integer         # Right margin.
    define _tlc_row integer          # Location of TOP LEFT CORNER -
    define _tlc_col integer          #     of visible window.
    define _vis_rows integer         # Verical size of visible window.
    define _vis_cols integer         # Horizontal size of visible window.
    define _last_key char(10)        # Description of last key pressed.
    define _row_cleared char(1)      # Flag (true or false)
    define _col_cleared char(1)      # Flag (true or false)
    define _search_str char(80)      # Search string
    define _f1 smallint              # Function key assignment number.
    define _curs_err char(76)        # Page and cursor error message.
    define _msg array[7] of char(76) # Function key assignment messages.
    define _max_msgs integer         # Maximum number of F1 key help messages.
    define _win_row integer          # Window opens on this row.
    define _win_col integer          # Window opens on this column.
    define _viewer_open smallint     # True or false from is_viewer_open().
    define _froz_topcol integer      # Frozen top column.
    define _froz_toprow integer      # Frozen top row.
    define _froz_botcol integer      # Frozen bottom column.
    define _froz_botrow integer      # Frozen bottom row.
    #TLR some new necessary globals
    define _print_file  char(80)     # Global variable for print_file
    define _fkey_std    char(1)
    define _stores      char(1)
    define _headoffice  char(1)
    define _can_print   smallint     #Turn printing option on and off. LS
    define _viewer_form char(20)     #Choose custom form when viewing files. LS
    define _fkey_msg    char(50)     #Define menu string on custom form. LS

end globals

####################################################################
# Purpose: To initialize variables used for the viewer functionality.
# Returns:
# Author : L.Schoeman
# Notes  : I have put this function in each view_flat_file wrapper
#        : else problems are encountered with the viewer filling up
#        : and incorrect data displaying ie. variables are not being
#        : initialized.  It is not sufficient to put it only in the 
#        : Main function of your program.
# Date   : 30-06-03
# Refer  :
####################################################################
function init_viewer()
define i integer

call init_options()
options comment line 99

call set_viewer_form( "viewer" )

call get_fkey_env()
let _fkey_std = get_fkey_std()

if _fkey_std = _stores then
    call set_viewer_form( "sviewer" )
end if

let _stores = get_stores()
let _headoffice = get_headoffice()
let _can_print=true
let _fkey_msg=""

let _tlc_row = 1
let _tlc_col = 1
let _win_row = 0
let _win_col = 0
let _row_marg = 0
let _col_marg = 0
let _vis_rows = 0
let _vis_cols = 0
let _froz_topcol = 0
let _froz_toprow = 0
let _froz_botcol = 0
let _froz_botrow = 0
let _curs_err = "Can't go in that direction any more."
let _f1 = 1

# Set the default help strings.
let _max_msgs = 7
if _fkey_std = _stores then
   let _msg[1] = "F1-help F2-Print F3-Up F4-Dn F5-Lft F6-Rht ESC-Return CtrlC-Exit"
else
   let _msg[1] = "F1-help F2-Menu F3-Cncl F4-Prnt F5-Lft F6-Rht F7-Up F8-Dn F10-Accept"
end if
let _msg[2] = "F1-help Ctrl_(T)op-left  Ctrl_(C)entre  Ctrl_(O)ffset"
let _msg[3] = "F1-help SEARCH Ctrl_(N)ext  Ctrl_(F)orwd  Ctrl_(B)ack  Ctrl_(P)rev"
let _msg[4] = "F1-help TAB-LEFT='(<{[' TAB-RIGHT=']}>)' TAB_UP='=+^' TAB-DOWN='-_%'"
let _msg[5] = "F1-help Move Window LEFT='~' RIGHT='!' UP='@' DOWN='#' "
let _msg[6] = "F1-help Re-Size Window LEFT='%' RIGHT='^' UP='&' DOWN='*' "
let _msg[7] = " @(#) lib_view.4gl 1.1.1.13 95/11/14 "
if set_loc_viewer( 1, 1 ) then end if

let _row_max = 3000
let _row_high = 1   
let _col_high = 1
let _col_max = 270
let i = 0
for i = 1 to _row_max
    initialize _row[i] to null
end for

end function{init_viewer}
####################################################################
# Purpose: Establish dimensions and location of presentation area
#          and initialise array.
# Returns:
# Author : MB
# Date   : 28-07-95
# Refer  :
####################################################################
function open_viewer( row_, col_, rows, cols )
define row_, col_ integer # Top left corner of visible area.
define rows, cols integer # Bottom right corner of visible area.
define i integer

#call init_lib()

# Beyond screen boundaries?
if row_<2  then let row_=2  end if
if col_<2  then let col_=2  end if
if rows<4  then let rows=4  end if
if cols<24 then let cols=24 end if
if rows>22 then let rows=22 end if
if cols>77 then let cols=77 end if

# Space for form of 3 lines and 23 characters?
if row_>22-2    then return end if
if col_>77-22   then return end if
if row_+rows>24 then return end if
if col_+cols>79 then return end if

let _win_row = row_
let _win_col = col_
let _row_marg = rows
let _col_marg = cols
let _vis_rows = rows
let _vis_cols = cols
let _row_high = 1  

open window _visable
    at row_, col_
    with _vis_rows rows, _vis_cols columns
    attribute (border)

open form viewer from _viewer_form

display form viewer
let _viewer_open = true

end function {  open_viewer( row_, col_, rows, cols )  }

####################################################################
# Purpose: Re-Establish dimensions and location of presentation area.
# Returns: true or false
# Author : MB
# Date   : 02-11-95
# Refer  :
####################################################################
function re_open_viewer( row_, col_, rows, cols )
define row_, col_ integer # Top left corner of visible area.
define rows, cols integer # Bottom right corner of visible area.
define i integer

# Beyond screen boundaries?
if row_<2  then let row_=2  end if
if col_<2  then let col_=2  end if
if rows<4  then let rows=4  end if
if cols<24 then let cols=24 end if
if rows>22 then let rows=22 end if
if cols>77 then let cols=77 end if

# Space for form of 3 lines and 23 characters?
if row_>22-2    then return false end if
if col_>77-22   then return false end if
if row_+rows>24 then return false end if
if col_+cols>79 then return false end if

# Previously called open_viewer()?
if _row_max is null then return false end if
if is_viewer_open() then call close_viewer() end if

let _win_row = row_
let _win_col = col_
let _row_marg = rows
let _col_marg = cols
let _vis_rows = rows
let _vis_cols = cols
open window _visable
    at row_, col_
    with _vis_rows rows, _vis_cols columns
    attribute (border)

if _fkey_std = _stores then
   open form viewer from "sviewer"
else
   open form viewer from "viewer"
end if
display form viewer
let _viewer_open = true
return true

end function {  re_open_viewer( row_, col_, rows, cols )  }


####################################################################
# Purpose: Fill array elements and set filled area markers.
# Returns: true or false
# Bounds : Cant add more than <_row_max> line elements.
# Author : MB
# Date   : 28-07-95
####################################################################
function insert_to_viewer( str )
define str char(270)

if _row_high >= _row_max then return false end if

#let str = strip_non_alpha_num( str )
let _row_high = ch_null( _row_high ) + 1
let _row[ _row_high ] = str
let _col_high = maximum( length(str), _col_high )
let _row_marg = _row_high-_vis_rows
let _col_marg = _col_high-_vis_cols
let _row_cleared = false
let _col_cleared = false

return true

end function {  insert_to_viewer( str )  }


####################################################################
# Purpose: Allow user to browse in all directions
#          and rout events to their functions.
# Returns:
# Author : MB
# Date   : 28-07-95
# Refer  :
####################################################################
function browse_viewer()
define
    c,                  # First character on screen.
    x,                  # Dummy field.
    e char(1),          # Error flag ( True or False )
       row_, col_ integer

#call set_options(3)
call set_options(1)
let e=display_viewer( _tlc_row, _tlc_col )
#input x without defaults from dummy
input x from dummy
    before field dummy
        let x=_row[_tlc_row][_tlc_col,_tlc_col]
        display x to dummy
        if e = 0 then error _curs_err end if
    after field dummy
        case fgl_lastkey()
            when fgl_keyval("up")     let e=curs_up_viewer()  next field dummy
            when fgl_keyval("left")   let e=curs_lft_viewer() next field dummy
            when fgl_keyval("down")   let e=curs_dn_viewer()  next field dummy
            when fgl_keyval("return") let e=curs_dn_viewer()  next field dummy
            when fgl_keyval("tab")    let e=curs_dn_viewer()  next field dummy
            when fgl_keyval("right")  let e=curs_rht_viewer() next field dummy
        end case
        if x matches "[a-z0-9A-Z]" then
            display " " to dummy
            display x at 1,3 attribute(reverse)
            let _search_str=get_patern_viewer( x )
            call next_patern_viewer( _search_str )
            let x = ""
            next field dummy
        end if
        case x
            when "+" let e=tab_up_viewer()  next field dummy # TAB UP
            when "=" let e=tab_up_viewer()  next field dummy
            when "<" let e=tab_lft_viewer() next field dummy # TAB LEFT
            when "(" let e=tab_lft_viewer() next field dummy
            when "{" let e=tab_lft_viewer() next field dummy
            when "[" let e=tab_lft_viewer() next field dummy
            when "-" let e=tab_dn_viewer()  next field dummy # TAB DOWN
            when "_" let e=tab_dn_viewer()  next field dummy
            when ">" let e=tab_rht_viewer() next field dummy # TAB RIGHT
            when ")" let e=tab_rht_viewer() next field dummy
            when "}" let e=tab_rht_viewer() next field dummy
            when "]" let e=tab_rht_viewer() next field dummy
            when "~" exit input
            when "!" exit input
            when "@" exit input
            when "#" exit input
            when "$" call f1_viewer()
            when "%" exit input
            when "^" exit input
            when "&" exit input
            when "*" exit input
            when "/" call slash_menu_viewer() next field dummy
        end case
        next field dummy
    {defer interrupt} # Must be set in the main of the driver program.
    on key ( interrupt )
         if _fkey_std = _stores then
             exit input
       else
             let e=curs_centre_viewer() # ie. ( control-C )
       end if
    on key ( control-B ) call prev_patern_viewer( _search_str )
    on key ( control-F ) call next_patern_viewer( _search_str )
    on key ( control-N ) call next_patern_viewer( _search_str )
    on key ( control-P ) call prev_patern_viewer( _search_str )
    on key ( control-O ) call offset_viewer()
    on key ( control-T ) let e=curs_home_viewer()
#   on key ( control-Q ) exit input
#   on key ( control-W ) exit input
#   on key ( control-E ) exit input
#   on key ( control-S ) exit input
#   on key ( control-D ) exit input
#   on key ( control-Z ) exit input
    on key ( F1 ) call f1_viewer()
    on key (F2)
         let _last_key = fgl_lastkey()
         exit input
    on key ( F3 )
         if _fkey_std = _stores then
          let e=page_up_viewer()
       else
            let _last_key = fgl_lastkey()
          exit input
       end if
    on key ( F4 )
         if _fkey_std = _stores then
             let e=page_dn_viewer()
         else
            let _last_key = fgl_lastkey()
          exit input
       end if
    on key ( F5 ) let e=page_lft_viewer()
    on key ( F6 ) let e=page_rht_viewer()
    on key ( F7 ) let e=page_up_viewer()
    on key ( F8 ) let e=page_dn_viewer()
    on key ( accept ) let _last_key = fgl_lastkey()
        display " Accepted..." at _vis_rows, 3 attribute ( reverse )
          sleep 2
        exit input
after input
    let _last_key = fgl_lastkey()
    exit input
end input

let _last_key = fgl_lastkey()
case x
    # Move window.
    when "~" let e=re_open_viewer( _win_row,_win_col-4, _vis_rows,_vis_cols)
    when "!" let e=re_open_viewer( _win_row,_win_col+4, _vis_rows,_vis_cols)
    when "@" let e=re_open_viewer( _win_row-4,_win_col, _vis_rows,_vis_cols)
    when "#" let e=re_open_viewer( _win_row+4,_win_col, _vis_rows,_vis_cols)
    # Re-Size window.
    when "%" let e=re_open_viewer( _win_row,_win_col, _vis_rows,_vis_cols-4)
    when "^" let e=re_open_viewer( _win_row,_win_col, _vis_rows,_vis_cols+4)
    when "&" let e=re_open_viewer( _win_row,_win_col, _vis_rows-4,_vis_cols)
    when "*" let e=re_open_viewer( _win_row,_win_col, _vis_rows+4,_vis_cols)
end case

end function {  browse_viewer()  }


####################################################################
# Purpose: Get the key used to exit the browser.
# Reason : These variables are local to this module and can only be
#          accessed from a funtion defined tin this module.
# Returns: <string> containing exit key.
# Author : MB
# Date   : 28-07-95
# Refer  : fgl_keyval("down")
####################################################################
function get_xit_key_viewer()
    return _last_key
end function {  get_xit_key_viewer()  }


####################################################################
# Purpose: Get the current location of the <Top Left Corner> of the
#          visable screen in the <view_array>.
# Returns: <row_>, <col_>umn
# Author : MB
# Date   : 28-07-95
# Refer  :
# Reason : These variables are local to this module and can only be
#          accessed from another 4gl by a funtion defined in this 4gl.
####################################################################
function get_loc_viewer()
    return _tlc_row, _tlc_col
end function {  get_loc_viewer()  }


####################################################################
# Purpose: Get the maxinmum dimensions of the viewer.
# Returns: <row_>, <col_>umn
# Author : MB
# Date   : 28-07-95
# Refer  :
# Reason : These variables are local to this module and can only be
#          accessed from another 4gl by a funtion defined in this 4gl.
####################################################################
function get_max_viewer()
    return _row_max, _col_max
end function {  get_max_viewer()  }


####################################################################
# Purpose: Set the current location of the <Top Left Corner> of the
#          visable screen in the <view_array>.
# Returns: true or false
# Author : MB
# Date   : 28-07-95
# Refer  :
# Reason : These variables are local to this module and can only be
#          accessed from another 4gl by a funtion defined in this 4gl.
####################################################################
function set_loc_viewer( row_, col_ )
define row_, col_ integer

    if not in_data_viewer( row_, col_) then return false end if
    if row_ is null or col_ is null then
        return false
    else
        let _tlc_row = row_
        let _tlc_col = col_
        return true
    end if

end function {  set_loc_viewer( row_, col_ )  }


####################################################################
# Purpose: Clear the <_visable> screen and restore as before opening.
# Returns:
# Author : MB
# Date   : 28-07-95
# Refer  :
####################################################################
function close_viewer()

call restore_options()
close form viewer
close window _visable
let _viewer_open = false

end function {  close_viewer()  }


####################################################################
# Purpose: Search through the <_row>s in <dir>ection
#          for a <str>ing stopping at <to_row>.
# Note   : Forward search is the default.
# Returns: Nulls OR the <row>, <col> location of the string.
# Author : MB
# Date   : 28-07-95
# Refer  : lib_usr.4gl
####################################################################
function locate_viewer( direction, str , to_row )
define
    direction      char(4),
    str, match_str char(80),
    to_row, to_col, step_by, last_, start_col, end_col, row_, col_ integer

    let last_     = _row_high       let step_by = 1
    let start_col = _tlc_col        let row_    = 1
    let end_col   = _col_high       let col_    = 0

    if str is null then return "", "" end if
    let match_str="*",str clipped,"*"

    if direction = "back" then
        let step_by   = -1
        let last_     = 1
        let start_col = 1
        let end_col   = maximum( 1, _tlc_col-1 )
    end if

    # Get the row.
    for row_ = _tlc_row to last_ step step_by

        # Re-set the starting location after first line.
        if row_ <> _tlc_row then
            let start_col = 1
            let end_col = _col_high
        end if

        # In this row?
        if upshift( _row[row_][start_col,end_col] )
            matches upshift( match_str clipped )
        then
            # Where?  Get the column.
            if direction = "back" then
                let col_=last_in_string( str clipped,
                    _row[row_][start_col,end_col] clipped )
                    + start_col -1
            else
                let col_=in_string( str clipped,
                    _row[row_][start_col,end_col] clipped )
                    + start_col -1
            end if
            exit for
        end if
        if row_ = to_row then exit for end if
    end for

    if ch_null( col_ ) = 0 then return "","" end if
    return row_, col_

end function {  locate_viewer( direction, str, to_row )  }


####################################################################
# Purpose:
# Returns: true or false
# Author : MB
# Date   : 28-07-95
# Refer  :
####################################################################
function page_up_viewer()
define new_row, new_col integer

let new_row = _tlc_row-_vis_rows
let new_col = _tlc_col
if not in_data_viewer( new_row, new_col ) then
    let new_row = 1
end if
if not set_loc_viewer( new_row, new_col ) then return false end if
return display_viewer( new_row, new_col )

end function {  page_up_viewer()  }


####################################################################
# Purpose:
# Returns: true or false
# Author : MB
# Date   : 28-07-95
# Refer  :
####################################################################
function page_dn_viewer()
define new_row, new_col integer

let new_row = _tlc_row+_vis_rows
let new_col = _tlc_col
if not in_data_viewer( new_row, new_col ) then
    let new_row = _row_marg
end if
if not set_loc_viewer( new_row, new_col ) then return false end if
return display_viewer( new_row, new_col )

end function {  page_dn_viewer()  }


####################################################################
# Purpose:
# Returns: true or false
# Author : MB
# Date   : 28-07-95
# Refer  :
####################################################################
function page_lft_viewer()
define new_row, new_col integer

let new_row = _tlc_row
let new_col = _tlc_col-_vis_cols
if not in_data_viewer( new_row, new_col ) then
    let new_col = 1
end if
if not set_loc_viewer( new_row, new_col ) then return false end if
return display_viewer( new_row, new_col )

end function {  page_lft_viewer()  }


####################################################################
# Purpose:
# Returns: true or false
# Author : MB
# Date   : 28-07-95
# Refer  :
####################################################################
function page_rht_viewer()
define new_row, new_col integer

let new_row = _tlc_row
let new_col = _tlc_col+_vis_cols
if not in_data_viewer( new_row, new_col ) then
    let new_col = _col_marg
end if
if not set_loc_viewer( new_row, new_col ) then return false end if
return display_viewer( new_row, new_col )

end function {  page_rht_viewer()  }


####################################################################
# Purpose:
# Returns: true or false
# Author : MB
# Date   : 28-07-95
# Refer  :
####################################################################
function curs_up_viewer()

if not set_loc_viewer( _tlc_row-1, _tlc_col ) then return false end if
return display_viewer( _tlc_row, _tlc_col )

end function {  curs_up_viewer()  }


####################################################################
# Purpose:
# Returns: true or false
# Author : MB
# Date   : 28-07-95
# Refer  :
####################################################################
function curs_dn_viewer()

if not set_loc_viewer( _tlc_row+1, _tlc_col ) then return false end if
return display_viewer( _tlc_row, _tlc_col )

end function {  curs_dn_viewer()  }


####################################################################
# Purpose:
# Returns: true or false
# Author : MB
# Date   : 28-07-95
# Refer  :
####################################################################
function curs_lft_viewer()

if not set_loc_viewer( _tlc_row, _tlc_col-1 ) then return false end if
return display_viewer( _tlc_row, _tlc_col )

end function {  curs_lft_viewer()  }


####################################################################
# Purpose:
# Returns: true or false
# Author : MB
# Date   : 28-07-95
# Refer  :
####################################################################
function curs_rht_viewer()

if not set_loc_viewer( _tlc_row, _tlc_col+1 ) then return false end if
return display_viewer( _tlc_row, _tlc_col )

end function {  curs_rht_viewer()  }


####################################################################
# Purpose:
# Returns: true or false
# Author : MB
# Date   : 28-07-95
# Refer  :
####################################################################
function curs_home_viewer()

if not set_loc_viewer( 1,1 ) then return false end if
return display_viewer( _tlc_row, _tlc_col )

end function {  curs_home_viewer()  }


####################################################################
# Purpose:
# Returns: true or false
# Author : MB
# Date   : 28-07-95
# Refer  :
####################################################################
function curs_centre_viewer()
define row_, col_ integer

call get_loc_viewer() returning row_,col_
if not set_loc_viewer( row_,get_centre_col( col_,(_col_high-_vis_cols) ) ) then
    return false
end if
return display_viewer( _tlc_row, _tlc_col )

end function {  curs_centre_viewer()  }



####################################################################
# Purpose: Display the portion of the <view_array> denoted by the
#          top left hand location.
# Returns: true or false
# Author : MB
# Date   : 28-07-95
# Notes  : Frozen titles and columns are controlled through the four
#          variables <_froz_topcol> <_froz_toprow> <_froz_botcol>
#          <_froz_botrow>.   They represent a rectangle of text from
#          the array, which when extended to the right to <_col_high>,
#          represents the frozen titles and when extended down wards,
#          to <_col_high> represents the frozen columns.
#
####################################################################
function display_viewer( row_, col_ )
define row_, col_, arr_loc, scrn_row, tail_, row_offset, col_pos, col_offset  integer
define screen_str char(270)
define pend_ char(1)

    # Setup the row offset.
    let row_offset = row_+_vis_rows-1

    # Clear visable area if beyond display.
    if row_offset > _row_high then
        let row_offset = _row_high
        if not _row_cleared or
            fgl_lastkey() = fgl_keyval("down") or
            fgl_lastkey() = fgl_keyval("return") or
            fgl_lastkey() = fgl_keyval("tab")
        then
            clear window _visable
            let _row_cleared = true
        end if
    else
        let _row_cleared = false
    end if

    # The fullstop is a dummy to prevent display clipping.
    let pend_ = "."

    # Setup the columnar offset.
    let col_offset = col_+_vis_cols-1

    # Clear visable area if beyond displayable data.
#   if col_offset > _col_max then
#       let col_offset = _col_max
    if col_offset > _col_high then
        let col_offset = _col_high
        let pend_ = 1 space
        if not _col_cleared or fgl_lastkey() = fgl_keyval("right") then
            clear window _visable
            let _col_cleared = true
        end if
    else
        let _col_cleared = false
    end if

    # Cut from data array and write to visable area.
    let scrn_row=1
    for arr_loc = row_ to row_offset

        # Beyond high water mark?
        if arr_loc > _row_high then return true end if

        # Frozen titles?
        if _froz_botrow and _froz_botcol and _froz_toprow and _froz_topcol
        then
            # In horizontal frozen title area?
            if scrn_row <= (_froz_botrow - _froz_toprow) then
                let col_pos = minimum(col_+_froz_botcol, col_offset)
                let screen_str = _row[ _froz_toprow+scrn_row-1 ]
                                     [ _froz_topcol, _froz_botcol ],
                                 _row[ _froz_toprow+scrn_row-1 ]
                                     [ col_pos, col_offset ]
            else
                let screen_str = _row[ arr_loc ]
                                     [ _froz_topcol, _froz_botcol ],
                                 _row[ arr_loc ]
                                     [ col_pos, col_offset ]
            end if
        else
            let screen_str = _row[ arr_loc ][ col_, col_offset ], pend_
        end if
        display screen_str at scrn_row, 2

        # Track the visable line on the screen.
        let scrn_row=scrn_row+1
        if scrn_row > _vis_rows then exit for end if
    end for

    return true

end function {  display_viewer( row_, col_ )  }



####################################################################
# Purpose: Determine if a <row_>,<col_>umn location is in displayable data.
# Returns: true or false
# Author : MB
# Date   : 28-07-95
# Note   : <_row_high> and <_col_high> refer to the high water mark
#          of data loaded into the array.
####################################################################
function in_data_viewer( row_, col_ )
define row_, col_ integer
    if row_ > _row_high
    or row_ < 1
    or row_ is null
    or col_ > _col_high
    or col_ < 1
    or col_ is null
    then
        return false
    else
        return true
    end if

end function {  in_data_viewer( row_, col_ )  }


######################################################################
# Purpose : Get a matchable string for a piclist object from user
# Returns : The string
# Authors : JH
# See     : get_pic_match(s)
######################################################################
function get_patern_viewer(s)
    define    s            char(80)
    define    c            char(1)

    let c=s[1]

    let int_flag=0
    input s from title
        on key(F3)
            let int_flag=1
            exit input
    end input

    let s=c clipped,s clipped

    if int_flag then
        return ""
    end if

    return s

end function {  get_patern_viewer(s)  }

####################################################################
# Purpose: Re-positions the visable screen at next occourance of string.
# Returns:
# Author : MB
# Date   : 28-07-95
# Refer  :
####################################################################
function next_patern_viewer( str_ )
define str_ char(80),
       row_, col_, old_row, old_col integer

let row_ = 1
let col_ = 1
let old_row = 1
let old_col = 1

call get_loc_viewer() returning old_row, old_col
if not set_loc_viewer( _tlc_row, _tlc_col+2 ) then
    error "Trap1: Could not set the new location of the visable area"
    sleep 2
end if

call locate_viewer( "forward",str_, old_row-1 ) returning row_, col_
if row_ is null or col_ is null then
    error " Wrapping to top."
    if set_loc_viewer( 1, 1 ) then end if
    call locate_viewer( "forward",str_, old_row-1 ) returning row_, col_
    if row_ is null or col_ is null then
        let row_=old_row
        let col_=old_col
        error " No match of '", str_ clipped, "' found. " sleep 2
    end if
end if
if not set_loc_viewer( row_-_froz_botrow, col_-_froz_botcol ) then
    error "Trap2: Could not set the new location of the visable area"
    sleep 1
end if
if display_viewer(  row_-_froz_botrow, col_-_froz_botcol ) then end if

end function {  next_patern_viewer( str_ )  }


####################################################################
# Purpose: Re-positions the visable screen at previous occourance of string.
# Returns:
# Author : MB
# Date   : 28-07-95
# Refer  :
####################################################################
function prev_patern_viewer( str_ )
define str_ char(80)
define row_, col_ integer
define old_row, old_col integer

call get_loc_viewer() returning old_row, old_col

call locate_viewer( "backward",str_, old_row+1 ) returning row_, col_
if row_ is null or col_ is null then
    error " Wrapping to bottom."
    if set_loc_viewer( _row_high, _col_high ) then end if
    call locate_viewer( "backward",str_, old_row+1  ) returning row_, col_
    if row_ is null or col_ is null then
        error " No match of '", str_ clipped, "' found. "
        let row_=old_row
        let col_=old_col
    end if
end if
if set_loc_viewer( row_, col_ ) then end if
if display_viewer( row_, col_ ) then end if

end function {  prev_patern_viewer( str_ )  }

####################################################################
# Purpose: Display the function key assignments.
# Returns:
# Author : MB
# Date   : 28-07-95
# Refer  :
####################################################################
function f1_viewer()
    display _msg[_f1] at _vis_rows, 3 attribute ( reverse )
    sleep 2
    if _f1 = _max_msgs then
        let _f1=1
    else
        let _f1=_f1+1
    end if
end function {  f1_viewer()  }

####################################################################
# Purpose: Allow the user to specify row and colun offset from the
#          top left hand corner of the viewable data. ie 1,1
# Returns:
# Author : MB
# Date   : 28-07-95
# Refer  :
####################################################################
function offset_viewer()
define row_, col_ integer
call get_loc_viewer() returning row_,col_
let row_ = get_int_value( "Goto Row Number:",1,_row_high,row_,5,5,
         " Enter the Number Of Lines to go down, from the top"
         )
let col_ = get_int_value( "Goto Col Number:",1,_col_high,col_,7,7,
         " Enter the Number Of Characters to go Right, from the Left Hand Edge"
         )
if set_loc_viewer( row_,col_ ) then
    if display_viewer( row_,col_ ) then end if
else
    error _curs_err
end if
end function {  offset_viewer()  }



######################################################################
# Purpose : Output <n_lines> contents of viewer.
# Returns :
# Authors : JH
# Bounds  :
# See     : Copied from cat_rep_box() in lib_usr.4gl
######################################################################
function cat_viewer( pipe_str,n_lines )
    define    pipe_str                char(128)
    define    stmt                    char(256)
    define    lin,stat,n_lines        smallint

    # If <n_lines> < 0 then print ALL lines.
    if n_lines<0 or n_lines is null then
        let n_lines=_row_high
    end if

    # Write lines.
    call open_pipe( pipe_str )
    for lin=1 to n_lines
        call write_pipe( _row[lin] clipped )
    end for
    call close_pipe()

end function {  cat_viewer( pipe_str,n_lines )  }



####################################################################
# Purpose: Offer a picklist of files matching a
#          file specification <file_spec>, for viewing.
# Returns: The picked string.
# Author : MB
# Date   : 19-09-95
# Refer  :
####################################################################
function pic_a_file( title,file_spec,r,c )
define title, file_spec, temp_file, str char(80),
    r,c ,eof,i smallint

    let file_spec = valid_file_spec( de_dup(file_spec," ",1 ))
    if file_spec is null  then
        error "Can't create list of those files." sleep 1
        return ""
    end if
    let temp_file = "/tmp/pic_a_file.", get_my_pid() using "<<<<<"
    let str = "ls ", file_spec clipped, " > ", temp_file, " 2>/dev/null"
    if _run( str ) then return "" end if

    if open_ascii( temp_file ) = 1 then
        error "Could not open the list of files." sleep 1
        return ""
    end if

    call open_piclist( title, r,c )

    let i=1
    let eof = false
    call read_ascii() returning str, eof
    while not eof and i < 3000
        if not addto_piclist( str ) then
            error " Picklist is full."
            exit while
        end if
        call read_ascii() returning str, eof
        let i=i+1
    end while
    call close_ascii()
    let str = "rm ", temp_file, " 2>/dev/null"
    if _run( str ) then end if

    if choose_from_piclist( 0,1 ) then end if
    call close_piclist()
    return get_next_pict() clipped

end function {  pic_a_file( file_spec,r,c )  }


####################################################################
# Purpose: Offer a list of file extentions.
# Returns: File extention string.
# Author : MB
# Date   : 28-07-95
# Refer  :
####################################################################
function get_file_spec( dflt,r,c )
define r,c, got_it smallint,
       dflt char(10),
       str  char(128)

if dflt is null then
    let str = "*|*.*|Other|Exit|"
else
    let str = dflt clipped, "|*.*|Other|Exit|"
end if
call open_pulli( str, r,c )
let str = "View ANY ", dflt, " files"
call set_pulld_help( str,1 )
call set_pulld_help( "View any .extention file in the current directory",2 )
call set_pulld_help( "Specify your own file specifications ( multiple words allowed )",3 )
call set_pulld_help( "Return without choosing",4 )
call get_pulli_t(" File Extention ") returning got_it
call close_pulli()
case got_it
    when 1 return "*.prn"
    when 2 return "*.*"
    when 3 return left(
                  get_str_value( "Enter file specification(s)","*.prn",6,5 )
                  ) clipped
    when 4 return ""
end case
return got_it

end function {  get_file_spec( r,c )  }


####################################################################
# Purpose: Presents a list of files which will be deleted.
# Returns: -
# Author : MB
# Date   : 28-07-95
####################################################################
function pic_n_delete_a_file( spec,r,c )
define r,c smallint,
       spec char(80),
       file char(80),
       title char(80),
       str char(128)

if spec is null then
    let spec = get_file_spec( "*.prn",r,c )
    if  spec is null then return end if
end if
let title="Delete a file"
let file = pic_a_file( title,spec, r,c )

while true
    if  file is null then return end if
    let str = "rm ", file
    if _run( str ) then error "Can't delete ", file end if
    let file = pic_a_file( title,spec, r,c )
end while

end function { pic_n_delete_a_file( spec,r,c ) }



####################################################################
# Purpose: Presents a list of files which can be viewed.
# Returns: -
# Author : MB
# Date   : 28-07-95
# Note   : re_open_piclist() was developed for use here.
####################################################################
function pic_n_view_a_file( spec,r,c )
define r,c smallint,
       spec char(80),
       file char(80),
       title char(80)

if spec is null then
    let spec = get_file_spec( "*.prn",r,c )
    if  spec is null then return end if
end if
let title="View a file"
let file = pic_a_file( title,spec, r,c )

while true
    if  file is null then return end if
    if view_flat_file( file ) then end if
    if picklist_title()=title then
        if not re_open_piclist() then return end if
    else
        let file = pic_a_file( title,spec, r,c )
        continue while
    end if
    if choose_from_piclist( 0,1 ) then end if
    call close_piclist()
    let file = get_next_pict()
end while

end function { pic_n_view_a_file( spec,r,c ) }



####################################################################
# Purpose: To view unix flat files.
# Returns: -
# Author : MB
# Date   : 28-07-95
# Refer  :
####################################################################
function view_flat_file( file )
    define str char(512)
    define s_str char(512)                  #Stripped String
    define eof integer
    define file char(80)
    define err integer
    define shell char(256)
    define i integer
     define subs_str   char(2)

#call init_lib() # do in the main.
#call init_options()
#options form line 3
call init_viewer() 
call open_viewer( 2,2, 22,77 )

if file is null then return "" end if
let _print_file = file
if open_ascii( file ) = 1 then
    error "Could not open input file"
    return ""
end if

let eof = false
let i = 0                              # For C compiler.
let subs_str = ASCII 27, "?"
call read_ascii() returning str, eof
while not eof and i < 3000
#    call strip_non_alpha_num_spc(str) returning s_str     #TLR strip out valid chars
     let s_str = strip_non_alpha_num_spc(replace(subs_str," ",str))
     if length(s_str) >= 1 then                            #TLR strip empty lines
       let i=i+1
       if not insert_to_viewer( s_str ) then
           error " Viewer is full."
           exit while
       end if
    end if
    call read_ascii() returning str, eof
end while
call close_ascii()

#defer interrupt
call drive_viewer_exit()
call close_viewer( )
return true

end function {  view_flat_file( file ) }

####################################################################
# Purpose: To view unix flat files, without the option to print.
# Returns: -
# Author : Linda Schoeman
# Date   : 30 May 2003
# Refer  :
####################################################################
function view_flat_file_no_print( file )
    define str char(512)
    define s_str char(512)                  #Stripped String
    define eof integer
    define file char(80)
    define err integer
    define shell char(256)
    define i integer
    define subs_str   char(2)

#call init_lib() # do in the main.
#call init_options()
#options form line 3
call init_viewer() 
call open_viewer( 2,2, 22,77 )

if file is null then return "" end if
let _print_file = file
if open_ascii( file ) = 1 then
    error "Could not open input file"
    return ""
end if

call disallow_print()

let eof = false
let i = 0                              # For C compiler.
let subs_str = ASCII 27, "?"
call read_ascii() returning str, eof
while not eof and i < 3000
#    call strip_non_alpha_num_spc(str) returning s_str     #TLR strip out valid chars
     let s_str = strip_non_alpha_num_spc(replace(subs_str," ",str))
     if length(s_str) >= 1 then                            #TLR strip empty lines
       let i=i+1
       if not insert_to_viewer( s_str ) then
           error " Viewer is full."
           exit while
       end if
    end if
    call read_ascii() returning str, eof
end while
call close_ascii()

#defer interrupt
call drive_viewer_exit()
call close_viewer( )
return true

end function {  view_flat_file_no_print( file ) }

####################################################################
# Purpose: To view unix flat files, with a customised menu.
# Returns: -
# Author : Linda Schoeman
# Date   : 30 June 2003
# Refer  :
####################################################################
function view_flat_file_with_custom_menu( file )
    define str char(512)
    define s_str char(512)                  #Stripped String
    define eof integer
    define file char(80)
    define err integer
    define shell char(256)
    define i integer
    define subs_str   char(2)

#call init_lib() # do in the main.
#call init_options()
#options form line 3
call init_viewer() 
call set_viewer_form("cviewer")
call set_fkey_message("F3-Up  F4-Down  CtrlC-Exit") 
let _msg[1]=get_fkey_message()

call open_viewer( 2,2, 22,77 )

if file is null then return "" end if
let _print_file = file
if open_ascii( file ) = 1 then
    error "Could not open input file"
    return ""
end if

call disallow_print()

let eof = false
let i = 0                              # For C compiler.
let subs_str = ASCII 27, "?"
call read_ascii() returning str, eof
while not eof and i < 3000
#    call strip_non_alpha_num_spc(str) returning s_str     
     #TLR strip out valid chars
     let s_str = strip_non_alpha_num_spc(replace(subs_str," ",str))
     if length(s_str) >= 1 then                            
       #TLR strip empty lines
       let i=i+1
       if not insert_to_viewer( s_str ) then
           error " Viewer is full."
           exit while
       end if
    end if
    call read_ascii() returning str, eof
end while
call close_ascii()

#defer interrupt
call drive_viewer_exit()
call close_viewer( )
return true

end function {  view_flat_file_with_custom_menu( file ) }

####################################################################
# Purpose: To turn off printing option when viewing a file, by
#          setting to false modular global variable _can_print.
# Returns:
# Author : Linda Schoeman
# Date   : 30 May 2003
# Refer  :
####################################################################
function disallow_print()

let _can_print=false

end function {disallow_print}

####################################################################
# Purpose: To turn on printing option when viewing a file, by
#          setting to true modular global variable _can_print.
# Returns:
# Author : Linda Schoeman
# Date   : 30 May 2003
# Refer  :
####################################################################
function allow_print()

let _can_print=false

end function {allow_print}

####################################################################
# Purpose: Drive brwse_viewer() exit statuses loop.
# Returns:
# Refer  : lib_usr.4gl viewer obeject-class
# Author : MB.
# Date   : 29/05/95
# Note   : This function can be copied and modified to change the
#          function key meanings and the contents of the display.
####################################################################
function drive_viewer_exit()
    while true
        call browse_viewer()
        case get_xit_key_viewer()
            when fgl_keyval("F2")
                #New functionality to disable print - L.Schoeman
                if _can_print=false then
                    display " The printing function has been disabled ..."
                        at _vis_rows, 3 attribute ( reverse )
                    sleep 2
                else
                    if _fkey_std = _stores then
                        call print_viewer_yn()
                    end if
                end if
            when fgl_keyval("F3")
                if _fkey_std = _stores then
                else
                     exit while
                end if
            when fgl_keyval("F4")
                if _fkey_std = _stores then
                else
                    call print_viewer_yn()
                end if
            when fgl_keyval("ACCEPT")
                exit while
            when fgl_keyval("INTERRUPT")
                exit while
      end case
    end while
end function {  drive_viewer_exit() }


##########################################################################
# Purpose: print contents of report box.
# Returns:
# Author : MB.
# Date   : 14/10/94
# Modifications:
# Tracy-Lee Reaper 17/04/03 select_printer needs table loc_printers to exist
#                  if it does not exist then just print to default printer
##########################################################################
function print_viewer_yn()
    define p_set smallint
    define p_str char(256)

    if get_yn( " Print This ? " ) = "Y" then
          if got_loc_printers() then
           call select_printer() returning p_set, p_str
           if p_set = 0 then
              call cat_viewer( p_str,-1 )
           end if
        else
              display "Printing to Default Printer"
              sleep 2
             let p_str = "lpr ", _print_file clipped
              run p_str clipped
        end if
    end if

end function {  print_viewer_yn() }


####################################################################
# Purpose: Removes any word from <file_spec> that is not a file.
# Returns: New valid <n_spec> string. Could be null.
# Author : MB
# Date   : 22/09/95
# Refer  : UNIX command "test".
####################################################################
function valid_file_spec( file_spec )
    define file_spec,n_spec,word,s char(80)

    let word = lib_get_del_fld( " ",1,file_spec )
    if word is null then return ""  end if
    let s =  "[ -f ", word clipped, " ]"
    if not _run( s ) then let n_spec = word end if

    while true
        let word = lib_get_next_del( " ",file_spec )
        if word is null then exit while end if
        let s = "[ -f ", word clipped, " ]"
        if not _run( s ) then
            let n_spec = n_spec clipped, " ", word
        end if
    end while

    return n_spec

end function { valid_file_spec( file_spec ) }


####################################################################
# Purpose: Tab up 8 lines or to top of data if move is possible.
# Returns: true or false
# Author : MB
# Date   : 05/10/95
# Refer  :
####################################################################
function tab_up_viewer()
define i smallint

let i=0
if _tlc_row <= 1 then return false end if
for i = _tlc_row-8 to _tlc_row
    if in_data_viewer( i, _tlc_col ) then exit for end if
end for
if not set_loc_viewer( i, _tlc_col ) then return false end if
return display_viewer( _tlc_row, _tlc_col )

end function {  tab_up_viewer()  }


####################################################################
# Purpose: Tab down 8 lines or to top of data if move is possible.
# Returns: true or false
# Author : MB
# Date   : 05/10/95
# Refer  :
####################################################################
function tab_dn_viewer()
define i smallint

let i=0
for i = _tlc_row+8 to _tlc_row
    if in_data_viewer( i, _tlc_col ) then exit for end if
end for
if not set_loc_viewer( i, _tlc_col ) then return false end if
return display_viewer( _tlc_row, _tlc_col )

end function {  tab_dn_viewer()  }


####################################################################
# Purpose: Tab left 8 lines or to top of data if move is possible.
# Returns: true or false
# Author : MB
# Date   : 05/10/95
# Refer  :
####################################################################
function tab_lft_viewer()
define i smallint

let i=0
if _tlc_col <= 1 then return false end if
for i = _tlc_col-8 to _tlc_col
    if in_data_viewer( _tlc_row, i ) then exit for end if
end for
if not set_loc_viewer( _tlc_row, i ) then return false end if
return display_viewer( _tlc_row, _tlc_col )

end function {  tab_lft_viewer()  }


####################################################################
# Purpose: Tab right 8 lines or to top of data if move is possible.
# Returns: true or false
# Author : MB
# Date   : 05/10/95
# Refer  :
####################################################################
function tab_rht_viewer()
define i smallint

let i=0
for i = _tlc_col+8 to _tlc_col
    if in_data_viewer( _tlc_row, i ) then exit for end if
end for
if not set_loc_viewer( _tlc_row, i ) then return false end if
return display_viewer( _tlc_row, _tlc_col )

end function {  tab_rht_viewer()  }


####################################################################
# Purpose: Determine if the viewer has been opened before.
# Returns: True or False
# Author : MB
# Date   : 02/11/95
####################################################################
function is_viewer_open()
    return ch_null(_viewer_open)
end function { is_viewer_open() }


####################################################################
# Purpose: Present a ring menu of options.
# Returns:
# Author : MB
# Date   : 03/11/95
# Refer  : Lotus 123.
####################################################################
function slash_menu_viewer()
    open window slash_win at 4,2 with 2 rows,77 columns attribute(border)

    menu "Reports "
        command "Titles" "Freeze columns and titles by top left and bottom right points"
            if _froz_topcol and _froz_toprow then
                call get_loc_viewer() returning _froz_botrow, _froz_botcol
                if _froz_botrow >= _vis_rows-8 or
                   _froz_botcol >= _vis_cols-8
                then
                    error "Frozen titles area exeeds sane size for this window"
                    let _froz_botrow = 0
                    let _froz_botcol = 0
                end if
            else
                call get_loc_viewer() returning _froz_toprow, _froz_topcol
            end if
            exit menu
        command "Clear" "Un-freeze all frozen rows and columns"
            let _froz_toprow = 0
            let _froz_topcol = 0
            let _froz_botrow = 0
            let _froz_botcol = 0
            exit menu
        command "Exit" "Leave this menu"
            exit menu
        command key(f3) ""
            exit menu
    end menu
    close window slash_win
    if _froz_topcol and _froz_toprow then
        if set_loc_viewer(_froz_toprow, _froz_topcol) then end if
        if display_viewer( _froz_toprow, _froz_topcol) then end if
    end if

end function { slash_menu_viewer() }


####################################################################
# Purpose: Check whether loc_printers exists in our database
# Returns: True/False
# Author : Tracy-Lee Reaper
# Date   : 22/04/03
# Refer  :
####################################################################
function got_loc_printers()
define prn_cnt     smallint

let prn_cnt = 0
select tabname from systables where tabname = "loc_printers"

if sqlca.sqlcode = 0 then
   select count(*) into prn_cnt
   from loc_printers
else
    return false
end if

if prn_cnt = 0 then
    return false
else
    return true
end if

end function  {  got_loc_printers()  }
####################################################################
# Purpose:
# Returns:
# Author : MB
# Date   : 06/11/95
# Refer  :
####################################################################
# Purpose: to set the form used by the viewer library because it
#          needs the comments in the form to be customised.
# Returns: -
# Author : MB
# Date   : Mon Jun 30 16:06:04 USAST 2003
# Refer  : get_viewer_form()
####################################################################
function set_viewer_form( form_ )
define form_ char(20)
let _viewer_form = form_
end function  {  set_viewer_form( form_ )  }

####################################################################
# Purpose: To return the name of the form to be used by the viewer
#          library for customisation of the comments section.
# Returns:
# Author : L.Schoeman
# Date   : 30-06-03
# Refer  : set_viewer_form()
####################################################################
function get_viewer_form()

return _viewer_form

end function { get_viewer_form }
####################################################################
# Purpose: To display a customised menu when viewing a flat file.
# Returns: message string
# Author : L.Schoeman
# Date   : 13/06/03
# Refer  :
####################################################################
function set_fkey_message(msg_str)
define msg_str    char(100)

let _fkey_msg=msg_str clipped

end function { set_fkey_message() }
####################################################################
# Purpose: Get the customised menu to display in viewer.
# Returns:
# Author : L.Schoeman
# Date   : 13/06/03
# Refer  :
####################################################################
function get_fkey_message()

return _fkey_msg

end function {get_fkey_message() }
####################################################################
#EOF
