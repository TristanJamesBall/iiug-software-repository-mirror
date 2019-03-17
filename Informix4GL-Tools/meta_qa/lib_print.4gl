####################################################################
#    @(#) lib_print.4gl 1.1.1.14 97/02/26
# Date  : 94/11/22
# Note  : Native database was eps. refer there for tables.
# Macros:
# -------
#   :! cp % x ; end_function x > %
#   :r ! grep '^function' % | sed 's/function /\#   /' | sort
# Functions in this object:
# -------------------------
#   convert_str( raw_str )
#   drive_rep_box_exit()
#   get_default_printer()
#   get_val_rawstr( raw_str, n)
#   open_printer_list()
#   open_spec_printer_list(p_type)
#   print_rep_box_yn()
#   printer_menu()
#   select_ban_printer()
#   select_printer()
#   select_specific_printer(pr_type)
#   set_graphic_char(vt_bar, hz_bar, t_join, ls_join, rs_join,
#   set_printer_attr( p_attr2, p_attr3, p_attr4,
#   set_printer_char(p_type)
#   set_printer_flags(sp_name)
#   terminated()
####################################################################
#database eps            # Database independent.

globals
    define
     p_lpbm9_bold char(100),
     p_lpbm7_bold char(100),
     p_eject  char(4),
     p_reset char(50),
     p_set char(100),
     p_unset char(50),
     p_landscape char(5),
     p_setxy char(3),
     p_setrule char(5),
     p_rule char(5),
     p_lotica_font char(4),
     p_pitch21 char(6),
     p_pitch25 char(6),
     p_pitch30 char(6),
     p_lpi12  char(6),
     p_courier_font char(5),
     p_medium char(5),
     p_bold char(5),
     p_pitch10 char(6),
     p_lpi6 char(5),
     p_symroman8 char(4),
     p_point12 char(6),
     p_lpi_standard char(6),
     p_vt_bar    char(1),
     p_hz_bar    char(1),
     p_t_join    char(1),
     p_ls_join   char(1),
     p_rs_join   char(1),
     p_cross     char(1),
     p_tlc       char(1),
     p_blc       char(1),
     p_trc       char(1),
     p_brc       char(1),
     p_dcross    char(1),
     p_dvt_bar   char(1),
     p_bt_join   char(1),
     p_dbt_join  char(1),
     p_dt_join   char(1),
     _auto_printer char(30)       # -P
end    globals


##############################################################
#Purpose : Choose a printer type from a pop up menu.
#Inputs  :
#Bounds  :
#See     : select_ban_printer()
#Returns : printer name chosen or 'Exit'
#Author  : DG
##############################################################
function printer_menu()
define choice smallint
define p_n char(20)
define cflag smallint
define p_chosen char(20)

   #open menu for printer types
   call open_piclist( "  Select Printer",6,9)

   declare cs_printer cursor for
        select p_name from tx_printers

   foreach cs_printer into p_n
        call addto_piclist(p_n) returning cflag
   end foreach

   call addto_piclist("Exit") returning cflag
   call choose_from_piclist(1,1) returning cflag
   call close_piclist()

   if cflag =0 then
        return "Exit"
    end if

   let p_chosen = get_next_pict()
   return p_chosen

end function {  printer_menu()  }


#################################################################
# Purpose: set the printer attributes of the chosen printer
# Note   : p_name can be "" for all printer types
# See    : open_printer_list(), select_ban_printer()
# Returns: 0 if printer variables are set, else -1
# Author : DG
#################################################################
function select_specific_printer(pr_type)
    define pr_type char(20)
    define p_set smallint
    define p_str char(256)

   #choose a remote printer
    call open_spec_printer_list(pr_type)  returning p_set, p_str

    case p_set
        when -1 # No printer chosen.
                return -1, ""
                exit case

        when -2 # Print to local printer.
                call select_ban_printer() returning p_set
                if p_set = 0 then
                    return p_set, p_str
                end if
                return p_set, ""
                exit case

        when  0 # Return remote printer chosen.
                return p_set, p_str
                exit case
    end case
    return 0,""
end function {  select_specific_printer(pr_type)  }


#################################################################
#Purpose: set the printer attributes of the chosen printer
#Inputs :
#Bound  :
#See    : open_printer_list(), select_ban_printer()
#Returns: 0 if printer variables are set, else -1
#Author : DG
#################################################################
function select_printer()
    define p_set smallint
    define p_str char(256)
    call select_specific_printer("") returning p_set, p_str
    return p_set, p_str
end function {  select_printer()  }


#################################################################
#Purpose: set the printer attributes of the local printer
#Inputs :
#Bound  :
#See    : printer_menu()
#Returns: 0 if printer variables are set, else -1
#Author : DG
#################################################################
function select_ban_printer()
define p_choice char(20)
define set_attr,set_char smallint

    #choose a printer type eg. Laser
    let p_choice = printer_menu()

    if p_choice = "Exit" then
          return -1
    end if

    #set printer flags and graphic characters
    call set_printer_flags(p_choice) returning set_attr
    call set_printer_char(p_choice) returning set_char

    if set_char and set_attr then
        return 0
    else
        return -1
    end if

end function {  select_ban_printer()  }


######################################################################
# Purpose : Set graphic characters
# Input   :
# Bounds  :
# See     : open_printer_list(), select_ban_printer()
# Returns : true if graphic characters are set, otherwise false
# Author  : DG
######################################################################
function set_printer_char(p_type)
define p_type char(20)
define p_char  array[15] of char(10)
define i smallint
define ascii_str char(10)
define scratch_ char(512)
    whenever error call do_nothing
    let scratch_ =
       "select  p_vt_bar,   p_hz_bar,   p_t_join,  p_ls_join, ",
               "p_rs_join,  p_cross,    p_tlc,     p_blc, ",
               "p_trc,      p_brc,      p_bt_join, p_dvt_bar, ",
               "p_dcross,   p_dbt_join, p_dt_join ",
     "from char_printers  ",
     "where p_name = '", p_type,  "'"
    prepare p_char_printer from scratch_
    declare c_char_printer cursor for p_char_printer
    open c_char_printer
    fetch c_char_printer into
                p_char[1],  p_char[2],  p_char[3],  p_char[4],
                p_char[5],  p_char[6],  p_char[7],  p_char[8],
                p_char[9],  p_char[10], p_char[11], p_char[12],
                p_char[13], p_char[14], p_char[15]
    whenever error stop

    if(sqlca.sqlcode = 0 ) then

        #convert decimal codes into ascii characters
        for i = 1 to 15
            call convert_str( p_char[i] )
                 returning ascii_str
            initialize p_char[i] to null
            let p_char[i] = ascii_str
            initialize ascii_str to null
        end for

        #set graphic characters
        call set_graphic_char(
                p_char[1],   p_char[2],  p_char[3],  p_char[4],
                p_char[5],   p_char[6],  p_char[7],  p_char[8],
                p_char[9],   p_char[10], p_char[11], p_char[12],
                p_char[13],  p_char[14], p_char[15]
                )
        return true

 end if
     return false
end function {  set_printer_char(p_type)  }


#######################################################################
#Purpose : Set printer flags
#Input   :
#Bounds  :
#See     : open_printer_list, select_ban_printer()
#Returns : true if printer attributes are set otherwise false
#Author  : DG
#######################################################################
function set_printer_flags(sp_name)
define p_attr  array[25] of char(100)
define i smallint
define sp_name char(20)
define ascii_str char(50)
define scratch_ char(512)
    whenever error call do_nothing
    let scratch_ = "select      p_eject,     p_reset,      p_landscape, ",
               "p_setxy,        p_setrule,   p_rule,       p_lotica_font, ",
               "p_pitch21,      p_pitch25,   p_pitch30,    p_lpi12, ",
               "p_courier_font, p_medium,    p_bold,       p_pitch10, ",
               "p_lpi6,         p_symroman8, p_point12,    p_lpi_standard, ",
               "p_unset,        p_set,       p_lpbm9_bold, p_lpbm7_bold ",
         "from tx_printers ",
         "where p_name = '", sp_name, "'"
    prepare p_tx_printer from scratch_
    declare c_tx_printer cursor for p_tx_printer
    open c_tx_printer
    fetch c_tx_printer into     p_attr[2],   p_attr[3],    p_attr[4],
                p_attr[5],      p_attr[6],   p_attr[7],    p_attr[8],
                p_attr[9],      p_attr[10],  p_attr[11],   p_attr[12],
                p_attr[13],     p_attr[14],  p_attr[15],   p_attr[16],
                p_attr[17],     p_attr[18],  p_attr[19],   p_attr[20],
                p_attr[21],     p_attr[22],  p_attr[23],   p_attr[24]
    whenever error stop

    if(sqlca.sqlcode = 0 ) then

        if (sp_name != "Kyocera") then
            #convert decimal codes to ascii characters
            for i = 2 to 22
                call convert_str( p_attr[i] )
                     returning ascii_str
                initialize p_attr[i] to null
                let p_attr[i] = ascii_str
                initialize ascii_str to null
            end for
        end if

        #set printer flags
        call set_printer_attr(  p_attr[2],   p_attr[3],    p_attr[4],
                p_attr[5],      p_attr[6],   p_attr[7],    p_attr[8],
                p_attr[9],      p_attr[10],  p_attr[11],   p_attr[12],
                p_attr[13],     p_attr[14],  p_attr[15],   p_attr[16],
                p_attr[17],     p_attr[18],  p_attr[19],   p_attr[20],
                p_attr[21],     p_attr[22],  p_attr[23],   p_attr[24],
                p_attr[25])
        return true
     end if
     return false
end function {  set_printer_flags(sp_name)  }


#####################################################################
#Purpose: initialize the actual printer flags
#Inputs : an array p_attr that contains ascii characters
#Returns:
#See    : set_printer_flags()
#Author : DG
####################################################################
function set_printer_attr( p_attr2, p_attr3, p_attr4,
                           p_attr5, p_attr6, p_attr7,
                           p_attr8, p_attr9, p_attr10,
                           p_attr11, p_attr12, p_attr13,
                           p_attr14, p_attr15, p_attr16,
                           p_attr17, p_attr18, p_attr19,
                           p_attr20, p_attr21,p_attr22,
                           p_attr23, p_attr24,p_attr25)

define p_attr2,  p_attr3,  p_attr4,
       p_attr5,  p_attr6,  p_attr7,
       p_attr8,  p_attr9,  p_attr10,
       p_attr11, p_attr12, p_attr13,
       p_attr14, p_attr15, p_attr16,
       p_attr17, p_attr18, p_attr19,
       p_attr20, p_attr21,p_attr22,
       p_attr23, p_attr24,p_attr25 char(100)

    let p_eject        = p_attr2 clipped
    let p_reset        = p_attr3 clipped
    let p_landscape    = p_attr4 clipped
    let p_setxy        = p_attr5 clipped
    let p_setrule      = p_attr6 clipped
    let p_rule         = p_attr7 clipped
    let p_lotica_font  = p_attr8 clipped
    let p_pitch21      = p_attr9 clipped
    let p_pitch25      = p_attr10 clipped
    let p_pitch30      = p_attr11 clipped
    let p_lpi12        = p_attr12 clipped
    let p_courier_font = p_attr13 clipped
    let p_medium       = p_attr14 clipped
    let p_bold         = p_attr15 clipped
    let p_pitch10      = p_attr16 clipped
    let p_lpi6         = p_attr17 clipped
    let p_symroman8    = p_attr18 clipped
    let p_point12      = p_attr19 clipped
    let p_lpi_standard = p_attr20 clipped
    let p_unset        = p_attr21 clipped
    let p_set          = p_attr22 clipped
    let p_lpbm9_bold   = p_attr23 clipped
    let p_lpbm7_bold   = p_attr24 clipped

end function {  set_printer_attr( p_attr2, p_attr3, p_attr4,  }


########################################################################
#Purpose: initialize the graphic characters
#Inputs : an array p_attr that contains ascii characters
#Returns:
#See    : set_printer_char()
#Author : DG
########################################################################
function set_graphic_char(vt_bar, hz_bar, t_join, ls_join, rs_join,
                          cross, tlc, blc, trc, brc,
                          bt_join, dvt_bar, dcross, dbt_join,dt_join)
define vt_bar char
define hz_bar char
define t_join char
define ls_join char
define rs_join char
define cross char
define tlc char
define blc char
define trc char
define brc char
define bt_join char
define dvt_bar char
define dcross char
define dbt_join char
define dt_join char

     let p_vt_bar   = vt_bar
     let p_hz_bar   = hz_bar
     let p_t_join   = t_join
     let p_ls_join  = ls_join
     let p_rs_join  = rs_join
     let p_cross    = cross
     let p_tlc      = tlc
     let p_blc      = blc
     let p_trc      = trc
     let p_brc      = brc
     let p_bt_join  = bt_join
     let p_dvt_bar = dvt_bar
     let p_dcross   = dcross
     let p_dbt_join = dbt_join
      let p_dt_join  = dt_join

end function {  set_graphic_char(vt_bar, hz_bar, t_join, ls_join, rs_join,  }


################################################################
#Purpose :
#Input   : A character string with the format given by
#           aaa|bbb|ccc|ddd| ect..  where the variables aaa, bbb
#          ect are ascii decimal codes
#Returns : an ascii character string equivalent to the input
#          string.
#Author  : DG
#################################################################
function convert_str( raw_str )
define raw_str char(50)
define ascii_str char(50)
define n smallint
define value smallint

    initialize ascii_str to null
    if( length(raw_str)=0 ) then return ascii_str end if
    initialize ascii_str to null
    let n = 1
    let value = get_val_rawstr( raw_str, n)
    while value > 0
        let ascii_str = ascii_str CLIPPED, ascii value
        let n = n + 1
        let value = get_val_rawstr( raw_str, n )
    end while

    return ascii_str
end function {  convert_str( raw_str )  }


################################################################
#Purpose :
#Input   : A character string with the format given by
#           aaa|bbb|ccc|ddd| ect..  where the variables aaa, bbb
#          ect are ascii decimal codes.
#          The n'th item required
#See     :
#Returns : the integer value of the n'th item in the raw string
#Author  : DG
#################################################################
function get_val_rawstr( raw_str, n)
define raw_str char(50)
define n  smallint
define value smallint
define str_expr char(3)
define dm  smallint
define dn  smallint
define raw_len smallint

    initialize str_expr to null

    let raw_len = length( raw_str )
    let dm = (n-1)*4 + 1
    if (dm >raw_len ) THEN
        let value = -1
        return value
    end if

    let dn = dm + 2
    let str_expr = raw_str[dm,dn]
    let value = str_expr
    return value
end function {  get_val_rawstr( raw_str, n)  }


################################################################
# Purpose : Choose a printer from a picklist. Picklist contains
#             a specified type of printer.
# Input   :
# Returns : 0 if the printer is set, the remote id of the printer
#           selected.
# Author  : MB. 1993.
################################################################
function open_spec_printer_list(p_type)
define p_type char(20)
define  printer   record # like loc_printers.* # Keep libraries generic.
        rid    char(30),
        descr  char(50),
        p_name char(20)
end record
define p_chosen, p_temp_chosen char(80),
       str char(256),
       p_str char(150),
       i smallint

let str = " "
let p_str = " "
let i = 0
# Open list of printers available.
call open_piclist( "  Printer Location             Printer Type", 6,9)

# Get the default unix printer from the environment. "C" func.
let printer.rid = get_default_printer()
let printer.rid = printer.rid clipped

if printer.rid is null then
    if p_type is not null then
        let str = str clipped, " where p_name = ", p_type
    end if
else
    # Exclude default from rest of printers.
    let str = "where rid != '", printer.rid, "'"

    # Get & put it at the TOP of the piclist.
    if p_type is null then
        select * into printer.*
            from loc_printers
            where rid = printer.rid 
    else
        select * into printer.*
            from loc_printers
            where rid = printer.rid
              and p_name = p_type

        let str = str clipped, " and p_name = ", p_type
    end if
    let p_str = printer.descr[1,29], printer.p_name[1,20], printer.rid
    if addto_piclist(p_str clipped) then end if
end if
if addto_piclist("Output to a file") then end if

# Setup cursor for rest of printers.
let str = "select * from loc_printers ", str clipped,
          "order by descr"
prepare printers_s from str
declare cs_printers cursor for printers_s

# Insert the printer location and name into the piclist for the REST.
foreach cs_printers into printer.*
    let p_str = printer.descr[1,29], printer.p_name[1,20], printer.rid
    if addto_piclist(p_str clipped) then end if
end foreach

let i=choose_from_piclist(1,1)
call close_piclist()
if not i then return -1, "" end if
let p_chosen = get_next_pict()

if p_chosen[1,16] = "Output to a file" then
    let str = get_str_value( "Enter file name","report1",6,5 )
    if str is null then return  -1, "" end if
    if split( " ", left(str) ) then end if
    let str = "cat > ", fgl_getenv( "PWD" ), "/",
        field(1), ".prn"
    let _auto_printer = "Kyocera"
    return 0, str
end if

# Local printer chosen.
if p_chosen[1,18] = "Print to BAN Queue" then return -2, "tlp" end if

# Set unix printer command & destination.
let str = "lp -d ", p_chosen[50,69]

# Set global printer flags and graphic characters.
let _auto_printer = p_chosen[30,40]
if  set_printer_flags(_auto_printer)
and set_printer_char( _auto_printer)
then
    return 0, str
else
    return -1, str
end if

end function {  open_spec_printer_list(p_type)  }


################################################################
# Purpose : Chose a printer from a picklist
# Input   :
# Returns : 0 if the printer is set, the remote id of the printer
#           selected.
# Author  : MB
################################################################
function open_printer_list()
define str char(256),
    i smallint

call open_spec_printer_list("") returning i, str
return i, str

end function {  open_printer_list()  }


##########################################################################
# Purpose: print contents of report box.
# Returns:
# Author : MB.
# Date   : 14/10/94
##########################################################################
function print_rep_box_yn()
    define p_set smallint
    define p_str char(256)
    if get_yn( " Print This ? " ) = "Y" then
        call select_printer() returning p_set, p_str
        if p_set = 0 then
            call cat_rep_box( p_str,-1 )
        end if
    end if
end function {  print_rep_box_yn()  }


####################################################################
# Purpose: Terminate message to report box.
# Returns:
# Author : MB.
# Date   : 14/10/94
####################################################################
function terminated()
    if rep_box_open() then
        call rep_box_help( "Report Terminated..." )
        sleep 1
    end if
end function {  terminated()  }


####################################################################
# Purpose: Drive a loop which processes brwse_rep_box() exit statuses
# Returns:
# Refer  : lib_usr.4gl rep_box obeject-class
# Author : MB.
# Date   : 29/05/95
####################################################################
function drive_rep_box_exit()
    if rep_box_open() then
        while true
           call brwse_rep_box()
           case rep_box_stat()
              when 0
                  call terminated()
                  exit while
              when 1
                  call rep_box_help( "Accepted..." )
                  exit while
              when 2
                  call print_rep_box_yn()
           end case
        end while
        call close_rep_box()
    end if
end function {  drive_rep_box_exit()  }


####################################################################
# Purpose: Read the printer from the environment.
# Returns: The unix <p>rinter name or <null>
# Date   : 19/09/95
# Autor  : MB
####################################################################
function get_default_printer()
    return default_printer()
end function {  get_default_printer()  }


####################################################################
# Purpose:
# Returns:
# Date   :
# Autor  :
####################################################################
#EOF

