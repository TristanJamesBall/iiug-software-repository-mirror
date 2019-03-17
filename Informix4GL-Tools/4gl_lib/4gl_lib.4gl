
###############################################################################
# 
#
# Author:	Ivaylo Todorov
#		Copyright 1998 All rights reserved.#
#		e-mail:ivokt@hotmail.com; ivokt@usa.net
#
#               No warranty expressed or implied.  This program remains the
#               property of Ivaylo Todorov.
#               You are hereby granted a license to use this program.  You
#               may not reproduce, sell, distribute, publish, circulate, or 
#               commercially exploit the program(s), or any portion thereof,
#               without the written consent of Ivaylo Todorov.
#               This software is being made available to 
#               you as is, and Ivaylo Todorov is not liable for 
#               any damages or loss from the use of this program.  
#               Use of this program constitutes an agreement with these terms
#               and the terms of the software agreement, license and warranty

# Note: This are some functions which I have written in the period 1993-1999.
# 	  Some of them may not make much sense but I have needed them for some 
# 	  software development needs so I decided to include them here.
#	  The function below do not exploit any special 4GL features so they
#	  can be used also in any other software development under Informix 
#         (like C).
#	  If You happen to be more interested in their application area You
# 	  can take look at my utilities rtpview, tbed and tbrb for examples.

globals "i_globrp.4gl" 
globals
define
   scr_cnt, scr_cnt1 integer,
   gnc_arr array[10] of integer

define ordarr array[256] of char(1)
define g_flcnt smallint
define g_fmask char(30)
define tpath   char(30)
end globals

define
  menu_arr   array[99] of char (60),
  first_vis  smallint,
  curr       smallint

#TEXT PROCESSING

	function pos(str,substr)
###############################################################################
#SUMMARY: This functions returns the position of the string 'substr' in the   #
#           string 'str'                                                      #
#PARAMETERS: str    - string in which is searched for                         #
#            substr - string for which is searched for                        #
#RETURNS:    pos - the starting position of 'substr' in 'str' or              #
###############################################################################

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
###############################################################################
#SUMMARY: This functions returns the relative position of the string 'substr' #
#PARAMETERS: str    - string in which is searched for                         #
#                substr - string for which is searched for                    #
#                ps     - starting position for the search                    #
#RETURNS:        pos - the starting position of 'substr' in 'str' or          #
###############################################################################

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
###############################################################################
# SUMMARY: This function deletes the string 'substr' from the string 'str'    #
# PARAMETERS: str    -  string in which is carried out the deletion           #
#             substr -  string which is deleted (only the first occurence)    #
# RETURNS: the string 'str' after the deletion	                              #
###############################################################################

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

	end function #del_str


	function del_num(str,pos,num)
###############################################################################
# SUMMARY: This function deletes 'num' charecters from the string 'str'       #
#             starting from position 'pos'                                    #
# PARAMETERS: pos - starting position for the deletion                        #
#             num - count of characters to be deleted                         #
# RETURNS: the string 'str' after the deletion                                #
###############################################################################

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
###############################################################################
# SUMMARY: This function inserts the string 's' in the string 'str' starting  #
#          from position 'pos'                                                #
# PARAMETERS: str - string in which to be inserted                            #
#             s   - string to be inserted                                     #
#             pos - position in 'str' at which to be inserted                 #
# RETURNS: the string 'str' after the insertion                               #
###############################################################################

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
###############################################################################
# SUMMARY: This function replaces in the string 'str' the string 's1' with the#
#          string 's2' (only the first occurence is replaced)                 #
# PARAMETERS: str - string in which the replacing to be done                  #
#             s1  - string to be replaced                                     #
#             s2  - string to be replaced with                                #
# RETURNS: the string 'str' after the replacement                             #
###############################################################################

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
###############################################################################
# SUMMARY: This function replaces in the string 'str' the string 's1' with the#
#          string 's2' after position ps                                      #
#           (only the first occurence is replaced)                            #
# PARAMETERS: str - string in which the replacing to be done                  #
#             s1  - string to be replaced                                     #
#             s2  - string to be replaced with                                #
# RETURNS: the string 'str' after the replacement                             #
###############################################################################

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

      function unspace(str)
###############################################################################
# SUMMARY: This function removes the extra spaces in the string 'str' - i.e.  #
#            it retunrs the string 'str' with only one <space> between each 2 #
#            words                                                            #
# PARAMETERS:     str - string to be processed                                #
# RETURNS:        str - the string after reomoving the extra spaces           #
###############################################################################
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
###############################################################################
# SUMMARY: This is a supportive function for the string processing functions. #
#            by 'flag' = 'i' (insert) it frees 'l' characters in the string   #
#            str by moving the characters after 'pos' 'l' position to the right
#            by 'flag' = 'd' (delete) deletes 'l' characters starting at      #
#            position 'pos' by shifting the charecters after 'pos' at the     #
#            place of the deleted substring                                   #
# PARAMETERS: str - string to be processed                                    #
#             pos - strarting position                                        #
#             l- number of charecters to be inserted (deleted)                #
#             flag - 'i':insert; 'd':delete                                   #
# RETUNRS:    str - the string after processing                               #
###############################################################################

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

#The function below use global variables as parameters - some of them are 
#repetition of previous function. The reason for this is that I was having 
#memory allocation problems with RDS when using big string variables. 
#Furthermore I wanted to avoid
# the declaration of many variables.


function gpos()
###############################################################################
# same as pos(gstr,gs1)                                                       #
###############################################################################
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
###############################################################################
#same as relpos(gstr,gs1,ps)                                                  #
###############################################################################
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
###############################################################################
# SUMMARY: This function returns the number of occurences of the global string#
#          'gs1' in the global string 'gstr'                                  #
# PARAMETERS: gstr - global string which is to be scanned                     #
# gs1  - global string to be searched                                         #
# RETURNS:  cnt  - number of occurences of 'gs1' in 'gstr'                    #
###############################################################################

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
###############################################################################
# SUMMARY: This function returns the number of occurences of the global string#
#            'gs1' in the global string 'gstr[1,l]'                           #
# PARAMETERS: gstr - global string which is to be scanned                     #
#             gs1  - global string to be searched for                         #
# RETURNS:    cnt  - number of occurences of 'gs1' in 'gstr[1,l]'             #
###############################################################################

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
###############################################################################
# same as del_str(gstr,gs1)                                                   #
###############################################################################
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
###############################################################################
#same as del_num(gstr,pos,num)                                                #
###############################################################################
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
###############################################################################
# same as insert(gstr,gs1,pos)                                                #
###############################################################################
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
###############################################################################
# same as insert(gstr,gs1,gs2)                                                #
###############################################################################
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
###############################################################################
# same as relrepl(gstr,gs1,gs2,ps)                                            #
###############################################################################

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
###############################################################################
# same as unspace(gstr)                                                       #
###############################################################################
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
###############################################################################
# same as resh(gstr)                                                          #
###############################################################################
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


       function ggreplace()
###############################################################################
# SUMMARY: This function replaces all the occurences of the global string gs1 #
#          with the global string 'gs2' in the global string 'gstr'           #
# PARAMETERS: gstr - string in which to be done the replacement               #
#             gs1  - string to be reaplced                                    #
#             gs2  - string to be replaced with                               #
# RETURNS:    gstr - the global string after the replacements                 #
###############################################################################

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
###############################################################################
# SUMMARY: This function replaces all the occurences of the global string gs1 #
#          with the global string 'gs2' in the global string 'gstr'           #
#          without changing the length of 'gstr'. It replaces the gs1         #
#          string (starting from left (dfl='L') or right (dfl = 'R'))         #
#          and places spaces in the remaining positions. If the length        #
#               of gs2 exceeds the length of gs1 then it replaces only        #
#               length(gs1) charecters but continues the replacement          #
#               till it steps over spaces                                     #
# PARAMETERS: dfl  - direction for replacement (L - from left to the right,   #
#                                               R-from right to left)         #
#             gstr - string in which to be replaced                           #
#             gs1  - string to be replaced                                    #
#             gs2  - string to be replaced with                               #
# RETURNS:    gstr - global string after the replacements                     #
###############################################################################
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
###############################################################################
# SUMMARY: This function returns the beginning and ending value of the field  #
#          'gs1' (global string) in the global string 'gstr'                  #
#          i.e. gstr = " ......'gs1' between "01/01/97" and "03/10/98"...     #
#          the return values will be "01/01/97" and "03/10/98"                #
#if gstr = "..... 'gs1' = "01/01/97"...." the return values                   #
#will be "01/01/97" and "01/01/97"                                            #
#        The field 'gs1' is searched for after the 'np' position in the       #
#global string 'gstr'.                                                        #
# APPLICATION: I was using it to obtain the dates after construct statement   #
# for possibly using them in a report heading                                 #
# PARAMETERS:  np   - position after which the 'gs1' string should be looked  #
# for in the string 'gstr'                                                    #
# gstr - global string to contain the range                                   #
#      gs1  - global string to contain the name of the field                  #
# range starting with " is not found)                                         #
# ed  - end of the range (NULL if gs1 is not found or a                       #
# range starting with " is not found)(=bd if no                               #
#                     second value was found)                                 #
###############################################################################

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
###############################################################################
# same as ggetrang except that the starting search position is not passed and #
# the algorithm is using the grelpos function (which can be slower)           #
###############################################################################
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
###############################################################################
# SUMMARY: supportive report for the gfile0 function. Copies the string str   #
# to a file                                                                   #
############################################################################### 
define str char(500)


FORMAT
 ON EVERY ROW
 print column 1, str clipped

END REPORT


function gfile0(fname)
###############################################################################
# SUMMARY: This function copies the content of the global string 'gstr' to the#
#         'fname'.sql by skipping to new lines without breaking the words     #
# APPLICATION: I was using it to debug SQL statements - as a rule I was having#
#              the SQL to be prepared in the gstr global string, then I       #
#              was calling it before the prepare statement -if it failed I    #
#              was skipping to dbaccess, executing the 'fname'.sql script     #
#              and I got from dbaccess the exact position for the error.      #
#              Also if I was not content with the results of this query       #
#              I was skipping to dbaccess and executing the 'fname'.sql       #
#              analyzing the results.                                         #
# PARAMETERS: fname - name of the file to be produced                         #
#             gstr  - string to contain the text to be wrapped and written    #
#                     to 'fname'.sql                                          # 
# RETURNS:    NOTHING                                                         #
###############################################################################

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
###############################################################################
# SUUMARY: an abbreviation of the gfile0 function - to produce the gstr.sql   #
#          file                                                               #
###############################################################################

call gfile0("gstr")

end function


function sfile()
###############################################################################
# SUMMARY: a variation of the gfile function - to act on the scratch global   #
#          string                                                             # 
###############################################################################

let gstr = scratch
call gfile0("scratch")

end function


function sfile1()
###############################################################################
#SUMMARY: a variation of the sfile function - to produce successively the     #
#           scratch1.sql, scratch2.sql...                                     #
#APPLICATION: I was using successively temp tables and in order to be able    #
#             to debug the new SQL I needed  the whole succession             #
#             so I was starting all the scratch...sql scripts to get to       #
#             the last SQL  (I was calling this function after each temp      #
#             table creation)                                                 #
###############################################################################
	
define
  ff char(30)

let scr_cnt = scr_cnt + 1
let gstr = scratch
let ff = "scratch",scr_cnt using "<<<<"
call gfile0(ff)

end function

function gfile1()
###############################################################################
#SUMMARY: a variation of the sfile function - to produce successively the     #
#         gstr1.sql, gstr2.sql...                                             #
#APPLICATION: I was using successively temp tables and in order to be able    #
#             to debug the new SQL I needed  the whole succession             #
#             so I was starting all the scratch...sql scripts to get to       #
#             the last SQL  (I was calling this function after each temp      #
#             table creation)                                                 #
###############################################################################
	
define
  ff char(30)

let scr_cnt1 = scr_cnt1 + 1
let ff = "gstr",scr_cnt using "<<<<"
call gfile0(ff)

end function

function gclip()
###############################################################################
# SUMMARY: This function clips the content of the global string gstr in the   #
#          global array ga_dsplymsg.                                          #
# APPLICATION: This function was used to clip long messages in several lines  #
#               and show them using the Informix messsage_window or           #
#               prompt_window functions                                       #
# PARAMETERS:  gstr - global string containing the message to be clipped      #
# RETURNS:     ga_dsplymsg - global array containing the clipped lines        #
###############################################################################
			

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

 function fld_add(f_nm, f_val1, f_val2)
###############################################################################
# SUMMARY: This function adds the f_nm column name and the values f_val1 and  #
#          f_val2 to a separate strings if the values f_val1 and f_val2 are   #
#          different                                                          #
# APPLICATION: I was using this function to construct the column name list and#
#              value lists for update statement, so that I only have in this  #
#              update the columns which were really changed (say in an INPUT  #
#              statement)                                                     #
# PARAMETERS: f_nm - name of the column                                       #
#             f_val1 - previous value for this column                         #
#             f_val2 - new value for this column                              #
# RETURNS: gs1,gs2 and gs3 global strings added respectively with f_nm, f_val1#
#           and f_val2 if f_val1 <> f_val2                                    #
###############################################################################

  define f_nm char(40),
               f_val1, f_val2 char(300)


  if not EQ(f_val1, f_val2) then

     if gs1 is null or gs1 = ' ' then
           let gs1 = f_nm clipped
           let gs2 = "'",f_val1 clipped,"'"
           let gs3 = "'",f_val2 clipped,"'"
				 else
           let gs1 = gs1 clipped,",",f_nm clipped
           let gs2 = gs2 clipped,",'",f_val1 clipped,"'"
           let gs3 = gs3 clipped,",'",f_val2 clipped,"'"
     end if

  end if

  end function #fld_add


  function con_update(tbl_name, key_nm, key_val)
###############################################################################
# SUMMARY: This function constructs an update statement for the table         #
# 'tbl_name' with column name list 'gs1' values list 'gs2' name of the key    #
# column 'key_nm' and value of the key column 'key_val'. This function is used#
# in conjunction with the fld_add function.                                   # 
# PARAMETERS: tbl_name - name of the table to be updated                      #
#             key_nm   - name of the key column                               #
#             key_val  - value of the key column                              #
#             gs1      - global string containing the name of the columns to  #
#                            be updated                                       #
#             gs2      - global string containing the values to be updated to #
# RETURNS     fstr - global string containing the update statement to be      #
#                    prepared and executed                                    #
###############################################################################

   define tbl_name, key_nm char(50),
        key_val integer

    if gs1 is not null and gs1 <> ' ' then

        let gstr = "update ", tbl_name clipped," set(",gs1 clipped,") =",
                   "(",gs2 clipped,") where ",key_nm clipped,
                   " = ",key_val using "<<<<<"
    end if

   end function

  
 function init_nxtval()
###############################################################################
# SUMMARY: This is a supportive function for get_nxtval function. It          #
#initializes the global gnc_arr array containing the positions of the         #
# different sequences                                                         #
###############################################################################
  define i smallint

   for i=1 to 10
    let gnc_arr[i] = 0
   end for

  end function

 function get_nxtval(seq_no, nxtstr, delstr)
###############################################################################
# SUMMARY: This function returns the next value from the string nxtstr. nxtstr#
#          is a string containing values delimited by the 'delstr' string     #
#          (usually ',' or '|'). The gnc_arr array keeps the last position for#
#          this string from which the next value begins. The function         #
#          can be called for several strings simultaneously - then the seq_no #
#          should be different for each of them. If in nxtstr the delimiter is#
#          encountered encircled in ' and ' it is not counted - i.e. in       #
#          'Madison Str, #1455','Peter Steven' with delimiter ',' the first   #
#          returned value will be 'Madison Str, #1455'                        #
# PARAMETERS: seq_no - number of the current sequence                         #
#             nxtstr - string in which the next value to be looked for        #
#             delstr - delimiter between the values in nxtstr                 #
# RETURNS     str - the next value string or null if there are no more values #
# NOTE:       After reaching the end of the string the function will begin    #
#             again from the beginning                                        # 
###############################################################################

 define seq_no smallint,
        nxtstr char(500),
        delstr char(10)

 define bi,i,j,k,l,ll smallint


  if seq_no > 10 then return '' end if
  let l = length(delstr)

  let bi = gnc_arr[seq_no]+l

  let j = 1
  let i = relpos(nxtstr,delstr,bi)
  if i = 0 then 
   let ll = length(nxtstr)
   if bi >= ll then 
     let gnc_arr[seq_no] = 0
     return '' 
    end if
    let i = ll + 1
	   else
  let j = relpos(nxtstr,"'",bi)
  if j > 0 and  j < i then 
   let k = relpos(nxtstr,"'",j+1)
   if k = 0 then return '' end if
   let i = relpos(nxtstr,delstr,k+1)
  end if 
  end if #if i = 0 then 

  let gnc_arr[seq_no] = i

  return nxtstr[bi,i-1]

  end function #function get_nxtval

  function log_hist(htbl_name, tbl_name,key_nm,key_val)
###############################################################################
# SUMMARY: This function implements logging of the updates made to the table  #
#          'tbl_name' in the history table 'htbl_name'. There a 2 variants of #
#          the function:                                                      #
#          1 tbl_name is not null - it saves the parameters tbl_name, field,  #
#                                    old_value, new_value in the history table# 
#          2 tbl_name is null     - it saves the parameters field,            #
#                                    old_value, new_value in the history table# 
#          The function takes the field, old_value and new_value values       #
#          successively from the gs1, gs2, gs3 lists (which may have been     #
#          produced by the con_update function)                               #
# PARAMETERS: htbl_name - name of the history table                           #
#             tbl_name  - name of the table for which the changes are recorded#
#                        (null if the name of the table is not recorded)      #
#             key_nm    - name of the key column for this table               #
#             key_val   - value of the key for which the lists of changes is  #
#                         provided                                            #
#             gs1       - global string containing the list of fields which   #
#                           have been updated - the list in the form          #
#                           'field1','field2','field3'...                     #
#             gs2       - global string containing the list of new values     #
#             gs3       - global string containing the list of old values     #
# RETURNS: nothing                                                            #
###############################################################################


       define htbl_name, tbl_name, key_nm char(50),
              key_val integer, 
              fld1_str, fld2_str, fld3_str char(100),
              user_name char(30), v_date date


       let user_name = get_user()
       let v_date = TODAY

       call init_nxtval()

       let fld1_str = get_nxtval(1,gs1,",")

       while fld1_str is not null and fld1_str <> ' '  

       let fld2_str = get_nxtval(2,gs2,",")
       let fld3_str = get_nxtval(3,gs3,",")

       if tbl_name is not null and tbl_name <> ' ' then

       let gstr = "insert into ", htbl_name clipped,
                  "( table_name,",key_nm clipped,",field,old_value,new_value,",
                  "changed_by, changed_date) values ('", tbl_name clipped,"',",
                   key_val using "<<<<<<<<",",'",fld1_str clipped,"',",
                   fld3_str clipped,",",fld2_str clipped,",'",
                   user_name clipped,"','",v_date clipped,"')" 

	                                            else

       let gstr = "insert into ", htbl_name clipped,
                  "(",key_nm clipped,",field,old_value,new_value,",
                  "changed_by, changed_date) values (",
                   key_val using "<<<<<<<<",",'",fld1_str clipped,"',",
                   fld3_str clipped,",",fld2_str clipped,",'",
                   user_name clipped,"','",v_date clipped,"')" 

       end if #if tbl_name is not null and tbl_name <> ' ' then

       call gfile()
       prepare ins_hist_stmt from gstr
       execute ins_hist_stmt

       let fld1_str = get_nxtval(1,gs1,",")
       end while #while fld1_str is not null and fld1_str <> ' '  

       end function #function log_hist

function get_bold(str,n, back_ch)
###############################################################################
# SUMMARY: This function returns the string 'str' in bold - i.e. it puts the  #
#          'back_ch' character (the control charecter which returns the       #
#            printer one position to the left - usually <Ctrl-H>)  after each #
#            character (except space) and repeats the character               #
#            'n' times                                                        #
# PARAMETERS: str - string to be retunred bold                                #
#             n- number of repetitions (n<4)                                  #
#                 back_ch - control character to return the printer one       #
#                           position to the left                              #
# RETURNS:    str - the string after processing                               #
###############################################################################

define
   str char(300), n smallint,
   back_ch char(1),
   rstr char(500)
define l, l1, i, i1, j smallint

if n > 4 then let n = 4 end if
let l = length(str)
let i = 1
while i <= l
#processing of spaces  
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
     let rstr = rstr clipped,back_ch,str[i1]
   end for
let i = i1 + 1
end while #while i <= l

let gstr = rstr clipped
return rstr

end function #function get_bold

function init_ord()
###############################################################################
# SUMMARY: This function initializes the ordarr succesively with the ASCII    #
#          characters                                                         #
#          (to be used by the ord function)                                   #
# PARAMETERS: NONE                                                            #
# RETURNS:    ordarr - global array containing successively the charecters    #
###############################################################################
define i smallint

for i = 1 to 256
 let ordarr[i] = ASCII(i)
end for

end function

function ord(ch)
###############################################################################
# SUMMARY: This function returns the ASCII code of the charecter 'ch'         #
# PARAMETERS: ch - charecter to be looked up                                  #
# RETURNS:    i  - the ASCII code of 'ch'                                     #
###############################################################################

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
###############################################################################
# SUMMARY: This function extends a pattern for CASE SENSITIVITY OFF -         #
#          i.e. if the pattern = "Peter Schwartz" it will be converted to     #
#          this string can be placed in the where clause of an SQL            #
#          statement and it will find the name Peter Schwartz both with       #
#          small or capital letters (or mixed)                                #
#               if the SASOC_fl = 3 then it will produce more associative     #
#               SQL string:                                                   #
#               "[Pp*][eE*}...." which except for small and capital letters   #
#               will provide for entries like "P E T E R..." in the DB        #
# PARAMETERS: gs1 - global string containing the pattern to be extended       #
#             SASOC_fl - flag showing the association level                   #
# RETURNS:    gs2 - global string containing the extended pattern             #
###############################################################################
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
{#this commented part is in case some language different from English is used too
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
}
  let gs2 = gs2 clipped, gs1[i]

end for

end function #function gext_pat
 
function gmatch_ext()
###############################################################################
# SUMMARY: This function makes use of the gext_pat function. It takes as      #
#          a parameter an SQL string and extends all the patterns after the   #
#          'matches' keyword                                                  #
# PARAMETERS: gstr - global string containing the SQL condition               #
#             SASOC_fl - flag indicating the association level                #
#                            (see gext_pat)                                   #
# RETURNS:    gstr - global string containing the extended SQL conditions     #
###############################################################################

define
  i, j,b,e,l smallint
 

if SASOC_fl = 1 then return end if
let l = length(gstr)
let gs1 = "matches"
let j = grelpos(1)
let gs1 = ""
while j <> 0 
 let i = j
 while i <= l and gstr[i] <> """" and gstr[i] <> "'"
  let i = i+1
 end while 
 let i=i+1
 let b = i
 let j = 1
 while i <= l and gstr[i] <> """" and gstr[i] <> "'"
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

 function transf(srcstr)
###############################################################################
# SUMMARY: This is supportive function for the popup menus. It takes a        #
#          ORDER BY string like "1,4,2" and converts it using the global      #
#          array transtr                                                      #
#          into "'name1','name4','name2'"                                     #
###############################################################################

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
###############################################################################
# SUMMARY: This function initializes the array transtr                        #
###############################################################################

 define i smallint

 for i = 1 to 8
  let transtr[i] = ""
 end for

end function

function gadd(n)
###############################################################################
# SUMMARY: This function adds the number n to any number encountered in the   #
#           string 'gstr'                                                     #
# PARAMETERS: n    - number to be added (it may also be negative)             #
#             gstr - global string containing text mixed with numbers         #
# RETURNS:    gstr - global string with incremented numbers                   #
############################################################################### 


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
###############################################################################
# SUMMARY: This function centers the content of the global string 'gstr'      # 
#          within the length of 'wdt'                                         #
# PARAMETERS: wdt  - width of the centering                                   #
#             gstr - global string                                            #
# RETURNS:    gstr - global string which content is centered within gstr[1,wdt]
###############################################################################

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
###############################################################################
# SUMMARY: This function realizes justification within a length - i.e. it     #
#          distributes evenly spaces througout the 'gstr' unitl it reaches    #
#         'wdt' length                                                        #
# PARAMETERS: wdt  - width to extend the 'gstr' global string                 #
#             gstr - global string to be extended                             #
# RETURNS:    gstr - the global string after justification                    #
###############################################################################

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
###############################################################################
# SUMMARY: This function converts programatically a date from a "mm/dd/yy"    #
#          format to a "mm.dd.yy"                                             #
# PARAMETERS: dd - date in the foramt "mm/dd/yy"                              #
# RETURNS:    dd - date in the format "mm.dd.yy"                              #
###############################################################################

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


#NUMBER FUNCTIONS

   function init_val(n,val)
###############################################################################
# SUMMARY: This function is used to initialize variables and records.         #
#          It returns the value 'val' 'n' times                               #
# PARAMETERS: n   - number of returned values (n < 21)                        #
#             val - value with which to be initilized                         #
# RETUNRS:    the value 'val' n times                                         #
###############################################################################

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
       

function perc(a,b)
###############################################################################
# SUMMARY: This function returns the percentage b from a                      #
###############################################################################

define a,b smallint
define i smallint

if b>0 then
let i = (a/b)*100
end if
return i

end function #function perc(a,b)


function EQ(a1, a2)
###############################################################################
# SUMMARY : This function compares the strings a1 and a2 and returns whether  # 
#           they are equal. They are considered equal also when they          #
#           are both NULL.                                                    #
# PARAMETERS: a1, a2 - strings (numbers) to be compared                       #
# RETURNS:    true - if a1=a2 or both a1 and a2 are NULL                      #
###############################################################################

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
###############################################################################
# SUMMARY: This function adds the numbers a1 and a2 by considering any of them#
#          to be equal to 0 if it is NULL                                     #
# PARAMETERS: a1,a2 - values to be added                                      #
# RETURNS:    the sum a1+a2 (if some of a1 or a2 is NULL it is considered 0)  #
###############################################################################

define a1, a2 decimal(19,4)

if a1 is NULL and a2 is NULL then return 0 end if
if a1 is NULL then return a2 end if
if a2 is NULL then return a1 end if
return a1+a2

end function #function add_null


function add_null1(a1,a2)
###############################################################################
# SUMMARY: This function adds the numbers a1 and a2 by considering any of them#
#          to be equal to 0 if it is NULL; if either a1 or a2 is not          #
#          decimal the sum is 0                                               #
# PARAMETERS: a1,a2 - values to be added                                      #
# RETURNS:  the sum a1+a2                                                     #
###############################################################################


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
   
  
function round(s)
###############################################################################
# SUMMARY: rounds the decimal s                                               #
# PARAMETERS: s - decimal to be rounded                                       #
# RETURNS:    s - the rounded decimal number                                  #
###############################################################################
define s decimal(32,10)

define it, id integer

let it = s
let id  = 2*(s-it)
let s = it+id

return s

end function #function round 


function maxx(a,b)
##############################################################################
# SUMMARY: returns the maximum between the decimal numbers a and b           #
# PARAMETERS: a,b - decimal number                                           #
# RETURNS     c   - the maximum between a and b                              #
##############################################################################	
define
a,b decimal(15,2)

if a > b then return a
	else return b
end if
end function

function minn(a,b)
###############################################################################
# SUMMARY: returns the minimum between the decimal numbers a and b            #
# PARAMETERS: a,b - decimal number                                            #
# RETURNS     c   - the minimum between a and b                               #
###############################################################################
define
a,b decimal(15,2)

if a < b then return a
	else return b
end if
end function

function is_decimal(tt)
###############################################################################
# SUMMARY: This function checks the string tt for containing a decimal.       #
#          A decimal is considered to be found if 'tt' contains only          #
#          numbers and only one '.'                                           #
# PARAMETERS: tt - string to be checked for decimal                           #
# RETURNS:    B - true/false depending whether 'tt' contains decimal          #
###############################################################################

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

end function #is_decimal

function is_number(tt)
###############################################################################
# SUMMARY: This function checks the string 'tt' for containing an integer.    #
#          An integer is considered to be found if 'tt' contains only         #
#               digits                                                        #
# PARAMETERS: tt - string to be checked for integer                           #
# RETURNS:    B - true/false depending whether 'tt' contains integer          #
###############################################################################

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

end function #is_number


function is_digit(c)
###############################################################################
# SUMMARY: This function checks the character 'tt' for containing a digit.    #
#          A decimal is considered to be found if 'c' contains digits         #
#          between 0 and 9                                                    #
# PARAMETERS: c - character to be checked for digit                           #
# RETURNS:    B - true/false depending whether 'c' contains digit             #
###############################################################################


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

#MISCELLANEOUS ROUTINES

function colltype(tabr)
###############################################################################
# SUMMARY: This function returns the data type for the column 'tabr.colname'  #
#          in the table 'tabr.tabname' in  the current DB - i.e. it will      #
#          return for example 'integer' or 'decimal(32,3) not NULL' or        #
#          'char(23)' depending on the data type. It returns also             #
#          the length of a placeholder this data type - i.e. for char(34)     #
#            it will return '34'                                              #
# NOTE: This function was created by experiments for Informix 4.3 and some    #
#       of the data types may be missing                                      #
# PARAMETERS: tabr - record containing the name of the table and column which #
#                    data type is requested                                   #
# RETURNS: gstr - global string containing the data type                      #
#          gs1  - global string containing the length of the 'gstr' data type #
###############################################################################

define tabr record tabname, colname char(40) end record, 

 colr record colname char(30), coltype smallint, collength smallint end record,
  itab, icol smallint,
  colss char(60), collen smallint


  let gs1 = "15" #length by default (if not found)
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
###############################################################################
# SUMMARY: this is a supportive function for the function colltype            #
###############################################################################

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
   #let clstr = clstr clipped, " #nepoznat tip na danni - ",cr.coltype
   let clstr = clstr clipped, " #unknown data type - ",cr.coltype
   let cllen = 8 

END CASE

if num < br then let clstr = clstr clipped,"," end if

let gstr = clstr
let gs1 = cllen

END FUNCTION #collcon

function dtimec(len)
###############################################################################
# SUMMARY: This is supportive function for the function colltype. It refines  #
#          the datetime data type.                                            #
###############################################################################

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
    let str = "datetime #inkonwn data type"
              else
    let str = "datetime ",s1 clipped
end if

return str

end function #dtimec 
 

REPORT ds_rep(Btbl,db, tr, colstr)
###############################################################################
# SUMMARY: This report is supportive for the function colltype - it is used   #
#          to create a utility like Informix dbschema                         #
###############################################################################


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


  function is_op(ind)
###############################################################################
# SUMMARY: This function rturns whether in gstr is contained SQL operation -  #
#          i.e. - '<', '>','=','matches', 'between'                           #
###############################################################################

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
###############################################################################
# SUMMARY: This function emulates and enhances the Informix costruct statement#
#          it takes a field name (say 'product_id') and a pattern             #
#          (say '1..30') and retruns a SQL contructed string (in this case    #
#          'product_id between "1" and "30"'). But it has more extended       #
#            capabilities than Informix construct - for example it can        #
#            handle the pattern 'A*|B*' - everything beginning with 'A' or 'B'#
# APPLICATION: I was using INPUT ARRAY statemnet to insert an array of patterns
#              for some table fields then I was calling this function on      #
#              all the fields and concatenating the resulting SQL strings     #
#              so virtually I was achieving extended construct statement      #
#             (You can see example of this function in my tbed utility)       #
# PARAMETERS: gstr - global string containing the pattern to be translated    #
#             gs1  - the name of the filed (above 'product_id')               #
# RETURNS:    gstr - global string containing the constructed SQL pattern     #
###############################################################################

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

function GetTempFile ()
###############################################################################
# SUMMARY: This function returns a unique file name which further on can be   #
#          used. The first time called it creates a unique mask consisting    #
#          of 'aaa' and the current time. Any next time it sets a counter     #
#          value at the end of the file. So the files are accessible          #
#          altogether using the mask (for example they can be deleted         #
#          at once at the end of the program).                                #
# PARAMETERS: tpath  - path to a directory where the function can create temp #
#                      files                                                  #
# RETURNS:    tmpfl1 - unique file name                                       #
############################################################################### 


  define
    tmpfl1, tmpfl2 char(60),
    cmd            char(100),
    ss             datetime hour to fraction,
    ch 	            char(20)

    
  if g_flcnt = 0 then
  let gstr =  CURRENT hour to fraction 
  let gs1 = ":"
  call gdel_str()
  call gdel_str()
  let gs1 = "."
  call gdel_str()
  let g_fmask = gstr clipped
  end if
  if tpath is null or tpath = " " then
     let tpath = "/export/home/ivo/aa"
  end if
  let g_flcnt = g_flcnt + 1
  
  let tmpfl1 = tpath clipped,"/aaa",g_fmask clipped,g_flcnt using "<<<<<<<<<"

  return tmpfl1

end function #function GetTempFile

function DeleteFile ( file )
###############################################################################
# SUMMARY:    This function deletes the passed file 'file'                    #
# PARAMETERS: file - name of the file which should be deleted                 #
# RETURNS:    NOTHING                                                         #
###############################################################################

  define
    file     char(160),
    cmd      char(300)

  let cmd = "rm ", file clipped
  run cmd

end function

function gcatch_cmd(gcfl)
###############################################################################
# SUMMARY: This function executes SQL scripts from within the 4GL code.       #
#          The SQL script is considered to contain SQL statements             #
#          delimited by ';'. It can also have comments encircled by '{' and   #
#          '}'- they are ignored. The function indicates error in the         #
#           syntaxis by the execution of the SQL script                       #
# PARAMETERS: gcfl - flag whther to ask for the execution of every single SQL #
#             gstr - global string containing he name of the SQL script       #
# RETURNS:    fl   - flag whether the execution of all the SQL statements was #
#                    successful                                               #
###############################################################################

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
   error "Error ",status," in the files! Please correct it!"
   return false
end if 


execute granw
if status <> 0 then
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
   error "Error ",status," in the file! Please correct it!"
   return false
end if 


execute granw1
if status <> 0 then
   error "Error ",status," by the execution! Please alter the SQL script!"
   return false
end if 
let gstr = null
end if #if gstr[l] is not null then

call when_error()

return true

end function #gcatch_cmd

function ggetvi(leng,sline)
###############################################################################
# SUMMARY: This function realizes viewing of a table in the vi editor.        #
#          For this purpose it downloads the 'gs1' column of the table 'gs3'  #
#          ordering it by the field 'gs3'. Then it splits the resulting file  #
#          horizontally to produce files with width 'leng' (so to fit in the  #
#          screen). Then it opens all the files at once placing the cursor at #
#          the line numbered 'sline' (the files are successively accessible   #
#          thru :n ; :rew ed commands). The files can be edited and then the  #
#          function will return the pattern building their names              #
# APPLICATION: You can see an apllication of this function in my rptview      #
#              utility                                                        #
# PARAMETERS: leng  - width of the files to be produced (presumably 80)       #
#             sline - line at which to be positioned the cursor in the file   # 
#                 gs3   - the name of the table the lines to be extracted     #
#                 gstr  - SQL restriction for the lines to be extrcted        #
#                 gs1   - field to be downloaded                              #
# RETURNS:        fnm   - the building pattern for the names of the files     #
#                 ('fnm*' will yield the names of all the processed           #
#                            files)                                           #
###############################################################################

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
	error "There can be no more than 10 files!"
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
###############################################################################
# SUMMARY: Thid function pastes the files 'flnm*' (by ffl = 0) and            #
#           loads them in the field 'fldnm' of the table 'tbls'.              #
#           It also considers all lines beginning with '#' as comments and    #
#           does not load them.                                               #
# PARAMETERS: ffl   - flag whether to paste the files flnm* (ffl = 0 )        #
#             flnm  - file(s) to be loaded                                    #
#             tbls  - table to load the file(s) to                            #
#             fldm  - files to load the data to                               #
# RETURNS:    NOTHING                                                         #
###############################################################################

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
#delteing the comment lines, deleting of the intevals in the beginning
#of lines; inserting interval in the blank lines
let rstr = "sed -e ""/^#/d;s/^ //;/^./!s/^/ /;s/@//g"" ",tmpfl clipped,
		   " > ",rpttmpf clipped
	  else
let rstr = "sed -e ""/^./!s/^/ /;s/@//g"" ",tmpfl clipped," > ",rpttmpf clipped
end if
run rstr 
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

#INTERFACE FUNCTIONS

function opt_sel0(val_num,obw)
###############################################################################
# SUMMARY: This is a interface function which realizes an option group        #
#         selection. It implies that the values of the options are loaded in  #
#         the opt_arr0 array and that in the form is declared the sa_opt0     #
#         screen record. This function is called in the before field section  #
#         of the INPUT statement; the user can scroll using <F3> and <F4>     #
#         between the values of the opt_arr0 array then the pressed key is    #
#         recorded (down, up..) which then should be emulated by the program  #
#         (i.e. if up is pressed the program should issue next field prev_field 
# PARAMETERS: val_num - number of values in the opt_arr0 array                #
#             obw     - index of the value to be shown from the opt_arr0      #
# RETURNS:    n - the current index of the opt_arr0 (the selected value index)# 
#             i - the code of the last pressed key                            #
###############################################################################
define val_num, obw smallint
define
 i, n smallint,
 wsrec array[1] of char(60)

if val_num > 10 then 
 error "More than 10 values - aborting!"
 return 0
end if

error "Press F3/F4 for changing of values!"

CALL SET_COUNT(val_num)
let i = obw
let wsrec[1] = opt_arr0[obw]
let n = 0

DISPLAY ARRAY wsrec to sa_opt0.*

  ON KEY(up)
   let n = FGL_KEYVAL("up")
   exit display

  ON KEY(down, tab)
   let n = FGL_KEYVAL("down") 
   exit display

  ON KEY(F3, prevpage, f27)
   if i > 1 then
     let i = i - 1
     display opt_arr0[i] to sa_opt0.*
   end if

  ON KEY(F4, nextpage, f28)
   if i < val_num then
     let i = i + 1
     display opt_arr0[i] to sa_opt0.*
   end if

  END DISPLAY

  return i,n

end function #function opt_sel0

function get_user()
###############################################################################
# SUMMARY: This function returns the current user. It selects it from the     #
#          systables table - as this table is contained in any database this  #
#          guarantees its universality (the only assumption it makes is that  #
#          a database connection has been established)                        #
# PARAMETERS: none                                                            #
# RETURNS:    v_usr - the name of the current user                            # 
###############################################################################

define v_usr char(40)

select UNIQUE USER into v_usr from systables 

return v_usr

end function

#INTERFACE FUNCTIONS by INFORMIX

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
	MESSAGE "prompt_window() Error: Change window coordinates to 3,3"
	SLEEP 2
	LET x = 3
	LET y = 3
      ELSE

--* If status is any other error, cannot recover

	MESSAGE "prompt_window() error: ", local_stat USING "-<<<<<<<<<<<"
	SLEEP 2
	EXIT PROGRAM 
      END IF
    ELSE
      LET unopen = FALSE
    END IF
  END WHILE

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

