globals
define
 gfile_log char(100),
 gGetTempc integer
end globals
define
  menu_arr   array[99] of char (60),
  first_vis  smallint,
  curr       smallint

function ArrZpl ( i, dbsm, crsm, ikel, suma )

  define
    i, dbsm, crsm, ikel integer,
    suma                decimal(15,2)

  if i = 1 then

    create temp table AwtZapTmp
    (
      red     integer unique,
      dbsm    integer,
      crsm    integer,
      ikel    integer,
      suma    decimal(15,2)
    ) with no log

  end if

  if dbsm is null or crsm is null or suma is null then
    error "Newaliden red ot awt. zapiswane s NULL stojnosti"
    return
  end if

  if ikel = 0 then let ikel = null end if

  whenever error continue
  insert into AwtZapTmp values ( i, dbsm, crsm, ikel, suma )
  if status <> 0 then
    error "Powtorenie w red s nomer ", i
  end if

  whenever error stop

end function

#**************************************************************************

function AwtZap ( podsys, num, wtechnr )

  define
    podsys, num    integer,
    wtechnr        smallint,
    i, j, k, opnr, histnr       integer,
    red_, dbsm_, crsm_, ikel_   integer,
    suma_                       decimal(15,2),
    msys                        char(5),
    zabl_           char(16)

  let msys = "M", podsys using "#&"

  let k = 0
  whenever error continue
  select count(*) into k from AwtZapTmp
  if k = 0 then
    error "Nepodgotwen e masiwa s danni za awt. zapiswane"
    return 0
  end if
  whenever error stop

  select ime into zabl_ from podsys where sysnr = podsys
  if status = NOTFOUND then
    error "Newaliden nomer podsistema !"
    return 0
  end if
{
  select count(*) from technol where thsrnr = wtechnr
  if status = NOTFOUND then
    error "Newaliden nomer podsistema !"
    return 0
  end if
}
  let j = 0

  select red, s1.smpnr dsm, s1.obnivo dsmof, s1.valsmnr dsmvf,
              s2.smpnr csm, s2.obnivo csmof, s2.valsmnr csmvf,
        ikel, s3.smpnr iknr, s3.ikelem ikfl, s3.obnivo ikof, s3.valsmnr ikvf
    from AwtZapTmp, outer smplan s1, outer smplan s2, outer smplan s3
    where s1.smpnr = dbsm
      and s2.smpnr = crsm
      and s3.smpnr = ikel
    into temp AwtZapProv with no log

  let i = 0
  select count(*) into i from AwtZapProv
    where dsm is null or csm is null
      or  dsmof = "1" or csmof = "1"
      or  dsmvf is not null or csmvf is not null
      or  ( ikel is not null
            and ( iknr is null { or ikfl <> "1" } or ikof = "1"
                  or ikvf is not null
                )
          )

  if i > 0 then
    unload to "/usr/tmp/awtzap"  delimiter "|" select * from AwtZapTmp
    unload to "/usr/tmp/awtprow" delimiter "|" select * from AwtZapProv
    error "Newalidni redowe, wiv /usr/tmp/awtzap i /usr/tmp/awtprow !"
  end if

  drop table AwtZapProv

  if i > 0 then
    return 0
  end if

  insert into HIST values ( 0, CURRENT, wtechnr )
  let histnr = sqlca.sqlerrd[2]
{
  insert into oper ( opernr ) values ( 0 )
  let opnr = sqlca.sqlerrd[2]
  delete from oper where opernr = opnr
}
  declare awtc cursor with hold for
     select * from AwtZapTmp order by red

  # kopirane na strukturata na redoper w xredoper bez prehw. na zapisi !
  select * from redoper where opernr is null into temp xredoper with no log

  let i = 1
  foreach awtc into red_, dbsm_, crsm_, ikel_, suma_

    insert into oper values
      ( 0, histnr, TODAY, TODAY, msys, " ", crsm_, suma_, NULL, '1', zabl_ )
    let opnr = sqlca.sqlerrd[2]

    if ikel_ is null then
      insert into xredoper values
        ( opnr, i, 0, dbsm_, crsm_, suma_, NULL, zabl_, TODAY, msys, " " )
    else
      let j = i
      insert into xredoper values
        ( opnr, i, j, dbsm_, ikel_, suma_, NULL, zabl_, TODAY, msys, " " )
      let i = i + 1
      insert into xredoper values
        ( opnr, i, j, ikel_, crsm_, suma_, NULL, zabl_, TODAY, msys, " " )
    end if

    let i = i + 1
  end foreach
  free awtc

  if DublZap ( i ) then
    insert into redoper select * from xredoper
    drop table xredoper
    call SmplUpdFromAwt ()
    drop table AwtZapTmp
  else
    drop table xredoper
    drop table AwtZapTmp
    return 0
  end if
  return 1
end function

#=============================================================================

function DublZap ( m )

  define i, m integer
#{
  let i = 0
  select count(*) into i from redoper, xredoper
    where redoper.dbsm = xredoper.dbsm
      and redoper.crsm = xredoper.crsm
      and redoper.suma = xredoper.suma
      and redoper.zabl = xredoper.zabl

  if i > ( m / 2 ) then
    error "Weroqtno powtorno raznasqne na ", i, " operacii"
  end if
#}
  return 1
end function

#=============================================================================
# Funkciqta izwxrshwa masowo oscetowodqwane nagore po dxrwoto za prehwxrlqniq
# s il bez ik. element, izwxrshwajki samo do max. 5 select statement-a !

function SmplUpdFromAwt ()

  define i, smka_    integer,
         dbs_, crs_  decimal (15,2)

  select ikel smka, suma dbsuma, suma crsuma from AwtZapTmp
    where ikel is not null
    into temp PrehwTmp with no log  # Zapiswa prehw. s nulewi salda za ik.elem.

  insert into PrehwTmp select dbsm, suma, 0 from AwtZapTmp # debitni
  insert into PrehwTmp select crsm, 0, suma from AwtZapTmp # creditni

  select * from PrehwTmp into temp Rod1Tmp with no log
  select * from Rod1Tmp where smka = 0 into temp Rod2Tmp with no log

  while TRUE
    insert into Rod2Tmp
      select roditel, dbsuma, crsuma from Rod1Tmp, smplan
        where smpnr = smka
          and roditel > 0
    let i = sqlca.sqlerrd[3]   # rows inserted
    if  i then
      insert into PrehwTmp select * from Rod2Tmp
      delete from Rod1Tmp
      insert into Rod1Tmp select * from Rod2Tmp
    end if
    delete from Rod2Tmp
    if i = 0 then exit while end if
  end while
  drop table Rod1Tmp
  drop table Rod2Tmp

  declare xxc cursor with hold for
    select smka, sum(dbsuma), sum(crsuma)
      from PrehwTmp
      group by smka

  foreach xxc into smka_, dbs_, crs_
    update smplan set dbob = dbob + dbs_ , crob = crob + crs_
      where smpnr = smka_
  end foreach
  free xxc

#  unload to "xx1" delimiter "|" select * from AwtZapTmp
#  unload to "xx2" delimiter "|" select * from Prehw1Tmp

  drop table PrehwTmp
end function

#===========================================================================
# Sledwashtata funkcia e wzeta bez izmeneniq ot Plamen Iwanow, noac GmbH

#*********************************************************************

FUNCTION SNSmka ( rsynsm,rpodsm,rpodel,rpartida,rstatia)
# Wry]a 0 kogata lipswa takawa smetka w  SMETKOPLANA
# Wry]a -1 kogata smetkata e obo]eno niwo, ne e dopustimo s~. zapiswaniq
# Wry]a -2 kogata smetkata e walutna, ne e dopustimo lewowi s~. zapiswaniq
# Wry]a serijniq nomer na smetkata,kogato wsi~ko e normalno
  define
    ifval integer,
    ifobn integer,
    wsmprn integer,
    rsynsm  char(3),
    rpodsm char(1),
    rpodel char(3),
    rpartida char(11),
    rstatia char(2)

 SELECT smpnr, obnivo, valsmnr INTO wsmprn, ifobn, ifval
        FROM smplan
        WHERE synsm = rsynsm and
              podsm = rpodsm and
              podel = rpodel and
              partida = rpartida and
              statia  = rstatia
 IF status = NOTFOUND THEN
    LET wsmprn = 0
    RETURN wsmprn
 END IF

 IF ifobn = 1 THEN
    LET wsmprn = -1
    RETURN wsmprn
 END IF

 IF ifval is not NULL THEN
    LET wsmprn = -2
 END IF

 RETURN wsmprn
END FUNCTION

#*********************************************************************

# NOTE: After calling CatchCmdOutput ( ... ) you should drop the
#       table 'cmd_output' by yourself, when its contents are no
#       longer needed ! Be sure to do this, before calling
#       CatchCmdOutput again !

function CatchCmdOutput ( cmd )
  define  cmd   char(100),
          tmpfl char(60),
          num   integer

  create temp table cmd_output ( lnr serial, line char(256) ) with no log

  let tmpfl = GetTempFile ()
  let cmd = cmd clipped, " >", tmpfl clipped," ",gfile_log
  run cmd

  load from tmpfl delimiter "|" insert into cmd_output ( line )
  let num = sqlca.sqlerrd[3]

  call DeleteFile ( tmpfl )

  return num
end function


#*********************************************************************
# Izbor na printer: bez koordinati i s twxrdo zaglawie:
#*********************************************************************

function IzberiPrinter ()

  return SelectPrinter ( 5, 10, "Please select printer:" )

end function

#*********************************************************************
# Razpecatka na fajl: bez wxrnat resultat, no izwevda sxobstenia !
#*********************************************************************

function PecatNaFile ( file, prtr )

  define prres, file, prtr  char(60)

  let prres = PrintFile ( file, prtr )
  call CyrPrtResultat ( prres )

end function

function PecatNaFileOpt ( file, prtr, opt )

  define prres, file, prtr  char(60),
         opt                char(30)

  let prres = PrintFileOpt ( file, prtr, opt )
  call CyrPrtResultat ( prres )

end function

#*********************************************************************
# Izwevda prawilni bxlgarski sxobstenia za pecat na fajl:
#*********************************************************************

function CyrPrtResultat ( prres )

  define prres char(60)

  case
    when prres <> " "
      #error "Wa[ata razpe~atka e startirana ! ", prres clipped
      error "Your printout is started! ", prres clipped
    when prres = " "
      #error "Gre[ka pri razpe~atwane: ",
      #      "Konsultirajte se sys sistemniq administartor !"
      error "Error by printing!!!"
    when prres is null
      error "Razpe~atkata otkazana ot potrebitelq ! "
  end case

end function

#************************************************************************

function DaNe ( y, x, frage, def )

  define
    frage char(40),
    y, x  smallint,
    def   char(1),
    ant   char(1)

  let ant = def

  let y = y + 1   let x = x + 1
  open form ffrage from "n_dane"
  open window wfrage at y,x with 3 rows, 42 columns
    attribute ( border, red, form line 1 )
  display form ffrage  attribute (yellow)

  display frage at 1,2

  input ant without defaults from antwort
    attribute (reverse)
    on key ( escape, interrupt ) let ant = def exit input
  end input

  if ant = "D" or ant = "d" or ant = "d"or ant = "D" then
    let ant = "D"
  else
    let ant = "N"
  end if

  close window wfrage
  close form ffrage

  return ant

end function



#*********************************************************************

function ItemName ( i )
  define i integer,
         s char(60)

  if i <= 99 and i >= 1 then
    let s = menu_arr[i]
    let s = s [ 5,60 ]
  else
    let s = null
  end if
  return s
end function

#*********************************************************************

function MenuItem ( i, text )

  define
    i      smallint,
    text   char(56)

  if i > 99 or i < 1 then return end if

  let menu_arr[i] = i using "#&", ". ", text

end function

#*********************************************************************

function MenuSelect ( y,x, title, cnt )

  define
    y      smallint,
    x      smallint,
    title  char(56),
    cnt    smallint,
    i      smallint,
    key    integer

  if cnt = 0 then return 0 end if

  open window wmenu at y,x with form "n_menu"
    attribute ( cyan, border, form line 3 )

  display title at 1,2 attribute ( cyan )

  let  first_vis = 0
  call DisplayMenu ( 1,1, cnt )

  let i = 1
  input i without defaults from izbor
    on key ( escape, interrupt )
      let i = 0
      exit input
    on key ( up )
      if curr = 1 then let i = cnt else let i = curr - 1 end if
      call DisplayMenu ( 0, i, cnt )
      display i to izbor
    on key ( down )
      if curr = cnt then let i = 1 else let i = curr + 1 end if
      call DisplayMenu ( 0, i, cnt )
      display i to izbor
    #on key ( control-B, F27, prevpage )
    on key ( F27, prevpage )
      if curr > 10 then let i = curr - 10 else let i = 1 end if
      call DisplayMenu ( 0, i, cnt )
      display i to izbor
    #on key ( control-F, F28, nextpage )
    on key ( F28, nextpage )
      if curr < cnt - 9 then let i = curr + 10 else let i = cnt end if
      call DisplayMenu ( 0, i, cnt )
      display i to izbor

    after field izbor
      let key = fgl_lastkey()
      if key <> fgl_keyval ("ACCEPT") and key <> fgl_keyval ("RETURN") then
        next field izbor
      end if

      if i > cnt then
        #error "Newaliden izbor, izberete pak !"
	error "Invalid choice, select again!"
        next field izbor
      end if
  end input

  if i is null then let i = 0 end if
  close window wmenu
  return i
end function

#*********************************************************************

function DisplayMenu ( first, c, cnt )

  define
    line, first, c, cnt, i  smallint

  if first = 0 then
    let line = c - first_vis
    if line < 0 or line > 9 then
      let first = c - 5
      if  first > cnt - 9 then let first = cnt - 9 end if
      if  first < 1       then let first = 1       end if
    else
      let first = first_vis
    end if
  end if

  if first <> first_vis then     # Array must scroll
    let first_vis = first
    let curr = c

    let line = first
    for i=1 to 10
      if line = curr then
        display menu_arr[line] to menu_scr_arr[i].text
          attribute (reverse, yellow)
      else
        display menu_arr[line] to menu_scr_arr[i].text
          attribute (green)
      end if
      let line = line + 1
      if line > cnt then return end if
    end for
  else
    let line = curr - first + 1
    display menu_arr[curr] to menu_scr_arr[line].text
      attribute (green)
    let curr = c
    let line = curr - first + 1
    display menu_arr[curr] to menu_scr_arr[line].text
      attribute(reverse, yellow)
  end if

end function



#---------------------------------------------------------------------
# GetTempFile ()
#
# NOTE: This is a 4GL implementation, needed only with RDS, because
#       a C function will require a new runner. If you use a compiler,
#       simply link the C object code of GetTempFile's C version into
#       your program !
#
#   Expects:
#     No arguments, but requires the 'tmpfl' UNIX command to be found
#     in the path !
#   Returns:
#     char(60) - name of temporary file
#---------------------------------------------------------------------

function GetTempFile ()

  define
    tmpfl1, tmpfl2 char(60),
    cmd            char(100)
{

  let tmpfl1 = fgl_getenv ( "HOME" ), "/.~tmpfl"
  let cmd = "tmpfl >", tmpfl1 clipped," ",gfile_log
  run cmd

  create temp table tmpfl_name ( lnr serial, line char(60) ) with no log
  load from tmpfl1 delimiter "|" insert into tmpfl_name(line)
  select line into tmpfl2 from tmpfl_name where lnr = 1 order by line
  drop table tmpfl_name
  call DeleteFile ( tmpfl1 )
  }
  let tmpfl2 = "/home/itodorov/aa/aaar",gGetTempc USING "<<<<<<&" 
  let gGetTempc = gGetTempc + 1

  return tmpfl2

end function

#---------------------------------------------------------------------
# SelectPrinter ( y, x, title )
#   Expects:
#     y, x    - absolute coordinates of upper left edge of menu to use
#     title   - title of printer selection menu to use, max. 60 chars
#   Returns:
#     char(60) - system name of the selected printer or
#                NULL if escaped from menu !
#---------------------------------------------------------------------

function SelectPrinter ( y, x, title )
  define
    y, x, i, j  smallint,
    title       char(60),
    prname      char(60)

  let prname = null
  #let i = CatchCmdOutput ( "lslp -l" )
  let i = CatchCmdOutput ( "lslp " )
  if  i then
    let i = 0
    declare prcur cursor with hold for select line from cmd_output order by line
    foreach prcur into prname
      let i = i + 1
      call MenuItem ( i, prname )
    end foreach

    call MenuItem ( i+1, "local" )

    let j = MenuSelect ( y,x, title, i+1 )
    if  j then
      if j > i then
        let prname = "local"
      else
        select line into prname from cmd_output where lnr = j
        let prname = StrApart ( prname )
      end if
    else
      let prname = null
    end if
  end if
  drop table cmd_output
  return prname
end function

#---------------------------------------------------------------------
# PrintFile ( file, prtr )
#   Expects:
#     file    - name of file to print, max. 60 chars
#     prtr    - name of printer to use for printing, max. 60 chars
#               If this is " ", the default system printer is used !
#               If this is null, printing is not done and NULL is
#               returned !
#   Returns:
#     char(60): " " - printing in UNIX failed, administrator for help !
#               "request..." - success in sending request number...
#               NULL - no printer was selected !
#---------------------------------------------------------------------

function PrintFile ( file, prtr )

  define
    file, prtr     char(160),
    cmd            char(400),
    i              smallint

  if prtr = "local" then                # Pecat wxrhu lokalen printer
    let cmd = "localp ", file clipped," ",gfile_log
    run cmd
    let prtr = "request is local."
    return prtr
  end if

  if prtr is not null then
    #let cmd = "lp -o cyr"
    let cmd = "lp -d ",prtr clipped," -ofp17 -olandscape -o nobanner"
    {
    if prtr <> " " then
      let cmd = cmd clipped, " -d ", prtr
    end if
    }

    let cmd = cmd clipped, " ", file
    let i = CatchCmdOutput ( cmd )
    select line into prtr from cmd_output where lnr = 1
    if prtr not matches "request*" then
      let prtr = " "
    end if
    drop table cmd_output
  else
    let prtr = null
  end if

  return prtr
end function

#---------------------------------------------------------------------

function PrintFileOpt ( file, prtr, opt )

  define
    file, prtr     char(60),
    cmd            char(200),
    i              smallint,
    opt            char(30)

  if prtr = "local" then                # Pecat wxrhu lokalen printer
    let cmd = "localp ", file clipped," ",gfile_log
    run cmd
    let prtr = "request is local."
    return prtr
  end if

  if prtr is not null then
    #let cmd = "lp -o cyr"
    let cmd = "lp "

    if opt is not null then
      let cmd = cmd clipped, ' -o "', opt clipped, '"'
    end if

    if prtr <> " " then
      let cmd = cmd clipped, " -d ", prtr
    end if

    let cmd = cmd clipped, " ", file
    let i = CatchCmdOutput ( cmd )
    select line into prtr from cmd_output where lnr = 1
    if prtr not matches "request*" then
      let prtr = " "
    end if
    drop table cmd_output
  else
    let prtr = null
  end if

  return prtr
end function

#.....................................................................

function StrApart ( str )
  define
    str   char(60),
    i     integer

  let i = 1
  while str[i] <> " " and i < 60
    let i = i + 1
  end while

  let str = str [1,i]
  return str
end function

#---------------------------------------------------------------------
# DeleteFile ( file )
#   Expects:
#     file    - name of file to delete, max. 60 chars
#   Returns:
#     nothing
#---------------------------------------------------------------------

function DeleteFile ( file )

  define
    file     char(60),
    cmd      char(100)

  let cmd = "rm ", file clipped," ",gfile_log
  run cmd
end function

#---------------------------------------------------------------------
# StartPrint ( file )
#   Expects:
#     file     - name of file to use for printing. You can use
#                GetTempFile() to get a temporary file name
#   Returns:
#     nothing
#---------------------------------------------------------------------

function StartPrint ( tmpfl )
  define
    tmpfl   char(60)

  if tmpfl <> " " then
    start report StandardStrings to tmpfl
  end if
end function

#---------------------------------------------------------------------
# PrintLine ( str )
#   Expects:
#     str     - line to print, max. 256 chars !
#   Returns:
#     nothing
#---------------------------------------------------------------------

function PrintLine ( str )
  define  str  char(256)
  output to report StandardStrings ( str )
end function

#---------------------------------------------------------------------
# EndPrint ( tmpfile, prtr )
#   Expects:
#     tmpfile - name of temporary file, returned by StartPrint(), max. 60
#               chars
#     prtr    - name of printer to use for printing, max. 60 chars
#               If this is " ", the default system printer is used !
#               If this is null, printing is not done and NULL is
#               returned !
#   Returns:
#     char(60): " " - printing in UNIX failed, administrator for help !
#               "request..." - success in sending request number...
#               NULL - no printer was selected !
#---------------------------------------------------------------------

function EndPrint ( tmpfl, prtr )
  define
    tmpfl   char(100),
    cmd     char(256),
    i       integer,
    prtr    char(60)         # printer: " "(default) or name

  finish report StandardStrings

  let prtr = PrintFile  ( tmpfl, prtr )

  return prtr
end function

#*********************************************************************

report StandardStrings ( str )
  define
    str char(256)

  output
    left   margin 0
    right  margin 70
    top    margin 0
    bottom margin 0
    page   length 70

  format
    on every row
      print str clipped

end report

{

#***********************************************************************

function TestUser ( pr )

  define
    a      char(1),
    pr     smallint,
    prw    like techpraw.prawo,
    user_  integer

  select thsrnr, prawa into user_, prw from technol where login = USER

  if status = NOTFOUND then
    open window tu_msg at 10,10 with 6 rows, 61 columns
      attribute ( red, reverse, border, prompt line last )

    display "    Wie ne ste registriran kato tehnolog ( potrebitel ) w    "
      at 1,1
    display "  Sistemata za Uprawlenie na Finansowo-S~etowodnata Dejnost  "
      at 2,1
    display "  ---------------------------------------------------------  "
      at 3,1
    display "       Molq, obyrnete se kym sistemniq administrator !       "
      at 4,1
    display "  ---------------------------------------------------------  "
      at 5,1
    prompt  "          Natisnete klawi[ za izhod ot sistemata !          "
      for char a
      on key ( esc, interrupt, accept ) let a = " "
    end prompt

    close window tu_msg
    return 0
  end if

  if pr <> 0 then
    if prw is null or prw[pr] <> "1" then
      open window tu_msg at 10,10 with 5 rows, 61 columns
        attribute ( red, reverse, border, prompt line last )

      display "    Wie ne pritevawate prawo za izpylnenie na tozi modul !   "
        at 1,1
      display "  ---------------------------------------------------------  "
        at 2,1
      display "       Molq, obyrnete se kym sistemniq administrator !       "
        at 3,1
      display "  ---------------------------------------------------------  "
        at 4,1
      prompt  "          Natisnete klawi[ za izhod ot sistemata !          "
        for char a
        on key ( esc, interrupt, accept ) let a = " "
      end prompt

      close window tu_msg
      return 0
    end if
  end if

  return 1
end function

}
function begin_work ()

  whenever error continue
  begin work

end function


function commit_work ()

  whenever error continue
  commit work

end function


function rollback_work ()

  whenever error continue
  rollback work

end function



#************************************************************************

function AddToTree ( parent, dgcr, dgdb, dmcr, dmdb, dcro, ddbo )

  define
    parent integer,
    dgcr, dgdb, dmcr, dmdb, dcro, ddbo decimal(15,2)

  while parent <> 0

    update smplan set
      ngcr = ngcr + dgcr,
      ngdb = ngdb + dgdb,
      nmcr = nmcr + dmcr,
      nmdb = nmdb + dmdb,
      crob = crob + dcro,
      dbob = dbob + ddbo
    where smpnr = parent

    select roditel into parent from smplan where smpnr = parent

  end while

end function

#************************************************************************
