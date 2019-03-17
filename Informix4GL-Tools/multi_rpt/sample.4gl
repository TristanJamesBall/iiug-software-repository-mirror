# 
# Sample of a 4GL program that produces multiple interleaved reports using 
# append.c to filter and flush the output
#
database flintstones

main 
define cust, ocust     char(6),
       rn_no    char(10),
       type     char(2),
       amt      decimal(9,2),
       first	integer

   declare summ cursor for
	select * from tm_rental order by cust, type

   let ocust = ""
   let first = TRUE

   run "rm inv.all"  -- delete any old output file -ASK

   -- Start the report the first time -ASK
   -- The append program buffers one report page and locks the output file
   -- before flushing to avoid clashes between the two reports.  See source.
   start report summary to pipe "append inv.all 59" -ASK
   start report detail to pipe "append inv.all 59" -ASK
   foreach summ into cust, rn_no, type, amt
      if (first) then
	  -- So the first row does not trigger an empty report -ASK
	  let ocust = cust
	  let first = FALSE
      end if
      if (ocust != cust) then
	  -- If customer changes, close summary and detail reports and restart
	  finish report summary
	  finish report detail
	  start report summary to pipe "append inv.all 59"
	  start report detail to pipe "append inv.all 59"
      end if
      output to report summary (cust, rn_no, type, amt)
      output to report detail (cust, rn_no, type, amt)
      let ocust = cust  -- Detects change in customer
   end foreach
   -- Don't forget to finish for last customer -ASK
   finish report summary
   finish report detail

   run "lp inv.all" without waiting

end main

# layout for summary invoice
report summary (cust, rn_no, type, amt)
define cust     char(6),
       rn_no    char(10),
       type     char(2),
       amt      decimal(9,2)

OUTPUT               -- I added this section, if nothing else it documents -ASK
   PAGE LENGTH 59    -- Set the page length -ASK
   LEFT MARGIN 5     -- This is default anyway -ASK
   TOP OF PAGE "^L"  -- This uses form feed char instead of blank lines -ASK
 
ORDER EXTERNAL BY cust, type  -- Need this so report knows data is sorted - ASK

format
   page header
      print "Summary Invoice"
      print "Bill To : ", cust
      print
      print "Type     Amt (RM)"
      print "-----------------"
   
   before group of cust
      skip to top of page

   after group of type
      print type, column 8, group sum(amt) using "##,##&.&&"

   after group of cust
      print "-----------------"
      print "TOTAL", column 8, group sum(amt) using "##,##&.&&"
      print "-----------------"
end report


# layout for detail invoice
report detail (cust, rn_no, type, amt)
define cust   char(6),
       rn_no    char(10),
       type     char(2),
       amt      decimal(9,2)

OUTPUT               -- I added this section, if nothing else it documents -ASK
   PAGE LENGTH 59    -- Set the page length -ASK
   LEFT MARGIN 5     -- This is default anyway -ASK
   TOP OF PAGE "^L"  -- This uses form feed char instead of blank lines -ASK
 
ORDER EXTERNAL BY cust, type  -- Need this so report knows data is sorted -ASK

format
   page header
      print "Detail Invoice"
      print "Bill To : ", cust
		print
      print "Rental No  Type     Amt (RM)"
      print "----------------------------"
   
   on every row
      print rn_no, column 12, type, column 19, amt using "##,##&.&&"

   before group of cust
      skip to top of page

   after group of cust
      print "----------------------------"
      print "TOTAL", column 19, group sum(amt) using "##,##&.&&"
      print "----------------------------"
end report
