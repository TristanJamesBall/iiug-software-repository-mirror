#   @(#) lib_usr.4gl 1.1.1.49 03/05/05
# NAME    : lib_usr.4gl
# PURPOSE : User interface, general purpose, non database specific,
#           functions. ( i.e.  These functions use forms )
# AUTHORS : Jeremy Hatting, Lineve Lesch, KC Parish, Mark Besaans.
# CREATED : 19-02-1991
# MODIFIED: 01-08-91       pick list functions
#
#
# NOTES   : The following notational conventions are used :
#           !object     'object' is a table
#           object()    'object' is a function
#           object[]    'object' is an array variable
#           <object>    'object' is a variable
#
#
# The following object classes like piclist or pull down menus
# are all related to the informix 4gl front end.  This module
# will typically be replaced when using a GUI interface.
# ----------------------------------------
# Macros:
#  :! cp % x ; end_function x > %
#  :r ! grep '^function' % | sed 's/function /\#   /' | sort
# ----------------------------------------
# OBJECT CLASSES
# ie: Function GROUPS and their COMPONENTS
# ----------------------------------------
#
#  Standardisation of user interface
#  ---------------------------------
#        open_main_scr( title,prog_name,usr,s_title )
#        close_main_scr()
#        open_msg_win( s,r )
#        close_msg_win()
#        init_options()
#        set_glb_options()
#        set_options( formline )
#        restore_options()
#        gnl_panic( err_msg )
#
#  Pulldown menus
#  ---------------
#        open_pulli( mstr,r,c )
#        close_pulli()
#        get_pulli()
#        get_pulli_u( title )
#        pulld_str( sel )
#        set_pulld_help( h_str,n )
#        get_pulli_t( title )
#        get_k_sel( keyp )
#
#  Pick List
#  ---------
#        # These are the piclist API functions.
#        open_piclist( title,r,c )
#        open_piclistd( title1,title2, window_opt,r,c )
#        re_open_piclist()
#        addto_piclist( picstring )
#        addto_piclis1( picstring )
#        choose_from_piclist( min_no,max_no )
#        get_next_pict()
#        num_pict()
#        close_piclist()
#        picklist_title()
#        # Other
#        get_pic_match( s )
#        is_pic_all()
#        set_pic_all( bool )
#        mark_pic_obj()
#        is_downward()
#
#  Report box
#  ----------
#        open_rep_box( mstr,r,c )
#        open_rep_boxd( mstr1, mstr2, box_size,r,c )
#        close_rep_box()
#        message_rep_box( msg )
#        addto_rep_box( msg )
#        rep_box_help( msg )
#        brwse_rep_box()
#        rep_box_open()
#        rep_box_stat()
#        cat_rep_box1( pipe_str,n_lines )
#        cat_rep_box( pipe_str,n_lines )
#        rep_box_high()
#        get_rep_box_str( array_location )
#
#  User Prompts
#  ------------
#        get_yn()
#        get_int_value()
#        get_str_value()
#        get_bstr_value()
#        get_str_date()
#        get_pr_dest_f()
#        get_pr_dest()
#
#  Date Related Piclist drivers
#  ----------------------------
#        pic_a_month( title,primer,dflt,r,c )
#        pic_a_day( title,primer,dflt,r,c )
#
#  De-Bugging Functions
#  --------------------
#        show_sqlca()
#
#  Other
#  -----
#        mv_wr_strings( fname )
#
################################################################################
#  Modifications:
#  --------------
#  Author       : Tracy-Lee Reaper
#  Date         : 10/01/2003
#  Reason       : Modifications to Look&Feel of some user fields, depending on
#                 environment type (Retail or Head Office). Determined by the
#                 value in RETAILENV (stored in new globular module _fkey_std. 
#  Functions Affected: init_options()
#                      set_glb_options()
#                      brwse_rep_box()
#                      choose_from_piclist( min_no,max_no )
#                  
################################################################################
#DO all the string trapping and test fgl_lastkey for logic weather it works.
################################################################################
define _scratch     char(512)
define _a_env
    array[20]
        of record
            form_line       smallint,
            prompt_line     smallint,
            int_flag        smallint,
            arr_count       smallint
        end record
define _env_p       smallint

# _a_pullmenu[] and <_nitems> are used by the pulldown menu
# functions open/get/close_pulli().
define _a_pullmenu
    array[15] of
        record
            flag             char(1),
            selection        char(32)
        end record

define _nitems               smallint

# _a_pulld_help[] is an array of help messages for a_pull_menu[]
# selections
define _a_pulld_help
    array[15] of             char(80)

# Row and coloumn origin for pulldown menu system
define _pulld_row,_pulld_col smallint
define _item_len             smallint
define _pulld_title          char(80)
define _rep_help             char(80)
define _rep_stat             smallint
define _rep_line             smallint
define _rep_max_lines        smallint
define _rep_a_curr           smallint
define _a_rep_box
    array[ 1000 ] of
       record
           selection         char(80)
       end record
define _rep_box_size         smallint
define _rep_box_open         smallint
define _null                 char(1)

# You need to include lib_usr_glb.4gl when creating an executable for
# the next define code block of Error classification "constants".
define _ok                   smallint
define _duplicate            smallint
define _locked               smallint
define _no_perm              smallint
define _unknown              smallint

define _pic_title            char(60)
define _pic_dflt             char(150)
define _pic_dflt_found       char(1)
define _pic_open             smallint
define _pic_row              smallint
define _pic_col              smallint
define _pic_no               smallint
define _max_pics             smallint
define _no_pict              smallint
define _pic_all              smallint
define _pic_pointer          smallint
define _a_pic_ord
    array[1000] of            smallint
define _a_piclist
    array[1000] of
        record
            pict             char(1),
            picstring        char(100)
        end record
define _n_gnl_panics         smallint
define _fkey_std             char(1)
define _headoffice           char(1)
define _stores               char(1)
define _dc                   char(1)
define _pic_match            smallint
define ans                   char(1)



#####################################################################
# Purpose: Init this module.
# Returns:
# Bounds : Run this module at the dflt of your program OR ELSE !!!
# See    :
# Authors: JH
#####################################################################
function init_lib()
    let _env_p = 1
    let _rep_box_size = 1000
    let _rep_box_open = false

    let _ok        = 0
    let _duplicate = 1
    let _locked    = 2
    let _no_perm   = 3
    let _unknown   = 4

    let _n_gnl_panics = 0
    let _pic_open = false
    call set_pic_all( false )


end function {  init_lib()  }


#####################################################################
# Purpose:
# Returns:
# Bounds :
# See    :
# Authors:
#####################################################################
function open_msg_win( s,r )
    define s char(80)
    define r smallint

    call set_options( 1 )
    open window w_msg_win
        at r,5
        with 1 rows,70 columns
        attribute( border )
    display s at 1,1

end function {  open_msg_win( s,r )  }


#####################################################################
# Purpose:
# Returns:
# Bounds :
# See    :
# Authors:
#####################################################################
function close_msg_win()
    close window w_msg_win
end function {  close_msg_win()  }


#####################################################################
# Purpose: Initialize operation to function keys.
# Returns:
# Bounds : Run this module at the dflt of your program to set
#          the standard options across systems.
# See    :
# Authors: KC
# Modification:
# Tracy-Lee Reaper 10/01/2003 Cater for both Retail and HO 
#                             environments depending on value
#                             stored in Environment Variable FKEY_STANDARD.   
#####################################################################
function init_options()



    call get_fkey_env()

    if _fkey_std = _stores then
        options
            help file "itbs.hlp",
            help key F1,
            input no wrap,
            prompt line 2,
            error line last,
            accept key ESC, 
            next key F3,
            previous key F4,
            delete key control-D,
            insert key control-A
    end if

    if _fkey_std = _headoffice then        
        options
            input no wrap,
            prompt line 2,
            error line last,
#bug: redirect std err        help key F1,
            help file "itbs.hlp",
            help key F1,
            insert key F9,
            delete key F6,
            accept key F10,
            next key F8,
            previous key F7
   end if

end function {  init_options()  }


#####################################################################
# Purpose: Construct the array of menu options for get_pulli() ( see
#          below ) by breaking up <mstr>.
# Returns:
# Bounds : -  <mstr> is a '|'-separated and terminated string of
#             options with unique first letters.
#             eg: ( "Save|Load|Exit|" )
#          -  NB!! Calls to open_pulli() may NOT be nested , since
#             we have NOT implemented a menu stack. ie: you cant
#             have :
#             call open_pulli( "X|Y|",3,2 )
#             ..
#             call open_pulli( "A|E|",3,2 )
#             ..
#             call close_pulli()
#             ..
#             call close_pulli()
#
# See    : close_pulli(), get_pulli(), _a_pullmenu[], _nitems
# Authors: JH
#####################################################################
function open_pulli( mstr,r,c )
    define r,c    smallint
    define mstr   char(256) #WN 26/01/94
    define ac,i,l smallint

    let ac = 0

    let _pulld_row = r
    let _pulld_col = c
    let _item_len = 0
    let _pulld_title = " Menu "     # Default title
    for i = 1 to 15                 # clear help messages
        let _a_pulld_help[ i ] = ""
    end for

    while length( mstr ) > 0

        ## Find pipe symbol ( delimiter )
        let i = 1
        while mstr[i]<>"|"
            let i = i + 1
        end while

        if i-1 > _item_len then
            let _item_len = i-1
        end if

        let ac = ac + 1
        let _a_pullmenu[ac].selection = mstr[1,i-1]

        ## 'Exit' is a special case. It must be activated by F3-the
        ## Cancel key - NOT YET !!
        ## if _a_pullmenu[ac].selection = "Exit" then
        ##     let _a_pullmenu[ac].selection = "F3-Exit"
        ## end if

        let l = length( mstr )
        if i<l then
            let mstr = mstr[i+1,l]
        else
            let mstr = ""
        end if
    end while

    let _nitems = ac

end function {  open_pulli( mstr,r,c )  }


#####################################################################
# Purpose: Close the pulldown menu opened by open_pulli()
# Returns:
# Bounds :
# See    : open_pulli() get_pulli()
# Authors:
#####################################################################
function close_pulli()
    close window w_do_pulli
    close window w_pulld_help
    call restore_options()
end function {  close_pulli()  }


#####################################################################
# Purpose: Get a menu selection from a pop-up menu set up by
#          open_pulli() using INPUT ARRAY
# Returns: 0, if ESC or ABORT pressed
#          1 to N, where N is number of menu selections, if CR
#          or first key pressed.
# Bounds : none
# See    : open_pulli(), close_pulli(), _a_pullmenu[], _nitems
# Authors: JH
#####################################################################
function get_pulli()
    define ac,sc        smallint        # array line, screnn line
    define state        smallint        # eventual return value
                                        # Exit values for <state> :
                                        # -3 = wrap top to bottom
                                        # -2 = wrap bottom to top
                                        # -1 = Cancel
                                        # 0 = selection via CR
                                        # >0 = selection via keyletter

    define i,j,h_row     smallint
    define wide,re_tries smallint
    define s             char(80)
    define w_arr_curr    smallint
    define w_arr_count   smallint
    define w_scr_line    smallint
   define x  char(1)

    call set_options( 1 )

    let h_row = 24
    open window w_pulld_help
        at h_row,1
        with 1 rows,79 columns

    # Size of opened form is dependent on number of selections
    # offered, and width of widest selection string

    let wide=0
    let _item_len=maximum( _item_len,length( _pulld_title ) )
    case
        when _nitems <=2
            if _item_len <= 16 then
            # if length( _pulld_title clipped ) <= 16 then
                open window w_do_pulli
                    at _pulld_row,_pulld_col
                    with form "do_pulld2"
                    attribute( border )
            else
                open window w_do_pulli
                    at _pulld_row,_pulld_col
                    with form "do_pulld2w"
                    attribute( border )
                # let wide=1
            end if
        when _nitems <= 6
            if _item_len < 10 then
                open window w_do_pulli
                    at _pulld_row,_pulld_col
                    with form "do_pulld5a"
                    attribute ( border )
            else
                open window w_do_pulli
                    at _pulld_row,_pulld_col
                    with form "do_pulld5"
                    attribute ( border )
            end if
        when _nitems <= 10
            open window w_do_pulli
                at _pulld_row,_pulld_col
                with form "do_pulld10"
                attribute( border )
        otherwise
            open window w_do_pulli
                at _pulld_row,_pulld_col
                with form "do_pulld15"
                attribute( border )
    end case

    # display "ENTER-Accept                                 " to msgline attribute( reverse )

    let s=_pulld_title # [1,18]
    display s to title
    if wide then
        let s=_pulld_title[19,37]
        display s to title2
        let s=_pulld_title[38,56]
        display s to title3
    end if

    let state = -2                 # Move to top.
    while state = -2 or state = -3

        let int_flag = 0
        let w_arr_curr = arr_curr()
        let w_arr_count = arr_count()
        let w_scr_line = scr_line()

        call set_count( _nitems )     # Confirm array setting is correct.

        let w_arr_curr = arr_curr()
        let w_arr_count = arr_count()
        let w_scr_line = scr_line()

        { The menu is implemented as a 2 field array where the
          user may only enter the first 1-char field.  The selection
          is via first letter of the selection item or by pressing the
          CR key on the highlighted selection.  We then return the
          sequence number ( dflting from the top element ) of selection.
          If ESC is pressed, 0 is returned.  Bottom to top wrap is
          implemented by detecting an 'insert' at the array end,
          hopping out of the 'input array', and re-dflting it. }

        whenever warning continue


        input array _a_pullmenu
            without defaults
            from s_do_pulld.*

            before row
                # Effect top-to-bottom wrap.
                if state = -3 then
                    # While not at bottom yet, move down!!
                    if  re_tries <= 15 and
                        arr_curr() < arr_count()
                    then
                        let re_tries = re_tries + 1
                        next field selection
                    else
                        error ""                 # Clear bad error msg.
                    end if
                end if
                let state = 0

                if re_tries <= 15 and ac = arr_curr() then
                    let state = -3
                    exit input
                end if

                let re_tries = 1

                let ac = arr_curr()              # Housekeeping.
                let sc = scr_line()

                if ac <= arr_count() then        # Switch on highlight.
                    display _a_pullmenu[ ac ].*
                        to s_do_pulld[ sc ].*
                        attribute( reverse,white )
                end if

                # Display help message.
                current window is w_pulld_help
                display "" at 1,2
                display _a_pulld_help[ ac ] clipped
                    at 1,2
                current window is w_do_pulli

            before insert        # This is the bottom to top wrap method.
                let state = -2
                exit input

            after row            # Switch off highlight.

                let _a_pullmenu[ ac ].flag=" "
                if ac <= arr_count() then
                    display _a_pullmenu[ ac ].* to s_do_pulld[ sc ].*
                        attribute( white )
                end if

            after field flag    { check if they pressed a key same as
                                  first letter of any of the selections}

                if _a_pullmenu[ac].flag <> " " then
                    let state = get_k_sel( _a_pullmenu[ac].flag )
                end if

                let _a_pullmenu[ac].flag = " "         # clear the field
                display " " to s_do_pulld[sc].flag

                if state > 0 then    # Then a valid selection was made.
                    exit input
                end if


            on key (F1)
               call showhelp(1) 
            ## Catch the 'Cancel' key.. which is implemented as an
            ## 'F3-Exit' string.
            ## on key( F3 )
            ##     for i = 1 to _nitems
            ##         if _a_pullmenu[i].selection = "F3-Exit"
            ##         then
            ##             let state=i
            ##             exit input
            ##         end if
            ##     end for
            ##     error "You must make a selection from this menu"

            on key( control-m )
                exit input

#TLR Jan 2003 Cater for Retail Environment - Use their standard keys.
            on key (INTERRUPT)
                if _fkey_std = _stores then
                    if upshift( _a_pullmenu[_nitems].selection ) = "EXIT" then
                       let state=_nitems
                       exit input
                    end if
                end if
               

            on key( F3 )
                if _fkey_std = _headoffice then
                    if upshift( _a_pullmenu[_nitems].selection ) = "EXIT" then
                       let state=_nitems
                       exit input
                    end if
                end if

        end input

        display _a_pullmenu[ac].* to s_do_pulld[sc].*     # highlight off
            attribute( white )

#TLR Removed this trap as it defeats the on key state values 
#TLR        if int_flag then
#TLR         let state=-2
#TLR        end if

    end while

    ## Find out what action caused the while loop to end.
    case
        when state = 0                     # Selection via <CR>.
            let state = arr_curr()
            display _a_pullmenu[state].* to s_do_pulld[state].*
                attribute( magenta,reverse )

        when state > 0                     # Key letter?
            let state = state              # Yes !!!!
    end case

    return( state )

end function {  get_pulli()  }


#####################################################################
# Purpose: Sets and defines standard OPTIONS settings
#          THIS IS AN IMPORTANT FUNCTION
# Returns:
# Authors: JH
# Modification:
# Tracy-Lee Reaper 10/01/2003 Cater for both Retail and HO 
#                             environments depending on value
#                             stored in RETAILENV.   
#####################################################################
function set_glb_options()


    if _fkey_std is null then                 #check wether env variables read already
        call get_fkey_env()
    end if

    if _fkey_std = _stores then
       options
            delete key control-D,
            insert key control-A,
            accept key ESC,
            previous key F4,
            next key F3
    end if

    if _fkey_std = _headoffice then 
        options
#bug: redirect std err        help key F1,
            input no wrap,
            delete key F10,
            insert key F10,
            accept key F10,
            previous key F7,
            next key F8
    end if

end function {  set_glb_options()  }


#####################################################################
# Purpose: Get a menu selection , mainframe-style from a menu
#          set up by
#          open_pulli() using INPUT ARRAY
# Returns: 0, if ESC or ABORT pressed
#          1 to N, where N is number of menu selections, if CR
#          or first key pressed.
# Bounds : none
# See    : open_pulli(), close_pulli(), _a_pullmenu[], _nitems
# Authors: JH
#####################################################################
function get_pulli_u( title )
    define title        char(80)
    define ac,sc        smallint        # array line, screnn line
    define state        smallint        # eventual return value
                                        # Exit values for <state> :
                                        # -2 = wrap bottom to top
                                        # -1 = ESC without selection
                                        # 0 = stateection via CR
                                        # >0 = stateection via keyletter
    define i,j,h_row    smallint
    define re_tries     smallint

    let _pulld_title = title

    options
        insert key control-m,           # This enables ESC as exit key
        delete key control-m,           # and CR as state action key, and
        accept key control-m            # disables inserts and deletes
                                        # from the array
    call set_options( 1 )

    let h_row = 24
    open window w_pulld_help
        at h_row,1
        with 1 rows,79 columns

    open window w_do_pulli
        at _pulld_row,_pulld_col
        with form "pulld15u"

    display " <Number,Letter or Enter>-Yes                                              "
        to msgline attribute( reverse )
    display _pulld_title to title

    let state = -2

    while state = -2 or state = -3

        let int_flag = 0
        call set_count( _nitems )

        { The menu is implemented as a 2 field 10 row array where the
          user may only enter the first 1-char field.  The stateection
          is via first letter of the selection item or by pressing the
          CR key on the highlioghted stateection.  We then return the
          sequence number ( dflting from the top element ) of selection.
          If ESC is pressed, 0 is returned.  Bottom to top wrap is
          implemented by detecting an 'insert' at the array end,
          hopping out of the 'input array', and re-dflting it. }

        whenever warning continue

        input array _a_pullmenu
            without defaults
            from s_do_pulld.*

            before insert              # This is the bottom to top wrap method.
                let state = -2
                exit input

            before row

                # Effect top-to-bottom wrap.
                if state = -3 then
                    # While not at bottom yet, move down!!
                    if re_tries <=15 and
                         arr_curr() < arr_count()
                    then
                         let re_tries=re_tries+1
                         next field selection
                    else
                         error ""                # Clear bad error msg.
                    end if
                end if

                let state = 0
                if re_tries<=15 and ac = arr_curr() then
                    let state = -3
                    exit input
                end if

                let re_tries = 1

                let ac = arr_curr()              # Housekeeping.
                let sc = scr_line()

                if ac <= arr_count() then        # Switch on highlight.
                    display _a_pullmenu[ ac ].*
                        to s_do_pulld[ sc ].*
                        attribute( reverse,white )
                end if

                # Display help message.
                current window is w_pulld_help
                display "" at 1,2
                display _a_pulld_help[ ac ] clipped
                    at 1,2 attribute( yellow )
                current window is w_do_pulli

            after row
                # Switch off highlight.
                let _a_pullmenu[ ac ].flag=" "
                if ac <= arr_count() then
                    display _a_pullmenu[ ac ].* to s_do_pulld[ sc ].*
                        attribute( white )
                end if

            after field flag    { Check if they pressed a key same as
                                  first letter of any of the selections. }

                if _a_pullmenu[ac].flag <> " " then
                    let state = get_k_sel( _a_pullmenu[ac].flag )
                end if

                let _a_pullmenu[ac].flag = " "         # Clear the field.
                display " " to s_do_pulld[sc].flag

                if state > 0 then    # Then a valid stateection was made.
                    exit input
                end if

#TLR Jan 2003 Cater for Retail Environment - Use their standard keys.

            on key (INTERRUPT)
                if _fkey_std = _stores then
                   if upshift( _a_pullmenu[_nitems].selection ) = "EXIT" then
                      let state=_nitems
                      exit input
                   end if
                end if

            on key( F3 )
                if _fkey_std =  _headoffice then
                   if upshift( _a_pullmenu[_nitems].selection ) = "EXIT" then
                       let state=_nitems
                       exit input
                   end if 
                end if

        end input

        display _a_pullmenu[ac].* to s_do_pulld[sc].* # Highlight off.
            attribute( white )

        if int_flag then
            let state=-2
        end if

    end while

    { Find out what action caused the while loop to end }

    case
        when state <= 0                                # Selection via <CR>.
            let state = arr_curr()
            display _a_pullmenu[state].* to s_do_pulld[state].*
                attribute( magenta,reverse )

                            { otherwise stateection via key letter .. }
    end case

    # Reset environment to what it was on entry.
    call set_glb_options()

    return( state )

end function {  get_pulli_u( title )  }


#####################################################################
# Purpose: Allow access to selected string in pulldown menu via
#          selction no.
# Returns: the string
# Bounds :
# See    : get_pulli_t()
# Authors: JH
#####################################################################
function pulld_str( sel )
    define    sel            smallint

    return _a_pullmenu[ sel ].selection
end function {  pulld_str( sel )  }


#####################################################################
# Purpose: Set help string for poulldonw menu system <n> to <h_str>
# Returns:
# Bounds :
# See    : get_pulli()
# Authors: JH
#####################################################################
function set_pulld_help( h_str,n )
    define    h_str            char(80)
    define    n                smallint

    let _a_pulld_help[ n ] = h_str
end function {  set_pulld_help( h_str,n )  }


#####################################################################
# Purpose: Like get_pulli, but with use of title line ( 1st line )
#          in menu
# Returns: as for get_pulli()
# Bounds :
# See    : get_pulli()
# Authors: JH
#####################################################################
function get_pulli_t( title )
    define    title                char(80)

    let _pulld_title = title
    let _item_len = maximum( length( title clipped ),_item_len )

    return get_pulli()        # Return selection.

end function {  get_pulli_t( title )  }


#####################################################################
# Purpose: Called by get_pulli(). Check the array _a_pullmenu[]
#          for a selection which has A CAPITAL letter <keyp>.
# Returns: The line of the selection, if found, else 0
# Bounds : case-insensitive, and relies on capitalisation of
#          ONE letter of the members of _a_pullmenu[]
# See    : _a_pullmenu[], get_pulli()
# Authors:
#####################################################################
function get_k_sel( keyp )
    define    keyp        char(1)
    define    patern      char(5)
    define    pos         smallint

    let patern = "*[",upshift( keyp ),"]*"
    let pos    = 1
    while pos<=_nitems
      and _a_pullmenu[pos].selection not matches patern
          let pos = pos + 1
    end while

    if pos >_nitems then
        return 0
    else
        return pos
    end if

end function {  get_k_sel( keyp )  }


#####################################################################
# Purpose: Force a program halt based on some unrecoverable error
#          or possibly dangerous condition.
# Returns:
# Bounds :
# See    :
# Authors: LL,JH
#####################################################################
function gnl_panic( err_msg )
    define err_msg        char(80)

    # Ensure we dont get into infinite recursion.
    let _n_gnl_panics = _n_gnl_panics + 1
    if _n_gnl_panics > 2 then
        exit program
    end if

    current window is screen
    clear screen
    display err_msg at 12,1
    error "SYSTEM ERROR: Please make a Note of messages on screen and report to admin"
    sleep 2

    options
        prompt line last-1
    prompt "Press Enter..." for char err_msg

    call dump_syslog( err_msg )            # log file
    exit program

end function {  gnl_panic( err_msg )  }


#####################################################################
# Purpose: The OPTIONS settings do not nest into
#          functions. set_options() and restore_options() attempt
#          to provide
#          nesting by implementing a stack which saves and restores
#          the OPTIONS ( at this stage only FORM LINE is handled ).
#          This can be useful in certain instances.
# Returns: -
# Bounds : <_env_p> must be initialised to 1 before any calls to
#          set_options() are made.
# See    : restore_options(), <_env_p>
# Modifications:
# Authors: Tracy-Lee Reaper
# Date   : 29/01/2003
# Purpose: Bug Fix of error that occurs at some close windows
#          _env_p is incremented in the wrong place.
#          _a_env[1].formline never held a value - restore_options
#          then restores a formline null value
#####################################################################
function set_options( formline )
    define        formline        smallint

    # Save current values.
    let _a_env[_env_p].int_flag = int_flag
    let _a_env[_env_p].arr_count = arr_count()

    if _env_p>20 then
        call gnl_panic( "No more env space." )
    end if

    # Set next values.
    let _a_env[_env_p].form_line = formline

    options
        form line formline

#TLR Increment counter here
    let _env_p = _env_p+1   

end function {  set_options( formline )  }
#####################################################################
# Purpose: Restore options settings as set by set_options()
# Returns:
# Bounds :
# See    : set_options()
# Authors:
#####################################################################
function restore_options()
    if _env_p<=1 then
        call gnl_panic( "Attempt to close unopened env." )
    end if
    let _env_p=_env_p-1

# reset saved environment
    options
        form line _a_env[_env_p].form_line

    let int_flag=_a_env[_env_p].int_flag
    call set_count( _a_env[_env_p].arr_count )

end function {  restore_options()  }


#####################################################################
# Purpose: Get general user confirmation.
# Returns:
# Bounds :
# See    :
# Authors:
#####################################################################
function get_yn( title )
    define    title        char(80)
    define     state        smallint

    call open_pulli( "No|Yes|",12,20 )
    let state = get_pulli_t( title )
    call close_pulli()

    case state
        when 2
            return "Y"
    end case

    return "N"
end function {  get_yn( title )  }


#####################################################################
# Purpose:  Reads how many records in the report box
# Returns:  number of records
# Bounds : 
# See    :
# Authors:  JG
#####################################################################
function rec_in_rep_box()
    define 
        rec_cnt_    smallint

    let rec_cnt_ = 0
    while true
        let rec_cnt_ = rec_cnt_ + 1
        if _a_rep_box[rec_cnt_].selection is null then exit while end if
    end while
    return rec_cnt_ -1

end function {  close_rep_box()  }


#####################################################################
# Purpose:
# Returns:
# Bounds :
# See    :
# Authors:
#####################################################################
function close_rep_box()
    let _rep_box_open = false
    close window w_rep_box
    call restore_options()
end function {  close_rep_box()  }


#####################################################################
# Purpose: Opens the window for displaying a report in a box.
# Returns:
# Bounds :
# See    :
# Authors:
#####################################################################
function open_rep_box( mstr,r,c )
    define    mstr                char(128)
    define    r,c                    smallint

    let _rep_box_open = true

    call set_options( 1 )

    # Size of opened form is dependent on number of selections
    # offered, and width of widest selection string.
    case

        when length( mstr clipped ) < 40

            let _rep_max_lines = 10
            open window w_rep_box
                at r,c
                with form "rep_box1"
                attribute( border )

        otherwise

            let _rep_max_lines = 10
            open window w_rep_box
                at r,c
                with form "rep_box2"
                attribute( border )

    end case

    display mstr to title attribute( reverse )
    let _rep_help = ""
    let _rep_line = 1
    let _rep_a_curr = 1

end function {  open_rep_box( mstr,r,c )  }


#####################################################################
# Purpose: Opens the window for displaying a report in a box
#          allows 2 heading lines.
# Returns:
# Bounds :
# See    :
# Authors: KC
#####################################################################
function open_rep_boxd( mstr1, mstr2, box_size,r,c )
    define    mstr1               char(128)
    define    mstr2               char(128)
    define    box_size,r,c        smallint

    let _rep_box_open = true

    call set_options( 1 )

    # Size of opened form is dependent on number of selections
    # offered, and width of widest selection string.
    case box_size
        when 1
            let _rep_max_lines = 10
            open window w_rep_box
                at r,c
                with form "rep_boxd1"
                attribute( border )
        when 4
            let _rep_max_lines = 16
            open window w_rep_box
                at r,c
                with form "rep_boxd4"
                attribute( border )
        otherwise
            let _rep_max_lines = 10
            open window w_rep_box
                at r,c
                with form "rep_boxd2"
                attribute( border )
    end case

    display mstr1 to title1 attribute( yellow )
    display mstr2 to title2 attribute( reverse )
    let _rep_help = ""
    let _rep_line = 1
    let _rep_a_curr = 1

end function {  open_rep_boxd( mstr1, mstr2, box_size,r,c )  }


#####################################################################
# Purpose: Print message <msg> in reporting box.
# Returns:
# Bounds : Assumes w_rep_box is open.
# See    : open_rep_box() brwse_rep_box()
# Authors: JH
#####################################################################
function message_rep_box( msg )
    define    msg                char(80)

    # Display help line.
    if _rep_help = "" then
        let _rep_help = "Reporting..."
    end if
    display _rep_help to msgline attribute( reverse )

    # Display message and keep <msg> in array in case they want
    # to use brwse_rep_box().

    display msg to s_do_pulld[ _rep_line ].selection
    if _rep_a_curr <= _rep_box_size then
        let _a_rep_box[ _rep_a_curr ].selection = msg
        let _rep_a_curr = _rep_a_curr + 1
    end if

    if _rep_line mod _rep_max_lines = 0 then
        scroll s_do_pulld.* up by 1
    else
        let _rep_line = _rep_line + 1
    end if

end function {  message_rep_box( msg )  }


#####################################################################
# Purpose: Adds message <msg> in reporting box.
# Returns:
# Bounds : Assumes w_rep_box is open.
# See    : open_rep_box() brwse_rep_box()
# Authors: JH
#####################################################################
function addto_rep_box( msg )
    define    msg                char(80)

        { Display message and keep <msg> in array in case they want
            to use brwse_rep_box() }

    if _rep_a_curr <= _rep_box_size then
        let _a_rep_box[ _rep_a_curr ].selection = msg
        let _rep_a_curr = _rep_a_curr + 1
    end if

end function {  addto_rep_box( msg )  }


#####################################################################
# Purpose: Print message <msg> in reporting box.
# Returns:
# Bounds : Assumes w_rep_box is open.
# See    : open_rep_box()
# Authors: JH
#####################################################################
function rep_box_help( msg )
    define    msg                char(80)

    let _rep_help = msg clipped
    display _rep_help to msgline attribute( reverse )

end function {  rep_box_help( msg )  }


#####################################################################
# Purpose: Allow user to inspect message ( *reporting ) box.
# Returns:
# Bounds : Assumes reporting w_rep_box window is open.
# See    : open_rep_box(), rep_box_stat(), message_rep_box()
# Authors: JH
#####################################################################
function brwse_rep_box()
define func_line      char(61)
    
    call set_options( 1 )
    call set_count( _rep_a_curr-1 )

    # display "View Messages " to title attribute( reverse )
    if _fkey_std = _stores then
       let func_line = "F3-Next F4-Prv F5-PrnBox ESC-Accept Ctrl-C Cancel"
    else
       let func_line = "F3-Cncl F4-Mnu F5-PrnBox F7-Up F8-Dn F10-Accept  " 
    end if

    display func_line 
        to msgline attribute( reverse )

    let _rep_stat=1            # Access with rep_box_stat() = F10
    display array _a_rep_box
        to s_do_pulld.*

#TLR - Jan 2003 Cater for Retail Env - use there standard keys
        on key(INTERRUPT)
            if _fkey_std = _stores then
               let _rep_stat=0    # Access with rep_box_stat()
               exit display
            end if

        on key( F3 )
            if _fkey_std = _headoffice then
               let _rep_stat=0    # Access with rep_box_stat()
               exit display
            end if

        on key( F4 )
            if _fkey_std = _headoffice then
               let _rep_stat=4    # Access with rep_box_stat()
               exit display
            end if

        on key( F5 )
            if _fkey_std =  _headoffice then
               let _rep_stat=2    # Access with rep_box_stat()
               exit display
            end if

    end display

    call restore_options()
end function {  brwse_rep_box()  }


#####################################################################
# Purpose: Return the user's exit status from report box.
# Returns: <true false>
# Bounds :
# See    : open_rep_box(), close_rep_box(),
#          brwse_rep_box, message_rep_box()
# Authors: MB
#####################################################################
function rep_box_open()
    return _rep_box_open
end function {  rep_box_open()  }


#####################################################################
# Purpose: Return the user's exit status from report box.
# Returns: OK=1 Cancel=0
# Bounds :
# See    :
# Authors: JH
#####################################################################
function rep_box_stat()
    return _rep_stat
end function {  rep_box_stat()  }


#####################################################################
# Purpose: Output <n_lines> contents of report box.
# Returns:
# Bounds :
# See    :
# Authors:
#####################################################################
function cat_rep_box1( pipe_str,n_lines )
    define    pipe_str                char(128)
    define    fname                    char(128)
    define    stmt                       char(256)
    define    lin,stat,n_lines        smallint

    # If <n_lines> < 0 then print ALL lines.
    if n_lines is null or n_lines<0 then
        let n_lines=_rep_a_curr -1
    end if

    let fname="$HOME/tmp.repbox"

    # Clear file.
    let stmt=">",fname clipped
    run stmt returning stat

    # Write lines.
    for lin=1 to n_lines

        let stmt="echo """,_a_rep_box[lin].selection clipped
            ,""" >> ",fname clipped
        run stmt returning stat
        if stat then
            error "Cant write full report file"
            return
        end if
    end for

    let stmt="cat ",fname clipped," | ",pipe_str clipped
    run stmt returning stat
    if stat then
        error "Cant complete report"
        return
    end if

end function {  cat_rep_box1( pipe_str,n_lines )  }



#####################################################################
# Purpose: Output <n_lines> contents of report box.
# Returns:
# Bounds :
# See    :
# Authors: JH
#####################################################################
function cat_rep_box( pipe_str,n_lines )
    define    pipe_str                char(128)
    define    stmt                       char(256)
    define    lin,stat,n_lines        smallint

    # If <n_lines> < 0 then print ALL lines.
    if n_lines<0 or n_lines is null then
        let n_lines=_rep_a_curr
    end if

    # Write lines.
    start report wr_strings
    for lin=1 to n_lines
        output to report wr_strings( _a_rep_box[lin].selection[1,80] )
    end for
    finish report wr_strings
    if not mv_wr_strings( "$HOME/tmp.repbox" ) then
    end if

    let stmt="cat $HOME/tmp.repbox | ",pipe_str clipped
    run stmt returning stat
    if stat then
        error "Cant output report"
        return
    end if

end function {  cat_rep_box( pipe_str,n_lines )  }


#####################################################################
# Purpose: Get the number of lines filled. ( high water mark ).
# Returns: Integer.
# Authors: MB
# See    : get_rep_box_str()
#####################################################################
function rep_box_high()
    return _rep_a_curr
end function {  rep_box_high()  }


#####################################################################
# Purpose: Get the line from the report box by its <array_location>.
# Returns: Integer.
# Authors: JH
# See    : rep_box_high()
#####################################################################
function get_rep_box_str( array_location )
define array_location integer
    return _a_rep_box[ array_location ].selection clipped
end function {  get_rep_box_str( array_location )  }


#####################################################################
report wr_strings( str )
#####################################################################
    define    str                    char(255)

    output
        report to "/tmp/tmp.wrstrings"
        page length 1
        top margin 0
        bottom margin 0
        left margin 0
        right margin 0

    format
        on every row
            print
                str clipped
end report


#####################################################################
# Purpose: Move the file of strings to another name.
# Returns:
# Authors: JH
# See    : rep_box_high()
#####################################################################
function mv_wr_strings( fname )
    define    fname                char(128)
    define    r                    smallint

    let fname="mv /tmp/tmp.wrstrings ",fname clipped
    run fname returning r

    return not r

end function {  mv_wr_strings( fname )  }


#####################################################################
# Purpose: Get an integer value from user within bounds.
# Returns: The value, else none if abandon selected.
# Bounds : The <r>, <c> must accomodate the window.
# See    :
# Authors: JH
#####################################################################
function get_int_value( title,lo,hi,dflt,r,c,hlp )
    define title      char(80)
    define lo,hi      integer
    define dflt       integer
    define r,c        smallint        # Row,col.
    define hlp        char(80)
    define get_int    integer
    define small_message char(20)

    let get_int = dflt

    call set_options( 1 )

    open window w_getint_help
        at 24,1
        with 1 rows,79 columns

    open window w_get_int
        at r,c
        with form "get_num"
        attribute( border )

    display title to title
    
    if _fkey_std = _stores then
       let small_message = "CtrlC-Cancel Enter-Accept"
    else
       let small_message = "F3-Cancel Enter-Accept"
    end if
    display small_message 
        to msgline attribute( reverse )

    let int_flag = 0

    input get_int without defaults from value
        before field value
            current window is w_getint_help
            display hlp clipped at 1,2
            current window is w_get_int
        after field value
            if get_int < lo or get_int > hi then
                error "Range is ",lo using "<<<<<<"," to ",
                    hi using "<<<<<< "
                next field value
            end if
#TLR Jan 2003 Cater for Retail Environment - use there standard keys 
        on key (INTERRUPT)
            if _fkey_std = _stores then
               let int_flag = 1
               exit input
            end if
            
        on key ( F3 )
            if _fkey_std = _headoffice then
               let int_flag = 1
               exit input
            end if
    end input

    if int_flag then
        initialize get_int to null
    end if

    close window w_get_int
    close window w_getint_help
    call restore_options()

    return get_int

end function {  get_int_value( title,lo,hi,dflt,r,c,hlp )  }


#####################################################################
# Purpose: Get a string value from user.
# Returns: The value, else none if abandon selected.
# Bounds :
# See    :
# Authors: JH
#####################################################################
function get_str_value( title,dflt,r,c )
    define title       char(80)
    define dflt        char(128)
    define ret_str     char(128)
    define r,c         smallint        # row,col

    call init_options()
    call set_options( 1 )

    options
        input no wrap

    open window w_get_str
        at r,c
        with form "get_str"
        attribute( border )

    display title to title
    
    if _fkey_std = _stores then
       display "CtrlC-Cancel Enter-Accept                                               "
        to msgline attribute( reverse )
    else 
        display "F3-Cancel Enter-Accept                                                 "
        to msgline attribute( reverse )
    end if

    let int_flag = 0
    let ret_str = dflt

    input ret_str without defaults from value
#TLR Jan 2003 Cater for Retail Environment - Use their standard keys.
        on key (INTERRUPT)                                       
           if _fkey_std = _stores then
              let int_flag = 1
              exit input
           end if 

        on key ( F3 )
            if _fkey_std = _headoffice then
               let int_flag = 1
               exit input 
            end if
    end input

    if int_flag then
        let ret_str = ""
    end if

    close window w_get_str
    call restore_options()

    return ret_str

end function {  get_str_value( title,dflt,r,c )  }



#####################################################################
# Purpose: Get a string value from user.Without displaying typing
# Returns: The value, else none if abandon selected.
# Bounds :
# See    : get_str_value
# Authors: Theo Filander
#####################################################################
function get_str_password( title,dflt,r,c )
    define title       char(80)
    define dflt        char(128)
    define ret_str     char(128)
    define r,c         smallint        # row,col

    call init_options()
    call set_options( 1 )

    options
        input no wrap

    open window w_get_str
        at r,c
        with form "get_str_pw"
        attribute( border,invisible )

    display title to title
    
    if _fkey_std = _stores then
       display "CtrlC-Cancel Enter-Accept                                               "
        to msgline attribute( reverse )
    else 
        display "F3-Cancel Enter-Accept                                                 "
        to msgline attribute( reverse )
    end if

    let int_flag = 0
    let ret_str = dflt

    input ret_str without defaults from value
        on key (INTERRUPT)                                       
           if _fkey_std = _stores then
              let int_flag = 1
              exit input
           end if 

        on key ( F3 )
            if _fkey_std = _headoffice then
               let int_flag = 1
               exit input 
            end if
    end input

    if int_flag then
        let ret_str = ""
    end if

    close window w_get_str
    call restore_options()

    return ret_str

end function {  get_str_password( title,dflt,r,c )  }


#####################################################################
# Purpose: Get a big string value from user < 100 chars >.
# Returns: The value, else none if abandon selected.
# Bounds :
# See    :
# Authors: JH
#####################################################################
function get_bstr_value( title,dflt,r,c )
    define title   char(80)
    define dflt    char(100)
    define ret_str char(100)
    define s1      char(50)
    define s2      char(50)
    define r,c     smallint        # row,col
    define env_msg char(80)

    call init_options()
    call set_options( 1 )

    options
        input no wrap

    open window w_get_bstr
        at r,c
        with form "get_bigstr"
        attribute( border )

    display title to title
    if _fkey_std = _stores then
       let env_msg = "CtrlC-Cancel CtrlD-Clear CtrlA-Insert/Overwrite CtrlX-Delete Enter-Accept"
    else
       let env_msg = "Crl_D-Clear Crl_A-Insert/Overwrite Crl_X-Delete F3-Cancel Enter-Accept    "
    end if
    display env_msg
        to msgline attribute( reverse )

    let int_flag = 0
    let s1 = dflt[1,50]
    let s2 = dflt[51,100]

    input s1,s2
        without defaults
        from value1,
             value2

#TLR Jan 2003 Cater for Retail Environment - Use their standard keys.
        on key (INTERRUPT)
            if _fkey_std = _stores then
               let int_flag = 1
               exit input
            end if

        on key ( F3 )
            if _fkey_std = _headoffice then
               let int_flag = 1
               exit input
            end if

    end input
    let ret_str = s1, s2

    if int_flag then
        let ret_str = ""
    end if

    close window w_get_bstr
    call restore_options()

    return ret_str

end function {  get_bstr_value( title,dflt,r,c )  }


#####################################################################
# Purpose: Get a string value from user.
# Returns: The date, else none if abandon selected.
# Bounds :
# See    :
# Authors: JH
#####################################################################

function get_str_date( title,r,c )
    define    title        char(80)
    define    ret_str      date
    define    r,c          smallint        # row,col

    call set_options( 1 )

    options
        input no wrap

    open window w_get_str
        at r,c
        with form "get_date"
        attribute( border )

    initialize ret_str to null
    display title to title
    display ret_str to get_date
    if _fkey_std = _stores then
       display "CtrlC-Cancel Enter-Accept " to msgline attribute( reverse )
    else
       display "F3-Cancel Enter-Accept " to msgline attribute( reverse )
    end if
    

    let int_flag = 0

    input ret_str without defaults from get_date
#TLR Jan 2003 Cater for Retail Environment - Use their standard keys.
        on key (INTERRUPT)
            if _fkey_std = _stores then
               let int_flag = 1
               exit input
            end if

        on key ( F3 )
            if _fkey_std = _headoffice then
               let int_flag = 1
               exit input
            end if
    end input

    if int_flag then
        let ret_str = ""
    end if

    close window w_get_str
    call restore_options()
    call set_glb_options()

    return ret_str

end function {  get_str_date( title,r,c )  }


#####################################################################
# Purpose: Get printer destination from user - Large selection.
# Returns: RUN string for unix RUN call or "other".
# Bounds : Set unix environment variables LPDEST and PRINTER.
# See    : Call open_printer_list() returning sel, pr_str
#          if user chooses "other printers".
# Authors: JH
#####################################################################
function get_pr_dest_f()
    define    sel                   smallint
    define    pr_str                char(256)


    call open_pulli( "slave Printer|Default printer|Screen|File|Other printers|Exit|",8,20 )
    call set_pulld_help( "Local printer output. WARNING: Disables your terminal for print duration",1 )
    call set_pulld_help( "Remote ( Default Unix / Network Printer ) printer output",2 )
    call set_pulld_help( "Screen output ( where possible )",3 )
    call set_pulld_help( "Output to file ( where possible )",4 )
    call set_pulld_help( "Chosse from a list of printers",5 )

    let sel = get_pulli_t( "Print Destination? " )

    case sel
        when 1
            # This one assumes wide paper with condensed mode ON.
            # let pr_str = " { cut -c1-180 | pr -e4 -t | tlp; } "
            let pr_str = " { pr -e4 -t | tlp; } "
        when 2
            # Standard, unlimited width pipe to rem printer.
            let pr_str = " { pr -e4 -t | lp; } "
        when 3
            # -> 80 co tty
            let pr_str = " { clear; cut -c1-79|more -dc; echo ""\\n\\nPress ENTER... \\n""|more -3; }"
        when 4
            # file
            let pr_str = "."
            while pr_str[1] matches "[/.]"
                let pr_str=get_str_value( "File Name: ","tmp.out",8,5 )
                if pr_str[1] matches "[/.]" then
                    error "File name may not dflt with '/' or '.'"
                end if
            end while

            if pr_str is not null then

                # put in $HOME dir if relative path specified
                if pr_str[1]<>"/" then
                    let pr_str="$HOME/",pr_str clipped
                end if
                let pr_str=" { cat > ",pr_str clipped,"; } "
            end if
        when 5
              let pr_str = "other"
        otherwise
              let pr_str = ""
    end case

    call close_pulli()

    return pr_str

end function {  get_pr_dest_f()  }


#####################################################################
# Purpose: Get printer destination from user - small selection.
# Returns: RUN string for unix RUN call.
# Bounds : Set unix environment variables LPDEST and PRINTER.
# See    : get_pr_dest_f()
# Authors: JH
#####################################################################
function get_pr_dest()
    define sel    smallint
    define pr_str char(256)

    # They dont want a menu, so dont give them a menu.
    let pr_str = " { pr -e4 -t | tlp; } "
    return pr_str

    call open_pulli( "Printer|Screen|Exit|",8,20 )
    call set_pulld_help( "Local printer output. WARNING: Disables your terminal for print duration",1 )
    call set_pulld_help( "Screen output ( where possible )",3 )

    let sel = get_pulli_t( "Output To ? " )

    let pr_str = ""
    case sel
        when 1
            # Local pass-thru printing.  This one makes
            # no assumptions about printer width.
            let pr_str = " { pr -e4 -t | tlp; } "
        when 2
            # -> 80 column tty
            let pr_str = " { clear; cut -c1-79|more -dc; ",
                " echo ""\\n\\nPress ENTER... \\n""|more -3; }"
    end case

    call close_pulli()
    return pr_str

end function {  get_pr_dest()  }


#####################################################################
# Purpose: Main user access screen for interactive modules.
# Returns:
# Bounds : Init_lib() must have been called.
# See    : close_main_scr
# Authors: JH
#####################################################################
function open_main_scr( title,prog_name,usr,s_title )
    define title     char(80)
    define s_title   char(80)
    define prog_name char(80)
    define td        date
    define usr       char(80)
    define i         smallint

    open window w_true at 3,3 with 2 rows,2 columns
    run "true"
    close window w_true

    let td = today

    open window w_full
        at 1,1 with 23 rows,79 columns

    display "WOOLWORTHS UNIX Systems" at 1,1 attribute( green )
    #display td using "dd/mm/yy" at 2,71 attribute( green )
	display td using "dd/mm/yyyy" at 2,69 attribute( green ) #ET. Changed from 2 to 4  
    let i = 40-length( title clipped )/2
    display " ",title clipped," " at 1,i attribute( reverse )
    let i = 40-length( s_title clipped )/2
    display " ",s_title clipped," " at 2,i attribute( yellow )
    let i = 79-length( prog_name clipped )
    display prog_name clipped at 1,i attribute( green )
    if usr is null then
        let usr="<No user>"
    end if
    display usr clipped at 2,1 attribute( yellow )

end function {  open_main_scr( title,prog_name,usr,s_title )  }


#####################################################################
# Purpose: Close main screen.
# Returns:
# Bounds : open_main_scr() must have been called.
# See    :
# Authors: JH
#####################################################################
function close_main_scr()
    close window w_full
end function {  close_main_scr()  }


#####################################################################
# Purpose: Initialises global variables and array used for pick
#          list. Opens the pick list window at specified screen
#          position ( <x>,<y> ). Window size depends on length of
#          <title>
# Returns: -
# Bounds : May not stack picklists e.g cannot have
#          open_piclist()
#          .....
#          open_piclist()
#          .....
#          close piclist()
#          .....
#          close piclist().
# See    : choose_from_piclist(), addto_piclist(),
#          get_next_pict(), close_piclist(), <_pic_no>,
#          <_max_pics>, _a_piclist[], <_pic_pointer>
# Authors: LL
#####################################################################
function open_piclist( title,r,c )
    define title    char(60)
    define r        smallint
    define c        smallint
    define i        smallint

        # Initialise global variables needed for pick list operation

    let _pic_open = true
    let _pic_no = 1
    let _no_pict = 0
    let _max_pics  = 1000
    let _pic_pointer = 1
    let _pic_title = title
    let _pic_row = r
    let _pic_col = c
    let _pic_dflt_found = false

    for i = 1 to _max_pics
        initialize _a_pic_ord to null
        initialize _a_piclist[i].* to null
    end for

    call set_options( 1 )

    case
#TLR Cater for RF screens
        when length( title ) <= 15
            open window w_piclist at r,c
                with form "piclstrf"
                attribute ( border )
        when length( title ) <= 22
            open window w_piclist at r,c
                with form "piclist"
                attribute ( border )
        when length( title ) <= 35
            open window w_piclist at r,c
                with form "piclist2"
                attribute ( border )
        when length( title ) > 35
            open window w_piclist at r,c
                with form "piclist3"
                attribute ( border )
    end case

    display title to title attribute ( reverse )

end function {  open_piclist( title,r,c )  }


####################################################################
# Purpose: To re-open a previously called pick list.
# Returns: NULL if not previously opened with a title.
# Bounds : Pick list must be closed from a previous open.
# Authors: MB
# Date   : 19-09-95
# See    : picklist_title(). NB. Store and compare the picklist title
#          before re-opening a piclist, or you may re-open a picklist
#          subsequent to the one you intended.
#          eg. lib_view.4gl
####################################################################
function re_open_piclist()
    define i        smallint

    if _pic_title is null then return false end if

    if _pic_open then return false end if
    let _pic_open = true

    call set_options( 1 )

    case
        when length( _pic_title ) <= 22
            open window w_piclist at _pic_row,_pic_col
                with form "piclist"
                attribute ( border )
        when length( _pic_title ) <= 35
            open window w_piclist at _pic_row,_pic_col
                with form "piclist2"
                attribute ( border )
        when length( _pic_title ) > 35
            open window w_piclist at _pic_row,_pic_col
                with form "piclist3"
                attribute ( border )
    end case

    display _pic_title to title attribute ( reverse )

    return true

end function {  re_open_piclist()  }


#####################################################################
# Purpose: Opens a picklist with 2 heading lines.
#          Initialises global variables and array used for pick
#          list.  Opens the pick list window at specified screen
#          position ( <x>,<y> ).  Window size option is passed from
#          the calling program
# Returns: -
# Bounds : May not stack picklists e.g cannot have
#          open_piclist()
#          .....
#          open_piclist()
#          .....
#          close piclist()
#          .....
#          close piclist().
# See    : choose_from_piclist(), addto_piclist(),
#          get_next_pict(), close_piclist(), <_pic_no>,
#          <_max_pics>, _a_piclist[], <_pic_pointer>
# Authors: LL
#####################################################################
function open_piclistd( title1,title2, window_opt,r,c )
    define title1           char(80)
    define title2           char(80)
    define r                smallint
    define window_opt       smallint
    define c                smallint
    define i                smallint

    # Initialise global variables needed for pick list operation.
    let _pic_no = 1
    let _no_pict = 0
    let _max_pics  = 1000
    let _pic_pointer = 1
    let _pic_dflt_found = false

    for i = 1 to _max_pics
        initialize _a_pic_ord to null
        initialize _a_piclist[i].* to null
    end for

    call set_options( 1 )

    case window_opt
        when 1   #  Window size 24 char wide.
            open window w_piclist at r,c
                with form "piclistd"
                attribute ( border )
        when 2   # Window size 37 char wide.
            open window w_piclist at r,c
                with form "piclistd2"
                attribute ( border )
        when 3   # Window size 62 char wide.
            open window w_piclist at r,c
                with form "piclistd3"
                attribute ( border )
        when 4   # Window size 74 char wide.
            open window w_piclist at r,c
                with form "piclistd4"
                attribute ( border,yellow )
    end case

    display title1 to title1 attribute ( yellow )
    display title2 to title2 attribute ( reverse )

end function {  open_piclistd( title1,title2, window_opt,r,c )  }


#####################################################################
# Purpose: Adds a character string to the global pick list array,
#          _a_picklist[].
# Returns: True or False.
# Bounds : Open_piclist() must be called prior to calling this
#          function to ensure that <_pic_no> has been initialised.
#          A max of 60 characters will be displayed.
# See    : open_piclist(), choose_from_piclist(),
#          get_next_pict(), close_piclist(), _a_piclist[],
#          set_pic_all(), is_pic_all(), <_pic_all>,
#          <_max_pics>, <_pic_no>, <_pic_pointer>
# Authors: LL
#####################################################################
function addto_piclist( picstring )
    define picstring    char(150)

    if _pic_no >= _max_pics then return false end if

    let _a_piclist[_pic_no].picstring = picstring
    let _pic_no = _pic_no + 1

    if is_pic_all() then
        call mark_pic_obj()
        return true
    end if

    if picstring matches _pic_dflt then
        let _pic_dflt_found = true
        call mark_pic_obj()
    end if

    return true

end function {  addto_piclist( picstring )  }


#####################################################################
# Purpose: Mark just-inserted picklist object as 'selected'.
# Returns:
# Bounds :
# See    : addto_piclist(), pic_dflt(), set_pic_dflt(), <_pic_dflt>,
#          set_pic_all(), is_pic_all(), <_pic_all>
# Authors: JH
#####################################################################
function mark_pic_obj()
    define    maxx,i            smallint

    # <_pic_no> always points to the NEXT fillable  space, so we must
    # subtract 1 to get markable object.

    # Is _pic_no out of range ?
    if _pic_no < 2 or _pic_no > _max_pics then
        return
    end if
    let _a_piclist[_pic_no-1].pict = "Y"        # Mark the object.
    # Preserve the order in which items are picked.
    let _no_pict = _no_pict+1
    let _a_pic_ord[_pic_no-1] = _no_pict

end function {  mark_pic_obj()  }


#####################################################################
# Purpose: Get a matchable string for a piclist object from user.
# Returns: The string.
# Bounds : Called from choose_from_piclist()
# See    :
# Authors: JH
#####################################################################
function get_pic_match( s )
    define    s            char(80)
    define    c            char(1)

    let c=s[1]
    display c at 12,1 attribute( reverse )

    let int_flag=0
    input s from msgline
#TLR Jan 2003 Cater for Retail Environment - Use their standard keys.
        on key( INTERRUPT )
           if _fkey_std = _stores then
              let int_flag=1
              exit input
           end if

        on key( F3 )
           if _fkey_std = _headoffice then
            let int_flag=1
            exit input
           end if
    end input

    let s=c clipped,s clipped
    display " " at 12,1

    if int_flag then
        return ""
    end if

    return s

end function {  get_pic_match( s )  }


#####################################################################
# Purpose: Allows user to select a minimum of <min_no> and a
#          maximum of <max_no> entries from the array _a_piclist[].
#          If <max_no> < 0 then there is no limit on the number
#          of selections.
# Returns: The number of selections made.
# Bounds :
# See    : open_piclist(), addto_piclist(), get_next_pict(),
#          close_piclist(), _a_piclist[], <_max_pics>, <_pic_no>,
#          <_pic_pointer>.
# Authors: LL
#####################################################################
function choose_from_piclist( min_no,max_no )
    define i               smallint
    define n_selected      smallint
    define c_pict          char(1)
    define ac              smallint
    define old_ac          smallint
    define sc              smallint
    define a_count         smallint
    define re_input        smallint
    define num_scr_lines   smallint
    define min_no          smallint
    define max_no          smallint
#TLR    define pic_match       smallint             MAKE GLOBAL FOR MANIPULATION
    define find_str        char(32)
    define match_str       char(32)
    define str             char(80)
    define search_failed   smallint # True or False.

    let int_flag = 0
    let re_input=true
    let search_failed=false

    call set_glb_options()

    # Find number of objects already marked by mark_pic_obj().
    let n_selected=0
    for i=1 to _pic_no
        if _a_piclist[i].pict = "Y" then
            let n_selected = n_selected+1
        end if
    end for

    call set_count( _pic_no - 1 )
    let a_count = arr_count()
    if a_count = 0 then
        return 0
    end if
    if a_count < 8 then
        let num_scr_lines = a_count
    else
        let num_scr_lines = 8
    end if

    let _pic_match=""
    let find_str=""

    while re_input

        let int_flag =0
        let ac = 1

        input array _a_piclist without defaults from s_piclist.*
            before row
                let old_ac = ac
                let ac = arr_curr()
                let sc = scr_line()
                let c_pict = _a_piclist[ac].pict

                if _pic_match>ac then
                    next field picstring
                end if
                let _pic_match=""

                # Scroll to first line picked by default.
                if _pic_dflt_found then
                    for i=ac+1 to _pic_no
                        if upshift( _a_piclist[i].pict ) = "Y" then
                            let _pic_match=i
                            next field picstring
                        end if
                    end for
                end if

                # Redisplay the screen - required for effective use
                # of Page Up and Page Down
                if abs_( ac - old_ac ) >= 1 or re_input then
                    for i = 1 to num_scr_lines
                        if _a_piclist[ac-sc+i].pict = "Y" then
                            display _a_piclist[ac-sc+i].* to
                                    s_piclist[i].* attribute ( reverse )
                        else
                            display _a_piclist[ac-sc+i].* to
                                    s_piclist[i].*
                        end if
                    end for
                else
                    if _a_piclist[ac].pict = "Y" then
                        display _a_piclist[ac].* to
                                s_piclist[sc].* attribute ( reverse )
                    end if
                end if

                if re_input then
                    let re_input=false
                end if

            on key( F1 )
                if str[1,4] != "Ctrl"				
                then
                    let str = "Ctrl F-Next Ctrl Y-All Ctrl N-None F1-Help"
                else
                   if _fkey_std = _stores then                               #TLR
                      let str="F1-help Entr-Pick F3-Up F4-Dn CtrlC-Cncl"
                   else
                      let str="F1-help F3-Cncl Entr-Pick F7-Up F8-Dn"
                   end if
                   if max_no != 1 then
                       if _fkey_std = _stores then
                          let str= str clipped, " ESC-OK"
                       else
                          let str= str clipped, " F10-OK"
                       end if
                   end if
                end if
                display str to msgline attribute ( reverse )

            before field pict
                # Restore default_key_display.
                if str is null or str[1,2] != "F1" then
                    if _fkey_std = _stores then
                       let str="F1-help Entr-Pick F3-Up F4-Dn CtrlC-Cancel"
                    else
                       let str="F1-help F3-Cncl Entr-Pick F7-Up F8-Dn"
                    end if
                    if max_no = 1 then
                    else
                        if _fkey_std = _stores then
                            let str= str clipped, " ESC-OK"
                        else
                            let str= str clipped, " F10-OK"
                        end if
                    end if
                    display str to msgline attribute ( reverse )
                end if

            after field pict
                if ( ac + _rep_max_lines-2 ) > a_count and
                    fgl_lastkey() = fgl_keyval("nextpage")      #2005
                then
                    error "There are no more rows in the direction you are going"
                    next field pict
                end if
                if ( ac + 1 ) > a_count and is_downward() then
                    error "There are no more rows in the direction you are going"
                    next field pict
                end if

                # If they pressed an alphanumeric, find the pick string
                # which has it as first Capitalised element after the
                # current pos.

                let _pic_match=""
                if _a_piclist[ac].pict matches "[a-z0-9A-XZ]" then

                    # First look after the current pos.
                    let find_str=find_str clipped,
                                _a_piclist[ac].pict clipped
                    let find_str=get_pic_match( find_str )
                    if find_str is null then
                        next field picstring
                    end if
                    display str to msgline attribute ( reverse )

                    let match_str="*",find_str clipped,"*"

                    for i=ac to _pic_no
                        if upshift( _a_piclist[i].picstring )
                            matches upshift( match_str )
                        then
                            let _pic_match=i
                            exit for
                        end if
                    end for

                    # Now look before the current pos if not found.
                    if _pic_match is null then
                        for i=1 to ac-1
                            if upshift( _a_piclist[i].picstring )
                                matches upshift( match_str )
                            then
                                let _pic_match=i
                                exit for
                            end if
                        end for
                    end if

                    if _pic_match is null then
                        error " No match to '",match_str clipped,
                            "' found. "
                        let search_failed = true
                    end if
                end if
                let find_str=""

                # Don't allow user to modify the pict field.
                if ( _a_piclist[ac].pict != c_pict ) or
                   ( _a_piclist[ac].pict is null and c_pict is not null ) or
                   ( _a_piclist[ac].pict is not null and c_pict is null )
                then
                    let _a_piclist[ac].pict = c_pict
                    display _a_piclist[ac].pict to s_piclist[sc].pict
                end if

                # If we found a match to their keypress, exit input
                # and move cursor to the found match.
                if _pic_match < ac then
                    let re_input=true
                    exit input
                end if

                if ( _pic_match=ac or ac> a_count or search_failed )
#TLR make it easier to read                   and not fgl_lastkey() = 2000 # Up.
#TLR                                          and not fgl_lastkey() = 2006 # Page Up.
                   and not fgl_lastkey() = fgl_keyval("up")
                   and not fgl_lastkey() = fgl_keyval("prevpage")
                   
                then
                    let search_failed = false
                    next field pict
                end if

                if _pic_match>ac {and not is_downward()} then
                    next field picstring
                end if

            on key( control-f )    ## Find next match to <match_str>
                for i=ac+1 to _pic_no
                    if upshift( _a_piclist[i].picstring )
                        matches upshift( match_str )
                    then
                        let _pic_match=i
                        next field picstring
                    end if
                end for
                error " No further match to '",match_str clipped,"' found. "

#TLR Jan 2003 Cater for retail look and feel
            on key ( INTERRUPT )
                if _fkey_std = _stores then
                   # Unmark all highlighted rows.
                   if n_selected > 0 then
                       for i = 1 to a_count
                           let _a_piclist[i].pict  = ""
                       end for
                       let n_selected = 0
                   end if
                   let int_flag = 1
                   exit input
                end if

            on key ( F3 )
                if _fkey_std = _headoffice then
                   # Unmark all highlighted rows.
                   if n_selected > 0 then
                       for i = 1 to a_count
                           let _a_piclist[i].pict  = ""
                       end for
                       let n_selected = 0
                       let c_pict = ""

# Going to abandon picklist anyway so why update the screen at this point.
#                   for i = 1 to num_scr_lines
#                       display _a_piclist[ac-sc+i].* to s_piclist[i].*
#                   end for

                   end if
                   let int_flag = 1
                   exit input
                end if

            on key ( control-n )
                # Unmark all highlighted rows.
                if n_selected > 0 then
                    for i = 1 to a_count
                        let _a_piclist[i].pict  = ""
                    end for
                    let n_selected = 0
                    let c_pict = ""

                    for i = 1 to num_scr_lines
                        display _a_piclist[ac-sc+i].* to s_piclist[i].*
                    end for
                end if

            on key ( control-y )
                # Mark all rows.
                if n_selected < a_count then
                    if  a_count <= max_no or max_no < 0 then
                        for i = 1 to a_count
                            let _a_piclist[i].pict  = "Y"
                            let _a_pic_ord[i] = i
                        end for
                        let n_selected = a_count
                        let c_pict = "Y"

                        for i = 1 to num_scr_lines
                            display _a_piclist[ac-sc+i].picstring to
                            s_piclist[i].picstring attribute ( reverse )
                            display _a_piclist[ac-sc+i].pict to
                                                      s_piclist[i].pict
                        end for
                    else
                        error " A maximum of ",max_no," selections",
                                  " may be made."
                    end if
                end if

            on key ( control-m )        # Mark/unmark object.
                # Ignore if user has gone beyond last array element.
                if ac <= a_count then
                    if c_pict is null then       {Highlight}

                        # Don't allow user to make more than <max_no>
                        # selections.
                        if n_selected < max_no or max_no < 0 then
                            let c_pict = "Y"
                            let _a_piclist[ ac ].pict = "Y"
                            let n_selected = n_selected + 1
                            let _a_pic_ord[ac] = n_selected
                            display _a_piclist[ac].* to s_piclist[sc].*
                                attribute( reverse )

                            # Hop out if only one selection is
                            # required.
                            if max_no = 1 then
                                exit input
                            end if
                        else
                            error " A maximum of ",max_no," selections",
                                  " may be made "
                        end if
                    else                          # Un-highlight.
                        let _a_piclist[ ac ].pict = ""
                        initialize _a_pic_ord[ac] to null
                        let c_pict = ""
                        let n_selected = n_selected - 1
                        display _a_piclist[ ac ].* to s_piclist[ sc ].*
                    end if

                    display _a_piclist[ac].pict to
                        s_piclist[ sc ].pict
                end if

            after input
                # Ensure that at least <min_no> selections have
                # been made.  If not re dflt the input array.
                if int_flag = 0 and n_selected < min_no then
                    error " A minimum of ",min_no, " selections must ",
                           "be made "
                    let re_input=true
                end if

        end input

    end while # re_input.

    call init_options()

    if int_flag then
        return 0
    end if
    return n_selected

end function {  choose_from_piclist( min_no,max_no )  }


#####################################################################
# Purpose: Close the window used for generic pick list function.
# Returns:
# Bounds : open_piclist() must have been called before this.
# See    : open_piclist(), addto_piclist(), choose_from_piclist(),
#          get_next_pict(), _a_piclist[], <_pic_no>, <max_pics>,
#          <_pic_pointer>
# Authors: LL
#####################################################################
function close_piclist()
    let _pic_open = false
    close window w_piclist
    call restore_options()
end function {  close_piclist()  }


#####################################################################
# Purpose: To get the next selected element from _a_piclist[]
# Returns: A character string if the next selected element
#          is found, "" otherwise.
# Bounds : Choose_from_piclist() must be called before this
#          function.
# See    : open_piclist(), addto_piclist(), choose_from_piclist(),
#          get_next_pict(), _a_piclist[],<_no_pics>, <_max_pics>,
#          <_pic_pointer>
# Authors: LL
#####################################################################
function get_next_pict()
    define i,min_pic,found_pic    smallint

    let found_pic = ""

    # Find next smallest member.
    let min_pic=_pic_no+1
    for i = 1 to _pic_no
        if _a_pic_ord[i]<min_pic and _a_piclist[i].pict = "Y"
        then
            let min_pic=_a_pic_ord[i]
            let found_pic=i
        end if
    end for

    if found_pic then
        initialize _a_pic_ord[found_pic] to null
        let _a_piclist[found_pic].pict = ""
        return _a_piclist[found_pic].picstring
    end if

    return ""

end function {  get_next_pict()  }


#####################################################################
# Purpose: To get the next selected element from _a_piclist[]
# Returns: A character string if the next selected element
#          is found, does not reset pict to " "
# Bounds : Choose_from_piclist() must be called before this
#          function.
# See    : open_piclist(), addto_piclist(), choose_from_piclist(),
#          get_next_pict(), _a_piclist[],<_no_pics>, <_max_pics>,
#          <_pic_pointer>
# Authors: Theo Filander
#####################################################################
function view_next_pict(j)
    define i,j,min_pic    smallint


    # Find next smallest member.
    let min_pic=_pic_no+1
    for i = j to _pic_no 
        if _a_pic_ord[i]<min_pic and _a_piclist[i].pict = "Y" then
            return _a_piclist[i].picstring , i
        end if
    end for

	 return " ",i


end function {  view_next_pict()  }


#####################################################################
# Purpose: Picklist of days of the week with <dflt> first.
#          Typically today.
# Returns: <day name> or null
# Bounds :
# See    :
# Authors: KC
#####################################################################
function pic_a_day( title,primer,dflt,r,c )
define title       char(80)
define primer      char(80)
define dflt        date
define r,c         smallint
define day_no      smallint
define i           smallint
define picstring   char(80)

    call open_piclist( title, r, c )

    if primer is not null then
        if not addto_piclist( primer clipped ) then
           return ""
        end if
    end if

    for i = 0 to 6
        let picstring = day_name( weekday( dflt + i ))
        if not addto_piclist( picstring clipped ) then
            exit for
        end if
    end for

    if choose_from_piclist( 0,1 ) then end if
    call close_piclist()
    return get_next_pict()

end function {  pic_a_day( title,primer,dflt,r,c )  }


#####################################################################
# Purpose: A picklist of months dflting with <dflt> month.
#          Typically month( today ).
# Returns: month <number>, <name>
# Author : MB
# Date   : 21/03/95
# See    :
#####################################################################
function pic_a_month( title,primer,dflt,r,c )
define title       char(80)
define primer      char(80)
define dflt        smallint
define r           smallint
define c           smallint
define i           smallint
define s           char(80)

    call open_piclist( title, r, c )

    if primer is not null then
        if not addto_piclist( primer clipped ) then
           return ""
        end if
    end if

    for i = dflt to 12
        let s = i using "#&", " ",  month_name( i )
        if addto_piclist( s ) then end if
    end for
    for i = 1 to dflt-1
        let s = i using "#&", " ",  month_name( i )
        if addto_piclist( s ) then end if
    end for

    let i = choose_from_piclist( 0,1 )
    let s = get_next_pict()
    call close_piclist()
    return s[1,2], s[4,13]

end function {  pic_a_month( title,primer,dflt,r,c )  }


####################################################################
# Purpose: Determine the title of the last pick list opened.
# Returns: String.
# Author : MB
# Date   : 22/09/95
# See    : open_picklist(), re_open_picklist()
####################################################################
function picklist_title()
    return _pic_title
end function {  picklist_title()  }


####################################################################
# Purpose: determine if any key which would result in
#          a downward movement was struck.
# Returns: <true/false>
# Bounds : For use in choose_from_picklist().
# Author : MB
# Date   : 24/11/95
####################################################################
function is_downward()
    if fgl_lastkey() = fgl_keyval( "return" ) or
       fgl_lastkey() = fgl_keyval( "down" )   or
       fgl_lastkey() = fgl_keyval( "right" )  or
       fgl_lastkey() = fgl_keyval( "tab" )    or
       is_special_key()
    then
        return true
    end if
    return false
end function {  is_downward()  }


######################################################################
# Purpose: Debugging of SQL statements.
# Returns:
# Bounds :
# See    :
# Authors: LL JH
######################################################################
function show_sqlca()
    define    i        integer
    define    c        char(1)

    options
        form line 1

    open window w_show_sqlca
        at 9,53 with form "sqlca"
        attribute( border )

    display by name sqlca.sqlcode

    for i = 1 to 6
        display sqlca.sqlerrd[i] to s_sqlerrd[i].*
    end for

    prompt "" for char c

    close window w_show_sqlca

    options
        form line 3

end function {  show_sqlca()  }


####################################################################
# Purpose: Termnate a pick list which selects multiple values.
# Returns: The number of items picked or NULL if no data to pick.
# Author : MB Tue Feb 11 16:16:34 USAST 1997
# Note   : get_next_pict() is still valid after closing the picklist.
# Bounds : You cannot open_piclist() again if you still intend
#          to get_next_pict().
####################################################################
function num_pict( mini,maxi )
define
    n,mini,maxi smallint       # Number range to pick.
    let n = choose_from_piclist( mini,maxi )
    call close_piclist()
    return n
end function {  num_pict( mini,maxi )  }


####################################################################
# Purpose: Termnate a pick list which only selects a SINGLE value.
# Returns: Substring_value[Begin,End] of picked row
#          or NULL if no data to pick.
# Note   : get_next_pict() is still valid after closing the picklist.
# Author : MB Thu Feb  6 16:10:50 USAST 1997
####################################################################
function item_pict( b,e )
define b,e smallint
    if choose_from_piclist( 1,1 ) then end if
    call close_piclist()
    let _scratch = get_next_pict()
    return _scratch[b,e]
end function {  item_pict( b,e )  }


####################################################################
# Purpose: Prompt to use the unix spooler to duplicate reports.
#          eg.  "lp -d rp2it -n <number>"
# Returns: A string containing " -n [1-5] " or null if aborted.
# Usage  : let str = "lp -d rp2it ", print_copies(), file_names
# Author : MB.
# Date   : 12/06/95
####################################################################
function print_copies()
   define copies_ smallint
   define str char(16)

let copies_ = get_int_value( "How Many Copies:~",1,5,1,6,9,
                "You may print up to 5 copies of this report" )
if copies_ is null then return "" end if
let str = " -n ", copies_ using "#"
return str

end function {  print_copies()  }


####################################################################
# Purpose: Precedes a picklist call which wants all elements selected
#          by default.
# Returns: -
# Usage  : call set_pic_all( true )
# Author : MB.  Tue Feb 18 10:48:38 USAST 1997
####################################################################
function set_pic_all( bool )
define bool char(1)
    let _pic_all = bool
end function {  set_pic_all( bool )  }


####################################################################
# Purpose: Provide an external method to be able to see this value.
# Returns: True or false.
# Usage  : if is_pic_all() then call mark_pic_obj() end if
# See    : set_pic_all().
# Author : MB.  Tue Feb 18 11:04:01 USAST 1997
####################################################################
function is_pic_all()
    return _pic_all
end function {  is_pic_all()  }


####################################################################
# Purpose: Provide an external method to be able to set this value.
# Returns: -
# Usage  : cal set_pic_dflt( "*xyz[0-9]*abc*" )
# See    : set_pic_all( bool )
# Author : MB.  Mon Mar 10 17:15:47 USAST 1997
####################################################################
function set_pic_dflt( str )
define str char(150)
    let _pic_dflt = str
end function {  set_pic_dflt()  }


####################################################################
# Purpose: Provide an external method to be able to see this value.
# Returns: A string like "*xyz[0-9]*abc*".
# Usage  : if str_ matches pic_dflt() then call mark_pic_obj() end if
# See    : set_pic_all( bool )
# Author : MB.  Mon Mar 10 17:15:47 USAST 1997
####################################################################
function pic_dflt()
    return _pic_dflt
end function {  pic_dflt()  }

####################################################################
# Purpose: Provide an external method to be able to reference the
#          picklist high water mark.
# Returns: The number of rows inserted into the picklist array so far.
# Note   : The _pic_no is the next open slot,  so we subtract one.
# Usage  : if pic_highwater() != choose_from_piclist() then
#              display "Some items were not picked!"
#          end if
# See    : addto_piclist(), set_pic_all( bool )
# Author : Mark Besaans.  Wed Sep 30 11:47:26 USAST 1998
####################################################################
function pic_highwater()
    return (_pic_no-1)
end function {  pic_highwater()  }


####################################################################
# Purpose: Return the value of the Environment Variable FKEY_STANDARD
#          to calling program
# Returns: _fkey_std      char(1)
# Author : Tracy-Lee Reaper
# Date   : 23/01/2003
# See    : init_options
####################################################################
function get_fkey_std()
     return _fkey_std
end function
####################################################################
# Purpose: Return the value of the test variable _headoffice
#          to calling program
# Returns: _headoffice      char(1)
# Author : Tracy-Lee Reaper
# Date   : 23/01/2003
# See    : init_options
####################################################################
function get_headoffice()
    return _headoffice
end function
####################################################################
# Purpose: Return the value of the test variable _headoffice
#          to calling program
# Returns: _stores      char(1)
# Author : Tracy-Lee Reaper
# Date   : 23/01/2003
# See    : init_options
####################################################################
function get_stores()
    return _stores
end function
####################################################################
# Purpose: Read the environment variable that controls the function 
#          keys
# Author : Tracy-Lee Reaper
# See    :
####################################################################
function get_fkey_env()
    let _fkey_std = null 
    let _fkey_std = fgl_getenv("FKEY_STANDARD")
    if _fkey_std is null then
       let _fkey_std = "H"
    end if

    let _headoffice = "H"
    let _stores     = "S"
    let _dc         = "D"			#not used currently


end function
####################################################################
# Purpose: Provide an external method to be able to set this value.
# Returns: -
# Usage  : call set_match_arr( arr_curr )
# Author : TLR  06/03/03 
####################################################################
function set_match_arr( row_pos )
define row_pos smallint
	 let _pic_match = row_pos
end function {  set_match_arr() }
####################################################################
# Purpose:
# Returns:
# Bounds :
# Author :
# Date   :
# See    :
####################################################################
#EOF
