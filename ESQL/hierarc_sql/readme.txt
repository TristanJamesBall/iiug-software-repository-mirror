From: johnl@informix.com (Jonathan Leffler)
Newsgroups: comp.databases.informix
Subject: recursive functions and cursors
Date: 13 Jun 1995 12:33:04 -0400
X-Informix-List-ID: <list.6558>

>From: cpg5484@swuts.sbc.com (Sivagurn Ramanathan)
>Date: Tue, 13 Jun 95 9:58:41 CDT
>X-Informix-List-Id: <list.6556>
>
>bruce@tkg.com wrote:
>>
>> I have a table that contains a hierarchy of items where where each record
>> references another record as its parent.
>>
>> [...]
>>
>> I'm trying to use a cursor in a recursive function but keep running into
>> an error.  The program compiles ok but returns the following error when ran.
>>
>> $ fglgo prog.4go
>> A
>> B
>> Program stopped at "prog.4gl", line number 16.
>> SQL statement error number -400.
>> Fetch attempted on unopen cursor.
>>
>> # prog.4gl
>> 1  database mydata
>> 2
>> 3  main
>> 4     call showitem(A)
>> 5  end main
>> 6
>> 7  function showitem(itemid)
>> 8     define itemid like tableA.itemid,
>> 9        childid like tableA.itemid
>> 10
>> 11   display itemid
>> 12
>> 13   declare child_cur cursor for
>> 14      select itemid from tableA where parent = itemid
>> 15
>> 16   foreach child_cur into childid
>> 17      call showitem(childid)
>> 18   end foreach
>> 19
>> 20 end function
>>
>> Does anyone have a suggestion?
>
>  Folks correct me if I am wrong.
>
>  I think 4GL as such does not support recursion.

I4GL does support recursion.  What doesn't support recursion is ESQL/C.
When you are not using cursors, I4GL supports recursion in ordinary
functions.  Reports cannot be used recursively reliably, though there is
nothing in the language or compilers to stop you doing:

REPORT x(...) ... OUTPUT TO REPORT x(...) ... END REPORT

However, in the code above, the function showitem() is called for a first
time.  It opens the cursor with the FOREACH loop, fetches a row of data and
calls itself.  This re-opens the cursor (doing a close and then an open),
and, for sake of argument, reads 2 rows and then closes the cursor, and
returns to the first invocation.  The cursor to which the first invocation
has been closed twice, now.  So the next fetch returns the error, quite
correctly.  Remember, cursors are like global variables -- there is only
one of them, even when the function is recursive.  In fact, if you look at
the generated C code, you'll see that the cursors are indeed represented by
global (or file static) variables.

>  But there is a work around
>  for your problem which I think is about one of the ways to get around it.
>
>  DO NOT use the foreach .... end foreach approach. Instead open the cursor
>  out side of the function showitem() and inside the function have a while
>  loop to fetch the rows.
>  [sample deleted]

This would not work, I'm sorry to report.  To get the child data, you have
to re-open the cursor.  And the code given doesn't re-open the cursor.  The
original code did a depth-first traversal of the tree.  It is quite
difficult to simulate this directly in SQL.  You can simulate breadth-first
traversal and stuff the data into a temporary table, and then retrieve the
data from the temporary table.

I attach a shell archive containing an SQL-based set of scripts which do
various sorts of hierarchical data analysis -- but you should be aware that
some of the techniques are not pretty but are effective.  Also the file
"alternatives" itself contains two shell archives where alternatives are
discussed.

Also, you can use stored procedures recursively to achieve the required
effect, so it may be easiest to adapt the code above into a stored
procedure, and then use that from I4GL.

Note that if you have an upper bound on the depth of the hierarchy, you can
write code to simulate an array of cursors and do the recursion manually.
It is rather ghastly (British understatement for perfectly revolting) but
will work until the upper bound is exceeded.

Finally, the data in the example program will be returned in a
indeterminate order because no sort criteria are specified on the SELECT
statement.  If the data happens to be inserted in order, it will work --
the test data probably was inserted in order -- but after a few random
updates, deletes and insertions, it will produce the data in any old order.

I hope this makes it through the mailers...

Yours,
Jonathan Leffler (johnl@informix.com) #include <disclaimer.h>

:	"@(#)shar.sh	1.9"
