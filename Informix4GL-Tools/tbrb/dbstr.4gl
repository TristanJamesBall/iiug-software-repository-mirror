MAIN
 define str, colss, tabstr char(200), outff char(100), 
 dtb char(14), ordo char(2),
 i, n, num, argn, l, Btabl  smallint,
 tabr record tabname char(30), tabid SMALLINT end record,
 colr record colname char(30), coltype smallint, collength smallint end record

let num = num_args()
if num = 0 then
   display "\nUSAGE: " 
   display "   dbstr <database> [-f <file>] [-o n|s|o|on|os] [table1 table2 table3 ..]\n"   
   exit program
end if
let outff = NULL

let dtb = arg_val(1)

DATABASE dtb

let ordo = "s"
if num = 1 then
    let outff = "~dbstr.sql"
    let ordo = "s"
    let argn = 2
           else
    if arg_val(2) = "-f" then
        if num = 2 then 
                   let outff = "~dbstr.sql" 
                   let ordo = "s"
                   let argn = 3
                   else #if num = 2
             let outff = arg_val(3)
             let argn = 4
             if num = 3 then 
                 let ordo = "s"
                 let argn = 4
                 else
          if arg_val(4) = "-o" then
              if num = 4 then 
                        let ordo = "s"
                        let argn = 5
                         else 
                        let ordo = arg_val(5)
                        let argn = 6
              end if
          end if #if arg_val(4) = "-o" then
        end if #if num = 3
       end if #if num = 2
                         else #if arg_val(2) = "-f" then
    if arg_val(2) = "-o" then
        if num = 2 then 
                   let ordo = "s"
                   let outff = "~dbstr.sql" 
                   let argn = 3
                   else #if num = 2
             let ordo = arg_val(3)
             if num = 3 then 
                 let outff = "~dbstr.sql" 
                 let argn = 4
                 else
          if arg_val(4) = "-f" then
              if num = 4 then 
                        let outff = "~dbstr.sql" 
                        let argn = 5
                         else 
                        let outff = arg_val(5)
                        let argn = 6
              end if
          end if #if arg_val(4) = "-f" then
        end if #if num = 3
       end if #if num = 2
                         else #if arg_val(2) = "-o" then
       let outff = "~dbstr.sql"
       let ordo = "s"
       let argn = 2
       end if #if arg_val(2) = "-o" then
      end if #if arg_val(2) = "-f" then
end if #if num = 1
                       

START REPORT ds_rep to outff

let Btabl = false
if argn > num then
   let tabstr = "1=1"
              else
let tabstr = "tabname in (" 
for i = argn to num
 let Btabl = true
 let tabstr = tabstr clipped,"""", arg_val(i) clipped, ""","
end for
let l = length(tabstr)
let tabstr[l] = ")"
end if

if ordo = "s" then               
let str="select tabname, tabid from systables where tabid>=100 and ",
        tabstr clipped," order by tabid"
             else
 if ordo = "n" then
let str="select tabname, tabid from systables where tabid>=100 and ",
        tabstr clipped," order by tabname"
              else
 if ordo = "o" or ordo = "os" then
let str="select tabname, tabid, owner from systables where tabid>=100 and ",
        tabstr clipped," order by owner, tabid"
                else
let str="select tabname, tabid, owner from systables where tabid>=100 and ",
        tabstr clipped," order by owner, tabname"
  end if
 end if
end if
prepare sA from str
declare cc cursor for sA

FOREACH cc into tabr.*

 declare colc cursor for
  select colname, coltype, collength, colno from syscolumns
    where tabid = tabr.tabid order by colno

  select count(*) into n  from syscolumns
    where tabid = tabr.tabid 

  let i = 0
  FOREACH colc into colr.*
  let i = i+1

   call colcon(colr.*,i,n) returning colss
   OUTPUT to REPORT ds_rep(Btabl,dtb,tabr.*,colss)

  END FOREACH

END FOREACH 

FINISH REPORT ds_rep

END MAIN

FUNCTION colcon(cr, num, br)
define
 cr record colname char(30), coltype smallint, collength smallint end record,
 num, br SMALLINT

define clstr char(200), m,n smallint

let clstr = cr.colname clipped
CASE cr.coltype
  when 0
   let clstr = clstr clipped," char(",cr.collength USING "<<<<<<",")"
  when 1
   let clstr = clstr clipped," smallint"
  when 2
   let clstr = clstr clipped," integer"
  when 3
 let m = cr.collength / 256
 let n = cr.collength - m*256
 if n > m then 
 let clstr = clstr clipped," float(",m USING "<<<<<<",")"
          else
 let clstr = clstr clipped," float(",m USING "<<<<<<",",",n USING "<<<<<<",")"
 end if
  when 4
   let clstr = clstr clipped," smallfloat"
  when 5
 let m = cr.collength / 256
 let n = cr.collength - m*256
 if n > m then 
 let clstr = clstr clipped," decimal(",m USING "<<<<<<",")"
          else
 let clstr = clstr clipped," decimal(",m USING "<<<<<<",",",n USING "<<<<<<",")"
 end if
  when 7
   let clstr = clstr clipped," date"
  when 8
 let m = cr.collength / 256
 let n = cr.collength - m*256
 if n > m then 
 let clstr = clstr clipped," money(",m USING "<<<<<<",",)"
          else
 let clstr = clstr clipped," money(",m USING "<<<<<<",",",n USING "<<<<<<",")"
 end if
  when 10
   call dtimec(cr.collength) returning clstr
   let clstr = cr.colname clipped," ",clstr clipped
  when 13
 let m = cr.collength / 256
 let n = cr.collength - m*256
 let clstr = clstr clipped," varchar(",n USING "<<<<<<",",",m USING "<<<<<<",")"
  when 256
   let clstr = clstr clipped," char(",cr.collength USING "<<<<<<",") NOT NULL"
  when 257
   let clstr = clstr clipped," smallint NOT NULL"
  when 258
   let clstr = clstr clipped," integer NOT NULL"
  when 259
 let m = cr.collength / 256
 let n = cr.collength - m*256
 if n > m then 
 let clstr = clstr clipped," float(",m USING "<<<<<<",") NOT NULL"
          else
 let clstr = clstr clipped," float(",m USING "<<<<<<",n USING "<<<<<<",
            ") NOT NULL"
 end if
                
  when 260
 let clstr = clstr clipped, " smallfloat NOT NULL"
  when 261
 let m = cr.collength / 256
 let n = cr.collength - m*256
 if n > m then 
 let clstr = clstr clipped," decimal(",m USING "<<<<<<",") NOT NULL"
          else      
 let clstr = clstr clipped," decimal(",m USING "<<<<<<",",",n USING "<<<<<<",
                ") NOT NULL"
 end if
  when 262
   let clstr = clstr clipped," serial"
  when 263
   let clstr = clstr clipped," date NOT NULL"
  when 264
 let m = cr.collength / 256
 let n = cr.collength - m*256
 if n > m then
 let clstr = clstr clipped," money(",m USING "<<<<<<",") NOT NULL"
          else
 let clstr = clstr clipped," money(",m USING "<<<<<<",",",n USING "<<<<<<",
                ") NOT NULL"
 end if
  when 269
 let m = cr.collength / 256
 let n = cr.collength - m*256
 let clstr = clstr clipped," varchar(",n USING "<<<<<<",",",m USING "<<<<<<",
                ") NOT NULL"
  when 276 
   call dtimec(cr.collength) returning clstr
   let clstr = cr.colname clipped," ",clstr clipped," NOT NULL"
  otherwise
   #let clstr = clstr clipped, " #nepoznat tip na danni - ",cr.coltype
   let clstr = clstr clipped, " #unknown data type - ",cr.coltype
END CASE

if num < br then let clstr = clstr clipped,"," end if

return clstr

END FUNCTION #colcon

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




