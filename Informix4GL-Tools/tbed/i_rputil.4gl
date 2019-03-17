#database agropo
globals "i_globrp.4gl" 
globals
define
   scratch char(2048),
   scr_cnt integer
end globals
define ordarr array[256] of char(1)
define gf_cnt smallint

	function pos(str,substr)
################################################################################
#wry]a poziciqta na substr w str 					       #
################################################################################

	define str char(300),
	       substr char(300),
	       B      smallint,
	       i      smallint,
	       j      smallint
	  
	 for i=1 to length(str)-length(substr)+1
	  let B=true
	  for j=i to i+length(substr)-1
	   if not str[j]=substr[j-i+1] then 
	       let B=false
	       exit for
	   end if
	  end for
	  if B then return i end if
	 end for
	 return 0

	 end function --pos


	function relpos(str,substr,ps)
################################################################################
#wry]a otnositelnata poziciq na substr w str 				       #
################################################################################
	define str char(300),
	       substr char(300),
               ps     smallint, 
	       B      smallint,
	       i      smallint,
	       j      smallint
	  
	 if ps = 0 then return 0 end if
	 for i=ps to length(str)-length(substr)+1
	  let B=true
	  for j=i to i+length(substr)-1
	   if not str[j]=substr[j-i+1] then 
	       let B=false
	       exit for
	   end if
	  end for
	  if B then return i end if
	 end for
	 return 0

	 end function --relpos

	function del_str(str,substr)
################################################################################
#iztriwa niza substr ot niza str i wry]a rezultatniq niz 		       #
################################################################################

	 define str char(300),
		substr char(300),
		ps    smallint,
		i      smallint,
		ls     smallint,
		l      smallint
	let ps=pos(str,substr)
	if ps = 0 then return str end if
	let l=length(substr)
	let ls = length(str)
	for i=ps to ls-l
	 let str[i]=str[i+l]
	end for
        for i = ls-l+1 to ls
	let str[i]=""
        end for
	return str

	end function


	function del_num(str,pos,num)
################################################################################
#iztriwa ot niza num znaka, zapo~wajki ot poziciq pos i wry]a rezultatniq niz  #
################################################################################

	define str char(300),
	       pos smallint,
	       num smallint,
	       i   smallint,
	       l   smallint

	let l=length(str)
        if l-num+1 < 0 then return end if
	for i=pos to l-num
	 let str[i]=str[i+num]
	end for
       for i =l-num+1 to l
        let str[i] =""
      end for
	return str

	end function

        function insert(str,s,pos)
################################################################################
#wmykwa w niza str niza s, zapo~wajki ot poziciq pos i wry]a rezultatniq niz   #
################################################################################

         define str char(300),
                s char(300),
                pos smallint,
                i   smallint,
                j   smallint
        let j = length(s)
          if not pos > length(str) then
        for i = length(str) to pos step -1
          let str[i+j] = str[i]  
        end for
          end if
        for i = pos to pos+j-1
          let str[i] = s[i-pos+1]
        end for
        return str
        end function 
       

       function replace(str,s1,s2)
################################################################################
#w niza str zamestwa poqwata na niza s1 s niza s2 i wry]a rezultatniq niz      #
################################################################################

        define str char(300),
               s1  char(300),
               s2  char(300),
               i smallint,
               j smallint

         let i=pos(str,s1)
         if i=0 then return str end if
         let str = del_str(str,s1)
         let str = insert(str,s2,i)
         return str
        end function #function replace(str,s1,s2)

       function relrepl(str,s1,s2,ps)
################################################################################
#w niza str zamestwa poqwata na s1 sled poziciq ps s s2 i wry]a rezultatniq niz#
################################################################################

        define str char(300),
               s1  char(300),
               s2  char(300),
               ps smallint,
               i smallint,
               j smallint

         let i=relpos(str,s1,ps)
         if i=0 then return str end if
         let str = del_str(str,s1)
         let str = insert(str,s2,i)
         return str
        end function #function relrepl(str,s1,s2,ps)

function dauer(bz,ez)
################################################################################
#wry]a razlikata mevdu dwata momenta bz i ez kato cqlo ~islo		       #
################################################################################

 define bz  datetime minute to second,
        ez  datetime minute to second,
        i    char(10),
        j    integer ,
        k    integer,
        t1   integer,
        t0   integer

  let i = bz 
#premahwa ":" ot wremeto-niz
  for j =1 to length(i)
   if i[j] = ":" then
      for k=j to length(i)-1
        let i[k]=i[k+1]
      end for
      let k = length(i)
      let i[k] = ""
   end if 
  end for
  let t0=i
  let i = ez 
#premahwa ":" ot wremeto-niz
  for j =1 to length(i)
   if i[j] = ":" then
      for k=j to length(i)-1
        let i[k]=i[k+1]
      end for
      let k = length(i)
      let i[k] = ""
   end if 
  end for
  let t1=i
  if t1<t0 then let t1 = t1+10000 end if
  let j = t1/100
  let k = t0/100 
  if j > k then let t1 = t1 - (j-k)*40 end if
  let t1 = t1 - t0
  return t1

  end function -- dauer

#######################################
FUNCTION message_window(x,y)
#######################################
#izwevda syob]eniqta ot globalniq masiw ga_dsplymsg

--* Purpose: Displays a window containing user-defined text.
--*            The global array ga_dsplymsg contains this text.
--* Argument(s): x - x coordinate (column) of window's position
--*              y - y coordinate (row) of window's position
--* Return Value(s): NONE
---------------------------------------
  DEFINE numrows	SMALLINT,
	 x,y		SMALLINT,

  	 rownum,i	SMALLINT,
	 answer		CHAR(1),
	 array_sz	SMALLINT  -- size of the ga_dsplymsg array


--* The array_sz variable contains the size of the global message
--*   array, ga_dsplymsg. If the size of this array needs to be
--*   changed in the future, the developer only needs to change
--*   the value of array_sz to update the message_window() function 
------------------------
  LET array_sz = 5
  LET numrows = 4		-- numrows value:
				--        1 (for the window header)
				--        1 (for the window border)
				--        1 (for the empty line before
				--            the first line of message)
				--        1 (for the empty line after
				--            the last line of message)
--* Count the number of non-null (non-blank) lines currently
--*   stored in ga_dsplymsg
------------------------
  FOR i = 1 TO array_sz
    IF ga_dsplymsg[i] IS NOT NULL THEN
      LET numrows = numrows + 1
    END IF
  END FOR

--* Open the message window at the coordinates passed in as function
--*   arguments.
------------------------
  OPEN WINDOW w_msg AT x, y
    WITH numrows ROWS, 52 COLUMNS
    ATTRIBUTE (BORDER, PROMPT LINE LAST)

  #DISPLAY " Programno syob]enie " AT 1, 15
  DISPLAY " Program message " AT 1, 15
   ATTRIBUTE (REVERSE, BLUE)

  LET rownum = 3		-- * start text display at third line

--* Display non-null lines of ga_dsplymsg in the message window.
  FOR i = 1 TO array_sz
    IF ga_dsplymsg[i] IS NOT NULL THEN
      DISPLAY ga_dsplymsg[i] CLIPPED AT rownum, 2
      LET rownum = rownum + 1
    END IF
  END FOR

#  PROMPT " Natisnete RETURN za prodylvawane na rabotata " FOR CHAR answer
  PROMPT " Press Enter to continue " FOR CHAR answer
   on key(accept)
  CLOSE WINDOW w_msg
  CALL init_msgs()
  RETURN
  END PROMPT

  CLOSE WINDOW w_msg
  CALL init_msgs()

--* Clear out ga_dsplymsg array so it is ready for the next user call

END FUNCTION  -- message_window --

########################################
FUNCTION init_msgs()
########################################
#iz~istwa globalniq masiw ga_dsplymsg

--* Purpose: Clears out the global message array ga_dsplymsg.
--*    It is called in the message_window() and prompt_window() 
--*    functions after each of these functions display the contents 
--*    of the ga_dsplymsg array.
--* Argument(s): NONE
--* Return Value(s): NONE
---------------------------------------
  DEFINE	i	SMALLINT

  FOR i = 1 TO 5
    LET ga_dsplymsg[i] = NULL
  END FOR

END FUNCTION  -- init_msgs --


#######################################
FUNCTION prompt_window(question, x,y)
#######################################
#izwevda syob]eniqta ot globalniq masiw ga_dsplymsg i
#zadawa wyprosa question
#wry]a otgowora kato boolean stojnost (da - true, ne - false)
--* Purpose: Displays a window containing user-defined text
--*            and a user-defined prompt which can be answered
--*            Yes or No.
--* Argument(s): question - text of prompt for user
--*              x - x coordinate (column) of window's position
--*              y - y coordinate (row) of window's position
--* Return Value(s): NONE
---------------------------------------
  DEFINE question	CHAR(48),
	 x,y		SMALLINT,

	 numrows	SMALLINT,
  	 rownum,i	SMALLINT,
	 answer		CHAR(1),
	 yes_ans	SMALLINT,
	 invalid_resp	SMALLINT,
	 ques_lngth	SMALLINT,
	 unopen		SMALLINT,
	 array_sz	SMALLINT,
	 local_stat	SMALLINT,
          F10pr         SMALLINT

--* The array_sz variable contains the size of the global message
--*   array, ga_dsplymsg. If the size of this array needs to be
--*   changed in the future, the developer only needs to change
--*   the value of array_sz to update the prompt_window() function 
------------------------
  LET array_sz = 5
  LET numrows = 4		-- numrows value:
				--        1 (for the window header)
				--        1 (for the window border)
				--        1 (for the empty line before
				--            the first line of message)
				--        1 (for the empty line after
				--            the last line of message)

--* Count the number of non-null (non-blank) lines currently
--*   stored in ga_dsplymsg
  FOR i = 1 TO array_sz
    IF ga_dsplymsg[i] IS NOT NULL THEN
      LET numrows = numrows + 1
    END IF
  END FOR

--* Repeat attempt to open window until it is successful
  LET unopen = TRUE
  WHILE unopen

let i = numrows
let numrows = numrows + 1
--* Set compiler flag so that runtime error checking is turned off
#WHENEVER ERROR CONTINUE

--* Open the prompt window at the coordinates passed in as function
--*   arguments. 
------------------------
    OPEN WINDOW w_prompt AT x, y
      WITH numrows  ROWS, 52 COLUMNS
      ATTRIBUTE (BORDER, PROMPT LINE LAST, FORM LINE i)

--* Set compiler flag so that runtime error checking is turned back on

OPEN FORM ff FROM "i_fpw" 
DISPLAY FORM ff

--* If OPEN WINDOW was not successful, find out why.
    LET local_stat = status
    IF (local_stat < 0) THEN

--* If status is -1138 or -1144, window coordinates don't fit
--*   on current screen. Change window coordinates to 3,3
------------------------
      IF (local_stat = -1138) OR (local_stat = -1144) THEN
	MESSAGE "prompt_window() Gre[ka: promqna na koordinatite na 3,3."
	SLEEP 2
	LET x = 3
	LET y = 3
      ELSE

--* If status is any other error, cannot recover

	MESSAGE "prompt_window() gre[ka: ", local_stat USING "-<<<<<<<<<<<"
	SLEEP 2
	EXIT PROGRAM 
      END IF
    ELSE
      LET unopen = FALSE
    END IF
  END WHILE

  #DISPLAY " Programno ukazanie " AT 1, 16
  DISPLAY " Program prompt " AT 1, 16
   ATTRIBUTE (REVERSE, BLUE)

--* Display non-null lines of ga_dsplymsg in the message window.
  LET rownum = 3		-- start text display at third line
  FOR i = 1 TO array_sz
    IF ga_dsplymsg[i] IS NOT NULL THEN
      DISPLAY ga_dsplymsg[i] CLIPPED AT rownum, 2
      LET rownum = rownum + 1
    END IF
  END FOR

--* Create prompt message using "question" argument and appending
------------------------
  LET yes_ans = FALSE
  LET ques_lngth = LENGTH(question)
  IF ques_lngth <= 41 THEN 	-- room enough to add "(n/j): " string
    LET question [ques_lngth + 2, ques_lngth + 7] = "(y/n):" 
  END IF

--* Repeat prompt until user answers either "Y", "y", "N", or "n".
--*   Set yes_ans to TRUE is user answers YES and to FALSE for NO.
------------------------
  LET invalid_resp = TRUE
  display question to sa_qr.* 

  WHILE invalid_resp 
    #PROMPT question CLIPPED, " " FOR CHAR answer
    let F10pr = false
    INPUT answer from sa_ar.*
      ON KEY(ESC, CONTROL-E)
       let F10pr = true
       exit input
    END INPUT
    if F10pr then
       CALL init_msgs()
       CLOSE WINDOW w_prompt
       CLOSE FORM ff
       RETURN false 
    end if
    IF answer MATCHES "[nNhHyYaAnNdD]" THEN
      LET invalid_resp = FALSE
      IF answer MATCHES "[yYaA]" THEN
	LET yes_ans = TRUE
      END IF
    END IF
  END WHILE

--* Clear out ga_dsplymsg array so it is ready for the next user call
  CALL init_msgs()
  CLOSE WINDOW w_prompt
  CLOSE FORM ff

--* Return user's response: TRUE = Yes, FALSE = No
  RETURN (yes_ans)

END FUNCTION  -- prompt_window --


####################################################################
FUNCTION clear_lines(numlines,mrow)
####################################################################
DEFINE numlines              SMALLINT,
       mrow                  SMALLINT,

       i                     SMALLINT

FOR i = 1 TO numlines
 DISPLAY 
    "                                                                  "
 at mrow,1
 LET mrow = mrow + 1
END FOR

END FUNCTION --clear_lines-- 

  function msg(str)

  define str char(86)
  message str
  sleep 5
  message""

  end function


      function unspace(str)
################################################################################
#premahwa izli[nite interwali ot niza str (koito sa powe~e ot dwa)	       #
#i wry]a rezultatniq niz						       #
################################################################################
       define str char(200),
              B   smallint,
              i   smallint,
              j   smallint
       for i=1 to length(str) 
        if str[i] = " " then let B=true
                        else let B=false 
        end if
        if B then
         let j=1
         while str[i+j] = " "
          let j=j+1
         end while
        let j=j-1
        let str = resh(str,i+1,j,"d")
        end if
        end for
        return str clipped
       end function

       function resh(str,pos,l,flag)
################################################################################
#pri flag = i (insert) oswobovdawa l na broj simwola w stringa str, kato       #
# otmestwa simwolite sled pos wdqsno na l pozicii			       #
#pri flag = d (delete) iztriwa l simwola zapo~wajki ot poziciq pos, kato       #
#otmestwa simwolite nadqsno ot pos na mqstoto na oswobodenite pozicii          #
################################################################################

        define str char(400),
               pos smallint,
               l smallint,
               flag char(1),
               i smallint
            if flag = "i" then
       for i=length(str) to pos step -1
        let str[i+l] = str[i]
       end for
            end if
            if flag = "d" then
        for i=pos to length(str)-l
         let str[i] = str[i+l]
        end for
        for i=length(str)-l+1 to length(str)
         let str[i] = ""
        end for
           end if
       return str
       end function 

function poppage(fl,tp,p)
################################################################################
#izobrazqwa proporcionalno nomera na stranica tp ot  p stranici   	       #
# wyw forma s dylvina fl						       #
################################################################################

 define tp INTEGER,
         p INTEGER,
         fl smallint,
         str char(80),
         i SMALLINT,
         j SMALLINT

let i =16
if tp < 10 then let i = i+1
   else if tp <100 then let i=i+2
      else if tp <1000 then let i=i+3
         else if tp<10000 then let i=i+4
           else if tp <100000 then let i=i+5
             else let i=i+7
end if
end if
end if
end if
end if
if p < 10 then let i = i+1
   else if p <100 then let i=i+2
      else if p <1000 then let i=i+3
         else if p<10000 then let i=i+4
           else if p <100000 then let i=i+5
             else let i=i+7
end if
end if
end if
end if
end if
let j=(fl-i) / 2 
let str ="screen:",p USING "<<<<<<"  ," (of ",tp USING "<<<<<<"," scr)" 
let i = length(str)
if len <> i then
   let len = i
   display
"                                                                    "
at 1,1 attribute(black)
end if
display str clipped at 1,j 

end function



function num_to_text(num)
################################################################################
#wry]a ~isloto num kato tekst (prim 11 - edinadeset)			       #
################################################################################

  define
         num  char(20), 
         txtstr  char(200), ipstr char(11), fpstr char(6),
         txtstr1 char(100),
         hstr  char(3), numstr char(60),
         i,l,j,l1 smallint

   if num is NULL then return "","" end if
   let txtstr = NULL
   let numstr = NULL
   let hstr = NULL
   let txtstr1 = NULL
   let ipstr = NULL
   let fpstr = NULL
   let i = pos(num,".")
   if i = 0 then
       let ipstr = num clipped
       let fpstr = NULL
            else
   if i=1 then let ipstr = NULL
          else let ipstr = num[1,i-1]
   end if
   let fpstr = num[i+1,20]
   if (length(fpstr) = 1) and (fpstr[1] <> 0) then
      let fpstr[2] = "0"
   end if
   end if
   IF ipstr is not NULL then
   let l = length(ipstr)
   let i = l mod 3
   if i = 0 then let i = 3 end if
   for j=1 to i
    let hstr[j]=ipstr[j]
   end for
    if l > 9 then    
       let numstr =  hun_to_word(hstr)
       CASE numstr
        when " EDNO"
         let txtstr = " EDIN MILIARD"
        when " DWE"
         let txtstr = " DWA MILIARDA"
        otherwise
         call edno_end(numstr,"m") returning numstr     
         call dwe_end(numstr,"m") returning numstr     
         let txtstr = " ",numstr clipped, " MILIARDA"
       END CASE 
    for i=j to j+2
     let hstr[i-j+1]= ipstr[i]
    end for
    let j = j+3
    end if
    let l1 = 0
    if l > 6 then    
       let numstr =  hun_to_word(hstr)
       CASE numstr
        when " NULA"
         exit case
        when " EDNO"
       let l1 = length(txtstr)
         let txtstr = txtstr clipped," EDIN MILION"
        when " DWE"
       let l1 = length(txtstr)
         let txtstr = txtstr clipped, " DWA MILIONA"
        otherwise
         call edno_end(numstr,"m") returning numstr     
         call dwe_end(numstr,"m") returning numstr     
       let l1 = length(txtstr)
         let txtstr = txtstr clipped, numstr clipped, " MILIONA"
       END CASE 
    for i=j to j+2
     let hstr[i-j+1]= ipstr[i]
    end for
    let j = j+3
    end if
    if l > 3 then    
       let numstr =  hun_to_word(hstr)
       CASE numstr
        when " NULA"
         exit case 
        when " EDNO"
       let l1 = length(txtstr)
         let txtstr = txtstr clipped," HILQDA"
        otherwise
         call edno_end(numstr,"w") returning numstr     
       let l1 = length(txtstr)
         let txtstr = txtstr clipped,numstr clipped, " HILQDI"
       END CASE 
    for i=j to j+2
     let hstr[i-j+1]= ipstr[i]
    end for
    let j = j+3
    end if
       let numstr =  hun_to_word(hstr)
       CASE numstr
        when " NULA"
         exit case 
        otherwise
         call edno_end(numstr,"m") returning numstr     
         call dwe_end(numstr,"m") returning numstr     
       let l1 = length(txtstr)
         let txtstr = txtstr clipped, numstr clipped
       END CASE 
    let l = length(txtstr)
    if l >= 3 then
    if l1 > 0 then
       let txtstr = txtstr[1,l1]," I",txtstr[l1+1,l] 
       let l = length(txtstr)
    end if
    end if  #if l >= 3  then
   END IF #IF ipstr is not NULL then

    if fpstr is not NULL then
       let numstr =  hun_to_word(fpstr)
       CASE numstr
        when " NULA"
         exit case 
        otherwise
         call edno_end(numstr,"w") returning numstr     
         call dwe_end(numstr,"w") returning numstr     
         let txtstr1 = numstr clipped
       END CASE 
    let l = length(txtstr1)
    end if

    return txtstr, txtstr1

  END FUNCTION #num_to_text 


function hun_to_word(num)
################################################################################
#wry]a stoticite na num kato ~islo - izpolzwa se ot num_to_text		       #
################################################################################

   define num CHAR(3),
          c char(1), hstr,hhstr char(10), 
          res  char(100),
          l smallint 

  if (num = "0") or (num = "000") then return " NULA" end if
  let l = length(num) 
  CASE l 
   when 1
    let num[3] = num[1]
    let num[1] = ""
   when 2
    let num[3] = num[2]
    let num[2] = num[1]
    let num[1] = ""
  END CASE
  let res = NULL
  if num[1] <> " " then
     let hstr = dig_to_word(num[1])
     CASE hstr
       when ""
           return ""
       when "NULA"
        exit case
       when "EDNO"
          let res = " STO "
       when "DWE"
          let res = " ",hstr clipped,"STA"
       when "TRI" 
          let res = " ",hstr clipped,"STA"
       otherwise
          let res = " ",hstr clipped,"STOTIN"
    END CASE
  end if
  if (num[2] <> " ") and (num[2] <> "0") then
     if (res is not NULL) and ((num[3] = "0") or (num[2] = "1")) then
         let res = res clipped," I " 
     end if
     let hstr = dig_to_word(num[2])
     CASE hstr
       when ""
        return ""
       when "NULA"
        exit case
       when "EDNO"
         let hhstr = dig_to_word(num[3])
         CASE hhstr
           when ""
             return ""
           when "NULA"
             let res = res clipped," DESET "
             return res
           when "EDNO"
             let res = res clipped," EDINADESET "
             return res
           when "DWE"
             let res = res clipped, " DWANADESET " 
             return res
           otherwise 
             let res = res clipped, " ",hhstr clipped,"NADESET "
             return res
         END CASE
       when "DWE"
          let res = res clipped, " DWADESET " 
       otherwise
          let res = res clipped, " ",hstr clipped, "DESET "
      END CASE
   end if
   if (num[3] <> " ") and (num[3] <> "0") then
       if res is not NULL then let res = res clipped, " I " end if
     let hstr = dig_to_word(num[3])
       let res = res clipped," ", hstr clipped
   end if
   return res
 
  end function  #hun_to_word



function  dig_to_word(num)
################################################################################
#wry]a otdelnite cifri kato ~islo - izpolzwa se ot num_to_text 		       #
################################################################################

   define num CHAR(1)
 
   CASE num
     when "0"
         return "NULA" 
     when "1"
        return "EDNO"
    when "2"
        return "DWE"
    when "3"
        return "TRI"
    when "4"
        return "—ETIRI"
    when "5"
        return "PET"
    when "6"
        return "[EST"
    when "7"
        return "SEDEM"
    when "8"
        return "OSEM"
    when "9"
        return "DEWET"
    otherwise 
        return ""
    END CASE

  end function

  function edno_end(str,fl)
################################################################################
#izpolzwa se ot num_to_text						       #
################################################################################
   define str char(200), fl char(1)
   define l smallint
    let l = length(str)
  if l > 3 then
    if (str[l-3] = "E") and (str[l-2] = "D") and 
         (str[l-1] = "N") and (str[l] = "O") then 
            if fl="m" then
                let str[l-1] = "I"
                let str[l] = "N"
                       else
                  if fl = "w" then
                     let str[l] = "A"
                  end if
            end if
    end if
    end if
    return str
   end function 

  function dwe_end(str,fl)
################################################################################
#izpolzwa se ot num_to_text						       #
################################################################################

   define str char(200), fl char(1)
   define l smallint
    let l = length(str)
    if l > 3 then
    if (str[l-2] = "D") and 
         (str[l-1] = "W") and (str[l] = "E") then 
            if fl = "m" then
                 let str[l] = "A"
            end if             
     end if
     end if
     return str
   end function 

   function init_val(n,val)
################################################################################
#wry]a stojnostta val n pyti - izpolzwa se za inicializaciq		       #
################################################################################

    define n SMALLINT,
           val char(10) 
      CASE n
       when 1
         RETURN val
       when 2
         RETURN val, val
       when 3
         RETURN val, val, val
       when 4
         RETURN val, val, val ,val
       when 5
         RETURN val, val, val, val, val
       when 6
         RETURN val, val, val, val, val, val
       when 7
         RETURN val, val, val, val, val, val, val
       when 8
         RETURN val, val, val, val, val, val, val, val
       when 9
         RETURN val, val, val, val, val, val, val, val, val
       when 10 
         RETURN val, val, val, val, val, val, val, val, val, val
       when 11 
         RETURN val, val, val, val, val, val, val, val, val, val, val
       when 12 
         RETURN val, val, val, val, val, val, val, val, val, val, val, val
       when 13 
         RETURN val, val, val, val, val, val, val, val, val, val, val, val, val
       when 14 
         RETURN val, val, val, val, val, val, val, val, val, val, val, val, val,
                val
       when 15 
         RETURN val, val, val, val, val, val, val, val, val, val, val, val, val,
                val, val
       when 16 
         RETURN val, val, val, val, val, val, val, val, val, val, val, val, val,
                val, val, val
       when 17 
         RETURN val, val, val, val, val, val, val, val, val, val, val, val, val,
                val, val, val, val
       when 18 
         RETURN val, val, val, val, val, val, val, val, val, val, val, val, val,
                val, val, val, val, val 
       when 19 
         RETURN val, val, val, val, val, val, val, val, val, val, val, val, val,
                val, val ,val ,val,  val ,val
       when 20 
         RETURN val, val, val, val, val, val, val, val, val, val, val, val, val,
                val, val ,val, val, val, val, val
      END CASE
   end function
       


#Funkciite po-dolu sa s globalni promenliwi 


	function gpos()
################################################################################
#zadawa poziciqta na gs1 w gstr	 					       #
################################################################################
	define 
	       B      smallint,
	       i      smallint,
	       j      smallint
	  
	 for i=1 to length(gstr)-length(gs1)+1
	  let B=true
	  for j=i to i+length(gs1)-1
	   if not gstr[j]=gs1[j-i+1] then 
	       let B=false
	       exit for
	   end if
	  end for
	  if B then return i end if
	 end for
	 return 0

	 end function --pos


	function grelpos(ps)
################################################################################
#zadawa relatiwnata poziciq na gs1 w gstr ot poziciq ps	 		       #
################################################################################
	define 
               ps     smallint, 
	       B      smallint,
	       i      smallint,
	       j      smallint
	  
	 if ps = 0 then return 0 end if
	 for i=ps to length(gstr)-length(gs1)+1
	  let B=true
	  for j=i to i+length(gs1)-1
	   if not gstr[j]=gs1[j-i+1] then 
	       let B=false
	       exit for
	   end if
	  end for
	  if B then return i end if
	 end for
	 return 0

	 end function --relpos

         function gcnt()
################################################################################
#namira broq na powtoreniqta na globalniq niz gs1 w  globalniq niz gstr        #
################################################################################
   	  define cnt, i smallint

	let cnt = 0
	let i = grelpos(1)
	while i > 0
	 let cnt = cnt + 1
  	 let i = grelpos(i+1)
	end while

	return cnt
	end function #function gcnt
	
	
         function grelcnt(l)
################################################################################
#namira broq na powtoreniqta na globalniq niz gs1 w  globalniq niz gstr[1,l]   #
################################################################################
          define l smallint
   	  define cnt, i smallint

	let cnt = 0
	let i = grelpos(1)
	while i > 0 and i<= l
	 let cnt = cnt + 1
  	 let i = grelpos(i+1)
	end while

	return cnt
	end function #function gcnt
		




	function gdel_str()
################################################################################
#iztriwa podniza gs1 ot niza gstr					       #
################################################################################
	 define 
		ps    smallint,
		i      smallint,
		ls     smallint,
		l      smallint
	let ps=gpos()
	if ps = 0 then return  end if
	let l=length(gs1)
	let ls = length(gstr)
	for i=ps to ls-l
	 let gstr[i]=gstr[i+l]
	end for
        for i = ls-l+1 to ls
	let gstr[i]=""
        end for

	end function


	function gdel_num(pos,num)
################################################################################
#w niza gstr ot poziciq pos iztriwa num na broj simwola			       #
################################################################################
	define 
	       pos smallint,
	       num smallint,
	       i   smallint,
	       l   smallint

	let l=length(gstr)
        if l-num+1 < 0 then return end if
	for i=pos to l-num
	 let gstr[i]=gstr[i+num]
	end for
       for i =l-num+1 to l
        let gstr[i] =""
      end for

	end function

        function ginsert(pos)
################################################################################
#w niza gstr wywevda podniza gs1 ot poziciq pos				       #
################################################################################
         define 
                pos smallint,
                i   smallint,
                j   smallint
        let j = length(gs1)
          if not pos > length(gstr) then
        for i = length(gstr) to pos step -1
          let gstr[i+j] = gstr[i]  
        end for
          end if
        for i = pos to pos+j-1
          let gstr[i] = gs1[i-pos+1]
        end for
        end function 
       

       function greplace()
################################################################################
#w niza gstr zamestwa niza gs1 s niza gs2 				       #
################################################################################
        define 
               i smallint,
               j smallint
         let i=pos(gstr,gs1)
         if i=0 then return  end if
         call gdel_str()
         let gs1 = gs2 clipped
         call ginsert(i)
        end function 

       function grelrepl(ps)
#w niza gstr zamestwa niza gs1 s niza gs2 zapo~wajki ot poziciq ps 

        define 
               ps smallint,
               i smallint,
               j smallint
         let i=grelpos(ps)
         if i=0 then return end if
         call gdel_str()
         let gs1 = gs2 clipped
         call ginsert(i)
        end function 


      function gunspace()
################################################################################
#iztriwa izli[nite interwali ot stringa gstr				       #
################################################################################
       define 
              B   smallint,
              i   smallint,
              j   smallint
       for i=1 to length(gstr) 
        if gstr[i] = " " then let B=true
                        else let B=false 
        end if
        if B then
         let j=1
         while gstr[i+j] = " "
          let j=j+1
         end while
        let j=j-1
        call gresh(i+1,j,"d")
        end if
        end for
       end function

       function gresh(pos,l,flag)
################################################################################
#pri flag = i (insert) oswobovdawa l na broj simwola w stringa gstr, kato      #
# otmestwa simwolite sled pos wdqsno na l pozicii			       #
#pri flag = d (delete) iztriwa l simwola zapo~wajki ot poziciq pos, kato       #
#otmestwa simwolite nadqsno ot pos na mqstoto na oswobodenite pozicii          #
################################################################################
        define 
               pos smallint,
               l smallint,
               flag char(1),
               i smallint
            if flag = "i" then
       for i=length(gstr) to pos step -1
        let gstr[i+l] = gstr[i]
       end for
            end if
            if flag = "d" then
        for i=pos to length(gstr)-l
         let gstr[i] = gstr[i+l]
        end for
        for i=length(gstr)-l+1 to length(gstr)
         let gstr[i] = ""
        end for
           end if
       end function 

function perc(a,b)
################################################################################
#wry]a procenta, kojto a predstawlqwa ot b			               #
################################################################################

define a,b smallint
define i smallint

if b>0 then
let i = (a/b)*100
end if
return i

end function #function perc(a,b)
{
function SNSerr(ssynsm, spodsm, spodel, spartida, sstatia)
################################################################################
#po zadadena smetka wry]a syob]enie za gre[ka, ako tq ne e wqrna 	       #
################################################################################

 define ssynsm LIKE SMPLAN.synsm,
        spodsm LIKE SMPLAN.podsm,
        spodel LIKE SMPLAN.podel,
  	spartida LIKE SMPLAN.partida,
	sstatia LIKE SMPLAN.statia
 define
   fktsmp integer,
   estr char(80)
 
let estr = ""
call SNSmka(ssynsm, spodsm, spodel, spartida, sstatia)
                     returning fktsmp
if fktsmp = 0 then
    let fktsmp = NULL
    let estr = "W BD ne sy]estwuwa takawa smetka!! Molq wywedete q otnowo!" 
end if
if fktsmp = -1 then
    let fktsmp = NULL
    let estr = 
"Wywedenata smetka e obob]eno niwo, po neq ne mogat da se prawqt s~. zapisi!"
end if
if fktsmp = -2 then
    let fktsmp = NULL
    let estr =  
"Wywedenata smetka e walutna, po neq ne mogat da se prawqt lewowi s~. zapisi!"
 end if

  return fktsmp, estr

end function # function SNSerr
}

function transf(srcstr)
################################################################################
#podgotwq string za ORDER BY klauza ot masiwa transtr i go wry]a	       #
################################################################################

  define srcstr char(100)
  define dstr char(200)
  define i,l,B smallint

let dstr = ""
let l = length(srcstr)
let i = 1
while i <= l
 let B = false
 CASE srcstr[i]
  when "1"
    if transtr[1] is not NULL then
       let dstr = dstr clipped,transtr[1] clipped
       let B = true
    end if
  when "2"
    if transtr[2] is not NULL then
       let dstr = dstr clipped,transtr[2] clipped
       let B = true
    end if
  when "3"
    if transtr[3] is not NULL then
       let dstr = dstr clipped,transtr[3] clipped
       let B = true
    end if
  when "4"       
    if transtr[4] is not NULL then
       let dstr = dstr clipped,transtr[4] clipped
       let B = true
    end if
  when "5"       
    if transtr[5] is not NULL then
       let dstr = dstr clipped,transtr[5] clipped
       let B = true
    end if
  when "6"       
    if transtr[6] is not NULL then
       let dstr = dstr clipped,transtr[6] clipped
       let B = true
    end if
  when "7"       
    if transtr[7] is not NULL then
       let dstr = dstr clipped,transtr[7] clipped
       let B = true
    end if
  when "8"       
    if transtr[8] is not NULL then
       let dstr = dstr clipped,transtr[8] clipped
       let B = true
    end if
 END CASE
 let i = i+1
 if B then 
  while (i<=l) and (srcstr[i] = " ") let i = i + 1 end while 
  if (srcstr[i] = "N") or (srcstr[i] = "n") or
     (srcstr[i] = "N") or (srcstr[i] = "n") or
     (srcstr[i] = "D") or (srcstr[i] = "d")
                     then let dstr = dstr clipped," DESC," 
                     else let dstr = dstr clipped,", "
 end if
 end if
end while
let i = length(dstr)
if (i>0) then if (dstr[i] = ",") then let dstr[i] = " " end if end if 
return dstr

end function --transf 

function init_trans()
################################################################################
#inicializira masiwa transtr						       #
################################################################################

 define i smallint

 for i = 1 to 8
  let transtr[i] = ""
 end for

 end function

function EQ(a1, a2)
################################################################################
#prowerqwa dali a1 i a2 sa rawni, kato gi srawnqwa i kogato nqkoe ot
#tqh e NULL 
################################################################################

define a1, a2 char(100)

if a1 is NULL and a2 is NULL then RETURN true end if
if (a1 is NULL and a2 is not NULL) or (a1 is not NULL and a2 is NULL) then
	RETURN false
end if
if a1 = a2 then RETURN true
	   else RETURN false
end if

end function #function EQ

function add_null(a1,a2)
################################################################################
#sybira ~islata a1 i a2 kato ako nqkoe ot tqh e NULL go s~ita za 0             #
################################################################################

define a1, a2 decimal(19,4)

if a1 is NULL and a2 is NULL then return 0 end if
if a1 is NULL then return a2 end if
if a2 is NULL then return a1 end if
return a1+a2

end function #function add_null


function add_null1(a1,a2)
################################################################################
#sybira a1 i a2 ako te sa ~isla 					       #
#kato ako nqkoe ot tqh e NULL go s~ita za 0              		       #
################################################################################

define a1, a2 char(30),
	a3 decimal(19,4)

if is_decimal(a1) and is_decimal(a2) then
	let a3 = a1 + a2
				  else
   if (is_decimal(a1) and a2 is NULL) or (is_decimal(a2) and a1 is NULL) then
	let a3 = add_null(a1,a2)
									 else
	let a3 = 0
   end if
end if

return a3

end function #function add_null1(a1,a2)
   


       function ggreplace()
################################################################################
#w niza gstr zamestwa wsi~ki poqwi na niza gs1 s niza gs2 		       #
################################################################################

        define sstr char(200), 
               i smallint,
               j smallint

	 let sstr = gs1 clipped
         let i=gpos()
	 while i<>0
         call gdel_str()
         let gs1 = gs2 clipped
         call ginsert(i) 
	 let gs1 = sstr clipped
	 let i = gpos()
	 end while
	 
        end function 



       function ggrepll(dfl)
################################################################################
#w niza gstr zamestwa wsi~ki poqwi na niza gs1 s niza gs2 bez da promenq       #
#dylvinata na gstr i s podrawnqwane otlqwo i otdqsno			       #
################################################################################
	define
	   dfl char(1)

        define 
               i smallint,
               j smallint, l1, l2 smallint

	 let l1 = length(gs1)
	 let l2 = length(gs2)

         let i=gpos()
	 while i<>0

	 if dfl = "L" then
	  if l1 >= l2 then 
	     for j=i to i+l2-1
		let gstr[j] = gs2[j-i+1]
	     end for
	     for j=i+l2 to i+l1
		let gstr[j] = " "
	     end for
			else #if l1 > = l2 then
	     for j=i to i+l1-1
		let gstr[j] = gs2[j-i+1]
	     end for
	     let j = i+l1
	     while j<=i+l2 and gstr[j] = " "
		let gstr[j] = gs2[j-i+1]
		let j = j+1
	     end while
	  end if #if l1 > = l2 then
	 end if#if dfl = "L" then

	 if dfl = "R" then
	  if l1 >= l2 then 
	     for j=i+l1-1 to i+l1-l2 step -1
		let gstr[j] = gs2[j-l1+l2-i+1]
	     end for
	     for j=i+l1-l2-1 to i step -1
		let gstr[j] = " "
	     end for
			else #if l1 > = l2 then
	     for j=i+l1-1 to i step -1
		let gstr[j] = gs2[j-l1+l2-i+1]
	     end for
	     let j = i-1
	     while j-l1+l2-i+1 >= 1 and gstr[j] = " "
		let gstr[j] = gs2[j-l1+l2-i+1]
		let j = j-1
	     end while
	  end if #if l1 >= l2 then 
	 end if#if dfl = "R" then
	     
	 let i = grelpos(i)
	 end while #while i<>0
	 
        end function #function ggrepll(dfl) 
       


function ggetrang(np)
################################################################################
#polu~awa w gstr niza; w gs1 poleto za koeto ]e se tyrsi obhwat (prim. 10..100)#
#wry]a obhwata								       #
################################################################################

define
 np smallint

define
 i,j,k,l smallint,
 brg, erg char(30)

let l = length(gstr)
if l = 0 then
  return "", ""
end if
initialize brg, erg to NULL
let i = grelpos(np)
if i = 0 then return "", "" end if
let j = i
while j<l and gstr[j] <> """"
  let j=j+1
end while
if j = l then
  return "", ""
end if
let j = j+1
let k = 1
while j<l and gstr[j] <> """"
  let brg[k] = gstr[j]
  let k = k+1 
  let j=j+1
end while
if j=l then
if gstr[j] <> """" then
 return "", ""
	           else
 return brg, brg
end if
end if
let j = j+1
while j<l and gstr[j] <> """"
  let j=j+1
end while
if j=l then
 let erg = brg clipped
 return erg, brg
end if
let j = j+1
let k = 1
while j<l and gstr[j] <> """"
  let erg[k] = gstr[j]
  let k = k+1 
  let j=j+1
end while
if j=l and gstr[j] <> """" then
 let erg = brg clipped
 return erg, brg
end if
return brg, erg

end function #function ggetrang



function ggetper()
################################################################################
#wry]a na~alnata i krajnata stojnost na obhwat ot wida "nnnn".."nnnn" ili      #
# "nnnn"								       #
################################################################################
define i,j,l smallint,
	bd, ed char(20)

if gs1 is not null then let j = grelpos(1)
		   else let j = 1
end if
let l = length(gstr)
let gs1 = """"
let i = grelpos(j)
if i = 0 then return "","" end if
let j = grelpos(i+1)
if j = 0 then return "", "" end if
let bd = gstr[i+1,j-1]
if j=l then return bd, bd end if
let i = grelpos(j+1)
if i = 0 then return bd, bd end if
let j = grelpos(i+1)
if j = 0 then return bd, bd end if
let ed = gstr[i+1,j-1]
return bd, ed

end function #function ggetper

REPORT rpt(str)
################################################################################
#kopira niza str wyw fajl izpolzwa se ot gfile za syzdawane na fajla gstr.sql  #
################################################################################ 
define str char(500)


FORMAT
 ON EVERY ROW
 print column 1, str clipped

END REPORT


function gfile0(fname)
################################################################################
#kopira sydyrvanieto na globalniq niz gstr na 				       #
# fajla <fname>.sql kato go klipwa na redowe				       #
#udobna e za prehwyrlqne w sql fajl na prepare niz i testwaneto mu s dbaccess  #
################################################################################

define fname char(80)
define str char(80)
define i, l, p smallint

let str = fname clipped,".sql"
START REPORT rpt to str 
let i = 1
let l = length(gstr)
while i < l
if i+60 > l then
    let str = gstr[i,l]
    let p = l
            else
    let p = 60
    while (gstr[i+p] <> " ") and (gstr[i+p] <> "=") and (gstr[i+p] <> "+") and 
          (gstr[i+p] <> "-") and (gstr[i+p] <> "*") and (gstr[i+p] <> "/") and
	  (gstr[i+p] <> ",")
          and (i+p < l) and (p<80)
        let p = p+1
    end while
    let str = gstr[i,i+p]
end if
output to report rpt(str)
let i = i+p+1
end while
FINISH REPORT rpt
end function

function gfile()

call gfile0("gstr")

end function


function sfile()

let gstr = scratch
call gfile0("scratch")

end function


function sfile1()
define
  ff char(30)

let scr_cnt = scr_cnt + 1
let gstr = scratch
let ff = "scratch",scr_cnt using "<<<<"
call gfile0(ff)

end function



function get_bold(str,n)
################################################################################
#wry]a niza str wyw bold [rift za pe~at					       #
# str - niz za udebelqwane, n - broj powtarqniq ( da ne e powe~e ot 4)         #
################################################################################

define
   str char(300), n smallint,
   rstr char(500)
define l, l1, i, i1, j smallint

if n > 4 then let n = 4 end if
let l = length(str)
let i = 1
while i <= l
#obrabotka na interwali  
 if str[i] = " " then
		  let i1 = i+1
		   while i1 <= l and str[i1] = " "
		    let i1 = i1 + 1
		   end while
		else
		  let i1 = i
  end if
 let rstr = rstr clipped,str[i,i1]
   for j = 1 to n
     let rstr = rstr clipped,"\",str[i1]
   end for
let i = i1 + 1
end while #while i <= l

let gstr = rstr clipped
return rstr

end function #function get_bold

function init_ord()
################################################################################
#inicializira masiwa ordarr s simwolite spored ASCII kod		       #
################################################################################
define i smallint

for i = 1 to 256
 let ordarr[i] = ASCII(i)
end for

end function

function ord(ch)
#wry]a ASCII koda na bukwata ch
define ch char
define i smallint

if ordarr[1] is NULL then call init_ord() end if
let i = 1
while i < 256 and ordarr[i] <> ch
 let i = i+1
end while
return i
end function

function gext_pat()
################################################################################
#preobrazuwa globalniq obrazec gs1 kato go prawi obrazec za 		       #
#malki i golemi bukwi							       #
#wry]a preobrazuwaniq obrazec gs2					       #
################################################################################
define i,k,l smallint, ch char(1)


let gs2 = ""
let l = length(gs1)
for i = 1 to l
 if gs1[i] >= 'A' and gs1[i] <= 'Z' then
	let k = ord(gs1[i]) + 32
	let ch = ASCII(k)
	let gs2 = gs2 clipped,"[",gs1[i],ch,"]"
	IF SASOC_fl = 3 then let gs2 = gs2 clipped,"*" END IF
        continue for
  end if
 if gs1[i] >= 'a' and gs1[i] <= 'z' then
	let k = ord(gs1[i]) - 32
	let ch = ASCII(k)
	let gs2 = gs2 clipped,"[",gs1[i],ch,"]"
	IF SASOC_fl = 3 then let gs2 = gs2 clipped,"*" END IF
        continue for
  end if
 if gs1[i] >= 'a' and gs1[i] <= 'q' then
	let k = ord(gs1[i]) - 32
	let ch = ASCII(k)
	let gs2 = gs2 clipped,"[",gs1[i],ch,"]"
	IF SASOC_fl = 3 then let gs2 = gs2 clipped,"*" END IF
        continue for
  end if
 if gs1[i] >= 'A' and gs1[i] <= 'Q' then
	let k = ord(gs1[i]) + 32
	let ch = ASCII(k)
	let gs2 = gs2 clipped,"[",gs1[i],ch,"]"
	IF SASOC_fl = 3 then let gs2 = gs2 clipped,"*" END IF
        continue for
  end if
  let gs2 = gs2 clipped, gs1[i]
end for

end function #function gext_pat
 
function gmatch_ext()
################################################################################
#raz[irqwa polu~eni ~rez construct nizowe kato pri sre]ane na		       #
#operaciqta matches raz[irqwa obrazeca i taka ~e da obhwa]a		       #
#malki i golqmi bukwi  							       #
#zawisi ot glob. prromenliwata SASOC_fl					       #
################################################################################

define
  i, j,b,e,l smallint
 

if SASOC_fl = 1 then return end if
let l = length(gstr)
let gs1 = "matches"
let j = grelpos(1)
let gs1 = ""
while j <> 0 
 let i = j
 while i <= l and gstr[i] <> """"
  let i = i+1
 end while 
 let i=i+1
 let b = i
 let j = 1
 while i <= l and gstr[i] <> """"
  let gs1[j] = gstr[i]
  let i = i+1
  let j = j+1
 end while
 call gext_pat()
 call gdel_num(b,i-b) 
 let gs1 = gs2
 call ginsert(b)
 let l = length(gstr)
 let gs1 = "matches"
 let j = grelpos(b)
 let gs1 = ""
end while #while j <> 0 

end function #function gmatch_ext
  
function round(s)
define s decimal(32,10)

define it, id integer

let it = s
let id  = 2*(s-it)
let s = it+id

return s

end function #function round 


function maxx(a,b)
define
a,b decimal(15,2)

if a > b then return a
	else return b
end if
end function

function minn(a,b)
define
a,b decimal(15,2)

if a < b then return a
	else return b
end if
end function

function is_decimal(tt)
#wry]a true ili false w zawisimost dali tt e ~islo
define
 tt char(60)
define
 i,b,l,ci smallint

let ci = 0
let l = length(tt)
for i = 1 to l 
 let b = is_digit(tt[i]) 
 if not b and ci = 0 and tt[i] = "." then 
		let b = true 
		let ci = ci + 1
 end if
 if not b then 
	exit for 
 end if
end for
return b

end function
function is_number(tt)
#wry]a true ili false w zawisimost dali tt e ~islo
define
 tt char(60)
define
 i,b,l smallint

let l = length(tt)
for i = 1 to l 
 let b = is_digit(tt[i]) 
 if not b then exit for end if
end for
return b

end function


function is_digit(c)
define c char(1)

case c

when " "
 return false
when "0"
 return true
when "1"
 return true
when "2"
 return true
when "3"
 return true
when "4"
 return true
when "5"
 return true
when "6"
 return true
when "7"
 return true
when "8"
 return true
when "9"
 return true

otherwise
 return false

end case

end function #function is_digit

function colltype(tabr)
#opredelq tipa na poleto colname w tablicata tabname
define tabr record tabname, colname char(40) end record, 
 colr record colname char(30), coltype smallint, collength smallint end record,
  itab, icol smallint,
  colss char(60), collen smallint


  let gs1 = "15"
  let itab = null
  select tabid into itab from SYSTABLES  where tabname = tabr.tabname
  if itab is null then return  end if
  let icol = null
  select colno into icol from SYSCOLUMNS where tabid = itab and 
					colname=tabr.colname 
  if icol is null then return  end if
 
  select colname, coltype, collength, colno  into colr.*
	from syscolumns
    	where tabid = itab and colno = icol


   call collcon(colr.*,1,1) 

end function #function colltype


FUNCTION collcon(cr, num, br)
define
 cr record colname char(30), coltype smallint, collength smallint end record,
 num, br SMALLINT

define clstr char(200), m,n smallint,
	cllen smallint

let clstr = cr.colname clipped
CASE cr.coltype
  when 0
   let clstr = clstr clipped," char(",cr.collength USING "<<<<<<",")"
   let cllen = cr.collength
  when 1
   let clstr = clstr clipped," smallint"
   let cllen = 7
  when 2
   let clstr = clstr clipped," integer"
   let cllen = 11
  when 3
 let m = cr.collength / 256
 let n = cr.collength - m*256
 if n > m then 
 let clstr = clstr clipped," float(",m USING "<<<<<<",")"
          else
 let clstr = clstr clipped," float(",m USING "<<<<<<",",",n USING "<<<<<<",")"
 end if
 let cllen = m
  when 4
   let clstr = clstr clipped," smallfloat"
   let cllen = 8 
  when 5
 let m = cr.collength / 256
 let n = cr.collength - m*256
 if n > m then 
 let clstr = clstr clipped," decimal(",m USING "<<<<<<",")"
          else
 let clstr = clstr clipped," decimal(",m USING "<<<<<<",",",n USING "<<<<<<",")"
 end if
 let cllen = m
  when 7
   let clstr = clstr clipped," date"
   let cllen = 10
  when 8
 let m = cr.collength / 256
 let n = cr.collength - m*256
 if n > m then 
 let clstr = clstr clipped," money(",m USING "<<<<<<",",)"
          else
 let clstr = clstr clipped," money(",m USING "<<<<<<",",",n USING "<<<<<<",")"
 end if
 let cllen = n
  when 10
   call dtimec(cr.collength) returning clstr
   let clstr = cr.colname clipped," ",clstr clipped
   let cllen = 16
  when 13
 let m = cr.collength / 256
 let n = cr.collength - m*256
 let clstr = clstr clipped," varchar(",n USING "<<<<<<",",",m USING "<<<<<<",")"
 let cllen = n
  when 256
   let clstr = clstr clipped," char(",cr.collength USING "<<<<<<",") NOT NULL"
   let cllen = cr.collength
  when 257
   let clstr = clstr clipped," smallint NOT NULL"
   let cllen = 7 
  when 258
   let clstr = clstr clipped," integer NOT NULL"
   let cllen = 11
  when 259
 let m = cr.collength / 256
 let n = cr.collength - m*256
 if n > m then 
 let clstr = clstr clipped," float(",m USING "<<<<<<",") NOT NULL"
          else
 let clstr = clstr clipped," float(",m USING "<<<<<<",n USING "<<<<<<",
            ") NOT NULL"
 end if
   let cllen = n 
                
  when 260
 let clstr = clstr clipped, " smallfloat NOT NULL"
   let cllen = 8 
  when 261
 let m = cr.collength / 256
 let n = cr.collength - m*256
 if n > m then 
 let clstr = clstr clipped," decimal(",m USING "<<<<<<",") NOT NULL"
          else      
 let clstr = clstr clipped," decimal(",m USING "<<<<<<",",",n USING "<<<<<<",
                ") NOT NULL"
 end if
   let cllen = n 

  when 262
   let clstr = clstr clipped," serial"
   let cllen = 11 
  when 263
   let clstr = clstr clipped," date NOT NULL"
   let cllen = 10 

  when 264
 let m = cr.collength / 256
 let n = cr.collength - m*256
 if n > m then
 let clstr = clstr clipped," money(",m USING "<<<<<<",") NOT NULL"
          else
 let clstr = clstr clipped," money(",m USING "<<<<<<",",",n USING "<<<<<<",
                ") NOT NULL"
 end if
   let cllen = n 

  when 269
 let m = cr.collength / 256
 let n = cr.collength - m*256
 let clstr = clstr clipped," varchar(",n USING "<<<<<<",",",m USING "<<<<<<",
                ") NOT NULL"
   let cllen = n 

  when 276 
   call dtimec(cr.collength) returning clstr
   let clstr = cr.colname clipped," ",clstr clipped," NOT NULL"
   let cllen = 15 

  otherwise
   let clstr = clstr clipped, " #nepoznat tip na danni - ",cr.coltype
   let cllen = 8 

END CASE

if num < br then let clstr = clstr clipped,"," end if

let gstr = clstr
let gs1 = cllen

END FUNCTION #collcon

function dtimec(len)
define
 len smallint
define m,n smallint, str, s1 char(100)


 case len
  when 1024
   let s1 = "year to year"
  when 1538
   let s1 = "year to month"
  when 2052
   let s1 = "year to day"
  when 2566
   let s1 = "year to hour"
  when 3080
   let s1 = "year to minute"
  when 3594
   let s1 = "year to second"
  when 3594
   let s1 = "year to second"
  when 3851
   let s1 = "year to fraction(1)"
  when 4108
   let s1 = "year to fraction(2)"
  when 4365
   let s1 = "year to fraction(3)"
  when 4622
   let s1 = "year to fraction(4)"
  when 4879
   let s1 = "year to fraction(5)"
  otherwise
   let s1 = ""
  end case
if s1 is NULL then
let m = len/480
if m = 0 then return "" end if
let n = len - m*480
if n = 459 then
  let s1 = " to fraction(1)"
           else
 let m = m-1
 if m = 0 then return "" end if
 let n=n+480
 case n
  when 546 
   let s1 = " to month"
   let m = m+5
  when 580
   let s1 = " to day"
   let m = m+4
  when 614
   let s1 = " to hour"
   let m = m+3
  when 648
   let s1 = " to minute"
   let m = m+2
  when 682
   let s1 = " to second"
   let m = m+1
  when 716
   let s1 = " to fraction(2)"
 end case
 if s1 is NULL then
 let m = m-1
 if m = 0 then return "" end if
 let n=n+480
 case n
  when 973
   let s1 = " to fraction(3)"
  when 1024
   let s1 = " to year"
  when 1230
   let s1 = " tp fraction(4)"
 end case
 end if #if s1 is NULL
 if s1 is NULL then
 let m = m-1
 if m = 0 then return "" end if
 let n=n+480
 case n
  when 1487
   let s1 = " to fraction(5)"
 end case
 end if #if s1 is NULL
 end if #if n = 459
  case m
   when 0
    let s1 = "fraction",s1 clipped
   when 1
    let s1 = "second",s1 clipped
   when 2
    let s1 = "minute", s1 clipped
   when 3
    let s1 = "hour", s1 clipped
  when 4
    let s1 = "day", s1 clipped
  when 5
    let s1 = "month", s1 clipped
 when 6
  let s1 = "year", s1 clipped
  otherwise 
  let s1 = ""
 end case
 if s1 is NULL then return "" end if
 end if #if s1 is NULL

if s1 is NULL then
    let str = "datetime #nepoznat tip danni"
              else
    let str = "datetime ",s1 clipped
end if

return str

end function #dtimec 
 


REPORT ds_rep(Btbl,db, tr, colstr)
define
 Btbl smallint,
 db char(14), 
 tr record tabname char(30), tabid SMALLINT end record,
 colstr char(200)

OUTPUT
PAGE LENGTH 66
LEFT MARGIN 0 
RIGHT MARGIN 0 
TOP MARGIN 1
BOTTOM MARGIN 3

FORMAT

FIRST PAGE HEADER
 if not Btbl then
 print column 1,"CREATE DATABASE ",db clipped,";"
 skip 1 line 
             else
 skip 2 lines
 end if


BEFORE GROUP of tr.tabname
 skip 1 line
 print column 1,"CREATE TABLE ",tr.tabname clipped
 print column 1,"("

ON EVERY ROW
 print column 1, colstr clipped

AFTER GROUP OF tr.tabname
 print ");"

END REPORT 

function MenuItemR ( i, text )
#izpolzwa se za syzdawane na men¾ta w zawisimost ot prawa za izpolzwaneto im 
  define
    i      smallint,
    text   char(56)

if i = 1 then let gitem = 0 end if
if gmlook = 1 or gmlook = 2 then
	let gitem = gitem + 1
	call MenuItem(gitem,text) 
			    else
if gprw[i] then 
	let gitem = gitem + 1
	call MenuItem(gitem,text) 
end if
end if #if gmlook = 1 or gmlook = 2 then

end function #function MenuSelectR


function Rmap(j,cnt)
#izobrazqwa ~isloto j  w zawisimost ot poso~enite prawa rpr
define j, cnt smallint, rpr char(100)
define i,k smallint

let gBnprw = false
if j = 0 then return j end if

IF gmlook = 1 THEN return j END IF

IF gmlook = 2 THEN
   if not gprw[j] then 
	let gBnprw = true
	let ga_dsplymsg[1] = "Wie ne pritevawate prawo za rabota"
	let ga_dsplymsg[2] = "s tazi to~ka ot men¾to!"
	let ga_dsplymsg[3] = "Molq obyrnete se kym sistemniq administrator!"
	call message_window(10,15)
   end if
   return j
END IF#IF gmlook = 2 THEN
			

IF gmlook = 3 THEN

let i = 0
let k = 0
while k <j and i<= cnt
 let i = i+1
 if gprw[i] then let k = k+1 end if
end while
if i > cnt then let i = cnt end if

let gBnprw = false
return i
END IF #IF gmlook = 3 THEN

end function #function Rmap


  function is_op(ind)
  #shows whether the operation in gstr contains operation

  define ind smallint
  define i smallint

  let i = 1
  while gstr[i] = " " and i < 200
	let i = i+1
  end while
  if i = 200 then return false end if
  if gstr[i] = "<" or gstr[i] = ">" or gstr[i] = "="
		then return true
  end if
  if gstr[i] = "m" and i < 190 then
	if gstr[i,i+6] = "matches" then return true end if
  end if
  if gstr[i] = "b" and i < 190 then
	if gstr[i,i+6] = "between" then return true end if
  end if
  return false

  end function #function is_op


  function trnsf_op()
#transfers a form construct into select construct
#gstr - a single construct, gs2 - the field to be constructed
define i,j,k,l smallint

   let gs1 = "|"
   let i = gpos()
   if i > 0 then
     let j = 1
     initialize gs3 to null
     let k = 1
    while i > 0  
	let gs4 = gstr clipped
	let gstr = gstr[k,i-1]
	call trnsf_op()
	let gs1 = gstr clipped
	let gstr = gs4
	if k = 1 then
	let gs3 = gs1 clipped 
		 else 
	let gs3 = gs3 clipped," or ",gs1 clipped #,gs2 clipped,"=""",gstr[k,i-1] clipped,""""
	end if
	let k = i+1
	let gs1 = "|"
	let i = grelpos(i+1)
     end while#while i > 0 
	let gs4 = gstr clipped
        let l = length(gstr)
	let gstr = gstr[k,l]
	call trnsf_op()
	let gs1 = gstr clipped
	let gstr = gs4
      let gs3 = gs3 clipped," or ",gs1 clipped
      let gstr = "(",gs3 clipped,")"
      return
   end if #if i > 0 then
  
   let gs1 = ">"
   let i = gpos()
   if i > 0 then 
 	let gstr = gs2 clipped,gstr clipped	
	return 
     end if


   let gs1 = "<"
   let i = gpos()
   if i > 0 then 
 	let gstr = gs2 clipped,gstr clipped	
	return
    end if

   let gs1 = "="
   let i = gpos()
   if i > 0 then 
 	let gstr = gs2 clipped,gstr clipped	
	return
   end if

   let gs1 = ".."
   let i = gpos()
   if i > 0 then 
	let j = 1
	while j < i and gstr[j] = " "
   	 let j = j+1
	end while
	initialize gs1 to null
	let k = 1
 	while j < i  
	 let gs1[k] = gstr[j]
	 let k = k +1
	 let j = j +1
	end while
	let j = i+2
	let l = length(gstr)
	while j < l and gstr[j] = " "
   	 let j = j+1
	end while
	initialize gs3 to null
	let k = 1
 	while j <= l  
	 let gs3[k] = gstr[j]
	 let k = k +1
	 let j = j +1
	end while
	let gstr=gs2 clipped," between """,gs1 clipped,""" and """,gs3 clipped,
		 """" 

	return
   end if #if i > 0 then 

   let gs1 = "*"
   let i = gpos()
   if i > 0 then
      if gstr[1] = """" then
      let gstr = gs2 clipped," matches ",gstr clipped
			else
      let gstr = gs2 clipped," matches """,gstr clipped,""""
      end if
      return
   end if



#   if is_number(gstr) then 
#	let gstr = gs2 clipped,"=",gstr clipped
#		      else
	if gstr[1] <> """" then
	let gstr = gs2 clipped,"=""",gstr clipped,""""
			   else
	let gstr = gs2 clipped,"=",gstr clipped
	end if
#    end if

end function #function trnsf_op
 
function gadd(n)
define n smallint
#pribawq kym wsqko ~islo w niza gstr ~isloto n

define l,l1, k,b,e,i,s smallint

if gstr is null then return end if
 let i = 1
while true
 let l= length(gstr)
 while i <= l and not is_digit(gstr[i]) 
  let i = i + 1
 end while
 if i>l then exit while end if
 let b = i
 while i <= l and is_digit(gstr[i]) 
  let i = i + 1
 end while
 let e = i-1
 let s = gstr[b,e]
 let s = s + n
 let gs1 = s
 let k = length(gs1) - (e-b+1) 
 if k < 0 then let k = 0 end if
 let l=length(gstr)
 if e+1 <= l then
 let gstr[b,l+k] = gs1 clipped, gstr[e+1,l] clipped 
	     else
 let gstr[b,l+k] = gs1 clipped
 end if
 let i = e+k+1
end while #while true

end function #function gadd 
 

function gnm_center(wdt)
define wdt smallint
define l,k,i smallint

let l = length(gstr)
if wdt < l then
 let gstr = gstr[1,wdt]   
 let l = wdt
end if
let k = (wdt - l) / 2
for i = l to 1 step -1
 let gstr[i+k] = gstr[i]
end for
for i = 1 to k
 let gstr[i] = " "
end for
end function #function gnm_center(wdt)

function gnm_spout(wdt)
#razrevda na niza gstr s interwali do dylvina wdt 
define wdt smallint
define l,k,i smallint

let l = length(gstr)
if l>=wdt then return end if
let i = 1
while gstr[i] <> " " and i <=l+1 
 let i = i+1
end while
while i>0 and i<=l 

let gstr[i,l+1] = " ",gstr[i,l] 
let l=l+1
while gstr[i] = " " and i <=l+1 
 let i = i+1
end while

if l = wdt then exit while end if

while gstr[i] <> " " and i <=l+1 
 let i = i+1
end while
if i>l then
 let i = 1
 while gstr[i] <> " " and i <=l+1 
  let i = i+1
 end while
end if

end while #while i>0 and l<wdt

end function #gnm_spout

function dt_convert(dd)
define
  dd date
define dd1 char(10) 

  let gs1 = "/"
  let gs2 = "."
  let gstr = dd
  call ggreplace()
  let dd1 = gstr
  return dd1

end function #dt_convert

function get_date(bmm,emm,snadp)
define  bmm, emm date,
	snadp char(100)
define
     frdat, todat date,
     F10pr, l, k smallint

let l = length(snadp)
let k = (78 -l) / 2
open window nadp at 4,k 
  with 1 rows, l columns 
  attribute(reverse,border) 
display snadp at 1,1
open window frg_win at 8,25
 with form "i_fopis"
 attribute(border)
let F10pr = false

INPUT frdat, todat from dbeg, dend attribute(reverse)
  after field dbeg
    if frdat is NULL then
      let frdat = bmm
      display frdat to dbeg
    end if
  after field dend
    if todat is NULL then
      let todat = emm
      display todat to dend
    end if
 
  on key(ESC, CONTROL-E)
   let F10pr = true
   exit input

end input


 close window frg_win 
 close window nadp

if F10pr then
	return "","",1 
end if

return frdat, todat, 0

end function #function get_date
   
function get_ipop(mname,kkod,nname,ttable)
define
   mname char(30),
   kkod  char(50),
   nname char(50),
   ttable char(30)
define 
 str char(300),
farr array[100] of record
 fld1, fld2 char(50)
		 end record,
 i, ms1 smallint

 
let str="select UNIQUE ",kkod clipped,", ",nname clipped," from ",ttable clipped,
	  " where"," ",gs1 clipped

 prepare ppstr from str
 declare ccr cursor with hold for ppstr
 let i = 1
 FOREACH ccr INTO farr[i].fld1, farr[i].fld2
  call MenuItemR(i,farr[i].fld2)
  let i = i + 1 
  if i > 100 then exit FOREACH end if
 END FOREACH
 let i = i - 1
 let gs2 = "MENž ",mname clipped,":"
 let ms1 = MenuSelect(8,10,gs2,i)
 
 if ms1 = 0 then 
   let gs2 = NULL 
   return "" 
 end if

 let gs2 = farr[ms1].fld2

 return farr[ms1].fld1

end function #function  get_ipop
 

FUNCTION rptview(tmpf,nstr)

################################################################################
# sluvi za razglevdane na gotowa sprawka na ekrana			       #
# parametri:								       #
#  tmpf - fajl, kojto se izobrazqwa; 					       #
#  nstr - niz - ime na sprawkata, koqto se poqwqwa kato ime na sprawkata       #
#funkcii: dawa wyzmovnost za:						       #
# dwivenie po sprawkata nazad i napred sys kllawi[ite - strelki nagore, nadolu,#
# PgUp, PgDn, F6, F7							       #
# dwivenie nalqwo i nadqsno po [iro~inata na sprawkata - strelkite nalqwo i    #
# nadqsno, Ctrl-P, Ctrl-N     						       #
#razpe~atwane na sprawkata - Ctrl-O					       #
#kopirane na sprawkata wyw fajl - Ctrl-W				       #
#markirane na ~ast ot sprawkata - Ctrl-T, Ctrl-F			       #
################################################################################

define
 nstr char(70), runstr char(300),
 Brpt, i, Bprt SMALLINT,
 tmpf char(100)


 let runstr = "i_rptmn.4ge ",tmpf clipped," """,nstr clipped,""""
 RUN runstr

end function #function rptview 

function ggetvi(leng,sline)
################################################################################
# za razglevdane na redowete gs1 na tablicata gs3 otgowarq]i na uslowite gstr  #
# pri podredba po poleto gs2						       #
# wyw vi - redaktora na par~eta s [iro~ina leng i pozicionirane na kursora     #
# wyrhu red s nomer sline (teku]iq zapis, kojto se razglevda w browsera);      #
# par~etata se kopirat na otdelni fajlowe i vi - redaktora se startira za      #
# wsi~kite par~eta taka ~e s komandite next(:n) i rewind (:rew)                #
# ot komandniq red move da se smenqt ~astite½ sy]o taka te mogat da bydat      #
# redaktirani i sled towa za pazaeni za sprawkata		   	       #
# wry]a grupowoto ime na fajlowete fnm - s fnm* se polu~awat wsi~ki fajlowe    #
################################################################################

define
  rnum, rsnum integer,
  leng, sline smallint

define
  tmpf, tmpf1, ufl, ufl1 char(30), 
  str char(1000), rstr char(320),
  flnum, maxl, i smallint


let tmpf = GetTempFile()
let tmpf1 = GetTempFile()
let flnum = 0
let str = 
"select max(length(",gs1 clipped,")) from ",gs3 clipped," where ",gstr clipped
prepare esanw from str
declare ccmax cursor for esanw
open ccmax
fetch ccmax into maxl
  
let str = 
" select ",gs2 clipped,",",gs1 clipped," from ",gs3 clipped,
" where ",gstr clipped,
" order by ",gs2 clipped
let rstr = "sed -e ""s/^@/ /;s/^.@//;s/^..@//;s/^...@//;s/^....@//;s/^.....@//;s/^......@//;s/^.......@//;s/^..........@//;s/@//g;/^[#%]/!s/^/ /;"" "  
let rstr = rstr clipped," ", tmpf clipped," > ", tmpf1 clipped
unload to tmpf delimiter "@" str 
run rstr

let i = 1 
while i<=maxl
 let ufl = tmpf1 clipped, flnum USING "&<<"
 let rstr = "cut -c",i USING "<<<<","-",i+leng USING "<<<<"," ",tmpf1 clipped,
            " > ",ufl clipped
 run rstr
                   
 let i = i+leng+1
 let flnum = flnum+1
 if flnum > 9 then
     error "Ne mogat da se razglevdat powe~e ot 10 fajla!"
     exit while
 end if

end while

let rstr = "vi +",sline USING "<<<<<<"," ",tmpf1 clipped,"*"

call DeleteFile(tmpf)
call DeleteFile(tmpf1)
run rstr
return tmpf1

end function #function ggetvi


function trfl(ffl,flnm,tbls,fldnm)
################################################################################
#									       #
# zalepwa fajlowete 'flnm'* i gi ka~wa s load w tablicata tbls na mqstoto      #
# na predi[nite redowe - pole fldnm					       #
# iztriwa fajlowete 'fklnm*'						       #
# pri ffl = 1 ne zalepwa fajlowete a wzima ot flnm imeto na fajla              #
################################################################################

define
  flnm char(30),
  tbls, fldnm char(30)
define ffl smallint

define
  rstr char(120), tmpfl, rpttmpf char(30)

let rpttmpf = GetTempFile()
if ffl = 0 then
let tmpfl = GetTempFile()
let rstr = "paste -d\\\\\\0"," ",flnm clipped,"* >"," ",tmpfl clipped
run rstr
	  else
let tmpfl = flnm
end if
if ffl = 0 then
#iztriwane na komentarnite redowe;iztriwane na interwalite w na~aloto
#na drugite redowe;dobawqne na interwal w na~aloto na praznite redowe
let rstr = "sed -e ""/^#/d;s/^ //;/^./!s/^/ /;s/@//g"" ",tmpfl clipped,
		   " > ",rpttmpf clipped
	  else
let rstr = "sed -e ""/^./!s/^/ /;s/@//g"" ",tmpfl clipped," > ",rpttmpf clipped
end if
run rstr #iztriwane na komentarnite redowe, dobawqne na interwal na praznite
	 #redowe; iztriwane na @
let gstr = "insert into ",
tbls clipped,"(",fldnm clipped,")"
load from rpttmpf gstr 
call DeleteFile(rpttmpf)
if ffl = 0 then
 let rstr = flnm clipped,"*"
 call DeleteFile(tmpfl)
 call DeleteFile(rstr)
end if

end function #function trfl

function gclip()
################################################################################
#klipwa sydyrvanieto na globalniq niz gstr na 				       #
#~asti w masiwa ga_dsplymsg 						       #
################################################################################

define str char(80)
define i, l, p, j smallint

let i = 1
let l = length(gstr)
let j = 1
while i < l
if i+43 > l then
    let ga_dsplymsg[j] = gstr[i,l]
    let p = l
            else
    let p = 43
    while (gstr[i+p] <> " ") and (gstr[i+p] <> "=") and (gstr[i+p] <> "+") and 
          (gstr[i+p] <> "-") and (gstr[i+p] <> "*") and (gstr[i+p] <> "/")
          and (i+p < l) and (p<43)
        let p = p+1
    end while
    let ga_dsplymsg[j] = gstr[i,i+p]
end if#if i+43 > l then
let j = j+1
let i = i+p+1
end while
end function#function gclip()

function flw_rpt(tmpf)
#za sledene na reporti on-line
define
  tmpf char(30)
define
   rwl record
	  otm smallint,
	  filter char(30)
	end record,
   F10pr, rotm smallint


let rwl.otm = 1
let rwl.filter = "more"
{
open window fr_win at 12,23
  with form "i_frps"
  attributes(border)

let F10pr = false
INPUT BY NAME rwl.otm, rwl.filter WITHOUT DEFAULTS 


before field otm
error 
"Wywedete otmestwaneto na sprawkata! <ESC> - za izhod bez sledene na sprawkata!"


after field otm
 if rwl.otm is NULL or rwl.otm < 0 then
	error "Molq wywedete korektno otmestwane!"
	next field otm
 end if


 before field filter
 error 
 "Molq wywedete filtera! Pri lipsa - sprawkata se sledi neprekysnato!"


ON KEY(ESC,Control-E)
 let F10pr = true
 exit input

 END INPUT

 if F10pr then 
  close window fr_win
  return
 end if

}

 let gstr = "tail -f ",tmpf clipped," | cut -c",rwl.otm USING "<<<","-",
	    rwl.otm+68 USING "<<<"    

 if rwl.filter is not NULL then
    let gstr = gstr clipped," | ",rwl.filter clipped
 end if

# let gstr = gstr clipped," &" #2>1;fg"

 error ""
 RUN gstr  WITHOUT WAITING
 RUN "fg"
 sleep 2

 #close window fr_win

 end function #flw_rpt

function grpby_pr()
define fstr char(100),
	find_fl smallint,
	Bexit smallint


if not gpr.con then return end if

let fstr = NULL
error 
#"Predw. obrabotka: <RET>-potwyrvd.  <ESC>-izhod  <Ctrl-U>-UNIX  <F5>-vi <F6>-ime"	 
"Prelimin. process.: <RET>-confirm  <ESC>-exit  <Ctrl-U>-UNIX  <F5>-vi <F6>-name"	 
INPUT fstr from grp

ON KEY(CONTROL-U)
 error 
#"                                       Napi[ete exit za wry]ane kym programata!!!"
"                                      Type exit for return to the program!!!   " 
 run "ksh"

ON KEY(F5, CONTROL-Z)
let fstr = get_fldbuf(grp)
if fstr is null then
  #error "Molq wywedete imeto na fajla za izpylnenie!"
  error "Please enter the name of the file for execution!"
  continue INPUT
end if
let gstr = "vi ",fstr clipped
run gstr

ON KEY(F6)
 let fstr = get_fldbuf(grp)
 call fnmins(fstr)

ON KEY(ACCEPT)
let fstr = get_fldbuf(grp)
if fstr is null or fstr = " " then
  let fstr = ""
  exit input
end if
let gstr = fstr
call gcatch_cmd(1) returning Bexit 
call when_error()
if Bexit then
exit input
end if#if Bexit then

AFTER INPUT
 if FGL_LASTKEY() = FGL_KEYVAL("down") or
  FGL_LASTKEY() = FGL_KEYVAL("right") or
  FGL_LASTKEY() = FGL_KEYVAL("left") or
  FGL_LASTKEY() = FGL_KEYVAL("tab") or
	FGL_LASTKEY() = FGL_KEYVAL("up") then
#error "Natisnete <RET> ili <ESC> za izlizane ot poleto!" 
error "Press <RET> or <ESC> for exit from the field!"
continue INPUT
 end if

ON KEY(ESC, CONTROL-E)
let fstr = null
display fstr to grp
exit input

END INPUT

end function #function grpby_pr


function gcatch_cmd(gcfl)
#polu~awa ~rez gstr ime na fajl sys SQL - skript
#wry]a w gstr SQL- skripta
define gcfl smallint
define i,l, Bsql, Bexec smallint

#if not tfile_fl then
  create temp table tfile
	(
	 lser serial,
	 line char(300)
 	)
#	let tfile_fl = 1
#		else 
#	delete from tfile
#end if

WHENEVER ERROR CONTINUE
load from gstr delimiter "@" insert into tfile(line)
if status <> 0 then 
   error 
#"Ne e nameren fajl s towa ime! Molq wywedete imeto na fajla za izpylnenie!"
"There is no file with this name! Please enter the name of the file again!"
   sleep 3
   error ""
   call when_error()
   return false
end if

let gstr = "select line, lser from tfile order by lser"
prepare tttw from gstr
declare tflc cursor for tttw

let gs1 = null
let gstr = null
let Bsql = true

FOREACH tflc INTO gs1

let l = length(gs1)
if l = 0 then  continue FOREACH end if
let i = 1
while gs1[i] = " "
 let i = i+1
end while
if gs1[i] = "{" then let Bsql = false end if
if gs1[i] = "}" then let Bsql = true end if
if not Bsql or gs1[i] = "}" then  continue FOREACH end if

let gstr = gstr clipped," ", gs1 clipped

let l = length(gstr)
if l = 0 then continue FOREACH end if;

if gstr[l] = ";" then
if gcfl then
call sdispl(1) returning Bexec
if not Bexec then 
	let gstr =  null
	continue FOREACH 
end if
end if
WHENEVER ERROR CONTINUE
prepare granw from gstr
if status <> 0 then
   error "Gre[ka ",status," wyw fajla! Molq promenete go!"
   return false
end if 


execute granw
if status <> 0 then
   #error "Gre[ka ",status," pri izpylnenieto! Molq promenete SQL skripta!"
   error "Error ",status," by the execution! Please alter the SQL script!"
   return false
end if 
let gstr = null
end if #if gstr[l] = ";" then

END FOREACH

if gstr[l] is not null then
if gcfl then
call sdispl(1) returning Bexec
if not Bexec then 
	let gstr =  null
	return false
end if
end if #if gcfl then
WHENEVER ERROR CONTINUE
prepare granw1 from gstr
if status <> 0 then
   #error "Gre[ka ",status," wyw fajla! Molq promenete go!"
   error "Error ",status," in the file! Please correct it!"
   return false
end if 


execute granw1
if status <> 0 then
   #error "Gre[ka ",status," pri izpylnenieto! Molq promenete SQL skripta!"
   error "Error ",status," by the execution! Please alter the SQL script!"
   return false
end if 
let gstr = null
end if #if gstr[l] is not null then

call when_error()

return true

end function #gcatch_cmd

function fnmins(ffs)
define ffs char(20)
define
  ffnm char(50), F10pr smallint

  
initialize ffnm to NULL
select fname into ffnm from rfproc where fsql = ffs

open window fnm_win at 18,12
 with form "i_fssnm"
 attributes(border)
let F10pr = false
INPUT ffnm without defaults from sfnm

ON KEY(ESC, CONTROL-E)
let F10pr = true
exit input

end input

if F10pr or ffnm is null then 
	let ffnm = null
	close window fnm_win
	return
end if

update rfproc set fname = ffnm where fsql = ffs
if sqlca.sqlerrd[3] = 0 then
 insert into rfproc(fsql,fname) values(ffs,ffnm)
end if

close window fnm_win

end function #function fnmins

function sdispl(fl)

define fl smallint
define str char(80)
define i,j, l, p smallint, ch char(1)

open window s_win at 5,5
 with 18 rows, 70 columns
 attribute(border, prompt line last)   
let i = 1
let l = length(gstr)
let j = 1
while i < l
if i+60 > l then
    let str = gstr[i,l]
            else
    let p = 60
    while (gstr[i+p] <> " ") and (gstr[i+p] <> "=") and (gstr[i+p] <> "+") and 
          (gstr[i+p] <> "-") and (gstr[i+p] <> "*") and (gstr[i+p] <> "/") and
	  (gstr[i+p] <> ",")
           and (i+p < l) and (p<70)
        let p = p+1
    end while
    let str = gstr[i,i+p]
end if
display str clipped at j,1
let i = i+p+1
let j = j + 1
end while
if fl = 0 then
#prompt "Natisnete Q za izlizane!" for CHAR ch 
prompt "Enter Q for exit!" for CHAR ch 
let fl = true
	  else
#let fl = prompt_window("Potwyrdete izpylnenieto na operaciqta",20,15)
let fl = prompt_window("Confirm the execution of the operation",20,15)
end if
close window s_win
return fl
end function #function sdispl
	

