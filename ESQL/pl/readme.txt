Description
-----------
Allows adding onpload HPL LOAD jobs to the onpload database w/out
using the GUI interface. Add basic device and load job without
fancy options and mapping.

Files
-----
generic.sql - used to create job after being run thru a sed script
master.sql - creates a table and procedures in onpload database
go_gen.sh - takes params (called from gop) to sed the generic.sql
            file and create and run the job
gop - user interface shell script to create the jobs and
      optionally run.
readme - this file

Installing and Using
--------------------
1. You should be logged in as "informix"
2. dbaccess onpload master.sql
3. database that you want to load to must have logging
4. run the "gop" shell script to use the interface

Notes:
------
onpload:session should have a unique index on sessionid (existing bug)