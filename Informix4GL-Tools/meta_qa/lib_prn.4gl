####################################################################
# SCCS  : @(#) lib_prn.4gl 1.1.1.8 01/07/24
# Date  : Tue Feb 18 15:12:51 USAST 1997
# Autors: Mark Besaans
# Tables: printer_nam, printer_cap, printer_usr.
#         create table printer_usr 
#           (
#             p_unix char(13) not null ,
#             p_user char(13) not null 
#           );
#         create unique index printer_usr1
#             on printer_usr (p_user, p_unix);
#         create table printer_nam 
#           (
#             p_unix char(13),
#             p_type char(13),
#             p_desc char(30)
#           );
#         create table printer_cap 
#           (
#             p_type char(13) not null ,
#             p_capability char(13) not null ,
#             p_cap_string char(100)
#           );
# Macros:
# -------
#   :! cp % x ; end_function x > %
#   :r ! grep '^function' % | sed 's/function /\#   /' | sort
#
#
# Functions in this object.
# -------------------------
#   prep_lib_prn()
#
# Pick lists.
# -----------
#   pick_cap_printer( typ_,r,c )
#   pick_cap_printers( typ_,r,c,mini,maxi )
#   pick_printer( r,c )
#   pick_printers( r,c,mini,maxi )
#   pick_typ_printer( typ_,r,c )
#   pick_typ_printers( typ_,r,c,mini,maxi )
#
# Conversions.
#------------
#   ascii_of_decimal( str_ )
#   usr_to_que( usr_ )
#   set_usr_que( que_,usr_ )
#   upd_usr_que( que_,usr_ )
#   del_usr_que( usr_ )
#   cap_to_string( typ_,cap_ )
#   printer_name( que_ )
#   que_to_type( que_ )
#
# Printer database maintenance.
# -----------------------------
#           DRIVERS.
#   maintain_printers()
#   prn_add_cap()
#   prn_add_nam()
#   prn_addition()
#   prn_del_cap()
#   prn_del_nam()
#   prn_del_typ()
#   prn_deletion()
#   prn_event_init()
#   prn_event_menu()
#   prn_mod_cap()
#   prn_mod_nam()
#   prn_mod_typ()
#   prn_modification()
#           PRIMITIVES.
#   add_cap( typ_,cap_,str_ )
#   add_nam( que_,typ_,desc_ )
#   mod_cap( typ_,cap_,str_ )
#   mod_nam( que_,desc_ )
#   mod_typ( que_,typ_ )
#   del_typ( typ_ )
#   del_cap( typ_,cap_ )
#   del_nam( que_ )
#   del_usr_que( usr_ )
#
####################################################################
# Avoid the 4gl statement, "like", to maintain database independence.
####################################################################
define
    _prn                             # Like table printer_nam.
        record
            p_unix char(13),
            p_type char(13),
            p_desc char(30)
        end record,
    _cap                             # Like table printer_cap.
        record
            p_type char(13),
            p_capability char(13),
            p_cap_string char(100)
        end record,
    _usr                             # Like table printer_usr.
        record
            p_unix char(13),
            p_user char(13)
        end record,

    _event_add_nam,
    _event_add_cap,
    _event_mod_nam,
    _event_mod_typ,
    _event_mod_cap,
    _event_del_nam,
    _event_del_typ,
    _event_del_cap,
    _event_browse,
    _event_exit   smallint,

    _name         char(30),
    _scratch      char(512)

####################################################################
# Purpose: Prepare the cursors for printer tables access.
# Bounds : Call this statement at the top of your main ( or else ).
# Author : MB Tue Feb 18 15:19:09 USAST 1997
####################################################################
function prep_lib_prn()

    # All printers.
    let _scratch = "select * from printer_nam "
    prepare p_printers_q from _scratch
    declare p_printers_c cursor for p_printers_q

    # Printer name.
    let _scratch = "select p_desc    ",
                   "from printer_nam ",
                   "where p_unix = ? "
    prepare p_nam_q from _scratch
    declare p_nam_c cursor for p_nam_q

    # Printers of type.
    let _scratch = "select p_unix,p_desc ",
                   "from printer_nam     ",
                   "where p_type = ?     "
    prepare p_typ_q from _scratch
    declare p_typ_c cursor for p_typ_q

    # All printer capabilities.
    let _scratch = "select * from printer_cap ",
                   "where p_type = ?          "
    prepare p_caps_q from _scratch
    declare p_caps_c cursor for p_caps_q

    # A printer capability string.
    let _scratch = "select p_cap_string    ",
                   "from printer_cap       ",
                   "where p_type       = ? ",
                   "  and p_capability = ? "
    prepare p_str_q from _scratch
    declare p_str_c cursor for p_str_q

    # User's default printer.
    let _scratch = "select p_unix    ",
                   "from printer_usr ",
                   "where p_user = ? "
    prepare p_unix_q from _scratch
    declare p_unix_c cursor for p_unix_q

    # Set user's default printer.
    let _scratch = "insert into printer_usr values ( ?,? )"
    prepare p_ins_user_q from _scratch

    # Update user's default printer.
    let _scratch = "update printer_usr set p_unix = ? where p_user = ?"
    prepare p_upd_user_q from _scratch

    # Delete user's default printer.
    let _scratch = "delete from printer_usr where p_user = ?"
    prepare p_del_user_q from _scratch

    # Delete a printer.
    let _scratch = "delete from printer_nam where p_unix = ?"
    prepare p_del_nam_q from _scratch
    let _scratch = "delete from printer_cap where p_type = ?"
    prepare p_del_type_q from _scratch

    # Add a printer.
    let _scratch = "insert into printer_nam values ( ?,?,? )"
    prepare p_ins_nam_q from _scratch

    # Delete a capability.
    let _scratch = "delete from printer_cap ",
                   "where p_type       = ?  ",
                   "  and p_capability = ?  "
    prepare p_del_cap_q from _scratch

    # Delete all capabilities of a printer type.
    let _scratch = "delete from     ",
                   "printer_cap     ",
                   "where p_type = ?"
    prepare del_typ_q from _scratch

    # Add a capability for a printer type.
    let _scratch = "insert into printer_cap values ( ?,?,? )"
    prepare p_ins_cap_q from _scratch

    # Modify a capability for a printer type.
    let _scratch = "update printer_cap     ",
                   "set p_cap_string   = ? ",
                   "where p_type       = ? ",
                   "  and p_capability = ? "
    prepare p_mod_cap_q from _scratch

    # Modify a unix printer queue name.
    let _scratch = "update printer_nam ",
                   "set p_desc     = ? ",
                   "where p_unix   = ? "
    prepare p_mod_nam_q from _scratch

    # Modify a unix printer queue type.
    let _scratch = "update printer_nam ",
                   "set p_type     = ? ",
                   "where p_unix   = ? "
    prepare p_mod_typ_q from _scratch

    # A unix printer queue type.
    let _scratch = "select p_type    ",
                   "from printer_nam ",
                   "where p_unix = ? "
    prepare q2type_q from _scratch
    declare q2type_c cursor for q2type_q

end function {  prep_lib_prn()  }


####################################################################
# Purpose: A pick list of printers.
# Returns: A single unix printer queue or NULL if no data to pick.
# Author : MB.  Tue Feb 18 15:36:07 USAST 1997
####################################################################
function pick_printer( r,c )
define
    r,c smallint       # Screen row,column.

if pick_printers( r,c,1,1 ) then end if
return substr( get_next_pict(),1,13)

end function {  pick_printer( r,c )  }


####################################################################
# Purpose: Plural of pick_printer().
# Returns: The <n>umber of lines picked by the user
#          or NULL if no data to pick.
# Usage  : let n = pick_printers( 7,12,1,-1 )
#          for i = 1 to n
#              let _scratch = _scratch clipped,
#                  " ",quotes(),
#                  substr( get_next_pict(),1,13 ) clipped,
#                  " ",quotes(), ","
#          end for
# Bounds : You cannot open_piclist() in this for loop.
# Author : MB.  Tue Feb 18 15:40:17 USAST 1997
####################################################################
function pick_printers( r,c,mini,maxi )
define
     r,c        smallint       # Screen row,column.
    ,mini,maxi  smallint       # Number range to pick.

if maxi = 1 then
    let _scratch = "Pick a printer from the following list."
else
    let _scratch = "Pick printers from the following list ."
end if

call open_piclist( _scratch,r,c )
open p_printers_c
while true
    fetch p_printers_c into _prn.*
    if sql_err() = notfound then exit while end if
    let _scratch = _prn.p_unix, " ", _prn.p_type, " ", _prn.p_desc
    if addto_piclist( _scratch ) then end if
end while
return num_pict( mini,maxi )

end function {  pick_printers( r,c,mini,maxi )  }


####################################################################
# Purpose: Lookup printer description.
# Returns: Printer description.
# Author : MB.  Tue Feb 18 16:14:14 USAST 1997
####################################################################
function printer_name( que_ )
define
    que_ char(13)

let _name = ""
open  p_nam_c using que_
fetch p_nam_c into _name
close p_nam_c
return _name

end function {  printer_name( que_ )  }


####################################################################
# Purpose: A pick list of printers of a specific type.
# Returns: A single unix printer queue or NULL if no data to pick.
# Author : MB.  Tue Feb 18 15:36:07 USAST 1997
####################################################################
function pick_typ_printer( typ_,r,c )
define
    typ_ char(13),
    r,c smallint       # Screen row,column.

if pick_typ_printers( typ_,r,c,1,1 ) then end if
return substr( get_next_pict(),1,13)

end function {  pick_typ_printer( typ_,r,c )  }


####################################################################
# Purpose: Plural of pick_typ_printer().
# Returns: The <n>umber of lines picked by the user
#          or NULL if no data to pick.
# Usage  : let n = pick_typ_printers( 7,12,1,-1 )
#          for i = 1 to n
#              let _scratch = get_next_pict()
#          end for
# Bounds : You cannot open_piclist() in this for loop.
# Author : MB.  Tue Feb 18 15:40:17 USAST 1997
####################################################################
function pick_typ_printers( typ_,r,c,mini,maxi )
define
    typ_ char(13),
     r,c        smallint       # Screen row,column.
    ,mini,maxi  smallint       # Number range to pick.

if maxi = 1 then
    let _scratch = "Pick a ", typ_ clipped, " printer."
else
    let _scratch = "Pick ", typ_ clipped, " printers."
end if

call open_piclist( _scratch,r,c )
open p_typ_c using typ_
while true
    fetch p_typ_c into _prn.*
    if sql_err() = notfound then exit while end if
    let _scratch = _prn.p_unix, " ",  _prn.p_desc
    if addto_piclist( _scratch ) then end if
end while
return num_pict( mini,maxi )

end function {  pick_typ_printers( typ_,r,c,mini,maxi )  }


####################################################################
# Purpose: A pick list of capabilities of a specific type of printer.
# Returns: A single unix printer queue or NULL if no data to pick.
# Author : MB.  Wed Feb 19 08:14:37 USAST 1997
####################################################################
function pick_cap_printer( typ_,r,c )
define
    typ_ char(13),
    r,c smallint       # Screen row,column.

if pick_cap_printers( typ_,r,c,1,1 ) then end if
return substr( get_next_pict(),1,13 )

end function {  pick_cap_printer( typ_,r,c )  }


####################################################################
# Purpose: Plural of pick_cap_printer().
# Returns: The <n>umber of lines picked by the user
#          or NULL if no data to pick.
# Usage  : let n = pick_cap_printers( 7,12,1,-1 )
#          for i = 1 to n
#              let _scratch = get_next_pict()
#          end for
# Bounds : You cannot open_piclist() in this for loop.
# Author : MB.  Wed Feb 19 08:14:37 USAST 1997
####################################################################
function pick_cap_printers( typ_,r,c,mini,maxi )
define
    typ_ char(13),
     r,c        smallint       # Screen row,column.
    ,mini,maxi  smallint       # Number range to pick.

if maxi = 1 then
    let _scratch = "Pick a ", typ_ clipped, " printer capability."
else
    let _scratch = "Pick ", typ_ clipped, " printers capability."
end if

call open_piclist( _scratch,r,c )
open p_caps_c using typ_
while true
    fetch p_caps_c into _cap.*
    if sql_err() = notfound then exit while end if
    if addto_piclist( _cap.p_capability ) then end if
end while
return num_pict( mini,maxi )

end function {  pick_cap_printers( typ_,r,c,mini,maxi )  }


####################################################################
# Purpose: Lookup a user's default unix printer queue.
# Returns: The queue name.
# Autor  : MB. Wed Feb 19 08:32:59 USAST 1997
####################################################################
function usr_to_que( usr_ )
define
    usr_ char(13)

let _scratch = ""
open  p_unix_c using usr_
fetch p_unix_c into _scratch
close p_unix_c
return _scratch clipped

end function {  usr_to_que( usr_ )  }


####################################################################
# Purpose: Delete a user's default unix printer queue.
# Returns: The sql_err().
# Autor  : MB.  Wed Feb 19 09:06:54 USAST 1997
####################################################################
function del_usr_que( usr_ )
define
    usr_ char(13)

whenever error call do_nothing
execute p_del_user_q using usr_
whenever error stop
return sql_err()

end function {  del_usr_que( usr_ )  }


####################################################################
# Purpose: Delete a user's default unix printer queue.
# Returns: The sql_err().
# Autor  : MB.  Wed Feb 19 09:06:54 USAST 1997
####################################################################
function set_usr_que( que_,usr_ )
define
    que_,usr_ char(13)

whenever error call do_nothing
execute p_ins_user_q using que_,usr_
whenever error stop

# If duplication, delete and retry.
if sql_err() = -239 then
    if del_usr_que( usr_ ) != 0 then return end if
    call set_usr_que( que_,usr_ )
end if

end function {  set_usr_que( que_,usr_ )  }


####################################################################
# Purpose: Update a user's default unix printer queue.
# Returns: -
# Autor  : MB.  Wed Feb 19 09:06:54 USAST 1997
####################################################################
function upd_usr_que( que_,usr_ )
define
    que_,usr_ char(13)

whenever error call do_nothing
execute p_upd_user_q using que_,usr_
whenever error stop

# If duplication, delete and retry.
if sql_nrows() = 0 then
    call set_usr_que( que_,usr_ )
end if

end function {  upd_usr_que( que_,usr_ )  }


####################################################################
# Purpose: Lookup a printer capability string.
# Returns: The string required to set a printer into a mode.
# Autor  : MB. Wed Feb 19 08:32:59 USAST 1997
####################################################################
function cap_to_string( typ_,cap_ )
define
    typ_,cap_ char(13)

let _scratch = ""
open  p_str_c using typ_,cap_
fetch p_str_c into _scratch
close p_str_c
return _scratch clipped

end function {  cap_to_string( typ_,cap_ )  }


####################################################################
# Purpose: Convert the pipe delimited printer string represented by
#          aaa|bbb|ccc|ddd| ect..  where the variables aaa, bbb
#          etc are ascii decimal codes.
# Returns: A string of ascii characters or NULL if error.
# Usage  : return ascii_of_decimal( cap_to_string( typ_,cap_ ) )
# Autor  : MB. Wed Feb 19 11:04:10 USAST 1997
####################################################################
function ascii_of_decimal( str_ )
define
    n,i  smallint,
    str_ char(512)

let n = split( str_ )
for i = 1 to n
    let _scratch = _scratch[1,i], ascii( field(i ) )
end for
return _scratch[1,n]

end function {  ascii_of_decimal( str_ )  }


####################################################################
# Purpose: Add a capability for a printer type.
# Returns: sql_err().
# Autor  : MB. Wed Feb 19 14:06:05 USAST 1997
####################################################################
function add_cap( typ_,cap_,str_ )
define
    typ_,cap_ char(13),
    str_      char(100)

whenever error call do_nothing
execute p_ins_cap_q using typ_,cap_,str_
whenever error stop

# If duplication, delete and retry.
if sql_err() = -239 then
    if del_cap( typ_,cap_ ) then end if
    if add_cap( typ_,cap_,str_ ) then end if
end if
return sql_err()

end function {  add_cap( typ_,cap_,str_ )  }


####################################################################
# Purpose: Delete a capability for a printer type.
# Returns: sql_err().
# Autor  : MB. Wed Feb 19 14:06:05 USAST 1997
####################################################################
function del_cap( typ_,cap_ )
define
    typ_,cap_ char(13)

whenever error call do_nothing
execute p_del_cap_q using typ_,cap_
whenever error stop
return sql_err()

end function {  del_cap( typ_,cap_ )  }


####################################################################
# Purpose: Modify a capability for a printer type.
# Returns: sql_err().
# Autor  : MB. Wed Feb 19 14:06:05 USAST 1997
####################################################################
function mod_cap( typ_,cap_,str_ )
define
    typ_,cap_ char(13),
    str_      char(100)

whenever error call do_nothing
execute p_mod_cap_q using str_,typ_,cap_
whenever error stop
return sql_err()

end function {  mod_cap( typ_,cap_,str_ )  }


####################################################################
# Purpose: Add a unix printer queue, its type and a description.
# Returns: sql_err() or NULL if error.
# Autor  : MB. Wed Feb 19 14:06:05 USAST 1997
####################################################################
function add_nam( que_,typ_,desc_ )
define
    que_,typ_ char(13),
    desc_     char(100)

if que_ is null or
   typ_ is null or
   desc_ is null
then
    return ""
end if
whenever error call do_nothing
execute p_ins_nam_q using que_,typ_,desc_
whenever error stop
return sql_err()

end function {  add_nam( que_,typ_,desc_ )  }


####################################################################
# Purpose: Delete a unix queue printer.
# Returns: sql_err().
# Autor  : MB. Wed Feb 19 14:06:05 USAST 1997
####################################################################
function del_nam( que_ )
define
    que_ char(13)

whenever error call do_nothing
execute p_del_nam_q using que_
whenever error stop
return sql_err()

end function {  del_nam( que_ )  }


####################################################################
# Purpose: Update the name of a unix printer queue.
# Returns: sql_err().
# Autor  : MB. Wed Feb 19 14:06:05 USAST 1997
####################################################################
function mod_nam( que_,desc_ )
define
    que_ char(13),
    desc_     char(100)

whenever error call do_nothing
execute p_mod_nam_q using desc_,que_
whenever error stop
return sql_err()

end function {  mod_nam( que_,desc_ )  }


####################################################################
# Purpose: Update the type of a unix printer queue.
# Returns: sql_err().
# Autor  : MB. Wed Feb 19 14:06:05 USAST 1997
####################################################################
function mod_typ( que_,typ_ )
define
    que_,typ_ char(13)

whenever error call do_nothing
execute p_mod_typ_q using typ_,que_
whenever error stop
return sql_err()

end function {  mod_typ( que_,typ_ )  }


####################################################################
# Purpose: Lookup the printer type of a unix printer queue.
# Returns: The printer type.
# Autor  : MB.  Wed Feb 19 14:31:06 USAST 1997
####################################################################
function que_to_type( que_ )
define
    que_ char(13)

let _scratch = ""
open q2type_c using que_
fetch q2type_c into _scratch
return _scratch clipped

end function {  que_to_type( que_ )  }


####################################################################
# Purpose: Delete all Capabilities of a printer type.
# Returns: sql_err().
# Autor  : MB.  Wed Feb 19 14:57:21 USAST 1997
####################################################################
function del_typ( typ_ )
define
    typ_ char(13)

whenever error call do_nothing
execute del_typ_q using typ_
whenever error stop
return sql_err()

end function {  del_typ( typ_ )  }


####################################################################
# Purpose: Initialise the events with arbitrary but unique values.
# Returns: -
# Author : MB. Wed Feb 19 16:17:22 USAST 1997
####################################################################
function prn_event_init()
    let _event_add_nam = 1
    let _event_add_cap = 2
    let _event_mod_nam = 3
    let _event_mod_typ = 4
    let _event_mod_cap = 5
    let _event_del_nam = 6
    let _event_del_typ = 7
    let _event_del_cap = 8
    let _event_browse  = 9
    let _event_exit    = 10
end function {  prn_event_init()  }


####################################################################
# Purpose: Present a vertical menu of options.
# Returns: <event>
# Author : MB.  Wed Feb 19 15:39:03 USAST 1997
####################################################################
function prn_addition()
    define choice smallint

    call open_pulli( "Printer|Capability|Exit|",7,6 )
    call set_pulld_help( "Add a unix printer queue to the system",1 )
    call set_pulld_help( "Add a capability to an existing printer",2 )
    call set_pulld_help( "Return to the previous menu",3 )
    let choice = get_pulli_t( "Add To Printer System" )
    call close_pulli()

    case choice
        when 1 return _event_add_nam
        when 2 return _event_add_cap
        when 3 return _event_exit
    end case

end function {  prn_addition()  }


####################################################################
# Purpose: Present a vertical menu of options.
# Returns: <event>
# Author : MB.  Wed Feb 19 15:50:06 USAST 1997
####################################################################
function prn_modification()
    define choice smallint

    let _scratch =
        "Description|",
        "Type|",
        "Capability|",
        "Exit|"
    call open_pulli( _scratch,7,14 )
    call set_pulld_help( "Modify a printer description",1 )
    call set_pulld_help( "Modify a printer type"       ,2 )
    call set_pulld_help( "Modify a printer capability" ,3 )
    call set_pulld_help( "Return to the previous menu" ,4 )
    let choice = get_pulli_t( "Modification Options" )
    call close_pulli()

    case choice
        when 1 return _event_mod_nam
        when 2 return _event_mod_typ
        when 3 return _event_mod_cap
        when 4 return _event_exit
    end case

end function {  prn_modification()  }


####################################################################
# Purpose: Present a vertical menu of options.
# Returns: <event>
# Author : MB.  Wed Feb 19 15:50:06 USAST 1997
####################################################################
function prn_deletion()
    define choice smallint

    let _scratch =
        "Printer|",
        "Type|",
        "Capability|",
        "Exit|"
    call open_pulli( _scratch,7,26 )
    call set_pulld_help( "Delete a printer entirely from the system",1 )
    call set_pulld_help( "Delete all capabilities of this printer type",2 )
    call set_pulld_help( "Delete a single capabililty of a printer type",3 )
    call set_pulld_help( "Return to the previous menu",4 )
    let choice = get_pulli_t( "Delete Printer Attributes" )
    call close_pulli()

    case choice
        when 1 return _event_del_nam
        when 2 return _event_del_typ
        when 3 return _event_del_cap
        when 4 return _event_exit
    end case

end function {  prn_deletion()  }


####################################################################
# Purpose: Present a ring menu of maintenance options.
# Returns: <event>
# Author : MB.  Wed Feb 19 15:33:29 USAST 1997
####################################################################
function prn_event_menu()
define e integer

open window event_win at 4,2 with 2 rows,77 columns attribute( border )

menu "Maintain "
    command key( a ) "Add" "Add a unix printer queue to the system."
        let e=prn_addition()
        if e=_event_exit then continue menu end if
        exit menu
    command "Change" "Change the attributes of a printer"
        let e=prn_modification()
        if e=_event_exit then continue menu end if
        exit menu
    command "Delete" "Delete an attribute of, or an entire printer"
        let e=prn_deletion()
        #let e=message()
        if e=_event_exit then continue menu end if
        exit menu
    command "Browse" "Browse report box"
        let e=_event_browse
        exit menu
    command "Exit" "Exit System"
        let e=_event_exit
        exit menu
end menu
close window event_win
return e

end function {  prn_event_menu()  }


####################################################################
# Purpose: A driver function for this library.
# Returns: -
# Autor  : MB. Wed Feb 19 15:21:40 USAST 1997
####################################################################
function maintain_printers()

call prn_event_init()
if not rep_box_open() then
    call open_rep_box( "Printer Database Maintainance Report Box",9,6 )
end if
let _scratch = "This report box can be browsed"
call rep_box_help( _scratch )
while true
    case prn_event_menu()
        when _event_add_nam    call prn_add_nam()
        when _event_add_cap    call prn_add_cap()
        when _event_mod_nam    call prn_mod_nam()
        when _event_mod_typ    call prn_mod_typ()
        when _event_mod_cap    call prn_mod_cap()
        when _event_del_nam    call prn_del_nam()
        when _event_del_typ    call prn_del_typ()
        when _event_del_cap    call prn_del_cap()
        when _event_browse     call event_box()
        when _event_exit       exit while
    end case
end while
call close_rep_box()

end function {  maintain_printers()  }


####################################################################
# Purpose: A driver function for adding a new printer.
# Returns: -
# Autor  : MB. Wed Feb 19 16:33:58 USAST 1997
####################################################################
function prn_add_nam()
define
    err integer

let err = add_nam(
    get_str_value( "Unix Queue: ","w04pq05",7,2 ),
    get_str_value( "Printer Type: ","Kyocera",9,3 ),
    get_str_value( "Printer Description: ",
        "Laser: Mens Wear ( 5A )",11,4 )
 )
if err is null or err then
    if rep_box_open() then
        let _scratch = "Error adding a new printer: ",
            err_get( err )
        call message_rep_box( _scratch )
    end if
end if

end function {  prn_add_nam()  }


####################################################################
# Purpose: A driver function for adding a new capability
#          to a printer type.
# Returns: -
# Autor  : MB. Wed Feb 19 16:33:58 USAST 1997
####################################################################
function prn_add_cap()
define
    err integer,
    que_,typ_,cap_ char(13)

let typ_ = get_str_value( "Printer Type: ","Kyocera",7,2 )
let cap_ = get_str_value( "Printer Capability: ","set",9,3 )
let _scratch = "!R! RES;FTMD 15; UNIT C;FONT 36; SFA .10, .3, F;FONT 36;EXIT,E;"
let _scratch = get_str_value( "Printer Capability Control String: ",
                                _scratch,11,4 )
let err = add_cap( typ_,cap_,_scratch )
if err is null or err then
    let _scratch = "Error adding a capability: ", err_get( err )
else
    let _scratch = "Added a ",cap_ clipped," capability for ",typ_
end if
if rep_box_open() then call message_rep_box( _scratch ) end if
end function {  prn_add_cap()  }


####################################################################
# Purpose: A driver function to modify a printer description.
# Returns: -
# Autor  : MB. Wed Feb 19 16:33:58 USAST 1997
####################################################################
function prn_mod_nam()
define
    err integer,
    que_ char(13)

let que_ = pick_printer( 7,12 )
if que_ is null then return end if
let _scratch = get_str_value( "Printer Description: ",printer_name( que_ ),11,4)
if _scratch is null then return end if
let err = mod_nam( que_,_scratch )
if err is null or err then
    let _scratch = "Error modifying a description: ", err_get( err )
else
    let _scratch = "Modified ",que_ clipped," description to ",_scratch
end if
if rep_box_open() then call message_rep_box( _scratch ) end if

end function {  prn_mod_nam()  }


####################################################################
# Purpose: A driver function to modify a printer type.
# Returns: -
# Autor  : MB. Wed Feb 19 16:33:58 USAST 1997
####################################################################
function prn_mod_typ()
define
    err integer,
    que_ char(13)

let que_ = pick_printer( 7,12 )
if que_ is null then return end if
let _scratch = "Printer Type ", que_
let _scratch = get_str_value( _scratch,que_to_type( que_ ),11,4 )
if _scratch is null then return end if
let err = mod_typ( que_,_scratch )
if err is null or err then
    let _scratch = "Error modifying type of unix printer queue ",que_ clipped,": ",
        err_get( err )
else
    let _scratch = "Modified type of unix printer queue ",
        que_ clipped,"to ",_scratch
end if
if rep_box_open() then call message_rep_box( _scratch ) end if

end function {  prn_mod_typ()  }


####################################################################
# Purpose: A driver function to modify a printer capability.
# Returns: -
# Autor  : MB. Wed Feb 19 16:33:58 USAST 1997
####################################################################
function prn_mod_cap()
define
    err integer,
    typ_,cap_ char(13)

let typ_ = que_to_type( pick_printer( 7,12 ) )
if  typ_ is null then return end if
let cap_ = pick_cap_printer( typ_,7,12 )
if  cap_ is null then return end if
let _scratch = "Printer ",typ_ clipped," ",cap_ clipped," Control String:"
let _scratch = get_str_value( _scratch, cap_to_string( typ_,cap_ ),11,4 )
if _scratch is null then return end if
let err = mod_cap( typ_,cap_,_scratch )
if err is null or err then
    let _scratch = "Error modifying capability control string: ",
        err_get( err )
else
    let _scratch = "Modified capability control string of ",
        typ_ clipped," ",cap_ clipped," to ", _scratch
end if
if rep_box_open() then call message_rep_box( _scratch ) end if

end function {  prn_mod_cap()  }


####################################################################
# Purpose: A driver function to delete a unix printer queue from the
#          system.
# Returns: -
# Autor  : MB. Wed Feb 19 16:33:58 USAST 1997
####################################################################
function prn_del_nam()
define
    err integer,
    que_ char(13)

let que_ = pick_printer( 7,12 )
if que_ is null then return end if
let _scratch = "Delete unix printer queue ",que_ clipped," ?"
if get_yn( _scratch ) = "N" then return end if
let err = del_nam( que_ )
if err is null or err then
    let _scratch = "Error deleting printer: ", err_get( err )
else
    let _scratch = "Deleted printer: ", que_
end if
if rep_box_open() then call message_rep_box( _scratch ) end if

end function {  prn_del_nam()  }


####################################################################
# Purpose: A driver function to delete all capabilities of a
#          printer type from the system.
# Returns: -
# Autor  : MB. Thu Feb 20 09:09:13 USAST 1997
####################################################################
function prn_del_typ()
define
    err integer,
    typ_ char(13)

let typ_ = que_to_type( pick_printer( 7,12 ) )
if typ_ is null then return end if
let _scratch = "Delete capabilities of printer ",typ_ clipped," ?"
if get_yn( _scratch ) = "N" then return end if
let err = del_typ( typ_ )
if err is null or err then
    let _scratch = "Error deleting printer type capabilities: ", err_get( err )
else
    let _scratch = "Deleted printer type capabilities: ", typ_
end if
if rep_box_open() then call message_rep_box( _scratch ) end if

end function {  prn_del_typ()  }


####################################################################
# Purpose: A driver function to delete a single capability of a
#          printer type from the system.
# Returns: -
# Autor  : MB. Thu Feb 20 09:09:13 USAST 1997
####################################################################
function prn_del_cap()
define
    err integer,
    typ_,cap_ char(13)

let typ_ = que_to_type( pick_printer( 7,12 ) )
if typ_ is null then return end if
let cap_ = pick_cap_printer( typ_,7,12 )
if cap_ is null then return end if
let _scratch = "Delete ",cap_ clipped," capability of printer ",typ_ clipped," ?"
if get_yn( _scratch ) = "N" then return end if
let err = del_cap( typ_,cap_ )
if err is null or err then
    let _scratch = "Error deleting printer type capability: ", err_get( err )
else
    let _scratch = "Deleted printer type capability: ",typ_ clipped," ",cap_
end if
if rep_box_open() then call message_rep_box( _scratch ) end if

end function {  prn_del_cap()  }


####################################################################
# Purpose: Browse and process exit options.
# Returns: -
# Author : MB.  Thu Feb 20 15:29:11 USAST 1997
####################################################################
function event_box()

while true
    call brwse_rep_box()
    case rep_box_stat()
        when 0 exit program
        when 1
            call rep_box_help( "Results from events displayed here can be browsed" )
            exit while
        when 2
            if get_yn( " Print This? " ) = "Y" then
                let _scratch = " lp -d ",pick_printer( 7,12 )
                call cat_rep_box( _scratch,-1 )
            end if
     end case
end while

end function {  event_box()  }


####################################################################
# Purpose:
# Returns:
# Date   :
# Autor  :
####################################################################
#EOF
