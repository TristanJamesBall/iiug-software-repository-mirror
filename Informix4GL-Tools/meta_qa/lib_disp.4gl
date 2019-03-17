{    @(#) lib_disp.4gl 1.1.4.3 01/11/02        }

define
   m_win_open    smallint,
   m_row         smallint,
   m_col         smallint,
   m_rows        smallint,
   m_cols        smallint,
   g_scratch     char(300),
   g_fld_no      smallint

##################################################################
function lib_no_data()
##################################################################
# display message and prompt user
define
l_row       smallint,
l_string    char(80),
l_scratch   char(300)

call lib_display(-4,0,-1,"BLINK","Press any key","No Data Found",0)
   returning l_scratch

end function {  lib_no_data()  }

##################################################################
function lib_yes_no(l_string)
##################################################################
# display message and prompt user
define
l_row       smallint,
l_string    char(80),
l_scratch   char(300)

call lib_display(-4,0,-1,"","(Y/N)",l_string,0)
   returning l_scratch
return l_scratch

end function {  lib_yes_no(l_string)  }

##################################################################
function lib_sleep_win(l_row,l_string)
##################################################################
# display message and prompt user
define
l_row       smallint,
l_string    char(80),
l_scratch   char(300)

call lib_display(l_row,0,-1,"","(sleep)",l_string,0)
   returning l_scratch

end function {  lib_sleep_win(l_row,l_string)  }

##################################################################
function lib_msg_win(l_row,l_string)
##################################################################
# display message and prompt user
define
l_row       smallint,
l_string    char(80),
l_scratch   char(300)

call lib_display(l_row,0,-1,"","(enter)",l_string,0)
   returning l_scratch

end function {  lib_msg_win(l_row,l_string)  }

##################################################################
function lib_disp_string(l_row,l_col,l_string,l_attrib)
##################################################################
# display a string centered at a specific row and column
define
   l_row      smallint,
   l_col      smallint,
   l_string   char(500),
   l_attrib   char(8),
   l_scratch  char(300),
   l_start    smallint,
   l_end      smallint,
   l_max      smallint,
   l_cnt      smallint


let l_cnt = 1
let l_start = 1
let l_max = lib_scr_width()
let l_end = l_max
for l_cnt = 1 to l_col              # find first row to display string on
   if length(l_string) <= (l_max*l_cnt) then
      exit for
   end if
   let l_row = l_row - 1
end for
while true
   if l_start > length(l_string) then
      exit while
   end if
   if l_end > length(l_string) then
      let l_end = length(l_string)
   end if
   call lib_display(l_row,0,0,l_attrib,"",l_string[l_start,l_end],0)
      returning l_scratch
   let l_start = l_end + 1
   let l_end = l_end + l_max
   let l_row = l_row + 1
end while

end function {  lib_disp_string(l_row,l_col,l_string,l_attrib)  }

##################################################################
function lib_scr_width()
##################################################################
# returns maximum screen/window width
define
   l_win_cols      smallint

whenever error continue
for l_win_cols = 80 to 1 step -1
   let status = 0
   display " " at 1,l_win_cols
   if status = 0 then
      exit for
   end if
end for
whenever error stop
return l_win_cols

end function {  lib_scr_width()  }

##################################################################
function lib_scr_length(l_win_cols)
##################################################################
# returns maximum screen/window length
define
   l_win_cols      smallint,
   l_win_rows      smallint

whenever error continue
for l_win_rows = 25 to 1 step -1
   let status = 0
   display " " at l_win_rows,l_win_cols
   if status = 0 then
      exit for
   end if
end for
whenever error stop
return l_win_rows

end function {  lib_scr_length(l_win_cols)  }

##################################################################
function lib_center(l_string,l_width)
##################################################################
# centers a given string
define
l_string      char(80),
l_retstr      char(512),
l_tmp         smallint,
l_width       smallint

for l_tmp = 1 to ((l_width-length(l_string))/2)
   let l_retstr[l_tmp,l_tmp] = " "
end for
let l_tmp = ((l_width-length(l_string))/2)-1
if l_tmp<=0 then
   let l_retstr = l_string clipped
else
   let l_retstr = l_retstr[1,l_tmp], l_string clipped
end if
return l_retstr

end function {  lib_center(l_string,l_width)  }

##################################################################
function lib_repeat(l_string,l_cnt)
##################################################################
# repeats a given string
define
l_string      char(80),
l_retstr      char(512),
l_tmp         smallint,
l_cnt         smallint

if l_string = " " then
   for l_tmp = 1 to l_cnt
      let l_retstr[l_tmp,l_tmp] = " "
   end for
   let l_retstr[1,l_cnt] = " "
else
   for l_tmp = 1 to l_cnt
      let l_retstr = l_retstr clipped,l_string clipped
   end for
end if
return l_retstr

end function {  lib_repeat(l_string,l_cnt)  }

##################################################################
function lib_close_win()
##################################################################
# close window w_display in lib_display when libraru leaves
# window open

let m_win_open = false
close window w_display

end function {  lib_close_win()  }

#############################################################################
function lib_display(l_row,l_col,l_window,l_attrib,l_prompt,l_string,l_width)
#############################################################################
# where a window is used, the position refers to the position relative to
# the screen
define
   l_row        smallint,        # starting row
   l_col        smallint,        # starting column
   l_window     smallint,        # use window
   l_attrib     char(10),        # display attributes
   l_prompt     char(80),        # prompt string(null/blank for no prompt)
   l_string     char(80),        # message string
   l_width      smallint,        # maximum width specified

   l_just       smallint,        # justification
   l_max        smallint,        # maximum width calculated
   l_rows       smallint,        # window height
   l_cols       smallint,        # window width
   l_s_cols     smallint,        # window width for string
   l_win_used   smallint,        # rows used by window
   l_win_rows   smallint,        # current window height
   l_win_cols   smallint,        # current window width
   l_border     smallint,        # use window with border
   l_keep_open  smallint,        # keep window open
   l_right      smallint,        # right aligned
   l_center     smallint,        # center aligned
   l_tmp        smallint,        # temp variable
   l_ans        char(30)         # prompt response

let l_just      = 0
let l_max       = 0
let l_rows      = 0
let l_cols      = 0
let l_s_cols    = 0
let l_win_used  = 0
let l_win_rows  = 0
let l_win_cols  = 0
let l_border    = 0
let l_keep_open = 0
let l_right     = 0
let l_center    = 0
let l_tmp       = 0
let l_ans       = 0

#whenever error stop
let l_keep_open = false
#check if window should be left open
if l_window = 2 or l_window = -2  then
   let l_keep_open = true
   let l_window = l_window/2
end if

#check if window should have border
if l_window = -1 then
   let l_window = true
   let l_border = true
else
   let l_border = false
end if

#check if right aligned
if l_col < 0 then
   let l_right = true
else
   let l_right = false
end if

#check if center aligned
if l_col = 0 then
   let l_center = true
else
   let l_center = false
end if

#set rows/columns used by border
if l_window then
   let l_win_used = 2
else
   let l_win_used = 0
end if

#find screen/window sizes
if l_window then
   let l_win_rows = 24
   let l_win_cols = 80
else
   if not l_keep_open then
      let l_win_rows = lib_scr_width()
      let l_win_cols = lib_scr_length(l_win_cols)
   end if
end if

#find maximum string length - trim to max
if l_width > 0 then
   let l_string = l_string[1,l_width]
   let l_prompt = l_prompt[1,l_width]
end if

#trim to maximum screen/window size
let l_max = l_win_cols-l_win_used
let l_string = l_string[1,l_max]
let l_prompt = l_prompt[1,l_max]

#find window width and check string/prompt
let l_s_cols = length(l_string)
if l_window then
   if l_s_cols+2 <= l_max then
      let l_s_cols = l_s_cols + 2
   end if
end if
let l_cols = length(l_prompt)
if l_window then
   if l_cols+2 <= l_max then
      let l_cols = l_cols + 2
   end if
end if
if l_s_cols > l_cols then
   let l_cols = l_s_cols
end if
if l_window then
   if l_width > l_cols then
      let l_cols = l_width
   end if
end if
if l_prompt = "(enter)" then
   #minimum columns required for enter prompt
   if l_cols < 27 then
      let l_cols = 27
   end if
end if
if l_prompt is null or l_prompt = " " or l_prompt = "(sleep)" then
   let l_rows = 1
else
   let l_rows = 2
end if

#find starting row
case
   when l_row = 0
      #center in window/screen
      let l_row = l_win_rows/2 - (l_win_used/2)
   when l_row < 0
      #position from bottom of screen/window
      let l_row = l_win_rows+l_row+1-l_rows-(l_win_used/2)
      #check not too high
      if l_row-(l_win_used/2) < 1 then
         let l_row = 1+(l_win_used/2)
      end if
   otherwise
      #position from top of window/screen and not too high
      if l_row-(l_win_used/2) < 1 then
         let l_row = 1+(l_win_used/2)
      end if
      #check not too low
      if l_row+(l_win_used/2)+l_rows > l_win_rows then
         let l_row = l_win_rows+1-l_rows-(l_win_used/2)
      end if
end case

#find starting column
case
   when l_col = 0
      #center in window/screen
      let l_col=l_win_cols/2-(l_win_used/2) - (l_cols/2)
      #check not too far left
      if l_col < 1 then
         let l_col = 1
      end if
   when l_col < 0
      #position from right of window/screen
      let l_col = l_win_cols+l_col+1-l_cols-(l_win_used/2)
      let l_col = l_col -1
      #check not too far left
      if l_col-(l_win_used/2)<1 then
         let l_col = 1+(l_win_used/2)
      end if
   otherwise
      #position from left of window/screen
      #check not too far left
      if l_col-(l_win_used/2) < 1 then
         let l_col = 1+(l_win_used/2)
      end if
      #check not too far right
      if l_col+(l_win_used/2)+l_cols > l_win_cols then
         let l_col = l_win_cols+1-l_cols-(l_win_used/2)
      end if
end case

#open window
if l_window then
   #check if window was kept open from previous call
   if m_win_open then
      if m_row = l_row and m_col = l_col and m_rows = l_rows
      and m_cols = l_cols then else
         call lib_close_win()
      end if
   end if
   if not m_win_open then
      if l_border then
         if l_col = 1 then let l_col = 2 end if
         open window w_display at l_row,l_col
            with l_rows rows, l_cols columns
            attribute(border,form line first,prompt line last)
      else
         open window w_display at l_row,l_col
            with l_rows rows, l_cols columns
            attribute(form line first,prompt line last)
      end if
   end if
end if

#display string
if l_window then
   let l_row = 1
   let l_col = 2
else
   if l_width > 0 then
      #display spaces to clear previous display
      case
         when l_right
            let l_tmp = l_col+length(l_string)-l_width
            let g_scratch = lib_repeat(" ",l_width)
            let g_scratch = g_scratch[1,l_width]
            display g_scratch at l_row,l_tmp
         when l_center
            for l_tmp = (l_col-((l_width-length(l_string))/2))
            to (l_col+((l_width+length(l_string))/2))
               message l_row,"|",l_tmp
               sleep 1
               display " " at l_row,l_tmp
            end for
         otherwise
            for l_tmp=(l_col+length(l_string)) to (l_col+l_width-1)
               display " " at l_row,l_tmp
            end for
      end case
   end if
end if

if l_window then
   let l_string = lib_center(l_string,l_cols)
end if
case upshift(l_attrib)
   when "REVERSE"
      display " ",l_string clipped at l_row,l_col attribute(reverse)
   when "BLINK"
      display " ",l_string clipped at l_row,l_col attribute(blink)
   when "REVBLINK"
      display " ",l_string clipped at l_row,l_col attribute(reverse,blink)
   otherwise
      display " ",l_string clipped at l_row,l_col
end case

#prompt for response
case
   when upshift(l_prompt) matches "*(Y/N)*"
      while true
         let g_scratch = lib_center(l_prompt,l_cols)
         prompt g_scratch clipped," " for char l_ans
         case
            when upshift(l_ans) = "Y"
               let l_ans = true
               exit while
            when upshift(l_ans) = "N"
               let l_ans = false
               exit while
            otherwise
               error " "
         end case
      end while
   when l_prompt = "(enter)"
      let g_scratch = "Press <ENTER> to continue"
      let g_scratch = lib_center(g_scratch,l_cols)
      prompt g_scratch clipped," " for char l_ans
      let l_ans = true
   when l_prompt = "(return)"
      let g_scratch = "Press <RETURN> to continue"
      let g_scratch = lib_center(g_scratch,l_cols)
      prompt g_scratch clipped," " for char l_ans
      let l_ans = true
   when l_prompt = "(sleep)"
      sleep 1
   when l_prompt is null or l_prompt = " "
      exit case
   otherwise
      prompt " ",l_prompt," " for l_ans
end case

#close window
let m_row = l_row
let m_col = l_col
let m_rows = l_rows
let m_cols = l_cols
if l_window then
   if l_keep_open then
      let  m_win_open = true
   else
      call lib_close_win()
   end if
end if
return l_ans

end function {  lib_display(l_row,l_col,l_window,l_attrib,l_prompt,l_string,l_width)  }

#############################################################################
# NB.    : This Function Superseded by split(delimiter,str) and field(n).
function lib_get_next_del(l_del,l_string)
#############################################################################
define
   l_string    char(512),
   l_del       char(1),
   l_fld_no    smallint,
   l_ret_string char(512)

let l_fld_no = g_fld_no + 1
call lib_get_del_fld(l_del,l_fld_no,l_string) returning l_ret_string

return l_ret_string

end function {  lib_get_next_del(l_del,l_string)  }


#############################################################################
# NB.    : This Function Superseded by split(delimiter,str) and field(n).
# Purpose: Get the <l_fld_no>th field delimited by <l_del> from a string<l_string>.
# Returns: A string which can be null.
# Author : EvdM
# Refer  : lib_get_next_fld()
#############################################################################
function lib_get_del_fld(l_del,l_fld_no,l_string)
define
   l_del       char(1),
   l_fld_no    smallint,
   l_string    char(512),
   l_cur_fld   smallint,
   l_length    smallint,
   l_cnt       smallint,
   l_last_del  smallint,
   l_start_cnt smallint

#28812128.0|101|926737|B0|L|26.99|I|H||N|26/02/93|1||1||#|1|

let l_cur_fld  = 0
let l_length   = 0
let l_cnt      = 0
let l_last_del = 0

let l_cur_fld = 0
if l_fld_no < 1 then return "" end if

let l_length = length(l_string)
for l_cnt = 1 to l_length
   if l_string[l_cnt,l_cnt] = l_del then
      let l_cur_fld = l_cur_fld + 1
      if l_fld_no = l_cur_fld then
         exit for
      else
         let l_last_del = l_cnt
      end if
   end if
   # trap no end delimeter condition.
   if l_cnt = l_length then
      let l_cnt = l_cnt + 1
      let l_cur_fld = l_cur_fld + 1
      exit for
   end if
end for

# Trap required field > no of fields in string.
if l_fld_no > l_cur_fld then return "" end if

# Sets global field number for in case the next delimited field must be fetched.
let g_fld_no = l_fld_no

# Trap null string.
if (l_last_del+1 > l_cnt-1) then return "" end if

# Got the field.
return l_string[l_last_del+1,l_cnt-1]

end function {  lib_get_del_fld(l_del,l_fld_no,l_string)  }


####################################################################
# Purpose:
# Returns:
# Bounds :
# Author :
# Date   :
# See    :
####################################################################
#EOF
