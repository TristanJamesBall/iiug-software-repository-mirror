{##############################################################################
#  Module       : browser.4gl  (version 1.22)
#  Programmers  : Joseph Cullipher
#  Date         : 06/03/97
#  Description  : This module performs the browsing of a table
#
#  Database     : Any
#
#  Functions    : browse_array
#               : point_shoot
#               : line_down
#               : line_up
#               : page_up
#               : page_down
#               : get_arr_pos
#               : show_page
#               : reload_array
#               : get_length
#               : beep
#               : change_ops
#  
# The ability to do expressions and define window attributes, to work with
# aliases and tablenames not specified in Mcolnames will be in upcoming versions
###############################################################################}

define
   Mtablename varchar(255),         --self explanatory
   Mcolnames char(256),             --columns to select from (MUST be listed)
   Mselect char(512),               --the select statement
   Mwhere char(256),                --the where clause
   Morder char(256),                --the order by
   Mbeginning smallint,             --true or false beginning of table
   Mnbr_cols smallint,              --the number of columns to select/display
   Moptions varchar(20),            --any extra prompt options
   A_browse array[100] of char(78), --Array to use through out this module
   Mmax_len smallint,               --the Max length of the array
   A_substr array[20] of record
      len char(5),                  --holds size of each column
      name char(37),                --holds name of each column
      type smallint
   end record,
   Mdescending,M_asc_desc smallint, --determines order by
   Mmatchit varchar(78),            --holds matching cahracters for reload
   Mstart_row smallint,
   A_info array[20] of char(78)     --columns get fetched into

{##############################################################################
#  Function     : browse_array
#  Module       : browser.4gl 
#  Programmers  : Joseph Cullipher
#  Date         : 06/03/97
#  Description  : This function performs the loading of the array and the sizing
#               : of the window. browse_array may be called up to 10 times.
#
#  Received Parameters: 1. Mtablename2 - table name to select from
#                     :       (currently only set for 1 table)
#                     : 2. Mcolnames2 - column names to display
#                     :       (must be listed no * )
#                     : 3. Mwhere2 - the where clause
#                     : 4. Morder2 - the order by clause (can be null)
#                     : 5. Moptions2 - available options to choose from i.e.EQMD
#                     : 6. Msize - the number of array elements to display
#                     : 7. Mcol - starting column to open the window at
#                     : 8. Mrow - starting row to open the window at
#                     : 9. Mcheck - 2 char to start out at in no options(#5)
#                     :10. Mpg_head - the window title/heading
#                     :11. Mcol_head - the column titles/headings
#                     :12. Mopt_stmt - the display statement for the options(#5)
#                     :13. M_opn_win - true or false for opening the window
#                     :14. M_close_win - true or false for closing the window
#
#  Returned Parameters: Mi - a smallint combination of the array element number
#                     :    and a key stroke they pressed if #5 above
#                     : A_browse[Mj] -the complete array element that was chosen
#                     :    it is 78 characters long.
#
###############################################################################}

function browse_array(Mtablename2,Mcolnames2,Mwhere2,Morder2,Moptions2,Msize,
   Mcol,Mrow,Mcheck,Mpg_head,Mcol_head,Mopt_stmt,M_opn_win,M_close_win)
   define
      Mtablename2 varchar(255),  --self explanatory
      Mcolnames2 char(256),      --columns to select from (must be listed)
      Mwhere2 char(256),         --the where clause (blank for the whole table)
      Morder2 char(256),         --the order by
      Moptions2 varchar(20),     --any extra prompt options
      Mcheck char(2),
      M_cname char(37),
      Mpg_head,Mcol_head,Mopt_stmt char(78),
      Mcol,Mrow,Msize,Mi,Mj,Mlen,Mx,Mz,My,Mtype,Mcenter,
         M_opn_win,M_close_win,Mmulti,Mcnt,Mk,Mh smallint,
      Mtabid int,
      A_tabs array[20] of record
         tabid int,
         tabname char(20)
      end record

   let Mtablename=Mtablename2
   let Mcolnames=Mcolnames2
   let Mwhere=Mwhere2
   let Morder=Morder2
   let Moptions=Moptions2
   let Mbeginning=false
   let Mmatchit=null

   if Morder matches "* desc*"
   then
      let Mdescending=true
      let Morder2=Morder2 clipped,","
      let Mh=length(Morder2)
      let M_asc_desc=false
      for Mk=6 to Mh
         if Morder2[Mk]="," and Morder2[Mk-5,Mk-1]<>" desc"
         then
            let M_asc_desc=true
            exit for
         end if
      end for
   else
      let Mdescending=false
   end if
   initialize A_browse to null
   initialize A_substr to null
   initialize A_info to null
   initialize A_tabs to null
   let Mz=length(Mcolnames)+1
   let Mnbr_cols=0
   let My=1
   let Mmax_len=0
   if Mtablename matches "*,*"
   then
      let Mmulti=length(Mtablename)
      let Mx=1
      for Mj=1 to Mmulti
         if Mtablename[Mj]=","
         then
            let A_tabs[My].tabname=Mtablename[Mx,Mj-1]
            select tabid into A_tabs[My].tabid from systables where
               tabname=A_tabs[My].tabname
            let My=My+1
            let Mx=Mj+1
         end if
      end for
      let A_tabs[My].tabname=Mtablename[Mx,Mj-1]
      select tabid into A_tabs[My].tabid from systables where
         tabname=A_tabs[My].tabname
      let Mmulti=true
   else
      let Mmulti=false
      select tabid into Mtabid from systables where tabname=Mtablename
   end if
   let My=1
   let Mj=1
   for Mx=1 to Mz
      if Mcolnames[Mx]="["
      then
         let A_substr[Mj].name=Mcolnames[My,Mx-1]
         let Mnbr_cols=Mnbr_cols+1
         while Mcolnames[Mx]<>","
            let Mx=Mx+1
         end while
         let Mx=Mx+2
         let A_substr[Mj].len=Mcolnames[Mx-1]
         let A_substr[Mj].type=1
         while Mcolnames[Mx]<>"]"
            let A_substr[Mj].len=A_substr[Mj].len clipped,Mcolnames[Mx]
            let Mx=Mx+1
         end while
         while Mcolnames[Mx]<>"," and Mcolnames[Mx]<>" "
            let Mx=Mx+1
         end while
         let Mmax_len=Mmax_len+A_substr[Mj].len
         let Mj=Mj+1
         let My=Mx+1
         continue for
      end if
      if (Mcolnames[Mx]="," or Mcolnames[Mx]=" ") and not Mmulti
      then
         let Mnbr_cols=Mnbr_cols+1
         let M_cname=Mcolnames[My,Mx-1]
         let A_substr[Mj].name=M_cname
         let Mlen=null
         select coltype,collength into Mtype,Mlen from syscolumns where colname=
            M_cname and tabid=Mtabid
         let Mlen=get_length(Mtype,Mlen)
         let A_substr[Mj].type=Mtype
         let A_substr[Mj].len=Mlen
         let Mmax_len=Mmax_len+A_substr[Mj].len
         let Mj=Mj+1
         let My=Mx+1
      end if
      if (Mcolnames[Mx]="," or Mcolnames[Mx]=" ") and Mmulti
      then
         let Mnbr_cols=Mnbr_cols+1
         let M_cname=Mcolnames[My,Mx-1]
         let A_substr[Mj].name=M_cname
         let Mlen=null
         let Mk=length(M_cname)
         for Mcnt=1 to Mk
            if M_cname[Mcnt]="."
            then
               for Mh=1 to 20
                  if M_cname[1,Mcnt-1]=A_tabs[Mh].tabname
                  then
                     exit for
                  end if
               end for
               let M_cname=M_cname[Mcnt+1,Mk]
               exit for
            end if
         end for
         select coltype,collength into Mtype,Mlen from syscolumns where colname=
            M_cname and tabid=A_tabs[Mh].tabid
         let Mlen=get_length(Mtype,Mlen)
         let A_substr[Mj].type=Mtype
         let A_substr[Mj].len=Mlen
         let Mmax_len=Mmax_len+A_substr[Mj].len
         let Mj=Mj+1
         let My=Mx+1
      end if
   end for
   let Mmax_len=Mmax_len+Mj-1
   if length(Mpg_head)>Mmax_len
   then
      let Mmax_len=length(Mpg_head)
   end if
   if length(Mcol_head)>Mmax_len
   then
      let Mmax_len=length(Mcol_head)
   end if
   if length(Mopt_stmt)>Mmax_len
   then
      let Mmax_len=length(Mopt_stmt)
   end if
   if Mmax_len>77
   then
      let Mmax_len=77
   end if
   if Mmax_len+Mcol>80
   then
      let Mmax_len=80-Mcol
   end if
   if Mpg_head is not null
   then
      let Msize=Msize+1
   end if
   if Mcol_head is not null
   then
      let Msize=Msize+1
   end if
   if Mopt_stmt is not null
   then
      let Msize=Msize+1
   end if
#some extra checks for size errors
   if Msize>22
   then
      let Msize=22
   end if
   if Mrow<2
   then
      let Mrow=2
   end if
   if Mcol<2
   then
      let Mcol=2
   end if
   if Mrow>23
   then
      let Mrow=23
      let Msize=1
   end if
   if Mrow+Msize>24
   then
      let Msize=Msize-(Mrow+Msize-22)
   end if
   let Mselect="select ",Mcolnames clipped," from ",Mtablename clipped
   if length(Mwhere)>0
   then
      let Mselect=Mselect clipped," where ",Mwhere
   end if
   if length(Morder)>0
   then
      let Mselect=Mselect clipped," order by ",Morder clipped
   end if
   let Mi=1
   let Mlen=0
   prepare Mstatement from Mselect
   declare C_browser cursor for Mstatement
   foreach C_browser into A_info[1],A_info[2],A_info[3],A_info[4],A_info[5],
      A_info[6],A_info[7],A_info[8],A_info[9],A_info[10],A_info[11],A_info[12],
      A_info[13],A_info[14],A_info[15],A_info[16],A_info[17],A_info[18],
      A_info[19],A_info[20]
      let A_browse[Mi]=" "
      let My=0
      for Mx=1 to Mnbr_cols
#check for columns selected longer than the array
          if My+A_substr[Mx].len>77
          then
             let Mz=77-My
             if Mz<1
             then
                exit for
             end if
             if Mx=1
             then
                let A_browse[Mi]=A_browse[Mi] clipped,A_info[1][1,Mz]
             else
                let A_browse[Mi]=A_browse[Mi][1,My]," ",A_info[Mx][1,Mz]
             end if
             exit for
          end if
          let Mz=A_substr[Mx].len
          if Mx=1
          then
             let A_browse[Mi]=A_browse[Mi] clipped,A_info[1][1,Mz]
             let My=My+Mz
          else
             let A_browse[Mi]=A_browse[Mi][1,My]," ",A_info[Mx][1,Mz]
             let My=My+Mz+1
          end if
      end for
      if length(A_browse[Mi])>Mlen
      then
         let Mlen=length(A_browse[Mi])
      end if
      let Mi=Mi+1
      if Mi>100
      then
         exit foreach
      end if
   end foreach
   let Mi=Mi-1
   if Mi=0
   then
      call beep()
      open window W_nothing at 12,15 with 2 rows,50 columns
         attribute(border,prompt line last)
      display " There are no records which matches your criteria." at 1,1
      prompt " Press any key to continue..." for char Mcheck
      close window W_nothing
      return 0," "
   end if
   let Mlen=Mmax_len+1
   if Mcol>(80-Mlen)
   then
      let Mcol=80-Mlen
   end if
   let Mj=Mi
   free C_browser
   free Mstatement
   let Msize=Msize+1 --needed because point_shoot will clear last line
   if Mlen<77
   then
      let Mlen=Mlen+2 --this is so data is easier read
   end if
   if M_opn_win
   then
      whenever error continue
      for Mcenter=1 to 10
         case Mcenter
            when 1
               open window W_brow_1 at Mrow,Mcol with Msize rows, Mlen columns
                  attribute(border)
            when 2
               open window W_brow_2 at Mrow,Mcol with Msize rows, Mlen columns
                  attribute(border)
            when 3
               open window W_brow_3 at Mrow,Mcol with Msize rows, Mlen columns
                  attribute(border)
            when 4
               open window W_brow_4 at Mrow,Mcol with Msize rows, Mlen columns
                  attribute(border)
            when 5
               open window W_brow_5 at Mrow,Mcol with Msize rows, Mlen columns
                  attribute(border)
            when 6
               open window W_brow_6 at Mrow,Mcol with Msize rows, Mlen columns
                  attribute(border)
            when 7
               open window W_brow_7 at Mrow,Mcol with Msize rows, Mlen columns
                  attribute(border)
            when 8
               open window W_brow_8 at Mrow,Mcol with Msize rows, Mlen columns
                  attribute(border)
            when 9
               open window W_brow_9 at Mrow,Mcol with Msize rows, Mlen columns
                  attribute(border)
            when 10
               open window W_brow_10 at Mrow,Mcol with Msize rows, Mlen columns
                  attribute(border)
         end case
         if status=0
         then
            exit for
         end if
      end for
      whenever any error stop
      if Mpg_head is not null
      then
         let Mrow=Mrow+1
         let Mcenter=(Mlen/2)-(length(Mpg_head)/2)
         display Mpg_head at 1,Mcenter
      end if
      if Mcol_head is not null
      then
         let Mrow=Mrow+1
         display Mcol_head at 2,2
      end if
      if Mopt_stmt is not null
      then
         let Mcenter=(Mlen/2)-(length(Mopt_stmt)/2)
         display Mopt_stmt at Msize,Mcenter
         let Msize=Msize-1
      end if
      if Mpg_head is not null
      then
         let Msize=Msize-1
      end if
      if Mcol_head is not null
      then
         let Msize=Msize-1
      end if
      if Mpg_head is not null or Mcol_head is not null or Mopt_stmt is not null
      then
#this second window is so the headings won't be cleared
         whenever error continue
         for Mcenter=1 to 10
            case Mcenter
               when 1
                  open window W_brow2_1 at Mrow,Mcol with Msize rows,
                     Mlen columns
               when 2
                  open window W_brow2_2 at Mrow,Mcol with Msize rows,
                     Mlen columns
               when 3
                  open window W_brow2_3 at Mrow,Mcol with Msize rows,
                     Mlen columns
               when 4
                  open window W_brow2_4 at Mrow,Mcol with Msize rows,
                     Mlen columns
               when 5
                  open window W_brow2_5 at Mrow,Mcol with Msize rows,
                     Mlen columns
               when 6
                  open window W_brow2_6 at Mrow,Mcol with Msize rows,
                     Mlen columns
               when 7
                  open window W_brow2_7 at Mrow,Mcol with Msize rows,
                     Mlen columns
               when 8
                  open window W_brow2_8 at Mrow,Mcol with Msize rows,
                     Mlen columns
               when 9
                  open window W_brow2_9 at Mrow,Mcol with Msize rows,
                     Mlen columns
               when 10
                  open window W_brow2_10 at Mrow,Mcol with Msize rows,
                     Mlen columns
            end case
            if status=0
            then
               exit for
            end if
         end for
         whenever any error stop
      end if
   end if
   let Msize=Msize-1
   if not M_opn_win and not M_close_win
   then
      let Mstart_row=Mrow-1
   else
      let Mstart_row=0
   end if
   if length(Mcheck)>0
   then
      call get_arr_pos(Mj,Mcheck,Msize,true) returning Mi,Mj,Mx
   else
      let Mi=1
   end if
   call point_shoot(Msize,Mi,Mj) returning Mi
   if M_close_win
   then
      whenever error continue
      for Mcenter=10 to 1 step -1
         case Mcenter
            when 1
               close window W_brow2_1
               close window W_brow_1
            when 2
               close window W_brow2_2
               close window W_brow_2
            when 3
               close window W_brow2_3
               close window W_brow_3
            when 4
               close window W_brow2_4
               close window W_brow_4
            when 5
               close window W_brow2_5
               close window W_brow_5
            when 6
               close window W_brow2_6
               close window W_brow_6
            when 7
               close window W_brow2_7
               close window W_brow_7
            when 8
               close window W_brow2_8
               close window W_brow_8
            when 9
               close window W_brow2_9
               close window W_brow_9
            when 10
               close window W_brow2_10
               close window W_brow_10
         end case
         if status=0
         then
            exit for
         end if
      end for
      whenever any error stop
   end if
   if not M_opn_win and not M_close_win
   then
      for Mz=Mstart_row+1 to Mstart_row+Msize+1
         display "" at Mz,1
      end for
   end if
   if Mi=0
   then
      return 0," "
   else
      let Mj=Mi
      while Mj>100
         let Mj=Mj-100
      end while
      return Mi,A_browse[Mj]
   end if
end function

{##############################################################################
#  Function     : point_shoot
#  Programmers  : Joseph Cullipher
#  Date         : 08/23/95
#  Description  : This function performs the main loop for all associated
#               : point and shoot functions.
#
#  Received Parameters: Mscrnsize (the number of screen array elements)
#                     : Mposition (the array element number you are at)
#                     : Mcount (the total number of array elements)
#
#  Returned Parameters: Mposition (the array element number you are at)
#
###############################################################################}

function point_shoot(Mscrnsize,Mposition,Mcount)
   define 
      Mposition,Mscrnsize,Msline,Mi,Mcount,Mx smallint,
      Mkey_pressed int,
      Mans char(1),
      Mlook char(2)

   let int_flag=false
   let Msline=1+Mstart_row
   options
      prompt line last,
      accept key return

   call show_page(Mposition,Mscrnsize,Mcount,true) returning Mposition,Mcount
   while (Mkey_pressed<>fgl_keyval("accept") and
      Mkey_pressed<>fgl_keyval("interrupt")) or Mkey_pressed is null
      prompt "" for char Mans
         on key (down)
            call line_down(Mposition,Mcount,Mscrnsize,Msline)
               returning Mposition,Msline,Mcount
         on key (up)
            call line_up(Mposition,Mcount,Mscrnsize,Msline)
               returning Mposition,Msline,Mcount
         on key (nextpage,control-f)
            call page_down(Mposition,Mcount,Mscrnsize,Msline)
               returning Mposition,Msline,Mcount
         on key (prevpage,control-b)
            call page_up(Mposition,Mcount,Mscrnsize,Msline)
               returning Mposition,Msline,Mcount
         on key (accept)
            if length(Moptions)=0 or Moptions is null
            then
               exit while
            end if
         on key (escape,interrupt)
            let int_flag=true
            exit while
      end prompt
      let Mkey_pressed=fgl_keyval(upshift(Mans))
      case
         when length(Moptions)>0
            for Mi=1 to length(Moptions)
               if Mkey_pressed=ord(Moptions[Mi,Mi])
               then
                  let Mposition=Mposition+(Mi*100)
                  exit while
               end if
            end for
         when ((Mkey_pressed>=65 and Mkey_pressed<=90) or
              (Mkey_pressed>=48 and Mkey_pressed<=57)) and A_substr[1].type=0
            let Mlook=ascii Mkey_pressed
            call get_arr_pos(Mcount,Mlook,Mscrnsize,false)
               returning Mposition,Mcount,Mx
            if Mx=50
            then
               exit while
            end if
            let Msline=Mx
      end case
   end while
   options
      accept key f24
   if int_flag
   then
      let int_flag=false
      return 0
   end if
   return Mposition
end function

{##############################################################################
#  Function     : line_down
#  Programmers  : Joseph Cullipher
#  Date         : 08/23/95
#  Description  : This function performs the down movement of the highlight
#               : on a point and shoot
#
#  Received Parameters: Mpos (the array element number you are at)
#                     : Mcnt (the total number of array elements)
#                     : Msize (the number of screen array elements displayed)
#                     : Mline (the line of the screen array you are on)
#
#  Returned Parameters: Mpos (the array element number you are at)
#                     : Mline (the line of the screen array you are on)
#                     : Mcnt (the new array count if reload_array is called)
#
###############################################################################}

function line_down(Mpos,Mcnt,Msize,Mline)
   define
      Mpos,Msize,Mline,Mcnt smallint,
      Mdisplay varchar(78)

   let int_flag=false
   if Mpos+1>Mcnt
   then
      if Mcnt>=100
      then
         let Mcnt=reload_array("down",Mpos)
         let Mpos=1
         call show_page(Mpos,Msize,Mcnt,true) returning Mpos,Mcnt
         return 1,1+Mstart_row,Mcnt
      else
         call beep()
         return Mpos,Mline,Mcnt
      end if
   end if
   let Mdisplay=A_browse[Mpos][1,Mmax_len]
   display Mdisplay at Mline,2 attribute(normal)
   let Mpos=Mpos+1
   let Mline=Mline+1
   if Mline>Msize+Mstart_row
   then
      call show_page(Mpos-(Msize-1),Msize,Mcnt,false) returning Msize,Mcnt
      let Mline=Mline-1
   end if
   let Mdisplay=A_browse[Mpos][1,Mmax_len]
   display Mdisplay at Mline,2 attribute(reverse)
   return Mpos,Mline,Mcnt
end function

{##############################################################################
#  Function     : line_up
#  Programmers  : Joseph Cullipher
#  Date         : 08/23/95
#  Description  : This function performs the upward movement of the highlight
#               : on a point and shoot
#
#  Received Parameters: Mpos (the array element number you are at)
#                     : Mcnt (the total number of array elements)
#                     : Msize (the number of screen array elements displayed)
#                     : Mline (the line of the screen array you are on)
#
#  Returned Parameters: Mpos (the array element number you are at)
#                     : Mline (the line of the screen array you are on)
#                     : Mcnt (the new array count if reload_array is called)
#
###############################################################################}

function line_up(Mpos,Mcnt,Msize,Mline)
   define
      Mpos,Msize,Mline,Mcnt smallint,
      Mdisplay varchar(78)

   let int_flag=false
   if Mpos-1 <1
   then
      if not Mbeginning
      then
         let Mdisplay=A_browse[1]
         let Mcnt=reload_array("up",Mpos)
         if Mdisplay=A_browse[1]
         then
            let Mpos=1
         else
            let Mpos=Mcnt-Msize+1
            if Mpos<1
            then
               let Mpos=1
            end if
         end if
         call show_page(Mpos,Msize,Mcnt,true) returning Mpos,Mcnt
      else
         let Mpos=1
         call beep()
      end if
      return Mpos,1+Mstart_row,Mcnt
   end if
   let Mdisplay=A_browse[Mpos][1,Mmax_len]
   display Mdisplay at Mline,2 attribute(normal)
   let Mpos=Mpos-1
   let Mline=Mline-1
   if Mline-Mstart_row<1
   then
      call show_page(Mpos,Msize,Mcnt,false) returning Msize,Mcnt
      let Mline=Mline+1
   end if
   let Mdisplay=A_browse[Mpos][1,Mmax_len]
   display Mdisplay at Mline,2 attribute(reverse)
   return Mpos,Mline,Mcnt
end function

{##############################################################################
#  Function     : page_up
#  Programmers  : Joseph Cullipher
#  Date         : 08/23/95
#  Description  : This function performs the upward paging of a point and shoot
#
#  Received Parameters: Mpos (the array element number you are at)
#                     : Mcnt (the total number of array elements)
#                     : Msize (the number of screen array elements displayed)
#                     : Mline (the line of the screen array you are on)
#
#  Returned Parameters: Mpos (the array element number you are at)
#                     : Mline (the line of the screen array you are on)
#                     : Mcnt (the newarray count if reload_array is called)
#
###############################################################################}

function page_up(Mpos,Mcnt,Msize,Mline)
   define
      Mpos,Msize,Mline,Mcnt,Mi smallint,
      Mdisplay varchar(78)

   let int_flag=false
   if Mpos-Msize <0
   then
      if not Mbeginning
      then
         let Mdisplay=A_browse[Mpos]
         let Mcnt=reload_array("up",Mpos)
         for Mi=1 to Mcnt-1
            if Mdisplay=A_browse[Mi]
            then
               exit for
            end if
         end for
         let Mpos=Mi-Msize+1
         if Mpos<1
         then
            let Mpos=1
         end if
      else
         if Mpos-1<=0
         then
            call beep()
            return Mpos,Mline,Mcnt
         else
            let Mpos=1
         end if
      end if
   else
      let Mpos=Mpos-Msize+1
   end if
   call show_page(Mpos,Msize,Mcnt,true) returning Mpos,Mcnt
   return Mpos,1+Mstart_row,Mcnt
end function

{##############################################################################
#  Function     : page_down
#  Programmers  : Joseph Cullipher
#  Date         : 08/23/95
#  Description  : This function performs the upward paging of a point and shoot
#
#  Received Parameters: Mpos (the array element number you are at)
#                     : Mcnt (the total number of array elements)
#                     : Msize (the number of screen array elements displayed)
#                     : Mline (the line of the screen array you are on)
#
#  Returned Parameters: Mpos (the array element number you are at)
#                     : Mline (the line of the screen array you are on)
#                     : Mcnt (the new array count if reload_array is called)
#
###############################################################################}

function page_down(Mpos,Mcnt,Msize,Mline)
   define
      Mpos,Msize,Mline,Mcnt smallint

   let int_flag=false
   if Mpos+Msize-1 >Mcnt
   then
      if Mcnt>=100
      then
         let Mcnt=reload_array("down",Mpos)
         let Mpos=1
      else
         call beep()
         return Mpos,Mline,Mcnt
      end if
   else
      let Mpos=Mpos+Msize-1
   end if
   call show_page(Mpos,Msize,Mcnt,true) returning Mpos,Mcnt
   return Mpos,1+Mstart_row,Mcnt
end function

{##############################################################################
#  Function     : get_arr_pos
#  Programmers  : Joseph Cullipher
#  Date         : 06/06/97
#  Description  : This function performs the starting position in an array if
#               : not already accomplished.
#
#  Received Parameters: Mtotal (the total number of array elements)
#                     : Mmatch (the letters or numbers to match)
#                     : Msize (the size of the screen)
#                     : Monce (true/false if find first match and return)
#
#  Returned Parameters: Mreturn (the starting position in the array)
#                     : Mtotal (the array count if reload_array is called)
#
###############################################################################}

function get_arr_pos(Mtotal,Mmatch,Msize,Monce)
   define
      Mexit,Mi,Mreturn,Mtotal,Mend,Msize,Monce smallint,
      Mfirst char(1),
      Mkey int,
      Mmatch,Mcheck varchar(70) 

   let Mreturn=1
   let Mexit=false
   let Mmatch=Mmatch clipped
   let Mend=length(Mmatch)
   let Mcheck=" "
   for Mi=1 to Mend
      if A_browse[1][Mi]>="a"
      then
         let Mcheck=Mcheck clipped,downshift(Mmatch[Mi])
      else
         let Mcheck=Mcheck clipped,upshift(Mmatch[Mi])
      end if
   end for
   let Mmatch=Mcheck
   let Mkey=fgl_keyval(Mmatch)
   while (Mkey<>fgl_keyval("accept") and Mkey<>fgl_keyval("interrupt"))
      or Mkey is not null or (Mkey>=65 and Mkey<=90) or (Mkey>=48 and Mkey<=57)
      or Mkey=32
      for Mi=1 to Mtotal
         if not Mdescending
         then
            if A_browse[Mi][1,Mend]>Mmatch and Mi=1
            then
               let Mmatchit=" and ",A_substr[1].name clipped,"<='",Mmatch,"'"
               let Mtotal=reload_array("up",1)
               let Mreturn=Mtotal
               let Mi=Mtotal
               exit for
            end if
            if A_browse[Mi][1,Mend]>=Mmatch
            then
               let Mreturn=Mi
               exit for
            end if
         else
            let Mcheck="*",A_substr[1].name clipped," desc*"
            #if not M_asc_desc or Morder not matches Mcheck
            if M_asc_desc and Morder matches Mcheck
            then
               if A_browse[Mi][1,Mend]<Mmatch and Mi=1
               then
                  let Mmatchit=" and ",A_substr[1].name clipped,">='",Mmatch,"'"
                  let Mtotal=reload_array("up",1)
                  let Mreturn=Mtotal
                  let Mi=Mtotal
                  exit for
               end if
               if A_browse[Mi][1,Mend]<=Mmatch
               then
                  let Mreturn=Mi
                  exit for
               end if
            else
               if A_browse[Mi][1,Mend]>Mmatch and Mi=1
               then
                  let Mmatchit=" and ",A_substr[1].name clipped,">='",Mmatch,"'"
                  let Mtotal=reload_array("up",1)
                  let Mreturn=Mtotal
                  let Mi=Mtotal
                  exit for
               end if
               if A_browse[Mi][1,Mend]>=Mmatch
               then
                  let Mreturn=Mi
                  exit for
               end if
            end if
         end if
      end for
      if Mi>Mtotal
      then
         if not Mdescending
         then
            let Mmatchit=" and ",A_substr[1].name clipped,">='",Mmatch,"'"
         else
            if not M_asc_desc
            then
               let Mmatchit=" and ",A_substr[1].name clipped,"<='",Mmatch,"'"
            else
               let Mcheck="*",A_substr[1].name clipped," desc*"
               if Morder matches Mcheck
               then
                  let Mmatchit=" and ",A_substr[1].name clipped,">='",Mmatch,"'"
               else
                  let Mmatchit=" and ",A_substr[1].name clipped,"<='",Mmatch,"'"
               end if
            end if
         end if
         let Mtotal=reload_array("down",100)
         let Mi=Mtotal
         continue while
      end if
      if Monce or Mend=A_substr[1].len
      then
         exit while
      end if
      if A_browse[Mreturn][1,Mend]>Mmatch
      then
         let Mreturn=Mreturn-1
         call beep()
         let Mexit=1
         exit while
      end if
      call show_page(Mi,Msize,Mtotal,true) returning Mreturn,Mtotal
      if A_browse[Mreturn][1,Mend]<Mmatch
      then
         let Mreturn=Mreturn
         call beep()
         let Mexit=1
         exit while
      end if
      prompt " ",Mmatch for char Mfirst
         on key (down)
            call line_down(Mi,Mtotal,Msize,1)
               returning Mreturn,Mexit,Mtotal
            exit while
         on key (up)
            call line_up(Mi,Mtotal,Msize,1)
               returning Mreturn,Mexit,Mtotal
            exit while
         on key (nextpage,control-f)
            call page_down(Mi,Mtotal,Msize,1)
               returning Mreturn,Mexit,Mtotal
            exit while
         on key (prevpage,control-b)
            call page_up(Mi,Mtotal,Msize,1)
               returning Mreturn,Mexit,Mtotal
            exit while
         on key (accept)
            if length(Moptions)=0 or Moptions is null
            then
               let Mexit=50
               exit while
            end if
         on key (escape,interrupt)
            let int_flag=true
            let Mexit=50
            exit while
      end prompt
      if Mfirst is null
      then
         let Mkey=32
      else
         if A_browse[Mreturn][Mend+1]>="a"
         then
            let Mfirst=downshift(Mfirst)
         else
            let Mfirst=upshift(Mfirst)
         end if
         let Mkey=fgl_keyval(Mfirst)
      end if
      let Mmatch=Mmatch,Mfirst
      let Mend=length(Mmatch)
   end while
   return Mreturn,Mtotal,Mexit
end function

{##############################################################################
#  Function     : show_page
#  Programmers  : Joseph Cullipher
#  Date         : 08/23/95
#  Description  : This function performs the redisplay of a screen array after
#               : the page_up or page_down function is called. Also called if
#               : the function reload_array is called.
#
#  Received Parameters: Mpos (the array element number you are at)
#                     : Msize (the number of screen array elements displayed)
#                     : Mcnt (the total number of array elements)
#                     : Mclear (clear window variable)
#
#  Returned Parameters: Mpos (the current array element number..only changes
#                     : if reload_array is called)
#                     : Mcnt (the array count if reload_array is called)
#
###############################################################################}

function show_page(Mpos,Msize,Mcnt,Mclear)
   define
      Mpos,Msize,Mi,Mj,Mclear,Mk,Mcnt smallint,
      Mdisplay varchar(78)

   let int_flag=false
   if Mclear
   then
      whenever error continue
      for Mk=10 to 1 step -1
         case Mk
            when 1
               clear window W_brow2_1
               if status<>0
               then
                  clear window W_brow_1
               end if
            when 2
               clear window W_brow2_2
               if status<>0
               then
                  clear window W_brow_2
               end if
            when 3
               clear window W_brow2_3
               if status<>0
               then
                  clear window W_brow_3
               end if
            when 4
               clear window W_brow2_4
               if status<>0
               then
                  clear window W_brow_4
               end if
            when 5
               clear window W_brow2_5
               if status<>0
               then
                  clear window W_brow_5
               end if
            when 6
               clear window W_brow2_6
               if status<>0
               then
                  clear window W_brow_6
               end if
            when 7
               clear window W_brow2_7
               if status<>0
               then
                  clear window W_brow_7
               end if
            when 8
               clear window W_brow2_8
               if status<>0
               then
                  clear window W_brow_8
               end if
            when 9
               clear window W_brow2_9
               if status<>0
               then
                  clear window W_brow_9
               end if
            when 10
               clear window W_brow2_10
               if status<>0
               then
                  clear window W_brow_10
               end if
         end case
         if status=0
         then
            exit for
         end if
         if Mk=1
         then
            let Mdisplay=" "
            for Mk=2 to Mmax_len
               let Mdisplay=Mdisplay," "
            end for
            for Mk=1+Mstart_row to Msize+Mstart_row
               display Mdisplay at Mk,2
            end for
         end if
      end for
      whenever any error stop
   end if
   if Mpos=0
   then
      let Mpos=1
   end if
   let Mi=Mpos
   for Mj=1+Mstart_row to Msize+Mstart_row
      let Mdisplay=A_browse[Mi][1,Mmax_len]
      display Mdisplay at Mj,2 attribute(normal)
      let Mi=Mi+1
      if Mi>Mcnt and Mj<Msize and Mcnt>=100
      then
         let Mcnt=reload_array("down",Mi-Mj)
         let Mi=1
         let Mj=0
         let Mpos=1
      else
         if Mi>Mcnt
         then
            exit for
         end if
      end if
   end for
   if Mclear
   then
      let Mdisplay=A_browse[Mpos][1,Mmax_len]
      let Mj=1+Mstart_row
      display Mdisplay at Mj,2 attribute(reverse)
   end if
   return Mpos,Mcnt
end function

{##############################################################################
#  Function     : reload_array
#  Programmers  : Joseph Cullipher
#  Date         : 06/03/97
#  Description  : This function performs the reloading of an array after you
#               : have reached the beginning or end and want to continue
#               : browsing in that direction.
#
#  Received Parameters: Mdirection (up or down)
#                     : Mpos (position of array to do select)
#
#  Returned Parameters: Mi (the number of elements in the array the got loaded)
#
###############################################################################}

function reload_array(Mdirection,Mpos)
   define
      Mi,Mpos,Mx,My,Mz smallint,
      Mtmp_order char(256),
      Msearch varchar(43),
      Mdirection,Mchkdir char(4)

   let int_flag=false
   let Msearch=" "
   for Mi=2 to (Mmax_len/2)-5
      let Msearch=Msearch," "
   end for
   let Msearch=Msearch,"Searching"
   options message line last
   message Msearch attribute(blink)
   options message line 2
   if length(Mwhere)=0
   then
      return Mpos
   end if
   let Mdirection=upshift(Mdirection)
   call change_ops(Mdirection,Mpos)
   let Mselect="select ",Mcolnames clipped," from ",Mtablename clipped,
      " where ",Mwhere clipped
   if Mmatchit is not null
   then
      let Mselect=Mselect clipped,Mmatchit
      let Mmatchit=null
   end if
   if length(Morder)>0 and not M_asc_desc
   then
      let Mtmp_order=Morder clipped,","
      case
         when Mdescending and Mdirection="UP  "
            let Mchkdir="DOWN"
         when not Mdescending and Mdirection="UP  "
            let Mchkdir="UP  "
         when Mdescending and Mdirection="DOWN"
            let Mchkdir="DOWN"
         when not Mdescending and Mdirection="DOWN"
            let Mchkdir="UP  "
      end case
      let Mx=length(Mtmp_order)
      let Morder=Mtmp_order[1]
      if Mdirection=Mchkdir  --adds desc
      then
         for Mi=2 to Mx
            if Mtmp_order[Mi]=","
            then
               if Mtmp_order[Mi-5,Mi-1]<>" desc"
               then
                  let Morder=Morder clipped," desc"
               end if
            end if
            if Mtmp_order[Mi-1]=" "
            then
               let Morder=Morder clipped," ",Mtmp_order[Mi]
            else
               let Morder=Morder clipped,Mtmp_order[Mi]
            end if
         end for
      else  --removes desc
         for Mi=2 to Mx
            if Mtmp_order[Mi,Mi+4]=" desc"
            then
               let Mi=Mi+5
            end if
            let Morder=Morder clipped,Mtmp_order[Mi]
         end for
      end if
   end if
   if length(Morder)>0 and M_asc_desc
   then
      let Mtmp_order=Morder clipped,","
      if Mdirection="UP"
      then
         let Mx=length(Mtmp_order)
         let Morder=Mtmp_order[1]
         for Mi=2 to Mx
            if Mtmp_order[Mi,Mi+4]=" desc"
            then
               let Mi=Mi+5
            else
               if Mtmp_order[Mi]=","
               then
                  let Morder=Morder clipped," desc"
               end if
            end if
            let Morder=Morder clipped,Mtmp_order[Mi]
         end for
      else
         let Morder=Morder clipped,","
      end if
   end if
   let Mx=length(Morder)-1
   let Morder=Morder[1,Mx]
   let Mselect=Mselect clipped," order by ",Morder clipped
   let Mx=length(Mtmp_order)-1
   let Morder=Mtmp_order[1,Mx]
   initialize A_info to null
   initialize A_browse to null
   prepare Mreload from Mselect
   if Mdirection="UP  "
   then
      let Mi=100
   else
      let Mi=1
   end if
   declare C_reload cursor for Mreload
   foreach C_reload into A_info[1],A_info[2],A_info[3],A_info[4],A_info[5],
      A_info[6],A_info[7],A_info[8],A_info[9],A_info[10],A_info[11],A_info[12],
      A_info[13],A_info[14],A_info[15],A_info[16],A_info[17],A_info[18],
      A_info[19],A_info[20]
      let A_browse[Mi]=" "
      let My=0
      for Mx=1 to Mnbr_cols
#check for columns selected longer than the array
          if My+A_substr[Mx].len>77
          then
             let Mz=77-My
             if Mz<1
             then
                exit for
             end if
             if Mx=1
             then
                let A_browse[Mi]=A_browse[Mi] clipped,A_info[1][1,Mz]
             else
                let A_browse[Mi]=A_browse[Mi][1,My]," ",A_info[Mx][1,Mz]
             end if
             exit for
          end if
          let Mz=A_substr[Mx].len
          if Mx=1
          then
             let A_browse[Mi]=A_browse[Mi] clipped,A_info[1][1,Mz]
             let My=My+Mz
          else
             let A_browse[Mi]=A_browse[Mi][1,My]," ",A_info[Mx][1,Mz]
             let My=My+Mz+1
          end if
      end for
      if Mdirection="DOWN"
      then
         let Mi=Mi+1
         if Mi>100
         then
            exit foreach
         end if
      else
         let Mi=Mi-1
         if Mi=0
         then
            let Mi=Mi+1
            exit foreach
         end if
      end if
   end foreach
   if Mdirection="DOWN"
   then
      let Mi=Mi-1
   end if
   if Mdirection="UP  " and A_browse[1] is null
   then
      let Mi=reload_array("DOWN",Mi+1)
      let Mbeginning=true
   else
      if Mdirection="UP  "
      then
         let Mi=100
      end if
      let Mbeginning=false
   end if
   return Mi
end function

{##############################################################################
#  Function     : get_length
#  Programmers  : Joseph Cullipher
#  Date         : 01/02/97
#  Description  : This function performs the length conversion of columns
#
#  Received Parameters: Mcoltype (the column type reported by syscolumns)
#                     : Mcollenght (the length of the column reported by
#                       syscolumns)
#
#  Returned Parameters: Mlength (the computed length)
#
###############################################################################}

function get_length(Mcoltype,Mcollength)
   define
      Mcoltype,Mcollength,Mi,Mj smallint,
      Mdate_type,Mlength char(4)

   let Mcoltype=Mcoltype+1              -- coltype is offset by one
   let Mcoltype=Mcoltype mod 256        -- lose the NO NULLS determinator
   case Mcoltype
       when 1                           -- char
          let Mlength=Mcollength using "<<<<"
       when 2                           -- smallint
          let Mlength=5 using "<<<<"
       when 3                           -- int
          let Mlength=11 using "<<<<"
       when 4                           -- float
          let Mi=Mcollength/256
          let Mj=Mcollength mod 256
          if Mj>0
          then
             let Mj=Mj+1  --add 1 for the decimal point
          end if
          let Mlength=Mi+Mj using "<<<<"
       when 5                           -- smallfloat
          let Mi=Mcollength/256
          let Mj=Mcollength mod 256
          if Mj>0
          then
             let Mj=Mj+1  --add 1 for the decimal point
          end if
          let Mlength=Mi+Mj using "<<<<"
       when 6                           -- decimal
          let Mi=Mcollength/256
          let Mj=Mcollength mod 256
          if Mj>0
          then
             let Mj=Mj+1  --add 1 for the decimal point
          end if
          let Mlength=Mi+Mj using "<<<<"
       when 7                           -- serial
          let Mlength=11 using "<<<<"
       when 8                           -- date
          let Mdate_type=fgl_getenv("DBDATE")
          if Mdate_type[4]="4"
          then
             let Mlength=10 using "<<<<"
          else
             let Mlength=8 using "<<<<"
          end if
       when 9                           -- money
          let Mi=Mcollength/256
          let Mj=Mcollength mod 256
          if Mj>0
          then
             let Mj=Mj+1  --add 1 for the decimal point
          end if
          let Mlength=Mi+Mj using "<<<<"
       when 11                          -- datetime
          let Mi=Mcollength/256
          let Mi=Mi+(Mi/3)
          if Mi<10
          then
             let Mi=Mi-1
          end if
          let Mlength=Mi using "<<<<"
       when 14                          -- varchar
# Mi is min size
          let Mi=Mcollength/256
# Mj is max size
          let Mj=Mcollength mod 256
          let Mlength=Mj using "<<<<"
       when 15                          -- interval
          let Mi=(Mcollength/256)
          let Mi=Mi+(Mi/3)
          let Mlength=Mi using "<<<<"
   end case
   return Mlength
end function

{##############################################################################
#  Function     : beep.4gl 
#  Programmers  : Joseph Cullipher
#  Date         : 09/14/95
#  Description  : This function performs beeping of the bell. It was put in
#               : because the error command in some versions of 4GL cleared
#               : the last line and didn't restore it.
#
#  Received Parameters: NONE
#
#  Returned Parameters: NONE
#
###############################################################################}

function beep()
   define
      Mbell char(1)

   let int_flag=false
   let Mbell=ascii 7
   open window w_beep at 1,1 with 1 rows, 1 columns
   display Mbell at 1,1
   close window w_beep
end function

{##############################################################################
#  Function     : change_ops
#  Programmers  : Joseph Cullipher
#  Date         : 05/27/97
#  Description  : This function changes the where clause for reloading this
#               : modules browse array
#
#  Received Parameters: Mdirection (the direction that the user wants to go)
#                     : Mpos (the position currently at in the array)
#
#  Returned Parameters: NONE
#
###############################################################################}

function change_ops(Mdirection,Mpos)
   define
      Mdirection char(4),
      Mop char(1),
      M_tmp_where char(256),
      M_where_pipe,M_chkorder varchar(255),
      M_pipe,M_2pipes char(70),
      Mi,Mj,Mx,Mpos,Mz,Mk,My,Mw,Mquote,Mconcat,Ma smallint

   if Mdescending and not M_asc_desc
   then
      if Mdirection="DOWN"
      then
         let Mdirection="UP  "
      else
         let Mdirection="DOWN"
      end if
   end if
   let Mj=length(Mwhere)
   let M_tmp_where=Mwhere
   let Mx=1
   let Mw=1
   let Mwhere=M_tmp_where[1]
   for Mi=2 to Mj
      case
         when M_tmp_where[Mi]="|" and M_tmp_where[Mi+1]="|"
            let M_pipe="*||*"
            let Mconcat=1
            for Ma=Mi to Mj
               if M_tmp_where[Ma]=" "
               then
                  exit for
               end if
            end for
            let Ma=Ma-1
            while M_tmp_where[Mi,Ma] matches M_pipe
               let Mconcat=Mconcat+1
               let M_pipe=M_pipe clipped,"||*"
            end while
            let M_where_pipe="'"
            for Ma=1 to Mconcat
               let My=0
               for Mz=1 to 20
                  if A_substr[Mz].name is null
                  then
                     let Mz=21
                     exit for
                  end if
                  if A_substr[Mz].name=M_tmp_where[Mw,Mi-1]
                  then
                     exit for
                  else
                     let My=A_substr[Mz].len+My
                  end if
               end for
               if Mz<21
               then
                  if Ma>1
                  then
                     let Mwhere=Mwhere clipped,M_tmp_where[Mw,Mi-1]
                  end if
                  if Ma<>Mconcat
                  then
                     let Mwhere=Mwhere clipped,"||"
                     let Mi=Mi+2
                  end if
                  let Mk=A_substr[Mz].len+My+Mz-1
                  let M_where_pipe=M_where_pipe,A_browse[Mpos][My+Mz,Mk]
                  let Mw=Mi
                  while M_tmp_where[Mi] not matches "[|><= ]"
                     let Mi=Mi+1
                  end while
               end if
            end for
            case
               when M_tmp_where[Mi]=">" and Mdirection="UP  "
                  and M_tmp_where[Mi-1]<>"<"
                  let Mop="<"
               when M_tmp_where[Mi]="<" and Mdirection="UP  "
                  and M_tmp_where[Mi+1]<>">"
                  let Mop="<"
               when M_tmp_where[Mi]="<" and Mdirection="DOWN"
                  and M_tmp_where[Mi+1]<>">"
                  let Mop=">"
               when M_tmp_where[Mi]=">" and Mdirection="DOWN"
                  and M_tmp_where[Mi-1]<>"<"
                  let Mop=">"
            end case
            let Mwhere=Mwhere clipped,Mop
            if M_tmp_where[Mi+1]="="
            then
               let Mwhere=Mwhere clipped,"="
            end if
            let Mwhere=Mwhere clipped,M_where_pipe,"'"
            let Mquote=0
            while Mquote<>2 and Mi<>Mj
               if M_tmp_where[Mi]="'" or M_tmp_where='"'
               then
                  let Mquote=Mquote+1
               end if
               let Mi=Mi+1
            end while
            continue for
         when M_tmp_where[Mi]=">" and Mdirection="UP  "   --changes operand
            and M_tmp_where[Mi-1]<>"<"
            let Mop="<"
            if M_asc_desc
            then
               let M_chkorder="*",M_tmp_where[Mw,Mi-1]," desc*"
               if Morder matches M_chkorder
               then
                  let Mop=">"
               end if
            end if
         when M_tmp_where[Mi]="<" and Mdirection="UP  "   --changes values
            and M_tmp_where[Mi+1]<>">"
            let Mop="<"
            if M_asc_desc
            then
               let M_chkorder="*",M_tmp_where[Mw,Mi-1]," desc*"
               if Morder matches M_chkorder
               then
                  let Mop="<"
               end if
            end if
         when M_tmp_where[Mi]="<" and Mdirection="DOWN"   --changes operand
            and M_tmp_where[Mi+1]<>">"
            let Mop=">"
            if M_asc_desc
            then
               let M_chkorder="*",M_tmp_where[Mw,Mi-1]," desc*"
               if Morder matches M_chkorder
               then
                  let Mop="<"
               end if
            end if
         when M_tmp_where[Mi]=">" and Mdirection="DOWN"   --changes values
            and M_tmp_where[Mi-1]<>"<"
            let Mop=">"
            if M_asc_desc
            then
               let M_chkorder="*",M_tmp_where[Mw,Mi-1]," desc*"
               if Morder matches M_chkorder
               then
                  let Mop=">"
               end if
            end if
         otherwise
            if M_tmp_where[Mi-1]=" "
            then
               let Mwhere=Mwhere clipped," ",M_tmp_where[Mi]
               let Mw=Mi
            else
               let Mwhere=Mwhere clipped,M_tmp_where[Mi]
            end if
            let Mx=Mx+1
            continue for
      end case
      let My=0
      for Mz=1 to 20
         if A_substr[Mz].name is null
         then
            let Mz=21
            exit for
         end if
         if A_substr[Mz].name=M_tmp_where[Mw,Mi-1]
         then
            exit for
         else
            let My=A_substr[Mz].len+My
         end if
      end for
      let Mwhere=Mwhere clipped,Mop
      if M_tmp_where[Mi+1]="="
      then
         let Mwhere=Mwhere clipped,"="
         let Mi=Mi+2
      else
         let Mi=Mi+1
      end if
      if Mz<21
      then
         let Mk=A_substr[Mz].len+My+Mz-1
         let Mwhere=Mwhere clipped,"'",A_browse[Mpos][My+Mz,Mk],"' "
         let Mquote=0
         while Mquote<>2 and Mi<>Mj
            if M_tmp_where[Mi]="'" or M_tmp_where='"'
            then
               let Mquote=Mquote+1
            end if
            let Mi=Mi+1
         end while
      else
         let Mquote=0
         while Mquote<>2 and Mi<>Mj
            if M_tmp_where[Mi]="'" or M_tmp_where='"'
            then
               let Mquote=Mquote+1
            end if
            let Mwhere=Mwhere clipped,M_tmp_where[Mi]
            let Mi=Mi+1
         end while
      end if
      let Mw=Mi
   end for
end function
