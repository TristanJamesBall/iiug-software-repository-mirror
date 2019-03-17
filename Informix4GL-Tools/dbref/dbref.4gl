{******************************************************************************

  Project:      DBREF utility design

  Version:      @(#)dbref.4gl	2.3 9/14/95 
  
  Title:        dbref.4gl   

  Abstract:     4GL program file

  Functional Description:
		DBREF utility main module

  Environment:  Informix SQL/4GL

  Author:       Pavel Kazenin (pavel@cso.spb.su), 20-MAR-1995

  Revision History:

  --------Name-------- -----Revision Date-----
  --------------------------Revision Description--------------------------
  Pavel Kazenin        11-SEP-1995
  - Turned to version 2.1
  - Added argument line parsing using getopt() written by John Leffler
  - Added RI constraints IDs in a_matrix table layout
*******************************************************************************}

globals "globals.4gl"

main

define  optval           char(1),
	optarg           char(80),
	exec_str         char(40)

   #
   # Assign SCCS ID
   #
   let SccsID = "@(#)dbref.4gl	2.3 9/14/95"

   #
   # Command line parsing using getopt() function written by John Leffler
   #
   call getopt( "elorud:t:" ) returning optval, optarg
   while optval is not null
       case optval
	 when "l" let args.l_flag = 1
	 when "u" let args.u_flag = 1
	 when "r" let args.r_flag = 1
	 when "e" let args.e_flag = 1
	 when "o" let args.o_flag = 1
	 when "d"
	  let args.d_flag = 1
	  let dbname = optarg clipped
	 when "t" 
	  let args.t_flag = 1
	  let tablename = optarg clipped
	 otherwise  call usage()
       end case
       call getopt( "elorud:t:" ) returning optval, optarg
   end while

   #
   # Getting Database Connection
   #
   if args.d_flag != 1 then let dbname = fgl_getenv("DBNAME") end if

   if dbname = "                  " then
      display "Neither $DBNAME nor -d option have not been assigned, bye-bye..."
      exit program( 2 )
   else
      let exec_str = "database ", dbname clipped
      prepare exec_p from exec_str
      execute exec_p
   end if

   #
   # Getting loged in user name
   #
   select user
     into logon
	from "informix".systables
   where "informix".systables.tabid = 1

   #
   # Temporary tables creation ( [A] matrix, [l] and [t] vectors )
   #
   create temp table a_matrix
	  (
		a_i             integer,        # [A] matrix i index (tabid)
		a_j             integer,        # [A] matrix j index (tabid)
		a_i_constr      integer,        # foreign RI constraint ID
		a_j_constr      integer         # primary RI constraint ID
	  )  with no log
   create index a_matrix0 on a_matrix ( a_i )
   create index a_matrix1 on a_matrix ( a_j )

   create temp table l_vector
	  (
		l_i     integer,                # [l] vector i index (tabid)
		level   integer                 # table level in tree
	  )  with no log
   create index l_vector0 on l_vector ( l_i )
   create index l_vector1 on l_vector ( level )

   create temp table t_vector                   # to avoid error #360
	  (
		t_i     integer,                # [t] vector i index (tabid)
		level   integer                 # table level in tree
	  )  with no log
   create index t_vector0 on t_vector ( t_i )
   create index t_vector1 on t_vector ( level )

   #
   # [A] matrix creation using sysreference 
   # and sysconstrains tables ( file input.4gl )
   #
   call input() 

   #
   # Sorting algorithm call ( file omega.4gl )
   #
   call omega()

   #
   # [l] vector analyzing and sql scripts generation
   # using l_vector table ( file output.4gl )
   #
   call output()

   #
   # Return to shell with code {0|1}
   #
   call return_code()

end main

#
# Assign exit_code = {0, if RI rules are OK | 1, if RI violation }
#
function return_code()

   select unique 1 from l_vector where level is null
   if status = NOTFOUND then let exit_code = 0 else let exit_code = 3 end if
   exit program( exit_code )

end function

#
# Fuction usage() displays dbref usage and exits program with code -1
#
function usage()

display ""
display "usage: dbref [-eloru] [-d dbname] [-t [tabname]]"
display ""
display "The meanings of the available options are:"
display ""
display " -e   Creates file containing list of bad RI constraints (LoadDB.err)"
display " -l   Creates database \"load\" script (LoadDB.sql)"
display " -o   Redirects the list of RI constraints to file (LoadDB.lst)"
display " -r   Creates database \"delete\" script (DeleteDB.sql)"
display " -u   Creates database \"unload\" script (UnloadDB.sql)"
display " -d   Investigates database \`dbname\' ($DBNAME by default)"
display " -t   Displays list of all RI constraints for table \`tabname\'"
display "      or for all tables if \`tabname\' omitted."
display ""
display ""
display "Exit status is:"
display ""
display "  0, if no RI violations are found;"
display "  1, if Informix System Error occured ( no CONNECT perms, etc );"
display "  2, if command line syntax errors;"
display "  3, if any RI violations are found;"
display ""

	exit program( 2 )

end function
