Subject: File 3, another test program
To: uunet!rmy.emory.edu!walt@uunet.uu.net (Walt Hultgren)
Date: Thu, 29 Feb 1996 14:30:11 -0500 (EST)
From: Michael Kuhn <rhlab!mkuhn@uunet.uu.net>

{ Informix 4gl Bar Code test program }
database patern
define
  prtnum    integer,
  prtcol    integer ,
  barstr    char(8),
  baradj    integer,
  retstr    char(1000)

main
  define
    sNbr      smallint,
    sCode     char(10),
    counter   integer

  start report barrpt to pipe "cat >bar.rpt"

# This program generates a sample SCANNER TARGET SHEET
# Users can enter common values by "point and shoot" method
#
  create temp table dnamap(seqnbr smallint, code char(10))
  insert into dnamap values (10, "0.600")
  insert into dnamap values (20, "0.450")
  insert into dnamap values (30, "0.300")
  insert into dnamap values (40, "0.225")
  insert into dnamap values (50, "0.150")
  insert into dnamap values (60, "0.113")
  insert into dnamap values (70, "0.075")
  insert into dnamap values (80, "0.056")
  insert into dnamap values (90, "0.038")
  insert into dnamap values (11, "VALID")
  insert into dnamap values (21, "PENDING")
  insert into dnamap values (31, "REISO")
  insert into dnamap values (41, "NO DNA")
  insert into dnamap values (51, "NULL")
  insert into dnamap values (61, "NULL")
  insert into dnamap values (71, "NULL")
  insert into dnamap values (81, "NULL")
  insert into dnamap values (91, "NULL")

  declare tagcur cursor for
     select seqnbr, code
            from dnamap
              order by 1

  let counter = 0
  let prtcol = 1
  foreach tagcur into sNbr,sCode

    output to report barrpt(sNbr, sCode, prtcol, 2)

    let prtcol = prtcol +1
    if prtcol > 2 then let prtcol = 1 end if

    let counter = counter + 1

    if counter = 50 then
      exit foreach
    end if

  end foreach
  
  finish report barrpt
end main


report barrpt(wNbr, wTag, prtcol, numcol)
  define
    wNbr     smallint,
    wTag     char(10),
    prtcol    integer,
    numcol    integer,
    baradj    integer,
    colval    integer,

    retLen  integer,
    retStr  char(1000)
    
output
  top margin 0 
  left margin 3
  right margin 4000


format
first page header
  let colval = 0
  let baradj = 0

  call BarCode_Dots(3)
  call BarCode_Cm128Type(2)

  print column 1 , today using "mm-dd-yy", " (", time, ")",
        column 25, "Bar Code Test",
        column 65, "Page ", pageno using "<<<<<"
  skip 1 line
  print column 1, "        10        20        30        40",
                  "        50        60        70        80"
  print column 1, "----|----.----|----.----|----.----|----.",
                  "----|----.----|----.----|----.----|----."
  skip 1 line

page header
  print column 1 , today using "mm-dd-yy", " (", time, ")",
        column 25, "Bar Code Test",
        column 65, "Page ", pageno using "<<<<<"
  skip 1 line
  print column 1, "        10        20        30        40",
                  "        50        60        70        80"
  print column 1, "----|----.----|----.----|----.----|----.",
                  "----|----.----|----.----|----.----|----."
  skip 1 line

after group of prtcol
  if prtcol = numcol then
    print
    skip 4 lines
    let colval = 0
    let baradj = 0
  end if

on every row

  if wTag <> "NULL" then
    print column 1+colval+baradj, wTag clipped;

    call BarCode_Create(1000, 8, wTag, "", 4, 0, 3, 0, 1)
                        returning retLen, retStr 
  else
    print column 1+colval+baradj, " ";
    let retStr = ""
    let retLen = 0
  end if

  if retLen < 0 then
    print "FATAL BARCODE ERROR ", retLen using "-<<<<<" 
  else
    print column 10+colval+baradj, " "; 
    print retStr clipped;
  end if

  let baradj = baradj + retlen

  let colval = colval+40

end report
