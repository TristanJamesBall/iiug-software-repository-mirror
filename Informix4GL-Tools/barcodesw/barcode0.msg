Subject: Barcode stuff for archive
To: uunet!walt@rmy.emory.edu
Date: Thu, 29 Feb 1996 13:25:49 -0500 (EST)
From: Michael Kuhn <rhlab!mkuhn@uunet.uu.net>

Walt,

  I figured out how to use barcodes in 4GL reports. 
  The reports are used in a laboratory environment,
  we are creating worksheets used by lab techs. The work sheets
  have barcodes on them so that data entry from the worksheet
  is easier. Worksheets are used on the lab bench during DNA testing.

  I got the Bar Code software from the company listed below. We 
  had to write "C" "wrapper" functions that interfaces 4GL to
  this library.  

  This is basically how you generate a barcode.

       call BarCode_Create(1000, 5, barstr, "", 4, 0, 3, 0, 1)
                                          returning retLen, retStr 
       print retStr clipped;

       retStr contains the commands to draw barcode on printer.

  I spent a LOT OF TIME trying to figure out how to do this, it could
  save someone else from the same thing.

  I have sent this to 4-5 people who had questions about barcodes
  in comp.databases.informix. I only got feedback/questions from one.
  I don't know if anyone is using it.

  If you want to put this in archive, I can send. . .

  1.  C wrappers that interface 4GL to the StrandWare package, 700 lines of code

  2.  A couple of sample programs that output barcodes, 400 lines of code 
 
  3.           Bar Code Library
               StrandWare
               P.O. Box 634
               Eau Claire, WI. 54702
               1-800-552-2331

      Cannot send this because you have to buy it. But the
      reference is in the code.

      I think it was $500 for C code that you compile on your system.
      A great deal.

-- 
Michael J. Kuhn  Computer Systems Consultant  phone:410-254-7060
Email: mkuhn@csd.clark.net, csd@clark.net
       mkuhn@rhlab.com 
       c/o Baltimore Rh Typing Laboratory, Inc.  phone:410-225-9595
