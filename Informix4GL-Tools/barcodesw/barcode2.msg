Subject: File 2, barcode test program
To: uunet!rmy.emory.edu!walt@uunet.uu.net (Walt Hultgren)
Date: Thu, 29 Feb 1996 14:29:37 -0500 (EST)
From: Michael Kuhn <rhlab!mkuhn@uunet.uu.net>

{ Informix 4gl Bar Code test program

  This was done using:

               Bar Code Library
               StrandWare
               P.O. Box 634
               Eau Claire, WI. 54702
               1-800-552-2331

           Bar Code Library is a collection of C source code
           that is compiled onto your system.

           We also wrote our own wrapper functions that
           interface 4GL to the C bar code routines.

           The routines return a string that contains all of 
           the printer commands necessary to draw a barcode
           at the current print position.

  define
    BarReturnString char(1000),  # printer control commands
    BarReturnLength integer,     # ^ the declared length of this string

    BarType       integer,     # number that identifies the bar code 
    BarToMake     char(20),    # generate bar code for this text
    TextToPrint   char(20),    # printed under bar code
    PrinterType   integer,     # number that identifies the printer
    LeftMarOffset integer,     # #char to indent (0 relative addr. on laser)
    BarHeight     integer,     # bar code heigth in 1/10 inches
    CheckSum      integer,     # 1 - enable 0 - disable where applicable
    NbrPasses     integer,     # overstrike print passes (ignored for laser)
    BarLength     integer      # >0 size of string to send to printer
                               # <0 errors
                               # -1 BarType not between 1 and 14
                               # -2 length of BarToMake =0 or >30
                               # -3 TextToPrint >30
                               # -4 PrinterType > then # defined printers
                               # -5 LeftMarOffset > 250
                               # -6 BarHeight >20 (2") or <1
                               # -7 CheckSum >2
                               # -8 NbrPasses not between 1 and 5
                               # -9 Bar code generation error
                               #
                               # -100   4gl error Buffer overflow

   let BarToMake   = "0123456"
   let TextToPrint = "Num0123456"
   let BarType = 8                # Code 128 
   let PrinterType = 4            # laser jet 300dpi
   let LeftMarOffset = 0          # 0 margin
   let BarHeight = 4              # .4 inches
   let CheckSum = 0               # no checksum
   let NbrPasses = 0              # 0 for laser

  let BarReturnLength = 1000      # tell routine how much space we have
  call BarCode4gl(BarReturnLength,
                  BarType,
                  BarToMake,
                  TextToPrint,
                  PrinterType,
                  LeftMarOffset,
                  BarHeight,
                  CheckSum,
                  NbrPasses) returning BarLength, BarReturnString

        PRINTER TYPES                              BARCODE TYPES
   (0)  PostScript                            (1)  UPC-A
   (1)  Epson - 9 pin                         (2)  UPC-E
   (2)  IBM Proprinter - 9 pin                (3)  EAN/JAN-13 
   (3)  HP Laserjet - 150 dpi                 (4)  EAN/JAN-8
   (4)  HP Laserjet - 300 dpi                 (5)  3 of 9
   (5)  Epson 24 pin mode                     (6)  Extended 3 of 9
   (6)  Toshiba                               (7)  Interleaved 2 of 5
   (7)  Okidata Microline                     (8)  Code 128
   (8)  IBM Proprinter - 24 pin               (9)  Codabar
   (9)  Old HP Laserjet - 150 dpi             (10) Zip+4 Postnet
   (10) Old HP Laserjet - 300 dpi             (11) MSI Plessi
   (11) HP Deskjet - 150 dpi                  (12) Code 93
   (12) HP Deskjet - 300 dpi                  (13) Extended Code 93
   (13) HP Paintjet 180 dpi                   (14) UCC-128
}

database patern
define
  prtnum    integer,
  prtcol    integer ,
  barstr    char(8),
  baradj    integer,
  retstr    char(1000)

main

  start report barrpt to pipe "cat >bar.rpt"

  let prtcol = 1
  for prtnum = 8350 to 8399

    output to report barrpt(prtnum, prtcol, 2)

    let prtcol = prtcol +1
    if prtcol > 2 then let prtcol = 1 end if
  end for

  finish report barrpt
end main


report barrpt(bardata, prtcol, numcol)
  define
    bardata integer,
    prtcol  integer,
    numcol  integer,
    batstr  char(8),
    retLen  integer,
    retStr  char(1000),
    colval  integer
    
output
  top margin 0 
  left margin 3
  right margin 4000

order by bardata, prtcol

format
first page header
#  call BarCode_Dots(3)
#  call BarCode_Cm128Type(3)

  let colval =0
  let baradj =0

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
    skip 3 lines
    let colval = 0
    let baradj = 0
  end if

on every row

  let barstr = bardata using "&&&&&&&&";

  #call BarCode_Create(1000, 8, barstr, "", 4, 0, 3, 0, 1)
  call BarCode_Create(1000, 5, barstr, "", 4, 0, 3, 0, 1)
                      returning retLen, retStr 
  if retLen < 0 then
    print "FATAL BARCODE ERROR ", retLen using "-<<<<<" 
  else
    print column 9+colval+baradj, " "; 
    print retStr clipped;
  end if

  let baradj = baradj + retLen

  print column 10+colval+baradj, bardata using "########";
  let colval = colval+30

end report
************************************
Clarify "4gl report function" with barcodes.

The 4gl report function needs to be "faked out" when it
comes to printing the barcodes.

The "print" statement is used to print the barcode string. This
string is usually very long (hundreds of characters).

One characteristic about the barcode is that after it is printed
the "cursor position" on the laser is returned to the beginning
of the barcode.

   the statements that do:  
         .
         .
         print column columnAdjust+40, " "

         let columnAdjust = columnAdjust + BarLength
         .
         .
    are postioning the cursor in the print buffer with enough spaces
    to move to the correct column on the paper after the barcode prints.

For example barcode would contain a long string of print commands
that would like garbage to the naked eye.

(&^e%5#@#0S4H%S&h(u(w(r41&^%74l246&*&!Q@!5587!8#!5#4               TESTSTRING
                                                    ^--15 spaces--^
^----------------------------------------|---------^
          After the printer eats all the codes the cursor is 
          returned here |
 <----------------------|

 |||||||        TESTSTRING
 ^--15 spaces--^

The 15 spaces before "TESTSTRING" are intended to reposition past the
barcode and get everything lined up again.
