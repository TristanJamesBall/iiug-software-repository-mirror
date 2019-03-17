{******************************************************************************

  Project:      DBREF utility design

  Version:      @(#)omega.4gl	2.1 9/12/95

  Title:        omega.4gl   

  Abstract:     4GL program file

  Functional Description:
		Sorting algorithm implementation

  Environment:  Informix SQL/4GL

  Author:       Pavel Kazenin (pavel@cso.spb.su), 19-MAR-1995

  Revision History:

  --------Name-------- -----Revision Date-----
  --------------------------Revision Description--------------------------
  Pavel Kazenin        11-SEP-1995
  - Turned to version 2.1
  - Added cutting off the "topmost" tables in RI "forest"
*******************************************************************************}

globals "globals.4gl"

#
# function omega() provides algorithm described in theory.txt file
#
function omega()
define  p_level,
	loop            integer
	
	#
	# Assign SCCS ID
	#
	let SccsID = "@(#)omega.4gl	2.1 9/12/95"

	#
	# Mark "roots"
	#
	let p_level = 1

	update l_vector set level = p_level
	  where l_i not in ( select unique a_i from a_matrix )
	    and level is null

	update t_vector set level = p_level
	  where t_i not in ( select unique a_i from a_matrix )
	    and level is null
	
	#
	# Slice Referential Integrity Tree on layers
	#
	let loop = 1
	while loop 
	  let p_level = p_level + 1

	  update t_vector set level = p_level
	    where t_i in
	       ( select unique a.a_i from a_matrix a
		  where a.a_j in
		     ( select l.l_i from l_vector l
			where l.level < p_level ) )
	      and t_i not in
	       ( select unique a.a_i from a_matrix a
		  where a.a_j in
		     ( select l.l_i from l_vector l
			where l.level is null ) )
	      and level is null

	  update l_vector set level = p_level
		where l_i in
		   ( select t.t_i from t_vector t
			where t.level = p_level )

	  select count(*) into loop
	    from t_vector
		where level = p_level

	end while

	#
	# Perform further RI Tree analyzing - cut off all the "topmost"
	# tables to separate the "mesh"
	#
	# Mark "anti-roots"
	#
	let p_level = -1

	update l_vector set level = p_level
	  where l_i not in ( select unique a_j from a_matrix )
	    and level is null

	update t_vector set level = p_level
	  where t_i not in ( select unique a_j from a_matrix )
	    and level is null
	
	#
	# Slice Referential Integrity Tree on anti-layers
	#
	let loop = 1
	while loop 
	  let p_level = p_level - 1

	  update t_vector set level = p_level
	    where t_i in
	       ( select unique a.a_j from a_matrix a
		  where a.a_i in
		     ( select l.l_i from l_vector l
			where l.level > p_level ) )
	      and t_i not in
	       ( select unique a.a_j from a_matrix a
		  where a.a_i in
		     ( select l.l_i from l_vector l
			where l.level is null ) )
	      and level is null

	  update l_vector set level = p_level
		where l_i in
		   ( select t.t_i from t_vector t
			where t.level = p_level )

	  select count(*) into loop
	    from t_vector
		where level = p_level

	end while
end function
