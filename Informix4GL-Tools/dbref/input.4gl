{******************************************************************************

  Project:      DBREF utility design

  Version:      @(#)input.4gl	2.1 9/12/95

  Title:        input.4gl   

  Abstract:     4GL program file

  Functional Description:
		Initial a_matrix and l_vector tables data creation

  Environment:  Informix SQL/4GL

  Author:       Pavel Kazenin (pavel@cso.spb.su), 20-MAR-1995

  Revision History:

  --------Name-------- -----Revision Date-----
  --------------------------Revision Description--------------------------
  Pavel Kazenin        11-SEP-1995
  - Turned to version 2.1
*******************************************************************************}

globals "globals.4gl"

#
# Function input() populates a_matrix and l_vector tables with
# data from sysreferences and sysconstraints tables.
#
function input()
   define foreign_id, primary_id, i, j          integer

	#
	# Assign SCCS ID
	#
	let SccsID = "@(#)input.4gl	2.1 9/12/95"

	#
	# Insert referential dependencies into a_matrix table
	#
	declare get_reference cursor for
	  select constrid, primary, ptabid
	    from "informix".sysreferences

	foreach get_reference
	  into foreign_id, primary_id, j

	  select tabid
	    into i
	      from "informix".sysconstraints
	  where "informix".sysconstraints.constrid = foreign_id
	  
	  insert into a_matrix values ( i, j, foreign_id, primary_id )

	end foreach
	free get_reference

	#
	# Insert TabIDs of all existing user-defined
	# tables into l_vector
	#
	initialize j to null
	declare get_table_id cursor for
	   select tabid
	     from "informix".systables
		where "informix".systables.tabid > 99

	foreach get_table_id into i
	   insert into l_vector values ( i, j )
	   insert into t_vector values ( i, j )
	end foreach
	free get_table_id
end function
